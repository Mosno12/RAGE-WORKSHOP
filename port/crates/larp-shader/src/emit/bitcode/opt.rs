//! Clean-up of a finished module before it is written: the lowering emits
//! one instruction after another as the console code names them, and
//! nothing stands between it and the driver's compiler. Every pass here is
//! 100% bit-exact: the module computes the same values and has the same
//! effects for every input.
//!
//! - [`DEAD`]: instructions without an effect whose result nothing reads
//!   are left out.
//! - [`FOLD`]: constant folding, exact identities, algebraic/bitwise/shift-mask
//!   and power-of-two strength reductions, guarded-use simplification, closed
//!   float bitcast web rewriting, branch pruning, and CFG simplification.
//! - [`REUSE`]: dominator-scoped GVN for pure instructions and identical phis.
//! - [`FACTS`]: branch-condition propagation and canonical comparison tracking.
//! - [`LOADS`]: non-aliasing memory tracking distinguishing thread-private
//!   (`space 0`), thread-group shared (`space 3`), immutable constant tables,
//!   and DXIL resource memory; thread-private store-to-load forwarding,
//!   overwritten dead store elimination, dominator-scoped read-only SRV reuse
//!   before any UAV write, 128-bit raw buffer load coalescing, and
//!   wave-uniform load scalarization (`waveReadLaneFirst`).
//! - [`FIXED`]: dominator-scoped reuse of buffer reads that the program cannot
//!   modify (any buffer read when the shader never writes buffers, and host
//!   metadata tables `SLOT_TABLES`/`SLOT_SHIFTS`/`SLOT_STRIDES`).
//! - [`LICM`]: pure, non-trapping loop-invariant code motion to dominating
//!   preheaders (splitting conditional entry edges lazily) plus sibling
//!   common pure hoisting.
//! - [`BARRIERS`]: redundant adjacent and read-after-read LDS `dx.op.barrier`
//!   elimination within a basic block.
//! - [`LICM_CBUF`]: with [`LICM`], hoists immutable constant-row
//!   `cbufferLoadLegacy` and host-table loads out of conditional blocks in
//!   loops when the shader contains no `dx.op.discard`.
//!
//! Which passes run is `emit::shader_opt()` (`LARP_SHADER_OPT`), part of
//! the translation and so of the shader cache's key.

use std::collections::{HashMap, HashSet};
use std::hash::{Hash, Hasher};

use super::{
    Attr, Bin, Cast, Const, Func, FxHashMap, FxHasher, Inst, MdDef, Module, Op, Term, Ty, TypeDef,
    V, for_each_operand, pred, successors,
};
use crate::emit::shader::{ROOT_CBV_SPACE, SLOT_SHIFTS, SLOT_STRIDES, SLOT_TABLES};

/// Dead-code elimination.
pub const DEAD: u32 = 1;
/// Constants folded, identities and algebraic/bitwise/compare/select rules removed.
pub const FOLD: u32 = 2;
/// One instruction for one value.
pub const REUSE: u32 = 4;
/// What a branch taken says about its condition.
pub const FACTS: u32 = 8;
/// Non-aliasing intra-/cross-block load reuse, thread-private store-to-load
/// forwarding, overwritten dead store elimination, 128-bit raw load coalescing,
/// and wave-uniform load scalarization.
pub const LOADS: u32 = 16;
/// Not a pass over the module: the lowering of a first-lane read in a
/// wave64 program run as two host waves skips the exchange that asks which
/// half has a lane where every lane is in EXEC (`lower.rs`,
/// `v_readfirstlane_b32`).
pub const FIRST: u32 = 32;
/// One read for one place of a buffer the program cannot change, over the
/// blocks above it.
pub const FIXED: u32 = 64;
/// Pure loop-invariant code motion to dominating loop preheaders and common
/// pure sibling hoisting.
pub const LICM: u32 = 128;
/// Redundant adjacent and read-after-read `dx.op.barrier(mode)` elimination
/// within a block.
pub const BARRIERS: u32 = 256;
/// With [`LICM`]: hoists immutable constant-row `cbufferLoadLegacy` (and host
/// metadata table reads) from conditional blocks in loops when the shader has
/// no `dx.op.discard`.
pub const LICM_CBUF: u32 = 512;
/// Native SM 6.2 16-bit float (`half`) lowering where the host supports it.
pub const NATIVE_F16: u32 = 1024;
/// The passes over the module.
pub const MODULE: u32 = DEAD | FOLD | REUSE | FACTS | LOADS | FIXED | LICM | BARRIERS | LICM_CBUF;
/// Every pass.
pub const ALL: u32 = MODULE | FIRST | NATIVE_F16;

/// What the instructions a module writes use, of the features a shader
/// declares by flag (the validator's "flags must match usage").
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
pub(crate) struct Usage {
    /// A wave or quad operation.
    pub wave_ops: bool,
    /// A 64-bit integer, as a result or an operand.
    pub int64: bool,
    /// Native SM 6.2 16-bit integer or half-float values (`half` or `i16`).
    pub native_16bit: bool,
    /// A typed load of several components from a UAV.
    pub typed_uav_loads: bool,
    /// A handle from the view heap.
    pub heap_views: bool,
    /// A handle from the sampler heap.
    pub heap_samplers: bool,
    /// A 64-bit atomic.
    pub atomic64: bool,
}

/// What makes two instructions without an effect the same value (used for
/// cross-block read-memory maps and sibling hoisting).
#[derive(Debug, Clone, PartialEq, Eq, Hash)]
enum Key {
    Bin(u8, V, V),
    Cast(u8, Ty, V),
    Cmp(u8, V, V),
    Select(V, V, V),
    Extract(V, u32),
    Call(u32, Vec<V>),
    Gep(Ty, V, Vec<V>),
    Load(V),
}

const EMPTY_SLOT: u32 = u32::MAX;

/// Result of looking up (and inserting on miss) an instruction in [`InstSet`].
#[derive(Debug)]
enum Lookup {
    /// Identical earlier instruction already present in the set.
    Hit(V),
    /// Newly inserted with this hash (pass `(hash, inst_idx)` to [`InstSet::remove`]).
    Inserted(u64),
    /// Instruction kind is not value-numbered (Phi, Store, AtomicRmw, CmpXchg).
    Unkeyable,
}

/// Open-addressed hash set of instruction indices (`u32`) keyed by structural
/// value-numbering equality over `insts`, `types`, `funcs`, and `consts`, with
/// backward-shift deletion (zero tombstones, zero `Key`/`Vec<V>` heap allocations).
#[derive(Default)]
struct InstSet {
    slots: Vec<(u64, u32)>,
    len: usize,
}

#[inline]
fn is_commuting_int_bin_call(
    funcs: &[Func],
    consts: &[(Ty, Const)],
    f: u32,
    args: &[V],
) -> bool {
    if funcs.get(f as usize).is_none_or(|fn_def| fn_def.name != "dx.op.binary.i32")
        || args.len() != 3
    {
        return false;
    }
    let V::Const(ci) = args[0] else {
        return false;
    };
    matches!(consts.get(ci as usize), Some((_, Const::Int(37..=40))))
}

#[inline]
fn inst_key_hash(
    insts: &[Inst],
    types: &[TypeDef],
    funcs: &[Func],
    consts: &[(Ty, Const)],
    i: u32,
) -> Option<u64> {
    let inst = &insts[i as usize];
    let mut h = FxHasher::default();
    match &inst.op {
        Op::Bin(op, a, b) => {
            // Integer sums, products and bit operations whichever way round;
            // float ones as written (which NaN an operation of two NaNs gives
            // is the hardware's choice by operand).
            let commutes = matches!(op, Bin::Add | Bin::Mul | Bin::And | Bin::Or | Bin::Xor)
                && matches!(types[inst.ty.0 as usize], TypeDef::Int(_));
            let (a, b) = if commutes && b < a { (*b, *a) } else { (*a, *b) };
            h.add(0);
            h.add(u64::from(*op as u8));
            a.hash(&mut h);
            b.hash(&mut h);
        }
        Op::Cast(op, v) => {
            h.add(1);
            h.add(u64::from(*op as u8));
            h.add(u64::from(inst.ty.0));
            v.hash(&mut h);
        }
        Op::Cmp(p, a, b) => {
            let (cp, ca, cb) = canonical_cmp(*p, *a, *b);
            h.add(2);
            h.add(u64::from(cp));
            ca.hash(&mut h);
            cb.hash(&mut h);
        }
        Op::Select(c, t, f) => {
            h.add(3);
            c.hash(&mut h);
            t.hash(&mut h);
            f.hash(&mut h);
        }
        Op::Extract(a, n) => {
            h.add(4);
            a.hash(&mut h);
            h.add(u64::from(*n));
        }
        Op::Call(f, args) => {
            h.add(5);
            h.add(u64::from(*f));
            h.add(args.len() as u64);
            if is_commuting_int_bin_call(funcs, consts, *f, args) && args[2] < args[1] {
                args[0].hash(&mut h);
                args[2].hash(&mut h);
                args[1].hash(&mut h);
            } else {
                for a in args {
                    a.hash(&mut h);
                }
            }
        }
        Op::Gep(ty, p, idx) => {
            h.add(6);
            h.add(u64::from(ty.0));
            p.hash(&mut h);
            h.add(idx.len() as u64);
            for x in idx {
                x.hash(&mut h);
            }
        }
        Op::Load(p) => {
            h.add(7);
            p.hash(&mut h);
        }
        _ => return None,
    }
    Some(h.finish())
}

#[inline]
fn inst_key_eq(
    insts: &[Inst],
    types: &[TypeDef],
    funcs: &[Func],
    consts: &[(Ty, Const)],
    a_idx: u32,
    b_idx: u32,
) -> bool {
    let ia = &insts[a_idx as usize];
    let ib = &insts[b_idx as usize];
    match (&ia.op, &ib.op) {
        (Op::Bin(op1, x1, y1), Op::Bin(op2, x2, y2)) => {
            if op1 != op2 {
                return false;
            }
            let c1 = matches!(op1, Bin::Add | Bin::Mul | Bin::And | Bin::Or | Bin::Xor)
                && matches!(types[ia.ty.0 as usize], TypeDef::Int(_));
            let c2 = matches!(op2, Bin::Add | Bin::Mul | Bin::And | Bin::Or | Bin::Xor)
                && matches!(types[ib.ty.0 as usize], TypeDef::Int(_));
            let (x1, y1) = if c1 && y1 < x1 { (*y1, *x1) } else { (*x1, *y1) };
            let (x2, y2) = if c2 && y2 < x2 { (*y2, *x2) } else { (*x2, *y2) };
            x1 == x2 && y1 == y2
        }
        (Op::Cast(op1, v1), Op::Cast(op2, v2)) => op1 == op2 && ia.ty == ib.ty && v1 == v2,
        (Op::Cmp(p1, x1, y1), Op::Cmp(p2, x2, y2)) => {
            canonical_cmp(*p1, *x1, *y1) == canonical_cmp(*p2, *x2, *y2)
        }
        (Op::Select(c1, t1, f1), Op::Select(c2, t2, f2)) => c1 == c2 && t1 == t2 && f1 == f2,
        (Op::Extract(x1, n1), Op::Extract(x2, n2)) => x1 == x2 && n1 == n2,
        (Op::Call(f1, args1), Op::Call(f2, args2)) => {
            if f1 != f2 || args1.len() != args2.len() {
                return false;
            }
            if is_commuting_int_bin_call(funcs, consts, *f1, args1) {
                args1[0] == args2[0]
                    && ((args1[1] == args2[1] && args1[2] == args2[2])
                        || (args1[1] == args2[2] && args1[2] == args2[1]))
            } else {
                args1 == args2
            }
        }
        (Op::Gep(ty1, p1, idx1), Op::Gep(ty2, p2, idx2)) => {
            ty1 == ty2 && p1 == p2 && idx1 == idx2
        }
        (Op::Load(p1), Op::Load(p2)) => p1 == p2,
        _ => false,
    }
}

impl InstSet {
    fn grow(&mut self) {
        let new_cap = (self.slots.len() * 2).max(16);
        let mask = new_cap - 1;
        let mut next = vec![(0u64, EMPTY_SLOT); new_cap];
        for &(h, cur) in &self.slots {
            if cur == EMPTY_SLOT {
                continue;
            }
            let mut idx = (h as usize) & mask;
            while next[idx].1 != EMPTY_SLOT {
                idx = (idx + 1) & mask;
            }
            next[idx] = (h, cur);
        }
        self.slots = next;
    }

    fn get_or_insert(
        &mut self,
        insts: &[Inst],
        types: &[TypeDef],
        funcs: &[Func],
        consts: &[(Ty, Const)],
        i: u32,
    ) -> Lookup {
        let Some(hash) = inst_key_hash(insts, types, funcs, consts, i) else {
            return Lookup::Unkeyable;
        };
        if !self.slots.is_empty() {
            let mask = self.slots.len() - 1;
            let mut idx = (hash as usize) & mask;
            loop {
                let (h, cur) = self.slots[idx];
                if cur == EMPTY_SLOT {
                    if (self.len + 1) * 10 < self.slots.len() * 7 {
                        self.slots[idx] = (hash, i);
                        self.len += 1;
                        return Lookup::Inserted(hash);
                    }
                    break;
                }
                if h == hash && inst_key_eq(insts, types, funcs, consts, cur, i) {
                    return Lookup::Hit(V::Inst(cur));
                }
                idx = (idx + 1) & mask;
            }
        }
        self.grow();
        let mask = self.slots.len() - 1;
        let mut idx = (hash as usize) & mask;
        while self.slots[idx].1 != EMPTY_SLOT {
            idx = (idx + 1) & mask;
        }
        self.slots[idx] = (hash, i);
        self.len += 1;
        Lookup::Inserted(hash)
    }

    /// Looks up a commutative integer binary op (`And`, `Or`, etc.) without
    /// allocating a `Key` or inserting an instruction.
    fn lookup_commuting_int_bin(
        &self,
        insts: &[Inst],
        types: &[TypeDef],
        op: Bin,
        a: V,
        b: V,
    ) -> Option<V> {
        if self.slots.is_empty() {
            return None;
        }
        let (lo, hi) = if b < a { (b, a) } else { (a, b) };
        let mut h = FxHasher::default();
        h.add(0);
        h.add(u64::from(op as u8));
        lo.hash(&mut h);
        hi.hash(&mut h);
        let hash = h.finish();
        let mask = self.slots.len() - 1;
        let mut idx = (hash as usize) & mask;
        loop {
            let (sh, cur) = self.slots[idx];
            if cur == EMPTY_SLOT {
                return None;
            }
            if sh == hash {
                let inst = &insts[cur as usize];
                if let Op::Bin(iop, x, y) = inst.op
                    && iop == op
                    && matches!(types[inst.ty.0 as usize], TypeDef::Int(_))
                {
                    let (ilo, ihi) = if y < x { (y, x) } else { (x, y) };
                    if ilo == lo && ihi == hi {
                        return Some(V::Inst(cur));
                    }
                }
            }
            idx = (idx + 1) & mask;
        }
    }

    fn remove(&mut self, hash: u64, i: u32) {
        if self.slots.is_empty() {
            return;
        }
        let mask = self.slots.len() - 1;
        let mut idx = (hash as usize) & mask;
        loop {
            let cur = self.slots[idx].1;
            debug_assert_ne!(cur, EMPTY_SLOT, "InstSet::remove of absent entry");
            if cur == EMPTY_SLOT {
                return;
            }
            if cur == i {
                break;
            }
            idx = (idx + 1) & mask;
        }
        let mut hole = idx;
        let mut next = (hole + 1) & mask;
        loop {
            let (h, cur) = self.slots[next];
            if cur == EMPTY_SLOT {
                break;
            }
            let ideal = (h as usize) & mask;
            let dist_hole = hole.wrapping_sub(ideal) & mask;
            let dist_next = next.wrapping_sub(ideal) & mask;
            if dist_hole < dist_next {
                self.slots[hole] = (h, cur);
                hole = next;
            }
            next = (next + 1) & mask;
        }
        self.slots[hole] = (0, EMPTY_SLOT);
        self.len -= 1;
    }

    #[inline]
    fn clear(&mut self) {
        if self.len > 0 {
            self.slots.fill((0, EMPTY_SLOT));
            self.len = 0;
        }
    }
}

/// Precomputed per-function flags for [`Module::merge`]'s [`FIXED`] pass so
/// instruction loops compare integer IDs instead of matching `dx.op.` strings.
struct FixedFuncs {
    buf_load: Vec<bool>,
    annotate: Option<u32>,
    binding: Option<u32>,
}

/// Precomputed per-function category for [`Module::usage`].
#[derive(Clone, Copy)]
enum UsageCall {
    Other,
    Wave,
    Heap,
    Atomic64,
    TypedLoad,
}

/// The blocks reached from the entry, each after the blocks that dominate
/// it, and each block's children in the dominator tree.
struct Tree {
    order: Vec<usize>,
    children: Vec<Vec<usize>>,
    /// Per block: the reached blocks that branch to it, once per edge.
    preds: Vec<Vec<usize>>,
    /// Immediate dominator per block (`usize::MAX` if unreachable; `0` for entry).
    idom: Vec<usize>,
    /// DFS entry/exit timestamps on the dominator tree for O(1) dominance checks.
    dom_in: Vec<u32>,
    dom_out: Vec<u32>,
}

impl Tree {
    /// O(1) dominance check: whether reachable block `a` dominates reachable block `b`.
    #[inline]
    fn dominates(&self, a: usize, b: usize) -> bool {
        a < self.dom_in.len()
            && b < self.dom_in.len()
            && self.idom[a] != usize::MAX
            && self.idom[b] != usize::MAX
            && self.dom_in[a] <= self.dom_in[b]
            && self.dom_out[b] <= self.dom_out[a]
    }
}

/// The comparison that holds exactly when `p` does not (floats 0-15,
/// integers 32-41).
fn opposite(p: u8) -> u8 {
    match p {
        0..=15 => 15 - p,
        pred::EQ => pred::NE,
        pred::NE => pred::EQ,
        pred::IUGT => pred::IULE,
        pred::IULE => pred::IUGT,
        pred::IUGE => pred::IULT,
        pred::IULT => pred::IUGE,
        pred::SGT => pred::SLE,
        pred::SLE => pred::SGT,
        pred::SGE => pred::SLT,
        _ => pred::SGE,
    }
}

/// Canonical `(pred, a, b)` for comparison equivalence: symmetric predicates
/// order operands `a <= b`, and greater-than predicates flip to less-than by
/// swapping `(a, b)`. Preserves IEEE-754 NaN semantics for every float
/// predicate (ordered stays ordered, unordered stays unordered).
fn canonical_cmp(p: u8, a: V, b: V) -> (u8, V, V) {
    match p {
        pred::EQ
        | pred::NE
        | pred::OEQ
        | pred::UEQ
        | pred::ONE
        | pred::UNE
        | pred::ORD
        | pred::UNO => {
            if b < a {
                (p, b, a)
            } else {
                (p, a, b)
            }
        }
        pred::IUGT => (pred::IULT, b, a),
        pred::IUGE => (pred::IULE, b, a),
        pred::SGT => (pred::SLT, b, a),
        pred::SGE => (pred::SLE, b, a),
        pred::OGT => (pred::OLT, b, a),
        pred::OGE => (pred::OLE, b, a),
        pred::UGT => (pred::ULT, b, a),
        pred::UGE => (pred::ULE, b, a),
        _ => (p, a, b),
    }
}

/// Memory domain for a pointer traced through GEP chains.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
enum PtrRoot {
    /// Immutable constant global (`init.is_some()`).
    ConstGlobal(u32),
    /// Non-escaping thread-private global (`space == 0`, `init.is_none()`).
    PrivateGlobal(u32),
    /// Non-escaping thread-group shared global (`space == 3`, LDS).
    SharedGlobal(u32),
    /// Escaped global or non-global pointer.
    Unknown,
}

/// Constant canonical scalar-leaf vs dynamic GEP path from a [`PtrRoot`].
#[derive(Debug, Clone, PartialEq, Eq, Hash)]
enum PtrPath {
    /// Canonical in-bounds root-to-scalar-leaf path with its exact leaf type.
    Const(Ty, Vec<u64>),
    Dynamic,
}

/// Fine-grained classification of `Effect::Writes` `dx.op.*` calls for
/// non-aliasing tracking and barrier elimination.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum WriteKind {
    /// Stage output sinks (`storeOutput*`, `emitIndices`, etc.): never alias
    /// buffers, textures, LDS, private memory, or wave lanes.
    OutputOnly,
    /// Resource buffer/texture stores and atomics: invalidate DXIL resource
    /// reads, never alias LDS, non-escaping private memory, or wave lanes.
    ResourceMemory,
    /// `dx.op.barrier`: synchronises shared/UAV memory according to mode bits;
    /// never aliases non-escaping thread-private memory.
    Barrier,
    /// `dx.op.discard` or any unrecognised side-effecting call.
    All,
}

fn write_kind(f: &Func) -> WriteKind {
    let name = f.name.strip_prefix("dx.op.").unwrap_or(&f.name);
    if name == "barrier" {
        WriteKind::Barrier
    } else if name.starts_with("storeOutput")
        || name.starts_with("storeVertexOutput")
        || name.starts_with("storePrimitiveOutput")
        || matches!(
            name,
            "emitIndices" | "setMeshOutputCounts" | "emitStream" | "cutStream"
        )
    {
        WriteKind::OutputOnly
    } else if name.starts_with("bufferStore")
        || name.starts_with("rawBufferStore")
        || name.starts_with("textureStore")
        || name.starts_with("atomicBinOp")
        || name.starts_with("atomicCompareExchange")
    {
        WriteKind::ResourceMemory
    } else {
        WriteKind::All
    }
}

/// Tracked values of non-escaping thread-private globals (`space == 0`).
#[derive(Default, Clone)]
struct PrivateVals {
    const_vals: HashMap<(u32, Vec<u64>), V>,
    dyn_vals: HashMap<(u32, V, Ty), V>,
}

/// Intra-block `dx.op.barrier` tracking for [`BARRIERS`]: eliminates both
/// immediately adjacent covered barriers and read-after-read barriers between
/// non-escaping LDS (`space == 3`) loads when bounded on the left by a covering
/// group+TGSM barrier (`mode & 9 == 9`) and on the right by either a covering
/// group+TGSM barrier or `Term::Ret` (when `mid_mode` has no UAV fence bits),
/// with no intervening stores, atomics, resource/wave calls, or branches.
#[derive(Default)]
struct BarrierState {
    /// Mode of the last barrier when no memory or lane op has run since it.
    adj: Option<u64>,
    rar: RarState,
    /// Trailing TGSM-only barrier position eligible for dead-tail elimination before `Term::Ret`.
    dead_tail: Option<usize>,
}

#[derive(Default, Clone, Copy)]
enum RarState {
    #[default]
    None,
    /// Saw `B_anchor(anchor_mode)` with `(anchor_mode & 9) == 9`.
    AfterAnchor {
        anchor_mode: u64,
        saw_lds_load: bool,
    },
    /// Saw `B_anchor -> [>=1 LDS load] -> B_mid(mid_mode)` at `kept[mid_pos]`.
    AfterMid {
        anchor_mode: u64,
        mid_mode: u64,
        mid_pos: usize,
        saw_lds_load: bool,
    },
    /// Saw `B_anchor -> [>=1 LDS load] -> B_mid -> [>=1 LDS load]` where
    /// `(mid_mode & 1) != 0` and `mid_mode` has no UAV fence bits, followed
    /// only by non-atomic UAV or stage-output stores; drops `B_mid` if the
    /// block terminates in `Term::Ret`.
    TailBeforeRet {
        mid_pos: usize,
    },
}

impl BarrierState {
    fn reset(&mut self) {
        self.adj = None;
        self.rar = RarState::None;
        self.dead_tail = None;
    }

    fn is_group_tgsm_only(mode: u64) -> bool {
        (mode & 1) != 0 && (mode & !(1 | 8)) == 0
    }

    fn on_load(&mut self, root: PtrRoot) {
        self.adj = None;
        match root {
            PtrRoot::ConstGlobal(_) | PtrRoot::PrivateGlobal(_) => {}
            PtrRoot::SharedGlobal(_) => {
                self.dead_tail = None;
                match &mut self.rar {
                    RarState::AfterAnchor { saw_lds_load, .. }
                    | RarState::AfterMid { saw_lds_load, .. } => *saw_lds_load = true,
                    RarState::TailBeforeRet { .. } | RarState::None => {}
                }
            }
            PtrRoot::Unknown => self.reset(),
        }
    }

    fn on_readonly_srv_read(&mut self) {
        self.adj = None;
        self.rar = match self.rar {
            RarState::AfterAnchor {
                anchor_mode,
                saw_lds_load,
            } => RarState::AfterAnchor {
                anchor_mode,
                saw_lds_load,
            },
            RarState::AfterMid {
                anchor_mode,
                mid_mode,
                mid_pos,
                saw_lds_load,
            } if mid_mode & (2 | 4) == 0 => RarState::AfterMid {
                anchor_mode,
                mid_mode,
                mid_pos,
                saw_lds_load,
            },
            RarState::TailBeforeRet { mid_pos } => RarState::TailBeforeRet { mid_pos },
            _ => RarState::None,
        };
    }

    fn on_lanes(&mut self) {
        self.adj = None;
        self.rar = match self.rar {
            RarState::AfterAnchor {
                anchor_mode,
                saw_lds_load,
            } => RarState::AfterAnchor {
                anchor_mode,
                saw_lds_load,
            },
            RarState::AfterMid {
                anchor_mode,
                mid_mode,
                mid_pos,
                saw_lds_load,
            } if Self::is_group_tgsm_only(mid_mode) => RarState::AfterMid {
                anchor_mode,
                mid_mode,
                mid_pos,
                saw_lds_load,
            },
            RarState::TailBeforeRet { mid_pos } => RarState::TailBeforeRet { mid_pos },
            _ => RarState::None,
        };
    }

    fn on_non_lds_sink_store(&mut self) {
        self.adj = None;
        self.rar = match self.rar {
            RarState::AfterMid {
                mid_mode,
                mid_pos,
                saw_lds_load: true,
                ..
            } if Self::is_group_tgsm_only(mid_mode) => RarState::TailBeforeRet { mid_pos },
            RarState::TailBeforeRet { mid_pos } => RarState::TailBeforeRet { mid_pos },
            _ => RarState::None,
        };
    }
}

/// A natural loop detected via the dominator tree.
struct LoopInfo {
    header: usize,
    latches: Vec<usize>,
    size: usize,
}

/// What holds in the block being walked: values that are a known bit there
/// (direct-indexed by instruction ID: `0 = unknown, 1 = false, 2 = true`), and
/// comparisons (by their operands) with a known outcome, backed by flat undo
/// stacks to avoid per-block heap allocations during the dominator-tree walk.
struct Facts {
    bits: Vec<u8>,
    bits_undo: Vec<u32>,
    compares: FxHashMap<(u8, V, V), bool>,
    compares_undo: Vec<(u8, V, V)>,
}

impl Facts {
    fn new(num_insts: usize) -> Self {
        Self {
            bits: vec![0; num_insts],
            bits_undo: Vec::new(),
            compares: FxHashMap::default(),
            compares_undo: Vec::new(),
        }
    }
}

fn mask(bits: u32) -> u64 {
    if bits >= 64 { !0 } else { (1 << bits) - 1 }
}

/// `x` of `bits` bits as a signed number.
fn signed(bits: u32, x: u64) -> i64 {
    if bits < 64 && x >> (bits - 1) & 1 != 0 {
        (x | !mask(bits)) as i64
    } else {
        x as i64
    }
}

/// Decodes IEEE-754 binary16 bits into `f32` (preserving Inf/NaN classification).
fn f16_to_f32(bits: u16) -> f32 {
    let sign = u32::from(bits & 0x8000) << 16;
    let exp = u32::from((bits >> 10) & 0x1F);
    let mant = u32::from(bits & 0x03FF);
    let out = if exp == 0 {
        if mant == 0 {
            sign
        } else {
            let shift = mant.leading_zeros() - 21;
            let e = 127 - 14 - shift;
            let m = (mant << (shift + 13)) & 0x7F_FFFF;
            sign | (e << 23) | m
        }
    } else if exp == 0x1F {
        sign | 0x7F80_0000 | (mant << 13) | u32::from(mant != 0)
    } else {
        sign | ((exp + 112) << 23) | (mant << 13)
    };
    f32::from_bits(out)
}

/// What `v` stands for after the replacements so far.
fn resolve(repl: &[Option<V>], mut v: V) -> V {
    while let V::Inst(i) = v {
        match repl[i as usize] {
            Some(r) => v = r,
            None => break,
        }
    }
    v
}

/// Replaces every value `op` reads by `f` of it.
fn map_operands(op: &mut Op, mut f: impl FnMut(V) -> V) {
    match op {
        Op::Bin(_, a, b) | Op::Cmp(_, a, b) | Op::Store(a, b) | Op::AtomicRmw(_, a, b) => {
            *a = f(*a);
            *b = f(*b);
        }
        Op::Cast(_, v) | Op::Extract(v, _) | Op::Load(v) => *v = f(*v),
        Op::Select(a, b, c) | Op::CmpXchg(a, b, c) => {
            *a = f(*a);
            *b = f(*b);
            *c = f(*c);
        }
        Op::Call(_, args) => args.iter_mut().for_each(|a| *a = f(*a)),
        Op::Phi(inc) => inc.iter_mut().for_each(|x| x.0 = f(x.0)),
        Op::Gep(_, p, idx) => {
            *p = f(*p);
            idx.iter_mut().for_each(|i| *i = f(*i));
        }
    }
}

/// What a call does besides returning its result.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(super) enum Effect {
    /// Nothing, and the result depends on the arguments alone for the whole
    /// run of the shader (arithmetic, handles, inputs, constant buffers,
    /// resource sizes).
    Pure,
    /// Nothing, but the result depends on memory a store may change
    /// (buffer and texture reads).
    Reads,
    /// Nothing, but the result depends on which lanes run the instruction
    /// (wave and quad operations).
    Lanes,
    /// Stores, atomics, barriers, outputs, discards: always kept.
    Writes,
}

pub(super) fn effect(f: &Func) -> Effect {
    let name = f.name.strip_prefix("dx.op.").unwrap_or(&f.name);
    match f.attr {
        Some(Attr::ReadNone) if name.starts_with("deriv") => Effect::Lanes,
        Some(Attr::ReadNone) => Effect::Pure,
        // A shader cannot write a constant buffer or resize a resource.
        Some(Attr::ReadOnly)
            if name.starts_with("cbufferLoadLegacy") || name.starts_with("getDimensions") =>
        {
            Effect::Pure
        }
        Some(Attr::ReadOnly) if name.starts_with("wave") || name.starts_with("quad") => {
            Effect::Lanes
        }
        Some(Attr::ReadOnly) => Effect::Reads,
        // Declared with the attribute of calls that have effects, and have
        // none: they read the other lanes' values.
        _ if name.starts_with("wave") || name.starts_with("quad") || name.starts_with("deriv") => {
            Effect::Lanes
        }
        _ => Effect::Writes,
    }
}

impl Module {
    /// Runs the clean-up passes named in `passes` ([`ALL`]: every one).
    pub(crate) fn optimise(&mut self, passes: u32) {
        let mut effects = (passes & (FOLD | REUSE | FACTS | LOADS | FIXED | LICM | BARRIERS | DEAD) != 0)
            .then(|| self.effects());
        let mut dead_clean = false;
        if passes & (FOLD | REUSE | FACTS | LOADS | FIXED | LICM | BARRIERS) != 0 {
            // Values merged in one round can make two joins the same in
            // the next (a loop's registers that only go round), a branch
            // that goes one way leaves blocks with one way in, and LICM
            // exposes hoisted pure values to REUSE/FOLD outside the loop.
            for round in 0..4 {
                let mut changed = false;
                if passes & (FOLD | REUSE | FACTS | LOADS | FIXED | BARRIERS) != 0 {
                    let eff = effects.as_deref().expect("effects computed");
                    changed |= self.merge(passes, eff);
                }
                let mut reached = None;
                if passes & FOLD != 0 {
                    changed |= self.simplify_guarded_uses();
                    changed |= self.rewrite_float_bitcast_webs();
                    changed |= self.rewrite_half_bitcast_webs();
                    changed |= self.retype_float_phis();
                    let pruned = self.prune();
                    changed |= pruned;
                    if changed {
                        dead_clean = false;
                    }
                    if passes & DEAD != 0 && !dead_clean {
                        // Drop dead ALU and unread phis first so dead diamonds
                        // become empty trampolines for `simplify_cfg`.
                        let eff = effects.as_deref().expect("effects computed");
                        reached = Some(self.drop_dead_insts(eff));
                        dead_clean = true;
                    }
                    let simplified = self.simplify_cfg(reached);
                    if simplified {
                        dead_clean = false;
                    }
                    changed |= simplified;
                } else if changed {
                    dead_clean = false;
                }
                if passes & LICM != 0 {
                    let licm_changed = self.licm(passes & LICM_CBUF != 0);
                    let hoist_changed = round == 0 && passes & REUSE != 0 && self.hoist_common_pure();
                    if licm_changed || hoist_changed {
                        dead_clean = false;
                        changed = true;
                    }
                }
                if !changed {
                    break;
                }
            }
        }
        if passes & LOADS != 0 && self.coalesce_raw_loads() {
            dead_clean = false;
            if passes & DEAD != 0 {
                let eff = effects.get_or_insert_with(|| self.effects());
                if eff.len() != self.funcs.len() {
                    *eff = self.effects();
                }
                self.drop_dead_insts(eff);
                dead_clean = true;
            }
        }
        if passes & (REUSE | LOADS) == (REUSE | LOADS) && self.scalarize_wave_uniform_loads() {
            dead_clean = false;
        }
        if passes & DEAD != 0 {
            if !dead_clean {
                let eff = effects.get_or_insert_with(|| self.effects());
                if eff.len() != self.funcs.len() {
                    *eff = self.effects();
                }
                self.drop_dead_insts(eff);
            }
            self.drop_unused_functions();
            self.drop_unused_tables();
        }
    }

    /// Per function: what a call of it does.
    pub(super) fn effects(&self) -> Vec<Effect> {
        self.funcs.iter().map(effect).collect()
    }

    /// The blocks reached from the entry.
    pub(super) fn reached(&self) -> Vec<bool> {
        let mut seen = vec![false; self.blocks.len()];
        if self.blocks.is_empty() {
            return seen;
        }
        let mut stack = vec![0usize];
        seen[0] = true;
        while let Some(b) = stack.pop() {
            for &s in successors(self.blocks[b].term).iter() {
                if !seen[s] {
                    seen[s] = true;
                    stack.push(s);
                }
            }
        }
        seen
    }

    fn dominator_tree(&self) -> Tree {
        let n = self.blocks.len();
        let succs = |b: usize| successors(self.blocks[b].term);
        // Reverse postorder, as `write` lays the blocks out.
        let mut seen = vec![false; n];
        let mut post = Vec::new();
        let mut stack = vec![(0usize, 0usize)];
        seen[0] = true;
        while let Some(top) = stack.last_mut() {
            let (b, k) = *top;
            top.1 += 1;
            match succs(b).get(k) {
                Some(&s) if !seen[s] => {
                    seen[s] = true;
                    stack.push((s, 0));
                }
                Some(_) => {}
                None => {
                    post.push(b);
                    stack.pop();
                }
            }
        }
        post.reverse();
        let order = post;
        let mut number = vec![usize::MAX; n];
        for (k, &b) in order.iter().enumerate() {
            number[b] = k;
        }
        let mut preds = vec![Vec::new(); n];
        for &b in &order {
            for &s in succs(b).iter() {
                preds[s].push(b);
            }
        }
        // Immediate dominators (Cooper, Harvey and Kennedy's iteration).
        let mut idom = vec![usize::MAX; n];
        idom[0] = 0;
        let mut changed = true;
        while changed {
            changed = false;
            for &b in &order[1..] {
                let mut new = usize::MAX;
                for &p in &preds[b] {
                    if idom[p] == usize::MAX {
                        continue;
                    }
                    if new == usize::MAX {
                        new = p;
                        continue;
                    }
                    let (mut x, mut y) = (p, new);
                    while x != y {
                        while number[x] > number[y] {
                            x = idom[x];
                        }
                        while number[y] > number[x] {
                            y = idom[y];
                        }
                    }
                    new = x;
                }
                if idom[b] != new {
                    idom[b] = new;
                    changed = true;
                }
            }
        }
        let mut children = vec![Vec::new(); n];
        for &b in &order[1..] {
            children[idom[b]].push(b);
        }
        // Iterative Euler tour on the dominator tree for O(1) dominance queries.
        let mut dom_in = vec![0u32; n];
        let mut dom_out = vec![0u32; n];
        if n > 0 {
            let mut timer = 0u32;
            let mut dfs = vec![(0usize, 0usize)];
            dom_in[0] = timer;
            while let Some((u, ci)) = dfs.last_mut() {
                let u = *u;
                if *ci < children[u].len() {
                    let c = children[u][*ci];
                    *ci += 1;
                    timer += 1;
                    dom_in[c] = timer;
                    dfs.push((c, 0));
                } else {
                    dom_out[u] = timer;
                    dfs.pop();
                }
            }
        }
        Tree {
            order,
            children,
            preds,
            idom,
            dom_in,
            dom_out,
        }
    }

    /// Notes that `v` (an i1) is `holds` in the block being walked, and what
    /// follows from it for the values `v` was made of.
    fn learn(&self, repl: &[Option<V>], v: V, holds: bool, facts: &mut Facts, depth: u32) {
        let v = resolve(repl, v);
        let V::Inst(i) = v else { return };
        if (i as usize) >= facts.bits.len() {
            facts.bits.resize(i as usize + 1, 0);
        }
        if facts.bits[i as usize] != 0 {
            return;
        }
        facts.bits[i as usize] = if holds { 2 } else { 1 };
        facts.bits_undo.push(i);
        if depth == 0 {
            return;
        }
        match self.insts[i as usize].op {
            // Both terms of an `and` that holds hold; neither of an `or`
            // that does not.
            Op::Bin(Bin::And, a, b) if holds => {
                self.learn(repl, a, true, facts, depth - 1);
                self.learn(repl, b, true, facts, depth - 1);
            }
            Op::Bin(Bin::Or, a, b) if !holds => {
                self.learn(repl, a, false, facts, depth - 1);
                self.learn(repl, b, false, facts, depth - 1);
            }
            Op::Bin(Bin::Xor, a, b) => {
                let (a, b) = (resolve(repl, a), resolve(repl, b));
                let (x, k) = match (self.int_k(a), self.int_k(b)) {
                    (None, Some((1, k))) => (a, k),
                    (Some((1, k)), None) => (b, k),
                    _ => return,
                };
                self.learn(repl, x, holds != (k != 0), facts, depth - 1);
            }
            // The comparison itself and its opposite, both canonicalised so
            // flipped operands (`b > a` vs `a < b`) hit the same entry.
            Op::Cmp(p, a, b) => {
                let (a, b) = (resolve(repl, a), resolve(repl, b));
                for (key, val) in [
                    (canonical_cmp(p, a, b), holds),
                    (canonical_cmp(opposite(p), a, b), !holds),
                ] {
                    if let std::collections::hash_map::Entry::Vacant(e) =
                        facts.compares.entry(key)
                    {
                        e.insert(val);
                        facts.compares_undo.push(key);
                    }
                }
            }
            _ => {}
        }
    }

    fn int_bits(&self, ty: Ty) -> Option<u32> {
        match self.types.get(ty.0 as usize)? {
            TypeDef::Int(bits) => Some(*bits),
            _ => None,
        }
    }

    /// An integer constant's width and value (the bits of that width).
    pub(crate) fn int_k(&self, v: V) -> Option<(u32, u64)> {
        let V::Const(i) = v else { return None };
        let (ty, Const::Int(x)) = self.consts.get(i as usize)? else {
            return None;
        };
        let bits = self.int_bits(*ty)?;
        Some((bits, *x as u64 & mask(bits)))
    }

    /// The bits of a 32-bit float that is a constant, given as one or as a
    /// bitcast of an integer constant.
    pub(crate) fn float_k(&self, v: V) -> Option<f32> {
        let (v, cast) = match v {
            V::Inst(i) => match self.insts.get(i as usize)?.op {
                Op::Cast(Cast::Bitcast, x) => (x, true),
                _ => return None,
            },
            _ => (v, false),
        };
        let V::Const(i) = v else { return None };
        match &self.consts.get(i as usize)?.1 {
            Const::Float(bits) if !cast => Some(f32::from_bits(*bits)),
            Const::Int(_) if cast => {
                let (bits, x) = self.int_k(v)?;
                (bits == 32).then_some(f32::from_bits(x as u32))
            }
            _ => None,
        }
    }

    /// The constant `x` of the integer type `ty`, kept sign-extended as
    /// [`Module::i32`] and [`Module::bool`] keep theirs.
    fn k(&mut self, ty: Ty, bits: u32, x: u64) -> V {
        self.int_const(ty, signed(bits, x & mask(bits)))
    }

    /// If `v` is `xor(x, true)` or `xor(true, x)` on `i1`, returns `Some(x)`.
    fn is_bool_not(&self, v: V) -> Option<V> {
        let V::Inst(j) = v else { return None };
        let inst = &self.insts[j as usize];
        if self.int_bits(inst.ty) != Some(1) {
            return None;
        }
        let Op::Bin(Bin::Xor, a, b) = inst.op else {
            return None;
        };
        match (self.int_k(a), self.int_k(b)) {
            (None, Some((1, 1))) => Some(a),
            (Some((1, 1)), None) => Some(b),
            _ => None,
        }
    }

    /// Simplifies `xor(x, true)` for an `i1` instruction `i`: returns a direct
    /// replacement value when possible, or rewrites `self.insts[i].op` in place
    /// to an inverted comparison or `xor(x, true)`.
    fn negate_bool_in_place(&mut self, i: u32, x: V, changed: &mut bool) -> Option<V> {
        if let Some((1, k)) = self.int_k(x) {
            return Some(self.bool(k == 0));
        }
        if let Some(orig) = self.is_bool_not(x) {
            return Some(orig);
        }
        if let V::Inst(j) = x
            && let Op::Cmp(p, a, b) = self.insts[j as usize].op
            && (p <= pred::TRUE || (pred::EQ..=pred::SLE).contains(&p))
        {
            let opp = opposite(p);
            if opp == pred::FALSE {
                return Some(self.bool(false));
            }
            if opp == pred::TRUE {
                return Some(self.bool(true));
            }
            // Never emit `fcmp one` (`pred::ONE`): the AMD D3D12 driver
            // treats it as `une`.
            if opp != pred::ONE {
                self.insts[i as usize].op = Op::Cmp(opp, a, b);
                *changed = true;
                return None;
            }
        }
        let yes = self.bool(true);
        let already = matches!(
            self.insts[i as usize].op,
            Op::Bin(Bin::Xor, a, b) if (a == x && b == yes) || (a == yes && b == x)
        );
        if !already {
            self.insts[i as usize].op = Op::Bin(Bin::Xor, x, yes);
            *changed = true;
        }
        None
    }

    /// If `v` is an integer instruction of form `(x op c)` (with either operand
    /// order for commutative `op`), returns `Some((x, c))`.
    fn bin_with_const(&self, v: V, want: Bin) -> Option<(V, u64)> {
        let V::Inst(j) = v else { return None };
        let Op::Bin(op, a, b) = self.insts[j as usize].op else {
            return None;
        };
        if op != want {
            return None;
        }
        match (self.int_k(a), self.int_k(b)) {
            (None, Some((_, k))) => Some((a, k)),
            (Some((_, k)), None)
                if matches!(op, Bin::Add | Bin::Mul | Bin::And | Bin::Or | Bin::Xor) =>
            {
                Some((b, k))
            }
            _ => None,
        }
    }

    /// If `v` is a two-valued integer driven by an `i1` condition `c`, returns
    /// `(c, value_when_true, value_when_false)` masked to `bits`.
    fn two_valued_int(&self, v: V, bits: u32) -> Option<(V, u64, u64)> {
        if bits == 1 && self.int_k(v).is_none() {
            return Some((v, 1, 0));
        }
        let V::Inst(j) = v else { return None };
        match self.insts[j as usize].op {
            Op::Select(c, t, f) => {
                let (_, k1) = self.int_k(t)?;
                let (_, k2) = self.int_k(f)?;
                Some((c, k1, k2))
            }
            Op::Cast(Cast::ZExt, b) if self.int_bits(self.type_of(b)) == Some(1) => {
                Some((b, 1, 0))
            }
            Op::Cast(Cast::SExt, b) if self.int_bits(self.type_of(b)) == Some(1) => {
                Some((b, mask(bits), 0))
            }
            _ => None,
        }
    }

    /// Whether integer value `v` of `bits` width is provably non-negative (`MSB == 0`).
    fn is_non_negative_int(&self, v: V, bits: u32, depth: u32) -> bool {
        if let Some((_, k)) = self.int_k(v) {
            return bits == 0 || bits > 64 || ((k >> (bits - 1)) & 1) == 0;
        }
        let Some(depth) = depth.checked_sub(1) else {
            return false;
        };
        let V::Inst(id) = v else { return false };
        match self.insts[id as usize].op {
            Op::Bin(Bin::And, a, b) => {
                self.is_non_negative_int(a, bits, depth) || self.is_non_negative_int(b, bits, depth)
            }
            Op::Bin(Bin::LShr, _, s) => {
                self.int_k(s).is_some_and(|(_, k)| k > 0 && k < u64::from(bits))
            }
            Op::Cast(Cast::ZExt, x) => self.int_bits(self.type_of(x)).is_some_and(|sb| sb < bits),
            Op::Cast(Cast::FpToUi, _) => true,
            Op::Select(_, t, f) => {
                self.is_non_negative_int(t, bits, depth) && self.is_non_negative_int(f, bits, depth)
            }
            _ => false,
        }
    }

    /// If `v` is an instruction `Op::Bin(want, x, y)`, returns `(x, y)`.
    fn binary_operands(&self, v: V, want: Bin) -> Option<(V, V)> {
        let V::Inst(j) = v else { return None };
        let Op::Bin(op, x, y) = self.insts[j as usize].op else {
            return None;
        };
        (op == want).then_some((x, y))
    }

    /// Whether `candidate` is `xor(x, all_ones)` (exact bitwise negation of `x`).
    fn is_bitwise_not_of(&self, candidate: V, x: V, all: u64) -> bool {
        self.bin_with_const(candidate, Bin::Xor)
            .is_some_and(|(y, mask)| y == x && (mask & all) == all)
    }

    /// Simplifies absorption (`(x | y) & x -> x`), nested idempotence
    /// (`(x & y) & x -> x & y`), and complement (`x & !x -> 0` / `x | !x -> all`)
    /// for `outer in {And, Or}`.
    fn simplify_bitwise_lattice(
        &mut self,
        ty: Ty,
        bits: u32,
        all: u64,
        outer: Bin,
        a: V,
        b: V,
    ) -> Option<V> {
        let inner_other = if outer == Bin::And { Bin::Or } else { Bin::And };
        for (pair, single) in [(a, b), (b, a)] {
            if let Some((x, y)) = self.binary_operands(pair, inner_other)
                && (single == x || single == y)
            {
                return Some(single);
            }
            if let Some((x, y)) = self.binary_operands(pair, outer)
                && (single == x || single == y)
            {
                return Some(pair);
            }
            if self.is_bitwise_not_of(pair, single, all) {
                let folded = if outer == Bin::And { 0 } else { all };
                return Some(self.k(ty, bits, folded));
            }
        }
        None
    }

    /// The value instruction `i` is known to have without it, if any: a
    /// constant or an earlier value. May instead give `i` simpler operands
    /// (`changed` says so).
    fn simplify(&mut self, i: u32, changed: &mut bool) -> Option<V> {
        if let Op::Call(func, args) = &self.insts[i as usize].op {
            if (2..=4).contains(&args.len()) {
                let mut buf = [V::Const(0); 4];
                buf[..args.len()].copy_from_slice(args);
                return self.fold_pure_call(i, *func, &buf[..args.len()], changed);
            }
            return None;
        }
        let ty = self.insts[i as usize].ty;
        match self.insts[i as usize].op {
            Op::Bin(op, a, b) => {
                // Floats: `x + 0.0`, `x * 1.0` and the like are never touched.
                // Double negation `-0.0 - (-0.0 - x) -> x` and dividing by an
                // exact non-unit normal power of 2 (`fdiv(x, 2^k) -> fmul(x, 2^-k)`
                // where `2^-k` is normal) are strictly bit-exact in IEEE-754.
                if matches!(self.types[ty.0 as usize], TypeDef::Float) {
                    if op == Bin::Sub
                        && self.is_neg_zero_f32(a)
                        && let V::Inst(j) = b
                        && let Op::Bin(Bin::Sub, a2, x) = self.insts[j as usize].op
                        && self.is_neg_zero_f32(a2)
                    {
                        return Some(x);
                    }
                    if op == Bin::SDiv
                        && let Some(c) = self.float_k(b)
                        && c.is_finite()
                        && c != 0.0
                    {
                        let cbits = c.to_bits();
                        let exp = (cbits >> 23) & 0xff;
                        let exact_pow2 =
                            (cbits & 0x7f_ffff) == 0 && (2..=253).contains(&exp) && c.abs() != 1.0;
                        if exact_pow2 {
                            let recip = 1.0f32 / c;
                            if recip.is_normal() {
                                let rk = self.f32(recip.to_bits());
                                self.insts[i as usize].op = Op::Bin(Bin::Mul, a, rk);
                                *changed = true;
                            }
                        }
                    }
                    return None;
                }
                let bits = self.int_bits(ty)?;
                let (ka, kb) = (self.int_k(a).map(|k| k.1), self.int_k(b).map(|k| k.1));
                let all = mask(bits);
                if let (Some(x), Some(y)) = (ka, kb) {
                    // A shift by the width or more and a division by zero
                    // (or signed MIN / -1) have no defined result: left as they are.
                    let amount = u32::try_from(y).ok().filter(|&y| y < bits);
                    let r = match op {
                        Bin::Add => x.wrapping_add(y),
                        Bin::Sub => x.wrapping_sub(y),
                        Bin::Mul => x.wrapping_mul(y),
                        Bin::And => x & y,
                        Bin::Or => x | y,
                        Bin::Xor => x ^ y,
                        Bin::Shl => x << amount?,
                        Bin::LShr => x >> amount?,
                        Bin::AShr => (signed(bits, x) >> amount?) as u64,
                        Bin::UDiv if y != 0 => x / y,
                        Bin::SDiv
                            if y != 0
                                && !(signed(bits, y) == -1 && x == (1u64 << (bits - 1))) =>
                        {
                            (signed(bits, x) / signed(bits, y)) as u64
                        }
                        Bin::URem if y != 0 => x % y,
                        _ => return None,
                    };
                    return Some(self.k(ty, bits, r));
                }
                // Direct single-instruction identities.
                match (op, ka, kb) {
                    (
                        Bin::Add | Bin::Sub | Bin::Or | Bin::Xor | Bin::Shl | Bin::LShr | Bin::AShr,
                        _,
                        Some(0),
                    ) => return Some(a),
                    (Bin::Add | Bin::Or | Bin::Xor, Some(0), _) => return Some(b),
                    (Bin::Mul | Bin::UDiv, _, Some(1)) => return Some(a),
                    (Bin::SDiv, _, Some(1)) if bits > 1 => return Some(a),
                    (Bin::Mul, Some(1), _) => return Some(b),
                    (Bin::Mul | Bin::And, _, Some(0)) => return Some(b),
                    (Bin::Mul | Bin::And, Some(0), _) => return Some(a),
                    (Bin::URem, _, Some(1)) => return Some(self.k(ty, bits, 0)),
                    (Bin::And, _, Some(m)) if m == all => return Some(a),
                    (Bin::And, Some(m), _) if m == all => return Some(b),
                    (Bin::Or, _, Some(m)) if m == all => return Some(b),
                    (Bin::Or, Some(m), _) if m == all => return Some(a),
                    (Bin::And | Bin::Or, _, _) if a == b => return Some(a),
                    (Bin::Sub | Bin::Xor, _, _) if a == b => return Some(self.k(ty, bits, 0)),
                    _ => {}
                }
                // Algebraic, bitwise, shift-mask, and power-of-two strength reduction.
                match op {
                    Bin::Xor => {
                        if bits == 1 {
                            match (ka, kb) {
                                (None, Some(1)) => return self.negate_bool_in_place(i, a, changed),
                                (Some(1), None) => return self.negate_bool_in_place(i, b, changed),
                                _ => {}
                            }
                        }
                        let const_pair = match (ka, kb) {
                            (None, Some(c2)) => Some((a, c2)),
                            (Some(c2), None) => Some((b, c2)),
                            _ => None,
                        };
                        if let Some((other, c2)) = const_pair
                            && let Some((x, c1)) = self.bin_with_const(other, Bin::Xor)
                        {
                            let c = (c1 ^ c2) & all;
                            if c == 0 {
                                return Some(x);
                            }
                            let ck = self.k(ty, bits, c);
                            self.insts[i as usize].op = Op::Bin(Bin::Xor, x, ck);
                            *changed = true;
                            return None;
                        }
                        // `(x ^ y) ^ y => x` and symmetric forms.
                        if let V::Inst(j) = a
                            && let Op::Bin(Bin::Xor, x, y) = self.insts[j as usize].op
                        {
                            if y == b {
                                return Some(x);
                            }
                            if x == b {
                                return Some(y);
                            }
                        }
                        if let V::Inst(j) = b
                            && let Op::Bin(Bin::Xor, x, y) = self.insts[j as usize].op
                        {
                            if y == a {
                                return Some(x);
                            }
                            if x == a {
                                return Some(y);
                            }
                        }
                        None
                    }
                    Bin::Add => {
                        let const_pair = match (ka, kb) {
                            (None, Some(c2)) => Some((a, c2)),
                            (Some(c2), None) => Some((b, c2)),
                            _ => None,
                        };
                        if let Some((other, c2)) = const_pair {
                            if let Some((x, c1)) = self.bin_with_const(other, Bin::Add) {
                                let c = c1.wrapping_add(c2) & all;
                                if c == 0 {
                                    return Some(x);
                                }
                                let ck = self.k(ty, bits, c);
                                self.insts[i as usize].op = Op::Bin(Bin::Add, x, ck);
                                *changed = true;
                                return None;
                            }
                            if let Some((x, c1)) = self.bin_with_const(other, Bin::Sub) {
                                let d = c2.wrapping_sub(c1) & all;
                                if d == 0 {
                                    return Some(x);
                                }
                                let dk = self.k(ty, bits, d);
                                self.insts[i as usize].op = Op::Bin(Bin::Add, x, dk);
                                *changed = true;
                                return None;
                            }
                        }
                        // `(x - y) + y => x` and `y + (x - y) => x`.
                        if let V::Inst(j) = a
                            && let Op::Bin(Bin::Sub, x, y) = self.insts[j as usize].op
                            && y == b
                        {
                            return Some(x);
                        }
                        if let V::Inst(j) = b
                            && let Op::Bin(Bin::Sub, x, y) = self.insts[j as usize].op
                            && y == a
                        {
                            return Some(x);
                        }
                        None
                    }
                    Bin::Sub => {
                        if let Some(c2) = kb {
                            if let Some((x, c1)) = self.bin_with_const(a, Bin::Sub) {
                                let c = c1.wrapping_add(c2) & all;
                                if c == 0 {
                                    return Some(x);
                                }
                                let ck = self.k(ty, bits, c);
                                self.insts[i as usize].op = Op::Bin(Bin::Sub, x, ck);
                                *changed = true;
                                return None;
                            }
                            if let Some((x, c1)) = self.bin_with_const(a, Bin::Add) {
                                let d = c1.wrapping_sub(c2) & all;
                                if d == 0 {
                                    return Some(x);
                                }
                                let dk = self.k(ty, bits, d);
                                self.insts[i as usize].op = Op::Bin(Bin::Add, x, dk);
                                *changed = true;
                                return None;
                            }
                        }
                        // `(x + y) - y => x` and `(y + x) - y => x`.
                        if let V::Inst(j) = a
                            && let Op::Bin(Bin::Add, x, y) = self.insts[j as usize].op
                        {
                            if y == b {
                                return Some(x);
                            }
                            if x == b {
                                return Some(y);
                            }
                        }
                        // `x - (x - y) => y`.
                        if let V::Inst(j) = b
                            && let Op::Bin(Bin::Sub, x, y) = self.insts[j as usize].op
                            && x == a
                        {
                            return Some(y);
                        }
                        None
                    }
                    Bin::And => {
                        if let Some(folded) =
                            self.simplify_bitwise_lattice(ty, bits, all, Bin::And, a, b)
                        {
                            return Some(folded);
                        }
                        let const_pair = match (ka, kb) {
                            (None, Some(c2)) => Some((a, c2)),
                            (Some(c2), None) => Some((b, c2)),
                            _ => None,
                        };
                        if let Some((other, c2)) = const_pair {
                            if let Some((x, c1)) = self.bin_with_const(other, Bin::And) {
                                let c = c1 & c2;
                                if c == 0 {
                                    return Some(self.k(ty, bits, 0));
                                }
                                if c == c1 {
                                    return Some(other);
                                }
                                let ck = self.k(ty, bits, c);
                                self.insts[i as usize].op = Op::Bin(Bin::And, x, ck);
                                *changed = true;
                                return None;
                            }
                            // `and(xor(x, c1), c2) -> and(x, c2)` when `c1` flips only masked-out bits.
                            if let Some((x, c1)) = self.bin_with_const(other, Bin::Xor)
                                && (c1 & c2) == 0
                            {
                                let ck = self.k(ty, bits, c2);
                                self.insts[i as usize].op = Op::Bin(Bin::And, x, ck);
                                *changed = true;
                                return None;
                            }
                            // `and(or(x, c1), c2)` simplifies or drops constant bits outside/forced in mask.
                            if let Some((x, c1)) = self.bin_with_const(other, Bin::Or) {
                                if (c1 & c2) == c2 {
                                    return Some(self.k(ty, bits, c2));
                                }
                                if (c1 & c2) == 0 {
                                    let ck = self.k(ty, bits, c2);
                                    self.insts[i as usize].op = Op::Bin(Bin::And, x, ck);
                                    *changed = true;
                                    return None;
                                }
                            }
                            // `and(lshr(x, c1), c2)` is `lshr(x, c1)` when `c2` keeps all bits above `0`.
                            if let Some((_, c1)) = self.bin_with_const(other, Bin::LShr)
                                && c1 < u64::from(bits)
                            {
                                let top = all >> c1;
                                if (c2 & top) == top {
                                    return Some(other);
                                }
                            }
                            // `and(zext iN b, c)` drops redundant mask when `c` covers all `N` bits.
                            if let V::Inst(z) = other
                                && let Op::Cast(Cast::ZExt, src) = self.insts[z as usize].op
                                && let Some(sb) = self.int_bits(self.type_of(src))
                                && sb < bits
                            {
                                let src_mask = mask(sb);
                                if (c2 & src_mask) == src_mask {
                                    return Some(other);
                                }
                                if (c2 & src_mask) == 0 {
                                    return Some(self.k(ty, bits, 0));
                                }
                            }
                        }
                        None
                    }
                    Bin::Or => {
                        if let Some(folded) =
                            self.simplify_bitwise_lattice(ty, bits, all, Bin::Or, a, b)
                        {
                            return Some(folded);
                        }
                        let const_pair = match (ka, kb) {
                            (None, Some(c2)) => Some((a, c2)),
                            (Some(c2), None) => Some((b, c2)),
                            _ => None,
                        };
                        if let Some((other, c2)) = const_pair {
                            if let Some((x, c1)) = self.bin_with_const(other, Bin::Or) {
                                let c = (c1 | c2) & all;
                                if c == all {
                                    return Some(self.k(ty, bits, all));
                                }
                                if c == c1 {
                                    return Some(other);
                                }
                                let ck = self.k(ty, bits, c);
                                self.insts[i as usize].op = Op::Bin(Bin::Or, x, ck);
                                *changed = true;
                                return None;
                            }
                            // `or(and(x, m), c2) -> c2` when every bit allowed by `m` is already set in `c2`.
                            if let Some((_, m)) = self.bin_with_const(other, Bin::And)
                                && ((m & all) & c2) == (m & all)
                            {
                                return Some(self.k(ty, bits, c2));
                            }
                        }
                        if let Some((x1, m1)) = self.bin_with_const(a, Bin::And)
                            && let Some((x2, m2)) = self.bin_with_const(b, Bin::And)
                            && x1 == x2
                        {
                            let m = (m1 | m2) & all;
                            if m == all {
                                return Some(x1);
                            }
                            let mk = self.k(ty, bits, m);
                            self.insts[i as usize].op = Op::Bin(Bin::And, x1, mk);
                            *changed = true;
                            return None;
                        }
                        None
                    }
                    Bin::Shl | Bin::LShr | Bin::AShr => {
                        if let Some(c2) = kb
                            && c2 < u64::from(bits)
                            && let Some((x, c1)) = self.bin_with_const(a, op)
                            && c1 < u64::from(bits)
                            && let Some(sum) = c1.checked_add(c2)
                        {
                            if sum < u64::from(bits) {
                                let sk = self.k(ty, bits, sum);
                                self.insts[i as usize].op = Op::Bin(op, x, sk);
                                *changed = true;
                                return None;
                            }
                            if matches!(op, Bin::Shl | Bin::LShr) {
                                return Some(self.k(ty, bits, 0));
                            }
                            let max_s = u64::from(bits - 1);
                            if c1 == max_s {
                                return Some(a);
                            }
                            let sk = self.k(ty, bits, max_s);
                            self.insts[i as usize].op = Op::Bin(Bin::AShr, x, sk);
                            *changed = true;
                            return None;
                        }
                        if op == Bin::LShr
                            && let Some(c2) = kb
                            && c2 < u64::from(bits)
                            && let Some((x, c1)) = self.bin_with_const(a, Bin::And)
                        {
                            let shifted = (c1 & all) >> c2;
                            if shifted == 0 {
                                return Some(self.k(ty, bits, 0));
                            }
                            if shifted == (all >> c2) {
                                self.insts[i as usize].op = Op::Bin(Bin::LShr, x, b);
                                *changed = true;
                                return None;
                            }
                        }
                        None
                    }
                    Bin::Mul => {
                        let pow2 = match (ka, kb) {
                            (None, Some(c)) if c > 1 && c.is_power_of_two() => Some((a, c)),
                            (Some(c), None) if c > 1 && c.is_power_of_two() => Some((b, c)),
                            _ => None,
                        };
                        if let Some((x, c)) = pow2 {
                            let sh = self.k(ty, bits, u64::from(c.trailing_zeros()));
                            self.insts[i as usize].op = Op::Bin(Bin::Shl, x, sh);
                            *changed = true;
                        }
                        None
                    }
                    Bin::UDiv => {
                        if let Some(c) = kb
                            && c > 1
                            && c.is_power_of_two()
                        {
                            let sh = self.k(ty, bits, u64::from(c.trailing_zeros()));
                            self.insts[i as usize].op = Op::Bin(Bin::LShr, a, sh);
                            *changed = true;
                        }
                        None
                    }
                    Bin::SDiv => {
                        if let Some(c) = kb
                            && bits > 1
                            && c > 1
                            && c.is_power_of_two()
                            && self.is_non_negative_int(a, bits, 4)
                        {
                            let sh = self.k(ty, bits, u64::from(c.trailing_zeros()));
                            self.insts[i as usize].op = Op::Bin(Bin::LShr, a, sh);
                            *changed = true;
                        }
                        None
                    }
                    Bin::URem => {
                        if let Some(c) = kb
                            && c > 1
                            && c.is_power_of_two()
                        {
                            let m = self.k(ty, bits, c - 1);
                            self.insts[i as usize].op = Op::Bin(Bin::And, a, m);
                            *changed = true;
                        }
                        None
                    }
                }
            }
            Op::Cmp(p, a, b) if p <= pred::TRUE => {
                if p == pred::FALSE {
                    return Some(self.bool(false));
                }
                if p == pred::TRUE {
                    return Some(self.bool(true));
                }
                // Two float constants compare one way (`v_mul_legacy` asks
                // whether its constant factor is zero).
                let (V::Const(x), V::Const(y)) = (a, b) else {
                    return None;
                };
                let (x, y) = match (&self.consts[x as usize].1, &self.consts[y as usize].1) {
                    (Const::Float(x), Const::Float(y)) => (f32::from_bits(*x), f32::from_bits(*y)),
                    (Const::Half(x), Const::Half(y)) => (f16_to_f32(*x), f16_to_f32(*y)),
                    _ => return None,
                };
                let unordered = x.is_nan() || y.is_nan();
                // Bits 0-2 of a predicate: equal, greater, less; bit 3:
                // or unordered.
                let holds = if unordered {
                    p & 8 != 0
                } else {
                    (p & 1 != 0 && x == y) || (p & 2 != 0 && x > y) || (p & 4 != 0 && x < y)
                };
                Some(self.bool(holds))
            }
            Op::Cmp(p, a, b) => {
                if !(pred::EQ..=pred::SLE).contains(&p) {
                    return None;
                }
                let holds = |x: u64, y: u64, bits: u32| {
                    let (sx, sy) = (signed(bits, x), signed(bits, y));
                    match p {
                        pred::EQ => x == y,
                        pred::NE => x != y,
                        pred::IUGT => x > y,
                        pred::IUGE => x >= y,
                        pred::IULT => x < y,
                        pred::IULE => x <= y,
                        pred::SGT => sx > sy,
                        pred::SGE => sx >= sy,
                        pred::SLT => sx < sy,
                        _ => sx <= sy,
                    }
                };
                if let (Some((bits, x)), Some((_, y))) = (self.int_k(a), self.int_k(b)) {
                    return Some(self.bool(holds(x, y, bits)));
                }
                if a == b {
                    return Some(self.bool(holds(0, 0, 32)));
                }
                // Comparing `select(c, k1, k2)`, `zext i1 c`, `sext i1 c`, or
                // `i1` against an integer constant reduces directly to a
                // constant, `c`, or `!c`.
                let reduced = if let Some((bits, k)) = self.int_k(b)
                    && let Some((c, k1, k2)) = self.two_valued_int(a, bits)
                {
                    Some((c, holds(k1, k, bits), holds(k2, k, bits)))
                } else if let Some((bits, k)) = self.int_k(a)
                    && let Some((c, k1, k2)) = self.two_valued_int(b, bits)
                {
                    Some((c, holds(k, k1, bits), holds(k, k2, bits)))
                } else {
                    None
                };
                if let Some((c, wt, wf)) = reduced {
                    return match (wt, wf) {
                        (true, true) => Some(self.bool(true)),
                        (false, false) => Some(self.bool(false)),
                        (true, false) => Some(c),
                        (false, true) => self.negate_bool_in_place(i, c, changed),
                    };
                }
                // Bit-domain impossibilities for `(x & m)` and `(x | m)`.
                if matches!(
                    p,
                    pred::EQ | pred::NE | pred::IUGT | pred::IUGE | pred::IULT | pred::IULE
                ) {
                    let check_mask_bounds =
                        |var: V, const_side: u64, bits: u32, var_is_lhs: bool| -> Option<bool> {
                            let all = mask(bits);
                            let k = const_side & all;
                            if let Some((_, raw_m)) = self.bin_with_const(var, Bin::And) {
                                let m = raw_m & all;
                                if k > m {
                                    return Some(if var_is_lhs {
                                        matches!(p, pred::NE | pred::IULT | pred::IULE)
                                    } else {
                                        matches!(p, pred::NE | pred::IUGT | pred::IUGE)
                                    });
                                }
                                if matches!(p, pred::EQ | pred::NE) && (k & !m) != 0 {
                                    return Some(p == pred::NE);
                                }
                            }
                            if let Some((_, raw_m)) = self.bin_with_const(var, Bin::Or) {
                                let m = raw_m & all;
                                if k < m {
                                    return Some(if var_is_lhs {
                                        matches!(p, pred::NE | pred::IUGT | pred::IUGE)
                                    } else {
                                        matches!(p, pred::NE | pred::IULT | pred::IULE)
                                    });
                                }
                                if k == m && matches!(p, pred::IUGE | pred::IULT) && var_is_lhs {
                                    return Some(p == pred::IUGE);
                                }
                                if k == m && matches!(p, pred::IULE | pred::IUGT) && !var_is_lhs {
                                    return Some(p == pred::IULE);
                                }
                                if matches!(p, pred::EQ | pred::NE) && (m & !k) != 0 {
                                    return Some(p == pred::NE);
                                }
                            }
                            None
                        };
                    if let Some((bits, k)) = self.int_k(b)
                        && let Some(res) = check_mask_bounds(a, k, bits, true)
                    {
                        return Some(self.bool(res));
                    }
                    if let Some((bits, k)) = self.int_k(a)
                        && let Some(res) = check_mask_bounds(b, k, bits, false)
                    {
                        return Some(self.bool(res));
                    }
                }
                // `(x + c1) == c2`, `(x - c1) == c2`, `(x ^ c1) == c2` (and `!=`).
                if matches!(p, pred::EQ | pred::NE)
                    && let Some((var, bits, c2)) = match (self.int_k(a), self.int_k(b)) {
                        (None, Some((bits, c2))) => Some((a, bits, c2)),
                        (Some((bits, c2)), None) => Some((b, bits, c2)),
                        _ => None,
                    }
                {
                    let all = mask(bits);
                    let cmp_ty = self.type_of(var);
                    let rhs = if let Some((x, c1)) = self.bin_with_const(var, Bin::Add) {
                        Some((x, c2.wrapping_sub(c1) & all))
                    } else if let Some((x, c1)) = self.bin_with_const(var, Bin::Sub) {
                        Some((x, c2.wrapping_add(c1) & all))
                    } else if let Some((x, c1)) = self.bin_with_const(var, Bin::Xor) {
                        Some((x, (c1 ^ c2) & all))
                    } else {
                        None
                    };
                    if let Some((x, new_c)) = rhs {
                        let ck = self.k(cmp_ty, bits, new_c);
                        self.insts[i as usize].op = Op::Cmp(p, x, ck);
                        *changed = true;
                        return None;
                    }
                    // `xor(x, y) == 0` and `sub(x, y) == 0` reduce directly to `x == y` (and `!=`).
                    if c2 == 0
                        && let Some((x, y)) = self
                            .binary_operands(var, Bin::Xor)
                            .or_else(|| self.binary_operands(var, Bin::Sub))
                    {
                        if x == y {
                            return Some(self.bool(p == pred::EQ));
                        }
                        self.insts[i as usize].op = Op::Cmp(p, x, y);
                        *changed = true;
                        return None;
                    }
                }
                // `eq`/`ne` cancellation: `(x + y) == x`, `(x ^ y) == x`, `(x - y) == x` -> `y == 0`.
                if matches!(p, pred::EQ | pred::NE) {
                    let cancel_zero = [(a, b), (b, a)].into_iter().find_map(|(expr, other)| {
                        if let Some((x, y)) = self
                            .binary_operands(expr, Bin::Add)
                            .or_else(|| self.binary_operands(expr, Bin::Xor))
                        {
                            if x == other {
                                return Some(y);
                            }
                            if y == other {
                                return Some(x);
                            }
                        }
                        if let Some((x, y)) = self.binary_operands(expr, Bin::Sub)
                            && x == other
                        {
                            return Some(y);
                        }
                        None
                    });
                    if let Some(rest) = cancel_zero {
                        let rest_ty = self.type_of(rest);
                        if let Some(bits) = self.int_bits(rest_ty) {
                            let zero = self.k(rest_ty, bits, 0);
                            self.insts[i as usize].op = Op::Cmp(p, rest, zero);
                            *changed = true;
                            return None;
                        }
                    }
                }
                None
            }
            Op::Select(mut c, mut t, mut f) => {
                let mut inner = false;
                while let Some(not_c) = self.is_bool_not(c) {
                    c = not_c;
                    std::mem::swap(&mut t, &mut f);
                    inner = true;
                }
                if let Some((_, c)) = self.int_k(c) {
                    return Some(if c != 0 { t } else { f });
                }
                // Under the same condition an inner select is one of its
                // operands (two guarded writes of one register in a row).
                while let V::Inst(x) = t
                    && let Op::Select(c2, t2, _) = self.insts[x as usize].op
                    && c2 == c
                {
                    (t, inner) = (t2, true);
                }
                while let V::Inst(x) = f
                    && let Op::Select(c2, _, f2) = self.insts[x as usize].op
                    && c2 == c
                {
                    (f, inner) = (f2, true);
                }
                if t == f {
                    return Some(t);
                }
                if let V::Inst(ci) = c
                    && let Op::Cmp(p, lhs, rhs) = self.insts[ci as usize].op
                {
                    if p == pred::EQ && ((lhs == t && rhs == f) || (rhs == t && lhs == f)) {
                        return Some(f);
                    }
                    if p == pred::NE && ((lhs == t && rhs == f) || (rhs == t && lhs == f)) {
                        return Some(t);
                    }
                    if p == pred::OEQ
                        && ((lhs == t && rhs == f) || (rhs == t && lhs == f))
                        && (self.float_k(lhs).is_some_and(|k| k.is_finite() && k != 0.0)
                            || self.float_k(rhs).is_some_and(|k| k.is_finite() && k != 0.0))
                    {
                        return Some(f);
                    }
                }
                if self.int_bits(ty) == Some(1) {
                    let (kt, kf) = (self.int_k(t).map(|k| k.1), self.int_k(f).map(|k| k.1));
                    match (kt, kf) {
                        (Some(1), Some(0)) => return Some(c),
                        (Some(0), Some(1)) => return self.negate_bool_in_place(i, c, changed),
                        (Some(1), _) => {
                            if f == c {
                                return Some(c);
                            }
                            self.insts[i as usize].op = Op::Bin(Bin::Or, c, f);
                            *changed = true;
                            return None;
                        }
                        (_, Some(0)) => {
                            if t == c {
                                return Some(c);
                            }
                            self.insts[i as usize].op = Op::Bin(Bin::And, c, t);
                            *changed = true;
                            return None;
                        }
                        _ => {}
                    }
                    if t == c {
                        self.insts[i as usize].op = Op::Bin(Bin::Or, c, f);
                        *changed = true;
                        return None;
                    }
                    if f == c {
                        self.insts[i as usize].op = Op::Bin(Bin::And, c, t);
                        *changed = true;
                        return None;
                    }
                }
                if inner {
                    self.insts[i as usize].op = Op::Select(c, t, f);
                    *changed = true;
                }
                None
            }
            Op::Cast(op, x) => {
                let from = self.type_of(x);
                let through = match x {
                    V::Inst(y) => match self.insts[y as usize].op {
                        Op::Cast(op2, z) => Some((op2, z)),
                        _ => None,
                    },
                    _ => None,
                };
                match op {
                    Cast::Bitcast => {
                        if from == ty {
                            return Some(x);
                        }
                        // There and back: the bits are the same.
                        if let Some((Cast::Bitcast, z)) = through {
                            if self.type_of(z) == ty {
                                return Some(z);
                            }
                            self.insts[i as usize].op = Op::Cast(Cast::Bitcast, z);
                            *changed = true;
                            return None;
                        }
                        let is_bitcast_sel_pair = (self.int_bits(from) == Some(32)
                            && self.types[ty.0 as usize] == TypeDef::Float)
                            || (self.types[from.0 as usize] == TypeDef::Float
                                && self.int_bits(ty) == Some(32))
                            || (self.int_bits(from) == Some(16)
                                && self.types[ty.0 as usize] == TypeDef::Half)
                            || (self.types[from.0 as usize] == TypeDef::Half
                                && self.int_bits(ty) == Some(16));
                        if is_bitcast_sel_pair
                            && let V::Inst(s) = x
                            && let Op::Select(c, a, b) = self.insts[s as usize].op
                            && self.can_free_bitcast(a, from, ty)
                            && self.can_free_bitcast(b, from, ty)
                        {
                            let a2 = self.free_bitcast(a, from, ty).expect("pre-checked a");
                            let b2 = self.free_bitcast(b, from, ty).expect("pre-checked b");
                            self.insts[i as usize].op = Op::Select(c, a2, b2);
                            *changed = true;
                            return None;
                        }
                        self.const_bitcast(x, from, ty)
                    }
                    Cast::ZExt | Cast::SExt | Cast::Trunc => {
                        let to = self.int_bits(ty)?;
                        if let Some((bits, k)) = self.int_k(x) {
                            let k = if op == Cast::SExt {
                                signed(bits, k) as u64
                            } else {
                                k
                            };
                            return Some(self.k(ty, to, k));
                        }
                        // Widened and narrowed again.
                        if op == Cast::Trunc
                            && let Some((Cast::ZExt | Cast::SExt, z)) = through
                            && self.type_of(z) == ty
                        {
                            return Some(z);
                        }
                        // Pack/unpack peepholes for 16-bit half-word pairs packed in i32:
                        // 1) `Trunc(Or(lo, Shl(hi, 16)), i16)` -> `Trunc(lo, i16)`
                        // 2) `Trunc(LShr(Or(lo16, Shl(ZExt|SExt(hi16), 16)), 16), i16)` -> `hi16`
                        if op == Cast::Trunc
                            && to == 16
                            && let V::Inst(xi) = x
                        {
                            match self.insts[xi as usize].op {
                                Op::Bin(Bin::Or, a, b) => {
                                    let is_hi_shift = |v: V| {
                                        matches!(v, V::Inst(s) if matches!(self.insts[s as usize].op, Op::Bin(Bin::Shl, _, sh) if self.int_k(sh).is_some_and(|k| k.1 >= 16)))
                                    };
                                    if is_hi_shift(b) {
                                        self.insts[i as usize].op = Op::Cast(Cast::Trunc, a);
                                        *changed = true;
                                        return None;
                                    }
                                    if is_hi_shift(a) {
                                        self.insts[i as usize].op = Op::Cast(Cast::Trunc, b);
                                        *changed = true;
                                        return None;
                                    }
                                }
                                Op::Bin(Bin::LShr, src, sh)
                                    if self.int_k(sh).is_some_and(|k| k.1 == 16) =>
                                {
                                    if let V::Inst(oi) = src
                                        && let Op::Bin(Bin::Or, a, b) = self.insts[oi as usize].op
                                    {
                                        let is_lo16 = |v: V| {
                                            if let Some((_, k)) = self.int_k(v) {
                                                return (k >> 16) == 0;
                                            }
                                            let V::Inst(vi) = v else { return false };
                                            match self.insts[vi as usize].op {
                                                Op::Cast(Cast::ZExt, inner) => self
                                                    .int_bits(self.type_of(inner))
                                                    .is_some_and(|b| b <= 16),
                                                Op::Bin(Bin::And, x, y) => self
                                                    .int_k(x)
                                                    .or_else(|| self.int_k(y))
                                                    .is_some_and(|k| (k.1 >> 16) == 0),
                                                _ => false,
                                            }
                                        };
                                        let shl16_of_i16 = |v: V| -> Option<V> {
                                            let V::Inst(si) = v else { return None };
                                            let Op::Bin(Bin::Shl, val, s) =
                                                self.insts[si as usize].op
                                            else {
                                                return None;
                                            };
                                            if !self.int_k(s).is_some_and(|k| k.1 == 16) {
                                                return None;
                                            }
                                            let V::Inst(zi) = val else { return None };
                                            if let Op::Cast(Cast::ZExt | Cast::SExt, inner) =
                                                self.insts[zi as usize].op
                                                && self.type_of(inner) == ty
                                            {
                                                return Some(inner);
                                            }
                                            None
                                        };
                                        if is_lo16(a)
                                            && let Some(hi) = shl16_of_i16(b)
                                        {
                                            return Some(hi);
                                        }
                                        if is_lo16(b)
                                            && let Some(hi) = shl16_of_i16(a)
                                        {
                                            return Some(hi);
                                        }
                                    }
                                }
                                _ => {}
                            }
                        }
                        None
                    }
                    _ => None,
                }
            }
            Op::Call(..) => None,
            _ => None,
        }
    }

    fn is_neg_zero_f32(&self, v: V) -> bool {
        let V::Const(c) = v else { return false };
        matches!(
            self.consts.get(c as usize),
            Some((_, Const::Float(0x8000_0000)))
        )
    }

    /// Strictly bit-exact folds for pure DXIL unary/binary math intrinsics.
    fn fold_pure_call(
        &mut self,
        i: u32,
        func: u32,
        args: &[V],
        changed: &mut bool,
    ) -> Option<V> {
        let name = self.funcs.get(func as usize)?.name.as_str();
        let (_, code) = self.int_k(*args.first()?)?;
        let is_unary_f32 = |this: &Self, v: V, want: u64| -> Option<V> {
            let V::Inst(j) = v else { return None };
            let Op::Call(f2, ref a2) = this.insts[j as usize].op else {
                return None;
            };
            (this.funcs[f2 as usize].name == "dx.op.unary.f32"
                && a2.len() == 2
                && this.int_k(a2[0]) == Some((32, want)))
            .then_some(a2[1])
        };
        let split_binary_f32_const = |this: &Self, a: V, b: V| -> Option<(V, f32)> {
            if let Some(k) = this.float_k(b).filter(|k| k.is_finite()) {
                return Some((a, k));
            }
            this.float_k(a).filter(|k| k.is_finite()).map(|k| (b, k))
        };
        match (name, code, &args[1..]) {
            ("dx.op.unary.f32", 6, &[x]) => {
                if let Some(k) = self.float_k(x) {
                    return Some(self.f32(k.to_bits() & 0x7fff_ffff));
                }
                // `FAbs(FAbs(x)) -> FAbs(x)`, `FAbs(Saturate(x)) -> Saturate(x)`.
                if is_unary_f32(self, x, 6).is_some() || is_unary_f32(self, x, 7).is_some() {
                    return Some(x);
                }
                None
            }
            ("dx.op.unary.f32", 7, &[x]) => {
                if is_unary_f32(self, x, 7).is_some() {
                    return Some(x);
                }
                None
            }
            ("dx.op.binary.f32", 35 | 36, &[a, b]) => {
                if a == b {
                    return Some(a);
                }
                let is_fmax = code == 35;
                // Collapse nested `FMax(FMax(x, c1), c2)` or `FMin(FMin(x, c1), c2)`
                // (never collapsing mixed `+0.0` / `-0.0` constants).
                if let Some((inner, k2)) = split_binary_f32_const(self, a, b)
                    && let V::Inst(j) = inner
                    && let Op::Call(f2, ref a2) = self.insts[j as usize].op
                    && self.funcs[f2 as usize].name == "dx.op.binary.f32"
                    && a2.len() == 3
                    && self.int_k(a2[0]) == Some((32, code))
                    && let Some((x, k1)) = split_binary_f32_const(self, a2[1], a2[2])
                    && !(k1 == 0.0 && k2 == 0.0 && k1.to_bits() != k2.to_bits())
                {
                    let merged = if is_fmax { k1.max(k2) } else { k1.min(k2) };
                    let op_k = args[0];
                    let mk = self.f32(merged.to_bits());
                    self.insts[i as usize].op = Op::Call(func, vec![op_k, x, mk]);
                    *changed = true;
                }
                None
            }
            ("dx.op.binary.i32", 37..=40, &[a, b]) => {
                if a == b {
                    return Some(a);
                }
                let combine = |xa: u64, xb: u64| -> u64 {
                    let (sa, sb) = (xa as u32 as i32, xb as u32 as i32);
                    let (ua, ub) = (xa as u32, xb as u32);
                    match code {
                        37 => u64::from(sa.max(sb) as u32),
                        38 => u64::from(sa.min(sb) as u32),
                        39 => u64::from(ua.max(ub)),
                        _ => u64::from(ua.min(ub)),
                    }
                };
                if let (Some((32, xa)), Some((32, xb))) = (self.int_k(a), self.int_k(b)) {
                    let ty = self.type_of(a);
                    return Some(self.k(ty, 32, combine(xa, xb)));
                }
                let split_int = |this: &Self, lhs: V, rhs: V| -> Option<(V, u64)> {
                    if let Some((32, k)) = this.int_k(rhs) {
                        return Some((lhs, k));
                    }
                    this.int_k(lhs).map(|(_, k)| (rhs, k))
                };
                if let Some((inner, k2)) = split_int(self, a, b)
                    && let V::Inst(j) = inner
                    && let Op::Call(f2, ref a2) = self.insts[j as usize].op
                    && self.funcs[f2 as usize].name == "dx.op.binary.i32"
                    && a2.len() == 3
                    && self.int_k(a2[0]) == Some((32, code))
                    && let Some((x, k1)) = split_int(self, a2[1], a2[2])
                {
                    let ty = self.type_of(x);
                    let mk = self.k(ty, 32, combine(k1, k2));
                    let op_k = args[0];
                    self.insts[i as usize].op = Op::Call(func, vec![op_k, x, mk]);
                    *changed = true;
                }
                None
            }
            ("dx.op.tertiary.i32", 51 | 52, &[w, off, val]) => {
                let kw = self.int_k(w).map(|k| (k.1 as u32) & 31);
                let ko = self.int_k(off).map(|k| (k.1 as u32) & 31);
                let kv = self.int_k(val).map(|k| k.1 as u32);
                if kw == Some(0) {
                    return Some(self.i32(0));
                }
                if let (Some(wk), Some(ok), Some(v)) = (kw, ko, kv)
                    && wk <= 32 - ok
                {
                    let r = if code == 51 {
                        (((v << (32 - wk - ok)) as i32) >> (32 - wk)) as u32
                    } else {
                        (v << (32 - wk - ok)) >> (32 - wk)
                    };
                    return Some(self.i32(r));
                }
                None
            }
            _ => None,
        }
    }

    /// Whether `u` is an IEEE-754 `f32` bit pattern guaranteed to survive
    /// `float` `select`/`phi`/register moves without NaN canonicalization or
    /// FTZ subnormal flushing (`±0.0`, normal finites, `±Inf`; rejects all
    /// NaNs like `i32 -1` = `0xFFFF_FFFF` and all subnormals like `i32 1..`).
    fn is_bit_preserving_f32_bits(u: u32) -> bool {
        let exp = (u >> 23) & 0xff;
        let mant = u & 0x007f_ffff;
        mant == 0 || (exp != 0 && exp != 0xff)
    }

    /// True iff `u` is a 16-bit IEEE-754 binary16 bit pattern preserved across
    /// `half` `select`/`phi`/register moves without NaN canonicalization or
    /// subnormal flushing (`±0.0`, normal finites, `±Inf`).
    fn is_bit_preserving_f16_bits(u: u16) -> bool {
        let exp = (u >> 10) & 0x1f;
        let mant = u & 0x03ff;
        mant == 0 || (exp != 0 && exp != 0x1f)
    }

    /// Whether constant `v` (`from -> to`) can be bitcast without emitting an instruction.
    fn can_const_bitcast(&self, v: V, from: Ty, to: Ty) -> bool {
        let V::Const(c) = v else { return false };
        let Some(to_ty) = self.types.get(to.0 as usize) else {
            return false;
        };
        let to_float = matches!(to_ty, TypeDef::Float);
        let to_half = matches!(to_ty, TypeDef::Half);
        match self.consts.get(c as usize).map(|(_, k)| k) {
            Some(Const::Int(bits))
                if to_float
                    && self.int_bits(from) == Some(32)
                    && Self::is_bit_preserving_f32_bits(*bits as u32) =>
            {
                true
            }
            Some(Const::Int(bits))
                if to_half
                    && self.int_bits(from) == Some(16)
                    && Self::is_bit_preserving_f16_bits(*bits as u16) =>
            {
                true
            }
            Some(Const::Float(_)) if self.int_bits(to) == Some(32) => true,
            Some(Const::Half(_)) if self.int_bits(to) == Some(16) => true,
            Some(Const::Undef) => true,
            _ => false,
        }
    }

    /// Whether `v` (`from -> to`) can be reinterpreted without emitting a bitcast instruction.
    fn can_free_bitcast(&self, v: V, from: Ty, to: Ty) -> bool {
        if let V::Inst(j) = v
            && let Op::Cast(Cast::Bitcast, z) = self.insts[j as usize].op
            && self.type_of(z) == to
        {
            return true;
        }
        self.can_const_bitcast(v, from, to)
    }

    /// Constant bitcast `from -> to` without emitting an instruction.
    fn const_bitcast(&mut self, v: V, from: Ty, to: Ty) -> Option<V> {
        let V::Const(c) = v else { return None };
        let to_float = matches!(self.types[to.0 as usize], TypeDef::Float);
        let to_half = matches!(self.types[to.0 as usize], TypeDef::Half);
        match self.consts[c as usize].1 {
            Const::Int(bits)
                if to_float
                    && self.int_bits(from) == Some(32)
                    && Self::is_bit_preserving_f32_bits(bits as u32) =>
            {
                Some(self.f32(bits as u32))
            }
            Const::Int(bits)
                if to_half
                    && self.int_bits(from) == Some(16)
                    && Self::is_bit_preserving_f16_bits(bits as u16) =>
            {
                Some(self.f16(bits as u16))
            }
            Const::Float(bits) if self.int_bits(to) == Some(32) => {
                Some(self.int_const(to, i64::from(bits as i32)))
            }
            Const::Half(bits) if self.int_bits(to) == Some(16) => Some(self.i16(bits)),
            Const::Undef => Some(self.undef(to)),
            _ => None,
        }
    }

    /// Reinterprets `v` (`from -> to`) for free when `v` is an inverse bitcast
    /// from `to` or a bitcastable constant.
    fn free_bitcast(&mut self, v: V, from: Ty, to: Ty) -> Option<V> {
        if let V::Inst(j) = v
            && let Op::Cast(Cast::Bitcast, z) = self.insts[j as usize].op
            && self.type_of(z) == to
        {
            return Some(z);
        }
        self.const_bitcast(v, from, to)
    }

    /// Whether `ty` is an indivisible scalar leaf (never a struct/array aggregate).
    fn is_scalar_ty(&self, ty: Ty) -> bool {
        matches!(
            self.types[ty.0 as usize],
            TypeDef::Int(_) | TypeDef::Float | TypeDef::Half | TypeDef::Double | TypeDef::Ptr(..)
        )
    }

    /// Traces pointer `v` through arbitrarily deep GEP chains to its root
    /// global and canonical, provably in-bounds, non-overlapping scalar-leaf
    /// path (or [`PtrPath::Dynamic`] for any dynamic, out-of-bounds, negative,
    /// aggregate, or non-canonical pointer).
    fn trace_ptr(&self, mut v: V, escaped: &[bool]) -> (PtrRoot, PtrPath) {
        let mut hops: Vec<(Ty, Ty, Vec<V>)> = Vec::new();
        for _ in 0..=self.insts.len() {
            match v {
                V::Global(g) => {
                    let global = &self.globals[g as usize];
                    let root = if global.init.is_some() {
                        PtrRoot::ConstGlobal(g)
                    } else if escaped.get(g as usize).copied().unwrap_or(true) {
                        PtrRoot::Unknown
                    } else if global.space == 0 {
                        PtrRoot::PrivateGlobal(g)
                    } else if global.space == 3 {
                        PtrRoot::SharedGlobal(g)
                    } else {
                        PtrRoot::Unknown
                    };
                    let mut cur_ty = global.ty;
                    let g_space = global.space;
                    let mut path: Vec<u64> = Vec::new();
                    let mut parent_array_len: Option<u32> = None;
                    for (gep_ty, res_ty, idx) in hops.into_iter().rev() {
                        if gep_ty != cur_ty || idx.is_empty() {
                            return (root, PtrPath::Dynamic);
                        }
                        let mut consts = Vec::with_capacity(idx.len());
                        for ix in idx {
                            let Some((bits, k)) = self.int_k(ix) else {
                                return (root, PtrPath::Dynamic);
                            };
                            if bits == 0 {
                                return (root, PtrPath::Dynamic);
                            }
                            consts.push(signed(bits, k));
                        }
                        let s0 = consts[0];
                        if s0 != 0 {
                            let (Some(len), Some(last)) = (parent_array_len, path.last_mut())
                            else {
                                return (root, PtrPath::Dynamic);
                            };
                            let next = i128::from(*last) + i128::from(s0);
                            if next < 0 || next >= i128::from(len) {
                                return (root, PtrPath::Dynamic);
                            }
                            *last = next as u64;
                        }
                        for &s in &consts[1..] {
                            if s < 0 {
                                return (root, PtrPath::Dynamic);
                            }
                            match &self.types[cur_ty.0 as usize] {
                                TypeDef::Array(len, elem) if (s as u64) < u64::from(*len) => {
                                    path.push(s as u64);
                                    parent_array_len = Some(*len);
                                    cur_ty = *elem;
                                }
                                TypeDef::Struct(_, fields) if (s as u64) < fields.len() as u64 => {
                                    path.push(s as u64);
                                    parent_array_len = None;
                                    cur_ty = fields[s as usize];
                                }
                                _ => return (root, PtrPath::Dynamic),
                            }
                        }
                        if !matches!(
                            self.types[res_ty.0 as usize],
                            TypeDef::Ptr(pt, sp) if pt == cur_ty && sp == g_space
                        ) {
                            return (root, PtrPath::Dynamic);
                        }
                    }
                    if !self.is_scalar_ty(cur_ty) {
                        return (root, PtrPath::Dynamic);
                    }
                    return (root, PtrPath::Const(cur_ty, path));
                }
                V::Inst(id) => {
                    let inst = &self.insts[id as usize];
                    let Op::Gep(gep_ty, base, idx) = &inst.op else {
                        return (PtrRoot::Unknown, PtrPath::Dynamic);
                    };
                    hops.push((*gep_ty, inst.ty, idx.clone()));
                    v = *base;
                }
                _ => return (PtrRoot::Unknown, PtrPath::Dynamic),
            }
        }
        (PtrRoot::Unknown, PtrPath::Dynamic)
    }

    /// Per global: whether its address (or any GEP derived from it) escapes
    /// beyond direct `Gep`/`Load`/`Store`/`AtomicRmw`/`CmpXchg` pointer slots.
    fn escaped_globals(&self, order: &[usize]) -> Vec<bool> {
        let mut escaped = vec![false; self.globals.len()];
        if escaped.is_empty() {
            return escaped;
        }
        let mut gep_root: Vec<Option<u32>> = vec![None; self.insts.len()];
        let root_of = |gep_root: &[Option<u32>], v: V| match v {
            V::Global(g) => Some(g),
            V::Inst(i) => gep_root[i as usize],
            _ => None,
        };
        // Collect GEP roots in RPO order (bases dominate derived GEPs).
        for &b in order {
            for &i in &self.blocks[b].body {
                if let Op::Gep(_, base, _) = self.insts[i as usize].op {
                    gep_root[i as usize] = root_of(&gep_root, base);
                }
            }
        }
        let mark = |escaped: &mut [bool], gep_root: &[Option<u32>], v: V| {
            if let Some(g) = root_of(gep_root, v) {
                escaped[g as usize] = true;
            }
        };
        for &b in order {
            for &i in self.blocks[b].phis.iter().chain(&self.blocks[b].body) {
                match &self.insts[i as usize].op {
                    Op::Gep(_, _, idx) => {
                        for &ix in idx {
                            mark(&mut escaped, &gep_root, ix);
                        }
                    }
                    Op::Load(_) => {}
                    Op::Store(_, val) | Op::AtomicRmw(_, _, val) => {
                        mark(&mut escaped, &gep_root, *val);
                    }
                    Op::CmpXchg(_, exp, new) => {
                        mark(&mut escaped, &gep_root, *exp);
                        mark(&mut escaped, &gep_root, *new);
                    }
                    other => {
                        for_each_operand(other, |v| mark(&mut escaped, &gep_root, v));
                    }
                }
            }
        }
        escaped
    }

    /// Whether `p` is a provably in-bounds constant pointer to a scalar of
    /// type `val_ty` inside an immutable constant global (safe to load
    /// speculatively during LICM).
    fn is_in_bounds_const_global_ptr(&self, p: V, val_ty: Ty) -> bool {
        matches!(
            self.trace_ptr(p, &[]),
            (PtrRoot::ConstGlobal(_), PtrPath::Const(leaf_ty, _)) if leaf_ty == val_ty
        )
    }

    /// What kind of instruction `i` is for merging.
    pub(super) fn class(&self, effects: &[Effect], i: u32) -> Effect {
        match &self.insts[i as usize].op {
            Op::Bin(..)
            | Op::Cast(..)
            | Op::Cmp(..)
            | Op::Select(..)
            | Op::Extract(..)
            | Op::Gep(..) => Effect::Pure,
            Op::Load(p) => {
                // A constant table reads the same whatever is stored (walk
                // arbitrarily deep GEP chains).
                let mut cur = *p;
                for _ in 0..=self.insts.len() {
                    match cur {
                        V::Global(g) if self.globals[g as usize].init.is_some() => {
                            return Effect::Pure;
                        }
                        V::Inst(g) => match &self.insts[g as usize].op {
                            Op::Gep(_, base, _) => cur = *base,
                            _ => break,
                        },
                        _ => break,
                    }
                }
                Effect::Reads
            }
            Op::Store(..) | Op::AtomicRmw(..) | Op::CmpXchg(..) => Effect::Writes,
            Op::Phi(_) => Effect::Lanes,
            Op::Call(f, _) => effects[*f as usize],
        }
    }

    /// Whether the program holds a store to a buffer or an atomic (texture
    /// stores change no buffer).
    fn stores_to_buffers(&self) -> bool {
        let is_store: Vec<bool> = self
            .funcs
            .iter()
            .map(|f| {
                let name = f.name.strip_prefix("dx.op.").unwrap_or(&f.name);
                name.starts_with("bufferStore")
                    || name.starts_with("rawBufferStore")
                    || name.starts_with("atomic")
            })
            .collect();
        if !is_store.iter().any(|&s| s) {
            return false;
        }
        self.blocks.iter().flat_map(|blk| &blk.body).any(|&i| {
            matches!(self.insts[i as usize].op, Op::Call(f, _) if is_store[f as usize])
        })
    }

    fn fixed_funcs(&self) -> FixedFuncs {
        let mut buf_load = Vec::with_capacity(self.funcs.len());
        let mut annotate = None;
        let mut binding = None;
        for (idx, f) in self.funcs.iter().enumerate() {
            let name = f.name.as_str();
            let short = name.strip_prefix("dx.op.").unwrap_or(name);
            buf_load.push(short.starts_with("rawBufferLoad") || short.starts_with("bufferLoad"));
            if name == "dx.op.annotateHandle" {
                annotate = Some(idx as u32);
            } else if name == "dx.op.createHandleFromBinding" {
                binding = Some(idx as u32);
            }
        }
        FixedFuncs { buf_load, annotate, binding }
    }

    /// [`FIXED`]: whether `i` reads a buffer the program cannot change:
    /// any buffer read where the program stores to none (`every`), else a
    /// read of one of the host's own tables (`SLOT_TABLES`/`SLOT_SHIFTS`/
    /// `SLOT_STRIDES`), which no view of the title's lies in.
    fn fixed_read_with(&self, i: u32, every: bool, ff: &FixedFuncs) -> bool {
        let call = |v: V, expected_fn: Option<u32>| -> Option<&[V]> {
            let target = expected_fn?;
            let V::Inst(a) = v else { return None };
            let Op::Call(f, args) = &self.insts[a as usize].op else {
                return None;
            };
            (*f == target).then_some(&args[..])
        };
        let Op::Call(f, args) = &self.insts[i as usize].op else {
            return false;
        };
        if !ff.buf_load[*f as usize] {
            return false;
        }
        if every {
            return true;
        }
        // The handle's binding: (first, last, space, class), class 0 an SRV.
        let binding = || -> Option<bool> {
            let annotated = call(*args.get(1)?, ff.annotate)?;
            let made = call(*annotated.get(1)?, ff.binding)?;
            let V::Const(bind) = *made.get(1)? else {
                return None;
            };
            let Const::Aggregate(fields) = &self.consts[bind as usize].1 else {
                return None;
            };
            let field = |n: usize| match self.consts[*fields.get(n)? as usize].1 {
                Const::Int(x) => Some(x as u64 & 0xffff_ffff),
                _ => None,
            };
            let tables = [SLOT_TABLES, SLOT_SHIFTS, SLOT_STRIDES].map(u64::from);
            Some(
                tables.contains(&field(0)?)
                    && field(2)? == u64::from(ROOT_CBV_SPACE)
                    && field(3)? == 0,
            )
        };
        binding().unwrap_or(false)
    }

    fn fixed_read(&self, i: u32, every: bool) -> bool {
        let ff = self.fixed_funcs();
        self.fixed_read_with(i, every, &ff)
    }

    /// Per-block `(first_res_write_pos, reached_from_res_write)` in `O(V + E)`:
    /// `first_res_write_pos[b]` is the body index of the first UAV store/atomic,
    /// `WriteKind::All` call, or UAV-touching `dx.op.barrier` in block `b`
    /// (`usize::MAX` if none); `reached_from_res_write[b]` is `true` iff some
    /// path from a block with a resource write reaches `b`.
    fn res_write_reach(&self, effects: &[Effect], order: &[usize]) -> (Vec<usize>, Vec<bool>) {
        let n = self.blocks.len();
        let mut first_pos = vec![usize::MAX; n];
        for &b in order {
            for (pos, &id) in self.blocks[b].body.iter().enumerate() {
                if let Op::Call(f, args) = &self.insts[id as usize].op
                    && effects[*f as usize] == Effect::Writes
                {
                    let writes_res = match write_kind(&self.funcs[*f as usize]) {
                        WriteKind::ResourceMemory | WriteKind::All => true,
                        WriteKind::Barrier => {
                            let mode = if args.len() == 2
                                && self.int_k(args[0]).is_some_and(|(_, op)| op == 80)
                            {
                                self.int_k(args[1]).map(|(_, m)| m)
                            } else {
                                None
                            };
                            mode.is_none_or(|m| m & (1 | 2 | 4) != 0)
                        }
                        WriteKind::OutputOnly => false,
                    };
                    if writes_res {
                        first_pos[b] = pos;
                        break;
                    }
                }
            }
        }
        let mut reached = vec![false; n];
        let mut stack = Vec::new();
        for &b in order {
            if first_pos[b] != usize::MAX {
                for &s in successors(self.blocks[b].term).iter() {
                    if !reached[s] {
                        reached[s] = true;
                        stack.push(s);
                    }
                }
            }
        }
        while let Some(u) = stack.pop() {
            for &s in successors(self.blocks[u].term).iter() {
                if !reached[s] {
                    reached[s] = true;
                    stack.push(s);
                }
            }
        }
        (first_pos, reached)
    }

    /// Per-block `true` iff block `b` contains a `dx.op.discard` or is reachable
    /// from any block containing `dx.op.discard` (`O(V + E)`).
    fn may_follow_discard(&self, order: &[usize]) -> Vec<bool> {
        let n = self.blocks.len();
        let mut may = vec![false; n];
        let mut stack = Vec::new();
        for &b in order {
            let has = self.blocks[b].body.iter().any(|&id| {
                matches!(self.insts[id as usize].op, Op::Call(f, _) if self.funcs[f as usize].name == "dx.op.discard")
            });
            if has {
                may[b] = true;
                stack.push(b);
            }
        }
        while let Some(u) = stack.pop() {
            for &s in successors(self.blocks[u].term).iter() {
                if !may[s] {
                    may[s] = true;
                    stack.push(s);
                }
            }
        }
        may
    }

    fn key(&self, i: u32) -> Option<Key> {
        let inst = &self.insts[i as usize];
        Some(match &inst.op {
            Op::Bin(op, a, b) => {
                // Integer sums, products and bit operations whichever way
                // round; float ones as written (which NaN an operation of
                // two NaNs gives is the hardware's choice by operand).
                let commutes = matches!(op, Bin::Add | Bin::Mul | Bin::And | Bin::Or | Bin::Xor)
                    && self.int_bits(inst.ty).is_some();
                let (a, b) = if commutes && b < a {
                    (*b, *a)
                } else {
                    (*a, *b)
                };
                Key::Bin(*op as u8, a, b)
            }
            Op::Cast(op, v) => Key::Cast(*op as u8, inst.ty, *v),
            Op::Cmp(p, a, b) => {
                let (cp, ca, cb) = canonical_cmp(*p, *a, *b);
                Key::Cmp(cp, ca, cb)
            }
            Op::Select(c, t, f) => Key::Select(*c, *t, *f),
            Op::Extract(a, n) => Key::Extract(*a, *n),
            Op::Call(f, args) => {
                if self.funcs[*f as usize].name == "dx.op.binary.i32"
                    && args.len() == 3
                    && matches!(self.int_k(args[0]), Some((32, 37..=40)))
                {
                    Key::Call(*f, vec![args[0], args[1].min(args[2]), args[1].max(args[2])])
                } else {
                    Key::Call(*f, args.clone())
                }
            }
            Op::Gep(ty, p, idx) => Key::Gep(*ty, *p, idx.clone()),
            Op::Load(p) => Key::Load(*p),
            _ => return None,
        })
    }

    /// [`FOLD`], [`REUSE`], [`FACTS`], [`LOADS`], [`FIXED`] and [`BARRIERS`]:
    /// one walk over the dominator tree. Returns whether anything changed.
    fn merge(&mut self, passes: u32, effects: &[Effect]) -> bool {
        if self.blocks.is_empty() {
            return false;
        }
        let tree = self.dominator_tree();
        let escaped = self.escaped_globals(&tree.order);
        let ff = self.fixed_funcs();
        let fixed = (passes & FIXED != 0).then(|| !self.stores_to_buffers());
        let mut repl: Vec<Option<V>> = vec![None; self.insts.len()];
        let mut changed = false;
        // Joins of one value: until none is left (one gone can leave
        // another with one value).
        if passes & FOLD != 0 {
            let mut again = true;
            while again {
                again = false;
                for &b in &tree.order {
                    for &p in &self.blocks[b].phis {
                        if repl[p as usize].is_some() {
                            continue;
                        }
                        let Op::Phi(incoming) = &self.insts[p as usize].op else {
                            continue;
                        };
                        let mut one = None;
                        let mut same = true;
                        for &(v, _) in incoming {
                            let v = resolve(&repl, v);
                            if v == V::Inst(p) {
                                continue;
                            }
                            match one {
                                None => one = Some(v),
                                Some(o) if o == v => {}
                                Some(_) => same = false,
                            }
                        }
                        if let (true, Some(v)) = (same, one) {
                            repl[p as usize] = Some(v);
                            again = true;
                            changed = true;
                        }
                    }
                }
            }
        }
        // The values every path to the block being walked has computed
        // (those of the blocks above it in the tree, and its own so far).
        let mut known = InstSet::default();
        let mut known_undo: Vec<(u64, u32)> = Vec::new();
        // Dominator-scoped read-only SRV loads along paths with zero prior
        // UAV stores/atomics/UAV-barriers (`!reached_from_res_write[b]`).
        let (_, reached_from_res_write) = self.res_write_reach(effects, &tree.order);
        let mut srv_known = InstSet::default();
        let mut srv_undo: Vec<(u64, u32)> = Vec::new();
        // Per-block resource memory reads (`dx.op.*` with `Effect::Reads`).
        let mut read_mem: FxHashMap<Key, V> = FxHashMap::default();
        // Per-block wave/quad lane ops (`Effect::Lanes`).
        let mut read_lanes = InstSet::default();
        // Per-block shared memory (LDS, space 3) tracked values.
        let mut shared_const: FxHashMap<(u32, Vec<u64>), V> = FxHashMap::default();
        let mut shared_dyn: FxHashMap<(u32, V, Ty), V> = FxHashMap::default();
        // Per-block escaped/unknown pointer loads.
        let mut unknown_loads: FxHashMap<V, V> = FxHashMap::default();
        // Per-block un-observed local/shared stores eligible for overwritten DSE.
        let mut pending_const_stores: FxHashMap<(u32, Vec<u64>), usize> = FxHashMap::default();
        let mut pending_dyn_stores: FxHashMap<(u32, V, Ty), usize> = FxHashMap::default();
        // Exit state of non-escaping thread-private globals and un-aliased
        // resource reads for single-pred children and bounded forward joins.
        const MAX_JOIN_PREDS: usize = 8;
        const MAX_CROSS_BLOCK_SLOTS: usize = 64;
        let mut rpo_pos = vec![usize::MAX; self.blocks.len()];
        for (pos, &blk_id) in tree.order.iter().enumerate() {
            rpo_pos[blk_id] = pos;
        }
        let mut forward_join = vec![false; self.blocks.len()];
        let mut join_refs = vec![0u32; self.blocks.len()];
        for &blk_id in &tree.order {
            let ps = &tree.preds[blk_id];
            if ps.len() >= 2
                && ps.len() <= MAX_JOIN_PREDS
                && ps.iter().all(|&p| rpo_pos[p] < rpo_pos[blk_id])
            {
                forward_join[blk_id] = true;
                for &p in ps {
                    join_refs[p] += 1;
                }
            }
        }
        let mut left_block = vec![false; self.blocks.len()];
        let mut exit_private: Vec<Option<PrivateVals>> = vec![None; self.blocks.len()];
        let mut exit_read_mem: Vec<Option<FxHashMap<Key, V>>> = vec![None; self.blocks.len()];
        let mut facts = Facts::new(self.insts.len());
        let mut joins: FxHashMap<Vec<(usize, V)>, V> = FxHashMap::default();
        let (yes, no) = (self.bool(true), self.bool(false));
        enum Step {
            Enter(usize),
            Leave(usize, usize, usize, usize, usize),
        }
        let mut steps = vec![Step::Enter(0)];
        while let Some(step) = steps.pop() {
            let b = match step {
                Step::Enter(b) => b,
                Step::Leave(b, known_mark, srv_mark, bits_mark, cmp_mark) => {
                    for (hash, idx) in known_undo.drain(known_mark..) {
                        known.remove(hash, idx);
                    }
                    for (hash, idx) in srv_undo.drain(srv_mark..) {
                        srv_known.remove(hash, idx);
                    }
                    for idx in facts.bits_undo.drain(bits_mark..) {
                        facts.bits[idx as usize] = 0;
                    }
                    for k in facts.compares_undo.drain(cmp_mark..) {
                        facts.compares.remove(&k);
                    }
                    left_block[b] = true;
                    if join_refs[b] == 0 {
                        exit_private[b] = None;
                        exit_read_mem[b] = None;
                    }
                    continue;
                }
            };
            let known_mark = known_undo.len();
            let srv_mark = srv_undo.len();
            let bits_mark = facts.bits_undo.len();
            let cmp_mark = facts.compares_undo.len();
            let mut saw_res_write = false;
            // Reached from one block alone, by one side of its branch: the
            // condition is that side's, here and in every block below.
            if passes & FACTS != 0
                && let [p] = tree.preds[b][..]
                && let Some(Term::CondBr(c, t, f)) = self.blocks[p].term
                && t != f
            {
                self.learn(&repl, c, b == t, &mut facts, 8);
            }
            let has_bits = !facts.bits_undo.is_empty();
            let known_bit = |facts_bits: &[u8], v: V| match v {
                V::Inst(idx) => match facts_bits.get(idx as usize).copied().unwrap_or(0) {
                    2 => yes,
                    1 => no,
                    _ => v,
                },
                _ => v,
            };
            read_mem.clear();
            read_lanes.clear();
            shared_const.clear();
            shared_dyn.clear();
            unknown_loads.clear();
            pending_const_stores.clear();
            pending_dyn_stores.clear();
            let mut priv_vals = PrivateVals::default();
            let mut join_phi_const: HashMap<(u32, Vec<u64>), (V, V)> = HashMap::new();
            let mut join_preds: Option<(usize, usize)> = None;
            if passes & LOADS != 0 {
                if let [p] = tree.preds[b][..] {
                    if let Some(prev) = &exit_read_mem[p] {
                        read_mem.clone_from(prev);
                    }
                    if let Some(prev_priv) = &exit_private[p] {
                        priv_vals = prev_priv.clone();
                    }
                } else if forward_join[b] {
                    let ps = &tree.preds[b];
                    if ps.iter().all(|&p| exit_read_mem[p].is_some()) {
                        let first = exit_read_mem[ps[0]].as_ref().expect("checked above");
                        for (k, &v) in first.iter().take(MAX_CROSS_BLOCK_SLOTS) {
                            if ps[1..].iter().all(|&p| {
                                exit_read_mem[p]
                                    .as_ref()
                                    .is_some_and(|m| m.get(k) == Some(&v))
                            }) {
                                read_mem.insert(k.clone(), v);
                            }
                        }
                    }
                    if ps.iter().all(|&p| exit_private[p].is_some()) {
                        let first = exit_private[ps[0]].as_ref().expect("checked above");
                        for (slot, &v) in first.const_vals.iter().take(MAX_CROSS_BLOCK_SLOTS) {
                            if ps[1..].iter().all(|&p| {
                                exit_private[p]
                                    .as_ref()
                                    .is_some_and(|m| m.const_vals.get(slot) == Some(&v))
                            }) {
                                priv_vals.const_vals.insert(slot.clone(), v);
                            } else if ps.len() == 2
                                && ps[0] != ps[1]
                                && join_phi_const.len() < MAX_CROSS_BLOCK_SLOTS
                                && let Some(&v1) = exit_private[ps[1]]
                                    .as_ref()
                                    .and_then(|m| m.const_vals.get(slot))
                            {
                                let rv0 = resolve(&repl, v);
                                let rv1 = resolve(&repl, v1);
                                let t0 = self.type_of(rv0);
                                if rv0 != rv1
                                    && t0 == self.type_of(rv1)
                                    && matches!(
                                        self.types[t0.0 as usize],
                                        TypeDef::Int(_) | TypeDef::Float | TypeDef::Double
                                    )
                                {
                                    join_phi_const.insert(slot.clone(), (rv0, rv1));
                                }
                            }
                        }
                        if ps.len() == 2 && ps[0] != ps[1] && !join_phi_const.is_empty() {
                            join_preds = Some((ps[0], ps[1]));
                        }
                        for (slot, &v) in first.dyn_vals.iter().take(MAX_CROSS_BLOCK_SLOTS) {
                            if ps[1..].iter().all(|&p| {
                                exit_private[p]
                                    .as_ref()
                                    .is_some_and(|m| m.dyn_vals.get(slot) == Some(&v))
                            }) {
                                priv_vals.dyn_vals.insert(slot.clone(), v);
                            }
                        }
                    }
                    for &p in ps {
                        join_refs[p] = join_refs[p].saturating_sub(1);
                        if join_refs[p] == 0 && left_block[p] {
                            exit_private[p] = None;
                            exit_read_mem[p] = None;
                        }
                    }
                }
            }
            let mut barriers = BarrierState::default();
            let mut dropped_kept = false;
            // Two joins of the same values from the same blocks are one.
            if passes & REUSE != 0 && self.blocks[b].phis.len() > 1 {
                joins.clear();
                for &p in &self.blocks[b].phis {
                    if repl[p as usize].is_some() {
                        continue;
                    }
                    let ty = self.insts[p as usize].ty;
                    let Op::Phi(incoming) = &self.insts[p as usize].op else {
                        continue;
                    };
                    let mut key: Vec<(usize, V)> = Vec::with_capacity(incoming.len() + 1);
                    for &(v, from) in incoming {
                        key.push((from, resolve(&repl, v)));
                    }
                    key.sort_unstable();
                    // The type too: an undefined value of one type is not
                    // that of another.
                    key.push((ty.0 as usize, V::Global(u32::MAX)));
                    match joins.get(&key) {
                        Some(&first) => {
                            repl[p as usize] = Some(first);
                            changed = true;
                        }
                        None => {
                            joins.insert(key, V::Inst(p));
                        }
                    }
                }
            }
            let body = std::mem::take(&mut self.blocks[b].body);
            let mut kept = Vec::with_capacity(body.len());
            for i in body {
                map_operands(&mut self.insts[i as usize].op, |v| {
                    let v = resolve(&repl, v);
                    if !has_bits {
                        return v;
                    }
                    let bit = known_bit(&facts.bits, v);
                    changed |= bit != v;
                    bit
                });
                if passes & FACTS != 0
                    && !facts.compares.is_empty()
                    && let Op::Cmp(p, x, y) = self.insts[i as usize].op
                    && let Some(&holds) = facts.compares.get(&canonical_cmp(p, x, y))
                {
                    repl[i as usize] = Some(if holds { yes } else { no });
                    changed = true;
                    continue;
                }
                if passes & FOLD != 0
                    && let Some(v) = self.simplify(i, &mut changed)
                {
                    repl[i as usize] = Some(v);
                    changed = true;
                    continue;
                }
                if passes & FOLD != 0 && passes & REUSE != 0 {
                    let mut folded_sel = false;
                    while let Op::Select(c1, t, f) = self.insts[i as usize].op {
                        if let V::Inst(x) = t
                            && let Op::Select(c2, t2, f2) = self.insts[x as usize].op
                            && c1 != c2
                            && f2 == f
                            && let Some(both) = known.lookup_commuting_int_bin(
                                &self.insts,
                                &self.types,
                                Bin::And,
                                c1,
                                c2,
                            )
                        {
                            self.insts[i as usize].op = Op::Select(both, t2, f);
                            changed = true;
                            folded_sel = true;
                            continue;
                        }
                        if let V::Inst(x) = f
                            && let Op::Select(c2, t2, f2) = self.insts[x as usize].op
                            && c1 != c2
                            && t2 == t
                            && let Some(either) = known.lookup_commuting_int_bin(
                                &self.insts,
                                &self.types,
                                Bin::Or,
                                c1,
                                c2,
                            )
                        {
                            self.insts[i as usize].op = Op::Select(either, t, f2);
                            changed = true;
                            folded_sel = true;
                            continue;
                        }
                        break;
                    }
                    if folded_sel
                        && let Some(v) = self.simplify(i, &mut changed)
                    {
                        repl[i as usize] = Some(v);
                        changed = true;
                        continue;
                    }
                }
                if passes & FACTS != 0
                    && !facts.compares.is_empty()
                    && let Op::Cmp(p, x, y) = self.insts[i as usize].op
                    && let Some(&holds) = facts.compares.get(&canonical_cmp(p, x, y))
                {
                    repl[i as usize] = Some(if holds { yes } else { no });
                    changed = true;
                    continue;
                }
                let class = self.class(effects, i);
                let unchanging = match class {
                    Effect::Pure => passes & REUSE != 0,
                    Effect::Reads => fixed.is_some_and(|every| self.fixed_read_with(i, every, &ff)),
                    _ => false,
                };
                if unchanging {
                    match known.get_or_insert(&self.insts, &self.types, &self.funcs, &self.consts, i)
                    {
                        Lookup::Hit(first) => {
                            repl[i as usize] = Some(first);
                            changed = true;
                            continue;
                        }
                        Lookup::Inserted(hash) => known_undo.push((hash, i)),
                        Lookup::Unkeyable => {}
                    }
                }
                match self.insts[i as usize].op.clone() {
                    Op::Load(_) if class == Effect::Pure => {
                        barriers.on_load(PtrRoot::ConstGlobal(0));
                    }
                    Op::Load(ptr) => {
                        if passes & (LOADS | BARRIERS) != 0 {
                            let val_ty = self.insts[i as usize].ty;
                            let (root, raw_path) = self.trace_ptr(ptr, &escaped);
                            if passes & LOADS != 0 {
                                let path = match raw_path {
                                    PtrPath::Const(leaf_ty, cp) if leaf_ty == val_ty => {
                                        PtrPath::Const(leaf_ty, cp)
                                    }
                                    _ => PtrPath::Dynamic,
                                };
                                match root {
                                    PtrRoot::PrivateGlobal(g) => {
                                        let hit = match &path {
                                            PtrPath::Const(_, cp) => {
                                                priv_vals.const_vals.get(&(g, cp.clone())).copied()
                                            }
                                            PtrPath::Dynamic => {
                                                priv_vals.dyn_vals.get(&(g, ptr, val_ty)).copied()
                                            }
                                        };
                                        if let Some(v) = hit {
                                            repl[i as usize] = Some(v);
                                            changed = true;
                                            continue;
                                        }
                                        if let PtrPath::Const(_, ref cp) = path
                                            && let Some((p0, p1)) = join_preds
                                            && let Some((v0, v1)) =
                                                join_phi_const.remove(&(g, cp.clone()))
                                        {
                                            let rv0 = resolve(&repl, v0);
                                            let rv1 = resolve(&repl, v1);
                                            let phi_id = self.insts.len() as u32;
                                            self.insts.push(super::Inst {
                                                ty: val_ty,
                                                op: Op::Phi(vec![(rv0, p0), (rv1, p1)]),
                                            });
                                            self.blocks[b].phis.push(phi_id);
                                            repl.push(None);
                                            facts.bits.push(0);
                                            let phi_v = V::Inst(phi_id);
                                            pending_const_stores
                                                .retain(|(pg, pp), _| !(*pg == g && *pp == *cp));
                                            pending_dyn_stores.retain(|(pg, _, _), _| *pg != g);
                                            priv_vals.const_vals.insert((g, cp.clone()), phi_v);
                                            repl[i as usize] = Some(phi_v);
                                            changed = true;
                                            continue;
                                        }
                                        match path {
                                            PtrPath::Const(_, cp) => {
                                                pending_const_stores.retain(|(pg, pp), _| {
                                                    !(*pg == g && *pp == cp)
                                                });
                                                pending_dyn_stores
                                                    .retain(|(pg, _, _), _| *pg != g);
                                                priv_vals.const_vals.insert((g, cp), V::Inst(i));
                                            }
                                            PtrPath::Dynamic => {
                                                pending_const_stores.retain(|(pg, _), _| *pg != g);
                                                pending_dyn_stores
                                                    .retain(|(pg, _, _), _| *pg != g);
                                                priv_vals
                                                    .dyn_vals
                                                    .insert((g, ptr, val_ty), V::Inst(i));
                                            }
                                        }
                                    }
                                    PtrRoot::SharedGlobal(g) => {
                                        let hit = match &path {
                                            PtrPath::Const(_, cp) => {
                                                shared_const.get(&(g, cp.clone())).copied()
                                            }
                                            PtrPath::Dynamic => {
                                                shared_dyn.get(&(g, ptr, val_ty)).copied()
                                            }
                                        };
                                        if let Some(v) = hit {
                                            repl[i as usize] = Some(v);
                                            changed = true;
                                            continue;
                                        }
                                        match path {
                                            PtrPath::Const(_, cp) => {
                                                pending_const_stores.retain(|(pg, pp), _| {
                                                    !(*pg == g && *pp == cp)
                                                });
                                                pending_dyn_stores
                                                    .retain(|(pg, _, _), _| *pg != g);
                                                shared_const.insert((g, cp), V::Inst(i));
                                            }
                                            PtrPath::Dynamic => {
                                                pending_const_stores.retain(|(pg, _), _| *pg != g);
                                                pending_dyn_stores
                                                    .retain(|(pg, _, _), _| *pg != g);
                                                shared_dyn.insert((g, ptr, val_ty), V::Inst(i));
                                            }
                                        }
                                    }
                                    PtrRoot::Unknown => {
                                        if let Some(&first) = unknown_loads.get(&ptr)
                                            && self.type_of(first) == val_ty
                                        {
                                            repl[i as usize] = Some(first);
                                            changed = true;
                                            continue;
                                        }
                                        unknown_loads.insert(ptr, V::Inst(i));
                                    }
                                    PtrRoot::ConstGlobal(_) => {}
                                }
                            }
                            barriers.on_load(root);
                        } else {
                            barriers.reset();
                        }
                    }
                    Op::Store(ptr, val) => {
                        if passes & LOADS != 0 {
                            let val_ty = self.type_of(val);
                            let (root, raw_path) = self.trace_ptr(ptr, &escaped);
                            let path = match raw_path {
                                PtrPath::Const(leaf_ty, cp) if leaf_ty == val_ty => {
                                    PtrPath::Const(leaf_ty, cp)
                                }
                                _ => PtrPath::Dynamic,
                            };
                            match root {
                                PtrRoot::PrivateGlobal(g) => match path {
                                    PtrPath::Const(_, cp) => {
                                        let slot = (g, cp);
                                        if priv_vals.const_vals.get(&slot) == Some(&val) {
                                            changed = true;
                                            continue;
                                        }
                                        if let Some(prev) = pending_const_stores.remove(&slot) {
                                            kept[prev] = u32::MAX;
                                            dropped_kept = true;
                                            changed = true;
                                        }
                                        pending_dyn_stores.retain(|(pg, _, _), _| *pg != g);
                                        priv_vals.dyn_vals.retain(|(pg, _, _), _| *pg != g);
                                        join_phi_const.remove(&slot);
                                        priv_vals.const_vals.insert(slot.clone(), val);
                                        let pos = kept.len();
                                        kept.push(i);
                                        pending_const_stores.insert(slot, pos);
                                        barriers.reset();
                                        continue;
                                    }
                                    PtrPath::Dynamic => {
                                        let slot = (g, ptr, val_ty);
                                        if priv_vals.dyn_vals.get(&slot) == Some(&val) {
                                            changed = true;
                                            continue;
                                        }
                                        if let Some(prev) = pending_dyn_stores.remove(&slot) {
                                            kept[prev] = u32::MAX;
                                            dropped_kept = true;
                                            changed = true;
                                        }
                                        pending_const_stores.retain(|(pg, _), _| *pg != g);
                                        pending_dyn_stores.retain(|(pg, _, _), _| *pg != g);
                                        priv_vals.const_vals.retain(|(pg, _), _| *pg != g);
                                        priv_vals.dyn_vals.retain(|(pg, _, _), _| *pg != g);
                                        join_phi_const.retain(|(pg, _), _| *pg != g);
                                        priv_vals.dyn_vals.insert(slot, val);
                                        let pos = kept.len();
                                        kept.push(i);
                                        pending_dyn_stores.insert(slot, pos);
                                        barriers.reset();
                                        continue;
                                    }
                                },
                                PtrRoot::SharedGlobal(g) => match path {
                                    PtrPath::Const(_, cp) => {
                                        let slot = (g, cp);
                                        if let Some(prev) = pending_const_stores.remove(&slot) {
                                            kept[prev] = u32::MAX;
                                            dropped_kept = true;
                                            changed = true;
                                        }
                                        shared_dyn.retain(|(pg, _, _), _| *pg != g);
                                        pending_dyn_stores.retain(|(pg, _, _), _| *pg != g);
                                        // Do not forward space-3 store -> load: without a
                                        // barrier, another lane in the same wave can write the
                                        // same LDS slot (`lds[bucket] = lane; if (lds[bucket] == lane)`).
                                        shared_const.remove(&slot);
                                        let pos = kept.len();
                                        kept.push(i);
                                        pending_const_stores.insert(slot, pos);
                                        barriers.reset();
                                        continue;
                                    }
                                    PtrPath::Dynamic => {
                                        let slot = (g, ptr, val_ty);
                                        if let Some(prev) = pending_dyn_stores.remove(&slot) {
                                            kept[prev] = u32::MAX;
                                            dropped_kept = true;
                                            changed = true;
                                        }
                                        pending_const_stores.retain(|(pg, _), _| *pg != g);
                                        pending_dyn_stores.retain(|(pg, _, _), _| *pg != g);
                                        shared_const.retain(|(pg, _), _| *pg != g);
                                        shared_dyn.retain(|(pg, _, _), _| *pg != g);
                                        let pos = kept.len();
                                        kept.push(i);
                                        pending_dyn_stores.insert(slot, pos);
                                        barriers.reset();
                                        continue;
                                    }
                                },
                                PtrRoot::Unknown | PtrRoot::ConstGlobal(_) => {
                                    unknown_loads.clear();
                                }
                            }
                        }
                        barriers.reset();
                    }
                    Op::AtomicRmw(_, ptr, _) | Op::CmpXchg(ptr, _, _) => {
                        if passes & LOADS != 0 {
                            let (root, _) = self.trace_ptr(ptr, &escaped);
                            match root {
                                PtrRoot::PrivateGlobal(g) => {
                                    priv_vals.const_vals.retain(|(pg, _), _| *pg != g);
                                    priv_vals.dyn_vals.retain(|(pg, _, _), _| *pg != g);
                                    join_phi_const.retain(|(pg, _), _| *pg != g);
                                    pending_const_stores.retain(|(pg, _), _| *pg != g);
                                    pending_dyn_stores.retain(|(pg, _, _), _| *pg != g);
                                }
                                PtrRoot::SharedGlobal(g) => {
                                    shared_const.retain(|(pg, _), _| *pg != g);
                                    shared_dyn.retain(|(pg, _, _), _| *pg != g);
                                    pending_const_stores.retain(|(pg, _), _| *pg != g);
                                    pending_dyn_stores.retain(|(pg, _, _), _| *pg != g);
                                }
                                PtrRoot::Unknown | PtrRoot::ConstGlobal(_) => {
                                    unknown_loads.clear();
                                }
                            }
                        }
                        barriers.reset();
                    }
                    Op::Call(f, args) => match class {
                        Effect::Reads => {
                            if passes & LOADS != 0 {
                                let is_ro_srv = ff.buf_load[f as usize]
                                    && args.get(1).is_some_and(|&h| self.is_readonly_srv_handle(h));
                                if is_ro_srv && !reached_from_res_write[b] && !saw_res_write {
                                    match srv_known.get_or_insert(
                                        &self.insts,
                                        &self.types,
                                        &self.funcs,
                                        &self.consts,
                                        i,
                                    ) {
                                        Lookup::Hit(first) => {
                                            repl[i as usize] = Some(first);
                                            changed = true;
                                            continue;
                                        }
                                        Lookup::Inserted(hash) => srv_undo.push((hash, i)),
                                        Lookup::Unkeyable => {}
                                    }
                                }
                                if let Some(key) = self.key(i) {
                                    if let Some(&first) = read_mem.get(&key) {
                                        repl[i as usize] = Some(first);
                                        changed = true;
                                        continue;
                                    }
                                    read_mem.insert(key, V::Inst(i));
                                }
                            }
                            // A CPU-published host metadata table read or proven read-only SRV
                            // read cannot observe an LDS exchange or a shader's UAV writes.
                            let is_ro_srv_barrier = self.fixed_read_with(i, false, &ff)
                                || {
                                    let fname = self.funcs[f as usize].name.as_str();
                                    let fname = fname.strip_prefix("dx.op.").unwrap_or(fname);
                                    (fname.starts_with("sample")
                                        || fname.starts_with("textureGather")
                                        || fname.starts_with("textureLoad")
                                        || fname.starts_with("bufferLoad")
                                        || fname.starts_with("rawBufferLoad"))
                                        && args.get(1).is_some_and(|&h| self.is_readonly_srv_handle(h))
                                };
                            if is_ro_srv_barrier {
                                barriers.on_readonly_srv_read();
                            } else {
                                barriers.reset();
                            }
                        }
                        Effect::Lanes => {
                            if passes & LOADS != 0
                                && let Lookup::Hit(first) = read_lanes.get_or_insert(
                                    &self.insts,
                                    &self.types,
                                    &self.funcs,
                                    &self.consts,
                                    i,
                                )
                            {
                                repl[i as usize] = Some(first);
                                changed = true;
                                continue;
                            }
                            barriers.on_lanes();
                        }
                        Effect::Writes => match write_kind(&self.funcs[f as usize]) {
                            WriteKind::Barrier => {
                                let mode = if args.len() == 2
                                    && self.int_k(args[0]).is_some_and(|(_, op)| op == 80)
                                {
                                    self.int_k(args[1]).map(|(_, m)| m)
                                } else {
                                    None
                                };
                                if passes & BARRIERS != 0
                                    && self.is_void(self.insts[i as usize].ty)
                                {
                                    if let (Some(prev), Some(m)) = (barriers.adj, mode)
                                        && (prev & m) == m
                                    {
                                        changed = true;
                                        continue;
                                    }
                                    if let Some(m) = mode {
                                        let next_pos = kept.len();
                                        barriers.dead_tail =
                                            BarrierState::is_group_tgsm_only(m).then_some(next_pos);
                                        barriers.rar = match barriers.rar {
                                            RarState::AfterAnchor {
                                                anchor_mode,
                                                saw_lds_load: true,
                                            } if BarrierState::is_group_tgsm_only(m)
                                                && (anchor_mode & m) == m =>
                                            {
                                                RarState::AfterMid {
                                                    anchor_mode,
                                                    mid_mode: m,
                                                    mid_pos: next_pos,
                                                    saw_lds_load: false,
                                                }
                                            }
                                            RarState::AfterMid {
                                                anchor_mode,
                                                mid_mode,
                                                mid_pos,
                                                saw_lds_load: true,
                                            } => {
                                                if (m & 9) == 9
                                                    && BarrierState::is_group_tgsm_only(mid_mode)
                                                    && (m & mid_mode) == mid_mode
                                                {
                                                    kept[mid_pos] = u32::MAX;
                                                    dropped_kept = true;
                                                    changed = true;
                                                    if BarrierState::is_group_tgsm_only(m)
                                                        && (anchor_mode & m) == m
                                                    {
                                                        RarState::AfterMid {
                                                            anchor_mode,
                                                            mid_mode: m,
                                                            mid_pos: next_pos,
                                                            saw_lds_load: false,
                                                        }
                                                    } else {
                                                        RarState::AfterAnchor {
                                                            anchor_mode: m,
                                                            saw_lds_load: false,
                                                        }
                                                    }
                                                } else if (mid_mode & 9) == 9
                                                    && BarrierState::is_group_tgsm_only(m)
                                                    && (mid_mode & m) == m
                                                {
                                                    RarState::AfterMid {
                                                        anchor_mode: mid_mode,
                                                        mid_mode: m,
                                                        mid_pos: next_pos,
                                                        saw_lds_load: false,
                                                    }
                                                } else if (m & 9) == 9 {
                                                    RarState::AfterAnchor {
                                                        anchor_mode: m,
                                                        saw_lds_load: false,
                                                    }
                                                } else {
                                                    RarState::None
                                                }
                                            }
                                            _ if (m & 9) == 9 => RarState::AfterAnchor {
                                                anchor_mode: m,
                                                saw_lds_load: false,
                                            },
                                            _ => RarState::None,
                                        };
                                        barriers.adj = Some(m);
                                    } else {
                                        barriers.reset();
                                    }
                                } else {
                                    barriers.reset();
                                }
                                if passes & LOADS != 0 {
                                    let touches_lds = mode.is_none_or(|m| m & (1 | 8) != 0);
                                    let touches_uav = mode.is_none_or(|m| m & (1 | 2 | 4) != 0);
                                    if touches_lds {
                                        shared_const.clear();
                                        shared_dyn.clear();
                                        unknown_loads.clear();
                                        pending_const_stores.retain(|(pg, _), _| {
                                            self.globals[*pg as usize].space == 0
                                        });
                                        pending_dyn_stores.retain(|(pg, _, _), _| {
                                            self.globals[*pg as usize].space == 0
                                        });
                                    }
                                    if touches_uav {
                                        read_mem.clear();
                                        saw_res_write = true;
                                    }
                                } else if mode.is_none_or(|m| m & (1 | 2 | 4) != 0) {
                                    saw_res_write = true;
                                }
                            }
                            WriteKind::OutputOnly => {
                                barriers.on_non_lds_sink_store();
                            }
                            WriteKind::ResourceMemory => {
                                read_mem.clear();
                                saw_res_write = true;
                                let name = self.funcs[f as usize]
                                    .name
                                    .strip_prefix("dx.op.")
                                    .unwrap_or(&self.funcs[f as usize].name);
                                if name.starts_with("atomic") {
                                    barriers.reset();
                                } else {
                                    barriers.on_non_lds_sink_store();
                                }
                            }
                            WriteKind::All => {
                                let is_discard = self.funcs[f as usize]
                                    .name
                                    .strip_prefix("dx.op.")
                                    .unwrap_or(&self.funcs[f as usize].name)
                                    == "discard";
                                read_mem.clear();
                                saw_res_write = true;
                                read_lanes.clear();
                                shared_const.clear();
                                shared_dyn.clear();
                                unknown_loads.clear();
                                pending_const_stores.clear();
                                pending_dyn_stores.clear();
                                if !is_discard {
                                    priv_vals = PrivateVals::default();
                                    join_phi_const.clear();
                                }
                                barriers.reset();
                            }
                        },
                        Effect::Pure => {
                            if self.funcs[f as usize].attr != Some(Attr::ReadNone) {
                                let name = self.funcs[f as usize]
                                    .name
                                    .strip_prefix("dx.op.")
                                    .unwrap_or(&self.funcs[f as usize].name);
                                if name.starts_with("cbufferLoadLegacy")
                                    || name.starts_with("getDimensions")
                                {
                                    // Immutable constant buffers and resource dimensions cannot
                                    // observe UAV stores or LDS exchanges.
                                } else {
                                    barriers.reset();
                                }
                            }
                        }
                    },
                    Op::Phi(_) => barriers.reset(),
                    _ => {}
                }
                kept.push(i);
            }
            if passes & BARRIERS != 0 && matches!(self.blocks[b].term, Some(Term::Ret)) {
                match barriers.rar {
                    RarState::AfterMid {
                        mid_mode,
                        mid_pos,
                        saw_lds_load: true,
                        ..
                    } if BarrierState::is_group_tgsm_only(mid_mode) => {
                        kept[mid_pos] = u32::MAX;
                        dropped_kept = true;
                        changed = true;
                    }
                    RarState::TailBeforeRet { mid_pos } => {
                        kept[mid_pos] = u32::MAX;
                        dropped_kept = true;
                        changed = true;
                    }
                    _ => {}
                }
                if let Some(pos) = barriers.dead_tail
                    && kept[pos] != u32::MAX
                {
                    kept[pos] = u32::MAX;
                    dropped_kept = true;
                    changed = true;
                }
            }
            if dropped_kept {
                kept.retain(|&id| id != u32::MAX);
            }
            self.blocks[b].body = kept;
            if let Some(Term::CondBr(c, t, f)) = self.blocks[b].term {
                let c = resolve(&repl, c);
                let c = if has_bits { known_bit(&facts.bits, c) } else { c };
                self.blocks[b].term = Some(Term::CondBr(c, t, f));
            }
            if passes & LOADS != 0
                && (!priv_vals.const_vals.is_empty() || !priv_vals.dyn_vals.is_empty())
                && (join_refs[b] > 0 || tree.children[b].iter().any(|&c| tree.preds[c].len() == 1))
            {
                exit_private[b] = Some(priv_vals);
            }
            if passes & LOADS != 0
                && !read_mem.is_empty()
                && (join_refs[b] > 0 || tree.children[b].iter().any(|&c| tree.preds[c].len() == 1))
            {
                exit_read_mem[b] = Some(std::mem::take(&mut read_mem));
            }
            steps.push(Step::Leave(b, known_mark, srv_mark, bits_mark, cmp_mark));
            for &c in tree.children[b].iter().rev() {
                steps.push(Step::Enter(c));
            }
        }
        if !changed {
            return false;
        }
        // Everything that read a replaced value reads its replacement
        // (joins read values from blocks walked after them).
        for blk in &mut self.blocks {
            blk.phis.retain(|&p| repl[p as usize].is_none());
            if let Some(Term::CondBr(c, t, f)) = blk.term {
                blk.term = Some(Term::CondBr(resolve(&repl, c), t, f));
            }
        }
        let (blocks, insts) = (&self.blocks, &mut self.insts);
        for blk in blocks {
            for &i in blk.phis.iter().chain(&blk.body) {
                map_operands(&mut insts[i as usize].op, |v| resolve(&repl, v));
            }
        }
        true
    }

    /// Whether a `dx.op.*` name is a pure value-only math intrinsic safe to
    /// execute speculatively (never accesses descriptors, resources, inputs,
    /// or memory, and never traps on any bit pattern).
    fn is_speculatable_pure_call(name: &str) -> bool {
        let base = name.split('.').next().unwrap_or(name);
        matches!(
            base,
            "unary"
                | "unaryBits"
                | "binary"
                | "tertiary"
                | "quaternary"
                | "isSpecialFloat"
                | "legacyF16ToF32"
                | "legacyF32ToF16"
                | "makeDouble"
                | "splitDouble"
                | "dot2"
                | "dot3"
                | "dot4"
        )
    }

    fn compute_wave_uniform(&self, tree: &Tree) -> Vec<bool> {
        self.compute_wave_uniform_with(tree, None)
    }

    fn is_heap_handle(&self, h: V) -> bool {
        let mut cur = h;
        for _ in 0..4 {
            let V::Inst(id) = cur else { return false };
            let Op::Call(f, args) = &self.insts[id as usize].op else {
                return false;
            };
            let name = self.funcs[*f as usize].name.as_str();
            let name = name.strip_prefix("dx.op.").unwrap_or(name);
            if name == "annotateHandle" {
                if let Some(&inner) = args.get(1) {
                    cur = inner;
                    continue;
                }
                return false;
            }
            return name == "createHandleFromHeap";
        }
        false
    }

    /// Whether handle `h` provably refers to a read-only SRV (never a UAV,
    /// CBuffer, or sampler).
    fn is_readonly_srv_handle(&self, h: V) -> bool {
        let V::Inst(id) = h else { return false };
        let Op::Call(f, args) = &self.insts[id as usize].op else {
            return false;
        };
        let name = self.funcs[*f as usize].name.as_str();
        let name = name.strip_prefix("dx.op.").unwrap_or(name);
        if name == "annotateHandle"
            && let Some(&V::Const(props)) = args.get(2)
            && let Const::Aggregate(fields) = &self.consts[props as usize].1
            && let Some(Const::Int(kind)) = fields.first().map(|&c| &self.consts[c as usize].1)
        {
            let base_kind = kind & 0xff;
            return (*kind & 0x1000) == 0 && base_kind != 13 && base_kind != 14;
        }
        if name == "createHandleFromBinding"
            && let Some(&V::Const(bind)) = args.get(1)
            && let Const::Aggregate(fields) = &self.consts[bind as usize].1
            && let Some(&class_c) = fields.get(3)
        {
            return self.int_k(V::Const(class_c)).is_some_and(|(_, cls)| cls == 0);
        }
        if name == "createHandle"
            && let Some(&cls_v) = args.get(1)
        {
            return self.int_k(cls_v).is_some_and(|(_, cls)| cls == 0);
        }
        false
    }

    fn compute_wave_uniform_with(&self, tree: &Tree, escaped: Option<&[bool]>) -> Vec<bool> {
        let mut uniform = vec![false; self.insts.len()];
        let is_u = |uniform: &[bool], v: V| match v {
            V::Inst(j) => uniform.get(j as usize).copied().unwrap_or(false),
            _ => true,
        };
        let entry_block = tree.order.first().copied();
        for &b in &tree.order {
            for &i in &self.blocks[b].body {
                let ok = match &self.insts[i as usize].op {
                    Op::Bin(_, a, b) | Op::Cmp(_, a, b) => is_u(&uniform, *a) && is_u(&uniform, *b),
                    Op::Cast(_, a) | Op::Extract(a, _) => is_u(&uniform, *a),
                    Op::Select(c, a, b) => {
                        is_u(&uniform, *c) && is_u(&uniform, *a) && is_u(&uniform, *b)
                    }
                    Op::Gep(_, base, idxs) => {
                        is_u(&uniform, *base) && idxs.iter().all(|&x| is_u(&uniform, x))
                    }
                    Op::Load(ptr) if escaped.is_some() => {
                        let esc = escaped.expect("checked");
                        matches!(self.trace_ptr(*ptr, esc).0, PtrRoot::ConstGlobal(_))
                            && is_u(&uniform, *ptr)
                    }
                    Op::Call(f, args) => {
                        let name = self.funcs[*f as usize].name.as_str();
                        let name = name.strip_prefix("dx.op.").unwrap_or(name);
                        if (name.starts_with("waveReadLaneFirst") && Some(b) == entry_block)
                            || name.starts_with("groupId")
                        {
                            true
                        } else if name.starts_with("cbufferLoadLegacy")
                            || name == "annotateHandle"
                            || Self::is_speculatable_pure_call(name)
                            || (escaped.is_some() && name.starts_with("getDimensions"))
                        {
                            args[1..].iter().all(|&a| is_u(&uniform, a))
                        } else if escaped.is_some()
                            && (name.starts_with("rawBufferLoad") || name.starts_with("bufferLoad"))
                        {
                            args.len() >= 3
                                && self.is_readonly_srv_handle(args[1])
                                && args[1..].iter().all(|&a| is_u(&uniform, a))
                        } else if name == "createHandleFromHeap" {
                            let non_uniform = args
                                .get(3)
                                .and_then(|&u| self.int_k(u))
                                .is_some_and(|(_, k)| k != 0);
                            !non_uniform && args.get(1).is_some_and(|&idx| is_u(&uniform, idx))
                        } else if name == "createHandleFromBinding" {
                            let non_uniform = args
                                .last()
                                .and_then(|&u| self.int_k(u))
                                .is_some_and(|(_, k)| k != 0);
                            !non_uniform
                                && args.len() >= 4
                                && is_u(&uniform, args[args.len() - 2])
                        } else {
                            false
                        }
                    }
                    _ => false,
                };
                uniform[i as usize] = ok;
            }
        }
        uniform
    }

    /// Wraps wave-uniform read-only buffer loads, dynamic/heap constant-buffer
    /// loads, and constant-table reads in `dx.op.waveReadLaneFirst.<ty>` (op
    /// `118`) in a single `O(N)` pass over `tree.order`, letting Wave32 GPU
    /// drivers scalarize them into Uniform GPRs instead of holding VGPR copies.
    fn scalarize_wave_uniform_loads(&mut self) -> bool {
        if self.blocks.is_empty() || self.insts.is_empty() {
            return false;
        }
        let tree = self.dominator_tree();
        if tree.order.is_empty() {
            return false;
        }
        let escaped = self.escaped_globals(&tree.order);
        let uniform = self.compute_wave_uniform_with(&tree, Some(&escaped));
        let orig_len = self.insts.len();

        let is_wave_first = |this: &Self, id: u32| -> bool {
            let Op::Call(f, _) = &this.insts[id as usize].op else {
                return false;
            };
            this.funcs[*f as usize]
                .name
                .strip_prefix("dx.op.")
                .unwrap_or(&this.funcs[*f as usize].name)
                .starts_with("waveReadLaneFirst")
        };

        let mut non_wave_used = vec![false; orig_len];
        for &b in &tree.order {
            if let Some(Term::CondBr(V::Inst(c), ..)) = self.blocks[b].term {
                non_wave_used[c as usize] = true;
            }
            for &id in self.blocks[b].phis.iter().chain(&self.blocks[b].body) {
                if is_wave_first(self, id) {
                    continue;
                }
                for_each_operand(&self.insts[id as usize].op, |v| {
                    if let V::Inst(op) = v {
                        non_wave_used[op as usize] = true;
                    }
                });
            }
        }

        let wave_suffix = |ty: Ty| -> Option<&'static str> {
            match self.types[ty.0 as usize] {
                TypeDef::Float => Some("f32"),
                TypeDef::Double => Some("f64"),
                TypeDef::Int(16) => Some("i16"),
                TypeDef::Int(32) => Some("i32"),
                TypeDef::Int(64) => Some("i64"),
                _ => None,
            }
        };

        let mut candidates: Vec<(usize, u32, Ty, &'static str)> = Vec::new();
        for &b in &tree.order {
            for &id in &self.blocks[b].body {
                if !non_wave_used[id as usize] || !uniform[id as usize] {
                    continue;
                }
                let ty = self.insts[id as usize].ty;
                let Some(suffix) = wave_suffix(ty) else {
                    continue;
                };
                let wrap = match &self.insts[id as usize].op {
                    Op::Load(ptr) => {
                        matches!(self.trace_ptr(*ptr, &escaped).0, PtrRoot::ConstGlobal(_))
                    }
                    Op::Extract(V::Inst(src), _) => {
                        if let Op::Call(f, args) = &self.insts[*src as usize].op {
                            let name = self.funcs[*f as usize].name.as_str();
                            let name = name.strip_prefix("dx.op.").unwrap_or(name);
                            if name.starts_with("rawBufferLoad") || name.starts_with("bufferLoad") {
                                args.len() >= 3
                                    && self.is_readonly_srv_handle(args[1])
                                    && args[1..].iter().all(|&a| match a {
                                        V::Inst(j) => {
                                            uniform.get(j as usize).copied().unwrap_or(false)
                                        }
                                        _ => true,
                                    })
                            } else if name.starts_with("cbufferLoadLegacy") {
                                args.len() >= 3
                                    && (self.int_k(args[2]).is_none()
                                        || self.is_heap_handle(args[1]))
                                    && args[1..].iter().all(|&a| match a {
                                        V::Inst(j) => {
                                            uniform.get(j as usize).copied().unwrap_or(false)
                                        }
                                        _ => true,
                                    })
                            } else {
                                false
                            }
                        } else {
                            false
                        }
                    }
                    _ => false,
                };
                if wrap {
                    candidates.push((b, id, ty, suffix));
                }
            }
        }
        if candidates.is_empty() {
            return false;
        }

        let i32t = self.int(32);
        let op_118 = self.i32(118);
        let mut wave_fns: HashMap<Ty, u32> = HashMap::new();
        let mut repl: Vec<Option<V>> = vec![None; orig_len];
        let mut inserted: HashMap<u32, u32> = HashMap::with_capacity(candidates.len());
        let mut dirty_blocks: Vec<usize> = Vec::new();
        for (b, orig_id, ty, suffix) in candidates {
            let wf = *wave_fns.entry(ty).or_insert_with(|| {
                let fty = self.func_ty(ty, vec![i32t, ty]);
                self.ptr(fty);
                let fname = format!("dx.op.waveReadLaneFirst.{suffix}");
                match self.function(&fname, fty, Some(Attr::NoUnwind), false) {
                    V::Func(fid) => fid,
                    _ => unreachable!("function returns V::Func"),
                }
            });
            let new_id = self.insts.len() as u32;
            self.insts.push(super::Inst {
                ty,
                op: Op::Call(wf, vec![op_118, V::Inst(orig_id)]),
            });
            repl[orig_id as usize] = Some(V::Inst(new_id));
            if inserted.insert(orig_id, new_id).is_none() && dirty_blocks.last() != Some(&b) {
                dirty_blocks.push(b);
            }
        }
        repl.resize(self.insts.len(), None);

        for b in dirty_blocks {
            let old = std::mem::take(&mut self.blocks[b].body);
            let mut next = Vec::with_capacity(old.len() * 2);
            for id in old {
                next.push(id);
                if let Some(&wid) = inserted.get(&id) {
                    next.push(wid);
                }
            }
            self.blocks[b].body = next;
        }

        for &b in &tree.order {
            if let Some(Term::CondBr(c, t, f)) = self.blocks[b].term {
                self.blocks[b].term = Some(Term::CondBr(resolve(&repl, c), t, f));
            }
            for &id in self.blocks[b].phis.iter().chain(&self.blocks[b].body) {
                if (id as usize) >= orig_len || is_wave_first(self, id) {
                    continue;
                }
                map_operands(&mut self.insts[id as usize].op, |v| resolve(&repl, v));
            }
        }
        true
    }

    /// Whether instruction `i` is a pure `cbufferLoadLegacy` of a constant
    /// row or an immutable host metadata table read ([`LICM_CBUF`]).
    fn is_constant_row_cbuffer_read(&self, effects: &[Effect], i: u32) -> bool {
        if self.fixed_read(i, false) {
            return true;
        }
        let Op::Call(f, args) = &self.insts[i as usize].op else {
            return false;
        };
        effects[*f as usize] == Effect::Pure
            && self.funcs[*f as usize]
                .name
                .starts_with("dx.op.cbufferLoadLegacy")
            && args.get(2).is_some_and(|&r| self.int_k(r).is_some())
    }

    /// Whether instruction `i` inside a loop is pure, non-trapping, and safe to
    /// hoist to the loop preheader (`guaranteed`: `i` executes on every entry
    /// to the loop with the exact same active lanes as the preheader, before
    /// any `dx.op.discard` or unknown side-effecting call).
    fn can_hoist(&self, effects: &[Effect], i: u32, guaranteed: bool) -> bool {
        match &self.insts[i as usize].op {
            Op::Bin(Bin::UDiv | Bin::URem, _, rhs) => {
                self.int_k(*rhs).is_some_and(|(_, k)| k != 0)
            }
            Op::Bin(Bin::SDiv, _, rhs) => self
                .int_k(*rhs)
                .is_some_and(|(bits, k)| k != 0 && signed(bits, k) != -1),
            Op::Bin(..)
            | Op::Cast(..)
            | Op::Cmp(..)
            | Op::Select(..)
            | Op::Extract(..)
            | Op::Gep(..) => true,
            Op::Load(p) => {
                self.class(effects, i) == Effect::Pure
                    && (guaranteed
                        || self.is_in_bounds_const_global_ptr(*p, self.insts[i as usize].ty))
            }
            Op::Call(f, _) => {
                if self.class(effects, i) != Effect::Pure {
                    return false;
                }
                if guaranteed {
                    return true;
                }
                let name = self.funcs[*f as usize].name.as_str();
                let name = name.strip_prefix("dx.op.").unwrap_or(name);
                Self::is_speculatable_pure_call(name)
            }
            Op::Store(..) | Op::AtomicRmw(..) | Op::CmpXchg(..) | Op::Phi(_) => false,
        }
    }

    /// Splits conditional entry edge `entry_pred -> header` into
    /// `entry_pred -> ph -> header`, updating header phis and `tree.preds`.
    fn split_preheader(
        &mut self,
        entry_pred: usize,
        header: usize,
        tree: &mut Tree,
        rpo_pos: &mut Vec<usize>,
        ph_parent: &mut Vec<usize>,
        ph_child: &mut Vec<usize>,
    ) -> usize {
        let ph = self.new_block();
        self.blocks[ph].term = Some(Term::Br(header));
        match self.blocks[entry_pred].term {
            Some(Term::CondBr(c, t, f)) => {
                let t = if t == header { ph } else { t };
                let f = if f == header { ph } else { f };
                self.blocks[entry_pred].term = Some(Term::CondBr(c, t, f));
            }
            _ => unreachable!("split_preheader called on non-CondBr predecessor"),
        }
        for n in 0..self.blocks[header].phis.len() {
            let p = self.blocks[header].phis[n];
            if let Op::Phi(incoming) = &mut self.insts[p as usize].op {
                for (_, from) in incoming {
                    if *from == entry_pred {
                        *from = ph;
                    }
                }
            }
        }
        tree.preds.push(vec![entry_pred]);
        for p in &mut tree.preds[header] {
            if *p == entry_pred {
                *p = ph;
            }
        }
        rpo_pos.push(rpo_pos[header]);
        ph_parent.push(entry_pred);
        ph_child.push(header);
        ph
    }

    /// [`LICM`]: hoists pure, non-trapping loop-invariant instructions out of
    /// natural loops (innermost first) to their dominating preheader in a
    /// single linear RPO pass per loop with O(1) dominance queries; with
    /// `cbuf` ([`LICM_CBUF`]) also constant-row constant buffer reads from
    /// the loop's conditional blocks, in a program without a discard.
    fn licm(&mut self, cbuf: bool) -> bool {
        // Bound pathological mega-ubershaders while keeping 100% of lighting,
        // raymarch, shadow, and compute loops eligible.
        const MAX_LICM_BLOCKS: usize = 1024;
        const MAX_LICM_INSTS: usize = 16384;
        const MAX_LOOP_BLOCKS: usize = 128;
        const MAX_HOIST_PER_LOOP: usize = 64;

        if self.blocks.is_empty()
            || self.blocks.len() > MAX_LICM_BLOCKS
            || self.insts.len() > MAX_LICM_INSTS
        {
            return false;
        }
        let effects = self.effects();
        let mut tree = self.dominator_tree();
        let orig_n = self.blocks.len();
        let cbuf = cbuf
            && !tree.order.iter().any(|&b| {
                self.blocks[b].body.iter().any(|&id| {
                    matches!(self.insts[id as usize].op, Op::Call(f, _) if self.funcs[f as usize].name == "dx.op.discard")
                })
            });

        // Group all backedges `(latch -> header)` by header using O(1) dominance.
        let mut latches_by_header: HashMap<usize, Vec<usize>> = HashMap::new();
        for &b in &tree.order {
            for &s in successors(self.blocks[b].term).iter() {
                if tree.dominates(s, b) {
                    latches_by_header.entry(s).or_default().push(b);
                }
            }
        }
        if latches_by_header.is_empty() {
            return false;
        }

        // Reusable epoch-stamped buffers: O(|loop|) per loop, zero O(B) allocs.
        let mut in_loop_stamp = vec![0u32; orig_n];
        let mut guar_stamp = vec![0u32; orig_n];
        let mut stamp = 0u32;
        let mut work: Vec<usize> = Vec::new();
        let mut loop_blocks: Vec<usize> = Vec::new();

        let mut loops: Vec<LoopInfo> = Vec::with_capacity(latches_by_header.len());
        for (header, latches) in latches_by_header {
            if header == 0 {
                continue;
            }
            stamp += 1;
            in_loop_stamp[header] = stamp;
            let mut size = 1usize;
            work.clear();
            for &latch in &latches {
                if in_loop_stamp[latch] != stamp {
                    in_loop_stamp[latch] = stamp;
                    size += 1;
                    work.push(latch);
                }
            }
            while let Some(b) = work.pop() {
                for &p in &tree.preds[b] {
                    if in_loop_stamp[p] != stamp {
                        in_loop_stamp[p] = stamp;
                        size += 1;
                        work.push(p);
                    }
                }
            }
            if size <= MAX_LOOP_BLOCKS {
                loops.push(LoopInfo {
                    header,
                    latches,
                    size,
                });
            }
        }
        if loops.is_empty() {
            return false;
        }
        // Innermost loops first, deterministically ordered by header.
        loops.sort_by_key(|l| (l.size, l.header));

        let mut rpo_pos = vec![usize::MAX; orig_n];
        for (pos, &b) in tree.order.iter().enumerate() {
            rpo_pos[b] = pos;
        }
        let mut def_block = vec![usize::MAX; self.insts.len()];
        for &b in &tree.order {
            for &i in self.blocks[b].phis.iter().chain(&self.blocks[b].body) {
                def_block[i as usize] = b;
            }
        }
        let mut ph_parent: Vec<usize> = Vec::new();
        let mut ph_child: Vec<usize> = Vec::new();

        let mut any_changed = false;
        for lp in loops {
            let header = lp.header;
            let cur_blocks = self.blocks.len();
            if in_loop_stamp.len() < cur_blocks {
                in_loop_stamp.resize(cur_blocks, 0);
                guar_stamp.resize(cur_blocks, 0);
            }
            stamp += 1;
            let cur_stamp = stamp;
            loop_blocks.clear();
            in_loop_stamp[header] = cur_stamp;
            loop_blocks.push(header);
            work.clear();
            for &latch in &lp.latches {
                if in_loop_stamp[latch] != cur_stamp {
                    in_loop_stamp[latch] = cur_stamp;
                    loop_blocks.push(latch);
                    work.push(latch);
                }
            }
            while let Some(b) = work.pop() {
                for &p in &tree.preds[b] {
                    if in_loop_stamp[p] != cur_stamp {
                        in_loop_stamp[p] = cur_stamp;
                        loop_blocks.push(p);
                        work.push(p);
                    }
                }
            }
            if loop_blocks.len() > MAX_LOOP_BLOCKS {
                continue;
            }
            // Unique entry predecessor outside the loop.
            let mut entry_pred = None;
            let mut multiple_entries = false;
            for &p in &tree.preds[header] {
                if in_loop_stamp[p] != cur_stamp {
                    if entry_pred.is_some() {
                        multiple_entries = true;
                        break;
                    }
                    entry_pred = Some(p);
                }
            }
            if multiple_entries {
                continue;
            }
            let Some(entry_pred) = entry_pred else {
                continue;
            };
            let mut preheader = match self.blocks[entry_pred].term {
                Some(Term::Br(t)) if t == header => Some(entry_pred),
                Some(Term::CondBr(_, t, f)) if (t == header) != (f == header) => None,
                _ => continue,
            };

            // Mark blocks guaranteed to execute on every entry to `header`.
            let g_stamp = cur_stamp;
            let mut cur = header;
            loop {
                if guar_stamp[cur] == g_stamp {
                    break;
                }
                guar_stamp[cur] = g_stamp;
                let has_barrier_exit = self.blocks[cur].body.iter().any(|&inst_id| {
                    matches!(self.insts[inst_id as usize].op, Op::Call(f, _)
                        if effects[f as usize] == Effect::Writes
                            && write_kind(&self.funcs[f as usize]) == WriteKind::All)
                });
                if has_barrier_exit {
                    break;
                }
                match self.blocks[cur].term {
                    Some(Term::Br(next))
                        if in_loop_stamp[next] == cur_stamp
                            && next != header
                            && tree.preds[next].len() == 1
                            && tree.preds[next][0] == cur =>
                    {
                        cur = next;
                    }
                    _ => break,
                }
            }

            // Sort loop blocks in exact RPO (with any inner split preheader placed
            // immediately before its header). In SSA, a single RPO pass visits
            // every hoistable operand before its uses.
            loop_blocks.sort_unstable_by_key(|&b| (rpo_pos[b], b < orig_n, b));

            let mut hoisted_count = 0usize;
            for idx_b in 0..loop_blocks.len() {
                if hoisted_count >= MAX_HOIST_PER_LOOP {
                    break;
                }
                let b = loop_blocks[idx_b];
                let mut guaranteed = guar_stamp[b] == g_stamp;
                let body = std::mem::take(&mut self.blocks[b].body);
                let mut kept = Vec::with_capacity(body.len());
                for i in body {
                    if let Op::Call(f, _) = self.insts[i as usize].op
                        && effects[f as usize] == Effect::Writes
                        && write_kind(&self.funcs[f as usize]) == WriteKind::All
                    {
                        guaranteed = false;
                    }
                    if hoisted_count >= MAX_HOIST_PER_LOOP {
                        kept.push(i);
                        continue;
                    }
                    let dom_target = preheader.unwrap_or(entry_pred);
                    let hoistable = self.can_hoist(&effects, i, guaranteed)
                        || (cbuf && self.is_constant_row_cbuffer_read(&effects, i));
                    let mut invariant = hoistable;
                    if invariant {
                        for_each_operand(&self.insts[i as usize].op, |v| {
                            if !invariant {
                                return;
                            }
                            if let V::Inst(op) = v {
                                let db = def_block[op as usize];
                                if db == usize::MAX || in_loop_stamp[db] == cur_stamp {
                                    invariant = false;
                                    return;
                                }
                                if db != dom_target {
                                    let mut a = db;
                                    while a >= orig_n {
                                        a = ph_child[a - orig_n];
                                    }
                                    let mut t = dom_target;
                                    while t >= orig_n {
                                        t = ph_parent[t - orig_n];
                                    }
                                    if !tree.dominates(a, t) {
                                        invariant = false;
                                    }
                                }
                            }
                        });
                    }
                    if invariant {
                        let ph = match preheader {
                            Some(ph) => ph,
                            None => {
                                let ph = self.split_preheader(
                                    entry_pred,
                                    header,
                                    &mut tree,
                                    &mut rpo_pos,
                                    &mut ph_parent,
                                    &mut ph_child,
                                );
                                in_loop_stamp.push(0);
                                guar_stamp.push(0);
                                preheader = Some(ph);
                                ph
                            }
                        };
                        self.blocks[ph].body.push(i);
                        def_block[i as usize] = ph;
                        hoisted_count += 1;
                        any_changed = true;
                    } else {
                        kept.push(i);
                    }
                }
                self.blocks[b].body = kept;
            }
        }
        any_changed
    }

    /// Hoists identical `Effect::Pure` expressions (including `getDimensions` on
    /// already-created handles) computed in `>= 2` non-dominating sibling blocks
    /// into their nearest common dominator `D` when all operands dominate `D` and
    /// loop nesting matches, letting `REUSE` merge them.
    fn hoist_common_pure(&mut self) -> bool {
        // Bound pathological mega-ubershaders so sibling hoisting stays sub-ms
        // and never explodes VGPR live ranges in the host D3D12 driver compiler.
        const MAX_COMMON_BLOCKS: usize = 512;
        const MAX_COMMON_INSTS: usize = 4096;
        const MAX_COMMON_ROUNDS: usize = 3;
        const MAX_HOIST_TOTAL: usize = 128;

        if self.blocks.is_empty()
            || self.blocks.len() > MAX_COMMON_BLOCKS
            || self.insts.len() > MAX_COMMON_INSTS
        {
            return false;
        }
        let effects = self.effects();
        let tree = self.dominator_tree();
        if tree.order.is_empty() {
            return false;
        }
        let n_blocks = self.blocks.len();
        let mut loop_depth = vec![0u32; n_blocks];
        let mut latches_by_header: HashMap<usize, Vec<usize>> = HashMap::new();
        for &b in &tree.order {
            for &s in successors(self.blocks[b].term).iter() {
                if tree.dominates(s, b) {
                    latches_by_header.entry(s).or_default().push(b);
                }
            }
        }
        let mut loop_stamp = vec![0u32; n_blocks];
        let mut stamp = 0u32;
        let mut work = Vec::new();
        for (header, latches) in latches_by_header {
            if header == 0 {
                continue;
            }
            stamp += 1;
            loop_stamp[header] = stamp;
            loop_depth[header] += 1;
            work.clear();
            for latch in latches {
                if loop_stamp[latch] != stamp {
                    loop_stamp[latch] = stamp;
                    loop_depth[latch] += 1;
                    work.push(latch);
                }
            }
            while let Some(b) = work.pop() {
                for &p in &tree.preds[b] {
                    if loop_stamp[p] != stamp {
                        loop_stamp[p] = stamp;
                        loop_depth[p] += 1;
                        work.push(p);
                    }
                }
            }
        }

        let mut dom_depth = vec![0u32; n_blocks];
        for &b in &tree.order[1..] {
            dom_depth[b] = dom_depth[tree.idom[b]] + 1;
        }
        let lca = |mut a: usize, mut b: usize| -> usize {
            while dom_depth[a] > dom_depth[b] {
                a = tree.idom[a];
            }
            while dom_depth[b] > dom_depth[a] {
                b = tree.idom[b];
            }
            while a != b {
                a = tree.idom[a];
                b = tree.idom[b];
            }
            a
        };

        let mut def_block = vec![usize::MAX; self.insts.len()];
        let mut inst_pos = vec![usize::MAX; self.insts.len()];
        for &b in &tree.order {
            for &i in &self.blocks[b].phis {
                def_block[i as usize] = b;
            }
            for (pos, &i) in self.blocks[b].body.iter().enumerate() {
                def_block[i as usize] = b;
                inst_pos[i as usize] = pos;
            }
        }

        #[derive(Clone, Copy, PartialEq, Eq)]
        enum HoistKind {
            Always,
            AlwaysDeep,
            CBufferSafe,
            ReadOnlySrv,
            NeedsCoverage,
        }

        let may_follow_discard = self.may_follow_discard(&tree.order);
        let (first_res_write, reached_from_res_write) = self.res_write_reach(&effects, &tree.order);

        let unwrap_handle = |this: &Self, mut h: V| -> V {
            for _ in 0..8 {
                let V::Inst(id) = h else { break };
                let Op::Call(f, args) = &this.insts[id as usize].op else {
                    break;
                };
                if this.funcs[*f as usize].name == "dx.op.annotateHandle"
                    && let Some(&inner) = args.get(1)
                {
                    h = inner;
                } else {
                    break;
                }
            }
            h
        };
        let is_binding_handle = |this: &Self, h: V| -> bool {
            let base = unwrap_handle(this, h);
            let V::Inst(id) = base else { return false };
            let Op::Call(f, _) = &this.insts[id as usize].op else {
                return false;
            };
            matches!(
                this.funcs[*f as usize].name.as_str(),
                "dx.op.createHandleFromBinding" | "dx.op.createHandle"
            )
        };
        let mut deref_blocks: HashMap<V, Vec<usize>> = HashMap::new();
        for &b in &tree.order {
            for &id in &self.blocks[b].body {
                if let Op::Call(f, args) = &self.insts[id as usize].op {
                    let name = self.funcs[*f as usize].name.as_str();
                    let name = name.strip_prefix("dx.op.").unwrap_or(name);
                    if (name.starts_with("rawBufferLoad")
                        || name.starts_with("bufferLoad")
                        || name.starts_with("textureLoad")
                        || name.starts_with("sample")
                        || name.starts_with("textureGather")
                        || name.starts_with("getDimensions")
                        || name.starts_with("cbufferLoadLegacy"))
                        && let Some(&h) = args.get(1)
                    {
                        let base = unwrap_handle(self, h);
                        let entry = deref_blocks.entry(base).or_default();
                        if entry.last() != Some(&b) {
                            entry.push(b);
                        }
                    }
                }
            }
        }
        let rpo_pos = {
            let mut pos = vec![usize::MAX; n_blocks];
            for (idx, &b) in tree.order.iter().enumerate() {
                pos[b] = idx;
            }
            pos
        };
        // Reusable epoch-stamped buffers for `all_forward_paths_hit` (zero per-candidate allocs).
        let mut hit_stamp = vec![0u32; n_blocks];
        let mut seen_stamp = vec![0u32; n_blocks];
        let mut cov_stamp = 0u32;
        let mut dfs_stack: Vec<usize> = Vec::with_capacity(64);
        let mut all_forward_paths_hit =
            |blocks: &[super::Block], dom: usize, eligible: &[(usize, u32)]| -> bool {
                cov_stamp += 1;
                let s = cov_stamp;
                for &(ob, _) in eligible {
                    hit_stamp[ob] = s;
                }
                dfs_stack.clear();
                dfs_stack.push(dom);
                seen_stamp[dom] = s;
                let mut visited = 0usize;
                while let Some(u) = dfs_stack.pop() {
                    if hit_stamp[u] == s {
                        continue;
                    }
                    visited += 1;
                    if visited > 256 {
                        return false;
                    }
                    let succs = successors(blocks[u].term);
                    if succs.is_empty() {
                        return false;
                    }
                    let mut any_forward = false;
                    for &next in succs.iter() {
                        if rpo_pos[next] <= rpo_pos[u] {
                            return false;
                        }
                        any_forward = true;
                        if seen_stamp[next] != s {
                            seen_stamp[next] = s;
                            dfs_stack.push(next);
                        }
                    }
                    if !any_forward {
                        return false;
                    }
                }
                true
            };

        let wave_uniform = self.compute_wave_uniform(&tree);
        let is_val_uniform = |v: V| match v {
            V::Inst(id) => wave_uniform.get(id as usize).copied().unwrap_or(false),
            _ => true,
        };
        let classify_hoistable = |this: &Self, i: u32| -> Option<HoistKind> {
            match &this.insts[i as usize].op {
                Op::Bin(Bin::UDiv | Bin::SDiv | Bin::URem, _, rhs) => {
                    let is_float =
                        matches!(this.types[this.insts[i as usize].ty.0 as usize], TypeDef::Float);
                    if is_float {
                        return None;
                    }
                    let safe_nz = this
                        .int_k(*rhs)
                        .is_some_and(|(bits, k)| k != 0 && signed(bits, k) != -1);
                    safe_nz.then_some(HoistKind::Always)
                }
                Op::Bin(..)
                | Op::Cast(..)
                | Op::Cmp(..)
                | Op::Select(..)
                | Op::Extract(..)
                | Op::Gep(..) => Some(HoistKind::Always),
                Op::Call(f, args) => {
                    if this.fixed_read(i, false) {
                        return Some(HoistKind::CBufferSafe);
                    }
                    let name = this.funcs[*f as usize].name.as_str();
                    let name = name.strip_prefix("dx.op.").unwrap_or(name);
                    let eff = this.class(&effects, i);
                    if eff == Effect::Reads {
                        if (name.starts_with("rawBufferLoad") || name.starts_with("bufferLoad"))
                            && args.get(1).is_some_and(|&h| this.is_readonly_srv_handle(h))
                        {
                            return Some(HoistKind::ReadOnlySrv);
                        }
                        return None;
                    }
                    if eff != Effect::Pure {
                        return None;
                    }
                    if name == "annotateHandle" {
                        Some(HoistKind::AlwaysDeep)
                    } else if Self::is_speculatable_pure_call(name)
                        || name.starts_with("getDimensions")
                    {
                        Some(HoistKind::Always)
                    } else if name.starts_with("cbufferLoadLegacy") {
                        if args.get(2).is_some_and(|&r| this.int_k(r).is_some()) {
                            Some(HoistKind::CBufferSafe)
                        } else {
                            Some(HoistKind::NeedsCoverage)
                        }
                    } else if name == "createHandleFromHeap" {
                        let non_uniform = args
                            .get(3)
                            .and_then(|&u| this.int_k(u))
                            .is_some_and(|(_, k)| k != 0);
                        let idx_uniform = args.get(1).is_some_and(|&idx| is_val_uniform(idx));
                        if non_uniform || idx_uniform {
                            Some(HoistKind::CBufferSafe)
                        } else {
                            Some(HoistKind::NeedsCoverage)
                        }
                    } else if name == "createHandleFromBinding" {
                        let non_uniform = args
                            .last()
                            .and_then(|&u| this.int_k(u))
                            .is_some_and(|(_, k)| k != 0);
                        let idx_uniform =
                            args.len() >= 4 && is_val_uniform(args[args.len() - 2]);
                        if non_uniform || idx_uniform {
                            Some(HoistKind::CBufferSafe)
                        } else {
                            Some(HoistKind::NeedsCoverage)
                        }
                    } else {
                        None
                    }
                }
                _ => None,
            }
        };

        let mut any_changed = false;
        let mut total_hoisted = 0usize;
        let mut removed_mark = vec![0u32; self.insts.len()];
        let mut touched_mark = vec![0u32; n_blocks];
        let mut round_mark = 0u32;

        for _ in 0..MAX_COMMON_ROUNDS {
            if total_hoisted >= MAX_HOIST_TOTAL {
                break;
            }
            // Indexed slot table avoids cloning every Key and eliminates a second HashMap lookup.
            let mut key_to_slot: HashMap<Key, usize> = HashMap::new();
            let mut slots: Vec<(HoistKind, Vec<(usize, u32)>)> = Vec::new();
            for &b in &tree.order {
                for &i in &self.blocks[b].body {
                    if let Some(hkind) = classify_hoistable(self, i)
                        && let Some(key) = self.key(i)
                    {
                        match key_to_slot.entry(key) {
                            std::collections::hash_map::Entry::Occupied(e) => {
                                slots[*e.get()].1.push((b, i));
                            }
                            std::collections::hash_map::Entry::Vacant(e) => {
                                let idx = slots.len();
                                e.insert(idx);
                                slots.push((hkind, vec![(b, i)]));
                            }
                        }
                    }
                }
            }
            let mut repl: Vec<Option<V>> = vec![None; self.insts.len()];
            let mut moved_to: Vec<(usize, u32)> = Vec::new();
            let mut touched_blocks: Vec<usize> = Vec::new();
            round_mark += 1;
            let cur_mark = round_mark;
            let mut round_changed = false;

            for (hkind, occs) in slots {
                if total_hoisted >= MAX_HOIST_TOTAL {
                    break;
                }
                if occs.len() < 2 {
                    continue;
                }
                let mut dom = occs[0].0;
                for &(ob, _) in &occs[1..] {
                    dom = lca(dom, ob);
                }
                if occs.iter().any(|&(ob, _)| ob == dom) {
                    continue;
                }
                let target_depth = loop_depth[dom];
                let max_depth_diff = match hkind {
                    HoistKind::AlwaysDeep | HoistKind::CBufferSafe | HoistKind::ReadOnlySrv => 12,
                    HoistKind::Always | HoistKind::NeedsCoverage => 4,
                };
                let eligible: Vec<(usize, u32)> = occs
                    .into_iter()
                    .filter(|&(ob, oi)| {
                        removed_mark[oi as usize] != cur_mark
                            && loop_depth[ob] == target_depth
                            && dom_depth[ob].saturating_sub(dom_depth[dom]) <= max_depth_diff
                            && (hkind != HoistKind::ReadOnlySrv
                                || (!reached_from_res_write[ob]
                                    && inst_pos[oi as usize] < first_res_write[ob]))
                    })
                    .collect();
                if eligible.len() < 2 {
                    continue;
                }
                if hkind == HoistKind::NeedsCoverage
                    && !all_forward_paths_hit(&self.blocks, dom, &eligible)
                {
                    continue;
                }
                if hkind == HoistKind::CBufferSafe
                    && may_follow_discard[dom]
                    && !all_forward_paths_hit(&self.blocks, dom, &eligible)
                {
                    continue;
                }
                if hkind == HoistKind::ReadOnlySrv {
                    if reached_from_res_write[dom] || first_res_write[dom] != usize::MAX {
                        continue;
                    }
                    let covered = all_forward_paths_hit(&self.blocks, dom, &eligible);
                    if !covered {
                        if may_follow_discard[dom] {
                            continue;
                        }
                        let first_i = eligible[0].1;
                        let handle_ok =
                            if let Op::Call(_, args) = &self.insts[first_i as usize].op
                                && let Some(&h) = args.get(1)
                            {
                                is_binding_handle(self, h) || {
                                    let base = unwrap_handle(self, h);
                                    deref_blocks.get(&base).is_some_and(|blks| {
                                        blks.iter().any(|&db| tree.dominates(db, dom))
                                    })
                                }
                            } else {
                                false
                            };
                        if !handle_ok {
                            continue;
                        }
                    }
                }
                let first_i = eligible[0].1;
                let mut operands_ready = true;
                for_each_operand(&self.insts[first_i as usize].op, |v| {
                    if let V::Inst(op) = v {
                        let ob = def_block[op as usize];
                        if ob == usize::MAX || !tree.dominates(ob, dom) {
                            operands_ready = false;
                        }
                    }
                });
                if !operands_ready {
                    continue;
                }
                let keep_id = first_i;
                let keep_b = eligible[0].0;
                removed_mark[keep_id as usize] = cur_mark;
                if touched_mark[keep_b] != cur_mark {
                    touched_mark[keep_b] = cur_mark;
                    touched_blocks.push(keep_b);
                }
                moved_to.push((dom, keep_id));
                def_block[keep_id as usize] = dom;
                inst_pos[keep_id as usize] = self.blocks[dom].body.len();
                for &(dup_b, dup_id) in &eligible[1..] {
                    removed_mark[dup_id as usize] = cur_mark;
                    if touched_mark[dup_b] != cur_mark {
                        touched_mark[dup_b] = cur_mark;
                        touched_blocks.push(dup_b);
                    }
                    repl[dup_id as usize] = Some(V::Inst(keep_id));
                }
                total_hoisted += 1;
                round_changed = true;
            }
            if !round_changed {
                break;
            }
            any_changed = true;
            // Single O(block_len) retain pass per touched block removes both
            // moved originals and replaced duplicates immediately.
            for tb in touched_blocks {
                self.blocks[tb]
                    .body
                    .retain(|&id| removed_mark[id as usize] != cur_mark);
            }
            for (to_dom, keep_id) in moved_to {
                self.blocks[to_dom].body.push(keep_id);
            }
            for &b in &tree.order {
                if let Some(Term::CondBr(c, t, f)) = self.blocks[b].term {
                    self.blocks[b].term = Some(Term::CondBr(resolve(&repl, c), t, f));
                }
                for &i in self.blocks[b].phis.iter().chain(&self.blocks[b].body) {
                    map_operands(&mut self.insts[i as usize].op, |v| resolve(&repl, v));
                }
            }
        }
        any_changed
    }

    /// [`FOLD`]: rewrites closed `i32` `Select`/`Phi` webs whose external value
    /// inputs are all `Bitcast(f32 -> i32)` or bit-preserving `i32` constants
    /// and whose external uses are all `Bitcast(i32 -> f32)` directly to `f32`,
    /// eliminating round-trip bitcasts across guarded float blocks and loops.
    fn rewrite_float_bitcast_webs(&mut self) -> bool {
        if self.blocks.is_empty() || self.insts.is_empty() {
            return false;
        }
        let Some(&f32_id) = self.type_ids.get(&TypeDef::Float) else {
            return false;
        };
        let Some(&i32_id) = self.type_ids.get(&TypeDef::Int(32)) else {
            return false;
        };
        let (f32_ty, i32_ty) = (Ty(f32_id), Ty(i32_id));
        let reached = self.reached();
        let n = self.insts.len();
        let mut ok = vec![false; n];
        let mut users: Vec<Vec<u32>> = vec![Vec::new(); n];
        let mut used_in_term = vec![false; n];
        let mut any_cand = false;

        for (b, blk) in self.blocks.iter().enumerate() {
            if !reached[b] {
                continue;
            }
            if let Some(Term::CondBr(V::Inst(c), ..)) = blk.term {
                used_in_term[c as usize] = true;
            }
            for &id in blk.phis.iter().chain(&blk.body) {
                let inst = &self.insts[id as usize];
                if inst.ty == i32_ty && matches!(inst.op, Op::Select(..) | Op::Phi(_)) {
                    ok[id as usize] = true;
                    any_cand = true;
                }
                for_each_operand(&inst.op, |v| {
                    if let V::Inst(op) = v {
                        users[op as usize].push(id);
                    }
                });
            }
        }
        if !any_cand {
            return false;
        }

        let is_f32_to_i32_cast = |this: &Self, v: V| -> Option<V> {
            let V::Inst(j) = v else { return None };
            if let Op::Cast(Cast::Bitcast, z) = this.insts[j as usize].op
                && this.type_of(z) == f32_ty
            {
                return Some(z);
            }
            None
        };
        let is_i32_const_or_undef = |this: &Self, v: V| -> bool {
            let V::Const(c) = v else { return false };
            match this.consts[c as usize].1 {
                Const::Int(bits) => Self::is_bit_preserving_f32_bits(bits as u32),
                Const::Undef => true,
                _ => false,
            }
        };
        let is_i32_to_f32_cast = |this: &Self, u: u32, target: u32| -> bool {
            let inst = &this.insts[u as usize];
            inst.ty == f32_ty
                && matches!(inst.op, Op::Cast(Cast::Bitcast, V::Inst(x)) if x == target)
        };

        let node_valid = |this: &Self, ok: &[bool], id: u32| -> bool {
            if used_in_term[id as usize] {
                return false;
            }
            let input_ok = |v: V| -> bool {
                if let V::Inst(j) = v
                    && ok[j as usize]
                {
                    return true;
                }
                is_f32_to_i32_cast(this, v).is_some() || is_i32_const_or_undef(this, v)
            };
            match &this.insts[id as usize].op {
                Op::Select(_, a, b) => {
                    if !input_ok(*a) || !input_ok(*b) {
                        return false;
                    }
                }
                Op::Phi(inc) => {
                    if inc.is_empty() || !inc.iter().all(|&(v, _)| input_ok(v)) {
                        return false;
                    }
                }
                _ => return false,
            }
            for &u in &users[id as usize] {
                if is_i32_to_f32_cast(this, u, id) {
                    continue;
                }
                if ok[u as usize] {
                    match &this.insts[u as usize].op {
                        Op::Select(c, _, _) if *c == V::Inst(id) => return false,
                        Op::Select(..) | Op::Phi(_) => continue,
                        _ => return false,
                    }
                }
                return false;
            }
            true
        };

        let mut work: Vec<u32> = Vec::new();
        for id in 0..n as u32 {
            if ok[id as usize] && !node_valid(self, &ok, id) {
                ok[id as usize] = false;
                work.push(id);
            }
        }
        while let Some(bad) = work.pop() {
            for &u in &users[bad as usize] {
                if ok[u as usize] && !node_valid(self, &ok, u) {
                    ok[u as usize] = false;
                    work.push(u);
                }
            }
            match &self.insts[bad as usize].op {
                Op::Select(_, a, b) => {
                    for v in [*a, *b] {
                        if let V::Inst(op) = v
                            && ok[op as usize]
                            && !node_valid(self, &ok, op)
                        {
                            ok[op as usize] = false;
                            work.push(op);
                        }
                    }
                }
                Op::Phi(inc) => {
                    let ops: Vec<u32> = inc
                        .iter()
                        .filter_map(|&(v, _)| match v {
                            V::Inst(op) if ok[op as usize] => Some(op),
                            _ => None,
                        })
                        .collect();
                    for op in ops {
                        if ok[op as usize] && !node_valid(self, &ok, op) {
                            ok[op as usize] = false;
                            work.push(op);
                        }
                    }
                }
                _ => {}
            }
        }

        let mut has_float = vec![false; n];
        let mut bfs: Vec<u32> = Vec::new();
        for id in 0..n as u32 {
            if !ok[id as usize] {
                continue;
            }
            let touches_in = match &self.insts[id as usize].op {
                Op::Select(_, a, b) => {
                    is_f32_to_i32_cast(self, *a).is_some()
                        || is_f32_to_i32_cast(self, *b).is_some()
                }
                Op::Phi(inc) => inc.iter().any(|&(v, _)| is_f32_to_i32_cast(self, v).is_some()),
                _ => false,
            };
            let touches_out = users[id as usize]
                .iter()
                .any(|&u| is_i32_to_f32_cast(self, u, id));
            if touches_in || touches_out {
                has_float[id as usize] = true;
                bfs.push(id);
            }
        }
        if bfs.is_empty() {
            return false;
        }
        while let Some(id) = bfs.pop() {
            for &u in &users[id as usize] {
                if ok[u as usize] && !has_float[u as usize] {
                    has_float[u as usize] = true;
                    bfs.push(u);
                }
            }
            match &self.insts[id as usize].op {
                Op::Select(_, a, b) => {
                    for v in [*a, *b] {
                        if let V::Inst(op) = v
                            && ok[op as usize]
                            && !has_float[op as usize]
                        {
                            has_float[op as usize] = true;
                            bfs.push(op);
                        }
                    }
                }
                Op::Phi(inc) => {
                    for &(v, _) in inc {
                        if let V::Inst(op) = v
                            && ok[op as usize]
                            && !has_float[op as usize]
                        {
                            has_float[op as usize] = true;
                            bfs.push(op);
                        }
                    }
                }
                _ => {}
            }
        }

        let mut repl: Vec<Option<V>> = vec![None; n];
        for id in 0..n as u32 {
            if !has_float[id as usize] {
                continue;
            }
            for &u in &users[id as usize] {
                if is_i32_to_f32_cast(self, u, id) {
                    repl[u as usize] = Some(V::Inst(id));
                }
            }
            let cur_op = self.insts[id as usize].op.clone();
            let map_val = |this: &mut Self, v: V| -> V {
                if let V::Inst(j) = v {
                    if has_float[j as usize] {
                        return v;
                    }
                    if let Op::Cast(Cast::Bitcast, z) = this.insts[j as usize].op
                        && this.type_of(z) == f32_ty
                    {
                        return z;
                    }
                }
                this.const_bitcast(v, i32_ty, f32_ty)
                    .expect("validated bitcastable i32 constant")
            };
            let new_op = match cur_op {
                Op::Select(c, a, b) => {
                    let a2 = map_val(self, a);
                    let b2 = map_val(self, b);
                    Op::Select(c, a2, b2)
                }
                Op::Phi(inc) => {
                    let inc2 = inc.into_iter().map(|(v, b)| (map_val(self, v), b)).collect();
                    Op::Phi(inc2)
                }
                other => other,
            };
            self.insts[id as usize].ty = f32_ty;
            self.insts[id as usize].op = new_op;
        }

        if repl.iter().any(Option::is_some) {
            for (b, blk) in self.blocks.iter_mut().enumerate() {
                if !reached[b] {
                    continue;
                }
                blk.body.retain(|&id| repl[id as usize].is_none());
                if let Some(Term::CondBr(c, t, f)) = blk.term {
                    blk.term = Some(Term::CondBr(resolve(&repl, c), t, f));
                }
            }
            let (blocks, insts) = (&self.blocks, &mut self.insts);
            for (b, blk) in blocks.iter().enumerate() {
                if !reached[b] {
                    continue;
                }
                for &i in blk.phis.iter().chain(&blk.body) {
                    map_operands(&mut insts[i as usize].op, |v| resolve(&repl, v));
                }
            }
        }
        true
    }

    /// [`FOLD`]: rewrites closed webs of `i32` `Op::Select` / `Op::Phi` whose
    /// low 16 bits come exclusively from native `half` values (via `ZExt(Bitcast(h, i16))`,
    /// optionally packed with high-16-bit lanes) or bit-preserving 16-bit constants,
    /// and whose external uses are all `Trunc(i32 -> i16)` consumed solely by
    /// `Bitcast(i16 -> half)`, keeping `half` values natively in `half` registers
    /// across branches and loop PHIs.
    fn rewrite_half_bitcast_webs(&mut self) -> bool {
        if self.blocks.is_empty() || self.insts.is_empty() {
            return false;
        }
        let Some(&f16_id) = self.type_ids.get(&TypeDef::Half) else {
            return false;
        };
        let Some(&i16_id) = self.type_ids.get(&TypeDef::Int(16)) else {
            return false;
        };
        let Some(&i32_id) = self.type_ids.get(&TypeDef::Int(32)) else {
            return false;
        };
        let (f16_ty, i16_ty, i32_ty) = (Ty(f16_id), Ty(i16_id), Ty(i32_id));
        let reached = self.reached();
        let n = self.insts.len();
        let mut ok = vec![false; n];
        let mut users: Vec<Vec<u32>> = vec![Vec::new(); n];
        let mut used_in_term = vec![false; n];
        let mut any_cand = false;

        for (b, blk) in self.blocks.iter().enumerate() {
            if !reached[b] {
                continue;
            }
            if let Some(Term::CondBr(V::Inst(c), ..)) = blk.term {
                used_in_term[c as usize] = true;
            }
            for &id in blk.phis.iter().chain(&blk.body) {
                let inst = &self.insts[id as usize];
                if inst.ty == i32_ty && matches!(inst.op, Op::Select(..) | Op::Phi(_)) {
                    ok[id as usize] = true;
                    any_cand = true;
                }
                for_each_operand(&inst.op, |v| {
                    if let V::Inst(op) = v {
                        users[op as usize].push(id);
                    }
                });
            }
        }
        if !any_cand {
            return false;
        }

        let is_hi16_only = |this: &Self, v: V| -> bool {
            if let Some((_, k)) = this.int_k(v) {
                return (k & 0xFFFF) == 0;
            }
            let V::Inst(si) = v else { return false };
            match this.insts[si as usize].op {
                Op::Bin(Bin::Shl, _, sh) => this.int_k(sh).is_some_and(|(_, k)| k >= 16),
                Op::Bin(Bin::And, a, b) => this
                    .int_k(a)
                    .or_else(|| this.int_k(b))
                    .is_some_and(|(_, k)| (k & 0xFFFF) == 0),
                _ => false,
            }
        };

        // Extracts a native `half` producing the low 16 bits of an `i32` SSA value.
        let extract_low_half = |this: &Self, mut v: V| -> Option<V> {
            for _ in 0..3 {
                let V::Inst(j) = v else { return None };
                match this.insts[j as usize].op {
                    Op::Cast(Cast::ZExt, inner) => {
                        let V::Inst(bi) = inner else { return None };
                        if let Op::Cast(Cast::Bitcast, h) = this.insts[bi as usize].op
                            && this.type_of(h) == f16_ty
                        {
                            return Some(h);
                        }
                        return None;
                    }
                    Op::Bin(Bin::And, a, b) => {
                        if this.int_k(b).is_some_and(|(_, k)| (k & 0xFFFF) == 0xFFFF) {
                            v = a;
                        } else if this.int_k(a).is_some_and(|(_, k)| (k & 0xFFFF) == 0xFFFF) {
                            v = b;
                        } else {
                            return None;
                        }
                    }
                    Op::Bin(Bin::Or, a, b) => {
                        if is_hi16_only(this, b) {
                            v = a;
                        } else if is_hi16_only(this, a) {
                            v = b;
                        } else {
                            return None;
                        }
                    }
                    _ => return None,
                }
            }
            None
        };

        let is_i32_half_const_or_undef = |this: &Self, v: V| -> bool {
            let V::Const(c) = v else { return false };
            match this.consts[c as usize].1 {
                Const::Int(bits) => Self::is_bit_preserving_f16_bits(bits as u16),
                Const::Undef => true,
                _ => false,
            }
        };

        // True if `u` is `Trunc(V::Inst(target), i16)` whose users are all `Bitcast(u, half)`.
        let is_trunc_to_half = |this: &Self, u: u32, target: u32| -> bool {
            if used_in_term[u as usize] {
                return false;
            }
            let inst = &this.insts[u as usize];
            if inst.ty != i16_ty
                || !matches!(inst.op, Op::Cast(Cast::Trunc, V::Inst(x)) if x == target)
            {
                return false;
            }
            !users[u as usize].is_empty()
                && users[u as usize].iter().all(|&bc| {
                    let bci = &this.insts[bc as usize];
                    bci.ty == f16_ty
                        && matches!(bci.op, Op::Cast(Cast::Bitcast, V::Inst(x)) if x == u)
                })
        };

        let node_valid = |this: &Self, ok: &[bool], id: u32| -> bool {
            if used_in_term[id as usize] {
                return false;
            }
            let input_ok = |v: V| -> bool {
                if let V::Inst(j) = v
                    && ok[j as usize]
                {
                    return true;
                }
                extract_low_half(this, v).is_some() || is_i32_half_const_or_undef(this, v)
            };
            match &this.insts[id as usize].op {
                Op::Select(_, a, b) => {
                    if !input_ok(*a) || !input_ok(*b) {
                        return false;
                    }
                }
                Op::Phi(inc) => {
                    if inc.is_empty() || !inc.iter().all(|&(v, _)| input_ok(v)) {
                        return false;
                    }
                }
                _ => return false,
            }
            for &u in &users[id as usize] {
                if is_trunc_to_half(this, u, id) {
                    continue;
                }
                if ok[u as usize] {
                    match &this.insts[u as usize].op {
                        Op::Select(c, _, _) if *c == V::Inst(id) => return false,
                        Op::Select(..) | Op::Phi(_) => continue,
                        _ => return false,
                    }
                }
                return false;
            }
            true
        };

        let mut work: Vec<u32> = Vec::new();
        for id in 0..n as u32 {
            if ok[id as usize] && !node_valid(self, &ok, id) {
                ok[id as usize] = false;
                work.push(id);
            }
        }
        while let Some(bad) = work.pop() {
            for &u in &users[bad as usize] {
                if ok[u as usize] && !node_valid(self, &ok, u) {
                    ok[u as usize] = false;
                    work.push(u);
                }
            }
            match &self.insts[bad as usize].op {
                Op::Select(_, a, b) => {
                    for v in [*a, *b] {
                        if let V::Inst(op) = v
                            && ok[op as usize]
                            && !node_valid(self, &ok, op)
                        {
                            ok[op as usize] = false;
                            work.push(op);
                        }
                    }
                }
                Op::Phi(inc) => {
                    let ops: Vec<u32> = inc
                        .iter()
                        .filter_map(|&(v, _)| match v {
                            V::Inst(op) if ok[op as usize] => Some(op),
                            _ => None,
                        })
                        .collect();
                    for op in ops {
                        if ok[op as usize] && !node_valid(self, &ok, op) {
                            ok[op as usize] = false;
                            work.push(op);
                        }
                    }
                }
                _ => {}
            }
        }

        let mut has_half = vec![false; n];
        let mut bfs: Vec<u32> = Vec::new();
        for id in 0..n as u32 {
            if !ok[id as usize] {
                continue;
            }
            let touches_in = match &self.insts[id as usize].op {
                Op::Select(_, a, b) => {
                    extract_low_half(self, *a).is_some() || extract_low_half(self, *b).is_some()
                }
                Op::Phi(inc) => inc.iter().any(|&(v, _)| extract_low_half(self, v).is_some()),
                _ => false,
            };
            let touches_out = users[id as usize]
                .iter()
                .any(|&u| is_trunc_to_half(self, u, id));
            if touches_in || touches_out {
                has_half[id as usize] = true;
                bfs.push(id);
            }
        }
        if bfs.is_empty() {
            return false;
        }
        while let Some(id) = bfs.pop() {
            for &u in &users[id as usize] {
                if ok[u as usize] && !has_half[u as usize] {
                    has_half[u as usize] = true;
                    bfs.push(u);
                }
            }
            match &self.insts[id as usize].op {
                Op::Select(_, a, b) => {
                    for v in [*a, *b] {
                        if let V::Inst(op) = v
                            && ok[op as usize]
                            && !has_half[op as usize]
                        {
                            has_half[op as usize] = true;
                            bfs.push(op);
                        }
                    }
                }
                Op::Phi(inc) => {
                    for &(v, _) in inc {
                        if let V::Inst(op) = v
                            && ok[op as usize]
                            && !has_half[op as usize]
                        {
                            has_half[op as usize] = true;
                            bfs.push(op);
                        }
                    }
                }
                _ => {}
            }
        }

        let mut repl: Vec<Option<V>> = vec![None; n];
        let mut drop_trunc = vec![false; n];
        for id in 0..n as u32 {
            if !has_half[id as usize] {
                continue;
            }
            for &u in &users[id as usize] {
                if is_trunc_to_half(self, u, id) {
                    drop_trunc[u as usize] = true;
                    for &bc in &users[u as usize] {
                        repl[bc as usize] = Some(V::Inst(id));
                    }
                }
            }
            let cur_op = self.insts[id as usize].op.clone();
            let map_val = |this: &mut Self, v: V| -> V {
                if let V::Inst(j) = v
                    && has_half[j as usize]
                {
                    return v;
                }
                if let Some(h) = extract_low_half(this, v) {
                    return h;
                }
                if let V::Const(c) = v {
                    return match this.consts[c as usize].1 {
                        Const::Int(bits) => this.f16(bits as u16),
                        Const::Undef => this.undef(f16_ty),
                        _ => unreachable!("validated half-web constant"),
                    };
                }
                unreachable!("validated half-web operand")
            };
            let new_op = match cur_op {
                Op::Select(c, a, b) => {
                    let a2 = map_val(self, a);
                    let b2 = map_val(self, b);
                    Op::Select(c, a2, b2)
                }
                Op::Phi(inc) => {
                    let inc2 = inc.into_iter().map(|(v, b)| (map_val(self, v), b)).collect();
                    Op::Phi(inc2)
                }
                other => other,
            };
            self.insts[id as usize].ty = f16_ty;
            self.insts[id as usize].op = new_op;
        }

        if repl.iter().any(Option::is_some) || drop_trunc.iter().any(|&d| d) {
            for (b, blk) in self.blocks.iter_mut().enumerate() {
                if !reached[b] {
                    continue;
                }
                blk.body
                    .retain(|&id| repl[id as usize].is_none() && !drop_trunc[id as usize]);
                if let Some(Term::CondBr(c, t, f)) = blk.term {
                    blk.term = Some(Term::CondBr(resolve(&repl, c), t, f));
                }
            }
            let (blocks, insts) = (&self.blocks, &mut self.insts);
            for (b, blk) in blocks.iter().enumerate() {
                if !reached[b] {
                    continue;
                }
                for &i in blk.phis.iter().chain(&blk.body) {
                    map_operands(&mut insts[i as usize].op, |v| resolve(&repl, v));
                }
            }
        }
        true
    }

    /// [`LOADS`]: within each store/barrier-free segment of a basic block,
    /// merges contiguous read-only `dx.op.rawBufferLoad.{f32,i32}` calls
    /// (`mask in {1, 3, 7}`, `elementOffset = undef`, `align >= 4`) on the same
    /// handle & provably non-wrapping base into a single 64/96/128-bit load
    /// (`mask = 3/7/15`, `align = 4`), remapping downstream `Extract` indices.
    fn coalesce_raw_loads(&mut self) -> bool {
        if self.blocks.is_empty() || self.insts.is_empty() {
            return false;
        }
        let effects = self.effects();
        let reached = self.reached();
        let n = self.insts.len();

        let mut only_data_extracts = vec![true; n];
        for (b, blk) in self.blocks.iter().enumerate() {
            if !reached[b] {
                continue;
            }
            if let Some(Term::CondBr(V::Inst(c), ..)) = blk.term {
                only_data_extracts[c as usize] = false;
            }
            for &id in blk.phis.iter().chain(&blk.body) {
                match &self.insts[id as usize].op {
                    Op::Extract(V::Inst(src), k) if *k < 4 => {}
                    other => for_each_operand(other, |v| {
                        if let V::Inst(op) = v {
                            only_data_extracts[op as usize] = false;
                        }
                    }),
                }
            }
        }

        let base_align_shift = |this: &Self, v: V| -> u32 {
            let V::Inst(id) = v else { return 0 };
            match this.insts[id as usize].op {
                Op::Bin(Bin::Shl, _, sh) => this
                    .int_k(sh)
                    .map_or(0, |(_, s)| (s as u32).min(31)),
                Op::Bin(Bin::And, a, b) => this
                    .int_k(a)
                    .or_else(|| this.int_k(b))
                    .map_or(0, |(_, m)| (m as u32).trailing_zeros()),
                _ => 0,
            }
        };
        let base_max_u32 = |this: &Self, v: V| -> Option<u32> {
            if let Some((32, k)) = this.int_k(v) {
                return Some(k as u32);
            }
            let V::Inst(id) = v else { return None };
            match &this.insts[id as usize].op {
                Op::Bin(Bin::And, a, b) => this
                    .int_k(*a)
                    .or_else(|| this.int_k(*b))
                    .map(|(_, m)| m as u32),
                Op::Bin(Bin::LShr, _, sh) => {
                    let s = this.int_k(*sh)?.1 as u32;
                    (s > 0 && s < 32).then(|| u32::MAX >> s)
                }
                Op::Cast(Cast::ZExt, inner) => {
                    let bits = this.int_bits(this.type_of(*inner))?;
                    (bits < 32).then(|| (1u32 << bits) - 1)
                }
                Op::Call(f, args)
                    if this.funcs[*f as usize].name == "dx.op.binary.i32"
                        && args.len() == 3
                        && this.int_k(args[0]) == Some((32, 40)) =>
                {
                    this.int_k(args[1])
                        .or_else(|| this.int_k(args[2]))
                        .map(|(_, m)| m as u32)
                }
                _ => None,
            }
        };

        #[derive(Clone, Copy, PartialEq, Eq, Hash)]
        enum AddrKey {
            Const,
            Aligned { base: V, shift: u32, lane: u32 },
            Bounded { base: V, max_base: u32 },
        }

        let split_base_off = |this: &Self, u: V| -> (Option<V>, u32) {
            if let Some((32, k)) = this.int_k(u) {
                return (None, k as u32);
            }
            if let V::Inst(id) = u {
                match this.insts[id as usize].op {
                    Op::Bin(Bin::Add, a, b) => {
                        if let Some((32, k)) = this.int_k(b) {
                            return (Some(a), k as u32);
                        }
                        if let Some((32, k)) = this.int_k(a) {
                            return (Some(b), k as u32);
                        }
                    }
                    Op::Bin(Bin::Or, a, b) => {
                        if let Some((32, k)) = this.int_k(b)
                            && (k as u32) < (1u32 << base_align_shift(this, a).min(16))
                        {
                            return (Some(a), k as u32);
                        }
                        if let Some((32, k)) = this.int_k(a)
                            && (k as u32) < (1u32 << base_align_shift(this, b).min(16))
                        {
                            return (Some(b), k as u32);
                        }
                    }
                    _ => {}
                }
            }
            (Some(u), 0)
        };

        let classify_addr = |this: &Self, idx: V| -> Option<(AddrKey, u32)> {
            let (base_opt, off) = split_base_off(this, idx);
            if (off & 3) != 0 {
                return None;
            }
            match base_opt {
                None => Some((AddrKey::Const, off)),
                Some(base) => {
                    let shift = base_align_shift(this, base);
                    if shift >= 3 && shift < 31 {
                        return Some((
                            AddrKey::Aligned {
                                base,
                                shift,
                                lane: off >> shift,
                            },
                            off,
                        ));
                    }
                    if off <= 65520
                        && let Some(max_base) = base_max_u32(this, base)
                        && max_base <= u32::MAX - 65536
                    {
                        return Some((AddrKey::Bounded { base, max_base }, off));
                    }
                    None
                }
            }
        };

        struct Cand {
            id: u32,
            pos: usize,
            func: u32,
            handle: V,
            key: AddrKey,
            off: u32,
            dwords: u32,
        }

        let mut widen_mask: HashMap<u32, u8> = HashMap::new();
        let mut absorbed: HashMap<u32, (u32, u32)> = HashMap::new();
        let mut drop_loads: HashSet<u32> = HashSet::new();

        let flush_segment = |seg: &mut Vec<Cand>,
                             widen_mask: &mut HashMap<u32, u8>,
                             absorbed: &mut HashMap<u32, (u32, u32)>,
                             drop_loads: &mut HashSet<u32>| {
            if seg.len() < 2 {
                seg.clear();
                return;
            }
            let mut groups: HashMap<(u32, V, AddrKey), Vec<usize>> = HashMap::new();
            for (idx, c) in seg.iter().enumerate() {
                groups
                    .entry((c.func, c.handle, c.key))
                    .or_default()
                    .push(idx);
            }
            for (_, mut idxs) in groups {
                if idxs.len() < 2 {
                    continue;
                }
                idxs.sort_by_key(|&k| (seg[k].off, seg[k].pos));
                let mut i = 0;
                while i < idxs.len() {
                    let first = &seg[idxs[i]];
                    let start_off = first.off;
                    let mut end_off = start_off.saturating_add(first.dwords * 4);
                    let mut run = vec![idxs[i]];
                    let mut j = i + 1;
                    while j < idxs.len() {
                        let cur = &seg[idxs[j]];
                        if cur.off == end_off
                            && cur.pos > first.pos
                            && let Some(next_end) = end_off.checked_add(cur.dwords * 4)
                            && next_end - start_off <= 16
                        {
                            let span_ok = match first.key {
                                AddrKey::Const => true,
                                AddrKey::Aligned { shift, lane, .. } => {
                                    ((next_end - 1) >> shift) == lane
                                }
                                AddrKey::Bounded { max_base, .. } => {
                                    u64::from(max_base) + u64::from(next_end)
                                        <= u64::from(u32::MAX)
                                }
                            };
                            if span_ok {
                                end_off = next_end;
                                run.push(idxs[j]);
                                j += 1;
                                continue;
                            }
                        }
                        break;
                    }
                    if run.len() >= 2 {
                        let total_dwords = (end_off - start_off) / 4;
                        let keep_id = seg[run[0]].id;
                        widen_mask.insert(keep_id, (1u8 << total_dwords) - 1);
                        for &r_idx in &run[1..] {
                            let c = &seg[r_idx];
                            let delta = (c.off - start_off) / 4;
                            absorbed.insert(c.id, (keep_id, delta));
                            drop_loads.insert(c.id);
                        }
                    }
                    i = j;
                }
            }
            seg.clear();
        };

        let mut seg: Vec<Cand> = Vec::new();
        for (b, blk) in self.blocks.iter().enumerate() {
            if !reached[b] {
                continue;
            }
            seg.clear();
            for (pos, &id) in blk.body.iter().enumerate() {
                if let Op::Call(f, args) = &self.insts[id as usize].op {
                    let eff = self.class(&effects, id);
                    if eff == Effect::Writes {
                        let wk = write_kind(&self.funcs[*f as usize]);
                        let flush = match wk {
                            WriteKind::OutputOnly => false,
                            WriteKind::ResourceMemory | WriteKind::All => true,
                            WriteKind::Barrier => {
                                let mode = if args.len() == 2
                                    && self.int_k(args[0]).is_some_and(|(_, op)| op == 80)
                                {
                                    self.int_k(args[1]).map(|(_, m)| m)
                                } else {
                                    None
                                };
                                mode.is_none_or(|m| m & (1 | 2 | 4) != 0)
                            }
                        };
                        if flush {
                            flush_segment(&mut seg, &mut widen_mask, &mut absorbed, &mut drop_loads);
                        }
                        continue;
                    }
                    let fname = self.funcs[*f as usize].name.as_str();
                    if (fname == "dx.op.rawBufferLoad.f32" || fname == "dx.op.rawBufferLoad.i32")
                        && args.len() == 6
                        && only_data_extracts[id as usize]
                        && self.int_k(args[0]) == Some((32, 139))
                        && matches!(args[3], V::Const(c) if matches!(self.consts[c as usize].1, Const::Undef))
                        && self.int_k(args[5]).is_some_and(|(_, al)| al >= 4)
                    {
                        let dwords = match self.int_k(args[4]).map(|(_, m)| m) {
                            Some(1) => 1,
                            Some(3) => 2,
                            Some(7) => 3,
                            _ => continue,
                        };
                        if !self.is_readonly_srv_handle(args[1]) && !self.fixed_read(id, false) {
                            continue;
                        }
                        if let Some((key, off)) = classify_addr(self, args[2]) {
                            seg.push(Cand {
                                id,
                                pos,
                                func: *f,
                                handle: args[1],
                                key,
                                off,
                                dwords,
                            });
                        }
                    }
                }
            }
            flush_segment(&mut seg, &mut widen_mask, &mut absorbed, &mut drop_loads);
        }

        if drop_loads.is_empty() {
            return false;
        }
        let align4 = self.i32(4);
        for (keep_id, new_mask) in widen_mask {
            let m_val = self.i8(new_mask);
            if let Op::Call(_, ref mut args) = self.insts[keep_id as usize].op {
                args[4] = m_val;
                args[5] = align4;
            }
        }
        for (b, blk) in self.blocks.iter_mut().enumerate() {
            if !reached[b] {
                continue;
            }
            blk.body.retain(|id| !drop_loads.contains(id));
        }
        for (b, blk) in self.blocks.iter().enumerate() {
            if !reached[b] {
                continue;
            }
            for &id in &blk.body {
                if let Op::Extract(V::Inst(src), k) = self.insts[id as usize].op
                    && let Some(&(keep_id, delta)) = absorbed.get(&src)
                {
                    self.insts[id as usize].op = Op::Extract(V::Inst(keep_id), delta + k);
                }
            }
        }
        true
    }

    /// When an instruction's result is only observed under a conjunction of `i1`
    /// guards (or a single negated guard), any pure, non-trapping, per-lane
    /// instruction feeding it may unwrap matching or logically implied
    /// `select(c, t, f)` operands directly to `t` (or `f`) and fold implied `i1`
    /// operands to constants.
    fn simplify_guarded_uses(&mut self) -> bool {
        const MAX_CONJ: usize = 8;

        #[derive(Debug, Clone, Copy, PartialEq, Eq)]
        struct Conj {
            items: [u32; MAX_CONJ],
            len: u8,
        }

        impl Conj {
            const EMPTY: Self = Self {
                items: [0; MAX_CONJ],
                len: 0,
            };

            fn contains(&self, id: u32) -> bool {
                self.items[..self.len as usize].binary_search(&id).is_ok()
            }

            fn insert(&mut self, id: u32) {
                let slice = &self.items[..self.len as usize];
                if let Err(pos) = slice.binary_search(&id)
                    && (self.len as usize) < MAX_CONJ
                {
                    let len = self.len as usize;
                    self.items.copy_within(pos..len, pos + 1);
                    self.items[pos] = id;
                    self.len += 1;
                }
            }

            fn from_value(insts: &[super::Inst], v: V) -> Self {
                let mut out = Self::EMPTY;
                let mut stack = [(v, 8u8); 16];
                let mut sp = 1usize;
                while sp > 0 {
                    sp -= 1;
                    let (cur, depth) = stack[sp];
                    let V::Inst(id) = cur else { continue };
                    if depth > 0
                        && let Op::Bin(Bin::And, a, b) = insts[id as usize].op
                        && sp + 2 <= stack.len()
                    {
                        stack[sp] = (b, depth - 1);
                        stack[sp + 1] = (a, depth - 1);
                        sp += 2;
                    } else {
                        out.insert(id);
                    }
                }
                out
            }

            fn intersect(self, other: Self) -> Self {
                let mut out = Self::EMPTY;
                let (mut i, mut j) = (0usize, 0usize);
                let (a, b) = (
                    &self.items[..self.len as usize],
                    &other.items[..other.len as usize],
                );
                while i < a.len() && j < b.len() {
                    match a[i].cmp(&b[j]) {
                        std::cmp::Ordering::Less => i += 1,
                        std::cmp::Ordering::Greater => j += 1,
                        std::cmp::Ordering::Equal => {
                            out.items[out.len as usize] = a[i];
                            out.len += 1;
                            i += 1;
                            j += 1;
                        }
                    }
                }
                out
            }

            fn union(mut self, other: Self) -> Self {
                for &id in &other.items[..other.len as usize] {
                    self.insert(id);
                }
                self
            }

            fn filter_dom(self, def_block: &[usize], tree: &Tree, b: usize) -> Self {
                let mut out = Self::EMPTY;
                for &id in &self.items[..self.len as usize] {
                    let gb = def_block[id as usize];
                    if gb != usize::MAX && gb != b && tree.dominates(gb, b) {
                        out.items[out.len as usize] = id;
                        out.len += 1;
                    }
                }
                out
            }
        }

        #[derive(Debug, Clone, Copy, PartialEq, Eq)]
        enum Demand {
            Unused,
            UnderTrue(Conj),
            UnderFalse(u32),
            Any,
        }

        impl Demand {
            fn join(self, other: Self) -> Self {
                match (self, other) {
                    (Self::Unused, x) | (x, Self::Unused) => x,
                    (Self::UnderTrue(a), Self::UnderTrue(b)) => {
                        let inter = a.intersect(b);
                        if inter.len > 0 {
                            Self::UnderTrue(inter)
                        } else {
                            Self::Any
                        }
                    }
                    (Self::UnderFalse(a), Self::UnderFalse(b)) if a == b => Self::UnderFalse(a),
                    _ => Self::Any,
                }
            }
        }

        fn implied_true(insts: &[super::Inst], v: V, s: &Conj, depth: u8) -> bool {
            let V::Inst(id) = v else { return false };
            if s.contains(id) {
                return true;
            }
            if depth == 0 {
                return false;
            }
            match insts[id as usize].op {
                Op::Bin(Bin::And, a, b) => {
                    implied_true(insts, a, s, depth - 1) && implied_true(insts, b, s, depth - 1)
                }
                Op::Bin(Bin::Or, a, b) => {
                    implied_true(insts, a, s, depth - 1) || implied_true(insts, b, s, depth - 1)
                }
                _ => false,
            }
        }

        fn implied_false_from_true(
            insts: &[super::Inst],
            types: &[TypeDef],
            consts: &[(Ty, Const)],
            v: V,
            s: &Conj,
            depth: u8,
        ) -> bool {
            let V::Inst(id) = v else { return false };
            if depth == 0 {
                return false;
            }
            match insts[id as usize].op {
                Op::Bin(Bin::Xor, a, b)
                    if matches!(types[insts[id as usize].ty.0 as usize], TypeDef::Int(1)) =>
                {
                    let is_true = |x: V| match x {
                        V::Const(c) => matches!(
                            consts.get(c as usize),
                            Some((t, Const::Int(k)))
                                if matches!(types[t.0 as usize], TypeDef::Int(1)) && (*k & 1) != 0
                        ),
                        _ => false,
                    };
                    (is_true(b) && implied_true(insts, a, s, depth - 1))
                        || (is_true(a) && implied_true(insts, b, s, depth - 1))
                }
                Op::Bin(Bin::And, a, b) => {
                    implied_false_from_true(insts, types, consts, a, s, depth - 1)
                        || implied_false_from_true(insts, types, consts, b, s, depth - 1)
                }
                _ => false,
            }
        }

        fn implied_false_from_false(insts: &[super::Inst], v: V, g_false: u32, depth: u8) -> bool {
            let V::Inst(id) = v else { return false };
            if id == g_false {
                return true;
            }
            if depth == 0 {
                return false;
            }
            if let Op::Bin(Bin::And, a, b) = insts[id as usize].op {
                return implied_false_from_false(insts, a, g_false, depth - 1)
                    || implied_false_from_false(insts, b, g_false, depth - 1);
            }
            false
        }

        fn implied_cond(
            insts: &[super::Inst],
            types: &[TypeDef],
            consts: &[(Ty, Const)],
            c: V,
            d: Demand,
        ) -> Option<bool> {
            match d {
                Demand::UnderTrue(ref s) if implied_true(insts, c, s, 8) => Some(true),
                Demand::UnderTrue(ref s)
                    if implied_false_from_true(insts, types, consts, c, s, 8) =>
                {
                    Some(false)
                }
                Demand::UnderFalse(gf) if implied_false_from_false(insts, c, gf, 8) => Some(false),
                _ => None,
            }
        }

        fn unwrap_select(
            insts: &[super::Inst],
            types: &[TypeDef],
            consts: &[(Ty, Const)],
            mut v: V,
            d: Demand,
        ) -> V {
            while let V::Inst(s) = v
                && let Op::Select(c, t, f) = insts[s as usize].op
                && let Some(want) = implied_cond(insts, types, consts, c, d)
            {
                v = if want { t } else { f };
            }
            v
        }

        fn can_propagate(
            insts: &[super::Inst],
            types: &[TypeDef],
            funcs: &[Func],
            effects: &[Effect],
            i: u32,
        ) -> bool {
            let inst = &insts[i as usize];
            match &inst.op {
                Op::Bin(Bin::UDiv | Bin::SDiv | Bin::URem, _, _)
                    if matches!(types[inst.ty.0 as usize], TypeDef::Int(_)) =>
                {
                    false
                }
                Op::Bin(..) | Op::Cmp(..) | Op::Cast(..) | Op::Extract(..) | Op::Select(..) => true,
                Op::Call(f, _) => {
                    if effects[*f as usize] != Effect::Pure {
                        return false;
                    }
                    let name = funcs[*f as usize].name.as_str();
                    let name = name.strip_prefix("dx.op.").unwrap_or(name);
                    Module::is_speculatable_pure_call(name)
                }
                _ => false,
            }
        }

        if self.blocks.is_empty() || self.insts.is_empty() {
            return false;
        }
        let tree = self.dominator_tree();
        let effects = self.effects();
        let mut def_block = vec![usize::MAX; self.insts.len()];
        for &b in &tree.order {
            for &i in self.blocks[b].phis.iter().chain(&self.blocks[b].body) {
                def_block[i as usize] = b;
            }
        }

        let mut demand = vec![Demand::Unused; self.insts.len()];
        let mut in_work = vec![false; self.insts.len()];
        let mut work: Vec<u32> = Vec::new();
        let push = |demand: &mut [Demand],
                    in_work: &mut [bool],
                    work: &mut Vec<u32>,
                    v: V,
                    d: Demand| {
            if let V::Inst(idx) = v {
                let u = idx as usize;
                if def_block[u] != usize::MAX {
                    let merged = demand[u].join(d);
                    if merged != demand[u] {
                        demand[u] = merged;
                        if !in_work[u] {
                            in_work[u] = true;
                            work.push(idx);
                        }
                    }
                }
            }
        };

        for &b in &tree.order {
            for &i in &self.blocks[b].body {
                if self.has_effect(&effects, i) {
                    push(&mut demand, &mut in_work, &mut work, V::Inst(i), Demand::Any);
                }
            }
            if let Some(Term::CondBr(c, ..)) = self.blocks[b].term {
                push(&mut demand, &mut in_work, &mut work, c, Demand::Any);
            }
        }

        while let Some(i) = work.pop() {
            in_work[i as usize] = false;
            let d = demand[i as usize];
            match &self.insts[i as usize].op {
                Op::Select(c, t, f) => {
                    if let Some(want) =
                        implied_cond(&self.insts, &self.types, &self.consts, *c, d)
                    {
                        push(&mut demand, &mut in_work, &mut work, *c, Demand::Any);
                        let active = if want { *t } else { *f };
                        push(&mut demand, &mut in_work, &mut work, active, d);
                    } else {
                        match d {
                            Demand::UnderTrue(s) => {
                                push(&mut demand, &mut in_work, &mut work, *c, d);
                                let c_conj = Conj::from_value(&self.insts, *c);
                                let td = Demand::UnderTrue(s.union(c_conj));
                                push(&mut demand, &mut in_work, &mut work, *t, td);
                                push(&mut demand, &mut in_work, &mut work, *f, d);
                            }
                            Demand::UnderFalse(_) => {
                                push(&mut demand, &mut in_work, &mut work, *c, d);
                                push(&mut demand, &mut in_work, &mut work, *t, d);
                                push(&mut demand, &mut in_work, &mut work, *f, d);
                            }
                            Demand::Any => {
                                push(&mut demand, &mut in_work, &mut work, *c, Demand::Any);
                                let c_conj = Conj::from_value(&self.insts, *c);
                                let td = if c_conj.len > 0 {
                                    Demand::UnderTrue(c_conj)
                                } else {
                                    Demand::Any
                                };
                                let fd = match *c {
                                    V::Inst(cid) => Demand::UnderFalse(cid),
                                    _ => Demand::Any,
                                };
                                push(&mut demand, &mut in_work, &mut work, *t, td);
                                push(&mut demand, &mut in_work, &mut work, *f, fd);
                            }
                            Demand::Unused => {}
                        }
                    }
                }
                Op::Bin(Bin::And, a, b)
                    if matches!(
                        self.types[self.insts[i as usize].ty.0 as usize],
                        TypeDef::Int(1)
                    ) =>
                {
                    let (first, second) = if *a <= *b { (*a, *b) } else { (*b, *a) };
                    push(&mut demand, &mut in_work, &mut work, first, d);
                    let f_conj = Conj::from_value(&self.insts, first);
                    let second_d = match d {
                        Demand::UnderTrue(s) => Demand::UnderTrue(s.union(f_conj)),
                        Demand::Any if f_conj.len > 0 => Demand::UnderTrue(f_conj),
                        _ => d,
                    };
                    push(&mut demand, &mut in_work, &mut work, second, second_d);
                }
                Op::Phi(inc) => {
                    let pb = def_block[i as usize];
                    let prop = match d {
                        Demand::UnderTrue(s) => {
                            let dom = s.filter_dom(&def_block, &tree, pb);
                            if dom.len > 0 {
                                Demand::UnderTrue(dom)
                            } else {
                                Demand::Any
                            }
                        }
                        Demand::UnderFalse(gf) => {
                            let gb = def_block[gf as usize];
                            if gb != usize::MAX && gb != pb && tree.dominates(gb, pb) {
                                Demand::UnderFalse(gf)
                            } else {
                                Demand::Any
                            }
                        }
                        _ => Demand::Any,
                    };
                    for &(v, _) in inc {
                        push(&mut demand, &mut in_work, &mut work, v, prop);
                    }
                }
                op => {
                    let prop =
                        if can_propagate(&self.insts, &self.types, &self.funcs, &effects, i) {
                            d
                        } else {
                            Demand::Any
                        };
                    for_each_operand(op, |v| {
                        push(&mut demand, &mut in_work, &mut work, v, prop);
                    });
                }
            }
        }

        if !demand
            .iter()
            .any(|d| matches!(d, Demand::UnderTrue(_) | Demand::UnderFalse(_)))
        {
            return false;
        }
        let (true_k, false_k) = (self.bool(true), self.bool(false));
        let subst_val = |insts: &[super::Inst],
                         types: &[TypeDef],
                         consts: &[(Ty, Const)],
                         v: V,
                         d: Demand|
         -> V {
            let nv = unwrap_select(insts, types, consts, v, d);
            match implied_cond(insts, types, consts, nv, d) {
                Some(true) => true_k,
                Some(false) => false_k,
                None => nv,
            }
        };
        let mut changed = false;

        for &b in &tree.order {
            for n in 0..self.blocks[b].phis.len() {
                let p = self.blocks[b].phis[n];
                let pd = match demand[p as usize] {
                    Demand::UnderTrue(s) => {
                        let dom = s.filter_dom(&def_block, &tree, b);
                        if dom.len > 0 {
                            Demand::UnderTrue(dom)
                        } else {
                            continue;
                        }
                    }
                    Demand::UnderFalse(gf) => {
                        let gb = def_block[gf as usize];
                        if gb != usize::MAX && gb != b && tree.dominates(gb, b) {
                            Demand::UnderFalse(gf)
                        } else {
                            continue;
                        }
                    }
                    _ => continue,
                };
                let Op::Phi(ref inc) = self.insts[p as usize].op else {
                    continue;
                };
                let mut updated: Option<Vec<(V, usize)>> = None;
                for (idx, &(v, _)) in inc.iter().enumerate() {
                    let nv = subst_val(&self.insts, &self.types, &self.consts, v, pd);
                    if nv != v {
                        let buf = updated.get_or_insert_with(|| inc.clone());
                        buf[idx].0 = nv;
                    }
                }
                if let Some(buf) = updated {
                    self.insts[p as usize].op = Op::Phi(buf);
                    changed = true;
                }
            }
        }

        for &b in tree.order.iter().rev() {
            for n in (0..self.blocks[b].body.len()).rev() {
                let i = self.blocks[b].body[n];
                let d = demand[i as usize];
                if d == Demand::Unused {
                    continue;
                }
                match self.insts[i as usize].op {
                    Op::Select(c, t, f) => {
                        if implied_cond(&self.insts, &self.types, &self.consts, c, d).is_some() {
                            continue;
                        }
                        match d {
                            Demand::UnderTrue(s) => {
                                let c_conj = Conj::from_value(&self.insts, c);
                                let td = Demand::UnderTrue(s.union(c_conj));
                                let nc = subst_val(&self.insts, &self.types, &self.consts, c, d);
                                let nt = subst_val(&self.insts, &self.types, &self.consts, t, td);
                                let nf = subst_val(&self.insts, &self.types, &self.consts, f, d);
                                if (nc, nt, nf) != (c, t, f) {
                                    self.insts[i as usize].op = Op::Select(nc, nt, nf);
                                    changed = true;
                                }
                            }
                            Demand::UnderFalse(_) => {
                                let nc = subst_val(&self.insts, &self.types, &self.consts, c, d);
                                let nt = subst_val(&self.insts, &self.types, &self.consts, t, d);
                                let nf = subst_val(&self.insts, &self.types, &self.consts, f, d);
                                if (nc, nt, nf) != (c, t, f) {
                                    self.insts[i as usize].op = Op::Select(nc, nt, nf);
                                    changed = true;
                                }
                            }
                            Demand::Any => {
                                let c_conj = Conj::from_value(&self.insts, c);
                                let nt = if c_conj.len > 0 {
                                    subst_val(
                                        &self.insts,
                                        &self.types,
                                        &self.consts,
                                        t,
                                        Demand::UnderTrue(c_conj),
                                    )
                                } else {
                                    t
                                };
                                let nf = match c {
                                    V::Inst(cid) => subst_val(
                                        &self.insts,
                                        &self.types,
                                        &self.consts,
                                        f,
                                        Demand::UnderFalse(cid),
                                    ),
                                    _ => f,
                                };
                                if (nt, nf) != (t, f) {
                                    self.insts[i as usize].op = Op::Select(c, nt, nf);
                                    changed = true;
                                }
                            }
                            Demand::Unused => {}
                        }
                    }
                    Op::Bin(Bin::And, a, b)
                        if matches!(
                            self.types[self.insts[i as usize].ty.0 as usize],
                            TypeDef::Int(1)
                        ) =>
                    {
                        let (a_is_first, first, second) = if a <= b {
                            (true, a, b)
                        } else {
                            (false, b, a)
                        };
                        let f_conj = Conj::from_value(&self.insts, first);
                        let second_d = match d {
                            Demand::UnderTrue(s) => Demand::UnderTrue(s.union(f_conj)),
                            Demand::Any if f_conj.len > 0 => Demand::UnderTrue(f_conj),
                            _ => d,
                        };
                        let nfirst = match d {
                            Demand::UnderTrue(_) | Demand::UnderFalse(_) => {
                                subst_val(&self.insts, &self.types, &self.consts, first, d)
                            }
                            _ => first,
                        };
                        let nsecond = match second_d {
                            Demand::UnderTrue(_) | Demand::UnderFalse(_) => {
                                subst_val(&self.insts, &self.types, &self.consts, second, second_d)
                            }
                            _ => second,
                        };
                        let (na, nb) = if a_is_first {
                            (nfirst, nsecond)
                        } else {
                            (nsecond, nfirst)
                        };
                        if (na, nb) != (a, b) {
                            self.insts[i as usize].op = Op::Bin(Bin::And, na, nb);
                            changed = true;
                        }
                    }
                    _ => {
                        if !matches!(d, Demand::UnderTrue(_) | Demand::UnderFalse(_))
                            || !can_propagate(&self.insts, &self.types, &self.funcs, &effects, i)
                        {
                            continue;
                        }
                        let mut op = self.insts[i as usize].op.clone();
                        let mut inst_changed = false;
                        map_operands(&mut op, |v| {
                            let nv = subst_val(&self.insts, &self.types, &self.consts, v, d);
                            if nv != v {
                                inst_changed = true;
                            }
                            nv
                        });
                        if inst_changed {
                            self.insts[i as usize].op = op;
                            changed = true;
                        }
                    }
                }
            }
        }
        changed
    }

    /// [`FOLD`]: a branch on a constant goes one way. The side not taken
    /// loses the branching block's values at its joins, and so do the joins
    /// of blocks that nothing reaches any more. Returns whether a branch
    /// changed.
    fn prune(&mut self) -> bool {
        let mut changed = false;
        for b in 0..self.blocks.len() {
            let Some(Term::CondBr(c, t, f)) = self.blocks[b].term else {
                continue;
            };
            if t == f {
                continue;
            }
            let Some((_, k)) = self.int_k(c) else {
                continue;
            };
            let (taken, not) = if k != 0 { (t, f) } else { (f, t) };
            self.blocks[b].term = Some(Term::Br(taken));
            changed = true;
            for n in 0..self.blocks[not].phis.len() {
                let p = self.blocks[not].phis[n];
                if let Op::Phi(incoming) = &mut self.insts[p as usize].op {
                    incoming.retain(|&(_, from)| from != b);
                }
            }
        }
        if !changed {
            return false;
        }
        let reached = self.reached();
        let (blocks, insts) = (&self.blocks, &mut self.insts);
        for (_, blk) in blocks.iter().enumerate().filter(|(b, _)| reached[*b]) {
            for &p in &blk.phis {
                if let Op::Phi(incoming) = &mut insts[p as usize].op {
                    incoming.retain(|&(_, from)| reached[from]);
                }
            }
        }
        true
    }

    /// Simplifies the CFG in place by folding identical-target conditional
    /// branches (`CondBr(_, t, t)` -> `Br(t)`), threading empty phi-free
    /// trampolines into phi-free targets, and coalescing single-predecessor
    /// unconditional chains (`a: Br(b)` into `a`).
    fn simplify_cfg(&mut self, reached: Option<Vec<bool>>) -> bool {
        let n = self.blocks.len();
        if n <= 1 {
            return false;
        }
        let mut reached = reached.unwrap_or_else(|| self.reached());
        let mut pred_count = vec![0usize; n];
        for b in 0..n {
            if !reached[b] {
                continue;
            }
            for &s in successors(self.blocks[b].term).iter() {
                pred_count[s] += 1;
            }
        }
        let resolve_opt = |repl: &[Option<V>], v: V| -> V {
            if repl.is_empty() { v } else { resolve(repl, v) }
        };
        let mut repl: Vec<Option<V>> = Vec::new();
        let mut phi_marks = vec![0u32; self.insts.len()];
        let mut phi_gen = 0u32;
        let mut any_changed = false;
        let mut any_phi_replaced = false;

        loop {
            let mut round = false;

            // 1. Fold `CondBr(_, t, t)` -> `Br(t)` when every phi in `t`
            // agrees on a single incoming value for `b`.
            for b in 0..n {
                if !reached[b] {
                    continue;
                }
                let Some(Term::CondBr(_, t, f)) = self.blocks[b].term else {
                    continue;
                };
                if t != f {
                    continue;
                }
                let mut can_fold = true;
                for &p in &self.blocks[t].phis {
                    let Op::Phi(incoming) = &self.insts[p as usize].op else {
                        can_fold = false;
                        break;
                    };
                    let mut vals = incoming
                        .iter()
                        .filter(|&&(_, from)| from == b)
                        .map(|&(v, _)| resolve_opt(&repl, v));
                    if let Some(first) = vals.next()
                        && !vals.all(|v| v == first)
                    {
                        can_fold = false;
                        break;
                    }
                }
                if !can_fold {
                    continue;
                }
                for &p in &self.blocks[t].phis {
                    if let Op::Phi(incoming) = &mut self.insts[p as usize].op {
                        let mut kept_one = false;
                        incoming.retain(|&(_, from)| {
                            if from == b {
                                if kept_one {
                                    return false;
                                }
                                kept_one = true;
                            }
                            true
                        });
                    }
                }
                self.blocks[b].term = Some(Term::Br(t));
                pred_count[t] -= 1;
                round = true;
                any_changed = true;
            }

            // 2. Coalesce single-predecessor unconditional fallthrough `a -> b`.
            for a in 0..n {
                if !reached[a] {
                    continue;
                }
                while let Some(Term::Br(b)) = self.blocks[a].term {
                    if b == 0 || b == a || pred_count[b] != 1 {
                        break;
                    }
                    let mut phi_vals: Vec<(u32, V)> = Vec::new();
                    let mut ok = true;
                    if !self.blocks[b].phis.is_empty() {
                        phi_gen += 1;
                        for &pid in &self.blocks[b].phis {
                            phi_marks[pid as usize] = phi_gen;
                        }
                    }
                    for &p in &self.blocks[b].phis {
                        let Op::Phi(incoming) = &self.insts[p as usize].op else {
                            ok = false;
                            break;
                        };
                        let mut from_a = incoming
                            .iter()
                            .filter(|&&(_, from)| from == a)
                            .map(|&(v, _)| resolve_opt(&repl, v));
                        let Some(first) = from_a.next() else {
                            ok = false;
                            break;
                        };
                        if !from_a.all(|v| v == first) {
                            ok = false;
                            break;
                        }
                        if let V::Inst(id) = first {
                            if phi_marks[id as usize] == phi_gen {
                                ok = false;
                                break;
                            }
                            #[cfg(debug_assertions)]
                            debug_assert!(
                                !self.blocks[b].body.contains(&id),
                                "coalesced block {b} phi references instruction {id} in its own body"
                            );
                        }
                        phi_vals.push((p, first));
                    }
                    if !ok {
                        break;
                    }
                    if !phi_vals.is_empty() && repl.is_empty() {
                        repl.resize(self.insts.len(), None);
                    }
                    for (p, v) in phi_vals {
                        repl[p as usize] = Some(v);
                        any_phi_replaced = true;
                    }
                    let b_body = std::mem::take(&mut self.blocks[b].body);
                    let b_term = self.blocks[b].term.take();
                    self.blocks[b].phis.clear();
                    self.blocks[a].body.extend(b_body);
                    self.blocks[a].term = b_term;
                    reached[b] = false;
                    pred_count[b] = 0;

                    let succs = successors(b_term);
                    for (idx, &s) in succs.iter().enumerate() {
                        if succs[..idx].contains(&s) {
                            continue;
                        }
                        for &q in &self.blocks[s].phis {
                            if let Op::Phi(incoming) = &mut self.insts[q as usize].op {
                                for (_, from) in incoming.iter_mut() {
                                    if *from == b {
                                        *from = a;
                                    }
                                }
                            }
                        }
                    }
                    round = true;
                    any_changed = true;
                }
            }

            // 3. Thread jumps through empty phi-free trampolines (`e: Br(t)` with
            //    phi-free `t != 0`): `CondBr` threading preserves critical-edge
            //    splitters (dedicated exits and preheaders), while `Br` threading
            //    may point multiple predecessors at a phi-free target (repaired by
            //    `single_latches()` before `write()`):
            //    - Fold dead diamonds (`CondBr(_, a, b)` where both arms reach the
            //      same phi-free target `t`) -> `Br(t)`.
            //    - Thread `Br(dst)` -> `Br(t)`.
            //    - Thread a `CondBr` arm only when it holds the unique entry chain
            //      to a single-predecessor `t`.
            let mut thread_next = vec![None; n];
            for e in 1..n {
                if reached[e]
                    && self.blocks[e].phis.is_empty()
                    && self.blocks[e].body.is_empty()
                    && let Some(Term::Br(t)) = self.blocks[e].term
                    && t != 0
                    && t != e
                    && self.blocks[t].phis.is_empty()
                {
                    thread_next[e] = Some(t);
                }
            }
            let mut state = vec![0u8; n];
            state[0] = 2;
            let mut dest: Vec<usize> = (0..n).collect();
            let mut stack: Vec<usize> = Vec::new();
            for start in 1..n {
                if state[start] != 0 || thread_next[start].is_none() {
                    state[start] = 2;
                    continue;
                }
                stack.clear();
                let mut cur = start;
                let final_dest = loop {
                    if state[cur] == 2 {
                        break dest[cur];
                    }
                    if state[cur] == 1 {
                        let cyc_start =
                            stack.iter().position(|&b| b == cur).expect("cycle node on stack");
                        let rep = stack[cyc_start..]
                            .iter()
                            .copied()
                            .min_by_key(|&b| (pred_count[b] <= 1, b))
                            .expect("non-empty cycle");
                        if let Some(old_next) = thread_next[rep].take() {
                            self.blocks[rep].term = Some(Term::Br(rep));
                            pred_count[old_next] -= 1;
                            pred_count[rep] += 1;
                            round = true;
                            any_changed = true;
                        }
                        break rep;
                    }
                    if let Some(nxt) = thread_next[cur] {
                        state[cur] = 1;
                        stack.push(cur);
                        cur = nxt;
                    } else {
                        state[cur] = 2;
                        dest[cur] = cur;
                        break cur;
                    }
                };
                for b in stack.drain(..) {
                    state[b] = 2;
                    dest[b] = final_dest;
                }
            }

            let can_single_thread = |arm: usize, target: usize, pred_count: &[usize]| -> bool {
                if arm == target || !reached[target] || pred_count[target] != 1 {
                    return false;
                }
                let mut cur = arm;
                let mut steps = 0usize;
                while cur != target {
                    if pred_count[cur] != 1 || steps >= n {
                        return false;
                    }
                    let Some(nxt) = thread_next[cur] else {
                        return false;
                    };
                    cur = nxt;
                    steps += 1;
                }
                true
            };

            // Phase 3A: rewrite non-trampoline predecessors first so trampolines keep
            // stable terminators until Phase 3B reaps dead ones.
            for p in 0..n {
                if !reached[p] || thread_next[p].is_some() {
                    continue;
                }
                match self.blocks[p].term {
                    Some(Term::Br(dst)) => {
                        let ta = dest[dst];
                        if ta != dst {
                            self.blocks[p].term = Some(Term::Br(ta));
                            pred_count[dst] -= 1;
                            pred_count[ta] += 1;
                            round = true;
                            any_changed = true;
                        }
                    }
                    Some(Term::CondBr(c, a, b)) => {
                        let (ta, tb) = (dest[a], dest[b]);
                        if ta == tb && self.blocks[ta].phis.is_empty() {
                            self.blocks[p].term = Some(Term::Br(ta));
                            pred_count[a] -= 1;
                            pred_count[b] -= 1;
                            pred_count[ta] += 1;
                            round = true;
                            any_changed = true;
                        } else if ta != tb {
                            let mut na = a;
                            let mut nb = b;
                            let mut term_changed = false;
                            if a != ta && can_single_thread(a, ta, &pred_count) {
                                na = ta;
                                pred_count[a] -= 1;
                                pred_count[ta] += 1;
                                term_changed = true;
                            }
                            if b != tb && can_single_thread(b, tb, &pred_count) {
                                nb = tb;
                                pred_count[b] -= 1;
                                pred_count[tb] += 1;
                                term_changed = true;
                            }
                            if term_changed {
                                self.blocks[p].term = Some(Term::CondBr(c, na, nb));
                                round = true;
                                any_changed = true;
                            }
                        }
                    }
                    _ => {}
                }
            }

            let reap_dead_trampolines = |blocks: &mut [super::Block],
                                         reached: &mut [bool],
                                         pred_count: &mut [usize],
                                         thread_next: &[Option<usize>],
                                         round: &mut bool,
                                         any_changed: &mut bool| {
                let mut dead_q = Vec::new();
                for e in 1..n {
                    if reached[e] && pred_count[e] == 0 && thread_next[e].is_some() {
                        dead_q.push(e);
                    }
                }
                let mut qi = 0;
                while qi < dead_q.len() {
                    let e = dead_q[qi];
                    qi += 1;
                    if !reached[e] {
                        continue;
                    }
                    if let Some(Term::Br(nxt)) = blocks[e].term {
                        reached[e] = false;
                        blocks[e].term = None;
                        pred_count[nxt] -= 1;
                        if reached[nxt] && pred_count[nxt] == 0 && thread_next[nxt].is_some() {
                            dead_q.push(nxt);
                        }
                        *round = true;
                        *any_changed = true;
                    }
                }
            };

            // Phase 3B: reap dead trampolines using live terminators.
            reap_dead_trampolines(
                &mut self.blocks,
                &mut reached,
                &mut pred_count,
                &thread_next,
                &mut round,
                &mut any_changed,
            );

            // Phase 3C: shorten any surviving trampoline chains (critical-edge splitters).
            for e in 1..n {
                if !reached[e] || thread_next[e].is_none() {
                    continue;
                }
                if let Some(Term::Br(dst)) = self.blocks[e].term {
                    let ta = dest[dst];
                    if ta != dst {
                        self.blocks[e].term = Some(Term::Br(ta));
                        pred_count[dst] -= 1;
                        pred_count[ta] += 1;
                        round = true;
                        any_changed = true;
                    }
                }
            }

            // Phase 3D: reap interior trampolines orphaned by Phase 3C.
            reap_dead_trampolines(
                &mut self.blocks,
                &mut reached,
                &mut pred_count,
                &thread_next,
                &mut round,
                &mut any_changed,
            );

            if !round {
                break;
            }
        }

        if any_phi_replaced {
            for b in 0..n {
                if !reached[b] {
                    continue;
                }
                if let Some(Term::CondBr(c, t, f)) = self.blocks[b].term {
                    self.blocks[b].term = Some(Term::CondBr(resolve(&repl, c), t, f));
                }
            }
            let (blocks, insts) = (&self.blocks, &mut self.insts);
            for (b, blk) in blocks.iter().enumerate() {
                if !reached[b] {
                    continue;
                }
                for &i in blk.phis.iter().chain(&blk.body) {
                    map_operands(&mut insts[i as usize].op, |v| resolve(&repl, v));
                }
            }
        }

        any_changed
    }

    /// Whether instruction `i` must stay whatever reads it.
    fn has_effect(&self, effects: &[Effect], i: u32) -> bool {
        match &self.insts[i as usize].op {
            Op::Store(..) | Op::AtomicRmw(..) | Op::CmpXchg(..) => true,
            Op::Call(f, _) => effects[*f as usize] == Effect::Writes,
            _ => false,
        }
    }

    /// Keeps the instructions with an effect, the branch conditions, and what
    /// they read, transitively; empties unreachable blocks and returns
    /// reachability (leaving function/table cleanup to [`Self::optimise`]).
    fn drop_dead_insts(&mut self, effects: &[Effect]) -> Vec<bool> {
        let reached = self.reached();
        let mut live = vec![false; self.insts.len()];
        let mut work: Vec<u32> = Vec::new();
        let mark = |live: &mut [bool], work: &mut Vec<u32>, v: V| {
            if let V::Inst(i) = v
                && !live[i as usize]
            {
                live[i as usize] = true;
                work.push(i);
            }
        };
        for (b, blk) in self.blocks.iter().enumerate() {
            if !reached[b] {
                continue;
            }
            for &i in &blk.body {
                if self.has_effect(effects, i) {
                    mark(&mut live, &mut work, V::Inst(i));
                }
            }
            if let Some(Term::CondBr(c, ..)) = blk.term {
                mark(&mut live, &mut work, c);
            }
        }
        while let Some(i) = work.pop() {
            for_each_operand(&self.insts[i as usize].op, |v| {
                mark(&mut live, &mut work, v)
            });
        }
        for (b, blk) in self.blocks.iter_mut().enumerate() {
            if reached[b] {
                blk.body.retain(|&i| live[i as usize]);
                blk.phis.retain(|&i| live[i as usize]);
            } else {
                blk.body.clear();
                blk.phis.clear();
            }
        }
        reached
    }

    /// Retypes `i32` PHI nodes whose only incoming edges and non-PHI uses are
    /// `bitcast f32 <-> i32` (or constant float bit patterns / peer candidates)
    /// directly to `f32`, eliminating loop-edge bitcasts.
    fn retype_float_phis(&mut self) -> bool {
        let Some(i32t) = self
            .types
            .iter()
            .position(|t| *t == TypeDef::Int(32))
            .map(|i| Ty(i as u32))
        else {
            return false;
        };
        let Some(f32t) = self
            .types
            .iter()
            .position(|t| *t == TypeDef::Float)
            .map(|i| Ty(i as u32))
        else {
            return false;
        };

        let n_insts = self.insts.len();
        let mut is_cand = vec![false; n_insts];
        let mut init_cands: Vec<u32> = Vec::new();
        for blk in &self.blocks {
            for &p in &blk.phis {
                if self.insts[p as usize].ty == i32t
                    && matches!(&self.insts[p as usize].op, Op::Phi(inc) if !inc.is_empty())
                {
                    is_cand[p as usize] = true;
                    init_cands.push(p);
                }
            }
        }
        if init_cands.is_empty() {
            return false;
        }

        let mut non_phi_users: FxHashMap<u32, Vec<u32>> = FxHashMap::default();
        let mut phi_consumers: FxHashMap<u32, Vec<u32>> = FxHashMap::default();
        let mut phi_inputs: FxHashMap<u32, Vec<u32>> = FxHashMap::default();
        for blk in &self.blocks {
            for &p in &blk.phis {
                if let Op::Phi(inc) = &self.insts[p as usize].op {
                    for &(v, _) in inc {
                        if let V::Inst(src) = v
                            && is_cand[src as usize]
                        {
                            phi_consumers.entry(src).or_default().push(p);
                            if is_cand[p as usize] {
                                phi_inputs.entry(p).or_default().push(src);
                            }
                        }
                    }
                }
            }
            for &id in &blk.body {
                for_each_operand(&self.insts[id as usize].op, |v| {
                    if let V::Inst(src) = v
                        && is_cand[src as usize]
                    {
                        non_phi_users.entry(src).or_default().push(id);
                    }
                });
            }
        }

        let is_bitcast_f32_to_i32 = |m: &Self, v: V| -> Option<V> {
            let V::Inst(src) = v else { return None };
            match m.insts[src as usize].op {
                Op::Cast(Cast::Bitcast, f_val) if m.type_of(f_val) == f32t => Some(f_val),
                _ => None,
            }
        };
        let is_bitcast_i32_to_f32 = |m: &Self, uid: u32, pid: u32| -> bool {
            matches!(
                m.insts[uid as usize].op,
                Op::Cast(Cast::Bitcast, V::Inst(src)) if src == pid && m.insts[uid as usize].ty == f32t
            )
        };

        for &p in &init_cands {
            let ok = non_phi_users
                .get(&p)
                .is_none_or(|us| us.iter().all(|&u| is_bitcast_i32_to_f32(self, u, p)));
            if !ok {
                is_cand[p as usize] = false;
            }
        }

        let prune = |m: &Self, is_cand: &mut [bool]| {
            let mut work = std::collections::VecDeque::new();
            let mut in_q = vec![false; n_insts];
            for &p in &init_cands {
                if is_cand[p as usize] {
                    work.push_back(p);
                    in_q[p as usize] = true;
                }
            }
            while let Some(p) = work.pop_front() {
                in_q[p as usize] = false;
                if !is_cand[p as usize] {
                    continue;
                }
                let consumers_ok = phi_consumers
                    .get(&p)
                    .is_none_or(|qs| qs.iter().all(|&q| is_cand[q as usize]));
                let inputs_ok = consumers_ok
                    && match &m.insts[p as usize].op {
                        Op::Phi(inc) => inc.iter().all(|&(v, _)| match v {
                            V::Inst(src) => is_cand[src as usize] || is_bitcast_f32_to_i32(m, v).is_some(),
                            V::Const(c) => match m.consts[c as usize].1 {
                                Const::Int(bits) => {
                                    let b32 = bits as u32;
                                    !((b32 & 0x7fc0_0000) == 0x7f80_0000 && (b32 & 0x003f_ffff) != 0)
                                }
                                Const::Undef => true,
                                _ => false,
                            },
                            _ => false,
                        }),
                        _ => false,
                    };
                if !inputs_ok {
                    is_cand[p as usize] = false;
                    for &q in phi_consumers.get(&p).into_iter().flatten() {
                        if is_cand[q as usize] && !in_q[q as usize] {
                            in_q[q as usize] = true;
                            work.push_back(q);
                        }
                    }
                    for &src in phi_inputs.get(&p).into_iter().flatten() {
                        if is_cand[src as usize] && !in_q[src as usize] {
                            in_q[src as usize] = true;
                            work.push_back(src);
                        }
                    }
                }
            }
        };
        prune(self, &mut is_cand);

        let mut reaches_bitcast = vec![false; n_insts];
        let mut rq = std::collections::VecDeque::new();
        for &p in &init_cands {
            if is_cand[p as usize] && !non_phi_users.get(&p).is_none_or(Vec::is_empty) {
                reaches_bitcast[p as usize] = true;
                rq.push_back(p);
            }
        }
        while let Some(q) = rq.pop_front() {
            for &src in phi_inputs.get(&q).into_iter().flatten() {
                if is_cand[src as usize] && !reaches_bitcast[src as usize] {
                    reaches_bitcast[src as usize] = true;
                    rq.push_back(src);
                }
            }
        }
        for &p in &init_cands {
            is_cand[p as usize] &= reaches_bitcast[p as usize];
        }
        prune(self, &mut is_cand);

        let mut cand_list: Vec<u32> = init_cands
            .iter()
            .copied()
            .filter(|&p| is_cand[p as usize])
            .collect();
        if cand_list.is_empty() {
            return false;
        }
        cand_list.sort_unstable();

        let mut repl: Vec<Option<V>> = vec![None; n_insts];
        for &p in &cand_list {
            if let Some(users) = non_phi_users.get(&p) {
                for &u in users {
                    repl[u as usize] = Some(V::Inst(p));
                }
            }
        }
        let mut new_phis: Vec<(u32, Vec<(V, usize)>)> = Vec::with_capacity(cand_list.len());
        for &p in &cand_list {
            let Op::Phi(inc) = self.insts[p as usize].op.clone() else {
                continue;
            };
            let mut next_inc = Vec::with_capacity(inc.len());
            for (v, pred_blk) in inc {
                let mapped = match v {
                    V::Inst(src) if is_cand[src as usize] => V::Inst(src),
                    V::Inst(src) => match self.insts[src as usize].op {
                        Op::Cast(Cast::Bitcast, f_val) => resolve(&repl, f_val),
                        _ => unreachable!(),
                    },
                    V::Const(c) => match self.consts[c as usize].1 {
                        Const::Int(bits) => self.f32(bits as u32),
                        Const::Undef => self.undef(f32t),
                        _ => unreachable!(),
                    },
                    _ => unreachable!(),
                };
                next_inc.push((mapped, pred_blk));
            }
            new_phis.push((p, next_inc));
        }
        for (p, next_inc) in new_phis {
            self.insts[p as usize].ty = f32t;
            self.insts[p as usize].op = Op::Phi(next_inc);
        }
        for blk in &mut self.blocks {
            blk.body.retain(|&id| repl[id as usize].is_none());
            if let Some(Term::CondBr(c, t, f)) = blk.term {
                blk.term = Some(Term::CondBr(resolve(&repl, c), t, f));
            }
        }
        let (blocks, insts) = (&self.blocks, &mut self.insts);
        for blk in blocks {
            for &i in blk.phis.iter().chain(&blk.body) {
                map_operands(&mut insts[i as usize].op, |v| resolve(&repl, v));
            }
        }
        true
    }

    /// See [`Usage`]: over the blocks reached from the entry.
    pub(crate) fn usage(&self) -> Usage {
        let mut u = Usage::default();
        let reached = self.reached();
        let wide = |ty: Ty| self.types[ty.0 as usize] == TypeDef::Int(64);
        let mut call_kind = Vec::with_capacity(self.funcs.len());
        let mut annotate_id = None;
        for (idx, f) in self.funcs.iter().enumerate() {
            let full = f.name.as_str();
            if full == "dx.op.annotateHandle" {
                annotate_id = Some(idx as u32);
            }
            let name = full.strip_prefix("dx.op.").unwrap_or(full);
            let kind = if name.starts_with("wave") || name.starts_with("quad") {
                UsageCall::Wave
            } else if name == "createHandleFromHeap" {
                UsageCall::Heap
            } else if name.starts_with("atomic") && name.ends_with(".i64") {
                UsageCall::Atomic64
            } else if name.starts_with("textureLoad") || name.starts_with("bufferLoad") {
                UsageCall::TypedLoad
            } else {
                UsageCall::Other
            };
            call_kind.push(kind);
        }
        let native16 = |ty: Ty| matches!(self.types[ty.0 as usize], TypeDef::Half | TypeDef::Int(16));
        // The first field of a handle's annotation: its kind, with the UAV
        // bit; the second: the component type and count.
        let annotation = |h: V| -> Option<(i64, i64)> {
            let target = annotate_id?;
            let V::Inst(a) = h else { return None };
            let Op::Call(f, args) = &self.insts[a as usize].op else {
                return None;
            };
            if *f != target {
                return None;
            }
            let V::Const(props) = *args.get(2)? else {
                return None;
            };
            let Const::Aggregate(fields) = &self.consts[props as usize].1 else {
                return None;
            };
            match (
                &self.consts[fields[0] as usize].1,
                &self.consts[fields[1] as usize].1,
            ) {
                (Const::Int(kind), Const::Int(components)) => Some((*kind, *components)),
                _ => None,
            }
        };
        for (_, blk) in self.blocks.iter().enumerate().filter(|(b, _)| reached[*b]) {
            for &i in blk.phis.iter().chain(&blk.body) {
                let inst = &self.insts[i as usize];
                u.int64 |= wide(inst.ty);
                u.native_16bit |= native16(inst.ty);
                for_each_operand(&inst.op, |v| {
                    let ot = self.type_of(v);
                    u.int64 |= wide(ot);
                    u.native_16bit |= native16(ot);
                });
                let Op::Call(f, args) = &inst.op else {
                    continue;
                };
                match call_kind[*f as usize] {
                    UsageCall::Wave => u.wave_ops = true,
                    UsageCall::Heap => match args.get(2).and_then(|&s| self.int_k(s)) {
                        Some((_, 0)) => u.heap_views = true,
                        _ => u.heap_samplers = true,
                    },
                    UsageCall::Atomic64 => u.atomic64 = true,
                    UsageCall::TypedLoad => {
                        u.typed_uav_loads |= args.get(1).and_then(|&h| annotation(h)).is_none_or(
                            |(kind, components)| kind & 0x1000 != 0 && components >> 8 & 0xff > 1,
                        );
                    }
                    UsageCall::Other => {}
                }
            }
        }
        u
    }

    /// A constant table no remaining load reads leaves the module (the
    /// validator refuses an internal declaration nothing uses). Shared
    /// memory stays declared whether it is read or not.
    fn drop_unused_tables(&mut self) {
        let mut used: Vec<bool> = self.globals.iter().map(|g| g.init.is_none()).collect();
        if used.iter().all(|&u| u) {
            return;
        }
        for blk in &self.blocks {
            for &i in blk.phis.iter().chain(&blk.body) {
                for_each_operand(&self.insts[i as usize].op, |v| {
                    if let V::Global(g) = v {
                        used[g as usize] = true;
                    }
                });
            }
        }
        for md in &self.mds {
            if let MdDef::Value(_, V::Global(g)) = md {
                used[*g as usize] = true;
            }
        }
        if used.iter().all(|&u| u) {
            return;
        }
        let mut new = vec![u32::MAX; used.len()];
        for (next, (old, _)) in used.iter().enumerate().filter(|u| *u.1).enumerate() {
            new[old] = next as u32;
        }
        let mut old = 0;
        self.globals.retain(|_| {
            old += 1;
            used[old - 1]
        });
        let renumber = |v: V| match v {
            V::Global(g) if used[g as usize] => V::Global(new[g as usize]),
            v => v,
        };
        for inst in &mut self.insts {
            map_operands(&mut inst.op, renumber);
        }
        for md in &mut self.mds {
            if let MdDef::Value(_, v) = md {
                *v = renumber(*v);
            }
        }
    }

    /// Declarations no remaining call names leave the module (the validator
    /// refuses an external function nothing uses); the others keep their
    /// order, so `main` stays function 0.
    pub(super) fn drop_unused_functions(&mut self) {
        let mut used: Vec<bool> = self.funcs.iter().map(|f| f.body).collect();
        for blk in &self.blocks {
            for &i in blk.phis.iter().chain(&blk.body) {
                if let Op::Call(f, _) = self.insts[i as usize].op {
                    used[f as usize] = true;
                }
            }
        }
        for md in &self.mds {
            if let MdDef::Value(_, V::Func(f)) = md {
                used[*f as usize] = true;
            }
        }
        if used.iter().all(|&u| u) {
            return;
        }
        let mut new = vec![u32::MAX; used.len()];
        for (next, (old, _)) in used.iter().enumerate().filter(|u| *u.1).enumerate() {
            new[old] = next as u32;
        }
        let mut old = 0;
        self.funcs.retain(|_| {
            old += 1;
            used[old - 1]
        });
        self.func_ids = self
            .funcs
            .iter()
            .enumerate()
            .map(|(i, f)| (f.name.clone(), i as u32))
            .collect();
        for inst in &mut self.insts {
            if let Op::Call(f, _) = &mut inst.op
                && used[*f as usize]
            {
                *f = new[*f as usize];
            }
        }
        for md in &mut self.mds {
            if let MdDef::Value(_, v) = md {
                *v = match *v {
                    V::Func(f) if used[f as usize] => V::Func(new[f as usize]),
                    other => other,
                };
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn mk_main(m: &mut Module) -> usize {
        let void = m.void();
        let fty = m.func_ty(void, vec![]);
        m.ptr(fty);
        m.function("main", fty, None, true);
        m.new_block()
    }

    fn decl(m: &mut Module, name: &str, ret: Ty, params: Vec<Ty>, attr: Option<Attr>) -> V {
        let fty = m.func_ty(ret, params);
        m.ptr(fty);
        m.function(name, fty, attr, false)
    }

    #[test]
    fn exact_pow2_fdiv_folds_and_non_pow2_stays() {
        let mut m = Module::default();
        let b = mk_main(&mut m);
        let f32t = m.float();
        let i32t = m.int(32);
        let i8t = m.int(8);
        let void = m.void();
        let load_in = decl(&mut m, "dx.op.loadInput.f32", f32t, vec![i32t, i32t, i32t, i8t, i32t], Some(Attr::ReadNone));
        let store_out = decl(&mut m, "dx.op.storeOutput.f32", void, vec![i32t, i32t, i32t, i8t, f32t], Some(Attr::NoUnwind));
        let op_in = m.i32(4);
        let op_out = m.i32(5);
        let z = m.i32(0);
        let c0 = m.i8(0);
        let c1 = m.i8(1);
        let u = m.undef(i32t);
        let x = m.call(b, load_in, vec![op_in, z, z, c0, u]);
        let four = m.f32(4.0f32.to_bits());
        let three = m.f32(3.0f32.to_bits());
        let d_pow2 = m.bin(b, Bin::SDiv, x, four);
        let d_non = m.bin(b, Bin::SDiv, x, three);
        m.call(b, store_out, vec![op_out, z, z, c0, d_pow2]);
        m.call(b, store_out, vec![op_out, z, z, c1, d_non]);
        m.terminate(b, Term::Ret);

        m.optimise(FOLD | DEAD);

        let V::Inst(i_pow2) = d_pow2 else { unreachable!() };
        let V::Inst(i_non) = d_non else { unreachable!() };
        assert!(matches!(
            m.insts[i_pow2 as usize].op,
            Op::Bin(Bin::Mul, _, rk) if m.float_k(rk) == Some(0.25)
        ));
        assert!(matches!(m.insts[i_non as usize].op, Op::Bin(Bin::SDiv, _, _)));
    }

    #[test]
    fn const_bitcast_rejects_minus_one_nan_sentinel() {
        let mut m = Module::default();
        let b = mk_main(&mut m);
        let f32t = m.float();
        let i32t = m.int(32);
        let void = m.void();
        let i8t = m.int(8);
        let store_out = decl(&mut m, "dx.op.storeOutput.f32", void, vec![i32t, i32t, i32t, i8t, f32t], Some(Attr::NoUnwind));
        let minus_one = m.i32(0xFFFF_FFFF);
        let one_f_bits = m.i32(1.0f32.to_bits());
        let bc_nan = m.cast(b, Cast::Bitcast, minus_one, f32t);
        let bc_one = m.cast(b, Cast::Bitcast, one_f_bits, f32t);
        let op_out = m.i32(5);
        let z = m.i32(0);
        let c0 = m.i8(0);
        let c1 = m.i8(1);
        m.call(b, store_out, vec![op_out, z, z, c0, bc_nan]);
        m.call(b, store_out, vec![op_out, z, z, c1, bc_one]);
        m.terminate(b, Term::Ret);

        m.optimise(FOLD | DEAD);

        // `1.0f` bitcast folds to float constant; `-1` (`0xFFFF_FFFF` NaN bits) stays a Bitcast!
        let still_has_nan_cast = m.blocks[b].body.iter().any(|&id| {
            matches!(m.insts[id as usize].op, Op::Cast(Cast::Bitcast, v) if v == minus_one)
        });
        assert!(still_has_nan_cast, "-1 bitcast must never fold into a float constant");
        let still_has_one_cast = m.blocks[b].body.iter().any(|&id| {
            matches!(m.insts[id as usize].op, Op::Cast(Cast::Bitcast, v) if v == one_f_bits)
        });
        assert!(!still_has_one_cast, "normal 1.0f bitcast should fold to float constant");
    }

    #[test]
    fn barrier_adjacent_and_rar_lds_elimination() {
        let mut m = Module::default();
        let b = mk_main(&mut m);
        let void = m.void();
        let i32t = m.int(32);
        let i8t = m.int(8);
        let barrier = decl(&mut m, "dx.op.barrier", void, vec![i32t, i32t], Some(Attr::NoUnwind));
        let store_out = decl(&mut m, "dx.op.storeOutput.i32", void, vec![i32t, i32t, i32t, i8t, i32t], Some(Attr::NoUnwind));
        let arr_ty = m.array(4, i32t);
        let lds = m.global("tgsm", arr_ty, 3);
        let op_bar = m.i32(80);
        let m9 = m.i32(9);
        let m1 = m.i32(1);
        let i0 = m.i32(0);
        let i1 = m.i32(1);
        let p0 = m.element(b, lds, i0);
        let p1 = m.element(b, lds, i1);

        // Anchor barrier(9) + redundant adjacent barrier(1) -> LDS load -> RAR mid barrier(9) -> LDS load -> Ret
        m.call(b, barrier, vec![op_bar, m9]);
        m.call(b, barrier, vec![op_bar, m1]);
        let v0 = m.load(b, p0);
        m.call(b, barrier, vec![op_bar, m9]);
        let v1 = m.load(b, p1);
        let sum = m.bin(b, Bin::Add, v0, v1);
        let op_out = m.i32(5);
        let c0 = m.i8(0);
        m.call(b, store_out, vec![op_out, i0, i0, c0, sum]);
        m.terminate(b, Term::Ret);

        m.optimise(BARRIERS | DEAD);

        let bar_count = m.blocks[b]
            .body
            .iter()
            .filter(|&&id| matches!(m.insts[id as usize].op, Op::Call(f, _) if m.funcs[f as usize].name == "dx.op.barrier"))
            .count();
        assert_eq!(bar_count, 1, "both adjacent barrier(1) and RAR barrier(9) before Ret must be dropped");
    }

    #[test]
    fn coalesce_four_raw_loads_to_128bit() {
        let mut m = Module::default();
        let b = mk_main(&mut m);
        let void = m.void();
        let i32t = m.int(32);
        let i8t = m.int(8);
        let i1t = m.int(1);
        let f32t = m.float();
        let i8_ptr = m.ptr(i8t);
        let handle_ty = m.named_struct("dx.types.Handle", vec![i8_ptr]);
        let props_ty = m.named_struct("dx.types.ResourceProperties", vec![i32t, i32t]);
        let res_ret = m.named_struct("dx.types.ResRet.f32", vec![f32t, f32t, f32t, f32t, i32t]);
        let create_heap = decl(&mut m, "dx.op.createHandleFromHeap", handle_ty, vec![i32t, i32t, i1t, i1t], Some(Attr::ReadNone));
        let annotate = decl(&mut m, "dx.op.annotateHandle", handle_ty, vec![i32t, handle_ty, props_ty], Some(Attr::ReadNone));
        let raw_load = decl(&mut m, "dx.op.rawBufferLoad.f32", res_ret, vec![i32t, handle_ty, i32t, i32t, i8t, i32t], Some(Attr::ReadOnly));
        let store_out = decl(&mut m, "dx.op.storeOutput.f32", void, vec![i32t, i32t, i32t, i8t, f32t], Some(Attr::NoUnwind));

        let op_heap = m.i32(218);
        let op_ann = m.i32(216);
        let op_raw = m.i32(139);
        let op_out = m.i32(5);
        let z = m.i32(0);
        let fls = m.bool(false);
        let raw_h = m.call(b, create_heap, vec![op_heap, z, fls, fls]);
        // kind = 11 (RawBuffer SRV, bit 0x1000 clear), comps = 0
        let k11 = m.i32(11);
        let props = m.aggregate(props_ty, &[k11, z]);
        let h = m.call(b, annotate, vec![op_ann, raw_h, props]);
        let u = m.undef(i32t);
        let mask1 = m.i8(1);
        let align4 = m.i32(4);

        let mut xs = Vec::new();
        for k in 0..4u32 {
            let off = m.i32(k * 4);
            let r = m.call(b, raw_load, vec![op_raw, h, off, u, mask1, align4]);
            xs.push(m.extract(b, r, 0));
        }
        for (k, x) in xs.into_iter().enumerate() {
            let col = m.i8(k as u8);
            m.call(b, store_out, vec![op_out, z, z, col, x]);
        }
        m.terminate(b, Term::Ret);

        m.optimise(LOADS | DEAD);

        let raw_loads: Vec<u32> = m.blocks[b]
            .body
            .iter()
            .copied()
            .filter(|&id| matches!(m.insts[id as usize].op, Op::Call(f, _) if m.funcs[f as usize].name == "dx.op.rawBufferLoad.f32"))
            .collect();
        assert_eq!(raw_loads.len(), 1, "4 contiguous 32-bit raw loads must coalesce into 1");
        let Op::Call(_, ref args) = m.insts[raw_loads[0] as usize].op else {
            unreachable!()
        };
        assert_eq!(m.int_k(args[4]), Some((8, 0xF)), "coalesced load must have mask=0xF");
    }

    #[test]
    fn licm_hoists_pure_and_cbuf_when_no_discard() {
        let mut m = Module::default();
        let entry = mk_main(&mut m);
        let header = m.new_block();
        let body = m.new_block();
        let exit = m.new_block();

        let void = m.void();
        let i32t = m.int(32);
        let i8t = m.int(8);
        let i1t = m.int(1);
        let f32t = m.float();
        let i8_ptr = m.ptr(i8t);
        let handle_ty = m.named_struct("dx.types.Handle", vec![i8_ptr]);
        let cbuf_ret = m.named_struct("dx.types.CBufRet.f32", vec![f32t, f32t, f32t, f32t]);
        let create_heap = decl(&mut m, "dx.op.createHandleFromHeap", handle_ty, vec![i32t, i32t, i1t, i1t], Some(Attr::ReadNone));
        let cbuf_load = decl(&mut m, "dx.op.cbufferLoadLegacy.f32", cbuf_ret, vec![i32t, handle_ty, i32t], Some(Attr::ReadOnly));
        let store_out = decl(&mut m, "dx.op.storeOutput.f32", void, vec![i32t, i32t, i32t, i8t, f32t], Some(Attr::NoUnwind));

        let op_heap = m.i32(218);
        let op_cbuf = m.i32(59);
        let op_out = m.i32(5);
        let z = m.i32(0);
        let one = m.i32(1);
        let four = m.i32(4);
        let fls = m.bool(false);
        let h = m.call(entry, create_heap, vec![op_heap, z, fls, fls]);
        m.terminate(entry, Term::Br(header));

        let idx_phi = m.phi(header, i32t);
        let acc_phi = m.phi(header, f32t);
        let cond = m.cmp(header, pred::IULT, idx_phi, four);
        m.terminate(header, Term::CondBr(cond, body, exit));

        // Conditional loop body reads constant cbuffer row 2 every iteration.
        let r2 = m.i32(2);
        let cb = m.call(body, cbuf_load, vec![op_cbuf, h, r2]);
        let val = m.extract(body, cb, 0);
        let acc_next = m.bin(body, Bin::Add, acc_phi, val);
        let idx_next = m.bin(body, Bin::Add, idx_phi, one);
        m.terminate(body, Term::Br(header));

        let zf = m.f32(0);
        m.set_phi(idx_phi, vec![(z, entry), (idx_next, body)]);
        m.set_phi(acc_phi, vec![(zf, entry), (acc_next, body)]);

        let c0 = m.i8(0);
        m.call(exit, store_out, vec![op_out, z, z, c0, acc_phi]);
        m.terminate(exit, Term::Ret);

        m.optimise(LICM | LICM_CBUF | DEAD);

        let in_entry = m.blocks[entry]
            .body
            .iter()
            .any(|&id| matches!(m.insts[id as usize].op, Op::Call(f, _) if m.funcs[f as usize].name == "dx.op.cbufferLoadLegacy.f32"));
        let in_body = m.blocks[body]
            .body
            .iter()
            .any(|&id| matches!(m.insts[id as usize].op, Op::Call(f, _) if m.funcs[f as usize].name == "dx.op.cbufferLoadLegacy.f32"));
        assert!(in_entry && !in_body, "constant-row cbufferLoadLegacy must hoist out of loop into preheader");
    }

    #[test]
    fn scalarize_wave_uniform_srv_load() {
        let mut m = Module::default();
        let b = mk_main(&mut m);
        let void = m.void();
        let i32t = m.int(32);
        let i8t = m.int(8);
        let i1t = m.int(1);
        let f32t = m.float();
        let i8_ptr = m.ptr(i8t);
        let handle_ty = m.named_struct("dx.types.Handle", vec![i8_ptr]);
        let props_ty = m.named_struct("dx.types.ResourceProperties", vec![i32t, i32t]);
        let res_ret = m.named_struct("dx.types.ResRet.f32", vec![f32t, f32t, f32t, f32t, i32t]);
        let create_heap = decl(&mut m, "dx.op.createHandleFromHeap", handle_ty, vec![i32t, i32t, i1t, i1t], Some(Attr::ReadNone));
        let annotate = decl(&mut m, "dx.op.annotateHandle", handle_ty, vec![i32t, handle_ty, props_ty], Some(Attr::ReadNone));
        let raw_load = decl(&mut m, "dx.op.rawBufferLoad.f32", res_ret, vec![i32t, handle_ty, i32t, i32t, i8t, i32t], Some(Attr::ReadOnly));
        let store_out = decl(&mut m, "dx.op.storeOutput.f32", void, vec![i32t, i32t, i32t, i8t, f32t], Some(Attr::NoUnwind));

        let op_heap = m.i32(218);
        let op_ann = m.i32(216);
        let op_raw = m.i32(139);
        let op_out = m.i32(5);
        let z = m.i32(0);
        let fls = m.bool(false);
        let raw_h = m.call(b, create_heap, vec![op_heap, z, fls, fls]);
        let k11 = m.i32(11);
        let props = m.aggregate(props_ty, &[k11, z]);
        let h = m.call(b, annotate, vec![op_ann, raw_h, props]);
        let u = m.undef(i32t);
        let m1 = m.i8(1);
        let a4 = m.i32(4);
        let c0 = m.i8(0);
        let r = m.call(b, raw_load, vec![op_raw, h, z, u, m1, a4]);
        let x = m.extract(b, r, 0);
        m.call(b, store_out, vec![op_out, z, z, c0, x]);
        m.terminate(b, Term::Ret);

        m.optimise(REUSE | LOADS | DEAD);

        assert!(m.usage().wave_ops, "wave-uniform SRV load should be scalarized with waveReadLaneFirst");
        let has_wrlf = m.blocks[b].body.iter().any(|&id| {
            matches!(m.insts[id as usize].op, Op::Call(f, _) if m.funcs[f as usize].name == "dx.op.waveReadLaneFirst.f32")
        });
        assert!(has_wrlf);
    }

    #[test]
    fn write_kind_non_aliasing_and_private_forwarding() {
        let mut m = Module::default();
        let b = mk_main(&mut m);
        let void = m.void();
        let i32t = m.int(32);
        let i8t = m.int(8);
        let store_out = decl(
            &mut m,
            "dx.op.storeOutput.i32",
            void,
            vec![i32t, i32t, i32t, i8t, i32t],
            Some(Attr::NoUnwind),
        );
        let arr_ty = m.array(2, i32t);
        let priv_g = m.global("priv", arr_ty, 0);
        let i0 = m.i32(0);
        let k42 = m.i32(42);
        let k99 = m.i32(99);
        let p0 = m.element(b, priv_g, i0);
        // First store is overwritten before any read (dead store), then
        // an OutputOnly storeOutput intervenes (non-aliasing), then load
        // forwards k99 directly!
        m.store(b, p0, k42);
        m.store(b, p0, k99);
        let op_out = m.i32(5);
        let c0 = m.i8(0);
        let c1 = m.i8(1);
        m.call(b, store_out, vec![op_out, i0, i0, c0, k42]);
        let loaded = m.load(b, p0);
        m.call(b, store_out, vec![op_out, i0, i0, c1, loaded]);
        m.terminate(b, Term::Ret);

        m.optimise(LOADS | DEAD);

        let load_count = m.blocks[b]
            .body
            .iter()
            .filter(|&&id| matches!(m.insts[id as usize].op, Op::Load(_)))
            .count();
        let store_count = m.blocks[b]
            .body
            .iter()
            .filter(|&&id| matches!(m.insts[id as usize].op, Op::Store(..)))
            .count();
        assert_eq!(load_count, 0, "private load after storeOutput must forward k99");
        assert_eq!(store_count, 1, "overwritten private store must be eliminated");
    }

    #[test]
    fn float_bitcast_web_rewrites_clean_and_rejects_minus_one() {
        let mut m = Module::default();
        let b = mk_main(&mut m);
        let void = m.void();
        let i32t = m.int(32);
        let i8t = m.int(8);
        let f32t = m.float();
        let load_in = decl(
            &mut m,
            "dx.op.loadInput.f32",
            f32t,
            vec![i32t, i32t, i32t, i8t, i32t],
            Some(Attr::ReadNone),
        );
        let store_out = decl(
            &mut m,
            "dx.op.storeOutput.f32",
            void,
            vec![i32t, i32t, i32t, i8t, f32t],
            Some(Attr::NoUnwind),
        );
        let op_in = m.i32(4);
        let op_out = m.i32(5);
        let z = m.i32(0);
        let c0 = m.i8(0);
        let c1 = m.i8(1);
        let u = m.undef(i32t);
        let x = m.call(b, load_in, vec![op_in, z, z, c0, u]);
        let zf = m.f32(0);
        let cond = m.cmp(b, pred::OGT, x, zf);
        // Clean web: f32 -> i32 select with 0 -> f32 should collapse all bitcasts!
        let xi = m.cast(b, Cast::Bitcast, x, i32t);
        let clean_sel = m.select(b, cond, xi, z);
        let clean_f = m.cast(b, Cast::Bitcast, clean_sel, f32t);
        // Dirty web: f32 -> i32 select with -1 (0xFFFF_FFFF NaN) must stay i32!
        let minus_one = m.i32(0xFFFF_FFFF);
        let dirty_sel = m.select(b, cond, xi, minus_one);
        let dirty_f = m.cast(b, Cast::Bitcast, dirty_sel, f32t);
        m.call(b, store_out, vec![op_out, z, z, c0, clean_f]);
        m.call(b, store_out, vec![op_out, z, z, c1, dirty_f]);
        m.terminate(b, Term::Ret);

        m.optimise(FOLD | DEAD);

        let V::Inst(cs) = clean_sel else { unreachable!() };
        let V::Inst(ds) = dirty_sel else { unreachable!() };
        assert_eq!(m.insts[cs as usize].ty, f32t, "clean web select should rewrite to f32");
        assert_eq!(m.insts[ds as usize].ty, i32t, "select with -1 sentinel must stay i32");
    }

    #[test]
    fn licm_hoists_chain_through_split_preheader_and_stays_fast_on_large_cfg() {
        // Part 1: multi-step invariant chain in a conditionally entered loop
        // exercises lazy `split_preheader` + single-pass RPO hoisting + O(1) dominance.
        let mut m = Module::default();
        let entry = mk_main(&mut m);
        let header = m.new_block();
        let body = m.new_block();
        let exit = m.new_block();
        let void = m.void();
        let i32t = m.int(32);
        let i8t = m.int(8);
        let load_in = decl(
            &mut m,
            "dx.op.loadInput.i32",
            i32t,
            vec![i32t, i32t, i32t, i8t, i32t],
            Some(Attr::ReadNone),
        );
        let store_out = decl(
            &mut m,
            "dx.op.storeOutput.i32",
            void,
            vec![i32t, i32t, i32t, i8t, i32t],
            Some(Attr::NoUnwind),
        );
        let op_in = m.i32(4);
        let op_out = m.i32(5);
        let z = m.i32(0);
        let one = m.i32(1);
        let c0 = m.i8(0);
        let u = m.undef(i32t);
        let n_in = m.call(entry, load_in, vec![op_in, z, z, c0, u]);
        let enter_cond = m.cmp(entry, pred::IUGT, n_in, z);
        m.terminate(entry, Term::CondBr(enter_cond, header, exit));

        let idx_phi = m.phi(header, i32t);
        let acc_phi = m.phi(header, i32t);
        let loop_cond = m.cmp(header, pred::IULT, idx_phi, n_in);
        m.terminate(header, Term::CondBr(loop_cond, body, exit));

        // 3-step loop-invariant chain inside `body`: must all hoist to split preheader!
        let k3 = m.i32(3);
        let inv1 = m.bin(body, Bin::Add, n_in, k3);
        let inv2 = m.bin(body, Bin::Xor, inv1, k3);
        let inv3 = m.bin(body, Bin::Add, inv2, one);
        let acc_next = m.bin(body, Bin::Add, acc_phi, inv3);
        let idx_next = m.bin(body, Bin::Add, idx_phi, one);
        m.terminate(body, Term::Br(header));
        m.set_phi(idx_phi, vec![(z, entry), (idx_next, body)]);
        m.set_phi(acc_phi, vec![(z, entry), (acc_next, body)]);

        let out_phi = m.phi(exit, i32t);
        m.set_phi(out_phi, vec![(z, entry), (acc_phi, header)]);
        m.call(exit, store_out, vec![op_out, z, z, c0, out_phi]);
        m.terminate(exit, Term::Ret);

        let before_blocks = m.blocks.len();
        m.optimise(LICM | DEAD);
        assert_eq!(m.blocks.len(), before_blocks + 1, "should split one lazy preheader");
        let ph = before_blocks;
        let V::Inst(i3) = inv3 else { unreachable!() };
        assert!(
            m.blocks[ph].body.contains(&i3) && !m.blocks[body].body.contains(&i3),
            "entire 3-step invariant chain must hoist into split preheader in one pass"
        );

        // Part 2: large CFG stress check (360 blocks: 20 loops + 100 sibling diamonds).
        let mut big = Module::default();
        let b0 = mk_main(&mut big);
        let void = big.void();
        let i32t = big.int(32);
        let i8t = big.int(8);
        let load_in = decl(
            &mut big,
            "dx.op.loadInput.i32",
            i32t,
            vec![i32t, i32t, i32t, i8t, i32t],
            Some(Attr::ReadNone),
        );
        let store_out = decl(
            &mut big,
            "dx.op.storeOutput.i32",
            void,
            vec![i32t, i32t, i32t, i8t, i32t],
            Some(Attr::NoUnwind),
        );
        let op_in = big.i32(4);
        let op_out = big.i32(5);
        let z = big.i32(0);
        let one = big.i32(1);
        let c0 = big.i8(0);
        let u = big.undef(i32t);
        let mut cur_val = big.call(b0, load_in, vec![op_in, z, z, c0, u]);
        let mut cur_blk = b0;

        for k in 0..20u32 {
            let hdr = big.new_block();
            let lbody = big.new_block();
            let after = big.new_block();
            big.terminate(cur_blk, Term::Br(hdr));
            let iphi = big.phi(hdr, i32t);
            let aphi = big.phi(hdr, i32t);
            let lim = big.i32(8);
            let cond = big.cmp(hdr, pred::IULT, iphi, lim);
            big.terminate(hdr, Term::CondBr(cond, lbody, after));
            let ck = big.i32(k + 7);
            let inv = big.bin(lbody, Bin::Add, cur_val, ck);
            let anext = big.bin(lbody, Bin::Add, aphi, inv);
            let inext = big.bin(lbody, Bin::Add, iphi, one);
            big.terminate(lbody, Term::Br(hdr));
            big.set_phi(iphi, vec![(z, cur_blk), (inext, lbody)]);
            big.set_phi(aphi, vec![(cur_val, cur_blk), (anext, lbody)]);
            cur_val = aphi;
            cur_blk = after;
        }
        for k in 0..100u32 {
            let t_blk = big.new_block();
            let f_blk = big.new_block();
            let join = big.new_block();
            let bit = big.i32(k & 7);
            let cond = big.cmp(cur_blk, pred::EQ, cur_val, bit);
            big.terminate(cur_blk, Term::CondBr(cond, t_blk, f_blk));
            let ck = big.i32(k + 100);
            let t_common = big.bin(t_blk, Bin::Xor, cur_val, ck);
            let t_res = big.bin(t_blk, Bin::Add, t_common, one);
            big.terminate(t_blk, Term::Br(join));
            let f_common = big.bin(f_blk, Bin::Xor, cur_val, ck);
            let f_res = big.bin(f_blk, Bin::Sub, f_common, one);
            big.terminate(f_blk, Term::Br(join));
            let jphi = big.phi(join, i32t);
            big.set_phi(jphi, vec![(t_res, t_blk), (f_res, f_blk)]);
            cur_val = jphi;
            cur_blk = join;
        }
        big.call(cur_blk, store_out, vec![op_out, z, z, c0, cur_val]);
        big.terminate(cur_blk, Term::Ret);

        let t0 = std::time::Instant::now();
        big.optimise(ALL);
        let elapsed = t0.elapsed();
        assert!(
            elapsed < std::time::Duration::from_secs(2),
            "OPT=ALL on 360-block loop+diamond CFG took too long: {elapsed:?}"
        );
    }

    #[test]
    fn bfe_fold_masks_width_and_offset_to_five_bits_and_commutes_binary_i32_gvn() {
        let mut m = Module::default();
        let void = m.void();
        let i1t = m.int(1);
        let i8t = m.int(8);
        let i32t = m.int(32);
        let ptr_i8 = m.ptr(i8t);
        let handle_ty = m.named_struct("dx.types.Handle", vec![ptr_i8]);
        let bind_ty = m.named_struct("dx.types.ResBind", vec![i32t, i32t, i32t, i8t]);
        let props_ty = m.named_struct("dx.types.ResourceProperties", vec![i32t, i32t]);
        let res_ret = m.named_struct("dx.types.ResRet.i32", vec![i32t, i32t, i32t, i32t, i32t]);
        let main_ty = m.func_ty(void, vec![]);
        m.ptr(main_ty);
        let _main = m.function("main", main_ty, None, true);
        let f_bind_ty = m.func_ty(handle_ty, vec![i32t, bind_ty, i32t, i1t]);
        m.ptr(f_bind_ty);
        let f_bind = m.function("dx.op.createHandleFromBinding", f_bind_ty, Some(Attr::ReadNone), false);
        let f_ann_ty = m.func_ty(handle_ty, vec![i32t, handle_ty, props_ty]);
        m.ptr(f_ann_ty);
        let f_ann = m.function("dx.op.annotateHandle", f_ann_ty, Some(Attr::ReadNone), false);
        let f_load_ty = m.func_ty(res_ret, vec![i32t, handle_ty, i32t, i32t, i8t, i32t]);
        m.ptr(f_load_ty);
        let f_load = m.function("dx.op.rawBufferLoad.i32", f_load_ty, Some(Attr::ReadOnly), false);
        let f_store_ty = m.func_ty(void, vec![i32t, handle_ty, i32t, i32t, i32t, i32t, i32t, i32t, i8t, i32t]);
        m.ptr(f_store_ty);
        let f_store = m.function("dx.op.rawBufferStore.i32", f_store_ty, Some(Attr::NoUnwind), false);
        let f_bin_ty = m.func_ty(i32t, vec![i32t, i32t, i32t]);
        m.ptr(f_bin_ty);
        let f_bin = m.function("dx.op.binary.i32", f_bin_ty, Some(Attr::ReadNone), false);
        let f_tert_ty = m.func_ty(i32t, vec![i32t, i32t, i32t, i32t]);
        m.ptr(f_tert_ty);
        let f_tert = m.function("dx.op.tertiary.i32", f_tert_ty, Some(Attr::ReadNone), false);

        let b = m.new_block();
        let c0 = m.i32(0);
        let c1 = m.i32(1);
        let c32 = m.i32(32);
        let c37 = m.i32(37); // IMax
        let c51 = m.i32(51); // Ibfe
        let c52 = m.i32(52); // Ubfe
        let c_val = m.i32(0x1234_5678);
        let c4 = m.i32(4);
        let c11 = m.i32(11);
        let c139 = m.i32(139);
        let c140 = m.i32(140);
        let c216 = m.i32(216);
        let c217 = m.i32(217);
        let i8_1 = m.i8(1);
        let mask15 = m.i8(15);
        let no = m.bool(false);
        let space = m.i32(ROOT_CBV_SPACE);
        let bind = m.aggregate(bind_ty, &[c0, c0, space, i8_1]);
        let props = m.aggregate(props_ty, &[c11, c0]);
        let raw_h = m.call(b, f_bind, vec![c217, bind, c0, no]);
        let h = m.call(b, f_ann, vec![c216, raw_h, props]);
        let undef = m.undef(i32t);
        let r = m.call(b, f_load, vec![c139, h, c0, undef, mask15, c4]);
        let x = m.extract(b, r, 0);
        let y = m.extract(b, r, 1);
        // width=32 masks to 0 in DXIL hardware -> Ubfe(32, 0, val) == 0 and Ibfe(32, 0, val) == 0
        let ub = m.call(b, f_tert, vec![c52, c32, c0, c_val]);
        let ib = m.call(b, f_tert, vec![c51, c32, c0, c_val]);
        // Commutative IMax(x, y) and IMax(y, x) collapse to one call
        let m1 = m.call(b, f_bin, vec![c37, x, y]);
        let m2 = m.call(b, f_bin, vec![c37, y, x]);
        let out0 = m.bin(b, Bin::Add, ub, ib);
        let out1 = m.bin(b, Bin::Add, m1, m2);
        m.call(b, f_store, vec![c140, h, c0, undef, out0, out1, c1, c1, mask15, c4]);
        m.terminate(b, Term::Ret);

        m.optimise(ALL);
        let bin_calls = m.blocks[b]
            .body
            .iter()
            .filter(|&&i| {
                matches!(
                    m.insts[i as usize].op,
                    Op::Call(f, _) if m.funcs[f as usize].name == "dx.op.binary.i32"
                )
            })
            .count();
        let tert_calls = m.blocks[b]
            .body
            .iter()
            .filter(|&&i| {
                matches!(
                    m.insts[i as usize].op,
                    Op::Call(f, _) if m.funcs[f as usize].name == "dx.op.tertiary.i32"
                )
            })
            .count();
        assert_eq!(tert_calls, 0, "Ubfe(32,0,v) and Ibfe(32,0,v) should fold to 0");
        assert_eq!(bin_calls, 1, "IMax(x, y) and IMax(y, x) should GVN via InstSet");
    }

    #[test]
    fn folds_half_i16_bitcasts_and_half_compares() {
        let mut m = Module::default();
        let void = m.void();
        let i1t = m.int(1);
        let i16t = m.int(16);
        let f16t = m.half();
        let main_ty = m.func_ty(void, vec![]);
        m.function("main", main_ty, None, true);
        let sink_ty = m.func_ty(void, vec![f16t, i16t, i1t, i1t, i1t]);
        let sink = m.function("test.sink", sink_ty, None, false);

        let b = m.new_block();
        let one_i16 = m.i16(0x3C00);
        let two_h = m.f16(0x4000);
        let nan_h = m.f16(0x7E00);
        let one_h = m.f16(0x3C00);
        let sub_h = m.f16(0x0001);
        let zero_h = m.f16(0x0000);
        let h_from_i = m.cast(b, Cast::Bitcast, one_i16, f16t);
        let i_from_h = m.cast(b, Cast::Bitcast, two_h, i16t);
        let lt = m.cmp(b, pred::OLT, one_h, two_h);
        let nan_ord = m.cmp(b, pred::ORD, nan_h, two_h);
        let sub_gt = m.cmp(b, pred::OGT, sub_h, zero_h);
        m.call(b, sink, vec![h_from_i, i_from_h, lt, nan_ord, sub_gt]);
        m.terminate(b, Term::Ret);

        m.optimise(FOLD | DEAD);
        let Some(sink_call) = m.blocks[b].body.iter().copied().find(|&i| {
            matches!(&m.insts[i as usize].op, Op::Call(_, args) if args.len() == 5)
        }) else {
            panic!("missing sink call");
        };
        let Op::Call(_, args) = &m.insts[sink_call as usize].op else {
            unreachable!();
        };
        let args = args.clone();
        assert_eq!(args[0], m.f16(0x3C00));
        assert_eq!(args[1], m.i16(0x4000));
        assert_eq!(args[2], m.bool(true));
        assert_eq!(args[3], m.bool(false));
        assert_eq!(args[4], m.bool(true));
    }

    #[test]
    fn tracks_native_16bit_usage_and_clears_when_dead() {
        let mut m = Module::default();
        let void = m.void();
        let main_ty = m.func_ty(void, vec![]);
        m.function("main", main_ty, None, true);
        let b = m.new_block();
        let a = m.f16(0x3C00);
        let c = m.f16(0x4000);
        let _dead = m.bin(b, Bin::Add, a, c);
        m.terminate(b, Term::Ret);

        assert!(m.usage().native_16bit);
        m.optimise(DEAD);
        assert!(!m.usage().native_16bit);
    }

    fn barrier_modes_of(m: &Module) -> Vec<u64> {
        let mut modes = Vec::new();
        for blk in &m.blocks {
            for &i in &blk.body {
                if let Op::Call(f, args) = &m.insts[i as usize].op
                    && m.funcs[*f as usize].name == "dx.op.barrier"
                    && args.first().and_then(|&op| m.int_k(op)).map(|k| k.1) == Some(80)
                    && let Some(mode) = args.get(1).and_then(|&v| m.int_k(v)).map(|k| k.1)
                {
                    modes.push(mode);
                }
            }
        }
        modes
    }

    fn block_barrier_modes_of(m: &Module, block: usize) -> Vec<u64> {
        let mut modes = Vec::new();
        for &i in &m.blocks[block].body {
            if let Op::Call(f, args) = &m.insts[i as usize].op
                && m.funcs[*f as usize].name == "dx.op.barrier"
                && args.first().and_then(|&op| m.int_k(op)).map(|k| k.1) == Some(80)
                && let Some(mode) = args.get(1).and_then(|&v| m.int_k(v)).map(|k| k.1)
            {
                modes.push(mode);
            }
        }
        modes
    }

    #[test]
    fn dead_trailing_tgsm_barrier_dropped_while_uav_and_fence_only_kept() {
        use crate::emit::shader::Shader;
        let emit_barrier = |s: &mut Shader, b: usize, mode: u32| {
            let m = s.m.i32(mode);
            let void = s.t.void;
            s.op(b, "barrier", Attr::NoDuplicate, void, 80, &[m]);
        };
        let mut s = Shader::new(false);
        s.lds_dwords = 4;
        let b = s.entry;
        let lds = s.lds();
        let zero = s.m.i32(0);
        let p0 = s.m.element(b, lds, zero);
        s.m.store(b, p0, zero);
        emit_barrier(&mut s, b, 9);
        let v = s.m.load(b, p0);
        emit_barrier(&mut s, b, 9);
        let uav = s.root_uav_handle(0);
        let undef = s.m.undef(s.t.i32);
        let mask = s.m.i8(1);
        let align = s.m.i32(4);
        let void = s.t.void;
        s.op(b, "rawBufferStore.i32", Attr::NoUnwind, void, 140, &[uav, zero, undef, v, undef, undef, undef, mask, align]);
        s.m.terminate(b, Term::Ret);
        s.m.optimise(BARRIERS);
        assert_eq!(barrier_modes_of(&s.m), vec![9]);

        let mut uav_b = Shader::new(false);
        let b = uav_b.entry;
        emit_barrier(&mut uav_b, b, 11);
        uav_b.m.terminate(b, Term::Ret);
        uav_b.m.optimise(BARRIERS);
        assert_eq!(barrier_modes_of(&uav_b.m), vec![11]);

        let mut fence_only = Shader::new(false);
        let b = fence_only.entry;
        emit_barrier(&mut fence_only, b, 8);
        fence_only.m.terminate(b, Term::Ret);
        fence_only.m.optimise(BARRIERS);
        assert_eq!(barrier_modes_of(&fence_only.m), vec![8]);
    }

    #[test]
    fn mixed_barrier_modes_across_loop_backedge_preserve_fences() {
        use crate::emit::shader::Shader;
        let emit_barrier = |s: &mut Shader, b: usize, mode: u32| {
            let m = s.m.i32(mode);
            let void = s.t.void;
            s.op(b, "barrier", Attr::NoDuplicate, void, 80, &[m]);
        };
        let mut s = Shader::new(false);
        s.lds_dwords = 4;
        let entry = s.entry;
        let header = s.m.new_block();
        let latch = s.m.new_block();
        let exit = s.m.new_block();
        let lds = s.lds();
        let zero = s.m.i32(0);
        let one = s.m.i32(1);
        let four = s.m.i32(4);
        let undef = s.m.undef(s.t.i32);
        let mask = s.m.i8(1);
        let align = s.m.i32(4);
        let void = s.t.void;
        let i32t = s.t.i32;

        let p0 = s.m.element(entry, lds, zero);
        let p1 = s.m.element(entry, lds, one);
        let uav = s.root_uav_handle(0);
        let limit = s.op(entry, "threadIdInGroup.i32", Attr::ReadNone, i32t, 95, &[zero]);
        s.m.store(entry, p0, zero);
        emit_barrier(&mut s, entry, 15);
        s.m.terminate(entry, Term::Br(header));

        let iter = s.m.phi(header, i32t);
        emit_barrier(&mut s, header, 11);
        let x = s.m.load(header, p0);
        emit_barrier(&mut s, header, 11);
        let y = s.m.load(header, p1);
        emit_barrier(&mut s, header, 9);
        let z = s.m.load(header, p0);
        emit_barrier(&mut s, header, 13);
        let cond = s.m.cmp(header, pred::IULT, iter, limit);
        s.m.terminate(header, Term::CondBr(cond, latch, exit));

        let xy = s.m.bin(latch, Bin::Add, x, y);
        let sum = s.m.bin(latch, Bin::Add, xy, z);
        s.op(latch, "rawBufferStore.i32", Attr::NoUnwind, void, 140, &[uav, zero, undef, sum, undef, undef, undef, mask, align]);
        emit_barrier(&mut s, latch, 4);
        s.m.store(latch, p0, sum);
        emit_barrier(&mut s, latch, 11);
        let a = s.m.load(latch, p0);
        emit_barrier(&mut s, latch, 9);
        let b_val = s.m.load(latch, p1);
        let out2 = s.m.bin(latch, Bin::Add, a, b_val);
        s.op(latch, "rawBufferStore.i32", Attr::NoUnwind, void, 140, &[uav, four, undef, out2, undef, undef, undef, mask, align]);
        let next = s.m.bin(latch, Bin::Add, iter, one);
        s.m.terminate(latch, Term::Br(header));
        s.m.set_phi(iter, vec![(zero, entry), (next, latch)]);

        let out = s.m.bin(exit, Bin::Add, x, y);
        s.op(exit, "rawBufferStore.i32", Attr::NoUnwind, void, 140, &[uav, zero, undef, out, undef, undef, undef, mask, align]);
        emit_barrier(&mut s, exit, 11);
        emit_barrier(&mut s, exit, 13);
        emit_barrier(&mut s, exit, 9);
        s.m.terminate(exit, Term::Ret);

        s.m.optimise(ALL | BARRIERS);
        assert_eq!(block_barrier_modes_of(&s.m, entry), vec![15]);
        assert_eq!(block_barrier_modes_of(&s.m, header), vec![11, 11, 13]);
        assert_eq!(block_barrier_modes_of(&s.m, latch), vec![4, 11, 9]);
        assert_eq!(block_barrier_modes_of(&s.m, exit), vec![11, 13]);
    }

    #[test]
    fn rewrites_closed_half_phi_and_select_webs() {
        let mut m = Module::default();
        let void = m.void();
        let i1t = m.int(1);
        let i16t = m.int(16);
        let i32t = m.int(32);
        let f16t = m.half();
        let main_ty = m.func_ty(void, vec![]);
        m.function("main", main_ty, None, true);
        let src_ty = m.func_ty(f16t, vec![i32t]);
        let src = m.function("test.src_h", src_ty, Some(Attr::ReadOnly), false);
        let cond_ty = m.func_ty(i1t, vec![i32t]);
        let cond_fn = m.function("test.cond", cond_ty, Some(Attr::ReadOnly), false);
        let sink_ty = m.func_ty(void, vec![f16t, f16t]);
        let sink = m.function("test.sink_h", sink_ty, None, false);

        let entry = m.new_block();
        let header = m.new_block();
        let exit = m.new_block();
        let z = m.i32(0);
        let k16 = m.i32(16);
        let h0 = m.call(entry, src, vec![z]);
        let h0_i16 = m.cast(entry, Cast::Bitcast, h0, i16t);
        let h0_i32 = m.cast(entry, Cast::ZExt, h0_i16, i32t);
        // Also pack a dirty high half into entry value (unobserved since web only truncates low 16 bits).
        let k1234 = m.i32(0x1234);
        let hi_junk = m.bin(entry, Bin::Shl, k1234, k16);
        let h0_packed = m.bin(entry, Bin::Or, h0_i32, hi_junk);
        // Dirty web using NaN sentinel 0x7E00 must remain i32.
        let dirty_cond = m.call(entry, cond_fn, vec![z]);
        let k7e00 = m.i32(0x7E00);
        let dirty_sel = m.select(entry, dirty_cond, h0_i32, k7e00);
        let dirty_tr = m.cast(entry, Cast::Trunc, dirty_sel, i16t);
        let dirty_h = m.cast(entry, Cast::Bitcast, dirty_tr, f16t);
        m.terminate(entry, Term::Br(header));

        let phi = m.phi(header, i32t);
        let tr = m.cast(header, Cast::Trunc, phi, i16t);
        let h_cur = m.cast(header, Cast::Bitcast, tr, f16t);
        let f16_one = m.f16(0x3C00);
        let h_next = m.bin(header, Bin::Add, h_cur, f16_one);
        let hn_i16 = m.cast(header, Cast::Bitcast, h_next, i16t);
        let hn_i32 = m.cast(header, Cast::ZExt, hn_i16, i32t);
        let k1 = m.i32(1);
        let c = m.call(header, cond_fn, vec![k1]);
        let sel = m.select(header, c, hn_i32, z);
        m.terminate(header, Term::CondBr(c, header, exit));
        m.set_phi(phi, vec![(h0_packed, entry), (sel, header)]);

        let out_tr = m.cast(exit, Cast::Trunc, phi, i16t);
        let out_h = m.cast(exit, Cast::Bitcast, out_tr, f16t);
        m.call(exit, sink, vec![out_h, dirty_h]);
        m.terminate(exit, Term::Ret);

        m.optimise(FOLD | DEAD);

        let V::Inst(phi_id) = phi else { unreachable!() };
        let V::Inst(sel_id) = sel else { unreachable!() };
        let V::Inst(dirty_id) = dirty_sel else { unreachable!() };
        assert_eq!(m.insts[phi_id as usize].ty, f16t, "closed half loop phi must rewrite to half");
        assert_eq!(m.insts[sel_id as usize].ty, f16t, "closed half select must rewrite to half");
        assert_eq!(m.insts[dirty_id as usize].ty, i32t, "dirty web with NaN 0x7E00 must stay i32");
    }

    #[test]
    fn const_bitcast_preserves_subnormal_and_snan_f16_bits() {
        let mut m = Module::default();
        let void = m.void();
        let f16t = m.half();
        let main_ty = m.func_ty(void, vec![]);
        m.function("main", main_ty, None, true);
        let sink_ty = m.func_ty(void, vec![f16t, f16t, f16t, f16t]);
        let sink = m.function("test.sink_f16", sink_ty, None, false);

        let b = m.new_block();
        let norm_i = m.i16(0x3C00); // +1.0 (bit-preserving)
        let neg0_i = m.i16(0x8000); // -0.0 (bit-preserving)
        let sub_i = m.i16(0x0001); // smallest subnormal (NOT bit-preserving)
        let snan_i = m.i16(0x7C01); // sNaN payload (NOT bit-preserving)
        let c_norm = m.cast(b, Cast::Bitcast, norm_i, f16t);
        let c_neg0 = m.cast(b, Cast::Bitcast, neg0_i, f16t);
        let c_sub = m.cast(b, Cast::Bitcast, sub_i, f16t);
        let c_snan = m.cast(b, Cast::Bitcast, snan_i, f16t);
        m.call(b, sink, vec![c_norm, c_neg0, c_sub, c_snan]);
        m.terminate(b, Term::Ret);

        m.optimise(FOLD | DEAD);
        let Some(sink_call) = m.blocks[b].body.iter().copied().find(|&i| {
            matches!(&m.insts[i as usize].op, Op::Call(_, args) if args.len() == 4)
        }) else {
            panic!("missing sink call");
        };
        let Op::Call(_, args) = &m.insts[sink_call as usize].op else {
            unreachable!();
        };
        let args = args.clone();
        assert_eq!(args[0], m.f16(0x3C00), "normal f16 bitcast should fold");
        assert_eq!(args[1], m.f16(0x8000), "-0.0 f16 bitcast should fold");
        assert!(matches!(args[2], V::Inst(_)), "subnormal i16->half bitcast must stay explicit");
        assert!(matches!(args[3], V::Inst(_)), "sNaN i16->half bitcast must stay explicit");
    }

    #[test]
    fn wave_read_lane_first_in_divergent_branch_is_not_wave_uniform() {
        use crate::emit::shader::Shader;
        let mut s = Shader::new(false);
        let entry = s.entry;
        let then_b = s.m.new_block();
        let else_b = s.m.new_block();
        let merge_b = s.m.new_block();
        let zero = s.m.i32(0);
        let four = s.m.i32(4);
        let eight = s.m.i32(8);
        let undef = s.m.undef(s.t.i32);
        let mask = s.m.i8(1);
        let align = s.m.i32(4);
        let i32t = s.t.i32;
        let void = s.t.void;
        let res_i32 = s.m.named_struct("dx.types.ResRet.i32", vec![i32t, i32t, i32t, i32t, i32t]);
        let srv = s.root_srv_handle(0);
        let uav = s.root_uav_handle(0);

        // Divergent lane condition in entry
        let tid = s.op(entry, "threadIdInGroup.i32", Attr::ReadNone, i32t, 95, &[zero]);
        let cond = s.m.cmp(entry, pred::NE, tid, zero);
        // Entry-block waveReadLaneFirst IS wave-uniform
        let entry_wrlf = s.op(entry, "waveReadLaneFirst.i32", Attr::NoUnwind, i32t, 118, &[tid]);
        let entry_load = s.op(entry, "rawBufferLoad.i32", Attr::ReadOnly, res_i32, 139, &[srv, entry_wrlf, undef, mask, align]);
        let entry_val = s.m.extract(entry, entry_load, 0);
        s.m.terminate(entry, Term::CondBr(cond, then_b, else_b));

        // Divergent-branch waveReadLaneFirst must NOT be marked wave-uniform
        let div_wrlf = s.op(then_b, "waveReadLaneFirst.i32", Attr::NoUnwind, i32t, 118, &[tid]);
        let div_load = s.op(then_b, "rawBufferLoad.i32", Attr::ReadOnly, res_i32, 139, &[srv, div_wrlf, undef, mask, align]);
        let div_val = s.m.extract(then_b, div_load, 0);
        // Non-entry groupId stays wave-uniform
        let gid = s.op(then_b, "groupId.i32", Attr::ReadNone, i32t, 94, &[zero]);
        let gid_load = s.op(then_b, "rawBufferLoad.i32", Attr::ReadOnly, res_i32, 139, &[srv, gid, undef, mask, align]);
        let gid_val = s.m.extract(then_b, gid_load, 0);
        let then_sum = s.m.bin(then_b, Bin::Add, div_val, gid_val);
        let bfalse = s.m.bool(false);
        // Divergent createHandleFromHeap driven by div_wrlf must NOT be hoisted as CBufferSafe
        let h_then = s.op(then_b, "createHandleFromHeap", Attr::ReadNone, s.t.handle, 218, &[div_wrlf, bfalse, bfalse]);
        s.m.terminate(then_b, Term::Br(merge_b));

        let div_wrlf_e = s.op(else_b, "waveReadLaneFirst.i32", Attr::NoUnwind, i32t, 118, &[tid]);
        let h_else = s.op(else_b, "createHandleFromHeap", Attr::ReadNone, s.t.handle, 218, &[div_wrlf_e, bfalse, bfalse]);
        let _ = (h_then, h_else);
        s.m.terminate(else_b, Term::Br(merge_b));

        let out_phi = s.m.phi(merge_b, i32t);
        s.m.set_phi(out_phi, vec![(then_sum, then_b), (zero, else_b)]);
        let total = s.m.bin(merge_b, Bin::Add, entry_val, out_phi);
        s.op(merge_b, "rawBufferStore.i32", Attr::NoUnwind, void, 140, &[uav, zero, undef, total, undef, undef, undef, mask, align]);
        s.op(merge_b, "rawBufferStore.i32", Attr::NoUnwind, void, 140, &[uav, four, undef, entry_val, undef, undef, undef, mask, align]);
        s.op(merge_b, "rawBufferStore.i32", Attr::NoUnwind, void, 140, &[uav, eight, undef, out_phi, undef, undef, undef, mask, align]);
        s.m.terminate(merge_b, Term::Ret);

        let tree = s.m.dominator_tree();
        let escaped = s.m.escaped_globals(&tree.order);
        let uniform = s.m.compute_wave_uniform_with(&tree, Some(&escaped));
        let V::Inst(entry_wrlf_id) = entry_wrlf else { unreachable!() };
        let V::Inst(div_wrlf_id) = div_wrlf else { unreachable!() };
        let V::Inst(div_load_id) = div_load else { unreachable!() };
        let V::Inst(gid_id) = gid else { unreachable!() };
        let V::Inst(gid_load_id) = gid_load else { unreachable!() };
        let V::Inst(h_then_id) = h_then else { unreachable!() };
        assert!(uniform[entry_wrlf_id as usize], "entry waveReadLaneFirst should be wave-uniform");
        assert!(!uniform[div_wrlf_id as usize], "divergent-branch waveReadLaneFirst must NOT be wave-uniform");
        assert!(!uniform[div_load_id as usize], "load indexed by divergent-branch waveReadLaneFirst must NOT be wave-uniform");
        assert!(!uniform[h_then_id as usize], "createHandleFromHeap indexed by divergent-branch waveReadLaneFirst must NOT be wave-uniform");
        assert!(uniform[gid_id as usize], "groupId in non-entry block should stay wave-uniform");
        assert!(uniform[gid_load_id as usize], "load indexed by groupId in non-entry block should stay wave-uniform");

        // Verify scalarize_wave_uniform_loads wraps gid_val but NOT div_val, and hoist_common_pure keeps h_then out of entry.
        s.m.scalarize_wave_uniform_loads();
        s.m.hoist_common_pure();
        let wraps_val = |m: &Module, target: V| -> bool {
            m.blocks[then_b].body.iter().any(|&id| {
                matches!(&m.insts[id as usize].op, Op::Call(f, args)
                    if m.funcs[*f as usize].name == "dx.op.waveReadLaneFirst.i32" && args.get(1) == Some(&target))
            })
        };
        assert!(!wraps_val(&s.m, div_val), "div_val must NOT be scalarized with waveReadLaneFirst");
        assert!(wraps_val(&s.m, gid_val), "gid_val should still be scalarized with waveReadLaneFirst");
        let entry_has_heap = s.m.blocks[entry].body.iter().any(|&id| {
            matches!(&s.m.insts[id as usize].op, Op::Call(f, _)
                if s.m.funcs[*f as usize].name == "dx.op.createHandleFromHeap")
        });
        assert!(!entry_has_heap, "divergent createHandleFromHeap must NOT be hoisted into entry");
    }

    struct Kit {
        m: Module,
        b: usize,
        reads: V,
        writes: V,
    }

    fn kit() -> Kit {
        let mut m = Module::default();
        let i32t = m.int(32);
        let void = m.void();
        let fty = m.func_ty(i32t, vec![i32t, i32t]);
        m.ptr(fty);
        let reads = m.function("dx.op.bufferLoad.i32", fty, Some(Attr::ReadOnly), false);
        let writes = m.function("dx.op.bufferStore.i32", fty, Some(Attr::NoUnwind), false);
        let main_ty = m.func_ty(void, vec![]);
        m.ptr(main_ty);
        m.function("main", main_ty, None, true);
        let b = m.new_block();
        Kit {
            m,
            b,
            reads,
            writes,
        }
    }

    fn stores(m: &Module, b: usize) -> Vec<Vec<V>> {
        m.blocks[b]
            .body
            .iter()
            .filter_map(|&i| match &m.insts[i as usize].op {
                Op::Call(g, args) if m.funcs[*g as usize].name.contains("Store") => {
                    Some(args.clone())
                }
                _ => None,
            })
            .collect()
    }

    fn build_random_module(seed: u64) -> Module {
        let mut state = seed.wrapping_add(0x9E37_79B9_7F4A_7C15);
        let mut next = || -> u64 {
            state ^= state << 13;
            state ^= state >> 7;
            state ^= state << 17;
            state
        };
        let mut k = kit();
        let i32t = k.m.int(32);
        let f32t = k.m.float();
        let (k0, k1, k2, k4) = (k.m.i32(0), k.m.i32(1), k.m.i32(2), k.m.i32(4));
        let mut cur = k.b;
        let mut live_v = k.m.call(cur, k.reads, vec![k0, k0]);
        let stages = 3 + (next() % 4) as usize;
        for s in 0..stages {
            let kind = next() % 4;
            match kind {
                0 => {
                    // Diamond with optional trampoline and phi
                    let cond = k.m.cmp(cur, pred::IULT, live_v, k4);
                    let t_blk = k.m.new_block();
                    let f_blk = k.m.new_block();
                    let tramp = k.m.new_block();
                    let join = k.m.new_block();
                    k.m.terminate(cur, Term::CondBr(cond, t_blk, f_blk));
                    let tv = if next() % 2 == 0 {
                        k.m.bin(t_blk, Bin::Add, live_v, k1)
                    } else {
                        let _dead = k.m.bin(t_blk, Bin::Xor, live_v, k2);
                        live_v
                    };
                    k.m.terminate(t_blk, Term::Br(tramp));
                    k.m.terminate(tramp, Term::Br(join));
                    let fv = if next() % 2 == 0 {
                        k.m.bin(f_blk, Bin::Sub, live_v, k1)
                    } else {
                        live_v
                    };
                    k.m.terminate(f_blk, Term::Br(join));
                    let p = k.m.phi(join, i32t);
                    k.m.set_phi(p, vec![(tv, tramp), (fv, f_blk)]);
                    live_v = p;
                    cur = join;
                }
                1 => {
                    // Simple counted loop with float bitcast round-trip
                    let head = k.m.new_block();
                    let latch = k.m.new_block();
                    let exit = k.m.new_block();
                    k.m.terminate(cur, Term::Br(head));
                    let iv = k.m.phi(head, i32t);
                    let acc = k.m.phi(head, i32t);
                    let acc_f = k.m.cast(head, Cast::Bitcast, acc, f32t);
                    let one_f = k.m.f32(1.0f32.to_bits());
                    let acc_next_f = k.m.bin(head, Bin::Add, acc_f, one_f);
                    let acc_next = k.m.cast(head, Cast::Bitcast, acc_next_f, i32t);
                    k.m.terminate(head, Term::Br(latch));
                    let iv_next = k.m.bin(latch, Bin::Add, iv, k1);
                    let cont = k.m.cmp(latch, pred::IULT, iv_next, k4);
                    k.m.terminate(latch, Term::CondBr(cont, head, exit));
                    k.m.set_phi(iv, vec![(k0, cur), (iv_next, latch)]);
                    k.m.set_phi(acc, vec![(live_v, cur), (acc_next, latch)]);
                    live_v = acc;
                    cur = exit;
                }
                2 => {
                    // Unconditional trampoline chain
                    let b1 = k.m.new_block();
                    let b2 = k.m.new_block();
                    k.m.terminate(cur, Term::Br(b1));
                    k.m.terminate(b1, Term::Br(b2));
                    let ks = k.m.i32(s as u32);
                    let v2 = k.m.bin(b2, Bin::Xor, live_v, ks);
                    live_v = v2;
                    cur = b2;
                }
                _ => {
                    // Same-target conditional branch or select
                    let cond = k.m.cmp(cur, pred::NE, live_v, k0);
                    let nxt = k.m.new_block();
                    if next() % 2 == 0 {
                        k.m.terminate(cur, Term::CondBr(cond, nxt, nxt));
                    } else {
                        let sel = k.m.select(cur, cond, live_v, k1);
                        live_v = sel;
                        k.m.terminate(cur, Term::Br(nxt));
                    }
                    cur = nxt;
                }
            }
        }
        k.m.call(cur, k.writes, vec![live_v, k0]);
        k.m.terminate(cur, Term::Ret);
        k.m
    }

    #[test]
    fn simplify_cfg_coalesces_chains_dead_diamonds_and_unlocks_cross_block_loads() {
        // 1. Chain `entry -> b1 -> b2` with chained single-pred phis and duplicate
        //    shared loads after an LDS store: coalescing into `entry` unlocks
        //    within-block `LOADS` reuse across the former block boundary.
        let mut k = kit();
        let i32t = k.m.int(32);
        let arr = k.m.array(4, i32t);
        let lds = k.m.global("lds", arr, 3);
        let (k0, k1) = (k.m.i32(0), k.m.i32(1));
        let (b1, b2) = (k.m.new_block(), k.m.new_block());

        let ptr0 = k.m.element(k.b, lds, k0);
        let ld0 = k.m.load(k.b, ptr0);
        k.m.store(k.b, ptr0, ld0);
        k.m.terminate(k.b, Term::Br(b1));

        let p1 = k.m.phi(b1, i32t);
        k.m.set_phi(p1, vec![(ld0, k.b)]);
        let ld1 = k.m.load(b1, ptr0);
        k.m.terminate(b1, Term::Br(b2));

        let p2 = k.m.phi(b2, i32t);
        k.m.set_phi(p2, vec![(p1, b1)]);
        let ld2 = k.m.load(b2, ptr0);
        let sum = k.m.bin(b2, Bin::Add, p2, ld1);
        let sum2 = k.m.bin(b2, Bin::Add, sum, ld2);
        k.m.call(b2, k.writes, vec![sum2, k1]);
        k.m.terminate(b2, Term::Ret);

        k.m.optimise(FOLD | REUSE | LOADS | DEAD);
        let reached = k.m.reached();
        assert_eq!(reached.iter().filter(|&&r| r).count(), 1);
        assert!(matches!(k.m.blocks[k.b].term, Some(Term::Ret)));
        let load_count = k.m.blocks[k.b]
            .body
            .iter()
            .filter(|&&id| matches!(k.m.insts[id as usize].op, Op::Load(_)))
            .count();
        assert_eq!(load_count, 2, "cross-block duplicate LDS load after store must reuse");
        k.m.write();

        // 2. Empty dead diamond collapses completely into a single straight-line block.
        let mut m = Module::default();
        let i32t = m.int(32);
        let void = m.void();
        let fty = m.func_ty(i32t, vec![i32t, i32t]);
        m.ptr(fty);
        let reads = m.function("dx.op.bufferLoad.i32", fty, Some(Attr::ReadOnly), false);
        let writes = m.function("dx.op.bufferStore.i32", fty, Some(Attr::NoUnwind), false);
        let main_ty = m.func_ty(void, vec![]);
        m.ptr(main_ty);
        m.function("main", main_ty, None, true);
        let b = m.new_block();
        let (one, two) = (m.i32(1), m.i32(2));
        let x = m.call(b, reads, vec![one, one]);
        let y = m.call(b, reads, vec![two, two]);
        let c = m.cmp(b, pred::IULT, x, y);
        let (then, other, join) = (m.new_block(), m.new_block(), m.new_block());
        m.terminate(b, Term::CondBr(c, then, other));
        let _dead_then = m.bin(then, Bin::Add, x, y);
        let _dead_other = m.bin(other, Bin::Xor, x, y);
        m.terminate(then, Term::Br(join));
        m.terminate(other, Term::Br(join));
        let p = m.phi(join, i32t);
        m.set_phi(p, vec![(x, then), (x, other)]);
        m.call(join, writes, vec![p, y]);
        m.terminate(join, Term::Ret);
        m.optimise(ALL);
        assert_eq!(m.reached().iter().filter(|&&r| r).count(), 1);
        assert!(matches!(m.blocks[b].term, Some(Term::Ret)));
        assert_eq!(stores(&m, b), [[x, y]]);
        m.write();

        // 3. Negative controls: live loop header and degenerate dead phi cycle.
        let mut k = kit();
        let i32t = k.m.int(32);
        let (k0, k1, k4) = (k.m.i32(0), k.m.i32(1), k.m.i32(4));
        let (head, pre, dead_cyc, exit) =
            (k.m.new_block(), k.m.new_block(), k.m.new_block(), k.m.new_block());
        k.m.terminate(k.b, Term::Br(head));
        let iv = k.m.phi(head, i32t);
        let next = k.m.bin(head, Bin::Add, iv, k1);
        let more = k.m.cmp(head, pred::IULT, next, k4);
        k.m.terminate(head, Term::CondBr(more, head, pre));
        k.m.set_phi(iv, vec![(k0, k.b), (next, head)]);
        k.m.call(pre, k.writes, vec![next, k0]);
        k.m.terminate(pre, Term::Br(dead_cyc));
        let ca = k.m.phi(dead_cyc, i32t);
        let cb = k.m.phi(dead_cyc, i32t);
        k.m.set_phi(ca, vec![(cb, pre)]);
        k.m.set_phi(cb, vec![(ca, pre)]);
        k.m.call(dead_cyc, k.writes, vec![next, k1]);
        k.m.terminate(dead_cyc, Term::Br(exit));
        k.m.terminate(exit, Term::Ret);
        // Without DEAD first, dead phi cycle prevents merging `dead_cyc` into `pre`.
        k.m.optimise(FOLD);
        assert!(matches!(k.m.blocks[pre].term, Some(Term::Br(t)) if t == dead_cyc));
        assert!(!k.m.blocks[dead_cyc].phis.is_empty());
        k.m.write();
        // With FULL passes, `drop_dead_insts` clears the dead cycle and coalesces cleanly.
        k.m.optimise(ALL);
        assert!(matches!(k.m.blocks[pre].term, Some(Term::Ret)));
        assert_eq!(stores(&k.m, pre), [[next, k0], [next, k1]]);
        k.m.write();
    }

    #[test]
    fn simplify_cfg_resolves_descending_block_phi_chain() {
        let mut k = kit();
        let i32t = k.m.int(32);
        let (one, two) = (k.m.i32(1), k.m.i32(2));
        let x_val = k.m.call(k.b, k.reads, vec![one, one]);
        let y_val = k.m.call(k.b, k.reads, vec![two, two]);
        let cond = k.m.cmp(k.b, pred::IULT, x_val, y_val);
        // Blocks in non-topological index order: chain `x(3) -> a(1) -> b(2)`.
        let a = k.m.new_block(); // 1
        let b = k.m.new_block(); // 2
        let x = k.m.new_block(); // 3
        let alt = k.m.new_block(); // 4
        k.m.terminate(k.b, Term::CondBr(cond, x, alt));
        k.m.call(alt, k.writes, vec![y_val, one]);
        k.m.terminate(alt, Term::Ret);

        // Allocate `p_b` before `p_a` so `p_b < p_a` in `insts`.
        let p_b = k.m.phi(b, i32t);
        let p_a = k.m.phi(a, i32t);
        k.m.set_phi(p_a, vec![(x_val, x)]);
        k.m.set_phi(p_b, vec![(p_a, a)]);

        k.m.terminate(x, Term::Br(a));
        k.m.terminate(a, Term::Br(b));
        k.m.call(b, k.writes, vec![p_b, two]);
        k.m.terminate(b, Term::Ret);

        k.m.optimise(FOLD | DEAD);
        let reached = k.m.reached();
        assert!(!reached[a] && !reached[b], "a and b must coalesce into x");
        assert!(reached[x]);
        assert!(matches!(k.m.blocks[x].term, Some(Term::Ret)));
        assert_eq!(stores(&k.m, x), [[x_val, two]]);
        k.m.write();
    }

    #[test]
    fn simplify_cfg_prune_then_coalesce_resolves_phi_via_repl() {
        // Exercises `prune()` -> `simplify_cfg` coalesce `repl` rewriting in one round.
        let mut k = kit();
        let i32t = k.m.int(32);
        let (k0, k1, k2) = (k.m.i32(0), k.m.i32(1), k.m.i32(2));
        let v1 = k.m.call(k.b, k.reads, vec![k0, k0]);
        let v2 = k.m.call(k.b, k.reads, vec![k1, k1]);
        let true_k = k.m.bool(true);
        // Descending block indices: exit(3) -> alt(2) -> join `j`(1), dead `o`(4).
        let j = k.m.new_block(); // 1
        let alt = k.m.new_block(); // 2
        let exit = k.m.new_block(); // 3
        let o = k.m.new_block(); // 4
        k.m.terminate(k.b, Term::CondBr(true_k, j, o));
        k.m.terminate(o, Term::Br(j));

        let phi = k.m.phi(j, i32t);
        k.m.set_phi(phi, vec![(v1, k.b), (v2, o)]);
        let cond_in = k.m.call(k.b, k.reads, vec![k2, k2]);
        let c = k.m.cmp(j, pred::IULT, phi, cond_in);
        k.m.terminate(j, Term::CondBr(c, exit, alt));

        k.m.call(alt, k.writes, vec![phi, k2]);
        k.m.terminate(alt, Term::Br(exit));
        let succ_phi = k.m.phi(exit, i32t);
        k.m.set_phi(succ_phi, vec![(phi, j), (k0, alt)]);
        k.m.call(exit, k.writes, vec![succ_phi, k1]);
        k.m.terminate(exit, Term::Ret);

        // Run `prune` + `simplify_cfg` directly (no `merge` beforehand) so `repl` fires.
        assert!(k.m.prune());
        assert!(k.m.simplify_cfg(None));
        let reached = k.m.reached();
        assert!(!reached[j] && !reached[o], "j must coalesce into entry after prune");
        let Some(Term::CondBr(term_c, _, _)) = k.m.blocks[k.b].term else {
            panic!("expected CondBr in entry");
        };
        let &Op::Cmp(_, ca, _) = &k.m.insts[match term_c {
            V::Inst(id) => id as usize,
            _ => panic!("expected cmp inst as condition"),
        }]
        .op
        else {
            panic!("expected cmp op");
        };
        assert_eq!(ca, v1, "cmp operand must resolve through repl to v1");
        assert_eq!(stores(&k.m, alt), [[v1, k2]], "store operand must resolve to v1");
        let Op::Phi(inc) = &k.m.insts[match succ_phi {
            V::Inst(id) => id as usize,
            _ => panic!("expected phi inst"),
        }]
        .op
        else {
            panic!("expected phi");
        };
        assert_eq!(inc, &[(v1, k.b), (k0, alt)], "successor phi must rewrite operand and block");
        k.m.write();
    }

    #[test]
    fn simplify_cfg_condbr_same_target_agreeing_phis_folds() {
        let mut k = kit();
        let i32t = k.m.int(32);
        let (k0, k1, k2) = (k.m.i32(0), k.m.i32(1), k.m.i32(2));
        let x = k.m.call(k.b, k.reads, vec![k0, k0]);
        let y = k.m.call(k.b, k.reads, vec![k1, k1]);
        let cond = k.m.cmp(k.b, pred::IULT, x, y);
        let b = k.m.new_block();
        let z = k.m.new_block();
        let t = k.m.new_block();
        let br_c = k.m.cmp(b, pred::IULT, y, k2);
        k.m.terminate(k.b, Term::CondBr(cond, b, z));
        k.m.terminate(b, Term::CondBr(br_c, t, t));
        k.m.terminate(z, Term::Br(t));
        let p = k.m.phi(t, i32t);
        k.m.set_phi(p, vec![(x, b), (x, b), (y, z)]);
        k.m.call(t, k.writes, vec![p, k0]);
        k.m.terminate(t, Term::Ret);

        assert!(k.m.simplify_cfg(None));
        assert!(matches!(k.m.blocks[b].term, Some(Term::Br(dst)) if dst == t));
        let Op::Phi(inc) = &k.m.insts[match p {
            V::Inst(id) => id as usize,
            _ => panic!("expected phi"),
        }]
        .op
        else {
            panic!("expected phi op");
        };
        assert_eq!(inc, &[(x, b), (y, z)]);
        k.m.write();
    }

    #[test]
    fn simplify_cfg_condbr_same_target_disagreeing_phis_kept() {
        let mut k = kit();
        let i32t = k.m.int(32);
        let (k0, k1) = (k.m.i32(0), k.m.i32(1));
        let x = k.m.call(k.b, k.reads, vec![k0, k0]);
        let y = k.m.call(k.b, k.reads, vec![k1, k1]);
        let cond = k.m.cmp(k.b, pred::IULT, x, y);
        let b = k.m.new_block();
        let t = k.m.new_block();
        k.m.terminate(k.b, Term::Br(b));
        k.m.terminate(b, Term::CondBr(cond, t, t));
        let p = k.m.phi(t, i32t);
        k.m.set_phi(p, vec![(x, b), (y, b)]);
        k.m.call(t, k.writes, vec![p, k0]);
        k.m.terminate(t, Term::Ret);

        k.m.optimise(ALL);
        assert!(matches!(k.m.blocks[k.b].term, Some(Term::CondBr(_, a, c)) if a == t && c == t));
        let Op::Phi(inc) = &k.m.insts[match p {
            V::Inst(id) => id as usize,
            _ => panic!("expected phi"),
        }]
        .op
        else {
            panic!("expected phi op");
        };
        assert_eq!(inc.len(), 2);
        k.m.write();
    }

    #[test]
    fn simplify_cfg_condbr_self_loop_same_target() {
        let mut k = kit();
        let (k0, k1) = (k.m.i32(0), k.m.i32(1));
        let x = k.m.call(k.b, k.reads, vec![k0, k0]);
        let cond = k.m.cmp(k.b, pred::IULT, x, k1);
        let b = k.m.new_block();
        k.m.terminate(k.b, Term::Br(b));
        k.m.call(b, k.writes, vec![x, k0]);
        k.m.terminate(b, Term::CondBr(cond, b, b));

        k.m.optimise(ALL);
        let reached = k.m.reached();
        assert!(reached[k.b] && reached[b], "loop entry k.b and self-loop b remain distinct");
        assert!(matches!(k.m.blocks[b].term, Some(Term::Br(dst)) if dst == b));
        k.m.write();
    }

    #[test]
    fn simplify_cfg_thread_into_existing_pred_target_phi_free() {
        let mut k = kit();
        let (k0, k1) = (k.m.i32(0), k.m.i32(1));
        let x = k.m.call(k.b, k.reads, vec![k0, k0]);
        let y = k.m.call(k.b, k.reads, vec![k1, k1]);
        let cond = k.m.cmp(k.b, pred::IULT, x, y);
        let e = k.m.new_block();
        let t = k.m.new_block();
        k.m.terminate(k.b, Term::CondBr(cond, e, t));
        k.m.terminate(e, Term::Br(t));
        k.m.call(t, k.writes, vec![x, k1]);
        k.m.terminate(t, Term::Ret);

        k.m.optimise(ALL);
        let reached = k.m.reached();
        assert!(!reached[e] && !reached[t]);
        assert!(matches!(k.m.blocks[k.b].term, Some(Term::Ret)));
        assert_eq!(stores(&k.m, k.b), [[x, k1]]);
        k.m.write();
    }

    #[test]
    fn simplify_cfg_no_thread_into_phi_target() {
        let mut k = kit();
        let i32t = k.m.int(32);
        let (k0, k1) = (k.m.i32(0), k.m.i32(1));
        let v1 = k.m.call(k.b, k.reads, vec![k0, k0]);
        let v2 = k.m.call(k.b, k.reads, vec![k1, k1]);
        let cond = k.m.cmp(k.b, pred::IULT, v1, v2);
        let e = k.m.new_block();
        let t = k.m.new_block();
        k.m.terminate(k.b, Term::CondBr(cond, e, t));
        k.m.terminate(e, Term::Br(t));
        let p = k.m.phi(t, i32t);
        k.m.set_phi(p, vec![(v1, e), (v2, k.b)]);
        k.m.call(t, k.writes, vec![p, k0]);
        k.m.terminate(t, Term::Ret);

        k.m.optimise(ALL);
        let reached = k.m.reached();
        assert!(reached[e] && reached[t], "empty edge block e must stay for t's phi");
        assert!(matches!(k.m.blocks[k.b].term, Some(Term::CondBr(_, a, b)) if a == e && b == t));
        let Op::Phi(inc) = &k.m.insts[match p {
            V::Inst(id) => id as usize,
            _ => panic!("expected phi"),
        }]
        .op
        else {
            panic!("expected phi op");
        };
        assert_eq!(inc, &[(v1, e), (v2, k.b)]);
        k.m.write();
    }

    #[test]
    fn simplify_cfg_trampoline_cycle_terminates() {
        let mut k = kit();
        let (k0, k1) = (k.m.i32(0), k.m.i32(1));
        let x = k.m.call(k.b, k.reads, vec![k0, k0]);
        let cond = k.m.cmp(k.b, pred::IULT, x, k1);
        let e1 = k.m.new_block();
        let e2 = k.m.new_block();
        let exit = k.m.new_block();
        k.m.terminate(k.b, Term::CondBr(cond, e1, exit));
        k.m.terminate(e1, Term::Br(e2));
        k.m.terminate(e2, Term::Br(e1));
        k.m.call(exit, k.writes, vec![x, k0]);
        k.m.terminate(exit, Term::Ret);

        k.m.optimise(ALL);
        let reached = k.m.reached();
        let live_empty: Vec<usize> = [e1, e2].into_iter().filter(|&b| reached[b]).collect();
        assert_eq!(live_empty.len(), 1, "cycle collapses to a single self-loop block");
        let rep = live_empty[0];
        assert!(matches!(k.m.blocks[rep].term, Some(Term::Br(dst)) if dst == rep));
        k.m.write();
    }

    #[test]
    fn simplify_cfg_trampoline_chain_descending_indices() {
        let mut k = kit();
        let (k0, k1, k2, k3, k4, k5) = (
            k.m.i32(0),
            k.m.i32(1),
            k.m.i32(2),
            k.m.i32(3),
            k.m.i32(4),
            k.m.i32(5),
        );
        let x = k.m.call(k.b, k.reads, vec![k0, k0]);
        let c0 = k.m.cmp(k.b, pred::IULT, x, k1);
        let c1 = k.m.cmp(k.b, pred::IULT, x, k2);
        let c2 = k.m.cmp(k.b, pred::IULT, x, k3);
        let c3 = k.m.cmp(k.b, pred::IULT, x, k4);
        let c4 = k.m.cmp(k.b, pred::IULT, x, k5);
        let e1 = k.m.new_block();
        let e2 = k.m.new_block();
        let e3 = k.m.new_block();
        let t = k.m.new_block();
        let p0 = k.m.new_block();
        let p1 = k.m.new_block();
        let p2 = k.m.new_block();
        let p3 = k.m.new_block();
        let p4 = k.m.new_block();
        // Every node in `e3 -> e2 -> e1 -> t` has `pred_count >= 2` (e3: 3, e2: 2, e1: 2, t: 2),
        // blocking Step 2 coalescing so Step 3 threads `p4`, folds `p0`/`p2`, and reaps `e3 -> e2 -> e1`.
        k.m.terminate(k.b, Term::CondBr(c0, p0, p1));
        k.m.call(p0, k.writes, vec![x, k0]);
        k.m.terminate(p0, Term::CondBr(c1, e3, e2));
        k.m.call(p1, k.writes, vec![x, k1]);
        k.m.terminate(p1, Term::CondBr(c2, p2, p3));
        k.m.call(p2, k.writes, vec![x, k2]);
        k.m.terminate(p2, Term::CondBr(c3, e3, e1));
        k.m.call(p3, k.writes, vec![x, k3]);
        k.m.terminate(p3, Term::CondBr(c4, p4, t));
        k.m.call(p4, k.writes, vec![x, k4]);
        k.m.terminate(p4, Term::Br(e3));
        k.m.terminate(e3, Term::Br(e2));
        k.m.terminate(e2, Term::Br(e1));
        k.m.terminate(e1, Term::Br(t));
        k.m.call(t, k.writes, vec![x, k0]);
        k.m.terminate(t, Term::Ret);

        assert!(k.m.simplify_cfg(None));
        let reached = k.m.reached();
        assert!(!reached[e3] && !reached[e2] && !reached[e1] && reached[t]);
        assert!(matches!(k.m.blocks[p0].term, Some(Term::Br(dst)) if dst == t));
        assert!(matches!(k.m.blocks[p2].term, Some(Term::Br(dst)) if dst == t));
        assert!(matches!(k.m.blocks[p4].term, Some(Term::Br(dst)) if dst == t));
        k.m.write();
    }

    #[test]
    fn simplify_cfg_coalesces_latch_into_header_self_loop() {
        let mut k = kit();
        let i32t = k.m.int(32);
        let (k0, k1, k4) = (k.m.i32(0), k.m.i32(1), k.m.i32(4));
        let h = k.m.new_block();
        let l = k.m.new_block();
        let exit = k.m.new_block();
        k.m.terminate(k.b, Term::Br(h));
        let iv = k.m.phi(h, i32t);
        k.m.terminate(h, Term::Br(l));
        let next = k.m.bin(l, Bin::Add, iv, k1);
        let c = k.m.cmp(l, pred::IULT, next, k4);
        k.m.terminate(l, Term::CondBr(c, h, exit));
        k.m.set_phi(iv, vec![(k0, k.b), (next, l)]);
        k.m.call(exit, k.writes, vec![next, k0]);
        k.m.terminate(exit, Term::Ret);

        k.m.optimise(ALL);
        let reached = k.m.reached();
        assert!(reached[h] && !reached[l], "latch l must coalesce into h");
        let Op::Phi(inc) = &k.m.insts[match iv {
            V::Inst(id) => id as usize,
            _ => panic!("expected phi"),
        }]
        .op
        else {
            panic!("expected phi op");
        };
        assert_eq!(inc, &[(k0, k.b), (next, h)]);
        k.m.single_latches();
        k.m.write();
    }

    #[test]
    fn simplify_cfg_ignores_unreachable_preds_fold_only_and_dead() {
        for passes in [FOLD, ALL] {
            let mut k = kit();
            let i32t = k.m.int(32);
            let (k0, k1) = (k.m.i32(0), k.m.i32(1));
            let x = k.m.call(k.b, k.reads, vec![k0, k0]);
            let c = k.m.cmp(k.b, pred::IULT, x, k1);
            let b = k.m.new_block();
            let u1 = k.m.new_block();
            let u2 = k.m.new_block();
            k.m.terminate(k.b, Term::Br(b));
            let p = k.m.phi(b, i32t);
            k.m.set_phi(p, vec![(x, k.b)]);
            k.m.call(b, k.writes, vec![p, k0]);
            k.m.terminate(b, Term::Ret);
            // Unreachable cycle referencing `p` and branching into `b`.
            let bt = k.m.bool(true);
            let uc = k.m.bin(u1, Bin::Xor, c, bt);
            let _ = k.m.bin(u1, Bin::Add, p, k1);
            k.m.terminate(u1, Term::CondBr(uc, u2, b));
            k.m.terminate(u2, Term::Br(u1));

            k.m.optimise(passes);
            k.m.write();
        }
    }

    #[test]
    fn simplify_cfg_preserves_dedicated_loop_exit() {
        let mut k = kit();
        let i32t = k.m.int(32);
        let (k0, k1, k4) = (k.m.i32(0), k.m.i32(1), k.m.i32(4));
        let init_v = k.m.call(k.b, k.reads, vec![k0, k0]);
        let init_c = k.m.cmp(k.b, pred::IULT, init_v, k4);
        let h = k.m.new_block();
        let exit_edge = k.m.new_block();
        let other_arm = k.m.new_block();
        let multi_exit = k.m.new_block();
        k.m.terminate(k.b, Term::CondBr(init_c, h, other_arm));
        let iv = k.m.phi(h, i32t);
        let next = k.m.bin(h, Bin::Add, iv, k1);
        let cont = k.m.cmp(h, pred::IULT, next, k4);
        k.m.terminate(h, Term::CondBr(cont, h, exit_edge));
        k.m.set_phi(iv, vec![(k0, k.b), (next, h)]);
        k.m.terminate(exit_edge, Term::Br(multi_exit));
        k.m.call(other_arm, k.writes, vec![init_v, k1]);
        k.m.terminate(other_arm, Term::Br(multi_exit));
        k.m.call(multi_exit, k.writes, vec![init_v, k0]);
        k.m.terminate(multi_exit, Term::Ret);

        k.m.optimise(ALL);
        let reached = k.m.reached();
        assert!(reached[exit_edge], "dedicated loop exit edge must be preserved");
        assert!(matches!(k.m.blocks[h].term, Some(Term::CondBr(_, back, ex)) if back == h && ex == exit_edge));
        k.m.write();
    }

    #[test]
    fn simplify_cfg_no_shared_latch_created() {
        let mut k = kit();
        let i32t = k.m.int(32);
        let (k0, k1, k4) = (k.m.i32(0), k.m.i32(1), k.m.i32(4));
        let h_out = k.m.new_block();
        let h_in = k.m.new_block();
        let l_out = k.m.new_block();
        let exit = k.m.new_block();
        k.m.terminate(k.b, Term::Br(h_out));

        let iv_out = k.m.phi(h_out, i32t);
        let next_out = k.m.bin(h_out, Bin::Add, iv_out, k1);
        let cond_out = k.m.cmp(h_out, pred::IULT, next_out, k4);
        k.m.terminate(h_out, Term::CondBr(cond_out, h_in, exit));
        k.m.set_phi(iv_out, vec![(k0, k.b), (next_out, l_out)]);

        let iv_in = k.m.phi(h_in, i32t);
        let next_in = k.m.bin(h_in, Bin::Add, iv_in, k1);
        let cond_in = k.m.cmp(h_in, pred::IULT, next_in, k4);
        k.m.call(h_in, k.writes, vec![iv_in, iv_out]);
        k.m.terminate(h_in, Term::CondBr(cond_in, h_in, l_out));
        k.m.set_phi(iv_in, vec![(k0, h_out), (next_in, h_in)]);

        k.m.terminate(l_out, Term::Br(h_out));
        k.m.call(exit, k.writes, vec![next_out, k0]);
        k.m.terminate(exit, Term::Ret);

        k.m.optimise(ALL);
        k.m.single_latches();
        let reached = k.m.reached();
        // Ensure no single block branches back to both h_out and h_in.
        for (b, blk) in k.m.blocks.iter().enumerate() {
            if !reached[b] {
                continue;
            }
            if let Some(Term::CondBr(_, t, f)) = blk.term {
                assert!(
                    !((t == h_in && f == h_out) || (t == h_out && f == h_in)),
                    "block {b} must not share a latch for both loops"
                );
            }
        }
        k.m.write();
    }

    #[test]
    fn optimise_final_dce_runs_after_last_cfg_change() {
        let mut k = kit();
        let (k0, k1) = (k.m.i32(0), k.m.i32(1));
        let dead_arg = k.m.call(k.b, k.reads, vec![k0, k0]);
        let cmp = k.m.cmp(k.b, pred::IULT, dead_arg, k1);
        let e1 = k.m.new_block();
        let e2 = k.m.new_block();
        let exit = k.m.new_block();
        k.m.terminate(k.b, Term::CondBr(cmp, e1, e2));
        k.m.terminate(e1, Term::Br(exit));
        k.m.terminate(e2, Term::Br(exit));
        k.m.call(exit, k.writes, vec![k0, k1]);
        k.m.terminate(exit, Term::Ret);

        k.m.optimise(ALL);
        assert!(matches!(k.m.blocks[k.b].term, Some(Term::Ret)));
        assert_eq!(stores(&k.m, k.b), [[k0, k1]]);
        assert!(
            !k.m.funcs.iter().any(|f| f.name == "dx.op.bufferLoad.i32"),
            "now-unused ReadOnly declaration must be dropped after final DCE"
        );
        k.m.write();
    }

    #[test]
    fn optimise_single_pass_flags_do_not_panic() {
        for flag in [DEAD, FOLD, FIRST, 0] {
            let mut m = build_random_module(7);
            m.optimise(flag);
            m.write();
        }
    }

    #[test]
    fn optimise_is_idempotent_with_cfg_simplification() {
        for seed in 0..30u64 {
            let mut m = build_random_module(seed);
            m.optimise(ALL);
            let b1 = m.write();
            m.optimise(ALL);
            let b2 = m.write();
            assert_eq!(b1, b2, "optimise(ALL) not idempotent on seed {seed}");
        }
    }

    #[test]
    fn loads_lanes_reuse_after_coalesce_but_not_across_join() {
        let build_wave_kit = || {
            let mut k = kit();
            let i1 = k.m.int(1);
            let i32t = k.m.int(32);
            let wty = k.m.func_ty(i1, vec![i32t, i1]);
            k.m.ptr(wty);
            let wave = k.m.function("waveAnyTrue.i1", wty, Some(Attr::ReadOnly), false);
            (k, wave)
        };
        let wave_calls = |m: &Module| -> usize {
            let reached = m.reached();
            m.blocks
                .iter()
                .enumerate()
                .filter(|&(b, _)| reached[b])
                .flat_map(|(_, blk)| blk.body.iter())
                .filter(|&&i| matches!(&m.insts[i as usize].op, Op::Call(f, _) if m.funcs[*f as usize].name == "waveAnyTrue.i1"))
                .count()
        };

        // 1. Coalesced `b -> b1` allows identical wave ops to merge within the combined block.
        let (mut k, wave) = build_wave_kit();
        let (k0, k1, op101) = (k.m.i32(0), k.m.i32(1), k.m.i32(101));
        let cond_src = k.m.call(k.b, k.reads, vec![k0, k0]);
        let bcond = k.m.cmp(k.b, pred::IULT, cond_src, k1);
        let w1 = k.m.call(k.b, wave, vec![op101, bcond]);
        let b1 = k.m.new_block();
        k.m.terminate(k.b, Term::Br(b1));
        let w2 = k.m.call(b1, wave, vec![op101, bcond]);
        let s1 = k.m.select(b1, w1, k1, k0);
        let s2 = k.m.select(b1, w2, k1, k0);
        let sum = k.m.bin(b1, Bin::Add, s1, s2);
        k.m.call(b1, k.writes, vec![sum, k0]);
        k.m.terminate(b1, Term::Ret);
        k.m.optimise(ALL);
        assert_eq!(wave_calls(&k.m), 1, "wave ops must reuse once b -> b1 coalesces");
        k.m.write();

        // 2. Across a non-empty diamond join, `join` cannot reuse `b`'s wave op.
        let (mut k, wave) = build_wave_kit();
        let (k0, k1, k2, op101) = (k.m.i32(0), k.m.i32(1), k.m.i32(2), k.m.i32(101));
        let cond_src = k.m.call(k.b, k.reads, vec![k0, k0]);
        let bcond = k.m.cmp(k.b, pred::IULT, cond_src, k1);
        let w_pre = k.m.call(k.b, wave, vec![op101, bcond]);
        let (bt, bf, join) = (k.m.new_block(), k.m.new_block(), k.m.new_block());
        k.m.terminate(k.b, Term::CondBr(bcond, bt, bf));
        k.m.call(bt, k.writes, vec![k1, k0]);
        k.m.terminate(bt, Term::Br(join));
        k.m.call(bf, k.writes, vec![k2, k0]);
        k.m.terminate(bf, Term::Br(join));
        let w_join = k.m.call(join, wave, vec![op101, bcond]);
        let s_pre = k.m.select(join, w_pre, k1, k0);
        let s_join = k.m.select(join, w_join, k1, k0);
        let sum = k.m.bin(join, Bin::Add, s_pre, s_join);
        k.m.call(join, k.writes, vec![sum, k1]);
        k.m.terminate(join, Term::Ret);
        k.m.optimise(ALL);
        assert_eq!(wave_calls(&k.m), 2, "wave op in join must not reuse pre-branch wave op");
        k.m.write();
    }

    #[test]
    fn retype_float_phis_eliminates_loop_bitcasts_preserves_bits_and_validates() {
        // 1. Unit IR: i32 PHI carrying Bitcast(f32 -> i32), -0.0, denormal, and qNaN retypes to f32.
        let mut k = kit();
        let (i32t, f32t) = (k.m.int(32), k.m.float());
        let (k0, k1, k_nzero, k_denorm, k_nan) = (
            k.m.i32(0),
            k.m.i32(1),
            k.m.i32(0x8000_0000),
            k.m.i32(0x0000_0001),
            k.m.i32(0x7fc0_0001),
        );
        let init_bits = k.m.call(k.b, k.reads, vec![k0, k0]);
        let pick_nan = k.m.cmp(k.b, pred::EQ, init_bits, k0);
        let pick_denorm = k.m.cmp(k.b, pred::EQ, init_bits, k1);
        let br_nan = k.m.new_block();
        let br_other = k.m.new_block();
        let br_denorm = k.m.new_block();
        let br_nzero = k.m.new_block();
        let head = k.m.new_block();
        let exit = k.m.new_block();
        k.m.terminate(k.b, Term::CondBr(pick_nan, br_nan, br_other));
        k.m.terminate(br_other, Term::CondBr(pick_denorm, br_denorm, br_nzero));
        k.m.terminate(br_nan, Term::Br(head));
        k.m.terminate(br_denorm, Term::Br(head));
        k.m.terminate(br_nzero, Term::Br(head));

        let idx = k.m.phi(head, i32t);
        let f_phi = k.m.phi(head, i32t);
        let f_val = k.m.cast(head, Cast::Bitcast, f_phi, f32t);
        let one_f = k.m.f32(1.0f32.to_bits());
        let f_next = k.m.bin(head, Bin::Add, f_val, one_f);
        let f_next_i = k.m.cast(head, Cast::Bitcast, f_next, i32t);
        let next_idx = k.m.bin(head, Bin::Add, idx, k1);
        let more = k.m.cmp(head, pred::IULT, next_idx, k1);
        k.m.terminate(head, Term::CondBr(more, head, exit));
        k.m.set_phi(
            idx,
            vec![(k0, br_nan), (k0, br_denorm), (k0, br_nzero), (next_idx, head)],
        );
        k.m.set_phi(
            f_phi,
            vec![
                (k_nan, br_nan),
                (k_denorm, br_denorm),
                (k_nzero, br_nzero),
                (f_next_i, head),
            ],
        );

        let f_exit = k.m.cast(exit, Cast::Bitcast, f_phi, f32t);
        let f_exit_scaled = k.m.bin(exit, Bin::Add, f_exit, one_f);
        let f_exit_int = k.m.cast(exit, Cast::FpToSi, f_exit_scaled, i32t);
        let out_mix = k.m.bin(exit, Bin::Add, f_exit_int, idx);
        k.m.call(exit, k.writes, vec![k0, out_mix]);
        k.m.terminate(exit, Term::Ret);

        k.m.optimise(FOLD | DEAD);
        let V::Inst(idx_id) = idx else { unreachable!() };
        let V::Inst(f_phi_id) = f_phi else { unreachable!() };
        assert_eq!(k.m.insts[idx_id as usize].ty, i32t, "integer induction phi stays i32");
        assert_eq!(k.m.insts[f_phi_id as usize].ty, f32t, "float loop phi must retype to f32");
        let Op::Phi(inc) = &k.m.insts[f_phi_id as usize].op else {
            panic!()
        };
        let has_bits = |bits: u32| {
            inc.iter().any(|&(v, _)| match v {
                V::Const(c) => matches!(k.m.consts[c as usize].1, Const::Float(b) if b == bits),
                _ => false,
            })
        };
        assert!(has_bits(0x7fc0_0001), "qNaN payload bit pattern must be preserved");
        assert!(has_bits(0x0000_0001), "denormal bit pattern must be preserved");
        assert!(has_bits(0x8000_0000), "-0.0 bit pattern must be preserved");
        assert!(inc.iter().any(|&(v, _)| v == f_next), "backedge must take f_next directly");

        // 2. Real Shader container validated by dxil.dll.
        let mut s = crate::emit::shader::Shader::new(false);
        s.threads = Some([1, 1, 1]);
        s.user_data = 1;
        let ud = s.user_data_handle();
        let (e, si32, sf32) = (s.entry, s.t.i32, s.t.f32);
        let cbuf_ret = s.m.named_struct("dx.types.CBufRet.f32", vec![sf32; 4]);
        let (sk0, sk1, sk4) = (s.m.i32(0), s.m.i32(1), s.m.i32(4));
        let seed_cb = s.op(e, "cbufferLoadLegacy.f32", Attr::ReadOnly, cbuf_ret, 59, &[ud, sk0]);
        let seed_f = s.m.extract(e, seed_cb, 0);
        let seed_f_i = s.m.cast(e, Cast::Bitcast, seed_f, si32);
        let head_b = s.m.new_block();
        let exit_b = s.m.new_block();
        s.m.terminate(e, Term::Br(head_b));
        let i_phi = s.m.phi(head_b, si32);
        let acc_i_phi = s.m.phi(head_b, si32);
        let acc_f = s.m.cast(head_b, Cast::Bitcast, acc_i_phi, sf32);
        let half_f = s.m.f32(0.5f32.to_bits());
        let acc_next_f = s.m.bin(head_b, Bin::Add, acc_f, half_f);
        let acc_next_i = s.m.cast(head_b, Cast::Bitcast, acc_next_f, si32);
        let i_next = s.m.bin(head_b, Bin::Add, i_phi, sk1);
        let cont = s.m.cmp(head_b, pred::IULT, i_next, sk4);
        s.m.terminate(head_b, Term::CondBr(cont, head_b, exit_b));
        s.m.set_phi(i_phi, vec![(sk0, e), (i_next, head_b)]);
        s.m.set_phi(acc_i_phi, vec![(seed_f_i, e), (acc_next_i, head_b)]);
        let final_f = s.m.cast(exit_b, Cast::Bitcast, acc_i_phi, sf32);
        let uav = s.heap_handle(exit_b, sk0, false, false, (11 | 0x1000, 0));
        let undef_f = s.m.undef(sf32);
        let undef = s.m.undef(si32);
        let mask1 = k_mask(&mut s.m);
        s.op(
            exit_b,
            "rawBufferStore.f32",
            Attr::NoUnwind,
            s.t.void,
            140,
            &[uav, sk0, undef, final_f, undef_f, undef_f, undef_f, mask1, sk4],
        );
        s.m.terminate(exit_b, Term::Ret);

        let V::Inst(acc_phi_id) = acc_i_phi else { unreachable!() };
        s.m.optimise(ALL);
        assert_eq!(s.m.insts[acc_phi_id as usize].ty, sf32);
        let mut dxil = s.finish();
        #[cfg(windows)]
        if let Some(path) = crate::emit::validator::Validator::default_path() {
            let mut v = crate::emit::validator::Validator::load(Some(&path))
                .expect("Windows SDK dxil.dll validator should load");
            v.validate(&mut dxil).unwrap();
        }
    }

    fn k_mask(m: &mut Module) -> V {
        m.i8(1)
    }

    #[test]
    fn retype_float_phis_rejects_signaling_nan_bits() {
        let mut k = kit();
        let (i32t, f32t) = (k.m.int(32), k.m.float());
        let (k0, k1, k_snan, k_inf) = (
            k.m.i32(0),
            k.m.i32(1),
            k.m.i32(0x7f80_0001),
            k.m.i32(0x7f80_0000),
        );
        let sel_in = k.m.call(k.b, k.reads, vec![k0, k0]);
        let cond = k.m.cmp(k.b, pred::EQ, sel_in, k0);
        let (br_a, br_b, head, exit) = (
            k.m.new_block(),
            k.m.new_block(),
            k.m.new_block(),
            k.m.new_block(),
        );
        k.m.terminate(k.b, Term::CondBr(cond, br_a, br_b));
        k.m.terminate(br_a, Term::Br(head));
        k.m.terminate(br_b, Term::Br(head));

        let idx = k.m.phi(head, i32t);
        let snan_phi = k.m.phi(head, i32t);
        let inf_phi = k.m.phi(head, i32t);
        let one_f = k.m.f32(1.0f32.to_bits());
        let snan_f = k.m.cast(head, Cast::Bitcast, snan_phi, f32t);
        let snan_next = k.m.bin(head, Bin::Add, snan_f, one_f);
        let snan_next_i = k.m.cast(head, Cast::Bitcast, snan_next, i32t);
        let inf_f = k.m.cast(head, Cast::Bitcast, inf_phi, f32t);
        let inf_next = k.m.bin(head, Bin::Add, inf_f, one_f);
        let inf_next_i = k.m.cast(head, Cast::Bitcast, inf_next, i32t);
        let next_idx = k.m.bin(head, Bin::Add, idx, k1);
        let more = k.m.cmp(head, pred::IULT, next_idx, k1);
        k.m.terminate(head, Term::CondBr(more, head, exit));
        k.m.set_phi(idx, vec![(k0, br_a), (k0, br_b), (next_idx, head)]);
        k.m.set_phi(
            snan_phi,
            vec![(k_snan, br_a), (k_inf, br_b), (snan_next_i, head)],
        );
        k.m.set_phi(
            inf_phi,
            vec![(k_inf, br_a), (k_inf, br_b), (inf_next_i, head)],
        );

        let snan_out = k.m.cast(exit, Cast::Bitcast, snan_phi, f32t);
        let inf_out = k.m.cast(exit, Cast::Bitcast, inf_phi, f32t);
        let sum_f = k.m.bin(exit, Bin::Add, snan_out, inf_out);
        let sum_i = k.m.cast(exit, Cast::FpToUi, sum_f, i32t);
        k.m.call(exit, k.writes, vec![k0, sum_i]);
        k.m.terminate(exit, Term::Ret);

        k.m.optimise(FOLD | DEAD);
        let V::Inst(snan_id) = snan_phi else { unreachable!() };
        let V::Inst(inf_id) = inf_phi else { unreachable!() };
        assert_eq!(k.m.insts[snan_id as usize].ty, i32t, "sNaN incoming phi must remain i32");
        assert_eq!(k.m.insts[inf_id as usize].ty, f32t, "Inf incoming phi may retype to f32");
        k.m.write();
    }

    #[test]
    fn retype_float_phis_prunes_candidates_feeding_unretyped_cyclic_i32_phi() {
        let mut k = kit();
        let (i32t, f32t) = (k.m.int(32), k.m.float());
        let (k0, k1) = (k.m.i32(0), k.m.i32(1));
        let init_bits = k.m.call(k.b, k.reads, vec![k0, k0]);
        let init_f = k.m.cast(k.b, Cast::Bitcast, init_bits, f32t);
        let init_i = k.m.cast(k.b, Cast::Bitcast, init_f, i32t);

        let loop1 = k.m.new_block();
        let loop2 = k.m.new_block();
        let exit = k.m.new_block();
        k.m.terminate(k.b, Term::Br(loop1));

        let idx = k.m.phi(loop1, i32t);
        let p = k.m.phi(loop1, i32t);
        let s = k.m.phi(loop1, i32t);
        let p_f = k.m.cast(loop1, Cast::Bitcast, p, f32t);
        let one_f = k.m.f32(1.0f32.to_bits());
        let p_next_f = k.m.bin(loop1, Bin::Add, p_f, one_f);
        let p_next_i = k.m.cast(loop1, Cast::Bitcast, p_next_f, i32t);
        let next_idx = k.m.bin(loop1, Bin::Add, idx, k1);
        let more1 = k.m.cmp(loop1, pred::IULT, next_idx, k1);
        k.m.terminate(loop1, Term::CondBr(more1, loop1, loop2));
        k.m.set_phi(idx, vec![(k0, k.b), (next_idx, loop1)]);
        k.m.set_phi(p, vec![(init_i, k.b), (p_next_i, loop1)]);
        k.m.set_phi(s, vec![(init_i, k.b), (p, loop1)]);

        // Cyclic `i32` consumer PHI `q` never reaches a bitcast user, so it stays `i32`.
        // `p` feeds `q`, and `s` consumes `p`; both must be pruned so no dangling `f32`
        // edge enters `q` and no unresolved `s` input remains.
        let q = k.m.phi(loop2, i32t);
        let more2 = k.m.cmp(loop2, pred::IULT, init_bits, k1);
        k.m.set_phi(q, vec![(p, loop1), (q, loop2)]);
        k.m.terminate(loop2, Term::CondBr(more2, loop2, exit));

        let p_out = k.m.cast(exit, Cast::Bitcast, p, f32t);
        let s_out = k.m.cast(exit, Cast::Bitcast, s, f32t);
        let sum_f = k.m.bin(exit, Bin::Add, p_out, s_out);
        let sum_i = k.m.cast(exit, Cast::FpToSi, sum_f, i32t);
        k.m.call(exit, k.writes, vec![k0, sum_i]);
        k.m.terminate(exit, Term::Ret);

        assert!(!k.m.retype_float_phis());
        for phi_v in [p, s, q] {
            let V::Inst(id) = phi_v else { unreachable!() };
            let phi_ty = k.m.insts[id as usize].ty;
            assert_eq!(phi_ty, i32t, "PHI {id} must stay i32");
            let Op::Phi(inc) = &k.m.insts[id as usize].op else {
                panic!()
            };
            for &(v, _) in inc {
                assert_eq!(
                    k.m.type_of(v),
                    phi_ty,
                    "PHI {id} incoming {v:?} must match PHI type"
                );
            }
        }
        k.m.write();
    }

    #[test]
    fn retype_float_phis_rejects_negative_and_max_payload_snan() {
        let mut k = kit();
        let (i32t, f32t) = (k.m.int(32), k.m.float());
        let (k0, k1, one_f) = (k.m.i32(0), k.m.i32(1), k.m.f32(1.0f32.to_bits()));
        let (k_nsnan, k_msnan, k_qnan, k_ninf, k_ndenorm) = (
            k.m.i32(0xff80_0001),
            k.m.i32(0x7fbf_ffff),
            k.m.i32(0xffc0_0001),
            k.m.i32(0xff80_0000),
            k.m.i32(0x8000_0001),
        );
        let sel = k.m.call(k.b, k.reads, vec![k0, k0]);
        let c1 = k.m.cmp(k.b, pred::EQ, sel, k0);
        let b1 = k.m.new_block();
        let b2 = k.m.new_block();
        let head = k.m.new_block();
        let exit = k.m.new_block();
        k.m.terminate(k.b, Term::CondBr(c1, b1, b2));
        k.m.terminate(b1, Term::Br(head));
        k.m.terminate(b2, Term::Br(head));

        let idx = k.m.phi(head, i32t);
        let next_idx = k.m.bin(head, Bin::Add, idx, k1);
        let more = k.m.cmp(head, pred::IULT, next_idx, k1);
        k.m.set_phi(idx, vec![(k0, b1), (k0, b2), (next_idx, head)]);

        let make_loop_phi = |m: &mut Module, init_a: V, init_b: V| {
            let p = m.phi(head, i32t);
            let pf = m.cast(head, Cast::Bitcast, p, f32t);
            let next_f = m.bin(head, Bin::Add, pf, one_f);
            let next_i = m.cast(head, Cast::Bitcast, next_f, i32t);
            m.set_phi(p, vec![(init_a, b1), (init_b, b2), (next_i, head)]);
            (p, m.cast(exit, Cast::Bitcast, p, f32t))
        };

        let (p_nsnan, u_nsnan) = make_loop_phi(&mut k.m, k_nsnan, k_ninf);
        let (p_msnan, u_msnan) = make_loop_phi(&mut k.m, k_msnan, k_ninf);
        let (p_ok, u_ok) = make_loop_phi(&mut k.m, k_qnan, k_ninf);
        let (p_nd, u_nd) = make_loop_phi(&mut k.m, k_ndenorm, k_qnan);
        k.m.terminate(head, Term::CondBr(more, head, exit));

        let s1 = k.m.bin(exit, Bin::Add, u_nsnan, u_msnan);
        let s2 = k.m.bin(exit, Bin::Add, u_ok, u_nd);
        let sum = k.m.bin(exit, Bin::Add, s1, s2);
        let out_i = k.m.cast(exit, Cast::Bitcast, sum, i32t);
        k.m.call(exit, k.writes, vec![k0, out_i]);
        k.m.terminate(exit, Term::Ret);

        assert!(k.m.retype_float_phis());
        let ty_of = |v: V| -> Ty { k.m.type_of(v) };
        assert_eq!(ty_of(p_nsnan), i32t, "negative sNaN 0xff80_0001 must stay i32");
        assert_eq!(ty_of(p_msnan), i32t, "max-payload sNaN 0x7fbf_ffff must stay i32");
        assert_eq!(ty_of(p_ok), f32t, "0xffc0_0001 / 0xff80_0000 must retype to f32");
        assert_eq!(ty_of(p_nd), f32t, "0x8000_0001 / 0xffc0_0001 must retype to f32");

        let float_bits_in_phi = |phi: V| -> Vec<u32> {
            let V::Inst(id) = phi else { unreachable!() };
            let Op::Phi(inc) = &k.m.insts[id as usize].op else {
                panic!()
            };
            inc.iter()
                .filter_map(|&(v, _)| match v {
                    V::Const(c) => match k.m.consts[c as usize].1 {
                        Const::Float(b) => Some(b),
                        _ => None,
                    },
                    _ => None,
                })
                .collect()
        };
        assert_eq!(float_bits_in_phi(p_ok), vec![0xffc0_0001, 0xff80_0000]);
        assert_eq!(float_bits_in_phi(p_nd), vec![0x8000_0001, 0xffc0_0001]);
        k.m.write();
    }

    #[test]
    fn retype_float_phis_swapped_header_phis() {
        let mut results: Vec<[bool; 2]> = Vec::new();
        for p_first in [true, false] {
            let mut k = kit();
            let (i32t, f32t) = (k.m.int(32), k.m.float());
            let (k0, k1) = (k.m.i32(0), k.m.i32(1));
            let ra = k.m.call(k.b, k.reads, vec![k0, k0]);
            let rb = k.m.call(k.b, k.reads, vec![k0, k1]);
            let fa = k.m.cast(k.b, Cast::SiToFp, ra, f32t);
            let fb = k.m.cast(k.b, Cast::SiToFp, rb, f32t);
            let ba = k.m.cast(k.b, Cast::Bitcast, fa, i32t);
            let bb = k.m.cast(k.b, Cast::Bitcast, fb, i32t);
            let l = k.m.new_block();
            let exit = k.m.new_block();
            k.m.terminate(k.b, Term::Br(l));

            let (p, q) = if p_first {
                (k.m.phi(l, i32t), k.m.phi(l, i32t))
            } else {
                let q = k.m.phi(l, i32t);
                let p = k.m.phi(l, i32t);
                (p, q)
            };
            k.m.set_phi(p, vec![(ba, k.b), (q, l)]);
            k.m.set_phi(q, vec![(bb, k.b), (p, l)]);
            let pf = k.m.cast(l, Cast::Bitcast, p, f32t);
            let qf = k.m.cast(l, Cast::Bitcast, q, f32t);
            let cnt = k.m.call(l, k.reads, vec![k1, k0]);
            let cont = k.m.cmp(l, pred::NE, cnt, k0);
            k.m.terminate(l, Term::CondBr(cont, l, exit));
            let sum = k.m.bin(exit, Bin::Add, pf, qf);
            let sum_i = k.m.cast(exit, Cast::Bitcast, sum, i32t);
            k.m.call(exit, k.writes, vec![k0, sum_i]);
            k.m.terminate(exit, Term::Ret);

            assert!(k.m.retype_float_phis());
            for phi in [p, q] {
                let V::Inst(id) = phi else { unreachable!() };
                assert_eq!(k.m.insts[id as usize].ty, f32t);
                let Op::Phi(inc) = &k.m.insts[id as usize].op else {
                    panic!()
                };
                for &(v, _) in inc {
                    assert_eq!(k.m.type_of(v), f32t);
                }
            }
            k.m.write();
            results.push([k.m.type_of(p) == f32t, k.m.type_of(q) == f32t]);
        }
        assert_eq!(results[0], [true, true]);
        assert_eq!(results[0], results[1]);
    }

    #[test]
    fn retype_float_phis_duplicate_pred_entries_stay_identical() {
        let mut k = kit();
        let (i32t, f32t) = (k.m.int(32), k.m.float());
        let (k0, k_const, k_undef) = (k.m.i32(0), k.m.i32(0x3f80_0000), k.m.undef(i32t));
        let r = k.m.call(k.b, k.reads, vec![k0, k0]);
        let cond = k.m.cmp(k.b, pred::NE, r, k0);
        let h = k.m.new_block();
        k.m.terminate(k.b, Term::CondBr(cond, h, h));

        let p_const = k.m.phi(h, i32t);
        let p_undef = k.m.phi(h, i32t);
        k.m.set_phi(p_const, vec![(k_const, k.b), (k_const, k.b)]);
        k.m.set_phi(p_undef, vec![(k_undef, k.b), (k_undef, k.b)]);
        let f1 = k.m.cast(h, Cast::Bitcast, p_const, f32t);
        let f2 = k.m.cast(h, Cast::Bitcast, p_undef, f32t);
        let sum = k.m.bin(h, Bin::Add, f1, f2);
        let sum_i = k.m.cast(h, Cast::Bitcast, sum, i32t);
        k.m.call(h, k.writes, vec![k0, sum_i]);
        k.m.terminate(h, Term::Ret);

        assert!(k.m.retype_float_phis());
        for phi in [p_const, p_undef] {
            let V::Inst(id) = phi else { unreachable!() };
            assert_eq!(k.m.insts[id as usize].ty, f32t);
            let Op::Phi(inc) = &k.m.insts[id as usize].op else {
                panic!()
            };
            assert_eq!(inc.len(), 2);
            assert_eq!(inc[0], inc[1], "duplicate pred entries must stay identical V");
        }
        k.m.write();
    }

    #[test]
    fn retype_float_phis_idempotent_and_no_f32_type() {
        // 1. i32-only module (no float type registered) returns false cleanly.
        let mut k = kit();
        let i32t = k.m.int(32);
        let k0 = k.m.i32(0);
        let r = k.m.call(k.b, k.reads, vec![k0, k0]);
        let h = k.m.new_block();
        k.m.terminate(k.b, Term::Br(h));
        let p = k.m.phi(h, i32t);
        k.m.set_phi(p, vec![(r, k.b)]);
        k.m.call(h, k.writes, vec![k0, p]);
        k.m.terminate(h, Term::Ret);
        assert!(!k.m.retype_float_phis());
        k.m.write();

        // 2. Second call after retype returns false.
        let mut k2 = kit();
        let (i32t, f32t) = (k2.m.int(32), k2.m.float());
        let (k0, kf) = (k2.m.i32(0), k2.m.f32(1.0f32.to_bits()));
        let r = k2.m.call(k2.b, k2.reads, vec![k0, k0]);
        let rf = k2.m.cast(k2.b, Cast::SiToFp, r, f32t);
        let rbi = k2.m.cast(k2.b, Cast::Bitcast, rf, i32t);
        let br_f = k2.m.cmp(k2.b, pred::NE, r, k0);
        let (b1, b2, j) = (k2.m.new_block(), k2.m.new_block(), k2.m.new_block());
        k2.m.terminate(k2.b, Term::CondBr(br_f, b1, b2));
        k2.m.terminate(b1, Term::Br(j));
        k2.m.terminate(b2, Term::Br(j));
        let phi = k2.m.phi(j, i32t);
        let one_bits = k2.m.i32(0x3f80_0000);
        k2.m.set_phi(phi, vec![(rbi, b1), (one_bits, b2)]);
        let used = k2.m.cast(j, Cast::Bitcast, phi, f32t);
        let sum = k2.m.bin(j, Bin::Add, used, kf);
        let sum_i = k2.m.cast(j, Cast::Bitcast, sum, i32t);
        k2.m.call(j, k2.writes, vec![k0, sum_i]);
        k2.m.terminate(j, Term::Ret);
        assert!(k2.m.retype_float_phis());
        assert!(!k2.m.retype_float_phis(), "second retype call must return false");
        k2.m.write();
    }

    #[test]
    fn bitcast_select_fold() {
        // 1. Fold `bitcast(select(c, bc(fa), undef_i)) -> select(c, fa, undef_f)`.
        let mut k = kit();
        let (i32t, f32t) = (k.m.int(32), k.m.float());
        let k0 = k.m.i32(0);
        let r = k.m.call(k.b, k.reads, vec![k0, k0]);
        let cond = k.m.cmp(k.b, pred::NE, r, k0);
        let fa = k.m.cast(k.b, Cast::SiToFp, r, f32t);
        let bc_fa = k.m.cast(k.b, Cast::Bitcast, fa, i32t);
        let undef_i = k.m.undef(i32t);
        let sel = k.m.select(k.b, cond, bc_fa, undef_i);
        let bc_sel = k.m.cast(k.b, Cast::Bitcast, sel, f32t);
        let out_i = k.m.cast(k.b, Cast::FpToSi, bc_sel, i32t);
        k.m.call(k.b, k.writes, vec![k0, out_i]);
        k.m.terminate(k.b, Term::Ret);

        let V::Inst(sel_id) = bc_sel else { unreachable!() };
        k.m.optimise(FOLD | DEAD);
        assert!(matches!(
            k.m.insts[sel_id as usize].op,
            Op::Select(c, a, b) if c == cond && a == fa && matches!(b, V::Const(ci) if k.m.consts[ci as usize] == (f32t, Const::Undef))
        ));
        k.m.write();

        // 2. sNaN on second arm must refuse the fold WITHOUT leaking constants into `m.consts` from the first arm.
        let mut k2 = kit();
        let (i32t, f32t) = (k2.m.int(32), k2.m.float());
        let (k0, k_one_bits, k_snan) = (k2.m.i32(0), k2.m.i32(0x3f80_0000), k2.m.i32(0x7f80_0001));
        let r = k2.m.call(k2.b, k2.reads, vec![k0, k0]);
        let cond = k2.m.cmp(k2.b, pred::NE, r, k0);
        let sel = k2.m.select(k2.b, cond, k_one_bits, k_snan);
        let bc_sel = k2.m.cast(k2.b, Cast::Bitcast, sel, f32t);
        let out_i = k2.m.cast(k2.b, Cast::FpToSi, bc_sel, i32t);
        k2.m.call(k2.b, k2.writes, vec![k0, out_i]);
        k2.m.terminate(k2.b, Term::Ret);

        let consts_before = k2.m.consts.len();
        let mut changed = false;
        let V::Inst(bc_id) = bc_sel else { unreachable!() };
        assert_eq!(k2.m.simplify(bc_id, &mut changed), None);
        assert!(!changed, "sNaN second arm must not fold");
        assert_eq!(
            k2.m.consts.len(),
            consts_before,
            "failed select-bitcast fold must not leak first-arm f32 constant"
        );
    }
}
