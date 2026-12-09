//! Optional, reversible in-memory title draw-call tuning patches for the
//! supported retail Xbox Series build (`game_scarlett_master.exe` 1.0.2.1).
//!
//! Every patch is opt-in via `LARP_TITLE_PROFILE=off|balanced|turbo` (default
//! `off`) or individual `LARP_TITLE_*` overrides, verifies both the image's
//! BLAKE3 hash (`RETAIL_BUILD`) and the exact stock bytes' BLAKE3 hash at
//! every target RVA before writing a single byte, and applies directly in
//! memory via `larp_loader::patch` with zero extra cached image copies on disk.
//! No bytes of the title are embedded here.
//!
//! Safety guardrails (strictly enforced):
//! - `TREE_IMPOSTOR_LOD` and `SCENE_SCALE` are intentionally excluded (known
//!   boot crash triggers).
//! - `LARP_TITLE_LOD_SCALE` is floored at `0.35` (values below `0.35` are
//!   rejected).
//! - Compound-LOD coordination with `#1937`: when `LARP_LOD_SCALE` or
//!   `settings.ini` `object_detail_distance` (legacy `lod_scale`) is explicitly
//!   non-default, `LOD_SCALE_MUL_RVA` (`0x04fd_06b6`) is skipped so
//!   `g_LodScale * mul` can never drop below the `0.35` crash floor.

use anyhow::{Context, Result, ensure};

const RETAIL_BUILD: &str = "b99f876b74d4a77f03af5f878223b27bd647b5c35a79d5decd9f716504239e93";

const CSM_RES_SLOT0_RVA: u32 = 0x063d_eff8;
const CSM_RES_SLOT0_HASH: &str =
    "83cc9798b8004ad158be4e121671e61917dd62490bbbb47b45541d0330573278";

const CSM_MAX_CASCADES_RVA: u32 = 0x0097_dc50;
const CSM_MAX_CASCADES_HASH: &str =
    "a3ad956ca4db6e83a5a8c68d3beb043d28b3f3785c13f7459cde8265ad78e3bb";
const CSM_MAX_CASCADES_1_HASH: &str =
    "894ee273371abf57a5edb0512bcd37be7fbadf2716769e0484efb0be20fe0003";
const CSM_MIN_CASCADES_RVA: u32 = 0x0097_dc61;
const CSM_MIN_CASCADES_HASH: &str =
    "0de966fbd0f2501e95fae9f05e619b7fd6cf2203b9956e1410caee72a46a714a";

const CSM_DIST_HALF_RVA: u32 = 0x0097_dc91;
const CSM_DIST_HALF_HASH: &str =
    "230d94619ff3d00a05b9e8ae5a23700680268fa87e4570fdd8f817f0a1c3db4c";

const LOD_SCALE_MUL_RVA: u32 = 0x04fd_06b6;
const LOD_SCALE_MUL_HASH: &str =
    "9e364ccd88fbab0888a43cafab51dd444cc5213c2b52994fc66506df43f02f68";

const RDATA_0_75F_RVA: u32 = 0x0615_9cc4;
const RDATA_0_50F_RVA: u32 = 0x05fc_6edc;
const RDATA_0_35F_RVA: u32 = 0x0615_a298;
const RDATA_0_25F_RVA: u32 = 0x0615_abc8;
const RDATA_0_125F_RVA: u32 = 0x0616_6858;

const GRASS_CAP_RVA: u32 = 0x025d_b630;
const GRASS_CAP_HASH: &str =
    "60436fb986e159b67cbd052a15a115c7bf9db04cf3743beac3853686e48649ed";

const NO_SCREEN_SHADOWS_RVA: u32 = 0x00f6_6a80;
const NO_SCREEN_SHADOWS_HASH: &str =
    "760cf4dd5499e0c4d494557028afff0ef12814ae8950b0cdfe2b5087a3eeb817";

const PARABOLOID_CAP_RVA: u32 = 0x055b_bfc0;
const PARABOLOID_CAP_HASH: &str =
    "11f24224a9aa42625a5a1a66ae140ae1d94aef7c0e30c21a14c3c50845f05a32";
const PARABOLOID_HERO_CAP_RVA: u32 = 0x0010_b9f0;
const PARABOLOID_HERO_CAP_HASH: &str =
    "a9543324c7ebd3a0ce5ddf117a7a44e4a3916677451f057c87854d6d8efbff3b";
const PARABOLOID_RES_RVA: u32 = 0x05ed_7be1;
const PARABOLOID_RES_HASH: &str =
    "619034157811ba6deb38f50a5087e74464c70a2917aff6346c7dff02e25a55af";

/// Reduced-rate (`1/2` or `1/4`) paraboloid shadow refresh routed into a 32B
/// `0xCC` `.text` cave (`0x055F_FD08`, 2,632 B past `hooks::SETTINGS_CAVE`).
const PARABOLOID_CADENCE_CALL_RVA: u32 = 0x0151_8488;
const PARABOLOID_CADENCE_CALL_HASH: &str =
    "e45b9ce338b6f48a72c618fb377a46e67e47e9c25ae28b536a4192df1cd0a5e1";
const PARABOLOID_CADENCE_TARGET_RVA: u32 = 0x0076_4870;
const PARABOLOID_CADENCE_CAVE_RVA: u32 = 0x055f_fd08;
const PARABOLOID_CADENCE_CAVE_HASH: &str =
    "c38d8bbe1254645aebdb157d1c245a38426753df59adf6143bea4e65db6fd30d";
const PARABOLOID_CADENCE_CAVE_LEN: usize = 32;
const PARABOLOID_FRAME_PARITY_RVA: u32 = 0x0852_7a90;

const NO_MIRROR_RVA: u32 = 0x0507_0890;
const NO_MIRROR_HASH: &str =
    "9925bc9d89cd418b8afa7decb758e146f8b2e5ee4c4daa636ef6a9bb8e16842b";

const POP_PED_CLAMP_RVA: u32 = 0x0513_f348;
const POP_PED_CLAMP_HASH: &str =
    "9d7bf208ae4e3bce87c89743d7a1ded0d010f087310a445579fbf66f044a8fc5";
const POP_VEH_CLAMP_RVA: u32 = 0x04f5_66b8;
const POP_VEH_CLAMP_HASH: &str =
    "f5e449cf6956ca6b845dc9d0fd8165bec98578d81d2d7b7bff3345020d3f1c9e";

const NO_PTFX_RENDER_RVA: u32 = 0x04ad_b330;
const NO_PTFX_RENDER_HASH: &str =
    "4176f61951cf64cebbf6756e9b37d4c067973a73dc71ac71249496d2997af2a1";
const NO_PTFX_PRERENDER_RVA: u32 = 0x015d_e0e0;
const NO_PTFX_PRERENDER_HASH: &str =
    "ebab5f25c0e4ebd7a936a6e49b871f6f1a2a69f61e1960057f5fc61087590deb";

const NO_TESS_RVA: u32 = 0x01a6_60cb;
const NO_TESS_HASH: &str =
    "04d0bcdfc7f829548e437b39a0b3b377cf3406e3a1b2b0dac2861dbb9fd14fd4";

const ANIM_LOD_1_RVA: u32 = 0x0260_1aef;
const ANIM_LOD_1_HASH: &str =
    "cc2c1912614e1be0e884d043fc8522c7d864da460b1df79e2ceb4f62f15caa2d";
const ANIM_LOD_2_RVA: u32 = 0x0260_25c2;
const ANIM_LOD_2_HASH: &str =
    "b055664fc317df4d3b6846b39edee7358eba21b3e2741e9831dce7a4428abb4e";
const ANIM_LOD_3_RVA: u32 = 0x0260_2a76;
const ANIM_LOD_3_HASH: &str =
    "98625298ab0796cc5aca9fc1cf1bbb54030b5f2f1f07585f27a86742b87d9358";
const ANIM_LOD_4_RVA: u32 = 0x0329_b109;
const ANIM_LOD_4_HASH: &str =
    "df4a9545ceba18071ea50982e350ca7828a845d5b93f46150cf72b078579aca2";
const ANIM_PED_CAP_RVA: u32 = 0x0329_b111;
const ANIM_PED_CAP_HASH: &str =
    "c46eb7e4543af18606abea188720350a922268e635fb1c3966cf66132a5fa76d";

const NO_ENVMAP_1_RVA: u32 = 0x032b_1471;
const NO_ENVMAP_1_HASH: &str =
    "3b6f3302896e15bc755a0375bb6cc5319a64df63512f7c39e9bcef7e14fb83da";
const NO_ENVMAP_2_RVA: u32 = 0x032b_1c7e;
const NO_ENVMAP_2_HASH: &str =
    "89e064e992fbbe46508aba5472e1bedcb5115d64de2b8b6255d86b5e5286d62d";

const NO_DECALS_GBUF_RVA: u32 = 0x039d_9c25;
const NO_DECALS_GBUF_HASH: &str =
    "0b36c19a4999aa8dc72511bf2146abaac0b5db7058a3f8ec4d9aa6e304f6608e";
const NO_DECALS_CS_1_RVA: u32 = 0x039e_63b9;
const NO_DECALS_CS_1_HASH: &str =
    "c23fa3994e4db0eafd13232f6b8abc5d70a78f1cf2417a22d65566958fb4da15";
const NO_DECALS_CS_2_RVA: u32 = 0x039e_4549;
const NO_DECALS_CS_2_HASH: &str =
    "c1b9bc24621b1ef83128ca1be2b3e9cebb8de10f18e3d0fc4100260d633735d9";
const NO_DECALS_CS_3_RVA: u32 = 0x039e_481f;
const NO_DECALS_CS_3_HASH: &str =
    "bd503cf9f7d114e689ddfc31b9461a1b20bf3fdc63b1a988fc0acaac022d0497";
const NO_DECALS_CS_4_RVA: u32 = 0x039e_4b77;
const NO_DECALS_CS_4_HASH: &str =
    "a2c83b3aa1a77bc714bf2e8462e8ae4ce70940457478a4167e7402624e328202";
const NO_DECALS_CS_5_RVA: u32 = 0x039e_6fed;
const NO_DECALS_CS_5_HASH: &str =
    "ce07b613422d535d098aaf4042356a1edef33ac6900b3d9b3e0d9326266eabc1";
const NO_DECALS_CS_6_RVA: u32 = 0x039e_6ff6;
const NO_DECALS_CS_6_HASH: &str =
    "ec36461147fc10144322cbba1b281f7c610b08c03e14314b7c8757092ea69c71";

const NO_CORONAS_RVA: u32 = 0x0146_c491;
const NO_CORONAS_HASH: &str =
    "f117cef2d91a585d43fe2bb4c3cf8ec65e0efce67b24a3cc21f43202de14cca1";

const NO_LOD_LIGHTS_1_RVA: u32 = 0x035d_2a30;
const NO_LOD_LIGHTS_1_HASH: &str =
    "9925bc9d89cd418b8afa7decb758e146f8b2e5ee4c4daa636ef6a9bb8e16842b";
const NO_LOD_LIGHTS_2_RVA: u32 = 0x035c_4cc1;
const NO_LOD_LIGHTS_2_HASH: &str =
    "208b9313306bee0b7578daaf8920cf7c2e65adeecbe79a7dc3b113efef551cb1";

/// `xor eax, eax; ret; nop * 5` (8 bytes).
const RETURN_ZERO_8: [u8; 8] = [0x31, 0xc0, 0xc3, 0x90, 0x90, 0x90, 0x90, 0x90];

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Profile {
    Off,
    Balanced,
    Turbo,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum CsmDistScale {
    Scale50,
    Scale25,
}

impl CsmDistScale {
    fn label(self) -> &'static str {
        match self {
            Self::Scale50 => "0.50",
            Self::Scale25 => "0.25",
        }
    }

    fn target_rva(self) -> u32 {
        match self {
            Self::Scale50 => RDATA_0_50F_RVA,
            Self::Scale25 => RDATA_0_25F_RVA,
        }
    }

    fn expected_float_bytes(self) -> [u8; 4] {
        match self {
            Self::Scale50 => 0.50_f32.to_le_bytes(),
            Self::Scale25 => 0.25_f32.to_le_bytes(),
        }
    }

    fn encoded_insn(self) -> [u8; 8] {
        encode_rip_float(CSM_DIST_HALF_RVA, [0xc5, 0xfa, 0x10, 0x35], self.target_rva())
    }
}

/// Verified `.rdata` scalar multiplier presets.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum ScalePreset {
    Scale75,
    Scale50,
    Scale35,
    Scale25,
    Scale125,
}

impl ScalePreset {
    fn label(self) -> &'static str {
        match self {
            Self::Scale75 => "0.75",
            Self::Scale50 => "0.50",
            Self::Scale35 => "0.35",
            Self::Scale25 => "0.25",
            Self::Scale125 => "0.125",
        }
    }

    fn target_rva(self) -> u32 {
        match self {
            Self::Scale75 => RDATA_0_75F_RVA,
            Self::Scale50 => RDATA_0_50F_RVA,
            Self::Scale35 => RDATA_0_35F_RVA,
            Self::Scale25 => RDATA_0_25F_RVA,
            Self::Scale125 => RDATA_0_125F_RVA,
        }
    }

    fn expected_float_bytes(self) -> [u8; 4] {
        match self {
            Self::Scale75 => 0.75_f32.to_le_bytes(),
            Self::Scale50 => 0.50_f32.to_le_bytes(),
            Self::Scale35 => 0.35_f32.to_le_bytes(),
            Self::Scale25 => 0.25_f32.to_le_bytes(),
            Self::Scale125 => 0.125_f32.to_le_bytes(),
        }
    }
}

fn encode_rip_float(insn_rva: u32, prefix: [u8; 4], target_rva: u32) -> [u8; 8] {
    let next_rip = insn_rva + 8;
    let disp = (i64::from(target_rva) - i64::from(next_rip)) as i32;
    let d = disp.to_le_bytes();
    [prefix[0], prefix[1], prefix[2], prefix[3], d[0], d[1], d[2], d[3]]
}

fn encode_paraboloid_cadence_call() -> [u8; 5] {
    let rel = (i64::from(PARABOLOID_CADENCE_CAVE_RVA)
        - (i64::from(PARABOLOID_CADENCE_CALL_RVA) + 5)) as i32;
    let mut out = [0xe8, 0, 0, 0, 0];
    out[1..5].copy_from_slice(&rel.to_le_bytes());
    out
}

fn encode_paraboloid_cadence_cave(cadence: u32) -> [u8; PARABOLOID_CADENCE_CAVE_LEN] {
    let mut cave = [0xccu8; PARABOLOID_CADENCE_CAVE_LEN];
    // 0..7: test byte ptr [rip + disp32], (cadence - 1)
    let parity_disp = (i64::from(PARABOLOID_FRAME_PARITY_RVA)
        - (i64::from(PARABOLOID_CADENCE_CAVE_RVA) + 7)) as i32;
    let mask = cadence.saturating_sub(1) as u8;
    cave[0] = 0xf6;
    cave[1] = 0x05;
    cave[2..6].copy_from_slice(&parity_disp.to_le_bytes());
    cave[6] = mask;
    // 7..9: jz +6  (aligned frame -> tail-jump to stock paraboloid refresh)
    cave[7] = 0x74;
    cave[8] = 0x06;
    // 9..15: mov eax, 1; ret  (skipped frame -> built-in pause/freeze early-out)
    cave[9..15].copy_from_slice(&[0xb8, 0x01, 0x00, 0x00, 0x00, 0xc3]);
    // 15..20: jmp rel32 stock target
    let target_rel = (i64::from(PARABOLOID_CADENCE_TARGET_RVA)
        - (i64::from(PARABOLOID_CADENCE_CAVE_RVA) + 20)) as i32;
    cave[15] = 0xe9;
    cave[16..20].copy_from_slice(&target_rel.to_le_bytes());
    cave
}

#[derive(Debug, Default, Clone, PartialEq, Eq)]
struct TitleTune {
    csm_res: Option<u32>,
    csm_max_cascades: Option<u32>,
    csm_dist: Option<CsmDistScale>,
    paraboloid_res: Option<u32>,
    paraboloid_cap: Option<u32>,
    paraboloid_cadence: Option<u32>,
    lod_scale: Option<ScalePreset>,
    pop_scale: Option<ScalePreset>,
    anim_lod_scale: Option<ScalePreset>,
    no_envmap_update: bool,
    no_screen_shadows: bool,
    no_mirror: bool,
    no_decals: bool,
    no_ptfx: bool,
    no_coronas: bool,
    no_lod_lights: bool,
    no_tess: bool,
    grass_cap: Option<u32>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
struct PatchOp {
    rva: u32,
    stock_hash: &'static str,
    write: Vec<u8>,
    verify_const: Option<(u32, [u8; 4])>,
    description: String,
}

impl TitleTune {
    fn from_profile(profile: Profile) -> Self {
        match profile {
            Profile::Off => Self::default(),
            Profile::Balanced => Self {
                csm_res: Some(512),
                csm_max_cascades: Some(2),
                csm_dist: Some(CsmDistScale::Scale50),
                paraboloid_res: Some(128),
                paraboloid_cap: Some(1),
                paraboloid_cadence: Some(2),
                lod_scale: Some(ScalePreset::Scale50),
                pop_scale: Some(ScalePreset::Scale35),
                anim_lod_scale: Some(ScalePreset::Scale25),
                no_envmap_update: true,
                no_screen_shadows: false,
                no_mirror: true,
                no_decals: false,
                no_ptfx: false,
                no_coronas: false,
                no_lod_lights: false,
                no_tess: true,
                grass_cap: None,
            },
            Profile::Turbo => Self {
                csm_res: Some(512),
                csm_max_cascades: Some(1),
                csm_dist: Some(CsmDistScale::Scale25),
                paraboloid_res: Some(128),
                paraboloid_cap: Some(1),
                paraboloid_cadence: Some(4),
                lod_scale: Some(ScalePreset::Scale35),
                pop_scale: Some(ScalePreset::Scale125),
                anim_lod_scale: Some(ScalePreset::Scale125),
                no_envmap_update: true,
                no_screen_shadows: true,
                no_mirror: true,
                no_decals: true,
                no_ptfx: true,
                no_coronas: true,
                no_lod_lights: true,
                no_tess: true,
                grass_cap: Some(0),
            },
        }
    }

    fn is_empty(&self) -> bool {
        self == &Self::default()
    }

    fn from_env() -> (Self, Profile) {
        let (tune, profile, warnings) = Self::from_lookup(|k| std::env::var(k).ok());
        for w in warnings {
            tracing::warn!("title tune: {w}");
        }
        (tune, profile)
    }

    fn from_lookup(mut get: impl FnMut(&str) -> Option<String>) -> (Self, Profile, Vec<String>) {
        let mut warnings = Vec::new();
        let profile = match parse_profile(get("LARP_TITLE_PROFILE").as_deref()) {
            Ok(p) => p,
            Err(w) => {
                warnings.push(w);
                Profile::Off
            }
        };
        let mut tune = Self::from_profile(profile);

        apply_opt(
            &mut warnings,
            parse_csm_res(get("LARP_TITLE_CSM_RES").as_deref()),
            &mut tune.csm_res,
        );
        apply_opt(
            &mut warnings,
            parse_max_cascades(get("LARP_TITLE_MAX_CASCADES").as_deref()),
            &mut tune.csm_max_cascades,
        );
        apply_opt(
            &mut warnings,
            parse_csm_dist(get("LARP_TITLE_CSM_DIST").as_deref()),
            &mut tune.csm_dist,
        );
        apply_opt(
            &mut warnings,
            parse_paraboloid_res(get("LARP_TITLE_PARABOLOID_RES").as_deref()),
            &mut tune.paraboloid_res,
        );
        apply_opt(
            &mut warnings,
            parse_paraboloid_cap(get("LARP_TITLE_PARABOLOID_CAP").as_deref()),
            &mut tune.paraboloid_cap,
        );
        apply_opt(
            &mut warnings,
            parse_paraboloid_cadence(get("LARP_TITLE_PARABOLOID_CADENCE").as_deref()),
            &mut tune.paraboloid_cadence,
        );
        apply_opt(
            &mut warnings,
            parse_lod_scale(get("LARP_TITLE_LOD_SCALE").as_deref()),
            &mut tune.lod_scale,
        );
        apply_opt(
            &mut warnings,
            parse_scale_preset(get("LARP_TITLE_POP_SCALE").as_deref(), "LARP_TITLE_POP_SCALE", true),
            &mut tune.pop_scale,
        );
        apply_opt(
            &mut warnings,
            parse_scale_preset(
                get("LARP_TITLE_ANIM_LOD_SCALE").as_deref(),
                "LARP_TITLE_ANIM_LOD_SCALE",
                true,
            ),
            &mut tune.anim_lod_scale,
        );
        apply_opt(
            &mut warnings,
            parse_grass_cap(get("LARP_TITLE_GRASS_CAP").as_deref()),
            &mut tune.grass_cap,
        );

        apply_bool(
            &mut warnings,
            parse_bool(get("LARP_TITLE_NO_ENVMAP_UPDATE").as_deref(), "LARP_TITLE_NO_ENVMAP_UPDATE"),
            &mut tune.no_envmap_update,
        );
        apply_bool(
            &mut warnings,
            parse_bool(get("LARP_TITLE_NO_SCREEN_SHADOWS").as_deref(), "LARP_TITLE_NO_SCREEN_SHADOWS"),
            &mut tune.no_screen_shadows,
        );
        apply_bool(
            &mut warnings,
            parse_bool(get("LARP_TITLE_NO_MIRROR").as_deref(), "LARP_TITLE_NO_MIRROR"),
            &mut tune.no_mirror,
        );
        apply_bool(
            &mut warnings,
            parse_bool(get("LARP_TITLE_NO_DECALS").as_deref(), "LARP_TITLE_NO_DECALS"),
            &mut tune.no_decals,
        );
        apply_bool(
            &mut warnings,
            parse_bool(get("LARP_TITLE_NO_PTFX").as_deref(), "LARP_TITLE_NO_PTFX"),
            &mut tune.no_ptfx,
        );
        apply_bool(
            &mut warnings,
            parse_bool(get("LARP_TITLE_NO_CORONAS").as_deref(), "LARP_TITLE_NO_CORONAS"),
            &mut tune.no_coronas,
        );
        apply_bool(
            &mut warnings,
            parse_bool(get("LARP_TITLE_NO_LOD_LIGHTS").as_deref(), "LARP_TITLE_NO_LOD_LIGHTS"),
            &mut tune.no_lod_lights,
        );
        apply_bool(
            &mut warnings,
            parse_bool(get("LARP_TITLE_NO_TESS").as_deref(), "LARP_TITLE_NO_TESS"),
            &mut tune.no_tess,
        );

        (tune, profile, warnings)
    }

    /// Guardrail coordinating with `#1937` (`g_LodScale` hold at `+0x0A15_E200`):
    /// if `LARP_LOD_SCALE` or `settings.ini` `object_detail_distance` is
    /// explicitly non-default, clears `lod_scale` so `LOD_SCALE_MUL_RVA`
    /// (`0x04fd_06b6`) is skipped and `g_LodScale * mul` can never drop below
    /// the `0.35` crash floor. Returns the skipped scale preset when cleared.
    fn apply_external_lod_guard(&mut self, external_override: Option<&str>) -> Option<ScalePreset> {
        let source = external_override?;
        let skipped = self.lod_scale.take()?;
        tracing::warn!(
            title_tune_lod = skipped.label(),
            override_source = source,
            rva = format_args!("{LOD_SCALE_MUL_RVA:#x}"),
            "title tune: skipping LOD_SCALE_MUL_RVA patch because {source} is active \
             (prevents compounding with #1937 g_LodScale below the 0.35 crash floor)"
        );
        Some(skipped)
    }

    fn build_ops(&self) -> Vec<PatchOp> {
        let mut ops = Vec::new();

        if let Some(res) = self.csm_res {
            ops.push(PatchOp {
                rva: CSM_RES_SLOT0_RVA,
                stock_hash: CSM_RES_SLOT0_HASH,
                write: res.to_le_bytes().to_vec(),
                verify_const: None,
                description: format!("CSM slot-0 resolution {res} (stock 1536)"),
            });
        }
        if let Some(n) = self.csm_max_cascades {
            let mut code = vec![0xb9];
            code.extend_from_slice(&n.to_le_bytes());
            if n == 1 {
                code.extend_from_slice(&[0x90; 6]);
                ops.push(PatchOp {
                    rva: CSM_MAX_CASCADES_RVA,
                    stock_hash: CSM_MAX_CASCADES_1_HASH,
                    write: code,
                    verify_const: None,
                    description: "CSM capped at 1 cascade (stock max 4)".to_owned(),
                });
                let mut min = vec![0xb9, 0x01, 0x00, 0x00, 0x00];
                min.extend_from_slice(&[0x90; 12]);
                ops.push(PatchOp {
                    rva: CSM_MIN_CASCADES_RVA,
                    stock_hash: CSM_MIN_CASCADES_HASH,
                    write: min,
                    verify_const: None,
                    description: "CSM minimum clamp 1 (stock min 2)".to_owned(),
                });
            } else {
                ops.push(PatchOp {
                    rva: CSM_MAX_CASCADES_RVA,
                    stock_hash: CSM_MAX_CASCADES_HASH,
                    write: code,
                    verify_const: None,
                    description: format!("CSM capped at {n} cascades (stock max 4)"),
                });
            }
        }
        if let Some(scale) = self.csm_dist {
            ops.push(PatchOp {
                rva: CSM_DIST_HALF_RVA,
                stock_hash: CSM_DIST_HALF_HASH,
                write: scale.encoded_insn().to_vec(),
                verify_const: Some((scale.target_rva(), scale.expected_float_bytes())),
                description: format!("CSM cascade distance scale {} (stock 1.0)", scale.label()),
            });
        }
        if let Some(res) = self.paraboloid_res {
            let mut write = Vec::with_capacity(43);
            write.push(0xb8);
            write.extend_from_slice(&res.to_le_bytes());
            write.extend_from_slice(&[0x31, 0xc9, 0xeb, 0x22]);
            write.resize(43, 0x90);
            ops.push(PatchOp {
                rva: PARABOLOID_RES_RVA,
                stock_hash: PARABOLOID_RES_HASH,
                write,
                verify_const: None,
                description: format!("paraboloid shadow base resolution {res}"),
            });
        }
        if let Some(cap) = self.paraboloid_cap {
            // Keep at least 1 tier-2 hero/interior slot so interior cell shadows remain intact.
            let hero_cap: u8 = 1;
            ops.push(PatchOp {
                rva: PARABOLOID_CAP_RVA,
                stock_hash: PARABOLOID_CAP_HASH,
                write: vec![0xb8, cap as u8, 0x00, 0x00, 0x00, 0xc3, 0x90, 0x90],
                verify_const: None,
                description: format!("paraboloid shadow light budget capped at {cap}"),
            });
            ops.push(PatchOp {
                rva: PARABOLOID_HERO_CAP_RVA,
                stock_hash: PARABOLOID_HERO_CAP_HASH,
                write: vec![0xb8, hero_cap, 0x00, 0x00, 0x00, 0xc3, 0x90, 0x90],
                verify_const: None,
                description: format!("tier-2 hero paraboloid shadow cap {hero_cap} (stock 10)"),
            });
        }
        if let Some(cadence) = self.paraboloid_cadence {
            ops.push(PatchOp {
                rva: PARABOLOID_CADENCE_CAVE_RVA,
                stock_hash: PARABOLOID_CADENCE_CAVE_HASH,
                write: encode_paraboloid_cadence_cave(cadence).to_vec(),
                verify_const: None,
                description: format!("paraboloid shadow cadence 1/{cadence} .text cave"),
            });
            ops.push(PatchOp {
                rva: PARABOLOID_CADENCE_CALL_RVA,
                stock_hash: PARABOLOID_CADENCE_CALL_HASH,
                write: encode_paraboloid_cadence_call().to_vec(),
                verify_const: None,
                description: format!("paraboloid shadow cadence 1/{cadence} call hook"),
            });
        }
        if let Some(scale) = self.lod_scale {
            // Hard safety guardrail: never allow LOD_SCALE < 0.35.
            let safe = match scale {
                ScalePreset::Scale75 | ScalePreset::Scale50 | ScalePreset::Scale35 => scale,
                ScalePreset::Scale25 | ScalePreset::Scale125 => ScalePreset::Scale35,
            };
            ops.push(PatchOp {
                rva: LOD_SCALE_MUL_RVA,
                stock_hash: LOD_SCALE_MUL_HASH,
                write: encode_rip_float(LOD_SCALE_MUL_RVA, [0xc5, 0xf2, 0x59, 0x0d], safe.target_rva())
                    .to_vec(),
                verify_const: Some((safe.target_rva(), safe.expected_float_bytes())),
                description: format!("world/entity LOD distance scale {} (stock 1.0)", safe.label()),
            });
        }
        if let Some(scale) = self.pop_scale {
            let target_rva = scale.target_rva();
            let expected = scale.expected_float_bytes();
            let label = scale.label();
            ops.push(PatchOp {
                rva: POP_PED_CLAMP_RVA,
                stock_hash: POP_PED_CLAMP_HASH,
                write: encode_rip_float(POP_PED_CLAMP_RVA, [0xc5, 0xfa, 0x5d, 0x05], target_rva)
                    .to_vec(),
                verify_const: Some((target_rva, expected)),
                description: format!("ambient ped density cap {label} (stock 1.0)"),
            });
            ops.push(PatchOp {
                rva: POP_VEH_CLAMP_RVA,
                stock_hash: POP_VEH_CLAMP_HASH,
                write: encode_rip_float(POP_VEH_CLAMP_RVA, [0xc5, 0xfa, 0x5d, 0x05], target_rva)
                    .to_vec(),
                verify_const: Some((target_rva, expected)),
                description: format!("ambient vehicle density cap {label} (stock 1.0)"),
            });
        }
        if let Some(scale) = self.anim_lod_scale {
            let target_rva = scale.target_rva();
            let expected = scale.expected_float_bytes();
            let label = scale.label();
            for (rva, stock_hash, prefix, what) in [
                (ANIM_LOD_1_RVA, ANIM_LOD_1_HASH, [0xc5, 0x7a, 0x10, 0x05], "anim LOD scalar 1"),
                (ANIM_LOD_2_RVA, ANIM_LOD_2_HASH, [0xc5, 0xfa, 0x10, 0x3d], "anim LOD scalar 2"),
                (ANIM_LOD_3_RVA, ANIM_LOD_3_HASH, [0xc5, 0xfa, 0x10, 0x3d], "anim LOD scalar 3"),
                (ANIM_LOD_4_RVA, ANIM_LOD_4_HASH, [0xc5, 0xfa, 0x10, 0x35], "ped anim LOD scalar"),
                (
                    ANIM_PED_CAP_RVA,
                    ANIM_PED_CAP_HASH,
                    [0xc5, 0xfa, 0x10, 0x3d],
                    "ped hi-LOD count budget",
                ),
            ] {
                ops.push(PatchOp {
                    rva,
                    stock_hash,
                    write: encode_rip_float(rva, prefix, target_rva).to_vec(),
                    verify_const: Some((target_rva, expected)),
                    description: format!("{what} {label} (stock 1.0)"),
                });
            }
        }
        if self.no_envmap_update {
            let mov_eax_1 = vec![0xb8, 0x01, 0x00, 0x00, 0x00];
            ops.push(PatchOp {
                rva: NO_ENVMAP_1_RVA,
                stock_hash: NO_ENVMAP_1_HASH,
                write: mov_eax_1.clone(),
                verify_const: None,
                description: "envmap face refresh 1 off (sky cubemap intact)".to_owned(),
            });
            ops.push(PatchOp {
                rva: NO_ENVMAP_2_RVA,
                stock_hash: NO_ENVMAP_2_HASH,
                write: mov_eax_1,
                verify_const: None,
                description: "envmap face refresh 2 off (sky cubemap intact)".to_owned(),
            });
        }
        if self.no_screen_shadows {
            ops.push(PatchOp {
                rva: NO_SCREEN_SHADOWS_RVA,
                stock_hash: NO_SCREEN_SHADOWS_HASH,
                write: vec![0xc3],
                verify_const: None,
                description: "screen-space contact shadows off".to_owned(),
            });
        }
        if self.no_mirror {
            ops.push(PatchOp {
                rva: NO_MIRROR_RVA,
                stock_hash: NO_MIRROR_HASH,
                write: vec![0x31, 0xc0, 0xc3, 0x90],
                verify_const: None,
                description: "mirror portal pass off".to_owned(),
            });
        }
        if self.no_decals {
            for (rva, stock_hash, write, what) in [
                (NO_DECALS_GBUF_RVA, NO_DECALS_GBUF_HASH, vec![0xeb, 0x09], "GBuffer decals off"),
                (
                    NO_DECALS_CS_1_RVA,
                    NO_DECALS_CS_1_HASH,
                    vec![0xe9, 0xfc, 0x0b, 0x00, 0x00, 0x90],
                    "compute decals pass 1 off",
                ),
                (
                    NO_DECALS_CS_2_RVA,
                    NO_DECALS_CS_2_HASH,
                    vec![0xe9, 0xc1, 0x02, 0x00, 0x00, 0x90],
                    "compute decals pass 2a off",
                ),
                (
                    NO_DECALS_CS_3_RVA,
                    NO_DECALS_CS_3_HASH,
                    vec![0xe9, 0x4c, 0x03, 0x00, 0x00, 0x90],
                    "compute decals pass 2b off",
                ),
                (
                    NO_DECALS_CS_4_RVA,
                    NO_DECALS_CS_4_HASH,
                    vec![0xe9, 0xc1, 0x01, 0x00, 0x00, 0x90],
                    "compute decals pass 2c off",
                ),
                (NO_DECALS_CS_5_RVA, NO_DECALS_CS_5_HASH, vec![0x90, 0x90], "compute decals pass 3a off"),
                (NO_DECALS_CS_6_RVA, NO_DECALS_CS_6_HASH, vec![0x90, 0x90], "compute decals pass 3b off"),
            ] {
                ops.push(PatchOp {
                    rva,
                    stock_hash,
                    write,
                    verify_const: None,
                    description: what.to_owned(),
                });
            }
        }
        if self.no_ptfx {
            ops.push(PatchOp {
                rva: NO_PTFX_RENDER_RVA,
                stock_hash: NO_PTFX_RENDER_HASH,
                write: RETURN_ZERO_8.to_vec(),
                verify_const: None,
                description: "particle effects render cull off".to_owned(),
            });
            ops.push(PatchOp {
                rva: NO_PTFX_PRERENDER_RVA,
                stock_hash: NO_PTFX_PRERENDER_HASH,
                write: RETURN_ZERO_8.to_vec(),
                verify_const: None,
                description: "particle effects prerender pass off".to_owned(),
            });
        }
        if self.no_coronas {
            ops.push(PatchOp {
                rva: NO_CORONAS_RVA,
                stock_hash: NO_CORONAS_HASH,
                write: vec![0xe9, 0x94, 0x0f, 0x00, 0x00, 0x90],
                verify_const: None,
                description: "corona pass skip".to_owned(),
            });
        }
        if self.no_lod_lights {
            ops.push(PatchOp {
                rva: NO_LOD_LIGHTS_1_RVA,
                stock_hash: NO_LOD_LIGHTS_1_HASH,
                write: vec![0x31, 0xc0, 0xc3, 0x90],
                verify_const: None,
                description: "LOD lights gate off".to_owned(),
            });
            ops.push(PatchOp {
                rva: NO_LOD_LIGHTS_2_RVA,
                stock_hash: NO_LOD_LIGHTS_2_HASH,
                write: vec![0xe9, 0xc5, 0x06, 0x00, 0x00, 0x90],
                verify_const: None,
                description: "LOD lights emitter loop off".to_owned(),
            });
        }
        if self.no_tess {
            ops.push(PatchOp {
                rva: NO_TESS_RVA,
                stock_hash: NO_TESS_HASH,
                write: vec![0x90; 5],
                verify_const: None,
                description: "hardware tessellation off".to_owned(),
            });
        }
        if let Some(cap) = self.grass_cap {
            let (write, description) = match cap {
                0 => (
                    vec![0x31, 0xc0, 0xc3, 0x90, 0x90, 0x90],
                    "grass procedural instance cap 0 (stock 128)".to_owned(),
                ),
                _ => (
                    vec![0xb8, 0x10, 0x00, 0x00, 0x00, 0xc3],
                    "grass procedural instance cap 16 (stock 128)".to_owned(),
                ),
            };
            ops.push(PatchOp {
                rva: GRASS_CAP_RVA,
                stock_hash: GRASS_CAP_HASH,
                write,
                verify_const: None,
                description,
            });
        }

        ops
    }
}

/// Identifies an active `#1937` world LOD scale override from `LARP_LOD_SCALE`
/// or `settings.ini` (`object_detail_distance` or legacy `lod_scale`).
fn external_lod_override_in(
    env_val: Option<&str>,
    settings_val: Option<&str>,
    legacy_lod_val: Option<&str>,
) -> Option<String> {
    fn parse_active(raw: Option<&str>) -> Option<&str> {
        let s = raw.map(str::trim).filter(|s| !s.is_empty())?;
        if matches!(
            s.to_ascii_lowercase().as_str(),
            "default" | "off" | "none" | "stock"
        ) {
            return None;
        }
        s.parse::<f64>()
            .ok()
            .filter(|v| v.is_finite() && *v > 0.0)
            .map(|_| s)
    }
    if let Some(v) = parse_active(env_val) {
        return Some(format!("LARP_LOD_SCALE={v}"));
    }
    if let Some(v) = parse_active(settings_val) {
        return Some(format!("settings.ini object_detail_distance={v}"));
    }
    if let Some(v) = parse_active(legacy_lod_val) {
        return Some(format!("settings.ini lod_scale={v}"));
    }
    None
}

fn external_lod_override_for_path(
    env_val: Option<&str>,
    settings_path: &std::path::Path,
) -> Option<String> {
    let settings_val =
        larp_hle::settings::layer_value(settings_path, "object_detail_distance");
    let legacy_lod_val = larp_hle::settings::layer_value(settings_path, "lod_scale");
    external_lod_override_in(
        env_val,
        settings_val.as_deref(),
        legacy_lod_val.as_deref(),
    )
}

fn external_lod_override() -> Option<String> {
    let env_val = std::env::var("LARP_LOD_SCALE").ok();
    let settings_path = larp_hle::runtime::title().settings_file();
    external_lod_override_for_path(env_val.as_deref(), &settings_path)
}

fn apply_opt<T>(
    warnings: &mut Vec<String>,
    parsed: std::result::Result<Option<Option<T>>, String>,
    slot: &mut Option<T>,
) {
    match parsed {
        Ok(Some(v)) => *slot = v,
        Ok(None) => {}
        Err(w) => warnings.push(w),
    }
}

fn apply_bool(
    warnings: &mut Vec<String>,
    parsed: std::result::Result<Option<bool>, String>,
    slot: &mut bool,
) {
    match parsed {
        Ok(Some(v)) => *slot = v,
        Ok(None) => {}
        Err(w) => warnings.push(w),
    }
}

fn parse_profile(raw: Option<&str>) -> std::result::Result<Profile, String> {
    let Some(s) = raw.map(str::trim).filter(|s| !s.is_empty()) else {
        return Ok(Profile::Off);
    };
    match s.to_ascii_lowercase().as_str() {
        "off" | "none" | "stock" | "default" | "0" => Ok(Profile::Off),
        "balanced" | "med" | "medium" => Ok(Profile::Balanced),
        "turbo" | "max" | "high" | "fast" => Ok(Profile::Turbo),
        _ => Err(format!(
            "ignoring LARP_TITLE_PROFILE={s}: expected off, balanced, or turbo"
        )),
    }
}

fn parse_bool(raw: Option<&str>, name: &str) -> std::result::Result<Option<bool>, String> {
    let Some(s) = raw.map(str::trim).filter(|s| !s.is_empty()) else {
        return Ok(None);
    };
    match s.to_ascii_lowercase().as_str() {
        "1" | "true" | "on" | "yes" => Ok(Some(true)),
        "0" | "false" | "off" | "no" | "stock" => Ok(Some(false)),
        _ => Err(format!("ignoring {name}={s}: expected 0/off or 1/on")),
    }
}

fn parse_csm_res(raw: Option<&str>) -> std::result::Result<Option<Option<u32>>, String> {
    let Some(s) = raw.map(str::trim).filter(|s| !s.is_empty()) else {
        return Ok(None);
    };
    if matches!(s.to_ascii_lowercase().as_str(), "0" | "off" | "none" | "stock" | "false") {
        return Ok(Some(None));
    }
    match s.parse::<u32>() {
        Ok(res @ (512 | 768 | 1024 | 1280)) => Ok(Some(Some(res))),
        _ => Err(format!(
            "ignoring LARP_TITLE_CSM_RES={s}: expected 512, 768, 1024, 1280, or off"
        )),
    }
}

fn parse_max_cascades(raw: Option<&str>) -> std::result::Result<Option<Option<u32>>, String> {
    let Some(s) = raw.map(str::trim).filter(|s| !s.is_empty()) else {
        return Ok(None);
    };
    if matches!(s.to_ascii_lowercase().as_str(), "0" | "4" | "off" | "none" | "stock" | "false") {
        return Ok(Some(None));
    }
    match s.parse::<u32>() {
        Ok(n @ (1 | 2 | 3)) => Ok(Some(Some(n))),
        _ => Err(format!(
            "ignoring LARP_TITLE_MAX_CASCADES={s}: expected 1, 2, 3, or off"
        )),
    }
}

fn parse_csm_dist(raw: Option<&str>) -> std::result::Result<Option<Option<CsmDistScale>>, String> {
    let Some(s) = raw.map(str::trim).filter(|s| !s.is_empty()) else {
        return Ok(None);
    };
    match s.to_ascii_lowercase().as_str() {
        "0" | "1" | "1.0" | "1.00" | "off" | "none" | "stock" | "false" => Ok(Some(None)),
        "0.5" | "0.50" | "50" => Ok(Some(Some(CsmDistScale::Scale50))),
        "0.25" | "25" => Ok(Some(Some(CsmDistScale::Scale25))),
        _ => Err(format!(
            "ignoring LARP_TITLE_CSM_DIST={s}: expected 0.5, 0.25, or off"
        )),
    }
}

fn parse_paraboloid_res(raw: Option<&str>) -> std::result::Result<Option<Option<u32>>, String> {
    let Some(s) = raw.map(str::trim).filter(|s| !s.is_empty()) else {
        return Ok(None);
    };
    if matches!(s.to_ascii_lowercase().as_str(), "0" | "off" | "none" | "stock" | "false") {
        return Ok(Some(None));
    }
    match s.parse::<u32>() {
        Ok(res @ (128 | 256 | 384 | 512 | 768 | 1024)) => Ok(Some(Some(res))),
        _ => Err(format!(
            "ignoring LARP_TITLE_PARABOLOID_RES={s}: expected 128, 256, 384, 512, 768, 1024, or off"
        )),
    }
}

fn parse_paraboloid_cap(raw: Option<&str>) -> std::result::Result<Option<Option<u32>>, String> {
    let Some(s) = raw.map(str::trim).filter(|s| !s.is_empty()) else {
        return Ok(None);
    };
    if matches!(s.to_ascii_lowercase().as_str(), "off" | "none" | "stock" | "false" | "16") {
        return Ok(Some(None));
    }
    match s.parse::<u32>() {
        Ok(cap @ (0 | 1 | 2 | 4 | 6 | 8)) => Ok(Some(Some(cap))),
        _ => Err(format!(
            "ignoring LARP_TITLE_PARABOLOID_CAP={s}: expected 0, 1, 2, 4, 6, 8, or off"
        )),
    }
}

fn parse_paraboloid_cadence(raw: Option<&str>) -> std::result::Result<Option<Option<u32>>, String> {
    let Some(s) = raw.map(str::trim).filter(|s| !s.is_empty()) else {
        return Ok(None);
    };
    if matches!(s.to_ascii_lowercase().as_str(), "0" | "1" | "off" | "none" | "stock" | "false") {
        return Ok(Some(None));
    }
    match s.parse::<u32>() {
        Ok(c @ (2 | 4)) => Ok(Some(Some(c))),
        _ => Err(format!(
            "ignoring LARP_TITLE_PARABOLOID_CADENCE={s}: expected 2, 4, or off"
        )),
    }
}

fn parse_scale_preset(
    raw: Option<&str>,
    name: &str,
    allow_below_35: bool,
) -> std::result::Result<Option<Option<ScalePreset>>, String> {
    let Some(s) = raw.map(str::trim).filter(|s| !s.is_empty()) else {
        return Ok(None);
    };
    match s.to_ascii_lowercase().as_str() {
        "0" | "1" | "1.0" | "1.00" | "off" | "none" | "stock" | "false" => Ok(Some(None)),
        "0.75" | "75" => Ok(Some(Some(ScalePreset::Scale75))),
        "0.5" | "0.50" | "50" => Ok(Some(Some(ScalePreset::Scale50))),
        "0.35" | "35" => Ok(Some(Some(ScalePreset::Scale35))),
        "0.25" | "25" if allow_below_35 => Ok(Some(Some(ScalePreset::Scale25))),
        "0.125" | "12.5" if allow_below_35 => Ok(Some(Some(ScalePreset::Scale125))),
        _ => {
            let valid = if allow_below_35 {
                "0.75, 0.5, 0.35, 0.25, 0.125, or off"
            } else {
                "0.75, 0.5, 0.35, or off (values < 0.35 are unsafe)"
            };
            Err(format!("ignoring {name}={s}: expected {valid}"))
        }
    }
}

fn parse_lod_scale(raw: Option<&str>) -> std::result::Result<Option<Option<ScalePreset>>, String> {
    parse_scale_preset(raw, "LARP_TITLE_LOD_SCALE", false)
}

fn parse_grass_cap(raw: Option<&str>) -> std::result::Result<Option<Option<u32>>, String> {
    let Some(s) = raw.map(str::trim).filter(|s| !s.is_empty()) else {
        return Ok(None);
    };
    if matches!(s.to_ascii_lowercase().as_str(), "off" | "none" | "stock" | "false") {
        return Ok(Some(None));
    }
    match s.parse::<u32>() {
        Ok(cap @ (0 | 16)) => Ok(Some(Some(cap))),
        _ => Err(format!(
            "ignoring LARP_TITLE_GRASS_CAP={s}: expected 0, 16, or off"
        )),
    }
}

/// Validates and applies all requested in-memory title tuning patches at
/// `base`. Call after `subrender::recording_threads` and before any title
/// thread runs.
pub fn apply(blake3_hex: &str, base: usize) {
    let (mut tune, profile) = TitleTune::from_env();
    if tune.lod_scale.is_some() {
        let external = external_lod_override();
        tune.apply_external_lod_guard(external.as_deref());
    }
    if tune.is_empty() {
        return;
    }
    match apply_ops(blake3_hex, base, &tune) {
        Ok(applied) if !applied.is_empty() => {
            let profile_name = match profile {
                Profile::Off => "custom",
                Profile::Balanced => "balanced",
                Profile::Turbo => "turbo",
            };
            tracing::info!(
                profile = profile_name,
                sites = applied.len(),
                "title tune: profile={profile_name}, {} patch site(s) applied in memory",
                applied.len()
            );
            for desc in &applied {
                tracing::debug!("title tune: {desc}");
            }
        }
        Ok(_) => {}
        Err(e) => {
            tracing::warn!("title tune: skipped (stock image left untouched): {e:#}");
        }
    }
}

fn apply_ops(blake3_hex: &str, base: usize, tune: &TitleTune) -> Result<Vec<String>> {
    let ops = tune.build_ops();
    if ops.is_empty() {
        return Ok(Vec::new());
    }
    ensure!(
        blake3_hex == RETAIL_BUILD,
        "title tuning patches are only verified for retail build {RETAIL_BUILD}"
    );

    // Phase 1: verify EVERY stock site and referenced `.rdata` float before writing a single byte.
    let mut verified: Vec<(usize, Vec<u8>, &PatchOp)> = Vec::with_capacity(ops.len());
    for op in &ops {
        let addr = base
            .checked_add(op.rva as usize)
            .context("patch address overflow")?;
        // SAFETY: `base` is the live mapped retail image verified by `RETAIL_BUILD`,
        // and no title thread has started yet.
        let live = unsafe { std::slice::from_raw_parts(addr as *const u8, op.write.len()) };
        let actual_hash = blake3::hash(live).to_hex();
        ensure!(
            actual_hash.as_str() == op.stock_hash,
            "stock byte mismatch at +{:#x} ({})",
            op.rva,
            op.description
        );
        if let Some((const_rva, expected)) = op.verify_const {
            let const_addr = base
                .checked_add(const_rva as usize)
                .context(".rdata constant address overflow")?;
            // SAFETY: `.rdata` lies within the mapped retail image.
            let actual = unsafe { (const_addr as *const [u8; 4]).read_unaligned() };
            ensure!(
                actual == expected,
                ".rdata constant mismatch at +{const_rva:#x} ({})",
                op.description
            );
        }
        verified.push((addr, live.to_vec(), op));
    }

    // Phase 2: apply all verified patches in memory.
    let mut applied = Vec::with_capacity(verified.len());
    for (addr, stock, op) in verified {
        // SAFETY: every site was verified against its stock BLAKE3 hash above and
        // no title thread runs yet.
        unsafe { larp_loader::patch(addr, &stock, &op.write) }
            .with_context(|| format!("patching +{:#x} ({})", op.rva, op.description))?;
        applied.push(op.description.clone());
    }
    Ok(applied)
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::collections::HashMap;

    fn lookup_from(pairs: &[(&str, &str)]) -> (TitleTune, Profile, Vec<String>) {
        let map: HashMap<&str, &str> = pairs.iter().copied().collect();
        TitleTune::from_lookup(|k| map.get(k).map(|v| (*v).to_owned()))
    }

    #[test]
    fn default_profile_is_empty() {
        let (tune, profile, warnings) = lookup_from(&[]);
        assert_eq!(profile, Profile::Off);
        assert!(tune.is_empty());
        assert!(warnings.is_empty());
        assert!(tune.build_ops().is_empty());
    }

    #[test]
    fn turbo_profile_builds_all_safe_cutters_without_forbidden_sites() {
        let (tune, profile, warnings) = lookup_from(&[("LARP_TITLE_PROFILE", "turbo")]);
        assert_eq!(profile, Profile::Turbo);
        assert!(warnings.is_empty());
        assert_eq!(tune.csm_res, Some(512));
        assert_eq!(tune.csm_max_cascades, Some(1));
        assert_eq!(tune.csm_dist, Some(CsmDistScale::Scale25));
        assert_eq!(tune.paraboloid_res, Some(128));
        assert_eq!(tune.paraboloid_cap, Some(1));
        assert_eq!(tune.paraboloid_cadence, Some(4));
        assert_eq!(tune.lod_scale, Some(ScalePreset::Scale35));
        assert_eq!(tune.pop_scale, Some(ScalePreset::Scale125));
        assert_eq!(tune.anim_lod_scale, Some(ScalePreset::Scale125));
        assert_eq!(tune.grass_cap, Some(0));
        assert!(tune.no_envmap_update);
        assert!(tune.no_screen_shadows);
        assert!(tune.no_mirror);
        assert!(tune.no_decals);
        assert!(tune.no_ptfx);
        assert!(tune.no_coronas);
        assert!(tune.no_lod_lights);
        assert!(tune.no_tess);

        let ops = tune.build_ops();
        assert!(!ops.is_empty());
        // Never touch forbidden TREE_IMPOSTOR_LOD, SCENE_SCALE, or ultrawide temporal scale RVAs.
        for forbidden in [0x00c7_0359u32, 0x00ea_1d24, 0x05ef_eef1, 0x028f_1e7e] {
            assert!(
                ops.iter().all(|op| op.rva != forbidden),
                "forbidden RVA {forbidden:#x} must never be emitted"
            );
        }
    }

    #[test]
    fn lod_scale_rejects_values_below_035() {
        for bad in ["0.25", "0.125", "0.0625", "25"] {
            let (tune, _, warnings) = lookup_from(&[("LARP_TITLE_LOD_SCALE", bad)]);
            assert_eq!(tune.lod_scale, None, "LOD_SCALE={bad} must be rejected");
            assert_eq!(warnings.len(), 1);
        }
        let (tune, _, warnings) = lookup_from(&[("LARP_TITLE_LOD_SCALE", "0.35")]);
        assert_eq!(tune.lod_scale, Some(ScalePreset::Scale35));
        assert!(warnings.is_empty());
    }

    #[test]
    fn external_lod_scale_override_skips_lod_scale_mul_patch() {
        let (mut tune, _, warnings) = lookup_from(&[("LARP_TITLE_PROFILE", "turbo")]);
        assert!(warnings.is_empty());
        assert!(tune.build_ops().iter().any(|op| op.rva == LOD_SCALE_MUL_RVA));

        let active = external_lod_override_in(Some("0.75"), None, None);
        assert_eq!(active.as_deref(), Some("LARP_LOD_SCALE=0.75"));
        assert_eq!(
            tune.apply_external_lod_guard(active.as_deref()),
            Some(ScalePreset::Scale35)
        );
        assert_eq!(tune.lod_scale, None);
        let ops = tune.build_ops();
        assert!(
            ops.iter().all(|op| op.rva != LOD_SCALE_MUL_RVA),
            "LOD_SCALE_MUL_RVA must be skipped when #1937 override is active"
        );
        assert!(!ops.is_empty(), "other turbo cutters stay active");
    }

    #[test]
    fn external_lod_override_handles_default_and_settings_ini() {
        assert_eq!(external_lod_override_in(None, None, None), None);
        assert_eq!(
            external_lod_override_in(Some("default"), Some("default"), Some("default")),
            None
        );
        assert_eq!(
            external_lod_override_in(Some("off"), Some("stock"), Some("none")),
            None
        );
        assert_eq!(
            external_lod_override_in(Some("0"), Some("NaN"), Some("-1")),
            None
        );
        assert_eq!(
            external_lod_override_in(None, Some("0.5"), None),
            Some("settings.ini object_detail_distance=0.5".to_owned())
        );
        assert_eq!(
            external_lod_override_in(None, None, Some("0.75")),
            Some("settings.ini lod_scale=0.75".to_owned())
        );
        assert_eq!(
            external_lod_override_in(None, Some("default"), Some("0.75")),
            Some("settings.ini lod_scale=0.75".to_owned())
        );
        assert_eq!(
            external_lod_override_in(Some(" 0.75 "), Some("0.5"), Some("0.25")),
            Some("LARP_LOD_SCALE=0.75".to_owned())
        );
        // Invalid/default env falls through to an explicit settings.ini value.
        assert_eq!(
            external_lod_override_in(Some("default"), Some("0.75"), None),
            Some("settings.ini object_detail_distance=0.75".to_owned())
        );

        // Real `settings.ini` files with either `object_detail_distance` or legacy `lod_scale`
        // both trigger the guard and skip `LOD_SCALE_MUL_RVA`.
        let nonce = std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .unwrap_or_default()
            .as_nanos();
        let dir = std::env::temp_dir().join(format!(
            "larp-title-tune-lod-{}-{nonce}",
            std::process::id()
        ));
        std::fs::create_dir_all(&dir).unwrap();

        let new_key_ini = dir.join("settings_new.ini");
        std::fs::write(&new_key_ini, "[untested]\nobject_detail_distance = 0.5\n").unwrap();
        let active_new = external_lod_override_for_path(None, &new_key_ini);
        assert!(active_new.is_some(), "object_detail_distance must be detected");
        let (mut tune_new, _, _) = lookup_from(&[("LARP_TITLE_PROFILE", "turbo")]);
        assert!(tune_new.apply_external_lod_guard(active_new.as_deref()).is_some());
        assert!(tune_new.build_ops().iter().all(|op| op.rva != LOD_SCALE_MUL_RVA));

        let legacy_key_ini = dir.join("settings_legacy.ini");
        std::fs::write(&legacy_key_ini, "[untested]\nlod_scale = 0.75\n").unwrap();
        let active_legacy = external_lod_override_for_path(None, &legacy_key_ini);
        assert!(active_legacy.is_some(), "legacy lod_scale must be detected");
        let (mut tune_legacy, _, _) = lookup_from(&[("LARP_TITLE_PROFILE", "turbo")]);
        assert!(tune_legacy.apply_external_lod_guard(active_legacy.as_deref()).is_some());
        assert!(tune_legacy.build_ops().iter().all(|op| op.rva != LOD_SCALE_MUL_RVA));

        let default_ini = dir.join("settings_default.ini");
        std::fs::write(&default_ini, "[untested]\nlod_scale = default\n").unwrap();
        assert_eq!(external_lod_override_for_path(None, &default_ini), None);

        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn per_cutter_env_overrides_profile() {
        let (tune, profile, warnings) = lookup_from(&[
            ("LARP_TITLE_PROFILE", "turbo"),
            ("LARP_TITLE_NO_DECALS", "0"),
            ("LARP_TITLE_GRASS_CAP", "off"),
            ("LARP_TITLE_MAX_CASCADES", "2"),
        ]);
        assert_eq!(profile, Profile::Turbo);
        assert!(warnings.is_empty());
        assert!(!tune.no_decals);
        assert_eq!(tune.grass_cap, None);
        assert_eq!(tune.csm_max_cascades, Some(2));
        assert!(tune.no_mirror);
    }

    #[test]
    fn paraboloid_cadence_encoding_targets_cave_and_stock_function() {
        let call = encode_paraboloid_cadence_call();
        assert_eq!(call[0], 0xe8);
        let rel = i32::from_le_bytes(call[1..5].try_into().unwrap());
        assert_eq!(
            (i64::from(PARABOLOID_CADENCE_CALL_RVA) + 5 + i64::from(rel)) as u32,
            PARABOLOID_CADENCE_CAVE_RVA
        );

        let cave = encode_paraboloid_cadence_cave(4);
        assert_eq!(cave[0], 0xf6);
        assert_eq!(cave[1], 0x05);
        assert_eq!(cave[6], 3); // mask = cadence - 1
        assert_eq!(&cave[7..15], &[0x74, 0x06, 0xb8, 0x01, 0x00, 0x00, 0x00, 0xc3]);
        assert_eq!(cave[15], 0xe9);
        let jmp_rel = i32::from_le_bytes(cave[16..20].try_into().unwrap());
        assert_eq!(
            (i64::from(PARABOLOID_CADENCE_CAVE_RVA) + 20 + i64::from(jmp_rel)) as u32,
            PARABOLOID_CADENCE_TARGET_RVA
        );
    }

    #[test]
    fn balanced_profile_sets_safe_mid_cutters() {
        let (tune, profile, warnings) = lookup_from(&[("LARP_TITLE_PROFILE", "balanced")]);
        assert_eq!(profile, Profile::Balanced);
        assert!(warnings.is_empty());
        assert_eq!(tune.csm_max_cascades, Some(2));
        assert_eq!(tune.csm_dist, Some(CsmDistScale::Scale50));
        assert_eq!(tune.paraboloid_cadence, Some(2));
        assert_eq!(tune.lod_scale, Some(ScalePreset::Scale50));
        assert!(!tune.no_decals);
        assert!(!tune.no_ptfx);
        assert!(tune.no_mirror);
        assert!(tune.no_envmap_update);
        assert!(tune.no_tess);
    }
}
