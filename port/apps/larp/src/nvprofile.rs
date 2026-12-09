//! `larp nv-profile`: NVIDIA's shader heap for the game, through the driver's own profiles.
//!
//! Ported from Darner (`nvprofile.rs`, GPL-3.0-or-later).
//! The driver keeps the compiled code of every pipeline in a heap of 512 MiB by default.
//! Setting `0x001ABC0F` to 1024 or 2048 MiB prevents `0x887A0005` (`-2005270523`) Device Lost
//! crashes without needing NVIDIA Profile Inspector manually.

use std::ffi::c_void;
use std::io::Write;

use anyhow::{Context, Result, bail};

/// The driver setting: the size of the shader heap, in bytes (a DWORD).
pub const SHADER_HEAP_SETTING: u32 = 0x001A_BC0F;
/// Our profile's name.
pub const PROFILE: &str = "RAGE Workshop (shader heap)";
/// The sizes offered, MiB.
pub const SIZES_MB: [u32; 2] = [1024, 2048];
/// Dedicated VRAM threshold (`11 GiB` = `11_264 MiB`) separating 8–10 GB GPUs
/// (`1024 MiB` recommended) from 12 GB+ GPUs (`2048 MiB` recommended).
pub const LARGE_VRAM_THRESHOLD_MIB: u64 = 11_264;

/// Recommended NVIDIA shader heap size in MiB for the given dedicated VRAM:
/// - `< 11_264 MiB` (8–10 GB cards) or unknown -> `1024 MiB`
/// - `>= 11_264 MiB` (12 GB+ cards) -> `2048 MiB`
pub const fn recommended_mb_for_vram(vram_mib: Option<u64>) -> u32 {
    match vram_mib {
        Some(v) if v >= LARGE_VRAM_THRESHOLD_MIB => 2048,
        _ => 1024,
    }
}

/// Queries dedicated VRAM (in MiB) of the largest hardware NVIDIA DXGI adapter
/// (`VendorId == 0x10DE`), or `None` if no NVIDIA adapter is found.
pub fn detect_nvidia_vram_mib() -> Option<u64> {
    use windows::Win32::Graphics::Dxgi::{
        CreateDXGIFactory1, DXGI_ADAPTER_FLAG_SOFTWARE, IDXGIFactory1,
    };

    let factory: IDXGIFactory1 = unsafe { CreateDXGIFactory1() }.ok()?;
    let mut best: Option<u64> = None;
    let mut index = 0u32;
    while let Ok(adapter) = unsafe { factory.EnumAdapters1(index) } {
        index += 1;
        let Ok(desc) = (unsafe { adapter.GetDesc1() }) else {
            continue;
        };
        if (desc.Flags & DXGI_ADAPTER_FLAG_SOFTWARE.0 as u32) != 0 {
            continue;
        }
        if desc.VendorId == 0x10DE {
            let mib = (desc.DedicatedVideoMemory as u64) >> 20;
            best = Some(best.map_or(mib, |prev| prev.max(mib)));
        }
    }
    best
}

/// Returns `(recommended_mb, detected_nvidia_vram_mib)`.
pub fn recommended_mb() -> (u32, Option<u64>) {
    let vram = detect_nvidia_vram_mib();
    (recommended_mb_for_vram(vram), vram)
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ExeProfileEntry {
    pub exe: String,
    pub profile: Option<String>,
    pub mb: Option<u32>,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ProfileReport {
    pub own_exe: String,
    pub own_mb: Option<u32>,
    pub vram_mib: Option<u64>,
    pub recommended_mb: u32,
    pub entries: Vec<ExeProfileEntry>,
}

fn write_stdout_line(line: &str) {
    let _ = writeln!(std::io::stdout(), "{line}");
}

fn write_stderr_line(line: &str) {
    let _ = writeln!(std::io::stderr(), "{line}");
}

fn json_escape(s: &str) -> String {
    let mut out = String::with_capacity(s.len() + 2);
    out.push('"');
    for ch in s.chars() {
        match ch {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c if (c as u32) < 0x20 => {
                use std::fmt::Write as _;
                let _ = write!(out, "\\u{:04x}", c as u32);
            }
            c => out.push(c),
        }
    }
    out.push('"');
    out
}

fn format_opt_u32(v: Option<u32>) -> String {
    match v {
        Some(n) => n.to_string(),
        None => "null".to_owned(),
    }
}

fn format_opt_u64(v: Option<u64>) -> String {
    match v {
        Some(n) => n.to_string(),
        None => "null".to_owned(),
    }
}

pub fn format_report_json(report: &ProfileReport) -> String {
    let mut out = String::from("{");
    out.push_str(&format!(
        "\"ownExe\":{},\"ownMb\":{},\"vramMib\":{},\"recommendedMb\":{},\"entries\":[",
        json_escape(&report.own_exe),
        format_opt_u32(report.own_mb),
        format_opt_u64(report.vram_mib),
        report.recommended_mb,
    ));
    for (i, entry) in report.entries.iter().enumerate() {
        if i > 0 {
            out.push(',');
        }
        let profile = match &entry.profile {
            Some(p) => json_escape(p),
            None => "null".to_owned(),
        };
        out.push_str(&format!(
            "{{\"exe\":{},\"profile\":{},\"mb\":{}}}",
            json_escape(&entry.exe),
            profile,
            format_opt_u32(entry.mb),
        ));
    }
    out.push_str("]}");
    out
}

const UNICODE_LEN: usize = 2048;
type Unicode = [u16; UNICODE_LEN];

const OK: i32 = 0;
const SETTING_NOT_FOUND: i32 = -160;
const PROFILE_NOT_FOUND: i32 = -163;
const EXECUTABLE_NOT_FOUND: i32 = -166;
const INVALID_USER_PRIVILEGE: i32 = -137;

/// What a refused write of the driver's settings says to the user: NvAPI
/// answers [`INVALID_USER_PRIVILEGE`] outside an administrator prompt, and
/// depending on the driver it does so already at the first write (setting,
/// profile, application), not only when the session is saved.
fn write_failed(call: &str, status: i32) -> anyhow::Error {
    if status == INVALID_USER_PRIVILEGE {
        anyhow::anyhow!(
            "{call}: the driver refused the change ({status}): run this from an administrator prompt (right-click Terminal or PowerShell, Run as administrator)"
        )
    } else {
        anyhow::anyhow!("{call} failed ({status})")
    }
}

const fn version<T>(v: u32) -> u32 {
    size_of::<T>() as u32 | (v << 16)
}

#[repr(C)]
struct Profile {
    version: u32,
    name: Unicode,
    gpu_support: u32,
    is_predefined: u32,
    num_apps: u32,
    num_settings: u32,
}

#[repr(C)]
struct Application {
    version: u32,
    is_predefined: u32,
    app_name: Unicode,
    friendly_name: Unicode,
    launcher: Unicode,
}

#[repr(C)]
struct Setting {
    version: u32,
    name: Unicode,
    id: u32,
    kind: u32,
    location: u32,
    is_current_predefined: u32,
    is_predefined_valid: u32,
    predefined: [u8; 4100],
    current: [u8; 4100],
}

const _: () = assert!(size_of::<Profile>() == 4116);
const _: () = assert!(size_of::<Application>() == 12296);
const _: () = assert!(size_of::<Setting>() == 12320);

fn unicode(s: &str) -> Box<Unicode> {
    let mut out = Box::new([0u16; UNICODE_LEN]);
    for (slot, unit) in out.iter_mut().take(UNICODE_LEN - 1).zip(s.encode_utf16()) {
        *slot = unit;
    }
    out
}

fn from_unicode(s: &Unicode) -> String {
    let end = s.iter().position(|&c| c == 0).unwrap_or(s.len());
    String::from_utf16_lossy(&s[..end])
}

fn zeroed<T>() -> Box<T> {
    // SAFETY: every structure here is plain integers and arrays of them; all zero is valid.
    unsafe { Box::new(std::mem::zeroed()) }
}

pub fn bytes_of(mb: u32) -> u32 {
    mb << 20
}

/// Capture the real executable before `LARP_HOST_NAME` masks it for mods.
pub fn own_name() -> String {
    std::env::current_exe()
        .ok()
        .and_then(|p| p.file_name().map(|n| n.to_string_lossy().into_owned()))
        .unwrap_or_else(|| "larp.exe".to_owned())
}

pub fn exe_names(own: Option<&str>, extra: &[String]) -> Vec<String> {
    let mut names: Vec<String> = Vec::new();
    let candidates = std::iter::once("larp.exe")
        .chain(own)
        .chain(extra.iter().map(String::as_str));
    for name in candidates {
        let name = name.rsplit(['\\', '/']).next().unwrap_or(name).trim();
        if name.is_empty() {
            continue;
        }
        let name = if name.to_ascii_lowercase().ends_with(".exe") {
            name.to_owned()
        } else {
            format!("{name}.exe")
        };
        if !names.iter().any(|n| n.eq_ignore_ascii_case(&name)) {
            names.push(name);
        }
    }
    names
}

/// NvAPI only promises the profile used at launch for a fully qualified path.
/// Its application key is a NUL-terminated NvAPI_UnicodeString, not a Win32 device path.
fn lookup_name(exe: &str) -> Result<String> {
    use std::path::{Component, Path, Prefix};

    let mut name = exe.replace('/', "\\");
    if name.starts_with(r"\\?\") && name.split('\\').any(|part| part.ends_with(['.', ' '])) {
        bail!("stripping the verbatim path prefix would change the executable name");
    }
    let path = Path::new(&name);
    match path.components().next() {
        Some(Component::Prefix(p)) if path.is_absolute() => match p.kind() {
            Prefix::VerbatimDisk(_) => name.replace_range(..4, ""),
            Prefix::VerbatimUNC(_, _) => name.replace_range(..8, r"\\"),
            Prefix::Disk(_) | Prefix::UNC(_, _) => (),
            _ => bail!("not a DOS or UNC executable path"),
        },
        Some(Component::Normal(_)) if !name.contains(['\\', ':']) => {
            if !name.to_ascii_lowercase().ends_with(".exe") {
                name.push_str(".exe");
            }
        }
        _ => bail!("use a full executable path or a bare executable name"),
    }
    if name.contains('\0') || name.encode_utf16().count() >= UNICODE_LEN {
        bail!("executable name does not fit the driver's {UNICODE_LEN}-unit NUL-terminated string");
    }
    Ok(name)
}

pub fn own_path() -> Result<String> {
    let path = std::env::current_exe()?;
    lookup_name(path.to_str().context("executable path is not valid Unicode")?)
}

fn status_names(own: &str, extra: &[String]) -> Result<Vec<String>> {
    let mut names = vec![lookup_name(own)?];
    for exe in extra {
        let name = lookup_name(exe)?;
        if !names.iter().any(|n| n.eq_ignore_ascii_case(&name)) {
            names.push(name);
        }
    }
    Ok(names)
}

type Session = *mut c_void;
type Handle = *mut c_void;

struct MatchedApp {
    profile: Handle,
    name: String,
}

/// Keep the path's match even if the basename used by `install` is ambiguous.
fn effective_application(
    exe: &str,
    mut find: impl FnMut(&str) -> Result<Option<MatchedApp>>,
) -> Result<(Option<MatchedApp>, bool)> {
    let effective = find(exe)?;
    let same_profile = exe.rsplit_once('\\').is_none_or(|(_, bare)| {
        find(bare).is_ok_and(|other| other.map(|a| a.profile) == effective.as_ref().map(|a| a.profile))
    });
    Ok((effective, same_profile))
}

struct Api {
    create_session: unsafe extern "C" fn(*mut Session) -> i32,
    destroy_session: unsafe extern "C" fn(Session) -> i32,
    load_settings: unsafe extern "C" fn(Session) -> i32,
    save_settings: unsafe extern "C" fn(Session) -> i32,
    find_profile: unsafe extern "C" fn(Session, *const u16, *mut Handle) -> i32,
    create_profile: unsafe extern "C" fn(Session, *mut Profile, *mut Handle) -> i32,
    delete_profile: unsafe extern "C" fn(Session, Handle) -> i32,
    create_application: unsafe extern "C" fn(Session, Handle, *mut Application) -> i32,
    find_application: unsafe extern "C" fn(Session, *const u16, *mut Handle, *mut Application) -> i32,
    set_setting: unsafe extern "C" fn(Session, Handle, *mut Setting) -> i32,
    get_setting: unsafe extern "C" fn(Session, Handle, u32, *mut Setting) -> i32,
    get_profile_info: unsafe extern "C" fn(Session, Handle, *mut Profile) -> i32,
}

impl Api {
    fn load() -> Result<Self> {
        use windows_sys::Win32::System::LibraryLoader::{
            GetProcAddress, LOAD_LIBRARY_SEARCH_SYSTEM32, LoadLibraryExW,
        };
        let name: Vec<u16> = "nvapi64.dll\0".encode_utf16().collect();
        let module = unsafe {
            LoadLibraryExW(
                name.as_ptr(),
                std::ptr::null_mut(),
                LOAD_LIBRARY_SEARCH_SYSTEM32,
            )
        };
        if module.is_null() {
            bail!("nvapi64.dll is not on this PC: no NVIDIA driver, nothing to do");
        }
        let query = unsafe { GetProcAddress(module, c"nvapi_QueryInterface".as_ptr().cast()) }
            .context("nvapi64.dll has no nvapi_QueryInterface")?;
        let query: unsafe extern "C" fn(u32) -> *mut c_void = unsafe { std::mem::transmute(query) };
        let get = |id: u32, what: &str| -> Result<*mut c_void> {
            let f = unsafe { query(id) };
            if f.is_null() {
                bail!("this NVIDIA driver does not give {what}")
            } else {
                Ok(f)
            }
        };
        let initialize = get(0x0150_E828, "NvAPI_Initialize")?;
        let status =
            unsafe { std::mem::transmute::<*mut c_void, unsafe extern "C" fn() -> i32>(initialize)() };
        if status != OK {
            bail!("NvAPI_Initialize failed ({status}): no NVIDIA card in use?");
        }
        unsafe {
            Ok(Self {
                create_session: std::mem::transmute::<*mut c_void, unsafe extern "C" fn(*mut Session) -> i32>(get(0x0694_D52E, "NvAPI_DRS_CreateSession")?),
                destroy_session: std::mem::transmute::<*mut c_void, unsafe extern "C" fn(Session) -> i32>(get(0xDAD9_CFF8, "NvAPI_DRS_DestroySession")?),
                load_settings: std::mem::transmute::<*mut c_void, unsafe extern "C" fn(Session) -> i32>(get(0x375D_BD6B, "NvAPI_DRS_LoadSettings")?),
                save_settings: std::mem::transmute::<*mut c_void, unsafe extern "C" fn(Session) -> i32>(get(0xFCBC_7E14, "NvAPI_DRS_SaveSettings")?),
                find_profile: std::mem::transmute::<*mut c_void, unsafe extern "C" fn(Session, *const u16, *mut Handle) -> i32>(get(0x7E4A_9A0B, "NvAPI_DRS_FindProfileByName")?),
                create_profile: std::mem::transmute::<*mut c_void, unsafe extern "C" fn(Session, *mut Profile, *mut Handle) -> i32>(get(0xCC17_6068, "NvAPI_DRS_CreateProfile")?),
                delete_profile: std::mem::transmute::<*mut c_void, unsafe extern "C" fn(Session, Handle) -> i32>(get(0x1709_3206, "NvAPI_DRS_DeleteProfile")?),
                create_application: std::mem::transmute::<*mut c_void, unsafe extern "C" fn(Session, Handle, *mut Application) -> i32>(get(0x4347_A9DE, "NvAPI_DRS_CreateApplication")?),
                find_application: std::mem::transmute::<*mut c_void, unsafe extern "C" fn(Session, *const u16, *mut Handle, *mut Application) -> i32>(get(0xEEE5_66B2, "NvAPI_DRS_FindApplicationByName")?),
                set_setting: std::mem::transmute::<*mut c_void, unsafe extern "C" fn(Session, Handle, *mut Setting) -> i32>(get(0x577D_D202, "NvAPI_DRS_SetSetting")?),
                get_setting: std::mem::transmute::<*mut c_void, unsafe extern "C" fn(Session, Handle, u32, *mut Setting) -> i32>(get(0x73BF_8338, "NvAPI_DRS_GetSetting")?),
                get_profile_info: std::mem::transmute::<*mut c_void, unsafe extern "C" fn(Session, Handle, *mut Profile) -> i32>(get(0x61CD_6FD6, "NvAPI_DRS_GetProfileInfo")?),
            })
        }
    }
}

struct Drs {
    api: Api,
    session: Session,
}

impl Drs {
    fn open() -> Result<Self> {
        let api = Api::load()?;
        let mut session: Session = std::ptr::null_mut();
        let status = unsafe { (api.create_session)(&mut session) };
        if status != OK {
            bail!("NvAPI_DRS_CreateSession failed ({status})");
        }
        let drs = Self { api, session };
        let status = unsafe { (drs.api.load_settings)(drs.session) };
        if status != OK {
            bail!("NvAPI_DRS_LoadSettings failed ({status})");
        }
        Ok(drs)
    }

    fn find_profile(&self, name: &str) -> Result<Option<Handle>> {
        let name = unicode(name);
        let mut handle: Handle = std::ptr::null_mut();
        match unsafe { (self.api.find_profile)(self.session, name.as_ptr(), &mut handle) } {
            OK => Ok(Some(handle)),
            PROFILE_NOT_FOUND => Ok(None),
            status => bail!("NvAPI_DRS_FindProfileByName failed ({status})"),
        }
    }

    fn application(&self, exe: &str) -> Result<Option<MatchedApp>> {
        let name = unicode(exe);
        let mut handle: Handle = std::ptr::null_mut();
        let mut app = zeroed::<Application>();
        app.version = version::<Application>(1);
        match unsafe { (self.api.find_application)(self.session, name.as_ptr(), &mut handle, &mut *app) } {
            OK => Ok(Some(MatchedApp { profile: handle, name: from_unicode(&app.app_name) })),
            EXECUTABLE_NOT_FOUND => Ok(None),
            status => bail!("NvAPI_DRS_FindApplicationByName({exe}) failed ({status})"),
        }
    }

    fn profile_of(&self, exe: &str) -> Result<Option<(Handle, String)>> {
        self.application(exe)?.map(|a| Ok((a.profile, self.profile_name(a.profile)?))).transpose()
    }

    fn report_heap(&self, exe: &str, label: Option<&str>) -> Result<(Option<u32>, bool)> {
        let (app, same_profile) = effective_application(exe, |key| self.application(key))?;
        // A basename status row may be used to verify --mb, but never for a different profile.
        let label = label.unwrap_or_else(|| if same_profile { exe.rsplit('\\').next().unwrap_or(exe) } else { exe });
        let bytes = if let Some(app) = app {
            let name = self.profile_name(app.profile)?;
            let bytes = self.heap(app.profile)?;
            write_stdout_line(&format!(
                "{label}: profile \"{name}\", matched application \"{}\" (lookup \"{exe}\"), shader heap {}",
                app.name, describe(bytes)
            ));
            bytes
        } else {
            write_stdout_line(&format!(
                "{label}: in no profile, shader heap not set (the driver's 512 MiB); lookup \"{exe}\""
            ));
            None
        };
        if !same_profile {
            write_stderr_line(&format!(
                "{label}: the basename lookup did not identify the same profile. `nv-profile --mb` uses basenames; check the application's path in NVIDIA Profile Inspector instead."
            ));
        }
        Ok((bytes.map(|b| b >> 20), same_profile))
    }

    fn profile_name(&self, handle: Handle) -> Result<String> {
        let mut info = zeroed::<Profile>();
        info.version = version::<Profile>(1);
        let status = unsafe { (self.api.get_profile_info)(self.session, handle, &mut *info) };
        if status != OK {
            bail!("NvAPI_DRS_GetProfileInfo failed ({status})");
        }
        Ok(from_unicode(&info.name))
    }

    fn heap(&self, profile: Handle) -> Result<Option<u32>> {
        let mut setting = zeroed::<Setting>();
        setting.version = version::<Setting>(1);
        match unsafe {
            (self.api.get_setting)(self.session, profile, SHADER_HEAP_SETTING, &mut *setting)
        } {
            OK => Ok(Some(u32::from_le_bytes(
                setting.current[..4].try_into().expect("4 bytes"),
            ))),
            SETTING_NOT_FOUND => Ok(None),
            status => bail!("NvAPI_DRS_GetSetting failed ({status})"),
        }
    }

    fn set_heap(&self, profile: Handle, bytes: u32) -> Result<()> {
        let mut setting = zeroed::<Setting>();
        setting.version = version::<Setting>(1);
        setting.id = SHADER_HEAP_SETTING;
        setting.kind = 0; // NVDRS_DWORD_TYPE
        setting.current[..4].copy_from_slice(&bytes.to_le_bytes());
        let status = unsafe { (self.api.set_setting)(self.session, profile, &mut *setting) };
        if status != OK {
            return Err(write_failed("NvAPI_DRS_SetSetting", status));
        }
        Ok(())
    }

    fn create_profile(&self, name: &str) -> Result<Handle> {
        let mut profile = zeroed::<Profile>();
        profile.version = version::<Profile>(1);
        profile.name = *unicode(name);
        let mut handle: Handle = std::ptr::null_mut();
        let status = unsafe { (self.api.create_profile)(self.session, &mut *profile, &mut handle) };
        if status != OK {
            return Err(write_failed("NvAPI_DRS_CreateProfile", status));
        }
        Ok(handle)
    }

    fn add_app(&self, profile: Handle, exe: &str) -> Result<()> {
        let mut app = zeroed::<Application>();
        app.version = version::<Application>(1);
        app.app_name = *unicode(exe);
        app.friendly_name = *unicode(exe);
        let status = unsafe { (self.api.create_application)(self.session, profile, &mut *app) };
        if status != OK {
            let call = format!("NvAPI_DRS_CreateApplication({exe})");
            return Err(write_failed(&call, status));
        }
        Ok(())
    }

    fn delete_profile(&self, profile: Handle) -> Result<()> {
        let status = unsafe { (self.api.delete_profile)(self.session, profile) };
        if status != OK {
            return Err(write_failed("NvAPI_DRS_DeleteProfile", status));
        }
        Ok(())
    }

    fn save(&self) -> Result<()> {
        match unsafe { (self.api.save_settings)(self.session) } {
            OK => Ok(()),
            status => Err(write_failed("NvAPI_DRS_SaveSettings", status)),
        }
    }
}

impl Drop for Drs {
    fn drop(&mut self) {
        unsafe { (self.api.destroy_session)(self.session) };
    }
}

fn describe(value: Option<u32>) -> String {
    match value {
        Some(bytes) => format!("{} MiB (0x{bytes:08X})", bytes >> 20),
        None => "not set (the driver's 512 MiB)".to_owned(),
    }
}

pub fn inspect(extra: &[String]) -> Result<ProfileReport> {
    let own_key = own_path()?;
    let own_base = own_name();
    let names = status_names(&own_key, extra)?;
    let drs = Drs::open()?;
    let (recommended_mb, vram_mib) = recommended_mb();
    let mut entries = Vec::with_capacity(names.len());
    let mut own_mb = None;
    for exe in names {
        let (app, _) = effective_application(&exe, |key| drs.application(key))?;
        let (profile, mb) = match app {
            Some(app) => (
                Some(drs.profile_name(app.profile)?),
                drs.heap(app.profile)?.map(|b| b >> 20),
            ),
            None => (None, None),
        };
        if exe.eq_ignore_ascii_case(&own_key) {
            own_mb = mb;
        }
        entries.push(ExeProfileEntry {
            exe,
            profile,
            mb,
        });
    }
    Ok(ProfileReport {
        own_exe: own_base,
        own_mb,
        vram_mib,
        recommended_mb,
        entries,
    })
}

pub fn status(extra: &[String]) -> Result<()> {
    let names = status_names(&own_path()?, extra)?;
    let drs = Drs::open()?;
    for exe in names {
        drs.report_heap(&exe, None)?;
    }
    let (recommended_mb, vram_mib) = recommended_mb();
    match vram_mib {
        Some(vram) => write_stdout_line(&format!(
            "recommended for {vram} MiB NVIDIA VRAM: {recommended_mb} MiB"
        )),
        None => write_stdout_line(&format!("recommended: {recommended_mb} MiB")),
    }
    Ok(())
}

pub fn status_json(extra: &[String]) -> Result<()> {
    let report = inspect(extra)?;
    write_stdout_line(&format_report_json(&report));
    Ok(())
}

/// Effective heap in MiB (unset means driver default), and whether a basename write targets it.
/// An unavailable driver or failed lookup is unknown, not the 512 MiB default.
pub fn startup_heap(exe: Result<String>) -> Option<(Option<u32>, bool)> {
    let drs = Drs::open().ok()?;
    match exe.and_then(|key| drs.report_heap(&key, Some("nvidia         effective application"))) {
        Ok(read) => Some(read),
        Err(error) => {
            write_stderr_line(&format!("nvidia         effective shader heap unknown: {error}"));
            None
        }
    }
}

pub fn install_auto(exes: &[String]) -> Result<()> {
    let (mb, vram) = recommended_mb();
    if let Some(vram) = vram {
        write_stdout_line(&format!(
            "detected {vram} MiB NVIDIA VRAM -> selecting {mb} MiB shader heap"
        ));
    }
    install(mb, exes)
}

pub fn install(mb: u32, exes: &[String]) -> Result<()> {
    if !SIZES_MB.contains(&mb) {
        bail!("--mb {mb}: use 1024, 2048, or auto");
    }
    let bytes = bytes_of(mb);
    let drs = Drs::open()?;
    let ours = match drs.find_profile(PROFILE)? {
        Some(handle) => handle,
        None => drs.create_profile(PROFILE)?,
    };
    drs.set_heap(ours, bytes)?;
    for exe in exes {
        match drs.profile_of(exe)? {
            Some((_, name)) if name == PROFILE => {
                write_stdout_line(&format!("{exe}: already in \"{PROFILE}\""));
            }
            Some((handle, name)) => {
                drs.set_heap(handle, bytes)?;
                write_stdout_line(&format!(
                    "{exe}: is in the profile \"{name}\"; the shader heap is set there (remove will not undo that one)"
                ));
            }
            None => {
                drs.add_app(ours, exe)?;
                write_stdout_line(&format!("{exe}: added to \"{PROFILE}\""));
            }
        }
    }
    drs.save()?;
    let own = own_name();
    write_stdout_line(&format!(
        "shader heap set to {mb} MiB. Start the game again for it to apply; `{own} nv-profile --remove` takes it away."
    ));
    Ok(())
}

pub fn remove() -> Result<()> {
    let drs = Drs::open()?;
    match drs.find_profile(PROFILE)? {
        Some(handle) => {
            drs.delete_profile(handle)?;
            drs.save()?;
            write_stdout_line(&format!(
                "removed the profile \"{PROFILE}\"; the driver's own settings apply again"
            ));
        }
        None => write_stdout_line(&format!("there is no profile \"{PROFILE}\": nothing to remove")),
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn status_distinguishes_two_installations_from_the_bare_name() {
        let own = r"C:\Games\larp.exe";
        let extra = [r"D:\Games\larp.exe".to_owned(), "larp.exe".to_owned()];
        assert_eq!(status_names(own, &extra).unwrap(), [own, r"D:\Games\larp.exe", "larp.exe"]);
        assert_eq!(exe_names(Some(own), &extra), ["larp.exe"]); // --mb still registers basenames
    }

    #[test]
    fn driver_keys_use_dos_and_unc_paths_without_verbatim_prefixes() {
        for (input, expected) in [
            (r"\\?\C:\Games ü\larp.exe", r"C:\Games ü\larp.exe"),
            ("C:/Games ü/larp.exe", r"C:\Games ü\larp.exe"),
            (r"\\?\UNC\server\share\larp.exe", r"\\server\share\larp.exe"),
            ("//server/share/larp.exe", r"\\server\share\larp.exe"),
            ("runner", "runner.exe"),
        ] {
            assert_eq!(lookup_name(input).unwrap(), expected);
        }
        for invalid in [
            r"C:larp.exe",
            r"\Games\larp.exe",
            r"\\.\pipe\larp",
            r"\\?\GLOBALROOT\Device\larp",
            r"\\?\C:\Games.\larp.exe",
            "foo\0bar.exe",
        ] {
            assert!(lookup_name(invalid).is_err(), "{invalid:?}");
        }
    }

    #[test]
    fn a_driver_key_needs_room_for_its_utf16_terminator() {
        let fits = format!("C:\\{}🦀.exe", "a".repeat(2038)); // 2047 UTF-16 units
        assert_eq!(lookup_name(&fits).unwrap(), fits);
        assert!(lookup_name(&format!("{fits}x")).is_err());
    }

    #[test]
    fn the_effective_match_is_not_replaced_by_the_install_targets_match() {
        let path = r"C:\Games\larp.exe";
        let app = |id, name: &str| MatchedApp { profile: std::ptr::without_provenance_mut(id), name: name.to_owned() };
        for (actual, bare, same) in [(1, 2, false), (2, 1, false), (1, 1, true), (0, 1, false), (1, 0, false), (0, 0, true)] {
            let (found, can_install) = effective_application(path, |key| {
                let id = if key == path { actual } else { assert_eq!(key, "larp.exe"); bare };
                Ok((id != 0).then(|| app(id, key)))
            }).unwrap();
            assert_eq!(found.as_ref().map(|a| a.name.as_str()), (actual != 0).then_some(path));
            assert_eq!(can_install, same);
        }
        let (found, can_install) = effective_application(path, |key| {
            if key == path { Ok(Some(app(1, path))) } else { bail!("ambiguous basename") }
        }).unwrap();
        assert_eq!(found.unwrap().name, path);
        assert!(!can_install);
        assert!(effective_application(path, |_| bail!("effective lookup failed")).is_err());
    }

    #[test]
    fn a_refused_write_asks_for_an_administrator_prompt() {
        let refused = write_failed("NvAPI_DRS_SetSetting", INVALID_USER_PRIVILEGE).to_string();
        assert!(refused.contains("administrator prompt"), "{refused}");
        assert!(refused.starts_with("NvAPI_DRS_SetSetting"), "{refused}");
        let other = write_failed("NvAPI_DRS_SetSetting", SETTING_NOT_FOUND).to_string();
        assert_eq!(other, "NvAPI_DRS_SetSetting failed (-160)");
    }

    #[test]
    fn vram_tier_recommends_1024_under_11gib_and_2048_from_11gib_up() {
        assert_eq!(recommended_mb_for_vram(None), 1024);
        assert_eq!(recommended_mb_for_vram(Some(0)), 1024);
        assert_eq!(recommended_mb_for_vram(Some(7_895)), 1024);
        assert_eq!(recommended_mb_for_vram(Some(8_192)), 1024);
        assert_eq!(recommended_mb_for_vram(Some(10_240)), 1024);
        assert_eq!(recommended_mb_for_vram(Some(11_263)), 1024);
        assert_eq!(recommended_mb_for_vram(Some(11_264)), 2048);
        assert_eq!(recommended_mb_for_vram(Some(12_288)), 2048);
        assert_eq!(recommended_mb_for_vram(Some(24_576)), 2048);
    }

    #[test]
    fn report_json_escapes_and_serializes_cleanly() {
        let report = ProfileReport {
            own_exe: "rage-workshop-port.exe".to_owned(),
            own_mb: None,
            vram_mib: Some(7_895),
            recommended_mb: 1024,
            entries: vec![
                ExeProfileEntry {
                    exe: "larp.exe".to_owned(),
                    profile: Some("Larp \"quoted\"\\test".to_owned()),
                    mb: Some(1024),
                },
                ExeProfileEntry {
                    exe: "rage-workshop-port.exe".to_owned(),
                    profile: None,
                    mb: None,
                },
            ],
        };
        let json = format_report_json(&report);
        assert!(json.contains("\"ownExe\":\"rage-workshop-port.exe\""), "{json}");
        assert!(json.contains("\"ownMb\":null"), "{json}");
        assert!(json.contains("\"vramMib\":7895"), "{json}");
        assert!(json.contains("\"recommendedMb\":1024"), "{json}");
        assert!(json.contains("\"profile\":\"Larp \\\"quoted\\\"\\\\test\""), "{json}");
        assert!(json.contains("\"exe\":\"rage-workshop-port.exe\",\"profile\":null,\"mb\":null"), "{json}");
    }
}
