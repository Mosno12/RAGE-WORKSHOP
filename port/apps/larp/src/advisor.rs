//! Startup hardware & driver health advisor for `larp`.
//!
//! Checks (read-only, sub-millisecond, no admin required):
//! 1. Whether an NVIDIA GPU still has the default 512 MiB shader heap (`0x001ABC0F`),
//!    which can cause `0x887A0005` Device Lost crashes, or an oversized 2048 MiB heap
//!    on an 8–10 GB card (`< 11_264 MiB`), where `1024 MiB` avoids excess driver VRAM use.
//! 2. Whether desktop RAM is running below its SMBIOS rated speed (XMP/EXPO off).
//!
//! Set `LARP_NO_ADVISOR=1` to silence.

#[cfg(windows)]
const LARGE_VRAM_THRESHOLD_MIB: u64 = crate::nvprofile::LARGE_VRAM_THRESHOLD_MIB;
#[cfg(not(windows))]
const LARGE_VRAM_THRESHOLD_MIB: u64 = 11_264;

#[cfg(windows)]
fn recommended_mb_for_vram(vram_mib: Option<u64>) -> u32 {
    crate::nvprofile::recommended_mb_for_vram(vram_mib)
}

#[cfg(not(windows))]
fn recommended_mb_for_vram(vram_mib: Option<u64>) -> u32 {
    match vram_mib {
        Some(v) if v >= LARGE_VRAM_THRESHOLD_MIB => 2048,
        _ => 1024,
    }
}

/// Pipe-safe stderr writer: never panics on `BrokenPipe` (`os error 232`).
#[cfg(windows)]
fn write_stderr_line(line: &str) {
    use std::io::Write;
    let _ = writeln!(std::io::stderr(), "{line}");
}

/// Formats `exe` for the `nv-profile` command: bare path when it needs no
/// quoting (runs in both `cmd.exe` and PowerShell); otherwise a PowerShell
/// `& '...'` literal with single quotes (including typographic quotes) doubled
/// so spaces, `$`, and backticks in a folder name are not expanded (#3378).
fn nv_heap_exe(exe: &str) -> String {
    let exe = if exe.is_empty() { "larp.exe" } else { exe };
    let bare = exe
        .chars()
        .all(|c| c.is_alphanumeric() || matches!(c, '\\' | ':' | '.' | '_' | '-'));
    if bare {
        return exe.to_owned();
    }
    let mut quoted = String::with_capacity(exe.len() + 2);
    for c in exe.chars() {
        // PowerShell also reads the typographic single quotes as quotes.
        if matches!(c, '\'' | '\u{2018}' | '\u{2019}' | '\u{201A}' | '\u{201B}') {
            quoted.push(c);
        }
        quoted.push(c);
    }
    format!("& '{quoted}'")
}

/// Computes any NVIDIA shader heap advisory lines for `exe`, `heap`, and `vram_mib`.
fn nv_heap_advisories(exe: &str, heap: Option<Option<u32>>, vram_mib: Option<u64>) -> Vec<String> {
    let Some(heap_mb) = heap else {
        return Vec::new();
    };
    let rec = recommended_mb_for_vram(vram_mib);
    let cmd_exe = nv_heap_exe(exe);
    let mut lines = Vec::new();
    if heap_mb.is_none_or(|mb| mb < 1024) {
        lines.push(larp_core::i18n::text("advisor.nv_heap_warn").to_owned());
        lines.push(larp_core::i18n::format("advisor.nv_heap_fix", &[&cmd_exe, &rec]));
    } else if let Some(mb) = heap_mb
        && mb >= 2048
        && let Some(vram) = vram_mib
        && vram < LARGE_VRAM_THRESHOLD_MIB
    {
        lines.push(larp_core::i18n::format("advisor.nv_heap_oversized", &[&mb, &vram, &rec]));
        lines.push(larp_core::i18n::format("advisor.nv_heap_fix", &[&cmd_exe, &rec]));
    }
    lines
}

#[cfg(windows)]
pub fn check(exe: &str, heap: Option<Option<u32>>, vram_mib: Option<u64>) {
    if std::env::var("LARP_NO_ADVISOR").is_ok_and(|v| v.trim() == "1") {
        return;
    }

    // 1. NVIDIA shader heap check (for this executable specifically)
    for line in nv_heap_advisories(exe, heap, vram_mib) {
        write_stderr_line(&line);
    }

    // 2. SMBIOS Type 17 RAM speed vs rated speed check (XMP/EXPO off detection)
    if let Some((configured, rated)) = check_ram_below_rated() {
        write_stderr_line(&larp_core::i18n::format(
            "advisor.ram_below_rated",
            &[&configured, &rated],
        ));
    }
}

#[cfg(not(windows))]
pub fn check(_exe: &str, _heap: Option<Option<u32>>, _vram_mib: Option<u64>) {}

/// Reads SMBIOS Type 17 (Memory Device) tables via `GetSystemFirmwareTable('RSMB', 0)`.
/// Returns `Some((configured_mts, rated_mts))` if any populated DIMM is running
/// meaningfully below its rated speed (e.g., 2133 vs 3200 MT/s).
#[cfg(windows)]
fn check_ram_below_rated() -> Option<(u16, u16)> {
    const RSMB: u32 = u32::from_be_bytes(*b"RSMB");
    unsafe extern "system" {
        fn GetSystemFirmwareTable(
            provider: u32,
            id: u32,
            buf: *mut u8,
            size: u32,
        ) -> u32;
    }
    let size = unsafe { GetSystemFirmwareTable(RSMB, 0, std::ptr::null_mut(), 0) };
    if !(16..=4 * 1024 * 1024).contains(&size) {
        return None;
    }
    let mut buf = vec![0u8; size as usize];
    let got = unsafe { GetSystemFirmwareTable(RSMB, 0, buf.as_mut_ptr(), size) };
    if got < 16 || got > size {
        return None;
    }
    // RawSMBIOSData header is 8 bytes; table data starts at offset 8.
    parse_smbios_ram_below_rated(&buf[8..got as usize])
}

/// Parses raw SMBIOS table bytes (after the 8-byte `RawSMBIOSData` header)
/// for Type 17 (Memory Device) entries running meaningfully below their rated
/// speed.
fn parse_smbios_ram_below_rated(data: &[u8]) -> Option<(u16, u16)> {
    let mut i = 0usize;
    let mut worst: Option<(u16, u16)> = None;
    while i + 4 <= data.len() {
        let kind = data[i];
        let len = data[i + 1] as usize;
        if len < 4 || i + len > data.len() {
            break;
        }
        // SMBIOS Type 17: Memory Device
        // Offset 0x0C: Size (u16; 0 = empty slot, 0xFFFF = unknown)
        // Offset 0x15: Speed (rated MT/s, u16)
        // Offset 0x20: Configured Memory Speed (MT/s, u16, SMBIOS 2.7+)
        if kind == 17 && len >= 0x22 {
            let mem_size = u16::from_le_bytes([data[i + 0x0C], data[i + 0x0D]]);
            let rated = u16::from_le_bytes([data[i + 0x15], data[i + 0x16]]);
            let configured = u16::from_le_bytes([data[i + 0x20], data[i + 0x21]]);
            if mem_size != 0
                && mem_size != 0xFFFF
                && (2400..20000).contains(&rated)
                && configured >= 1600
                && configured.saturating_add(200) < rated
            {
                worst = Some(match worst {
                    Some((c, r)) if c <= configured => (c, r),
                    _ => (configured, rated),
                });
            }
        }
        // Advance past formatted area + double-NUL string section.
        let mut j = i + len;
        let mut terminated = false;
        while j + 1 < data.len() {
            if data[j] == 0 && data[j + 1] == 0 {
                j += 2;
                terminated = true;
                break;
            }
            j += 1;
        }
        if !terminated {
            break;
        }
        i = j;
    }
    worst
}

#[cfg(test)]
mod tests {
    use super::parse_smbios_ram_below_rated;

    fn type17(mem_size: u16, rated: u16, configured: u16, strings: &[u8]) -> Vec<u8> {
        let mut t = vec![0u8; 0x28];
        t[0] = 17;
        t[1] = t.len() as u8;
        t[0x0C..0x0E].copy_from_slice(&mem_size.to_le_bytes());
        t[0x15..0x17].copy_from_slice(&rated.to_le_bytes());
        t[0x20..0x22].copy_from_slice(&configured.to_le_bytes());
        if strings.is_empty() {
            t.extend_from_slice(&[0, 0]);
        } else {
            t.extend_from_slice(strings);
            t.push(0);
        }
        t
    }

    #[test]
    fn detects_xmp_off_and_picks_slowest_populated_dimm() {
        let mut table = Vec::new();
        // Type 0 header with a string section before Type 17 entries.
        table.extend_from_slice(&[0, 8, 0, 0, 0, 0, 0, 0]);
        table.extend_from_slice(b"BIOS\0\0");
        // Populated DIMM at rated speed (3200/3200): no warning.
        table.extend_from_slice(&type17(16384, 3200, 3200, b"DIMM_A1\0"));
        assert_eq!(parse_smbios_ram_below_rated(&table), None);

        // Add two underclocked DIMMs: 2666/3600 and 2133/3200 -> reports slowest (2133, 3200).
        table.extend_from_slice(&type17(16384, 3600, 2666, b"DIMM_A2\0"));
        table.extend_from_slice(&type17(16384, 3200, 2133, b"DIMM_B2\0"));
        assert_eq!(parse_smbios_ram_below_rated(&table), Some((2133, 3200)));
    }

    #[test]
    fn ignores_empty_and_unknown_size_slots() {
        let mut table = Vec::new();
        table.extend_from_slice(&type17(0, 3200, 2133, &[]));
        table.extend_from_slice(&type17(0xFFFF, 3200, 2133, &[]));
        assert_eq!(parse_smbios_ram_below_rated(&table), None);
    }

    #[test]
    fn ignores_out_of_range_configured_speeds_without_overflowing() {
        for configured in [u16::MAX - 100, u16::MAX] {
            let table = type17(16384, 3200, configured, &[]);
            assert_eq!(parse_smbios_ram_below_rated(&table), None);
        }
    }

    #[test]
    fn handles_truncated_and_malformed_tables_without_panicking() {
        assert_eq!(parse_smbios_ram_below_rated(&[]), None);
        assert_eq!(parse_smbios_ram_below_rated(&[17, 2, 0, 0]), None);
        assert_eq!(parse_smbios_ram_below_rated(&[17, 0x28, 0, 0, 0, 0]), None);
        // Valid Type 17 header without double-NUL terminator terminates cleanly.
        let mut unterminated = type17(16384, 3200, 2133, &[]);
        unterminated.pop();
        assert_eq!(parse_smbios_ram_below_rated(&unterminated), Some((2133, 3200)));
    }

    #[test]
    fn nv_heap_advisor_matches_vram_tier_and_uses_own_exe() {
        use super::nv_heap_advisories;

        // Non-NVIDIA -> no warnings.
        assert!(nv_heap_advisories("rage-workshop-port.exe", None, Some(7895)).is_empty());

        // 8 GB GPU at default 512 MiB -> warns and suggests 1024 MiB with own exe name.
        let low_8g = nv_heap_advisories("rage-workshop-port.exe", Some(None), Some(7895));
        assert_eq!(low_8g.len(), 2);
        assert!(low_8g[1].contains("rage-workshop-port.exe nv-profile --mb 1024"), "{low_8g:?}");

        // 8 GB GPU at 1024 MiB -> clean.
        assert!(nv_heap_advisories("rage-workshop-port.exe", Some(Some(1024)), Some(7895)).is_empty());

        // 8 GB GPU at 2048 MiB -> warns oversized and suggests downgrading to 1024 MiB.
        let over_8g = nv_heap_advisories("rage-workshop-port.exe", Some(Some(2048)), Some(7895));
        assert_eq!(over_8g.len(), 2);
        assert!(over_8g[0].contains("2048") && over_8g[0].contains("7895"), "{over_8g:?}");
        assert!(over_8g[1].contains("rage-workshop-port.exe nv-profile --mb 1024"), "{over_8g:?}");

        // 12 GB+ GPU at default 512 MiB -> suggests 2048 MiB; at 2048 MiB -> clean.
        let low_12g = nv_heap_advisories("larp.exe", Some(None), Some(12_288));
        assert_eq!(low_12g.len(), 2);
        assert!(low_12g[1].contains("larp.exe nv-profile --mb 2048"), "{low_12g:?}");
        assert!(nv_heap_advisories("larp.exe", Some(Some(2048)), Some(12_288)).is_empty());

        // Unknown VRAM defaults safely to 1024 MiB (and does not warn on 2048 without known <11 GiB VRAM).
        let low_unk = nv_heap_advisories("rage-workshop-port.exe", Some(None), None);
        assert_eq!(low_unk.len(), 2);
        assert!(low_unk[1].contains("rage-workshop-port.exe nv-profile --mb 1024"), "{low_unk:?}");
        assert!(nv_heap_advisories("rage-workshop-port.exe", Some(Some(2048)), None).is_empty());
    }

    #[test]
    fn heap_command_quotes_spaces_dollars_backticks_and_single_quotes_safely() {
        use super::{nv_heap_advisories, nv_heap_exe};

        assert_eq!(
            nv_heap_exe(r"D:\Games\Larp\bin\larp.exe"),
            r"D:\Games\Larp\bin\larp.exe"
        );
        assert_eq!(
            nv_heap_exe(r"C:\Games\My Larp\Larp\bin\larp.exe"),
            r"& 'C:\Games\My Larp\Larp\bin\larp.exe'"
        );
        assert_eq!(
            nv_heap_exe(r"D:\$old\O'Neil\larp.exe"),
            r"& 'D:\$old\O''Neil\larp.exe'"
        );
        assert_eq!(
            nv_heap_exe("D:\\a`b\\O\u{2019}s\\larp.exe"),
            "& 'D:\\a`b\\O\u{2019}\u{2019}s\\larp.exe'"
        );
        assert_eq!(nv_heap_exe(""), "larp.exe");

        let spaced = nv_heap_advisories(r"C:\Games\My Larp\bin\larp.exe", Some(None), Some(12_288));
        assert!(
            spaced[1].contains(r"& 'C:\Games\My Larp\bin\larp.exe' nv-profile --mb 2048"),
            "{spaced:?}"
        );
    }
}
