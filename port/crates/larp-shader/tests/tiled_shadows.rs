//! Regression guards for the `CS_ShadowRenderTiled*` wave32 rule tables.
//!
//! Kept under `tests/` (not in `src/emit/by_hash.rs`) so `larp_shader::sources()`
//! stays unchanged and only the modified shader hashes re-translate in the cache.

use std::collections::HashSet;

#[allow(dead_code)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Rule {
    WaveWide,
    LanePairs,
    ConsoleBranches,
    WaveWideMade,
    LocalWaves,
}

const WHOLE: &[(u64, Rule)] = include!("../src/emit/by_hash/whole.rs");
const STRIPPED_GONE: &[u64] = include!("../src/emit/by_hash/stripped_gone.rs");

/// Unreplaced `CS_ShadowRenderTiled*` variants that keep `Rule::LanePairs` in
/// `WHOLE` (all 11 without cross-lane DPP / `v_permlanex16_b32` / `v_readlane_b32`).
const LANE_PAIR_TILED_SHADOWS: &[u64] = &[
    // Already LanePairs before #2586
    0x804b342cb4b9d1e9, // CS_ShadowRenderTiledMiscCB
    // Remaining unreplaced variants moved to LanePairs (#2586)
    0x65de113e23fa4fdd, // CS_ShadowRenderTiledMisc
    0x466ec41d3f9d24c0, // CS_ShadowRenderTiledMiscPPPC
    0x56f3bf2d9388e5a7, // CS_ShadowRenderTiledMiscCBPPPC
    0x31d703207b51549a, // CS_ShadowRenderTiledMiscAlpha
    0x240cb516c1af0bc3, // CS_ShadowRenderTiledMiscHair
    0x1d44a723bdebbf27, // CS_ShadowRenderTiledMiscHairAlpha
    0xb4b0427232707598, // CS_ShadowRenderTiledMiscHairPPPC
    0xabd7a22106898c66, // CS_ShadowRenderTiledMiscHairAlphaPPPC
    0xab5455fc6abb804f, // CS_ShadowRenderTiledCascadesAlpha
    0xd7db57731ada919b, // CS_ShadowRenderTiledCascadesAlphaPPPC
];

/// The six tiled shadow variants moved off `Rule::LanePairs` by #432 (cross-lane
/// ops drew dark tile-sized blocks under lane pairs on 32-lane hosts); they have
/// no `WHOLE` entry and appear in `STRIPPED_GONE` instead.
const CROSS_LANE_TILED_SHADOWS: &[u64] = &[
    0xf133e35efed2a48a, // CS_ShadowRenderTiledCascadesAlphaCBPPPC
    0x20b78ee12ecdb57d, // CS_ShadowRenderTiledCascadesCBPPPC
    0xce79e9eba7ae0348, // CS_ShadowRenderTiledCascadesPPPC
    0xfa0bd10a35bfef3c, // CS_ShadowRenderTiledMiscAlphaPPPC
    0x922e1d0ee1e19a85, // CS_ShadowRenderTiledCascadesAlphaCB
    0xbe6ce5d849d51127, // CS_ShadowRenderTiledCascadesCB
];

/// The three PPPC `Rule::LanePairs` variants that #432 also keeps in
/// `STRIPPED_GONE` as a safety fallback if lane pairs ever refuse them.
const PPPC_FALLBACK_STRIPPED_GONE: &[u64] = &[
    0xd7db57731ada919b, // CS_ShadowRenderTiledCascadesAlphaPPPC
    0xb4b0427232707598, // CS_ShadowRenderTiledMiscHairPPPC
    0xabd7a22106898c66, // CS_ShadowRenderTiledMiscHairAlphaPPPC
];

#[test]
fn every_unreplaced_tiled_shadow_uses_lane_pairs() {
    for &hash in LANE_PAIR_TILED_SHADOWS {
        let rule = WHOLE.iter().find(|&&(h, _)| h == hash).map(|&(_, r)| r);
        assert_eq!(
            rule,
            Some(Rule::LanePairs),
            "expected {hash:016x} to use Rule::LanePairs in WHOLE"
        );
    }
    let stripped: HashSet<u64> = STRIPPED_GONE.iter().copied().collect();
    for &hash in CROSS_LANE_TILED_SHADOWS {
        let rule = WHOLE.iter().find(|&&(h, _)| h == hash).map(|&(_, r)| r);
        assert_eq!(
            rule, None,
            "expected #432 cross-lane tiled shadow {hash:016x} to have no WHOLE entry"
        );
        assert!(
            stripped.contains(&hash),
            "expected #432 cross-lane tiled shadow {hash:016x} in STRIPPED_GONE"
        );
    }
}

#[test]
fn lane_pairs_programs_do_not_overlap_stripped_gone() {
    let stripped: HashSet<u64> = STRIPPED_GONE.iter().copied().collect();
    let allowed: HashSet<u64> = PPPC_FALLBACK_STRIPPED_GONE.iter().copied().collect();
    let overlap: Vec<String> = WHOLE
        .iter()
        .filter(|&&(_, r)| r == Rule::LanePairs)
        .map(|&(h, _)| h)
        .filter(|h| stripped.contains(h) && !allowed.contains(h))
        .map(|h| format!("{h:016x}"))
        .collect();
    assert!(
        overlap.is_empty(),
        "unexpected Rule::LanePairs entries in WHOLE overlapping STRIPPED_GONE: {overlap:?}"
    );
}
