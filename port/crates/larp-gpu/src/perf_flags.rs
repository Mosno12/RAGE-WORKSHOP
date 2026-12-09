//! Environment-variable feature flags for GPU CPU-overhead optimizations.
//! Every optimization defaults to ON; set `<FLAG>=0` or `<FLAG>=off` to
//! disable it for A/B testing without rebuilding.
#![allow(dead_code)]

use std::sync::OnceLock;

#[inline]
pub(crate) fn env_bool(cell: &OnceLock<bool>, var: &str, label: &str) -> bool {
    *cell.get_or_init(|| {
        let on = flag_on(std::env::var_os(var).as_deref());
        tracing::info!(on, "perf: {label} ({var})");
        on
    })
}

/// Whether a flag's value leaves its optimization on: unset, or anything but
/// `0` / `off` / `false` / `no`. The value is trimmed first:
/// `set LARP_OPT_COPY_BATCH=0 ` in a `.cmd` keeps the space, and the switch
/// must still turn the path off.
fn flag_on(value: Option<&std::ffi::OsStr>) -> bool {
    value
        .and_then(|v| v.to_str())
        .map(str::trim)
        .is_none_or(|v| {
            v != "0"
                && !v.eq_ignore_ascii_case("off")
                && !v.eq_ignore_ascii_case("false")
                && !v.eq_ignore_ascii_case("no")
        })
}

/// Opt-in flag parser (defaults to OFF when unset; enabled by `1` / `on` / `true` / `yes`).
fn flag_on_default_off(value: Option<&std::ffi::OsStr>) -> bool {
    value
        .and_then(|v| v.to_str())
        .map(str::trim)
        .is_some_and(|v| {
            v == "1"
                || v.eq_ignore_ascii_case("on")
                || v.eq_ignore_ascii_case("true")
                || v.eq_ignore_ascii_case("yes")
        })
}

#[inline]
pub(crate) fn env_bool_default_off(cell: &OnceLock<bool>, var: &str, label: &str) -> bool {
    *cell.get_or_init(|| {
        let on = flag_on_default_off(std::env::var_os(var).as_deref());
        tracing::info!(on, "perf: {label} ({var})");
        on
    })
}

/// Whether `LARP_VRS` enables foveated Tier 2 VRS (`foveated`, `on`, `1`,
/// `true`; default OFF).
fn vrs_on(value: Option<&std::ffi::OsStr>) -> bool {
    value
        .and_then(|v| v.to_str())
        .map(str::trim)
        .is_some_and(|v| {
            v.eq_ignore_ascii_case("foveated")
                || v.eq_ignore_ascii_case("on")
                || v == "1"
                || v.eq_ignore_ascii_case("true")
        })
}

#[inline]
pub(crate) fn fast_heap_tables() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(&ON, "LARP_FAST_HEAP_TABLES", "fast heap table cache")
}

#[inline]
pub(crate) fn opt_copy_batch() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(&ON, "LARP_OPT_COPY_BATCH", "copy-upload batching & coalescing")
}

#[inline]
pub(crate) fn opt_view_mirror() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(&ON, "LARP_OPT_VIEW_MIRROR", "descriptor view mirror fast path")
}

#[inline]
pub(crate) fn opt_list_reuse() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(&ON, "LARP_OPT_LIST_REUSE", "command-list reset/recycle fast path")
}

#[inline]
pub(crate) fn opt_release_held() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_RELEASE_HELD",
        "non-blocking release_held + bounded COM reaper",
    )
}

/// Whether to install the title's native fence wait detour on supported builds.
pub fn opt_fence_wait() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(&ON, "LARP_OPT_FENCE_WAIT", "title fence wait")
}

#[inline]
pub(crate) fn opt_wcheap_defer_decommit() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_WCHEAP_DEFER_DECOMMIT",
        "deferred WC-heap decommit pool",
    )
}

#[inline]
pub(crate) fn opt_join_parts() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(&ON, "LARP_OPT_JOIN_PARTS", "coalesce ready held submit parts")
}

#[inline]
pub(crate) fn opt_async_submit() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(&ON, "LARP_OPT_ASYNC_SUBMIT", "async GPU submission worker")
}

#[inline]
pub(crate) fn opt_async_sweep() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(&ON, "LARP_OPT_ASYNC_SWEEP", "background sweep offload")
}

#[inline]
pub(crate) fn opt_dirty_cache() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(&ON, "LARP_OPT_DIRTY_CACHE", "cross-submission dirty page cache")
}

#[inline]
pub(crate) fn opt_scoped_batch() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(&ON, "LARP_OPT_SCOPED_BATCH", "zero-alloc scoped refresh batch")
}

#[inline]
pub(crate) fn opt_fast_present_submit() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_FAST_PRESENT_SUBMIT",
        "minimal present-copy submit path",
    )
}

#[inline]
pub(crate) fn opt_merged_prelude() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(&ON, "LARP_OPT_MERGED_PRELUDE", "merged card-fill prelude list")
}

#[inline]
pub(crate) fn opt_tell_first() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(&ON, "LARP_OPT_TELL_FIRST", "early relay fence/write signaling")
}

#[inline]
pub(crate) fn opt_fast_heap_pass() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(&ON, "LARP_OPT_FAST_HEAP_PASS", "fast heap_buffers refresh pass")
}

#[inline]
pub(crate) fn opt_pager_pool() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_PAGER_POOL",
        "warm-committed streamed pager free pool",
    )
}

#[inline]
pub(crate) fn opt_tex_workers() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(&ON, "LARP_OPT_TEX_WORKERS", "parallel E-core texture detile workers")
}

#[inline]
pub(crate) fn opt_slotfree_batch() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_SLOTFREE_BATCH",
        "batched view-slot return & lock-free buffer check",
    )
}

#[inline]
pub(crate) fn opt_fast_dynamic() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_FAST_DYNAMIC",
        "bitset dynamic slot allocator & lock-free kept bitmap",
    )
}

#[inline]
pub(crate) fn opt_sparse_unlock() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_SPARSE_UNLOCK",
        "unlocked sparse heap allocation & longer idle keep",
    )
}

#[inline]
pub(crate) fn opt_heapfeed_rebar() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_HEAPFEED_REBAR",
        "direct ReBAR GPU_UPLOAD fed graphics heap (no CopyQueue wait)",
    )
}

#[inline]
pub(crate) fn opt_batch_pre_exec() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_BATCH_PRE_EXEC",
        "batch pre-submission graphics prelude lists into one ExecuteCommandLists",
    )
}

#[inline]
pub(crate) fn opt_inline_copy() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_INLINE_COPY",
        "inline small buffer uploads into graphics prelude (skip CopyQueue ping-pong)",
    )
}

#[inline]
pub(crate) fn opt_merge_pre_lists() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_MERGE_PRE_LISTS",
        "merge pre-submission graphics lists directly into main ExecuteCommandLists",
    )
}

#[inline]
pub(crate) fn opt_object_send_overlap() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool_default_off(
        &ON,
        "LARP_OPT_OBJECT_SEND_OVERLAP",
        "kick object_send immediately when graphics queue is idle to overlap with CPU prep",
    )
}

#[inline]
pub(crate) fn opt_async_compute_queue() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_ASYNC_COMPUTE_QUEUE",
        "use a native D3D12_COMMAND_LIST_TYPE_COMPUTE async compute queue",
    )
}

#[inline]
pub(crate) fn opt_copyback_barrier() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_COPYBACK_BARRIER",
        "tightened copyback barrier batching, targeted readback sync, and narrowed enhanced transitions",
    )
}

#[inline]
pub(crate) fn opt_skip_empty_lists() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_SKIP_EMPTY_LISTS",
        "skip submitting state-only / no-op host command lists and their timestamp readbacks",
    )
}

#[inline]
pub(crate) fn opt_sync_list_elide() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_SYNC_LIST_ELIDE",
        "coalesce repeated sync lists, merge into preludes, and elide standalone sync when all queues are idle",
    )
}

#[inline]
pub(crate) fn opt_draw_fastpath() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_DRAW_FASTPATH",
        "partial-diff root constants, 16-byte scratch table lists, single-read staged records, and tablefill layout cache",
    )
}

#[inline]
pub(crate) fn trickle_pause_3d() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_TRICKLE_PAUSE_3D",
        "pause background compute PSO trickle during active 3D rendering",
    )
}

#[inline]
pub(crate) fn opt_fast_table_build() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_FAST_TABLE_BUILD",
        "single-read SIMD descriptor table build and transient layout reuse",
    )
}

#[inline]
pub(crate) fn opt_fast_make_from() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_FAST_MAKE_FROM",
        "lock-free pre-check in HostHeap::make_from",
    )
}

#[inline]
pub(crate) fn opt_lockfree_views() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_LOCKFREE_VIEWS",
        "lock-free ViewSlot seqlock table and TLS view-words cache",
    )
}

#[inline]
pub(crate) fn opt_sparse_fast_pending() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_SPARSE_FAST_PENDING",
        "split immediate/due-time sparse pending flags to avoid SPARSE lock during idle grace window",
    )
}

#[inline]
pub(crate) fn opt_skip_untouched_lists() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_SKIP_UNTOUCHED_LISTS",
        "skip submitting untouched title command lists",
    )
}

#[inline]
pub(crate) fn opt_state_dedup() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_STATE_DEDUP",
        "redundant heap, input-buffer, and pipeline state dedup",
    )
}

#[inline]
pub(crate) fn opt_shadow_cache() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    env_bool(
        &ON,
        "LARP_OPT_SHADOW_CACHE",
        "expanded lock-free TLS shadow cache and single-lookup BTreeMap probe",
    )
}

#[inline]
pub(crate) fn vrs_foveated() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        let on = vrs_on(std::env::var_os("LARP_VRS").as_deref());
        tracing::info!(on, "perf: D3D12 Tier 2 foveated VRS (LARP_VRS)");
        on
    })
}
#[cfg(test)]
mod tests {
    use super::{flag_on, flag_on_default_off, vrs_on};
    use std::ffi::OsStr;

    #[test]
    fn unset_or_other_values_leave_the_optimization_on() {
        assert!(flag_on(None));
        assert!(flag_on(Some(OsStr::new("1"))));
        assert!(flag_on(Some(OsStr::new("on"))));
        assert!(flag_on(Some(OsStr::new(""))));
    }

    #[test]
    fn zero_or_off_turn_it_off_even_with_spaces() {
        for v in ["0", "off", "OFF", "Off", "0 ", " 0", "off ", "\t0\r\n", "false", "NO"] {
            assert!(
                !flag_on(Some(OsStr::new(v))),
                "{v:?} should turn the flag off"
            );
        }
    }

    #[test]
    fn default_off_flag_is_opt_in() {
        assert!(!flag_on_default_off(None));
        assert!(!flag_on_default_off(Some(OsStr::new(""))));
        assert!(!flag_on_default_off(Some(OsStr::new("0"))));
        assert!(!flag_on_default_off(Some(OsStr::new("off"))));
        for v in ["1", "on", "ON", "true", "yes", " 1 "] {
            assert!(flag_on_default_off(Some(OsStr::new(v))), "{v:?} should enable opt-in flag");
        }
    }

    #[test]
    fn vrs_is_opt_in() {
        assert!(!vrs_on(None));
        assert!(!vrs_on(Some(OsStr::new(""))));
        assert!(!vrs_on(Some(OsStr::new("0"))));
        assert!(!vrs_on(Some(OsStr::new("off"))));
        for v in ["foveated", "FOVEATED", "on", "ON", "1", "true", " foveated "] {
            assert!(vrs_on(Some(OsStr::new(v))), "{v:?} should enable foveated VRS");
        }
    }
}
