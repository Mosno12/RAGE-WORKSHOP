//! Switches of the exact rewrites that make translated shaders cheaper on any
//! host. Each rewrite is bit-exact (the program computes and stores the exact
//! same bits with it as without) and enabled by default unless its switch is
//! set to `0`. Every switch is listed in [`crate::SWITCHES`], so its value
//! joins the shader cache key.
//!
//! | Switch | Rewrite |
//! |--------|---------|
//! | `LARP_MINMAX_NONZERO` | omits the `-0`/`+0` tie-breaker in `v_max_f32`/`v_min_f32`/`v_max_f16`/`v_min_f16` when operands cannot be an opposing signed-zero pair |
//! | `LARP_MED3_CLAMP` | lowers `v_med3_f32` of a value and two constants to `saturate` (`0..1`) or `min(max(x, lo), hi)` |
//! | `LARP_CVT_PKRTZ_HW` | lowers `v_cvt_pkrtz_f16_f32` / RTZ `f32 -> f16` via hardware `dx.op.legacyF32ToF16` with exact finite-overflow clamp |

use std::sync::OnceLock;

/// One exact lowering rewrite of this module's table.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) enum Rewrite {
    MinMaxNonzero = 1,
    Med3Clamp = 2,
    CvtPkrtzHw = 4,
}

/// Every rewrite bit.
#[cfg(test)]
pub(crate) const ALL: u32 = 7;

/// The environment switches, by rewrite.
const SWITCHES: [(Rewrite, &str); 3] = [
    (Rewrite::MinMaxNonzero, "LARP_MINMAX_NONZERO"),
    (Rewrite::Med3Clamp, "LARP_MED3_CLAMP"),
    (Rewrite::CvtPkrtzHw, "LARP_CVT_PKRTZ_HW"),
];

/// The rewrites enabled by the environment, as a bitmask of [`Rewrite`].
fn from_environment() -> u32 {
    from_values(|name| std::env::var_os(name))
}

/// Pure version of [`from_environment`], for testing.
fn from_values(get: impl Fn(&str) -> Option<std::ffi::OsString>) -> u32 {
    SWITCHES
        .iter()
        .filter(|(_, name)| get(name).is_none_or(|v| v != "0"))
        .fold(0, |set, (r, _)| set | *r as u32)
}

/// Whether `r` is currently enabled.
pub(crate) fn on(r: Rewrite) -> bool {
    #[cfg(test)]
    if let Some(set) = FOR_TEST.get() {
        return set & r as u32 != 0;
    }
    static SET: OnceLock<u32> = OnceLock::new();
    *SET.get_or_init(from_environment) & r as u32 != 0
}

#[cfg(test)]
thread_local! {
    /// Tests only: override the enabled rewrite bitmask on this thread.
    static FOR_TEST: std::cell::Cell<Option<u32>> = const { std::cell::Cell::new(None) };
}

/// Tests only: runs `f` with exactly the rewrites in `set` enabled on this thread.
#[cfg(test)]
pub(crate) fn with<R>(set: u32, f: impl FnOnce() -> R) -> R {
    let old = FOR_TEST.replace(Some(set));
    let r = f();
    FOR_TEST.set(old);
    r
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Every rewrite switch must be in `crate::SWITCHES` so the shader cache
    /// keys on it automatically.
    #[test]
    fn every_rewrite_switch_is_keyed() {
        for (r, name) in SWITCHES {
            assert!(
                crate::SWITCHES.contains(&name),
                "{r:?}: {name} missing from larp_shader::SWITCHES"
            );
        }
        let all = SWITCHES.iter().fold(0, |s, (r, _)| s | *r as u32);
        assert_eq!(all, ALL);
    }

    #[test]
    fn rewrites_default_on_and_opt_out_with_zero() {
        assert_eq!(from_values(|_| None), ALL);
        assert_eq!(
            from_values(|n| (n == "LARP_MINMAX_NONZERO").then(|| "0".into())),
            Rewrite::Med3Clamp as u32 | Rewrite::CvtPkrtzHw as u32
        );
        assert_eq!(
            from_values(|n| (n == "LARP_MED3_CLAMP").then(|| "0".into())),
            Rewrite::MinMaxNonzero as u32 | Rewrite::CvtPkrtzHw as u32
        );
        assert_eq!(
            from_values(|n| (n == "LARP_CVT_PKRTZ_HW").then(|| "0".into())),
            Rewrite::MinMaxNonzero as u32 | Rewrite::Med3Clamp as u32
        );
        assert_eq!(from_values(|_| Some("0".into())), 0);
        with(Rewrite::Med3Clamp as u32, || {
            assert!(on(Rewrite::Med3Clamp));
            assert!(!on(Rewrite::MinMaxNonzero));
        });
        with(0, || {
            assert!(!on(Rewrite::Med3Clamp));
            assert!(!on(Rewrite::MinMaxNonzero));
        });
        with(ALL, || {
            assert!(on(Rewrite::Med3Clamp));
            assert!(on(Rewrite::MinMaxNonzero));
        });
    }
}
