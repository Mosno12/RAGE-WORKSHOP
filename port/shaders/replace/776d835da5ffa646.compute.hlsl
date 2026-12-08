// larp-dxc: -Gis
// Lifted lossless optimization of 776d835da5ffa646.compute (Batch 3: +1.9..+3.4% (+2.4% avg, bit-exact) vs Round 3).
// Verified CFG-safe & mathematically faithful on RTX 5060 (Blackwell, SM 6.6) against Round 3 larp-shader.
#include "view_heap_layout.hlsli"

cbuffer UserData : register(b0, space0) { uint4 ud[2]; };
ByteAddressBuffer sr252 : register(t252, space1);
ByteAddressBuffer sr253 : register(t253, space1);
SamplerState s0 : register(s0, space0);
SamplerState s1 : register(s1, space0);
SamplerState s2 : register(s2, space0);
SamplerState s3 : register(s3, space0);
SamplerState s4 : register(s4, space0);
SamplerState s5 : register(s5, space0);
SamplerState s6 : register(s6, space0);
SamplerComparisonState s7 : register(s7, space0);

ByteAddressBuffer h_ByteAddressBuffer(uint i) { ByteAddressBuffer r = ResourceDescriptorHeap[i]; return r; }
Buffer<float4> h_Buffer_float4(uint i) { Buffer<float4> r = ResourceDescriptorHeap[i]; return r; }
Texture2D<float4> h_Texture2D_float4(uint i) { Texture2D<float4> r = ResourceDescriptorHeap[i]; return r; }
Texture2D<uint4> h_Texture2D_uint4(uint i) { Texture2D<uint4> r = ResourceDescriptorHeap[i]; return r; }
Texture2DArray<float4> h_Texture2DArray_float4(uint i) { Texture2DArray<float4> r = ResourceDescriptorHeap[i]; return r; }
Texture3D<float4> h_Texture3D_float4(uint i) { Texture3D<float4> r = ResourceDescriptorHeap[i]; return r; }
Texture1D<float4> h_Texture1D_float4(uint i) { Texture1D<float4> r = ResourceDescriptorHeap[i]; return r; }
RWTexture3D<float4> h_RWTexture3D_float4(uint i) { RWTexture3D<float4> r = ResourceDescriptorHeap[i]; return r; }
RWTexture2D<float4> h_RWTexture2D_float4(uint i) { RWTexture2D<float4> r = ResourceDescriptorHeap[i]; return r; }

static const uint g_code[70] = { 0u, 2u, 1u, 3u, 0u, 0u, 0u, 1056964608u, 0u, 0u, 0u, 1056964608u, 0u, 0u, 0u, 1056964608u, 1056964608u, 1056964608u, 0u, 1056964608u, 0u, 1056964608u, 0u, 1056964608u, 1056964608u, 1056964608u, 1056964608u, 1056964608u, 0u, 0u, 0u, 3212902400u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u };

[numthreads(8, 4, 1)]
void main(uint3 _gid : SV_GroupID, uint3 _gtid : SV_GroupThreadID, uint _gidx : SV_GroupIndex)
{
    // Hoisted invariant table/shift loads
    uint h_t252_0 = sr252.Load(min(((ud[1].y >> 5u) << 2u), 2147483584u));
    uint h_t252_1 = sr252.Load(min((((ud[1].x + 1120u) >> 5u) << 2u), 2147483584u));
    uint h_t252_2 = sr252.Load(min((((ud[1].x + 1152u) >> 5u) << 2u), 2147483584u));
    uint h_t252_3 = sr252.Load(min((((ud[1].x + 1280u) >> 5u) << 2u), 2147483584u));
    uint h_t252_4 = sr252.Load(min((((ud[1].x + 1344u) >> 5u) << 2u), 2147483584u));
    uint h_t252_5 = sr252.Load(min((((ud[1].x + 1376u) >> 5u) << 2u), 2147483584u));
    uint h_t252_6 = sr252.Load(min((((ud[1].x + 1600u) >> 5u) << 2u), 2147483584u));
    uint h_t252_7 = sr252.Load(min((((ud[1].x + 1696u) >> 5u) << 2u), 2147483584u));
    uint h_t252_8 = sr252.Load(min((((ud[1].x + 192u) >> 5u) << 2u), 2147483584u));
    uint h_t252_9 = sr252.Load(min((((ud[1].x + 2048u) >> 5u) << 2u), 2147483584u));
    uint h_t252_10 = sr252.Load(min((((ud[1].x + 2112u) >> 5u) << 2u), 2147483584u));
    uint h_t252_11 = sr252.Load(min((((ud[1].x + 2144u) >> 5u) << 2u), 2147483584u));
    uint h_t252_12 = sr252.Load(min((((ud[1].x + 2528u) >> 5u) << 2u), 2147483584u));
    uint h_t252_13 = sr252.Load(min((((ud[1].x + 2560u) >> 5u) << 2u), 2147483584u));
    uint h_t252_14 = sr252.Load(min((((ud[1].x + 2656u) >> 5u) << 2u), 2147483584u));
    uint h_t252_15 = sr252.Load(min((((ud[1].x + 2784u) >> 5u) << 2u), 2147483584u));
    uint h_t252_16 = sr252.Load(min((((ud[1].x + 2848u) >> 5u) << 2u), 2147483584u));
    uint h_t252_17 = sr252.Load(min((((ud[1].x + 2944u) >> 5u) << 2u), 2147483584u));
    uint h_t252_18 = sr252.Load(min((((ud[1].x + 3104u) >> 5u) << 2u), 2147483584u));
    uint h_t252_19 = sr252.Load(min((((ud[1].x + 352u) >> 5u) << 2u), 2147483584u));
    uint h_t252_20 = sr252.Load(min((((ud[1].x + 640u) >> 5u) << 2u), 2147483584u));
    uint h_t252_21 = sr252.Load(min((((ud[1].x + 768u) >> 5u) << 2u), 2147483584u));
    uint h_t252_22 = sr252.Load(min((((ud[1].x + 800u) >> 5u) << 2u), 2147483584u));
    uint h_t252_23 = sr252.Load(min((((ud[1].x + 832u) >> 5u) << 2u), 2147483584u));
    uint h_t252_24 = sr252.Load(min((((ud[1].x + 992u) >> 5u) << 2u), 2147483584u));
    uint h_t252_25 = sr252.Load(min((((ud[1].y + 352u) >> 5u) << 2u), 2147483584u));
    uint h_t252_26 = sr252.Load(min((((ud[1].y + 384u) >> 5u) << 2u), 2147483584u));
    uint h_t252_27 = sr252.Load(min((((ud[1].y + 608u) >> 5u) << 2u), 2147483584u));
    uint h_t253_28 = sr253.Load(min((min(h_t252_0, 2097151u) << 2u), 2147483584u));
    uint h_t253_29 = sr253.Load(min((min(h_t252_8, 2097151u) << 2u), 2147483584u));
    uint h_t253_30 = sr253.Load(min((min(h_t252_19, 2097151u) << 2u), 2147483584u));
    uint v476 = 0u;
    uint v757 = 0u;
    uint v758 = 0u;
    uint v919 = 0u;
    uint v920 = 0u;
    uint v1218 = 0u;
    uint v1219 = 0u;
    float v1220 = 0.0f;
    float v1221 = 0.0f;
    float v1222 = 0.0f;
    uint v1223 = 0u;
    uint v1224 = 0u;
    float v1225 = 0.0f;
    float v1226 = 0.0f;
    float v1227 = 0.0f;
    float v1228 = 0.0f;
    float v1229 = 0.0f;
    float v1230 = 0.0f;
    uint v1231 = 0u;
    uint v1232 = 0u;
    float v1233 = 0.0f;
    float v1234 = 0.0f;
    uint v1235 = 0u;
    uint v1236 = 0u;
    uint v1237 = 0u;
    float v1238 = 0.0f;
    float v1239 = 0.0f;
    float v1240 = 0.0f;
    float v1241 = 0.0f;
    float v1242 = 0.0f;
    float v1243 = 0.0f;
    float v1244 = 0.0f;
    uint v1245 = 0u;
    uint v1246 = 0u;
    float v1247 = 0.0f;
    float v1349 = 0.0f;
    float v1350 = 0.0f;
    float v1351 = 0.0f;
    float v1822 = 0.0f;
    float v1823 = 0.0f;
    float v1902 = 0.0f;
    float v1903 = 0.0f;
    uint v2054 = 0u;
    uint v2203 = 0u;
    uint v2352 = 0u;
    uint v2502 = 0u;
    float v2623 = 0.0f;
    float v2624 = 0.0f;
    float v2625 = 0.0f;
    float v2626 = 0.0f;
    float v2627 = 0.0f;
    float v2628 = 0.0f;
    float v2629 = 0.0f;
    uint v2630 = 0u;
    uint v2631 = 0u;
    uint v2632 = 0u;
    float v2633 = 0.0f;
    float v2634 = 0.0f;
    float v2635 = 0.0f;
    float v2636 = 0.0f;
    float v2637 = 0.0f;
    float v2715 = 0.0f;
    float v2716 = 0.0f;
    float v2879 = 0.0f;
    float v2880 = 0.0f;
    float v2881 = 0.0f;
    float v2882 = 0.0f;
    uint v2883 = 0u;
    float v2884 = 0.0f;
    uint v2885 = 0u;
    uint v2886 = 0u;
    float v2887 = 0.0f;
    float v2888 = 0.0f;
    float v2889 = 0.0f;
    float v2890 = 0.0f;
    float v2891 = 0.0f;
    float v2892 = 0.0f;
    float v3222 = 0.0f;
    float v3223 = 0.0f;
    float v3224 = 0.0f;
    uint v3225 = 0u;
    uint v3226 = 0u;
    uint v3227 = 0u;
    float v3346 = 0.0f;
    float v3347 = 0.0f;
    float v3348 = 0.0f;
    uint v3349 = 0u;
    float v3653 = 0.0f;
    uint v3668 = 0u;
    float v3706 = 0.0f;
    float v3747 = 0.0f;
    float v3788 = 0.0f;
    float v3915 = 0.0f;
    uint v3930 = 0u;
    float v3968 = 0.0f;
    float v4009 = 0.0f;
    float v4050 = 0.0f;
    float v4108 = 0.0f;
    uint v4123 = 0u;
    float v4161 = 0.0f;
    float v4202 = 0.0f;
    float v4276 = 0.0f;
    float v4277 = 0.0f;
    float v4278 = 0.0f;
    uint v4308 = 0u;
    float v4309 = 0.0f;
    float v4310 = 0.0f;
    float v4330 = 0.0f;
    float v4331 = 0.0f;
    float v4332 = 0.0f;
    float v4333 = 0.0f;
    float v4334 = 0.0f;
    float v4339 = 0.0f;
    float v4340 = 0.0f;
    float v4341 = 0.0f;
    float v4342 = 0.0f;
    float v4343 = 0.0f;
    float v4344 = 0.0f;
    uint v4371 = 0u;
    float v4372 = 0.0f;
    float v4373 = 0.0f;
    float v4420 = 0.0f;
    uint v4431 = 0u;
    float v4469 = 0.0f;
    float v4510 = 0.0f;
    float v4547 = 0.0f;
    float v4548 = 0.0f;
    float v4554 = 0.0f;
    float v4555 = 0.0f;
    float v4556 = 0.0f;
    float v4575 = 0.0f;
    float v4576 = 0.0f;
    float v4577 = 0.0f;
    float v4578 = 0.0f;
    float v4579 = 0.0f;
    float v4580 = 0.0f;
    float v4581 = 0.0f;
    float v4583 = 0.0f;
    float v4584 = 0.0f;
    float v4585 = 0.0f;
    float v4586 = 0.0f;
    float v4587 = 0.0f;
    float v4588 = 0.0f;
    float v4589 = 0.0f;
    float v4590 = 0.0f;
    float v4591 = 0.0f;
    float v4592 = 0.0f;
    float v4593 = 0.0f;
    float v4594 = 0.0f;
    float v4660 = 0.0f;
    float v4661 = 0.0f;
    float v4662 = 0.0f;
    float v4695 = 0.0f;
    float v4696 = 0.0f;
    float v4697 = 0.0f;
    float v4699 = 0.0f;
    float v4700 = 0.0f;
    float v4701 = 0.0f;
    float v4704 = 0.0f;
    float v4705 = 0.0f;
    float v4706 = 0.0f;
    float v4707 = 0.0f;
    float v4708 = 0.0f;
    float v4709 = 0.0f;
    float v4712 = 0.0f;
    float v4713 = 0.0f;
    float v4714 = 0.0f;
    float v4715 = 0.0f;
    float v4716 = 0.0f;
    float v4717 = 0.0f;
    float v5123 = 0.0f;
    float v5124 = 0.0f;
    float v5125 = 0.0f;
    float v5202 = 0.0f;
    float v5203 = 0.0f;
    float v5204 = 0.0f;
    float v5282 = 0.0f;
    float v5283 = 0.0f;
    float v5284 = 0.0f;
    uint v5589 = 0u;
    uint v5590 = 0u;
    float v5591 = 0.0f;
    float v5592 = 0.0f;
    float v5593 = 0.0f;
    float v5594 = 0.0f;
    uint v5835 = 0u;
    uint v5970 = 0u;
    uint v6105 = 0u;
    uint v6238 = 0u;
    float v6263 = 0.0f;
    float v6264 = 0.0f;
    float v6265 = 0.0f;
    float v6315 = 0.0f;
    float v6316 = 0.0f;
    float v6317 = 0.0f;
    float v6514 = 0.0f;
    float v6515 = 0.0f;
    float v6516 = 0.0f;
    float v6684 = 0.0f;
    uint v6946 = 0u;
    float v6947 = 0.0f;
    float v6948 = 0.0f;
    float v6949 = 0.0f;
    float v6950 = 0.0f;
    float v6951 = 0.0f;
    float v6952 = 0.0f;
    float v7295 = 0.0f;
    float v7296 = 0.0f;
    uint v7361 = 0u;
    uint v7362 = 0u;
    float v7400 = 0.0f;
    float v7401 = 0.0f;
    float v7402 = 0.0f;
    uint v7403 = 0u;
    float v7404 = 0.0f;
    float v7405 = 0.0f;
    float v7406 = 0.0f;
    float v7407 = 0.0f;
    float v7408 = 0.0f;
    float v7409 = 0.0f;
    uint v7410 = 0u;
    uint v7411 = 0u;
    float v7412 = 0.0f;
    float v7413 = 0.0f;
    float v7414 = 0.0f;
    float v7415 = 0.0f;
    float v7416 = 0.0f;
    float v7417 = 0.0f;
    float v7418 = 0.0f;
    float v7419 = 0.0f;
    float v7420 = 0.0f;
    float v7421 = 0.0f;
    uint v7422 = 0u;
    float v7423 = 0.0f;
    float v7424 = 0.0f;
    uint v7488 = 0u;
    uint v7489 = 0u;
    uint v7725 = 0u;
    float v7726 = 0.0f;
    float v7727 = 0.0f;
    float v7728 = 0.0f;
    float v7729 = 0.0f;
    float v7730 = 0.0f;
    uint v7731 = 0u;
    uint v7732 = 0u;
    uint v7733 = 0u;
    uint v7786 = 0u;
    uint v7787 = 0u;
    uint v7788 = 0u;
    uint v9 = 0u;
    float v335 = 0.0f;
    float v318 = 0.0f;
    uint v75 = 0u;
    uint v63 = 0u;
    float v443 = 0.0f;
    float v396 = 0.0f;
    float v395 = 0.0f;
    float v397 = 0.0f;
    uint v10 = 0u;
    uint v25 = 0u;
    uint v26 = 0u;
    float v234 = 0.0f;
    float v721 = 0.0f;
    float v722 = 0.0f;
    float v711 = 0.0f;
    uint v720 = 0u;
    bool v725 = false;
    bool v611 = false;
    float v626 = 0.0f;
    float v631 = 0.0f;
    float v702 = 0.0f;
    uint v633 = 0u;
    uint v289 = 0u;
    uint v279 = 0u;
    uint v41 = 0u;
    uint v219 = 0u;
    uint v218 = 0u;
    uint v890 = 0u;
    float v833 = 0.0f;
    float v479 = 0.0f;
    bool v591 = false;
    uint v655 = 0u;
    uint v656 = 0u;
    bool v930 = false;
    bool v922 = false;
    float v662 = 0.0f;
    float v898 = 0.0f;
    float v585 = 0.0f;
    float v577 = 0.0f;
    float v595 = 0.0f;
    float v557 = 0.0f;
    float v550 = 0.0f;
    float v573 = 0.0f;
    float v562 = 0.0f;
    float v566 = 0.0f;
    float v1289 = 0.0f;
    float v1276 = 0.0f;
    float v1284 = 0.0f;
    float v1279 = 0.0f;
    float v824 = 0.0f;
    float v1267 = 0.0f;
    float v959 = 0.0f;
    bool v1007 = false;
    float v957 = 0.0f;
    float v961 = 0.0f;
    float v1103 = 0.0f;
    float v1201 = 0.0f;
    float v1285 = 0.0f;
    float v997 = 0.0f;
    float v1296 = 0.0f;
    float v1269 = 0.0f;
    float v1268 = 0.0f;
    float v504 = 0.0f;
    float v502 = 0.0f;
    float v506 = 0.0f;
    float v1270 = 0.0f;
    float v1702 = 0.0f;
    float v1703 = 0.0f;
    float v1704 = 0.0f;
    float v1705 = 0.0f;
    float v1728 = 0.0f;
    float v966 = 0.0f;
    float v968 = 0.0f;
    float v970 = 0.0f;
    float v1747 = 0.0f;
    float v1751 = 0.0f;
    float v1739 = 0.0f;
    float v1743 = 0.0f;
    float v1753 = 0.0f;
    bool v1707 = false;
    bool v1706 = false;
    bool v1708 = false;
    bool v1709 = false;
    bool v1754 = false;
    float4 v38 = float4(0.0f, 0.0f, 0.0f, 0.0f);
    float v819 = 0.0f;
    float v1730 = 0.0f;
    float v1855 = 0.0f;
    float v1832 = 0.0f;
    float v1831 = 0.0f;
    float v1830 = 0.0f;
    uint v1871 = 0u;
    float v1880 = 0.0f;
    float v1877 = 0.0f;
    float v1881 = 0.0f;
    float v1878 = 0.0f;
    float v1905 = 0.0f;
    float v1904 = 0.0f;
    float v1908 = 0.0f;
    float v1906 = 0.0f;
    float v1907 = 0.0f;
    float v1909 = 0.0f;
    float v1637 = 0.0f;
    float v1641 = 0.0f;
    float v1645 = 0.0f;
    float v1664 = 0.0f;
    uint v133 = 0u;
    uint v123 = 0u;
    float v2666 = 0.0f;
    float v1248 = 0.0f;
    float v2793 = 0.0f;
    float v1594 = 0.0f;
    float v1677 = 0.0f;
    float v2946 = 0.0f;
    float v2951 = 0.0f;
    uint v2904 = 0u;
    float v2910 = 0.0f;
    float v2941 = 0.0f;
    float v2905 = 0.0f;
    float v2912 = 0.0f;
    float v2914 = 0.0f;
    float v2968 = 0.0f;
    float v3299 = 0.0f;
    float v3300 = 0.0f;
    uint v3311 = 0u;
    uint v3310 = 0u;
    float v3301 = 0.0f;
    uint v3243 = 0u;
    uint v3244 = 0u;
    float v2936 = 0.0f;
    float v990 = 0.0f;
    float v1260 = 0.0f;
    float v938 = 0.0f;
    bool v1008 = false;
    float v942 = 0.0f;
    float v946 = 0.0f;
    float v999 = 0.0f;
    float v3228 = 0.0f;
    float v3229 = 0.0f;
    float v3230 = 0.0f;
    float v3618 = 0.0f;
    float v3629 = 0.0f;
    float v3481 = 0.0f;
    float v3548 = 0.0f;
    float v3610 = 0.0f;
    float v3584 = 0.0f;
    float v3550 = 0.0f;
    float v3611 = 0.0f;
    float v3586 = 0.0f;
    float v3552 = 0.0f;
    float v3612 = 0.0f;
    float v3588 = 0.0f;
    bool v3476 = false;
    float v3671 = 0.0f;
    float v3682 = 0.0f;
    float v3557 = 0.0f;
    float v3593 = 0.0f;
    float v3559 = 0.0f;
    float v3595 = 0.0f;
    float v3561 = 0.0f;
    float v3597 = 0.0f;
    float v3712 = 0.0f;
    float v3723 = 0.0f;
    uint v3709 = 0u;
    float v3568 = 0.0f;
    float v3604 = 0.0f;
    float v3566 = 0.0f;
    float v3602 = 0.0f;
    float v3570 = 0.0f;
    float v3606 = 0.0f;
    float v3753 = 0.0f;
    float v3764 = 0.0f;
    uint v3750 = 0u;
    float v3670 = 0.0f;
    float v3617 = 0.0f;
    float v3669 = 0.0f;
    float v3616 = 0.0f;
    float v3711 = 0.0f;
    float v3710 = 0.0f;
    float v3751 = 0.0f;
    float v3752 = 0.0f;
    float v3615 = 0.0f;
    float v1259 = 0.0f;
    float v3486 = 0.0f;
    float v3488 = 0.0f;
    float v3490 = 0.0f;
    float v3495 = 0.0f;
    float v3497 = 0.0f;
    float v3499 = 0.0f;
    float v3504 = 0.0f;
    float v3506 = 0.0f;
    float v3508 = 0.0f;
    float v3539 = 0.0f;
    float v3575 = 0.0f;
    float v3541 = 0.0f;
    float v3577 = 0.0f;
    float v3543 = 0.0f;
    float v3579 = 0.0f;
    float v3880 = 0.0f;
    float v3891 = 0.0f;
    float v3869 = 0.0f;
    float v3868 = 0.0f;
    float v3874 = 0.0f;
    float v3933 = 0.0f;
    float v3944 = 0.0f;
    float v3974 = 0.0f;
    float v3985 = 0.0f;
    uint v3971 = 0u;
    float v4015 = 0.0f;
    float v4026 = 0.0f;
    uint v4012 = 0u;
    float v3932 = 0.0f;
    float v3876 = 0.0f;
    float v3931 = 0.0f;
    float v3875 = 0.0f;
    float v3973 = 0.0f;
    float v3972 = 0.0f;
    float v4014 = 0.0f;
    float v4013 = 0.0f;
    float v3877 = 0.0f;
    float v3878 = 0.0f;
    float v3879 = 0.0f;
    float v4069 = 0.0f;
    float v4081 = 0.0f;
    float v4126 = 0.0f;
    float v4137 = 0.0f;
    float v4167 = 0.0f;
    float v4178 = 0.0f;
    uint v4164 = 0u;
    float v4068 = 0.0f;
    float v4125 = 0.0f;
    float v4066 = 0.0f;
    float v4124 = 0.0f;
    float v4065 = 0.0f;
    float v4166 = 0.0f;
    float v4165 = 0.0f;
    bool v4052 = false;
    bool v4053 = false;
    bool v4054 = false;
    float v3805 = 0.0f;
    float v3808 = 0.0f;
    float v3803 = 0.0f;
    float v4070 = 0.0f;
    float v4085 = 0.0f;
    uint v4051 = 0u;
    uint v4207 = 0u;
    bool v4280 = false;
    float v4224 = 0.0f;
    float v4067 = 0.0f;
    float v4226 = 0.0f;
    float v4225 = 0.0f;
    float v4279 = 0.0f;
    float v4302 = 0.0f;
    float v4306 = 0.0f;
    float v4303 = 0.0f;
    uint v4289 = 0u;
    float v4229 = 0.0f;
    bool v4296 = false;
    float v3867 = 0.0f;
    float v3816 = 0.0f;
    float v3866 = 0.0f;
    float v4357 = 0.0f;
    float v4361 = 0.0f;
    float v4365 = 0.0f;
    float v4385 = 0.0f;
    float v4396 = 0.0f;
    uint v4369 = 0u;
    float v4380 = 0.0f;
    float v4381 = 0.0f;
    float v4382 = 0.0f;
    float v4434 = 0.0f;
    float v4445 = 0.0f;
    float v4475 = 0.0f;
    float v4486 = 0.0f;
    uint v4472 = 0u;
    float v4433 = 0.0f;
    float v4384 = 0.0f;
    float v4432 = 0.0f;
    float v4383 = 0.0f;
    float v4474 = 0.0f;
    float v4473 = 0.0f;
    bool v3809 = false;
    bool v3790 = false;
    bool v3791 = false;
    bool v3792 = false;
    float v4623 = 0.0f;
    uint v530 = 0u;
    uint v520 = 0u;
    float v3400 = 0.0f;
    bool v3398 = false;
    float v992 = 0.0f;
    uint v4758 = 0u;
    uint v4748 = 0u;
    float v5017 = 0.0f;
    float v4971 = 0.0f;
    float v4964 = 0.0f;
    float v4952 = 0.0f;
    float v1587 = 0.0f;
    float v4764 = 0.0f;
    float v2931 = 0.0f;
    float v1108 = 0.0f;
    float v2956 = 0.0f;
    float v2961 = 0.0f;
    uint v1088 = 0u;
    float v1188 = 0.0f;
    float v2966 = 0.0f;
    float v1208 = 0.0f;
    float v1212 = 0.0f;
    float v1216 = 0.0f;
    float v5003 = 0.0f;
    float v3407 = 0.0f;
    float v5001 = 0.0f;
    float v1196 = 0.0f;
    bool v5134 = false;
    float v5000 = 0.0f;
    float v4987 = 0.0f;
    bool v5010 = false;
    float v4994 = 0.0f;
    bool v5006 = false;
    float v5257 = 0.0f;
    float v4958 = 0.0f;
    float v4999 = 0.0f;
    bool v5020 = false;
    float v5018 = 0.0f;
    float v4851 = 0.0f;
    float v4858 = 0.0f;
    float v4865 = 0.0f;
    bool v5126 = false;
    uint v5478 = 0u;
    float v5511 = 0.0f;
    float v5487 = 0.0f;
    float v5485 = 0.0f;
    float v5489 = 0.0f;
    bool v1293 = false;
    uint v5513 = 0u;
    float v5608 = 0.0f;
    float v5607 = 0.0f;
    uint v5522 = 0u;
    float v5623 = 0.0f;
    uint v5524 = 0u;
    uint v5530 = 0u;
    float v5525 = 0.0f;
    float v5527 = 0.0f;
    float v5612 = 0.0f;
    uint v5539 = 0u;
    float v5638 = 0.0f;
    float v5639 = 0.0f;
    float v5640 = 0.0f;
    float v5641 = 0.0f;
    uint v5541 = 0u;
    uint v5543 = 0u;
    uint v5545 = 0u;
    uint v5547 = 0u;
    uint v5549 = 0u;
    uint v5551 = 0u;
    float v5704 = 0.0f;
    float v5701 = 0.0f;
    float v5688 = 0.0f;
    float v5703 = 0.0f;
    float v5702 = 0.0f;
    float v5494 = 0.0f;
    float v5692 = 0.0f;
    uint v5554 = 0u;
    uint v5556 = 0u;
    uint v5558 = 0u;
    uint v5560 = 0u;
    uint v5562 = 0u;
    float v5499 = 0.0f;
    float v5696 = 0.0f;
    uint v5565 = 0u;
    uint v5567 = 0u;
    uint v5569 = 0u;
    uint v5571 = 0u;
    uint v5573 = 0u;
    float v5504 = 0.0f;
    float v5700 = 0.0f;
    uint v5576 = 0u;
    uint v5578 = 0u;
    uint v5580 = 0u;
    uint v5582 = 0u;
    uint v5584 = 0u;
    float v5509 = 0.0f;
    uint v5587 = 0u;
    float v5606 = 0.0f;
    float v3393 = 0.0f;
    float v3406 = 0.0f;
    float v5412 = 0.0f;
    bool v5430 = false;
    float v5418 = 0.0f;
    bool v5435 = false;
    float v5423 = 0.0f;
    bool v5439 = false;
    float v4898 = 0.0f;
    float v5012 = 0.0f;
    float v5008 = 0.0f;
    float v5022 = 0.0f;
    float v1202 = 0.0f;
    float v5345 = 0.0f;
    float v5360 = 0.0f;
    float v5364 = 0.0f;
    bool v4719 = false;
    float v5228 = 0.0f;
    float v6561 = 0.0f;
    float v6559 = 0.0f;
    float v6565 = 0.0f;
    float v6563 = 0.0f;
    float v6657 = 0.0f;
    bool v3392 = false;
    float v6653 = 0.0f;
    float v6661 = 0.0f;
    float v1672 = 0.0f;
    bool v5319 = false;
    float v5379 = 0.0f;
    float v1668 = 0.0f;
    bool v5314 = false;
    float v1649 = 0.0f;
    bool v5330 = false;
    float v5374 = 0.0f;
    float v5428 = 0.0f;
    float v5158 = 0.0f;
    float v5141 = 0.0f;
    float v5433 = 0.0f;
    float v5145 = 0.0f;
    float v5437 = 0.0f;
    float v5149 = 0.0f;
    float v5441 = 0.0f;
    float v5154 = 0.0f;
    float v5162 = 0.0f;
    float v1622 = 0.0f;
    float v1627 = 0.0f;
    float v1632 = 0.0f;
    float v5205 = 0.0f;
    float v5206 = 0.0f;
    float v5207 = 0.0f;
    float v6840 = 0.0f;
    float v6861 = 0.0f;
    float v6862 = 0.0f;
    float v6863 = 0.0f;
    float v6842 = 0.0f;
    float v6843 = 0.0f;
    float v6844 = 0.0f;
    float v928 = 0.0f;
    float v6827 = 0.0f;
    float v981 = 0.0f;
    float v979 = 0.0f;
    float v7070 = 0.0f;
    float v977 = 0.0f;
    float v7024 = 0.0f;
    float v7076 = 0.0f;
    float v7062 = 0.0f;
    bool v394 = false;
    float v536 = 0.0f;
    bool v7066 = false;
    float v543 = 0.0f;
    uint v7346 = 0u;
    uint v247 = 0u;
    uint v248 = 0u;
    float v7019 = 0.0f;
    float v7056 = 0.0f;
    float v7039 = 0.0f;
    uint v7357 = 0u;
    uint v7335 = 0u;
    float v926 = 0.0f;
    float v6859 = 0.0f;
    float v888 = 0.0f;
    float v7433 = 0.0f;
    bool v7436 = false;
    float v7443 = 0.0f;
    bool v7446 = false;
    uint v7464 = 0u;
    uint v7473 = 0u;
    uint v7484 = 0u;
    float v7578 = 0.0f;
    float v7546 = 0.0f;
    float v7558 = 0.0f;
    float v7552 = 0.0f;
    float v575 = 0.0f;
    uint v7565 = 0u;
    uint v7571 = 0u;
    uint v7577 = 0u;
    float v921 = 0.0f;
    float v7752 = 0.0f;
    uint v495 = 0u;
    uint v496 = 0u;
    uint v7738 = 0u;
    uint v7740 = 0u;
    uint v7741 = 0u;
    float v7739 = 0.0f;
    float v7749 = 0.0f;
    float v7750 = 0.0f;
    uint v712 = 0u;
    float v571 = 0.0f;
    uint v7381 = 0u;
    uint v6828 = 0u;
    uint v7387 = 0u;
    float v7079 = 0.0f;
    float v7078 = 0.0f;
    float v7085 = 0.0f;
    float v7083 = 0.0f;
    float v7081 = 0.0f;
    float v7088 = 0.0f;
    uint v7087 = 0u;
    uint v7025 = 0u;
    uint v7077 = 0u;
    uint v7063 = 0u;
    uint v7298 = 0u;
    float v6960 = 0.0f;
    float v2794 = 0.0f;
    float v2787 = 0.0f;
    float v4295 = 0.0f;
    float v4317 = 0.0f;
    float v4323 = 0.0f;
    float v3865 = 0.0f;
    float v3864 = 0.0f;
    float v4319 = 0.0f;
    float v4318 = 0.0f;
    float v4540 = 0.0f;
    float v4514 = 0.0f;
    float v4539 = 0.0f;
    float v3800 = 0.0f;
    float v3802 = 0.0f;
    float v4969 = 0.0f;
    float v4982 = 0.0f;
    float v4975 = 0.0f;
    uint v6307 = 0u;
    float v6301 = 0.0f;
    float v6295 = 0.0f;
    float v6290 = 0.0f;
    uint v7334 = 0u;
    uint v7363 = 0u;
    uint v7450 = 0u;
    uint v7492 = 0u;
    uint v7559 = 0u;
    uint v7553 = 0u;
    uint v7547 = 0u;
    uint v1 = _gid.x;
    uint v5 = ud[1].w;
    uint v6 = (v1 + v5);
    uint v7 = _gtid.x;
    uint v8 = _gtid.y;
    v9 = ud[1].y;
    v10 = ud[1].x;
    uint v11 = (v10 + 3232u);
    uint v12 = (v11 >> 5u);
    uint v13 = (v12 << 2u);
    uint v16 = v13;
    float4 v17 = float4(asfloat(sr252.Load(v16)), 0.0f, 0.0f, 0.0f);
    float v18 = v17.x;
    uint v20 = asuint(v18);
    uint v21 = (v20 >> 31u);
    bool v22 = (v21 != 0u);
    uint v23 = (v22 ? HEAP_VIEW_SLOT : v20);
    uint v24 = (v20 << 4u);
    v25 = (v22 ? v24 : 0u);
    v26 = min(v23, NULL_SLOT);
    uint v29 = (v25 + 432u);
    uint v30 = min(v29, 2147483584u);
    float4 v31 = asfloat(h_ByteAddressBuffer(v26).Load4(v30));
    float v32 = v31.x;
    float v34 = v31.y;
    uint v36 = (v25 + 2400u);
    uint v37 = min(v36, 2147483584u);
    v38 = asfloat(h_ByteAddressBuffer(v26).Load4(v37));
    float v39 = v38.w;
    v41 = asuint(v39);
    uint v42 = (v25 + 2416u);
    uint v43 = min(v42, 2147483584u);
    float4 v44 = asfloat(h_ByteAddressBuffer(v26).Load4(v43));
    float v45 = v44.x;
    uint v47 = asuint(v45);
    float v48 = v44.y;
    uint v50 = asuint(v48);
    uint v51 = (v9 + 64u);
    uint v52 = (v51 >> 5u);
    uint v53 = (v52 << 2u);
    uint v54 = v53;
    float4 v55 = float4(asfloat(sr252.Load(v54)), 0.0f, 0.0f, 0.0f);
    float v56 = v55.x;
    uint v58 = asuint(v56);
    uint v59 = (v58 >> 31u);
    bool v60 = (v59 != 0u);
    uint v61 = (v60 ? HEAP_VIEW_SLOT : v58);
    uint v62 = (v58 << 4u);
    v63 = min(v61, NULL_SLOT);
    uint v66 = min(v58, 2097151u);
    uint v67 = (v66 << 2u);
    uint v70 = v67;
    float4 v71 = float4(asfloat(sr253.Load(v70)), 0.0f, 0.0f, 0.0f);
    float v72 = v71.x;
    uint v74 = asuint(v72);
    v75 = (v60 ? v62 : v74);
    uint _t2 = 32u;
    uint _t1 = _t2 + v75;
    float4 _cl1 = asfloat(h_ByteAddressBuffer(v63).Load4(min((_t1 < v75) ? _t2 : _t1, 2147483584u)));
    float v81 = _cl1.z;
    float v88 = _cl1.w;
    uint v93 = (v75 + 48u);
    float4 v94 = float4(asfloat(h_ByteAddressBuffer(v63).Load(v93)), 0.0f, 0.0f, 0.0f);
    float v95 = v94.x;
    uint v100 = (v75 + 68u);
    float2 _cl2 = asfloat(h_ByteAddressBuffer(v63).Load2(v100));
    float v102 = _cl2.x;
    float v109 = _cl2.y;
    uint v111 = (v10 + 288u);
    uint v112 = (v111 >> 5u);
    uint v113 = (v112 << 2u);
    uint v114 = v113;
    float4 v115 = float4(asfloat(sr252.Load(v114)), 0.0f, 0.0f, 0.0f);
    float v116 = v115.x;
    uint v118 = asuint(v116);
    uint v119 = (v118 >> 31u);
    bool v120 = (v119 != 0u);
    uint v121 = (v120 ? HEAP_VIEW_SLOT : v118);
    uint v122 = (v118 << 4u);
    v123 = min(v121, NULL_SLOT);
    uint v126 = min(v118, 2097151u);
    uint v127 = (v126 << 2u);
    uint v128 = v127;
    float4 v129 = float4(asfloat(sr253.Load(v128)), 0.0f, 0.0f, 0.0f);
    float v130 = v129.x;
    uint v132 = asuint(v130);
    v133 = (v120 ? v122 : v132);
    uint v137 = (v133 + 900u);
    float2 _cl3 = asfloat(h_ByteAddressBuffer(v123).Load2(v137));
    float v139 = _cl3.x;
    uint v141 = asuint(v139);
    float v147 = _cl3.y;
    uint v149 = asuint(v147);
    uint v153 = (v75 + 16u);
    float4 _cl0 = asfloat(h_ByteAddressBuffer(v63).Load4(v153));
    float v155 = _cl0.x;
    float v162 = _cl0.y;
    float v169 = _cl0.z;
    float v176 = _cl0.w;
    float v183 = _cl1.x;
    float v190 = _cl1.y;
    uint v192 = (v47 * v50);
    uint v193 = (v192 * 18u);
    uint v194 = (v141 + 4294967295u);
    uint v195 = (v193 + v6);
    uint v196 = (v149 + 4294967295u);
    uint v197 = (v9 + 32u);
    uint v198 = (v197 >> 5u);
    uint v199 = (v198 << 2u);
    uint v200 = v199;
    float4 v201 = float4(asfloat(sr252.Load(v200)), 0.0f, 0.0f, 0.0f);
    float v202 = v201.x;
    uint v204 = asuint(v202);
    uint v205 = min(v204, NULL_SLOT);
    uint v208 = min(v195, 134217727u);
    float4 v209 = h_Buffer_float4(v205).Load(int(v208));
    float v210 = v209.x;
    uint v212 = asuint(v210);
    uint v213 = WaveReadLaneFirst(v212);
    uint v214 = (v213 << 3u);
    uint v215 = ((v213 >> 8u) & 255u);
    uint v216 = (v214 & 2040u);
    uint v217 = (v215 << 2u);
    v218 = (v217 + v8);
    v219 = (v216 + v7);
    uint v220 = (v218 << 1u);
    uint v221 = (v9 + 160u);
    uint v222 = (v221 >> 5u);
    uint v223 = (v222 << 2u);
    uint v224 = v223;
    float4 v225 = float4(asfloat(sr252.Load(v224)), 0.0f, 0.0f, 0.0f);
    float v226 = v225.x;
    uint v228 = asuint(v226);
    uint v229 = min(v228, NULL_SLOT);
    float4 v232 = h_Texture2D_float4(v229).Load(int3(int(v219), int(v218), int(0u)));
    float v233 = v232.x;
    v234 = v232.y;
    uint v236 = (v219 << 1u);
    uint64_t v237 = uint64_t(v219);
    uint64_t v238 = (2863311531ull * v237);
    uint64_t v239 = (v238 >> 32ull);
    uint v240 = uint(v239);
    uint64_t v241 = uint64_t(v218);
    uint64_t v242 = (2863311531ull * v241);
    uint64_t v243 = (v242 >> 32ull);
    uint v244 = uint(v243);
    uint v245 = (1u | v220);
    uint v246 = (1u | v236);
    v247 = (v240 >> 1u);
    v248 = (v244 >> 1u);
    uint v249 = (v247 << 1u);
    uint v250 = (v249 + v247);
    uint v251 = (v248 << 1u);
    uint v252 = (v251 + v248);
    uint v253 = (1u + v250);
    float4 v254 = h_Texture2D_float4(v229).Load(int3(int(v250), int(v252), int(0u)));
    float v255 = v254.y;
    uint v257 = (2u + v250);
    uint v258 = (1u + v252);
    uint v259 = (2u + v252);
    float4 v260 = h_Texture2D_float4(v229).Load(int3(int(v253), int(v252), int(0u)));
    float v261 = v260.y;
    float4 v263 = h_Texture2D_float4(v229).Load(int3(int(v257), int(v252), int(0u)));
    float v264 = v263.y;
    float4 v266 = h_Texture2D_float4(v229).Load(int3(int(v250), int(v258), int(0u)));
    float v267 = v266.y;
    float4 v269 = h_Texture2D_float4(v229).Load(int3(int(v253), int(v258), int(0u)));
    float v270 = v269.y;
    uint v272 = uint(v233);
    bool v273 = (1u == v272);
    bool v274 = (2u == v272);
    bool v275 = (3u == v272);
    bool v276 = (v274 || v273);
    uint v277 = (v276 ? v246 : v236);
    bool v278 = (v275 || v274);
    v279 = (v278 ? v245 : v220);
    float4 v280 = h_Texture2D_float4(v229).Load(int3(int(v250), int(v259), int(0u)));
    float v281 = v280.y;
    float4 v283 = h_Texture2D_float4(v229).Load(int3(int(v257), int(v258), int(0u)));
    float v284 = v283.y;
    float4 v286 = h_Texture2D_float4(v229).Load(int3(int(v253), int(v259), int(0u)));
    float v287 = v286.y;
    v289 = (v275 ? v236 : v277);
    float v290 = float(v279);
    float4 v291 = h_Texture2D_float4(v229).Load(int3(int(v257), int(v259), int(0u)));
    float v292 = v291.y;
    float v297 = max(0.0f, v255);
    float v299 = float(v289);
    float v300 = (0.5f + v290);
    float v307 = max(v297, v261);
    float v315 = max(v307, v264);
    float v317 = (0.5f + v299);
    v318 = (v34 * v300);
    float v325 = max(v315, v267);
    float v333 = max(v325, v270);
    v335 = (v32 * v317);
    float v336 = (v109 * v318);
    float v337 = (v102 * v335);
    uint v338 = uint(v336);
    float v339 = mad(v335, 2.0f, -1.0f);
    uint v340 = uint(v337);
    uint v341 = (v338 >> 4u);
    uint v342 = (15u & v338);
    uint v343 = min(v194, v340);
    uint v344 = min(v196, v341);
    uint v345 = (v10 + 2272u);
    uint v346 = (v345 >> 5u);
    uint v347 = (v346 << 2u);
    uint v348 = v347;
    float4 v349 = float4(asfloat(sr252.Load(v348)), 0.0f, 0.0f, 0.0f);
    float v350 = v349.x;
    uint v352 = asuint(v350);
    uint v353 = min(v352, NULL_SLOT);
    uint4 v356 = h_Texture2D_uint4(v353).Load(int3(int(v343), int(v344), int(0u)));
    uint v357 = v356.x;
    float v364 = max(v333, v284);
    float v372 = max(v364, v281);
    float v374 = mad(v318, -2.0f, 1.0f);
    float v381 = max(v372, v287);
    float v389 = max(v381, v292);
    float v390 = mad(v374, v162, v169);
    float v391 = mad(v374, v183, v190);
    float v392 = mad(v374, v88, v95);
    uint v393 = (1u << v342);
    v394 = (v234 == v389);
    v395 = mad(v155, v339, v390);
    v396 = mad(v176, v339, v391);
    v397 = mad(v81, v339, v392);
    uint v398 = (v357 & v393);
    bool v399 = (0u != v398);
    if (v399)
    {
        uint v402 = (v9 + 128u);
        uint v403 = (v402 >> 5u);
        uint v404 = (v403 << 2u);
        uint v405 = v404;
        float4 v406 = float4(asfloat(sr252.Load(v405)), 0.0f, 0.0f, 0.0f);
        float v407 = v406.x;
        uint v409 = asuint(v407);
        uint v410 = min(v409, NULL_SLOT);
        float4 v415 = h_Texture2D_float4(v410).GatherRed(s0, float2(v335, v318));
        float v416 = v415.x;
        float v418 = v415.y;
        float v420 = v415.z;
        float v422 = v415.w;
        float v429 = min(v416, v418);
        float v436 = min(v429, v420);
        v443 = min(v436, v422);
        bool v444 = (0.0f < v443);
        if (v444)
        {
            uint v450 = (v75 + 8u);
            float2 _cl4 = asfloat(h_ByteAddressBuffer(v63).Load2(v450));
            float v452 = _cl4.x;
            float v459 = _cl4.y;
            float v461 = (v459 + 1.0f);
            float v462 = (v461 - v443);
            float v463 = (1.0f / v462);
            float v464 = (v452 * v463);
            bool v465 = (v452 == 0.0f);
            bool v466 = (v463 == 0.0f);
            bool v467 = (v465 || v466);
            float v468 = (v467 ? 0.0f : v464);
            float v473 = max(0.0f, v468);
            uint v474 = asuint(v473);
            v476 = v474;
        }
        else
        {
            v476 = 0u;
        }
    }
    else
    {
        v476 = 0u;
    }
    float v477 = (v396 * v396);
    float v478 = mad(v395, v395, v477);
    v479 = mad(v397, v397, v478);
    float v482 = (4.0f * v479);
    uint v483 = (v9 + 640u);
    uint v484 = (v483 >> 5u);
    uint v485 = (v484 << 2u);
    uint v486 = v485;
    float4 v487 = float4(asfloat(sr252.Load(v486)), 0.0f, 0.0f, 0.0f);
    float v488 = v487.x;
    uint v490 = asuint(v488);
    uint v491 = (v490 >> 31u);
    bool v492 = (v491 != 0u);
    uint v493 = (v492 ? HEAP_VIEW_SLOT : v490);
    uint v494 = (v490 << 4u);
    v495 = (v492 ? v494 : 0u);
    v496 = min(v493, NULL_SLOT);
    uint v499 = (v495 + 192u);
    uint v500 = min(v499, 2147483584u);
    float4 v501 = asfloat(h_ByteAddressBuffer(v496).Load4(v500));
    v502 = v501.x;
    v504 = v501.y;
    v506 = v501.z;
    uint v508 = (v10 + 256u);
    uint v509 = (v508 >> 5u);
    uint v510 = (v509 << 2u);
    uint v511 = v510;
    float4 v512 = float4(asfloat(sr252.Load(v511)), 0.0f, 0.0f, 0.0f);
    float v513 = v512.x;
    uint v515 = asuint(v513);
    uint v516 = (v515 >> 31u);
    bool v517 = (v516 != 0u);
    uint v518 = (v517 ? HEAP_VIEW_SLOT : v515);
    uint v519 = (v515 << 4u);
    v520 = min(v518, NULL_SLOT);
    uint v523 = min(v515, 2097151u);
    uint v524 = (v523 << 2u);
    uint v525 = v524;
    float4 v526 = float4(asfloat(sr253.Load(v525)), 0.0f, 0.0f, 0.0f);
    float v527 = v526.x;
    uint v529 = asuint(v527);
    v530 = (v517 ? v519 : v529);
    uint v534 = (v530 + 592u);
    float4 _cl5 = asfloat(h_ByteAddressBuffer(v520).Load4(v534));
    v536 = _cl5.x;
    v543 = _cl5.y;
    v550 = _cl5.z;
    v557 = _cl5.w;
    uint v559 = (v25 + 992u);
    uint v560 = min(v559, 2147483584u);
    float4 v561 = asfloat(h_ByteAddressBuffer(v26).Load4(v560));
    v562 = v561.x;
    float v564 = v561.y;
    v566 = v561.z;
    uint v568 = (v25 + 2320u);
    uint v569 = min(v568, 2147483584u);
    float4 v570 = asfloat(h_ByteAddressBuffer(v26).Load4(v569));
    v571 = v570.y;
    v573 = v570.z;
    v575 = v570.w;
    v577 = (0.0f - v502);
    float v578 = (asfloat(0x80000000u) - v504);
    float v579 = (v578 - v557);
    float v580 = (asfloat(0x80000000u) - v502);
    float v581 = (v580 - v550);
    float v582 = (asfloat(0x80000000u) - v506);
    float v583 = (v573 + v582);
    float v584 = (v564 + v573);
    v585 = (0.0f - v504);
    float v586 = (v579 * v579);
    float v587 = (v581 * v581);
    float v588 = (v583 * v583);
    v591 = (v396 == 0.0f);
    float v593 = (v579 * v396);
    float v594 = (v584 * v584);
    v595 = (0.0f - v506);
    float v596 = (v586 + v587);
    float v597 = mad(v581, v395, v593);
    float v598 = (v588 + v596);
    float v599 = mad(v583, v397, v597);
    float v600 = (v599 * 2.0f);
    float v601 = (v598 - v594);
    float v606 = (v601 * v482);
    float v607 = (asfloat(0x80000000u) - v606);
    float v608 = mad(v600, v600, v607);
    bool v609 = (0.0f > v608);
    bool v610 = (v479 != 0.0f);
    v611 = (v609 ? false : v610);
    float v612 = sqrt(v608);
    float v613 = (v479 + v479);
    float v614 = (v611 ? v613 : -1.0f);
    float v615 = (1.0f / v614);
    float v616 = (v611 ? v615 : v608);
    float v617 = (asfloat(0x80000000u) - v600);
    float v618 = (v611 ? v612 : -1.0f);
    float v619 = (v617 - v618);
    float v620 = (v611 ? v619 : v588);
    float v621 = (v618 - v600);
    float v622 = (v620 * v616);
    bool v623 = (v620 == 0.0f);
    bool v624 = (v616 == 0.0f);
    bool v625 = (v623 || v624);
    v626 = (v625 ? 0.0f : v622);
    float v627 = (v611 ? v621 : -1.0f);
    float v628 = (v627 * v616);
    bool v629 = (v627 == 0.0f);
    bool v630 = (v629 || v624);
    v631 = (v630 ? 0.0f : v628);
    uint v632 = asuint(v631);
    v633 = (v611 ? v632 : 3212836864u);
    float v636 = (0.00100000005f * v595);
    float v639 = (0.00100000005f * v577);
    float v642 = (0.00100000005f * v585);
    uint v643 = (v10 + 3168u);
    uint v644 = (v643 >> 5u);
    uint v645 = (v644 << 2u);
    uint v646 = v645;
    float4 v647 = float4(asfloat(sr252.Load(v646)), 0.0f, 0.0f, 0.0f);
    float v648 = v647.x;
    uint v650 = asuint(v648);
    uint v651 = (v650 >> 31u);
    bool v652 = (v651 != 0u);
    uint v653 = (v652 ? HEAP_VIEW_SLOT : v650);
    uint v654 = (v650 << 4u);
    v655 = (v652 ? v654 : 0u);
    v656 = min(v653, NULL_SLOT);
    uint v659 = (v655 + 32u);
    uint v660 = min(v659, 2147483584u);
    float4 v661 = asfloat(h_ByteAddressBuffer(v656).Load4(v660));
    v662 = v661.x;
    float v664 = v661.y;
    float v666 = v661.z;
    float v668 = v661.w;
    float v670 = (v636 - v668);
    float v671 = (v639 - v664);
    float v672 = (v642 - v666);
    float v673 = (v662 + v670);
    float v674 = (v671 * v671);
    float v675 = (v672 * v672);
    float v679 = (v672 * v396);
    float v680 = (v673 * v673);
    float v681 = (v675 + v674);
    float v682 = (v662 * v662);
    float v683 = mad(v671, v395, v679);
    float v684 = (v680 + v681);
    float v685 = mad(v673, v397, v683);
    float v686 = (v685 * 2.0f);
    float v687 = (v684 - v682);
    float v691 = (v687 * v482);
    float v692 = (asfloat(0x80000000u) - v691);
    float v693 = mad(v686, v686, v692);
    bool v694 = (0.0f > v693);
    bool v695 = (v694 ? false : v610);
    float v696 = sqrt(v693);
    float v697 = (v695 ? v696 : v691);
    float v698 = (v695 ? v613 : -1000.0f);
    float v699 = (1.0f / v698);
    float v700 = (asfloat(0x80000000u) - v686);
    float v701 = (v700 - v696);
    v702 = (v695 ? v701 : v693);
    float v703 = (v697 - v686);
    float v704 = (v695 ? v703 : v691);
    float v705 = (v695 ? v699 : -1000.0f);
    float v706 = (v704 * v705);
    bool v707 = (v704 == 0.0f);
    bool v708 = (v705 == 0.0f);
    bool v709 = (v707 || v708);
    float v710 = (v709 ? 0.0f : v706);
    v711 = (v695 ? v710 : v691);
    v712 = asuint(v711);
    float v713 = (v701 * v699);
    bool v714 = (v701 == 0.0f);
    bool v715 = (v714 || v708);
    float v716 = (v715 ? 0.0f : v713);
    float v717 = (1000.0f * v710);
    float v718 = (1000.0f * v716);
    uint v719 = asuint(v718);
    v720 = (v695 ? v719 : 3296329728u);
    v721 = (v695 ? v718 : -1000.0f);
    v722 = (v695 ? v717 : -1000.0f);
    bool v723 = (0.0f < v722);
    bool v724 = (!(0.0f < v721));
    v725 = (v723 ? v724 : true);
    if (v725)
    {
        uint _t3 = v712;
        uint _t4 = v720;
        v757 = _t3;
        v758 = _t4;
    }
    else
    {
        uint v730 = (v75 + 56u);
        float4 v731 = float4(asfloat(h_ByteAddressBuffer(v63).Load(v730)), 0.0f, 0.0f, 0.0f);
        float v732 = v731.x;
        bool v734 = (v732 < v234);
        float v741 = min(v234, v721);
        float v749 = min(v741, v722);
        float v750 = (v734 ? v749 : v711);
        uint v751 = asuint(v750);
        uint v752 = (v734 ? 0u : v720);
        bool v753 = (!(v732 < v234));
        uint v754 = (v753 ? 1u : v752);
        uint _t5 = v751;
        uint _t6 = v754;
        v757 = _t5;
        v758 = _t6;
    }
    uint v759 = (v725 ? 1u : v758);
    bool v760 = (0u != v759);
    float v761 = (v611 ? v626 : -1.0f);
    float v762 = (v611 ? v631 : -1.0f);
    float v771 = max(v761, v762);
    float v772 = (v760 ? v771 : v702);
    bool v774 = (0.0f < v762);
    bool v775 = (0.0f < v761);
    float v781 = min(v234, v772);
    uint v782 = asuint(v781);
    uint v783 = (v760 ? v782 : v633);
    bool v784 = (v774 && v760);
    bool v785 = (v775 ? v760 : v784);
    uint v786 = (v785 ? v783 : 0u);
    uint v787 = (v760 ? v786 : v757);
    uint v788 = (v10 + 3200u);
    uint v789 = (v788 >> 5u);
    uint v790 = (v789 << 2u);
    uint v791 = v790;
    float4 v792 = float4(asfloat(sr252.Load(v791)), 0.0f, 0.0f, 0.0f);
    float v793 = v792.x;
    uint v795 = asuint(v793);
    uint v796 = (v795 >> 31u);
    bool v797 = (v796 != 0u);
    uint v798 = (v797 ? HEAP_VIEW_SLOT : v795);
    uint v799 = (v795 << 4u);
    uint v800 = (v797 ? v799 : 0u);
    uint v801 = min(v798, NULL_SLOT);
    uint v804 = min(v800, 2147483584u);
    float4 v805 = asfloat(h_ByteAddressBuffer(v801).Load4(v804));
    float v806 = v805.z;
    float v808 = v805.w;
    uint v810 = (63u & v289);
    uint v811 = (v25 + 1200u);
    uint v812 = min(v811, 2147483584u);
    float4 v813 = asfloat(h_ByteAddressBuffer(v26).Load4(v812));
    float v814 = v813.x;
    uint v816 = (v25 + 2048u);
    uint v817 = min(v816, 2147483584u);
    float4 v818 = asfloat(h_ByteAddressBuffer(v26).Load4(v817));
    v819 = v818.y;
    float v821 = v818.z;
    v824 = v818.w;
    uint v826 = uint(int(v814));
    float v827 = asfloat(v787);
    v833 = min(v821, v827);
    uint v835 = WaveReadLaneFirst(v826);
    uint v836 = (63u & v279);
    uint v837 = uint(int(v835) >> int(31u));
    uint v838 = (v10 + 2400u);
    uint v839 = (v838 >> 5u);
    uint v840 = (v839 << 2u);
    uint v841 = v840;
    float4 v842 = float4(asfloat(sr252.Load(v841)), 0.0f, 0.0f, 0.0f);
    float v843 = v842.x;
    uint v845 = asuint(v843);
    uint v846 = min(v845, NULL_SLOT);
    float4 v849 = h_Texture2DArray_float4(v846).Load(int4(int(v810), int(v836), int(0u), int(0u)));
    float v850 = v849.x;
    float v855 = (v806 * v335);
    float v860 = (v808 * v318);
    uint64_t v861 = uint64_t(v835);
    uint64_t v862 = uint64_t(v837);
    uint64_t v863 = (v862 << 32ull);
    uint64_t v864 = (v861 | v863);
    uint64_t v865 = (v864 << 2ull);
    uint v866 = uint(v865);
    uint v867 = uint(v855);
    uint v868 = uint(v860);
    uint v869 = (v41 & 512u);
    uint v870 = (v866 >> 2u);
    bool v871 = (v870 > 69u);
    uint v872 = (v871 ? 69u : v870);
    uint v874 = g_code[v872];
    uint v876 = (v9 + 192u);
    uint v877 = (v876 >> 5u);
    uint v878 = (v877 << 2u);
    uint v879 = v878;
    float4 v880 = float4(asfloat(sr252.Load(v879)), 0.0f, 0.0f, 0.0f);
    float v881 = v880.x;
    uint v883 = asuint(v881);
    uint v884 = min(v883, NULL_SLOT);
    float4 v887 = h_Texture2D_float4(v884).Load(int3(int(v867), int(v868), int(0u)));
    v888 = v887.x;
    float v889 = float(int(v874));
    v890 = ((v41 >> 9u) & 1u);
    bool v891 = (v869 == 0u);
    float v894 = (0.25f * v889);
    float v895 = (v894 + v850);
    float v896 = frac(v895);
    bool v897 = (v896 >= 1.0f);
    v898 = (v897 ? 0.99999994f : v896);
    if (v891)
    {
        uint _t7 = 4294967295u;
        uint _t8 = v890;
        v919 = _t7;
        v920 = _t8;
    }
    else
    {
        uint v900 = (v9 + 256u);
        uint v901 = (v900 >> 5u);
        uint v902 = (v901 << 2u);
        uint v903 = v902;
        float4 v904 = float4(asfloat(sr252.Load(v903)), 0.0f, 0.0f, 0.0f);
        float v905 = v904.x;
        uint v907 = asuint(v905);
        uint v908 = min(v907, NULL_SLOT);
        float4 v911 = h_Texture2D_float4(v908).Load(int3(int(v219), int(v218), int(0u)));
        float v912 = v911.x;
        uint v913 = asuint(v912);
        bool v914 = (4294967295u != v913);
        uint v915 = (v914 ? 1u : 0u);
        uint v916 = (v890 & v915);
        uint _t9 = v913;
        uint _t10 = v916;
        v919 = _t9;
        v920 = _t10;
    }
    v921 = asfloat(v476);
    v922 = (v921 <= v833);
    uint v923 = (v25 + 1040u);
    uint v924 = min(v923, 2147483584u);
    float4 v925 = asfloat(h_ByteAddressBuffer(v26).Load4(v924));
    v926 = v925.z;
    v928 = v925.w;
    v930 = (v926 < 1.0f);
    bool v931 = (!(v921 <= v833));
    bool v932 = (v930 ? v931 : true);
    uint _t11;
    if (v932) {
        _t11 = 7398u;
    } else {
        _t11 = 933u;
    }
    if (_t11 == 933u)
    {
        float v934 = rsqrt(v479);
        float v935 = (v934 * v396);
        bool v936 = (v934 == 0.0f);
        bool v937 = (v936 || v591);
        v938 = (v937 ? 0.0f : v935);
        float v939 = (v934 * v395);
        bool v940 = (v395 == 0.0f);
        bool v941 = (v936 || v940);
        v942 = (v941 ? 0.0f : v939);
        float v943 = (v934 * v397);
        bool v944 = (v397 == 0.0f);
        bool v945 = (v936 || v944);
        v946 = (v945 ? 0.0f : v943);
        uint v947 = (v25 + 1136u);
        uint v948 = min(v947, 2147483584u);
        float4 v949 = asfloat(h_ByteAddressBuffer(v26).Load4(v948));
        float v950 = v949.x;
        float v952 = v949.y;
        uint v954 = (v25 + 1168u);
        uint v955 = min(v954, 2147483584u);
        float4 v956 = asfloat(h_ByteAddressBuffer(v26).Load4(v955));
        v957 = v956.x;
        v959 = v956.y;
        v961 = v956.z;
        uint v963 = (v25 + 2016u);
        uint v964 = min(v963, 2147483584u);
        float4 v965 = asfloat(h_ByteAddressBuffer(v26).Load4(v964));
        v966 = v965.x;
        v968 = v965.y;
        v970 = v965.z;
        float v972 = v965.w;
        uint v974 = (v25 + 2448u);
        uint v975 = min(v974, 2147483584u);
        float4 v976 = asfloat(h_ByteAddressBuffer(v26).Load4(v975));
        v977 = v976.x;
        v979 = v976.y;
        v981 = v976.z;
        uint v983 = (v25 + 2560u);
        uint v984 = min(v983, 2147483584u);
        float4 v985 = asfloat(h_ByteAddressBuffer(v26).Load4(v984));
        float v986 = v985.x;
        float v988 = v985.y;
        v990 = v985.z;
        v992 = v985.w;
        uint v994 = (v25 + 2848u);
        uint v995 = min(v994, 2147483584u);
        float4 v996 = asfloat(h_ByteAddressBuffer(v26).Load4(v995));
        v997 = v996.x;
        v999 = v996.y;
        uint v1001 = (v655 + 96u);
        uint v1002 = min(v1001, 2147483584u);
        float4 v1003 = asfloat(h_ByteAddressBuffer(v656).Load4(v1002));
        float v1004 = v1003.w;
        float v1006 = (v959 * v938);
        v1007 = (v959 == 0.0f);
        v1008 = (v938 == 0.0f);
        bool v1009 = (v1007 || v1008);
        float v1010 = (v1009 ? 0.0f : v1006);
        float v1011 = (-1.67154002f + v972);
        float v1012 = (5.52825022f + v972);
        float v1013 = (v986 * v986);
        float v1014 = (-0.641583025f + v972);
        float v1015 = mad(v957, v942, v1010);
        float v1016 = (1.0f / v1011);
        float v1017 = (v1004 * v1004);
        float v1018 = (1.0f - v1013);
        float v1019 = (1.0f + v1013);
        float v1020 = mad(v961, v946, v1015);
        float v1021 = (1.0f / v1012);
        float v1022 = (2.0f + v1017);
        float v1023 = (1.0f - v1017);
        float v1024 = (1.0f + v1017);
        float v1025 = max(v1020, -1.0f);
        float v1026 = min(v1025, 1.0f);
        float v1027 = (-0.142908603f * v1016);
        bool v1028 = (v1016 == 0.0f);
        float v1029 = (v1028 ? 0.0f : v1027);
        float v1030 = (1.0f / v1022);
        float v1033 = (0.119366206f * v1023);
        float v1034 = abs(v1026);
        float v1035 = mad(v1034, -0.0187292993f, 0.0742610022f);
        float v1036 = (1.0f - v1034);
        bool v1037 = (!(v1034 >= 0.0f));
        bool v1038 = (0.0f < v1026);
        float v1039 = exp2(v1029);
        float v1040 = mad(v1034, v1035, -0.212114394f);
        float v1041 = (11.964097f * v1021);
        bool v1042 = (v1021 == 0.0f);
        float v1043 = (v1042 ? 0.0f : v1041);
        float v1048 = (v1033 * v1030);
        float v1049 = mad(v1026, v1026, 1.0f);
        float v1050 = sqrt(v1036);
        float v1051 = mad(v1034, v1040, 1.57072878f);
        float v1052 = (5.22961092f - v1043);
        bool v1053 = (v930 && v922);
        bool v1054 = (v1038 && v1053);
        float v1055 = (v1039 * v1039);
        float v1056 = (1.0f / v1014);
        float v1057 = (v1050 * v1051);
        float v1058 = (asfloat(0x80000000u) - v1050);
        float v1059 = mad(v1058, v1051, 3.14159274f);
        float v1060 = (3.91029f + v972);
        float v1061 = (1.0f + v1055);
        float v1062 = exp2(v1052);
        bool v1063 = (v1037 && v1053);
        float v1064 = (0.864296913f * v1056);
        bool v1065 = (v1056 == 0.0f);
        float v1066 = (v1065 ? 0.0f : v1064);
        float v1067 = (1.0f - v1055);
        float v1068 = (v1026 * v1026);
        float v1069 = (1.0f / v1060);
        float v1070 = (v1063 ? v1059 : v1057);
        float v1071 = (2.86478901f * v1070);
        bool v1072 = (v1070 == 0.0f);
        float v1073 = (v1072 ? 0.0f : v1071);
        float v1074 = saturate(v1073);
        float v1075 = (-0.960673332f - v1066);
        float v1076 = (0.0795774683f * v1067);
        bool v1077 = (v1067 == 0.0f);
        float v1078 = (v1077 ? 0.0f : v1076);
        bool v1079 = (!(asfloat(0x80000000u) >= v1026));
        uint v1080 = (v10 + 1088u);
        uint v1081 = (v1080 >> 5u);
        uint v1082 = (v1081 << 2u);
        uint v1083 = v1082;
        float4 v1084 = float4(asfloat(sr252.Load(v1083)), 0.0f, 0.0f, 0.0f);
        float v1085 = v1084.x;
        uint v1087 = asuint(v1085);
        v1088 = min(v1087, NULL_SLOT);
        float v1093 = (v1054 ? 0.4375f : 0.5625f);
        float4 v1094 = h_Texture2D_float4(v1088).SampleLevel(s0, float2(v1093, v1074), 0.0f);
        float v1095 = v1094.x;
        float v1096 = v1094.y;
        float v1097 = v1094.z;
        float v1098 = (3.18372488f * v1069);
        bool v1099 = (v1069 == 0.0f);
        float v1100 = (v1099 ? 0.0f : v1098);
        v1103 = (0.0596831031f * v1049);
        float v1104 = (-0.618820965f - v1100);
        float v1105 = exp2(v1104);
        float v1106 = (v1026 + v1026);
        bool v1107 = (v1079 && v1053);
        v1108 = (asfloat(0x80000000u) - v1106);
        float v1109 = mad(v1108, v1039, v1061);
        float v1110 = mad(v986, v1108, v1019);
        float v1111 = mad(v1004, v1108, v1024);
        float v1112 = (0.333333343f * v1062);
        bool v1113 = (v1062 == 0.0f);
        float v1114 = (v1113 ? 0.0f : v1112);
        float v1115 = (v1105 * v1105);
        float v1116 = log2(v1109);
        float v1117 = (v1107 ? v1059 : v1057);
        float v1118 = (-0.52359879f + v1117);
        float v1119 = (1.0f + v1115);
        float v1120 = log2(v1110);
        float v1121 = (v1115 + v1115);
        float v1122 = (1.0f - v1115);
        float v1123 = mad(v1108, v1105, v1119);
        float v1124 = log2(v1111);
        float v1125 = (1.5f * v1116);
        bool v1126 = (v1116 == 0.0f);
        float v1127 = (v1126 ? 0.0f : v1125);
        float v1128 = (1.0f + v1121);
        float v1129 = (0.0795774683f * v1122);
        bool v1130 = (v1122 == 0.0f);
        float v1131 = (v1130 ? 0.0f : v1129);
        float v1132 = log2(v1123);
        float v1133 = (1.5f * v1120);
        bool v1134 = (v1120 == 0.0f);
        float v1135 = (v1134 ? 0.0f : v1133);
        float v1136 = (v1128 * v1114);
        bool v1137 = (v1128 == 0.0f);
        bool v1138 = (v1114 == 0.0f);
        bool v1139 = (v1137 || v1138);
        float v1140 = (v1139 ? 0.0f : v1136);
        float v1141 = exp2(v1127);
        float v1142 = (1.5f * v1124);
        bool v1143 = (v1124 == 0.0f);
        float v1144 = (v1143 ? 0.0f : v1142);
        float v1145 = (1.0f + v1140);
        float v1146 = (1.5f * v1132);
        bool v1147 = (v1132 == 0.0f);
        float v1148 = (v1147 ? 0.0f : v1146);
        float v1149 = exp2(v1135);
        float v1150 = exp2(v1148);
        float v1151 = exp2(v1144);
        float v1152 = (1.0f / v1150);
        float v1153 = (1.0f / v1149);
        float v1154 = (1.0f / v1141);
        float v1155 = (v1131 * v1152);
        bool v1156 = (v1131 == 0.0f);
        bool v1157 = (v1152 == 0.0f);
        bool v1158 = (v1156 || v1157);
        float v1159 = (v1158 ? 0.0f : v1155);
        float v1160 = exp2(v1075);
        float v1161 = mad(v1068, v1062, 1.0f);
        float v1162 = (v1018 * v1153);
        bool v1163 = (v1018 == 0.0f);
        bool v1164 = (v1153 == 0.0f);
        bool v1165 = (v1163 || v1164);
        float v1166 = (v1165 ? 0.0f : v1162);
        float v1170 = (v1048 * v1049);
        float v1171 = (1.0f / v1145);
        float v1172 = (v1078 * v1154);
        bool v1173 = (v1078 == 0.0f);
        bool v1174 = (v1154 == 0.0f);
        bool v1175 = (v1173 || v1174);
        float v1176 = (v1175 ? 0.0f : v1172);
        float v1177 = (v1159 * v1161);
        bool v1178 = (v1159 == 0.0f);
        bool v1179 = (v1161 == 0.0f);
        bool v1180 = (v1178 || v1179);
        float v1181 = (v1180 ? 0.0f : v1177);
        float v1182 = (0.0795774683f * v1166);
        bool v1183 = (v1166 == 0.0f);
        float v1184 = (v1183 ? 0.0f : v1182);
        float v1185 = (1.9098593f * v1118);
        bool v1186 = (v1118 == 0.0f);
        float v1187 = (v1186 ? 0.0f : v1185);
        v1188 = saturate(v1187);
        float v1189 = (1.0f / v1151);
        float v1190 = (asfloat(0x80000000u) - v1176);
        float v1191 = mad(v1181, v1171, v1190);
        float v1192 = (v988 * v1184);
        bool v1193 = (v988 == 0.0f);
        bool v1194 = (v1184 == 0.0f);
        bool v1195 = (v1193 || v1194);
        v1196 = (v1195 ? 0.0f : v1192);
        float v1197 = (v1170 * v1189);
        bool v1198 = (v1170 == 0.0f);
        bool v1199 = (v1189 == 0.0f);
        bool v1200 = (v1198 || v1199);
        v1201 = (v1200 ? 0.0f : v1197);
        v1202 = mad(v1160, v1191, v1176);
        float v1203 = (v1054 ? v950 : v952);
        v1208 = (v1203 * v1095);
        v1212 = (v1203 * v1096);
        v1216 = (v1203 * v1097);
        uint _t12 = 0u;
        uint _t13 = 0u;
        float _t14 = 0.0f;
        float _t15 = 0.0f;
        float _t16 = 0.0f;
        uint _t17 = v476;
        uint _t18 = 0u;
        float _t19 = 0.0f;
        float _t20 = 0.0f;
        float _t21 = 0.0f;
        float _t22 = 0.0f;
        float _t23 = 0.0f;
        float _t24 = 0.0f;
        uint _t25 = v476;
        uint _t26 = 0u;
        float _t27 = 0.0f;
        float _t28 = 0.0f;
        uint _t29 = 1065353216u;
        uint _t30 = 1065353216u;
        uint _t31 = 1065353216u;
        float _t32 = 0.0f;
        float _t33 = 0.0f;
        float _t34 = 0.0f;
        float _t35 = 1.0f;
        float _t36 = 1.0f;
        float _t37 = 1.0f;
        float _t38 = v571;
        uint _t39 = 1036831949u;
        uint _t40 = 0u;
        float _t41 = 0.0f;
        v1218 = _t12;
        v1219 = _t13;
        v1220 = _t14;
        v1221 = _t15;
        v1222 = _t16;
        v1223 = _t17;
        v1224 = _t18;
        v1225 = _t19;
        v1226 = _t20;
        v1227 = _t21;
        v1228 = _t22;
        v1229 = _t23;
        v1230 = _t24;
        v1231 = _t25;
        v1232 = _t26;
        v1233 = _t27;
        v1234 = _t28;
        v1235 = _t29;
        v1236 = _t30;
        v1237 = _t31;
        v1238 = _t32;
        v1239 = _t33;
        v1240 = _t34;
        v1241 = _t35;
        v1242 = _t36;
        v1243 = _t37;
        v1244 = _t38;
        v1245 = _t39;
        v1246 = _t40;
        v1247 = _t41;
        _t11 = 1217u;
    }
    if (_t11 == 1217u)
    {
        uint _t42 = 0u;
        for (;;)
        {
            v1248 = asfloat(v1223);
            float v1249 = (v833 - v1248);
            float v1250 = (0.0500000007f + v662);
            float v1251 = max(0.00999999978f, v1249);
            float v1253 = asfloat(v1245);
            v1259 = min(v1253, v1251);
            v1260 = mad(v1259, v898, v1248);
            v1267 = min(v1260, v833);
            v1268 = mad(v1267, v396, v585);
            v1269 = mad(v1267, v395, v577);
            v1270 = mad(v1267, v397, v595);
            float v1271 = (v1268 - v557);
            float v1272 = (v1269 - v550);
            float v1273 = (v573 + v1270);
            v1276 = (0.00100000005f * v1268);
            v1279 = (0.00100000005f * v1269);
            float v1280 = (v1271 * v1271);
            float v1281 = mad(v1272, v1272, v1280);
            float v1282 = mad(v1273, v1273, v1281);
            float v1283 = (v1276 * v1276);
            v1284 = mad(0.00100000005f, v1270, v662);
            v1285 = sqrt(v1282);
            float v1286 = mad(v1279, v1279, v1283);
            float v1287 = mad(v1284, v1284, v1286);
            float v1288 = (v1285 - v573);
            v1289 = sqrt(v1287);
            float v1290 = (v1288 - v562);
            v1293 = (v566 == 0.0f);
            float v1295 = (v1290 * v566);
            v1296 = saturate(v1295);
            bool v1297 = (v1250 >= v1289);
            if (v1297) {
                _t42 = 1299u;
            } else {
                _t42 = 1298u;
            }
            if (_t42 == 1298u)
            {
                float _t43 = v1284;
                float _t44 = v1279;
                float _t45 = v1276;
                v1349 = _t43;
                v1350 = _t44;
                v1351 = _t45;
                _t42 = 1348u;
            }
            if (_t42 == 1299u)
            {
                float v1300 = (v1289 - v662);
                float v1302 = (1.0f / v1289);
                float v1303 = (v1276 * v1302);
                bool v1304 = (v1276 == 0.0f);
                bool v1305 = (v1302 == 0.0f);
                bool v1306 = (v1304 || v1305);
                float v1307 = (v1306 ? 0.0f : v1303);
                float v1308 = (v1284 * v1302);
                bool v1309 = (v1284 == 0.0f);
                bool v1310 = (v1309 || v1305);
                float v1311 = (v1310 ? 0.0f : v1308);
                uint v1312 = (v655 + 80u);
                uint v1313 = min(v1312, 2147483584u);
                float4 v1314 = asfloat(h_ByteAddressBuffer(v656).Load4(v1313));
                float v1315 = v1314.x;
                float v1317 = (v1315 - v662);
                float v1329 = max(min(v1300, 0.0500000007f), min(max(v1300, 0.0500000007f), v1317));
                float v1330 = (v1279 * v1302);
                bool v1331 = (v1279 == 0.0f);
                bool v1332 = (v1331 || v1305);
                float v1333 = (v1332 ? 0.0f : v1330);
                float v1334 = (v662 + v1329);
                float v1335 = (v1334 * v1333);
                bool v1336 = (v1334 == 0.0f);
                bool v1337 = (v1333 == 0.0f);
                bool v1338 = (v1336 || v1337);
                float v1339 = (v1338 ? 0.0f : v1335);
                float v1340 = (v1334 * v1307);
                bool v1341 = (v1307 == 0.0f);
                bool v1342 = (v1336 || v1341);
                float v1343 = (v1342 ? 0.0f : v1340);
                float v1344 = (v1334 * v1311);
                bool v1345 = (v1311 == 0.0f);
                bool v1346 = (v1336 || v1345);
                float v1347 = (v1346 ? 0.0f : v1344);
                float _t46 = v1347;
                float _t47 = v1339;
                float _t48 = v1343;
                v1349 = _t46;
                v1350 = _t47;
                v1351 = _t48;
                _t42 = 1348u;
            }
            if (_t42 == 1348u)
            {
                float v1356 = (v824 * v1267);
                float v1357 = sqrt(v1356);
                float v1358 = (v959 * v1351);
                bool v1359 = (v1351 == 0.0f);
                bool v1360 = (v1007 || v1359);
                float v1361 = (v1360 ? 0.0f : v1358);
                float v1362 = mad(v957, v1350, v1361);
                uint v1370 = asuint(asfloat(h_t252_15));
                uint v1371 = min(v1370, NULL_SLOT);
                float4 v1376 = h_Texture3D_float4(v1371).SampleLevel(s1, float3(v335, v318, v1357), 0.0f);
                float v1377 = v1376.x;
                float v1378 = v1376.y;
                float v1379 = v1376.z;
                uint v1387 = asuint(asfloat(h_t252_3));
                uint v1388 = min(v1387, NULL_SLOT);
                float4 v1391 = h_Texture3D_float4(v1388).SampleLevel(s1, float3(v335, v318, v1357), 0.0f);
                float v1392 = v1391.x;
                float v1393 = v1391.y;
                float v1394 = v1391.z;
                float v1395 = mad(v961, v1349, v1362);
                uint v1403 = asuint(asfloat(h_t252_13));
                uint v1404 = min(v1403, NULL_SLOT);
                float4 v1407 = h_Texture3D_float4(v1404).SampleLevel(s1, float3(v335, v318, v1357), 0.0f);
                float v1408 = v1407.x;
                float v1409 = v1407.y;
                float v1410 = v1407.z;
                uint v1418 = asuint(asfloat(h_t252_17));
                uint v1419 = min(v1418, NULL_SLOT);
                float4 v1422 = h_Texture3D_float4(v1419).SampleLevel(s1, float3(v335, v318, v1357), 0.0f);
                float v1423 = v1422.x;
                float v1424 = v1422.y;
                float v1425 = v1422.z;
                uint v1433 = asuint(asfloat(h_t252_14));
                uint v1434 = min(v1433, NULL_SLOT);
                float4 v1437 = h_Texture3D_float4(v1434).SampleLevel(s1, float3(v335, v318, v1357), 0.0f);
                float v1438 = v1437.x;
                float v1439 = v1437.y;
                float v1440 = v1437.z;
                float v1441 = (asfloat(0x80000000u) - v1395);
                float v1442 = mad(v1441, v959, v1351);
                float v1443 = mad(v1441, v957, v1350);
                float v1444 = mad(v1441, v961, v1349);
                bool v1445 = (0.0f < v1395);
                float v1446 = (v1442 * v1442);
                float v1447 = mad(v1443, v1443, v1446);
                float v1448 = mad(v1444, v1444, v1447);
                float v1449 = (1.0f - v662);
                uint v1450 = (v655 + 176u);
                uint v1451 = min(v1450, 2147483584u);
                float4 v1452 = asfloat(h_ByteAddressBuffer(v656).Load4(v1451));
                float v1453 = v1452.y;
                float v1455 = v1452.z;
                float v1457 = v1452.w;
                uint v1459 = (v655 + 192u);
                uint v1460 = min(v1459, 2147483584u);
                float4 v1461 = asfloat(h_ByteAddressBuffer(v656).Load4(v1460));
                float v1462 = v1461.x;
                uint v1464 = (v655 + 224u);
                uint v1465 = min(v1464, 2147483584u);
                float4 v1466 = asfloat(h_ByteAddressBuffer(v656).Load4(v1465));
                float v1467 = v1466.x;
                float v1469 = v1466.y;
                float v1471 = v1466.z;
                float v1473 = sqrt(v1448);
                float v1475 = (v1449 + v1473);
                float v1476 = saturate(v1475);
                float v1478 = (v1445 ? 1.0f : 0.0f);
                float v1485 = max(v1478, v1476);
                float v1489 = (v1467 * v1267);
                float v1490 = saturate(v1489);
                float v1491 = (v1455 - v1490);
                float v1496 = (v1457 * v1491);
                float v1501 = (v1377 * v1103);
                float v1505 = (v1378 * v1103);
                float v1509 = (v1379 * v1103);
                float v1510 = (v1392 * v1201);
                bool v1511 = (v1392 == 0.0f);
                bool v1512 = (v1201 == 0.0f);
                bool v1513 = (v1511 || v1512);
                float v1514 = (v1513 ? 0.0f : v1510);
                float v1515 = (v1393 * v1201);
                bool v1516 = (v1393 == 0.0f);
                bool v1517 = (v1516 || v1512);
                float v1518 = (v1517 ? 0.0f : v1515);
                float v1519 = (v1394 * v1201);
                bool v1520 = (v1394 == 0.0f);
                bool v1521 = (v1520 || v1512);
                float v1522 = (v1521 ? 0.0f : v1519);
                bool v1523 = (v1455 > v1490);
                float v1524 = (v1496 + v1490);
                float v1525 = (v1523 ? v1524 : v1496);
                float v1530 = (v1455 * v1490);
                float v1531 = (v1523 ? v1530 : v1490);
                float v1532 = (1.0f / v1525);
                float v1533 = (v1523 ? v1532 : v1496);
                float v1534 = (v1531 * v1533);
                bool v1535 = (v1531 == 0.0f);
                bool v1536 = (v1533 == 0.0f);
                bool v1537 = (v1535 || v1536);
                float v1538 = (v1537 ? 0.0f : v1534);
                float v1539 = (v1523 ? v1538 : v1490);
                bool v1540 = (!(v1455 > v1490));
                float v1541 = (1.00000095f - v1539);
                uint v1542 = asuint(v1541);
                uint v1543 = (v1540 ? v1542 : v1246);
                float v1544 = (1.0f - v1455);
                float v1545 = (-1.0f + v1539);
                float v1546 = (v1540 ? v1545 : v1539);
                float v1547 = asfloat(v1543);
                float v1548 = (v1547 - v1533);
                float v1549 = (v1540 ? v1548 : v1533);
                float v1550 = (v1540 ? v1544 : v1392);
                float v1551 = (v1550 * v1546);
                bool v1552 = (v1550 == 0.0f);
                bool v1553 = (v1546 == 0.0f);
                bool v1554 = (v1552 || v1553);
                float v1555 = (v1554 ? 0.0f : v1551);
                float v1556 = (v1540 ? v1555 : v1539);
                float v1557 = (1.0f / v1549);
                float v1558 = (v1540 ? v1557 : v1533);
                float v1559 = mad(v1556, v1558, 1.0f);
                float v1560 = (v1540 ? v1559 : v1539);
                float v1561 = (v1514 + v1501);
                float v1562 = (v1522 + v1509);
                float v1563 = (v1518 + v1505);
                float v1564 = saturate(v1560);
                float v1565 = (v1453 + -1.0f);
                float v1566 = mad(v1285, v1469, v1471);
                float v1567 = saturate(v1566);
                float v1568 = mad(v1561, v1485, v1438);
                float v1569 = mad(v1563, v1485, v1439);
                float v1570 = mad(v1562, v1485, v1440);
                float v1571 = mad(v1565, v1564, 1.0f);
                bool v1572 = (v997 > v1296);
                float v1575 = (9.99999975e-05f * v1571);
                float v1576 = v1461.y;
                uint v1578 = (v25 + 2592u);
                uint v1579 = min(v1578, 2147483584u);
                float4 v1580 = asfloat(h_ByteAddressBuffer(v26).Load4(v1579));
                float v1581 = v1580.x;
                float v1583 = v1580.y;
                float v1585 = v1580.z;
                v1587 = v1580.w;
                uint v1589 = (v25 + 1152u);
                uint v1590 = min(v1589, 2147483584u);
                float4 v1591 = asfloat(h_ByteAddressBuffer(v26).Load4(v1590));
                float v1592 = v1591.x;
                v1594 = v1591.y;
                float v1596 = (v1576 - v1462);
                float v1597 = (v1581 * v1568);
                bool v1598 = (v1581 == 0.0f);
                bool v1599 = (v1568 == 0.0f);
                bool v1600 = (v1598 || v1599);
                float v1601 = (v1600 ? 0.0f : v1597);
                float v1602 = (v1583 * v1569);
                bool v1603 = (v1583 == 0.0f);
                bool v1604 = (v1569 == 0.0f);
                bool v1605 = (v1603 || v1604);
                float v1606 = (v1605 ? 0.0f : v1602);
                float v1607 = (v1585 * v1570);
                bool v1608 = (v1585 == 0.0f);
                bool v1609 = (v1570 == 0.0f);
                bool v1610 = (v1608 || v1609);
                float v1611 = (v1610 ? 0.0f : v1607);
                float v1612 = mad(v1596, v1567, v1462);
                float v1617 = (v1575 * v1612);
                bool v1619 = (v1617 == 0.0f);
                v1622 = (v1617 * v1408);
                v1627 = (v1617 * v1409);
                v1632 = (v1617 * v1410);
                v1637 = (v1617 * v1423);
                v1641 = (v1617 * v1424);
                v1645 = (v1617 * v1425);
                float v1646 = (v1611 * v1617);
                bool v1647 = (v1611 == 0.0f);
                bool v1648 = (v1647 || v1619);
                v1649 = (v1648 ? 0.0f : v1646);
                float v1656 = max(v1622, v1627);
                v1664 = max(v1656, v1632);
                float v1665 = (v1601 * v1617);
                bool v1666 = (v1601 == 0.0f);
                bool v1667 = (v1666 || v1619);
                v1668 = (v1667 ? 0.0f : v1665);
                float v1669 = (v1606 * v1617);
                bool v1670 = (v1606 == 0.0f);
                bool v1671 = (v1670 || v1619);
                v1672 = (v1671 ? 0.0f : v1669);
                v1677 = (v1592 * v1664);
                bool v1678 = (!(0.0f < v1296));
                bool v1679 = (v1572 ? v1678 : true);
                if (v1679) {
                    _t42 = 2621u;
                } else {
                    _t42 = 1680u;
                }
            }
            if (_t42 == 1680u)
            {
                uint v1681 = (v25 + 1008u);
                uint v1682 = min(v1681, 2147483584u);
                float4 v1683 = asfloat(h_ByteAddressBuffer(v26).Load4(v1682));
                float v1684 = v1683.x;
                float v1686 = mad(v1684, v1269, 0.5f);
                float v1687 = mad(v1684, v1268, 0.5f);
                uint v1695 = asuint(asfloat(h_t252_23));
                uint v1696 = min(v1695, NULL_SLOT);
                float4 v1701 = h_Texture3D_float4(v1696).SampleLevel(s2, float3(v1686, v1687, v1296), 0.0f);
                v1702 = v1701.x;
                v1703 = v1701.y;
                v1704 = v1701.z;
                v1705 = v1701.w;
                v1706 = (0.0f < v1703);
                v1707 = (0.0f < v1702);
                v1708 = (0.0f < v1704);
                v1709 = (0.0f < v1705);
                bool v1710 = (!(0.0f < v1703));
                bool v1711 = (v1707 ? false : v1710);
                bool v1712 = (v1708 ? false : v1711);
                bool v1713 = (v1709 ? false : v1712);
                if (v1713) {
                    _t42 = 2500u;
                } else {
                    _t42 = 1714u;
                }
            }
            if (_t42 == 1714u)
            {
                float v1715 = (v504 + v1268);
                float v1716 = (v502 + v1269);
                float v1717 = (v506 + v1270);
                float v1718 = (v1715 * v1715);
                float v1719 = mad(v1716, v1716, v1718);
                float v1720 = mad(v1717, v1717, v1719);
                uint v1721 = (v25 + 2624u);
                uint v1722 = min(v1721, 2147483584u);
                float4 v1723 = asfloat(h_ByteAddressBuffer(v26).Load4(v1722));
                float v1724 = v1723.x;
                float v1726 = v1723.y;
                v1728 = v1723.z;
                v1730 = sqrt(v1720);
                float v1733 = (32.0f * v1296);
                float v1734 = saturate(v1733);
                v1739 = (v1734 * v1702);
                v1743 = (v1734 * v1703);
                v1747 = (v1734 * v1704);
                v1751 = (v1734 * v1705);
                float v1752 = mad(v1730, v1724, v1726);
                v1753 = saturate(v1752);
                v1754 = (0.0f < v1753);
                bool v1755 = (!(0.0f < v1753));
                if (v1755) {
                    _t42 = 1820u;
                } else {
                    _t42 = 1756u;
                }
            }
            if (_t42 == 1756u)
            {
                float v1757 = mad(v1728, v1269, v966);
                float v1758 = mad(v1728, v1268, v968);
                float v1759 = mad(v1728, v1270, v970);
                float v1760 = (v1747 + v1751);
                uint v1768 = asuint(asfloat(h_t252_21));
                uint v1769 = min(v1768, NULL_SLOT);
                float4 v1774 = h_Texture3D_float4(v1769).SampleLevel(s3, float3(v1757, v1758, v1759), 0.0f);
                float v1775 = v1774.x;
                float v1776 = v1774.y;
                float v1777 = (v1739 + v1743);
                float v1778 = (v1777 + v1760);
                float v1779 = (1.0f / v1778);
                uint v1780 = (v25 + 2608u);
                uint v1781 = min(v1780, 2147483584u);
                float4 v1782 = asfloat(h_ByteAddressBuffer(v26).Load4(v1781));
                float v1783 = v1782.x;
                float v1785 = v1782.y;
                float v1787 = v1782.z;
                float v1789 = v1782.w;
                float v1795 = (v1785 * v1743);
                float v1796 = mad(v1783, v1739, v1795);
                float v1797 = mad(v1789, v1751, v1796);
                float v1798 = mad(v1787, v1747, v1797);
                float v1799 = (v1798 * v1779);
                bool v1800 = (v1798 == 0.0f);
                bool v1801 = (v1779 == 0.0f);
                bool v1802 = (v1800 || v1801);
                float v1803 = (v1802 ? 0.0f : v1799);
                float v1804 = (v1803 * v1753);
                bool v1805 = (v1803 == 0.0f);
                bool v1806 = (v1753 == 0.0f);
                bool v1807 = (v1805 || v1806);
                float v1808 = (v1807 ? 0.0f : v1804);
                float v1809 = (-0.5f + v1775);
                float v1810 = (-0.5f + v1776);
                float v1811 = (v1809 * v1808);
                bool v1812 = (v1809 == 0.0f);
                bool v1813 = (v1808 == 0.0f);
                bool v1814 = (v1812 || v1813);
                float v1815 = (v1814 ? 0.0f : v1811);
                float v1816 = (v1810 * v1808);
                bool v1817 = (v1810 == 0.0f);
                bool v1818 = (v1817 || v1813);
                float v1819 = (v1818 ? 0.0f : v1816);
                float _t49 = v1819;
                float _t50 = v1815;
                v1822 = _t49;
                v1823 = _t50;
                _t42 = 1821u;
            }
            if (_t42 == 1820u)
            {
                float _t51 = 0.0f;
                float _t52 = 0.0f;
                v1822 = _t51;
                v1823 = _t52;
                _t42 = 1821u;
            }
            if (_t42 == 1821u)
            {
                bool v1824 = (v1707 || v1706);
                bool v1825 = (v1708 || v1824);
                bool v1826 = (v1709 || v1825);
                bool v1827 = (v1754 ? false : v1826);
                float v1828 = (v1827 ? 0.0f : v1822);
                float v1829 = (v1827 ? 0.0f : v1823);
                v1830 = (v1829 + v1270);
                v1831 = (v1828 + v1268);
                v1832 = (v1829 + v1269);
                uint v1833 = (v25 + 1968u);
                uint v1834 = min(v1833, 2147483584u);
                float4 v1835 = asfloat(h_ByteAddressBuffer(v26).Load4(v1834));
                float v1836 = v1835.x;
                float v1838 = v1835.y;
                float v1840 = v1835.z;
                uint v1842 = (v25 + 1984u);
                uint v1843 = min(v1842, 2147483584u);
                float4 v1844 = asfloat(h_ByteAddressBuffer(v26).Load4(v1843));
                float v1845 = v1844.x;
                float v1847 = v1844.y;
                float v1849 = v1844.z;
                float v1851 = v38.x;
                float v1853 = v38.y;
                v1855 = v38.z;
                float v1857 = mad(v1853, v1831, v1847);
                float v1858 = mad(v1853, v1832, v1845);
                float v1859 = mad(v1851, v1832, v1836);
                float v1860 = mad(v1851, v1831, v1838);
                float v1861 = mad(v1851, v1830, v1840);
                float v1862 = mad(v1853, v1830, v1849);
                uint v1870 = asuint(asfloat(h_t252_21));
                v1871 = min(v1870, NULL_SLOT);
                float4 v1876 = h_Texture3D_float4(v1871).SampleLevel(s4, float3(v1858, v1857, v1862), 0.0f);
                v1877 = v1876.x;
                v1878 = v1876.y;
                float4 v1879 = h_Texture3D_float4(v1871).SampleLevel(s4, float3(v1859, v1860, v1861), 0.0f);
                v1880 = v1879.x;
                v1881 = v1879.y;
                float v1882 = abs(v819);
                bool v1883 = (!(v1730 < v1882));
                if (v1883) {
                    _t42 = 1900u;
                } else {
                    _t42 = 1884u;
                }
            }
            if (_t42 == 1884u)
            {
                uint v1885 = (v25 + 2000u);
                uint v1886 = min(v1885, 2147483584u);
                float4 v1887 = asfloat(h_ByteAddressBuffer(v26).Load4(v1886));
                float v1888 = v1887.x;
                float v1890 = v1887.y;
                float v1892 = v1887.z;
                float v1894 = mad(v1855, v1832, v1888);
                float v1895 = mad(v1855, v1831, v1890);
                float v1896 = mad(v1855, v1830, v1892);
                float4 v1897 = h_Texture3D_float4(v1871).SampleLevel(s4, float3(v1894, v1895, v1896), 0.0f);
                float v1898 = v1897.x;
                float v1899 = v1897.y;
                float _t53 = v1898;
                float _t54 = v1899;
                v1902 = _t53;
                v1903 = _t54;
                _t42 = 1901u;
            }
            if (_t42 == 1900u)
            {
                float _t55 = 0.5f;
                float _t56 = 0.5f;
                v1902 = _t55;
                v1903 = _t56;
                _t42 = 1901u;
            }
            if (_t42 == 1901u)
            {
                v1904 = mad(v1880, 2.0f, -1.0f);
                v1905 = mad(v1877, 2.0f, -1.0f);
                v1906 = mad(v1902, 2.0f, -1.0f);
                v1907 = mad(v1881, 2.0f, -1.0f);
                v1908 = mad(v1878, 2.0f, -1.0f);
                v1909 = mad(v1903, 2.0f, -1.0f);
                bool v1910 = (!(0.0f < v1739));
                if (v1910) {
                    _t42 = 2052u;
                } else {
                    _t42 = 1911u;
                }
            }
            if (_t42 == 1911u)
            {
                uint v1912 = (v25 + 2384u);
                uint v1913 = min(v1912, 2147483584u);
                float4 v1914 = asfloat(h_ByteAddressBuffer(v26).Load4(v1913));
                float v1915 = v1914.x;
                float v1917 = v1914.y;
                float v1919 = v1914.z;
                float v1921 = v1914.w;
                uint v1923 = (v25 + 2976u);
                uint v1924 = min(v1923, 2147483584u);
                float4 v1925 = asfloat(h_ByteAddressBuffer(v26).Load4(v1924));
                float v1926 = v1925.x;
                float v1928 = v1925.y;
                float v1930 = v1925.z;
                float v1932 = v1925.w;
                uint v1934 = (v25 + 2992u);
                uint v1935 = min(v1934, 2147483584u);
                float4 v1936 = asfloat(h_ByteAddressBuffer(v26).Load4(v1935));
                float v1937 = v1936.x;
                float v1939 = v1936.y;
                float v1941 = v1936.z;
                float v1943 = v1936.w;
                uint v1945 = (v25 + 3008u);
                uint v1946 = min(v1945, 2147483584u);
                float4 v1947 = asfloat(h_ByteAddressBuffer(v26).Load4(v1946));
                float v1948 = v1947.x;
                float v1950 = v1947.z;
                float v1952 = v1947.w;
                uint v1954 = (v25 + 3024u);
                uint v1955 = min(v1954, 2147483584u);
                float4 v1956 = asfloat(h_ByteAddressBuffer(v26).Load4(v1955));
                float v1957 = v1956.x;
                float v1959 = v1956.y;
                float v1961 = v1956.z;
                float v1963 = v1956.w;
                uint v1965 = (v25 + 3040u);
                uint v1966 = min(v1965, 2147483584u);
                float4 v1967 = asfloat(h_ByteAddressBuffer(v26).Load4(v1966));
                float v1968 = v1967.x;
                float v1970 = v1967.y;
                float v1972 = v1967.z;
                float v1974 = v1967.w;
                float v1976 = (v1921 - v1919);
                float v1981 = (v1959 * v1905);
                float v1982 = (v1939 - v1928);
                float v1983 = mad(v1296, v1952, v1950);
                float v1984 = saturate(v1983);
                float v1985 = (v1937 - v1926);
                float v1990 = (v1957 * v1904);
                float v1991 = mad(v1970, v1908, v1981);
                float v1996 = (v1961 * v1906);
                float v1997 = mad(v1982, v1984, v1928);
                float v1998 = (v1941 - v1930);
                float v1999 = mad(v1985, v1984, v1926);
                float v2000 = mad(v1968, v1907, v1990);
                float v2001 = (v1974 - v1963);
                float v2006 = (v1991 * v1997);
                float v2007 = mad(v1998, v1984, v1930);
                float v2008 = (v1943 - v1932);
                float v2009 = mad(v1972, v1909, v1996);
                float v2010 = mad(v2001, v1739, v1963);
                float v2011 = mad(v2000, v1999, v2006);
                float v2016 = (v1948 * v1739);
                float v2017 = saturate(v2016);
                float v2018 = mad(v2008, v1984, v1932);
                float v2019 = mad(v2009, v2007, v2011);
                float v2024 = (v2018 * v2017);
                float v2025 = (v2010 + v2019);
                float v2030 = (v2024 * v2025);
                float v2035 = max(0.0f, v2030);
                float v2036 = (v1739 - v2035);
                float v2037 = abs(v2036);
                float v2038 = mad(v2037, v1917, v1915);
                float v2039 = saturate(v2038);
                float v2040 = mad(v1976, v2039, v1919);
                float v2045 = (v2040 * v2035);
                float v2050 = max(0.0f, v2045);
                uint v2051 = asuint(v2050);
                v2054 = v2051;
                _t42 = 2053u;
            }
            if (_t42 == 2052u)
            {
                v2054 = 0u;
                _t42 = 2053u;
            }
            if (_t42 == 2053u)
            {
                bool v2055 = (!(0.0f < v1743));
                if (v2055) {
                    _t42 = 2201u;
                } else {
                    _t42 = 2056u;
                }
            }
            if (_t42 == 2056u)
            {
                uint v2057 = (v25 + 2384u);
                uint v2058 = min(v2057, 2147483584u);
                float4 v2059 = asfloat(h_ByteAddressBuffer(v26).Load4(v2058));
                float v2060 = v2059.x;
                float v2062 = v2059.y;
                float v2064 = v2059.z;
                float v2066 = v2059.w;
                uint v2068 = (v25 + 3088u);
                uint v2069 = min(v2068, 2147483584u);
                float4 v2070 = asfloat(h_ByteAddressBuffer(v26).Load4(v2069));
                float v2071 = v2070.x;
                float v2073 = v2070.y;
                float v2075 = v2070.z;
                float v2077 = v2070.w;
                uint v2079 = (v25 + 3104u);
                uint v2080 = min(v2079, 2147483584u);
                float4 v2081 = asfloat(h_ByteAddressBuffer(v26).Load4(v2080));
                float v2082 = v2081.x;
                float v2084 = v2081.y;
                float v2086 = v2081.z;
                float v2088 = v2081.w;
                uint v2090 = (v25 + 3120u);
                uint v2091 = min(v2090, 2147483584u);
                float4 v2092 = asfloat(h_ByteAddressBuffer(v26).Load4(v2091));
                float v2093 = v2092.x;
                float v2095 = v2092.z;
                float v2097 = v2092.w;
                uint v2099 = (v25 + 3136u);
                uint v2100 = min(v2099, 2147483584u);
                float4 v2101 = asfloat(h_ByteAddressBuffer(v26).Load4(v2100));
                float v2102 = v2101.x;
                float v2104 = v2101.y;
                float v2106 = v2101.z;
                float v2108 = v2101.w;
                uint v2110 = (v25 + 3152u);
                uint v2111 = min(v2110, 2147483584u);
                float4 v2112 = asfloat(h_ByteAddressBuffer(v26).Load4(v2111));
                float v2113 = v2112.x;
                float v2115 = v2112.y;
                float v2117 = v2112.z;
                float v2119 = v2112.w;
                float v2121 = (v2066 - v2064);
                float v2126 = (v2104 * v1905);
                float v2127 = (v2084 - v2073);
                float v2128 = mad(v1296, v2097, v2095);
                float v2129 = saturate(v2128);
                float v2130 = (v2082 - v2071);
                float v2135 = (v2102 * v1904);
                float v2136 = mad(v2115, v1908, v2126);
                float v2141 = (v2106 * v1906);
                float v2142 = mad(v2127, v2129, v2073);
                float v2143 = (v2086 - v2075);
                float v2144 = mad(v2130, v2129, v2071);
                float v2145 = mad(v2113, v1907, v2135);
                float v2146 = (v2119 - v2108);
                float v2151 = (v2136 * v2142);
                float v2152 = mad(v2143, v2129, v2075);
                float v2153 = (v2088 - v2077);
                float v2154 = mad(v2117, v1909, v2141);
                float v2155 = mad(v2146, v1743, v2108);
                float v2156 = mad(v2145, v2144, v2151);
                float v2161 = (v2093 * v1743);
                float v2162 = saturate(v2161);
                float v2163 = mad(v2153, v2129, v2077);
                float v2164 = mad(v2154, v2152, v2156);
                float v2169 = (v2163 * v2162);
                float v2170 = (v2155 + v2164);
                float v2175 = (v2169 * v2170);
                float v2180 = max(0.0f, v2175);
                float v2181 = (v1743 - v2180);
                float v2182 = abs(v2181);
                float v2183 = mad(v2182, v2062, v2060);
                float v2184 = saturate(v2183);
                float v2185 = mad(v2121, v2184, v2064);
                float v2190 = (v2185 * v2180);
                float v2192 = asfloat(v2054);
                float v2199 = max(v2192, v2190);
                uint v2200 = asuint(v2199);
                v2203 = v2200;
                _t42 = 2202u;
            }
            if (_t42 == 2201u)
            {
                v2203 = v2054;
                _t42 = 2202u;
            }
            if (_t42 == 2202u)
            {
                bool v2204 = (!(0.0f < v1747));
                if (v2204) {
                    _t42 = 2350u;
                } else {
                    _t42 = 2205u;
                }
            }
            if (_t42 == 2205u)
            {
                uint v2206 = (v25 + 2384u);
                uint v2207 = min(v2206, 2147483584u);
                float4 v2208 = asfloat(h_ByteAddressBuffer(v26).Load4(v2207));
                float v2209 = v2208.x;
                float v2211 = v2208.y;
                float v2213 = v2208.z;
                float v2215 = v2208.w;
                uint v2217 = (v25 + 3200u);
                uint v2218 = min(v2217, 2147483584u);
                float4 v2219 = asfloat(h_ByteAddressBuffer(v26).Load4(v2218));
                float v2220 = v2219.x;
                float v2222 = v2219.y;
                float v2224 = v2219.z;
                float v2226 = v2219.w;
                uint v2228 = (v25 + 3216u);
                uint v2229 = min(v2228, 2147483584u);
                float4 v2230 = asfloat(h_ByteAddressBuffer(v26).Load4(v2229));
                float v2231 = v2230.x;
                float v2233 = v2230.y;
                float v2235 = v2230.z;
                float v2237 = v2230.w;
                uint v2239 = (v25 + 3232u);
                uint v2240 = min(v2239, 2147483584u);
                float4 v2241 = asfloat(h_ByteAddressBuffer(v26).Load4(v2240));
                float v2242 = v2241.x;
                float v2244 = v2241.z;
                float v2246 = v2241.w;
                uint v2248 = (v25 + 3248u);
                uint v2249 = min(v2248, 2147483584u);
                float4 v2250 = asfloat(h_ByteAddressBuffer(v26).Load4(v2249));
                float v2251 = v2250.x;
                float v2253 = v2250.y;
                float v2255 = v2250.z;
                float v2257 = v2250.w;
                uint v2259 = (v25 + 3264u);
                uint v2260 = min(v2259, 2147483584u);
                float4 v2261 = asfloat(h_ByteAddressBuffer(v26).Load4(v2260));
                float v2262 = v2261.x;
                float v2264 = v2261.y;
                float v2266 = v2261.z;
                float v2268 = v2261.w;
                float v2270 = (v2215 - v2213);
                float v2275 = (v2253 * v1905);
                float v2276 = (v2233 - v2222);
                float v2277 = mad(v1296, v2246, v2244);
                float v2278 = saturate(v2277);
                float v2279 = (v2231 - v2220);
                float v2284 = (v2251 * v1904);
                float v2285 = mad(v2264, v1908, v2275);
                float v2290 = (v2255 * v1906);
                float v2291 = mad(v2276, v2278, v2222);
                float v2292 = (v2235 - v2224);
                float v2293 = mad(v2279, v2278, v2220);
                float v2294 = mad(v2262, v1907, v2284);
                float v2295 = (v2268 - v2257);
                float v2300 = (v2285 * v2291);
                float v2301 = mad(v2292, v2278, v2224);
                float v2302 = (v2237 - v2226);
                float v2303 = mad(v2266, v1909, v2290);
                float v2304 = mad(v2295, v1747, v2257);
                float v2305 = mad(v2294, v2293, v2300);
                float v2310 = (v2242 * v1747);
                float v2311 = saturate(v2310);
                float v2312 = mad(v2302, v2278, v2226);
                float v2313 = mad(v2303, v2301, v2305);
                float v2318 = (v2312 * v2311);
                float v2319 = (v2304 + v2313);
                float v2324 = (v2318 * v2319);
                float v2329 = max(0.0f, v2324);
                float v2330 = (v1747 - v2329);
                float v2331 = abs(v2330);
                float v2332 = mad(v2331, v2211, v2209);
                float v2333 = saturate(v2332);
                float v2334 = mad(v2270, v2333, v2213);
                float v2339 = (v2334 * v2329);
                float v2341 = asfloat(v2203);
                float v2348 = max(v2341, v2339);
                uint v2349 = asuint(v2348);
                v2352 = v2349;
                _t42 = 2351u;
            }
            if (_t42 == 2350u)
            {
                v2352 = v2203;
                _t42 = 2351u;
            }
            if (_t42 == 2351u)
            {
                bool v2353 = (!(0.0f < v1751));
                if (v2353) {
                    _t42 = 2499u;
                } else {
                    _t42 = 2354u;
                }
            }
            if (_t42 == 2354u)
            {
                uint v2355 = (v25 + 2384u);
                uint v2356 = min(v2355, 2147483584u);
                float4 v2357 = asfloat(h_ByteAddressBuffer(v26).Load4(v2356));
                float v2358 = v2357.x;
                float v2360 = v2357.y;
                float v2362 = v2357.z;
                float v2364 = v2357.w;
                uint v2366 = (v25 + 3312u);
                uint v2367 = min(v2366, 2147483584u);
                float4 v2368 = asfloat(h_ByteAddressBuffer(v26).Load4(v2367));
                float v2369 = v2368.x;
                float v2371 = v2368.y;
                float v2373 = v2368.z;
                float v2375 = v2368.w;
                uint v2377 = (v25 + 3328u);
                uint v2378 = min(v2377, 2147483584u);
                float4 v2379 = asfloat(h_ByteAddressBuffer(v26).Load4(v2378));
                float v2380 = v2379.x;
                float v2382 = v2379.y;
                float v2384 = v2379.z;
                float v2386 = v2379.w;
                uint v2388 = (v25 + 3344u);
                uint v2389 = min(v2388, 2147483584u);
                float4 v2390 = asfloat(h_ByteAddressBuffer(v26).Load4(v2389));
                float v2391 = v2390.x;
                float v2393 = v2390.z;
                float v2395 = v2390.w;
                uint v2397 = (v25 + 3360u);
                uint v2398 = min(v2397, 2147483584u);
                float4 v2399 = asfloat(h_ByteAddressBuffer(v26).Load4(v2398));
                float v2400 = v2399.x;
                float v2402 = v2399.y;
                float v2404 = v2399.z;
                float v2406 = v2399.w;
                uint v2408 = (v25 + 3376u);
                uint v2409 = min(v2408, 2147483584u);
                float4 v2410 = asfloat(h_ByteAddressBuffer(v26).Load4(v2409));
                float v2411 = v2410.x;
                float v2413 = v2410.y;
                float v2415 = v2410.z;
                float v2417 = v2410.w;
                float v2419 = (v2364 - v2362);
                float v2424 = (v2402 * v1905);
                float v2425 = (v2382 - v2371);
                float v2426 = mad(v1296, v2395, v2393);
                float v2427 = saturate(v2426);
                float v2428 = (v2380 - v2369);
                float v2433 = (v2400 * v1904);
                float v2434 = mad(v2413, v1908, v2424);
                float v2439 = (v2404 * v1906);
                float v2440 = mad(v2425, v2427, v2371);
                float v2441 = (v2384 - v2373);
                float v2442 = mad(v2411, v1907, v2433);
                float v2443 = mad(v2428, v2427, v2369);
                float v2444 = mad(v2415, v1909, v2439);
                float v2449 = (v2434 * v2440);
                float v2450 = (v2386 - v2375);
                float v2451 = (v2417 - v2406);
                float v2452 = mad(v2441, v2427, v2373);
                float v2457 = (v2391 * v1751);
                float v2458 = saturate(v2457);
                float v2459 = mad(v2442, v2443, v2449);
                float v2460 = mad(v2450, v2427, v2375);
                float v2461 = mad(v2451, v1751, v2406);
                float v2462 = mad(v2444, v2452, v2459);
                float v2467 = (v2460 * v2458);
                float v2468 = (v2461 + v2462);
                float v2473 = (v2467 * v2468);
                float v2478 = max(0.0f, v2473);
                float v2479 = (v1751 - v2478);
                float v2480 = abs(v2479);
                float v2481 = mad(v2480, v2360, v2358);
                float v2482 = saturate(v2481);
                float v2483 = mad(v2419, v2482, v2362);
                float v2488 = (v2483 * v2478);
                float v2490 = asfloat(v2352);
                float v2497 = max(v2490, v2488);
                uint v2498 = asuint(v2497);
                v2502 = v2498;
                _t42 = 2501u;
            }
            if (_t42 == 2499u)
            {
                v2502 = v2352;
                _t42 = 2501u;
            }
            if (_t42 == 2500u)
            {
                v2502 = 0u;
                _t42 = 2501u;
            }
            if (_t42 == 2501u)
            {
                float v2503 = asfloat(v2502);
                float v2504 = saturate(v2503);
                uint v2505 = (v25 + 656u);
                uint v2506 = min(v2505, 2147483584u);
                float4 v2507 = asfloat(h_ByteAddressBuffer(v26).Load4(v2506));
                float v2508 = v2507.x;
                float v2510 = v2507.y;
                float v2512 = v2507.z;
                uint v2514 = (v25 + 848u);
                uint v2515 = min(v2514, 2147483584u);
                float4 v2516 = asfloat(h_ByteAddressBuffer(v26).Load4(v2515));
                float v2517 = v2516.x;
                float v2519 = v2516.y;
                float v2521 = v2516.z;
                uint v2523 = (v25 + 944u);
                uint v2524 = min(v2523, 2147483584u);
                float4 v2525 = asfloat(h_ByteAddressBuffer(v26).Load4(v2524));
                float v2526 = v2525.x;
                float v2528 = v2525.y;
                float v2530 = v2525.z;
                uint v2532 = (v25 + 1952u);
                uint v2533 = min(v2532, 2147483584u);
                float4 v2534 = asfloat(h_ByteAddressBuffer(v26).Load4(v2533));
                float v2535 = v2534.x;
                float v2537 = v2534.y;
                float v2539 = v2534.z;
                float v2545 = (v2517 * v2504);
                uint v2546 = asuint(v2545);
                float v2550 = (v2519 * v2504);
                uint v2551 = asuint(v2550);
                float v2555 = (v2521 * v2504);
                uint v2556 = asuint(v2555);
                float v2557 = mad(v2526, v2504, v1637);
                float v2558 = mad(v2528, v2504, v1641);
                float v2559 = mad(v2530, v2504, v1645);
                float v2566 = max(v2545, v2550);
                float v2574 = max(v2566, v2555);
                float v2579 = (v2528 * v2574);
                float v2583 = (v2526 * v2574);
                float v2587 = (v2530 * v2574);
                float v2591 = (v2508 * v2574);
                float v2595 = (v2510 * v2574);
                float v2596 = (v2579 * v2579);
                float v2600 = (v2512 * v2574);
                float v2601 = (v2574 + v1664);
                float v2602 = mad(v2583, v2583, v2596);
                float v2603 = mad(v2587, v2587, v2602);
                float v2604 = sqrt(v2603);
                float v2605 = (asfloat(0x80000000u) - v2535);
                float v2610 = (v2604 * v2605);
                float v2611 = (asfloat(0x80000000u) - v2537);
                float v2615 = (v2604 * v2611);
                float v2616 = (asfloat(0x80000000u) - v2539);
                float v2620 = (v2604 * v2616);
                float _t57 = v2558;
                float _t58 = v2557;
                float _t59 = v2559;
                float _t60 = v2620;
                float _t61 = v2604;
                float _t62 = v2615;
                float _t63 = v2610;
                uint _t64 = v2556;
                uint _t65 = v2551;
                uint _t66 = v2546;
                float _t67 = v2601;
                float _t68 = v2600;
                float _t69 = v2591;
                float _t70 = v2595;
                float _t71 = v2504;
                v2623 = _t57;
                v2624 = _t58;
                v2625 = _t59;
                v2626 = _t60;
                v2627 = _t61;
                v2628 = _t62;
                v2629 = _t63;
                v2630 = _t64;
                v2631 = _t65;
                v2632 = _t66;
                v2633 = _t67;
                v2634 = _t68;
                v2635 = _t69;
                v2636 = _t70;
                v2637 = _t71;
                _t42 = 2622u;
            }
            if (_t42 == 2621u)
            {
                float _t72 = v1641;
                float _t73 = v1637;
                float _t74 = v1645;
                float _t75 = 0.0f;
                float _t76 = 0.0f;
                float _t77 = 0.0f;
                float _t78 = 0.0f;
                uint _t79 = 0u;
                uint _t80 = 0u;
                uint _t81 = 0u;
                float _t82 = v1664;
                float _t83 = 0.0f;
                float _t84 = 0.0f;
                float _t85 = 0.0f;
                float _t86 = 0.0f;
                v2623 = _t72;
                v2624 = _t73;
                v2625 = _t74;
                v2626 = _t75;
                v2627 = _t76;
                v2628 = _t77;
                v2629 = _t78;
                v2630 = _t79;
                v2631 = _t80;
                v2632 = _t81;
                v2633 = _t82;
                v2634 = _t83;
                v2635 = _t84;
                v2636 = _t85;
                v2637 = _t86;
                _t42 = 2622u;
            }
            if (_t42 == 2622u)
            {
                uint v2641 = (v133 + 1756u);
                float4 v2642 = float4(asfloat(h_ByteAddressBuffer(v123).Load(v2641)), 0.0f, 0.0f, 0.0f);
                float v2643 = v2642.x;
                bool v2645 = (v2643 > v1270);
                if (v2645) {
                    _t42 = 2647u;
                } else {
                    _t42 = 2646u;
                }
            }
            if (_t42 == 2646u)
            {
                float _t87 = v1240;
                float _t88 = v2623;
                float _t89 = v2624;
                float _t90 = v2625;
                uint _t91 = 0u;
                float _t92 = 1.0f;
                uint _t93 = 0u;
                uint _t94 = 0u;
                float _t95 = 0.0f;
                float _t96 = 0.0f;
                float _t97 = 0.0f;
                float _t98 = v2634;
                float _t99 = v2635;
                float _t100 = v2636;
                v2879 = _t87;
                v2880 = _t88;
                v2881 = _t89;
                v2882 = _t90;
                v2883 = _t91;
                v2884 = _t92;
                v2885 = _t93;
                v2886 = _t94;
                v2887 = _t95;
                v2888 = _t96;
                v2889 = _t97;
                v2890 = _t98;
                v2891 = _t99;
                v2892 = _t100;
                _t42 = 2878u;
            }
            if (_t42 == 2647u)
            {
                uint v2648 = (v25 + 1968u);
                uint v2649 = min(v2648, 2147483584u);
                float4 v2650 = asfloat(h_ByteAddressBuffer(v26).Load4(v2649));
                float v2651 = v2650.w;
                uint v2653 = (v25 + 2624u);
                uint v2654 = min(v2653, 2147483584u);
                float4 v2655 = asfloat(h_ByteAddressBuffer(v26).Load4(v2654));
                float v2656 = v2655.x;
                float v2658 = v2655.y;
                float v2660 = mad(v1267, v2656, v2658);
                float v2661 = saturate(v2660);
                v2666 = (v2651 * v2661);
                bool v2667 = (0.0f < v2666);
                if (v2667) {
                    _t42 = 2669u;
                } else {
                    _t42 = 2668u;
                }
            }
            if (_t42 == 2668u)
            {
                float _t101 = 0.0f;
                float _t102 = 0.0f;
                v2715 = _t101;
                v2716 = _t102;
                _t42 = 2714u;
            }
            if (_t42 == 2669u)
            {
                uint v2670 = (v25 + 2032u);
                uint v2671 = min(v2670, 2147483584u);
                float4 v2672 = asfloat(h_ByteAddressBuffer(v26).Load4(v2671));
                float v2673 = v2672.x;
                float v2675 = v2672.y;
                float v2677 = v2672.z;
                uint v2679 = (v25 + 2640u);
                uint v2680 = min(v2679, 2147483584u);
                float4 v2681 = asfloat(h_ByteAddressBuffer(v26).Load4(v2680));
                float v2682 = v2681.z;
                float v2684 = mad(v2682, v1269, v2673);
                float v2685 = mad(v2682, v1268, v2675);
                float v2686 = mad(v2682, v1270, v2677);
                uint v2694 = asuint(asfloat(h_t252_21));
                uint v2695 = min(v2694, NULL_SLOT);
                float4 v2700 = h_Texture3D_float4(v2695).SampleLevel(s3, float3(v2684, v2685, v2686), 0.0f);
                float v2701 = v2700.x;
                float v2702 = v2700.y;
                float v2703 = (-0.5f + v2701);
                float v2704 = (-0.5f + v2702);
                float v2709 = (v2703 * v2666);
                float v2713 = (v2704 * v2666);
                float _t103 = v2709;
                float _t104 = v2713;
                v2715 = _t103;
                v2716 = _t104;
                _t42 = 2714u;
            }
            if (_t42 == 2714u)
            {
                float v2717 = (v2715 + v1269);
                float v2718 = (v2716 + v1268);
                float v2719 = (v2715 + v1270);
                uint v2720 = (v25 + 528u);
                uint v2721 = min(v2720, 2147483584u);
                float4 v2722 = asfloat(h_ByteAddressBuffer(v26).Load4(v2721));
                float v2723 = v2722.x;
                float v2725 = v2722.y;
                uint v2727 = (v25 + 544u);
                uint v2728 = min(v2727, 2147483584u);
                float4 v2729 = asfloat(h_ByteAddressBuffer(v26).Load4(v2728));
                float v2730 = v2729.x;
                float v2732 = v2729.y;
                uint v2734 = (v25 + 2672u);
                uint v2735 = min(v2734, 2147483584u);
                float4 v2736 = asfloat(h_ByteAddressBuffer(v26).Load4(v2735));
                float v2737 = v2736.w;
                uint v2739 = (v25 + 2864u);
                uint v2740 = min(v2739, 2147483584u);
                float4 v2741 = asfloat(h_ByteAddressBuffer(v26).Load4(v2740));
                float v2742 = v2741.x;
                uint v2747 = (v75 + 56u);
                float4 v2748 = float4(asfloat(h_ByteAddressBuffer(v63).Load(v2747)), 0.0f, 0.0f, 0.0f);
                float v2749 = v2748.x;
                float v2751 = (1.0f - v2732);
                float v2752 = mad(v2723, v2717, v2730);
                float v2753 = (1.00000001e-07f + v2737);
                float v2754 = (asfloat(0x80000000u) - v2725);
                float v2755 = mad(v2718, v2754, v2751);
                float v2756 = (1.0f / v2753);
                uint v2764 = asuint(asfloat(h_t252_22));
                uint v2765 = min(v2764, NULL_SLOT);
                float4 v2770 = h_Texture2D_float4(v2765).SampleLevel(s5, float2(v2752, v2755), 0.0f);
                float v2771 = v2770.x;
                float v2772 = v2770.y;
                float v2773 = v2770.z;
                bool v2774 = (0.0f < v2772);
                bool v2775 = (v2719 < v2772);
                float v2776 = (v2772 - v2742);
                float v2777 = (v2771 - v2719);
                bool v2778 = (v1270 < v2776);
                float v2779 = (v2777 * v2756);
                bool v2780 = (v2777 == 0.0f);
                bool v2781 = (v2756 == 0.0f);
                bool v2782 = (v2780 || v2781);
                float v2783 = (v2782 ? 0.0f : v2779);
                float v2784 = saturate(v2783);
                bool v2785 = (v2775 && v2774);
                float v2786 = (v2785 ? 1.0f : 0.0f);
                v2787 = (v2778 ? 0.0f : 1.0f);
                bool v2788 = (v2749 < v1248);
                v2793 = (v2784 * v2773);
                v2794 = (v2788 ? v2786 : v1240);
                bool v2795 = (0.0f < v2793);
                if (v2795) {
                    _t42 = 2797u;
                } else {
                    _t42 = 2796u;
                }
            }
            if (_t42 == 2796u)
            {
                float _t105 = v2794;
                float _t106 = v2623;
                float _t107 = v2624;
                float _t108 = v2625;
                uint _t109 = 0u;
                float _t110 = v2787;
                uint _t111 = 0u;
                uint _t112 = 0u;
                float _t113 = 0.0f;
                float _t114 = 0.0f;
                float _t115 = 0.0f;
                float _t116 = v2634;
                float _t117 = v2635;
                float _t118 = v2636;
                v2879 = _t105;
                v2880 = _t106;
                v2881 = _t107;
                v2882 = _t108;
                v2883 = _t109;
                v2884 = _t110;
                v2885 = _t111;
                v2886 = _t112;
                v2887 = _t113;
                v2888 = _t114;
                v2889 = _t115;
                v2890 = _t116;
                v2891 = _t117;
                v2892 = _t118;
                _t42 = 2878u;
            }
            if (_t42 == 2797u)
            {
                uint v2798 = (v25 + 624u);
                uint v2799 = min(v2798, 2147483584u);
                float4 v2800 = asfloat(h_ByteAddressBuffer(v26).Load4(v2799));
                float v2801 = v2800.x;
                float v2803 = v2800.y;
                float v2805 = v2800.z;
                uint v2807 = (v25 + 720u);
                uint v2808 = min(v2807, 2147483584u);
                float4 v2809 = asfloat(h_ByteAddressBuffer(v26).Load4(v2808));
                float v2810 = v2809.x;
                float v2812 = v2809.y;
                uint v2814 = (v25 + 816u);
                uint v2815 = min(v2814, 2147483584u);
                float4 v2816 = asfloat(h_ByteAddressBuffer(v26).Load4(v2815));
                float v2817 = v2816.x;
                float v2819 = v2816.y;
                float v2821 = v2816.z;
                uint v2823 = (v25 + 912u);
                uint v2824 = min(v2823, 2147483584u);
                float4 v2825 = asfloat(h_ByteAddressBuffer(v26).Load4(v2824));
                float v2826 = v2825.x;
                float v2828 = v2825.y;
                float v2830 = v2825.z;
                float v2836 = (v2817 * v2793);
                uint v2837 = asuint(v2836);
                float v2841 = (v2819 * v2793);
                uint v2842 = asuint(v2841);
                float v2846 = (v2821 * v2793);
                uint v2847 = asuint(v2846);
                float v2848 = mad(v2826, v2793, v2624);
                float v2849 = mad(v2828, v2793, v2623);
                float v2850 = mad(v2830, v2793, v2625);
                float v2857 = max(v2836, v2841);
                float v2865 = max(v2857, v2846);
                float v2866 = mad(v2801, v2865, v2635);
                float v2867 = mad(v2803, v2865, v2636);
                float v2868 = mad(v2805, v2865, v2634);
                float v2873 = (v2810 * v2865);
                float v2877 = (v2812 * v2865);
                float _t119 = v2794;
                float _t120 = v2849;
                float _t121 = v2848;
                float _t122 = v2850;
                uint _t123 = v2847;
                float _t124 = v2787;
                uint _t125 = v2842;
                uint _t126 = v2837;
                float _t127 = v2877;
                float _t128 = v2873;
                float _t129 = v2865;
                float _t130 = v2868;
                float _t131 = v2866;
                float _t132 = v2867;
                v2879 = _t119;
                v2880 = _t120;
                v2881 = _t121;
                v2882 = _t122;
                v2883 = _t123;
                v2884 = _t124;
                v2885 = _t125;
                v2886 = _t126;
                v2887 = _t127;
                v2888 = _t128;
                v2889 = _t129;
                v2890 = _t130;
                v2891 = _t131;
                v2892 = _t132;
                _t42 = 2878u;
            }
            if (_t42 == 2878u)
            {
                float v2893 = (v2889 + v2633);
                float v2894 = mad(v1594, v2889, v1677);
                uint v2895 = (v25 + 496u);
                uint v2896 = min(v2895, 2147483584u);
                float4 v2897 = asfloat(h_ByteAddressBuffer(v26).Load4(v2896));
                float v2898 = v2897.x;
                float v2900 = v2897.y;
                float v2902 = v2897.z;
                v2904 = asuint(v2902);
                v2905 = v2897.w;
                uint v2907 = (v25 + 512u);
                uint v2908 = min(v2907, 2147483584u);
                float4 v2909 = asfloat(h_ByteAddressBuffer(v26).Load4(v2908));
                v2910 = v2909.x;
                v2912 = v2909.y;
                v2914 = v2909.z;
                float v2916 = v2909.w;
                float v2922 = (v2916 * v2889);
                bool v2923 = (0.0f < v2893);
                float v2924 = (1.0f / v2893);
                float v2925 = (v2923 ? v2924 : v2889);
                float v2926 = (v2925 * v2894);
                bool v2927 = (v2925 == 0.0f);
                bool v2928 = (v2894 == 0.0f);
                bool v2929 = (v2927 || v2928);
                float v2930 = (v2929 ? 0.0f : v2926);
                v2931 = (v2923 ? v2930 : v2894);
                float v2932 = (v2925 * v2893);
                bool v2933 = (v2893 == 0.0f);
                bool v2934 = (v2927 || v2933);
                float v2935 = (v2934 ? 0.0f : v2932);
                v2936 = (v2923 ? v2935 : 1.0f);
                float v2937 = (v2924 * v2922);
                bool v2938 = (v2922 == 0.0f);
                bool v2939 = (v2927 || v2938);
                float v2940 = (v2939 ? 0.0f : v2937);
                v2941 = (v2923 ? v2940 : v2922);
                float v2942 = (v2924 * v2888);
                bool v2943 = (v2888 == 0.0f);
                bool v2944 = (v2927 || v2943);
                float v2945 = (v2944 ? 0.0f : v2942);
                v2946 = (v2923 ? v2945 : v2888);
                float v2947 = (v2925 * v2887);
                bool v2948 = (v2887 == 0.0f);
                bool v2949 = (v2927 || v2948);
                float v2950 = (v2949 ? 0.0f : v2947);
                v2951 = (v2923 ? v2950 : v2887);
                float v2952 = (v2925 * v2891);
                bool v2953 = (v2891 == 0.0f);
                bool v2954 = (v2927 || v2953);
                float v2955 = (v2954 ? 0.0f : v2952);
                v2956 = (v2923 ? v2955 : v2891);
                float v2957 = (v2925 * v2892);
                bool v2958 = (v2892 == 0.0f);
                bool v2959 = (v2927 || v2958);
                float v2960 = (v2959 ? 0.0f : v2957);
                v2961 = (v2923 ? v2960 : v2892);
                float v2962 = (v2925 * v2890);
                bool v2963 = (v2890 == 0.0f);
                bool v2964 = (v2927 || v2963);
                float v2965 = (v2964 ? 0.0f : v2962);
                v2966 = (v2923 ? v2965 : v2890);
                float v2967 = mad(v2898, v1248, v2900);
                v2968 = saturate(v2967);
                bool v2969 = (1.0f > v2968);
                if (v2969) {
                    _t42 = 2971u;
                } else {
                    _t42 = 2970u;
                }
            }
            if (_t42 == 2970u)
            {
                float _t133 = v2880;
                float _t134 = v2881;
                float _t135 = v2882;
                uint _t136 = v2883;
                uint _t137 = v2885;
                uint _t138 = v2886;
                v3222 = _t133;
                v3223 = _t134;
                v3224 = _t135;
                v3225 = _t136;
                v3226 = _t137;
                v3227 = _t138;
                _t42 = 3221u;
            }
            if (_t42 == 2971u)
            {
                bool v2972 = (0.0f < v2946);
                bool v2973 = (0.0f > v2946);
                bool v2974 = (v2972 || v2973);
                bool v2975 = (0.0f < v2951);
                bool v2976 = (0.0f > v2951);
                bool v2977 = (v2975 || v2976);
                bool v2978 = (v2974 != true);
                bool v2979 = (v2977 ? v2978 : true);
                if (v2979) {
                    _t42 = 3220u;
                } else {
                    _t42 = 2980u;
                }
            }
            if (_t42 == 2980u)
            {
                float v2981 = (1.0f / v2951);
                uint v2982 = (v25 + 480u);
                uint v2983 = min(v2982, 2147483584u);
                float4 v2984 = asfloat(h_ByteAddressBuffer(v26).Load4(v2983));
                float v2985 = v2984.z;
                float v2987 = v2984.w;
                float v2992 = (v2985 * v1269);
                uint v2993 = (v2904 * 3u);
                float v2996 = (v2985 * v1268);
                uint v2997 = uint(int(v2993) >> int(31u));
                float v3002 = (v2987 * v1270);
                uint64_t v3003 = uint64_t(v2993);
                uint64_t v3004 = uint64_t(v2997);
                uint64_t v3005 = (v3004 << 32ull);
                uint64_t v3006 = (v3003 | v3005);
                uint64_t v3007 = (v3006 << 2ull);
                uint v3008 = uint(v3007);
                float v3009 = (v2910 * v2941);
                bool v3010 = (v2910 == 0.0f);
                bool v3011 = (v2941 == 0.0f);
                bool v3012 = (v3010 || v3011);
                float v3013 = (v3012 ? 0.0f : v3009);
                uint v3014 = (v3008 + 16u);
                uint v3015 = (v3014 >> 2u);
                bool v3016 = (v3015 > 69u);
                uint v3017 = (v3016 ? 69u : v3015);
                uint v3019 = g_code[v3017];
                uint v3021 = (v2993 + 1u);
                float v3022 = (v2905 + -1.0f);
                uint v3023 = uint(int(v3021) >> int(31u));
                float v3024 = (v2912 * v2941);
                bool v3025 = (v2912 == 0.0f);
                bool v3026 = (v3025 || v3011);
                float v3027 = (v3026 ? 0.0f : v3024);
                uint64_t v3028 = uint64_t(v3021);
                uint64_t v3029 = uint64_t(v3023);
                uint64_t v3030 = (v3029 << 32ull);
                uint64_t v3031 = (v3028 | v3030);
                uint64_t v3032 = (v3031 << 2ull);
                uint v3033 = uint(v3032);
                float v3034 = (v2914 * v2941);
                bool v3035 = (v2914 == 0.0f);
                bool v3036 = (v3035 || v3011);
                float v3037 = (v3036 ? 0.0f : v3034);
                float v3038 = (v3022 * v3013);
                bool v3039 = (v3022 == 0.0f);
                bool v3040 = (v3013 == 0.0f);
                bool v3041 = (v3039 || v3040);
                float v3042 = (v3041 ? 0.0f : v3038);
                uint v3043 = (v3033 + 16u);
                uint v3044 = (v3043 >> 2u);
                bool v3045 = (v3044 > 69u);
                uint v3046 = (v3045 ? 69u : v3044);
                uint v3048 = g_code[v3046];
                uint v3050 = (v2993 + 2u);
                float v3051 = (v3022 * v3027);
                bool v3052 = (v3027 == 0.0f);
                bool v3053 = (v3039 || v3052);
                float v3054 = (v3053 ? 0.0f : v3051);
                uint v3055 = uint(int(v3050) >> int(31u));
                float v3056 = (asfloat(0x80000000u) - v3042);
                float v3057 = mad(v2992, 4.0f, v3056);
                uint64_t v3058 = uint64_t(v3050);
                uint64_t v3059 = uint64_t(v3055);
                uint64_t v3060 = (v3059 << 32ull);
                uint64_t v3061 = (v3058 | v3060);
                uint64_t v3062 = (v3061 << 2ull);
                uint v3063 = uint(v3062);
                float v3064 = (v3022 * v3037);
                bool v3065 = (v3037 == 0.0f);
                bool v3066 = (v3039 || v3065);
                float v3067 = (v3066 ? 0.0f : v3064);
                float v3068 = (v2905 * v3013);
                bool v3069 = (v2905 == 0.0f);
                bool v3070 = (v3069 || v3040);
                float v3071 = (v3070 ? 0.0f : v3068);
                uint v3072 = (v3063 + 16u);
                uint v3073 = (v3072 >> 2u);
                bool v3074 = (v3073 > 69u);
                uint v3075 = (v3074 ? 69u : v3073);
                uint v3077 = g_code[v3075];
                uint v3079 = (v2993 + 3u);
                float v3080 = (v2905 * v3027);
                bool v3081 = (v3069 || v3052);
                float v3082 = (v3081 ? 0.0f : v3080);
                uint v3083 = uint(int(v3079) >> int(31u));
                float v3084 = (v2905 * v3037);
                bool v3085 = (v3069 || v3065);
                float v3086 = (v3085 ? 0.0f : v3084);
                uint64_t v3087 = uint64_t(v3079);
                uint64_t v3088 = uint64_t(v3083);
                uint64_t v3089 = (v3088 << 32ull);
                uint64_t v3090 = (v3087 | v3089);
                uint64_t v3091 = (v3090 << 2ull);
                uint v3092 = uint(v3091);
                float v3093 = (asfloat(0x80000000u) - v3071);
                float v3094 = mad(v2992, 4.0f, v3093);
                float v3095 = (asfloat(0x80000000u) - v3054);
                float v3096 = mad(v2996, 4.0f, v3095);
                uint v3097 = (v3092 + 16u);
                uint v3098 = (v3097 >> 2u);
                bool v3099 = (v3098 > 69u);
                uint v3100 = (v3099 ? 69u : v3098);
                uint v3102 = g_code[v3100];
                uint v3104 = (v2993 + 4u);
                float v3105 = (asfloat(0x80000000u) - v3082);
                float v3106 = mad(v2996, 4.0f, v3105);
                uint v3107 = uint(int(v3104) >> int(31u));
                float v3108 = (asfloat(0x80000000u) - v3067);
                float v3109 = mad(v3002, 4.0f, v3108);
                uint64_t v3110 = uint64_t(v3104);
                uint64_t v3111 = uint64_t(v3107);
                uint64_t v3112 = (v3111 << 32ull);
                uint64_t v3113 = (v3110 | v3112);
                uint64_t v3114 = (v3113 << 2ull);
                uint v3115 = uint(v3114);
                float v3116 = (asfloat(0x80000000u) - v3086);
                float v3117 = mad(v3002, 4.0f, v3116);
                uint v3118 = (v2993 + 5u);
                uint v3119 = (v3115 + 16u);
                uint v3120 = (v3119 >> 2u);
                bool v3121 = (v3120 > 69u);
                uint v3122 = (v3121 ? 69u : v3120);
                uint v3124 = g_code[v3122];
                uint v3126 = uint(int(v3118) >> int(31u));
                float v3127 = asfloat(v3019);
                float v3128 = mad(v3127, v2941, v3094);
                uint64_t v3129 = uint64_t(v3118);
                uint64_t v3130 = uint64_t(v3126);
                uint64_t v3131 = (v3130 << 32ull);
                uint64_t v3132 = (v3129 | v3131);
                uint64_t v3133 = (v3132 << 2ull);
                uint v3134 = uint(v3133);
                float v3135 = asfloat(v3048);
                float v3136 = mad(v3135, v2941, v3106);
                float v3137 = asfloat(v3077);
                float v3138 = mad(v3137, v2941, v3117);
                uint v3139 = (v3134 + 16u);
                uint v3140 = (v3139 >> 2u);
                bool v3141 = (v3140 > 69u);
                uint v3142 = (v3141 ? 69u : v3140);
                uint v3144 = g_code[v3142];
                float v3146 = asfloat(v3102);
                float v3147 = mad(v3146, v2941, v3057);
                float v3148 = asfloat(v3124);
                float v3149 = mad(v3148, v2941, v3096);
                float v3150 = asfloat(v3144);
                float v3151 = mad(v3150, v2941, v3109);
                uint v3159 = asuint(asfloat(h_t252_5));
                uint v3160 = min(v3159, NULL_SLOT);
                float4 v3165 = h_Texture3D_float4(v3160).SampleLevel(s4, float3(v3128, v3136, v3138), 0.0f);
                float v3166 = v3165.x;
                float4 v3167 = h_Texture3D_float4(v3160).SampleLevel(s4, float3(v3147, v3149, v3151), 0.0f);
                float v3168 = v3167.x;
                float v3169 = (v3168 - v3166);
                float v3170 = (v3166 - v2946);
                float v3171 = mad(v2905, v3169, v3170);
                float v3172 = (v3171 * v2981);
                bool v3173 = (v3171 == 0.0f);
                bool v3174 = (v2981 == 0.0f);
                bool v3175 = (v3173 || v3174);
                float v3176 = (v3175 ? 0.0f : v3172);
                float v3177 = saturate(v3176);
                float v3178 = (v3177 * v3177);
                float v3179 = (-2.0f * v3177);
                float v3180 = (v3179 + 3.0f);
                float v3185 = (v3178 * v3180);
                float v3186 = (asfloat(0x80000000u) - v3178);
                float v3187 = mad(v3186, v3180, 1.0f);
                float v3188 = mad(v3187, v2968, v3185);
                float v3189 = asfloat(v2886);
                float v3194 = (v3188 * v3189);
                uint v3195 = asuint(v3194);
                float v3196 = asfloat(v2885);
                float v3200 = (v3188 * v3196);
                uint v3201 = asuint(v3200);
                float v3202 = asfloat(v2883);
                float v3206 = (v3188 * v3202);
                uint v3207 = asuint(v3206);
                float v3211 = (v3188 * v2881);
                float v3215 = (v3188 * v2880);
                float v3219 = (v3188 * v2882);
                float _t139 = v3215;
                float _t140 = v3211;
                float _t141 = v3219;
                uint _t142 = v3207;
                uint _t143 = v3201;
                uint _t144 = v3195;
                v3222 = _t139;
                v3223 = _t140;
                v3224 = _t141;
                v3225 = _t142;
                v3226 = _t143;
                v3227 = _t144;
                _t42 = 3221u;
            }
            if (_t42 == 3220u)
            {
                float _t145 = v2880;
                float _t146 = v2881;
                float _t147 = v2882;
                uint _t148 = v2883;
                uint _t149 = v2885;
                uint _t150 = v2886;
                v3222 = _t145;
                v3223 = _t146;
                v3224 = _t147;
                v3225 = _t148;
                v3226 = _t149;
                v3227 = _t150;
                _t42 = 3221u;
            }
            if (_t42 == 3221u)
            {
                v3228 = (v502 + v1269);
                v3229 = (v504 + v1268);
                v3230 = (v506 + v1270);
                uint v3238 = asuint(asfloat(h_t252_27));
                uint v3239 = (v3238 >> 31u);
                bool v3240 = (v3239 != 0u);
                uint v3241 = (v3240 ? HEAP_VIEW_SLOT : v3238);
                uint v3242 = (v3238 << 4u);
                v3243 = (v3240 ? v3242 : 0u);
                v3244 = min(v3241, NULL_SLOT);
                uint v3247 = (v3243 + 528u);
                uint v3248 = min(v3247, 2147483584u);
                float4 v3249 = asfloat(h_ByteAddressBuffer(v3244).Load4(v3248));
                float v3250 = v3249.x;
                float v3252 = v3249.y;
                float v3254 = v3249.z;
                float v3256 = v3249.w;
                uint v3258 = (v3243 + 544u);
                uint v3259 = min(v3258, 2147483584u);
                float4 v3260 = asfloat(h_ByteAddressBuffer(v3244).Load4(v3259));
                float v3261 = v3260.x;
                float v3263 = v3260.y;
                float v3265 = v3260.z;
                float v3267 = v3260.w;
                uint v3269 = (v3243 + 560u);
                uint v3270 = min(v3269, 2147483584u);
                float4 v3271 = asfloat(h_ByteAddressBuffer(v3244).Load4(v3270));
                float v3272 = v3271.x;
                float v3274 = v3271.y;
                float v3276 = v3271.z;
                float v3278 = v3271.w;
                float v3284 = (v3250 * v3228);
                float v3288 = (v3261 * v3228);
                float v3292 = (v3272 * v3228);
                float v3293 = mad(v3252, v3229, v3284);
                float v3294 = mad(v3263, v3229, v3288);
                float v3295 = mad(v3274, v3229, v3292);
                float v3296 = mad(v3254, v3230, v3293);
                float v3297 = mad(v3265, v3230, v3294);
                float v3298 = mad(v3276, v3230, v3295);
                v3299 = (v3256 + v3296);
                v3300 = (v3267 + v3297);
                v3301 = (v3278 + v3298);
                float v3302 = mad(v3299, 2.0f, -1.0f);
                uint v3303 = asuint(v3302);
                float v3304 = mad(v3300, 2.0f, -1.0f);
                uint v3305 = asuint(v3304);
                float v3306 = abs(v3302);
                bool v3307 = (v3306 > 1.0f);
                float v3308 = abs(v3304);
                bool v3309 = (v3308 > 1.0f);
                v3310 = (2147483647u & v3305);
                v3311 = (2147483647u & v3303);
                bool v3312 = (v3309 || v3307);
                if (v3312) {
                    _t42 = 3344u;
                } else {
                    _t42 = 3313u;
                }
            }
            if (_t42 == 3313u)
            {
                uint v3321 = asuint(asfloat(h_t252_9));
                uint v3322 = min(v3321, NULL_SLOT);
                float4 v3325 = h_Texture2D_float4(v3322).SampleLevel(s0, float2(v3299, v3300), 1.0f);
                float v3326 = v3325.x;
                float v3327 = v3325.y;
                float v3328 = v3325.z;
                uint v3329 = asuint(v3328);
                float v3330 = asfloat(v3311);
                float v3331 = asfloat(v3310);
                float v3338 = max(v3330, v3331);
                float v3339 = (-0.899999976f + v3338);
                float v3342 = (10.0f * v3339);
                float v3343 = saturate(v3342);
                float _t151 = v3343;
                float _t152 = v3326;
                float _t153 = v3327;
                uint _t154 = v3329;
                v3346 = _t151;
                v3347 = _t152;
                v3348 = _t153;
                v3349 = _t154;
                _t42 = 3345u;
            }
            if (_t42 == 3344u)
            {
                float _t155 = 1.0f;
                float _t156 = 0.0f;
                float _t157 = 0.0f;
                uint _t158 = 0u;
                v3346 = _t155;
                v3347 = _t156;
                v3348 = _t157;
                v3349 = _t158;
                _t42 = 3345u;
            }
            if (_t42 == 3345u)
            {
                float v3350 = (asfloat(0x80000000u) - v3347);
                float v3351 = mad(v3348, v3301, v3350);
                float v3356 = max(0.0f, v3351);
                float v3358 = asfloat(v3349);
                float v3364 = min(v3358, v3356);
                float v3367 = (-1.44269502f * v3364);
                uint v3368 = (v25 + 1088u);
                uint v3369 = min(v3368, 2147483584u);
                float4 v3370 = asfloat(h_ByteAddressBuffer(v26).Load4(v3369));
                float v3371 = v3370.y;
                float v3373 = v3370.z;
                uint v3375 = (v25 + 2960u);
                uint v3376 = min(v3375, 2147483584u);
                float4 v3377 = asfloat(h_ByteAddressBuffer(v26).Load4(v3376));
                float v3378 = v3377.z;
                float v3380 = v3377.w;
                float v3382 = exp2(v3367);
                uint v3383 = (v3243 + 48u);
                uint v3384 = min(v3383, 2147483584u);
                float4 v3385 = asfloat(h_ByteAddressBuffer(v3244).Load4(v3384));
                float v3386 = v3385.w;
                uint v3388 = asuint(v3386);
                float v3389 = (v3371 + v3382);
                float v3390 = mad(v1248, v3378, v3380);
                float v3391 = saturate(v3390);
                v3392 = (v3388 == 0u);
                v3393 = saturate(v3389);
                float v3394 = (1.0f - v3389);
                float v3395 = saturate(v3394);
                float v3396 = (v3391 * v2936);
                bool v3397 = (v3391 == 0.0f);
                v3398 = (v2936 == 0.0f);
                bool v3399 = (v3397 || v3398);
                v3400 = (v3399 ? 0.0f : v3396);
                float v3401 = (v3373 - v3393);
                v3406 = (v3395 * v3346);
                v3407 = mad(v3401, v3346, v3393);
                if (v3392) {
                    _t42 = 4710u;
                } else {
                    _t42 = 3408u;
                }
            }
            if (_t42 == 3408u)
            {
                bool v3409 = (v990 > v1260);
                if (v3409) {
                    _t42 = 3411u;
                } else {
                    _t42 = 3410u;
                }
            }
            if (_t42 == 3410u)
            {
                float _t159 = 1.0f;
                float _t160 = 1.0f;
                float _t161 = 1.0f;
                float _t162 = v2936;
                float _t163 = v2936;
                float _t164 = v2936;
                v4704 = _t159;
                v4705 = _t160;
                v4706 = _t161;
                v4707 = _t162;
                v4708 = _t163;
                v4709 = _t164;
                _t42 = 4703u;
            }
            if (_t42 == 3411u)
            {
                float v3412 = (-16.0f + v1248);
                float v3415 = (0.0714285746f * v3412);
                float v3416 = saturate(v3415);
                uint v3423 = asuint(asfloat(h_t252_0));
                uint v3424 = (v3423 >> 31u);
                bool v3425 = (v3424 != 0u);
                uint v3426 = (v3425 ? HEAP_VIEW_SLOT : v3423);
                uint v3427 = (v3423 << 4u);
                uint v3428 = min(v3426, NULL_SLOT);
                uint v3437 = asuint(asfloat(h_t253_28));
                uint v3438 = (v3425 ? v3427 : v3437);
                uint v3442 = (v3438 + 272u);
                float3 _cl6 = asfloat(h_ByteAddressBuffer(v3428).Load3(v3442));
                float v3444 = _cl6.x;
                float v3451 = _cl6.y;
                float v3458 = _cl6.z;
                uint v3460 = (v3243 + 448u);
                uint v3461 = min(v3460, 2147483584u);
                float4 v3462 = asfloat(h_ByteAddressBuffer(v3244).Load4(v3461));
                float v3463 = v3462.y;
                uint v3465 = asuint(v3463);
                uint v3466 = (v3243 + 368u);
                uint v3467 = min(v3466, 2147483584u);
                float4 v3468 = asfloat(h_ByteAddressBuffer(v3244).Load4(v3467));
                float v3469 = v3468.z;
                float v3471 = (asfloat(0x80000000u) - v3451);
                float v3472 = (v938 * v3471);
                bool v3473 = (v3471 == 0.0f);
                bool v3474 = (v1008 || v3473);
                float v3475 = (v3474 ? 0.0f : v3472);
                v3476 = (v3465 != 0u);
                float v3477 = (v3469 + v3469);
                float v3478 = (asfloat(0x80000000u) - v3444);
                float v3479 = mad(v942, v3478, v3475);
                bool v3480 = (v3465 == 0u);
                v3481 = (0.5f - v3477);
                float v3482 = (asfloat(0x80000000u) - v3458);
                float v3483 = mad(v946, v3482, v3479);
                uint v3484 = min(v3243, 2147483584u);
                float4 v3485 = asfloat(h_ByteAddressBuffer(v3244).Load4(v3484));
                v3486 = v3485.x;
                v3488 = v3485.y;
                v3490 = v3485.z;
                uint v3492 = (v3243 + 16u);
                uint v3493 = min(v3492, 2147483584u);
                float4 v3494 = asfloat(h_ByteAddressBuffer(v3244).Load4(v3493));
                v3495 = v3494.x;
                v3497 = v3494.y;
                v3499 = v3494.z;
                uint v3501 = (v3243 + 32u);
                uint v3502 = min(v3501, 2147483584u);
                float4 v3503 = asfloat(h_ByteAddressBuffer(v3244).Load4(v3502));
                v3504 = v3503.x;
                v3506 = v3503.y;
                v3508 = v3503.z;
                float v3510 = (v3483 * v3483);
                float v3511 = mad(v3510, -0.698131025f, -0.872663975f);
                float v3512 = mad(v3511, v3483, 1.57079637f);
                float v3513 = (v999 + -2.0f);
                float v3514 = (asfloat(0x80000000u) - v3512);
                float v3515 = (0.318309873f * v3514);
                bool v3516 = (v3514 == 0.0f);
                float v3517 = (v3516 ? 0.0f : v3515);
                float v3518 = (v3517 + 1.0f);
                float v3519 = saturate(v3518);
                float v3523 = (v3486 * v3228);
                float v3527 = (v3488 * v3228);
                float v3531 = (v3490 * v3228);
                float v3532 = mad(v3519, v3513, 2.0f);
                float v3533 = mad(v3495, v3229, v3523);
                float v3534 = mad(v3497, v3229, v3527);
                float v3535 = mad(v3499, v3229, v3531);
                uint v3536 = (v3243 + 144u);
                uint v3537 = min(v3536, 2147483584u);
                float4 v3538 = asfloat(h_ByteAddressBuffer(v3244).Load4(v3537));
                v3539 = v3538.x;
                v3541 = v3538.y;
                v3543 = v3538.z;
                uint v3545 = (v3243 + 160u);
                uint v3546 = min(v3545, 2147483584u);
                float4 v3547 = asfloat(h_ByteAddressBuffer(v3244).Load4(v3546));
                v3548 = v3547.x;
                v3550 = v3547.y;
                v3552 = v3547.z;
                uint v3554 = (v3243 + 176u);
                uint v3555 = min(v3554, 2147483584u);
                float4 v3556 = asfloat(h_ByteAddressBuffer(v3244).Load4(v3555));
                v3557 = v3556.x;
                v3559 = v3556.y;
                v3561 = v3556.z;
                uint v3563 = (v3243 + 192u);
                uint v3564 = min(v3563, 2147483584u);
                float4 v3565 = asfloat(h_ByteAddressBuffer(v3244).Load4(v3564));
                v3566 = v3565.x;
                v3568 = v3565.y;
                v3570 = v3565.z;
                uint v3572 = (v3243 + 208u);
                uint v3573 = min(v3572, 2147483584u);
                float4 v3574 = asfloat(h_ByteAddressBuffer(v3244).Load4(v3573));
                v3575 = v3574.x;
                v3577 = v3574.y;
                v3579 = v3574.z;
                uint v3581 = (v3243 + 224u);
                uint v3582 = min(v3581, 2147483584u);
                float4 v3583 = asfloat(h_ByteAddressBuffer(v3244).Load4(v3582));
                v3584 = v3583.x;
                v3586 = v3583.y;
                v3588 = v3583.z;
                uint v3590 = (v3243 + 240u);
                uint v3591 = min(v3590, 2147483584u);
                float4 v3592 = asfloat(h_ByteAddressBuffer(v3244).Load4(v3591));
                v3593 = v3592.x;
                v3595 = v3592.y;
                v3597 = v3592.z;
                uint v3599 = (v3243 + 256u);
                uint v3600 = min(v3599, 2147483584u);
                float4 v3601 = asfloat(h_ByteAddressBuffer(v3244).Load4(v3600));
                v3602 = v3601.x;
                v3604 = v3601.y;
                v3606 = v3601.z;
                float v3608 = (asfloat(0x80000000u) - v3519);
                float v3609 = mad(v3608, v3513, -1.0f);
                v3610 = mad(v3504, v3230, v3533);
                v3611 = mad(v3506, v3230, v3534);
                v3612 = mad(v3508, v3230, v3535);
                float v3613 = mad(v3609, v3416, v3532);
                float v3614 = round(v3613);
                v3615 = max(1.0f, v3614);
                v3616 = mad(v3539, v3610, v3575);
                v3617 = mad(v3541, v3611, v3577);
                v3618 = mad(v3543, v3612, v3579);
                float v3619 = abs(v3616);
                float v3620 = abs(v3617);
                v3629 = max(v3619, v3620);
                if (v3480) {
                    _t42 = 3651u;
                } else {
                    _t42 = 3631u;
                }
            }
            if (_t42 == 3631u)
            {
                float v3632 = (-0.5f + v3618);
                float v3633 = abs(v3632);
                float v3634 = (-0.400000006f + v3633);
                float v3639 = max(0.0f, v3634);
                float v3642 = (5.00000048f * v3639);
                float v3650 = max(v3642, v3629);
                v3653 = v3650;
                _t42 = 3652u;
            }
            if (_t42 == 3651u)
            {
                v3653 = v3629;
                _t42 = 3652u;
            }
            if (_t42 == 3652u)
            {
                bool v3654 = (v3481 > v3653);
                if (v3654) {
                    _t42 = 3656u;
                } else {
                    _t42 = 3655u;
                }
            }
            if (_t42 == 3655u)
            {
                v3668 = 8u;
                _t42 = 3667u;
            }
            if (_t42 == 3656u)
            {
                uint v3660 = (v133 + 1324u);
                float4 v3661 = float4(asfloat(h_ByteAddressBuffer(v123).Load(v3660)), 0.0f, 0.0f, 0.0f);
                float v3662 = v3661.x;
                uint v3664 = asuint(v3662);
                bool v3665 = (v3664 == 1065353216u);
                uint v3666 = (v3665 ? 9u : 8u);
                v3668 = v3666;
                _t42 = 3667u;
            }
            if (_t42 == 3667u)
            {
                v3669 = mad(v3548, v3610, v3584);
                v3670 = mad(v3550, v3611, v3586);
                v3671 = mad(v3552, v3612, v3588);
                float v3672 = abs(v3669);
                float v3673 = abs(v3670);
                v3682 = max(v3672, v3673);
                if (v3476) {
                    _t42 = 3685u;
                } else {
                    _t42 = 3684u;
                }
            }
            if (_t42 == 3684u)
            {
                v3706 = v3682;
                _t42 = 3705u;
            }
            if (_t42 == 3685u)
            {
                float v3686 = (-0.5f + v3671);
                float v3687 = abs(v3686);
                float v3688 = (-0.400000006f + v3687);
                float v3693 = max(0.0f, v3688);
                float v3696 = (5.00000048f * v3693);
                float v3704 = max(v3696, v3682);
                v3706 = v3704;
                _t42 = 3705u;
            }
            if (_t42 == 3705u)
            {
                uint v3707 = (2u | v3668);
                bool v3708 = (v3481 > v3706);
                v3709 = (v3708 ? v3707 : v3668);
                v3710 = mad(v3557, v3610, v3593);
                v3711 = mad(v3559, v3611, v3595);
                v3712 = mad(v3561, v3612, v3597);
                float v3713 = abs(v3710);
                float v3714 = abs(v3711);
                v3723 = max(v3713, v3714);
                if (v3476) {
                    _t42 = 3726u;
                } else {
                    _t42 = 3725u;
                }
            }
            if (_t42 == 3725u)
            {
                v3747 = v3723;
                _t42 = 3746u;
            }
            if (_t42 == 3726u)
            {
                float v3727 = (-0.5f + v3712);
                float v3728 = abs(v3727);
                float v3729 = (-0.400000006f + v3728);
                float v3734 = max(0.0f, v3729);
                float v3737 = (5.00000048f * v3734);
                float v3745 = max(v3737, v3723);
                v3747 = v3745;
                _t42 = 3746u;
            }
            if (_t42 == 3746u)
            {
                uint v3748 = (4u | v3709);
                bool v3749 = (v3481 > v3747);
                v3750 = (v3749 ? v3748 : v3709);
                v3751 = mad(v3568, v3611, v3604);
                v3752 = mad(v3566, v3610, v3602);
                v3753 = mad(v3570, v3612, v3606);
                float v3754 = abs(v3752);
                float v3755 = abs(v3751);
                v3764 = max(v3754, v3755);
                if (v3476) {
                    _t42 = 3767u;
                } else {
                    _t42 = 3766u;
                }
            }
            if (_t42 == 3766u)
            {
                v3788 = v3764;
                _t42 = 3787u;
            }
            if (_t42 == 3767u)
            {
                float v3768 = (-0.5f + v3753);
                float v3769 = abs(v3768);
                float v3770 = (-0.400000006f + v3769);
                float v3775 = max(0.0f, v3770);
                float v3778 = (5.00000048f * v3775);
                float v3786 = max(v3778, v3764);
                v3788 = v3786;
                _t42 = 3787u;
            }
            if (_t42 == 3787u)
            {
                uint v3789 = firstbitlow(v3750);
                v3790 = (1u == v3789);
                v3791 = (2u == v3789);
                v3792 = (3u == v3789);
                float v3793 = float(int(v3789));
                float v3794 = (v3790 ? v3670 : v3617);
                float v3795 = (v3790 ? v3669 : v3616);
                float v3796 = (v3790 ? v3671 : v3618);
                float v3797 = (0.5f + v3793);
                float v3798 = (v3791 ? v3711 : v3794);
                float v3799 = (v3791 ? v3710 : v3795);
                v3800 = (v3791 ? v3712 : v3796);
                float v3801 = (v3792 ? v3751 : v3798);
                v3802 = (v3792 ? v3752 : v3799);
                v3803 = (v3792 ? v3753 : v3800);
                float v3804 = (v3797 + v3801);
                v3805 = (0.5f + v3802);
                v3808 = (0.25f * v3804);
                v3809 = (1.0f < v3615);
                if (v3809) {
                    _t42 = 3811u;
                } else {
                    _t42 = 3810u;
                }
            }
            if (_t42 == 3810u)
            {
                float _t165 = v3653;
                float _t166 = v3800;
                float _t167 = v3802;
                float _t168 = v3615;
                float _t169 = v3575;
                float _t170 = v3577;
                float _t171 = v3706;
                float _t172 = v3788;
                float _t173 = v3747;
                float _t174 = v3805;
                float _t175 = v3808;
                float _t176 = v3803;
                v4583 = _t165;
                v4584 = _t166;
                v4585 = _t167;
                v4586 = _t168;
                v4587 = _t169;
                v4588 = _t170;
                v4589 = _t171;
                v4590 = _t172;
                v4591 = _t173;
                v4592 = _t174;
                v4593 = _t175;
                v4594 = _t176;
                _t42 = 4582u;
            }
            if (_t42 == 3811u)
            {
                float v3812 = (v1259 + v1248);
                float v3813 = mad(v1248, v395, v577);
                float v3814 = mad(v1248, v396, v585);
                float v3815 = mad(v1248, v397, v595);
                v3816 = (1.0f / v3615);
                float v3817 = mad(v3812, v395, v577);
                float v3818 = mad(v3812, v396, v585);
                float v3819 = (v502 + v3813);
                float v3820 = mad(v3812, v397, v595);
                float v3821 = (v504 + v3814);
                float v3822 = (v502 + v3817);
                float v3823 = (v504 + v3818);
                float v3824 = (v506 + v3820);
                float v3825 = (v506 + v3815);
                float v3830 = (v898 * v3816);
                float v3834 = (v3486 * v3819);
                float v3837 = (v3488 * v3819);
                float v3840 = (v3490 * v3819);
                float v3844 = (v3486 * v3822);
                float v3847 = (v3488 * v3822);
                float v3850 = (v3490 * v3822);
                float v3851 = mad(v3495, v3821, v3834);
                float v3852 = mad(v3497, v3821, v3837);
                float v3853 = mad(v3495, v3823, v3844);
                float v3854 = mad(v3497, v3823, v3847);
                float v3855 = mad(v3499, v3821, v3840);
                float v3856 = mad(v3499, v3823, v3850);
                float v3857 = mad(v3504, v3825, v3851);
                float v3858 = mad(v3506, v3825, v3852);
                float v3859 = mad(v3506, v3824, v3854);
                float v3860 = mad(v3504, v3824, v3853);
                float v3861 = mad(v3508, v3825, v3855);
                float v3862 = mad(v3508, v3824, v3856);
                float v3863 = (-1.0f + v898);
                v3864 = (v3859 - v3858);
                v3865 = (v3860 - v3857);
                v3866 = (v3862 - v3861);
                v3867 = (v3863 + v3615);
                v3868 = mad(v3830, v3864, v3858);
                v3869 = mad(v3830, v3865, v3857);
                float v3873 = (v3867 * v3816);
                v3874 = mad(v3830, v3866, v3861);
                v3875 = mad(v3539, v3869, v3575);
                v3876 = mad(v3541, v3868, v3577);
                v3877 = mad(v3873, v3865, v3857);
                v3878 = mad(v3873, v3864, v3858);
                v3879 = mad(v3873, v3866, v3861);
                v3880 = mad(v3543, v3874, v3579);
                float v3881 = abs(v3875);
                float v3882 = abs(v3876);
                v3891 = max(v3881, v3882);
                if (v3476) {
                    _t42 = 3894u;
                } else {
                    _t42 = 3893u;
                }
            }
            if (_t42 == 3893u)
            {
                v3915 = v3891;
                _t42 = 3914u;
            }
            if (_t42 == 3894u)
            {
                float v3895 = (-0.5f + v3880);
                float v3896 = abs(v3895);
                float v3897 = (-0.400000006f + v3896);
                float v3902 = max(0.0f, v3897);
                float v3905 = (5.00000048f * v3902);
                float v3913 = max(v3905, v3891);
                v3915 = v3913;
                _t42 = 3914u;
            }
            if (_t42 == 3914u)
            {
                bool v3916 = (v3481 > v3915);
                if (v3916) {
                    _t42 = 3918u;
                } else {
                    _t42 = 3917u;
                }
            }
            if (_t42 == 3917u)
            {
                v3930 = 8u;
                _t42 = 3929u;
            }
            if (_t42 == 3918u)
            {
                uint v3922 = (v133 + 1324u);
                float4 v3923 = float4(asfloat(h_ByteAddressBuffer(v123).Load(v3922)), 0.0f, 0.0f, 0.0f);
                float v3924 = v3923.x;
                uint v3926 = asuint(v3924);
                bool v3927 = (v3926 == 1065353216u);
                uint v3928 = (v3927 ? 9u : 8u);
                v3930 = v3928;
                _t42 = 3929u;
            }
            if (_t42 == 3929u)
            {
                v3931 = mad(v3548, v3869, v3584);
                v3932 = mad(v3550, v3868, v3586);
                v3933 = mad(v3552, v3874, v3588);
                float v3934 = abs(v3931);
                float v3935 = abs(v3932);
                v3944 = max(v3934, v3935);
                if (v3476) {
                    _t42 = 3947u;
                } else {
                    _t42 = 3946u;
                }
            }
            if (_t42 == 3946u)
            {
                v3968 = v3944;
                _t42 = 3967u;
            }
            if (_t42 == 3947u)
            {
                float v3948 = (-0.5f + v3933);
                float v3949 = abs(v3948);
                float v3950 = (-0.400000006f + v3949);
                float v3955 = max(0.0f, v3950);
                float v3958 = (5.00000048f * v3955);
                float v3966 = max(v3958, v3944);
                v3968 = v3966;
                _t42 = 3967u;
            }
            if (_t42 == 3967u)
            {
                uint v3969 = (2u | v3930);
                bool v3970 = (v3481 > v3968);
                v3971 = (v3970 ? v3969 : v3930);
                v3972 = mad(v3557, v3869, v3593);
                v3973 = mad(v3559, v3868, v3595);
                v3974 = mad(v3561, v3874, v3597);
                float v3975 = abs(v3972);
                float v3976 = abs(v3973);
                v3985 = max(v3975, v3976);
                if (v3476) {
                    _t42 = 3988u;
                } else {
                    _t42 = 3987u;
                }
            }
            if (_t42 == 3987u)
            {
                v4009 = v3985;
                _t42 = 4008u;
            }
            if (_t42 == 3988u)
            {
                float v3989 = (-0.5f + v3974);
                float v3990 = abs(v3989);
                float v3991 = (-0.400000006f + v3990);
                float v3996 = max(0.0f, v3991);
                float v3999 = (5.00000048f * v3996);
                float v4007 = max(v3999, v3985);
                v4009 = v4007;
                _t42 = 4008u;
            }
            if (_t42 == 4008u)
            {
                uint v4010 = (4u | v3971);
                bool v4011 = (v3481 > v4009);
                v4012 = (v4011 ? v4010 : v3971);
                v4013 = mad(v3566, v3869, v3602);
                v4014 = mad(v3568, v3868, v3604);
                v4015 = mad(v3570, v3874, v3606);
                float v4016 = abs(v4013);
                float v4017 = abs(v4014);
                v4026 = max(v4016, v4017);
                if (v3476) {
                    _t42 = 4029u;
                } else {
                    _t42 = 4028u;
                }
            }
            if (_t42 == 4028u)
            {
                v4050 = v4026;
                _t42 = 4049u;
            }
            if (_t42 == 4029u)
            {
                float v4030 = (-0.5f + v4015);
                float v4031 = abs(v4030);
                float v4032 = (-0.400000006f + v4031);
                float v4037 = max(0.0f, v4032);
                float v4040 = (5.00000048f * v4037);
                float v4048 = max(v4040, v4026);
                v4050 = v4048;
                _t42 = 4049u;
            }
            if (_t42 == 4049u)
            {
                v4051 = firstbitlow(v4012);
                v4052 = (1u == v4051);
                v4053 = (2u == v4051);
                v4054 = (3u == v4051);
                float v4055 = (v4052 ? v3932 : v3876);
                float v4056 = (v4052 ? v3931 : v3875);
                float v4057 = float(int(v4051));
                float v4058 = (v4052 ? v3933 : v3880);
                float v4059 = (v4053 ? v3973 : v4055);
                float v4060 = (v4053 ? v3972 : v4056);
                float v4061 = (0.5f + v4057);
                float v4062 = (v4053 ? v3974 : v4058);
                float v4063 = (v4054 ? v4014 : v4059);
                float v4064 = (v4054 ? v4013 : v4060);
                v4065 = mad(v3539, v3877, v3575);
                v4066 = mad(v3541, v3878, v3577);
                v4067 = (v4061 + v4063);
                v4068 = (v4054 ? v4015 : v4062);
                v4069 = mad(v3543, v3879, v3579);
                v4070 = (0.5f + v4064);
                float v4071 = abs(v4065);
                float v4072 = abs(v4066);
                v4081 = max(v4071, v4072);
                v4085 = (0.25f * v4067);
                if (v3476) {
                    _t42 = 4087u;
                } else {
                    _t42 = 4086u;
                }
            }
            if (_t42 == 4086u)
            {
                v4108 = v4081;
                _t42 = 4107u;
            }
            if (_t42 == 4087u)
            {
                float v4088 = (-0.5f + v4069);
                float v4089 = abs(v4088);
                float v4090 = (-0.400000006f + v4089);
                float v4095 = max(0.0f, v4090);
                float v4098 = (5.00000048f * v4095);
                float v4106 = max(v4098, v4081);
                v4108 = v4106;
                _t42 = 4107u;
            }
            if (_t42 == 4107u)
            {
                bool v4109 = (v3481 > v4108);
                if (v4109) {
                    _t42 = 4111u;
                } else {
                    _t42 = 4110u;
                }
            }
            if (_t42 == 4110u)
            {
                v4123 = 8u;
                _t42 = 4122u;
            }
            if (_t42 == 4111u)
            {
                uint v4115 = (v133 + 1324u);
                float4 v4116 = float4(asfloat(h_ByteAddressBuffer(v123).Load(v4115)), 0.0f, 0.0f, 0.0f);
                float v4117 = v4116.x;
                uint v4119 = asuint(v4117);
                bool v4120 = (v4119 == 1065353216u);
                uint v4121 = (v4120 ? 9u : 8u);
                v4123 = v4121;
                _t42 = 4122u;
            }
            if (_t42 == 4122u)
            {
                v4124 = mad(v3548, v3877, v3584);
                v4125 = mad(v3550, v3878, v3586);
                v4126 = mad(v3552, v3879, v3588);
                float v4127 = abs(v4124);
                float v4128 = abs(v4125);
                v4137 = max(v4127, v4128);
                if (v3476) {
                    _t42 = 4140u;
                } else {
                    _t42 = 4139u;
                }
            }
            if (_t42 == 4139u)
            {
                v4161 = v4137;
                _t42 = 4160u;
            }
            if (_t42 == 4140u)
            {
                float v4141 = (-0.5f + v4126);
                float v4142 = abs(v4141);
                float v4143 = (-0.400000006f + v4142);
                float v4148 = max(0.0f, v4143);
                float v4151 = (5.00000048f * v4148);
                float v4159 = max(v4151, v4137);
                v4161 = v4159;
                _t42 = 4160u;
            }
            if (_t42 == 4160u)
            {
                bool v4162 = (v3481 > v4161);
                uint v4163 = (2u | v4123);
                v4164 = (v4162 ? v4163 : v4123);
                v4165 = mad(v3557, v3877, v3593);
                v4166 = mad(v3559, v3878, v3595);
                v4167 = mad(v3561, v3879, v3597);
                float v4168 = abs(v4165);
                float v4169 = abs(v4166);
                v4178 = max(v4168, v4169);
                if (v3476) {
                    _t42 = 4181u;
                } else {
                    _t42 = 4180u;
                }
            }
            if (_t42 == 4180u)
            {
                v4202 = v4178;
                _t42 = 4201u;
            }
            if (_t42 == 4181u)
            {
                float v4182 = (-0.5f + v4167);
                float v4183 = abs(v4182);
                float v4184 = (-0.400000006f + v4183);
                float v4189 = max(0.0f, v4184);
                float v4192 = (5.00000048f * v4189);
                float v4200 = max(v4192, v4178);
                v4202 = v4200;
                _t42 = 4201u;
            }
            if (_t42 == 4201u)
            {
                uint v4203 = (4u | v4164);
                bool v4204 = (v3481 > v4202);
                uint v4205 = (v4204 ? v4203 : v4164);
                bool v4206 = (0.0f > v4068);
                v4207 = firstbitlow(v4205);
                bool v4208 = (1u == v4207);
                bool v4209 = (2u == v4207);
                bool v4210 = (3u == v4207);
                float v4211 = (v4208 ? v4125 : v4066);
                float v4212 = (v4208 ? v4124 : v4065);
                float v4213 = float(int(v4207));
                float v4214 = mad(v3568, v3878, v3604);
                float v4215 = (v4208 ? v4126 : v4069);
                float v4216 = (v4209 ? v4166 : v4211);
                float v4217 = mad(v3566, v3877, v3602);
                float v4218 = (v4209 ? v4165 : v4212);
                float v4219 = (0.5f + v4213);
                float v4220 = (v4209 ? v4167 : v4215);
                float v4221 = (v4210 ? v4214 : v4216);
                float v4222 = mad(v3570, v3879, v3606);
                float v4223 = (v4210 ? v4217 : v4218);
                v4224 = (v4219 + v4221);
                v4225 = (v4210 ? v4222 : v4220);
                v4226 = (0.5f + v4223);
                v4229 = (0.25f * v4224);
                bool v4230 = (!(1.0f < v4068));
                bool v4231 = (v4206 ? false : v4230);
                float v4232 = (v4052 ? v3968 : v3915);
                float v4233 = (v4053 ? v4009 : v4232);
                float v4234 = (v4054 ? v4050 : v4233);
                float v4235 = abs(v4234);
                bool v4236 = (v4235 <= 0.5f);
                uint v4237 = (v4236 ? 4294967295u : 0u);
                uint v4238 = (v4231 ? v4237 : 0u);
                bool v4239 = (4294967295u == v4238);
                if (v4239) {
                    _t42 = 4241u;
                } else {
                    _t42 = 4240u;
                }
            }
            if (_t42 == 4240u)
            {
                float _t177 = v2936;
                float _t178 = v2936;
                float _t179 = v2936;
                float _t180 = v3864;
                float _t181 = v3805;
                float _t182 = v3808;
                float _t183 = v3803;
                v4575 = _t177;
                v4576 = _t178;
                v4577 = _t179;
                v4578 = _t180;
                v4579 = _t181;
                v4580 = _t182;
                v4581 = _t183;
                _t42 = 4574u;
            }
            if (_t42 == 4241u)
            {
                uint v4249 = asuint(asfloat(h_t252_6));
                uint v4250 = min(v4249, NULL_SLOT);
                float4 v4255 = h_Texture2D_float4(v4250).SampleLevel(s6, float2(v3805, v3808), 0.0f);
                float v4256 = v4255.x;
                bool v4257 = (v4256 < v3803);
                if (v4257) {
                    _t42 = 4259u;
                } else {
                    _t42 = 4258u;
                }
            }
            if (_t42 == 4258u)
            {
                float _t184 = 1.0f;
                float _t185 = 1.0f;
                float _t186 = 1.0f;
                v4276 = _t184;
                v4277 = _t185;
                v4278 = _t186;
                _t42 = 4275u;
            }
            if (_t42 == 4259u)
            {
                uint v4267 = asuint(asfloat(h_t252_4));
                uint v4268 = min(v4267, NULL_SLOT);
                float4 v4271 = h_Texture2D_float4(v4268).SampleLevel(s0, float2(v3805, v3808), 0.0f);
                float v4272 = v4271.x;
                float v4273 = v4271.y;
                float v4274 = v4271.z;
                float _t187 = v4272;
                float _t188 = v4273;
                float _t189 = v4274;
                v4276 = _t187;
                v4277 = _t188;
                v4278 = _t189;
                _t42 = 4275u;
            }
            if (_t42 == 4275u)
            {
                v4279 = (-1.0f + v3615);
                v4280 = (1.0f < v4279);
                uint v4288 = asuint(asfloat(h_t252_20));
                v4289 = min(v4288, NULL_SLOT);
                float4 v4294 = float4(h_Texture2D_float4(v4289).SampleCmpLevelZero(s7, float2(v4070, v4085), v4068), 0.0f, 0.0f, 0.0f);
                v4295 = v4294.x;
                v4296 = (v4051 == v4207);
                if (v4296) {
                    _t42 = 4298u;
                } else {
                    _t42 = 4297u;
                }
            }
            if (_t42 == 4297u)
            {
                float _t190 = v3575;
                float _t191 = v3577;
                float _t192 = v3579;
                float _t193 = v3865;
                float _t194 = v3864;
                float _t195 = v4295;
                v4339 = _t190;
                v4340 = _t191;
                v4341 = _t192;
                v4342 = _t193;
                v4343 = _t194;
                v4344 = _t195;
                _t42 = 4338u;
            }
            if (_t42 == 4298u)
            {
                if (v4280) {
                    _t42 = 4300u;
                } else {
                    _t42 = 4299u;
                }
            }
            if (_t42 == 4299u)
            {
                float _t196 = v3577;
                float _t197 = v3579;
                float _t198 = v3865;
                float _t199 = v3864;
                float _t200 = v4295;
                v4330 = _t196;
                v4331 = _t197;
                v4332 = _t198;
                v4333 = _t199;
                v4334 = _t200;
                _t42 = 4329u;
            }
            if (_t42 == 4300u)
            {
                float v4301 = (v4224 - v4067);
                v4302 = (v4226 - v4070);
                v4303 = (v4225 - v4068);
                v4306 = (0.25f * v4301);
                uint _t201 = 0u;
                float _t202 = 1.0f;
                float _t203 = v4295;
                v4308 = _t201;
                v4309 = _t202;
                v4310 = _t203;
                _t42 = 4307u;
            }
            if (_t42 == 4307u)
            {
                uint _t204 = 0u;
                for (;;)
                {
                    float v4311 = (1.0f / v4279);
                    float v4312 = (v4309 * v4311);
                    bool v4313 = (v4309 == 0.0f);
                    bool v4314 = (v4311 == 0.0f);
                    bool v4315 = (v4313 || v4314);
                    float v4316 = (v4315 ? 0.0f : v4312);
                    v4317 = (1.0f + v4309);
                    v4318 = mad(v4316, v4302, v4070);
                    v4319 = mad(v4306, v4316, v4085);
                    float v4320 = mad(v4316, v4303, v4068);
                    float4 v4321 = float4(h_Texture2D_float4(v4289).SampleCmpLevelZero(s7, float2(v4318, v4319), v4320), 0.0f, 0.0f, 0.0f);
                    float v4322 = v4321.x;
                    v4323 = (v4322 + v4310);
                    bool v4324 = (v4317 >= v4279);
                    if (v4324) {
                        break;
                    } else {
                        _t204 = 4325u;
                    }
                    if (_t204 == 4325u)
                    {
                        uint v4326 = (v4308 + 1u);
                        bool v4327 = (v4326 < 65536u);
                        if (v4327) {
                            uint _t205 = v4326;
                            float _t206 = v4317;
                            float _t207 = v4323;
                            v4308 = _t205;
                            v4309 = _t206;
                            v4310 = _t207;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t42 = 4328u;
            }
            if (_t42 == 4328u)
            {
                float _t208 = v4319;
                float _t209 = v4318;
                float _t210 = v4303;
                float _t211 = v4317;
                float _t212 = v4323;
                v4330 = _t208;
                v4331 = _t209;
                v4332 = _t210;
                v4333 = _t211;
                v4334 = _t212;
                _t42 = 4329u;
            }
            if (_t42 == 4329u)
            {
                float4 v4335 = float4(h_Texture2D_float4(v4289).SampleCmpLevelZero(s7, float2(v4226, v4229), v4225), 0.0f, 0.0f, 0.0f);
                float v4336 = v4335.x;
                float v4337 = (v4336 + v4334);
                float _t213 = v4337;
                float _t214 = v4330;
                float _t215 = v4331;
                float _t216 = v4332;
                float _t217 = v4333;
                float _t218 = v4334;
                v4339 = _t213;
                v4340 = _t214;
                v4341 = _t215;
                v4342 = _t216;
                v4343 = _t217;
                v4344 = _t218;
                _t42 = 4338u;
            }
            if (_t42 == 4338u)
            {
                if (v4296) {
                    _t42 = 4552u;
                } else {
                    _t42 = 4345u;
                }
            }
            if (_t42 == 4345u)
            {
                if (v4280) {
                    _t42 = 4347u;
                } else {
                    _t42 = 4346u;
                }
            }
            if (_t42 == 4346u)
            {
                float _t219 = v4344;
                float _t220 = v3803;
                v4547 = _t219;
                v4548 = _t220;
                _t42 = 4546u;
            }
            if (_t42 == 4347u)
            {
                float v4348 = (v3867 - v898);
                float v4352 = (v4348 * v3816);
                v4357 = (v4342 * v4352);
                v4361 = (v4343 * v4352);
                v4365 = (v3866 * v4352);
                v4369 = (v133 + 1324u);
                uint _t221 = 0u;
                float _t222 = v4344;
                float _t223 = 1.0f;
                v4371 = _t221;
                v4372 = _t222;
                v4373 = _t223;
                _t42 = 4370u;
            }
            if (_t42 == 4370u)
            {
                uint _t224 = 0u;
                for (;;)
                {
                    float v4374 = (1.0f / v4279);
                    float v4375 = (v4373 * v4374);
                    bool v4376 = (v4373 == 0.0f);
                    bool v4377 = (v4374 == 0.0f);
                    bool v4378 = (v4376 || v4377);
                    float v4379 = (v4378 ? 0.0f : v4375);
                    v4380 = mad(v4379, v4357, v3869);
                    v4381 = mad(v4379, v4361, v3868);
                    v4382 = mad(v4379, v4365, v3874);
                    v4383 = mad(v3539, v4380, v4339);
                    v4384 = mad(v3541, v4381, v4340);
                    v4385 = mad(v3543, v4382, v4341);
                    float v4386 = abs(v4383);
                    float v4387 = abs(v4384);
                    v4396 = max(v4386, v4387);
                    if (v3476) {
                        _t224 = 4399u;
                    } else {
                        _t224 = 4398u;
                    }
                    if (_t224 == 4398u)
                    {
                        v4420 = v4396;
                        _t224 = 4419u;
                    }
                    if (_t224 == 4399u)
                    {
                        float v4400 = (-0.5f + v4385);
                        float v4401 = abs(v4400);
                        float v4402 = (-0.400000006f + v4401);
                        float v4407 = max(0.0f, v4402);
                        float v4408 = (5.00000048f * v4407);
                        bool v4409 = (v4407 == 0.0f);
                        float v4410 = (v4409 ? 0.0f : v4408);
                        float v4418 = max(v4410, v4396);
                        v4420 = v4418;
                        _t224 = 4419u;
                    }
                    if (_t224 == 4419u)
                    {
                        bool v4421 = (v3481 > v4420);
                        if (v4421) {
                            _t224 = 4423u;
                        } else {
                            _t224 = 4422u;
                        }
                    }
                    if (_t224 == 4422u)
                    {
                        v4431 = 8u;
                        _t224 = 4430u;
                    }
                    if (_t224 == 4423u)
                    {
                        float4 v4424 = float4(asfloat(h_ByteAddressBuffer(v123).Load(v4369)), 0.0f, 0.0f, 0.0f);
                        float v4425 = v4424.x;
                        uint v4427 = asuint(v4425);
                        bool v4428 = (v4427 == 1065353216u);
                        uint v4429 = (v4428 ? 9u : 8u);
                        v4431 = v4429;
                        _t224 = 4430u;
                    }
                    if (_t224 == 4430u)
                    {
                        v4432 = mad(v3548, v4380, v3584);
                        v4433 = mad(v3550, v4381, v3586);
                        v4434 = mad(v3552, v4382, v3588);
                        float v4435 = abs(v4432);
                        float v4436 = abs(v4433);
                        v4445 = max(v4435, v4436);
                        if (v3476) {
                            _t224 = 4448u;
                        } else {
                            _t224 = 4447u;
                        }
                    }
                    if (_t224 == 4447u)
                    {
                        v4469 = v4445;
                        _t224 = 4468u;
                    }
                    if (_t224 == 4448u)
                    {
                        float v4449 = (-0.5f + v4434);
                        float v4450 = abs(v4449);
                        float v4451 = (-0.400000006f + v4450);
                        float v4456 = max(0.0f, v4451);
                        float v4457 = (5.00000048f * v4456);
                        bool v4458 = (v4456 == 0.0f);
                        float v4459 = (v4458 ? 0.0f : v4457);
                        float v4467 = max(v4459, v4445);
                        v4469 = v4467;
                        _t224 = 4468u;
                    }
                    if (_t224 == 4468u)
                    {
                        uint v4470 = (2u | v4431);
                        bool v4471 = (v3481 > v4469);
                        v4472 = (v4471 ? v4470 : v4431);
                        v4473 = mad(v3557, v4380, v3593);
                        v4474 = mad(v3559, v4381, v3595);
                        v4475 = mad(v3561, v4382, v3597);
                        float v4476 = abs(v4473);
                        float v4477 = abs(v4474);
                        v4486 = max(v4476, v4477);
                        if (v3476) {
                            _t224 = 4489u;
                        } else {
                            _t224 = 4488u;
                        }
                    }
                    if (_t224 == 4488u)
                    {
                        v4510 = v4486;
                        _t224 = 4509u;
                    }
                    if (_t224 == 4489u)
                    {
                        float v4490 = (-0.5f + v4475);
                        float v4491 = abs(v4490);
                        float v4492 = (-0.400000006f + v4491);
                        float v4497 = max(0.0f, v4492);
                        float v4498 = (5.00000048f * v4497);
                        bool v4499 = (v4497 == 0.0f);
                        float v4500 = (v4499 ? 0.0f : v4498);
                        float v4508 = max(v4500, v4486);
                        v4510 = v4508;
                        _t224 = 4509u;
                    }
                    if (_t224 == 4509u)
                    {
                        uint v4511 = (4u | v4472);
                        bool v4512 = (v3481 > v4510);
                        uint v4513 = (v4512 ? v4511 : v4472);
                        v4514 = (1.0f + v4373);
                        uint v4515 = firstbitlow(v4513);
                        bool v4516 = (1u == v4515);
                        bool v4517 = (2u == v4515);
                        bool v4518 = (3u == v4515);
                        float v4519 = (v4516 ? v4433 : v4384);
                        float v4520 = (v4516 ? v4432 : v4383);
                        float v4521 = float(int(v4515));
                        float v4522 = mad(v3568, v4381, v3604);
                        float v4523 = (v4516 ? v4434 : v4385);
                        float v4524 = (v4517 ? v4474 : v4519);
                        float v4525 = mad(v3566, v4380, v3602);
                        float v4526 = (v4517 ? v4473 : v4520);
                        float v4527 = (0.5f + v4521);
                        float v4528 = (v4517 ? v4475 : v4523);
                        float v4529 = (v4518 ? v4522 : v4524);
                        float v4530 = mad(v3570, v4382, v3606);
                        float v4531 = (v4518 ? v4525 : v4526);
                        float v4532 = (v4527 + v4529);
                        float v4533 = (v4518 ? v4530 : v4528);
                        float v4534 = (0.5f + v4531);
                        float v4535 = (0.25f * v4532);
                        bool v4536 = (v4532 == 0.0f);
                        float v4537 = (v4536 ? 0.0f : v4535);
                        float4 v4538 = float4(h_Texture2D_float4(v4289).SampleCmpLevelZero(s7, float2(v4534, v4537), v4533), 0.0f, 0.0f, 0.0f);
                        v4539 = v4538.x;
                        v4540 = (v4539 + v4372);
                        bool v4541 = (v4514 >= v4279);
                        if (v4541) {
                            break;
                        } else {
                            _t224 = 4542u;
                        }
                    }
                    if (_t224 == 4542u)
                    {
                        uint v4543 = (v4371 + 1u);
                        bool v4544 = (v4543 < 65536u);
                        if (v4544) {
                            uint _t225 = v4543;
                            float _t226 = v4540;
                            float _t227 = v4514;
                            v4371 = _t225;
                            v4372 = _t226;
                            v4373 = _t227;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t42 = 4545u;
            }
            if (_t42 == 4545u)
            {
                float _t228 = v4540;
                float _t229 = v4539;
                v4547 = _t228;
                v4548 = _t229;
                _t42 = 4546u;
            }
            if (_t42 == 4546u)
            {
                float4 v4549 = float4(h_Texture2D_float4(v4289).SampleCmpLevelZero(s7, float2(v4226, v4229), v4225), 0.0f, 0.0f, 0.0f);
                float v4550 = v4549.x;
                float v4551 = (v4550 + v4547);
                float _t230 = v4551;
                float _t231 = v4547;
                float _t232 = v4548;
                v4554 = _t230;
                v4555 = _t231;
                v4556 = _t232;
                _t42 = 4553u;
            }
            if (_t42 == 4552u)
            {
                float _t233 = v4339;
                float _t234 = v4344;
                float _t235 = v3803;
                v4554 = _t233;
                v4555 = _t234;
                v4556 = _t235;
                _t42 = 4553u;
            }
            if (_t42 == 4553u)
            {
                float v4560 = (v4554 * v3816);
                float v4565 = (v4560 * v4276);
                float v4569 = (v4560 * v4277);
                float v4573 = (v4560 * v4278);
                float _t236 = v4565;
                float _t237 = v4569;
                float _t238 = v4573;
                float _t239 = v4343;
                float _t240 = v4555;
                float _t241 = v4279;
                float _t242 = v4556;
                v4575 = _t236;
                v4576 = _t237;
                v4577 = _t238;
                v4578 = _t239;
                v4579 = _t240;
                v4580 = _t241;
                v4581 = _t242;
                _t42 = 4574u;
            }
            if (_t42 == 4574u)
            {
                float _t243 = v4575;
                float _t244 = v4576;
                float _t245 = v4577;
                float _t246 = v4576;
                float _t247 = v4575;
                float _t248 = v4577;
                float _t249 = v4578;
                float _t250 = v3866;
                float _t251 = v3868;
                float _t252 = v4579;
                float _t253 = v4580;
                float _t254 = v4581;
                v4583 = _t243;
                v4584 = _t244;
                v4585 = _t245;
                v4586 = _t246;
                v4587 = _t247;
                v4588 = _t248;
                v4589 = _t249;
                v4590 = _t250;
                v4591 = _t251;
                v4592 = _t252;
                v4593 = _t253;
                v4594 = _t254;
                _t42 = 4582u;
            }
            if (_t42 == 4582u)
            {
                if (v3809) {
                    _t42 = 4702u;
                } else {
                    _t42 = 4595u;
                }
            }
            if (_t42 == 4595u)
            {
                bool v4596 = (1.0f < v4594);
                bool v4597 = (!(0.0f > v4594));
                bool v4598 = (v4596 ? false : v4597);
                float v4599 = (v3790 ? v4589 : v4583);
                float v4600 = (v3791 ? v4591 : v4599);
                float v4601 = (v3792 ? v4590 : v4600);
                float v4602 = abs(v4601);
                bool v4603 = (v4602 <= 0.5f);
                uint v4604 = (v4603 ? 4294967295u : 0u);
                uint v4605 = (v4598 ? v4604 : 0u);
                bool v4606 = (4294967295u == v4605);
                if (v4606) {
                    _t42 = 4608u;
                } else {
                    _t42 = 4607u;
                }
            }
            if (_t42 == 4607u)
            {
                float _t255 = v2936;
                float _t256 = v2936;
                float _t257 = v2936;
                float _t258 = v2936;
                float _t259 = v2936;
                float _t260 = v2936;
                v4704 = _t255;
                v4705 = _t256;
                v4706 = _t257;
                v4707 = _t258;
                v4708 = _t259;
                v4709 = _t260;
                _t42 = 4703u;
            }
            if (_t42 == 4608u)
            {
                uint v4616 = asuint(asfloat(h_t252_11));
                uint v4617 = min(v4616, NULL_SLOT);
                float4 v4622 = h_Texture2D_float4(v4617).SampleLevel(s6, float2(v4592, v4593), 0.0f);
                v4623 = v4622.x;
                float v4624 = v4622.y;
                bool v4625 = (v4594 <= v4624);
                if (v4625) {
                    _t42 = 4627u;
                } else {
                    _t42 = 4626u;
                }
            }
            if (_t42 == 4626u)
            {
                float _t261 = 0.0f;
                float _t262 = 0.0f;
                float _t263 = 0.0f;
                v4699 = _t261;
                v4700 = _t262;
                v4701 = _t263;
                _t42 = 4698u;
            }
            if (_t42 == 4627u)
            {
                uint v4635 = asuint(asfloat(h_t252_6));
                uint v4636 = min(v4635, NULL_SLOT);
                float4 v4639 = h_Texture2D_float4(v4636).SampleLevel(s6, float2(v4592, v4593), 0.0f);
                float v4640 = v4639.x;
                bool v4641 = (v4640 < v4594);
                if (v4641) {
                    _t42 = 4643u;
                } else {
                    _t42 = 4642u;
                }
            }
            if (_t42 == 4642u)
            {
                float _t264 = 1.0f;
                float _t265 = 1.0f;
                float _t266 = 1.0f;
                v4660 = _t264;
                v4661 = _t265;
                v4662 = _t266;
                _t42 = 4659u;
            }
            if (_t42 == 4643u)
            {
                uint v4651 = asuint(asfloat(h_t252_4));
                uint v4652 = min(v4651, NULL_SLOT);
                float4 v4655 = h_Texture2D_float4(v4652).SampleLevel(s0, float2(v4592, v4593), 0.0f);
                float v4656 = v4655.x;
                float v4657 = v4655.y;
                float v4658 = v4655.z;
                float _t267 = v4656;
                float _t268 = v4657;
                float _t269 = v4658;
                v4660 = _t267;
                v4661 = _t268;
                v4662 = _t269;
                _t42 = 4659u;
            }
            if (_t42 == 4659u)
            {
                bool v4663 = (v4594 >= v4623);
                if (v4663) {
                    _t42 = 4665u;
                } else {
                    _t42 = 4664u;
                }
            }
            if (_t42 == 4664u)
            {
                float _t270 = v4660;
                float _t271 = v4661;
                float _t272 = v4662;
                v4695 = _t270;
                v4696 = _t271;
                v4697 = _t272;
                _t42 = 4694u;
            }
            if (_t42 == 4665u)
            {
                uint v4673 = asuint(asfloat(h_t252_20));
                uint v4674 = min(v4673, NULL_SLOT);
                float4 v4679 = float4(h_Texture2D_float4(v4674).SampleCmpLevelZero(s7, float2(v4592, v4593), v4594), 0.0f, 0.0f, 0.0f);
                float v4680 = v4679.x;
                float v4685 = (v4680 * v4660);
                float v4689 = (v4680 * v4661);
                float v4693 = (v4680 * v4662);
                float _t273 = v4685;
                float _t274 = v4689;
                float _t275 = v4693;
                v4695 = _t273;
                v4696 = _t274;
                v4697 = _t275;
                _t42 = 4694u;
            }
            if (_t42 == 4694u)
            {
                float _t276 = v4695;
                float _t277 = v4696;
                float _t278 = v4697;
                v4699 = _t276;
                v4700 = _t277;
                v4701 = _t278;
                _t42 = 4698u;
            }
            if (_t42 == 4698u)
            {
                float _t279 = v4699;
                float _t280 = v4700;
                float _t281 = v4701;
                float _t282 = v4700;
                float _t283 = v4699;
                float _t284 = v4701;
                v4704 = _t279;
                v4705 = _t280;
                v4706 = _t281;
                v4707 = _t282;
                v4708 = _t283;
                v4709 = _t284;
                _t42 = 4703u;
            }
            if (_t42 == 4702u)
            {
                float _t285 = v4583;
                float _t286 = v4584;
                float _t287 = v4585;
                float _t288 = v4586;
                float _t289 = v4587;
                float _t290 = v4588;
                v4704 = _t285;
                v4705 = _t286;
                v4706 = _t287;
                v4707 = _t288;
                v4708 = _t289;
                v4709 = _t290;
                _t42 = 4703u;
            }
            if (_t42 == 4703u)
            {
                float _t291 = v4704;
                float _t292 = v4705;
                float _t293 = v4706;
                float _t294 = v4707;
                float _t295 = v4708;
                float _t296 = v4709;
                v4712 = _t291;
                v4713 = _t292;
                v4714 = _t293;
                v4715 = _t294;
                v4716 = _t295;
                v4717 = _t296;
                _t42 = 4711u;
            }
            if (_t42 == 4710u)
            {
                float _t297 = 1.0f;
                float _t298 = 1.0f;
                float _t299 = 1.0f;
                float _t300 = v3400;
                float _t301 = v3400;
                float _t302 = v3400;
                v4712 = _t297;
                v4713 = _t298;
                v4714 = _t299;
                v4715 = _t300;
                v4716 = _t301;
                v4717 = _t302;
                _t42 = 4711u;
            }
            if (_t42 == 4711u)
            {
                v4719 = (v1270 == 0.0f);
                float v4720 = (0.000125000006f * v1270);
                float v4721 = log2(v4720);
                uint v4725 = (v530 + 1024u);
                float2 _cl7 = asfloat(h_ByteAddressBuffer(v520).Load2(v4725));
                float v4727 = _cl7.x;
                float v4734 = _cl7.y;
                uint v4743 = asuint(asfloat(h_t252_8));
                uint v4744 = (v4743 >> 31u);
                bool v4745 = (v4744 != 0u);
                uint v4746 = (v4745 ? HEAP_VIEW_SLOT : v4743);
                uint v4747 = (v4743 << 4u);
                v4748 = min(v4746, NULL_SLOT);
                uint v4757 = asuint(asfloat(h_t253_29));
                v4758 = (v4745 ? v4747 : v4757);
                uint v4762 = (v4758 + 8u);
                float4 v4763 = float4(asfloat(h_ByteAddressBuffer(v4748).Load(v4762)), 0.0f, 0.0f, 0.0f);
                v4764 = v4763.x;
                uint v4769 = (v530 + 1996u);
                float3 _cl8 = asfloat(h_ByteAddressBuffer(v520).Load3(v4769));
                float v4771 = _cl8.x;
                float v4778 = _cl8.y;
                float v4785 = _cl8.z;
                float v4787 = (0.25f * v4721);
                bool v4788 = (v4721 == 0.0f);
                float v4789 = (v4788 ? 0.0f : v4787);
                float v4790 = exp2(v4789);
                float v4791 = mad(v4785, v3228, v4771);
                float v4792 = mad(v4785, v3229, v4778);
                uint v4800 = asuint(asfloat(h_t252_24));
                uint v4801 = min(v4800, NULL_SLOT);
                float4 v4804 = h_Texture2DArray_float4(v4801).SampleLevel(s0, float3(v4791, v4792, 0.0f), 0.0f);
                float v4805 = v4804.x;
                float v4806 = v4804.y;
                float v4807 = v4804.z;
                uint v4815 = asuint(asfloat(h_t252_2));
                uint v4816 = min(v4815, NULL_SLOT);
                float4 v4819 = h_Texture2DArray_float4(v4816).SampleLevel(s0, float3(v4791, v4792, 0.0f), 0.0f);
                float v4820 = v4819.x;
                float v4821 = v4819.y;
                float v4822 = v4819.z;
                uint v4830 = asuint(asfloat(h_t252_19));
                uint v4831 = (v4830 >> 31u);
                bool v4832 = (v4831 != 0u);
                uint v4833 = (v4832 ? HEAP_VIEW_SLOT : v4830);
                uint v4834 = (v4830 << 4u);
                uint v4835 = min(v4833, NULL_SLOT);
                uint v4844 = asuint(asfloat(h_t253_30));
                uint v4845 = (v4832 ? v4834 : v4844);
                uint v4849 = (v4845 + 144u);
                float4 _cl9 = asfloat(h_ByteAddressBuffer(v4835).Load4(v4849));
                v4851 = _cl9.x;
                v4858 = _cl9.y;
                v4865 = _cl9.z;
                float v4872 = _cl9.w;
                uint v4881 = asuint(asfloat(h_t252_16));
                uint v4882 = min(v4881, NULL_SLOT);
                float4 v4885 = h_Texture1D_float4(v4882).SampleLevel(s0, v4790, 0.0f);
                float v4886 = v4885.x;
                float v4887 = v4885.y;
                float v4888 = v4885.z;
                uint v4889 = (v25 + 1104u);
                uint v4890 = min(v4889, 2147483584u);
                float4 v4891 = asfloat(h_ByteAddressBuffer(v26).Load4(v4890));
                float v4892 = v4891.x;
                float v4894 = v4891.y;
                float v4896 = v4891.z;
                v4898 = v4891.w;
                uint v4900 = (v25 + 2144u);
                uint v4901 = min(v4900, 2147483584u);
                float4 v4902 = asfloat(h_ByteAddressBuffer(v26).Load4(v4901));
                float v4903 = v4902.w;
                float v4905 = (v4806 - v4821);
                float v4906 = (v4805 - v4820);
                float v4909 = (0.886227548f * v4821);
                float v4910 = (v4807 - v4822);
                float v4914 = (v4903 * v1270);
                float v4915 = saturate(v4914);
                float v4918 = (0.886227548f * v4905);
                float v4921 = (0.886227548f * v4820);
                float v4926 = (v4764 * v4909);
                float v4929 = (0.886227548f * v4906);
                float v4932 = (0.886227548f * v4910);
                float v4936 = (v4764 * v4918);
                float v4940 = (v4764 * v4921);
                float v4943 = (0.886227548f * v4822);
                float v4947 = (v4764 * v4929);
                float v4951 = (v4764 * v4932);
                v4952 = mad(v4936, v4915, v4926);
                uint v4956 = (v4845 + 240u);
                float4 v4957 = float4(asfloat(h_ByteAddressBuffer(v4835).Load(v4956)), 0.0f, 0.0f, 0.0f);
                v4958 = v4957.x;
                float v4963 = (v4764 * v4943);
                v4964 = mad(v4947, v4915, v4940);
                float v4965 = (v4716 - v3400);
                float v4966 = (v4952 * v2936);
                bool v4967 = (v4952 == 0.0f);
                bool v4968 = (v4967 || v3398);
                v4969 = (v4968 ? 0.0f : v4966);
                float v4970 = (v4715 - v3400);
                v4971 = mad(v4951, v4915, v4963);
                float v4972 = (v4964 * v2936);
                bool v4973 = (v4964 == 0.0f);
                bool v4974 = (v4973 || v3398);
                v4975 = (v4974 ? 0.0f : v4972);
                float v4976 = mad(v4734, v1260, 1.0f);
                float v4977 = (v4969 * v4969);
                float v4978 = (v4717 - v3400);
                float v4979 = (v4971 * v2936);
                bool v4980 = (v4971 == 0.0f);
                bool v4981 = (v4980 || v3398);
                v4982 = (v4981 ? 0.0f : v4979);
                v4987 = (v4892 * v4886);
                float v4988 = log2(v4976);
                float v4989 = mad(v4975, v4975, v4977);
                v4994 = (v4894 * v4887);
                v4999 = (v4896 * v4888);
                v5000 = mad(v992, v4978, v3400);
                v5001 = mad(v992, v4970, v3400);
                float v5002 = mad(v4982, v4982, v4989);
                v5003 = mad(v992, v4965, v3400);
                v5006 = (v4994 == 0.0f);
                v5008 = (v4872 * v4994);
                v5010 = (v4987 == 0.0f);
                v5012 = (v4872 * v4987);
                float v5013 = (v4727 * v4988);
                bool v5014 = (v4727 == 0.0f);
                bool v5015 = (v4988 == 0.0f);
                bool v5016 = (v5014 || v5015);
                v5017 = (v5016 ? 0.0f : v5013);
                v5018 = sqrt(v5002);
                v5020 = (v4999 == 0.0f);
                v5022 = (v4872 * v4999);
                bool v5023 = (1.0f > v5017);
                if (v5023) {
                    _t42 = 5025u;
                } else {
                    _t42 = 5024u;
                }
            }
            if (_t42 == 5024u)
            {
                float _t303 = v4969;
                float _t304 = v4982;
                float _t305 = v4975;
                v5123 = _t303;
                v5124 = _t304;
                v5125 = _t305;
                _t42 = 5122u;
            }
            if (_t42 == 5025u)
            {
                uint v5026 = min(v4758, 2147483584u);
                float4 v5027 = float4(asfloat(h_ByteAddressBuffer(v4748).Load(v5026)), 0.0f, 0.0f, 0.0f);
                float v5028 = v5027.x;
                uint v5033 = (v530 + 1012u);
                float4 v5034 = float4(asfloat(h_ByteAddressBuffer(v520).Load(v5033)), 0.0f, 0.0f, 0.0f);
                float v5035 = v5034.x;
                uint v5037 = asuint(v5035);
                float v5038 = float(v5037);
                float v5039 = (1.0f / v5038);
                float v5040 = (v5017 - v5039);
                float v5042 = (-0.949999988f + v5017);
                float v5046 = max(0.0f, v5040);
                float v5047 = (19.9999962f * v5042);
                bool v5048 = (v5042 == 0.0f);
                float v5049 = (v5048 ? 0.0f : v5047);
                float v5050 = saturate(v5049);
                uint v5058 = asuint(asfloat(h_t252_12));
                uint v5059 = min(v5058, NULL_SLOT);
                float4 v5062 = h_Texture3D_float4(v5059).SampleLevel(s0, float3(v335, v318, v5046), 0.0f);
                float v5063 = v5062.x;
                float v5064 = v5062.y;
                float v5065 = v5062.z;
                float v5068 = (0.886227548f * v5065);
                float v5072 = (0.886227548f * v5064);
                float v5076 = (0.886227548f * v5063);
                float v5081 = max(0.0f, v5068);
                float v5085 = max(0.0f, v5072);
                float v5089 = max(0.0f, v5076);
                float v5090 = (asfloat(0x80000000u) - v5028);
                float v5091 = mad(v5090, v5081, v4971);
                float v5096 = (v5028 * v5081);
                float v5097 = mad(v5090, v5089, v4964);
                float v5101 = (v5028 * v5089);
                float v5102 = mad(v5090, v5085, v4952);
                float v5106 = (v5028 * v5085);
                float v5107 = mad(v5091, v5050, v5096);
                float v5108 = mad(v5097, v5050, v5101);
                float v5109 = mad(v5102, v5050, v5106);
                float v5110 = (v5107 * v2936);
                bool v5111 = (v5107 == 0.0f);
                bool v5112 = (v5111 || v3398);
                float v5113 = (v5112 ? 0.0f : v5110);
                float v5114 = (v5108 * v2936);
                bool v5115 = (v5108 == 0.0f);
                bool v5116 = (v5115 || v3398);
                float v5117 = (v5116 ? 0.0f : v5114);
                float v5118 = (v5109 * v2936);
                bool v5119 = (v5109 == 0.0f);
                bool v5120 = (v5119 || v3398);
                float v5121 = (v5120 ? 0.0f : v5118);
                float _t306 = v5121;
                float _t307 = v5113;
                float _t308 = v5117;
                v5123 = _t306;
                v5124 = _t307;
                v5125 = _t308;
                _t42 = 5122u;
            }
            if (_t42 == 5122u)
            {
                v5126 = (0.0f < v2637);
                uint v5127 = (v25 + 2576u);
                uint v5128 = min(v5127, 2147483584u);
                float4 v5129 = asfloat(h_ByteAddressBuffer(v26).Load4(v5128));
                float v5130 = v5129.z;
                v5134 = (v2884 == 0.0f);
                float v5136 = (v5130 * v2884);
                float v5137 = (v5136 * v5125);
                bool v5138 = (v5136 == 0.0f);
                bool v5139 = (v5125 == 0.0f);
                bool v5140 = (v5138 || v5139);
                v5141 = (v5140 ? 0.0f : v5137);
                float v5142 = (v5136 * v5123);
                bool v5143 = (v5123 == 0.0f);
                bool v5144 = (v5138 || v5143);
                v5145 = (v5144 ? 0.0f : v5142);
                float v5146 = (v5136 * v5124);
                bool v5147 = (v5124 == 0.0f);
                bool v5148 = (v5138 || v5147);
                v5149 = (v5148 ? 0.0f : v5146);
                float v5150 = (v1587 * v5141);
                bool v5151 = (v1587 == 0.0f);
                bool v5152 = (v5141 == 0.0f);
                bool v5153 = (v5151 || v5152);
                v5154 = (v5153 ? 0.0f : v5150);
                float v5155 = (v1587 * v5145);
                bool v5156 = (v5145 == 0.0f);
                bool v5157 = (v5151 || v5156);
                v5158 = (v5157 ? 0.0f : v5155);
                float v5159 = (v1587 * v5149);
                bool v5160 = (v5149 == 0.0f);
                bool v5161 = (v5151 || v5160);
                v5162 = (v5161 ? 0.0f : v5159);
                if (v5126) {
                    _t42 = 5164u;
                } else {
                    _t42 = 5163u;
                }
            }
            if (_t42 == 5163u)
            {
                float _t309 = 0.0f;
                float _t310 = 0.0f;
                float _t311 = 0.0f;
                v5202 = _t309;
                v5203 = _t310;
                v5204 = _t311;
                _t42 = 5201u;
            }
            if (_t42 == 5164u)
            {
                uint v5165 = (v25 + 1008u);
                uint v5166 = min(v5165, 2147483584u);
                float4 v5167 = asfloat(h_ByteAddressBuffer(v26).Load4(v5166));
                float v5168 = v5167.x;
                float v5170 = mad(v5168, v1269, 0.5f);
                float v5171 = mad(v5168, v1268, 0.5f);
                uint v5179 = asuint(asfloat(h_t252_18));
                uint v5180 = min(v5179, NULL_SLOT);
                float4 v5185 = h_Texture3D_float4(v5180).SampleLevel(s2, float3(v5170, v5171, v1296), 0.0f);
                float v5186 = v5185.x;
                float v5187 = v5185.y;
                float v5188 = v5185.z;
                float v5192 = (v4764 * v5186);
                float v5196 = (v4764 * v5187);
                float v5200 = (v4764 * v5188);
                float _t312 = v5200;
                float _t313 = v5196;
                float _t314 = v5192;
                v5202 = _t312;
                v5203 = _t313;
                v5204 = _t314;
                _t42 = 5201u;
            }
            if (_t42 == 5201u)
            {
                v5205 = asfloat(v3227);
                v5206 = asfloat(v3226);
                v5207 = asfloat(v3225);
                float v5214 = max(v5205, v5206);
                float v5222 = max(v5214, v5207);
                uint v5223 = (v25 + 2368u);
                uint v5224 = min(v5223, 2147483584u);
                float4 v5225 = asfloat(h_ByteAddressBuffer(v26).Load4(v5224));
                float v5226 = v5225.z;
                v5228 = v5225.w;
                float v5230 = mad(v5226, v5222, -1.0f);
                float v5233 = (v5230 * -2.0f);
                float v5234 = saturate(v5233);
                float v5235 = (v5234 * v2931);
                bool v5236 = (v5234 == 0.0f);
                bool v5237 = (v2931 == 0.0f);
                bool v5238 = (v5236 || v5237);
                float v5239 = (v5238 ? 0.0f : v5235);
                float v5240 = mad(v5239, v5239, 1.0f);
                float v5241 = mad(v1108, v5239, v5240);
                float v5242 = (asfloat(0x80000000u) - v5239);
                float v5243 = mad(v5242, v5239, 1.0f);
                float v5244 = log2(v5241);
                float v5245 = (1.5f * v5244);
                bool v5246 = (v5244 == 0.0f);
                float v5247 = (v5246 ? 0.0f : v5245);
                float v5248 = exp2(v5247);
                float v5249 = (1.0f / v5248);
                float v5250 = (v5243 * v5249);
                bool v5251 = (v5243 == 0.0f);
                bool v5252 = (v5249 == 0.0f);
                bool v5253 = (v5251 || v5252);
                float v5254 = (v5253 ? 0.0f : v5250);
                float v5255 = (0.0795774683f * v5254);
                bool v5256 = (v5254 == 0.0f);
                v5257 = (v5256 ? 0.0f : v5255);
                bool v5258 = (0.0f < v2956);
                if (v5258) {
                    _t42 = 5260u;
                } else {
                    _t42 = 5259u;
                }
            }
            if (_t42 == 5259u)
            {
                float _t315 = 0.0f;
                float _t316 = 0.0f;
                float _t317 = 0.0f;
                v5282 = _t315;
                v5283 = _t316;
                v5284 = _t317;
                _t42 = 5281u;
            }
            if (_t42 == 5260u)
            {
                float v5261 = (0.3125f * v2961);
                bool v5262 = (v2961 == 0.0f);
                float v5263 = (v5262 ? 0.0f : v5261);
                float4 v5264 = h_Texture2D_float4(v1088).SampleLevel(s0, float2(v5263, v1188), 0.0f);
                float v5265 = v5264.x;
                float v5266 = v5264.y;
                float v5267 = v5264.z;
                float v5268 = (v5265 * v2956);
                bool v5269 = (v5265 == 0.0f);
                bool v5270 = (v2956 == 0.0f);
                bool v5271 = (v5269 || v5270);
                float v5272 = (v5271 ? 0.0f : v5268);
                float v5273 = (v5266 * v2956);
                bool v5274 = (v5266 == 0.0f);
                bool v5275 = (v5274 || v5270);
                float v5276 = (v5275 ? 0.0f : v5273);
                float v5277 = (v5267 * v2956);
                bool v5278 = (v5267 == 0.0f);
                bool v5279 = (v5278 || v5270);
                float v5280 = (v5279 ? 0.0f : v5277);
                float _t318 = v5280;
                float _t319 = v5276;
                float _t320 = v5272;
                v5282 = _t318;
                v5283 = _t319;
                v5284 = _t320;
                _t42 = 5281u;
            }
            if (_t42 == 5281u)
            {
                bool v5285 = (0.0f < v2966);
                float v5288 = (1.25f * v1296);
                float v5289 = saturate(v5288);
                float v5290 = (v5285 ? v5289 : v1296);
                float v5291 = (v1208 * v2966);
                bool v5292 = (v1208 == 0.0f);
                bool v5293 = (v2966 == 0.0f);
                bool v5294 = (v5292 || v5293);
                float v5295 = (v5294 ? 0.0f : v5291);
                float v5296 = (v5285 ? v5295 : v2956);
                float v5297 = (v1212 * v2966);
                bool v5298 = (v1212 == 0.0f);
                bool v5299 = (v5298 || v5293);
                float v5300 = (v5299 ? 0.0f : v5297);
                float v5301 = (v5285 ? v5300 : v2961);
                float v5302 = (v1216 * v2966);
                bool v5303 = (v1216 == 0.0f);
                bool v5304 = (v5303 || v5293);
                float v5305 = (v5304 ? 0.0f : v5302);
                float v5306 = (v5285 ? v5305 : v2966);
                float v5307 = mad(v5296, v5290, v5284);
                float v5308 = (v5285 ? v5307 : v5284);
                float v5309 = mad(v5301, v5290, v5283);
                float v5310 = (v5285 ? v5309 : v5283);
                float v5311 = mad(v5306, v5290, v5282);
                float v5312 = (v5285 ? v5311 : v5282);
                float v5313 = (v5003 * v3407);
                v5314 = (v5003 == 0.0f);
                bool v5315 = (v3407 == 0.0f);
                bool v5316 = (v5314 || v5315);
                float v5317 = (v5316 ? 0.0f : v5313);
                float v5318 = (v5001 * v3407);
                v5319 = (v5001 == 0.0f);
                bool v5320 = (v5319 || v5315);
                float v5321 = (v5320 ? 0.0f : v5318);
                float v5322 = (v3407 + -0.5f);
                float v5323 = (v5322 * 2.0f);
                float v5324 = saturate(v5323);
                float v5325 = (v2884 * v1196);
                bool v5326 = (v1196 == 0.0f);
                bool v5327 = (v5134 || v5326);
                float v5328 = (v5327 ? 0.0f : v5325);
                float v5329 = (v5000 * v3407);
                v5330 = (v5000 == 0.0f);
                bool v5331 = (v5330 || v5315);
                float v5332 = (v5331 ? 0.0f : v5329);
                float v5333 = (v5317 * v4987);
                bool v5334 = (v5317 == 0.0f);
                bool v5335 = (v5334 || v5010);
                float v5336 = (v5335 ? 0.0f : v5333);
                float v5337 = (v5321 * v4994);
                bool v5338 = (v5321 == 0.0f);
                bool v5339 = (v5338 || v5006);
                float v5340 = (v5339 ? 0.0f : v5337);
                float v5341 = (v5324 * v5308);
                bool v5342 = (v5324 == 0.0f);
                bool v5343 = (v5308 == 0.0f);
                bool v5344 = (v5342 || v5343);
                v5345 = (v5344 ? 0.0f : v5341);
                float v5346 = mad(v5324, v5308, v5257);
                float v5347 = mad(v5324, v5310, v5257);
                float v5348 = (v4958 * v5336);
                bool v5349 = (v4958 == 0.0f);
                bool v5350 = (v5336 == 0.0f);
                bool v5351 = (v5349 || v5350);
                float v5352 = (v5351 ? 0.0f : v5348);
                float v5353 = (v4958 * v5340);
                bool v5354 = (v5340 == 0.0f);
                bool v5355 = (v5349 || v5354);
                float v5356 = (v5355 ? 0.0f : v5353);
                float v5357 = (v5324 * v5310);
                bool v5358 = (v5310 == 0.0f);
                bool v5359 = (v5342 || v5358);
                v5360 = (v5359 ? 0.0f : v5357);
                float v5361 = (v5324 * v5312);
                bool v5362 = (v5312 == 0.0f);
                bool v5363 = (v5342 || v5362);
                v5364 = (v5363 ? 0.0f : v5361);
                float v5365 = mad(v5324, v5312, v5257);
                float v5366 = (v5328 * v5003);
                bool v5367 = (v5328 == 0.0f);
                bool v5368 = (v5367 || v5314);
                float v5369 = (v5368 ? 0.0f : v5366);
                float v5370 = (v5352 * v5346);
                bool v5371 = (v5352 == 0.0f);
                bool v5372 = (v5346 == 0.0f);
                bool v5373 = (v5371 || v5372);
                v5374 = (v5373 ? 0.0f : v5370);
                float v5375 = (v5356 * v5347);
                bool v5376 = (v5356 == 0.0f);
                bool v5377 = (v5347 == 0.0f);
                bool v5378 = (v5376 || v5377);
                v5379 = (v5378 ? 0.0f : v5375);
                float v5380 = (v5328 * v5001);
                bool v5381 = (v5367 || v5319);
                float v5382 = (v5381 ? 0.0f : v5380);
                float v5383 = (v5328 * v5000);
                bool v5384 = (v5367 || v5330);
                float v5385 = (v5384 ? 0.0f : v5383);
                float v5386 = (v5332 * v4999);
                bool v5387 = (v5332 == 0.0f);
                bool v5388 = (v5387 || v5020);
                float v5389 = (v5388 ? 0.0f : v5386);
                float v5390 = (v5369 * v5018);
                bool v5391 = (v5369 == 0.0f);
                bool v5392 = (v5018 == 0.0f);
                bool v5393 = (v5391 || v5392);
                float v5394 = (v5393 ? 0.0f : v5390);
                float v5395 = (1.0f - v3407);
                float v5396 = (v5382 * v5018);
                bool v5397 = (v5382 == 0.0f);
                bool v5398 = (v5397 || v5392);
                float v5399 = (v5398 ? 0.0f : v5396);
                float v5400 = (v5385 * v5018);
                bool v5401 = (v5385 == 0.0f);
                bool v5402 = (v5401 || v5392);
                float v5403 = (v5402 ? 0.0f : v5400);
                float v5404 = (v4958 * v5389);
                bool v5405 = (v5389 == 0.0f);
                bool v5406 = (v5349 || v5405);
                float v5407 = (v5406 ? 0.0f : v5404);
                float v5408 = (v4851 * v5394);
                bool v5409 = (v4851 == 0.0f);
                bool v5410 = (v5394 == 0.0f);
                bool v5411 = (v5409 || v5410);
                v5412 = (v5411 ? 0.0f : v5408);
                float v5413 = mad(0.5f, v5395, v3407);
                float v5414 = (v4858 * v5399);
                bool v5415 = (v4858 == 0.0f);
                bool v5416 = (v5399 == 0.0f);
                bool v5417 = (v5415 || v5416);
                v5418 = (v5417 ? 0.0f : v5414);
                float v5419 = (v4865 * v5403);
                bool v5420 = (v4865 == 0.0f);
                bool v5421 = (v5403 == 0.0f);
                bool v5422 = (v5420 || v5421);
                v5423 = (v5422 ? 0.0f : v5419);
                float v5424 = (v5407 * v5365);
                bool v5425 = (v5407 == 0.0f);
                bool v5426 = (v5365 == 0.0f);
                bool v5427 = (v5425 || v5426);
                v5428 = (v5427 ? 0.0f : v5424);
                float v5429 = (v5412 * v5413);
                v5430 = (v5412 == 0.0f);
                bool v5431 = (v5413 == 0.0f);
                bool v5432 = (v5430 || v5431);
                v5433 = (v5432 ? 0.0f : v5429);
                float v5434 = (v5418 * v5413);
                v5435 = (v5418 == 0.0f);
                bool v5436 = (v5435 || v5431);
                v5437 = (v5436 ? 0.0f : v5434);
                float v5438 = (v5423 * v5413);
                v5439 = (v5423 == 0.0f);
                bool v5440 = (v5439 || v5431);
                v5441 = (v5440 ? 0.0f : v5438);
                if (v5126) {
                    _t42 = 5443u;
                } else {
                    _t42 = 5442u;
                }
            }
            if (_t42 == 5442u)
            {
                float _t321 = 0.0f;
                float _t322 = 0.0f;
                float _t323 = 0.0f;
                v6514 = _t321;
                v6515 = _t322;
                v6516 = _t323;
                _t42 = 6513u;
            }
            if (_t42 == 5443u)
            {
                float v5444 = asfloat(v1235);
                float v5445 = asfloat(v1236);
                float v5446 = asfloat(v1237);
                float v5453 = max(v5444, v5445);
                float v5461 = max(v5453, v5446);
                float v5462 = (asfloat(0x80000000u) - v1260);
                float v5465 = (0.000199999995f * v5462);
                float v5466 = (v5465 + 1.0f);
                float v5467 = saturate(v5466);
                float v5468 = sqrt(v5461);
                float v5471 = (8.0f * v5467);
                float v5472 = (v5471 * v5468);
                bool v5473 = (v5471 == 0.0f);
                bool v5474 = (v5468 == 0.0f);
                bool v5475 = (v5473 || v5474);
                float v5476 = (v5475 ? 0.0f : v5472);
                float v5477 = max(4.0f, v5476);
                v5478 = uint(int(v5477));
                bool v5479 = (int(0u) < int(v5478));
                if (v5479) {
                    _t42 = 5481u;
                } else {
                    _t42 = 5480u;
                }
            }
            if (_t42 == 5480u)
            {
                float _t324 = 1.0f;
                float _t325 = 1.0f;
                float _t326 = 1.0f;
                v6315 = _t324;
                v6316 = _t325;
                v6317 = _t326;
                _t42 = 6314u;
            }
            if (_t42 == 5481u)
            {
                uint v5482 = (v25 + 1184u);
                uint v5483 = min(v5482, 2147483584u);
                float4 v5484 = asfloat(h_ByteAddressBuffer(v26).Load4(v5483));
                v5485 = v5484.x;
                v5487 = v5484.y;
                v5489 = v5484.z;
                uint v5491 = (v25 + 3072u);
                uint v5492 = min(v5491, 2147483584u);
                float4 v5493 = asfloat(h_ByteAddressBuffer(v26).Load4(v5492));
                v5494 = v5493.x;
                uint v5496 = (v25 + 3184u);
                uint v5497 = min(v5496, 2147483584u);
                float4 v5498 = asfloat(h_ByteAddressBuffer(v26).Load4(v5497));
                v5499 = v5498.x;
                uint v5501 = (v25 + 3296u);
                uint v5502 = min(v5501, 2147483584u);
                float4 v5503 = asfloat(h_ByteAddressBuffer(v26).Load4(v5502));
                v5504 = v5503.x;
                uint v5506 = (v25 + 3408u);
                uint v5507 = min(v5506, 2147483584u);
                float4 v5508 = asfloat(h_ByteAddressBuffer(v26).Load4(v5507));
                v5509 = v5508.x;
                v5511 = float(int(v5478));
                uint v5512 = (v25 + 1008u);
                v5513 = min(v5512, 2147483584u);
                uint v5521 = asuint(asfloat(h_t252_23));
                v5522 = min(v5521, NULL_SLOT);
                uint v5523 = (v25 + 1968u);
                v5524 = min(v5523, 2147483584u);
                v5525 = v38.x;
                v5527 = v38.y;
                uint v5529 = (v25 + 1984u);
                v5530 = min(v5529, 2147483584u);
                uint v5538 = asuint(asfloat(h_t252_21));
                v5539 = min(v5538, NULL_SLOT);
                uint v5540 = (v25 + 2384u);
                v5541 = min(v5540, 2147483584u);
                uint v5542 = (v25 + 2976u);
                v5543 = min(v5542, 2147483584u);
                uint v5544 = (v25 + 2992u);
                v5545 = min(v5544, 2147483584u);
                uint v5546 = (v25 + 3008u);
                v5547 = min(v5546, 2147483584u);
                uint v5548 = (v25 + 3024u);
                v5549 = min(v5548, 2147483584u);
                uint v5550 = (v25 + 3040u);
                v5551 = min(v5550, 2147483584u);
                uint v5553 = (v25 + 3088u);
                v5554 = min(v5553, 2147483584u);
                uint v5555 = (v25 + 3104u);
                v5556 = min(v5555, 2147483584u);
                uint v5557 = (v25 + 3120u);
                v5558 = min(v5557, 2147483584u);
                uint v5559 = (v25 + 3136u);
                v5560 = min(v5559, 2147483584u);
                uint v5561 = (v25 + 3152u);
                v5562 = min(v5561, 2147483584u);
                uint v5564 = (v25 + 3200u);
                v5565 = min(v5564, 2147483584u);
                uint v5566 = (v25 + 3216u);
                v5567 = min(v5566, 2147483584u);
                uint v5568 = (v25 + 3232u);
                v5569 = min(v5568, 2147483584u);
                uint v5570 = (v25 + 3248u);
                v5571 = min(v5570, 2147483584u);
                uint v5572 = (v25 + 3264u);
                v5573 = min(v5572, 2147483584u);
                uint v5575 = (v25 + 3312u);
                v5576 = min(v5575, 2147483584u);
                uint v5577 = (v25 + 3328u);
                v5578 = min(v5577, 2147483584u);
                uint v5579 = (v25 + 3344u);
                v5580 = min(v5579, 2147483584u);
                uint v5581 = (v25 + 3360u);
                v5582 = min(v5581, 2147483584u);
                uint v5583 = (v25 + 3376u);
                v5584 = min(v5583, 2147483584u);
                uint v5586 = (v25 + 944u);
                v5587 = min(v5586, 2147483584u);
                uint _t327 = 0u;
                uint _t328 = 0u;
                float _t329 = 1.0f;
                float _t330 = 1.0f;
                float _t331 = 1.0f;
                float _t332 = 0.0f;
                v5589 = _t327;
                v5590 = _t328;
                v5591 = _t329;
                v5592 = _t330;
                v5593 = _t331;
                v5594 = _t332;
                _t42 = 5588u;
            }
            if (_t42 == 5588u)
            {
                uint _t333 = 0u;
                uint _t334 = 0u;
                for (;;)
                {
                    float v5595 = float(int(v5590));
                    float v5596 = (0.5f + v5595);
                    float v5597 = (1.0f / v5511);
                    float v5598 = (v5596 * v5597);
                    bool v5599 = (v5596 == 0.0f);
                    bool v5600 = (v5597 == 0.0f);
                    bool v5601 = (v5599 || v5600);
                    float v5602 = (v5601 ? 0.0f : v5598);
                    float v5603 = (v5602 * v5602);
                    float v5604 = (500.0f * v5603);
                    bool v5605 = (v5603 == 0.0f);
                    v5606 = (v5605 ? 0.0f : v5604);
                    v5607 = mad(v5487, v5606, v1268);
                    v5608 = mad(v5485, v5606, v1269);
                    float v5609 = (v5607 - v557);
                    float v5610 = (v5608 - v550);
                    float v5611 = (v5609 * v5609);
                    v5612 = mad(v5489, v5606, v1270);
                    float v5613 = mad(v5610, v5610, v5611);
                    float v5614 = (v573 + v5612);
                    float v5615 = mad(v5614, v5614, v5613);
                    float v5616 = sqrt(v5615);
                    float v5617 = (v5616 - v573);
                    float v5618 = (v5617 - v562);
                    float v5619 = (v5618 * v566);
                    bool v5620 = (v5618 == 0.0f);
                    bool v5621 = (v5620 || v1293);
                    float v5622 = (v5621 ? 0.0f : v5619);
                    v5623 = saturate(v5622);
                    bool v5624 = (1.0f > v5623);
                    bool v5625 = (!(0.0f < v5623));
                    bool v5626 = (v5624 ? v5625 : true);
                    if (v5626) {
                        _t334 = 6261u;
                    } else {
                        _t334 = 5627u;
                    }
                    if (_t334 == 5627u)
                    {
                        float4 v5628 = asfloat(h_ByteAddressBuffer(v26).Load4(v5513));
                        float v5629 = v5628.x;
                        float v5631 = mad(v5629, v5608, 0.5f);
                        float v5632 = mad(v5629, v5607, 0.5f);
                        float4 v5637 = h_Texture3D_float4(v5522).SampleLevel(s2, float3(v5631, v5632, v5623), 0.0f);
                        v5638 = v5637.x;
                        v5639 = v5637.y;
                        v5640 = v5637.z;
                        v5641 = v5637.w;
                        bool v5642 = (0.0f < v5638);
                        bool v5643 = (0.0f < v5640);
                        bool v5644 = (0.0f < v5641);
                        bool v5645 = (!(0.0f < v5639));
                        bool v5646 = (v5642 ? false : v5645);
                        bool v5647 = (v5643 ? false : v5646);
                        bool v5648 = (v5644 ? false : v5647);
                        if (v5648) {
                            _t334 = 6236u;
                        } else {
                            _t334 = 5649u;
                        }
                    }
                    if (_t334 == 5649u)
                    {
                        float4 v5650 = asfloat(h_ByteAddressBuffer(v26).Load4(v5524));
                        float v5651 = v5650.x;
                        float v5653 = v5650.y;
                        float v5655 = v5650.z;
                        float4 v5657 = asfloat(h_ByteAddressBuffer(v26).Load4(v5530));
                        float v5658 = v5657.x;
                        float v5660 = v5657.y;
                        float v5662 = v5657.z;
                        float v5664 = mad(v5525, v5608, v5651);
                        float v5665 = mad(v5525, v5607, v5653);
                        float v5666 = mad(v5527, v5608, v5658);
                        float v5667 = mad(v5525, v5612, v5655);
                        float v5668 = mad(v5527, v5607, v5660);
                        float v5669 = mad(v5527, v5612, v5662);
                        float4 v5674 = h_Texture3D_float4(v5539).SampleLevel(s4, float3(v5664, v5665, v5667), 2.0f);
                        float v5675 = v5674.x;
                        float v5676 = v5674.y;
                        float4 v5677 = h_Texture3D_float4(v5539).SampleLevel(s4, float3(v5666, v5668, v5669), 2.0f);
                        float v5678 = v5677.x;
                        float v5679 = v5677.y;
                        float v5682 = (32.0f * v5623);
                        float v5683 = saturate(v5682);
                        v5688 = (v5683 * v5638);
                        v5692 = (v5683 * v5639);
                        v5696 = (v5683 * v5640);
                        v5700 = (v5683 * v5641);
                        v5701 = mad(v5675, 2.0f, -1.0f);
                        v5702 = mad(v5676, 2.0f, -1.0f);
                        v5703 = mad(v5679, 2.0f, -1.0f);
                        v5704 = mad(v5678, 2.0f, -1.0f);
                        bool v5705 = (!(0.0f < v5688));
                        if (v5705) {
                            _t334 = 5833u;
                        } else {
                            _t334 = 5706u;
                        }
                    }
                    if (_t334 == 5706u)
                    {
                        float4 v5707 = asfloat(h_ByteAddressBuffer(v26).Load4(v5541));
                        float v5708 = v5707.x;
                        float v5710 = v5707.y;
                        float v5712 = v5707.z;
                        float v5714 = v5707.w;
                        float4 v5716 = asfloat(h_ByteAddressBuffer(v26).Load4(v5543));
                        float v5717 = v5716.x;
                        float v5719 = v5716.y;
                        float v5721 = v5716.w;
                        float4 v5723 = asfloat(h_ByteAddressBuffer(v26).Load4(v5545));
                        float v5724 = v5723.x;
                        float v5726 = v5723.y;
                        float v5728 = v5723.w;
                        float4 v5730 = asfloat(h_ByteAddressBuffer(v26).Load4(v5547));
                        float v5731 = v5730.x;
                        float v5733 = v5730.z;
                        float v5735 = v5730.w;
                        float4 v5737 = asfloat(h_ByteAddressBuffer(v26).Load4(v5549));
                        float v5738 = v5737.x;
                        float v5740 = v5737.y;
                        float v5742 = v5737.w;
                        float4 v5744 = asfloat(h_ByteAddressBuffer(v26).Load4(v5551));
                        float v5745 = v5744.x;
                        float v5747 = v5744.y;
                        float v5749 = v5744.w;
                        float v5751 = (v5726 - v5719);
                        uint v5752 = asuint(v5751);
                        float v5753 = (v5749 - v5742);
                        uint v5754 = asuint(v5753);
                        float v5755 = (v5724 - v5717);
                        uint v5756 = asuint(v5755);
                        float v5757 = (v5728 - v5721);
                        uint v5758 = asuint(v5757);
                        float v5763 = (v5740 * v5704);
                        float v5764 = mad(v5623, v5735, v5733);
                        float v5765 = saturate(v5764);
                        uint v5766 = WaveReadLaneFirst(v5754);
                        uint v5767 = WaveReadLaneFirst(v5752);
                        uint v5768 = WaveReadLaneFirst(v5758);
                        uint v5769 = WaveReadLaneFirst(v5756);
                        float v5774 = (v5738 * v5701);
                        float v5775 = asfloat(v5766);
                        float v5776 = mad(v5775, v5688, v5742);
                        float v5777 = asfloat(v5767);
                        float v5778 = mad(v5777, v5765, v5719);
                        float v5779 = mad(v5747, v5703, v5763);
                        float v5780 = asfloat(v5768);
                        float v5781 = mad(v5780, v5765, v5721);
                        float v5786 = (v5731 * v5688);
                        float v5787 = saturate(v5786);
                        float v5788 = mad(v5745, v5702, v5774);
                        float v5789 = asfloat(v5769);
                        float v5790 = mad(v5789, v5765, v5717);
                        float v5791 = mad(v5779, v5778, v5776);
                        float v5796 = (v5781 * v5787);
                        float v5797 = mad(v5788, v5790, v5791);
                        float v5798 = (v5714 - v5712);
                        uint v5799 = asuint(v5798);
                        float v5804 = (v5796 * v5797);
                        uint v5806 = WaveReadLaneFirst(v5799);
                        float v5810 = max(0.0f, v5804);
                        float v5811 = (asfloat(0x80000000u) - v5810);
                        float v5812 = mad(v5811, v5494, v5688);
                        float v5816 = (v5494 * v5810);
                        float v5817 = abs(v5812);
                        float v5818 = mad(v5817, v5710, v5708);
                        float v5819 = saturate(v5818);
                        float v5820 = asfloat(v5806);
                        float v5821 = mad(v5820, v5819, v5712);
                        float v5826 = (v5821 * v5816);
                        float v5831 = max(0.0f, v5826);
                        uint v5832 = asuint(v5831);
                        v5835 = v5832;
                        _t334 = 5834u;
                    }
                    if (_t334 == 5833u)
                    {
                        v5835 = 0u;
                        _t334 = 5834u;
                    }
                    if (_t334 == 5834u)
                    {
                        bool v5836 = (!(0.0f < v5692));
                        if (v5836) {
                            _t334 = 5968u;
                        } else {
                            _t334 = 5837u;
                        }
                    }
                    if (_t334 == 5837u)
                    {
                        float4 v5838 = asfloat(h_ByteAddressBuffer(v26).Load4(v5541));
                        float v5839 = v5838.x;
                        float v5841 = v5838.y;
                        float v5843 = v5838.z;
                        float v5845 = v5838.w;
                        float4 v5847 = asfloat(h_ByteAddressBuffer(v26).Load4(v5554));
                        float v5848 = v5847.x;
                        float v5850 = v5847.y;
                        float v5852 = v5847.w;
                        float4 v5854 = asfloat(h_ByteAddressBuffer(v26).Load4(v5556));
                        float v5855 = v5854.x;
                        float v5857 = v5854.y;
                        float v5859 = v5854.w;
                        float4 v5861 = asfloat(h_ByteAddressBuffer(v26).Load4(v5558));
                        float v5862 = v5861.x;
                        float v5864 = v5861.z;
                        float v5866 = v5861.w;
                        float4 v5868 = asfloat(h_ByteAddressBuffer(v26).Load4(v5560));
                        float v5869 = v5868.x;
                        float v5871 = v5868.y;
                        float v5873 = v5868.w;
                        float4 v5875 = asfloat(h_ByteAddressBuffer(v26).Load4(v5562));
                        float v5876 = v5875.x;
                        float v5878 = v5875.y;
                        float v5880 = v5875.w;
                        float v5882 = (v5857 - v5850);
                        uint v5883 = asuint(v5882);
                        float v5884 = (v5880 - v5873);
                        uint v5885 = asuint(v5884);
                        float v5886 = (v5855 - v5848);
                        uint v5887 = asuint(v5886);
                        float v5888 = (v5859 - v5852);
                        uint v5889 = asuint(v5888);
                        float v5894 = (v5871 * v5704);
                        float v5895 = mad(v5623, v5866, v5864);
                        float v5896 = saturate(v5895);
                        uint v5897 = WaveReadLaneFirst(v5885);
                        uint v5898 = WaveReadLaneFirst(v5883);
                        uint v5899 = WaveReadLaneFirst(v5889);
                        uint v5900 = WaveReadLaneFirst(v5887);
                        float v5905 = (v5869 * v5701);
                        float v5906 = asfloat(v5897);
                        float v5907 = mad(v5906, v5692, v5873);
                        float v5908 = asfloat(v5898);
                        float v5909 = mad(v5908, v5896, v5850);
                        float v5910 = mad(v5878, v5703, v5894);
                        float v5911 = asfloat(v5899);
                        float v5912 = mad(v5911, v5896, v5852);
                        float v5917 = (v5862 * v5692);
                        float v5918 = saturate(v5917);
                        float v5919 = mad(v5876, v5702, v5905);
                        float v5920 = asfloat(v5900);
                        float v5921 = mad(v5920, v5896, v5848);
                        float v5922 = mad(v5910, v5909, v5907);
                        float v5927 = (v5912 * v5918);
                        float v5928 = mad(v5919, v5921, v5922);
                        float v5929 = (v5845 - v5843);
                        uint v5930 = asuint(v5929);
                        float v5935 = (v5927 * v5928);
                        uint v5937 = WaveReadLaneFirst(v5930);
                        float v5941 = max(0.0f, v5935);
                        float v5942 = (asfloat(0x80000000u) - v5941);
                        float v5943 = mad(v5942, v5499, v5692);
                        float v5947 = (v5499 * v5941);
                        float v5948 = abs(v5943);
                        float v5949 = mad(v5948, v5841, v5839);
                        float v5950 = saturate(v5949);
                        float v5951 = asfloat(v5937);
                        float v5952 = mad(v5951, v5950, v5843);
                        float v5957 = (v5952 * v5947);
                        float v5959 = asfloat(v5835);
                        float v5966 = max(v5959, v5957);
                        uint v5967 = asuint(v5966);
                        v5970 = v5967;
                        _t334 = 5969u;
                    }
                    if (_t334 == 5968u)
                    {
                        v5970 = v5835;
                        _t334 = 5969u;
                    }
                    if (_t334 == 5969u)
                    {
                        bool v5971 = (!(0.0f < v5696));
                        if (v5971) {
                            _t334 = 6103u;
                        } else {
                            _t334 = 5972u;
                        }
                    }
                    if (_t334 == 5972u)
                    {
                        float4 v5973 = asfloat(h_ByteAddressBuffer(v26).Load4(v5541));
                        float v5974 = v5973.x;
                        float v5976 = v5973.y;
                        float v5978 = v5973.z;
                        float v5980 = v5973.w;
                        float4 v5982 = asfloat(h_ByteAddressBuffer(v26).Load4(v5565));
                        float v5983 = v5982.x;
                        float v5985 = v5982.y;
                        float v5987 = v5982.w;
                        float4 v5989 = asfloat(h_ByteAddressBuffer(v26).Load4(v5567));
                        float v5990 = v5989.x;
                        float v5992 = v5989.y;
                        float v5994 = v5989.w;
                        float4 v5996 = asfloat(h_ByteAddressBuffer(v26).Load4(v5569));
                        float v5997 = v5996.x;
                        float v5999 = v5996.z;
                        float v6001 = v5996.w;
                        float4 v6003 = asfloat(h_ByteAddressBuffer(v26).Load4(v5571));
                        float v6004 = v6003.x;
                        float v6006 = v6003.y;
                        float v6008 = v6003.w;
                        float4 v6010 = asfloat(h_ByteAddressBuffer(v26).Load4(v5573));
                        float v6011 = v6010.x;
                        float v6013 = v6010.y;
                        float v6015 = v6010.w;
                        float v6017 = (v5992 - v5985);
                        uint v6018 = asuint(v6017);
                        float v6019 = (v6015 - v6008);
                        uint v6020 = asuint(v6019);
                        float v6021 = (v5990 - v5983);
                        uint v6022 = asuint(v6021);
                        float v6023 = (v5994 - v5987);
                        uint v6024 = asuint(v6023);
                        float v6029 = (v6006 * v5704);
                        float v6030 = mad(v5623, v6001, v5999);
                        float v6031 = saturate(v6030);
                        uint v6032 = WaveReadLaneFirst(v6020);
                        uint v6033 = WaveReadLaneFirst(v6018);
                        uint v6034 = WaveReadLaneFirst(v6024);
                        uint v6035 = WaveReadLaneFirst(v6022);
                        float v6040 = (v6004 * v5701);
                        float v6041 = asfloat(v6032);
                        float v6042 = mad(v6041, v5696, v6008);
                        float v6043 = asfloat(v6033);
                        float v6044 = mad(v6043, v6031, v5985);
                        float v6045 = mad(v6013, v5703, v6029);
                        float v6046 = asfloat(v6034);
                        float v6047 = mad(v6046, v6031, v5987);
                        float v6052 = (v5997 * v5696);
                        float v6053 = saturate(v6052);
                        float v6054 = mad(v6011, v5702, v6040);
                        float v6055 = asfloat(v6035);
                        float v6056 = mad(v6055, v6031, v5983);
                        float v6057 = mad(v6045, v6044, v6042);
                        float v6062 = (v6047 * v6053);
                        float v6063 = mad(v6054, v6056, v6057);
                        float v6064 = (v5980 - v5978);
                        uint v6065 = asuint(v6064);
                        float v6070 = (v6062 * v6063);
                        uint v6072 = WaveReadLaneFirst(v6065);
                        float v6076 = max(0.0f, v6070);
                        float v6077 = (asfloat(0x80000000u) - v6076);
                        float v6078 = mad(v6077, v5504, v5696);
                        float v6082 = (v5504 * v6076);
                        float v6083 = abs(v6078);
                        float v6084 = mad(v6083, v5976, v5974);
                        float v6085 = saturate(v6084);
                        float v6086 = asfloat(v6072);
                        float v6087 = mad(v6086, v6085, v5978);
                        float v6092 = (v6087 * v6082);
                        float v6094 = asfloat(v5970);
                        float v6101 = max(v6094, v6092);
                        uint v6102 = asuint(v6101);
                        v6105 = v6102;
                        _t334 = 6104u;
                    }
                    if (_t334 == 6103u)
                    {
                        v6105 = v5970;
                        _t334 = 6104u;
                    }
                    if (_t334 == 6104u)
                    {
                        bool v6106 = (!(0.0f < v5700));
                        if (v6106) {
                            _t334 = 6235u;
                        } else {
                            _t334 = 6107u;
                        }
                    }
                    if (_t334 == 6107u)
                    {
                        float4 v6108 = asfloat(h_ByteAddressBuffer(v26).Load4(v5541));
                        float v6109 = v6108.x;
                        float v6111 = v6108.y;
                        float v6113 = v6108.z;
                        float v6115 = v6108.w;
                        float4 v6117 = asfloat(h_ByteAddressBuffer(v26).Load4(v5576));
                        float v6118 = v6117.x;
                        float v6120 = v6117.y;
                        float v6122 = v6117.w;
                        float4 v6124 = asfloat(h_ByteAddressBuffer(v26).Load4(v5578));
                        float v6125 = v6124.x;
                        float v6127 = v6124.y;
                        float v6129 = v6124.w;
                        float4 v6131 = asfloat(h_ByteAddressBuffer(v26).Load4(v5580));
                        float v6132 = v6131.x;
                        float v6134 = v6131.z;
                        float v6136 = v6131.w;
                        float4 v6138 = asfloat(h_ByteAddressBuffer(v26).Load4(v5582));
                        float v6139 = v6138.x;
                        float v6141 = v6138.y;
                        float v6143 = v6138.w;
                        float4 v6145 = asfloat(h_ByteAddressBuffer(v26).Load4(v5584));
                        float v6146 = v6145.x;
                        float v6148 = v6145.y;
                        float v6150 = v6145.w;
                        float v6152 = (v6115 - v6113);
                        float v6153 = (v6127 - v6120);
                        uint v6154 = asuint(v6153);
                        float v6155 = (v6150 - v6143);
                        uint v6156 = asuint(v6155);
                        float v6157 = (v6125 - v6118);
                        uint v6158 = asuint(v6157);
                        float v6159 = (v6129 - v6122);
                        uint v6160 = asuint(v6159);
                        float v6165 = (v6141 * v5704);
                        float v6166 = mad(v5623, v6136, v6134);
                        float v6167 = saturate(v6166);
                        uint v6168 = WaveReadLaneFirst(v6154);
                        uint v6169 = WaveReadLaneFirst(v6156);
                        uint v6170 = WaveReadLaneFirst(v6160);
                        uint v6171 = WaveReadLaneFirst(v6158);
                        float v6176 = (v6139 * v5701);
                        float v6177 = asfloat(v6168);
                        float v6178 = mad(v6177, v6167, v6120);
                        float v6179 = asfloat(v6169);
                        float v6180 = mad(v6179, v5700, v6143);
                        float v6181 = mad(v6148, v5703, v6165);
                        float v6182 = mad(v6146, v5702, v6176);
                        float v6183 = asfloat(v6170);
                        float v6184 = mad(v6183, v6167, v6122);
                        float v6189 = (v6132 * v5700);
                        float v6190 = saturate(v6189);
                        float v6191 = asfloat(v6171);
                        float v6192 = mad(v6191, v6167, v6118);
                        float v6193 = mad(v6181, v6178, v6180);
                        float v6198 = (v6184 * v6190);
                        float v6199 = mad(v6182, v6192, v6193);
                        float v6204 = (v6198 * v6199);
                        float v6209 = max(0.0f, v6204);
                        float v6210 = (asfloat(0x80000000u) - v6209);
                        float v6211 = mad(v6210, v5509, v5700);
                        float v6215 = (v5509 * v6209);
                        float v6216 = abs(v6211);
                        float v6217 = mad(v6216, v6111, v6109);
                        float v6218 = saturate(v6217);
                        float v6219 = mad(v6152, v6218, v6113);
                        float v6224 = (v6219 * v6215);
                        float v6226 = asfloat(v6105);
                        float v6233 = max(v6226, v6224);
                        uint v6234 = asuint(v6233);
                        v6238 = v6234;
                        _t334 = 6237u;
                    }
                    if (_t334 == 6235u)
                    {
                        v6238 = v6105;
                        _t334 = 6237u;
                    }
                    if (_t334 == 6236u)
                    {
                        v6238 = 0u;
                        _t334 = 6237u;
                    }
                    if (_t334 == 6237u)
                    {
                        float v6239 = asfloat(v6238);
                        float v6240 = saturate(v6239);
                        float4 v6241 = asfloat(h_ByteAddressBuffer(v26).Load4(v5587));
                        float v6242 = v6241.x;
                        float v6244 = v6241.y;
                        float v6246 = v6241.z;
                        float v6252 = (v6242 * v6240);
                        float v6256 = (v6244 * v6240);
                        float v6260 = (v6246 * v6240);
                        float _t335 = v6260;
                        float _t336 = v6256;
                        float _t337 = v6252;
                        v6263 = _t335;
                        v6264 = _t336;
                        v6265 = _t337;
                        _t334 = 6262u;
                    }
                    if (_t334 == 6261u)
                    {
                        float _t338 = 0.0f;
                        float _t339 = 0.0f;
                        float _t340 = 0.0f;
                        v6263 = _t338;
                        v6264 = _t339;
                        v6265 = _t340;
                        _t334 = 6262u;
                    }
                    if (_t334 == 6262u)
                    {
                        float v6266 = (v5606 - v5594);
                        float v6267 = (-1.44269502f * v6266);
                        bool v6268 = (v6266 == 0.0f);
                        float v6269 = (v6268 ? 0.0f : v6267);
                        float v6270 = (v6269 * v6265);
                        bool v6271 = (v6269 == 0.0f);
                        bool v6272 = (v6265 == 0.0f);
                        bool v6273 = (v6271 || v6272);
                        float v6274 = (v6273 ? 0.0f : v6270);
                        float v6275 = (v6269 * v6264);
                        bool v6276 = (v6264 == 0.0f);
                        bool v6277 = (v6271 || v6276);
                        float v6278 = (v6277 ? 0.0f : v6275);
                        float v6279 = (v6269 * v6263);
                        bool v6280 = (v6263 == 0.0f);
                        bool v6281 = (v6271 || v6280);
                        float v6282 = (v6281 ? 0.0f : v6279);
                        float v6283 = exp2(v6274);
                        float v6284 = exp2(v6278);
                        float v6285 = exp2(v6282);
                        float v6286 = (v6283 * v5593);
                        bool v6287 = (v6283 == 0.0f);
                        bool v6288 = (v5593 == 0.0f);
                        bool v6289 = (v6287 || v6288);
                        v6290 = (v6289 ? 0.0f : v6286);
                        float v6291 = (v6284 * v5592);
                        bool v6292 = (v6284 == 0.0f);
                        bool v6293 = (v5592 == 0.0f);
                        bool v6294 = (v6292 || v6293);
                        v6295 = (v6294 ? 0.0f : v6291);
                        bool v6296 = (0.0f == v6290);
                        float v6297 = (v6285 * v5591);
                        bool v6298 = (v6285 == 0.0f);
                        bool v6299 = (v5591 == 0.0f);
                        bool v6300 = (v6298 || v6299);
                        v6301 = (v6300 ? 0.0f : v6297);
                        bool v6302 = (0.0f == v6295);
                        bool v6303 = (0.0f == v6301);
                        bool v6304 = (v6302 || v6296);
                        bool v6305 = (v6303 || v6304);
                        if (v6305) {
                            _t333 = 6313u; break;
                        } else {
                            _t334 = 6306u;
                        }
                    }
                    if (_t334 == 6306u)
                    {
                        v6307 = (v5590 + 1u);
                        bool v6308 = (int(v6307) >= int(v5478));
                        if (v6308) {
                            _t333 = 6312u; break;
                        } else {
                            _t334 = 6309u;
                        }
                    }
                    if (_t334 == 6309u)
                    {
                        uint v6310 = (v5589 + 1u);
                        bool v6311 = (v6310 < 65536u);
                        if (v6311) {
                            uint _t341 = v6310;
                            uint _t342 = v6307;
                            float _t343 = v6301;
                            float _t344 = v6295;
                            float _t345 = v6290;
                            float _t346 = v5606;
                            v5589 = _t341;
                            v5590 = _t342;
                            v5591 = _t343;
                            v5592 = _t344;
                            v5593 = _t345;
                            v5594 = _t346;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t42 = _t333;
            }
            if (_t42 == 6312u)
            {
                float _t347 = v6301;
                float _t348 = v6295;
                float _t349 = v6290;
                v6315 = _t347;
                v6316 = _t348;
                v6317 = _t349;
                _t42 = 6314u;
            }
            if (_t42 == 6313u)
            {
                float _t350 = v6301;
                float _t351 = v6295;
                float _t352 = v6290;
                v6315 = _t350;
                v6316 = _t351;
                v6317 = _t352;
                _t42 = 6314u;
            }
            if (_t42 == 6314u)
            {
                float v6318 = (-0.100000001f + v3393);
                float v6319 = (-0.00999999978f + v6317);
                float v6320 = (-0.00999999978f + v6316);
                float v6321 = (-0.00999999978f + v6315);
                float v6322 = (v6318 + v3406);
                float v6323 = (1.01010096f * v6319);
                bool v6324 = (v6319 == 0.0f);
                float v6325 = (v6324 ? 0.0f : v6323);
                float v6326 = saturate(v6325);
                float v6327 = (asfloat(0x80000000u) - v6319);
                float v6328 = (v6327 * 1.01010096f);
                bool v6329 = (v6327 == 0.0f);
                float v6330 = (v6329 ? 0.0f : v6328);
                float v6331 = (v6330 + 1.0f);
                float v6332 = saturate(v6331);
                float v6333 = (1.01010096f * v6321);
                bool v6334 = (v6321 == 0.0f);
                float v6335 = (v6334 ? 0.0f : v6333);
                float v6336 = saturate(v6335);
                float v6337 = (asfloat(0x80000000u) - v6321);
                float v6338 = (v6337 * 1.01010096f);
                bool v6339 = (v6337 == 0.0f);
                float v6340 = (v6339 ? 0.0f : v6338);
                float v6341 = (v6340 + 1.0f);
                float v6342 = saturate(v6341);
                float v6343 = (1.01010096f * v6320);
                bool v6344 = (v6320 == 0.0f);
                float v6345 = (v6344 ? 0.0f : v6343);
                float v6346 = saturate(v6345);
                float v6347 = (asfloat(0x80000000u) - v6320);
                float v6348 = (v6347 * 1.01010096f);
                bool v6349 = (v6347 == 0.0f);
                float v6350 = (v6349 ? 0.0f : v6348);
                float v6351 = (v6350 + 1.0f);
                float v6352 = saturate(v6351);
                float v6355 = (1.11111116f * v6322);
                float v6356 = saturate(v6355);
                float v6357 = asfloat(v2632);
                float v6358 = asfloat(v2631);
                float v6359 = asfloat(v2630);
                float v6366 = max(v6357, v6358);
                float v6374 = max(v6366, v6359);
                float v6375 = mad(0.5f, v6342, v6336);
                float v6376 = mad(0.5f, v6332, v6326);
                float v6377 = mad(0.5f, v6352, v6346);
                float v6378 = (v6356 * v4712);
                bool v6379 = (v6356 == 0.0f);
                bool v6380 = (v4712 == 0.0f);
                bool v6381 = (v6379 || v6380);
                float v6382 = (v6381 ? 0.0f : v6378);
                float v6383 = mad(v6356, v4712, -1.0f);
                uint v6384 = (v25 + 2080u);
                uint v6385 = min(v6384, 2147483584u);
                float4 v6386 = asfloat(h_ByteAddressBuffer(v26).Load4(v6385));
                float v6387 = v6386.x;
                float v6389 = v6386.y;
                float v6391 = v6386.z;
                uint v6393 = (v25 + 2096u);
                uint v6394 = min(v6393, 2147483584u);
                float4 v6395 = asfloat(h_ByteAddressBuffer(v26).Load4(v6394));
                float v6396 = v6395.x;
                float v6398 = v6395.y;
                float v6400 = v6395.z;
                float v6402 = (v6376 * v5412);
                bool v6403 = (v6376 == 0.0f);
                bool v6404 = (v6403 || v5430);
                float v6405 = (v6404 ? 0.0f : v6402);
                float v6406 = (v6377 * v5418);
                bool v6407 = (v6377 == 0.0f);
                bool v6408 = (v6407 || v5435);
                float v6409 = (v6408 ? 0.0f : v6406);
                float v6410 = (v6375 * v5423);
                bool v6411 = (v6375 == 0.0f);
                bool v6412 = (v6411 || v5439);
                float v6413 = (v6412 ? 0.0f : v6410);
                float v6414 = mad(v6356, v4713, -1.0f);
                float v6415 = (v6356 * v4713);
                bool v6416 = (v4713 == 0.0f);
                bool v6417 = (v6379 || v6416);
                float v6418 = (v6417 ? 0.0f : v6415);
                float v6419 = (v6356 * v4714);
                bool v6420 = (v4714 == 0.0f);
                bool v6421 = (v6379 || v6420);
                float v6422 = (v6421 ? 0.0f : v6419);
                float v6423 = mad(v6356, v4714, -1.0f);
                float v6424 = abs(v4898);
                float v6425 = mad(v6424, v6383, 1.0f);
                float v6426 = mad(v6424, v6414, 1.0f);
                bool v6429 = (v6326 == 0.0f);
                float v6431 = (v5012 * v6326);
                bool v6434 = (v6346 == 0.0f);
                float v6436 = (v5008 * v6346);
                float v6437 = mad(v6424, v6423, 1.0f);
                float v6438 = (v6425 * v6326);
                bool v6439 = (v6425 == 0.0f);
                bool v6440 = (v6439 || v6429);
                float v6441 = (v6440 ? 0.0f : v6438);
                float v6442 = (asfloat(0x80000000u) - v6425);
                float v6443 = mad(v6442, v6326, 1.0f);
                float v6444 = (v6426 * v6346);
                bool v6445 = (v6426 == 0.0f);
                bool v6446 = (v6445 || v6434);
                float v6447 = (v6446 ? 0.0f : v6444);
                float v6448 = (asfloat(0x80000000u) - v6426);
                float v6449 = mad(v6448, v6346, 1.0f);
                bool v6452 = (v6336 == 0.0f);
                float v6454 = (v5022 * v6336);
                float v6455 = (v6437 * v6336);
                bool v6456 = (v6437 == 0.0f);
                bool v6457 = (v6456 || v6452);
                float v6458 = (v6457 ? 0.0f : v6455);
                float v6459 = mad(0.75f, v6443, v6441);
                float v6460 = mad(v6374, v6387, v6396);
                float v6461 = saturate(v6460);
                float v6462 = mad(v6374, v6389, v6398);
                float v6463 = saturate(v6462);
                float v6464 = (asfloat(0x80000000u) - v6437);
                float v6465 = mad(v6464, v6336, 1.0f);
                float v6466 = mad(0.75f, v6449, v6447);
                float v6467 = mad(v6374, v6391, v6400);
                float v6468 = saturate(v6467);
                float v6469 = (v6461 * v1202);
                bool v6470 = (v6461 == 0.0f);
                bool v6471 = (v1202 == 0.0f);
                bool v6472 = (v6470 || v6471);
                float v6473 = (v6472 ? 0.0f : v6469);
                float v6474 = mad(0.75f, v6465, v6458);
                float v6479 = (v6468 * v5204);
                float v6480 = mad(0.318309873f, v6463, v6473);
                float v6481 = (v6480 + v5345);
                float v6482 = (v6480 + v5360);
                float v6483 = (v6480 + v5364);
                float v6484 = (v6431 * v6481);
                bool v6485 = (v6431 == 0.0f);
                bool v6486 = (v6481 == 0.0f);
                bool v6487 = (v6485 || v6486);
                float v6488 = (v6487 ? 0.0f : v6484);
                float v6489 = (v6436 * v6482);
                bool v6490 = (v6436 == 0.0f);
                bool v6491 = (v6482 == 0.0f);
                bool v6492 = (v6490 || v6491);
                float v6493 = (v6492 ? 0.0f : v6489);
                float v6494 = (v6454 * v6483);
                bool v6495 = (v6454 == 0.0f);
                bool v6496 = (v6483 == 0.0f);
                bool v6497 = (v6495 || v6496);
                float v6498 = (v6497 ? 0.0f : v6494);
                float v6502 = (v6468 * v5203);
                float v6506 = (v6468 * v5202);
                float v6507 = mad(v6488, v6382, v6405);
                float v6508 = mad(v6493, v6418, v6409);
                float v6509 = mad(v6498, v6422, v6413);
                float v6510 = mad(v6479, v6459, v6507);
                float v6511 = mad(v6502, v6466, v6508);
                float v6512 = mad(v6506, v6474, v6509);
                float _t353 = v6512;
                float _t354 = v6511;
                float _t355 = v6510;
                v6514 = _t353;
                v6515 = _t354;
                v6516 = _t355;
                _t42 = 6513u;
            }
            if (_t42 == 6513u)
            {
                uint v6517 = (v25 + 2176u);
                uint v6518 = min(v6517, 2147483584u);
                float4 v6519 = asfloat(h_ByteAddressBuffer(v26).Load4(v6518));
                float v6520 = v6519.x;
                float v6522 = v6519.y;
                float v6524 = v6519.z;
                uint v6526 = (v25 + 2208u);
                uint v6527 = min(v6526, 2147483584u);
                float4 v6528 = asfloat(h_ByteAddressBuffer(v26).Load4(v6527));
                float v6529 = v6528.z;
                uint v6531 = (v25 + 2224u);
                uint v6532 = min(v6531, 2147483584u);
                float4 v6533 = asfloat(h_ByteAddressBuffer(v26).Load4(v6532));
                float v6534 = v6533.x;
                float v6536 = v6533.y;
                float v6538 = v6533.z;
                float v6540 = v6533.w;
                uint v6542 = (v25 + 2240u);
                uint v6543 = min(v6542, 2147483584u);
                float4 v6544 = asfloat(h_ByteAddressBuffer(v26).Load4(v6543));
                float v6545 = v6544.x;
                float v6547 = v6544.y;
                float v6549 = v6544.z;
                float v6551 = v6544.w;
                float v6553 = (1.0f / v6529);
                float v6554 = mad(v6538, v1269, v6534);
                float v6555 = mad(v6540, v1268, v6536);
                uint v6556 = (v25 + 2256u);
                uint v6557 = min(v6556, 2147483584u);
                float4 v6558 = asfloat(h_ByteAddressBuffer(v26).Load4(v6557));
                v6559 = v6558.x;
                v6561 = v6558.y;
                v6563 = v6558.z;
                v6565 = v6558.w;
                float v6567 = (v1270 * v6553);
                bool v6568 = (v6553 == 0.0f);
                bool v6569 = (v4719 || v6568);
                float v6570 = (v6569 ? 0.0f : v6567);
                float v6571 = log2(v6570);
                bool v6572 = (v6563 == -1.0f);
                float v6573 = (1.0f + v6571);
                float v6574 = (v5228 + v6573);
                float v6579 = max(0.0f, v6574);
                uint v6587 = asuint(asfloat(h_t252_10));
                uint v6588 = min(v6587, NULL_SLOT);
                float4 v6593 = h_Texture2D_float4(v6588).SampleLevel(s5, float2(v6554, v6555), v6579);
                float v6594 = v6593.x;
                float v6595 = v6593.y;
                float v6596 = v6593.z;
                uint v6597 = (v25 + 2192u);
                uint v6598 = min(v6597, 2147483584u);
                float4 v6599 = asfloat(h_ByteAddressBuffer(v26).Load4(v6598));
                float v6600 = v6599.y;
                float v6602 = v6599.z;
                float v6604 = v6599.w;
                float v6606 = (v3229 * v3229);
                uint v6607 = (v25 + 2880u);
                uint v6608 = min(v6607, 2147483584u);
                float4 v6609 = asfloat(h_ByteAddressBuffer(v26).Load4(v6608));
                float v6610 = v6609.y;
                float v6612 = v6609.z;
                float v6614 = v6609.w;
                float v6616 = mad(v3228, v3228, v6606);
                float v6617 = (v6551 - v6549);
                float v6618 = mad(v3230, v3230, v6616);
                float v6619 = sqrt(v6618);
                float v6620 = mad(v6602, v1270, v6600);
                float v6621 = (1.0f - v6620);
                float v6622 = saturate(v6621);
                float v6623 = mad(v6619, v6545, v6547);
                float v6624 = saturate(v6623);
                float v6625 = log2(v6622);
                float v6626 = mad(v6617, v6624, v6549);
                float v6627 = (v6604 * v6625);
                bool v6628 = (v6604 == 0.0f);
                bool v6629 = (v6625 == 0.0f);
                bool v6630 = (v6628 || v6629);
                float v6631 = (v6630 ? 0.0f : v6627);
                float v6632 = exp2(v6631);
                float v6633 = mad(v6520, v6594, v6610);
                float v6634 = mad(v6522, v6595, v6612);
                float v6635 = mad(v6524, v6596, v6614);
                float v6636 = (v6632 * v6633);
                bool v6637 = (v6632 == 0.0f);
                bool v6638 = (v6633 == 0.0f);
                bool v6639 = (v6637 || v6638);
                float v6640 = (v6639 ? 0.0f : v6636);
                float v6641 = (v6632 * v6634);
                bool v6642 = (v6634 == 0.0f);
                bool v6643 = (v6637 || v6642);
                float v6644 = (v6643 ? 0.0f : v6641);
                float v6645 = (v6632 * v6635);
                bool v6646 = (v6635 == 0.0f);
                bool v6647 = (v6637 || v6646);
                float v6648 = (v6647 ? 0.0f : v6645);
                float v6649 = (v6640 * v6626);
                bool v6650 = (v6640 == 0.0f);
                bool v6651 = (v6626 == 0.0f);
                bool v6652 = (v6650 || v6651);
                v6653 = (v6652 ? 0.0f : v6649);
                float v6654 = (v6644 * v6626);
                bool v6655 = (v6644 == 0.0f);
                bool v6656 = (v6655 || v6651);
                v6657 = (v6656 ? 0.0f : v6654);
                float v6658 = (v6648 * v6626);
                bool v6659 = (v6648 == 0.0f);
                bool v6660 = (v6659 || v6651);
                v6661 = (v6660 ? 0.0f : v6658);
                if (v6572) {
                    _t42 = 6682u;
                } else {
                    _t42 = 6662u;
                }
            }
            if (_t42 == 6662u)
            {
                float v6663 = (v1268 - v6561);
                float v6664 = (v1269 - v6559);
                float v6665 = (1.0f - v6565);
                float v6666 = (v6663 * v6663);
                float v6667 = mad(v6664, v6664, v6666);
                float v6668 = sqrt(v6667);
                float v6669 = (1.0f / v6665);
                float v6670 = (asfloat(0x80000000u) - v6565);
                float v6671 = mad(v6563, v6668, v6670);
                float v6672 = (v6671 * v6669);
                bool v6673 = (v6671 == 0.0f);
                bool v6674 = (v6669 == 0.0f);
                bool v6675 = (v6673 || v6674);
                float v6676 = (v6675 ? 0.0f : v6672);
                float v6677 = saturate(v6676);
                float v6678 = (-2.0f * v6677);
                float v6679 = (v6678 + 3.0f);
                float v6680 = (v6677 * v6677);
                float v6681 = mad(v6680, v6679, 9.99999975e-05f);
                v6684 = v6681;
                _t42 = 6683u;
            }
            if (_t42 == 6682u)
            {
                v6684 = 1.0f;
                _t42 = 6683u;
            }
            if (_t42 == 6683u)
            {
                float v6685 = (-0.25f + v3407);
                float v6686 = (v6657 * v6684);
                bool v6687 = (v6657 == 0.0f);
                bool v6688 = (v6684 == 0.0f);
                bool v6689 = (v6687 || v6688);
                float v6690 = (v6689 ? 0.0f : v6686);
                float v6691 = (v3392 ? v2936 : 1.0f);
                float v6692 = (v6653 * v6684);
                bool v6693 = (v6653 == 0.0f);
                bool v6694 = (v6693 || v6688);
                float v6695 = (v6694 ? 0.0f : v6692);
                float v6696 = (v6661 * v6684);
                bool v6697 = (v6661 == 0.0f);
                bool v6698 = (v6697 || v6688);
                float v6699 = (v6698 ? 0.0f : v6696);
                float v6700 = (v1672 * v5001);
                bool v6701 = (v1672 == 0.0f);
                bool v6702 = (v6701 || v5319);
                float v6703 = (v6702 ? 0.0f : v6700);
                float v6706 = (1.33333337f * v6685);
                float v6707 = saturate(v6706);
                float v6708 = mad(v6691, v6690, v5379);
                float v6709 = (v6690 * v2884);
                bool v6710 = (v6690 == 0.0f);
                bool v6711 = (v6710 || v5134);
                float v6712 = (v6711 ? 0.0f : v6709);
                float v6713 = (v1668 * v5003);
                bool v6714 = (v1668 == 0.0f);
                bool v6715 = (v6714 || v5314);
                float v6716 = (v6715 ? 0.0f : v6713);
                float v6717 = (v1649 * v5000);
                bool v6718 = (v1649 == 0.0f);
                bool v6719 = (v6718 || v5330);
                float v6720 = (v6719 ? 0.0f : v6717);
                float v6721 = mad(v6691, v6695, v5374);
                float v6722 = mad(v6691, v6699, v5428);
                float v6723 = (v6695 * v2884);
                bool v6724 = (v6695 == 0.0f);
                bool v6725 = (v6724 || v5134);
                float v6726 = (v6725 ? 0.0f : v6723);
                float v6727 = (v6699 * v2884);
                bool v6728 = (v6699 == 0.0f);
                bool v6729 = (v6728 || v5134);
                float v6730 = (v6729 ? 0.0f : v6727);
                float v6731 = mad(v6712, v6691, v5158);
                float v6732 = (v6703 * v6707);
                bool v6733 = (v6703 == 0.0f);
                bool v6734 = (v6707 == 0.0f);
                bool v6735 = (v6733 || v6734);
                float v6736 = (v6735 ? 0.0f : v6732);
                uint v6737 = asuint(v6736);
                float v6738 = asfloat(v2631);
                float v6739 = (v6515 * v6738);
                bool v6740 = (v6515 == 0.0f);
                bool v6741 = (v6738 == 0.0f);
                bool v6742 = (v6740 || v6741);
                float v6743 = (v6742 ? 0.0f : v6739);
                float v6744 = (v5141 + v5433);
                uint v6748 = (v133 + 1224u);
                float4 v6749 = float4(asfloat(h_ByteAddressBuffer(v123).Load(v6748)), 0.0f, 0.0f, 0.0f);
                float v6750 = v6749.x;
                uint v6752 = asuint(v6750);
                float v6753 = (v5145 + v5437);
                float v6754 = (v5149 + v5441);
                float v6755 = asfloat(v2632);
                float v6756 = (v6516 * v6755);
                bool v6757 = (v6516 == 0.0f);
                bool v6758 = (v6755 == 0.0f);
                bool v6759 = (v6757 || v6758);
                float v6760 = (v6759 ? 0.0f : v6756);
                float v6761 = mad(v6726, v6691, v5154);
                float v6762 = (v6716 * v6707);
                bool v6763 = (v6716 == 0.0f);
                bool v6764 = (v6763 || v6734);
                float v6765 = (v6764 ? 0.0f : v6762);
                uint v6766 = asuint(v6765);
                float v6767 = asfloat(v2630);
                float v6768 = (v6514 * v6767);
                bool v6769 = (v6514 == 0.0f);
                bool v6770 = (v6767 == 0.0f);
                bool v6771 = (v6769 || v6770);
                float v6772 = (v6771 ? 0.0f : v6768);
                float v6773 = mad(v6730, v6691, v5162);
                float v6774 = (v6720 * v6707);
                bool v6775 = (v6720 == 0.0f);
                bool v6776 = (v6775 || v6734);
                float v6777 = (v6776 ? 0.0f : v6774);
                uint v6778 = asuint(v6777);
                float v6779 = (v6755 + v1622);
                float v6780 = (v6738 + v1627);
                float v6781 = (v6767 + v1632);
                float v6782 = mad(v6773, v1632, v6772);
                float v6783 = mad(v6722, v2884, v6754);
                float v6784 = mad(v6721, v2884, v6744);
                float v6785 = mad(v6761, v1622, v6760);
                float v6786 = mad(v6708, v2884, v6753);
                float v6787 = mad(v6731, v1627, v6743);
                float v6788 = (v6779 + v5205);
                float v6790 = (v6780 + v5206);
                float v6792 = min(v6736, 0.0f);
                float v6793 = max(v6736, 0.0f);
                float v6794 = min(v6793, v6750);
                float v6795 = max(v6792, v6794);
                float v6796 = min(v6792, v6750);
                uint v6797 = (v6737 & 2147483647u);
                bool v6798 = (v6797 > 2139095040u);
                uint v6799 = (v6752 & 2147483647u);
                bool v6800 = (v6799 > 2139095040u);
                bool v6801 = (v6798 || v6800);
                float v6802 = (v6801 ? v6796 : v6795);
                float v6803 = min(v6765, 0.0f);
                float v6804 = max(v6765, 0.0f);
                float v6805 = min(v6804, v6750);
                float v6806 = max(v6803, v6805);
                float v6807 = min(v6803, v6750);
                uint v6808 = (v6766 & 2147483647u);
                bool v6809 = (v6808 > 2139095040u);
                bool v6810 = (v6809 || v6800);
                float v6811 = (v6810 ? v6807 : v6806);
                float v6812 = min(v6777, 0.0f);
                float v6813 = max(v6777, 0.0f);
                float v6814 = min(v6813, v6750);
                float v6815 = max(v6812, v6814);
                float v6816 = min(v6812, v6750);
                uint v6817 = (v6778 & 2147483647u);
                bool v6818 = (v6817 > 2139095040u);
                bool v6819 = (v6818 || v6800);
                float v6820 = (v6819 ? v6816 : v6815);
                float v6821 = mad(v6784, v5205, v6785);
                float v6822 = mad(v6786, v5206, v6787);
                float v6823 = (v6802 * v2884);
                bool v6824 = (v6802 == 0.0f);
                bool v6825 = (v6824 || v5134);
                float v6826 = (v6825 ? 0.0f : v6823);
                v6827 = (v1259 + v1248);
                v6828 = asuint(v6827);
                float v6829 = (v6811 * v2884);
                bool v6830 = (v6811 == 0.0f);
                bool v6831 = (v6830 || v5134);
                float v6832 = (v6831 ? 0.0f : v6829);
                float v6833 = mad(v6783, v5207, v6782);
                float v6834 = (v6820 * v2884);
                bool v6835 = (v6820 == 0.0f);
                bool v6836 = (v6835 || v5134);
                float v6837 = (v6836 ? 0.0f : v6834);
                float v6838 = (v6781 + v5207);
                v6840 = asfloat(v919);
                bool v6841 = (v6840 < v6827);
                v6842 = mad(v6832, v6691, v6821);
                v6843 = mad(v6826, v6691, v6822);
                v6844 = mad(v6837, v6691, v6833);
                float v6851 = max(v6788, v6790);
                v6859 = max(v6851, v6838);
                v6861 = max(9.99999997e-07f, v3223);
                v6862 = max(9.99999997e-07f, v3222);
                v6863 = max(9.99999997e-07f, v3224);
                bool v6864 = (!(v1248 < v6840));
                bool v6865 = (v6841 ? v6864 : true);
                if (v6865) {
                    _t42 = 6944u;
                } else {
                    _t42 = 6866u;
                }
            }
            if (_t42 == 6866u)
            {
                float v6867 = (v6840 - v1248);
                float v6868 = (1.0f / v6861);
                float v6871 = (-1.44269502f * v6867);
                float v6872 = (1.0f / v6862);
                float v6877 = (v6871 * v3223);
                float v6881 = (v6871 * v3222);
                float v6885 = (v6871 * v3224);
                float v6886 = (1.0f / v6863);
                float v6887 = exp2(v6877);
                float v6888 = exp2(v6881);
                float v6889 = exp2(v6885);
                float v6890 = (1.0f - v6887);
                float v6891 = (1.0f - v6888);
                float v6892 = (v6890 * v6842);
                bool v6893 = (v6890 == 0.0f);
                bool v6894 = (v6842 == 0.0f);
                bool v6895 = (v6893 || v6894);
                float v6896 = (v6895 ? 0.0f : v6892);
                float v6897 = asfloat(v1235);
                float v6898 = (v6887 * v6897);
                bool v6899 = (v6887 == 0.0f);
                bool v6900 = (v6897 == 0.0f);
                bool v6901 = (v6899 || v6900);
                float v6902 = (v6901 ? 0.0f : v6898);
                float v6903 = (1.0f - v6889);
                float v6904 = (v6891 * v6843);
                bool v6905 = (v6891 == 0.0f);
                bool v6906 = (v6843 == 0.0f);
                bool v6907 = (v6905 || v6906);
                float v6908 = (v6907 ? 0.0f : v6904);
                float v6909 = (v6896 * v6868);
                bool v6910 = (v6896 == 0.0f);
                bool v6911 = (v6868 == 0.0f);
                bool v6912 = (v6910 || v6911);
                float v6913 = (v6912 ? 0.0f : v6909);
                float v6914 = (v6903 * v6844);
                bool v6915 = (v6903 == 0.0f);
                bool v6916 = (v6844 == 0.0f);
                bool v6917 = (v6915 || v6916);
                float v6918 = (v6917 ? 0.0f : v6914);
                float v6919 = (v6908 * v6872);
                bool v6920 = (v6908 == 0.0f);
                bool v6921 = (v6872 == 0.0f);
                bool v6922 = (v6920 || v6921);
                float v6923 = (v6922 ? 0.0f : v6919);
                float v6924 = asfloat(v1237);
                float v6925 = (v6889 * v6924);
                bool v6926 = (v6889 == 0.0f);
                bool v6927 = (v6924 == 0.0f);
                bool v6928 = (v6926 || v6927);
                float v6929 = (v6928 ? 0.0f : v6925);
                float v6930 = mad(v6913, v6897, v1220);
                float v6931 = (v6918 * v6886);
                bool v6932 = (v6918 == 0.0f);
                bool v6933 = (v6886 == 0.0f);
                bool v6934 = (v6932 || v6933);
                float v6935 = (v6934 ? 0.0f : v6931);
                float v6936 = asfloat(v1236);
                float v6937 = (v6888 * v6936);
                bool v6938 = (v6888 == 0.0f);
                bool v6939 = (v6936 == 0.0f);
                bool v6940 = (v6938 || v6939);
                float v6941 = (v6940 ? 0.0f : v6937);
                float v6942 = mad(v6923, v6936, v1221);
                float v6943 = mad(v6935, v6924, v1222);
                uint _t356 = 1u;
                float _t357 = v6943;
                float _t358 = v6942;
                float _t359 = v6930;
                float _t360 = v6929;
                float _t361 = v6902;
                float _t362 = v6941;
                v6946 = _t356;
                v6947 = _t357;
                v6948 = _t358;
                v6949 = _t359;
                v6950 = _t360;
                v6951 = _t361;
                v6952 = _t362;
                _t42 = 6945u;
            }
            if (_t42 == 6944u)
            {
                uint _t363 = v1232;
                float _t364 = v1233;
                float _t365 = v1234;
                float _t366 = v1239;
                float _t367 = v1241;
                float _t368 = v1242;
                float _t369 = v1243;
                v6946 = _t363;
                v6947 = _t364;
                v6948 = _t365;
                v6949 = _t366;
                v6950 = _t367;
                v6951 = _t368;
                v6952 = _t369;
                _t42 = 6945u;
            }
            if (_t42 == 6945u)
            {
                float v6955 = (-1.44269502f * v1259);
                float v6956 = (1.0f / v2627);
                bool v6957 = (0.0f < v2627);
                float v6958 = asfloat(v1231);
                float v6959 = (v1248 - v6958);
                v6960 = (1.0f + v1247);
                float v6965 = (v6955 * v3223);
                float v6969 = (v6955 * v3224);
                float v6973 = (v6955 * v3222);
                float v6974 = (1.0f / v6861);
                float v6975 = (v2629 * v6956);
                bool v6976 = (v2629 == 0.0f);
                bool v6977 = (v6956 == 0.0f);
                bool v6978 = (v6976 || v6977);
                float v6979 = (v6978 ? 0.0f : v6975);
                float v6980 = (v2626 * v6956);
                bool v6981 = (v2626 == 0.0f);
                bool v6982 = (v6981 || v6977);
                float v6983 = (v6982 ? 0.0f : v6980);
                float v6984 = exp2(v6965);
                float v6985 = exp2(v6973);
                float v6986 = exp2(v6969);
                float v6987 = (1.0f - v6984);
                float v6988 = (1.0f / v6863);
                float v6989 = (v6987 * v6842);
                bool v6990 = (v6987 == 0.0f);
                bool v6991 = (v6842 == 0.0f);
                bool v6992 = (v6990 || v6991);
                float v6993 = (v6992 ? 0.0f : v6989);
                float v6994 = (1.0f - v6985);
                float v6995 = (v2628 * v6956);
                bool v6996 = (v2628 == 0.0f);
                bool v6997 = (v6996 || v6977);
                float v6998 = (v6997 ? 0.0f : v6995);
                float v6999 = (1.0f - v6986);
                float v7000 = (1.0f / v6862);
                float v7001 = (v6994 * v6843);
                bool v7002 = (v6994 == 0.0f);
                bool v7003 = (v6843 == 0.0f);
                bool v7004 = (v7002 || v7003);
                float v7005 = (v7004 ? 0.0f : v7001);
                float v7006 = (v6993 * v6974);
                bool v7007 = (v6993 == 0.0f);
                bool v7008 = (v6974 == 0.0f);
                bool v7009 = (v7007 || v7008);
                float v7010 = (v7009 ? 0.0f : v7006);
                float v7012 = (v6999 * v6844);
                bool v7013 = (v6999 == 0.0f);
                bool v7014 = (v6844 == 0.0f);
                bool v7015 = (v7013 || v7014);
                float v7016 = (v7015 ? 0.0f : v7012);
                float v7017 = (1.0f / v928);
                float v7018 = asfloat(v1235);
                v7019 = mad(v7010, v7018, v1220);
                float v7020 = (v6984 * v7018);
                bool v7021 = (v6984 == 0.0f);
                bool v7022 = (v7018 == 0.0f);
                bool v7023 = (v7021 || v7022);
                v7024 = (v7023 ? 0.0f : v7020);
                v7025 = asuint(v7024);
                float v7026 = (v7016 * v6988);
                bool v7027 = (v7016 == 0.0f);
                bool v7028 = (v6988 == 0.0f);
                bool v7029 = (v7027 || v7028);
                float v7030 = (v7029 ? 0.0f : v7026);
                float v7032 = (v7005 * v7000);
                bool v7033 = (v7005 == 0.0f);
                bool v7034 = (v7000 == 0.0f);
                bool v7035 = (v7033 || v7034);
                float v7036 = (v7035 ? 0.0f : v7032);
                float v7038 = asfloat(v1237);
                v7039 = mad(v7030, v7038, v1222);
                float v7046 = max(v7010, v7036);
                float v7054 = max(v7046, v7030);
                float v7055 = asfloat(v1236);
                v7056 = mad(v7036, v7055, v1221);
                float v7057 = (v7024 * v7024);
                float v7058 = (v6986 * v7038);
                bool v7059 = (v6986 == 0.0f);
                bool v7060 = (v7038 == 0.0f);
                bool v7061 = (v7059 || v7060);
                v7062 = (v7061 ? 0.0f : v7058);
                v7063 = asuint(v7062);
                float v7064 = max(9.99999996e-13f, v7054);
                float v7065 = (v6827 * v7017);
                v7066 = (v6827 == 0.0f);
                bool v7067 = (v7017 == 0.0f);
                bool v7068 = (v7066 || v7067);
                float v7069 = (v7068 ? 0.0f : v7065);
                v7070 = saturate(v7069);
                float v7071 = (v7057 * v7057);
                float v7072 = (v6985 * v7055);
                bool v7073 = (v6985 == 0.0f);
                bool v7074 = (v7055 == 0.0f);
                bool v7075 = (v7073 || v7074);
                v7076 = (v7075 ? 0.0f : v7072);
                v7077 = asuint(v7076);
                v7078 = mad(v7064, v1248, v1226);
                v7079 = (v7064 + v1225);
                float v7080 = (v6957 ? v6979 : 0.0f);
                v7081 = mad(v7080, v7064, v1229);
                float v7082 = (v6957 ? v6998 : 0.0f);
                v7083 = mad(v7082, v7064, v1228);
                float v7084 = (v6957 ? v6983 : 0.0f);
                v7085 = mad(v7084, v7064, v1227);
                float v7086 = mad(v7071, v6959, v6958);
                v7087 = asuint(v7086);
                v7088 = (v7064 + v1230);
                bool v7089 = (1.0f > v7070);
                if (v7089) {
                    _t42 = 7091u;
                } else {
                    _t42 = 7090u;
                }
            }
            if (_t42 == 7090u)
            {
                float _t370 = v1244;
                float _t371 = v1259;
                v7295 = _t370;
                v7296 = _t371;
                _t42 = 7294u;
            }
            if (_t42 == 7091u)
            {
                float v7092 = (v981 + -1.0f);
                uint v7093 = (v25 + 2464u);
                uint v7094 = min(v7093, 2147483584u);
                float4 v7095 = asfloat(h_ByteAddressBuffer(v26).Load4(v7094));
                float v7096 = v7095.x;
                float v7098 = v7095.y;
                float v7100 = v7095.z;
                float v7102 = v7095.w;
                uint v7104 = (v25 + 2480u);
                uint v7105 = min(v7104, 2147483584u);
                float4 v7106 = asfloat(h_ByteAddressBuffer(v26).Load4(v7105));
                float v7107 = v7106.x;
                uint v7109 = asuint(v7107);
                float v7110 = v7106.y;
                uint v7112 = asuint(v7110);
                float v7113 = v7106.z;
                uint v7115 = asuint(v7113);
                float v7116 = v7106.w;
                uint v7118 = (v25 + 2496u);
                uint v7119 = min(v7118, 2147483584u);
                float4 v7120 = asfloat(h_ByteAddressBuffer(v26).Load4(v7119));
                float v7121 = v7120.z;
                uint v7123 = (v25 + 2512u);
                uint v7124 = min(v7123, 2147483584u);
                float4 v7125 = asfloat(h_ByteAddressBuffer(v26).Load4(v7124));
                float v7126 = v7125.x;
                float v7128 = mad(v7100, v6827, 1.0f);
                float v7129 = float(v7112);
                float v7130 = float(v7109);
                float v7131 = float(v7115);
                float v7132 = log2(v7128);
                float v7133 = (-1.0f + v7129);
                float v7138 = (v7129 * v318);
                float v7139 = (-1.0f + v7130);
                float v7144 = (v7130 * v335);
                float v7145 = (-1.0f + v7131);
                float v7147 = floor(v7138);
                float v7149 = floor(v7144);
                float v7151 = (v7102 * v7132);
                bool v7152 = (v7102 == 0.0f);
                bool v7153 = (v7132 == 0.0f);
                bool v7154 = (v7152 || v7153);
                float v7155 = (v7154 ? 0.0f : v7151);
                float v7161 = min(v7133, v7147);
                float v7162 = (v979 + -1.0f);
                float v7168 = min(v7139, v7149);
                float v7169 = (v7131 * v7155);
                bool v7170 = (v7131 == 0.0f);
                bool v7171 = (v7155 == 0.0f);
                bool v7172 = (v7170 || v7171);
                float v7173 = (v7172 ? 0.0f : v7169);
                uint v7181 = asuint(asfloat(h_t252_1));
                uint v7182 = min(v7181, NULL_SLOT);
                float4 v7185 = h_Texture3D_float4(v7182).SampleLevel(s0, float3(v335, v318, v7155), 0.0f);
                float v7186 = v7185.x;
                uint v7187 = uint(int(v7161));
                float v7188 = mad(v7070, v7162, 1.0f);
                uint v7189 = uint(int(v7168));
                float v7190 = floor(v7173);
                float v7192 = (1.0f - v1244);
                float v7193 = saturate(v7192);
                float v7194 = mad(v7188, v977, -0.100000001f);
                float v7200 = min(v7145, v7190);
                float v7207 = max(v7024, v7076);
                float v7215 = max(v7207, v7062);
                uint v7216 = uint(int(v7200));
                float v7217 = (1.0f - v7215);
                uint v7225 = asuint(asfloat(h_t252_7));
                uint v7226 = min(v7225, NULL_SLOT);
                float4 v7229 = h_Texture3D_float4(v7226).Load(int4(int(v7189), int(v7187), int(v7216), int(0u)));
                float v7230 = v7229.x;
                float v7231 = float(int(v7216));
                float v7235 = (v7096 * v6827);
                float v7240 = (v7121 * v7231);
                float v7241 = exp2(v7235);
                float v7246 = (v7116 * v7240);
                float v7247 = exp2(v7246);
                float v7248 = (-1.0f + v7241);
                float v7249 = (v7098 * v7248);
                bool v7250 = (v7098 == 0.0f);
                bool v7251 = (v7248 == 0.0f);
                bool v7252 = (v7250 || v7251);
                float v7253 = (v7252 ? 0.0f : v7249);
                float v7254 = saturate(v7253);
                float v7255 = (-1.0f + v7247);
                float v7256 = mad(v7254, v7194, 0.100000001f);
                float v7257 = (asfloat(0x80000000u) - v7126);
                float v7258 = mad(v7255, v7257, v6827);
                float v7263 = max(0.0f, v7258);
                float v7264 = (asfloat(0x80000000u) - v7193);
                float v7265 = mad(v7264, v7070, v7186);
                float v7266 = saturate(v7265);
                float v7267 = mad(0.100000001f, v7217, 1.0f);
                float v7268 = mad(v7092, v7266, 1.0f);
                float v7269 = (v1244 - v7266);
                float v7274 = max(0.0f, v7269);
                float v7275 = (v7230 - v7263);
                float v7280 = (v7268 * v7256);
                float v7282 = (v7267 * v7275);
                bool v7283 = (v7267 == 0.0f);
                bool v7284 = (v7275 == 0.0f);
                bool v7285 = (v7283 || v7284);
                float v7286 = (v7285 ? 0.0f : v7282);
                float v7293 = min(v7280, v7286);
                float _t372 = v7274;
                float _t373 = v7293;
                v7295 = _t372;
                v7296 = _t373;
                _t42 = 7294u;
            }
            if (_t42 == 7294u)
            {
                float v7297 = max(0.100000001f, v7296);
                v7298 = asuint(v7297);
                if (v394) {
                    _t42 = 7299u;
                } else {
                    _t42 = 7368u;
                }
            }
            if (_t42 == 7299u)
            {
                float v7302 = (68.0f * v536);
                uint v7306 = (v530 + 576u);
                float4 v7307 = float4(asfloat(h_ByteAddressBuffer(v520).Load(v7306)), 0.0f, 0.0f, 0.0f);
                float v7308 = v7307.x;
                float v7310 = (1.0f / v7308);
                float v7311 = (v1238 * v7310);
                bool v7312 = (v1238 == 0.0f);
                bool v7313 = (v7310 == 0.0f);
                bool v7314 = (v7312 || v7313);
                float v7315 = (v7314 ? 0.0f : v7311);
                float v7316 = saturate(v7315);
                float v7317 = (v6827 * v7310);
                bool v7318 = (v7066 || v7313);
                float v7319 = (v7318 ? 0.0f : v7317);
                float v7320 = saturate(v7319);
                float v7321 = mad(v7316, v543, 1.0f);
                float v7322 = mad(v7320, v543, 1.0f);
                float v7323 = log2(v7321);
                float v7324 = log2(v7322);
                float v7325 = (v7302 * v7323);
                bool v7326 = (v7302 == 0.0f);
                bool v7327 = (v7323 == 0.0f);
                bool v7328 = (v7326 || v7327);
                float v7329 = (v7328 ? 0.0f : v7325);
                float v7330 = (v7302 * v7324);
                bool v7331 = (v7324 == 0.0f);
                bool v7332 = (v7326 || v7331);
                float v7333 = (v7332 ? 0.0f : v7330);
                v7334 = uint(int(v7329));
                v7335 = uint(int(v7333));
                bool v7336 = (int(v7334) < int(v7335));
                if (v7336) {
                    _t42 = 7337u;
                } else {
                    _t42 = 7368u;
                }
            }
            if (_t42 == 7337u)
            {
                uint v7345 = asuint(asfloat(h_t252_26));
                v7346 = min(v7345, NULL_SLOT);
                uint v7356 = asuint(asfloat(h_t252_25));
                v7357 = min(v7356, NULL_SLOT);
                uint _t374 = 0u;
                uint _t375 = v7334;
                v7361 = _t374;
                v7362 = _t375;
                _t42 = 7360u;
            }
            if (_t42 == 7360u)
            {
                uint _t376 = 0u;
                for (;;)
                {
                    h_RWTexture3D_float4(v7346)[uint3(v247, v248, v7362)] = float4(v7019, v7056, v7039, 0.0f);
                    h_RWTexture3D_float4(v7357)[uint3(v247, v248, v7362)] = float4(v7024, v7076, v7062, 1.0f);
                    v7363 = (1u + v7362);
                    bool v7364 = (v7363 == v7335);
                    if (v7364) {
                        break;
                    } else {
                        _t376 = 7365u;
                    }
                    if (_t376 == 7365u)
                    {
                        uint v7366 = (v7361 + 1u);
                        bool v7367 = (v7366 < 65536u);
                        if (v7367) {
                            uint _t377 = v7366;
                            uint _t378 = v7363;
                            v7361 = _t377;
                            v7362 = _t378;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t42 = 7368u;
            }
            if (_t42 == 7368u)
            {
                bool v7369 = (v926 >= v7076);
                bool v7370 = (v926 >= v7062);
                bool v7371 = (v6827 > v833);
                float v7372 = asfloat(v1224);
                float v7379 = max(v7372, v6859);
                uint v7380 = asuint(v7379);
                v7381 = (v1219 + 1u);
                bool v7382 = (0.0f < v2879);
                bool v7383 = (0.0f > v2879);
                bool v7384 = (v7382 || v7383);
                bool v7385 = (v6827 > v888);
                bool v7386 = (int(v7381) > int(9999u));
                v7387 = (v7385 ? v1224 : v7380);
                bool v7388 = (!(v926 >= v7024));
                bool v7389 = (v7369 ? v7388 : true);
                bool v7390 = (v7370 ? v7389 : true);
                bool v7391 = (v7371 ? false : v7390);
                bool v7392 = (v7384 ? false : v7391);
                bool v7393 = (v7386 ? false : v7392);
                if (v7393) {
                    _t42 = 7395u;
                } else {
                    break;
                }
            }
            if (_t42 == 7395u)
            {
                uint v7396 = (v1218 + 1u);
                bool v7397 = (v7396 < 65536u);
                if (v7397) {
                    uint _t379 = v7396;
                    uint _t380 = v7381;
                    float _t381 = v7019;
                    float _t382 = v7056;
                    float _t383 = v7039;
                    uint _t384 = v6828;
                    uint _t385 = v7387;
                    float _t386 = v7079;
                    float _t387 = v7078;
                    float _t388 = v7085;
                    float _t389 = v7083;
                    float _t390 = v7081;
                    float _t391 = v7088;
                    uint _t392 = v7087;
                    uint _t393 = v6946;
                    float _t394 = v6947;
                    float _t395 = v6948;
                    uint _t396 = v7025;
                    uint _t397 = v7077;
                    uint _t398 = v7063;
                    float _t399 = v6827;
                    float _t400 = v6949;
                    float _t401 = v2879;
                    float _t402 = v6950;
                    float _t403 = v6951;
                    float _t404 = v6952;
                    float _t405 = v7295;
                    uint _t406 = v7298;
                    uint _t407 = v3227;
                    float _t408 = v6960;
                    v1218 = _t379;
                    v1219 = _t380;
                    v1220 = _t381;
                    v1221 = _t382;
                    v1222 = _t383;
                    v1223 = _t384;
                    v1224 = _t385;
                    v1225 = _t386;
                    v1226 = _t387;
                    v1227 = _t388;
                    v1228 = _t389;
                    v1229 = _t390;
                    v1230 = _t391;
                    v1231 = _t392;
                    v1232 = _t393;
                    v1233 = _t394;
                    v1234 = _t395;
                    v1235 = _t396;
                    v1236 = _t397;
                    v1237 = _t398;
                    v1238 = _t399;
                    v1239 = _t400;
                    v1240 = _t401;
                    v1241 = _t402;
                    v1242 = _t403;
                    v1243 = _t404;
                    v1244 = _t405;
                    v1245 = _t406;
                    v1246 = _t407;
                    v1247 = _t408;
                    continue;
                } else {
                    return;
                }
            }
        }
        _t11 = 7394u;
    }
    if (_t11 == 7394u)
    {
        float _t409 = v7019;
        float _t410 = v7056;
        float _t411 = v7039;
        uint _t412 = v7387;
        float _t413 = v7079;
        float _t414 = v7078;
        float _t415 = v7085;
        float _t416 = v7083;
        float _t417 = v7081;
        float _t418 = v7088;
        uint _t419 = v7087;
        uint _t420 = v6946;
        float _t421 = v6947;
        float _t422 = v6948;
        float _t423 = v7024;
        float _t424 = v7076;
        float _t425 = v7062;
        float _t426 = v6949;
        float _t427 = v2879;
        float _t428 = v6950;
        float _t429 = v6951;
        float _t430 = v6952;
        uint _t431 = v6828;
        float _t432 = v6960;
        float _t433 = v6827;
        v7400 = _t409;
        v7401 = _t410;
        v7402 = _t411;
        v7403 = _t412;
        v7404 = _t413;
        v7405 = _t414;
        v7406 = _t415;
        v7407 = _t416;
        v7408 = _t417;
        v7409 = _t418;
        v7410 = _t419;
        v7411 = _t420;
        v7412 = _t421;
        v7413 = _t422;
        v7414 = _t423;
        v7415 = _t424;
        v7416 = _t425;
        v7417 = _t426;
        v7418 = _t427;
        v7419 = _t428;
        v7420 = _t429;
        v7421 = _t430;
        v7422 = _t431;
        v7423 = _t432;
        v7424 = _t433;
        _t11 = 7399u;
    }
    if (_t11 == 7398u)
    {
        float _t434 = 0.0f;
        float _t435 = 0.0f;
        float _t436 = 0.0f;
        uint _t437 = 0u;
        float _t438 = 0.0f;
        float _t439 = 0.0f;
        float _t440 = 0.0f;
        float _t441 = 0.0f;
        float _t442 = 0.0f;
        float _t443 = 0.0f;
        uint _t444 = v476;
        uint _t445 = 0u;
        float _t446 = 0.0f;
        float _t447 = 0.0f;
        float _t448 = 1.0f;
        float _t449 = 1.0f;
        float _t450 = 1.0f;
        float _t451 = 0.0f;
        float _t452 = 0.0f;
        float _t453 = 1.0f;
        float _t454 = 1.0f;
        float _t455 = 1.0f;
        uint _t456 = v476;
        float _t457 = 0.0f;
        float _t458 = 0.0f;
        v7400 = _t434;
        v7401 = _t435;
        v7402 = _t436;
        v7403 = _t437;
        v7404 = _t438;
        v7405 = _t439;
        v7406 = _t440;
        v7407 = _t441;
        v7408 = _t442;
        v7409 = _t443;
        v7410 = _t444;
        v7411 = _t445;
        v7412 = _t446;
        v7413 = _t447;
        v7414 = _t448;
        v7415 = _t449;
        v7416 = _t450;
        v7417 = _t451;
        v7418 = _t452;
        v7419 = _t453;
        v7420 = _t454;
        v7421 = _t455;
        v7422 = _t456;
        v7423 = _t457;
        v7424 = _t458;
        _t11 = 7399u;
    }
    if (_t11 == 7399u)
    {
        if (v394) {
            _t11 = 7425u;
        } else {
            _t11 = 7498u;
        }
    }
    if (_t11 == 7425u)
    {
        uint v7429 = (v530 + 576u);
        float4 v7430 = float4(asfloat(h_ByteAddressBuffer(v520).Load(v7429)), 0.0f, 0.0f, 0.0f);
        float v7431 = v7430.x;
        v7433 = (1.0f / v7431);
        float v7434 = (v7424 * v7433);
        bool v7435 = (v7424 == 0.0f);
        v7436 = (v7433 == 0.0f);
        bool v7437 = (v7435 || v7436);
        float v7438 = (v7437 ? 0.0f : v7434);
        float v7439 = saturate(v7438);
        float v7440 = mad(v7439, v543, 1.0f);
        v7443 = (68.0f * v536);
        float v7444 = log2(v7440);
        float v7445 = (v7443 * v7444);
        v7446 = (v7443 == 0.0f);
        bool v7447 = (v7444 == 0.0f);
        bool v7448 = (v7446 || v7447);
        float v7449 = (v7448 ? 0.0f : v7445);
        v7450 = uint(int(v7449));
        bool v7451 = (int(68u) > int(v7450));
        if (v7451) {
            _t11 = 7452u;
        } else {
            _t11 = 7498u;
        }
    }
    if (_t11 == 7452u)
    {
        float v7453 = (v833 * v7433);
        bool v7454 = (v833 == 0.0f);
        bool v7455 = (v7454 || v7436);
        float v7456 = (v7455 ? 0.0f : v7453);
        float v7457 = saturate(v7456);
        float v7458 = mad(v7457, v543, 1.0f);
        float v7459 = log2(v7458);
        float v7460 = (v7443 * v7459);
        bool v7461 = (v7459 == 0.0f);
        bool v7462 = (v7446 || v7461);
        float v7463 = (v7462 ? 0.0f : v7460);
        v7464 = uint(int(v7463));
        uint v7472 = asuint(asfloat(h_t252_26));
        v7473 = min(v7472, NULL_SLOT);
        uint v7483 = asuint(asfloat(h_t252_25));
        v7484 = min(v7483, NULL_SLOT);
        uint _t459 = 0u;
        uint _t460 = v7450;
        v7488 = _t459;
        v7489 = _t460;
        _t11 = 7487u;
    }
    if (_t11 == 7487u)
    {
        uint _t461 = 0u;
        for (;;)
        {
            bool v7490 = (int(v7489) > int(v7464));
            h_RWTexture3D_float4(v7473)[uint3(v247, v248, v7489)] = float4(v7400, v7401, v7402, 0.0f);
            float v7491 = (v7490 ? 0.0f : 1.0f);
            h_RWTexture3D_float4(v7484)[uint3(v247, v248, v7489)] = float4(v7414, v7415, v7416, v7491);
            v7492 = (1u + v7489);
            bool v7493 = (v7489 == 67u);
            if (v7493) {
                break;
            } else {
                _t461 = 7494u;
            }
            if (_t461 == 7494u)
            {
                uint v7495 = (v7488 + 1u);
                bool v7496 = (v7495 < 65536u);
                if (v7496) {
                    uint _t462 = v7495;
                    uint _t463 = v7492;
                    v7488 = _t462;
                    v7489 = _t463;
                    continue;
                } else {
                    return;
                }
            }
        }
        _t11 = 7498u;
    }
    if (_t11 == 7497u)
    {
        return;
    }
    if (_t11 == 7498u)
    {
        float v7499 = (1.0f - v926);
        float v7500 = (v7415 - v926);
        float v7501 = (v7416 - v926);
        float v7502 = (v7421 - v926);
        float v7503 = (v7419 - v926);
        float v7504 = (1.0f / v7499);
        uint v7505 = asuint(v7504);
        uint v7506 = WaveReadLaneFirst(v7505);
        uint v7510 = (v75 + 56u);
        float4 v7511 = float4(asfloat(h_ByteAddressBuffer(v63).Load(v7510)), 0.0f, 0.0f, 0.0f);
        float v7512 = v7511.x;
        uint v7514 = (v7506 & 2147483647u);
        uint v7515 = (v7506 >> 23u);
        uint v7516 = (v7515 & 255u);
        uint v7517 = (v7506 & 8388607u);
        uint v7518 = (v7506 >> 31u);
        bool v7519 = (v7516 == 0u);
        bool v7520 = (v7516 == 255u);
        bool v7521 = (v7517 == 0u);
        uint v7522 = (v7506 & 4194304u);
        bool v7523 = (v7522 != 0u);
        uint v7524 = (v7521 ? 6u : 7u);
        uint v7525 = (v7519 ? v7524 : 8u);
        uint v7526 = (v7520 ? 9u : v7525);
        uint v7527 = (11u - v7526);
        bool v7528 = (v7518 != 0u);
        uint v7529 = (v7528 ? v7527 : v7526);
        uint v7530 = (v7523 ? 1u : 0u);
        bool v7531 = (v7517 != 0u);
        bool v7532 = (v7531 && v7520);
        uint v7533 = (v7532 ? v7530 : v7529);
        uint v7534 = (516u >> v7533);
        uint v7535 = (v7534 & 1u);
        bool v7536 = (v7535 != 0u);
        uint v7537 = (v7536 ? v7514 : v7506);
        float v7538 = (v7414 - v926);
        float v7539 = (v7420 - v926);
        float v7540 = asfloat(v7537);
        float v7541 = (v7540 * v7500);
        bool v7542 = (v7540 == 0.0f);
        bool v7543 = (v7500 == 0.0f);
        bool v7544 = (v7542 || v7543);
        float v7545 = (v7544 ? 0.0f : v7541);
        v7546 = saturate(v7545);
        v7547 = asuint(v7546);
        float v7548 = (v7540 * v7538);
        bool v7549 = (v7538 == 0.0f);
        bool v7550 = (v7542 || v7549);
        float v7551 = (v7550 ? 0.0f : v7548);
        v7552 = saturate(v7551);
        v7553 = asuint(v7552);
        float v7554 = (v7540 * v7501);
        bool v7555 = (v7501 == 0.0f);
        bool v7556 = (v7542 || v7555);
        float v7557 = (v7556 ? 0.0f : v7554);
        v7558 = saturate(v7557);
        v7559 = asuint(v7558);
        float v7560 = (v7540 * v7539);
        bool v7561 = (v7539 == 0.0f);
        bool v7562 = (v7542 || v7561);
        float v7563 = (v7562 ? 0.0f : v7560);
        float v7564 = saturate(v7563);
        v7565 = asuint(v7564);
        float v7566 = (v7540 * v7502);
        bool v7567 = (v7502 == 0.0f);
        bool v7568 = (v7542 || v7567);
        float v7569 = (v7568 ? 0.0f : v7566);
        float v7570 = saturate(v7569);
        v7571 = asuint(v7570);
        float v7572 = (v7540 * v7503);
        bool v7573 = (v7503 == 0.0f);
        bool v7574 = (v7542 || v7573);
        float v7575 = (v7574 ? 0.0f : v7572);
        float v7576 = saturate(v7575);
        v7577 = asuint(v7576);
        v7578 = asfloat(v7422);
        bool v7579 = (v7512 < v7578);
        bool v7580 = (!(0.0f < v7418));
        bool v7581 = (v7579 ? v7580 : true);
        if (v7581) {
            _t11 = 7723u;
        } else {
            _t11 = 7582u;
        }
    }
    if (_t11 == 7582u)
    {
        float v7583 = mad(v7578, v395, v577);
        float v7584 = mad(v7578, v396, v585);
        uint v7588 = (v133 + 1772u);
        float2 _cl11 = asfloat(h_ByteAddressBuffer(v123).Load2(v7588));
        float v7590 = _cl11.x;
        float v7597 = _cl11.y;
        uint v7602 = (v133 + 1760u);
        float2 _cl10 = asfloat(h_ByteAddressBuffer(v123).Load2(v7602));
        float v7604 = _cl10.x;
        float v7611 = _cl10.y;
        float v7613 = mad(v7604, v7583, v7590);
        float v7614 = mad(v7611, v7584, v7597);
        uint v7615 = (v10 + 608u);
        uint v7616 = (v7615 >> 5u);
        uint v7617 = (v7616 << 2u);
        uint v7618 = v7617;
        float4 v7619 = float4(asfloat(sr252.Load(v7618)), 0.0f, 0.0f, 0.0f);
        float v7620 = v7619.x;
        uint v7622 = asuint(v7620);
        uint v7623 = min(v7622, NULL_SLOT);
        float4 v7628 = h_Texture2D_float4(v7623).SampleLevel(s0, float2(v7613, v7614), 0.0f);
        float v7629 = v7628.x;
        float v7630 = v7628.y;
        float v7631 = v7628.z;
        uint v7632 = (v25 + 2576u);
        uint v7633 = min(v7632, 2147483584u);
        float4 v7634 = asfloat(h_ByteAddressBuffer(v26).Load4(v7633));
        float v7635 = v7634.x;
        float v7637 = v7634.y;
        uint v7646 = asuint(asfloat(h_t252_8));
        uint v7647 = (v7646 >> 31u);
        bool v7648 = (v7647 != 0u);
        uint v7649 = (v7648 ? HEAP_VIEW_SLOT : v7646);
        uint v7650 = (v7646 << 4u);
        uint v7651 = min(v7649, NULL_SLOT);
        uint v7660 = asuint(asfloat(h_t253_29));
        uint v7661 = (v7648 ? v7650 : v7660);
        uint v7665 = (v7661 + 8u);
        float4 v7666 = float4(asfloat(h_ByteAddressBuffer(v7651).Load(v7665)), 0.0f, 0.0f, 0.0f);
        float v7667 = v7666.x;
        float v7669 = mad(v7578, v7635, v7637);
        float v7670 = saturate(v7669);
        float v7671 = max(0.0500000007f, v7670);
        float v7676 = (v7667 * v7630);
        float v7681 = (v7667 * v7631);
        float v7686 = (v7667 * v7629);
        float v7692 = (v7676 * v7546);
        float v7697 = (v7681 * v7558);
        float v7702 = (v7686 * v7552);
        float v7709 = max(v7686, v7676);
        float v7717 = max(v7709, v7681);
        float v7718 = mad(v7692, v7671, v7401);
        float v7719 = mad(v7697, v7671, v7402);
        float v7720 = mad(v7702, v7671, v7400);
        float v7721 = mad(v7717, v7578, v7405);
        float v7722 = (v7717 + v7404);
        uint _t464 = 0u;
        float _t465 = v7720;
        float _t466 = v7718;
        float _t467 = v7719;
        float _t468 = v7722;
        float _t469 = v7721;
        uint _t470 = v7422;
        uint _t471 = 0u;
        uint _t472 = 0u;
        v7725 = _t464;
        v7726 = _t465;
        v7727 = _t466;
        v7728 = _t467;
        v7729 = _t468;
        v7730 = _t469;
        v7731 = _t470;
        v7732 = _t471;
        v7733 = _t472;
        _t11 = 7724u;
    }
    if (_t11 == 7723u)
    {
        uint _t473 = v7559;
        float _t474 = v7400;
        float _t475 = v7401;
        float _t476 = v7402;
        float _t477 = v7404;
        float _t478 = v7405;
        uint _t479 = v7410;
        uint _t480 = v7553;
        uint _t481 = v7547;
        v7725 = _t473;
        v7726 = _t474;
        v7727 = _t475;
        v7728 = _t476;
        v7729 = _t477;
        v7730 = _t478;
        v7731 = _t479;
        v7732 = _t480;
        v7733 = _t481;
        _t11 = 7724u;
    }
    if (_t11 == 7724u)
    {
        bool v7734 = (0u == v920);
        bool v7735 = (0u != v7411);
        float v7736 = (v575 + v575);
        bool v7737 = (v7735 || v7734);
        v7738 = (v7737 ? v7565 : v7732);
        v7739 = (v7737 ? v7417 : v7726);
        v7740 = (v7737 ? v7571 : v7733);
        v7741 = (v7737 ? v7577 : v7725);
        float v7742 = asfloat(v7731);
        float v7748 = min(v7742, v234);
        v7749 = (v7737 ? v7413 : v7727);
        v7750 = (v7737 ? v7412 : v7728);
        bool v7751 = (v7742 > v921);
        v7752 = (v7751 ? v7748 : v234);
        bool v7753 = (v7736 > v234);
        if (v7753) {
            _t11 = 7755u;
        } else {
            _t11 = 7754u;
        }
    }
    if (_t11 == 7754u)
    {
        uint _t482 = v7725;
        uint _t483 = v7732;
        uint _t484 = v7733;
        v7786 = _t482;
        v7787 = _t483;
        v7788 = _t484;
        _t11 = 7785u;
    }
    if (_t11 == 7755u)
    {
        uint v7756 = (v25 + 2576u);
        uint v7757 = min(v7756, 2147483584u);
        float4 v7758 = asfloat(h_ByteAddressBuffer(v26).Load4(v7757));
        float v7759 = v7758.x;
        float v7761 = v7758.y;
        float v7763 = mad(v234, v7759, v7761);
        float v7764 = saturate(v7763);
        float v7765 = max(0.0500000007f, v7764);
        float v7766 = asfloat(v7732);
        float v7771 = (v7765 * v7766);
        uint v7772 = asuint(v7771);
        float v7773 = asfloat(v7733);
        float v7777 = (v7765 * v7773);
        uint v7778 = asuint(v7777);
        float v7779 = asfloat(v7725);
        float v7783 = (v7765 * v7779);
        uint v7784 = asuint(v7783);
        uint _t485 = v7784;
        uint _t486 = v7772;
        uint _t487 = v7778;
        v7786 = _t485;
        v7787 = _t486;
        v7788 = _t487;
        _t11 = 7785u;
    }
    if (_t11 == 7785u)
    {
        float v7789 = (1.0f / v7729);
        bool v7790 = (0.0f < v7729);
        float v7791 = (1.0f / v7409);
        bool v7792 = (0.0f < v7409);
        float v7793 = max(1.0f, v7423);
        float v7794 = (v7730 * v7789);
        bool v7795 = (v7730 == 0.0f);
        bool v7796 = (v7789 == 0.0f);
        bool v7797 = (v7795 || v7796);
        float v7798 = (v7797 ? 0.0f : v7794);
        float v7799 = (v7408 * v7791);
        bool v7800 = (v7408 == 0.0f);
        bool v7801 = (v7791 == 0.0f);
        bool v7802 = (v7800 || v7801);
        float v7803 = (v7802 ? 0.0f : v7799);
        float v7804 = (v7790 ? v7798 : v7730);
        bool v7805 = (0.0f > v7729);
        bool v7806 = (v7790 || v7805);
        float v7807 = (v7407 * v7791);
        bool v7808 = (v7407 == 0.0f);
        bool v7809 = (v7808 || v7801);
        float v7810 = (v7809 ? 0.0f : v7807);
        float v7811 = (v7406 * v7791);
        bool v7812 = (v7406 == 0.0f);
        bool v7813 = (v7812 || v7801);
        float v7814 = (v7813 ? 0.0f : v7811);
        float v7815 = (0.5f - v318);
        float v7816 = (v7806 ? v7804 : v7752);
        uint v7817 = (v25 + 2576u);
        uint v7818 = min(v7817, 2147483584u);
        float4 v7819 = asfloat(h_ByteAddressBuffer(v26).Load4(v7818));
        float v7820 = v7819.x;
        float v7822 = v7819.y;
        uint v7824 = (v495 + 416u);
        uint v7825 = min(v7824, 2147483584u);
        float4 v7826 = asfloat(h_ByteAddressBuffer(v496).Load4(v7825));
        float v7827 = v7826.x;
        float v7829 = v7826.y;
        float v7831 = v7826.w;
        uint v7833 = (v495 + 432u);
        uint v7834 = min(v7833, 2147483584u);
        float4 v7835 = asfloat(h_ByteAddressBuffer(v496).Load4(v7834));
        float v7836 = v7835.x;
        float v7838 = v7835.y;
        float v7840 = v7835.w;
        uint v7842 = (v495 + 448u);
        uint v7843 = min(v7842, 2147483584u);
        float4 v7844 = asfloat(h_ByteAddressBuffer(v496).Load4(v7843));
        float v7845 = v7844.x;
        float v7847 = v7844.y;
        float v7849 = v7844.w;
        uint v7851 = (v495 + 464u);
        uint v7852 = min(v7851, 2147483584u);
        float4 v7853 = asfloat(h_ByteAddressBuffer(v496).Load4(v7852));
        float v7854 = v7853.x;
        float v7856 = v7853.y;
        float v7858 = v7853.w;
        float v7860 = mad(v7816, v395, v577);
        float v7861 = mad(v7816, v396, v585);
        float v7862 = mad(v7816, v397, v595);
        uint v7870 = asuint(asfloat(h_t252_8));
        uint v7871 = (v7870 >> 31u);
        bool v7872 = (v7871 != 0u);
        uint v7873 = (v7872 ? HEAP_VIEW_SLOT : v7870);
        uint v7874 = (v7870 << 4u);
        uint v7875 = min(v7873, NULL_SLOT);
        uint v7884 = asuint(asfloat(h_t253_29));
        uint v7885 = (v7872 ? v7874 : v7884);
        uint v7889 = (v7885 + 4u);
        float4 v7890 = float4(asfloat(h_ByteAddressBuffer(v7875).Load(v7889)), 0.0f, 0.0f, 0.0f);
        float v7891 = v7890.x;
        float v7893 = (v7792 ? v7803 : 0.0f);
        float v7894 = (v7860 + v7893);
        float v7895 = (v7792 ? v7810 : 0.0f);
        float v7896 = (v7861 + v7895);
        float v7897 = (1.0f / v7793);
        float v7898 = (0.5f - v335);
        float v7899 = (v7792 ? v7814 : 0.0f);
        float v7900 = (v7862 + v7899);
        float v7901 = (v502 + v7894);
        float v7902 = (v504 + v7896);
        float v7903 = (v506 + v7900);
        float v7904 = asfloat(v919);
        float v7905 = mad(v7904, v7820, v7822);
        float v7906 = saturate(v7905);
        float v7907 = (v7729 * v7897);
        bool v7908 = (v7729 == 0.0f);
        bool v7909 = (v7897 == 0.0f);
        bool v7910 = (v7908 || v7909);
        float v7911 = (v7910 ? 0.0f : v7907);
        float v7912 = (v7831 * v7901);
        bool v7913 = (v7831 == 0.0f);
        bool v7914 = (v7901 == 0.0f);
        bool v7915 = (v7913 || v7914);
        float v7916 = (v7915 ? 0.0f : v7912);
        float v7917 = (v7827 * v7901);
        bool v7918 = (v7827 == 0.0f);
        bool v7919 = (v7918 || v7914);
        float v7920 = (v7919 ? 0.0f : v7917);
        float v7921 = (v7829 * v7901);
        bool v7922 = (v7829 == 0.0f);
        bool v7923 = (v7922 || v7914);
        float v7924 = (v7923 ? 0.0f : v7921);
        float v7925 = max(0.0500000007f, v7906);
        float v7926 = mad(v7840, v7902, v7916);
        float v7927 = mad(v7836, v7902, v7920);
        float v7928 = mad(v7838, v7902, v7924);
        float v7929 = (v7891 * v7726);
        bool v7930 = (v7891 == 0.0f);
        bool v7931 = (v7726 == 0.0f);
        bool v7932 = (v7930 || v7931);
        float v7933 = (v7932 ? 0.0f : v7929);
        float v7934 = asfloat(v7738);
        float v7939 = (v7925 * v7934);
        float v7940 = mad(v7849, v7903, v7926);
        float v7941 = mad(v7845, v7903, v7927);
        float v7942 = mad(v7847, v7903, v7928);
        float v7943 = asfloat(v7740);
        float v7947 = (v7925 * v7943);
        float v7948 = asfloat(v7741);
        float v7952 = (v7925 * v7948);
        float v7953 = (v7858 + v7940);
        float v7954 = (v7854 + v7941);
        float v7955 = (v7856 + v7942);
        float v7956 = (v7891 * v7728);
        bool v7957 = (v7728 == 0.0f);
        bool v7958 = (v7930 || v7957);
        float v7959 = (v7958 ? 0.0f : v7956);
        float v7960 = (v7891 * v7727);
        bool v7961 = (v7727 == 0.0f);
        bool v7962 = (v7930 || v7961);
        float v7963 = (v7962 ? 0.0f : v7960);
        float v7964 = (1.0f / v7953);
        float v7965 = (v7891 * v7739);
        bool v7966 = (v7739 == 0.0f);
        bool v7967 = (v7930 || v7966);
        float v7968 = (v7967 ? 0.0f : v7965);
        float v7969 = (v7891 * v7749);
        bool v7970 = (v7749 == 0.0f);
        bool v7971 = (v7930 || v7970);
        float v7972 = (v7971 ? 0.0f : v7969);
        float v7973 = (v7891 * v7750);
        bool v7974 = (v7750 == 0.0f);
        bool v7975 = (v7930 || v7974);
        float v7976 = (v7975 ? 0.0f : v7973);
        uint v7977 = (v9 + 512u);
        uint v7978 = (v7977 >> 5u);
        uint v7979 = (v7978 << 2u);
        uint v7980 = v7979;
        float4 v7981 = float4(asfloat(sr252.Load(v7980)), 0.0f, 0.0f, 0.0f);
        float v7982 = v7981.x;
        uint v7984 = asuint(v7982);
        uint v7985 = min(v7984, NULL_SLOT);
        h_RWTexture2D_float4(v7985)[uint2(v219, v218)] = float4(v7933, v7963, v7959, 0.0f);
        float v7988 = (0.715399981f * v7963);
        bool v7989 = (v7963 == 0.0f);
        float v7990 = (v7989 ? 0.0f : v7988);
        uint v7991 = (v9 + 448u);
        uint v7992 = (v7991 >> 5u);
        uint v7993 = (v7992 << 2u);
        uint v7994 = v7993;
        float4 v7995 = float4(asfloat(sr252.Load(v7994)), 0.0f, 0.0f, 0.0f);
        float v7996 = v7995.x;
        uint v7998 = asuint(v7996);
        uint v7999 = min(v7998, NULL_SLOT);
        h_RWTexture2D_float4(v7999)[uint2(v219, v218)] = float4(v7968, v7972, v7976, 0.0f);
        float v8002 = asfloat(v7787);
        float v8003 = asfloat(v7788);
        float v8004 = asfloat(v7786);
        uint v8005 = (v9 + 320u);
        uint v8006 = (v8005 >> 5u);
        uint v8007 = (v8006 << 2u);
        uint v8008 = v8007;
        float4 v8009 = float4(asfloat(sr252.Load(v8008)), 0.0f, 0.0f, 0.0f);
        float v8010 = v8009.x;
        uint v8012 = asuint(v8010);
        uint v8013 = min(v8012, NULL_SLOT);
        h_RWTexture2D_float4(v8013)[uint2(v219, v218)] = float4(v8002, v8003, v8004, 0.0f);
        float v8016 = (v7954 * v7964);
        bool v8017 = (v7954 == 0.0f);
        bool v8018 = (v7964 == 0.0f);
        bool v8019 = (v8017 || v8018);
        float v8020 = (v8019 ? 0.0f : v8016);
        float v8021 = (v7955 * v7964);
        bool v8022 = (v7955 == 0.0f);
        bool v8023 = (v8022 || v8018);
        float v8024 = (v8023 ? 0.0f : v8021);
        uint v8025 = (v9 + 288u);
        uint v8026 = (v8025 >> 5u);
        uint v8027 = (v8026 << 2u);
        uint v8028 = v8027;
        float4 v8029 = float4(asfloat(sr252.Load(v8028)), 0.0f, 0.0f, 0.0f);
        float v8030 = v8029.x;
        uint v8032 = asuint(v8030);
        uint v8033 = min(v8032, NULL_SLOT);
        h_RWTexture2D_float4(v8033)[uint2(v219, v218)] = float4(v7939, v7947, v7952, 0.0f);
        float v8036 = mad(0.212500006f, v7933, v7990);
        float v8037 = asfloat(v7403);
        float v8038 = max(9.99999997e-07f, v8037);
        float v8039 = mad(0.5f, v8020, v7898);
        float v8040 = mad(-0.5f, v8024, v7815);
        float v8041 = mad(0.0720999986f, v7959, v8036);
        float v8048 = max(v8002, v8003);
        float v8056 = max(v8048, v8004);
        uint v8057 = (v9 + 480u);
        uint v8058 = (v8057 >> 5u);
        uint v8059 = (v8058 << 2u);
        uint v8060 = v8059;
        float4 v8061 = float4(asfloat(sr252.Load(v8060)), 0.0f, 0.0f, 0.0f);
        float v8062 = v8061.x;
        uint v8064 = asuint(v8062);
        uint v8065 = min(v8064, NULL_SLOT);
        h_RWTexture2D_float4(v8065)[uint2(v219, v218)] = float4(v8039, v8040, v7804, v7911);
        uint v8068 = (v9 + 576u);
        uint v8069 = (v8068 >> 5u);
        uint v8070 = (v8069 << 2u);
        uint v8071 = v8070;
        float4 v8072 = float4(asfloat(sr252.Load(v8071)), 0.0f, 0.0f, 0.0f);
        float v8073 = v8072.x;
        uint v8075 = asuint(v8073);
        uint v8076 = min(v8075, NULL_SLOT);
        float4 v8079 = h_RWTexture2D_float4(v8076)[uint2(v219, v218)];
        float v8080 = v8079.y;
        float v8081 = v8079.z;
        float v8082 = v8079.w;
        h_RWTexture2D_float4(v8076)[uint2(v219, v218)] = float4(v8038, v8080, v8081, v8082);
        uint v8083 = (v9 + 416u);
        uint v8084 = (v8083 >> 5u);
        uint v8085 = (v8084 << 2u);
        uint v8086 = v8085;
        float4 v8087 = float4(asfloat(sr252.Load(v8086)), 0.0f, 0.0f, 0.0f);
        float v8088 = v8087.x;
        uint v8090 = asuint(v8088);
        uint v8091 = min(v8090, NULL_SLOT);
        float4 v8094 = h_RWTexture2D_float4(v8091)[uint2(v219, v218)];
        float v8095 = v8094.x;
        float v8096 = v8094.y;
        float v8097 = v8094.z;
        float v8098 = v8094.w;
        float v8099 = mad(v8095, v8056, v8041);
        h_RWTexture2D_float4(v8091)[uint2(v219, v218)] = float4(v8099, v8096, v8097, v8098);
        uint v8100 = (v9 + 544u);
        uint v8101 = (v8100 >> 5u);
        uint v8102 = (v8101 << 2u);
        uint v8103 = v8102;
        float4 v8104 = float4(asfloat(sr252.Load(v8103)), 0.0f, 0.0f, 0.0f);
        float v8105 = v8104.x;
        uint v8107 = asuint(v8105);
        uint v8108 = min(v8107, NULL_SLOT);
        h_RWTexture2D_float4(v8108)[uint2(v219, v218)] = float4(0.0f, 0.0f, 0.0f, 0.0f);
        return;
    }
}
