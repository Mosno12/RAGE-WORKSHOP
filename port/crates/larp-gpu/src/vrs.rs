//! D3D12 Variable Rate Shading — Tier 2 screen-space foveated shading
//! (`LARP_VRS=off|foveated|1x2|2x1|2x2|auto`, opt-in default `off`).
//!
//! When disabled (`off`, default), [`is_active`] returns `false` from a cached
//! `OnceLock` so every draw skips VRS with a single predicted branch and zero
//! D3D12 state calls.
//!
//! When enabled on a VRS-capable GPU (`D3D12_FEATURE_D3D12_OPTIONS6`
//! `VariableShadingRateTier >= D3D12_VARIABLE_SHADING_RATE_TIER_1`, e.g. RTX
//! 5060 Blackwell Tier 2 with 16x16 tiles):
//! - Small offscreen targets (`< 640x360`), depth-only / MSAA / quad-masked /
//!   skinned / depthless 2D UI / post-upscale draws (`force_full_rate = true`),
//!   and known hair-strand, PBR hair material, decoration-bake, and dithered
//!   pixel shaders stay at crisp `1x1` (`D3D12_SHADING_RATE_1X1`, no
//!   shading-rate image).
//! - Tier 2 `foveated` / `auto` modes cache an immutable `R8_UINT` radial
//!   shading-rate image (`D3D12_RESOURCE_STATE_SHADING_RATE_SOURCE`, ~8 KiB at
//!   1920x1080 with 16x16 tiles, `120x68`): center ~62% = `1x1` (faces,
//!   characters, reticle), mid-ring = `1x2`, outer screen periphery = `2x2`.
//! - Lock-free per-list VRS state tracking (`(HostList::id(), encoded_state)`)
//!   and zero-`QueryInterface` `&list.list7` deref to `ID3D12GraphicsCommandList5`
//!   elide redundant `RSSetShadingRate` and `RSSetShadingRateImage` calls;
//!   `STATE_UNSET` (`0`) matches D3D12's command-list reset defaults (`1x1`,
//!   `[PASSTHROUGH, PASSTHROUGH]`, no image).

use std::cell::RefCell;
use std::collections::HashMap;
use std::sync::atomic::{AtomicU64, Ordering::Relaxed};
use std::sync::{Mutex, OnceLock};

use windows::Win32::Foundation::{CloseHandle, E_FAIL, WAIT_OBJECT_0};
use windows::Win32::Graphics::Direct3D12::*;
use windows::Win32::Graphics::Dxgi::Common::{
    DXGI_FORMAT_R8_UINT, DXGI_FORMAT_UNKNOWN, DXGI_SAMPLE_DESC,
};
use windows::Win32::System::Threading::{CreateEventW, WaitForSingleObject};
use windows::core::Interface;

/// Encoded initial command-list VRS state matching D3D12's reset defaults
/// (`D3D12_SHADING_RATE_1X1`, `[PASSTHROUGH, PASSTHROUGH]`, no image).
pub(crate) const STATE_UNSET: u64 = 0;

/// Sentinel indicating the command list's hardware VRS state is unknown (e.g.
/// after a foreign DLSS/FSR/sharpen pass or internal plane pass), forcing the
/// next draw to re-emit both `RSSetShadingRate` and (on Tier 2)
/// `RSSetShadingRateImage`.
pub(crate) const STATE_UNKNOWN: u64 = u64::MAX;

/// Minimum render-target dimensions eligible for coarse shading so light
/// probes, shadow tiles, LUTs, and mip downsamples stay at `1x1`.
const MIN_TARGET_W: u32 = 640;
const MIN_TARGET_H: u32 = 360;

/// Sorted 64-bit shader hashes that MUST stay at `1x1`:
/// - Decoration & ped bakes / legacy frontend UI (11)
/// - Hair-strand geometry, GBuffer, VBuffer, copy, and tiled blur (12)
/// - Tiled-lighting / mirror / studio PBR hair materials (10)
/// - Dithered TAA spatial upscale & alpha-dither passes (6)
const FORCE_1X1_HASHES: &[u64] = &[
    0x0267_1957_78c9_df59, // TL_PS_PBR_MATERIAL_HAIR_GLOBAL_GLINTS
    0x05df_242a_df46_2af7, // FTexTGCxformDither
    0x0602_c238_4acb_b3b2, // Decoration/ped bake / frontend UI
    0x089d_6271_be66_50ef, // Decoration/ped bake / frontend UI
    0x0ce8_8770_4e52_e51d, // PS_HairStrandGBuffer
    0x0d15_75a3_96df_e513, // Decoration/ped bake / frontend UI
    0x0ec9_2cc4_249a_78bb, // TL_PS_NoDir_PBR_MATERIAL_HAIR_GLOBAL_GLINTS
    0x1df9_1ec8_1a67_8fd0, // VS_HairStrandGeometry
    0x2809_67ad_158c_ee0b, // Decoration/ped bake / frontend UI
    0x2d0c_ace6_5bc0_5bb2, // PS_HairStrandVBuffer
    0x43cf_b5b6_9105_e332, // VS_HairStrandGeometry
    0x4454_eab1_bf64_eca9, // PS_HairStrandGBuffer
    0x4f4e_c7b1_6673_362f, // PS_TAA2_SpatialUpscaleWithDithering
    0x5503_f628_fa7c_8ac4, // VS_TiledHairBlur
    0x6431_0162_4bd1_4159, // VS_HairStrandGeometry
    0x6714_207e_d48b_0464, // TL_PS_NoDir_PBR_MATERIAL_HAIR_WETNESS
    0x6992_feba_843e_3b84, // TL_PS_PBR_MATERIAL_HAIR_UNDERWATER
    0x7f99_b1cc_7ccb_0f1b, // VS_TiledHairBlur
    0x8be3_f98f_633e_3561, // TL_PS_PBR_MATERIAL_HAIR_WETNESS
    0x8e67_a3f9_884f_457d, // FTexTGDither
    0xa1f2_3b17_5607_7215, // FTexTGCxformEAlphaDither
    0xa526_d35f_b055_216b, // TL_PS_NoDir_PBR_MATERIAL_HAIR_UNDERWATER
    0xa78d_088f_a55a_a495, // Decoration/ped bake / frontend UI
    0xa944_b2f7_3276_0372, // TL_PS_NoDir_PBR_MATERIAL_HAIR
    0xae6c_164e_ea5a_a84b, // VS_HairStrandGeometry
    0xb30b_0ce5_2e51_bc0c, // PS_CopyDithering
    0xb7cf_d8dd_a91e_bb6b, // Decoration/ped bake / frontend UI
    0xc0a7_fe77_b186_2e10, // Decoration/ped bake / frontend UI
    0xcdeb_13e0_fa34_536d, // PS_MIRROR_PBR_MATERIAL_HAIR
    0xd126_bcae_5d5d_8d26, // Decoration/ped bake / frontend UI
    0xd411_1a6e_6ea4_9d91, // Decoration/ped bake / frontend UI
    0xdd98_419e_b738_db95, // PS_STUDIOSHOT_PBR_MATERIAL_HAIR_LIGHTING
    0xde80_067c_a859_ebbf, // FTexTGEAlphaDither
    0xe388_6531_5b05_0ed9, // VS_HairStrandGeometry
    0xe5a6_ec76_5799_0b89, // TL_PS_PBR_MATERIAL_HAIR
    0xf79e_8a2e_8c37_9374, // PS_HairCopy
    0xf9f3_78aa_4d48_7320, // VS_HairStrandGeometry
    0xfa45_5c8a_3c32_577b, // Decoration/ped bake / frontend UI
    0xfcee_6129_43c0_08e0, // Decoration/ped bake / frontend UI
];

/// Sorted 64-bit hashes of known heavy deferred / tiled-lighting shaders that
/// remain eligible for coarse/foveated shading even on depthless passes (unless
/// paired with a [`FORCE_1X1_HASHES`] or skinned stage).
const COARSE_SAFE_HASHES: &[u64] = &[
    0x0296_ce70_9dc0_1870, // TL_PS_PBR_MATERIAL_SHEEN_ANISOTROPY_WETNESS
    0x1d7b_3021_7b39_5cd8, // VS_TiledLighting
];

#[inline]
fn is_force_1x1_hash(hash: u64) -> bool {
    FORCE_1X1_HASHES.binary_search(&hash).is_ok()
}

/// Pre-checked at `HostPipeline` creation so the per-draw path never scans
/// shader stages, parses hex strings, or binary-searches `FORCE_1X1_HASHES`.
#[inline]
pub(crate) fn is_force_1x1_shader_hash(hash_hex: &str) -> bool {
    u64::from_str_radix(hash_hex, 16).is_ok_and(is_force_1x1_hash)
}

#[inline]
fn is_coarse_safe_hash(hash: u64) -> bool {
    COARSE_SAFE_HASHES.binary_search(&hash).is_ok()
}

/// Pre-checked at `HostPipeline` creation for known heavy deferred/tiled
/// lighting passes that may run without a bound depth target.
#[inline]
pub(crate) fn is_coarse_safe_shader_hash(hash_hex: &str) -> bool {
    u64::from_str_radix(hash_hex, 16).is_ok_and(is_coarse_safe_hash)
}

#[inline]
fn contains_bytes(haystack: &[u8], needle: &[u8]) -> bool {
    if needle.is_empty() || haystack.len() < needle.len() {
        return false;
    }
    let first = needle[0];
    let limit = haystack.len() - needle.len();
    let mut i = 0;
    while i <= limit {
        if haystack[i] == first && &haystack[i..i + needle.len()] == needle {
            return true;
        }
        i += 1;
    }
    false
}

/// Scans a shader container's embedded ASCII debug name once at `HostPipeline`
/// creation (only when `LARP_VRS` is active) to detect:
/// - `force_1x1`: hair-strand, PBR hair material, tiled hair blur, hair copy,
///   and dither passes (catches variants beyond [`FORCE_1X1_HASHES`]).
/// - `skinned`: mesh-shader and compute-skinned ped/character transform passes
///   whose vertex input layout is empty (`GraphicsState::skinned() == false`).
pub(crate) fn scan_container_hints(container: &[u8]) -> (bool, bool) {
    const FORCE_MARKERS: &[&[u8]] = &[
        b"HairStrand",
        b"MATERIAL_HAIR",
        b"TiledHair",
        b"HairCopy",
        b"Dither",
    ];
    const SKINNED_MARKERS: &[&[u8]] = &[b"PedTransform", b"TransformSkin"];
    let force_1x1 = FORCE_MARKERS.iter().any(|m| contains_bytes(container, m));
    let skinned = !force_1x1 && SKINNED_MARKERS.iter().any(|m| contains_bytes(container, m));
    (force_1x1, skinned)
}

/// Configured mode of `LARP_VRS`.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Mode {
    Off,
    Rate1x2,
    Rate2x1,
    Rate2x2,
    Foveated,
}

fn parse_mode(raw: Option<&str>) -> Mode {
    let Some(raw) = raw else {
        return Mode::Off;
    };
    match raw.trim().to_ascii_lowercase().as_str() {
        "" | "0" | "off" | "false" | "no" | "none" => Mode::Off,
        "1x2" => Mode::Rate1x2,
        "2x1" => Mode::Rate2x1,
        "2x2" => Mode::Rate2x2,
        "foveated" | "fov" | "radial" | "auto" | "1" | "on" | "true" | "yes" => Mode::Foveated,
        _ => Mode::Off,
    }
}

fn mode() -> Mode {
    static MODE: OnceLock<Mode> = OnceLock::new();
    *MODE.get_or_init(|| {
        let raw = std::env::var("LARP_VRS").ok();
        let parsed = parse_mode(raw.as_deref());
        let m = if parsed != Mode::Off {
            parsed
        } else if crate::perf_flags::vrs_foveated() {
            Mode::Foveated
        } else {
            Mode::Off
        };
        if m != Mode::Off {
            tracing::info!(mode = ?m, "D3D12 Variable Rate Shading active (LARP_VRS)");
        }
        m
    })
}

/// Fast cached check: `true` iff `LARP_VRS` is active (not `off`).
#[inline]
pub fn is_active() -> bool {
    mode() != Mode::Off
}

/// Hardware VRS capabilities queried once via `D3D12_FEATURE_D3D12_OPTIONS6`.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
struct Caps {
    tier: u32,
    tile_size: u32,
    additional_rates: bool,
}

static CAPS: OnceLock<Caps> = OnceLock::new();

fn caps(device: &ID3D12Device) -> Caps {
    *CAPS.get_or_init(|| {
        let mut opts = D3D12_FEATURE_DATA_D3D12_OPTIONS6::default();
        // SAFETY: `CheckFeatureSupport` writes `opts` of `size_of_val(&opts)` bytes.
        let ok = unsafe {
            device
                .CheckFeatureSupport(
                    D3D12_FEATURE_D3D12_OPTIONS6,
                    (&raw mut opts).cast(),
                    size_of_val(&opts) as u32,
                )
                .is_ok()
        };
        let c = if !ok {
            Caps::default()
        } else {
            let tier = match opts.VariableShadingRateTier {
                D3D12_VARIABLE_SHADING_RATE_TIER_2 => 2,
                D3D12_VARIABLE_SHADING_RATE_TIER_1 => 1,
                _ => 0,
            };
            Caps {
                tier,
                tile_size: opts.ShadingRateImageTileSize,
                additional_rates: opts.AdditionalShadingRatesSupported.as_bool(),
            }
        };
        tracing::info!(
            mode = ?mode(),
            tier = c.tier,
            tile_size = c.tile_size,
            additional_rates = c.additional_rates,
            "D3D12 VRS hardware capabilities (OPTIONS6)"
        );
        c
    })
}

/// Pure VRS decision before D3D12 emission.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
struct Decision {
    base_rate: i32,
    combiners: [i32; 2],
    use_foveated: bool,
}

impl Decision {
    const ONE_BY_ONE: Self = Self {
        base_rate: D3D12_SHADING_RATE_1X1.0,
        combiners: [
            D3D12_SHADING_RATE_COMBINER_PASSTHROUGH.0,
            D3D12_SHADING_RATE_COMBINER_PASSTHROUGH.0,
        ],
        use_foveated: false,
    };
}

fn decide(
    m: Mode,
    c: Caps,
    rt_width: u32,
    rt_height: u32,
    ps_hash: Option<u64>,
    force_full_rate: bool,
) -> Decision {
    if m == Mode::Off || c.tier == 0 || force_full_rate {
        return Decision::ONE_BY_ONE;
    }
    if rt_width < MIN_TARGET_W || rt_height < MIN_TARGET_H {
        return Decision::ONE_BY_ONE;
    }
    if ps_hash.is_some_and(is_force_1x1_hash) {
        return Decision::ONE_BY_ONE;
    }
    let passthrough = D3D12_SHADING_RATE_COMBINER_PASSTHROUGH.0;
    let override_c = D3D12_SHADING_RATE_COMBINER_OVERRIDE.0;
    let has_tier2 = c.tier >= 2 && c.tile_size >= 8;
    match m {
        Mode::Off => Decision::ONE_BY_ONE,
        Mode::Rate1x2 => Decision {
            base_rate: D3D12_SHADING_RATE_1X2.0,
            combiners: [passthrough, passthrough],
            use_foveated: false,
        },
        Mode::Rate2x1 => Decision {
            base_rate: D3D12_SHADING_RATE_2X1.0,
            combiners: [passthrough, passthrough],
            use_foveated: false,
        },
        Mode::Rate2x2 => Decision {
            base_rate: D3D12_SHADING_RATE_2X2.0,
            combiners: [passthrough, passthrough],
            use_foveated: false,
        },
        Mode::Foveated => {
            if has_tier2 {
                Decision {
                    base_rate: D3D12_SHADING_RATE_1X1.0,
                    combiners: [passthrough, override_c],
                    use_foveated: true,
                }
            } else {
                Decision {
                    base_rate: D3D12_SHADING_RATE_1X2.0,
                    combiners: [passthrough, passthrough],
                    use_foveated: false,
                }
            }
        }
    }
}

/// Fills a `tiles_w * tiles_h` `R8_UINT` Tier 2 foveated shading-rate map:
/// - Inner elliptical core (`r2 <= 0.38`, ~62% screen center): `1x1`
/// - Mid ring (`0.38 < r2 <= 0.76`): `1x2`
/// - Outer periphery & corners (`r2 > 0.76`): `2x2`
fn fill_foveated_tiles(tiles_w: usize, tiles_h: usize, out: &mut [u8]) {
    debug_assert_eq!(out.len(), tiles_w * tiles_h);
    let inv_w = 2.0f32 / (tiles_w.max(1) as f32);
    let inv_h = 2.0f32 / (tiles_h.max(1) as f32);
    let r1x1 = D3D12_SHADING_RATE_1X1.0 as u8;
    let r1x2 = D3D12_SHADING_RATE_1X2.0 as u8;
    let r2x2 = D3D12_SHADING_RATE_2X2.0 as u8;
    for y in 0..tiles_h {
        let ny = (y as f32 + 0.5) * inv_h - 1.0;
        let ny2 = ny * ny * 1.15;
        let row = &mut out[y * tiles_w..(y + 1) * tiles_w];
        for (x, cell) in row.iter_mut().enumerate() {
            let nx = (x as f32 + 0.5) * inv_w - 1.0;
            let r2 = nx * nx * 0.85 + ny2;
            *cell = if r2 <= 0.38 {
                r1x1
            } else if r2 <= 0.76 {
                r1x2
            } else {
                r2x2
            };
        }
    }
}

struct CachedImage {
    id: u32,
    resource: ID3D12Resource,
}

// SAFETY: `ID3D12Resource` is free-threaded and our foveated image is
// immutable in `D3D12_RESOURCE_STATE_SHADING_RATE_SOURCE` once built.
unsafe impl Send for CachedImage {}
// SAFETY: as above.
unsafe impl Sync for CachedImage {}

const MAX_CACHED_IMAGES: usize = 16;

struct ImageCache {
    next_id: u32,
    entries: HashMap<(u32, u32), Option<CachedImage>>,
}

static FOVEATED_CACHE: Mutex<Option<ImageCache>> = Mutex::new(None);

/// Lock-free single-slot cache of the active Tier 2 foveated image's
/// `(tiles_w, tiles_h) -> image_id`:
/// `[bits 0..16 = tw (u16), bits 16..32 = th (u16), bits 32..64 = id (u32)]`.
static FAST_FOV: AtomicU64 = AtomicU64::new(0);

#[inline]
fn lookup_fast_fov(tw: u32, th: u32) -> Option<u32> {
    if tw == 0 || th == 0 || tw > u16::MAX as u32 || th > u16::MAX as u32 {
        return None;
    }
    let packed = FAST_FOV.load(Relaxed);
    if packed == 0 {
        return None;
    }
    let key = u64::from(tw) | (u64::from(th) << 16);
    if (packed & 0xFFFF_FFFF) == key {
        let id = (packed >> 32) as u32;
        (id != 0).then_some(id)
    } else {
        None
    }
}

#[inline]
fn store_fast_fov(tw: u32, th: u32, id: u32) {
    if id != 0 && tw > 0 && th > 0 && tw <= u16::MAX as u32 && th <= u16::MAX as u32 {
        let packed = u64::from(tw) | (u64::from(th) << 16) | (u64::from(id) << 32);
        FAST_FOV.store(packed, Relaxed);
    }
}

/// Reusable one-shot upload queue/allocator/fence for building Tier 2 foveated
/// shading-rate images without creating a new `ID3D12CommandQueue` per RT size.
struct UploadCtx {
    queue: ID3D12CommandQueue,
    alloc: ID3D12CommandAllocator,
    fence: ID3D12Fence,
    next_value: u64,
}

// SAFETY: D3D12 queue/allocator/fence accessed exclusively under `UPLOAD_CTX`.
unsafe impl Send for UploadCtx {}

static UPLOAD_CTX: Mutex<Option<UploadCtx>> = Mutex::new(None);

/// Standard 16x16-tile foveated RT sizes observed across 1080p/720p/1440p/4K
/// gameplay (including `120x68` for 1920x1080 and `80x45` for 1280x720 DLSS
/// Quality); pre-built in a single batched GPU submit at device init so
/// mid-gameplay RT size changes never trigger synchronous upload hitches.
const PREWARM_TILE_SIZES: &[(u32, u32)] = &[
    (240, 135),
    (160, 90),
    (120, 68),
    (80, 45),
    (70, 40),
    (64, 64),
    (63, 39),
    (68, 68),
    (60, 34),
    (40, 23),
    (128, 128),
];

/// Builds a batch of immutable `R8_UINT` `SHADING_RATE_SOURCE` textures in a
/// single command list + single fence wait using the shared [`UPLOAD_CTX`].
fn build_foveated_batch(
    device: &ID3D12Device,
    sizes: &[(u32, u32)],
) -> Vec<((u32, u32), Option<ID3D12Resource>)> {
    if sizes.is_empty() {
        return Vec::new();
    }
    let mut ctx_guard = UPLOAD_CTX.lock().unwrap_or_else(|e| e.into_inner());
    let ctx = match ctx_guard.as_mut() {
        Some(c) => c,
        None => {
            // SAFETY: plain D3D12 direct queue, allocator, and fence creation.
            let made: windows::core::Result<UploadCtx> = unsafe {
                (|| {
                    let queue: ID3D12CommandQueue = device.CreateCommandQueue(&D3D12_COMMAND_QUEUE_DESC {
                        Type: D3D12_COMMAND_LIST_TYPE_DIRECT,
                        ..Default::default()
                    })?;
                    let alloc: ID3D12CommandAllocator =
                        device.CreateCommandAllocator(D3D12_COMMAND_LIST_TYPE_DIRECT)?;
                    let fence: ID3D12Fence = device.CreateFence(0, D3D12_FENCE_FLAG_NONE)?;
                    Ok(UploadCtx { queue, alloc, fence, next_value: 0 })
                })()
            };
            match made {
                Ok(c) => ctx_guard.insert(c),
                Err(e) => {
                    tracing::warn!(error = %e, "VRS Tier 2 upload queue creation failed");
                    return sizes.iter().map(|&sz| (sz, None)).collect();
                }
            }
        }
    };

    // SAFETY: `ctx.alloc` is idle (every prior batch waited on `ctx.fence`).
    let batch_res: windows::core::Result<Vec<((u32, u32), ID3D12Resource, u64)>> = unsafe {
        (|| {
            ctx.alloc.Reset()?;
            let list: ID3D12GraphicsCommandList =
                device.CreateCommandList(0, D3D12_COMMAND_LIST_TYPE_DIRECT, &ctx.alloc, None)?;
            let default_heap = D3D12_HEAP_PROPERTIES {
                Type: D3D12_HEAP_TYPE_DEFAULT,
                ..Default::default()
            };
            let upload_heap = D3D12_HEAP_PROPERTIES {
                Type: D3D12_HEAP_TYPE_UPLOAD,
                ..Default::default()
            };
            let mut uploads: Vec<ID3D12Resource> = Vec::with_capacity(sizes.len());
            let mut built: Vec<((u32, u32), ID3D12Resource, u64)> = Vec::with_capacity(sizes.len());
            let mut barriers: Vec<D3D12_RESOURCE_BARRIER> = Vec::with_capacity(sizes.len());
            let mut tiles: Vec<u8> = Vec::new();

            for &(tw, th) in sizes {
                let row_pitch = tw.next_multiple_of(D3D12_TEXTURE_DATA_PITCH_ALIGNMENT);
                let upload_bytes = u64::from(row_pitch) * u64::from(th);
                tiles.resize((tw as usize) * (th as usize), 0);
                fill_foveated_tiles(tw as usize, th as usize, &mut tiles);

                let tex_desc = D3D12_RESOURCE_DESC {
                    Dimension: D3D12_RESOURCE_DIMENSION_TEXTURE2D,
                    Alignment: 0,
                    Width: u64::from(tw),
                    Height: th,
                    DepthOrArraySize: 1,
                    MipLevels: 1,
                    Format: DXGI_FORMAT_R8_UINT,
                    SampleDesc: DXGI_SAMPLE_DESC { Count: 1, Quality: 0 },
                    Layout: D3D12_TEXTURE_LAYOUT_UNKNOWN,
                    Flags: D3D12_RESOURCE_FLAG_NONE,
                };
                let mut tex: Option<ID3D12Resource> = None;
                device.CreateCommittedResource(
                    &default_heap,
                    D3D12_HEAP_FLAG_NONE,
                    &tex_desc,
                    D3D12_RESOURCE_STATE_COPY_DEST,
                    None,
                    &mut tex,
                )?;
                let tex = tex.ok_or_else(windows::core::Error::empty)?;

                let upload_desc = D3D12_RESOURCE_DESC {
                    Dimension: D3D12_RESOURCE_DIMENSION_BUFFER,
                    Alignment: 0,
                    Width: upload_bytes.max(256),
                    Height: 1,
                    DepthOrArraySize: 1,
                    MipLevels: 1,
                    Format: DXGI_FORMAT_UNKNOWN,
                    SampleDesc: DXGI_SAMPLE_DESC { Count: 1, Quality: 0 },
                    Layout: D3D12_TEXTURE_LAYOUT_ROW_MAJOR,
                    Flags: D3D12_RESOURCE_FLAG_NONE,
                };
                let mut upload: Option<ID3D12Resource> = None;
                device.CreateCommittedResource(
                    &upload_heap,
                    D3D12_HEAP_FLAG_NONE,
                    &upload_desc,
                    D3D12_RESOURCE_STATE_GENERIC_READ,
                    None,
                    &mut upload,
                )?;
                let upload = upload.ok_or_else(windows::core::Error::empty)?;

                let mut mapped = std::ptr::null_mut();
                upload.Map(0, None, Some(&mut mapped))?;
                let dst_base = mapped.cast::<u8>();
                for y in 0..th as usize {
                    std::ptr::copy_nonoverlapping(
                        tiles.as_ptr().add(y * tw as usize),
                        dst_base.add(y * row_pitch as usize),
                        tw as usize,
                    );
                }
                upload.Unmap(0, None);

                let mut dst_loc = D3D12_TEXTURE_COPY_LOCATION {
                    pResource: std::mem::ManuallyDrop::new(Some(tex.clone())),
                    Type: D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX,
                    Anonymous: D3D12_TEXTURE_COPY_LOCATION_0 { SubresourceIndex: 0 },
                };
                let mut src_loc = D3D12_TEXTURE_COPY_LOCATION {
                    pResource: std::mem::ManuallyDrop::new(Some(upload.clone())),
                    Type: D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT,
                    Anonymous: D3D12_TEXTURE_COPY_LOCATION_0 {
                        PlacedFootprint: D3D12_PLACED_SUBRESOURCE_FOOTPRINT {
                            Offset: 0,
                            Footprint: D3D12_SUBRESOURCE_FOOTPRINT {
                                Format: DXGI_FORMAT_R8_UINT,
                                Width: tw,
                                Height: th,
                                Depth: 1,
                                RowPitch: row_pitch,
                            },
                        },
                    },
                };
                list.CopyTextureRegion(&dst_loc, 0, 0, 0, &src_loc, None);
                std::mem::ManuallyDrop::drop(&mut dst_loc.pResource);
                std::mem::ManuallyDrop::drop(&mut src_loc.pResource);

                barriers.push(crate::host::transition(
                    &tex,
                    D3D12_RESOURCE_STATE_COPY_DEST,
                    D3D12_RESOURCE_STATE_SHADING_RATE_SOURCE,
                ));
                crate::host::name(&tex, || format!("larp VRS foveated {tw}x{th}"));
                uploads.push(upload);
                built.push(((tw, th), tex, upload_bytes));
            }

            if !barriers.is_empty() {
                list.ResourceBarrier(&barriers);
            }
            list.Close()?;

            let cmd: ID3D12CommandList = list.cast()?;
            ctx.queue.ExecuteCommandLists(&[Some(cmd)]);
            ctx.next_value += 1;
            let signal_val = ctx.next_value;
            ctx.queue.Signal(&ctx.fence, signal_val)?;
            let event = CreateEventW(None, false, false, None)?;
            ctx.fence.SetEventOnCompletion(signal_val, event)?;
            let waited = WaitForSingleObject(event, 5000);
            let _ = CloseHandle(event);
            drop(uploads);
            if waited != WAIT_OBJECT_0 {
                return Err(windows::core::Error::from(E_FAIL));
            }
            Ok(built)
        })()
    };

    match batch_res {
        Ok(built) => built
            .into_iter()
            .map(|((tw, th), tex, upload_bytes)| {
                tracing::debug!(
                    tiles_w = tw,
                    tiles_h = th,
                    bytes = upload_bytes,
                    "VRS Tier 2 foveated shading-rate image ready"
                );
                ((tw, th), Some(tex))
            })
            .collect(),
        Err(e) => {
            tracing::warn!(
                error = %e,
                count = sizes.len(),
                "VRS Tier 2 foveated image batch creation failed; falling back to Tier 1"
            );
            sizes.iter().map(|&sz| (sz, None)).collect()
        }
    }
}

fn build_foveated_texture(device: &ID3D12Device, tw: u32, th: u32) -> Option<ID3D12Resource> {
    build_foveated_batch(device, &[(tw, th)]).into_iter().next().and_then(|(_, r)| r)
}

/// Probes `D3D12_FEATURE_D3D12_OPTIONS6` hardware capabilities and pre-builds
/// standard Tier 2 foveated shading-rate images once at device init so
/// mid-gameplay RT size changes never incur synchronous upload hitches.
pub(crate) fn prewarm(device: &ID3D12Device) {
    let m = mode();
    if m == Mode::Off {
        return;
    }
    let c = caps(device);
    if m != Mode::Foveated || c.tier < 2 || c.tile_size < 8 {
        return;
    }
    let mut guard = FOVEATED_CACHE.lock().unwrap_or_else(|e| e.into_inner());
    let cache = guard.get_or_insert_with(|| ImageCache {
        next_id: 1,
        entries: HashMap::new(),
    });
    let missing: Vec<(u32, u32)> = PREWARM_TILE_SIZES
        .iter()
        .copied()
        .filter(|k| !cache.entries.contains_key(k))
        .take(MAX_CACHED_IMAGES.saturating_sub(cache.entries.len()))
        .collect();
    if missing.is_empty() {
        return;
    }
    let built = build_foveated_batch(device, &missing);
    let mut ok = 0usize;
    for ((tw, th), res) in built {
        let entry = res.map(|resource| {
            let id = cache.next_id;
            cache.next_id = cache.next_id.saturating_add(1).max(1);
            ok += 1;
            CachedImage { id, resource }
        });
        cache.entries.insert((tw, th), entry);
    }
    if ok > 0 {
        tracing::info!(
            images = ok,
            tile_size = c.tile_size,
            "VRS Tier 2 foveated shading-rate images prewarmed at startup"
        );
    }
}

fn foveated_image_by_tiles(device: &ID3D12Device, tw: u32, th: u32) -> Option<(u32, ID3D12Resource)> {
    let key = (tw, th);
    let mut guard = FOVEATED_CACHE.lock().unwrap_or_else(|e| e.into_inner());
    let cache = guard.get_or_insert_with(|| ImageCache {
        next_id: 1,
        entries: HashMap::new(),
    });
    if let Some(existing) = cache.entries.get(&key) {
        let out = existing.as_ref().map(|c| (c.id, c.resource.clone()));
        if let Some((id, _)) = &out {
            store_fast_fov(tw, th, *id);
        }
        return out;
    }
    if cache.entries.len() >= MAX_CACHED_IMAGES {
        return None;
    }
    let id = cache.next_id;
    let built = build_foveated_texture(device, tw, th).map(|resource| {
        cache.next_id = cache.next_id.saturating_add(1).max(1);
        CachedImage { id, resource }
    });
    let out = built.as_ref().map(|c| (c.id, c.resource.clone()));
    if let Some((id, _)) = &out {
        store_fast_fov(tw, th, *id);
    }
    cache.entries.insert(key, built);
    out
}

#[inline]
fn encode_state(base_rate: i32, combiners: [i32; 2], image_id: u32) -> u64 {
    ((base_rate as u64) & 0xF)
        | (((combiners[0] as u64) & 0x7) << 4)
        | (((combiners[1] as u64) & 0x7) << 8)
        | (u64::from(image_id) << 16)
}

/// Telemetry counters: `[draws_1x1, draws_coarse_tier1, draws_foveated_tier2, state_changes]`.
static STATS: [AtomicU64; 4] = [const { AtomicU64::new(0) }; 4];

/// Per-thread VRS telemetry counter batch flushed to [`STATS`] every 64 draws
/// (and on thread exit), avoiding cross-core atomic cache-line bounces on
/// recording threads.
struct TlsStats {
    counts: [u64; 4],
    pending: u32,
}

impl TlsStats {
    const FLUSH_THRESHOLD: u32 = 64;

    const fn new() -> Self {
        Self { counts: [0; 4], pending: 0 }
    }

    #[inline]
    fn record(&mut self, bucket: usize, changed: bool) {
        self.counts[bucket] += 1;
        if changed {
            self.counts[3] += 1;
        }
        self.pending += 1;
        if self.pending >= Self::FLUSH_THRESHOLD {
            self.flush();
        }
    }

    #[inline]
    fn flush(&mut self) {
        if self.pending == 0 {
            return;
        }
        for (global, local) in STATS.iter().zip(self.counts.iter_mut()) {
            if *local != 0 {
                global.fetch_add(*local, Relaxed);
                *local = 0;
            }
        }
        self.pending = 0;
    }
}

impl Drop for TlsStats {
    fn drop(&mut self) {
        self.flush();
    }
}

/// Per-thread command-list cache used by [`apply_for_draw`] when called with a
/// raw `&ID3D12GraphicsCommandList`.
struct TlsList {
    list_raw: usize,
    list5: Option<ID3D12GraphicsCommandList5>,
    last_state: u64,
}

impl TlsList {
    const fn new() -> Self {
        Self {
            list_raw: 0,
            list5: None,
            last_state: STATE_UNSET,
        }
    }
}

thread_local! {
    static TLS_STATS: RefCell<TlsStats> = const { RefCell::new(TlsStats::new()) };
    static TLS_LIST: RefCell<TlsList> = const { RefCell::new(TlsList::new()) };
}

#[inline]
fn record_stats(bucket: usize, changed: bool) {
    TLS_STATS.with(|cell| cell.borrow_mut().record(bucket, changed));
}

/// Resets per-thread cached VRS state when beginning, resetting, or switching
/// away from a command list so the next draw re-emits its shading rate cleanly.
#[inline]
pub(crate) fn reset_list_state() {
    if !is_active() {
        return;
    }
    TLS_LIST.with(|cell| {
        let mut st = cell.borrow_mut();
        st.list_raw = 0;
        st.list5 = None;
        st.last_state = STATE_UNSET;
    });
}

struct Resolved {
    dec: Decision,
    image_id: u32,
    fetched_resource: Option<ID3D12Resource>,
    foveated_tiles: Option<(u32, u32)>,
    bucket: usize,
    wanted: u64,
}

fn resolve_for_draw(
    device: &ID3D12Device,
    m: Mode,
    c: Caps,
    rt_width: u32,
    rt_height: u32,
    force_full_rate: bool,
) -> Resolved {
    let mut dec = decide(m, c, rt_width, rt_height, None, force_full_rate);

    let mut image_id = 0u32;
    let mut fetched_resource: Option<ID3D12Resource> = None;
    let mut foveated_tiles: Option<(u32, u32)> = None;
    if dec.use_foveated {
        let tw = rt_width.max(1).div_ceil(c.tile_size).max(1);
        let th = rt_height.max(1).div_ceil(c.tile_size).max(1);
        if let Some(fast_id) = lookup_fast_fov(tw, th) {
            image_id = fast_id;
            foveated_tiles = Some((tw, th));
        } else if let Some((id, res)) = foveated_image_by_tiles(device, tw, th) {
            image_id = id;
            fetched_resource = Some(res);
            foveated_tiles = Some((tw, th));
        } else {
            dec = Decision {
                base_rate: D3D12_SHADING_RATE_1X2.0,
                combiners: [
                    D3D12_SHADING_RATE_COMBINER_PASSTHROUGH.0,
                    D3D12_SHADING_RATE_COMBINER_PASSTHROUGH.0,
                ],
                use_foveated: false,
            };
        }
    }

    let bucket = if dec.use_foveated {
        2
    } else if dec.base_rate != D3D12_SHADING_RATE_1X1.0 {
        1
    } else {
        0
    };
    let wanted = encode_state(dec.base_rate, dec.combiners, image_id);
    Resolved {
        dec,
        image_id,
        fetched_resource,
        foveated_tiles,
        bucket,
        wanted,
    }
}

fn emit_on_list5(
    device: &ID3D12Device,
    list5: &ID3D12GraphicsCommandList5,
    c: Caps,
    resolved: Resolved,
    prev: u64,
) -> Option<u64> {
    if prev == resolved.wanted {
        record_stats(resolved.bucket, false);
        return None;
    }

    let prev_image_id = (prev >> 16) as u32;
    let bind_image = if c.tier >= 2 && resolved.image_id != prev_image_id {
        if resolved.image_id == 0 {
            Some(None)
        } else {
            let res = resolved.fetched_resource.or_else(|| {
                resolved
                    .foveated_tiles
                    .and_then(|(tw, th)| foveated_image_by_tiles(device, tw, th).map(|(_, r)| r))
            });
            let Some(res) = res else {
                record_stats(resolved.bucket, false);
                return None;
            };
            Some(Some(res))
        }
    } else {
        None
    };

    let rate = D3D12_SHADING_RATE(resolved.dec.base_rate);
    let combiners = [
        D3D12_SHADING_RATE_COMBINER(resolved.dec.combiners[0]),
        D3D12_SHADING_RATE_COMBINER(resolved.dec.combiners[1]),
    ];
    let pass_combiners = c.tier >= 2 && resolved.dec.combiners != [0, 0];
    // SAFETY: `list5` is an open direct `ID3D12GraphicsCommandList5` on a
    // VRS-capable device; any bound foveated `ID3D12Resource` is immutable in
    // `D3D12_RESOURCE_STATE_SHADING_RATE_SOURCE` and kept alive in `FOVEATED_CACHE`.
    unsafe {
        list5.RSSetShadingRate(rate, pass_combiners.then_some(combiners.as_ptr()));
        if let Some(img) = bind_image {
            match img {
                Some(res) => list5.RSSetShadingRateImage(&res),
                None => list5.RSSetShadingRateImage(None),
            }
        }
    }
    record_stats(resolved.bucket, true);
    Some(resolved.wanted)
}

/// Lock-free, zero-`QueryInterface` per-list VRS application for `draw::State`.
///
/// Tracks `(HostList::id(), encoded_vrs_state)` in `state_slot` (avoiding both
/// per-list mutexes and cross-list TLS aliasing) and uses `HostList::list7`'s
/// compile-time `Deref` chain to `ID3D12GraphicsCommandList5`.
pub(crate) fn apply_for_list(
    device: &ID3D12Device,
    list: &crate::host::HostList,
    state_slot: &mut (u64, u64),
    rt_width: u32,
    rt_height: u32,
    force_full_rate: bool,
) {
    let m = mode();
    if m == Mode::Off || list.is_compute() {
        return;
    }
    let c = caps(device);
    if c.tier == 0 {
        return;
    }
    let resolved = resolve_for_draw(device, m, c, rt_width, rt_height, force_full_rate);
    let list_id = list.id();
    let prev = if state_slot.0 == list_id {
        state_slot.1
    } else {
        *state_slot = (list_id, STATE_UNSET);
        STATE_UNSET
    };
    let list5: &ID3D12GraphicsCommandList5 = &list.list7;
    if let Some(next_state) = emit_on_list5(device, list5, c, resolved, prev) {
        *state_slot = (list_id, next_state);
    }
}

/// Applies the appropriate D3D12 shading rate (and Tier 2 foveated image when
/// active) to `list` before a graphics/mesh draw, skipping emission whenever
/// the encoded state matches the command list's cached VRS state.
#[allow(dead_code)]
pub(crate) fn apply_for_draw(
    device: &ID3D12Device,
    list: &ID3D12GraphicsCommandList,
    rt_width: u32,
    rt_height: u32,
    force_full_rate: bool,
) {
    let m = mode();
    if m == Mode::Off {
        return;
    }
    let c = caps(device);
    if c.tier == 0 {
        return;
    }
    let resolved = resolve_for_draw(device, m, c, rt_width, rt_height, force_full_rate);
    let raw = list.as_raw() as usize;

    TLS_LIST.with(|cell| {
        let mut st = cell.borrow_mut();
        if st.list_raw != raw {
            let switched_live = st.list_raw != 0;
            st.list_raw = raw;
            st.list5 = list.cast::<ID3D12GraphicsCommandList5>().ok();
            st.last_state = if switched_live { STATE_UNKNOWN } else { STATE_UNSET };
        }
        let Some(list5) = st.list5.as_ref() else {
            return;
        };
        let prev = st.last_state;
        if let Some(next_state) = emit_on_list5(device, list5, c, resolved, prev) {
            st.last_state = next_state;
        }
    });
}

/// Logs per-frame VRS statistics in the 5-second frame report when active.
#[allow(dead_code)]
pub(crate) fn line(frames: f64) {
    if !is_active() || frames <= 0.0 {
        return;
    }
    let [d1x1, dcoarse, dfov, changes] =
        std::array::from_fn(|i| STATS[i].swap(0, Relaxed) as f64 / frames);
    let c = CAPS.get().copied().unwrap_or_default();
    tracing::info!(
        "VRS per frame (LARP_VRS={:?}, tier={}, tile={}): draws 1x1 {:.1}, Tier1 coarse {:.1}, Tier2 foveated {:.1}, state changes {:.1}",
        mode(),
        c.tier,
        c.tile_size,
        d1x1,
        dcoarse,
        dfov,
        changes
    );
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn force_1x1_hashes_are_strictly_sorted() {
        assert_eq!(FORCE_1X1_HASHES.len(), 39);
        for w in FORCE_1X1_HASHES.windows(2) {
            assert!(w[0] < w[1], "unsorted hash pair: {:#018x} >= {:#018x}", w[0], w[1]);
        }
        // Hair strand, PBR hair, dither, and bake exclusions all match.
        assert!(is_force_1x1_hash(0x0ce8_8770_4e52_e51d));
        assert!(is_force_1x1_hash(0xe5a6_ec76_5799_0b89));
        assert!(is_force_1x1_hash(0x4f4e_c7b1_6673_362f));
        assert!(is_force_1x1_hash(0xc0a7_fe77_b186_2e10));
        assert!(is_force_1x1_shader_hash("0ce887704e52e51d"));
        assert!(!is_force_1x1_hash(0x0296_ce70_9dc0_1870));
    }

    #[test]
    fn coarse_safe_hashes_are_strictly_sorted() {
        for w in COARSE_SAFE_HASHES.windows(2) {
            assert!(w[0] < w[1], "unsorted coarse-safe hash pair: {:#018x} >= {:#018x}", w[0], w[1]);
        }
        assert!(is_coarse_safe_shader_hash("0296ce709dc01870"));
        assert!(is_coarse_safe_shader_hash("1d7b30217b395cd8"));
        assert!(!is_coarse_safe_shader_hash("0ce887704e52e51d"));
    }

    #[test]
    fn mode_parsing_covers_all_variants() {
        assert_eq!(parse_mode(None), Mode::Off);
        assert_eq!(parse_mode(Some("")), Mode::Off);
        assert_eq!(parse_mode(Some("0")), Mode::Off);
        assert_eq!(parse_mode(Some("off")), Mode::Off);
        assert_eq!(parse_mode(Some("OFF")), Mode::Off);
        assert_eq!(parse_mode(Some("false")), Mode::Off);
        assert_eq!(parse_mode(Some("1x2")), Mode::Rate1x2);
        assert_eq!(parse_mode(Some("2x1")), Mode::Rate2x1);
        assert_eq!(parse_mode(Some("2x2")), Mode::Rate2x2);
        assert_eq!(parse_mode(Some("foveated")), Mode::Foveated);
        assert_eq!(parse_mode(Some(" FOVEATED ")), Mode::Foveated);
        assert_eq!(parse_mode(Some("auto")), Mode::Foveated);
        assert_eq!(parse_mode(Some("1")), Mode::Foveated);
        assert_eq!(parse_mode(Some("on")), Mode::Foveated);
        assert_eq!(parse_mode(Some("bogus")), Mode::Off);
    }

    #[test]
    fn container_hints_detect_hair_dither_and_mesh_skinned_characters() {
        assert_eq!(scan_container_hints(b"\x00PS_HairStrandGBuffer_ca666146_Wrapped\x00"), (true, false));
        assert_eq!(scan_container_hints(b"TL_PS_PBR_MATERIAL_HAIR_42ad1e50_Wrapped"), (true, false));
        assert_eq!(scan_container_hints(b"VS_TiledHairBlur_9394f6e4_Wrapped"), (true, false));
        assert_eq!(scan_container_hints(b"PS_HairCopy_9394f6e4_Wrapped"), (true, false));
        assert_eq!(scan_container_hints(b"PS_TAA2_SpatialUpscaleWithDithering_08f754c8"), (true, false));
        assert_eq!(scan_container_hints(b"MS_VS_PedTransformPreSkinD_b1a27fc2_Wrapped"), (false, true));
        assert_eq!(scan_container_hints(b"MSNC_VS_TransformSkinD_8d8b5e7b_Wrapped"), (false, true));
        assert_eq!(scan_container_hints(b"MS_VS_Transform_0c91b99b_Wrapped"), (false, false));
    }

    #[test]
    fn foveated_tiles_keep_center_1x1_and_corners_2x2() {
        let (tw, th) = (120usize, 68usize);
        let mut tiles = vec![0u8; tw * th];
        fill_foveated_tiles(tw, th, &mut tiles);
        assert_eq!(tiles[(th / 2) * tw + (tw / 2)], D3D12_SHADING_RATE_1X1.0 as u8);
        assert_eq!(tiles[0], D3D12_SHADING_RATE_2X2.0 as u8);
        assert_eq!(tiles[(th - 1) * tw + (tw - 1)], D3D12_SHADING_RATE_2X2.0 as u8);
        assert!(tiles.iter().any(|&v| v == D3D12_SHADING_RATE_1X2.0 as u8));
        assert!(tiles.iter().all(|&v| v == 0 || v == 1 || v == 5));
    }

    #[test]
    fn decide_protects_hair_small_targets_and_forced_draws() {
        let tier2 = Caps { tier: 2, tile_size: 16, additional_rates: true };
        let tier1 = Caps { tier: 1, tile_size: 0, additional_rates: false };

        let scene = decide(Mode::Foveated, tier2, 1920, 1080, Some(0x1234_5678_9abc_def0), false);
        assert!(scene.use_foveated);
        assert_eq!(scene.base_rate, D3D12_SHADING_RATE_1X1.0);
        assert_eq!(scene.combiners[1], D3D12_SHADING_RATE_COMBINER_OVERRIDE.0);

        let t1_fallback = decide(Mode::Foveated, tier1, 1920, 1080, None, false);
        assert!(!t1_fallback.use_foveated);
        assert_eq!(t1_fallback.base_rate, D3D12_SHADING_RATE_1X2.0);

        let r1x2 = decide(Mode::Rate1x2, tier2, 1920, 1080, None, false);
        assert!(!r1x2.use_foveated);
        assert_eq!(r1x2.base_rate, D3D12_SHADING_RATE_1X2.0);

        let r2x2 = decide(Mode::Rate2x2, tier2, 1920, 1080, None, false);
        assert!(!r2x2.use_foveated);
        assert_eq!(r2x2.base_rate, D3D12_SHADING_RATE_2X2.0);

        assert_eq!(decide(Mode::Foveated, tier2, 1920, 1080, Some(0x0ce8_8770_4e52_e51d), false), Decision::ONE_BY_ONE);
        assert_eq!(decide(Mode::Foveated, tier2, 1920, 1080, None, true), Decision::ONE_BY_ONE);
        assert_eq!(decide(Mode::Foveated, tier2, 512, 512, None, false), Decision::ONE_BY_ONE);
        assert_eq!(decide(Mode::Off, tier2, 1920, 1080, None, false), Decision::ONE_BY_ONE);
    }

    #[test]
    fn state_unset_and_unknown_encoding_invariants() {
        assert_eq!(
            encode_state(Decision::ONE_BY_ONE.base_rate, Decision::ONE_BY_ONE.combiners, 0),
            STATE_UNSET
        );
        assert_ne!(
            encode_state(D3D12_SHADING_RATE_2X2.0, [0, 1], MAX_CACHED_IMAGES as u32),
            STATE_UNKNOWN
        );
        assert_eq!((STATE_UNKNOWN >> 16) as u32, u32::MAX);
    }

    #[test]
    fn tls_stats_batch_and_flush_at_threshold() {
        TLS_STATS.with(|cell| cell.borrow_mut().flush());
        let before: [u64; 4] = std::array::from_fn(|i| STATS[i].load(Relaxed));
        for _ in 0..63 {
            record_stats(2, false);
        }
        assert_eq!(STATS[2].load(Relaxed), before[2]);
        record_stats(2, true);
        assert_eq!(STATS[2].load(Relaxed) - before[2], 64);
        assert_eq!(STATS[3].load(Relaxed) - before[3], 1);
    }
}
