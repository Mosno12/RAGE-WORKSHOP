// larp-dxc: -Gis
// Lifted lossless optimization of a76402b7158613cf.compute (v1.2.3-rtx5060 sync: preserves 0a53b79/0d2f75b/214411c).
// // Verified CFG-safe & mathematically faithful on RTX 5060 (Blackwell, SM 6.6) against v1.2.3-rtx5060 larp-shader.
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
Texture3D<uint4> h_Texture3D_uint4(uint i) { Texture3D<uint4> r = ResourceDescriptorHeap[i]; return r; }
Texture1D<float4> h_Texture1D_float4(uint i) { Texture1D<float4> r = ResourceDescriptorHeap[i]; return r; }
RWTexture3D<float4> h_RWTexture3D_float4(uint i) { RWTexture3D<float4> r = ResourceDescriptorHeap[i]; return r; }
RWTexture2D<float4> h_RWTexture2D_float4(uint i) { RWTexture2D<float4> r = ResourceDescriptorHeap[i]; return r; }

static const uint g_code[65] = { 0u, 2u, 1u, 3u, 0u, 0u, 0u, 1056964608u, 0u, 0u, 0u, 1056964608u, 0u, 0u, 0u, 1056964608u, 1056964608u, 1056964608u, 0u, 1056964608u, 0u, 1056964608u, 0u, 1056964608u, 1056964608u, 1056964608u, 1056964608u, 1056964608u, 0u, 0u, 0u, 3212902400u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u };

[WaveSize(32)]
[numthreads(32, 1, 1)]
void main(uint3 _gid : SV_GroupID, uint3 _gtid : SV_GroupThreadID, uint _gidx : SV_GroupIndex)
{
    // Hoisted invariant table/shift loads
    uint h_t252_0 = sr252.Load(min(((ud[1].y >> 5u) << 2u), 2147483584u));
    uint h_t252_1 = sr252.Load(min((((ud[1].x + 1024u) >> 5u) << 2u), 2147483584u));
    uint h_t252_2 = sr252.Load(min((((ud[1].x + 1120u) >> 5u) << 2u), 2147483584u));
    uint h_t252_3 = sr252.Load(min((((ud[1].x + 1152u) >> 5u) << 2u), 2147483584u));
    uint h_t252_4 = sr252.Load(min((((ud[1].x + 1280u) >> 5u) << 2u), 2147483584u));
    uint h_t252_5 = sr252.Load(min((((ud[1].x + 1344u) >> 5u) << 2u), 2147483584u));
    uint h_t252_6 = sr252.Load(min((((ud[1].x + 1376u) >> 5u) << 2u), 2147483584u));
    uint h_t252_7 = sr252.Load(min((((ud[1].x + 160u) >> 5u) << 2u), 2147483584u));
    uint h_t252_8 = sr252.Load(min((((ud[1].x + 1600u) >> 5u) << 2u), 2147483584u));
    uint h_t252_9 = sr252.Load(min((((ud[1].x + 1696u) >> 5u) << 2u), 2147483584u));
    uint h_t252_10 = sr252.Load(min((((ud[1].x + 1856u) >> 5u) << 2u), 2147483584u));
    uint h_t252_11 = sr252.Load(min((((ud[1].x + 192u) >> 5u) << 2u), 2147483584u));
    uint h_t252_12 = sr252.Load(min((((ud[1].x + 2048u) >> 5u) << 2u), 2147483584u));
    uint h_t252_13 = sr252.Load(min((((ud[1].x + 2112u) >> 5u) << 2u), 2147483584u));
    uint h_t252_14 = sr252.Load(min((((ud[1].x + 2144u) >> 5u) << 2u), 2147483584u));
    uint h_t252_15 = sr252.Load(min((((ud[1].x + 2528u) >> 5u) << 2u), 2147483584u));
    uint h_t252_16 = sr252.Load(min((((ud[1].x + 2560u) >> 5u) << 2u), 2147483584u));
    uint h_t252_17 = sr252.Load(min((((ud[1].x + 2656u) >> 5u) << 2u), 2147483584u));
    uint h_t252_18 = sr252.Load(min((((ud[1].x + 2784u) >> 5u) << 2u), 2147483584u));
    uint h_t252_19 = sr252.Load(min((((ud[1].x + 2848u) >> 5u) << 2u), 2147483584u));
    uint h_t252_20 = sr252.Load(min((((ud[1].x + 2880u) >> 5u) << 2u), 2147483584u));
    uint h_t252_21 = sr252.Load(min((((ud[1].x + 2944u) >> 5u) << 2u), 2147483584u));
    uint h_t252_22 = sr252.Load(min((((ud[1].x + 3104u) >> 5u) << 2u), 2147483584u));
    uint h_t252_23 = sr252.Load(min((((ud[1].x + 352u) >> 5u) << 2u), 2147483584u));
    uint h_t252_24 = sr252.Load(min((((ud[1].x + 640u) >> 5u) << 2u), 2147483584u));
    uint h_t252_25 = sr252.Load(min((((ud[1].x + 768u) >> 5u) << 2u), 2147483584u));
    uint h_t252_26 = sr252.Load(min((((ud[1].x + 800u) >> 5u) << 2u), 2147483584u));
    uint h_t252_27 = sr252.Load(min((((ud[1].x + 832u) >> 5u) << 2u), 2147483584u));
    uint h_t252_28 = sr252.Load(min((((ud[1].x + 992u) >> 5u) << 2u), 2147483584u));
    uint h_t252_29 = sr252.Load(min((((ud[1].y + 352u) >> 5u) << 2u), 2147483584u));
    uint h_t252_30 = sr252.Load(min((((ud[1].y + 384u) >> 5u) << 2u), 2147483584u));
    uint h_t252_31 = sr252.Load(min((((ud[1].y + 608u) >> 5u) << 2u), 2147483584u));
    uint h_t253_32 = sr253.Load(min((min(h_t252_0, 2097151u) << 2u), 2147483584u));
    uint h_t253_33 = sr253.Load(min((min(h_t252_11, 2097151u) << 2u), 2147483584u));
    uint h_t253_34 = sr253.Load(min((min(h_t252_23, 2097151u) << 2u), 2147483584u));
    uint v490 = 0u;
    uint v758 = 0u;
    uint v759 = 0u;
    uint v921 = 0u;
    uint v922 = 0u;
    uint v1258 = 0u;
    uint v1259 = 0u;
    uint v1260 = 0u;
    float v1261 = 0.0f;
    float v1262 = 0.0f;
    float v1263 = 0.0f;
    uint v1264 = 0u;
    float v1265 = 0.0f;
    float v1266 = 0.0f;
    float v1267 = 0.0f;
    float v1268 = 0.0f;
    float v1269 = 0.0f;
    float v1270 = 0.0f;
    uint v1271 = 0u;
    uint v1272 = 0u;
    float v1273 = 0.0f;
    float v1274 = 0.0f;
    float v1275 = 0.0f;
    uint v1276 = 0u;
    uint v1277 = 0u;
    uint v1278 = 0u;
    float v1279 = 0.0f;
    float v1280 = 0.0f;
    float v1281 = 0.0f;
    float v1282 = 0.0f;
    float v1283 = 0.0f;
    float v1284 = 0.0f;
    float v1285 = 0.0f;
    uint v1286 = 0u;
    float v1287 = 0.0f;
    float v1288 = 0.0f;
    float v1383 = 0.0f;
    float v1384 = 0.0f;
    float v1385 = 0.0f;
    float v1856 = 0.0f;
    float v1857 = 0.0f;
    float v1936 = 0.0f;
    float v1937 = 0.0f;
    uint v2088 = 0u;
    uint v2237 = 0u;
    uint v2386 = 0u;
    uint v2536 = 0u;
    float v2657 = 0.0f;
    float v2658 = 0.0f;
    float v2659 = 0.0f;
    float v2660 = 0.0f;
    float v2661 = 0.0f;
    float v2662 = 0.0f;
    float v2663 = 0.0f;
    uint v2664 = 0u;
    uint v2665 = 0u;
    uint v2666 = 0u;
    float v2667 = 0.0f;
    float v2668 = 0.0f;
    float v2669 = 0.0f;
    float v2670 = 0.0f;
    float v2671 = 0.0f;
    float v2749 = 0.0f;
    float v2750 = 0.0f;
    float v2913 = 0.0f;
    float v2914 = 0.0f;
    float v2915 = 0.0f;
    float v2916 = 0.0f;
    float v2917 = 0.0f;
    float v2918 = 0.0f;
    float v2919 = 0.0f;
    float v2920 = 0.0f;
    float v2921 = 0.0f;
    float v2922 = 0.0f;
    float v2923 = 0.0f;
    float v2924 = 0.0f;
    float v2925 = 0.0f;
    float v2926 = 0.0f;
    float v3047 = 0.0f;
    float v3048 = 0.0f;
    float v3190 = 0.0f;
    float v3191 = 0.0f;
    float v3192 = 0.0f;
    float v3195 = 0.0f;
    float v3196 = 0.0f;
    float v3197 = 0.0f;
    uint v3361 = 0u;
    float v3362 = 0.0f;
    float v3363 = 0.0f;
    float v3364 = 0.0f;
    float v3365 = 0.0f;
    float v3366 = 0.0f;
    float v3367 = 0.0f;
    uint v3368 = 0u;
    uint v3369 = 0u;
    uint v3370 = 0u;
    uint v3371 = 0u;
    uint v3372 = 0u;
    uint v3373 = 0u;
    float v3374 = 0.0f;
    float v3375 = 0.0f;
    float v3376 = 0.0f;
    float v3377 = 0.0f;
    float v3378 = 0.0f;
    float v3379 = 0.0f;
    float v3380 = 0.0f;
    float v3381 = 0.0f;
    float v3382 = 0.0f;
    float v3383 = 0.0f;
    uint v3384 = 0u;
    uint v3393 = 0u;
    float v3394 = 0.0f;
    float v3395 = 0.0f;
    float v3396 = 0.0f;
    float v3397 = 0.0f;
    float v3398 = 0.0f;
    float v3399 = 0.0f;
    uint v3400 = 0u;
    uint v3401 = 0u;
    uint v3402 = 0u;
    uint v3403 = 0u;
    uint v3404 = 0u;
    uint v3405 = 0u;
    float v3406 = 0.0f;
    float v3407 = 0.0f;
    float v3408 = 0.0f;
    float v3409 = 0.0f;
    float v3410 = 0.0f;
    float v3411 = 0.0f;
    float v3412 = 0.0f;
    float v3413 = 0.0f;
    float v3414 = 0.0f;
    float v3415 = 0.0f;
    uint v3416 = 0u;
    uint v3702 = 0u;
    uint v3703 = 0u;
    uint v3704 = 0u;
    float v3897 = 0.0f;
    float v4143 = 0.0f;
    float v4144 = 0.0f;
    float v4145 = 0.0f;
    uint v4146 = 0u;
    uint v4147 = 0u;
    uint v4148 = 0u;
    float v4149 = 0.0f;
    float v4150 = 0.0f;
    float v4151 = 0.0f;
    float v4152 = 0.0f;
    float v4153 = 0.0f;
    float v4154 = 0.0f;
    float v4155 = 0.0f;
    float v4156 = 0.0f;
    float v4157 = 0.0f;
    float v4158 = 0.0f;
    float v4159 = 0.0f;
    float v4160 = 0.0f;
    float v4161 = 0.0f;
    float v4162 = 0.0f;
    float v4163 = 0.0f;
    float v4195 = 0.0f;
    float v4196 = 0.0f;
    float v4197 = 0.0f;
    float v4198 = 0.0f;
    float v4199 = 0.0f;
    float v4200 = 0.0f;
    uint v4201 = 0u;
    uint v4202 = 0u;
    uint v4203 = 0u;
    uint v4204 = 0u;
    uint v4205 = 0u;
    uint v4206 = 0u;
    float v4207 = 0.0f;
    float v4208 = 0.0f;
    float v4209 = 0.0f;
    float v4210 = 0.0f;
    float v4211 = 0.0f;
    float v4212 = 0.0f;
    float v4213 = 0.0f;
    float v4214 = 0.0f;
    float v4215 = 0.0f;
    float v4216 = 0.0f;
    float v4226 = 0.0f;
    float v4227 = 0.0f;
    float v4228 = 0.0f;
    float v4229 = 0.0f;
    float v4230 = 0.0f;
    float v4231 = 0.0f;
    uint v4232 = 0u;
    uint v4233 = 0u;
    uint v4234 = 0u;
    uint v4235 = 0u;
    uint v4236 = 0u;
    uint v4237 = 0u;
    float v4238 = 0.0f;
    float v4239 = 0.0f;
    float v4240 = 0.0f;
    float v4241 = 0.0f;
    float v4242 = 0.0f;
    float v4243 = 0.0f;
    float v4244 = 0.0f;
    float v4245 = 0.0f;
    float v4246 = 0.0f;
    float v4247 = 0.0f;
    float v4547 = 0.0f;
    float v4548 = 0.0f;
    float v4549 = 0.0f;
    uint v4550 = 0u;
    uint v4551 = 0u;
    uint v4552 = 0u;
    float v4668 = 0.0f;
    float v4669 = 0.0f;
    float v4670 = 0.0f;
    uint v4671 = 0u;
    float v4967 = 0.0f;
    uint v4982 = 0u;
    float v5012 = 0.0f;
    float v5045 = 0.0f;
    float v5078 = 0.0f;
    float v5197 = 0.0f;
    uint v5212 = 0u;
    float v5242 = 0.0f;
    float v5275 = 0.0f;
    float v5308 = 0.0f;
    float v5358 = 0.0f;
    uint v5373 = 0u;
    float v5403 = 0.0f;
    float v5436 = 0.0f;
    float v5510 = 0.0f;
    float v5511 = 0.0f;
    float v5512 = 0.0f;
    uint v5536 = 0u;
    float v5537 = 0.0f;
    float v5538 = 0.0f;
    float v5564 = 0.0f;
    float v5565 = 0.0f;
    float v5566 = 0.0f;
    float v5567 = 0.0f;
    float v5568 = 0.0f;
    float v5573 = 0.0f;
    float v5574 = 0.0f;
    float v5575 = 0.0f;
    float v5576 = 0.0f;
    float v5577 = 0.0f;
    float v5578 = 0.0f;
    uint v5583 = 0u;
    float v5584 = 0.0f;
    float v5585 = 0.0f;
    float v5642 = 0.0f;
    uint v5657 = 0u;
    float v5687 = 0.0f;
    float v5720 = 0.0f;
    float v5757 = 0.0f;
    float v5758 = 0.0f;
    float v5764 = 0.0f;
    float v5765 = 0.0f;
    float v5766 = 0.0f;
    float v5785 = 0.0f;
    float v5786 = 0.0f;
    float v5787 = 0.0f;
    float v5788 = 0.0f;
    float v5789 = 0.0f;
    float v5790 = 0.0f;
    float v5792 = 0.0f;
    float v5793 = 0.0f;
    float v5794 = 0.0f;
    float v5795 = 0.0f;
    float v5796 = 0.0f;
    float v5797 = 0.0f;
    float v5798 = 0.0f;
    float v5799 = 0.0f;
    float v5800 = 0.0f;
    float v5801 = 0.0f;
    float v5802 = 0.0f;
    float v5868 = 0.0f;
    float v5869 = 0.0f;
    float v5870 = 0.0f;
    float v5903 = 0.0f;
    float v5904 = 0.0f;
    float v5905 = 0.0f;
    float v5907 = 0.0f;
    float v5908 = 0.0f;
    float v5909 = 0.0f;
    float v5912 = 0.0f;
    float v5913 = 0.0f;
    float v5914 = 0.0f;
    float v5915 = 0.0f;
    float v5916 = 0.0f;
    float v5917 = 0.0f;
    float v5920 = 0.0f;
    float v5921 = 0.0f;
    float v5922 = 0.0f;
    float v5923 = 0.0f;
    float v5924 = 0.0f;
    float v5925 = 0.0f;
    float v6395 = 0.0f;
    float v6396 = 0.0f;
    float v6397 = 0.0f;
    float v6469 = 0.0f;
    float v6470 = 0.0f;
    float v6471 = 0.0f;
    float v6549 = 0.0f;
    float v6550 = 0.0f;
    float v6551 = 0.0f;
    uint v6791 = 0u;
    uint v6792 = 0u;
    float v6793 = 0.0f;
    float v6794 = 0.0f;
    float v6795 = 0.0f;
    float v6796 = 0.0f;
    uint v7074 = 0u;
    uint v7222 = 0u;
    uint v7370 = 0u;
    uint v7516 = 0u;
    float v7543 = 0.0f;
    float v7544 = 0.0f;
    float v7545 = 0.0f;
    float v7595 = 0.0f;
    float v7596 = 0.0f;
    float v7597 = 0.0f;
    float v7794 = 0.0f;
    float v7795 = 0.0f;
    float v7796 = 0.0f;
    float v7964 = 0.0f;
    uint v8226 = 0u;
    float v8227 = 0.0f;
    float v8228 = 0.0f;
    float v8229 = 0.0f;
    float v8230 = 0.0f;
    float v8231 = 0.0f;
    float v8232 = 0.0f;
    float v8575 = 0.0f;
    float v8576 = 0.0f;
    uint v8632 = 0u;
    uint v8633 = 0u;
    uint v8693 = 0u;
    float v8694 = 0.0f;
    float v8695 = 0.0f;
    float v8696 = 0.0f;
    float v8697 = 0.0f;
    float v8698 = 0.0f;
    float v8699 = 0.0f;
    float v8700 = 0.0f;
    float v8701 = 0.0f;
    float v8702 = 0.0f;
    uint v8703 = 0u;
    uint v8704 = 0u;
    float v8705 = 0.0f;
    float v8706 = 0.0f;
    float v8707 = 0.0f;
    float v8708 = 0.0f;
    float v8709 = 0.0f;
    float v8710 = 0.0f;
    float v8711 = 0.0f;
    float v8712 = 0.0f;
    float v8713 = 0.0f;
    float v8714 = 0.0f;
    uint v8715 = 0u;
    float v8716 = 0.0f;
    float v8717 = 0.0f;
    uint v8773 = 0u;
    uint v8774 = 0u;
    uint v9032 = 0u;
    uint v9033 = 0u;
    float v9034 = 0.0f;
    float v9035 = 0.0f;
    float v9036 = 0.0f;
    float v9037 = 0.0f;
    float v9038 = 0.0f;
    uint v9039 = 0u;
    uint v9040 = 0u;
    uint v9093 = 0u;
    uint v9094 = 0u;
    uint v9095 = 0u;
    uint v15 = 0u;
    float v349 = 0.0f;
    float v332 = 0.0f;
    uint v81 = 0u;
    uint v69 = 0u;
    float v457 = 0.0f;
    float v410 = 0.0f;
    float v409 = 0.0f;
    float v411 = 0.0f;
    uint v16 = 0u;
    uint v31 = 0u;
    uint v32 = 0u;
    float v248 = 0.0f;
    float v722 = 0.0f;
    float v723 = 0.0f;
    uint v718 = 0u;
    uint v721 = 0u;
    bool v726 = false;
    bool v615 = false;
    float v630 = 0.0f;
    float v635 = 0.0f;
    uint v637 = 0u;
    uint v293 = 0u;
    uint v303 = 0u;
    uint v47 = 0u;
    uint v233 = 0u;
    uint v232 = 0u;
    uint v892 = 0u;
    float v858 = 0.0f;
    float v493 = 0.0f;
    bool v592 = false;
    uint v860 = 0u;
    uint v861 = 0u;
    uint v661 = 0u;
    uint v662 = 0u;
    bool v932 = false;
    bool v924 = false;
    uint v817 = 0u;
    uint v818 = 0u;
    float v109 = 0.0f;
    float v900 = 0.0f;
    float v599 = 0.0f;
    float v642 = 0.0f;
    float v638 = 0.0f;
    float v574 = 0.0f;
    float v669 = 0.0f;
    float v558 = 0.0f;
    float v551 = 0.0f;
    float v563 = 0.0f;
    float v567 = 0.0f;
    float v1322 = 0.0f;
    float v1306 = 0.0f;
    float v1309 = 0.0f;
    float v1311 = 0.0f;
    float v841 = 0.0f;
    float v1300 = 0.0f;
    float v955 = 0.0f;
    bool v1023 = false;
    float v953 = 0.0f;
    float v957 = 0.0f;
    float v1124 = 0.0f;
    float v1241 = 0.0f;
    float v1320 = 0.0f;
    float v1005 = 0.0f;
    float v1330 = 0.0f;
    float v1302 = 0.0f;
    float v1301 = 0.0f;
    float v519 = 0.0f;
    float v517 = 0.0f;
    float v521 = 0.0f;
    float v1303 = 0.0f;
    float v1736 = 0.0f;
    float v1737 = 0.0f;
    float v1738 = 0.0f;
    float v1739 = 0.0f;
    float v1763 = 0.0f;
    float v962 = 0.0f;
    float v964 = 0.0f;
    float v966 = 0.0f;
    float v1781 = 0.0f;
    float v1785 = 0.0f;
    float v1773 = 0.0f;
    float v1777 = 0.0f;
    float v1787 = 0.0f;
    bool v1741 = false;
    bool v1740 = false;
    bool v1742 = false;
    bool v1743 = false;
    bool v1788 = false;
    float4 v44 = float4(0.0f, 0.0f, 0.0f, 0.0f);
    float v836 = 0.0f;
    float v1764 = 0.0f;
    float v1890 = 0.0f;
    float v1866 = 0.0f;
    float v1865 = 0.0f;
    float v1864 = 0.0f;
    uint v1905 = 0u;
    float v1914 = 0.0f;
    float v1911 = 0.0f;
    float v1915 = 0.0f;
    float v1912 = 0.0f;
    float v1939 = 0.0f;
    float v1938 = 0.0f;
    float v1942 = 0.0f;
    float v1940 = 0.0f;
    float v1941 = 0.0f;
    float v1943 = 0.0f;
    float v1671 = 0.0f;
    float v1675 = 0.0f;
    float v1679 = 0.0f;
    float v1698 = 0.0f;
    uint v147 = 0u;
    uint v137 = 0u;
    float v2700 = 0.0f;
    float v1289 = 0.0f;
    float v2827 = 0.0f;
    float v1323 = 0.0f;
    float v2949 = 0.0f;
    float v2948 = 0.0f;
    float v2966 = 0.0f;
    uint v544 = 0u;
    uint v534 = 0u;
    float v3096 = 0.0f;
    float v3097 = 0.0f;
    float v3063 = 0.0f;
    float v3126 = 0.0f;
    float v3107 = 0.0f;
    float v3065 = 0.0f;
    float v3053 = 0.0f;
    float v3055 = 0.0f;
    float v1085 = 0.0f;
    float v1629 = 0.0f;
    float v1711 = 0.0f;
    float v1242 = 0.0f;
    float v3327 = 0.0f;
    uint v3352 = 0u;
    uint v3337 = 0u;
    uint v3347 = 0u;
    uint v3385 = 0u;
    float v3319 = 0.0f;
    float v3320 = 0.0f;
    float v3321 = 0.0f;
    uint v3690 = 0u;
    uint v3673 = 0u;
    uint v3682 = 0u;
    float v3672 = 0.0f;
    float v3681 = 0.0f;
    float v3689 = 0.0f;
    uint v3429 = 0u;
    uint v3417 = 0u;
    float v3543 = 0.0f;
    float v3571 = 0.0f;
    uint v3484 = 0u;
    float v3599 = 0.0f;
    uint v3423 = 0u;
    uint v3516 = 0u;
    uint v3500 = 0u;
    uint v3793 = 0u;
    float v3792 = 0.0f;
    float v3772 = 0.0f;
    float v3764 = 0.0f;
    float v3444 = 0.0f;
    float v3446 = 0.0f;
    float v3448 = 0.0f;
    float v3452 = 0.0f;
    float v3454 = 0.0f;
    float v3456 = 0.0f;
    uint v3492 = 0u;
    uint v3508 = 0u;
    float v3905 = 0.0f;
    float v3911 = 0.0f;
    float v3916 = 0.0f;
    float v3921 = 0.0f;
    float v3925 = 0.0f;
    float v3929 = 0.0f;
    float v3987 = 0.0f;
    float v3994 = 0.0f;
    float v4001 = 0.0f;
    float v4005 = 0.0f;
    float v4025 = 0.0f;
    float v4021 = 0.0f;
    float v4029 = 0.0f;
    float v3944 = 0.0f;
    float v3990 = 0.0f;
    float v3997 = 0.0f;
    uint v3357 = 0u;
    float v3203 = 0.0f;
    float v3205 = 0.0f;
    float v4271 = 0.0f;
    float v4276 = 0.0f;
    bool v1308 = false;
    uint v3208 = 0u;
    bool v1305 = false;
    float v3215 = 0.0f;
    float v4266 = 0.0f;
    float v3210 = 0.0f;
    float v3217 = 0.0f;
    float v3219 = 0.0f;
    float v4293 = 0.0f;
    float v4621 = 0.0f;
    float v4622 = 0.0f;
    uint v4632 = 0u;
    uint v4633 = 0u;
    float v4623 = 0.0f;
    uint v4565 = 0u;
    uint v4566 = 0u;
    float v4261 = 0.0f;
    float v991 = 0.0f;
    float v1293 = 0.0f;
    float v940 = 0.0f;
    bool v1024 = false;
    float v944 = 0.0f;
    float v948 = 0.0f;
    float v1007 = 0.0f;
    bool v4604 = false;
    float v4940 = 0.0f;
    float v4943 = 0.0f;
    float v4803 = 0.0f;
    float v4871 = 0.0f;
    float v4932 = 0.0f;
    float v4907 = 0.0f;
    float v4873 = 0.0f;
    float v4933 = 0.0f;
    float v4909 = 0.0f;
    float v4875 = 0.0f;
    float v4934 = 0.0f;
    float v4911 = 0.0f;
    bool v4798 = false;
    float v4985 = 0.0f;
    float v4988 = 0.0f;
    float v4880 = 0.0f;
    float v4916 = 0.0f;
    float v4882 = 0.0f;
    float v4918 = 0.0f;
    float v4884 = 0.0f;
    float v4920 = 0.0f;
    float v5018 = 0.0f;
    float v5021 = 0.0f;
    uint v5015 = 0u;
    float v4891 = 0.0f;
    float v4927 = 0.0f;
    float v4889 = 0.0f;
    float v4925 = 0.0f;
    float v4893 = 0.0f;
    float v4929 = 0.0f;
    float v5051 = 0.0f;
    float v5054 = 0.0f;
    uint v5048 = 0u;
    float v4984 = 0.0f;
    float v4939 = 0.0f;
    float v4983 = 0.0f;
    float v4938 = 0.0f;
    float v5017 = 0.0f;
    float v5016 = 0.0f;
    float v5049 = 0.0f;
    float v5050 = 0.0f;
    float v4937 = 0.0f;
    float v1292 = 0.0f;
    float v4809 = 0.0f;
    float v4811 = 0.0f;
    float v4813 = 0.0f;
    bool v4843 = false;
    bool v4847 = false;
    bool v4851 = false;
    float v4818 = 0.0f;
    float v4820 = 0.0f;
    float v4822 = 0.0f;
    float v4827 = 0.0f;
    float v4829 = 0.0f;
    float v4831 = 0.0f;
    float v4862 = 0.0f;
    float v4898 = 0.0f;
    float v4864 = 0.0f;
    float v4900 = 0.0f;
    float v4866 = 0.0f;
    float v4902 = 0.0f;
    float v5170 = 0.0f;
    float v5173 = 0.0f;
    float v5159 = 0.0f;
    float v5158 = 0.0f;
    float v5164 = 0.0f;
    float v5215 = 0.0f;
    float v5218 = 0.0f;
    float v5248 = 0.0f;
    float v5251 = 0.0f;
    uint v5245 = 0u;
    float v5281 = 0.0f;
    float v5284 = 0.0f;
    uint v5278 = 0u;
    float v5214 = 0.0f;
    float v5166 = 0.0f;
    float v5213 = 0.0f;
    float v5165 = 0.0f;
    float v5247 = 0.0f;
    float v5246 = 0.0f;
    float v5280 = 0.0f;
    float v5279 = 0.0f;
    float v5167 = 0.0f;
    float v5168 = 0.0f;
    float v5169 = 0.0f;
    float v5327 = 0.0f;
    float v5331 = 0.0f;
    float v5376 = 0.0f;
    float v5379 = 0.0f;
    float v5409 = 0.0f;
    float v5412 = 0.0f;
    uint v5406 = 0u;
    float v5326 = 0.0f;
    float v5375 = 0.0f;
    float v5324 = 0.0f;
    float v5374 = 0.0f;
    float v5323 = 0.0f;
    float v5408 = 0.0f;
    float v5407 = 0.0f;
    bool v5310 = false;
    bool v5311 = false;
    bool v5312 = false;
    float v5095 = 0.0f;
    float v5098 = 0.0f;
    float v5093 = 0.0f;
    float v5328 = 0.0f;
    float v5335 = 0.0f;
    uint v5309 = 0u;
    uint v5441 = 0u;
    bool v5514 = false;
    float v5513 = 0.0f;
    float v5458 = 0.0f;
    float v5325 = 0.0f;
    float v5460 = 0.0f;
    float v5459 = 0.0f;
    uint v5523 = 0u;
    float v5463 = 0.0f;
    bool v5530 = false;
    float v5157 = 0.0f;
    float v5106 = 0.0f;
    float v5156 = 0.0f;
    float v5615 = 0.0f;
    float v5618 = 0.0f;
    float v5610 = 0.0f;
    float v5611 = 0.0f;
    float v5612 = 0.0f;
    float v5660 = 0.0f;
    float v5663 = 0.0f;
    float v5693 = 0.0f;
    float v5696 = 0.0f;
    uint v5690 = 0u;
    float v5659 = 0.0f;
    float v5614 = 0.0f;
    float v5658 = 0.0f;
    float v5613 = 0.0f;
    float v5692 = 0.0f;
    float v5691 = 0.0f;
    bool v5099 = false;
    bool v5080 = false;
    bool v5081 = false;
    bool v5082 = false;
    float v5831 = 0.0f;
    float v4722 = 0.0f;
    float v993 = 0.0f;
    bool v4720 = false;
    uint v5970 = 0u;
    uint v5960 = 0u;
    float v6278 = 0.0f;
    float v6224 = 0.0f;
    float v6208 = 0.0f;
    float v6217 = 0.0f;
    float v1622 = 0.0f;
    float v2940 = 0.0f;
    float v5977 = 0.0f;
    float v4256 = 0.0f;
    float v1075 = 0.0f;
    float v4281 = 0.0f;
    float v4286 = 0.0f;
    uint v1107 = 0u;
    float v1220 = 0.0f;
    float v4291 = 0.0f;
    float v1248 = 0.0f;
    float v1252 = 0.0f;
    float v1256 = 0.0f;
    float v6280 = 0.0f;
    float v4729 = 0.0f;
    float v5933 = 0.0f;
    float v1216 = 0.0f;
    bool v6406 = false;
    float v6262 = 0.0f;
    bool v6292 = false;
    float v6273 = 0.0f;
    bool v6288 = false;
    float v6524 = 0.0f;
    float v6235 = 0.0f;
    float v6279 = 0.0f;
    float v6218 = 0.0f;
    bool v6244 = false;
    float v6162 = 0.0f;
    bool v6255 = false;
    float v6163 = 0.0f;
    bool v6249 = false;
    float v6281 = 0.0f;
    float v6267 = 0.0f;
    bool v6284 = false;
    float v6064 = 0.0f;
    float v6071 = 0.0f;
    float v6078 = 0.0f;
    bool v6398 = false;
    uint v6757 = 0u;
    float v6767 = 0.0f;
    float v6765 = 0.0f;
    float v6769 = 0.0f;
    bool v1327 = false;
    float v6810 = 0.0f;
    float v6811 = 0.0f;
    float v6826 = 0.0f;
    float v6815 = 0.0f;
    float v6847 = 0.0f;
    float v6848 = 0.0f;
    float v6849 = 0.0f;
    float v6850 = 0.0f;
    float v6930 = 0.0f;
    float v6927 = 0.0f;
    float v6914 = 0.0f;
    float v6929 = 0.0f;
    float v6928 = 0.0f;
    float v6774 = 0.0f;
    float v6918 = 0.0f;
    float v6779 = 0.0f;
    float v6922 = 0.0f;
    float v6784 = 0.0f;
    float v6926 = 0.0f;
    float v6789 = 0.0f;
    float v6809 = 0.0f;
    float v4715 = 0.0f;
    float v4728 = 0.0f;
    float v6687 = 0.0f;
    bool v6704 = false;
    float v6697 = 0.0f;
    bool v6714 = false;
    float v6702 = 0.0f;
    bool v6718 = false;
    float v6111 = 0.0f;
    float v6294 = 0.0f;
    float v6290 = 0.0f;
    float v6286 = 0.0f;
    float v1221 = 0.0f;
    float v6604 = 0.0f;
    float v6619 = 0.0f;
    float v6623 = 0.0f;
    bool v5927 = false;
    float v6496 = 0.0f;
    float v7842 = 0.0f;
    float v7840 = 0.0f;
    float v7846 = 0.0f;
    float v7844 = 0.0f;
    float v7937 = 0.0f;
    bool v4714 = false;
    float v7933 = 0.0f;
    float v7941 = 0.0f;
    float v6413 = 0.0f;
    float v6716 = 0.0f;
    float v6660 = 0.0f;
    float v1706 = 0.0f;
    bool v6589 = false;
    float v6417 = 0.0f;
    float v6707 = 0.0f;
    float v6633 = 0.0f;
    float v6421 = 0.0f;
    float v6720 = 0.0f;
    float v6712 = 0.0f;
    float v1702 = 0.0f;
    bool v6581 = false;
    float v1683 = 0.0f;
    bool v6642 = false;
    float v6426 = 0.0f;
    float v6430 = 0.0f;
    float v6434 = 0.0f;
    float v6472 = 0.0f;
    float v6473 = 0.0f;
    float v6474 = 0.0f;
    float v8120 = 0.0f;
    float v8141 = 0.0f;
    float v8143 = 0.0f;
    float v8142 = 0.0f;
    float v8122 = 0.0f;
    float v8123 = 0.0f;
    float v8124 = 0.0f;
    float v931 = 0.0f;
    float v8107 = 0.0f;
    float v1016 = 0.0f;
    float v1014 = 0.0f;
    float v8349 = 0.0f;
    float v1012 = 0.0f;
    float v8304 = 0.0f;
    float v8342 = 0.0f;
    float v8355 = 0.0f;
    bool v8345 = false;
    bool v408 = false;
    uint v261 = 0u;
    uint v262 = 0u;
    float v8299 = 0.0f;
    float v8336 = 0.0f;
    float v8319 = 0.0f;
    uint v8628 = 0u;
    float v929 = 0.0f;
    float v8139 = 0.0f;
    float v875 = 0.0f;
    float v8740 = 0.0f;
    bool v8743 = false;
    float v8739 = 0.0f;
    float v8750 = 0.0f;
    bool v8753 = false;
    uint v8771 = 0u;
    float v8885 = 0.0f;
    float v8859 = 0.0f;
    float v8871 = 0.0f;
    float v8865 = 0.0f;
    float v576 = 0.0f;
    uint v8878 = 0u;
    uint v8854 = 0u;
    uint v8884 = 0u;
    float v923 = 0.0f;
    float v9059 = 0.0f;
    uint v509 = 0u;
    uint v510 = 0u;
    uint v9045 = 0u;
    uint v9048 = 0u;
    uint v9047 = 0u;
    float v9046 = 0.0f;
    float v9056 = 0.0f;
    float v9057 = 0.0f;
    float v572 = 0.0f;
    uint v8674 = 0u;
    uint v8680 = 0u;
    uint v8108 = 0u;
    float v8359 = 0.0f;
    float v8365 = 0.0f;
    float v8363 = 0.0f;
    float v8358 = 0.0f;
    float v8361 = 0.0f;
    float v8368 = 0.0f;
    uint v8367 = 0u;
    uint v8305 = 0u;
    uint v8343 = 0u;
    uint v8356 = 0u;
    float v8577 = 0.0f;
    float v7981 = 0.0f;
    float v8240 = 0.0f;
    float v2828 = 0.0f;
    float v2821 = 0.0f;
    float v3298 = 0.0f;
    float v3299 = 0.0f;
    float v3300 = 0.0f;
    float v1666 = 0.0f;
    float v1661 = 0.0f;
    float v1656 = 0.0f;
    uint v3282 = 0u;
    uint v3278 = 0u;
    uint v3276 = 0u;
    float v3313 = 0.0f;
    float v3311 = 0.0f;
    float v3312 = 0.0f;
    float v3309 = 0.0f;
    float v3308 = 0.0f;
    float v3307 = 0.0f;
    float v3318 = 0.0f;
    float v3310 = 0.0f;
    uint v3356 = 0u;
    uint v4217 = 0u;
    uint v3389 = 0u;
    float v4185 = 0.0f;
    float v4184 = 0.0f;
    float v4183 = 0.0f;
    uint v4166 = 0u;
    uint v4169 = 0u;
    uint v4174 = 0u;
    float v4182 = 0.0f;
    float v4180 = 0.0f;
    float v4179 = 0.0f;
    float v4175 = 0.0f;
    float v4176 = 0.0f;
    float v4177 = 0.0f;
    float v4187 = 0.0f;
    float v4186 = 0.0f;
    float v4181 = 0.0f;
    uint v3705 = 0u;
    float v5529 = 0.0f;
    float v5551 = 0.0f;
    float v5557 = 0.0f;
    float v5155 = 0.0f;
    float v5154 = 0.0f;
    float v5553 = 0.0f;
    float v5552 = 0.0f;
    float v5542 = 0.0f;
    float v5750 = 0.0f;
    float v5724 = 0.0f;
    float v5749 = 0.0f;
    float v5090 = 0.0f;
    float v6222 = 0.0f;
    float v6228 = 0.0f;
    float v6241 = 0.0f;
    uint v7587 = 0u;
    float v7581 = 0.0f;
    float v7575 = 0.0f;
    float v7570 = 0.0f;
    uint v8627 = 0u;
    uint v8656 = 0u;
    uint v8757 = 0u;
    uint v8799 = 0u;
    uint v8866 = 0u;
    uint v8872 = 0u;
    uint v8860 = 0u;
    uint v1 = _gid.x;
    uint v5 = ud[1].w;
    uint v6 = (v1 + v5);
    uint v7 = _gidx;
    uint v8 = WaveReadLaneFirst(v7);
    uint v9 = (v8 & 4294967264u);
    uint v10 = WaveGetLaneIndex();
    uint v11 = (v9 + v10);
    uint v12 = (v11 & 7u);
    uint v13 = (v11 >> 3u);
    uint v14 = (v13 & 3u);
    v15 = ud[1].y;
    v16 = ud[1].x;
    uint v17 = (v16 + 3232u);
    uint v18 = (v17 >> 5u);
    uint v19 = (v18 << 2u);
    uint v22 = v19;
    float4 v23 = float4(asfloat(sr252.Load(v22)), 0.0f, 0.0f, 0.0f);
    float v24 = v23.x;
    float v25 = WaveReadLaneFirst(v24);
    uint v26 = asuint(v25);
    uint v27 = (v26 >> 31u);
    bool v28 = (v27 != 0u);
    uint v29 = (v28 ? HEAP_VIEW_SLOT : v26);
    uint v30 = (v26 << 4u);
    v31 = (v28 ? v30 : 0u);
    v32 = min(v29, NULL_SLOT);
    uint v35 = (v31 + 432u);
    uint v36 = min(v35, 2147483584u);
    float4 v37 = asfloat(h_ByteAddressBuffer(v32).Load4(v36));
    float v38 = v37.x;
    float v39 = WaveReadLaneFirst(v38);
    float v40 = v37.y;
    float v41 = WaveReadLaneFirst(v40);
    uint v42 = (v31 + 2400u);
    uint v43 = min(v42, 2147483584u);
    v44 = asfloat(h_ByteAddressBuffer(v32).Load4(v43));
    float v45 = v44.w;
    float v46 = WaveReadLaneFirst(v45);
    v47 = asuint(v46);
    uint v48 = (v31 + 2416u);
    uint v49 = min(v48, 2147483584u);
    float4 v50 = asfloat(h_ByteAddressBuffer(v32).Load4(v49));
    float v51 = v50.x;
    float v52 = WaveReadLaneFirst(v51);
    uint v53 = asuint(v52);
    float v54 = v50.y;
    float v55 = WaveReadLaneFirst(v54);
    uint v56 = asuint(v55);
    uint v57 = (v15 + 64u);
    uint v58 = (v57 >> 5u);
    uint v59 = (v58 << 2u);
    uint v60 = v59;
    float4 v61 = float4(asfloat(sr252.Load(v60)), 0.0f, 0.0f, 0.0f);
    float v62 = v61.x;
    float v63 = WaveReadLaneFirst(v62);
    uint v64 = asuint(v63);
    uint v65 = (v64 >> 31u);
    bool v66 = (v65 != 0u);
    uint v67 = (v66 ? HEAP_VIEW_SLOT : v64);
    uint v68 = (v64 << 4u);
    v69 = min(v67, NULL_SLOT);
    uint v72 = min(v64, 2097151u);
    uint v73 = (v72 << 2u);
    uint v76 = v73;
    float4 v77 = float4(asfloat(sr253.Load(v76)), 0.0f, 0.0f, 0.0f);
    float v78 = v77.x;
    float v79 = WaveReadLaneFirst(v78);
    uint v80 = asuint(v79);
    v81 = (v66 ? v68 : v80);
    uint _t2 = 32u;
    uint _t1 = _t2 + v81;
    float4 _cl1 = asfloat(h_ByteAddressBuffer(v69).Load4(min((_t1 < v81) ? _t2 : _t1, 2147483584u)));
    float v87 = _cl1.z;
    float v88 = WaveReadLaneFirst(v87);
    float v94 = _cl1.w;
    float v95 = WaveReadLaneFirst(v94);
    uint v99 = (v81 + 48u);
    float2 _cl2 = asfloat(h_ByteAddressBuffer(v69).Load2(v99));
    float v101 = _cl2.x;
    float v102 = WaveReadLaneFirst(v101);
    float v108 = _cl2.y;
    v109 = WaveReadLaneFirst(v108);
    uint v114 = (v81 + 68u);
    float2 _cl3 = asfloat(h_ByteAddressBuffer(v69).Load2(v114));
    float v116 = _cl3.x;
    float v117 = WaveReadLaneFirst(v116);
    float v123 = _cl3.y;
    float v124 = WaveReadLaneFirst(v123);
    uint v125 = (v16 + 288u);
    uint v126 = (v125 >> 5u);
    uint v127 = (v126 << 2u);
    uint v128 = v127;
    float4 v129 = float4(asfloat(sr252.Load(v128)), 0.0f, 0.0f, 0.0f);
    float v130 = v129.x;
    float v131 = WaveReadLaneFirst(v130);
    uint v132 = asuint(v131);
    uint v133 = (v132 >> 31u);
    bool v134 = (v133 != 0u);
    uint v135 = (v134 ? HEAP_VIEW_SLOT : v132);
    uint v136 = (v132 << 4u);
    v137 = min(v135, NULL_SLOT);
    uint v140 = min(v132, 2097151u);
    uint v141 = (v140 << 2u);
    uint v142 = v141;
    float4 v143 = float4(asfloat(sr253.Load(v142)), 0.0f, 0.0f, 0.0f);
    float v144 = v143.x;
    float v145 = WaveReadLaneFirst(v144);
    uint v146 = asuint(v145);
    v147 = (v134 ? v136 : v146);
    uint v151 = (v147 + 900u);
    float2 _cl4 = asfloat(h_ByteAddressBuffer(v137).Load2(v151));
    float v153 = _cl4.x;
    float v154 = WaveReadLaneFirst(v153);
    uint v155 = asuint(v154);
    float v161 = _cl4.y;
    float v162 = WaveReadLaneFirst(v161);
    uint v163 = asuint(v162);
    uint v167 = (v81 + 16u);
    float4 _cl0 = asfloat(h_ByteAddressBuffer(v69).Load4(v167));
    float v169 = _cl0.x;
    float v170 = WaveReadLaneFirst(v169);
    float v176 = _cl0.y;
    float v177 = WaveReadLaneFirst(v176);
    float v183 = _cl0.z;
    float v184 = WaveReadLaneFirst(v183);
    float v190 = _cl0.w;
    float v191 = WaveReadLaneFirst(v190);
    float v197 = _cl1.x;
    float v198 = WaveReadLaneFirst(v197);
    float v204 = _cl1.y;
    float v205 = WaveReadLaneFirst(v204);
    uint v206 = (v53 * v56);
    uint v207 = (v206 * 23u);
    uint v208 = (v155 + 4294967295u);
    uint v209 = (v207 + v6);
    uint v210 = (v163 + 4294967295u);
    uint v211 = (v15 + 32u);
    uint v212 = (v211 >> 5u);
    uint v213 = (v212 << 2u);
    uint v214 = v213;
    float4 v215 = float4(asfloat(sr252.Load(v214)), 0.0f, 0.0f, 0.0f);
    float v216 = v215.x;
    float v217 = WaveReadLaneFirst(v216);
    uint v218 = asuint(v217);
    uint v219 = min(v218, NULL_SLOT);
    uint v222 = min(v209, 134217727u);
    float4 v223 = h_Buffer_float4(v219).Load(int(v222));
    float v224 = v223.x;
    float v225 = WaveReadLaneFirst(v224);
    uint v226 = asuint(v225);
    uint v227 = WaveReadLaneFirst(v226);
    uint v228 = (v227 << 3u);
    uint v229 = ((v227 >> 8u) & 255u);
    uint v230 = (v228 & 2040u);
    uint v231 = (v229 << 2u);
    v232 = (v231 + v14);
    v233 = (v230 + v12);
    uint v234 = (v232 << 1u);
    uint v235 = (v15 + 160u);
    uint v236 = (v235 >> 5u);
    uint v237 = (v236 << 2u);
    uint v238 = v237;
    float4 v239 = float4(asfloat(sr252.Load(v238)), 0.0f, 0.0f, 0.0f);
    float v240 = v239.x;
    float v241 = WaveReadLaneFirst(v240);
    uint v242 = asuint(v241);
    uint v243 = min(v242, NULL_SLOT);
    float4 v246 = h_Texture2D_float4(v243).Load(int3(int(v233), int(v232), int(0u)));
    float v247 = v246.x;
    v248 = v246.y;
    uint v250 = (v233 << 1u);
    uint64_t v251 = uint64_t(v233);
    uint64_t v252 = (2863311531ull * v251);
    uint64_t v253 = (v252 >> 32ull);
    uint v254 = uint(v253);
    uint64_t v255 = uint64_t(v232);
    uint64_t v256 = (2863311531ull * v255);
    uint64_t v257 = (v256 >> 32ull);
    uint v258 = uint(v257);
    uint v259 = (1u | v234);
    uint v260 = (1u | v250);
    v261 = (v254 >> 1u);
    v262 = (v258 >> 1u);
    uint v263 = (v261 << 1u);
    uint v264 = (v263 + v261);
    uint v265 = (v262 << 1u);
    uint v266 = (v265 + v262);
    uint v267 = (1u + v264);
    float4 v268 = h_Texture2D_float4(v243).Load(int3(int(v264), int(v266), int(0u)));
    float v269 = v268.y;
    uint v271 = (2u + v264);
    uint v272 = (1u + v266);
    uint v273 = (2u + v266);
    float4 v274 = h_Texture2D_float4(v243).Load(int3(int(v267), int(v266), int(0u)));
    float v275 = v274.y;
    float4 v277 = h_Texture2D_float4(v243).Load(int3(int(v271), int(v266), int(0u)));
    float v278 = v277.y;
    float4 v280 = h_Texture2D_float4(v243).Load(int3(int(v264), int(v272), int(0u)));
    float v281 = v280.y;
    float4 v283 = h_Texture2D_float4(v243).Load(int3(int(v267), int(v272), int(0u)));
    float v284 = v283.y;
    uint v286 = uint(v247);
    bool v287 = (1u == v286);
    bool v288 = (2u == v286);
    bool v289 = (3u == v286);
    bool v290 = (v288 || v287);
    uint v291 = (v290 ? v260 : v250);
    bool v292 = (v289 || v288);
    v293 = (v292 ? v259 : v234);
    float4 v294 = h_Texture2D_float4(v243).Load(int3(int(v264), int(v273), int(0u)));
    float v295 = v294.y;
    float4 v297 = h_Texture2D_float4(v243).Load(int3(int(v271), int(v272), int(0u)));
    float v298 = v297.y;
    float4 v300 = h_Texture2D_float4(v243).Load(int3(int(v267), int(v273), int(0u)));
    float v301 = v300.y;
    v303 = (v289 ? v250 : v291);
    float v304 = float(v293);
    float4 v305 = h_Texture2D_float4(v243).Load(int3(int(v271), int(v273), int(0u)));
    float v306 = v305.y;
    float v311 = max(0.0f, v269);
    float v313 = float(v303);
    float v314 = (0.5f + v304);
    float v321 = max(v311, v275);
    float v329 = max(v321, v278);
    float v331 = (0.5f + v313);
    v332 = (v41 * v314);
    float v339 = max(v329, v281);
    float v347 = max(v339, v284);
    v349 = (v39 * v331);
    float v350 = (v124 * v332);
    float v351 = (v117 * v349);
    uint v352 = uint(v350);
    float v353 = mad(v349, 2.0f, -1.0f);
    uint v354 = uint(v351);
    uint v355 = (v352 >> 4u);
    uint v356 = (15u & v352);
    uint v357 = min(v208, v354);
    uint v358 = min(v210, v355);
    uint v359 = (v16 + 2272u);
    uint v360 = (v359 >> 5u);
    uint v361 = (v360 << 2u);
    uint v362 = v361;
    float4 v363 = float4(asfloat(sr252.Load(v362)), 0.0f, 0.0f, 0.0f);
    float v364 = v363.x;
    float v365 = WaveReadLaneFirst(v364);
    uint v366 = asuint(v365);
    uint v367 = min(v366, NULL_SLOT);
    uint4 v370 = h_Texture2D_uint4(v367).Load(int3(int(v357), int(v358), int(0u)));
    uint v371 = v370.x;
    float v378 = max(v347, v298);
    float v386 = max(v378, v295);
    float v388 = mad(v332, -2.0f, 1.0f);
    float v395 = max(v386, v301);
    float v403 = max(v395, v306);
    float v404 = mad(v388, v177, v184);
    float v405 = mad(v388, v198, v205);
    float v406 = mad(v388, v95, v102);
    uint v407 = (1u << v356);
    v408 = (v248 == v403);
    v409 = mad(v170, v353, v404);
    v410 = mad(v191, v353, v405);
    v411 = mad(v88, v353, v406);
    uint v412 = (v371 & v407);
    bool v413 = (0u != v412);
    if (v413)
    {
        uint v416 = (v15 + 128u);
        uint v417 = (v416 >> 5u);
        uint v418 = (v417 << 2u);
        uint v419 = v418;
        float4 v420 = float4(asfloat(sr252.Load(v419)), 0.0f, 0.0f, 0.0f);
        float v421 = v420.x;
        float v422 = WaveReadLaneFirst(v421);
        uint v423 = asuint(v422);
        uint v424 = min(v423, NULL_SLOT);
        float4 v429 = h_Texture2D_float4(v424).GatherRed(s0, float2(v349, v332));
        float v430 = v429.x;
        float v432 = v429.y;
        float v434 = v429.z;
        float v436 = v429.w;
        float v443 = min(v430, v432);
        float v450 = min(v443, v434);
        v457 = min(v450, v436);
        bool v458 = (0.0f < v457);
        if (v458)
        {
            uint v464 = (v81 + 8u);
            float2 _cl5 = asfloat(h_ByteAddressBuffer(v69).Load2(v464));
            float v466 = _cl5.x;
            float v467 = WaveReadLaneFirst(v466);
            float v473 = _cl5.y;
            float v474 = WaveReadLaneFirst(v473);
            float v475 = (v474 + 1.0f);
            float v476 = (v475 - v457);
            float v477 = (1.0f / v476);
            float v478 = (v467 * v477);
            bool v479 = (v467 == 0.0f);
            bool v480 = (v477 == 0.0f);
            bool v481 = (v479 || v480);
            float v482 = (v481 ? 0.0f : v478);
            float v487 = max(0.0f, v482);
            uint v488 = asuint(v487);
            v490 = v488;
        }
        else
        {
            v490 = 0u;
        }
    }
    else
    {
        v490 = 0u;
    }
    float v491 = (v410 * v410);
    float v492 = mad(v409, v409, v491);
    v493 = mad(v411, v411, v492);
    float v496 = (4.0f * v493);
    uint v497 = (v15 + 640u);
    uint v498 = (v497 >> 5u);
    uint v499 = (v498 << 2u);
    uint v500 = v499;
    float4 v501 = float4(asfloat(sr252.Load(v500)), 0.0f, 0.0f, 0.0f);
    float v502 = v501.x;
    float v503 = WaveReadLaneFirst(v502);
    uint v504 = asuint(v503);
    uint v505 = (v504 >> 31u);
    bool v506 = (v505 != 0u);
    uint v507 = (v506 ? HEAP_VIEW_SLOT : v504);
    uint v508 = (v504 << 4u);
    v509 = (v506 ? v508 : 0u);
    v510 = min(v507, NULL_SLOT);
    uint v513 = (v509 + 192u);
    uint v514 = min(v513, 2147483584u);
    float4 v515 = asfloat(h_ByteAddressBuffer(v510).Load4(v514));
    float v516 = v515.x;
    v517 = WaveReadLaneFirst(v516);
    float v518 = v515.y;
    v519 = WaveReadLaneFirst(v518);
    float v520 = v515.z;
    v521 = WaveReadLaneFirst(v520);
    uint v522 = (v16 + 256u);
    uint v523 = (v522 >> 5u);
    uint v524 = (v523 << 2u);
    uint v525 = v524;
    float4 v526 = float4(asfloat(sr252.Load(v525)), 0.0f, 0.0f, 0.0f);
    float v527 = v526.x;
    float v528 = WaveReadLaneFirst(v527);
    uint v529 = asuint(v528);
    uint v530 = (v529 >> 31u);
    bool v531 = (v530 != 0u);
    uint v532 = (v531 ? HEAP_VIEW_SLOT : v529);
    uint v533 = (v529 << 4u);
    v534 = min(v532, NULL_SLOT);
    uint v537 = min(v529, 2097151u);
    uint v538 = (v537 << 2u);
    uint v539 = v538;
    float4 v540 = float4(asfloat(sr253.Load(v539)), 0.0f, 0.0f, 0.0f);
    float v541 = v540.x;
    float v542 = WaveReadLaneFirst(v541);
    uint v543 = asuint(v542);
    v544 = (v531 ? v533 : v543);
    uint v548 = (v544 + 600u);
    float2 _cl6 = asfloat(h_ByteAddressBuffer(v534).Load2(v548));
    float v550 = _cl6.x;
    v551 = WaveReadLaneFirst(v550);
    float v557 = _cl6.y;
    v558 = WaveReadLaneFirst(v557);
    uint v559 = (v31 + 992u);
    uint v560 = min(v559, 2147483584u);
    float4 v561 = asfloat(h_ByteAddressBuffer(v32).Load4(v560));
    float v562 = v561.x;
    v563 = WaveReadLaneFirst(v562);
    float v564 = v561.y;
    float v565 = WaveReadLaneFirst(v564);
    float v566 = v561.z;
    v567 = WaveReadLaneFirst(v566);
    uint v568 = (v31 + 2320u);
    uint v569 = min(v568, 2147483584u);
    float4 v570 = asfloat(h_ByteAddressBuffer(v32).Load4(v569));
    float v571 = v570.y;
    v572 = WaveReadLaneFirst(v571);
    float v573 = v570.z;
    v574 = WaveReadLaneFirst(v573);
    float v575 = v570.w;
    v576 = WaveReadLaneFirst(v575);
    float v577 = (0.0f - v517);
    uint v578 = asuint(v577);
    float v579 = (asfloat(0x80000000u) - v519);
    float v580 = (v579 - v558);
    float v581 = (asfloat(0x80000000u) - v517);
    float v582 = (v581 - v551);
    float v583 = (asfloat(0x80000000u) - v521);
    float v584 = (v574 + v583);
    float v585 = (v565 + v574);
    uint v586 = WaveReadLaneFirst(v578);
    float v587 = (v580 * v580);
    float v588 = (v582 * v582);
    float v589 = (v584 * v584);
    v592 = (v410 == 0.0f);
    float v594 = (v580 * v410);
    float v595 = (v585 * v585);
    float v596 = (0.0f - v521);
    uint v597 = asuint(v596);
    float v598 = (v587 + v588);
    v599 = (0.0f - v519);
    float v600 = mad(v582, v409, v594);
    uint v601 = WaveReadLaneFirst(v597);
    float v602 = (v589 + v598);
    float v603 = mad(v584, v411, v600);
    float v604 = (v603 * 2.0f);
    float v605 = (v602 - v595);
    float v610 = (v605 * v496);
    float v611 = (asfloat(0x80000000u) - v610);
    float v612 = mad(v604, v604, v611);
    bool v613 = (0.0f > v612);
    bool v614 = (v493 != 0.0f);
    v615 = (v613 ? false : v614);
    float v616 = sqrt(v612);
    float v617 = (v493 + v493);
    float v618 = (v615 ? v617 : -1.0f);
    float v619 = (1.0f / v618);
    float v620 = (v615 ? v619 : v612);
    float v621 = (asfloat(0x80000000u) - v604);
    float v622 = (v615 ? v616 : -1.0f);
    float v623 = (v621 - v622);
    float v624 = (v615 ? v623 : v580);
    float v625 = (v622 - v604);
    float v626 = (v624 * v620);
    bool v627 = (v624 == 0.0f);
    bool v628 = (v620 == 0.0f);
    bool v629 = (v627 || v628);
    v630 = (v629 ? 0.0f : v626);
    float v631 = (v615 ? v625 : -1.0f);
    float v632 = (v631 * v620);
    bool v633 = (v631 == 0.0f);
    bool v634 = (v633 || v628);
    v635 = (v634 ? 0.0f : v632);
    uint v636 = asuint(v635);
    v637 = (v615 ? v636 : 3212836864u);
    v638 = asfloat(v601);
    float v641 = (0.00100000005f * v638);
    v642 = asfloat(v586);
    float v645 = (0.00100000005f * v642);
    float v648 = (0.00100000005f * v599);
    uint v649 = (v16 + 3168u);
    uint v650 = (v649 >> 5u);
    uint v651 = (v650 << 2u);
    uint v652 = v651;
    float4 v653 = float4(asfloat(sr252.Load(v652)), 0.0f, 0.0f, 0.0f);
    float v654 = v653.x;
    float v655 = WaveReadLaneFirst(v654);
    uint v656 = asuint(v655);
    uint v657 = (v656 >> 31u);
    bool v658 = (v657 != 0u);
    uint v659 = (v658 ? HEAP_VIEW_SLOT : v656);
    uint v660 = (v656 << 4u);
    v661 = (v658 ? v660 : 0u);
    v662 = min(v659, NULL_SLOT);
    uint v665 = (v661 + 32u);
    uint v666 = min(v665, 2147483584u);
    float4 v667 = asfloat(h_ByteAddressBuffer(v662).Load4(v666));
    float v668 = v667.x;
    v669 = WaveReadLaneFirst(v668);
    float v670 = v667.y;
    float v671 = WaveReadLaneFirst(v670);
    float v672 = v667.z;
    float v673 = WaveReadLaneFirst(v672);
    float v674 = v667.w;
    float v675 = WaveReadLaneFirst(v674);
    float v676 = (v641 - v675);
    float v677 = (v645 - v671);
    float v678 = (v648 - v673);
    float v679 = (v669 + v676);
    float v680 = (v677 * v677);
    float v681 = (v678 * v678);
    float v685 = (v678 * v410);
    float v686 = (v679 * v679);
    float v687 = (v681 + v680);
    float v688 = (v669 * v669);
    float v689 = mad(v677, v409, v685);
    float v690 = (v686 + v687);
    float v691 = mad(v679, v411, v689);
    float v692 = (v691 * 2.0f);
    float v693 = (v690 - v688);
    float v697 = (v693 * v496);
    float v698 = (asfloat(0x80000000u) - v697);
    float v699 = mad(v692, v692, v698);
    bool v700 = (0.0f > v699);
    bool v701 = (v700 ? false : v614);
    float v702 = sqrt(v699);
    float v703 = (1.0f / v617);
    float v704 = (asfloat(0x80000000u) - v692);
    float v705 = (v704 - v702);
    float v706 = (v702 - v692);
    float v707 = (v706 * v703);
    bool v708 = (v706 == 0.0f);
    bool v709 = (v703 == 0.0f);
    bool v710 = (v708 || v709);
    float v711 = (v710 ? 0.0f : v707);
    float v712 = (v705 * v703);
    bool v713 = (v705 == 0.0f);
    bool v714 = (v713 || v709);
    float v715 = (v714 ? 0.0f : v712);
    float v716 = (1000.0f * v711);
    uint v717 = asuint(v716);
    v718 = (v701 ? v717 : 3296329728u);
    float v719 = (1000.0f * v715);
    uint v720 = asuint(v719);
    v721 = (v701 ? v720 : 3296329728u);
    v722 = (v701 ? v719 : -1000.0f);
    v723 = (v701 ? v716 : -1000.0f);
    bool v724 = (0.0f < v723);
    bool v725 = (!(0.0f < v722));
    v726 = (v724 ? v725 : true);
    if (v726)
    {
        uint _t3 = v718;
        uint _t4 = v721;
        v758 = _t3;
        v759 = _t4;
    }
    else
    {
        uint v731 = (v81 + 56u);
        float4 v732 = float4(asfloat(h_ByteAddressBuffer(v69).Load(v731)), 0.0f, 0.0f, 0.0f);
        float v733 = v732.x;
        float v734 = WaveReadLaneFirst(v733);
        bool v735 = (v734 < v248);
        float v742 = min(v248, v722);
        float v750 = min(v742, v723);
        uint v751 = asuint(v750);
        uint v752 = (v735 ? v751 : v718);
        uint v753 = (v735 ? 0u : v721);
        bool v754 = (!(v734 < v248));
        uint v755 = (v754 ? 1u : v753);
        uint _t5 = v752;
        uint _t6 = v755;
        v758 = _t5;
        v759 = _t6;
    }
    uint v760 = (v726 ? 1u : v759);
    bool v761 = (0u != v760);
    float v762 = (v615 ? v630 : -1.0f);
    float v763 = (v615 ? v635 : -1.0f);
    float v772 = max(v762, v763);
    uint v773 = asuint(v772);
    uint v774 = (v761 ? v773 : v758);
    bool v775 = (0.0f < v763);
    bool v776 = (0.0f < v762);
    float v777 = asfloat(v774);
    float v783 = min(v248, v777);
    uint v784 = asuint(v783);
    uint v785 = (v761 ? v784 : v637);
    bool v786 = (v775 && v761);
    bool v787 = (v776 ? v761 : v786);
    uint v788 = (v787 ? v785 : 0u);
    uint v789 = (v761 ? v788 : v758);
    uint v790 = (63u & v293);
    uint v791 = (63u & v303);
    uint v792 = (v16 + 2400u);
    uint v793 = (v792 >> 5u);
    uint v794 = (v793 << 2u);
    uint v795 = v794;
    float4 v796 = float4(asfloat(sr252.Load(v795)), 0.0f, 0.0f, 0.0f);
    float v797 = v796.x;
    float v798 = WaveReadLaneFirst(v797);
    uint v799 = asuint(v798);
    uint v800 = min(v799, NULL_SLOT);
    float4 v803 = h_Texture2DArray_float4(v800).Load(int4(int(v791), int(v790), int(0u), int(0u)));
    float v804 = v803.x;
    uint v805 = (v16 + 3200u);
    uint v806 = (v805 >> 5u);
    uint v807 = (v806 << 2u);
    uint v808 = v807;
    float4 v809 = float4(asfloat(sr252.Load(v808)), 0.0f, 0.0f, 0.0f);
    float v810 = v809.x;
    float v811 = WaveReadLaneFirst(v810);
    uint v812 = asuint(v811);
    uint v813 = (v812 >> 31u);
    bool v814 = (v813 != 0u);
    uint v815 = (v814 ? HEAP_VIEW_SLOT : v812);
    uint v816 = (v812 << 4u);
    v817 = (v814 ? v816 : 0u);
    v818 = min(v815, NULL_SLOT);
    uint v821 = min(v817, 2147483584u);
    float4 v822 = asfloat(h_ByteAddressBuffer(v818).Load4(v821));
    float v823 = v822.z;
    float v824 = WaveReadLaneFirst(v823);
    float v825 = v822.w;
    float v826 = WaveReadLaneFirst(v825);
    uint v827 = (v31 + 1200u);
    uint v828 = min(v827, 2147483584u);
    float4 v829 = asfloat(h_ByteAddressBuffer(v32).Load4(v828));
    float v830 = v829.x;
    float v831 = WaveReadLaneFirst(v830);
    uint v832 = (v31 + 2048u);
    uint v833 = min(v832, 2147483584u);
    float4 v834 = asfloat(h_ByteAddressBuffer(v32).Load4(v833));
    float v835 = v834.y;
    v836 = WaveReadLaneFirst(v835);
    float v837 = v834.z;
    float v838 = WaveReadLaneFirst(v837);
    float v840 = v834.w;
    v841 = WaveReadLaneFirst(v840);
    float v846 = (v824 * v349);
    float v851 = (v826 * v332);
    float v852 = asfloat(v789);
    v858 = min(v838, v852);
    v860 = uint(v846);
    v861 = uint(v851);
    uint v862 = uint(int(v831));
    uint v863 = (v15 + 192u);
    uint v864 = (v863 >> 5u);
    uint v865 = (v864 << 2u);
    uint v866 = v865;
    float4 v867 = float4(asfloat(sr252.Load(v866)), 0.0f, 0.0f, 0.0f);
    float v868 = v867.x;
    float v869 = WaveReadLaneFirst(v868);
    uint v870 = asuint(v869);
    uint v871 = min(v870, NULL_SLOT);
    float4 v874 = h_Texture2D_float4(v871).Load(int3(int(v860), int(v861), int(0u)));
    v875 = v874.x;
    uint v876 = WaveReadLaneFirst(v862);
    uint v877 = uint(int(v876) >> int(31u));
    uint64_t v878 = uint64_t(v876);
    uint64_t v879 = uint64_t(v877);
    uint64_t v880 = (v879 << 32ull);
    uint64_t v881 = (v878 | v880);
    uint64_t v882 = (v881 << 2ull);
    uint v883 = uint(v882);
    uint v884 = (v883 >> 2u);
    bool v885 = (v884 > 64u);
    uint v886 = (v885 ? 64u : v884);
    uint v888 = g_code[v886];
    uint v889 = WaveReadLaneFirst(v888);
    uint v890 = (v47 & 512u);
    float v891 = float(int(v889));
    v892 = ((v47 >> 9u) & 1u);
    bool v893 = (v890 == 0u);
    float v896 = (0.25f * v891);
    float v897 = (v896 + v804);
    float v898 = frac(v897);
    bool v899 = (v898 >= 1.0f);
    v900 = (v899 ? 0.99999994f : v898);
    if (v893)
    {
        uint _t7 = 4294967295u;
        uint _t8 = v892;
        v921 = _t7;
        v922 = _t8;
    }
    else
    {
        uint v902 = (v15 + 256u);
        uint v903 = (v902 >> 5u);
        uint v904 = (v903 << 2u);
        uint v905 = v904;
        float4 v906 = float4(asfloat(sr252.Load(v905)), 0.0f, 0.0f, 0.0f);
        float v907 = v906.x;
        float v908 = WaveReadLaneFirst(v907);
        uint v909 = asuint(v908);
        uint v910 = min(v909, NULL_SLOT);
        float4 v913 = h_Texture2D_float4(v910).Load(int3(int(v233), int(v232), int(0u)));
        float v914 = v913.x;
        uint v915 = asuint(v914);
        bool v916 = (4294967295u != v915);
        uint v917 = (v916 ? 1u : 0u);
        uint v918 = (v892 & v917);
        uint _t9 = v915;
        uint _t10 = v918;
        v921 = _t9;
        v922 = _t10;
    }
    v923 = asfloat(v490);
    v924 = (v923 <= v858);
    uint v925 = (v31 + 1040u);
    uint v926 = min(v925, 2147483584u);
    float4 v927 = asfloat(h_ByteAddressBuffer(v32).Load4(v926));
    float v928 = v927.z;
    v929 = WaveReadLaneFirst(v928);
    float v930 = v927.w;
    v931 = WaveReadLaneFirst(v930);
    v932 = (v929 < 1.0f);
    bool v933 = (!(v923 <= v858));
    bool v934 = (v932 ? v933 : true);
    uint _t11;
    if (v934) {
        _t11 = 8691u;
    } else {
        _t11 = 935u;
    }
    if (_t11 == 935u)
    {
        float v936 = rsqrt(v493);
        float v937 = (v936 * v410);
        bool v938 = (v936 == 0.0f);
        bool v939 = (v938 || v592);
        v940 = (v939 ? 0.0f : v937);
        float v941 = (v936 * v409);
        bool v942 = (v409 == 0.0f);
        bool v943 = (v938 || v942);
        v944 = (v943 ? 0.0f : v941);
        float v945 = (v936 * v411);
        bool v946 = (v411 == 0.0f);
        bool v947 = (v938 || v946);
        v948 = (v947 ? 0.0f : v945);
        uint v949 = (v31 + 1168u);
        uint v950 = min(v949, 2147483584u);
        float4 v951 = asfloat(h_ByteAddressBuffer(v32).Load4(v950));
        float v952 = v951.x;
        v953 = WaveReadLaneFirst(v952);
        float v954 = v951.y;
        v955 = WaveReadLaneFirst(v954);
        float v956 = v951.z;
        v957 = WaveReadLaneFirst(v956);
        uint v958 = (v31 + 2016u);
        uint v959 = min(v958, 2147483584u);
        float4 v960 = asfloat(h_ByteAddressBuffer(v32).Load4(v959));
        float v961 = v960.x;
        v962 = WaveReadLaneFirst(v961);
        float v963 = v960.y;
        v964 = WaveReadLaneFirst(v963);
        float v965 = v960.z;
        v966 = WaveReadLaneFirst(v965);
        float v967 = v960.w;
        float v968 = WaveReadLaneFirst(v967);
        uint v969 = (v16 + 1728u);
        uint v970 = (v969 >> 5u);
        uint v971 = (v970 << 2u);
        uint v972 = v971;
        float4 v973 = float4(asfloat(sr252.Load(v972)), 0.0f, 0.0f, 0.0f);
        float v974 = v973.x;
        float v975 = WaveReadLaneFirst(v974);
        uint v976 = asuint(v975);
        uint v977 = min(v976, NULL_SLOT);
        float4 v980 = h_Texture2D_float4(v977).Load(int3(int(v860), int(v861), int(0u)));
        float v981 = v980.y;
        uint v983 = (v31 + 2560u);
        uint v984 = min(v983, 2147483584u);
        float4 v985 = asfloat(h_ByteAddressBuffer(v32).Load4(v984));
        float v986 = v985.x;
        float v987 = WaveReadLaneFirst(v986);
        float v988 = v985.y;
        float v989 = WaveReadLaneFirst(v988);
        float v990 = v985.z;
        v991 = WaveReadLaneFirst(v990);
        float v992 = v985.w;
        v993 = WaveReadLaneFirst(v992);
        uint v994 = (v31 + 1136u);
        uint v995 = min(v994, 2147483584u);
        float4 v996 = asfloat(h_ByteAddressBuffer(v32).Load4(v995));
        float v997 = v996.x;
        float v998 = WaveReadLaneFirst(v997);
        float v999 = v996.y;
        float v1000 = WaveReadLaneFirst(v999);
        uint v1001 = (v31 + 2848u);
        uint v1002 = min(v1001, 2147483584u);
        float4 v1003 = asfloat(h_ByteAddressBuffer(v32).Load4(v1002));
        float v1004 = v1003.x;
        v1005 = WaveReadLaneFirst(v1004);
        float v1006 = v1003.y;
        v1007 = WaveReadLaneFirst(v1006);
        uint v1008 = (v31 + 2448u);
        uint v1009 = min(v1008, 2147483584u);
        float4 v1010 = asfloat(h_ByteAddressBuffer(v32).Load4(v1009));
        float v1011 = v1010.x;
        v1012 = WaveReadLaneFirst(v1011);
        float v1013 = v1010.y;
        v1014 = WaveReadLaneFirst(v1013);
        float v1015 = v1010.z;
        v1016 = WaveReadLaneFirst(v1015);
        uint v1017 = (v661 + 96u);
        uint v1018 = min(v1017, 2147483584u);
        float4 v1019 = asfloat(h_ByteAddressBuffer(v662).Load4(v1018));
        float v1020 = v1019.w;
        float v1021 = WaveReadLaneFirst(v1020);
        float v1022 = (v955 * v940);
        v1023 = (v955 == 0.0f);
        v1024 = (v940 == 0.0f);
        bool v1025 = (v1023 || v1024);
        float v1026 = (v1025 ? 0.0f : v1022);
        float v1027 = (3.91029f + v968);
        float v1028 = (-1.67154002f + v968);
        float v1029 = (5.52825022f + v968);
        float v1030 = (-0.641583025f + v968);
        float v1031 = mad(v953, v944, v1026);
        float v1032 = (1.0f / v1027);
        float v1033 = (v987 * v987);
        float v1034 = mad(v957, v948, v1031);
        float v1035 = (1.0f / v1028);
        float v1036 = (v1021 * v1021);
        float v1037 = (1.0f - v1033);
        float v1038 = (1.0f + v1033);
        float v1039 = max(v1034, -1.0f);
        float v1040 = min(v1039, 1.0f);
        float v1041 = (3.18372488f * v1032);
        bool v1042 = (v1032 == 0.0f);
        float v1043 = (v1042 ? 0.0f : v1041);
        float v1044 = (1.0f / v1029);
        float v1045 = (2.0f + v1036);
        float v1046 = (1.0f - v1036);
        float v1047 = abs(v1040);
        float v1048 = mad(v1047, -0.0187292993f, 0.0742610022f);
        float v1049 = (1.0f - v1047);
        bool v1050 = (!(v1047 >= 0.0f));
        bool v1051 = (0.0f < v1040);
        float v1052 = (-0.618820965f - v1043);
        float v1053 = mad(v1047, v1048, -0.212114394f);
        float v1054 = sqrt(v1049);
        float v1055 = (-0.142908603f * v1035);
        bool v1056 = (v1035 == 0.0f);
        float v1057 = (v1056 ? 0.0f : v1055);
        bool v1058 = (v932 && v924);
        bool v1059 = (v1051 && v1058);
        float v1060 = (11.964097f * v1044);
        bool v1061 = (v1044 == 0.0f);
        float v1062 = (v1061 ? 0.0f : v1060);
        float v1063 = mad(v1047, v1053, 1.57072878f);
        float v1064 = exp2(v1052);
        float v1065 = (v1040 + v1040);
        float v1068 = (0.119366206f * v1046);
        float v1069 = (5.22961092f - v1062);
        float v1070 = (1.0f + v1036);
        float v1071 = (v1054 * v1063);
        float v1072 = (asfloat(0x80000000u) - v1054);
        float v1073 = mad(v1072, v1063, 3.14159274f);
        float v1074 = exp2(v1057);
        v1075 = (asfloat(0x80000000u) - v1065);
        float v1076 = mad(v987, v1075, v1038);
        float v1077 = mad(v1021, v1075, v1070);
        float v1078 = (v1064 * v1064);
        bool v1079 = (v1050 && v1058);
        float v1080 = (1.0f / v1030);
        uint v1081 = (v817 + 16u);
        uint v1082 = min(v1081, 2147483584u);
        float4 v1083 = asfloat(h_ByteAddressBuffer(v818).Load4(v1082));
        float v1084 = v1083.x;
        v1085 = WaveReadLaneFirst(v1084);
        float v1086 = v1083.y;
        float v1087 = WaveReadLaneFirst(v1086);
        float v1089 = (1.0f + v1078);
        float v1090 = (v1079 ? v1073 : v1071);
        float v1091 = (2.86478901f * v1090);
        bool v1092 = (v1090 == 0.0f);
        float v1093 = (v1092 ? 0.0f : v1091);
        float v1094 = saturate(v1093);
        float v1095 = (v1074 * v1074);
        float v1096 = (1.0f / v1045);
        float v1097 = mad(v1040, v1040, 1.0f);
        float v1098 = mad(v1075, v1064, v1089);
        uint v1099 = (v16 + 1088u);
        uint v1100 = (v1099 >> 5u);
        uint v1101 = (v1100 << 2u);
        uint v1102 = v1101;
        float4 v1103 = float4(asfloat(sr252.Load(v1102)), 0.0f, 0.0f, 0.0f);
        float v1104 = v1103.x;
        float v1105 = WaveReadLaneFirst(v1104);
        uint v1106 = asuint(v1105);
        v1107 = min(v1106, NULL_SLOT);
        float v1112 = (v1059 ? 0.4375f : 0.5625f);
        float4 v1113 = h_Texture2D_float4(v1107).SampleLevel(s0, float2(v1112, v1094), 0.0f);
        float v1114 = v1113.x;
        float v1115 = v1113.y;
        float v1116 = v1113.z;
        float v1117 = (1.0f + v1095);
        float v1118 = (0.864296913f * v1080);
        bool v1119 = (v1080 == 0.0f);
        float v1120 = (v1119 ? 0.0f : v1118);
        float v1121 = log2(v1076);
        v1124 = (0.0596831031f * v1097);
        float v1125 = mad(v1075, v1074, v1117);
        float v1130 = (v1068 * v1096);
        float v1131 = log2(v1098);
        float v1132 = (v1078 + v1078);
        float v1133 = (-0.960673332f - v1120);
        float v1134 = (v1040 * v1040);
        float v1138 = (v1130 * v1097);
        float v1139 = exp2(v1069);
        float v1140 = (1.5f * v1121);
        bool v1141 = (v1121 == 0.0f);
        float v1142 = (v1141 ? 0.0f : v1140);
        float v1143 = (1.0f + v1132);
        float v1144 = (1.0f - v1078);
        bool v1145 = (!(asfloat(0x80000000u) >= v1040));
        float v1146 = log2(v1125);
        float v1147 = (1.5f * v1131);
        bool v1148 = (v1131 == 0.0f);
        float v1149 = (v1148 ? 0.0f : v1147);
        float v1150 = (0.0795774683f * v1144);
        bool v1151 = (v1144 == 0.0f);
        float v1152 = (v1151 ? 0.0f : v1150);
        bool v1153 = (v1145 && v1058);
        float v1154 = exp2(v1133);
        float v1155 = (0.333333343f * v1139);
        bool v1156 = (v1139 == 0.0f);
        float v1157 = (v1156 ? 0.0f : v1155);
        float v1158 = mad(v1134, v1139, 1.0f);
        float v1159 = (v1153 ? v1073 : v1071);
        float v1160 = (-0.52359879f + v1159);
        float v1161 = log2(v1077);
        float v1162 = (v1143 * v1157);
        bool v1163 = (v1143 == 0.0f);
        bool v1164 = (v1157 == 0.0f);
        bool v1165 = (v1163 || v1164);
        float v1166 = (v1165 ? 0.0f : v1162);
        float v1167 = (1.5f * v1146);
        bool v1168 = (v1146 == 0.0f);
        float v1169 = (v1168 ? 0.0f : v1167);
        float v1170 = exp2(v1149);
        float v1171 = (1.0f - v1095);
        float v1172 = (1.0f + v1166);
        float v1173 = exp2(v1142);
        float v1174 = (1.5f * v1161);
        bool v1175 = (v1161 == 0.0f);
        float v1176 = (v1175 ? 0.0f : v1174);
        float v1177 = (0.0795774683f * v1171);
        bool v1178 = (v1171 == 0.0f);
        float v1179 = (v1178 ? 0.0f : v1177);
        float v1180 = exp2(v1169);
        float v1181 = (1.0f / v1173);
        float v1182 = (1.0f / v1170);
        float v1183 = exp2(v1176);
        float v1184 = (v1037 * v1181);
        bool v1185 = (v1037 == 0.0f);
        bool v1186 = (v1181 == 0.0f);
        bool v1187 = (v1185 || v1186);
        float v1188 = (v1187 ? 0.0f : v1184);
        float v1189 = (1.0f / v1180);
        float v1190 = (1.0f / v1172);
        float v1191 = (v1152 * v1182);
        bool v1192 = (v1152 == 0.0f);
        bool v1193 = (v1182 == 0.0f);
        bool v1194 = (v1192 || v1193);
        float v1195 = (v1194 ? 0.0f : v1191);
        float v1196 = (1.0f / v1183);
        float v1197 = (v1195 * v1158);
        bool v1198 = (v1195 == 0.0f);
        bool v1199 = (v1158 == 0.0f);
        bool v1200 = (v1198 || v1199);
        float v1201 = (v1200 ? 0.0f : v1197);
        float v1202 = (v1179 * v1189);
        bool v1203 = (v1179 == 0.0f);
        bool v1204 = (v1189 == 0.0f);
        bool v1205 = (v1203 || v1204);
        float v1206 = (v1205 ? 0.0f : v1202);
        float v1207 = (0.0795774683f * v1188);
        bool v1208 = (v1188 == 0.0f);
        float v1209 = (v1208 ? 0.0f : v1207);
        float v1210 = (asfloat(0x80000000u) - v1206);
        float v1211 = mad(v1201, v1190, v1210);
        float v1212 = (v989 * v1209);
        bool v1213 = (v989 == 0.0f);
        bool v1214 = (v1209 == 0.0f);
        bool v1215 = (v1213 || v1214);
        v1216 = (v1215 ? 0.0f : v1212);
        float v1217 = (1.9098593f * v1160);
        bool v1218 = (v1160 == 0.0f);
        float v1219 = (v1218 ? 0.0f : v1217);
        v1220 = saturate(v1219);
        v1221 = mad(v1154, v1211, v1206);
        float v1235 = max(min(v981, v109), min(max(v981, v109), v1087));
        float v1236 = (v1235 - v1085);
        float v1237 = (v1138 * v1196);
        bool v1238 = (v1138 == 0.0f);
        bool v1239 = (v1196 == 0.0f);
        bool v1240 = (v1238 || v1239);
        v1241 = (v1240 ? 0.0f : v1237);
        v1242 = (1.0f / v1236);
        float v1243 = (v1059 ? v998 : v1000);
        v1248 = (v1243 * v1114);
        v1252 = (v1243 * v1115);
        v1256 = (v1243 * v1116);
        uint _t12 = 0u;
        uint _t13 = 0u;
        uint _t14 = 0u;
        float _t15 = 0.0f;
        float _t16 = 0.0f;
        float _t17 = 0.0f;
        uint _t18 = v490;
        float _t19 = 0.0f;
        float _t20 = 0.0f;
        float _t21 = 0.0f;
        float _t22 = 0.0f;
        float _t23 = 0.0f;
        float _t24 = 0.0f;
        uint _t25 = v490;
        uint _t26 = 0u;
        float _t27 = 0.0f;
        float _t28 = 0.0f;
        float _t29 = 0.0f;
        uint _t30 = 1065353216u;
        uint _t31 = 1065353216u;
        uint _t32 = 1065353216u;
        float _t33 = 0.0f;
        float _t34 = 0.0f;
        float _t35 = 1.0f;
        float _t36 = 1.0f;
        float _t37 = 1.0f;
        float _t38 = v572;
        float _t39 = 0.100000001f;
        uint _t40 = 0u;
        float _t41 = 0.0f;
        float _t42 = 0.0f;
        v1258 = _t12;
        v1259 = _t13;
        v1260 = _t14;
        v1261 = _t15;
        v1262 = _t16;
        v1263 = _t17;
        v1264 = _t18;
        v1265 = _t19;
        v1266 = _t20;
        v1267 = _t21;
        v1268 = _t22;
        v1269 = _t23;
        v1270 = _t24;
        v1271 = _t25;
        v1272 = _t26;
        v1273 = _t27;
        v1274 = _t28;
        v1275 = _t29;
        v1276 = _t30;
        v1277 = _t31;
        v1278 = _t32;
        v1279 = _t33;
        v1280 = _t34;
        v1281 = _t35;
        v1282 = _t36;
        v1283 = _t37;
        v1284 = _t38;
        v1285 = _t39;
        v1286 = _t40;
        v1287 = _t41;
        v1288 = _t42;
        _t11 = 1257u;
    }
    if (_t11 == 1257u)
    {
        uint _t43 = 0u;
        for (;;)
        {
            v1289 = asfloat(v1264);
            float v1290 = (v858 - v1289);
            float v1291 = max(0.00999999978f, v1290);
            v1292 = min(v1285, v1291);
            v1293 = mad(v1292, v900, v1289);
            v1300 = min(v1293, v858);
            v1301 = mad(v1300, v410, v599);
            v1302 = mad(v1300, v409, v642);
            v1303 = mad(v1300, v411, v638);
            float v1304 = (0.00100000005f * v1301);
            v1305 = (v1301 == 0.0f);
            v1306 = (v1305 ? 0.0f : v1304);
            float v1307 = (0.00100000005f * v1302);
            v1308 = (v1302 == 0.0f);
            v1309 = (v1308 ? 0.0f : v1307);
            float v1310 = (v574 + v1303);
            v1311 = mad(0.00100000005f, v1303, v669);
            float v1312 = (v1301 - v558);
            float v1313 = (v1302 - v551);
            float v1314 = (v1312 * v1312);
            float v1315 = mad(v1313, v1313, v1314);
            float v1316 = (v1306 * v1306);
            float v1317 = mad(v1310, v1310, v1315);
            float v1318 = mad(v1309, v1309, v1316);
            float v1319 = (0.0500000007f + v669);
            v1320 = sqrt(v1317);
            float v1321 = mad(v1311, v1311, v1318);
            v1322 = sqrt(v1321);
            v1323 = (v1320 - v574);
            float v1324 = (v1323 - v563);
            float v1325 = (v1324 * v567);
            bool v1326 = (v1324 == 0.0f);
            v1327 = (v567 == 0.0f);
            bool v1328 = (v1326 || v1327);
            float v1329 = (v1328 ? 0.0f : v1325);
            v1330 = saturate(v1329);
            bool v1331 = (v1319 >= v1322);
            if (v1331) {
                _t43 = 1333u;
            } else {
                _t43 = 1332u;
            }
            if (_t43 == 1332u)
            {
                float _t44 = v1311;
                float _t45 = v1309;
                float _t46 = v1306;
                v1383 = _t44;
                v1384 = _t45;
                v1385 = _t46;
                _t43 = 1382u;
            }
            if (_t43 == 1333u)
            {
                float v1334 = (v1322 - v669);
                uint v1335 = asuint(v1334);
                float v1336 = (1.0f / v1322);
                float v1337 = (v1306 * v1336);
                bool v1338 = (v1306 == 0.0f);
                bool v1339 = (v1336 == 0.0f);
                bool v1340 = (v1338 || v1339);
                float v1341 = (v1340 ? 0.0f : v1337);
                uint v1342 = (v661 + 80u);
                uint v1343 = min(v1342, 2147483584u);
                float4 v1344 = asfloat(h_ByteAddressBuffer(v662).Load4(v1343));
                float v1345 = v1344.x;
                float v1346 = WaveReadLaneFirst(v1345);
                float v1347 = (v1346 - v669);
                uint v1348 = asuint(v1347);
                float v1349 = min(v1334, 0.0500000007f);
                float v1350 = max(v1334, 0.0500000007f);
                float v1351 = min(v1350, v1347);
                float v1352 = max(v1349, v1351);
                float v1353 = min(v1349, v1347);
                uint v1354 = (v1335 & 2147483647u);
                bool v1355 = (v1354 > 2139095040u);
                uint v1356 = (v1348 & 2147483647u);
                bool v1357 = (v1356 > 2139095040u);
                bool v1358 = (v1355 || v1357);
                float v1359 = (v1358 ? v1353 : v1352);
                float v1360 = (v1309 * v1336);
                bool v1361 = (v1309 == 0.0f);
                bool v1362 = (v1361 || v1339);
                float v1363 = (v1362 ? 0.0f : v1360);
                float v1364 = (v1311 * v1336);
                bool v1365 = (v1311 == 0.0f);
                bool v1366 = (v1365 || v1339);
                float v1367 = (v1366 ? 0.0f : v1364);
                float v1368 = (v669 + v1359);
                float v1369 = (v1368 * v1363);
                bool v1370 = (v1368 == 0.0f);
                bool v1371 = (v1363 == 0.0f);
                bool v1372 = (v1370 || v1371);
                float v1373 = (v1372 ? 0.0f : v1369);
                float v1374 = (v1368 * v1341);
                bool v1375 = (v1341 == 0.0f);
                bool v1376 = (v1370 || v1375);
                float v1377 = (v1376 ? 0.0f : v1374);
                float v1378 = (v1368 * v1367);
                bool v1379 = (v1367 == 0.0f);
                bool v1380 = (v1370 || v1379);
                float v1381 = (v1380 ? 0.0f : v1378);
                float _t47 = v1381;
                float _t48 = v1373;
                float _t49 = v1377;
                v1383 = _t47;
                v1384 = _t48;
                v1385 = _t49;
                _t43 = 1382u;
            }
            if (_t43 == 1382u)
            {
                float v1386 = (v841 * v1300);
                bool v1387 = (v841 == 0.0f);
                bool v1388 = (v1300 == 0.0f);
                bool v1389 = (v1387 || v1388);
                float v1390 = (v1389 ? 0.0f : v1386);
                float v1391 = sqrt(v1390);
                float v1392 = (v955 * v1385);
                bool v1393 = (v1385 == 0.0f);
                bool v1394 = (v1023 || v1393);
                float v1395 = (v1394 ? 0.0f : v1392);
                float v1396 = mad(v953, v1384, v1395);
                float v1403 = WaveReadLaneFirst(asfloat(h_t252_18));
                uint v1404 = asuint(v1403);
                uint v1405 = min(v1404, NULL_SLOT);
                float4 v1410 = h_Texture3D_float4(v1405).SampleLevel(s1, float3(v349, v332, v1391), 0.0f);
                float v1411 = v1410.x;
                float v1412 = v1410.y;
                float v1413 = v1410.z;
                float v1420 = WaveReadLaneFirst(asfloat(h_t252_4));
                uint v1421 = asuint(v1420);
                uint v1422 = min(v1421, NULL_SLOT);
                float4 v1425 = h_Texture3D_float4(v1422).SampleLevel(s1, float3(v349, v332, v1391), 0.0f);
                float v1426 = v1425.x;
                float v1427 = v1425.y;
                float v1428 = v1425.z;
                float v1429 = mad(v957, v1383, v1396);
                float v1436 = WaveReadLaneFirst(asfloat(h_t252_16));
                uint v1437 = asuint(v1436);
                uint v1438 = min(v1437, NULL_SLOT);
                float4 v1441 = h_Texture3D_float4(v1438).SampleLevel(s1, float3(v349, v332, v1391), 0.0f);
                float v1442 = v1441.x;
                float v1443 = v1441.y;
                float v1444 = v1441.z;
                float v1451 = WaveReadLaneFirst(asfloat(h_t252_21));
                uint v1452 = asuint(v1451);
                uint v1453 = min(v1452, NULL_SLOT);
                float4 v1456 = h_Texture3D_float4(v1453).SampleLevel(s1, float3(v349, v332, v1391), 0.0f);
                float v1457 = v1456.x;
                float v1458 = v1456.y;
                float v1459 = v1456.z;
                float v1466 = WaveReadLaneFirst(asfloat(h_t252_17));
                uint v1467 = asuint(v1466);
                uint v1468 = min(v1467, NULL_SLOT);
                float4 v1471 = h_Texture3D_float4(v1468).SampleLevel(s1, float3(v349, v332, v1391), 0.0f);
                float v1472 = v1471.x;
                float v1473 = v1471.y;
                float v1474 = v1471.z;
                float v1475 = (asfloat(0x80000000u) - v1429);
                float v1476 = mad(v1475, v955, v1385);
                float v1477 = mad(v1475, v953, v1384);
                float v1478 = mad(v1475, v957, v1383);
                bool v1479 = (0.0f < v1429);
                float v1480 = (v1476 * v1476);
                float v1481 = mad(v1477, v1477, v1480);
                float v1482 = mad(v1478, v1478, v1481);
                float v1483 = (1.0f - v669);
                uint v1484 = (v661 + 176u);
                uint v1485 = min(v1484, 2147483584u);
                float4 v1486 = asfloat(h_ByteAddressBuffer(v662).Load4(v1485));
                float v1487 = v1486.y;
                float v1488 = WaveReadLaneFirst(v1487);
                float v1489 = v1486.z;
                float v1490 = WaveReadLaneFirst(v1489);
                float v1491 = v1486.w;
                float v1492 = WaveReadLaneFirst(v1491);
                uint v1493 = (v661 + 192u);
                uint v1494 = min(v1493, 2147483584u);
                float4 v1495 = asfloat(h_ByteAddressBuffer(v662).Load4(v1494));
                float v1496 = v1495.x;
                float v1497 = WaveReadLaneFirst(v1496);
                uint v1498 = (v661 + 224u);
                uint v1499 = min(v1498, 2147483584u);
                float4 v1500 = asfloat(h_ByteAddressBuffer(v662).Load4(v1499));
                float v1501 = v1500.x;
                float v1502 = WaveReadLaneFirst(v1501);
                float v1503 = v1500.y;
                float v1504 = WaveReadLaneFirst(v1503);
                float v1505 = v1500.z;
                float v1506 = WaveReadLaneFirst(v1505);
                float v1507 = sqrt(v1482);
                float v1509 = (v1483 + v1507);
                float v1510 = saturate(v1509);
                float v1512 = (v1479 ? 1.0f : 0.0f);
                float v1519 = max(v1512, v1510);
                float v1520 = (v1502 * v1300);
                bool v1521 = (v1502 == 0.0f);
                bool v1522 = (v1521 || v1388);
                float v1523 = (v1522 ? 0.0f : v1520);
                float v1524 = saturate(v1523);
                float v1525 = (v1490 - v1524);
                float v1530 = (v1492 * v1525);
                float v1535 = (v1411 * v1124);
                float v1539 = (v1412 * v1124);
                float v1543 = (v1413 * v1124);
                float v1544 = (v1426 * v1241);
                bool v1545 = (v1426 == 0.0f);
                bool v1546 = (v1241 == 0.0f);
                bool v1547 = (v1545 || v1546);
                float v1548 = (v1547 ? 0.0f : v1544);
                float v1549 = (v1427 * v1241);
                bool v1550 = (v1427 == 0.0f);
                bool v1551 = (v1550 || v1546);
                float v1552 = (v1551 ? 0.0f : v1549);
                float v1553 = (v1428 * v1241);
                bool v1554 = (v1428 == 0.0f);
                bool v1555 = (v1554 || v1546);
                float v1556 = (v1555 ? 0.0f : v1553);
                bool v1557 = (v1490 > v1524);
                float v1558 = (v1530 + v1524);
                float v1559 = (v1557 ? v1558 : v1530);
                float v1564 = (v1490 * v1524);
                float v1565 = (v1557 ? v1564 : v1524);
                float v1566 = (1.0f / v1559);
                float v1567 = (v1557 ? v1566 : v1530);
                float v1568 = (v1565 * v1567);
                bool v1569 = (v1565 == 0.0f);
                bool v1570 = (v1567 == 0.0f);
                bool v1571 = (v1569 || v1570);
                float v1572 = (v1571 ? 0.0f : v1568);
                float v1573 = (v1557 ? v1572 : v1524);
                bool v1574 = (!(v1490 > v1524));
                float v1575 = (1.00000095f - v1573);
                uint v1576 = asuint(v1575);
                uint v1577 = (v1574 ? v1576 : v1286);
                float v1578 = (1.0f - v1490);
                float v1579 = (v1574 ? v1578 : v1287);
                float v1580 = (-1.0f + v1573);
                float v1581 = (v1574 ? v1580 : v1573);
                float v1582 = asfloat(v1577);
                float v1583 = (v1582 - v1567);
                float v1584 = (v1574 ? v1583 : v1567);
                float v1585 = (v1579 * v1581);
                bool v1586 = (v1579 == 0.0f);
                bool v1587 = (v1581 == 0.0f);
                bool v1588 = (v1586 || v1587);
                float v1589 = (v1588 ? 0.0f : v1585);
                float v1590 = (v1574 ? v1589 : v1573);
                float v1591 = (1.0f / v1584);
                float v1592 = (v1574 ? v1591 : v1567);
                float v1593 = mad(v1590, v1592, 1.0f);
                float v1594 = (v1574 ? v1593 : v1573);
                float v1595 = (v1548 + v1535);
                float v1596 = (v1556 + v1543);
                float v1597 = (v1552 + v1539);
                float v1598 = saturate(v1594);
                float v1599 = (v1488 + -1.0f);
                float v1600 = mad(v1320, v1504, v1506);
                float v1601 = saturate(v1600);
                float v1602 = mad(v1595, v1519, v1472);
                float v1603 = mad(v1597, v1519, v1473);
                float v1604 = mad(v1596, v1519, v1474);
                float v1605 = mad(v1599, v1598, 1.0f);
                bool v1606 = (v1005 > v1330);
                float v1609 = (9.99999975e-05f * v1605);
                float v1610 = v1495.y;
                float v1611 = WaveReadLaneFirst(v1610);
                uint v1612 = (v31 + 2592u);
                uint v1613 = min(v1612, 2147483584u);
                float4 v1614 = asfloat(h_ByteAddressBuffer(v32).Load4(v1613));
                float v1615 = v1614.x;
                float v1616 = WaveReadLaneFirst(v1615);
                float v1617 = v1614.y;
                float v1618 = WaveReadLaneFirst(v1617);
                float v1619 = v1614.z;
                float v1620 = WaveReadLaneFirst(v1619);
                float v1621 = v1614.w;
                v1622 = WaveReadLaneFirst(v1621);
                uint v1623 = (v31 + 1152u);
                uint v1624 = min(v1623, 2147483584u);
                float4 v1625 = asfloat(h_ByteAddressBuffer(v32).Load4(v1624));
                float v1626 = v1625.x;
                float v1627 = WaveReadLaneFirst(v1626);
                float v1628 = v1625.y;
                v1629 = WaveReadLaneFirst(v1628);
                float v1630 = (v1611 - v1497);
                float v1631 = (v1616 * v1602);
                bool v1632 = (v1616 == 0.0f);
                bool v1633 = (v1602 == 0.0f);
                bool v1634 = (v1632 || v1633);
                float v1635 = (v1634 ? 0.0f : v1631);
                float v1636 = (v1618 * v1603);
                bool v1637 = (v1618 == 0.0f);
                bool v1638 = (v1603 == 0.0f);
                bool v1639 = (v1637 || v1638);
                float v1640 = (v1639 ? 0.0f : v1636);
                float v1641 = (v1620 * v1604);
                bool v1642 = (v1620 == 0.0f);
                bool v1643 = (v1604 == 0.0f);
                bool v1644 = (v1642 || v1643);
                float v1645 = (v1644 ? 0.0f : v1641);
                float v1646 = mad(v1630, v1601, v1497);
                float v1651 = (v1609 * v1646);
                bool v1653 = (v1651 == 0.0f);
                v1656 = (v1651 * v1442);
                v1661 = (v1651 * v1443);
                v1666 = (v1651 * v1444);
                v1671 = (v1651 * v1457);
                v1675 = (v1651 * v1458);
                v1679 = (v1651 * v1459);
                float v1680 = (v1645 * v1651);
                bool v1681 = (v1645 == 0.0f);
                bool v1682 = (v1681 || v1653);
                v1683 = (v1682 ? 0.0f : v1680);
                float v1690 = max(v1656, v1661);
                v1698 = max(v1690, v1666);
                float v1699 = (v1635 * v1651);
                bool v1700 = (v1635 == 0.0f);
                bool v1701 = (v1700 || v1653);
                v1702 = (v1701 ? 0.0f : v1699);
                float v1703 = (v1640 * v1651);
                bool v1704 = (v1640 == 0.0f);
                bool v1705 = (v1704 || v1653);
                v1706 = (v1705 ? 0.0f : v1703);
                v1711 = (v1627 * v1698);
                bool v1712 = (!(0.0f < v1330));
                bool v1713 = (v1606 ? v1712 : true);
                if (v1713) {
                    _t43 = 2655u;
                } else {
                    _t43 = 1714u;
                }
            }
            if (_t43 == 1714u)
            {
                uint v1715 = (v31 + 1008u);
                uint v1716 = min(v1715, 2147483584u);
                float4 v1717 = asfloat(h_ByteAddressBuffer(v32).Load4(v1716));
                float v1718 = v1717.x;
                float v1719 = WaveReadLaneFirst(v1718);
                float v1720 = mad(v1719, v1302, 0.5f);
                float v1721 = mad(v1719, v1301, 0.5f);
                float v1728 = WaveReadLaneFirst(asfloat(h_t252_27));
                uint v1729 = asuint(v1728);
                uint v1730 = min(v1729, NULL_SLOT);
                float4 v1735 = h_Texture3D_float4(v1730).SampleLevel(s2, float3(v1720, v1721, v1330), 0.0f);
                v1736 = v1735.x;
                v1737 = v1735.y;
                v1738 = v1735.z;
                v1739 = v1735.w;
                v1740 = (0.0f < v1737);
                v1741 = (0.0f < v1736);
                v1742 = (0.0f < v1738);
                v1743 = (0.0f < v1739);
                bool v1744 = (!(0.0f < v1737));
                bool v1745 = (v1741 ? false : v1744);
                bool v1746 = (v1742 ? false : v1745);
                bool v1747 = (v1743 ? false : v1746);
                if (v1747) {
                    _t43 = 2534u;
                } else {
                    _t43 = 1748u;
                }
            }
            if (_t43 == 1748u)
            {
                float v1749 = (v519 + v1301);
                float v1750 = (v517 + v1302);
                float v1751 = (v521 + v1303);
                float v1752 = (v1749 * v1749);
                float v1753 = mad(v1750, v1750, v1752);
                float v1754 = mad(v1751, v1751, v1753);
                uint v1755 = (v31 + 2624u);
                uint v1756 = min(v1755, 2147483584u);
                float4 v1757 = asfloat(h_ByteAddressBuffer(v32).Load4(v1756));
                float v1758 = v1757.x;
                float v1759 = WaveReadLaneFirst(v1758);
                float v1760 = v1757.y;
                float v1761 = WaveReadLaneFirst(v1760);
                float v1762 = v1757.z;
                v1763 = WaveReadLaneFirst(v1762);
                v1764 = sqrt(v1754);
                float v1767 = (32.0f * v1330);
                float v1768 = saturate(v1767);
                v1773 = (v1768 * v1736);
                v1777 = (v1768 * v1737);
                v1781 = (v1768 * v1738);
                v1785 = (v1768 * v1739);
                float v1786 = mad(v1764, v1759, v1761);
                v1787 = saturate(v1786);
                v1788 = (0.0f < v1787);
                bool v1789 = (!(0.0f < v1787));
                if (v1789) {
                    _t43 = 1854u;
                } else {
                    _t43 = 1790u;
                }
            }
            if (_t43 == 1790u)
            {
                float v1791 = mad(v1763, v1302, v962);
                float v1792 = mad(v1763, v1301, v964);
                float v1793 = mad(v1763, v1303, v966);
                float v1794 = (v1781 + v1785);
                float v1801 = WaveReadLaneFirst(asfloat(h_t252_25));
                uint v1802 = asuint(v1801);
                uint v1803 = min(v1802, NULL_SLOT);
                float4 v1808 = h_Texture3D_float4(v1803).SampleLevel(s3, float3(v1791, v1792, v1793), 0.0f);
                float v1809 = v1808.x;
                float v1810 = v1808.y;
                float v1811 = (v1773 + v1777);
                float v1812 = (v1811 + v1794);
                float v1813 = (1.0f / v1812);
                uint v1814 = (v31 + 2608u);
                uint v1815 = min(v1814, 2147483584u);
                float4 v1816 = asfloat(h_ByteAddressBuffer(v32).Load4(v1815));
                float v1817 = v1816.x;
                float v1818 = WaveReadLaneFirst(v1817);
                float v1819 = v1816.y;
                float v1820 = WaveReadLaneFirst(v1819);
                float v1821 = v1816.z;
                float v1822 = WaveReadLaneFirst(v1821);
                float v1823 = v1816.w;
                float v1824 = WaveReadLaneFirst(v1823);
                float v1829 = (v1820 * v1777);
                float v1830 = mad(v1818, v1773, v1829);
                float v1831 = mad(v1824, v1785, v1830);
                float v1832 = mad(v1822, v1781, v1831);
                float v1833 = (v1832 * v1813);
                bool v1834 = (v1832 == 0.0f);
                bool v1835 = (v1813 == 0.0f);
                bool v1836 = (v1834 || v1835);
                float v1837 = (v1836 ? 0.0f : v1833);
                float v1838 = (v1837 * v1787);
                bool v1839 = (v1837 == 0.0f);
                bool v1840 = (v1787 == 0.0f);
                bool v1841 = (v1839 || v1840);
                float v1842 = (v1841 ? 0.0f : v1838);
                float v1843 = (-0.5f + v1809);
                float v1844 = (-0.5f + v1810);
                float v1845 = (v1843 * v1842);
                bool v1846 = (v1843 == 0.0f);
                bool v1847 = (v1842 == 0.0f);
                bool v1848 = (v1846 || v1847);
                float v1849 = (v1848 ? 0.0f : v1845);
                float v1850 = (v1844 * v1842);
                bool v1851 = (v1844 == 0.0f);
                bool v1852 = (v1851 || v1847);
                float v1853 = (v1852 ? 0.0f : v1850);
                float _t50 = v1853;
                float _t51 = v1849;
                v1856 = _t50;
                v1857 = _t51;
                _t43 = 1855u;
            }
            if (_t43 == 1854u)
            {
                float _t52 = 0.0f;
                float _t53 = 0.0f;
                v1856 = _t52;
                v1857 = _t53;
                _t43 = 1855u;
            }
            if (_t43 == 1855u)
            {
                bool v1858 = (v1741 || v1740);
                bool v1859 = (v1742 || v1858);
                bool v1860 = (v1743 || v1859);
                bool v1861 = (v1788 ? false : v1860);
                float v1862 = (v1861 ? 0.0f : v1856);
                float v1863 = (v1861 ? 0.0f : v1857);
                v1864 = (v1863 + v1303);
                v1865 = (v1862 + v1301);
                v1866 = (v1863 + v1302);
                uint v1867 = (v31 + 1968u);
                uint v1868 = min(v1867, 2147483584u);
                float4 v1869 = asfloat(h_ByteAddressBuffer(v32).Load4(v1868));
                float v1870 = v1869.x;
                float v1871 = WaveReadLaneFirst(v1870);
                float v1872 = v1869.y;
                float v1873 = WaveReadLaneFirst(v1872);
                float v1874 = v1869.z;
                float v1875 = WaveReadLaneFirst(v1874);
                uint v1876 = (v31 + 1984u);
                uint v1877 = min(v1876, 2147483584u);
                float4 v1878 = asfloat(h_ByteAddressBuffer(v32).Load4(v1877));
                float v1879 = v1878.x;
                float v1880 = WaveReadLaneFirst(v1879);
                float v1881 = v1878.y;
                float v1882 = WaveReadLaneFirst(v1881);
                float v1883 = v1878.z;
                float v1884 = WaveReadLaneFirst(v1883);
                float v1885 = v44.x;
                float v1886 = WaveReadLaneFirst(v1885);
                float v1887 = v44.y;
                float v1888 = WaveReadLaneFirst(v1887);
                float v1889 = v44.z;
                v1890 = WaveReadLaneFirst(v1889);
                float v1891 = mad(v1888, v1865, v1882);
                float v1892 = mad(v1888, v1866, v1880);
                float v1893 = mad(v1886, v1866, v1871);
                float v1894 = mad(v1886, v1865, v1873);
                float v1895 = mad(v1886, v1864, v1875);
                float v1896 = mad(v1888, v1864, v1884);
                float v1903 = WaveReadLaneFirst(asfloat(h_t252_25));
                uint v1904 = asuint(v1903);
                v1905 = min(v1904, NULL_SLOT);
                float4 v1910 = h_Texture3D_float4(v1905).SampleLevel(s4, float3(v1892, v1891, v1896), 0.0f);
                v1911 = v1910.x;
                v1912 = v1910.y;
                float4 v1913 = h_Texture3D_float4(v1905).SampleLevel(s4, float3(v1893, v1894, v1895), 0.0f);
                v1914 = v1913.x;
                v1915 = v1913.y;
                float v1916 = abs(v836);
                bool v1917 = (!(v1764 < v1916));
                if (v1917) {
                    _t43 = 1934u;
                } else {
                    _t43 = 1918u;
                }
            }
            if (_t43 == 1918u)
            {
                uint v1919 = (v31 + 2000u);
                uint v1920 = min(v1919, 2147483584u);
                float4 v1921 = asfloat(h_ByteAddressBuffer(v32).Load4(v1920));
                float v1922 = v1921.x;
                float v1923 = WaveReadLaneFirst(v1922);
                float v1924 = v1921.y;
                float v1925 = WaveReadLaneFirst(v1924);
                float v1926 = v1921.z;
                float v1927 = WaveReadLaneFirst(v1926);
                float v1928 = mad(v1890, v1866, v1923);
                float v1929 = mad(v1890, v1865, v1925);
                float v1930 = mad(v1890, v1864, v1927);
                float4 v1931 = h_Texture3D_float4(v1905).SampleLevel(s4, float3(v1928, v1929, v1930), 0.0f);
                float v1932 = v1931.x;
                float v1933 = v1931.y;
                float _t54 = v1932;
                float _t55 = v1933;
                v1936 = _t54;
                v1937 = _t55;
                _t43 = 1935u;
            }
            if (_t43 == 1934u)
            {
                float _t56 = 0.5f;
                float _t57 = 0.5f;
                v1936 = _t56;
                v1937 = _t57;
                _t43 = 1935u;
            }
            if (_t43 == 1935u)
            {
                v1938 = mad(v1914, 2.0f, -1.0f);
                v1939 = mad(v1911, 2.0f, -1.0f);
                v1940 = mad(v1936, 2.0f, -1.0f);
                v1941 = mad(v1915, 2.0f, -1.0f);
                v1942 = mad(v1912, 2.0f, -1.0f);
                v1943 = mad(v1937, 2.0f, -1.0f);
                bool v1944 = (!(0.0f < v1773));
                if (v1944) {
                    _t43 = 2086u;
                } else {
                    _t43 = 1945u;
                }
            }
            if (_t43 == 1945u)
            {
                uint v1946 = (v31 + 2384u);
                uint v1947 = min(v1946, 2147483584u);
                float4 v1948 = asfloat(h_ByteAddressBuffer(v32).Load4(v1947));
                float v1949 = v1948.x;
                float v1950 = WaveReadLaneFirst(v1949);
                float v1951 = v1948.y;
                float v1952 = WaveReadLaneFirst(v1951);
                float v1953 = v1948.z;
                float v1954 = WaveReadLaneFirst(v1953);
                float v1955 = v1948.w;
                float v1956 = WaveReadLaneFirst(v1955);
                uint v1957 = (v31 + 2976u);
                uint v1958 = min(v1957, 2147483584u);
                float4 v1959 = asfloat(h_ByteAddressBuffer(v32).Load4(v1958));
                float v1960 = v1959.x;
                float v1961 = WaveReadLaneFirst(v1960);
                float v1962 = v1959.y;
                float v1963 = WaveReadLaneFirst(v1962);
                float v1964 = v1959.z;
                float v1965 = WaveReadLaneFirst(v1964);
                float v1966 = v1959.w;
                float v1967 = WaveReadLaneFirst(v1966);
                uint v1968 = (v31 + 2992u);
                uint v1969 = min(v1968, 2147483584u);
                float4 v1970 = asfloat(h_ByteAddressBuffer(v32).Load4(v1969));
                float v1971 = v1970.x;
                float v1972 = WaveReadLaneFirst(v1971);
                float v1973 = v1970.y;
                float v1974 = WaveReadLaneFirst(v1973);
                float v1975 = v1970.z;
                float v1976 = WaveReadLaneFirst(v1975);
                float v1977 = v1970.w;
                float v1978 = WaveReadLaneFirst(v1977);
                uint v1979 = (v31 + 3008u);
                uint v1980 = min(v1979, 2147483584u);
                float4 v1981 = asfloat(h_ByteAddressBuffer(v32).Load4(v1980));
                float v1982 = v1981.x;
                float v1983 = WaveReadLaneFirst(v1982);
                float v1984 = v1981.z;
                float v1985 = WaveReadLaneFirst(v1984);
                float v1986 = v1981.w;
                float v1987 = WaveReadLaneFirst(v1986);
                uint v1988 = (v31 + 3024u);
                uint v1989 = min(v1988, 2147483584u);
                float4 v1990 = asfloat(h_ByteAddressBuffer(v32).Load4(v1989));
                float v1991 = v1990.x;
                float v1992 = WaveReadLaneFirst(v1991);
                float v1993 = v1990.y;
                float v1994 = WaveReadLaneFirst(v1993);
                float v1995 = v1990.z;
                float v1996 = WaveReadLaneFirst(v1995);
                float v1997 = v1990.w;
                float v1998 = WaveReadLaneFirst(v1997);
                uint v1999 = (v31 + 3040u);
                uint v2000 = min(v1999, 2147483584u);
                float4 v2001 = asfloat(h_ByteAddressBuffer(v32).Load4(v2000));
                float v2002 = v2001.x;
                float v2003 = WaveReadLaneFirst(v2002);
                float v2004 = v2001.y;
                float v2005 = WaveReadLaneFirst(v2004);
                float v2006 = v2001.z;
                float v2007 = WaveReadLaneFirst(v2006);
                float v2008 = v2001.w;
                float v2009 = WaveReadLaneFirst(v2008);
                float v2010 = (v1956 - v1954);
                float v2015 = (v1994 * v1939);
                float v2016 = (v1974 - v1963);
                float v2017 = mad(v1330, v1987, v1985);
                float v2018 = saturate(v2017);
                float v2019 = (v1972 - v1961);
                float v2024 = (v1992 * v1938);
                float v2025 = mad(v2005, v1942, v2015);
                float v2030 = (v1996 * v1940);
                float v2031 = mad(v2016, v2018, v1963);
                float v2032 = (v1976 - v1965);
                float v2033 = mad(v2019, v2018, v1961);
                float v2034 = mad(v2003, v1941, v2024);
                float v2035 = (v2009 - v1998);
                float v2040 = (v2025 * v2031);
                float v2041 = mad(v2032, v2018, v1965);
                float v2042 = (v1978 - v1967);
                float v2043 = mad(v2007, v1943, v2030);
                float v2044 = mad(v2035, v1773, v1998);
                float v2045 = mad(v2034, v2033, v2040);
                float v2050 = (v1983 * v1773);
                float v2051 = saturate(v2050);
                float v2052 = mad(v2042, v2018, v1967);
                float v2053 = mad(v2043, v2041, v2045);
                float v2058 = (v2052 * v2051);
                float v2059 = (v2044 + v2053);
                float v2064 = (v2058 * v2059);
                float v2069 = max(0.0f, v2064);
                float v2070 = (v1773 - v2069);
                float v2071 = abs(v2070);
                float v2072 = mad(v2071, v1952, v1950);
                float v2073 = saturate(v2072);
                float v2074 = mad(v2010, v2073, v1954);
                float v2079 = (v2074 * v2069);
                float v2084 = max(0.0f, v2079);
                uint v2085 = asuint(v2084);
                v2088 = v2085;
                _t43 = 2087u;
            }
            if (_t43 == 2086u)
            {
                v2088 = 0u;
                _t43 = 2087u;
            }
            if (_t43 == 2087u)
            {
                bool v2089 = (!(0.0f < v1777));
                if (v2089) {
                    _t43 = 2235u;
                } else {
                    _t43 = 2090u;
                }
            }
            if (_t43 == 2090u)
            {
                uint v2091 = (v31 + 2384u);
                uint v2092 = min(v2091, 2147483584u);
                float4 v2093 = asfloat(h_ByteAddressBuffer(v32).Load4(v2092));
                float v2094 = v2093.x;
                float v2095 = WaveReadLaneFirst(v2094);
                float v2096 = v2093.y;
                float v2097 = WaveReadLaneFirst(v2096);
                float v2098 = v2093.z;
                float v2099 = WaveReadLaneFirst(v2098);
                float v2100 = v2093.w;
                float v2101 = WaveReadLaneFirst(v2100);
                uint v2102 = (v31 + 3088u);
                uint v2103 = min(v2102, 2147483584u);
                float4 v2104 = asfloat(h_ByteAddressBuffer(v32).Load4(v2103));
                float v2105 = v2104.x;
                float v2106 = WaveReadLaneFirst(v2105);
                float v2107 = v2104.y;
                float v2108 = WaveReadLaneFirst(v2107);
                float v2109 = v2104.z;
                float v2110 = WaveReadLaneFirst(v2109);
                float v2111 = v2104.w;
                float v2112 = WaveReadLaneFirst(v2111);
                uint v2113 = (v31 + 3104u);
                uint v2114 = min(v2113, 2147483584u);
                float4 v2115 = asfloat(h_ByteAddressBuffer(v32).Load4(v2114));
                float v2116 = v2115.x;
                float v2117 = WaveReadLaneFirst(v2116);
                float v2118 = v2115.y;
                float v2119 = WaveReadLaneFirst(v2118);
                float v2120 = v2115.z;
                float v2121 = WaveReadLaneFirst(v2120);
                float v2122 = v2115.w;
                float v2123 = WaveReadLaneFirst(v2122);
                uint v2124 = (v31 + 3120u);
                uint v2125 = min(v2124, 2147483584u);
                float4 v2126 = asfloat(h_ByteAddressBuffer(v32).Load4(v2125));
                float v2127 = v2126.x;
                float v2128 = WaveReadLaneFirst(v2127);
                float v2129 = v2126.z;
                float v2130 = WaveReadLaneFirst(v2129);
                float v2131 = v2126.w;
                float v2132 = WaveReadLaneFirst(v2131);
                uint v2133 = (v31 + 3136u);
                uint v2134 = min(v2133, 2147483584u);
                float4 v2135 = asfloat(h_ByteAddressBuffer(v32).Load4(v2134));
                float v2136 = v2135.x;
                float v2137 = WaveReadLaneFirst(v2136);
                float v2138 = v2135.y;
                float v2139 = WaveReadLaneFirst(v2138);
                float v2140 = v2135.z;
                float v2141 = WaveReadLaneFirst(v2140);
                float v2142 = v2135.w;
                float v2143 = WaveReadLaneFirst(v2142);
                uint v2144 = (v31 + 3152u);
                uint v2145 = min(v2144, 2147483584u);
                float4 v2146 = asfloat(h_ByteAddressBuffer(v32).Load4(v2145));
                float v2147 = v2146.x;
                float v2148 = WaveReadLaneFirst(v2147);
                float v2149 = v2146.y;
                float v2150 = WaveReadLaneFirst(v2149);
                float v2151 = v2146.z;
                float v2152 = WaveReadLaneFirst(v2151);
                float v2153 = v2146.w;
                float v2154 = WaveReadLaneFirst(v2153);
                float v2155 = (v2101 - v2099);
                float v2160 = (v2139 * v1939);
                float v2161 = (v2119 - v2108);
                float v2162 = mad(v1330, v2132, v2130);
                float v2163 = saturate(v2162);
                float v2164 = (v2117 - v2106);
                float v2169 = (v2137 * v1938);
                float v2170 = mad(v2150, v1942, v2160);
                float v2175 = (v2141 * v1940);
                float v2176 = mad(v2161, v2163, v2108);
                float v2177 = (v2121 - v2110);
                float v2178 = mad(v2164, v2163, v2106);
                float v2179 = mad(v2148, v1941, v2169);
                float v2180 = (v2154 - v2143);
                float v2185 = (v2170 * v2176);
                float v2186 = mad(v2177, v2163, v2110);
                float v2187 = (v2123 - v2112);
                float v2188 = mad(v2152, v1943, v2175);
                float v2189 = mad(v2180, v1777, v2143);
                float v2190 = mad(v2179, v2178, v2185);
                float v2195 = (v2128 * v1777);
                float v2196 = saturate(v2195);
                float v2197 = mad(v2187, v2163, v2112);
                float v2198 = mad(v2188, v2186, v2190);
                float v2203 = (v2197 * v2196);
                float v2204 = (v2189 + v2198);
                float v2209 = (v2203 * v2204);
                float v2214 = max(0.0f, v2209);
                float v2215 = (v1777 - v2214);
                float v2216 = abs(v2215);
                float v2217 = mad(v2216, v2097, v2095);
                float v2218 = saturate(v2217);
                float v2219 = mad(v2155, v2218, v2099);
                float v2224 = (v2219 * v2214);
                float v2226 = asfloat(v2088);
                float v2233 = max(v2226, v2224);
                uint v2234 = asuint(v2233);
                v2237 = v2234;
                _t43 = 2236u;
            }
            if (_t43 == 2235u)
            {
                v2237 = v2088;
                _t43 = 2236u;
            }
            if (_t43 == 2236u)
            {
                bool v2238 = (!(0.0f < v1781));
                if (v2238) {
                    _t43 = 2384u;
                } else {
                    _t43 = 2239u;
                }
            }
            if (_t43 == 2239u)
            {
                uint v2240 = (v31 + 2384u);
                uint v2241 = min(v2240, 2147483584u);
                float4 v2242 = asfloat(h_ByteAddressBuffer(v32).Load4(v2241));
                float v2243 = v2242.x;
                float v2244 = WaveReadLaneFirst(v2243);
                float v2245 = v2242.y;
                float v2246 = WaveReadLaneFirst(v2245);
                float v2247 = v2242.z;
                float v2248 = WaveReadLaneFirst(v2247);
                float v2249 = v2242.w;
                float v2250 = WaveReadLaneFirst(v2249);
                uint v2251 = (v31 + 3200u);
                uint v2252 = min(v2251, 2147483584u);
                float4 v2253 = asfloat(h_ByteAddressBuffer(v32).Load4(v2252));
                float v2254 = v2253.x;
                float v2255 = WaveReadLaneFirst(v2254);
                float v2256 = v2253.y;
                float v2257 = WaveReadLaneFirst(v2256);
                float v2258 = v2253.z;
                float v2259 = WaveReadLaneFirst(v2258);
                float v2260 = v2253.w;
                float v2261 = WaveReadLaneFirst(v2260);
                uint v2262 = (v31 + 3216u);
                uint v2263 = min(v2262, 2147483584u);
                float4 v2264 = asfloat(h_ByteAddressBuffer(v32).Load4(v2263));
                float v2265 = v2264.x;
                float v2266 = WaveReadLaneFirst(v2265);
                float v2267 = v2264.y;
                float v2268 = WaveReadLaneFirst(v2267);
                float v2269 = v2264.z;
                float v2270 = WaveReadLaneFirst(v2269);
                float v2271 = v2264.w;
                float v2272 = WaveReadLaneFirst(v2271);
                uint v2273 = (v31 + 3232u);
                uint v2274 = min(v2273, 2147483584u);
                float4 v2275 = asfloat(h_ByteAddressBuffer(v32).Load4(v2274));
                float v2276 = v2275.x;
                float v2277 = WaveReadLaneFirst(v2276);
                float v2278 = v2275.z;
                float v2279 = WaveReadLaneFirst(v2278);
                float v2280 = v2275.w;
                float v2281 = WaveReadLaneFirst(v2280);
                uint v2282 = (v31 + 3248u);
                uint v2283 = min(v2282, 2147483584u);
                float4 v2284 = asfloat(h_ByteAddressBuffer(v32).Load4(v2283));
                float v2285 = v2284.x;
                float v2286 = WaveReadLaneFirst(v2285);
                float v2287 = v2284.y;
                float v2288 = WaveReadLaneFirst(v2287);
                float v2289 = v2284.z;
                float v2290 = WaveReadLaneFirst(v2289);
                float v2291 = v2284.w;
                float v2292 = WaveReadLaneFirst(v2291);
                uint v2293 = (v31 + 3264u);
                uint v2294 = min(v2293, 2147483584u);
                float4 v2295 = asfloat(h_ByteAddressBuffer(v32).Load4(v2294));
                float v2296 = v2295.x;
                float v2297 = WaveReadLaneFirst(v2296);
                float v2298 = v2295.y;
                float v2299 = WaveReadLaneFirst(v2298);
                float v2300 = v2295.z;
                float v2301 = WaveReadLaneFirst(v2300);
                float v2302 = v2295.w;
                float v2303 = WaveReadLaneFirst(v2302);
                float v2304 = (v2250 - v2248);
                float v2309 = (v2288 * v1939);
                float v2310 = (v2268 - v2257);
                float v2311 = mad(v1330, v2281, v2279);
                float v2312 = saturate(v2311);
                float v2313 = (v2266 - v2255);
                float v2318 = (v2286 * v1938);
                float v2319 = mad(v2299, v1942, v2309);
                float v2324 = (v2290 * v1940);
                float v2325 = mad(v2310, v2312, v2257);
                float v2326 = (v2270 - v2259);
                float v2327 = mad(v2313, v2312, v2255);
                float v2328 = mad(v2297, v1941, v2318);
                float v2329 = (v2303 - v2292);
                float v2334 = (v2319 * v2325);
                float v2335 = mad(v2326, v2312, v2259);
                float v2336 = (v2272 - v2261);
                float v2337 = mad(v2301, v1943, v2324);
                float v2338 = mad(v2329, v1781, v2292);
                float v2339 = mad(v2328, v2327, v2334);
                float v2344 = (v2277 * v1781);
                float v2345 = saturate(v2344);
                float v2346 = mad(v2336, v2312, v2261);
                float v2347 = mad(v2337, v2335, v2339);
                float v2352 = (v2346 * v2345);
                float v2353 = (v2338 + v2347);
                float v2358 = (v2352 * v2353);
                float v2363 = max(0.0f, v2358);
                float v2364 = (v1781 - v2363);
                float v2365 = abs(v2364);
                float v2366 = mad(v2365, v2246, v2244);
                float v2367 = saturate(v2366);
                float v2368 = mad(v2304, v2367, v2248);
                float v2373 = (v2368 * v2363);
                float v2375 = asfloat(v2237);
                float v2382 = max(v2375, v2373);
                uint v2383 = asuint(v2382);
                v2386 = v2383;
                _t43 = 2385u;
            }
            if (_t43 == 2384u)
            {
                v2386 = v2237;
                _t43 = 2385u;
            }
            if (_t43 == 2385u)
            {
                bool v2387 = (!(0.0f < v1785));
                if (v2387) {
                    _t43 = 2533u;
                } else {
                    _t43 = 2388u;
                }
            }
            if (_t43 == 2388u)
            {
                uint v2389 = (v31 + 2384u);
                uint v2390 = min(v2389, 2147483584u);
                float4 v2391 = asfloat(h_ByteAddressBuffer(v32).Load4(v2390));
                float v2392 = v2391.x;
                float v2393 = WaveReadLaneFirst(v2392);
                float v2394 = v2391.y;
                float v2395 = WaveReadLaneFirst(v2394);
                float v2396 = v2391.z;
                float v2397 = WaveReadLaneFirst(v2396);
                float v2398 = v2391.w;
                float v2399 = WaveReadLaneFirst(v2398);
                uint v2400 = (v31 + 3312u);
                uint v2401 = min(v2400, 2147483584u);
                float4 v2402 = asfloat(h_ByteAddressBuffer(v32).Load4(v2401));
                float v2403 = v2402.x;
                float v2404 = WaveReadLaneFirst(v2403);
                float v2405 = v2402.y;
                float v2406 = WaveReadLaneFirst(v2405);
                float v2407 = v2402.z;
                float v2408 = WaveReadLaneFirst(v2407);
                float v2409 = v2402.w;
                float v2410 = WaveReadLaneFirst(v2409);
                uint v2411 = (v31 + 3328u);
                uint v2412 = min(v2411, 2147483584u);
                float4 v2413 = asfloat(h_ByteAddressBuffer(v32).Load4(v2412));
                float v2414 = v2413.x;
                float v2415 = WaveReadLaneFirst(v2414);
                float v2416 = v2413.y;
                float v2417 = WaveReadLaneFirst(v2416);
                float v2418 = v2413.z;
                float v2419 = WaveReadLaneFirst(v2418);
                float v2420 = v2413.w;
                float v2421 = WaveReadLaneFirst(v2420);
                uint v2422 = (v31 + 3344u);
                uint v2423 = min(v2422, 2147483584u);
                float4 v2424 = asfloat(h_ByteAddressBuffer(v32).Load4(v2423));
                float v2425 = v2424.x;
                float v2426 = WaveReadLaneFirst(v2425);
                float v2427 = v2424.z;
                float v2428 = WaveReadLaneFirst(v2427);
                float v2429 = v2424.w;
                float v2430 = WaveReadLaneFirst(v2429);
                uint v2431 = (v31 + 3360u);
                uint v2432 = min(v2431, 2147483584u);
                float4 v2433 = asfloat(h_ByteAddressBuffer(v32).Load4(v2432));
                float v2434 = v2433.x;
                float v2435 = WaveReadLaneFirst(v2434);
                float v2436 = v2433.y;
                float v2437 = WaveReadLaneFirst(v2436);
                float v2438 = v2433.z;
                float v2439 = WaveReadLaneFirst(v2438);
                float v2440 = v2433.w;
                float v2441 = WaveReadLaneFirst(v2440);
                uint v2442 = (v31 + 3376u);
                uint v2443 = min(v2442, 2147483584u);
                float4 v2444 = asfloat(h_ByteAddressBuffer(v32).Load4(v2443));
                float v2445 = v2444.x;
                float v2446 = WaveReadLaneFirst(v2445);
                float v2447 = v2444.y;
                float v2448 = WaveReadLaneFirst(v2447);
                float v2449 = v2444.z;
                float v2450 = WaveReadLaneFirst(v2449);
                float v2451 = v2444.w;
                float v2452 = WaveReadLaneFirst(v2451);
                float v2453 = (v2399 - v2397);
                float v2458 = (v2437 * v1939);
                float v2459 = (v2417 - v2406);
                float v2460 = mad(v1330, v2430, v2428);
                float v2461 = saturate(v2460);
                float v2462 = (v2415 - v2404);
                float v2467 = (v2435 * v1938);
                float v2468 = mad(v2448, v1942, v2458);
                float v2473 = (v2439 * v1940);
                float v2474 = mad(v2459, v2461, v2406);
                float v2475 = (v2419 - v2408);
                float v2476 = mad(v2446, v1941, v2467);
                float v2477 = mad(v2462, v2461, v2404);
                float v2478 = mad(v2450, v1943, v2473);
                float v2483 = (v2468 * v2474);
                float v2484 = (v2421 - v2410);
                float v2485 = (v2452 - v2441);
                float v2486 = mad(v2475, v2461, v2408);
                float v2491 = (v2426 * v1785);
                float v2492 = saturate(v2491);
                float v2493 = mad(v2476, v2477, v2483);
                float v2494 = mad(v2484, v2461, v2410);
                float v2495 = mad(v2485, v1785, v2441);
                float v2496 = mad(v2478, v2486, v2493);
                float v2501 = (v2494 * v2492);
                float v2502 = (v2495 + v2496);
                float v2507 = (v2501 * v2502);
                float v2512 = max(0.0f, v2507);
                float v2513 = (v1785 - v2512);
                float v2514 = abs(v2513);
                float v2515 = mad(v2514, v2395, v2393);
                float v2516 = saturate(v2515);
                float v2517 = mad(v2453, v2516, v2397);
                float v2522 = (v2517 * v2512);
                float v2524 = asfloat(v2386);
                float v2531 = max(v2524, v2522);
                uint v2532 = asuint(v2531);
                v2536 = v2532;
                _t43 = 2535u;
            }
            if (_t43 == 2533u)
            {
                v2536 = v2386;
                _t43 = 2535u;
            }
            if (_t43 == 2534u)
            {
                v2536 = 0u;
                _t43 = 2535u;
            }
            if (_t43 == 2535u)
            {
                float v2537 = asfloat(v2536);
                float v2538 = saturate(v2537);
                uint v2539 = (v31 + 656u);
                uint v2540 = min(v2539, 2147483584u);
                float4 v2541 = asfloat(h_ByteAddressBuffer(v32).Load4(v2540));
                float v2542 = v2541.x;
                float v2543 = WaveReadLaneFirst(v2542);
                float v2544 = v2541.y;
                float v2545 = WaveReadLaneFirst(v2544);
                float v2546 = v2541.z;
                float v2547 = WaveReadLaneFirst(v2546);
                uint v2548 = (v31 + 848u);
                uint v2549 = min(v2548, 2147483584u);
                float4 v2550 = asfloat(h_ByteAddressBuffer(v32).Load4(v2549));
                float v2551 = v2550.x;
                float v2552 = WaveReadLaneFirst(v2551);
                float v2553 = v2550.y;
                float v2554 = WaveReadLaneFirst(v2553);
                float v2555 = v2550.z;
                float v2556 = WaveReadLaneFirst(v2555);
                uint v2557 = (v31 + 944u);
                uint v2558 = min(v2557, 2147483584u);
                float4 v2559 = asfloat(h_ByteAddressBuffer(v32).Load4(v2558));
                float v2560 = v2559.x;
                float v2561 = WaveReadLaneFirst(v2560);
                float v2562 = v2559.y;
                float v2563 = WaveReadLaneFirst(v2562);
                float v2564 = v2559.z;
                float v2565 = WaveReadLaneFirst(v2564);
                uint v2566 = (v31 + 1952u);
                uint v2567 = min(v2566, 2147483584u);
                float4 v2568 = asfloat(h_ByteAddressBuffer(v32).Load4(v2567));
                float v2569 = v2568.x;
                float v2570 = WaveReadLaneFirst(v2569);
                float v2571 = v2568.y;
                float v2572 = WaveReadLaneFirst(v2571);
                float v2573 = v2568.z;
                float v2574 = WaveReadLaneFirst(v2573);
                float v2579 = (v2552 * v2538);
                uint v2580 = asuint(v2579);
                float v2584 = (v2554 * v2538);
                uint v2585 = asuint(v2584);
                float v2589 = (v2556 * v2538);
                uint v2590 = asuint(v2589);
                float v2591 = mad(v2561, v2538, v1671);
                float v2592 = mad(v2563, v2538, v1675);
                float v2593 = mad(v2565, v2538, v1679);
                float v2600 = max(v2579, v2584);
                float v2608 = max(v2600, v2589);
                float v2613 = (v2563 * v2608);
                float v2617 = (v2561 * v2608);
                float v2621 = (v2565 * v2608);
                float v2625 = (v2543 * v2608);
                float v2629 = (v2545 * v2608);
                float v2630 = (v2613 * v2613);
                float v2634 = (v2547 * v2608);
                float v2635 = (v2608 + v1698);
                float v2636 = mad(v2617, v2617, v2630);
                float v2637 = mad(v2621, v2621, v2636);
                float v2638 = sqrt(v2637);
                float v2639 = (asfloat(0x80000000u) - v2570);
                float v2644 = (v2638 * v2639);
                float v2645 = (asfloat(0x80000000u) - v2572);
                float v2649 = (v2638 * v2645);
                float v2650 = (asfloat(0x80000000u) - v2574);
                float v2654 = (v2638 * v2650);
                float _t58 = v2591;
                float _t59 = v2592;
                float _t60 = v2593;
                float _t61 = v2654;
                float _t62 = v2638;
                float _t63 = v2649;
                float _t64 = v2644;
                uint _t65 = v2590;
                uint _t66 = v2585;
                uint _t67 = v2580;
                float _t68 = v2635;
                float _t69 = v2634;
                float _t70 = v2625;
                float _t71 = v2629;
                float _t72 = v2538;
                v2657 = _t58;
                v2658 = _t59;
                v2659 = _t60;
                v2660 = _t61;
                v2661 = _t62;
                v2662 = _t63;
                v2663 = _t64;
                v2664 = _t65;
                v2665 = _t66;
                v2666 = _t67;
                v2667 = _t68;
                v2668 = _t69;
                v2669 = _t70;
                v2670 = _t71;
                v2671 = _t72;
                _t43 = 2656u;
            }
            if (_t43 == 2655u)
            {
                float _t73 = v1671;
                float _t74 = v1675;
                float _t75 = v1679;
                float _t76 = 0.0f;
                float _t77 = 0.0f;
                float _t78 = 0.0f;
                float _t79 = 0.0f;
                uint _t80 = 0u;
                uint _t81 = 0u;
                uint _t82 = 0u;
                float _t83 = v1698;
                float _t84 = 0.0f;
                float _t85 = 0.0f;
                float _t86 = 0.0f;
                float _t87 = 0.0f;
                v2657 = _t73;
                v2658 = _t74;
                v2659 = _t75;
                v2660 = _t76;
                v2661 = _t77;
                v2662 = _t78;
                v2663 = _t79;
                v2664 = _t80;
                v2665 = _t81;
                v2666 = _t82;
                v2667 = _t83;
                v2668 = _t84;
                v2669 = _t85;
                v2670 = _t86;
                v2671 = _t87;
                _t43 = 2656u;
            }
            if (_t43 == 2656u)
            {
                uint v2675 = (v147 + 1756u);
                float4 v2676 = float4(asfloat(h_ByteAddressBuffer(v137).Load(v2675)), 0.0f, 0.0f, 0.0f);
                float v2677 = v2676.x;
                float v2678 = WaveReadLaneFirst(v2677);
                bool v2679 = (v2678 > v1303);
                if (v2679) {
                    _t43 = 2681u;
                } else {
                    _t43 = 2680u;
                }
            }
            if (_t43 == 2680u)
            {
                float _t88 = v1280;
                float _t89 = v2657;
                float _t90 = v2658;
                float _t91 = v2659;
                float _t92 = 0.0f;
                float _t93 = 1.0f;
                float _t94 = 0.0f;
                float _t95 = 0.0f;
                float _t96 = v2668;
                float _t97 = v2669;
                float _t98 = v2670;
                float _t99 = 0.0f;
                float _t100 = 0.0f;
                float _t101 = 0.0f;
                v2913 = _t88;
                v2914 = _t89;
                v2915 = _t90;
                v2916 = _t91;
                v2917 = _t92;
                v2918 = _t93;
                v2919 = _t94;
                v2920 = _t95;
                v2921 = _t96;
                v2922 = _t97;
                v2923 = _t98;
                v2924 = _t99;
                v2925 = _t100;
                v2926 = _t101;
                _t43 = 2912u;
            }
            if (_t43 == 2681u)
            {
                uint v2682 = (v31 + 1968u);
                uint v2683 = min(v2682, 2147483584u);
                float4 v2684 = asfloat(h_ByteAddressBuffer(v32).Load4(v2683));
                float v2685 = v2684.w;
                float v2686 = WaveReadLaneFirst(v2685);
                uint v2687 = (v31 + 2624u);
                uint v2688 = min(v2687, 2147483584u);
                float4 v2689 = asfloat(h_ByteAddressBuffer(v32).Load4(v2688));
                float v2690 = v2689.x;
                float v2691 = WaveReadLaneFirst(v2690);
                float v2692 = v2689.y;
                float v2693 = WaveReadLaneFirst(v2692);
                float v2694 = mad(v1300, v2691, v2693);
                float v2695 = saturate(v2694);
                v2700 = (v2686 * v2695);
                bool v2701 = (0.0f < v2700);
                if (v2701) {
                    _t43 = 2703u;
                } else {
                    _t43 = 2702u;
                }
            }
            if (_t43 == 2702u)
            {
                float _t102 = 0.0f;
                float _t103 = 0.0f;
                v2749 = _t102;
                v2750 = _t103;
                _t43 = 2748u;
            }
            if (_t43 == 2703u)
            {
                uint v2704 = (v31 + 2032u);
                uint v2705 = min(v2704, 2147483584u);
                float4 v2706 = asfloat(h_ByteAddressBuffer(v32).Load4(v2705));
                float v2707 = v2706.x;
                float v2708 = WaveReadLaneFirst(v2707);
                float v2709 = v2706.y;
                float v2710 = WaveReadLaneFirst(v2709);
                float v2711 = v2706.z;
                float v2712 = WaveReadLaneFirst(v2711);
                uint v2713 = (v31 + 2640u);
                uint v2714 = min(v2713, 2147483584u);
                float4 v2715 = asfloat(h_ByteAddressBuffer(v32).Load4(v2714));
                float v2716 = v2715.z;
                float v2717 = WaveReadLaneFirst(v2716);
                float v2718 = mad(v2717, v1302, v2708);
                float v2719 = mad(v2717, v1301, v2710);
                float v2720 = mad(v2717, v1303, v2712);
                float v2727 = WaveReadLaneFirst(asfloat(h_t252_25));
                uint v2728 = asuint(v2727);
                uint v2729 = min(v2728, NULL_SLOT);
                float4 v2734 = h_Texture3D_float4(v2729).SampleLevel(s3, float3(v2718, v2719, v2720), 0.0f);
                float v2735 = v2734.x;
                float v2736 = v2734.y;
                float v2737 = (-0.5f + v2735);
                float v2738 = (-0.5f + v2736);
                float v2743 = (v2737 * v2700);
                float v2747 = (v2738 * v2700);
                float _t104 = v2743;
                float _t105 = v2747;
                v2749 = _t104;
                v2750 = _t105;
                _t43 = 2748u;
            }
            if (_t43 == 2748u)
            {
                float v2751 = (v2749 + v1302);
                float v2752 = (v2750 + v1301);
                float v2753 = (v2749 + v1303);
                uint v2754 = (v31 + 528u);
                uint v2755 = min(v2754, 2147483584u);
                float4 v2756 = asfloat(h_ByteAddressBuffer(v32).Load4(v2755));
                float v2757 = v2756.x;
                float v2758 = WaveReadLaneFirst(v2757);
                float v2759 = v2756.y;
                float v2760 = WaveReadLaneFirst(v2759);
                uint v2761 = (v31 + 544u);
                uint v2762 = min(v2761, 2147483584u);
                float4 v2763 = asfloat(h_ByteAddressBuffer(v32).Load4(v2762));
                float v2764 = v2763.x;
                float v2765 = WaveReadLaneFirst(v2764);
                float v2766 = v2763.y;
                float v2767 = WaveReadLaneFirst(v2766);
                uint v2768 = (v31 + 2672u);
                uint v2769 = min(v2768, 2147483584u);
                float4 v2770 = asfloat(h_ByteAddressBuffer(v32).Load4(v2769));
                float v2771 = v2770.w;
                float v2772 = WaveReadLaneFirst(v2771);
                uint v2773 = (v31 + 2864u);
                uint v2774 = min(v2773, 2147483584u);
                float4 v2775 = asfloat(h_ByteAddressBuffer(v32).Load4(v2774));
                float v2776 = v2775.x;
                float v2777 = WaveReadLaneFirst(v2776);
                uint v2781 = (v81 + 56u);
                float4 v2782 = float4(asfloat(h_ByteAddressBuffer(v69).Load(v2781)), 0.0f, 0.0f, 0.0f);
                float v2783 = v2782.x;
                float v2784 = WaveReadLaneFirst(v2783);
                float v2785 = (1.0f - v2767);
                float v2786 = mad(v2758, v2751, v2765);
                float v2787 = (1.00000001e-07f + v2772);
                float v2788 = (asfloat(0x80000000u) - v2760);
                float v2789 = mad(v2752, v2788, v2785);
                float v2790 = (1.0f / v2787);
                float v2797 = WaveReadLaneFirst(asfloat(h_t252_26));
                uint v2798 = asuint(v2797);
                uint v2799 = min(v2798, NULL_SLOT);
                float4 v2804 = h_Texture2D_float4(v2799).SampleLevel(s5, float2(v2786, v2789), 0.0f);
                float v2805 = v2804.x;
                float v2806 = v2804.y;
                float v2807 = v2804.z;
                bool v2808 = (0.0f < v2806);
                bool v2809 = (v2753 < v2806);
                float v2810 = (v2806 - v2777);
                float v2811 = (v2805 - v2753);
                bool v2812 = (v1303 < v2810);
                float v2813 = (v2811 * v2790);
                bool v2814 = (v2811 == 0.0f);
                bool v2815 = (v2790 == 0.0f);
                bool v2816 = (v2814 || v2815);
                float v2817 = (v2816 ? 0.0f : v2813);
                float v2818 = saturate(v2817);
                bool v2819 = (v2809 && v2808);
                float v2820 = (v2819 ? 1.0f : 0.0f);
                v2821 = (v2812 ? 0.0f : 1.0f);
                bool v2822 = (v2784 < v1289);
                v2827 = (v2818 * v2807);
                v2828 = (v2822 ? v2820 : v1280);
                bool v2829 = (0.0f < v2827);
                if (v2829) {
                    _t43 = 2831u;
                } else {
                    _t43 = 2830u;
                }
            }
            if (_t43 == 2830u)
            {
                float _t106 = v2828;
                float _t107 = v2657;
                float _t108 = v2658;
                float _t109 = v2659;
                float _t110 = 0.0f;
                float _t111 = v2821;
                float _t112 = 0.0f;
                float _t113 = 0.0f;
                float _t114 = v2668;
                float _t115 = v2669;
                float _t116 = v2670;
                float _t117 = 0.0f;
                float _t118 = 0.0f;
                float _t119 = 0.0f;
                v2913 = _t106;
                v2914 = _t107;
                v2915 = _t108;
                v2916 = _t109;
                v2917 = _t110;
                v2918 = _t111;
                v2919 = _t112;
                v2920 = _t113;
                v2921 = _t114;
                v2922 = _t115;
                v2923 = _t116;
                v2924 = _t117;
                v2925 = _t118;
                v2926 = _t119;
                _t43 = 2912u;
            }
            if (_t43 == 2831u)
            {
                uint v2832 = (v31 + 624u);
                uint v2833 = min(v2832, 2147483584u);
                float4 v2834 = asfloat(h_ByteAddressBuffer(v32).Load4(v2833));
                float v2835 = v2834.x;
                float v2836 = WaveReadLaneFirst(v2835);
                float v2837 = v2834.y;
                float v2838 = WaveReadLaneFirst(v2837);
                float v2839 = v2834.z;
                float v2840 = WaveReadLaneFirst(v2839);
                uint v2841 = (v31 + 720u);
                uint v2842 = min(v2841, 2147483584u);
                float4 v2843 = asfloat(h_ByteAddressBuffer(v32).Load4(v2842));
                float v2844 = v2843.x;
                float v2845 = WaveReadLaneFirst(v2844);
                float v2846 = v2843.y;
                float v2847 = WaveReadLaneFirst(v2846);
                uint v2848 = (v31 + 816u);
                uint v2849 = min(v2848, 2147483584u);
                float4 v2850 = asfloat(h_ByteAddressBuffer(v32).Load4(v2849));
                float v2851 = v2850.x;
                float v2852 = WaveReadLaneFirst(v2851);
                float v2853 = v2850.y;
                float v2854 = WaveReadLaneFirst(v2853);
                float v2855 = v2850.z;
                float v2856 = WaveReadLaneFirst(v2855);
                uint v2857 = (v31 + 912u);
                uint v2858 = min(v2857, 2147483584u);
                float4 v2859 = asfloat(h_ByteAddressBuffer(v32).Load4(v2858));
                float v2860 = v2859.x;
                float v2861 = WaveReadLaneFirst(v2860);
                float v2862 = v2859.y;
                float v2863 = WaveReadLaneFirst(v2862);
                float v2864 = v2859.z;
                float v2865 = WaveReadLaneFirst(v2864);
                float v2870 = (v2852 * v2827);
                float v2875 = (v2854 * v2827);
                float v2880 = (v2856 * v2827);
                float v2882 = mad(v2861, v2827, v2657);
                float v2883 = mad(v2863, v2827, v2658);
                float v2884 = mad(v2865, v2827, v2659);
                float v2891 = max(v2870, v2875);
                float v2899 = max(v2891, v2880);
                float v2900 = mad(v2836, v2899, v2669);
                float v2901 = mad(v2838, v2899, v2670);
                float v2902 = mad(v2840, v2899, v2668);
                float v2907 = (v2845 * v2899);
                float v2911 = (v2847 * v2899);
                float _t120 = v2828;
                float _t121 = v2882;
                float _t122 = v2883;
                float _t123 = v2884;
                float _t124 = v2880;
                float _t125 = v2821;
                float _t126 = v2875;
                float _t127 = v2870;
                float _t128 = v2902;
                float _t129 = v2900;
                float _t130 = v2901;
                float _t131 = v2899;
                float _t132 = v2911;
                float _t133 = v2907;
                v2913 = _t120;
                v2914 = _t121;
                v2915 = _t122;
                v2916 = _t123;
                v2917 = _t124;
                v2918 = _t125;
                v2919 = _t126;
                v2920 = _t127;
                v2921 = _t128;
                v2922 = _t129;
                v2923 = _t130;
                v2924 = _t131;
                v2925 = _t132;
                v2926 = _t133;
                _t43 = 2912u;
            }
            if (_t43 == 2912u)
            {
                float v2927 = (1.0f / v563);
                float v2928 = (asfloat(0x80000000u) - v1323);
                float v2929 = (v2928 * v2927);
                bool v2930 = (v2928 == 0.0f);
                bool v2931 = (v2927 == 0.0f);
                bool v2932 = (v2930 || v2931);
                float v2933 = (v2932 ? 0.0f : v2929);
                float v2934 = (v2933 + 1.0f);
                float v2935 = saturate(v2934);
                uint v2936 = (v31 + 1008u);
                uint v2937 = min(v2936, 2147483584u);
                float4 v2938 = asfloat(h_ByteAddressBuffer(v32).Load4(v2937));
                float v2939 = v2938.x;
                v2940 = WaveReadLaneFirst(v2939);
                uint v2941 = (v31 + 2112u);
                uint v2942 = min(v2941, 2147483584u);
                float4 v2943 = asfloat(h_ByteAddressBuffer(v32).Load4(v2942));
                float v2944 = v2943.z;
                float v2945 = WaveReadLaneFirst(v2944);
                float v2946 = v2943.w;
                float v2947 = WaveReadLaneFirst(v2946);
                v2948 = mad(v2947, v2935, v1301);
                v2949 = mad(v2945, v2935, v1302);
                float v2950 = mad(v2948, v2940, 0.5f);
                float v2951 = mad(v2949, v2940, 0.5f);
                float v2958 = WaveReadLaneFirst(asfloat(h_t252_1));
                uint v2959 = asuint(v2958);
                uint v2960 = min(v2959, NULL_SLOT);
                float4 v2965 = h_Texture2D_float4(v2960).SampleLevel(s3, float2(v2951, v2950), 0.0f);
                v2966 = v2965.x;
                bool v2967 = (0.0f < v2966);
                bool v2968 = (0.0f > v2966);
                bool v2969 = (v2967 || v2968);
                if (v2969) {
                    _t43 = 2971u;
                } else {
                    _t43 = 2970u;
                }
            }
            if (_t43 == 2970u)
            {
                float _t134 = 0.0f;
                float _t135 = 0.0f;
                v3047 = _t134;
                v3048 = _t135;
                _t43 = 3046u;
            }
            if (_t43 == 2971u)
            {
                uint v2972 = (v31 + 2096u);
                uint v2973 = min(v2972, 2147483584u);
                float4 v2974 = asfloat(h_ByteAddressBuffer(v32).Load4(v2973));
                float v2975 = v2974.w;
                float v2976 = WaveReadLaneFirst(v2975);
                uint v2977 = (v31 + 2128u);
                uint v2978 = min(v2977, 2147483584u);
                float4 v2979 = asfloat(h_ByteAddressBuffer(v32).Load4(v2978));
                float v2980 = v2979.x;
                float v2981 = WaveReadLaneFirst(v2980);
                float v2982 = v2979.y;
                float v2983 = WaveReadLaneFirst(v2982);
                float v2984 = v2979.z;
                float v2985 = WaveReadLaneFirst(v2984);
                float v2986 = (v2981 + v2949);
                float v2987 = (v2983 + v2948);
                float v2988 = (v2985 + v1303);
                float v2989 = (0.00200000009f * v2986);
                bool v2990 = (v2986 == 0.0f);
                float v2991 = (v2990 ? 0.0f : v2989);
                float v2992 = (0.00200000009f * v2987);
                bool v2993 = (v2987 == 0.0f);
                float v2994 = (v2993 ? 0.0f : v2992);
                float v2995 = (0.00100000005f * v2988);
                bool v2996 = (v2988 == 0.0f);
                float v2997 = (v2996 ? 0.0f : v2995);
                float v3004 = WaveReadLaneFirst(asfloat(h_t252_6));
                uint v3005 = asuint(v3004);
                uint v3006 = min(v3005, NULL_SLOT);
                float4 v3011 = h_Texture3D_float4(v3006).SampleLevel(s4, float3(v2991, v2994, v2997), 0.0f);
                float v3012 = v3011.x;
                float v3013 = (-0.0500000007f + v2976);
                uint v3014 = (v31 + 2704u);
                uint v3015 = min(v3014, 2147483584u);
                float4 v3016 = asfloat(h_ByteAddressBuffer(v32).Load4(v3015));
                float v3017 = v3016.w;
                float v3018 = WaveReadLaneFirst(v3017);
                float v3019 = (v1330 - v3013);
                float v3020 = (asfloat(0x80000000u) - v3019);
                float v3023 = (20.0f * v3020);
                float v3024 = (v3023 + 1.0f);
                float v3025 = saturate(v3024);
                float v3030 = (v3025 * v2966);
                float v3031 = (-0.75f + v3012);
                float v3032 = (v3031 * 4.0f);
                float v3033 = saturate(v3032);
                float v3034 = (asfloat(0x80000000u) - v3033);
                float v3035 = mad(v3030, v3018, v3034);
                float v3041 = (v3018 * v3030);
                float v3045 = max(0.0f, v3035);
                float _t136 = v3045;
                float _t137 = v3041;
                v3047 = _t136;
                v3048 = _t137;
                _t43 = 3046u;
            }
            if (_t43 == 3046u)
            {
                uint v3049 = (v31 + 736u);
                uint v3050 = min(v3049, 2147483584u);
                float4 v3051 = asfloat(h_ByteAddressBuffer(v32).Load4(v3050));
                float v3052 = v3051.x;
                v3053 = WaveReadLaneFirst(v3052);
                float v3054 = v3051.y;
                v3055 = WaveReadLaneFirst(v3054);
                bool v3056 = (0.0f < v3048);
                if (v3056) {
                    _t43 = 3058u;
                } else {
                    _t43 = 3057u;
                }
            }
            if (_t43 == 3057u)
            {
                float _t138 = v3047;
                float _t139 = v3055;
                float _t140 = v3053;
                v3195 = _t138;
                v3196 = _t139;
                v3197 = _t140;
                _t43 = 3194u;
            }
            if (_t43 == 3058u)
            {
                uint v3059 = (v31 + 2736u);
                uint v3060 = min(v3059, 2147483584u);
                float4 v3061 = asfloat(h_ByteAddressBuffer(v32).Load4(v3060));
                float v3062 = v3061.x;
                v3063 = WaveReadLaneFirst(v3062);
                float v3064 = v3061.y;
                v3065 = WaveReadLaneFirst(v3064);
                bool v3066 = (v3063 <= 0.0f);
                if (v3066) {
                    _t43 = 3193u;
                } else {
                    _t43 = 3067u;
                }
            }
            if (_t43 == 3067u)
            {
                uint v3071 = (v544 + 148u);
                float2 _cl7 = asfloat(h_ByteAddressBuffer(v534).Load2(v3071));
                float v3073 = _cl7.x;
                float v3074 = WaveReadLaneFirst(v3073);
                float v3080 = _cl7.y;
                float v3081 = WaveReadLaneFirst(v3080);
                uint v3085 = (v544 + 160u);
                float2 _cl8 = asfloat(h_ByteAddressBuffer(v534).Load2(v3085));
                float v3087 = _cl8.x;
                float v3088 = WaveReadLaneFirst(v3087);
                float v3094 = _cl8.y;
                float v3095 = WaveReadLaneFirst(v3094);
                v3096 = mad(v3074, v1302, v3088);
                v3097 = mad(v3081, v1301, v3095);
                float v3098 = (-0.5f + v3096);
                float v3099 = (-0.5f + v3097);
                float v3100 = abs(v3098);
                float v3101 = abs(v3099);
                float v3102 = max(v3100, v3101);
                float v3103 = (-0.5f + v3102);
                float v3104 = (-4.0f * v3103);
                bool v3105 = (v3103 == 0.0f);
                float v3106 = (v3105 ? 0.0f : v3104);
                v3107 = saturate(v3106);
                bool v3108 = (0.0f < v3107);
                if (v3108) {
                    _t43 = 3110u;
                } else {
                    _t43 = 3109u;
                }
            }
            if (_t43 == 3109u)
            {
                float _t141 = v3047;
                float _t142 = v3055;
                float _t143 = v3053;
                v3190 = _t141;
                v3191 = _t142;
                v3192 = _t143;
                _t43 = 3189u;
            }
            if (_t43 == 3110u)
            {
                float v3117 = WaveReadLaneFirst(asfloat(h_t252_20));
                uint v3118 = asuint(v3117);
                uint v3119 = min(v3118, NULL_SLOT);
                float4 v3124 = h_Texture2D_float4(v3119).SampleLevel(s6, float2(v3096, v3097), 0.0f);
                float v3125 = v3124.x;
                v3126 = (v1303 - v3125);
                bool v3127 = (0.0f < v3126);
                if (v3127) {
                    _t43 = 3129u;
                } else {
                    _t43 = 3128u;
                }
            }
            if (_t43 == 3128u)
            {
                float _t144 = v3047;
                float _t145 = v3055;
                float _t146 = v3053;
                v3190 = _t144;
                v3191 = _t145;
                v3192 = _t146;
                _t43 = 3189u;
            }
            if (_t43 == 3129u)
            {
                float v3130 = (asfloat(0x80000000u) - v3063);
                float v3131 = (1.0f / v3130);
                uint v3132 = asuint(v3131);
                float v3133 = (v3126 - v3063);
                float v3138 = (v3107 * v3048);
                uint v3139 = WaveReadLaneFirst(v3132);
                uint v3140 = (v3139 & 2147483647u);
                uint v3141 = (v3139 >> 23u);
                uint v3142 = (v3141 & 255u);
                uint v3143 = (v3139 & 8388607u);
                uint v3144 = (v3139 >> 31u);
                bool v3145 = (v3142 == 0u);
                bool v3146 = (v3142 == 255u);
                bool v3147 = (v3143 == 0u);
                uint v3148 = (v3139 & 4194304u);
                bool v3149 = (v3148 != 0u);
                uint v3150 = (v3147 ? 6u : 7u);
                uint v3151 = (v3145 ? v3150 : 8u);
                uint v3152 = (v3146 ? 9u : v3151);
                uint v3153 = (11u - v3152);
                bool v3154 = (v3144 != 0u);
                uint v3155 = (v3154 ? v3153 : v3152);
                uint v3156 = (v3149 ? 1u : 0u);
                bool v3157 = (v3143 != 0u);
                bool v3158 = (v3157 && v3146);
                uint v3159 = (v3158 ? v3156 : v3155);
                uint v3160 = (516u >> v3159);
                uint v3161 = (v3160 & 1u);
                bool v3162 = (v3161 != 0u);
                uint v3163 = (v3162 ? v3140 : v3139);
                float v3164 = asfloat(v3163);
                float v3165 = (v3164 * v3133);
                bool v3166 = (v3164 == 0.0f);
                bool v3167 = (v3133 == 0.0f);
                bool v3168 = (v3166 || v3167);
                float v3169 = (v3168 ? 0.0f : v3165);
                float v3170 = saturate(v3169);
                float v3172 = (-0.25f * v3107);
                float v3177 = (v3138 * v3170);
                float v3178 = mad(v3172, v3170, 1.25f);
                float v3179 = mad(v3065, v3177, v3047);
                float v3184 = (v3053 * v3178);
                float v3188 = (v3055 * v3178);
                float _t147 = v3179;
                float _t148 = v3188;
                float _t149 = v3184;
                v3190 = _t147;
                v3191 = _t148;
                v3192 = _t149;
                _t43 = 3189u;
            }
            if (_t43 == 3189u)
            {
                float _t150 = v3190;
                float _t151 = v3191;
                float _t152 = v3192;
                v3195 = _t150;
                v3196 = _t151;
                v3197 = _t152;
                _t43 = 3194u;
            }
            if (_t43 == 3193u)
            {
                float _t153 = v3047;
                float _t154 = v3055;
                float _t155 = v3053;
                v3195 = _t153;
                v3196 = _t154;
                v3197 = _t155;
                _t43 = 3194u;
            }
            if (_t43 == 3194u)
            {
                float v3198 = (v1300 - v1085);
                uint v3199 = (v31 + 496u);
                uint v3200 = min(v3199, 2147483584u);
                float4 v3201 = asfloat(h_ByteAddressBuffer(v32).Load4(v3200));
                float v3202 = v3201.x;
                v3203 = WaveReadLaneFirst(v3202);
                float v3204 = v3201.y;
                v3205 = WaveReadLaneFirst(v3204);
                float v3206 = v3201.z;
                float v3207 = WaveReadLaneFirst(v3206);
                v3208 = asuint(v3207);
                float v3209 = v3201.w;
                v3210 = WaveReadLaneFirst(v3209);
                uint v3211 = (v31 + 512u);
                uint v3212 = min(v3211, 2147483584u);
                float4 v3213 = asfloat(h_ByteAddressBuffer(v32).Load4(v3212));
                float v3214 = v3213.x;
                v3215 = WaveReadLaneFirst(v3214);
                float v3216 = v3213.y;
                v3217 = WaveReadLaneFirst(v3216);
                float v3218 = v3213.z;
                v3219 = WaveReadLaneFirst(v3218);
                float v3220 = v3213.w;
                float v3221 = WaveReadLaneFirst(v3220);
                uint v3222 = (v31 + 640u);
                uint v3223 = min(v3222, 2147483584u);
                float4 v3224 = asfloat(h_ByteAddressBuffer(v32).Load4(v3223));
                float v3225 = v3224.x;
                float v3226 = WaveReadLaneFirst(v3225);
                float v3227 = v3224.y;
                float v3228 = WaveReadLaneFirst(v3227);
                float v3229 = v3224.z;
                float v3230 = WaveReadLaneFirst(v3229);
                uint v3231 = (v31 + 832u);
                uint v3232 = min(v3231, 2147483584u);
                float4 v3233 = asfloat(h_ByteAddressBuffer(v32).Load4(v3232));
                float v3234 = v3233.x;
                float v3235 = WaveReadLaneFirst(v3234);
                float v3236 = v3233.y;
                float v3237 = WaveReadLaneFirst(v3236);
                float v3238 = v3233.z;
                float v3239 = WaveReadLaneFirst(v3238);
                uint v3240 = (v31 + 928u);
                uint v3241 = min(v3240, 2147483584u);
                float4 v3242 = asfloat(h_ByteAddressBuffer(v32).Load4(v3241));
                float v3243 = v3242.x;
                float v3244 = WaveReadLaneFirst(v3243);
                float v3245 = v3242.y;
                float v3246 = WaveReadLaneFirst(v3245);
                float v3247 = v3242.z;
                float v3248 = WaveReadLaneFirst(v3247);
                uint v3249 = (v31 + 2624u);
                uint v3250 = min(v3249, 2147483584u);
                float4 v3251 = asfloat(h_ByteAddressBuffer(v32).Load4(v3250));
                float v3252 = v3251.w;
                float v3253 = WaveReadLaneFirst(v3252);
                uint v3254 = (v31 + 2640u);
                uint v3255 = min(v3254, 2147483584u);
                float4 v3256 = asfloat(h_ByteAddressBuffer(v32).Load4(v3255));
                float v3257 = v3256.x;
                float v3258 = WaveReadLaneFirst(v3257);
                float v3263 = (v3235 * v3195);
                float v3268 = (v3237 * v3195);
                float v3273 = (v3239 * v3195);
                float v3275 = mad(v3235, v3195, v2920);
                v3276 = asuint(v3275);
                float v3277 = mad(v3237, v3195, v2919);
                v3278 = asuint(v3277);
                float v3279 = mad(v1300, v3253, v3258);
                float v3280 = saturate(v3279);
                float v3281 = mad(v3239, v3195, v2917);
                v3282 = asuint(v3281);
                float v3289 = max(v3263, v3268);
                float v3297 = max(v3289, v3273);
                v3298 = mad(v3244, v3195, v2914);
                v3299 = mad(v3246, v3195, v2915);
                v3300 = mad(v3248, v3195, v2916);
                float v3301 = (v3297 + v2924);
                float v3306 = (v3280 * v3297);
                v3307 = mad(v3297, v3197, v2926);
                v3308 = mad(v3297, v3196, v2925);
                v3309 = mad(v3228, v3297, v2923);
                v3310 = (v3301 + v2667);
                v3311 = mad(v3230, v3297, v2921);
                v3312 = mad(v3226, v3306, v2922);
                v3313 = mad(v1629, v3301, v1711);
                v3318 = (v3221 * v3301);
                v3319 = (v517 + v1302);
                v3320 = (v519 + v1301);
                v3321 = (v521 + v1303);
                float v3322 = (v3198 * v1242);
                bool v3323 = (v3198 == 0.0f);
                bool v3324 = (v1242 == 0.0f);
                bool v3325 = (v3323 || v3324);
                float v3326 = (v3325 ? 0.0f : v3322);
                v3327 = saturate(v3326);
                bool v3328 = (1.00000012f > v3327);
                if (v3328) {
                    _t43 = 3330u;
                } else {
                    _t43 = 3329u;
                }
            }
            if (_t43 == 3329u)
            {
                float _t156 = v3298;
                float _t157 = v3299;
                float _t158 = v3300;
                float _t159 = v1666;
                float _t160 = v1661;
                float _t161 = v1656;
                uint _t162 = v2664;
                uint _t163 = v2665;
                uint _t164 = v2666;
                uint _t165 = v3282;
                uint _t166 = v3278;
                uint _t167 = v3276;
                float _t168 = v3313;
                float _t169 = v3311;
                float _t170 = v3312;
                float _t171 = v3309;
                float _t172 = v3308;
                float _t173 = v3307;
                float _t174 = v3318;
                float _t175 = 0.0f;
                float _t176 = v3310;
                float _t177 = v3310;
                v4226 = _t156;
                v4227 = _t157;
                v4228 = _t158;
                v4229 = _t159;
                v4230 = _t160;
                v4231 = _t161;
                v4232 = _t162;
                v4233 = _t163;
                v4234 = _t164;
                v4235 = _t165;
                v4236 = _t166;
                v4237 = _t167;
                v4238 = _t168;
                v4239 = _t169;
                v4240 = _t170;
                v4241 = _t171;
                v4242 = _t172;
                v4243 = _t173;
                v4244 = _t174;
                v4245 = _t175;
                v4246 = _t176;
                v4247 = _t177;
                _t43 = 4225u;
            }
            if (_t43 == 3330u)
            {
                float v3333 = (32.0f * v3327);
                uint v3334 = uint(v3333);
                uint v3335 = (v3334 << 1u);
                uint v3336 = (v3334 << 2u);
                v3337 = (v3336 + v3335);
                uint v3338 = (5u + v3337);
                float v3345 = WaveReadLaneFirst(asfloat(h_t252_10));
                uint v3346 = asuint(v3345);
                v3347 = min(v3346, NULL_SLOT);
                uint4 v3350 = h_Texture3D_uint4(v3347).Load(int4(int(v860), int(v861), int(v3338), int(0u)));
                uint v3351 = v3350.x;
                v3352 = WaveActiveBitOr(v3351);
                bool v3353 = (v3352 == 0u);
                if (v3353) {
                    _t43 = 4224u;
                } else {
                    _t43 = 3354u;
                }
            }
            if (_t43 == 3354u)
            {
                uint v3355 = firstbithigh(v3352);
                v3356 = firstbitlow(v3352);
                v3357 = (31u - v3355);
                bool v3358 = (v3356 > v3357);
                if (v3358) {
                    _t43 = 4223u;
                } else {
                    _t43 = 3359u;
                }
            }
            if (_t43 == 3359u)
            {
                uint _t178 = 0u;
                float _t179 = v3298;
                float _t180 = v3299;
                float _t181 = v3300;
                float _t182 = v1666;
                float _t183 = v1661;
                float _t184 = v1656;
                uint _t185 = v2664;
                uint _t186 = v2665;
                uint _t187 = v2666;
                uint _t188 = v3282;
                uint _t189 = v3278;
                uint _t190 = v3276;
                float _t191 = v3313;
                float _t192 = v3311;
                float _t193 = v3312;
                float _t194 = v3309;
                float _t195 = v3308;
                float _t196 = v3307;
                float _t197 = v3318;
                float _t198 = 0.0f;
                float _t199 = v3310;
                float _t200 = v3310;
                uint _t201 = v3356;
                v3361 = _t178;
                v3362 = _t179;
                v3363 = _t180;
                v3364 = _t181;
                v3365 = _t182;
                v3366 = _t183;
                v3367 = _t184;
                v3368 = _t185;
                v3369 = _t186;
                v3370 = _t187;
                v3371 = _t188;
                v3372 = _t189;
                v3373 = _t190;
                v3374 = _t191;
                v3375 = _t192;
                v3376 = _t193;
                v3377 = _t194;
                v3378 = _t195;
                v3379 = _t196;
                v3380 = _t197;
                v3381 = _t198;
                v3382 = _t199;
                v3383 = _t200;
                v3384 = _t201;
                _t43 = 3360u;
            }
            if (_t43 == 3360u)
            {
                uint _t202 = 0u;
                for (;;)
                {
                    v3385 = WaveReadLaneFirst(v3384);
                    uint v3386 = (v3385 + v3337);
                    uint4 v3387 = h_Texture3D_uint4(v3347).Load(int4(int(v860), int(v861), int(v3386), int(0u)));
                    uint v3388 = v3387.x;
                    v3389 = WaveActiveBitOr(v3388);
                    bool v3390 = (v3389 == 0u);
                    if (v3390) {
                        _t202 = 4193u;
                    } else {
                        _t202 = 3391u;
                    }
                    if (_t202 == 3391u)
                    {
                        uint _t203 = 0u;
                        float _t204 = v3362;
                        float _t205 = v3363;
                        float _t206 = v3364;
                        float _t207 = v3365;
                        float _t208 = v3366;
                        float _t209 = v3367;
                        uint _t210 = v3368;
                        uint _t211 = v3369;
                        uint _t212 = v3370;
                        uint _t213 = v3371;
                        uint _t214 = v3372;
                        uint _t215 = v3373;
                        float _t216 = v3374;
                        float _t217 = v3375;
                        float _t218 = v3376;
                        float _t219 = v3377;
                        float _t220 = v3378;
                        float _t221 = v3379;
                        float _t222 = v3380;
                        float _t223 = v3381;
                        float _t224 = v3382;
                        float _t225 = v3383;
                        uint _t226 = v3389;
                        v3393 = _t203;
                        v3394 = _t204;
                        v3395 = _t205;
                        v3396 = _t206;
                        v3397 = _t207;
                        v3398 = _t208;
                        v3399 = _t209;
                        v3400 = _t210;
                        v3401 = _t211;
                        v3402 = _t212;
                        v3403 = _t213;
                        v3404 = _t214;
                        v3405 = _t215;
                        v3406 = _t216;
                        v3407 = _t217;
                        v3408 = _t218;
                        v3409 = _t219;
                        v3410 = _t220;
                        v3411 = _t221;
                        v3412 = _t222;
                        v3413 = _t223;
                        v3414 = _t224;
                        v3415 = _t225;
                        v3416 = _t226;
                        _t202 = 3392u;
                    }
                    if (_t202 == 3392u)
                    {
                        uint _t227 = 0u;
                        for (;;)
                        {
                            v3417 = WaveReadLaneFirst(v3416);
                            uint v3418 = (v3385 << 5u);
                            uint v3419 = firstbitlow(v3417);
                            uint v3420 = (v3419 + v3418);
                            uint v3421 = (v3419 & 31u);
                            uint v3422 = (v3420 << 1u);
                            v3423 = (v3420 * 9u);
                            uint v3424 = (v3422 | 1u);
                            uint v3425 = (v3423 + 2u);
                            uint v3426 = (v3423 + 7u);
                            uint v3427 = (v3425 << 4u);
                            uint v3428 = (v3426 << 4u);
                            v3429 = (1u << v3421);
                            float v3436 = WaveReadLaneFirst(asfloat(h_t252_7));
                            uint v3437 = asuint(v3436);
                            uint v3438 = min(v3437, NULL_SLOT);
                            uint v3441 = min(v3422, 134217727u);
                            float4 v3442 = h_Buffer_float4(v3438).Load(int(v3441));
                            float v3443 = v3442.x;
                            v3444 = WaveReadLaneFirst(v3443);
                            float v3445 = v3442.y;
                            v3446 = WaveReadLaneFirst(v3445);
                            float v3447 = v3442.z;
                            v3448 = WaveReadLaneFirst(v3447);
                            uint v3449 = min(v3424, 134217727u);
                            float4 v3450 = h_Buffer_float4(v3438).Load(int(v3449));
                            float v3451 = v3450.x;
                            v3452 = WaveReadLaneFirst(v3451);
                            float v3453 = v3450.y;
                            v3454 = WaveReadLaneFirst(v3453);
                            float v3455 = v3450.z;
                            v3456 = WaveReadLaneFirst(v3455);
                            uint v3457 = (v3427 & 4294967292u);
                            uint v3458 = (v817 + v3457);
                            uint v3459 = min(v3458, 2147483584u);
                            float4 v3460 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3459)), 0.0f, 0.0f, 0.0f);
                            float v3461 = v3460.x;
                            float v3462 = WaveReadLaneFirst(v3461);
                            uint v3463 = (v3427 + 4u);
                            uint v3464 = (v3463 & 4294967292u);
                            uint v3465 = (v817 + v3464);
                            uint v3466 = min(v3465, 2147483584u);
                            float4 v3467 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3466)), 0.0f, 0.0f, 0.0f);
                            float v3468 = v3467.x;
                            float v3469 = WaveReadLaneFirst(v3468);
                            uint v3470 = (v3427 + 8u);
                            uint v3471 = (v3470 & 4294967292u);
                            uint v3472 = (v817 + v3471);
                            uint v3473 = min(v3472, 2147483584u);
                            float4 v3474 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3473)), 0.0f, 0.0f, 0.0f);
                            float v3475 = v3474.x;
                            float v3476 = WaveReadLaneFirst(v3475);
                            uint v3477 = (v3427 + 12u);
                            uint v3478 = (v3477 & 4294967292u);
                            uint v3479 = (v817 + v3478);
                            uint v3480 = min(v3479, 2147483584u);
                            float4 v3481 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3480)), 0.0f, 0.0f, 0.0f);
                            float v3482 = v3481.x;
                            float v3483 = WaveReadLaneFirst(v3482);
                            v3484 = asuint(v3483);
                            uint v3485 = (v3427 + 16u);
                            uint v3486 = (v3485 & 4294967292u);
                            uint v3487 = (v817 + v3486);
                            uint v3488 = min(v3487, 2147483584u);
                            float4 v3489 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3488)), 0.0f, 0.0f, 0.0f);
                            float v3490 = v3489.x;
                            float v3491 = WaveReadLaneFirst(v3490);
                            v3492 = asuint(v3491);
                            uint v3493 = (v3427 + 20u);
                            uint v3494 = (v3493 & 4294967292u);
                            uint v3495 = (v817 + v3494);
                            uint v3496 = min(v3495, 2147483584u);
                            float4 v3497 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3496)), 0.0f, 0.0f, 0.0f);
                            float v3498 = v3497.x;
                            float v3499 = WaveReadLaneFirst(v3498);
                            v3500 = asuint(v3499);
                            uint v3501 = (v3427 + 24u);
                            uint v3502 = (v3501 & 4294967292u);
                            uint v3503 = (v817 + v3502);
                            uint v3504 = min(v3503, 2147483584u);
                            float4 v3505 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3504)), 0.0f, 0.0f, 0.0f);
                            float v3506 = v3505.x;
                            float v3507 = WaveReadLaneFirst(v3506);
                            v3508 = asuint(v3507);
                            uint v3509 = (v3427 + 28u);
                            uint v3510 = (v3509 & 4294967292u);
                            uint v3511 = (v817 + v3510);
                            uint v3512 = min(v3511, 2147483584u);
                            float4 v3513 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3512)), 0.0f, 0.0f, 0.0f);
                            float v3514 = v3513.x;
                            float v3515 = WaveReadLaneFirst(v3514);
                            v3516 = asuint(v3515);
                            uint v3517 = (v3428 & 4294967292u);
                            uint v3518 = (v817 + v3517);
                            uint v3519 = min(v3518, 2147483584u);
                            float4 v3520 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3519)), 0.0f, 0.0f, 0.0f);
                            float v3521 = v3520.x;
                            float v3522 = WaveReadLaneFirst(v3521);
                            uint v3523 = (v3428 + 4u);
                            uint v3524 = (v3523 & 4294967292u);
                            uint v3525 = (v817 + v3524);
                            uint v3526 = min(v3525, 2147483584u);
                            float4 v3527 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3526)), 0.0f, 0.0f, 0.0f);
                            float v3528 = v3527.x;
                            float v3529 = WaveReadLaneFirst(v3528);
                            uint v3530 = (v3428 + 8u);
                            uint v3531 = (v3530 & 4294967292u);
                            uint v3532 = (v817 + v3531);
                            uint v3533 = min(v3532, 2147483584u);
                            float4 v3534 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3533)), 0.0f, 0.0f, 0.0f);
                            float v3535 = v3534.x;
                            float v3536 = WaveReadLaneFirst(v3535);
                            uint v3537 = (v3428 + 12u);
                            uint v3538 = (v3537 & 4294967292u);
                            uint v3539 = (v817 + v3538);
                            uint v3540 = min(v3539, 2147483584u);
                            float4 v3541 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3540)), 0.0f, 0.0f, 0.0f);
                            float v3542 = v3541.x;
                            v3543 = WaveReadLaneFirst(v3542);
                            uint v3544 = (v3428 + 16u);
                            uint v3545 = (v3544 & 4294967292u);
                            uint v3546 = (v817 + v3545);
                            uint v3547 = min(v3546, 2147483584u);
                            float4 v3548 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3547)), 0.0f, 0.0f, 0.0f);
                            float v3549 = v3548.x;
                            float v3550 = WaveReadLaneFirst(v3549);
                            uint v3551 = (v3428 + 20u);
                            uint v3552 = (v3551 & 4294967292u);
                            uint v3553 = (v817 + v3552);
                            uint v3554 = min(v3553, 2147483584u);
                            float4 v3555 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3554)), 0.0f, 0.0f, 0.0f);
                            float v3556 = v3555.x;
                            float v3557 = WaveReadLaneFirst(v3556);
                            uint v3558 = (v3428 + 24u);
                            uint v3559 = (v3558 & 4294967292u);
                            uint v3560 = (v817 + v3559);
                            uint v3561 = min(v3560, 2147483584u);
                            float4 v3562 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3561)), 0.0f, 0.0f, 0.0f);
                            float v3563 = v3562.x;
                            float v3564 = WaveReadLaneFirst(v3563);
                            uint v3565 = (v3428 + 28u);
                            uint v3566 = (v3565 & 4294967292u);
                            uint v3567 = (v817 + v3566);
                            uint v3568 = min(v3567, 2147483584u);
                            float4 v3569 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3568)), 0.0f, 0.0f, 0.0f);
                            float v3570 = v3569.x;
                            v3571 = WaveReadLaneFirst(v3570);
                            uint v3572 = (v3428 + 32u);
                            uint v3573 = (v3572 & 4294967292u);
                            uint v3574 = (v817 + v3573);
                            uint v3575 = min(v3574, 2147483584u);
                            float4 v3576 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3575)), 0.0f, 0.0f, 0.0f);
                            float v3577 = v3576.x;
                            float v3578 = WaveReadLaneFirst(v3577);
                            uint v3579 = (v3428 + 36u);
                            uint v3580 = (v3579 & 4294967292u);
                            uint v3581 = (v817 + v3580);
                            uint v3582 = min(v3581, 2147483584u);
                            float4 v3583 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3582)), 0.0f, 0.0f, 0.0f);
                            float v3584 = v3583.x;
                            float v3585 = WaveReadLaneFirst(v3584);
                            uint v3586 = (v3428 + 40u);
                            uint v3587 = (v3586 & 4294967292u);
                            uint v3588 = (v817 + v3587);
                            uint v3589 = min(v3588, 2147483584u);
                            float4 v3590 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3589)), 0.0f, 0.0f, 0.0f);
                            float v3591 = v3590.x;
                            float v3592 = WaveReadLaneFirst(v3591);
                            uint v3593 = (v3428 + 44u);
                            uint v3594 = (v3593 & 4294967292u);
                            uint v3595 = (v817 + v3594);
                            uint v3596 = min(v3595, 2147483584u);
                            float4 v3597 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3596)), 0.0f, 0.0f, 0.0f);
                            float v3598 = v3597.x;
                            v3599 = WaveReadLaneFirst(v3598);
                            uint v3600 = (v3428 + 48u);
                            uint v3601 = (v3600 & 4294967292u);
                            uint v3602 = (v817 + v3601);
                            uint v3603 = min(v3602, 2147483584u);
                            float4 v3604 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3603)), 0.0f, 0.0f, 0.0f);
                            float v3605 = v3604.x;
                            float v3606 = WaveReadLaneFirst(v3605);
                            uint v3607 = (v3428 + 52u);
                            uint v3608 = (v3607 & 4294967292u);
                            uint v3609 = (v817 + v3608);
                            uint v3610 = min(v3609, 2147483584u);
                            float4 v3611 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3610)), 0.0f, 0.0f, 0.0f);
                            float v3612 = v3611.x;
                            float v3613 = WaveReadLaneFirst(v3612);
                            uint v3614 = (v3428 + 56u);
                            uint v3615 = (v3614 & 4294967292u);
                            uint v3616 = (v817 + v3615);
                            uint v3617 = min(v3616, 2147483584u);
                            float4 v3618 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3617)), 0.0f, 0.0f, 0.0f);
                            float v3619 = v3618.x;
                            float v3620 = WaveReadLaneFirst(v3619);
                            uint v3621 = (v3428 + 60u);
                            uint v3622 = (v3621 & 4294967292u);
                            uint v3623 = (v817 + v3622);
                            uint v3624 = min(v3623, 2147483584u);
                            float4 v3625 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3624)), 0.0f, 0.0f, 0.0f);
                            float v3626 = v3625.x;
                            float v3627 = WaveReadLaneFirst(v3626);
                            float v3628 = (v3319 - v3462);
                            float v3629 = (v3320 - v3469);
                            float v3630 = (v3321 - v3476);
                            bool v3631 = (v3620 < 0.0f);
                            bool v3632 = (v3620 > 0.0f);
                            bool v3633 = (v3631 || v3632);
                            float v3634 = (v3536 * v3628);
                            bool v3635 = (v3536 == 0.0f);
                            bool v3636 = (v3628 == 0.0f);
                            bool v3637 = (v3635 || v3636);
                            float v3638 = (v3637 ? 0.0f : v3634);
                            float v3639 = (v3529 * v3628);
                            bool v3640 = (v3529 == 0.0f);
                            bool v3641 = (v3640 || v3636);
                            float v3642 = (v3641 ? 0.0f : v3639);
                            float v3643 = (v3522 * v3628);
                            bool v3644 = (v3522 == 0.0f);
                            bool v3645 = (v3644 || v3636);
                            float v3646 = (v3645 ? 0.0f : v3643);
                            uint v3647 = ((v3516 >> 2u) & 1u);
                            float v3648 = mad(v3564, v3629, v3638);
                            float v3649 = mad(v3557, v3629, v3642);
                            float v3650 = mad(v3550, v3629, v3646);
                            bool v3651 = (v3647 != 1u);
                            float v3652 = (v3633 ? v3620 : 9.99999975e-05f);
                            float v3653 = (v3652 + v3652);
                            float v3654 = mad(v3592, v3630, v3648);
                            float v3655 = mad(v3585, v3630, v3649);
                            float v3656 = mad(v3578, v3630, v3650);
                            float v3657 = (1.0f / v3653);
                            float v3658 = mad(v3613, v3654, 1.0f);
                            float v3659 = (4.0f * v3655);
                            bool v3660 = (v3655 == 0.0f);
                            float v3661 = (v3660 ? 0.0f : v3659);
                            float v3662 = (asfloat(0x80000000u) - v3620);
                            float v3663 = mad(v3662, v3655, v3658);
                            float v3664 = (v3663 * v3663);
                            float v3665 = mad(v3652, v3661, v3664);
                            float v3666 = sqrt(v3665);
                            float v3667 = (v3666 - v3663);
                            float v3668 = (v3667 * v3657);
                            bool v3669 = (v3667 == 0.0f);
                            bool v3670 = (v3657 == 0.0f);
                            bool v3671 = (v3669 || v3670);
                            v3672 = (v3671 ? 0.0f : v3668);
                            v3673 = asuint(v3672);
                            float v3674 = mad(v3672, v3620, 1.0f);
                            float v3675 = mad(v3672, v3627, 1.0f);
                            float v3676 = (1.0f / v3674);
                            float v3677 = (v3654 * v3676);
                            bool v3678 = (v3654 == 0.0f);
                            bool v3679 = (v3676 == 0.0f);
                            bool v3680 = (v3678 || v3679);
                            v3681 = (v3680 ? 0.0f : v3677);
                            v3682 = asuint(v3681);
                            float v3683 = mad(v3606, v3681, v3675);
                            float v3684 = (1.0f / v3683);
                            float v3685 = (v3656 * v3684);
                            bool v3686 = (v3656 == 0.0f);
                            bool v3687 = (v3684 == 0.0f);
                            bool v3688 = (v3686 || v3687);
                            v3689 = (v3688 ? 0.0f : v3685);
                            v3690 = asuint(v3689);
                            if (v3651) {
                                _t227 = 3695u;
                            } else {
                                _t227 = 3691u;
                            }
                            if (_t227 == 3691u)
                            {
                                uint v3692 = (2147483647u & v3690);
                                uint v3693 = (2147483647u & v3673);
                                uint v3694 = (2147483647u & v3682);
                                uint _t228 = v3694;
                                uint _t229 = v3693;
                                uint _t230 = v3692;
                                v3702 = _t228;
                                v3703 = _t229;
                                v3704 = _t230;
                                _t227 = 3701u;
                            }
                            if (_t227 == 3695u)
                            {
                                float v3696 = (v3672 * v3672);
                                float v3697 = mad(v3681, v3681, v3696);
                                float v3698 = mad(v3689, v3689, v3697);
                                float v3699 = sqrt(v3698);
                                uint v3700 = asuint(v3699);
                                uint _t231 = v3700;
                                uint _t232 = v3700;
                                uint _t233 = v3700;
                                v3702 = _t231;
                                v3703 = _t232;
                                v3704 = _t233;
                                _t227 = 3701u;
                            }
                            if (_t227 == 3701u)
                            {
                                v3705 = (v3429 ^ v3417);
                                float v3706 = asfloat(v3704);
                                float v3707 = (asfloat(0x80000000u) - v3706);
                                float v3708 = mad(v3543, v3707, v3543);
                                float v3709 = saturate(v3708);
                                float v3710 = asfloat(v3703);
                                float v3711 = (asfloat(0x80000000u) - v3710);
                                float v3712 = mad(v3571, v3711, v3571);
                                float v3713 = saturate(v3712);
                                uint v3714 = (v3484 >> 16u);
                                float v3715 = asfloat(v3702);
                                float v3716 = (asfloat(0x80000000u) - v3715);
                                float v3717 = mad(v3599, v3716, v3599);
                                float v3718 = saturate(v3717);
                                uint16_t v3719 = uint16_t(v3714);
                                float16_t v3720 = asfloat16(v3719);
                                float v3721 = float(v3720);
                                float v3722 = log2(v3709);
                                uint v3723 = (v3423 + 6u);
                                uint16_t v3724 = uint16_t(v3484);
                                float16_t v3725 = asfloat16(v3724);
                                float v3726 = float(v3725);
                                uint v3727 = (v3723 << 4u);
                                uint v3728 = (v3516 >> 16u);
                                float v3729 = log2(v3713);
                                uint v3730 = (v3727 | 12u);
                                uint16_t v3731 = uint16_t(v3728);
                                float16_t v3732 = asfloat16(v3731);
                                float v3733 = float(v3732);
                                uint v3734 = (v3730 & 4294967292u);
                                uint v3735 = (v817 + v3734);
                                uint v3736 = min(v3735, 2147483584u);
                                float4 v3737 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3736)), 0.0f, 0.0f, 0.0f);
                                float v3738 = v3737.x;
                                float v3739 = WaveReadLaneFirst(v3738);
                                uint v3740 = asuint(v3739);
                                uint v3741 = (v3500 >> 16u);
                                float v3742 = log2(v3718);
                                float v3743 = (v3721 * v3722);
                                bool v3744 = (v3721 == 0.0f);
                                bool v3745 = (v3722 == 0.0f);
                                bool v3746 = (v3744 || v3745);
                                float v3747 = (v3746 ? 0.0f : v3743);
                                float v3748 = (v3726 * v3729);
                                bool v3749 = (v3726 == 0.0f);
                                bool v3750 = (v3729 == 0.0f);
                                bool v3751 = (v3749 || v3750);
                                float v3752 = (v3751 ? 0.0f : v3748);
                                float v3753 = exp2(v3747);
                                float v3754 = saturate(v3753);
                                float v3755 = (v3733 * v3742);
                                bool v3756 = (v3733 == 0.0f);
                                bool v3757 = (v3742 == 0.0f);
                                bool v3758 = (v3756 || v3757);
                                float v3759 = (v3758 ? 0.0f : v3755);
                                float v3760 = exp2(v3752);
                                float v3761 = saturate(v3760);
                                uint16_t v3762 = uint16_t(v3500);
                                float16_t v3763 = asfloat16(v3762);
                                v3764 = float(v3763);
                                float v3767 = (0.00392156886f * v3754);
                                float v3768 = exp2(v3759);
                                float v3769 = saturate(v3768);
                                uint16_t v3770 = uint16_t(v3741);
                                float16_t v3771 = asfloat16(v3770);
                                v3772 = float(v3771);
                                uint v3773 = (v3740 & 255u);
                                float v3774 = float(v3773);
                                bool v3775 = (0.0f == v3764);
                                float v3780 = (v3767 * v3761);
                                bool v3781 = (10000.0f <= v3772);
                                float v3786 = (v3780 * v3769);
                                uint v3787 = (v3423 + 4u);
                                v3792 = (v3774 * v3786);
                                v3793 = (v3787 << 4u);
                                bool v3794 = (v3781 || v3775);
                                if (v3794) {
                                    _t227 = 3895u;
                                } else {
                                    _t227 = 3795u;
                                }
                            }
                            if (_t227 == 3795u)
                            {
                                uint v3796 = (v3793 & 4294967292u);
                                uint v3797 = (v817 + v3796);
                                uint v3798 = min(v3797, 2147483584u);
                                float4 v3799 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3798)), 0.0f, 0.0f, 0.0f);
                                float v3800 = v3799.x;
                                float v3801 = WaveReadLaneFirst(v3800);
                                uint v3802 = asuint(v3801);
                                uint v3803 = (v3793 + 4u);
                                uint v3804 = (v3803 & 4294967292u);
                                uint v3805 = (v817 + v3804);
                                uint v3806 = min(v3805, 2147483584u);
                                float4 v3807 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3806)), 0.0f, 0.0f, 0.0f);
                                float v3808 = v3807.x;
                                float v3809 = WaveReadLaneFirst(v3808);
                                uint v3810 = asuint(v3809);
                                uint v3811 = (v3793 + 12u);
                                uint v3812 = (v3811 & 4294967292u);
                                uint v3813 = (v817 + v3812);
                                uint v3814 = min(v3813, 2147483584u);
                                float4 v3815 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3814)), 0.0f, 0.0f, 0.0f);
                                float v3816 = v3815.x;
                                float v3817 = WaveReadLaneFirst(v3816);
                                uint v3818 = asuint(v3817);
                                uint v3819 = (v3810 >> 16u);
                                uint v3820 = (v3818 >> 16u);
                                uint v3821 = (v3802 >> 16u);
                                uint16_t v3822 = uint16_t(v3818);
                                float16_t v3823 = asfloat16(v3822);
                                float v3824 = float(v3823);
                                uint16_t v3825 = uint16_t(v3810);
                                float16_t v3826 = asfloat16(v3825);
                                float v3827 = float(v3826);
                                uint16_t v3828 = uint16_t(v3802);
                                float16_t v3829 = asfloat16(v3828);
                                float v3830 = float(v3829);
                                uint16_t v3831 = uint16_t(v3821);
                                float16_t v3832 = asfloat16(v3831);
                                float v3833 = float(v3832);
                                uint16_t v3834 = uint16_t(v3819);
                                float16_t v3835 = asfloat16(v3834);
                                float v3836 = float(v3835);
                                uint16_t v3837 = uint16_t(v3820);
                                float16_t v3838 = asfloat16(v3837);
                                float v3839 = float(v3838);
                                float v3840 = mad(v3824, v3681, v3827);
                                float v3841 = mad(v3833, v3689, v3830);
                                float v3842 = mad(v3839, v3672, v3836);
                                float v3849 = WaveReadLaneFirst(asfloat(h_t252_6));
                                uint v3850 = asuint(v3849);
                                uint v3851 = min(v3850, NULL_SLOT);
                                float4 v3856 = h_Texture3D_float4(v3851).SampleLevel(s4, float3(v3841, v3842, v3840), 0.0f);
                                float v3857 = v3856.x;
                                float v3858 = (-1.0f + v3792);
                                float v3859 = mad(v3857, v3772, v3764);
                                float v3860 = saturate(v3859);
                                float v3861 = (1.0f / v3860);
                                uint v3862 = asuint(v3861);
                                float v3863 = (v3858 + v3860);
                                uint v3864 = (2147483647u & v3862);
                                uint v3865 = (v3862 >> 23u);
                                uint v3866 = (v3865 & 255u);
                                uint v3867 = (v3862 & 8388607u);
                                uint v3868 = (v3862 >> 31u);
                                bool v3869 = (v3866 == 0u);
                                bool v3870 = (v3866 == 255u);
                                bool v3871 = (v3867 == 0u);
                                uint v3872 = (v3862 & 4194304u);
                                bool v3873 = (v3872 != 0u);
                                uint v3874 = (v3871 ? 6u : 7u);
                                uint v3875 = (v3869 ? v3874 : 8u);
                                uint v3876 = (v3870 ? 9u : v3875);
                                uint v3877 = (11u - v3876);
                                bool v3878 = (v3868 != 0u);
                                uint v3879 = (v3878 ? v3877 : v3876);
                                uint v3880 = (v3873 ? 1u : 0u);
                                bool v3881 = (v3867 != 0u);
                                bool v3882 = (v3881 && v3870);
                                uint v3883 = (v3882 ? v3880 : v3879);
                                uint v3884 = (516u >> v3883);
                                uint v3885 = (v3884 & 1u);
                                bool v3886 = (v3885 != 0u);
                                uint v3887 = (v3886 ? v3864 : v3862);
                                float v3888 = asfloat(v3887);
                                float v3893 = (v3888 * v3863);
                                float v3894 = saturate(v3893);
                                v3897 = v3894;
                                _t227 = 3896u;
                            }
                            if (_t227 == 3895u)
                            {
                                v3897 = v3792;
                                _t227 = 3896u;
                            }
                            if (_t227 == 3896u)
                            {
                                uint v3898 = (v3423 + 5u);
                                uint v3899 = (v3793 + 8u);
                                uint v3900 = (v3898 << 4u);
                                v3905 = (v3444 * v3897);
                                uint v3907 = (v3900 | 12u);
                                v3911 = (v3446 * v3897);
                                v3916 = (v3448 * v3897);
                                v3921 = (v3452 * v3897);
                                v3925 = (v3454 * v3897);
                                v3929 = (v3456 * v3897);
                                float v3936 = max(v3905, v3911);
                                v3944 = max(v3936, v3916);
                                uint16_t v3945 = uint16_t(v3492);
                                float16_t v3946 = asfloat16(v3945);
                                float v3947 = float(v3946);
                                uint v3948 = (v3899 & 4294967292u);
                                uint v3949 = (v817 + v3948);
                                uint v3950 = min(v3949, 2147483584u);
                                float4 v3951 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3950)), 0.0f, 0.0f, 0.0f);
                                float v3952 = v3951.x;
                                float v3953 = WaveReadLaneFirst(v3952);
                                uint v3954 = asuint(v3953);
                                uint v3955 = (v3907 & 4294967292u);
                                uint v3956 = (v817 + v3955);
                                uint v3957 = min(v3956, 2147483584u);
                                float4 v3958 = float4(asfloat(h_ByteAddressBuffer(v818).Load(v3957)), 0.0f, 0.0f, 0.0f);
                                float v3959 = v3958.x;
                                float v3960 = WaveReadLaneFirst(v3959);
                                uint v3961 = asuint(v3960);
                                uint v3962 = (v3508 >> 8u);
                                uint v3963 = (v3962 & 255u);
                                float v3964 = float(v3963);
                                uint v3965 = (v3508 & 255u);
                                float v3966 = float(v3965);
                                uint v3967 = ((v3516 >> 3u) & 31u);
                                uint v3968 = (v3508 >> 16u);
                                uint v3969 = ((v3516 >> 8u) & 31u);
                                uint v3970 = (v3967 & 255u);
                                float v3971 = float(v3970);
                                uint16_t v3972 = uint16_t(v3968);
                                float16_t v3973 = asfloat16(v3972);
                                float v3974 = float(v3973);
                                float v3977 = (0.00392156886f * v3966);
                                uint v3978 = (v3969 & 255u);
                                float v3979 = float(v3978);
                                float v3982 = (0.00392156886f * v3964);
                                v3987 = (v3947 * v3944);
                                v3990 = (0.0322580636f * v3971);
                                v3994 = (v3974 * v3944);
                                v3997 = (0.0322580636f * v3979);
                                v4001 = (v3982 * v3944);
                                v4005 = (v3977 * v3944);
                                uint v4006 = ((v3516 >> 0u) & 3u);
                                uint16_t v4007 = uint16_t(v3954);
                                float16_t v4008 = asfloat16(v4007);
                                float v4009 = float(v4008);
                                uint v4010 = (v3961 >> 16u);
                                uint16_t v4011 = uint16_t(v3961);
                                float16_t v4012 = asfloat16(v4011);
                                float v4013 = float(v4012);
                                uint16_t v4014 = uint16_t(v4010);
                                float16_t v4015 = asfloat16(v4014);
                                float v4016 = float(v4015);
                                bool v4017 = (v4006 == 0u);
                                v4021 = (v4013 * v3944);
                                v4025 = (v4016 * v3944);
                                v4029 = (v4009 * v3944);
                                if (v4017) {
                                    _t227 = 4141u;
                                } else {
                                    _t227 = 4030u;
                                }
                            }
                            if (_t227 == 4030u)
                            {
                                float v4031 = (1.0f - v3792);
                                float v4032 = asfloat(v3405);
                                float v4033 = (v3905 - v4032);
                                float v4034 = asfloat(v3404);
                                float v4035 = (v3911 - v4034);
                                float v4036 = asfloat(v3403);
                                float v4037 = (v3916 - v4036);
                                float v4038 = (v3921 - v3394);
                                float v4039 = (v3925 - v3395);
                                float v4040 = (v3929 - v3396);
                                float v4041 = (v3987 - v3415);
                                float v4042 = (v3994 - v3406);
                                float v4043 = (v4001 - v3409);
                                float v4044 = (v4005 - v3408);
                                float v4045 = (v4025 - v3411);
                                float v4046 = (v4021 - v3410);
                                float v4047 = (v4029 - v3412);
                                float v4048 = (v3944 - v3414);
                                float v4053 = (v4033 * v3792);
                                float v4057 = (v4035 * v3792);
                                float v4061 = (v4037 * v3792);
                                float v4062 = asfloat(v3402);
                                float v4067 = (v4031 * v4062);
                                uint v4068 = asuint(v4067);
                                float v4069 = asfloat(v3401);
                                float v4073 = (v4031 * v4069);
                                uint v4074 = asuint(v4073);
                                float v4075 = asfloat(v3400);
                                float v4079 = (v4031 * v4075);
                                uint v4080 = asuint(v4079);
                                float v4084 = (v4031 * v3399);
                                float v4088 = (v4031 * v3398);
                                float v4092 = (v4031 * v3397);
                                float v4096 = (v4031 * v3407);
                                float v4100 = (v4038 * v3792);
                                float v4104 = (v4039 * v3792);
                                float v4108 = (v4040 * v3792);
                                float v4112 = (v4041 * v3792);
                                float v4116 = (v4042 * v3792);
                                float v4120 = (v4043 * v3792);
                                float v4124 = (v4044 * v3792);
                                float v4128 = (v4045 * v3792);
                                float v4132 = (v4046 * v3792);
                                float v4136 = (v4047 * v3792);
                                float v4140 = (v4048 * v3792);
                                float _t234 = v4092;
                                float _t235 = v4088;
                                float _t236 = v4084;
                                uint _t237 = v4080;
                                uint _t238 = v4074;
                                uint _t239 = v4068;
                                float _t240 = v4096;
                                float _t241 = v4100;
                                float _t242 = v4104;
                                float _t243 = v4108;
                                float _t244 = v4140;
                                float _t245 = v4057;
                                float _t246 = v4061;
                                float _t247 = v4053;
                                float _t248 = v4112;
                                float _t249 = v4116;
                                float _t250 = v4120;
                                float _t251 = v4124;
                                float _t252 = v4132;
                                float _t253 = v4128;
                                float _t254 = v4136;
                                v4143 = _t234;
                                v4144 = _t235;
                                v4145 = _t236;
                                v4146 = _t237;
                                v4147 = _t238;
                                v4148 = _t239;
                                v4149 = _t240;
                                v4150 = _t241;
                                v4151 = _t242;
                                v4152 = _t243;
                                v4153 = _t244;
                                v4154 = _t245;
                                v4155 = _t246;
                                v4156 = _t247;
                                v4157 = _t248;
                                v4158 = _t249;
                                v4159 = _t250;
                                v4160 = _t251;
                                v4161 = _t252;
                                v4162 = _t253;
                                v4163 = _t254;
                                _t227 = 4142u;
                            }
                            if (_t227 == 4141u)
                            {
                                float _t255 = v3397;
                                float _t256 = v3398;
                                float _t257 = v3399;
                                uint _t258 = v3400;
                                uint _t259 = v3401;
                                uint _t260 = v3402;
                                float _t261 = v3407;
                                float _t262 = v3921;
                                float _t263 = v3925;
                                float _t264 = v3929;
                                float _t265 = v3944;
                                float _t266 = v3911;
                                float _t267 = v3916;
                                float _t268 = v3905;
                                float _t269 = v3987;
                                float _t270 = v3994;
                                float _t271 = v4001;
                                float _t272 = v4005;
                                float _t273 = v4021;
                                float _t274 = v4025;
                                float _t275 = v4029;
                                v4143 = _t255;
                                v4144 = _t256;
                                v4145 = _t257;
                                v4146 = _t258;
                                v4147 = _t259;
                                v4148 = _t260;
                                v4149 = _t261;
                                v4150 = _t262;
                                v4151 = _t263;
                                v4152 = _t264;
                                v4153 = _t265;
                                v4154 = _t266;
                                v4155 = _t267;
                                v4156 = _t268;
                                v4157 = _t269;
                                v4158 = _t270;
                                v4159 = _t271;
                                v4160 = _t272;
                                v4161 = _t273;
                                v4162 = _t274;
                                v4163 = _t275;
                                _t227 = 4142u;
                            }
                            if (_t227 == 4142u)
                            {
                                float v4164 = asfloat(v3403);
                                float v4165 = (v4164 + v4155);
                                v4166 = asuint(v4165);
                                float v4167 = asfloat(v3404);
                                float v4168 = (v4167 + v4154);
                                v4169 = asuint(v4168);
                                float v4170 = (v3413 - v3990);
                                float v4171 = (v3990 - v3413);
                                float v4172 = asfloat(v3405);
                                float v4173 = (v4172 + v4156);
                                v4174 = asuint(v4173);
                                v4175 = (v3410 + v4161);
                                v4176 = (v3411 + v4162);
                                v4177 = (v3412 + v4163);
                                float v4178 = mad(v3997, v4170, v4171);
                                v4179 = (v3409 + v4159);
                                v4180 = (v3408 + v4160);
                                v4181 = (v3415 + v4157);
                                v4182 = (v3406 + v4158);
                                v4183 = (v3396 + v4152);
                                v4184 = (v3395 + v4151);
                                v4185 = (v3394 + v4150);
                                v4186 = (v4153 + v3414);
                                v4187 = mad(v4178, v3792, v3413);
                                bool v4188 = (v3417 == v3429);
                                if (v4188) {
                                    break;
                                } else {
                                    _t227 = 4189u;
                                }
                            }
                            if (_t227 == 4189u)
                            {
                                uint v4190 = (v3393 + 1u);
                                bool v4191 = (v4190 < 65536u);
                                if (v4191) {
                                    uint _t276 = v4190;
                                    float _t277 = v4185;
                                    float _t278 = v4184;
                                    float _t279 = v4183;
                                    float _t280 = v4143;
                                    float _t281 = v4144;
                                    float _t282 = v4145;
                                    uint _t283 = v4146;
                                    uint _t284 = v4147;
                                    uint _t285 = v4148;
                                    uint _t286 = v4166;
                                    uint _t287 = v4169;
                                    uint _t288 = v4174;
                                    float _t289 = v4182;
                                    float _t290 = v4149;
                                    float _t291 = v4180;
                                    float _t292 = v4179;
                                    float _t293 = v4175;
                                    float _t294 = v4176;
                                    float _t295 = v4177;
                                    float _t296 = v4187;
                                    float _t297 = v4186;
                                    float _t298 = v4181;
                                    uint _t299 = v3705;
                                    v3393 = _t276;
                                    v3394 = _t277;
                                    v3395 = _t278;
                                    v3396 = _t279;
                                    v3397 = _t280;
                                    v3398 = _t281;
                                    v3399 = _t282;
                                    v3400 = _t283;
                                    v3401 = _t284;
                                    v3402 = _t285;
                                    v3403 = _t286;
                                    v3404 = _t287;
                                    v3405 = _t288;
                                    v3406 = _t289;
                                    v3407 = _t290;
                                    v3408 = _t291;
                                    v3409 = _t292;
                                    v3410 = _t293;
                                    v3411 = _t294;
                                    v3412 = _t295;
                                    v3413 = _t296;
                                    v3414 = _t297;
                                    v3415 = _t298;
                                    v3416 = _t299;
                                    continue;
                                } else {
                                    return;
                                }
                            }
                        }
                        _t202 = 4192u;
                    }
                    if (_t202 == 4192u)
                    {
                        float _t300 = v4185;
                        float _t301 = v4184;
                        float _t302 = v4183;
                        float _t303 = v4143;
                        float _t304 = v4144;
                        float _t305 = v4145;
                        uint _t306 = v4146;
                        uint _t307 = v4147;
                        uint _t308 = v4148;
                        uint _t309 = v4166;
                        uint _t310 = v4169;
                        uint _t311 = v4174;
                        float _t312 = v4182;
                        float _t313 = v4149;
                        float _t314 = v4180;
                        float _t315 = v4179;
                        float _t316 = v4175;
                        float _t317 = v4176;
                        float _t318 = v4177;
                        float _t319 = v4187;
                        float _t320 = v4186;
                        float _t321 = v4181;
                        v4195 = _t300;
                        v4196 = _t301;
                        v4197 = _t302;
                        v4198 = _t303;
                        v4199 = _t304;
                        v4200 = _t305;
                        v4201 = _t306;
                        v4202 = _t307;
                        v4203 = _t308;
                        v4204 = _t309;
                        v4205 = _t310;
                        v4206 = _t311;
                        v4207 = _t312;
                        v4208 = _t313;
                        v4209 = _t314;
                        v4210 = _t315;
                        v4211 = _t316;
                        v4212 = _t317;
                        v4213 = _t318;
                        v4214 = _t319;
                        v4215 = _t320;
                        v4216 = _t321;
                        _t202 = 4194u;
                    }
                    if (_t202 == 4193u)
                    {
                        float _t322 = v3362;
                        float _t323 = v3363;
                        float _t324 = v3364;
                        float _t325 = v3365;
                        float _t326 = v3366;
                        float _t327 = v3367;
                        uint _t328 = v3368;
                        uint _t329 = v3369;
                        uint _t330 = v3370;
                        uint _t331 = v3371;
                        uint _t332 = v3372;
                        uint _t333 = v3373;
                        float _t334 = v3374;
                        float _t335 = v3375;
                        float _t336 = v3376;
                        float _t337 = v3377;
                        float _t338 = v3378;
                        float _t339 = v3379;
                        float _t340 = v3380;
                        float _t341 = v3381;
                        float _t342 = v3382;
                        float _t343 = v3383;
                        v4195 = _t322;
                        v4196 = _t323;
                        v4197 = _t324;
                        v4198 = _t325;
                        v4199 = _t326;
                        v4200 = _t327;
                        v4201 = _t328;
                        v4202 = _t329;
                        v4203 = _t330;
                        v4204 = _t331;
                        v4205 = _t332;
                        v4206 = _t333;
                        v4207 = _t334;
                        v4208 = _t335;
                        v4209 = _t336;
                        v4210 = _t337;
                        v4211 = _t338;
                        v4212 = _t339;
                        v4213 = _t340;
                        v4214 = _t341;
                        v4215 = _t342;
                        v4216 = _t343;
                        _t202 = 4194u;
                    }
                    if (_t202 == 4194u)
                    {
                        v4217 = (v3385 + 1u);
                        bool v4218 = (v4217 > v3357);
                        if (v4218) {
                            break;
                        } else {
                            _t202 = 4219u;
                        }
                    }
                    if (_t202 == 4219u)
                    {
                        uint v4220 = (v3361 + 1u);
                        bool v4221 = (v4220 < 65536u);
                        if (v4221) {
                            uint _t344 = v4220;
                            float _t345 = v4195;
                            float _t346 = v4196;
                            float _t347 = v4197;
                            float _t348 = v4198;
                            float _t349 = v4199;
                            float _t350 = v4200;
                            uint _t351 = v4201;
                            uint _t352 = v4202;
                            uint _t353 = v4203;
                            uint _t354 = v4204;
                            uint _t355 = v4205;
                            uint _t356 = v4206;
                            float _t357 = v4207;
                            float _t358 = v4208;
                            float _t359 = v4209;
                            float _t360 = v4210;
                            float _t361 = v4211;
                            float _t362 = v4212;
                            float _t363 = v4213;
                            float _t364 = v4214;
                            float _t365 = v4215;
                            float _t366 = v4216;
                            uint _t367 = v4217;
                            v3361 = _t344;
                            v3362 = _t345;
                            v3363 = _t346;
                            v3364 = _t347;
                            v3365 = _t348;
                            v3366 = _t349;
                            v3367 = _t350;
                            v3368 = _t351;
                            v3369 = _t352;
                            v3370 = _t353;
                            v3371 = _t354;
                            v3372 = _t355;
                            v3373 = _t356;
                            v3374 = _t357;
                            v3375 = _t358;
                            v3376 = _t359;
                            v3377 = _t360;
                            v3378 = _t361;
                            v3379 = _t362;
                            v3380 = _t363;
                            v3381 = _t364;
                            v3382 = _t365;
                            v3383 = _t366;
                            v3384 = _t367;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t43 = 4222u;
            }
            if (_t43 == 4222u)
            {
                float _t368 = v4195;
                float _t369 = v4196;
                float _t370 = v4197;
                float _t371 = v4198;
                float _t372 = v4199;
                float _t373 = v4200;
                uint _t374 = v4201;
                uint _t375 = v4202;
                uint _t376 = v4203;
                uint _t377 = v4204;
                uint _t378 = v4205;
                uint _t379 = v4206;
                float _t380 = v4207;
                float _t381 = v4208;
                float _t382 = v4209;
                float _t383 = v4210;
                float _t384 = v4211;
                float _t385 = v4212;
                float _t386 = v4213;
                float _t387 = v4214;
                float _t388 = v4215;
                float _t389 = v4216;
                v4226 = _t368;
                v4227 = _t369;
                v4228 = _t370;
                v4229 = _t371;
                v4230 = _t372;
                v4231 = _t373;
                v4232 = _t374;
                v4233 = _t375;
                v4234 = _t376;
                v4235 = _t377;
                v4236 = _t378;
                v4237 = _t379;
                v4238 = _t380;
                v4239 = _t381;
                v4240 = _t382;
                v4241 = _t383;
                v4242 = _t384;
                v4243 = _t385;
                v4244 = _t386;
                v4245 = _t387;
                v4246 = _t388;
                v4247 = _t389;
                _t43 = 4225u;
            }
            if (_t43 == 4223u)
            {
                float _t390 = v3298;
                float _t391 = v3299;
                float _t392 = v3300;
                float _t393 = v1666;
                float _t394 = v1661;
                float _t395 = v1656;
                uint _t396 = v2664;
                uint _t397 = v2665;
                uint _t398 = v2666;
                uint _t399 = v3282;
                uint _t400 = v3278;
                uint _t401 = v3276;
                float _t402 = v3313;
                float _t403 = v3311;
                float _t404 = v3312;
                float _t405 = v3309;
                float _t406 = v3308;
                float _t407 = v3307;
                float _t408 = v3318;
                float _t409 = 0.0f;
                float _t410 = v3310;
                float _t411 = v3310;
                v4226 = _t390;
                v4227 = _t391;
                v4228 = _t392;
                v4229 = _t393;
                v4230 = _t394;
                v4231 = _t395;
                v4232 = _t396;
                v4233 = _t397;
                v4234 = _t398;
                v4235 = _t399;
                v4236 = _t400;
                v4237 = _t401;
                v4238 = _t402;
                v4239 = _t403;
                v4240 = _t404;
                v4241 = _t405;
                v4242 = _t406;
                v4243 = _t407;
                v4244 = _t408;
                v4245 = _t409;
                v4246 = _t410;
                v4247 = _t411;
                _t43 = 4225u;
            }
            if (_t43 == 4224u)
            {
                float _t412 = v3298;
                float _t413 = v3299;
                float _t414 = v3300;
                float _t415 = v1666;
                float _t416 = v1661;
                float _t417 = v1656;
                uint _t418 = v2664;
                uint _t419 = v2665;
                uint _t420 = v2666;
                uint _t421 = v3282;
                uint _t422 = v3278;
                uint _t423 = v3276;
                float _t424 = v3313;
                float _t425 = v3311;
                float _t426 = v3312;
                float _t427 = v3309;
                float _t428 = v3308;
                float _t429 = v3307;
                float _t430 = v3318;
                float _t431 = 0.0f;
                float _t432 = v3310;
                float _t433 = v3310;
                v4226 = _t412;
                v4227 = _t413;
                v4228 = _t414;
                v4229 = _t415;
                v4230 = _t416;
                v4231 = _t417;
                v4232 = _t418;
                v4233 = _t419;
                v4234 = _t420;
                v4235 = _t421;
                v4236 = _t422;
                v4237 = _t423;
                v4238 = _t424;
                v4239 = _t425;
                v4240 = _t426;
                v4241 = _t427;
                v4242 = _t428;
                v4243 = _t429;
                v4244 = _t430;
                v4245 = _t431;
                v4246 = _t432;
                v4247 = _t433;
                _t43 = 4225u;
            }
            if (_t43 == 4225u)
            {
                bool v4248 = (0.0f < v4246);
                float v4249 = (1.0f / v4246);
                float v4250 = (v4248 ? v4249 : v4246);
                float v4251 = (v4250 * v4238);
                bool v4252 = (v4250 == 0.0f);
                bool v4253 = (v4238 == 0.0f);
                bool v4254 = (v4252 || v4253);
                float v4255 = (v4254 ? 0.0f : v4251);
                v4256 = (v4248 ? v4255 : v4238);
                float v4257 = (v4250 * v4247);
                bool v4258 = (v4247 == 0.0f);
                bool v4259 = (v4252 || v4258);
                float v4260 = (v4259 ? 0.0f : v4257);
                v4261 = (v4248 ? v4260 : 1.0f);
                float v4262 = (v4249 * v4244);
                bool v4263 = (v4244 == 0.0f);
                bool v4264 = (v4252 || v4263);
                float v4265 = (v4264 ? 0.0f : v4262);
                v4266 = (v4248 ? v4265 : v4244);
                float v4267 = (v4249 * v4243);
                bool v4268 = (v4243 == 0.0f);
                bool v4269 = (v4252 || v4268);
                float v4270 = (v4269 ? 0.0f : v4267);
                v4271 = (v4248 ? v4270 : v4243);
                float v4272 = (v4250 * v4242);
                bool v4273 = (v4242 == 0.0f);
                bool v4274 = (v4252 || v4273);
                float v4275 = (v4274 ? 0.0f : v4272);
                v4276 = (v4248 ? v4275 : v4242);
                float v4277 = (v4250 * v4240);
                bool v4278 = (v4240 == 0.0f);
                bool v4279 = (v4252 || v4278);
                float v4280 = (v4279 ? 0.0f : v4277);
                v4281 = (v4248 ? v4280 : v4240);
                float v4282 = (v4250 * v4241);
                bool v4283 = (v4241 == 0.0f);
                bool v4284 = (v4252 || v4283);
                float v4285 = (v4284 ? 0.0f : v4282);
                v4286 = (v4248 ? v4285 : v4241);
                float v4287 = (v4250 * v4239);
                bool v4288 = (v4239 == 0.0f);
                bool v4289 = (v4252 || v4288);
                float v4290 = (v4289 ? 0.0f : v4287);
                v4291 = (v4248 ? v4290 : v4239);
                float v4292 = mad(v3203, v1289, v3205);
                v4293 = saturate(v4292);
                bool v4294 = (1.0f > v4293);
                if (v4294) {
                    _t43 = 4296u;
                } else {
                    _t43 = 4295u;
                }
            }
            if (_t43 == 4295u)
            {
                float _t434 = v4226;
                float _t435 = v4227;
                float _t436 = v4228;
                uint _t437 = v4235;
                uint _t438 = v4236;
                uint _t439 = v4237;
                v4547 = _t434;
                v4548 = _t435;
                v4549 = _t436;
                v4550 = _t437;
                v4551 = _t438;
                v4552 = _t439;
                _t43 = 4546u;
            }
            if (_t43 == 4296u)
            {
                bool v4297 = (0.0f < v4271);
                bool v4298 = (0.0f > v4271);
                bool v4299 = (v4297 || v4298);
                bool v4300 = (0.0f < v4276);
                bool v4301 = (0.0f > v4276);
                bool v4302 = (v4300 || v4301);
                bool v4303 = (v4299 != true);
                bool v4304 = (v4302 ? v4303 : true);
                if (v4304) {
                    _t43 = 4545u;
                } else {
                    _t43 = 4305u;
                }
            }
            if (_t43 == 4305u)
            {
                float v4306 = (1.0f / v4276);
                uint v4307 = (v31 + 480u);
                uint v4308 = min(v4307, 2147483584u);
                float4 v4309 = asfloat(h_ByteAddressBuffer(v32).Load4(v4308));
                float v4310 = v4309.z;
                float v4311 = WaveReadLaneFirst(v4310);
                float v4312 = v4309.w;
                float v4313 = WaveReadLaneFirst(v4312);
                float v4314 = (v4311 * v1302);
                bool v4315 = (v4311 == 0.0f);
                bool v4316 = (v4315 || v1308);
                float v4317 = (v4316 ? 0.0f : v4314);
                uint v4318 = (v3208 * 3u);
                float v4319 = (v4311 * v1301);
                bool v4320 = (v4315 || v1305);
                float v4321 = (v4320 ? 0.0f : v4319);
                uint v4322 = uint(int(v4318) >> int(31u));
                float v4323 = (v4313 * v1303);
                bool v4324 = (v4313 == 0.0f);
                bool v4325 = (v1303 == 0.0f);
                bool v4326 = (v4324 || v4325);
                float v4327 = (v4326 ? 0.0f : v4323);
                uint64_t v4328 = uint64_t(v4318);
                uint64_t v4329 = uint64_t(v4322);
                uint64_t v4330 = (v4329 << 32ull);
                uint64_t v4331 = (v4328 | v4330);
                uint64_t v4332 = (v4331 << 2ull);
                uint v4333 = uint(v4332);
                float v4334 = (v3215 * v4266);
                bool v4335 = (v3215 == 0.0f);
                bool v4336 = (v4266 == 0.0f);
                bool v4337 = (v4335 || v4336);
                float v4338 = (v4337 ? 0.0f : v4334);
                uint v4339 = (v4333 + 16u);
                uint v4340 = (v4339 >> 2u);
                bool v4341 = (v4340 > 64u);
                uint v4342 = (v4341 ? 64u : v4340);
                uint v4344 = g_code[v4342];
                uint v4345 = WaveReadLaneFirst(v4344);
                uint v4346 = (v4318 + 1u);
                float v4347 = (v3210 + -1.0f);
                uint v4348 = uint(int(v4346) >> int(31u));
                float v4349 = (v3217 * v4266);
                bool v4350 = (v3217 == 0.0f);
                bool v4351 = (v4350 || v4336);
                float v4352 = (v4351 ? 0.0f : v4349);
                uint64_t v4353 = uint64_t(v4346);
                uint64_t v4354 = uint64_t(v4348);
                uint64_t v4355 = (v4354 << 32ull);
                uint64_t v4356 = (v4353 | v4355);
                uint64_t v4357 = (v4356 << 2ull);
                uint v4358 = uint(v4357);
                float v4359 = (v3219 * v4266);
                bool v4360 = (v3219 == 0.0f);
                bool v4361 = (v4360 || v4336);
                float v4362 = (v4361 ? 0.0f : v4359);
                float v4363 = (v4347 * v4338);
                bool v4364 = (v4347 == 0.0f);
                bool v4365 = (v4338 == 0.0f);
                bool v4366 = (v4364 || v4365);
                float v4367 = (v4366 ? 0.0f : v4363);
                uint v4368 = (v4358 + 16u);
                uint v4369 = (v4368 >> 2u);
                bool v4370 = (v4369 > 64u);
                uint v4371 = (v4370 ? 64u : v4369);
                uint v4373 = g_code[v4371];
                uint v4374 = WaveReadLaneFirst(v4373);
                uint v4375 = (v4318 + 2u);
                float v4376 = (v4347 * v4352);
                bool v4377 = (v4352 == 0.0f);
                bool v4378 = (v4364 || v4377);
                float v4379 = (v4378 ? 0.0f : v4376);
                uint v4380 = uint(int(v4375) >> int(31u));
                float v4381 = (asfloat(0x80000000u) - v4367);
                float v4382 = mad(v4317, 4.0f, v4381);
                uint64_t v4383 = uint64_t(v4375);
                uint64_t v4384 = uint64_t(v4380);
                uint64_t v4385 = (v4384 << 32ull);
                uint64_t v4386 = (v4383 | v4385);
                uint64_t v4387 = (v4386 << 2ull);
                uint v4388 = uint(v4387);
                float v4389 = (v4347 * v4362);
                bool v4390 = (v4362 == 0.0f);
                bool v4391 = (v4364 || v4390);
                float v4392 = (v4391 ? 0.0f : v4389);
                float v4393 = (v3210 * v4338);
                bool v4394 = (v3210 == 0.0f);
                bool v4395 = (v4394 || v4365);
                float v4396 = (v4395 ? 0.0f : v4393);
                uint v4397 = (v4388 + 16u);
                uint v4398 = (v4397 >> 2u);
                bool v4399 = (v4398 > 64u);
                uint v4400 = (v4399 ? 64u : v4398);
                uint v4402 = g_code[v4400];
                uint v4403 = WaveReadLaneFirst(v4402);
                uint v4404 = (v4318 + 3u);
                float v4405 = (v3210 * v4352);
                bool v4406 = (v4394 || v4377);
                float v4407 = (v4406 ? 0.0f : v4405);
                uint v4408 = uint(int(v4404) >> int(31u));
                float v4409 = (v3210 * v4362);
                bool v4410 = (v4394 || v4390);
                float v4411 = (v4410 ? 0.0f : v4409);
                uint64_t v4412 = uint64_t(v4404);
                uint64_t v4413 = uint64_t(v4408);
                uint64_t v4414 = (v4413 << 32ull);
                uint64_t v4415 = (v4412 | v4414);
                uint64_t v4416 = (v4415 << 2ull);
                uint v4417 = uint(v4416);
                float v4418 = (asfloat(0x80000000u) - v4396);
                float v4419 = mad(v4317, 4.0f, v4418);
                float v4420 = (asfloat(0x80000000u) - v4379);
                float v4421 = mad(v4321, 4.0f, v4420);
                uint v4422 = (v4417 + 16u);
                uint v4423 = (v4422 >> 2u);
                bool v4424 = (v4423 > 64u);
                uint v4425 = (v4424 ? 64u : v4423);
                uint v4427 = g_code[v4425];
                uint v4428 = WaveReadLaneFirst(v4427);
                uint v4429 = (v4318 + 4u);
                float v4430 = (asfloat(0x80000000u) - v4407);
                float v4431 = mad(v4321, 4.0f, v4430);
                uint v4432 = uint(int(v4429) >> int(31u));
                float v4433 = (asfloat(0x80000000u) - v4392);
                float v4434 = mad(v4327, 4.0f, v4433);
                uint64_t v4435 = uint64_t(v4429);
                uint64_t v4436 = uint64_t(v4432);
                uint64_t v4437 = (v4436 << 32ull);
                uint64_t v4438 = (v4435 | v4437);
                uint64_t v4439 = (v4438 << 2ull);
                uint v4440 = uint(v4439);
                float v4441 = (asfloat(0x80000000u) - v4411);
                float v4442 = mad(v4327, 4.0f, v4441);
                uint v4443 = (v4318 + 5u);
                uint v4444 = (v4440 + 16u);
                uint v4445 = (v4444 >> 2u);
                bool v4446 = (v4445 > 64u);
                uint v4447 = (v4446 ? 64u : v4445);
                uint v4449 = g_code[v4447];
                uint v4450 = WaveReadLaneFirst(v4449);
                uint v4451 = uint(int(v4443) >> int(31u));
                float v4452 = asfloat(v4345);
                float v4453 = mad(v4452, v4266, v4419);
                uint64_t v4454 = uint64_t(v4443);
                uint64_t v4455 = uint64_t(v4451);
                uint64_t v4456 = (v4455 << 32ull);
                uint64_t v4457 = (v4454 | v4456);
                uint64_t v4458 = (v4457 << 2ull);
                uint v4459 = uint(v4458);
                float v4460 = asfloat(v4374);
                float v4461 = mad(v4460, v4266, v4431);
                float v4462 = asfloat(v4403);
                float v4463 = mad(v4462, v4266, v4442);
                uint v4464 = (v4459 + 16u);
                uint v4465 = (v4464 >> 2u);
                bool v4466 = (v4465 > 64u);
                uint v4467 = (v4466 ? 64u : v4465);
                uint v4469 = g_code[v4467];
                uint v4470 = WaveReadLaneFirst(v4469);
                float v4471 = asfloat(v4428);
                float v4472 = mad(v4471, v4266, v4382);
                float v4473 = asfloat(v4450);
                float v4474 = mad(v4473, v4266, v4421);
                float v4475 = asfloat(v4470);
                float v4476 = mad(v4475, v4266, v4434);
                float v4483 = WaveReadLaneFirst(asfloat(h_t252_6));
                uint v4484 = asuint(v4483);
                uint v4485 = min(v4484, NULL_SLOT);
                float4 v4490 = h_Texture3D_float4(v4485).SampleLevel(s4, float3(v4453, v4461, v4463), 0.0f);
                float v4491 = v4490.x;
                float4 v4492 = h_Texture3D_float4(v4485).SampleLevel(s4, float3(v4472, v4474, v4476), 0.0f);
                float v4493 = v4492.x;
                float v4494 = (v4491 - v4271);
                float v4495 = (v4493 - v4491);
                float v4496 = mad(v3210, v4495, v4494);
                float v4497 = (v4496 * v4306);
                bool v4498 = (v4496 == 0.0f);
                bool v4499 = (v4306 == 0.0f);
                bool v4500 = (v4498 || v4499);
                float v4501 = (v4500 ? 0.0f : v4497);
                float v4502 = saturate(v4501);
                float v4503 = (v4502 * v4502);
                float v4504 = (-2.0f * v4502);
                float v4505 = (v4504 + 3.0f);
                float v4510 = (v4503 * v4505);
                float v4511 = (asfloat(0x80000000u) - v4503);
                float v4512 = mad(v4511, v4505, 1.0f);
                float v4513 = mad(v4512, v4293, v4510);
                float v4514 = asfloat(v4237);
                float v4519 = (v4513 * v4514);
                uint v4520 = asuint(v4519);
                float v4521 = asfloat(v4236);
                float v4525 = (v4513 * v4521);
                uint v4526 = asuint(v4525);
                float v4527 = asfloat(v4235);
                float v4531 = (v4513 * v4527);
                uint v4532 = asuint(v4531);
                float v4536 = (v4513 * v4226);
                float v4540 = (v4513 * v4227);
                float v4544 = (v4513 * v4228);
                float _t440 = v4536;
                float _t441 = v4540;
                float _t442 = v4544;
                uint _t443 = v4532;
                uint _t444 = v4526;
                uint _t445 = v4520;
                v4547 = _t440;
                v4548 = _t441;
                v4549 = _t442;
                v4550 = _t443;
                v4551 = _t444;
                v4552 = _t445;
                _t43 = 4546u;
            }
            if (_t43 == 4545u)
            {
                float _t446 = v4226;
                float _t447 = v4227;
                float _t448 = v4228;
                uint _t449 = v4235;
                uint _t450 = v4236;
                uint _t451 = v4237;
                v4547 = _t446;
                v4548 = _t447;
                v4549 = _t448;
                v4550 = _t449;
                v4551 = _t450;
                v4552 = _t451;
                _t43 = 4546u;
            }
            if (_t43 == 4546u)
            {
                float v4559 = WaveReadLaneFirst(asfloat(h_t252_31));
                uint v4560 = asuint(v4559);
                uint v4561 = (v4560 >> 31u);
                bool v4562 = (v4561 != 0u);
                uint v4563 = (v4562 ? HEAP_VIEW_SLOT : v4560);
                uint v4564 = (v4560 << 4u);
                v4565 = (v4562 ? v4564 : 0u);
                v4566 = min(v4563, NULL_SLOT);
                uint v4569 = (v4565 + 528u);
                uint v4570 = min(v4569, 2147483584u);
                float4 v4571 = asfloat(h_ByteAddressBuffer(v4566).Load4(v4570));
                float v4572 = v4571.x;
                float v4573 = WaveReadLaneFirst(v4572);
                float v4574 = v4571.y;
                float v4575 = WaveReadLaneFirst(v4574);
                float v4576 = v4571.z;
                float v4577 = WaveReadLaneFirst(v4576);
                float v4578 = v4571.w;
                float v4579 = WaveReadLaneFirst(v4578);
                uint v4580 = (v4565 + 544u);
                uint v4581 = min(v4580, 2147483584u);
                float4 v4582 = asfloat(h_ByteAddressBuffer(v4566).Load4(v4581));
                float v4583 = v4582.x;
                float v4584 = WaveReadLaneFirst(v4583);
                float v4585 = v4582.y;
                float v4586 = WaveReadLaneFirst(v4585);
                float v4587 = v4582.z;
                float v4588 = WaveReadLaneFirst(v4587);
                float v4589 = v4582.w;
                float v4590 = WaveReadLaneFirst(v4589);
                uint v4591 = (v4565 + 560u);
                uint v4592 = min(v4591, 2147483584u);
                float4 v4593 = asfloat(h_ByteAddressBuffer(v4566).Load4(v4592));
                float v4594 = v4593.x;
                float v4595 = WaveReadLaneFirst(v4594);
                float v4596 = v4593.y;
                float v4597 = WaveReadLaneFirst(v4596);
                float v4598 = v4593.z;
                float v4599 = WaveReadLaneFirst(v4598);
                float v4600 = v4593.w;
                float v4601 = WaveReadLaneFirst(v4600);
                float v4602 = (v4573 * v3319);
                bool v4603 = (v4573 == 0.0f);
                v4604 = (v3319 == 0.0f);
                bool v4605 = (v4603 || v4604);
                float v4606 = (v4605 ? 0.0f : v4602);
                float v4607 = (v4584 * v3319);
                bool v4608 = (v4584 == 0.0f);
                bool v4609 = (v4608 || v4604);
                float v4610 = (v4609 ? 0.0f : v4607);
                float v4611 = (v4595 * v3319);
                bool v4612 = (v4595 == 0.0f);
                bool v4613 = (v4612 || v4604);
                float v4614 = (v4613 ? 0.0f : v4611);
                float v4615 = mad(v4575, v3320, v4606);
                float v4616 = mad(v4586, v3320, v4610);
                float v4617 = mad(v4597, v3320, v4614);
                float v4618 = mad(v4577, v3321, v4615);
                float v4619 = mad(v4588, v3321, v4616);
                float v4620 = mad(v4599, v3321, v4617);
                v4621 = (v4579 + v4618);
                v4622 = (v4590 + v4619);
                v4623 = (v4601 + v4620);
                float v4624 = mad(v4621, 2.0f, -1.0f);
                uint v4625 = asuint(v4624);
                float v4626 = mad(v4622, 2.0f, -1.0f);
                uint v4627 = asuint(v4626);
                float v4628 = abs(v4624);
                bool v4629 = (v4628 > 1.0f);
                float v4630 = abs(v4626);
                bool v4631 = (v4630 > 1.0f);
                v4632 = (2147483647u & v4625);
                v4633 = (2147483647u & v4627);
                bool v4634 = (v4631 || v4629);
                if (v4634) {
                    _t43 = 4666u;
                } else {
                    _t43 = 4635u;
                }
            }
            if (_t43 == 4635u)
            {
                float v4642 = WaveReadLaneFirst(asfloat(h_t252_12));
                uint v4643 = asuint(v4642);
                uint v4644 = min(v4643, NULL_SLOT);
                float4 v4647 = h_Texture2D_float4(v4644).SampleLevel(s0, float2(v4621, v4622), 1.0f);
                float v4648 = v4647.x;
                float v4649 = v4647.y;
                float v4650 = v4647.z;
                uint v4651 = asuint(v4650);
                float v4652 = asfloat(v4632);
                float v4653 = asfloat(v4633);
                float v4660 = max(v4652, v4653);
                float v4661 = (-0.899999976f + v4660);
                float v4664 = (10.0f * v4661);
                float v4665 = saturate(v4664);
                float _t452 = v4665;
                float _t453 = v4648;
                float _t454 = v4649;
                uint _t455 = v4651;
                v4668 = _t452;
                v4669 = _t453;
                v4670 = _t454;
                v4671 = _t455;
                _t43 = 4667u;
            }
            if (_t43 == 4666u)
            {
                float _t456 = 1.0f;
                float _t457 = 0.0f;
                float _t458 = 0.0f;
                uint _t459 = 0u;
                v4668 = _t456;
                v4669 = _t457;
                v4670 = _t458;
                v4671 = _t459;
                _t43 = 4667u;
            }
            if (_t43 == 4667u)
            {
                float v4672 = (asfloat(0x80000000u) - v4669);
                float v4673 = mad(v4670, v4623, v4672);
                float v4678 = max(0.0f, v4673);
                float v4680 = asfloat(v4671);
                float v4686 = min(v4680, v4678);
                float v4687 = (-1.44269502f * v4686);
                bool v4688 = (v4686 == 0.0f);
                float v4689 = (v4688 ? 0.0f : v4687);
                uint v4690 = (v31 + 1088u);
                uint v4691 = min(v4690, 2147483584u);
                float4 v4692 = asfloat(h_ByteAddressBuffer(v32).Load4(v4691));
                float v4693 = v4692.y;
                float v4694 = WaveReadLaneFirst(v4693);
                float v4695 = v4692.z;
                float v4696 = WaveReadLaneFirst(v4695);
                uint v4697 = (v31 + 2960u);
                uint v4698 = min(v4697, 2147483584u);
                float4 v4699 = asfloat(h_ByteAddressBuffer(v32).Load4(v4698));
                float v4700 = v4699.z;
                float v4701 = WaveReadLaneFirst(v4700);
                float v4702 = v4699.w;
                float v4703 = WaveReadLaneFirst(v4702);
                float v4704 = exp2(v4689);
                uint v4705 = (v4565 + 48u);
                uint v4706 = min(v4705, 2147483584u);
                float4 v4707 = asfloat(h_ByteAddressBuffer(v4566).Load4(v4706));
                float v4708 = v4707.w;
                float v4709 = WaveReadLaneFirst(v4708);
                uint v4710 = asuint(v4709);
                float v4711 = (v4694 + v4704);
                float v4712 = mad(v1289, v4701, v4703);
                float v4713 = saturate(v4712);
                v4714 = (v4710 == 0u);
                v4715 = saturate(v4711);
                float v4716 = (1.0f - v4711);
                float v4717 = saturate(v4716);
                float v4718 = (v4713 * v4261);
                bool v4719 = (v4713 == 0.0f);
                v4720 = (v4261 == 0.0f);
                bool v4721 = (v4719 || v4720);
                v4722 = (v4721 ? 0.0f : v4718);
                float v4723 = (v4696 - v4715);
                v4728 = (v4717 * v4668);
                v4729 = mad(v4723, v4668, v4715);
                if (v4714) {
                    _t43 = 5918u;
                } else {
                    _t43 = 4730u;
                }
            }
            if (_t43 == 4730u)
            {
                bool v4731 = (v991 > v1293);
                if (v4731) {
                    _t43 = 4733u;
                } else {
                    _t43 = 4732u;
                }
            }
            if (_t43 == 4732u)
            {
                float _t460 = 1.0f;
                float _t461 = 1.0f;
                float _t462 = 1.0f;
                float _t463 = v4261;
                float _t464 = v4261;
                float _t465 = v4261;
                v5912 = _t460;
                v5913 = _t461;
                v5914 = _t462;
                v5915 = _t463;
                v5916 = _t464;
                v5917 = _t465;
                _t43 = 5911u;
            }
            if (_t43 == 4733u)
            {
                float v4734 = (-16.0f + v1289);
                float v4737 = (0.0714285746f * v4734);
                float v4738 = saturate(v4737);
                float v4744 = WaveReadLaneFirst(asfloat(h_t252_0));
                uint v4745 = asuint(v4744);
                uint v4746 = (v4745 >> 31u);
                bool v4747 = (v4746 != 0u);
                uint v4748 = (v4747 ? HEAP_VIEW_SLOT : v4745);
                uint v4749 = (v4745 << 4u);
                uint v4750 = min(v4748, NULL_SLOT);
                float v4758 = WaveReadLaneFirst(asfloat(h_t253_32));
                uint v4759 = asuint(v4758);
                uint v4760 = (v4747 ? v4749 : v4759);
                uint v4764 = (v4760 + 272u);
                float3 _cl9 = asfloat(h_ByteAddressBuffer(v4750).Load3(v4764));
                float v4766 = _cl9.x;
                float v4767 = WaveReadLaneFirst(v4766);
                float v4773 = _cl9.y;
                float v4774 = WaveReadLaneFirst(v4773);
                float v4780 = _cl9.z;
                float v4781 = WaveReadLaneFirst(v4780);
                uint v4782 = (v4565 + 448u);
                uint v4783 = min(v4782, 2147483584u);
                float4 v4784 = asfloat(h_ByteAddressBuffer(v4566).Load4(v4783));
                float v4785 = v4784.y;
                float v4786 = WaveReadLaneFirst(v4785);
                uint v4787 = asuint(v4786);
                uint v4788 = (v4565 + 368u);
                uint v4789 = min(v4788, 2147483584u);
                float4 v4790 = asfloat(h_ByteAddressBuffer(v4566).Load4(v4789));
                float v4791 = v4790.z;
                float v4792 = WaveReadLaneFirst(v4791);
                float v4793 = (asfloat(0x80000000u) - v4774);
                float v4794 = (v940 * v4793);
                bool v4795 = (v4793 == 0.0f);
                bool v4796 = (v1024 || v4795);
                float v4797 = (v4796 ? 0.0f : v4794);
                v4798 = (v4787 != 0u);
                float v4799 = (v4792 + v4792);
                float v4800 = (asfloat(0x80000000u) - v4767);
                float v4801 = mad(v944, v4800, v4797);
                bool v4802 = (v4787 == 0u);
                v4803 = (0.5f - v4799);
                float v4804 = (asfloat(0x80000000u) - v4781);
                float v4805 = mad(v948, v4804, v4801);
                uint v4806 = min(v4565, 2147483584u);
                float4 v4807 = asfloat(h_ByteAddressBuffer(v4566).Load4(v4806));
                float v4808 = v4807.x;
                v4809 = WaveReadLaneFirst(v4808);
                float v4810 = v4807.y;
                v4811 = WaveReadLaneFirst(v4810);
                float v4812 = v4807.z;
                v4813 = WaveReadLaneFirst(v4812);
                uint v4814 = (v4565 + 16u);
                uint v4815 = min(v4814, 2147483584u);
                float4 v4816 = asfloat(h_ByteAddressBuffer(v4566).Load4(v4815));
                float v4817 = v4816.x;
                v4818 = WaveReadLaneFirst(v4817);
                float v4819 = v4816.y;
                v4820 = WaveReadLaneFirst(v4819);
                float v4821 = v4816.z;
                v4822 = WaveReadLaneFirst(v4821);
                uint v4823 = (v4565 + 32u);
                uint v4824 = min(v4823, 2147483584u);
                float4 v4825 = asfloat(h_ByteAddressBuffer(v4566).Load4(v4824));
                float v4826 = v4825.x;
                v4827 = WaveReadLaneFirst(v4826);
                float v4828 = v4825.y;
                v4829 = WaveReadLaneFirst(v4828);
                float v4830 = v4825.z;
                v4831 = WaveReadLaneFirst(v4830);
                float v4832 = (v4805 * v4805);
                float v4833 = mad(v4832, -0.698131025f, -0.872663975f);
                float v4834 = mad(v4833, v4805, 1.57079637f);
                float v4835 = (v1007 + -2.0f);
                float v4836 = (asfloat(0x80000000u) - v4834);
                float v4837 = (0.318309873f * v4836);
                bool v4838 = (v4836 == 0.0f);
                float v4839 = (v4838 ? 0.0f : v4837);
                float v4840 = (v4839 + 1.0f);
                float v4841 = saturate(v4840);
                float v4842 = (v4809 * v3319);
                v4843 = (v4809 == 0.0f);
                bool v4844 = (v4843 || v4604);
                float v4845 = (v4844 ? 0.0f : v4842);
                float v4846 = (v4811 * v3319);
                v4847 = (v4811 == 0.0f);
                bool v4848 = (v4847 || v4604);
                float v4849 = (v4848 ? 0.0f : v4846);
                float v4850 = (v4813 * v3319);
                v4851 = (v4813 == 0.0f);
                bool v4852 = (v4851 || v4604);
                float v4853 = (v4852 ? 0.0f : v4850);
                float v4854 = mad(v4841, v4835, 2.0f);
                float v4855 = mad(v4818, v3320, v4845);
                float v4856 = mad(v4820, v3320, v4849);
                float v4857 = mad(v4822, v3320, v4853);
                uint v4858 = (v4565 + 144u);
                uint v4859 = min(v4858, 2147483584u);
                float4 v4860 = asfloat(h_ByteAddressBuffer(v4566).Load4(v4859));
                float v4861 = v4860.x;
                v4862 = WaveReadLaneFirst(v4861);
                float v4863 = v4860.y;
                v4864 = WaveReadLaneFirst(v4863);
                float v4865 = v4860.z;
                v4866 = WaveReadLaneFirst(v4865);
                uint v4867 = (v4565 + 160u);
                uint v4868 = min(v4867, 2147483584u);
                float4 v4869 = asfloat(h_ByteAddressBuffer(v4566).Load4(v4868));
                float v4870 = v4869.x;
                v4871 = WaveReadLaneFirst(v4870);
                float v4872 = v4869.y;
                v4873 = WaveReadLaneFirst(v4872);
                float v4874 = v4869.z;
                v4875 = WaveReadLaneFirst(v4874);
                uint v4876 = (v4565 + 176u);
                uint v4877 = min(v4876, 2147483584u);
                float4 v4878 = asfloat(h_ByteAddressBuffer(v4566).Load4(v4877));
                float v4879 = v4878.x;
                v4880 = WaveReadLaneFirst(v4879);
                float v4881 = v4878.y;
                v4882 = WaveReadLaneFirst(v4881);
                float v4883 = v4878.z;
                v4884 = WaveReadLaneFirst(v4883);
                uint v4885 = (v4565 + 192u);
                uint v4886 = min(v4885, 2147483584u);
                float4 v4887 = asfloat(h_ByteAddressBuffer(v4566).Load4(v4886));
                float v4888 = v4887.x;
                v4889 = WaveReadLaneFirst(v4888);
                float v4890 = v4887.y;
                v4891 = WaveReadLaneFirst(v4890);
                float v4892 = v4887.z;
                v4893 = WaveReadLaneFirst(v4892);
                uint v4894 = (v4565 + 208u);
                uint v4895 = min(v4894, 2147483584u);
                float4 v4896 = asfloat(h_ByteAddressBuffer(v4566).Load4(v4895));
                float v4897 = v4896.x;
                v4898 = WaveReadLaneFirst(v4897);
                float v4899 = v4896.y;
                v4900 = WaveReadLaneFirst(v4899);
                float v4901 = v4896.z;
                v4902 = WaveReadLaneFirst(v4901);
                uint v4903 = (v4565 + 224u);
                uint v4904 = min(v4903, 2147483584u);
                float4 v4905 = asfloat(h_ByteAddressBuffer(v4566).Load4(v4904));
                float v4906 = v4905.x;
                v4907 = WaveReadLaneFirst(v4906);
                float v4908 = v4905.y;
                v4909 = WaveReadLaneFirst(v4908);
                float v4910 = v4905.z;
                v4911 = WaveReadLaneFirst(v4910);
                uint v4912 = (v4565 + 240u);
                uint v4913 = min(v4912, 2147483584u);
                float4 v4914 = asfloat(h_ByteAddressBuffer(v4566).Load4(v4913));
                float v4915 = v4914.x;
                v4916 = WaveReadLaneFirst(v4915);
                float v4917 = v4914.y;
                v4918 = WaveReadLaneFirst(v4917);
                float v4919 = v4914.z;
                v4920 = WaveReadLaneFirst(v4919);
                uint v4921 = (v4565 + 256u);
                uint v4922 = min(v4921, 2147483584u);
                float4 v4923 = asfloat(h_ByteAddressBuffer(v4566).Load4(v4922));
                float v4924 = v4923.x;
                v4925 = WaveReadLaneFirst(v4924);
                float v4926 = v4923.y;
                v4927 = WaveReadLaneFirst(v4926);
                float v4928 = v4923.z;
                v4929 = WaveReadLaneFirst(v4928);
                float v4930 = (asfloat(0x80000000u) - v4841);
                float v4931 = mad(v4930, v4835, -1.0f);
                v4932 = mad(v4827, v3321, v4855);
                v4933 = mad(v4829, v3321, v4856);
                v4934 = mad(v4831, v3321, v4857);
                float v4935 = mad(v4931, v4738, v4854);
                float v4936 = round(v4935);
                v4937 = max(1.0f, v4936);
                v4938 = mad(v4862, v4932, v4898);
                v4939 = mad(v4864, v4933, v4900);
                v4940 = mad(v4866, v4934, v4902);
                float v4941 = abs(v4938);
                float v4942 = abs(v4939);
                v4943 = max(v4941, v4942);
                if (v4802) {
                    _t43 = 4965u;
                } else {
                    _t43 = 4945u;
                }
            }
            if (_t43 == 4945u)
            {
                float v4946 = (-0.5f + v4940);
                float v4947 = abs(v4946);
                float v4948 = (-0.400000006f + v4947);
                float v4953 = max(0.0f, v4948);
                float v4954 = (5.00000048f * v4953);
                bool v4955 = (v4953 == 0.0f);
                float v4956 = (v4955 ? 0.0f : v4954);
                float v4964 = max(v4956, v4943);
                v4967 = v4964;
                _t43 = 4966u;
            }
            if (_t43 == 4965u)
            {
                v4967 = v4943;
                _t43 = 4966u;
            }
            if (_t43 == 4966u)
            {
                bool v4968 = (v4803 > v4967);
                if (v4968) {
                    _t43 = 4970u;
                } else {
                    _t43 = 4969u;
                }
            }
            if (_t43 == 4969u)
            {
                v4982 = 8u;
                _t43 = 4981u;
            }
            if (_t43 == 4970u)
            {
                uint v4974 = (v147 + 1324u);
                float4 v4975 = float4(asfloat(h_ByteAddressBuffer(v137).Load(v4974)), 0.0f, 0.0f, 0.0f);
                float v4976 = v4975.x;
                float v4977 = WaveReadLaneFirst(v4976);
                uint v4978 = asuint(v4977);
                bool v4979 = (v4978 == 1065353216u);
                uint v4980 = (v4979 ? 9u : 8u);
                v4982 = v4980;
                _t43 = 4981u;
            }
            if (_t43 == 4981u)
            {
                v4983 = mad(v4871, v4932, v4907);
                v4984 = mad(v4873, v4933, v4909);
                v4985 = mad(v4875, v4934, v4911);
                float v4986 = abs(v4983);
                float v4987 = abs(v4984);
                v4988 = max(v4986, v4987);
                if (v4798) {
                    _t43 = 4991u;
                } else {
                    _t43 = 4990u;
                }
            }
            if (_t43 == 4990u)
            {
                v5012 = v4988;
                _t43 = 5011u;
            }
            if (_t43 == 4991u)
            {
                float v4992 = (-0.5f + v4985);
                float v4993 = abs(v4992);
                float v4994 = (-0.400000006f + v4993);
                float v4999 = max(0.0f, v4994);
                float v5000 = (5.00000048f * v4999);
                bool v5001 = (v4999 == 0.0f);
                float v5002 = (v5001 ? 0.0f : v5000);
                float v5010 = max(v5002, v4988);
                v5012 = v5010;
                _t43 = 5011u;
            }
            if (_t43 == 5011u)
            {
                uint v5013 = (2u | v4982);
                bool v5014 = (v4803 > v5012);
                v5015 = (v5014 ? v5013 : v4982);
                v5016 = mad(v4880, v4932, v4916);
                v5017 = mad(v4882, v4933, v4918);
                v5018 = mad(v4884, v4934, v4920);
                float v5019 = abs(v5016);
                float v5020 = abs(v5017);
                v5021 = max(v5019, v5020);
                if (v4798) {
                    _t43 = 5024u;
                } else {
                    _t43 = 5023u;
                }
            }
            if (_t43 == 5023u)
            {
                v5045 = v5021;
                _t43 = 5044u;
            }
            if (_t43 == 5024u)
            {
                float v5025 = (-0.5f + v5018);
                float v5026 = abs(v5025);
                float v5027 = (-0.400000006f + v5026);
                float v5032 = max(0.0f, v5027);
                float v5033 = (5.00000048f * v5032);
                bool v5034 = (v5032 == 0.0f);
                float v5035 = (v5034 ? 0.0f : v5033);
                float v5043 = max(v5035, v5021);
                v5045 = v5043;
                _t43 = 5044u;
            }
            if (_t43 == 5044u)
            {
                uint v5046 = (4u | v5015);
                bool v5047 = (v4803 > v5045);
                v5048 = (v5047 ? v5046 : v5015);
                v5049 = mad(v4891, v4933, v4927);
                v5050 = mad(v4889, v4932, v4925);
                v5051 = mad(v4893, v4934, v4929);
                float v5052 = abs(v5050);
                float v5053 = abs(v5049);
                v5054 = max(v5052, v5053);
                if (v4798) {
                    _t43 = 5057u;
                } else {
                    _t43 = 5056u;
                }
            }
            if (_t43 == 5056u)
            {
                v5078 = v5054;
                _t43 = 5077u;
            }
            if (_t43 == 5057u)
            {
                float v5058 = (-0.5f + v5051);
                float v5059 = abs(v5058);
                float v5060 = (-0.400000006f + v5059);
                float v5065 = max(0.0f, v5060);
                float v5066 = (5.00000048f * v5065);
                bool v5067 = (v5065 == 0.0f);
                float v5068 = (v5067 ? 0.0f : v5066);
                float v5076 = max(v5068, v5054);
                v5078 = v5076;
                _t43 = 5077u;
            }
            if (_t43 == 5077u)
            {
                uint v5079 = firstbitlow(v5048);
                v5080 = (1u == v5079);
                v5081 = (2u == v5079);
                v5082 = (3u == v5079);
                float v5083 = float(int(v5079));
                float v5084 = (v5080 ? v4984 : v4939);
                float v5085 = (v5080 ? v4983 : v4938);
                float v5086 = (v5080 ? v4985 : v4940);
                float v5087 = (0.5f + v5083);
                float v5088 = (v5081 ? v5017 : v5084);
                float v5089 = (v5081 ? v5016 : v5085);
                v5090 = (v5081 ? v5018 : v5086);
                float v5091 = (v5082 ? v5049 : v5088);
                float v5092 = (v5082 ? v5050 : v5089);
                v5093 = (v5082 ? v5051 : v5090);
                float v5094 = (v5087 + v5091);
                v5095 = (0.5f + v5092);
                float v5096 = (0.25f * v5094);
                bool v5097 = (v5094 == 0.0f);
                v5098 = (v5097 ? 0.0f : v5096);
                v5099 = (1.0f < v4937);
                if (v5099) {
                    _t43 = 5101u;
                } else {
                    _t43 = 5100u;
                }
            }
            if (_t43 == 5100u)
            {
                float _t466 = v4967;
                float _t467 = v5012;
                float _t468 = v5090;
                float _t469 = v4937;
                float _t470 = v4898;
                float _t471 = v4900;
                float _t472 = v5078;
                float _t473 = v5045;
                float _t474 = v5095;
                float _t475 = v5098;
                float _t476 = v5093;
                v5792 = _t466;
                v5793 = _t467;
                v5794 = _t468;
                v5795 = _t469;
                v5796 = _t470;
                v5797 = _t471;
                v5798 = _t472;
                v5799 = _t473;
                v5800 = _t474;
                v5801 = _t475;
                v5802 = _t476;
                _t43 = 5791u;
            }
            if (_t43 == 5101u)
            {
                float v5102 = (v1292 + v1289);
                float v5103 = mad(v1289, v409, v642);
                float v5104 = mad(v1289, v410, v599);
                float v5105 = mad(v1289, v411, v638);
                v5106 = (1.0f / v4937);
                float v5107 = mad(v5102, v409, v642);
                float v5108 = mad(v5102, v410, v599);
                float v5109 = (v517 + v5103);
                float v5110 = mad(v5102, v411, v638);
                float v5111 = (v519 + v5104);
                float v5112 = (v517 + v5107);
                float v5113 = (v519 + v5108);
                float v5114 = (v521 + v5110);
                float v5115 = (v521 + v5105);
                float v5120 = (v900 * v5106);
                float v5124 = (v4809 * v5109);
                float v5127 = (v4811 * v5109);
                float v5130 = (v4813 * v5109);
                float v5131 = (v4809 * v5112);
                bool v5132 = (v5112 == 0.0f);
                bool v5133 = (v4843 || v5132);
                float v5134 = (v5133 ? 0.0f : v5131);
                float v5135 = (v4811 * v5112);
                bool v5136 = (v4847 || v5132);
                float v5137 = (v5136 ? 0.0f : v5135);
                float v5138 = (v4813 * v5112);
                bool v5139 = (v4851 || v5132);
                float v5140 = (v5139 ? 0.0f : v5138);
                float v5141 = mad(v4818, v5111, v5124);
                float v5142 = mad(v4820, v5111, v5127);
                float v5143 = mad(v4818, v5113, v5134);
                float v5144 = mad(v4820, v5113, v5137);
                float v5145 = mad(v4822, v5111, v5130);
                float v5146 = mad(v4822, v5113, v5140);
                float v5147 = mad(v4827, v5115, v5141);
                float v5148 = mad(v4829, v5115, v5142);
                float v5149 = mad(v4829, v5114, v5144);
                float v5150 = mad(v4827, v5114, v5143);
                float v5151 = mad(v4831, v5115, v5145);
                float v5152 = mad(v4831, v5114, v5146);
                float v5153 = (-1.0f + v900);
                v5154 = (v5149 - v5148);
                v5155 = (v5150 - v5147);
                v5156 = (v5152 - v5151);
                v5157 = (v5153 + v4937);
                v5158 = mad(v5120, v5154, v5148);
                v5159 = mad(v5120, v5155, v5147);
                float v5163 = (v5157 * v5106);
                v5164 = mad(v5120, v5156, v5151);
                v5165 = mad(v4862, v5159, v4898);
                v5166 = mad(v4864, v5158, v4900);
                v5167 = mad(v5163, v5155, v5147);
                v5168 = mad(v5163, v5154, v5148);
                v5169 = mad(v5163, v5156, v5151);
                v5170 = mad(v4866, v5164, v4902);
                float v5171 = abs(v5165);
                float v5172 = abs(v5166);
                v5173 = max(v5171, v5172);
                if (v4798) {
                    _t43 = 5176u;
                } else {
                    _t43 = 5175u;
                }
            }
            if (_t43 == 5175u)
            {
                v5197 = v5173;
                _t43 = 5196u;
            }
            if (_t43 == 5176u)
            {
                float v5177 = (-0.5f + v5170);
                float v5178 = abs(v5177);
                float v5179 = (-0.400000006f + v5178);
                float v5184 = max(0.0f, v5179);
                float v5185 = (5.00000048f * v5184);
                bool v5186 = (v5184 == 0.0f);
                float v5187 = (v5186 ? 0.0f : v5185);
                float v5195 = max(v5187, v5173);
                v5197 = v5195;
                _t43 = 5196u;
            }
            if (_t43 == 5196u)
            {
                bool v5198 = (v4803 > v5197);
                if (v5198) {
                    _t43 = 5200u;
                } else {
                    _t43 = 5199u;
                }
            }
            if (_t43 == 5199u)
            {
                v5212 = 8u;
                _t43 = 5211u;
            }
            if (_t43 == 5200u)
            {
                uint v5204 = (v147 + 1324u);
                float4 v5205 = float4(asfloat(h_ByteAddressBuffer(v137).Load(v5204)), 0.0f, 0.0f, 0.0f);
                float v5206 = v5205.x;
                float v5207 = WaveReadLaneFirst(v5206);
                uint v5208 = asuint(v5207);
                bool v5209 = (v5208 == 1065353216u);
                uint v5210 = (v5209 ? 9u : 8u);
                v5212 = v5210;
                _t43 = 5211u;
            }
            if (_t43 == 5211u)
            {
                v5213 = mad(v4871, v5159, v4907);
                v5214 = mad(v4873, v5158, v4909);
                v5215 = mad(v4875, v5164, v4911);
                float v5216 = abs(v5213);
                float v5217 = abs(v5214);
                v5218 = max(v5216, v5217);
                if (v4798) {
                    _t43 = 5221u;
                } else {
                    _t43 = 5220u;
                }
            }
            if (_t43 == 5220u)
            {
                v5242 = v5218;
                _t43 = 5241u;
            }
            if (_t43 == 5221u)
            {
                float v5222 = (-0.5f + v5215);
                float v5223 = abs(v5222);
                float v5224 = (-0.400000006f + v5223);
                float v5229 = max(0.0f, v5224);
                float v5230 = (5.00000048f * v5229);
                bool v5231 = (v5229 == 0.0f);
                float v5232 = (v5231 ? 0.0f : v5230);
                float v5240 = max(v5232, v5218);
                v5242 = v5240;
                _t43 = 5241u;
            }
            if (_t43 == 5241u)
            {
                uint v5243 = (2u | v5212);
                bool v5244 = (v4803 > v5242);
                v5245 = (v5244 ? v5243 : v5212);
                v5246 = mad(v4880, v5159, v4916);
                v5247 = mad(v4882, v5158, v4918);
                v5248 = mad(v4884, v5164, v4920);
                float v5249 = abs(v5246);
                float v5250 = abs(v5247);
                v5251 = max(v5249, v5250);
                if (v4798) {
                    _t43 = 5254u;
                } else {
                    _t43 = 5253u;
                }
            }
            if (_t43 == 5253u)
            {
                v5275 = v5251;
                _t43 = 5274u;
            }
            if (_t43 == 5254u)
            {
                float v5255 = (-0.5f + v5248);
                float v5256 = abs(v5255);
                float v5257 = (-0.400000006f + v5256);
                float v5262 = max(0.0f, v5257);
                float v5263 = (5.00000048f * v5262);
                bool v5264 = (v5262 == 0.0f);
                float v5265 = (v5264 ? 0.0f : v5263);
                float v5273 = max(v5265, v5251);
                v5275 = v5273;
                _t43 = 5274u;
            }
            if (_t43 == 5274u)
            {
                uint v5276 = (4u | v5245);
                bool v5277 = (v4803 > v5275);
                v5278 = (v5277 ? v5276 : v5245);
                v5279 = mad(v4889, v5159, v4925);
                v5280 = mad(v4891, v5158, v4927);
                v5281 = mad(v4893, v5164, v4929);
                float v5282 = abs(v5279);
                float v5283 = abs(v5280);
                v5284 = max(v5282, v5283);
                if (v4798) {
                    _t43 = 5287u;
                } else {
                    _t43 = 5286u;
                }
            }
            if (_t43 == 5286u)
            {
                v5308 = v5284;
                _t43 = 5307u;
            }
            if (_t43 == 5287u)
            {
                float v5288 = (-0.5f + v5281);
                float v5289 = abs(v5288);
                float v5290 = (-0.400000006f + v5289);
                float v5295 = max(0.0f, v5290);
                float v5296 = (5.00000048f * v5295);
                bool v5297 = (v5295 == 0.0f);
                float v5298 = (v5297 ? 0.0f : v5296);
                float v5306 = max(v5298, v5284);
                v5308 = v5306;
                _t43 = 5307u;
            }
            if (_t43 == 5307u)
            {
                v5309 = firstbitlow(v5278);
                v5310 = (1u == v5309);
                v5311 = (2u == v5309);
                v5312 = (3u == v5309);
                float v5313 = (v5310 ? v5214 : v5166);
                float v5314 = (v5310 ? v5213 : v5165);
                float v5315 = float(int(v5309));
                float v5316 = (v5310 ? v5215 : v5170);
                float v5317 = (v5311 ? v5247 : v5313);
                float v5318 = (v5311 ? v5246 : v5314);
                float v5319 = (0.5f + v5315);
                float v5320 = (v5311 ? v5248 : v5316);
                float v5321 = (v5312 ? v5280 : v5317);
                float v5322 = (v5312 ? v5279 : v5318);
                v5323 = mad(v4862, v5167, v4898);
                v5324 = mad(v4864, v5168, v4900);
                v5325 = (v5319 + v5321);
                v5326 = (v5312 ? v5281 : v5320);
                v5327 = mad(v4866, v5169, v4902);
                v5328 = (0.5f + v5322);
                float v5329 = abs(v5323);
                float v5330 = abs(v5324);
                v5331 = max(v5329, v5330);
                float v5333 = (0.25f * v5325);
                bool v5334 = (v5325 == 0.0f);
                v5335 = (v5334 ? 0.0f : v5333);
                if (v4798) {
                    _t43 = 5337u;
                } else {
                    _t43 = 5336u;
                }
            }
            if (_t43 == 5336u)
            {
                v5358 = v5331;
                _t43 = 5357u;
            }
            if (_t43 == 5337u)
            {
                float v5338 = (-0.5f + v5327);
                float v5339 = abs(v5338);
                float v5340 = (-0.400000006f + v5339);
                float v5345 = max(0.0f, v5340);
                float v5346 = (5.00000048f * v5345);
                bool v5347 = (v5345 == 0.0f);
                float v5348 = (v5347 ? 0.0f : v5346);
                float v5356 = max(v5348, v5331);
                v5358 = v5356;
                _t43 = 5357u;
            }
            if (_t43 == 5357u)
            {
                bool v5359 = (v4803 > v5358);
                if (v5359) {
                    _t43 = 5361u;
                } else {
                    _t43 = 5360u;
                }
            }
            if (_t43 == 5360u)
            {
                v5373 = 8u;
                _t43 = 5372u;
            }
            if (_t43 == 5361u)
            {
                uint v5365 = (v147 + 1324u);
                float4 v5366 = float4(asfloat(h_ByteAddressBuffer(v137).Load(v5365)), 0.0f, 0.0f, 0.0f);
                float v5367 = v5366.x;
                float v5368 = WaveReadLaneFirst(v5367);
                uint v5369 = asuint(v5368);
                bool v5370 = (v5369 == 1065353216u);
                uint v5371 = (v5370 ? 9u : 8u);
                v5373 = v5371;
                _t43 = 5372u;
            }
            if (_t43 == 5372u)
            {
                v5374 = mad(v4871, v5167, v4907);
                v5375 = mad(v4873, v5168, v4909);
                v5376 = mad(v4875, v5169, v4911);
                float v5377 = abs(v5374);
                float v5378 = abs(v5375);
                v5379 = max(v5377, v5378);
                if (v4798) {
                    _t43 = 5382u;
                } else {
                    _t43 = 5381u;
                }
            }
            if (_t43 == 5381u)
            {
                v5403 = v5379;
                _t43 = 5402u;
            }
            if (_t43 == 5382u)
            {
                float v5383 = (-0.5f + v5376);
                float v5384 = abs(v5383);
                float v5385 = (-0.400000006f + v5384);
                float v5390 = max(0.0f, v5385);
                float v5391 = (5.00000048f * v5390);
                bool v5392 = (v5390 == 0.0f);
                float v5393 = (v5392 ? 0.0f : v5391);
                float v5401 = max(v5393, v5379);
                v5403 = v5401;
                _t43 = 5402u;
            }
            if (_t43 == 5402u)
            {
                bool v5404 = (v4803 > v5403);
                uint v5405 = (2u | v5373);
                v5406 = (v5404 ? v5405 : v5373);
                v5407 = mad(v4880, v5167, v4916);
                v5408 = mad(v4882, v5168, v4918);
                v5409 = mad(v4884, v5169, v4920);
                float v5410 = abs(v5407);
                float v5411 = abs(v5408);
                v5412 = max(v5410, v5411);
                if (v4798) {
                    _t43 = 5415u;
                } else {
                    _t43 = 5414u;
                }
            }
            if (_t43 == 5414u)
            {
                v5436 = v5412;
                _t43 = 5435u;
            }
            if (_t43 == 5415u)
            {
                float v5416 = (-0.5f + v5409);
                float v5417 = abs(v5416);
                float v5418 = (-0.400000006f + v5417);
                float v5423 = max(0.0f, v5418);
                float v5424 = (5.00000048f * v5423);
                bool v5425 = (v5423 == 0.0f);
                float v5426 = (v5425 ? 0.0f : v5424);
                float v5434 = max(v5426, v5412);
                v5436 = v5434;
                _t43 = 5435u;
            }
            if (_t43 == 5435u)
            {
                uint v5437 = (4u | v5406);
                bool v5438 = (v4803 > v5436);
                uint v5439 = (v5438 ? v5437 : v5406);
                bool v5440 = (0.0f > v5326);
                v5441 = firstbitlow(v5439);
                bool v5442 = (1u == v5441);
                bool v5443 = (2u == v5441);
                bool v5444 = (3u == v5441);
                float v5445 = (v5442 ? v5375 : v5324);
                float v5446 = (v5442 ? v5374 : v5323);
                float v5447 = float(int(v5441));
                float v5448 = mad(v4891, v5168, v4927);
                float v5449 = (v5442 ? v5376 : v5327);
                float v5450 = (v5443 ? v5408 : v5445);
                float v5451 = mad(v4889, v5167, v4925);
                float v5452 = (v5443 ? v5407 : v5446);
                float v5453 = (0.5f + v5447);
                float v5454 = (v5443 ? v5409 : v5449);
                float v5455 = (v5444 ? v5448 : v5450);
                float v5456 = mad(v4893, v5169, v4929);
                float v5457 = (v5444 ? v5451 : v5452);
                v5458 = (v5453 + v5455);
                v5459 = (v5444 ? v5456 : v5454);
                v5460 = (0.5f + v5457);
                float v5461 = (0.25f * v5458);
                bool v5462 = (v5458 == 0.0f);
                v5463 = (v5462 ? 0.0f : v5461);
                bool v5464 = (!(1.0f < v5326));
                bool v5465 = (v5440 ? false : v5464);
                float v5466 = (v5310 ? v5242 : v5197);
                float v5467 = (v5311 ? v5275 : v5466);
                float v5468 = (v5312 ? v5308 : v5467);
                float v5469 = abs(v5468);
                bool v5470 = (v5469 <= 0.5f);
                uint v5471 = (v5470 ? 4294967295u : 0u);
                uint v5472 = (v5465 ? v5471 : 0u);
                bool v5473 = (4294967295u == v5472);
                if (v5473) {
                    _t43 = 5475u;
                } else {
                    _t43 = 5474u;
                }
            }
            if (_t43 == 5474u)
            {
                float _t477 = v4261;
                float _t478 = v4261;
                float _t479 = v4261;
                float _t480 = v5095;
                float _t481 = v5098;
                float _t482 = v5093;
                v5785 = _t477;
                v5786 = _t478;
                v5787 = _t479;
                v5788 = _t480;
                v5789 = _t481;
                v5790 = _t482;
                _t43 = 5784u;
            }
            if (_t43 == 5475u)
            {
                float v5482 = WaveReadLaneFirst(asfloat(h_t252_8));
                uint v5483 = asuint(v5482);
                uint v5484 = min(v5483, NULL_SLOT);
                float4 v5489 = h_Texture2D_float4(v5484).SampleLevel(s6, float2(v5095, v5098), 0.0f);
                float v5490 = v5489.x;
                bool v5491 = (v5490 < v5093);
                if (v5491) {
                    _t43 = 5493u;
                } else {
                    _t43 = 5492u;
                }
            }
            if (_t43 == 5492u)
            {
                float _t483 = 1.0f;
                float _t484 = 1.0f;
                float _t485 = 1.0f;
                v5510 = _t483;
                v5511 = _t484;
                v5512 = _t485;
                _t43 = 5509u;
            }
            if (_t43 == 5493u)
            {
                float v5500 = WaveReadLaneFirst(asfloat(h_t252_5));
                uint v5501 = asuint(v5500);
                uint v5502 = min(v5501, NULL_SLOT);
                float4 v5505 = h_Texture2D_float4(v5502).SampleLevel(s0, float2(v5095, v5098), 0.0f);
                float v5506 = v5505.x;
                float v5507 = v5505.y;
                float v5508 = v5505.z;
                float _t486 = v5506;
                float _t487 = v5507;
                float _t488 = v5508;
                v5510 = _t486;
                v5511 = _t487;
                v5512 = _t488;
                _t43 = 5509u;
            }
            if (_t43 == 5509u)
            {
                v5513 = (-1.0f + v4937);
                v5514 = (1.0f < v5513);
                float v5521 = WaveReadLaneFirst(asfloat(h_t252_24));
                uint v5522 = asuint(v5521);
                v5523 = min(v5522, NULL_SLOT);
                float4 v5528 = float4(h_Texture2D_float4(v5523).SampleCmpLevelZero(s7, float2(v5328, v5335), v5326), 0.0f, 0.0f, 0.0f);
                v5529 = v5528.x;
                v5530 = (v5309 == v5441);
                if (v5530) {
                    _t43 = 5532u;
                } else {
                    _t43 = 5531u;
                }
            }
            if (_t43 == 5531u)
            {
                float _t489 = v4898;
                float _t490 = v4900;
                float _t491 = v4902;
                float _t492 = v5155;
                float _t493 = v5154;
                float _t494 = v5529;
                v5573 = _t489;
                v5574 = _t490;
                v5575 = _t491;
                v5576 = _t492;
                v5577 = _t493;
                v5578 = _t494;
                _t43 = 5572u;
            }
            if (_t43 == 5532u)
            {
                if (v5514) {
                    _t43 = 5534u;
                } else {
                    _t43 = 5533u;
                }
            }
            if (_t43 == 5533u)
            {
                float _t495 = v4900;
                float _t496 = v4902;
                float _t497 = v5155;
                float _t498 = v5154;
                float _t499 = v5529;
                v5564 = _t495;
                v5565 = _t496;
                v5566 = _t497;
                v5567 = _t498;
                v5568 = _t499;
                _t43 = 5563u;
            }
            if (_t43 == 5534u)
            {
                uint _t500 = 0u;
                float _t501 = 1.0f;
                float _t502 = v5529;
                v5536 = _t500;
                v5537 = _t501;
                v5538 = _t502;
                _t43 = 5535u;
            }
            if (_t43 == 5535u)
            {
                uint _t503 = 0u;
                for (;;)
                {
                    float v5539 = (1.0f / v5513);
                    float v5540 = (v5458 - v5325);
                    float v5541 = (v5460 - v5328);
                    v5542 = (v5459 - v5326);
                    float v5543 = (0.25f * v5540);
                    bool v5544 = (v5540 == 0.0f);
                    float v5545 = (v5544 ? 0.0f : v5543);
                    float v5546 = (v5537 * v5539);
                    bool v5547 = (v5537 == 0.0f);
                    bool v5548 = (v5539 == 0.0f);
                    bool v5549 = (v5547 || v5548);
                    float v5550 = (v5549 ? 0.0f : v5546);
                    v5551 = (1.0f + v5537);
                    v5552 = mad(v5550, v5541, v5328);
                    v5553 = mad(v5545, v5550, v5335);
                    float v5554 = mad(v5550, v5542, v5326);
                    float4 v5555 = float4(h_Texture2D_float4(v5523).SampleCmpLevelZero(s7, float2(v5552, v5553), v5554), 0.0f, 0.0f, 0.0f);
                    float v5556 = v5555.x;
                    v5557 = (v5556 + v5538);
                    bool v5558 = (v5551 >= v5513);
                    if (v5558) {
                        break;
                    } else {
                        _t503 = 5559u;
                    }
                    if (_t503 == 5559u)
                    {
                        uint v5560 = (v5536 + 1u);
                        bool v5561 = (v5560 < 65536u);
                        if (v5561) {
                            uint _t504 = v5560;
                            float _t505 = v5551;
                            float _t506 = v5557;
                            v5536 = _t504;
                            v5537 = _t505;
                            v5538 = _t506;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t43 = 5562u;
            }
            if (_t43 == 5562u)
            {
                float _t507 = v5553;
                float _t508 = v5552;
                float _t509 = v5542;
                float _t510 = v5551;
                float _t511 = v5557;
                v5564 = _t507;
                v5565 = _t508;
                v5566 = _t509;
                v5567 = _t510;
                v5568 = _t511;
                _t43 = 5563u;
            }
            if (_t43 == 5563u)
            {
                float4 v5569 = float4(h_Texture2D_float4(v5523).SampleCmpLevelZero(s7, float2(v5460, v5463), v5459), 0.0f, 0.0f, 0.0f);
                float v5570 = v5569.x;
                float v5571 = (v5570 + v5568);
                float _t512 = v5571;
                float _t513 = v5564;
                float _t514 = v5565;
                float _t515 = v5566;
                float _t516 = v5567;
                float _t517 = v5568;
                v5573 = _t512;
                v5574 = _t513;
                v5575 = _t514;
                v5576 = _t515;
                v5577 = _t516;
                v5578 = _t517;
                _t43 = 5572u;
            }
            if (_t43 == 5572u)
            {
                if (v5530) {
                    _t43 = 5762u;
                } else {
                    _t43 = 5579u;
                }
            }
            if (_t43 == 5579u)
            {
                if (v5514) {
                    _t43 = 5581u;
                } else {
                    _t43 = 5580u;
                }
            }
            if (_t43 == 5580u)
            {
                float _t518 = v5578;
                float _t519 = v5093;
                v5757 = _t518;
                v5758 = _t519;
                _t43 = 5756u;
            }
            if (_t43 == 5581u)
            {
                uint _t520 = 0u;
                float _t521 = v5578;
                float _t522 = 1.0f;
                v5583 = _t520;
                v5584 = _t521;
                v5585 = _t522;
                _t43 = 5582u;
            }
            if (_t43 == 5582u)
            {
                uint _t523 = 0u;
                for (;;)
                {
                    float v5586 = (v5157 - v900);
                    float v5587 = (1.0f / v5513);
                    float v5591 = (v5586 * v5106);
                    float v5592 = (v5585 * v5587);
                    bool v5593 = (v5585 == 0.0f);
                    bool v5594 = (v5587 == 0.0f);
                    bool v5595 = (v5593 || v5594);
                    float v5596 = (v5595 ? 0.0f : v5592);
                    float v5597 = (v5576 * v5591);
                    bool v5598 = (v5576 == 0.0f);
                    bool v5599 = (v5591 == 0.0f);
                    bool v5600 = (v5598 || v5599);
                    float v5601 = (v5600 ? 0.0f : v5597);
                    float v5602 = (v5577 * v5591);
                    bool v5603 = (v5577 == 0.0f);
                    bool v5604 = (v5603 || v5599);
                    float v5605 = (v5604 ? 0.0f : v5602);
                    float v5606 = (v5156 * v5591);
                    bool v5607 = (v5156 == 0.0f);
                    bool v5608 = (v5607 || v5599);
                    float v5609 = (v5608 ? 0.0f : v5606);
                    v5610 = mad(v5596, v5601, v5159);
                    v5611 = mad(v5596, v5605, v5158);
                    v5612 = mad(v5596, v5609, v5164);
                    v5613 = mad(v4862, v5610, v5573);
                    v5614 = mad(v4864, v5611, v5574);
                    v5615 = mad(v4866, v5612, v5575);
                    float v5616 = abs(v5613);
                    float v5617 = abs(v5614);
                    v5618 = max(v5616, v5617);
                    if (v4798) {
                        _t523 = 5621u;
                    } else {
                        _t523 = 5620u;
                    }
                    if (_t523 == 5620u)
                    {
                        v5642 = v5618;
                        _t523 = 5641u;
                    }
                    if (_t523 == 5621u)
                    {
                        float v5622 = (-0.5f + v5615);
                        float v5623 = abs(v5622);
                        float v5624 = (-0.400000006f + v5623);
                        float v5629 = max(0.0f, v5624);
                        float v5630 = (5.00000048f * v5629);
                        bool v5631 = (v5629 == 0.0f);
                        float v5632 = (v5631 ? 0.0f : v5630);
                        float v5640 = max(v5632, v5618);
                        v5642 = v5640;
                        _t523 = 5641u;
                    }
                    if (_t523 == 5641u)
                    {
                        bool v5643 = (v4803 > v5642);
                        if (v5643) {
                            _t523 = 5645u;
                        } else {
                            _t523 = 5644u;
                        }
                    }
                    if (_t523 == 5644u)
                    {
                        v5657 = 8u;
                        _t523 = 5656u;
                    }
                    if (_t523 == 5645u)
                    {
                        uint v5649 = (v147 + 1324u);
                        float4 v5650 = float4(asfloat(h_ByteAddressBuffer(v137).Load(v5649)), 0.0f, 0.0f, 0.0f);
                        float v5651 = v5650.x;
                        float v5652 = WaveReadLaneFirst(v5651);
                        uint v5653 = asuint(v5652);
                        bool v5654 = (v5653 == 1065353216u);
                        uint v5655 = (v5654 ? 9u : 8u);
                        v5657 = v5655;
                        _t523 = 5656u;
                    }
                    if (_t523 == 5656u)
                    {
                        v5658 = mad(v4871, v5610, v4907);
                        v5659 = mad(v4873, v5611, v4909);
                        v5660 = mad(v4875, v5612, v4911);
                        float v5661 = abs(v5658);
                        float v5662 = abs(v5659);
                        v5663 = max(v5661, v5662);
                        if (v4798) {
                            _t523 = 5666u;
                        } else {
                            _t523 = 5665u;
                        }
                    }
                    if (_t523 == 5665u)
                    {
                        v5687 = v5663;
                        _t523 = 5686u;
                    }
                    if (_t523 == 5666u)
                    {
                        float v5667 = (-0.5f + v5660);
                        float v5668 = abs(v5667);
                        float v5669 = (-0.400000006f + v5668);
                        float v5674 = max(0.0f, v5669);
                        float v5675 = (5.00000048f * v5674);
                        bool v5676 = (v5674 == 0.0f);
                        float v5677 = (v5676 ? 0.0f : v5675);
                        float v5685 = max(v5677, v5663);
                        v5687 = v5685;
                        _t523 = 5686u;
                    }
                    if (_t523 == 5686u)
                    {
                        uint v5688 = (2u | v5657);
                        bool v5689 = (v4803 > v5687);
                        v5690 = (v5689 ? v5688 : v5657);
                        v5691 = mad(v4880, v5610, v4916);
                        v5692 = mad(v4882, v5611, v4918);
                        v5693 = mad(v4884, v5612, v4920);
                        float v5694 = abs(v5691);
                        float v5695 = abs(v5692);
                        v5696 = max(v5694, v5695);
                        if (v4798) {
                            _t523 = 5699u;
                        } else {
                            _t523 = 5698u;
                        }
                    }
                    if (_t523 == 5698u)
                    {
                        v5720 = v5696;
                        _t523 = 5719u;
                    }
                    if (_t523 == 5699u)
                    {
                        float v5700 = (-0.5f + v5693);
                        float v5701 = abs(v5700);
                        float v5702 = (-0.400000006f + v5701);
                        float v5707 = max(0.0f, v5702);
                        float v5708 = (5.00000048f * v5707);
                        bool v5709 = (v5707 == 0.0f);
                        float v5710 = (v5709 ? 0.0f : v5708);
                        float v5718 = max(v5710, v5696);
                        v5720 = v5718;
                        _t523 = 5719u;
                    }
                    if (_t523 == 5719u)
                    {
                        uint v5721 = (4u | v5690);
                        bool v5722 = (v4803 > v5720);
                        uint v5723 = (v5722 ? v5721 : v5690);
                        v5724 = (1.0f + v5585);
                        uint v5725 = firstbitlow(v5723);
                        bool v5726 = (1u == v5725);
                        bool v5727 = (2u == v5725);
                        bool v5728 = (3u == v5725);
                        float v5729 = (v5726 ? v5659 : v5614);
                        float v5730 = (v5726 ? v5658 : v5613);
                        float v5731 = float(int(v5725));
                        float v5732 = mad(v4891, v5611, v4927);
                        float v5733 = (v5726 ? v5660 : v5615);
                        float v5734 = (v5727 ? v5692 : v5729);
                        float v5735 = mad(v4889, v5610, v4925);
                        float v5736 = (v5727 ? v5691 : v5730);
                        float v5737 = (0.5f + v5731);
                        float v5738 = (v5727 ? v5693 : v5733);
                        float v5739 = (v5728 ? v5732 : v5734);
                        float v5740 = mad(v4893, v5612, v4929);
                        float v5741 = (v5728 ? v5735 : v5736);
                        float v5742 = (v5737 + v5739);
                        float v5743 = (v5728 ? v5740 : v5738);
                        float v5744 = (0.5f + v5741);
                        float v5745 = (0.25f * v5742);
                        bool v5746 = (v5742 == 0.0f);
                        float v5747 = (v5746 ? 0.0f : v5745);
                        float4 v5748 = float4(h_Texture2D_float4(v5523).SampleCmpLevelZero(s7, float2(v5744, v5747), v5743), 0.0f, 0.0f, 0.0f);
                        v5749 = v5748.x;
                        v5750 = (v5749 + v5584);
                        bool v5751 = (v5724 >= v5513);
                        if (v5751) {
                            break;
                        } else {
                            _t523 = 5752u;
                        }
                    }
                    if (_t523 == 5752u)
                    {
                        uint v5753 = (v5583 + 1u);
                        bool v5754 = (v5753 < 65536u);
                        if (v5754) {
                            uint _t524 = v5753;
                            float _t525 = v5750;
                            float _t526 = v5724;
                            v5583 = _t524;
                            v5584 = _t525;
                            v5585 = _t526;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t43 = 5755u;
            }
            if (_t43 == 5755u)
            {
                float _t527 = v5750;
                float _t528 = v5749;
                v5757 = _t527;
                v5758 = _t528;
                _t43 = 5756u;
            }
            if (_t43 == 5756u)
            {
                float4 v5759 = float4(h_Texture2D_float4(v5523).SampleCmpLevelZero(s7, float2(v5460, v5463), v5459), 0.0f, 0.0f, 0.0f);
                float v5760 = v5759.x;
                float v5761 = (v5760 + v5757);
                float _t529 = v5761;
                float _t530 = v5757;
                float _t531 = v5758;
                v5764 = _t529;
                v5765 = _t530;
                v5766 = _t531;
                _t43 = 5763u;
            }
            if (_t43 == 5762u)
            {
                float _t532 = v5573;
                float _t533 = v5578;
                float _t534 = v5093;
                v5764 = _t532;
                v5765 = _t533;
                v5766 = _t534;
                _t43 = 5763u;
            }
            if (_t43 == 5763u)
            {
                float v5770 = (v5764 * v5106);
                float v5775 = (v5770 * v5510);
                float v5779 = (v5770 * v5511);
                float v5783 = (v5770 * v5512);
                float _t535 = v5775;
                float _t536 = v5779;
                float _t537 = v5783;
                float _t538 = v5765;
                float _t539 = v5513;
                float _t540 = v5766;
                v5785 = _t535;
                v5786 = _t536;
                v5787 = _t537;
                v5788 = _t538;
                v5789 = _t539;
                v5790 = _t540;
                _t43 = 5784u;
            }
            if (_t43 == 5784u)
            {
                float _t541 = v5785;
                float _t542 = v5786;
                float _t543 = v5787;
                float _t544 = v5786;
                float _t545 = v5785;
                float _t546 = v5787;
                float _t547 = v5156;
                float _t548 = v5158;
                float _t549 = v5788;
                float _t550 = v5789;
                float _t551 = v5790;
                v5792 = _t541;
                v5793 = _t542;
                v5794 = _t543;
                v5795 = _t544;
                v5796 = _t545;
                v5797 = _t546;
                v5798 = _t547;
                v5799 = _t548;
                v5800 = _t549;
                v5801 = _t550;
                v5802 = _t551;
                _t43 = 5791u;
            }
            if (_t43 == 5791u)
            {
                if (v5099) {
                    _t43 = 5910u;
                } else {
                    _t43 = 5803u;
                }
            }
            if (_t43 == 5803u)
            {
                bool v5804 = (1.0f < v5802);
                bool v5805 = (!(0.0f > v5802));
                bool v5806 = (v5804 ? false : v5805);
                float v5807 = (v5080 ? v5793 : v5792);
                float v5808 = (v5081 ? v5799 : v5807);
                float v5809 = (v5082 ? v5798 : v5808);
                float v5810 = abs(v5809);
                bool v5811 = (v5810 <= 0.5f);
                uint v5812 = (v5811 ? 4294967295u : 0u);
                uint v5813 = (v5806 ? v5812 : 0u);
                bool v5814 = (4294967295u == v5813);
                if (v5814) {
                    _t43 = 5816u;
                } else {
                    _t43 = 5815u;
                }
            }
            if (_t43 == 5815u)
            {
                float _t552 = v4261;
                float _t553 = v4261;
                float _t554 = v4261;
                float _t555 = v4261;
                float _t556 = v4261;
                float _t557 = v4261;
                v5912 = _t552;
                v5913 = _t553;
                v5914 = _t554;
                v5915 = _t555;
                v5916 = _t556;
                v5917 = _t557;
                _t43 = 5911u;
            }
            if (_t43 == 5816u)
            {
                float v5823 = WaveReadLaneFirst(asfloat(h_t252_14));
                uint v5824 = asuint(v5823);
                uint v5825 = min(v5824, NULL_SLOT);
                float4 v5830 = h_Texture2D_float4(v5825).SampleLevel(s6, float2(v5800, v5801), 0.0f);
                v5831 = v5830.x;
                float v5832 = v5830.y;
                bool v5833 = (v5802 <= v5832);
                if (v5833) {
                    _t43 = 5835u;
                } else {
                    _t43 = 5834u;
                }
            }
            if (_t43 == 5834u)
            {
                float _t558 = 0.0f;
                float _t559 = 0.0f;
                float _t560 = 0.0f;
                v5907 = _t558;
                v5908 = _t559;
                v5909 = _t560;
                _t43 = 5906u;
            }
            if (_t43 == 5835u)
            {
                float v5842 = WaveReadLaneFirst(asfloat(h_t252_8));
                uint v5843 = asuint(v5842);
                uint v5844 = min(v5843, NULL_SLOT);
                float4 v5847 = h_Texture2D_float4(v5844).SampleLevel(s6, float2(v5800, v5801), 0.0f);
                float v5848 = v5847.x;
                bool v5849 = (v5848 < v5802);
                if (v5849) {
                    _t43 = 5851u;
                } else {
                    _t43 = 5850u;
                }
            }
            if (_t43 == 5850u)
            {
                float _t561 = 1.0f;
                float _t562 = 1.0f;
                float _t563 = 1.0f;
                v5868 = _t561;
                v5869 = _t562;
                v5870 = _t563;
                _t43 = 5867u;
            }
            if (_t43 == 5851u)
            {
                float v5858 = WaveReadLaneFirst(asfloat(h_t252_5));
                uint v5859 = asuint(v5858);
                uint v5860 = min(v5859, NULL_SLOT);
                float4 v5863 = h_Texture2D_float4(v5860).SampleLevel(s0, float2(v5800, v5801), 0.0f);
                float v5864 = v5863.x;
                float v5865 = v5863.y;
                float v5866 = v5863.z;
                float _t564 = v5864;
                float _t565 = v5865;
                float _t566 = v5866;
                v5868 = _t564;
                v5869 = _t565;
                v5870 = _t566;
                _t43 = 5867u;
            }
            if (_t43 == 5867u)
            {
                bool v5871 = (v5802 >= v5831);
                if (v5871) {
                    _t43 = 5873u;
                } else {
                    _t43 = 5872u;
                }
            }
            if (_t43 == 5872u)
            {
                float _t567 = v5868;
                float _t568 = v5869;
                float _t569 = v5870;
                v5903 = _t567;
                v5904 = _t568;
                v5905 = _t569;
                _t43 = 5902u;
            }
            if (_t43 == 5873u)
            {
                float v5880 = WaveReadLaneFirst(asfloat(h_t252_24));
                uint v5881 = asuint(v5880);
                uint v5882 = min(v5881, NULL_SLOT);
                float4 v5887 = float4(h_Texture2D_float4(v5882).SampleCmpLevelZero(s7, float2(v5800, v5801), v5802), 0.0f, 0.0f, 0.0f);
                float v5888 = v5887.x;
                float v5893 = (v5888 * v5868);
                float v5897 = (v5888 * v5869);
                float v5901 = (v5888 * v5870);
                float _t570 = v5893;
                float _t571 = v5897;
                float _t572 = v5901;
                v5903 = _t570;
                v5904 = _t571;
                v5905 = _t572;
                _t43 = 5902u;
            }
            if (_t43 == 5902u)
            {
                float _t573 = v5903;
                float _t574 = v5904;
                float _t575 = v5905;
                v5907 = _t573;
                v5908 = _t574;
                v5909 = _t575;
                _t43 = 5906u;
            }
            if (_t43 == 5906u)
            {
                float _t576 = v5907;
                float _t577 = v5908;
                float _t578 = v5909;
                float _t579 = v5908;
                float _t580 = v5907;
                float _t581 = v5909;
                v5912 = _t576;
                v5913 = _t577;
                v5914 = _t578;
                v5915 = _t579;
                v5916 = _t580;
                v5917 = _t581;
                _t43 = 5911u;
            }
            if (_t43 == 5910u)
            {
                float _t582 = v5792;
                float _t583 = v5793;
                float _t584 = v5794;
                float _t585 = v5795;
                float _t586 = v5796;
                float _t587 = v5797;
                v5912 = _t582;
                v5913 = _t583;
                v5914 = _t584;
                v5915 = _t585;
                v5916 = _t586;
                v5917 = _t587;
                _t43 = 5911u;
            }
            if (_t43 == 5911u)
            {
                float _t588 = v5912;
                float _t589 = v5913;
                float _t590 = v5914;
                float _t591 = v5915;
                float _t592 = v5916;
                float _t593 = v5917;
                v5920 = _t588;
                v5921 = _t589;
                v5922 = _t590;
                v5923 = _t591;
                v5924 = _t592;
                v5925 = _t593;
                _t43 = 5919u;
            }
            if (_t43 == 5918u)
            {
                float _t594 = 1.0f;
                float _t595 = 1.0f;
                float _t596 = 1.0f;
                float _t597 = v4722;
                float _t598 = v4722;
                float _t599 = v4722;
                v5920 = _t594;
                v5921 = _t595;
                v5922 = _t596;
                v5923 = _t597;
                v5924 = _t598;
                v5925 = _t599;
                _t43 = 5919u;
            }
            if (_t43 == 5919u)
            {
                float v5926 = (0.000125000006f * v1303);
                v5927 = (v1303 == 0.0f);
                float v5928 = (v5927 ? 0.0f : v5926);
                float v5929 = (v5923 - v4722);
                float v5930 = (v5924 - v4722);
                float v5931 = (v5925 - v4722);
                float v5932 = log2(v5928);
                v5933 = mad(v993, v5929, v4722);
                uint v5937 = (v544 + 1024u);
                float2 _cl10 = asfloat(h_ByteAddressBuffer(v534).Load2(v5937));
                float v5939 = _cl10.x;
                float v5940 = WaveReadLaneFirst(v5939);
                float v5946 = _cl10.y;
                float v5947 = WaveReadLaneFirst(v5946);
                float v5954 = WaveReadLaneFirst(asfloat(h_t252_11));
                uint v5955 = asuint(v5954);
                uint v5956 = (v5955 >> 31u);
                bool v5957 = (v5956 != 0u);
                uint v5958 = (v5957 ? HEAP_VIEW_SLOT : v5955);
                uint v5959 = (v5955 << 4u);
                v5960 = min(v5958, NULL_SLOT);
                float v5968 = WaveReadLaneFirst(asfloat(h_t253_33));
                uint v5969 = asuint(v5968);
                v5970 = (v5957 ? v5959 : v5969);
                uint v5974 = (v5970 + 8u);
                float4 v5975 = float4(asfloat(h_ByteAddressBuffer(v5960).Load(v5974)), 0.0f, 0.0f, 0.0f);
                float v5976 = v5975.x;
                v5977 = WaveReadLaneFirst(v5976);
                uint v5981 = (v544 + 1996u);
                float3 _cl11 = asfloat(h_ByteAddressBuffer(v534).Load3(v5981));
                float v5983 = _cl11.x;
                float v5984 = WaveReadLaneFirst(v5983);
                float v5990 = _cl11.y;
                float v5991 = WaveReadLaneFirst(v5990);
                float v5997 = _cl11.z;
                float v5998 = WaveReadLaneFirst(v5997);
                float v5999 = (0.25f * v5932);
                bool v6000 = (v5932 == 0.0f);
                float v6001 = (v6000 ? 0.0f : v5999);
                float v6002 = exp2(v6001);
                float v6003 = mad(v5998, v3319, v5984);
                float v6004 = mad(v5998, v3320, v5991);
                float v6011 = WaveReadLaneFirst(asfloat(h_t252_28));
                uint v6012 = asuint(v6011);
                uint v6013 = min(v6012, NULL_SLOT);
                float4 v6016 = h_Texture2DArray_float4(v6013).SampleLevel(s0, float3(v6003, v6004, 0.0f), 0.0f);
                float v6017 = v6016.x;
                float v6018 = v6016.y;
                float v6019 = v6016.z;
                float v6026 = WaveReadLaneFirst(asfloat(h_t252_3));
                uint v6027 = asuint(v6026);
                uint v6028 = min(v6027, NULL_SLOT);
                float4 v6031 = h_Texture2DArray_float4(v6028).SampleLevel(s0, float3(v6003, v6004, 0.0f), 0.0f);
                float v6032 = v6031.x;
                float v6033 = v6031.y;
                float v6034 = v6031.z;
                float v6041 = WaveReadLaneFirst(asfloat(h_t252_23));
                uint v6042 = asuint(v6041);
                uint v6043 = (v6042 >> 31u);
                bool v6044 = (v6043 != 0u);
                uint v6045 = (v6044 ? HEAP_VIEW_SLOT : v6042);
                uint v6046 = (v6042 << 4u);
                uint v6047 = min(v6045, NULL_SLOT);
                float v6055 = WaveReadLaneFirst(asfloat(h_t253_34));
                uint v6056 = asuint(v6055);
                uint v6057 = (v6044 ? v6046 : v6056);
                uint v6061 = (v6057 + 144u);
                float4 _cl12 = asfloat(h_ByteAddressBuffer(v6047).Load4(v6061));
                float v6063 = _cl12.x;
                v6064 = WaveReadLaneFirst(v6063);
                float v6070 = _cl12.y;
                v6071 = WaveReadLaneFirst(v6070);
                float v6077 = _cl12.z;
                v6078 = WaveReadLaneFirst(v6077);
                float v6084 = _cl12.w;
                float v6085 = WaveReadLaneFirst(v6084);
                float v6092 = WaveReadLaneFirst(asfloat(h_t252_19));
                uint v6093 = asuint(v6092);
                uint v6094 = min(v6093, NULL_SLOT);
                float4 v6097 = h_Texture1D_float4(v6094).SampleLevel(s0, v6002, 0.0f);
                float v6098 = v6097.x;
                float v6099 = v6097.y;
                float v6100 = v6097.z;
                uint v6101 = (v31 + 1104u);
                uint v6102 = min(v6101, 2147483584u);
                float4 v6103 = asfloat(h_ByteAddressBuffer(v32).Load4(v6102));
                float v6104 = v6103.x;
                float v6105 = WaveReadLaneFirst(v6104);
                float v6106 = v6103.y;
                float v6107 = WaveReadLaneFirst(v6106);
                float v6108 = v6103.z;
                float v6109 = WaveReadLaneFirst(v6108);
                float v6110 = v6103.w;
                v6111 = WaveReadLaneFirst(v6110);
                uint v6112 = (v31 + 2144u);
                uint v6113 = min(v6112, 2147483584u);
                float4 v6114 = asfloat(h_ByteAddressBuffer(v32).Load4(v6113));
                float v6115 = v6114.w;
                float v6116 = WaveReadLaneFirst(v6115);
                float v6122 = WaveReadLaneFirst(asfloat(h_t252_0));
                uint v6123 = asuint(v6122);
                uint v6124 = (v6123 >> 31u);
                bool v6125 = (v6124 != 0u);
                uint v6126 = (v6125 ? HEAP_VIEW_SLOT : v6123);
                uint v6127 = (v6123 << 4u);
                uint v6128 = min(v6126, NULL_SLOT);
                float v6136 = WaveReadLaneFirst(asfloat(h_t253_32));
                uint v6137 = asuint(v6136);
                uint v6138 = (v6125 ? v6127 : v6137);
                uint v6142 = (v6138 + 328u);
                float3 _cl13 = asfloat(h_ByteAddressBuffer(v6128).Load3(v6142));
                float v6144 = _cl13.x;
                float v6145 = WaveReadLaneFirst(v6144);
                float v6151 = _cl13.y;
                float v6152 = WaveReadLaneFirst(v6151);
                float v6158 = _cl13.z;
                float v6159 = WaveReadLaneFirst(v6158);
                float v6160 = (v6152 + -1.0f);
                float v6161 = (v6159 + -1.0f);
                v6162 = mad(v6160, v4245, 1.0f);
                v6163 = mad(v6161, v4245, 1.0f);
                float v6164 = (v6018 - v6033);
                float v6165 = (v6017 - v6032);
                float v6168 = (0.886227548f * v6033);
                float v6169 = (v6019 - v6034);
                float v6170 = (v6116 * v1303);
                bool v6171 = (v6116 == 0.0f);
                bool v6172 = (v6171 || v5927);
                float v6173 = (v6172 ? 0.0f : v6170);
                float v6174 = saturate(v6173);
                float v6177 = (0.886227548f * v6164);
                float v6180 = (0.886227548f * v6032);
                float v6185 = (v5977 * v6168);
                float v6188 = (0.886227548f * v6165);
                float v6191 = (0.886227548f * v6169);
                float v6195 = (v5977 * v6177);
                float v6199 = (v5977 * v6180);
                float v6202 = (0.886227548f * v6034);
                float v6206 = (v5977 * v6188);
                float v6207 = (v6145 + -1.0f);
                v6208 = mad(v6195, v6174, v6185);
                float v6212 = (v5977 * v6191);
                float v6216 = (v5977 * v6202);
                v6217 = mad(v6206, v6174, v6199);
                v6218 = mad(v6207, v4245, 1.0f);
                float v6219 = (v6208 * v4261);
                bool v6220 = (v6208 == 0.0f);
                bool v6221 = (v6220 || v4720);
                v6222 = (v6221 ? 0.0f : v6219);
                float v6223 = mad(v5947, v1293, 1.0f);
                v6224 = mad(v6212, v6174, v6216);
                float v6225 = (v6217 * v4261);
                bool v6226 = (v6217 == 0.0f);
                bool v6227 = (v6226 || v4720);
                v6228 = (v6227 ? 0.0f : v6225);
                uint v6232 = (v6057 + 240u);
                float4 v6233 = float4(asfloat(h_ByteAddressBuffer(v6047).Load(v6232)), 0.0f, 0.0f, 0.0f);
                float v6234 = v6233.x;
                v6235 = WaveReadLaneFirst(v6234);
                float v6236 = (v6222 * v6222);
                float v6237 = log2(v6223);
                float v6238 = (v6224 * v4261);
                bool v6239 = (v6224 == 0.0f);
                bool v6240 = (v6239 || v4720);
                v6241 = (v6240 ? 0.0f : v6238);
                v6244 = (v6218 == 0.0f);
                float v6246 = (v6105 * v6218);
                v6249 = (v6163 == 0.0f);
                float v6251 = (v6109 * v6163);
                float v6252 = mad(v6228, v6228, v6236);
                v6255 = (v6162 == 0.0f);
                float v6257 = (v6107 * v6162);
                v6262 = (v6246 * v6098);
                v6267 = (v6251 * v6100);
                float v6268 = mad(v6241, v6241, v6252);
                v6273 = (v6257 * v6099);
                float v6274 = (v5940 * v6237);
                bool v6275 = (v5940 == 0.0f);
                bool v6276 = (v6237 == 0.0f);
                bool v6277 = (v6275 || v6276);
                v6278 = (v6277 ? 0.0f : v6274);
                v6279 = mad(v993, v5931, v4722);
                v6280 = mad(v993, v5930, v4722);
                v6281 = sqrt(v6268);
                v6284 = (v6267 == 0.0f);
                v6286 = (v6085 * v6267);
                v6288 = (v6273 == 0.0f);
                v6290 = (v6085 * v6273);
                v6292 = (v6262 == 0.0f);
                v6294 = (v6085 * v6262);
                bool v6295 = (1.0f > v6278);
                if (v6295) {
                    _t43 = 6297u;
                } else {
                    _t43 = 6296u;
                }
            }
            if (_t43 == 6296u)
            {
                float _t600 = v6222;
                float _t601 = v6228;
                float _t602 = v6241;
                v6395 = _t600;
                v6396 = _t601;
                v6397 = _t602;
                _t43 = 6394u;
            }
            if (_t43 == 6297u)
            {
                uint v6298 = min(v5970, 2147483584u);
                float4 v6299 = float4(asfloat(h_ByteAddressBuffer(v5960).Load(v6298)), 0.0f, 0.0f, 0.0f);
                float v6300 = v6299.x;
                float v6301 = WaveReadLaneFirst(v6300);
                uint v6305 = (v544 + 1012u);
                float4 v6306 = float4(asfloat(h_ByteAddressBuffer(v534).Load(v6305)), 0.0f, 0.0f, 0.0f);
                float v6307 = v6306.x;
                float v6308 = WaveReadLaneFirst(v6307);
                uint v6309 = asuint(v6308);
                float v6310 = float(v6309);
                float v6311 = (1.0f / v6310);
                float v6312 = (v6278 - v6311);
                float v6314 = (-0.949999988f + v6278);
                float v6318 = max(0.0f, v6312);
                float v6319 = (19.9999962f * v6314);
                bool v6320 = (v6314 == 0.0f);
                float v6321 = (v6320 ? 0.0f : v6319);
                float v6322 = saturate(v6321);
                float v6329 = WaveReadLaneFirst(asfloat(h_t252_15));
                uint v6330 = asuint(v6329);
                uint v6331 = min(v6330, NULL_SLOT);
                float4 v6334 = h_Texture3D_float4(v6331).SampleLevel(s0, float3(v349, v332, v6318), 0.0f);
                float v6335 = v6334.x;
                float v6336 = v6334.y;
                float v6337 = v6334.z;
                float v6340 = (0.886227548f * v6337);
                float v6344 = (0.886227548f * v6336);
                float v6348 = (0.886227548f * v6335);
                float v6353 = max(0.0f, v6340);
                float v6357 = max(0.0f, v6344);
                float v6361 = max(0.0f, v6348);
                float v6362 = (asfloat(0x80000000u) - v6301);
                float v6363 = mad(v6362, v6353, v6224);
                float v6368 = (v6301 * v6353);
                float v6369 = mad(v6362, v6357, v6208);
                float v6373 = (v6301 * v6357);
                float v6374 = mad(v6362, v6361, v6217);
                float v6378 = (v6301 * v6361);
                float v6379 = mad(v6363, v6322, v6368);
                float v6380 = mad(v6369, v6322, v6373);
                float v6381 = mad(v6374, v6322, v6378);
                float v6382 = (v6379 * v4261);
                bool v6383 = (v6379 == 0.0f);
                bool v6384 = (v6383 || v4720);
                float v6385 = (v6384 ? 0.0f : v6382);
                float v6386 = (v6380 * v4261);
                bool v6387 = (v6380 == 0.0f);
                bool v6388 = (v6387 || v4720);
                float v6389 = (v6388 ? 0.0f : v6386);
                float v6390 = (v6381 * v4261);
                bool v6391 = (v6381 == 0.0f);
                bool v6392 = (v6391 || v4720);
                float v6393 = (v6392 ? 0.0f : v6390);
                float _t603 = v6389;
                float _t604 = v6393;
                float _t605 = v6385;
                v6395 = _t603;
                v6396 = _t604;
                v6397 = _t605;
                _t43 = 6394u;
            }
            if (_t43 == 6394u)
            {
                v6398 = (0.0f < v2671);
                uint v6399 = (v31 + 2576u);
                uint v6400 = min(v6399, 2147483584u);
                float4 v6401 = asfloat(h_ByteAddressBuffer(v32).Load4(v6400));
                float v6402 = v6401.z;
                float v6403 = WaveReadLaneFirst(v6402);
                v6406 = (v2918 == 0.0f);
                float v6408 = (v6403 * v2918);
                float v6409 = (v6408 * v6395);
                bool v6410 = (v6408 == 0.0f);
                bool v6411 = (v6395 == 0.0f);
                bool v6412 = (v6410 || v6411);
                v6413 = (v6412 ? 0.0f : v6409);
                float v6414 = (v6408 * v6396);
                bool v6415 = (v6396 == 0.0f);
                bool v6416 = (v6410 || v6415);
                v6417 = (v6416 ? 0.0f : v6414);
                float v6418 = (v6408 * v6397);
                bool v6419 = (v6397 == 0.0f);
                bool v6420 = (v6410 || v6419);
                v6421 = (v6420 ? 0.0f : v6418);
                float v6422 = (v1622 * v6413);
                bool v6423 = (v1622 == 0.0f);
                bool v6424 = (v6413 == 0.0f);
                bool v6425 = (v6423 || v6424);
                v6426 = (v6425 ? 0.0f : v6422);
                float v6427 = (v1622 * v6417);
                bool v6428 = (v6417 == 0.0f);
                bool v6429 = (v6423 || v6428);
                v6430 = (v6429 ? 0.0f : v6427);
                float v6431 = (v1622 * v6421);
                bool v6432 = (v6421 == 0.0f);
                bool v6433 = (v6423 || v6432);
                v6434 = (v6433 ? 0.0f : v6431);
                if (v6398) {
                    _t43 = 6436u;
                } else {
                    _t43 = 6435u;
                }
            }
            if (_t43 == 6435u)
            {
                float _t606 = 0.0f;
                float _t607 = 0.0f;
                float _t608 = 0.0f;
                v6469 = _t606;
                v6470 = _t607;
                v6471 = _t608;
                _t43 = 6468u;
            }
            if (_t43 == 6436u)
            {
                float v6437 = mad(v2940, v1302, 0.5f);
                float v6438 = mad(v2940, v1301, 0.5f);
                float v6445 = WaveReadLaneFirst(asfloat(h_t252_22));
                uint v6446 = asuint(v6445);
                uint v6447 = min(v6446, NULL_SLOT);
                float4 v6452 = h_Texture3D_float4(v6447).SampleLevel(s2, float3(v6437, v6438, v1330), 0.0f);
                float v6453 = v6452.x;
                float v6454 = v6452.y;
                float v6455 = v6452.z;
                float v6459 = (v5977 * v6453);
                float v6463 = (v5977 * v6454);
                float v6467 = (v5977 * v6455);
                float _t609 = v6467;
                float _t610 = v6463;
                float _t611 = v6459;
                v6469 = _t609;
                v6470 = _t610;
                v6471 = _t611;
                _t43 = 6468u;
            }
            if (_t43 == 6468u)
            {
                v6472 = asfloat(v4552);
                v6473 = asfloat(v4551);
                v6474 = asfloat(v4550);
                float v6481 = max(v6472, v6473);
                float v6489 = max(v6481, v6474);
                uint v6490 = (v31 + 2368u);
                uint v6491 = min(v6490, 2147483584u);
                float4 v6492 = asfloat(h_ByteAddressBuffer(v32).Load4(v6491));
                float v6493 = v6492.z;
                float v6494 = WaveReadLaneFirst(v6493);
                float v6495 = v6492.w;
                v6496 = WaveReadLaneFirst(v6495);
                float v6497 = mad(v6494, v6489, -1.0f);
                float v6500 = (v6497 * -2.0f);
                float v6501 = saturate(v6500);
                float v6502 = (v6501 * v4256);
                bool v6503 = (v6501 == 0.0f);
                bool v6504 = (v4256 == 0.0f);
                bool v6505 = (v6503 || v6504);
                float v6506 = (v6505 ? 0.0f : v6502);
                float v6507 = mad(v6506, v6506, 1.0f);
                float v6508 = mad(v1075, v6506, v6507);
                float v6509 = (asfloat(0x80000000u) - v6506);
                float v6510 = mad(v6509, v6506, 1.0f);
                float v6511 = log2(v6508);
                float v6512 = (1.5f * v6511);
                bool v6513 = (v6511 == 0.0f);
                float v6514 = (v6513 ? 0.0f : v6512);
                float v6515 = exp2(v6514);
                float v6516 = (1.0f / v6515);
                float v6517 = (v6510 * v6516);
                bool v6518 = (v6510 == 0.0f);
                bool v6519 = (v6516 == 0.0f);
                bool v6520 = (v6518 || v6519);
                float v6521 = (v6520 ? 0.0f : v6517);
                float v6522 = (0.0795774683f * v6521);
                bool v6523 = (v6521 == 0.0f);
                v6524 = (v6523 ? 0.0f : v6522);
                bool v6525 = (0.0f < v4281);
                if (v6525) {
                    _t43 = 6527u;
                } else {
                    _t43 = 6526u;
                }
            }
            if (_t43 == 6526u)
            {
                float _t612 = 0.0f;
                float _t613 = 0.0f;
                float _t614 = 0.0f;
                v6549 = _t612;
                v6550 = _t613;
                v6551 = _t614;
                _t43 = 6548u;
            }
            if (_t43 == 6527u)
            {
                float v6528 = (0.3125f * v4286);
                bool v6529 = (v4286 == 0.0f);
                float v6530 = (v6529 ? 0.0f : v6528);
                float4 v6531 = h_Texture2D_float4(v1107).SampleLevel(s0, float2(v6530, v1220), 0.0f);
                float v6532 = v6531.x;
                float v6533 = v6531.y;
                float v6534 = v6531.z;
                float v6535 = (v6532 * v4281);
                bool v6536 = (v6532 == 0.0f);
                bool v6537 = (v4281 == 0.0f);
                bool v6538 = (v6536 || v6537);
                float v6539 = (v6538 ? 0.0f : v6535);
                float v6540 = (v6533 * v4281);
                bool v6541 = (v6533 == 0.0f);
                bool v6542 = (v6541 || v6537);
                float v6543 = (v6542 ? 0.0f : v6540);
                float v6544 = (v6534 * v4281);
                bool v6545 = (v6534 == 0.0f);
                bool v6546 = (v6545 || v6537);
                float v6547 = (v6546 ? 0.0f : v6544);
                float _t615 = v6547;
                float _t616 = v6543;
                float _t617 = v6539;
                v6549 = _t615;
                v6550 = _t616;
                v6551 = _t617;
                _t43 = 6548u;
            }
            if (_t43 == 6548u)
            {
                bool v6552 = (0.0f < v4291);
                float v6555 = (1.25f * v1330);
                float v6556 = saturate(v6555);
                float v6557 = (v6552 ? v6556 : v1330);
                float v6558 = (v1248 * v4291);
                bool v6559 = (v1248 == 0.0f);
                bool v6560 = (v4291 == 0.0f);
                bool v6561 = (v6559 || v6560);
                float v6562 = (v6561 ? 0.0f : v6558);
                float v6563 = (v6552 ? v6562 : v4281);
                float v6564 = (v1252 * v4291);
                bool v6565 = (v1252 == 0.0f);
                bool v6566 = (v6565 || v6560);
                float v6567 = (v6566 ? 0.0f : v6564);
                float v6568 = (v6552 ? v6567 : v4286);
                float v6569 = (v1256 * v4291);
                bool v6570 = (v1256 == 0.0f);
                bool v6571 = (v6570 || v6560);
                float v6572 = (v6571 ? 0.0f : v6569);
                float v6573 = (v6552 ? v6572 : v4291);
                float v6574 = mad(v6563, v6557, v6551);
                float v6575 = (v6552 ? v6574 : v6551);
                float v6576 = mad(v6568, v6557, v6550);
                float v6577 = (v6552 ? v6576 : v6550);
                float v6578 = mad(v6573, v6557, v6549);
                float v6579 = (v6552 ? v6578 : v6549);
                float v6580 = (v6280 * v4729);
                v6581 = (v6280 == 0.0f);
                bool v6582 = (v4729 == 0.0f);
                bool v6583 = (v6581 || v6582);
                float v6584 = (v6583 ? 0.0f : v6580);
                float v6585 = (v4729 + -0.5f);
                float v6586 = (v6585 * 2.0f);
                float v6587 = saturate(v6586);
                float v6588 = (v5933 * v4729);
                v6589 = (v5933 == 0.0f);
                bool v6590 = (v6589 || v6582);
                float v6591 = (v6590 ? 0.0f : v6588);
                float v6592 = (v2918 * v1216);
                bool v6593 = (v1216 == 0.0f);
                bool v6594 = (v6406 || v6593);
                float v6595 = (v6594 ? 0.0f : v6592);
                float v6596 = (v6584 * v6262);
                bool v6597 = (v6584 == 0.0f);
                bool v6598 = (v6597 || v6292);
                float v6599 = (v6598 ? 0.0f : v6596);
                float v6600 = (v6587 * v6575);
                bool v6601 = (v6587 == 0.0f);
                bool v6602 = (v6575 == 0.0f);
                bool v6603 = (v6601 || v6602);
                v6604 = (v6603 ? 0.0f : v6600);
                float v6605 = (v6591 * v6273);
                bool v6606 = (v6591 == 0.0f);
                bool v6607 = (v6606 || v6288);
                float v6608 = (v6607 ? 0.0f : v6605);
                float v6609 = mad(v6587, v6575, v6524);
                float v6610 = mad(v6587, v6577, v6524);
                float v6611 = (v6235 * v6599);
                bool v6612 = (v6235 == 0.0f);
                bool v6613 = (v6599 == 0.0f);
                bool v6614 = (v6612 || v6613);
                float v6615 = (v6614 ? 0.0f : v6611);
                float v6616 = (v6587 * v6577);
                bool v6617 = (v6577 == 0.0f);
                bool v6618 = (v6601 || v6617);
                v6619 = (v6618 ? 0.0f : v6616);
                float v6620 = (v6587 * v6579);
                bool v6621 = (v6579 == 0.0f);
                bool v6622 = (v6601 || v6621);
                v6623 = (v6622 ? 0.0f : v6620);
                float v6624 = mad(v6587, v6579, v6524);
                float v6625 = (v6595 * v6280);
                bool v6626 = (v6595 == 0.0f);
                bool v6627 = (v6626 || v6581);
                float v6628 = (v6627 ? 0.0f : v6625);
                float v6629 = (v6615 * v6609);
                bool v6630 = (v6615 == 0.0f);
                bool v6631 = (v6609 == 0.0f);
                bool v6632 = (v6630 || v6631);
                v6633 = (v6632 ? 0.0f : v6629);
                float v6634 = (v6595 * v5933);
                bool v6635 = (v6626 || v6589);
                float v6636 = (v6635 ? 0.0f : v6634);
                float v6637 = (v6235 * v6608);
                bool v6638 = (v6608 == 0.0f);
                bool v6639 = (v6612 || v6638);
                float v6640 = (v6639 ? 0.0f : v6637);
                float v6641 = (v6595 * v6279);
                v6642 = (v6279 == 0.0f);
                bool v6643 = (v6626 || v6642);
                float v6644 = (v6643 ? 0.0f : v6641);
                float v6645 = (v6628 * v6218);
                bool v6646 = (v6628 == 0.0f);
                bool v6647 = (v6646 || v6244);
                float v6648 = (v6647 ? 0.0f : v6645);
                float v6649 = (v6279 * v4729);
                bool v6650 = (v6642 || v6582);
                float v6651 = (v6650 ? 0.0f : v6649);
                float v6652 = (v6636 * v6162);
                bool v6653 = (v6636 == 0.0f);
                bool v6654 = (v6653 || v6255);
                float v6655 = (v6654 ? 0.0f : v6652);
                float v6656 = (v6640 * v6610);
                bool v6657 = (v6640 == 0.0f);
                bool v6658 = (v6610 == 0.0f);
                bool v6659 = (v6657 || v6658);
                v6660 = (v6659 ? 0.0f : v6656);
                float v6661 = (v6644 * v6163);
                bool v6662 = (v6644 == 0.0f);
                bool v6663 = (v6662 || v6249);
                float v6664 = (v6663 ? 0.0f : v6661);
                float v6665 = (v6648 * v6281);
                bool v6666 = (v6648 == 0.0f);
                bool v6667 = (v6281 == 0.0f);
                bool v6668 = (v6666 || v6667);
                float v6669 = (v6668 ? 0.0f : v6665);
                float v6670 = (v6651 * v6267);
                bool v6671 = (v6651 == 0.0f);
                bool v6672 = (v6671 || v6284);
                float v6673 = (v6672 ? 0.0f : v6670);
                float v6674 = (1.0f - v4729);
                float v6675 = (v6655 * v6281);
                bool v6676 = (v6655 == 0.0f);
                bool v6677 = (v6676 || v6667);
                float v6678 = (v6677 ? 0.0f : v6675);
                float v6679 = (v6664 * v6281);
                bool v6680 = (v6664 == 0.0f);
                bool v6681 = (v6680 || v6667);
                float v6682 = (v6681 ? 0.0f : v6679);
                float v6683 = (v6064 * v6669);
                bool v6684 = (v6064 == 0.0f);
                bool v6685 = (v6669 == 0.0f);
                bool v6686 = (v6684 || v6685);
                v6687 = (v6686 ? 0.0f : v6683);
                float v6688 = mad(0.5f, v6674, v4729);
                float v6689 = (v6235 * v6673);
                bool v6690 = (v6673 == 0.0f);
                bool v6691 = (v6612 || v6690);
                float v6692 = (v6691 ? 0.0f : v6689);
                float v6693 = (v6071 * v6678);
                bool v6694 = (v6071 == 0.0f);
                bool v6695 = (v6678 == 0.0f);
                bool v6696 = (v6694 || v6695);
                v6697 = (v6696 ? 0.0f : v6693);
                float v6698 = (v6078 * v6682);
                bool v6699 = (v6078 == 0.0f);
                bool v6700 = (v6682 == 0.0f);
                bool v6701 = (v6699 || v6700);
                v6702 = (v6701 ? 0.0f : v6698);
                float v6703 = (v6687 * v6688);
                v6704 = (v6687 == 0.0f);
                bool v6705 = (v6688 == 0.0f);
                bool v6706 = (v6704 || v6705);
                v6707 = (v6706 ? 0.0f : v6703);
                float v6708 = (v6692 * v6624);
                bool v6709 = (v6692 == 0.0f);
                bool v6710 = (v6624 == 0.0f);
                bool v6711 = (v6709 || v6710);
                v6712 = (v6711 ? 0.0f : v6708);
                float v6713 = (v6697 * v6688);
                v6714 = (v6697 == 0.0f);
                bool v6715 = (v6714 || v6705);
                v6716 = (v6715 ? 0.0f : v6713);
                float v6717 = (v6702 * v6688);
                v6718 = (v6702 == 0.0f);
                bool v6719 = (v6718 || v6705);
                v6720 = (v6719 ? 0.0f : v6717);
                if (v6398) {
                    _t43 = 6722u;
                } else {
                    _t43 = 6721u;
                }
            }
            if (_t43 == 6721u)
            {
                float _t618 = 0.0f;
                float _t619 = 0.0f;
                float _t620 = 0.0f;
                v7794 = _t618;
                v7795 = _t619;
                v7796 = _t620;
                _t43 = 7793u;
            }
            if (_t43 == 6722u)
            {
                float v6723 = asfloat(v1276);
                float v6724 = asfloat(v1277);
                float v6725 = asfloat(v1278);
                float v6732 = max(v6723, v6724);
                float v6740 = max(v6732, v6725);
                float v6741 = (asfloat(0x80000000u) - v1293);
                float v6742 = (0.000199999995f * v6741);
                bool v6743 = (v6741 == 0.0f);
                float v6744 = (v6743 ? 0.0f : v6742);
                float v6745 = (v6744 + 1.0f);
                float v6746 = saturate(v6745);
                float v6747 = sqrt(v6740);
                float v6750 = (8.0f * v6746);
                float v6751 = (v6750 * v6747);
                bool v6752 = (v6750 == 0.0f);
                bool v6753 = (v6747 == 0.0f);
                bool v6754 = (v6752 || v6753);
                float v6755 = (v6754 ? 0.0f : v6751);
                float v6756 = max(4.0f, v6755);
                v6757 = uint(int(v6756));
                bool v6758 = (int(0u) < int(v6757));
                if (v6758) {
                    _t43 = 6760u;
                } else {
                    _t43 = 6759u;
                }
            }
            if (_t43 == 6759u)
            {
                float _t621 = 1.0f;
                float _t622 = 1.0f;
                float _t623 = 1.0f;
                v7595 = _t621;
                v7596 = _t622;
                v7597 = _t623;
                _t43 = 7594u;
            }
            if (_t43 == 6760u)
            {
                uint v6761 = (v31 + 1184u);
                uint v6762 = min(v6761, 2147483584u);
                float4 v6763 = asfloat(h_ByteAddressBuffer(v32).Load4(v6762));
                float v6764 = v6763.x;
                v6765 = WaveReadLaneFirst(v6764);
                float v6766 = v6763.y;
                v6767 = WaveReadLaneFirst(v6766);
                float v6768 = v6763.z;
                v6769 = WaveReadLaneFirst(v6768);
                uint v6770 = (v31 + 3072u);
                uint v6771 = min(v6770, 2147483584u);
                float4 v6772 = asfloat(h_ByteAddressBuffer(v32).Load4(v6771));
                float v6773 = v6772.x;
                v6774 = WaveReadLaneFirst(v6773);
                uint v6775 = (v31 + 3184u);
                uint v6776 = min(v6775, 2147483584u);
                float4 v6777 = asfloat(h_ByteAddressBuffer(v32).Load4(v6776));
                float v6778 = v6777.x;
                v6779 = WaveReadLaneFirst(v6778);
                uint v6780 = (v31 + 3296u);
                uint v6781 = min(v6780, 2147483584u);
                float4 v6782 = asfloat(h_ByteAddressBuffer(v32).Load4(v6781));
                float v6783 = v6782.x;
                v6784 = WaveReadLaneFirst(v6783);
                uint v6785 = (v31 + 3408u);
                uint v6786 = min(v6785, 2147483584u);
                float4 v6787 = asfloat(h_ByteAddressBuffer(v32).Load4(v6786));
                float v6788 = v6787.x;
                v6789 = WaveReadLaneFirst(v6788);
                uint _t624 = 0u;
                uint _t625 = 0u;
                float _t626 = 1.0f;
                float _t627 = 1.0f;
                float _t628 = 1.0f;
                float _t629 = 0.0f;
                v6791 = _t624;
                v6792 = _t625;
                v6793 = _t626;
                v6794 = _t627;
                v6795 = _t628;
                v6796 = _t629;
                _t43 = 6790u;
            }
            if (_t43 == 6790u)
            {
                uint _t630 = 0u;
                uint _t631 = 0u;
                for (;;)
                {
                    float v6797 = float(int(v6792));
                    float v6798 = (0.5f + v6797);
                    float v6799 = float(int(v6757));
                    float v6800 = (1.0f / v6799);
                    float v6801 = (v6798 * v6800);
                    bool v6802 = (v6798 == 0.0f);
                    bool v6803 = (v6800 == 0.0f);
                    bool v6804 = (v6802 || v6803);
                    float v6805 = (v6804 ? 0.0f : v6801);
                    float v6806 = (v6805 * v6805);
                    float v6807 = (500.0f * v6806);
                    bool v6808 = (v6806 == 0.0f);
                    v6809 = (v6808 ? 0.0f : v6807);
                    v6810 = mad(v6767, v6809, v1301);
                    v6811 = mad(v6765, v6809, v1302);
                    float v6812 = (v6810 - v558);
                    float v6813 = (v6811 - v551);
                    float v6814 = (v6812 * v6812);
                    v6815 = mad(v6769, v6809, v1303);
                    float v6816 = mad(v6813, v6813, v6814);
                    float v6817 = (v574 + v6815);
                    float v6818 = mad(v6817, v6817, v6816);
                    float v6819 = sqrt(v6818);
                    float v6820 = (v6819 - v574);
                    float v6821 = (v6820 - v563);
                    float v6822 = (v6821 * v567);
                    bool v6823 = (v6821 == 0.0f);
                    bool v6824 = (v6823 || v1327);
                    float v6825 = (v6824 ? 0.0f : v6822);
                    v6826 = saturate(v6825);
                    bool v6827 = (1.0f > v6826);
                    bool v6828 = (!(0.0f < v6826));
                    bool v6829 = (v6827 ? v6828 : true);
                    if (v6829) {
                        _t631 = 7541u;
                    } else {
                        _t631 = 6830u;
                    }
                    if (_t631 == 6830u)
                    {
                        float v6831 = mad(v2940, v6810, 0.5f);
                        float v6832 = mad(v2940, v6811, 0.5f);
                        float v6839 = WaveReadLaneFirst(asfloat(h_t252_27));
                        uint v6840 = asuint(v6839);
                        uint v6841 = min(v6840, NULL_SLOT);
                        float4 v6846 = h_Texture3D_float4(v6841).SampleLevel(s2, float3(v6832, v6831, v6826), 0.0f);
                        v6847 = v6846.x;
                        v6848 = v6846.y;
                        v6849 = v6846.z;
                        v6850 = v6846.w;
                        bool v6851 = (0.0f < v6847);
                        bool v6852 = (0.0f < v6849);
                        bool v6853 = (0.0f < v6850);
                        bool v6854 = (!(0.0f < v6848));
                        bool v6855 = (v6851 ? false : v6854);
                        bool v6856 = (v6852 ? false : v6855);
                        bool v6857 = (v6853 ? false : v6856);
                        if (v6857) {
                            _t631 = 7514u;
                        } else {
                            _t631 = 6858u;
                        }
                    }
                    if (_t631 == 6858u)
                    {
                        uint v6859 = (v31 + 1968u);
                        uint v6860 = min(v6859, 2147483584u);
                        float4 v6861 = asfloat(h_ByteAddressBuffer(v32).Load4(v6860));
                        float v6862 = v6861.x;
                        float v6863 = WaveReadLaneFirst(v6862);
                        float v6864 = v6861.y;
                        float v6865 = WaveReadLaneFirst(v6864);
                        float v6866 = v6861.z;
                        float v6867 = WaveReadLaneFirst(v6866);
                        float v6868 = v44.x;
                        float v6869 = WaveReadLaneFirst(v6868);
                        float v6870 = v44.y;
                        float v6871 = WaveReadLaneFirst(v6870);
                        uint v6872 = (v31 + 1984u);
                        uint v6873 = min(v6872, 2147483584u);
                        float4 v6874 = asfloat(h_ByteAddressBuffer(v32).Load4(v6873));
                        float v6875 = v6874.x;
                        float v6876 = WaveReadLaneFirst(v6875);
                        float v6877 = v6874.y;
                        float v6878 = WaveReadLaneFirst(v6877);
                        float v6879 = v6874.z;
                        float v6880 = WaveReadLaneFirst(v6879);
                        float v6881 = mad(v6869, v6811, v6863);
                        float v6882 = mad(v6869, v6810, v6865);
                        float v6883 = mad(v6871, v6811, v6876);
                        float v6884 = mad(v6869, v6815, v6867);
                        float v6885 = mad(v6871, v6810, v6878);
                        float v6886 = mad(v6871, v6815, v6880);
                        float v6893 = WaveReadLaneFirst(asfloat(h_t252_25));
                        uint v6894 = asuint(v6893);
                        uint v6895 = min(v6894, NULL_SLOT);
                        float4 v6900 = h_Texture3D_float4(v6895).SampleLevel(s4, float3(v6881, v6882, v6884), 2.0f);
                        float v6901 = v6900.x;
                        float v6902 = v6900.y;
                        float4 v6903 = h_Texture3D_float4(v6895).SampleLevel(s4, float3(v6883, v6885, v6886), 2.0f);
                        float v6904 = v6903.x;
                        float v6905 = v6903.y;
                        float v6908 = (32.0f * v6826);
                        float v6909 = saturate(v6908);
                        v6914 = (v6909 * v6847);
                        v6918 = (v6909 * v6848);
                        v6922 = (v6909 * v6849);
                        v6926 = (v6909 * v6850);
                        v6927 = mad(v6901, 2.0f, -1.0f);
                        v6928 = mad(v6902, 2.0f, -1.0f);
                        v6929 = mad(v6905, 2.0f, -1.0f);
                        v6930 = mad(v6904, 2.0f, -1.0f);
                        bool v6931 = (!(0.0f < v6914));
                        if (v6931) {
                            _t631 = 7072u;
                        } else {
                            _t631 = 6932u;
                        }
                    }
                    if (_t631 == 6932u)
                    {
                        uint v6933 = (v31 + 2384u);
                        uint v6934 = min(v6933, 2147483584u);
                        float4 v6935 = asfloat(h_ByteAddressBuffer(v32).Load4(v6934));
                        float v6936 = v6935.x;
                        float v6937 = WaveReadLaneFirst(v6936);
                        float v6938 = v6935.y;
                        float v6939 = WaveReadLaneFirst(v6938);
                        float v6940 = v6935.z;
                        float v6941 = WaveReadLaneFirst(v6940);
                        float v6942 = v6935.w;
                        float v6943 = WaveReadLaneFirst(v6942);
                        uint v6944 = (v31 + 2976u);
                        uint v6945 = min(v6944, 2147483584u);
                        float4 v6946 = asfloat(h_ByteAddressBuffer(v32).Load4(v6945));
                        float v6947 = v6946.x;
                        float v6948 = WaveReadLaneFirst(v6947);
                        float v6949 = v6946.y;
                        float v6950 = WaveReadLaneFirst(v6949);
                        float v6951 = v6946.w;
                        float v6952 = WaveReadLaneFirst(v6951);
                        uint v6953 = (v31 + 2992u);
                        uint v6954 = min(v6953, 2147483584u);
                        float4 v6955 = asfloat(h_ByteAddressBuffer(v32).Load4(v6954));
                        float v6956 = v6955.x;
                        float v6957 = WaveReadLaneFirst(v6956);
                        float v6958 = v6955.y;
                        float v6959 = WaveReadLaneFirst(v6958);
                        float v6960 = v6955.w;
                        float v6961 = WaveReadLaneFirst(v6960);
                        uint v6962 = (v31 + 3008u);
                        uint v6963 = min(v6962, 2147483584u);
                        float4 v6964 = asfloat(h_ByteAddressBuffer(v32).Load4(v6963));
                        float v6965 = v6964.x;
                        float v6966 = WaveReadLaneFirst(v6965);
                        float v6967 = v6964.z;
                        float v6968 = WaveReadLaneFirst(v6967);
                        float v6969 = v6964.w;
                        float v6970 = WaveReadLaneFirst(v6969);
                        uint v6971 = (v31 + 3024u);
                        uint v6972 = min(v6971, 2147483584u);
                        float4 v6973 = asfloat(h_ByteAddressBuffer(v32).Load4(v6972));
                        float v6974 = v6973.x;
                        float v6975 = WaveReadLaneFirst(v6974);
                        float v6976 = v6973.y;
                        float v6977 = WaveReadLaneFirst(v6976);
                        float v6978 = v6973.w;
                        float v6979 = WaveReadLaneFirst(v6978);
                        uint v6980 = (v31 + 3040u);
                        uint v6981 = min(v6980, 2147483584u);
                        float4 v6982 = asfloat(h_ByteAddressBuffer(v32).Load4(v6981));
                        float v6983 = v6982.x;
                        float v6984 = WaveReadLaneFirst(v6983);
                        float v6985 = v6982.y;
                        float v6986 = WaveReadLaneFirst(v6985);
                        float v6987 = v6982.w;
                        float v6988 = WaveReadLaneFirst(v6987);
                        float v6989 = (v6959 - v6950);
                        uint v6990 = asuint(v6989);
                        float v6991 = (v6988 - v6979);
                        uint v6992 = asuint(v6991);
                        float v6993 = (v6957 - v6948);
                        uint v6994 = asuint(v6993);
                        float v6995 = (v6961 - v6952);
                        uint v6996 = asuint(v6995);
                        float v7001 = (v6977 * v6930);
                        float v7002 = mad(v6826, v6970, v6968);
                        float v7003 = saturate(v7002);
                        uint v7004 = WaveReadLaneFirst(v6992);
                        uint v7005 = WaveReadLaneFirst(v6990);
                        uint v7006 = WaveReadLaneFirst(v6996);
                        uint v7007 = WaveReadLaneFirst(v6994);
                        float v7012 = (v6975 * v6927);
                        float v7013 = asfloat(v7004);
                        float v7014 = mad(v7013, v6914, v6979);
                        float v7015 = asfloat(v7005);
                        float v7016 = mad(v7015, v7003, v6950);
                        float v7017 = mad(v6986, v6929, v7001);
                        float v7018 = asfloat(v7006);
                        float v7019 = mad(v7018, v7003, v6952);
                        float v7024 = (v6966 * v6914);
                        float v7025 = saturate(v7024);
                        float v7026 = mad(v6984, v6928, v7012);
                        float v7027 = asfloat(v7007);
                        float v7028 = mad(v7027, v7003, v6948);
                        float v7029 = mad(v7017, v7016, v7014);
                        float v7034 = (v7019 * v7025);
                        float v7035 = mad(v7026, v7028, v7029);
                        float v7036 = (v6943 - v6941);
                        uint v7037 = asuint(v7036);
                        float v7042 = (v7034 * v7035);
                        uint v7044 = WaveReadLaneFirst(v7037);
                        float v7048 = max(0.0f, v7042);
                        float v7049 = (asfloat(0x80000000u) - v7048);
                        float v7050 = mad(v7049, v6774, v6914);
                        float v7055 = (v6774 * v7048);
                        float v7056 = abs(v7050);
                        float v7057 = mad(v7056, v6939, v6937);
                        float v7058 = saturate(v7057);
                        float v7059 = asfloat(v7044);
                        float v7060 = mad(v7059, v7058, v6941);
                        float v7065 = (v7060 * v7055);
                        float v7070 = max(0.0f, v7065);
                        uint v7071 = asuint(v7070);
                        v7074 = v7071;
                        _t631 = 7073u;
                    }
                    if (_t631 == 7072u)
                    {
                        v7074 = 0u;
                        _t631 = 7073u;
                    }
                    if (_t631 == 7073u)
                    {
                        bool v7075 = (!(0.0f < v6918));
                        if (v7075) {
                            _t631 = 7220u;
                        } else {
                            _t631 = 7076u;
                        }
                    }
                    if (_t631 == 7076u)
                    {
                        uint v7077 = (v31 + 2384u);
                        uint v7078 = min(v7077, 2147483584u);
                        float4 v7079 = asfloat(h_ByteAddressBuffer(v32).Load4(v7078));
                        float v7080 = v7079.x;
                        float v7081 = WaveReadLaneFirst(v7080);
                        float v7082 = v7079.y;
                        float v7083 = WaveReadLaneFirst(v7082);
                        float v7084 = v7079.z;
                        float v7085 = WaveReadLaneFirst(v7084);
                        float v7086 = v7079.w;
                        float v7087 = WaveReadLaneFirst(v7086);
                        uint v7088 = (v31 + 3088u);
                        uint v7089 = min(v7088, 2147483584u);
                        float4 v7090 = asfloat(h_ByteAddressBuffer(v32).Load4(v7089));
                        float v7091 = v7090.x;
                        float v7092 = WaveReadLaneFirst(v7091);
                        float v7093 = v7090.y;
                        float v7094 = WaveReadLaneFirst(v7093);
                        float v7095 = v7090.w;
                        float v7096 = WaveReadLaneFirst(v7095);
                        uint v7097 = (v31 + 3104u);
                        uint v7098 = min(v7097, 2147483584u);
                        float4 v7099 = asfloat(h_ByteAddressBuffer(v32).Load4(v7098));
                        float v7100 = v7099.x;
                        float v7101 = WaveReadLaneFirst(v7100);
                        float v7102 = v7099.y;
                        float v7103 = WaveReadLaneFirst(v7102);
                        float v7104 = v7099.w;
                        float v7105 = WaveReadLaneFirst(v7104);
                        uint v7106 = (v31 + 3120u);
                        uint v7107 = min(v7106, 2147483584u);
                        float4 v7108 = asfloat(h_ByteAddressBuffer(v32).Load4(v7107));
                        float v7109 = v7108.x;
                        float v7110 = WaveReadLaneFirst(v7109);
                        float v7111 = v7108.z;
                        float v7112 = WaveReadLaneFirst(v7111);
                        float v7113 = v7108.w;
                        float v7114 = WaveReadLaneFirst(v7113);
                        uint v7115 = (v31 + 3136u);
                        uint v7116 = min(v7115, 2147483584u);
                        float4 v7117 = asfloat(h_ByteAddressBuffer(v32).Load4(v7116));
                        float v7118 = v7117.x;
                        float v7119 = WaveReadLaneFirst(v7118);
                        float v7120 = v7117.y;
                        float v7121 = WaveReadLaneFirst(v7120);
                        float v7122 = v7117.w;
                        float v7123 = WaveReadLaneFirst(v7122);
                        uint v7124 = (v31 + 3152u);
                        uint v7125 = min(v7124, 2147483584u);
                        float4 v7126 = asfloat(h_ByteAddressBuffer(v32).Load4(v7125));
                        float v7127 = v7126.x;
                        float v7128 = WaveReadLaneFirst(v7127);
                        float v7129 = v7126.y;
                        float v7130 = WaveReadLaneFirst(v7129);
                        float v7131 = v7126.w;
                        float v7132 = WaveReadLaneFirst(v7131);
                        float v7133 = (v7103 - v7094);
                        uint v7134 = asuint(v7133);
                        float v7135 = (v7132 - v7123);
                        uint v7136 = asuint(v7135);
                        float v7137 = (v7101 - v7092);
                        uint v7138 = asuint(v7137);
                        float v7139 = (v7105 - v7096);
                        uint v7140 = asuint(v7139);
                        float v7145 = (v7121 * v6930);
                        float v7146 = mad(v6826, v7114, v7112);
                        float v7147 = saturate(v7146);
                        uint v7148 = WaveReadLaneFirst(v7136);
                        uint v7149 = WaveReadLaneFirst(v7134);
                        uint v7150 = WaveReadLaneFirst(v7140);
                        uint v7151 = WaveReadLaneFirst(v7138);
                        float v7156 = (v7119 * v6927);
                        float v7157 = asfloat(v7148);
                        float v7158 = mad(v7157, v6918, v7123);
                        float v7159 = asfloat(v7149);
                        float v7160 = mad(v7159, v7147, v7094);
                        float v7161 = mad(v7130, v6929, v7145);
                        float v7162 = asfloat(v7150);
                        float v7163 = mad(v7162, v7147, v7096);
                        float v7168 = (v7110 * v6918);
                        float v7169 = saturate(v7168);
                        float v7170 = mad(v7128, v6928, v7156);
                        float v7171 = asfloat(v7151);
                        float v7172 = mad(v7171, v7147, v7092);
                        float v7173 = mad(v7161, v7160, v7158);
                        float v7178 = (v7163 * v7169);
                        float v7179 = mad(v7170, v7172, v7173);
                        float v7180 = (v7087 - v7085);
                        uint v7181 = asuint(v7180);
                        float v7186 = (v7178 * v7179);
                        uint v7188 = WaveReadLaneFirst(v7181);
                        float v7192 = max(0.0f, v7186);
                        float v7193 = (asfloat(0x80000000u) - v7192);
                        float v7194 = mad(v7193, v6779, v6918);
                        float v7199 = (v6779 * v7192);
                        float v7200 = abs(v7194);
                        float v7201 = mad(v7200, v7083, v7081);
                        float v7202 = saturate(v7201);
                        float v7203 = asfloat(v7188);
                        float v7204 = mad(v7203, v7202, v7085);
                        float v7209 = (v7204 * v7199);
                        float v7211 = asfloat(v7074);
                        float v7218 = max(v7211, v7209);
                        uint v7219 = asuint(v7218);
                        v7222 = v7219;
                        _t631 = 7221u;
                    }
                    if (_t631 == 7220u)
                    {
                        v7222 = v7074;
                        _t631 = 7221u;
                    }
                    if (_t631 == 7221u)
                    {
                        bool v7223 = (!(0.0f < v6922));
                        if (v7223) {
                            _t631 = 7368u;
                        } else {
                            _t631 = 7224u;
                        }
                    }
                    if (_t631 == 7224u)
                    {
                        uint v7225 = (v31 + 2384u);
                        uint v7226 = min(v7225, 2147483584u);
                        float4 v7227 = asfloat(h_ByteAddressBuffer(v32).Load4(v7226));
                        float v7228 = v7227.x;
                        float v7229 = WaveReadLaneFirst(v7228);
                        float v7230 = v7227.y;
                        float v7231 = WaveReadLaneFirst(v7230);
                        float v7232 = v7227.z;
                        float v7233 = WaveReadLaneFirst(v7232);
                        float v7234 = v7227.w;
                        float v7235 = WaveReadLaneFirst(v7234);
                        uint v7236 = (v31 + 3200u);
                        uint v7237 = min(v7236, 2147483584u);
                        float4 v7238 = asfloat(h_ByteAddressBuffer(v32).Load4(v7237));
                        float v7239 = v7238.x;
                        float v7240 = WaveReadLaneFirst(v7239);
                        float v7241 = v7238.y;
                        float v7242 = WaveReadLaneFirst(v7241);
                        float v7243 = v7238.w;
                        float v7244 = WaveReadLaneFirst(v7243);
                        uint v7245 = (v31 + 3216u);
                        uint v7246 = min(v7245, 2147483584u);
                        float4 v7247 = asfloat(h_ByteAddressBuffer(v32).Load4(v7246));
                        float v7248 = v7247.x;
                        float v7249 = WaveReadLaneFirst(v7248);
                        float v7250 = v7247.y;
                        float v7251 = WaveReadLaneFirst(v7250);
                        float v7252 = v7247.w;
                        float v7253 = WaveReadLaneFirst(v7252);
                        uint v7254 = (v31 + 3232u);
                        uint v7255 = min(v7254, 2147483584u);
                        float4 v7256 = asfloat(h_ByteAddressBuffer(v32).Load4(v7255));
                        float v7257 = v7256.x;
                        float v7258 = WaveReadLaneFirst(v7257);
                        float v7259 = v7256.z;
                        float v7260 = WaveReadLaneFirst(v7259);
                        float v7261 = v7256.w;
                        float v7262 = WaveReadLaneFirst(v7261);
                        uint v7263 = (v31 + 3248u);
                        uint v7264 = min(v7263, 2147483584u);
                        float4 v7265 = asfloat(h_ByteAddressBuffer(v32).Load4(v7264));
                        float v7266 = v7265.x;
                        float v7267 = WaveReadLaneFirst(v7266);
                        float v7268 = v7265.y;
                        float v7269 = WaveReadLaneFirst(v7268);
                        float v7270 = v7265.w;
                        float v7271 = WaveReadLaneFirst(v7270);
                        uint v7272 = (v31 + 3264u);
                        uint v7273 = min(v7272, 2147483584u);
                        float4 v7274 = asfloat(h_ByteAddressBuffer(v32).Load4(v7273));
                        float v7275 = v7274.x;
                        float v7276 = WaveReadLaneFirst(v7275);
                        float v7277 = v7274.y;
                        float v7278 = WaveReadLaneFirst(v7277);
                        float v7279 = v7274.w;
                        float v7280 = WaveReadLaneFirst(v7279);
                        float v7281 = (v7251 - v7242);
                        uint v7282 = asuint(v7281);
                        float v7283 = (v7280 - v7271);
                        uint v7284 = asuint(v7283);
                        float v7285 = (v7249 - v7240);
                        uint v7286 = asuint(v7285);
                        float v7287 = (v7253 - v7244);
                        uint v7288 = asuint(v7287);
                        float v7293 = (v7269 * v6930);
                        float v7294 = mad(v6826, v7262, v7260);
                        float v7295 = saturate(v7294);
                        uint v7296 = WaveReadLaneFirst(v7284);
                        uint v7297 = WaveReadLaneFirst(v7282);
                        uint v7298 = WaveReadLaneFirst(v7288);
                        uint v7299 = WaveReadLaneFirst(v7286);
                        float v7304 = (v7267 * v6927);
                        float v7305 = asfloat(v7296);
                        float v7306 = mad(v7305, v6922, v7271);
                        float v7307 = asfloat(v7297);
                        float v7308 = mad(v7307, v7295, v7242);
                        float v7309 = mad(v7278, v6929, v7293);
                        float v7310 = asfloat(v7298);
                        float v7311 = mad(v7310, v7295, v7244);
                        float v7316 = (v7258 * v6922);
                        float v7317 = saturate(v7316);
                        float v7318 = mad(v7276, v6928, v7304);
                        float v7319 = asfloat(v7299);
                        float v7320 = mad(v7319, v7295, v7240);
                        float v7321 = mad(v7309, v7308, v7306);
                        float v7326 = (v7311 * v7317);
                        float v7327 = mad(v7318, v7320, v7321);
                        float v7328 = (v7235 - v7233);
                        uint v7329 = asuint(v7328);
                        float v7334 = (v7326 * v7327);
                        uint v7336 = WaveReadLaneFirst(v7329);
                        float v7340 = max(0.0f, v7334);
                        float v7341 = (asfloat(0x80000000u) - v7340);
                        float v7342 = mad(v7341, v6784, v6922);
                        float v7347 = (v6784 * v7340);
                        float v7348 = abs(v7342);
                        float v7349 = mad(v7348, v7231, v7229);
                        float v7350 = saturate(v7349);
                        float v7351 = asfloat(v7336);
                        float v7352 = mad(v7351, v7350, v7233);
                        float v7357 = (v7352 * v7347);
                        float v7359 = asfloat(v7222);
                        float v7366 = max(v7359, v7357);
                        uint v7367 = asuint(v7366);
                        v7370 = v7367;
                        _t631 = 7369u;
                    }
                    if (_t631 == 7368u)
                    {
                        v7370 = v7222;
                        _t631 = 7369u;
                    }
                    if (_t631 == 7369u)
                    {
                        bool v7371 = (!(0.0f < v6926));
                        if (v7371) {
                            _t631 = 7513u;
                        } else {
                            _t631 = 7372u;
                        }
                    }
                    if (_t631 == 7372u)
                    {
                        uint v7373 = (v31 + 2384u);
                        uint v7374 = min(v7373, 2147483584u);
                        float4 v7375 = asfloat(h_ByteAddressBuffer(v32).Load4(v7374));
                        float v7376 = v7375.x;
                        float v7377 = WaveReadLaneFirst(v7376);
                        float v7378 = v7375.y;
                        float v7379 = WaveReadLaneFirst(v7378);
                        float v7380 = v7375.z;
                        float v7381 = WaveReadLaneFirst(v7380);
                        float v7382 = v7375.w;
                        float v7383 = WaveReadLaneFirst(v7382);
                        uint v7384 = (v31 + 3312u);
                        uint v7385 = min(v7384, 2147483584u);
                        float4 v7386 = asfloat(h_ByteAddressBuffer(v32).Load4(v7385));
                        float v7387 = v7386.x;
                        float v7388 = WaveReadLaneFirst(v7387);
                        float v7389 = v7386.y;
                        float v7390 = WaveReadLaneFirst(v7389);
                        float v7391 = v7386.w;
                        float v7392 = WaveReadLaneFirst(v7391);
                        uint v7393 = (v31 + 3328u);
                        uint v7394 = min(v7393, 2147483584u);
                        float4 v7395 = asfloat(h_ByteAddressBuffer(v32).Load4(v7394));
                        float v7396 = v7395.x;
                        float v7397 = WaveReadLaneFirst(v7396);
                        float v7398 = v7395.y;
                        float v7399 = WaveReadLaneFirst(v7398);
                        float v7400 = v7395.w;
                        float v7401 = WaveReadLaneFirst(v7400);
                        uint v7402 = (v31 + 3344u);
                        uint v7403 = min(v7402, 2147483584u);
                        float4 v7404 = asfloat(h_ByteAddressBuffer(v32).Load4(v7403));
                        float v7405 = v7404.x;
                        float v7406 = WaveReadLaneFirst(v7405);
                        float v7407 = v7404.z;
                        float v7408 = WaveReadLaneFirst(v7407);
                        float v7409 = v7404.w;
                        float v7410 = WaveReadLaneFirst(v7409);
                        uint v7411 = (v31 + 3360u);
                        uint v7412 = min(v7411, 2147483584u);
                        float4 v7413 = asfloat(h_ByteAddressBuffer(v32).Load4(v7412));
                        float v7414 = v7413.x;
                        float v7415 = WaveReadLaneFirst(v7414);
                        float v7416 = v7413.y;
                        float v7417 = WaveReadLaneFirst(v7416);
                        float v7418 = v7413.w;
                        float v7419 = WaveReadLaneFirst(v7418);
                        uint v7420 = (v31 + 3376u);
                        uint v7421 = min(v7420, 2147483584u);
                        float4 v7422 = asfloat(h_ByteAddressBuffer(v32).Load4(v7421));
                        float v7423 = v7422.x;
                        float v7424 = WaveReadLaneFirst(v7423);
                        float v7425 = v7422.y;
                        float v7426 = WaveReadLaneFirst(v7425);
                        float v7427 = v7422.w;
                        float v7428 = WaveReadLaneFirst(v7427);
                        float v7429 = (v7383 - v7381);
                        float v7430 = (v7399 - v7390);
                        uint v7431 = asuint(v7430);
                        float v7432 = (v7428 - v7419);
                        uint v7433 = asuint(v7432);
                        float v7434 = (v7397 - v7388);
                        uint v7435 = asuint(v7434);
                        float v7436 = (v7401 - v7392);
                        uint v7437 = asuint(v7436);
                        float v7442 = (v7417 * v6930);
                        float v7443 = mad(v6826, v7410, v7408);
                        float v7444 = saturate(v7443);
                        uint v7445 = WaveReadLaneFirst(v7431);
                        uint v7446 = WaveReadLaneFirst(v7433);
                        uint v7447 = WaveReadLaneFirst(v7437);
                        uint v7448 = WaveReadLaneFirst(v7435);
                        float v7453 = (v7415 * v6927);
                        float v7454 = asfloat(v7445);
                        float v7455 = mad(v7454, v7444, v7390);
                        float v7456 = asfloat(v7446);
                        float v7457 = mad(v7456, v6926, v7419);
                        float v7458 = mad(v7426, v6929, v7442);
                        float v7459 = mad(v7424, v6928, v7453);
                        float v7460 = asfloat(v7447);
                        float v7461 = mad(v7460, v7444, v7392);
                        float v7466 = (v7406 * v6926);
                        float v7467 = saturate(v7466);
                        float v7468 = asfloat(v7448);
                        float v7469 = mad(v7468, v7444, v7388);
                        float v7470 = mad(v7458, v7455, v7457);
                        float v7475 = (v7461 * v7467);
                        float v7476 = mad(v7459, v7469, v7470);
                        float v7481 = (v7475 * v7476);
                        float v7486 = max(0.0f, v7481);
                        float v7487 = (asfloat(0x80000000u) - v7486);
                        float v7488 = mad(v7487, v6789, v6926);
                        float v7493 = (v6789 * v7486);
                        float v7494 = abs(v7488);
                        float v7495 = mad(v7494, v7379, v7377);
                        float v7496 = saturate(v7495);
                        float v7497 = mad(v7429, v7496, v7381);
                        float v7502 = (v7497 * v7493);
                        float v7504 = asfloat(v7370);
                        float v7511 = max(v7504, v7502);
                        uint v7512 = asuint(v7511);
                        v7516 = v7512;
                        _t631 = 7515u;
                    }
                    if (_t631 == 7513u)
                    {
                        v7516 = v7370;
                        _t631 = 7515u;
                    }
                    if (_t631 == 7514u)
                    {
                        v7516 = 0u;
                        _t631 = 7515u;
                    }
                    if (_t631 == 7515u)
                    {
                        float v7517 = asfloat(v7516);
                        float v7518 = saturate(v7517);
                        uint v7519 = (v31 + 944u);
                        uint v7520 = min(v7519, 2147483584u);
                        float4 v7521 = asfloat(h_ByteAddressBuffer(v32).Load4(v7520));
                        float v7522 = v7521.x;
                        float v7523 = WaveReadLaneFirst(v7522);
                        float v7524 = v7521.y;
                        float v7525 = WaveReadLaneFirst(v7524);
                        float v7526 = v7521.z;
                        float v7527 = WaveReadLaneFirst(v7526);
                        float v7532 = (v7523 * v7518);
                        float v7536 = (v7525 * v7518);
                        float v7540 = (v7527 * v7518);
                        float _t632 = v7540;
                        float _t633 = v7536;
                        float _t634 = v7532;
                        v7543 = _t632;
                        v7544 = _t633;
                        v7545 = _t634;
                        _t631 = 7542u;
                    }
                    if (_t631 == 7541u)
                    {
                        float _t635 = 0.0f;
                        float _t636 = 0.0f;
                        float _t637 = 0.0f;
                        v7543 = _t635;
                        v7544 = _t636;
                        v7545 = _t637;
                        _t631 = 7542u;
                    }
                    if (_t631 == 7542u)
                    {
                        float v7546 = (v6809 - v6796);
                        float v7547 = (-1.44269502f * v7546);
                        bool v7548 = (v7546 == 0.0f);
                        float v7549 = (v7548 ? 0.0f : v7547);
                        float v7550 = (v7549 * v7545);
                        bool v7551 = (v7549 == 0.0f);
                        bool v7552 = (v7545 == 0.0f);
                        bool v7553 = (v7551 || v7552);
                        float v7554 = (v7553 ? 0.0f : v7550);
                        float v7555 = (v7549 * v7544);
                        bool v7556 = (v7544 == 0.0f);
                        bool v7557 = (v7551 || v7556);
                        float v7558 = (v7557 ? 0.0f : v7555);
                        float v7559 = (v7549 * v7543);
                        bool v7560 = (v7543 == 0.0f);
                        bool v7561 = (v7551 || v7560);
                        float v7562 = (v7561 ? 0.0f : v7559);
                        float v7563 = exp2(v7554);
                        float v7564 = exp2(v7558);
                        float v7565 = exp2(v7562);
                        float v7566 = (v7563 * v6795);
                        bool v7567 = (v7563 == 0.0f);
                        bool v7568 = (v6795 == 0.0f);
                        bool v7569 = (v7567 || v7568);
                        v7570 = (v7569 ? 0.0f : v7566);
                        float v7571 = (v7564 * v6794);
                        bool v7572 = (v7564 == 0.0f);
                        bool v7573 = (v6794 == 0.0f);
                        bool v7574 = (v7572 || v7573);
                        v7575 = (v7574 ? 0.0f : v7571);
                        bool v7576 = (0.0f == v7570);
                        float v7577 = (v7565 * v6793);
                        bool v7578 = (v7565 == 0.0f);
                        bool v7579 = (v6793 == 0.0f);
                        bool v7580 = (v7578 || v7579);
                        v7581 = (v7580 ? 0.0f : v7577);
                        bool v7582 = (0.0f == v7575);
                        bool v7583 = (0.0f == v7581);
                        bool v7584 = (v7582 || v7576);
                        bool v7585 = (v7583 || v7584);
                        if (v7585) {
                            _t630 = 7593u; break;
                        } else {
                            _t631 = 7586u;
                        }
                    }
                    if (_t631 == 7586u)
                    {
                        v7587 = (v6792 + 1u);
                        bool v7588 = (int(v7587) >= int(v6757));
                        if (v7588) {
                            _t630 = 7592u; break;
                        } else {
                            _t631 = 7589u;
                        }
                    }
                    if (_t631 == 7589u)
                    {
                        uint v7590 = (v6791 + 1u);
                        bool v7591 = (v7590 < 65536u);
                        if (v7591) {
                            uint _t638 = v7590;
                            uint _t639 = v7587;
                            float _t640 = v7581;
                            float _t641 = v7575;
                            float _t642 = v7570;
                            float _t643 = v6809;
                            v6791 = _t638;
                            v6792 = _t639;
                            v6793 = _t640;
                            v6794 = _t641;
                            v6795 = _t642;
                            v6796 = _t643;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t43 = _t630;
            }
            if (_t43 == 7592u)
            {
                float _t644 = v7581;
                float _t645 = v7575;
                float _t646 = v7570;
                v7595 = _t644;
                v7596 = _t645;
                v7597 = _t646;
                _t43 = 7594u;
            }
            if (_t43 == 7593u)
            {
                float _t647 = v7581;
                float _t648 = v7575;
                float _t649 = v7570;
                v7595 = _t647;
                v7596 = _t648;
                v7597 = _t649;
                _t43 = 7594u;
            }
            if (_t43 == 7594u)
            {
                float v7598 = (-0.100000001f + v4715);
                float v7599 = (-0.00999999978f + v7597);
                float v7600 = (-0.00999999978f + v7596);
                float v7601 = (-0.00999999978f + v7595);
                float v7602 = (v7598 + v4728);
                float v7603 = (1.01010096f * v7599);
                bool v7604 = (v7599 == 0.0f);
                float v7605 = (v7604 ? 0.0f : v7603);
                float v7606 = saturate(v7605);
                float v7607 = (asfloat(0x80000000u) - v7599);
                float v7608 = (v7607 * 1.01010096f);
                bool v7609 = (v7607 == 0.0f);
                float v7610 = (v7609 ? 0.0f : v7608);
                float v7611 = (v7610 + 1.0f);
                float v7612 = saturate(v7611);
                float v7613 = (1.01010096f * v7601);
                bool v7614 = (v7601 == 0.0f);
                float v7615 = (v7614 ? 0.0f : v7613);
                float v7616 = saturate(v7615);
                float v7617 = (asfloat(0x80000000u) - v7601);
                float v7618 = (v7617 * 1.01010096f);
                bool v7619 = (v7617 == 0.0f);
                float v7620 = (v7619 ? 0.0f : v7618);
                float v7621 = (v7620 + 1.0f);
                float v7622 = saturate(v7621);
                float v7623 = (1.01010096f * v7600);
                bool v7624 = (v7600 == 0.0f);
                float v7625 = (v7624 ? 0.0f : v7623);
                float v7626 = saturate(v7625);
                float v7627 = (asfloat(0x80000000u) - v7600);
                float v7628 = (v7627 * 1.01010096f);
                bool v7629 = (v7627 == 0.0f);
                float v7630 = (v7629 ? 0.0f : v7628);
                float v7631 = (v7630 + 1.0f);
                float v7632 = saturate(v7631);
                float v7635 = (1.11111116f * v7602);
                float v7636 = saturate(v7635);
                float v7637 = asfloat(v4234);
                float v7638 = asfloat(v4233);
                float v7639 = asfloat(v4232);
                float v7646 = max(v7637, v7638);
                float v7654 = max(v7646, v7639);
                float v7655 = mad(0.5f, v7622, v7616);
                float v7656 = mad(0.5f, v7612, v7606);
                float v7657 = mad(0.5f, v7632, v7626);
                float v7658 = (v7636 * v5920);
                bool v7659 = (v7636 == 0.0f);
                bool v7660 = (v5920 == 0.0f);
                bool v7661 = (v7659 || v7660);
                float v7662 = (v7661 ? 0.0f : v7658);
                float v7663 = mad(v7636, v5920, -1.0f);
                uint v7664 = (v31 + 2080u);
                uint v7665 = min(v7664, 2147483584u);
                float4 v7666 = asfloat(h_ByteAddressBuffer(v32).Load4(v7665));
                float v7667 = v7666.x;
                float v7668 = WaveReadLaneFirst(v7667);
                float v7669 = v7666.y;
                float v7670 = WaveReadLaneFirst(v7669);
                float v7671 = v7666.z;
                float v7672 = WaveReadLaneFirst(v7671);
                uint v7673 = (v31 + 2096u);
                uint v7674 = min(v7673, 2147483584u);
                float4 v7675 = asfloat(h_ByteAddressBuffer(v32).Load4(v7674));
                float v7676 = v7675.x;
                float v7677 = WaveReadLaneFirst(v7676);
                float v7678 = v7675.y;
                float v7679 = WaveReadLaneFirst(v7678);
                float v7680 = v7675.z;
                float v7681 = WaveReadLaneFirst(v7680);
                float v7682 = (v7656 * v6687);
                bool v7683 = (v7656 == 0.0f);
                bool v7684 = (v7683 || v6704);
                float v7685 = (v7684 ? 0.0f : v7682);
                float v7686 = (v7657 * v6697);
                bool v7687 = (v7657 == 0.0f);
                bool v7688 = (v7687 || v6714);
                float v7689 = (v7688 ? 0.0f : v7686);
                float v7690 = (v7655 * v6702);
                bool v7691 = (v7655 == 0.0f);
                bool v7692 = (v7691 || v6718);
                float v7693 = (v7692 ? 0.0f : v7690);
                float v7694 = mad(v7636, v5921, -1.0f);
                float v7695 = (v7636 * v5921);
                bool v7696 = (v5921 == 0.0f);
                bool v7697 = (v7659 || v7696);
                float v7698 = (v7697 ? 0.0f : v7695);
                float v7699 = (v7636 * v5922);
                bool v7700 = (v5922 == 0.0f);
                bool v7701 = (v7659 || v7700);
                float v7702 = (v7701 ? 0.0f : v7699);
                float v7703 = mad(v7636, v5922, -1.0f);
                float v7704 = abs(v6111);
                float v7705 = mad(v7704, v7663, 1.0f);
                float v7706 = mad(v7704, v7694, 1.0f);
                bool v7709 = (v7606 == 0.0f);
                float v7711 = (v6294 * v7606);
                bool v7714 = (v7626 == 0.0f);
                float v7716 = (v6290 * v7626);
                float v7717 = mad(v7704, v7703, 1.0f);
                float v7718 = (v7705 * v7606);
                bool v7719 = (v7705 == 0.0f);
                bool v7720 = (v7719 || v7709);
                float v7721 = (v7720 ? 0.0f : v7718);
                float v7722 = (asfloat(0x80000000u) - v7705);
                float v7723 = mad(v7722, v7606, 1.0f);
                float v7724 = (v7706 * v7626);
                bool v7725 = (v7706 == 0.0f);
                bool v7726 = (v7725 || v7714);
                float v7727 = (v7726 ? 0.0f : v7724);
                float v7728 = (asfloat(0x80000000u) - v7706);
                float v7729 = mad(v7728, v7626, 1.0f);
                bool v7732 = (v7616 == 0.0f);
                float v7734 = (v6286 * v7616);
                float v7735 = (v7717 * v7616);
                bool v7736 = (v7717 == 0.0f);
                bool v7737 = (v7736 || v7732);
                float v7738 = (v7737 ? 0.0f : v7735);
                float v7739 = mad(0.75f, v7723, v7721);
                float v7740 = mad(v7654, v7668, v7677);
                float v7741 = saturate(v7740);
                float v7742 = mad(v7654, v7670, v7679);
                float v7743 = saturate(v7742);
                float v7744 = (asfloat(0x80000000u) - v7717);
                float v7745 = mad(v7744, v7616, 1.0f);
                float v7746 = mad(0.75f, v7729, v7727);
                float v7747 = mad(v7654, v7672, v7681);
                float v7748 = saturate(v7747);
                float v7749 = (v7741 * v1221);
                bool v7750 = (v7741 == 0.0f);
                bool v7751 = (v1221 == 0.0f);
                bool v7752 = (v7750 || v7751);
                float v7753 = (v7752 ? 0.0f : v7749);
                float v7754 = mad(0.75f, v7745, v7738);
                float v7759 = (v7748 * v6471);
                float v7760 = mad(0.318309873f, v7743, v7753);
                float v7761 = (v7760 + v6604);
                float v7762 = (v7760 + v6619);
                float v7763 = (v7760 + v6623);
                float v7764 = (v7711 * v7761);
                bool v7765 = (v7711 == 0.0f);
                bool v7766 = (v7761 == 0.0f);
                bool v7767 = (v7765 || v7766);
                float v7768 = (v7767 ? 0.0f : v7764);
                float v7769 = (v7716 * v7762);
                bool v7770 = (v7716 == 0.0f);
                bool v7771 = (v7762 == 0.0f);
                bool v7772 = (v7770 || v7771);
                float v7773 = (v7772 ? 0.0f : v7769);
                float v7774 = (v7734 * v7763);
                bool v7775 = (v7734 == 0.0f);
                bool v7776 = (v7763 == 0.0f);
                bool v7777 = (v7775 || v7776);
                float v7778 = (v7777 ? 0.0f : v7774);
                float v7782 = (v7748 * v6470);
                float v7786 = (v7748 * v6469);
                float v7787 = mad(v7768, v7662, v7685);
                float v7788 = mad(v7773, v7698, v7689);
                float v7789 = mad(v7778, v7702, v7693);
                float v7790 = mad(v7759, v7739, v7787);
                float v7791 = mad(v7782, v7746, v7788);
                float v7792 = mad(v7786, v7754, v7789);
                float _t650 = v7792;
                float _t651 = v7791;
                float _t652 = v7790;
                v7794 = _t650;
                v7795 = _t651;
                v7796 = _t652;
                _t43 = 7793u;
            }
            if (_t43 == 7793u)
            {
                uint v7797 = (v31 + 2176u);
                uint v7798 = min(v7797, 2147483584u);
                float4 v7799 = asfloat(h_ByteAddressBuffer(v32).Load4(v7798));
                float v7800 = v7799.x;
                float v7801 = WaveReadLaneFirst(v7800);
                float v7802 = v7799.y;
                float v7803 = WaveReadLaneFirst(v7802);
                float v7804 = v7799.z;
                float v7805 = WaveReadLaneFirst(v7804);
                uint v7806 = (v31 + 2208u);
                uint v7807 = min(v7806, 2147483584u);
                float4 v7808 = asfloat(h_ByteAddressBuffer(v32).Load4(v7807));
                float v7809 = v7808.z;
                float v7810 = WaveReadLaneFirst(v7809);
                uint v7811 = (v31 + 2224u);
                uint v7812 = min(v7811, 2147483584u);
                float4 v7813 = asfloat(h_ByteAddressBuffer(v32).Load4(v7812));
                float v7814 = v7813.x;
                float v7815 = WaveReadLaneFirst(v7814);
                float v7816 = v7813.y;
                float v7817 = WaveReadLaneFirst(v7816);
                float v7818 = v7813.z;
                float v7819 = WaveReadLaneFirst(v7818);
                float v7820 = v7813.w;
                float v7821 = WaveReadLaneFirst(v7820);
                uint v7822 = (v31 + 2240u);
                uint v7823 = min(v7822, 2147483584u);
                float4 v7824 = asfloat(h_ByteAddressBuffer(v32).Load4(v7823));
                float v7825 = v7824.x;
                float v7826 = WaveReadLaneFirst(v7825);
                float v7827 = v7824.y;
                float v7828 = WaveReadLaneFirst(v7827);
                float v7829 = v7824.z;
                float v7830 = WaveReadLaneFirst(v7829);
                float v7831 = v7824.w;
                float v7832 = WaveReadLaneFirst(v7831);
                float v7833 = (1.0f / v7810);
                float v7834 = mad(v7819, v1302, v7815);
                float v7835 = mad(v7821, v1301, v7817);
                uint v7836 = (v31 + 2256u);
                uint v7837 = min(v7836, 2147483584u);
                float4 v7838 = asfloat(h_ByteAddressBuffer(v32).Load4(v7837));
                float v7839 = v7838.x;
                v7840 = WaveReadLaneFirst(v7839);
                float v7841 = v7838.y;
                v7842 = WaveReadLaneFirst(v7841);
                float v7843 = v7838.z;
                v7844 = WaveReadLaneFirst(v7843);
                float v7845 = v7838.w;
                v7846 = WaveReadLaneFirst(v7845);
                float v7847 = (v1303 * v7833);
                bool v7848 = (v7833 == 0.0f);
                bool v7849 = (v5927 || v7848);
                float v7850 = (v7849 ? 0.0f : v7847);
                float v7851 = log2(v7850);
                bool v7852 = (v7844 == -1.0f);
                float v7853 = (1.0f + v7851);
                float v7854 = (v6496 + v7853);
                float v7859 = max(0.0f, v7854);
                float v7866 = WaveReadLaneFirst(asfloat(h_t252_13));
                uint v7867 = asuint(v7866);
                uint v7868 = min(v7867, NULL_SLOT);
                float4 v7873 = h_Texture2D_float4(v7868).SampleLevel(s5, float2(v7834, v7835), v7859);
                float v7874 = v7873.x;
                float v7875 = v7873.y;
                float v7876 = v7873.z;
                uint v7877 = (v31 + 2192u);
                uint v7878 = min(v7877, 2147483584u);
                float4 v7879 = asfloat(h_ByteAddressBuffer(v32).Load4(v7878));
                float v7880 = v7879.y;
                float v7881 = WaveReadLaneFirst(v7880);
                float v7882 = v7879.z;
                float v7883 = WaveReadLaneFirst(v7882);
                float v7884 = v7879.w;
                float v7885 = WaveReadLaneFirst(v7884);
                float v7886 = (v3320 * v3320);
                uint v7887 = (v31 + 2880u);
                uint v7888 = min(v7887, 2147483584u);
                float4 v7889 = asfloat(h_ByteAddressBuffer(v32).Load4(v7888));
                float v7890 = v7889.y;
                float v7891 = WaveReadLaneFirst(v7890);
                float v7892 = v7889.z;
                float v7893 = WaveReadLaneFirst(v7892);
                float v7894 = v7889.w;
                float v7895 = WaveReadLaneFirst(v7894);
                float v7896 = mad(v3319, v3319, v7886);
                float v7897 = (v7832 - v7830);
                float v7898 = mad(v3321, v3321, v7896);
                float v7899 = sqrt(v7898);
                float v7900 = mad(v7883, v1303, v7881);
                float v7901 = (1.0f - v7900);
                float v7902 = saturate(v7901);
                float v7903 = mad(v7899, v7826, v7828);
                float v7904 = saturate(v7903);
                float v7905 = log2(v7902);
                float v7906 = mad(v7897, v7904, v7830);
                float v7907 = (v7885 * v7905);
                bool v7908 = (v7885 == 0.0f);
                bool v7909 = (v7905 == 0.0f);
                bool v7910 = (v7908 || v7909);
                float v7911 = (v7910 ? 0.0f : v7907);
                float v7912 = exp2(v7911);
                float v7913 = mad(v7801, v7874, v7891);
                float v7914 = mad(v7803, v7875, v7893);
                float v7915 = mad(v7805, v7876, v7895);
                float v7916 = (v7912 * v7913);
                bool v7917 = (v7912 == 0.0f);
                bool v7918 = (v7913 == 0.0f);
                bool v7919 = (v7917 || v7918);
                float v7920 = (v7919 ? 0.0f : v7916);
                float v7921 = (v7912 * v7914);
                bool v7922 = (v7914 == 0.0f);
                bool v7923 = (v7917 || v7922);
                float v7924 = (v7923 ? 0.0f : v7921);
                float v7925 = (v7912 * v7915);
                bool v7926 = (v7915 == 0.0f);
                bool v7927 = (v7917 || v7926);
                float v7928 = (v7927 ? 0.0f : v7925);
                float v7929 = (v7920 * v7906);
                bool v7930 = (v7920 == 0.0f);
                bool v7931 = (v7906 == 0.0f);
                bool v7932 = (v7930 || v7931);
                v7933 = (v7932 ? 0.0f : v7929);
                float v7934 = (v7924 * v7906);
                bool v7935 = (v7924 == 0.0f);
                bool v7936 = (v7935 || v7931);
                v7937 = (v7936 ? 0.0f : v7934);
                float v7938 = (v7928 * v7906);
                bool v7939 = (v7928 == 0.0f);
                bool v7940 = (v7939 || v7931);
                v7941 = (v7940 ? 0.0f : v7938);
                if (v7852) {
                    _t43 = 7962u;
                } else {
                    _t43 = 7942u;
                }
            }
            if (_t43 == 7942u)
            {
                float v7943 = (v1301 - v7842);
                float v7944 = (v1302 - v7840);
                float v7945 = (1.0f - v7846);
                float v7946 = (v7943 * v7943);
                float v7947 = mad(v7944, v7944, v7946);
                float v7948 = sqrt(v7947);
                float v7949 = (1.0f / v7945);
                float v7950 = (asfloat(0x80000000u) - v7846);
                float v7951 = mad(v7844, v7948, v7950);
                float v7952 = (v7951 * v7949);
                bool v7953 = (v7951 == 0.0f);
                bool v7954 = (v7949 == 0.0f);
                bool v7955 = (v7953 || v7954);
                float v7956 = (v7955 ? 0.0f : v7952);
                float v7957 = saturate(v7956);
                float v7958 = (-2.0f * v7957);
                float v7959 = (v7958 + 3.0f);
                float v7960 = (v7957 * v7957);
                float v7961 = mad(v7960, v7959, 9.99999975e-05f);
                v7964 = v7961;
                _t43 = 7963u;
            }
            if (_t43 == 7962u)
            {
                v7964 = 1.0f;
                _t43 = 7963u;
            }
            if (_t43 == 7963u)
            {
                float v7965 = (v7937 * v7964);
                bool v7966 = (v7937 == 0.0f);
                bool v7967 = (v7964 == 0.0f);
                bool v7968 = (v7966 || v7967);
                float v7969 = (v7968 ? 0.0f : v7965);
                float v7970 = (v4714 ? v4261 : 1.0f);
                float v7971 = (-0.25f + v4729);
                float v7972 = (v7933 * v7964);
                bool v7973 = (v7933 == 0.0f);
                bool v7974 = (v7973 || v7967);
                float v7975 = (v7974 ? 0.0f : v7972);
                float v7976 = (v7941 * v7964);
                bool v7977 = (v7941 == 0.0f);
                bool v7978 = (v7977 || v7967);
                float v7979 = (v7978 ? 0.0f : v7976);
                float v7980 = (v6413 + v6716);
                v7981 = mad(v7970, v7969, v6660);
                float v7982 = (v1706 * v5933);
                bool v7983 = (v1706 == 0.0f);
                bool v7984 = (v7983 || v6589);
                float v7985 = (v7984 ? 0.0f : v7982);
                float v7986 = (v7969 * v2918);
                bool v7987 = (v7969 == 0.0f);
                bool v7988 = (v7987 || v6406);
                float v7989 = (v7988 ? 0.0f : v7986);
                float v7992 = (1.33333337f * v7971);
                float v7993 = saturate(v7992);
                float v7994 = (v6417 + v6707);
                float v7995 = mad(v7970, v7975, v6633);
                float v7996 = (v6421 + v6720);
                float v7997 = mad(v7970, v7979, v6712);
                float v7998 = (v1702 * v6280);
                bool v7999 = (v1702 == 0.0f);
                bool v8000 = (v7999 || v6581);
                float v8001 = (v8000 ? 0.0f : v7998);
                float v8002 = (v1683 * v6279);
                bool v8003 = (v1683 == 0.0f);
                bool v8004 = (v8003 || v6642);
                float v8005 = (v8004 ? 0.0f : v8002);
                float v8006 = (v7975 * v2918);
                bool v8007 = (v7975 == 0.0f);
                bool v8008 = (v8007 || v6406);
                float v8009 = (v8008 ? 0.0f : v8006);
                float v8010 = (v7979 * v2918);
                bool v8011 = (v7979 == 0.0f);
                bool v8012 = (v8011 || v6406);
                float v8013 = (v8012 ? 0.0f : v8010);
                float v8014 = mad(v7989, v7970, v6426);
                uint v8018 = (v147 + 1224u);
                float4 v8019 = float4(asfloat(h_ByteAddressBuffer(v137).Load(v8018)), 0.0f, 0.0f, 0.0f);
                float v8020 = v8019.x;
                float v8021 = WaveReadLaneFirst(v8020);
                uint v8022 = asuint(v8021);
                float v8023 = (v7985 * v7993);
                bool v8024 = (v7985 == 0.0f);
                bool v8025 = (v7993 == 0.0f);
                bool v8026 = (v8024 || v8025);
                float v8027 = (v8026 ? 0.0f : v8023);
                uint v8028 = asuint(v8027);
                float v8029 = asfloat(v4233);
                float v8030 = (v7795 * v8029);
                bool v8031 = (v7795 == 0.0f);
                bool v8032 = (v8029 == 0.0f);
                bool v8033 = (v8031 || v8032);
                float v8034 = (v8033 ? 0.0f : v8030);
                float v8035 = asfloat(v4234);
                float v8036 = (v7796 * v8035);
                bool v8037 = (v7796 == 0.0f);
                bool v8038 = (v8035 == 0.0f);
                bool v8039 = (v8037 || v8038);
                float v8040 = (v8039 ? 0.0f : v8036);
                float v8041 = mad(v8009, v7970, v6430);
                float v8042 = (v8001 * v7993);
                bool v8043 = (v8001 == 0.0f);
                bool v8044 = (v8043 || v8025);
                float v8045 = (v8044 ? 0.0f : v8042);
                uint v8046 = asuint(v8045);
                float v8047 = asfloat(v4232);
                float v8048 = (v7794 * v8047);
                bool v8049 = (v7794 == 0.0f);
                bool v8050 = (v8047 == 0.0f);
                bool v8051 = (v8049 || v8050);
                float v8052 = (v8051 ? 0.0f : v8048);
                float v8053 = mad(v8013, v7970, v6434);
                float v8054 = (v8005 * v7993);
                bool v8055 = (v8005 == 0.0f);
                bool v8056 = (v8055 || v8025);
                float v8057 = (v8056 ? 0.0f : v8054);
                uint v8058 = asuint(v8057);
                float v8059 = (v8035 + v4231);
                float v8060 = (v8029 + v4230);
                float v8061 = (v8047 + v4229);
                float v8062 = mad(v8014, v4230, v8034);
                float v8063 = mad(v7981, v2918, v7980);
                float v8064 = mad(v7995, v2918, v7994);
                float v8065 = mad(v8041, v4231, v8040);
                float v8066 = mad(v7997, v2918, v7996);
                float v8067 = mad(v8053, v4229, v8052);
                float v8068 = (v8059 + v6472);
                float v8070 = (v8060 + v6473);
                float v8072 = min(v8027, 0.0f);
                float v8073 = max(v8027, 0.0f);
                float v8074 = min(v8073, v8021);
                float v8075 = max(v8072, v8074);
                float v8076 = min(v8072, v8021);
                uint v8077 = (v8028 & 2147483647u);
                bool v8078 = (v8077 > 2139095040u);
                uint v8079 = (v8022 & 2147483647u);
                bool v8080 = (v8079 > 2139095040u);
                bool v8081 = (v8078 || v8080);
                float v8082 = (v8081 ? v8076 : v8075);
                float v8083 = min(v8045, 0.0f);
                float v8084 = max(v8045, 0.0f);
                float v8085 = min(v8084, v8021);
                float v8086 = max(v8083, v8085);
                float v8087 = min(v8083, v8021);
                uint v8088 = (v8046 & 2147483647u);
                bool v8089 = (v8088 > 2139095040u);
                bool v8090 = (v8089 || v8080);
                float v8091 = (v8090 ? v8087 : v8086);
                float v8092 = min(v8057, 0.0f);
                float v8093 = max(v8057, 0.0f);
                float v8094 = min(v8093, v8021);
                float v8095 = max(v8092, v8094);
                float v8096 = min(v8092, v8021);
                uint v8097 = (v8058 & 2147483647u);
                bool v8098 = (v8097 > 2139095040u);
                bool v8099 = (v8098 || v8080);
                float v8100 = (v8099 ? v8096 : v8095);
                float v8101 = mad(v8064, v6472, v8065);
                float v8102 = mad(v8063, v6473, v8062);
                float v8103 = (v8082 * v2918);
                bool v8104 = (v8082 == 0.0f);
                bool v8105 = (v8104 || v6406);
                float v8106 = (v8105 ? 0.0f : v8103);
                v8107 = (v1292 + v1289);
                v8108 = asuint(v8107);
                float v8109 = (v8091 * v2918);
                bool v8110 = (v8091 == 0.0f);
                bool v8111 = (v8110 || v6406);
                float v8112 = (v8111 ? 0.0f : v8109);
                float v8113 = mad(v8066, v6474, v8067);
                float v8114 = (v8100 * v2918);
                bool v8115 = (v8100 == 0.0f);
                bool v8116 = (v8115 || v6406);
                float v8117 = (v8116 ? 0.0f : v8114);
                float v8118 = (v8061 + v6474);
                v8120 = asfloat(v921);
                bool v8121 = (v8120 < v8107);
                v8122 = mad(v8112, v7970, v8101);
                v8123 = mad(v8106, v7970, v8102);
                v8124 = mad(v8117, v7970, v8113);
                float v8131 = max(v8068, v8070);
                v8139 = max(v8131, v8118);
                v8141 = max(9.99999997e-07f, v4547);
                v8142 = max(9.99999997e-07f, v4548);
                v8143 = max(9.99999997e-07f, v4549);
                bool v8144 = (!(v1289 < v8120));
                bool v8145 = (v8121 ? v8144 : true);
                if (v8145) {
                    _t43 = 8224u;
                } else {
                    _t43 = 8146u;
                }
            }
            if (_t43 == 8146u)
            {
                float v8147 = (v8120 - v1289);
                float v8148 = (1.0f / v8141);
                float v8151 = (-1.44269502f * v8147);
                float v8152 = (1.0f / v8143);
                float v8157 = (v8151 * v4547);
                float v8161 = (v8151 * v4548);
                float v8165 = (v8151 * v4549);
                float v8166 = (1.0f / v8142);
                float v8167 = exp2(v8157);
                float v8168 = exp2(v8161);
                float v8169 = exp2(v8165);
                float v8170 = (1.0f - v8167);
                float v8171 = (1.0f - v8168);
                float v8172 = (v8170 * v8122);
                bool v8173 = (v8170 == 0.0f);
                bool v8174 = (v8122 == 0.0f);
                bool v8175 = (v8173 || v8174);
                float v8176 = (v8175 ? 0.0f : v8172);
                float v8177 = asfloat(v1276);
                float v8178 = (v8167 * v8177);
                bool v8179 = (v8167 == 0.0f);
                bool v8180 = (v8177 == 0.0f);
                bool v8181 = (v8179 || v8180);
                float v8182 = (v8181 ? 0.0f : v8178);
                float v8183 = (1.0f - v8169);
                float v8184 = (v8171 * v8123);
                bool v8185 = (v8171 == 0.0f);
                bool v8186 = (v8123 == 0.0f);
                bool v8187 = (v8185 || v8186);
                float v8188 = (v8187 ? 0.0f : v8184);
                float v8189 = (v8176 * v8148);
                bool v8190 = (v8176 == 0.0f);
                bool v8191 = (v8148 == 0.0f);
                bool v8192 = (v8190 || v8191);
                float v8193 = (v8192 ? 0.0f : v8189);
                float v8194 = (v8183 * v8124);
                bool v8195 = (v8183 == 0.0f);
                bool v8196 = (v8124 == 0.0f);
                bool v8197 = (v8195 || v8196);
                float v8198 = (v8197 ? 0.0f : v8194);
                float v8199 = (v8188 * v8166);
                bool v8200 = (v8188 == 0.0f);
                bool v8201 = (v8166 == 0.0f);
                bool v8202 = (v8200 || v8201);
                float v8203 = (v8202 ? 0.0f : v8199);
                float v8204 = asfloat(v1278);
                float v8205 = (v8169 * v8204);
                bool v8206 = (v8169 == 0.0f);
                bool v8207 = (v8204 == 0.0f);
                bool v8208 = (v8206 || v8207);
                float v8209 = (v8208 ? 0.0f : v8205);
                float v8210 = mad(v8193, v8177, v1261);
                float v8211 = (v8198 * v8152);
                bool v8212 = (v8198 == 0.0f);
                bool v8213 = (v8152 == 0.0f);
                bool v8214 = (v8212 || v8213);
                float v8215 = (v8214 ? 0.0f : v8211);
                float v8216 = asfloat(v1277);
                float v8217 = (v8168 * v8216);
                bool v8218 = (v8168 == 0.0f);
                bool v8219 = (v8216 == 0.0f);
                bool v8220 = (v8218 || v8219);
                float v8221 = (v8220 ? 0.0f : v8217);
                float v8222 = mad(v8203, v8216, v1262);
                float v8223 = mad(v8215, v8204, v1263);
                uint _t653 = 1u;
                float _t654 = v8223;
                float _t655 = v8222;
                float _t656 = v8210;
                float _t657 = v8209;
                float _t658 = v8182;
                float _t659 = v8221;
                v8226 = _t653;
                v8227 = _t654;
                v8228 = _t655;
                v8229 = _t656;
                v8230 = _t657;
                v8231 = _t658;
                v8232 = _t659;
                _t43 = 8225u;
            }
            if (_t43 == 8224u)
            {
                uint _t660 = v1272;
                float _t661 = v1273;
                float _t662 = v1274;
                float _t663 = v1275;
                float _t664 = v1281;
                float _t665 = v1282;
                float _t666 = v1283;
                v8226 = _t660;
                v8227 = _t661;
                v8228 = _t662;
                v8229 = _t663;
                v8230 = _t664;
                v8231 = _t665;
                v8232 = _t666;
                _t43 = 8225u;
            }
            if (_t43 == 8225u)
            {
                float v8233 = (-1.44269502f * v1292);
                bool v8234 = (v1292 == 0.0f);
                float v8235 = (v8234 ? 0.0f : v8233);
                float v8236 = (1.0f / v2661);
                bool v8237 = (0.0f < v2661);
                float v8238 = asfloat(v1271);
                float v8239 = (v1289 - v8238);
                v8240 = (1.0f + v1288);
                float v8241 = (v8235 * v4547);
                bool v8242 = (v8235 == 0.0f);
                bool v8243 = (v4547 == 0.0f);
                bool v8244 = (v8242 || v8243);
                float v8245 = (v8244 ? 0.0f : v8241);
                float v8246 = (v8235 * v4548);
                bool v8247 = (v4548 == 0.0f);
                bool v8248 = (v8242 || v8247);
                float v8249 = (v8248 ? 0.0f : v8246);
                float v8250 = (v8235 * v4549);
                bool v8251 = (v4549 == 0.0f);
                bool v8252 = (v8242 || v8251);
                float v8253 = (v8252 ? 0.0f : v8250);
                float v8254 = (1.0f / v8141);
                float v8255 = (v2663 * v8236);
                bool v8256 = (v2663 == 0.0f);
                bool v8257 = (v8236 == 0.0f);
                bool v8258 = (v8256 || v8257);
                float v8259 = (v8258 ? 0.0f : v8255);
                float v8260 = (v2660 * v8236);
                bool v8261 = (v2660 == 0.0f);
                bool v8262 = (v8261 || v8257);
                float v8263 = (v8262 ? 0.0f : v8260);
                float v8264 = exp2(v8245);
                float v8265 = exp2(v8249);
                float v8266 = exp2(v8253);
                float v8267 = (1.0f - v8264);
                float v8268 = (1.0f / v8143);
                float v8269 = (v8267 * v8122);
                bool v8270 = (v8267 == 0.0f);
                bool v8271 = (v8122 == 0.0f);
                bool v8272 = (v8270 || v8271);
                float v8273 = (v8272 ? 0.0f : v8269);
                float v8274 = (1.0f - v8265);
                float v8275 = (v2662 * v8236);
                bool v8276 = (v2662 == 0.0f);
                bool v8277 = (v8276 || v8257);
                float v8278 = (v8277 ? 0.0f : v8275);
                float v8279 = (1.0f - v8266);
                float v8280 = (1.0f / v8142);
                float v8281 = (v8274 * v8123);
                bool v8282 = (v8274 == 0.0f);
                bool v8283 = (v8123 == 0.0f);
                bool v8284 = (v8282 || v8283);
                float v8285 = (v8284 ? 0.0f : v8281);
                float v8286 = (v8273 * v8254);
                bool v8287 = (v8273 == 0.0f);
                bool v8288 = (v8254 == 0.0f);
                bool v8289 = (v8287 || v8288);
                float v8290 = (v8289 ? 0.0f : v8286);
                float v8292 = (v8279 * v8124);
                bool v8293 = (v8279 == 0.0f);
                bool v8294 = (v8124 == 0.0f);
                bool v8295 = (v8293 || v8294);
                float v8296 = (v8295 ? 0.0f : v8292);
                float v8297 = (1.0f / v931);
                float v8298 = asfloat(v1276);
                v8299 = mad(v8290, v8298, v1261);
                float v8300 = (v8264 * v8298);
                bool v8301 = (v8264 == 0.0f);
                bool v8302 = (v8298 == 0.0f);
                bool v8303 = (v8301 || v8302);
                v8304 = (v8303 ? 0.0f : v8300);
                v8305 = asuint(v8304);
                float v8306 = (v8296 * v8268);
                bool v8307 = (v8296 == 0.0f);
                bool v8308 = (v8268 == 0.0f);
                bool v8309 = (v8307 || v8308);
                float v8310 = (v8309 ? 0.0f : v8306);
                float v8312 = (v8285 * v8280);
                bool v8313 = (v8285 == 0.0f);
                bool v8314 = (v8280 == 0.0f);
                bool v8315 = (v8313 || v8314);
                float v8316 = (v8315 ? 0.0f : v8312);
                float v8318 = asfloat(v1278);
                v8319 = mad(v8310, v8318, v1263);
                float v8326 = max(v8290, v8316);
                float v8334 = max(v8326, v8310);
                float v8335 = asfloat(v1277);
                v8336 = mad(v8316, v8335, v1262);
                float v8337 = (v8304 * v8304);
                float v8338 = (v8265 * v8335);
                bool v8339 = (v8265 == 0.0f);
                bool v8340 = (v8335 == 0.0f);
                bool v8341 = (v8339 || v8340);
                v8342 = (v8341 ? 0.0f : v8338);
                v8343 = asuint(v8342);
                float v8344 = (v8107 * v8297);
                v8345 = (v8107 == 0.0f);
                bool v8346 = (v8297 == 0.0f);
                bool v8347 = (v8345 || v8346);
                float v8348 = (v8347 ? 0.0f : v8344);
                v8349 = saturate(v8348);
                float v8350 = max(9.99999996e-13f, v8334);
                float v8351 = (v8266 * v8318);
                bool v8352 = (v8266 == 0.0f);
                bool v8353 = (v8318 == 0.0f);
                bool v8354 = (v8352 || v8353);
                v8355 = (v8354 ? 0.0f : v8351);
                v8356 = asuint(v8355);
                float v8357 = (v8337 * v8337);
                v8358 = mad(v8350, v1289, v1268);
                v8359 = (v8350 + v1265);
                float v8360 = (v8237 ? v8259 : 0.0f);
                v8361 = mad(v8360, v8350, v1269);
                float v8362 = (v8237 ? v8278 : 0.0f);
                v8363 = mad(v8362, v8350, v1267);
                float v8364 = (v8237 ? v8263 : 0.0f);
                v8365 = mad(v8364, v8350, v1266);
                float v8366 = mad(v8357, v8239, v8238);
                v8367 = asuint(v8366);
                v8368 = (v8350 + v1270);
                bool v8369 = (1.0f > v8349);
                if (v8369) {
                    _t43 = 8371u;
                } else {
                    _t43 = 8370u;
                }
            }
            if (_t43 == 8370u)
            {
                float _t667 = v1284;
                float _t668 = v1292;
                v8575 = _t667;
                v8576 = _t668;
                _t43 = 8574u;
            }
            if (_t43 == 8371u)
            {
                float v8372 = (v1016 + -1.0f);
                uint v8373 = (v31 + 2464u);
                uint v8374 = min(v8373, 2147483584u);
                float4 v8375 = asfloat(h_ByteAddressBuffer(v32).Load4(v8374));
                float v8376 = v8375.x;
                float v8377 = WaveReadLaneFirst(v8376);
                float v8378 = v8375.y;
                float v8379 = WaveReadLaneFirst(v8378);
                float v8380 = v8375.z;
                float v8381 = WaveReadLaneFirst(v8380);
                float v8382 = v8375.w;
                float v8383 = WaveReadLaneFirst(v8382);
                uint v8384 = (v31 + 2480u);
                uint v8385 = min(v8384, 2147483584u);
                float4 v8386 = asfloat(h_ByteAddressBuffer(v32).Load4(v8385));
                float v8387 = v8386.x;
                float v8388 = WaveReadLaneFirst(v8387);
                uint v8389 = asuint(v8388);
                float v8390 = v8386.y;
                float v8391 = WaveReadLaneFirst(v8390);
                uint v8392 = asuint(v8391);
                float v8393 = v8386.z;
                float v8394 = WaveReadLaneFirst(v8393);
                uint v8395 = asuint(v8394);
                float v8396 = v8386.w;
                float v8397 = WaveReadLaneFirst(v8396);
                uint v8398 = (v31 + 2496u);
                uint v8399 = min(v8398, 2147483584u);
                float4 v8400 = asfloat(h_ByteAddressBuffer(v32).Load4(v8399));
                float v8401 = v8400.z;
                float v8402 = WaveReadLaneFirst(v8401);
                uint v8403 = (v31 + 2512u);
                uint v8404 = min(v8403, 2147483584u);
                float4 v8405 = asfloat(h_ByteAddressBuffer(v32).Load4(v8404));
                float v8406 = v8405.x;
                float v8407 = WaveReadLaneFirst(v8406);
                float v8408 = mad(v8381, v8107, 1.0f);
                float v8409 = float(v8392);
                float v8410 = float(v8389);
                float v8411 = float(v8395);
                float v8412 = log2(v8408);
                float v8413 = (-1.0f + v8409);
                float v8418 = (v8409 * v332);
                float v8419 = (-1.0f + v8410);
                float v8424 = (v8410 * v349);
                float v8425 = (-1.0f + v8411);
                float v8427 = floor(v8418);
                float v8429 = floor(v8424);
                float v8431 = (v8383 * v8412);
                bool v8432 = (v8383 == 0.0f);
                bool v8433 = (v8412 == 0.0f);
                bool v8434 = (v8432 || v8433);
                float v8435 = (v8434 ? 0.0f : v8431);
                float v8441 = min(v8413, v8427);
                float v8442 = (v1014 + -1.0f);
                float v8448 = min(v8419, v8429);
                float v8449 = (v8411 * v8435);
                bool v8450 = (v8411 == 0.0f);
                bool v8451 = (v8435 == 0.0f);
                bool v8452 = (v8450 || v8451);
                float v8453 = (v8452 ? 0.0f : v8449);
                float v8460 = WaveReadLaneFirst(asfloat(h_t252_2));
                uint v8461 = asuint(v8460);
                uint v8462 = min(v8461, NULL_SLOT);
                float4 v8465 = h_Texture3D_float4(v8462).SampleLevel(s0, float3(v349, v332, v8435), 0.0f);
                float v8466 = v8465.x;
                uint v8467 = uint(int(v8441));
                float v8468 = mad(v8349, v8442, 1.0f);
                uint v8469 = uint(int(v8448));
                float v8470 = floor(v8453);
                float v8472 = (1.0f - v1284);
                float v8473 = saturate(v8472);
                float v8474 = mad(v8468, v1012, -0.100000001f);
                float v8480 = min(v8425, v8470);
                float v8487 = max(v8304, v8342);
                float v8495 = max(v8487, v8355);
                uint v8496 = uint(int(v8480));
                float v8497 = (1.0f - v8495);
                float v8504 = WaveReadLaneFirst(asfloat(h_t252_9));
                uint v8505 = asuint(v8504);
                uint v8506 = min(v8505, NULL_SLOT);
                float4 v8509 = h_Texture3D_float4(v8506).Load(int4(int(v8469), int(v8467), int(v8496), int(0u)));
                float v8510 = v8509.x;
                float v8511 = float(int(v8496));
                float v8512 = (v8377 * v8107);
                bool v8513 = (v8377 == 0.0f);
                bool v8514 = (v8513 || v8345);
                float v8515 = (v8514 ? 0.0f : v8512);
                float v8520 = (v8402 * v8511);
                float v8521 = exp2(v8515);
                float v8526 = (v8397 * v8520);
                float v8527 = exp2(v8526);
                float v8528 = (-1.0f + v8521);
                float v8529 = (v8379 * v8528);
                bool v8530 = (v8379 == 0.0f);
                bool v8531 = (v8528 == 0.0f);
                bool v8532 = (v8530 || v8531);
                float v8533 = (v8532 ? 0.0f : v8529);
                float v8534 = saturate(v8533);
                float v8535 = (-1.0f + v8527);
                float v8536 = mad(v8534, v8474, 0.100000001f);
                float v8537 = (asfloat(0x80000000u) - v8407);
                float v8538 = mad(v8535, v8537, v8107);
                float v8543 = max(0.0f, v8538);
                float v8544 = (asfloat(0x80000000u) - v8473);
                float v8545 = mad(v8544, v8349, v8466);
                float v8546 = saturate(v8545);
                float v8547 = mad(0.100000001f, v8497, 1.0f);
                float v8548 = mad(v8372, v8546, 1.0f);
                float v8549 = (v1284 - v8546);
                float v8554 = max(0.0f, v8549);
                float v8555 = (v8510 - v8543);
                float v8560 = (v8548 * v8536);
                float v8562 = (v8547 * v8555);
                bool v8563 = (v8547 == 0.0f);
                bool v8564 = (v8555 == 0.0f);
                bool v8565 = (v8563 || v8564);
                float v8566 = (v8565 ? 0.0f : v8562);
                float v8573 = min(v8560, v8566);
                float _t669 = v8554;
                float _t670 = v8573;
                v8575 = _t669;
                v8576 = _t670;
                _t43 = 8574u;
            }
            if (_t43 == 8574u)
            {
                v8577 = max(0.100000001f, v8576);
                if (v408) {
                    _t43 = 8578u;
                } else {
                    _t43 = 8661u;
                }
            }
            if (_t43 == 8578u)
            {
                uint v8582 = (v544 + 576u);
                float4 v8583 = float4(asfloat(h_ByteAddressBuffer(v534).Load(v8582)), 0.0f, 0.0f, 0.0f);
                float v8584 = v8583.x;
                float v8585 = WaveReadLaneFirst(v8584);
                uint v8589 = (v544 + 592u);
                float2 _cl14 = asfloat(h_ByteAddressBuffer(v534).Load2(v8589));
                float v8591 = _cl14.x;
                float v8592 = WaveReadLaneFirst(v8591);
                float v8598 = _cl14.y;
                float v8599 = WaveReadLaneFirst(v8598);
                float v8600 = (1.0f / v8585);
                float v8603 = (68.0f * v8592);
                float v8604 = (v1279 * v8600);
                bool v8605 = (v1279 == 0.0f);
                bool v8606 = (v8600 == 0.0f);
                bool v8607 = (v8605 || v8606);
                float v8608 = (v8607 ? 0.0f : v8604);
                float v8609 = saturate(v8608);
                float v8610 = (v8107 * v8600);
                bool v8611 = (v8345 || v8606);
                float v8612 = (v8611 ? 0.0f : v8610);
                float v8613 = saturate(v8612);
                float v8614 = mad(v8609, v8599, 1.0f);
                float v8615 = mad(v8613, v8599, 1.0f);
                float v8616 = log2(v8614);
                float v8617 = log2(v8615);
                float v8618 = (v8603 * v8616);
                bool v8619 = (v8603 == 0.0f);
                bool v8620 = (v8616 == 0.0f);
                bool v8621 = (v8619 || v8620);
                float v8622 = (v8621 ? 0.0f : v8618);
                float v8623 = (v8603 * v8617);
                bool v8624 = (v8617 == 0.0f);
                bool v8625 = (v8619 || v8624);
                float v8626 = (v8625 ? 0.0f : v8623);
                v8627 = uint(int(v8622));
                v8628 = uint(int(v8626));
                bool v8629 = (int(v8627) < int(v8628));
                if (v8629) {
                    _t43 = 8630u;
                } else {
                    _t43 = 8661u;
                }
            }
            if (_t43 == 8630u)
            {
                uint _t671 = 0u;
                uint _t672 = v8627;
                v8632 = _t671;
                v8633 = _t672;
                _t43 = 8631u;
            }
            if (_t43 == 8631u)
            {
                uint _t673 = 0u;
                for (;;)
                {
                    float v8640 = WaveReadLaneFirst(asfloat(h_t252_30));
                    uint v8641 = asuint(v8640);
                    uint v8642 = min(v8641, NULL_SLOT);
                    h_RWTexture3D_float4(v8642)[uint3(v261, v262, v8633)] = float4(v8299, v8336, v8319, 0.0f);
                    float v8651 = WaveReadLaneFirst(asfloat(h_t252_29));
                    uint v8652 = asuint(v8651);
                    uint v8653 = min(v8652, NULL_SLOT);
                    h_RWTexture3D_float4(v8653)[uint3(v261, v262, v8633)] = float4(v8304, v8342, v8355, 1.0f);
                    v8656 = (1u + v8633);
                    bool v8657 = (v8656 == v8628);
                    if (v8657) {
                        break;
                    } else {
                        _t673 = 8658u;
                    }
                    if (_t673 == 8658u)
                    {
                        uint v8659 = (v8632 + 1u);
                        bool v8660 = (v8659 < 65536u);
                        if (v8660) {
                            uint _t674 = v8659;
                            uint _t675 = v8656;
                            v8632 = _t674;
                            v8633 = _t675;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t43 = 8661u;
            }
            if (_t43 == 8661u)
            {
                bool v8662 = (v929 >= v8342);
                bool v8663 = (v929 >= v8355);
                bool v8664 = (v8107 > v858);
                float v8665 = asfloat(v1260);
                float v8672 = max(v8665, v8139);
                uint v8673 = asuint(v8672);
                v8674 = (v1259 + 1u);
                bool v8675 = (0.0f < v2913);
                bool v8676 = (0.0f > v2913);
                bool v8677 = (v8675 || v8676);
                bool v8678 = (v8107 > v875);
                bool v8679 = (int(v8674) > int(9999u));
                v8680 = (v8678 ? v1260 : v8673);
                bool v8681 = (!(v929 >= v8304));
                bool v8682 = (v8662 ? v8681 : true);
                bool v8683 = (v8663 ? v8682 : true);
                bool v8684 = (v8664 ? false : v8683);
                bool v8685 = (v8677 ? false : v8684);
                bool v8686 = (v8679 ? false : v8685);
                if (v8686) {
                    _t43 = 8688u;
                } else {
                    break;
                }
            }
            if (_t43 == 8688u)
            {
                uint v8689 = (v1258 + 1u);
                bool v8690 = (v8689 < 65536u);
                if (v8690) {
                    uint _t676 = v8689;
                    uint _t677 = v8674;
                    uint _t678 = v8680;
                    float _t679 = v8299;
                    float _t680 = v8336;
                    float _t681 = v8319;
                    uint _t682 = v8108;
                    float _t683 = v8359;
                    float _t684 = v8365;
                    float _t685 = v8363;
                    float _t686 = v8358;
                    float _t687 = v8361;
                    float _t688 = v8368;
                    uint _t689 = v8367;
                    uint _t690 = v8226;
                    float _t691 = v8227;
                    float _t692 = v8228;
                    float _t693 = v8229;
                    uint _t694 = v8305;
                    uint _t695 = v8343;
                    uint _t696 = v8356;
                    float _t697 = v8107;
                    float _t698 = v2913;
                    float _t699 = v8230;
                    float _t700 = v8231;
                    float _t701 = v8232;
                    float _t702 = v8575;
                    float _t703 = v8577;
                    uint _t704 = v4552;
                    float _t705 = v7981;
                    float _t706 = v8240;
                    v1258 = _t676;
                    v1259 = _t677;
                    v1260 = _t678;
                    v1261 = _t679;
                    v1262 = _t680;
                    v1263 = _t681;
                    v1264 = _t682;
                    v1265 = _t683;
                    v1266 = _t684;
                    v1267 = _t685;
                    v1268 = _t686;
                    v1269 = _t687;
                    v1270 = _t688;
                    v1271 = _t689;
                    v1272 = _t690;
                    v1273 = _t691;
                    v1274 = _t692;
                    v1275 = _t693;
                    v1276 = _t694;
                    v1277 = _t695;
                    v1278 = _t696;
                    v1279 = _t697;
                    v1280 = _t698;
                    v1281 = _t699;
                    v1282 = _t700;
                    v1283 = _t701;
                    v1284 = _t702;
                    v1285 = _t703;
                    v1286 = _t704;
                    v1287 = _t705;
                    v1288 = _t706;
                    continue;
                } else {
                    return;
                }
            }
        }
        _t11 = 8687u;
    }
    if (_t11 == 8687u)
    {
        uint _t707 = v8680;
        float _t708 = v8299;
        float _t709 = v8336;
        float _t710 = v8319;
        float _t711 = v8359;
        float _t712 = v8365;
        float _t713 = v8363;
        float _t714 = v8358;
        float _t715 = v8361;
        float _t716 = v8368;
        uint _t717 = v8367;
        uint _t718 = v8226;
        float _t719 = v8227;
        float _t720 = v8228;
        float _t721 = v8229;
        float _t722 = v8304;
        float _t723 = v8342;
        float _t724 = v8355;
        float _t725 = v2913;
        float _t726 = v8230;
        float _t727 = v8231;
        float _t728 = v8232;
        uint _t729 = v8108;
        float _t730 = v8240;
        float _t731 = v8107;
        v8693 = _t707;
        v8694 = _t708;
        v8695 = _t709;
        v8696 = _t710;
        v8697 = _t711;
        v8698 = _t712;
        v8699 = _t713;
        v8700 = _t714;
        v8701 = _t715;
        v8702 = _t716;
        v8703 = _t717;
        v8704 = _t718;
        v8705 = _t719;
        v8706 = _t720;
        v8707 = _t721;
        v8708 = _t722;
        v8709 = _t723;
        v8710 = _t724;
        v8711 = _t725;
        v8712 = _t726;
        v8713 = _t727;
        v8714 = _t728;
        v8715 = _t729;
        v8716 = _t730;
        v8717 = _t731;
        _t11 = 8692u;
    }
    if (_t11 == 8691u)
    {
        uint _t732 = 0u;
        float _t733 = 0.0f;
        float _t734 = 0.0f;
        float _t735 = 0.0f;
        float _t736 = 0.0f;
        float _t737 = 0.0f;
        float _t738 = 0.0f;
        float _t739 = 0.0f;
        float _t740 = 0.0f;
        float _t741 = 0.0f;
        uint _t742 = v490;
        uint _t743 = 0u;
        float _t744 = 0.0f;
        float _t745 = 0.0f;
        float _t746 = 0.0f;
        float _t747 = 1.0f;
        float _t748 = 1.0f;
        float _t749 = 1.0f;
        float _t750 = 0.0f;
        float _t751 = 1.0f;
        float _t752 = 1.0f;
        float _t753 = 1.0f;
        uint _t754 = v490;
        float _t755 = 0.0f;
        float _t756 = 0.0f;
        v8693 = _t732;
        v8694 = _t733;
        v8695 = _t734;
        v8696 = _t735;
        v8697 = _t736;
        v8698 = _t737;
        v8699 = _t738;
        v8700 = _t739;
        v8701 = _t740;
        v8702 = _t741;
        v8703 = _t742;
        v8704 = _t743;
        v8705 = _t744;
        v8706 = _t745;
        v8707 = _t746;
        v8708 = _t747;
        v8709 = _t748;
        v8710 = _t749;
        v8711 = _t750;
        v8712 = _t751;
        v8713 = _t752;
        v8714 = _t753;
        v8715 = _t754;
        v8716 = _t755;
        v8717 = _t756;
        _t11 = 8692u;
    }
    if (_t11 == 8692u)
    {
        if (v408) {
            _t11 = 8718u;
        } else {
            _t11 = 8805u;
        }
    }
    if (_t11 == 8718u)
    {
        uint v8722 = (v544 + 576u);
        float4 v8723 = float4(asfloat(h_ByteAddressBuffer(v534).Load(v8722)), 0.0f, 0.0f, 0.0f);
        float v8724 = v8723.x;
        float v8725 = WaveReadLaneFirst(v8724);
        uint v8729 = (v544 + 592u);
        float2 _cl15 = asfloat(h_ByteAddressBuffer(v534).Load2(v8729));
        float v8731 = _cl15.x;
        float v8732 = WaveReadLaneFirst(v8731);
        float v8738 = _cl15.y;
        v8739 = WaveReadLaneFirst(v8738);
        v8740 = (1.0f / v8725);
        float v8741 = (v8717 * v8740);
        bool v8742 = (v8717 == 0.0f);
        v8743 = (v8740 == 0.0f);
        bool v8744 = (v8742 || v8743);
        float v8745 = (v8744 ? 0.0f : v8741);
        float v8746 = saturate(v8745);
        float v8747 = mad(v8746, v8739, 1.0f);
        v8750 = (68.0f * v8732);
        float v8751 = log2(v8747);
        float v8752 = (v8750 * v8751);
        v8753 = (v8750 == 0.0f);
        bool v8754 = (v8751 == 0.0f);
        bool v8755 = (v8753 || v8754);
        float v8756 = (v8755 ? 0.0f : v8752);
        v8757 = uint(int(v8756));
        bool v8758 = (int(68u) > int(v8757));
        if (v8758) {
            _t11 = 8759u;
        } else {
            _t11 = 8805u;
        }
    }
    if (_t11 == 8759u)
    {
        float v8760 = (v858 * v8740);
        bool v8761 = (v858 == 0.0f);
        bool v8762 = (v8761 || v8743);
        float v8763 = (v8762 ? 0.0f : v8760);
        float v8764 = saturate(v8763);
        float v8765 = mad(v8764, v8739, 1.0f);
        float v8766 = log2(v8765);
        float v8767 = (v8750 * v8766);
        bool v8768 = (v8766 == 0.0f);
        bool v8769 = (v8753 || v8768);
        float v8770 = (v8769 ? 0.0f : v8767);
        v8771 = uint(int(v8770));
        uint _t757 = 0u;
        uint _t758 = v8757;
        v8773 = _t757;
        v8774 = _t758;
        _t11 = 8772u;
    }
    if (_t11 == 8772u)
    {
        uint _t759 = 0u;
        for (;;)
        {
            bool v8775 = (int(v8774) > int(v8771));
            float v8782 = WaveReadLaneFirst(asfloat(h_t252_30));
            uint v8783 = asuint(v8782);
            uint v8784 = min(v8783, NULL_SLOT);
            h_RWTexture3D_float4(v8784)[uint3(v261, v262, v8774)] = float4(v8694, v8695, v8696, 0.0f);
            float v8787 = (v8775 ? 0.0f : 1.0f);
            float v8794 = WaveReadLaneFirst(asfloat(h_t252_29));
            uint v8795 = asuint(v8794);
            uint v8796 = min(v8795, NULL_SLOT);
            h_RWTexture3D_float4(v8796)[uint3(v261, v262, v8774)] = float4(v8708, v8709, v8710, v8787);
            v8799 = (1u + v8774);
            bool v8800 = (v8774 == 67u);
            if (v8800) {
                break;
            } else {
                _t759 = 8801u;
            }
            if (_t759 == 8801u)
            {
                uint v8802 = (v8773 + 1u);
                bool v8803 = (v8802 < 65536u);
                if (v8803) {
                    uint _t760 = v8802;
                    uint _t761 = v8799;
                    v8773 = _t760;
                    v8774 = _t761;
                    continue;
                } else {
                    return;
                }
            }
        }
        _t11 = 8805u;
    }
    if (_t11 == 8804u)
    {
        return;
    }
    if (_t11 == 8805u)
    {
        float v8806 = (1.0f - v929);
        float v8807 = (v8709 - v929);
        float v8808 = (v8710 - v929);
        float v8809 = (v8713 - v929);
        float v8810 = (v8714 - v929);
        float v8811 = (1.0f / v8806);
        uint v8812 = asuint(v8811);
        uint v8813 = WaveReadLaneFirst(v8812);
        uint v8817 = (v81 + 56u);
        float4 v8818 = float4(asfloat(h_ByteAddressBuffer(v69).Load(v8817)), 0.0f, 0.0f, 0.0f);
        float v8819 = v8818.x;
        float v8820 = WaveReadLaneFirst(v8819);
        uint v8821 = (v8813 & 2147483647u);
        uint v8822 = (v8813 >> 23u);
        uint v8823 = (v8822 & 255u);
        uint v8824 = (v8813 & 8388607u);
        uint v8825 = (v8813 >> 31u);
        bool v8826 = (v8823 == 0u);
        bool v8827 = (v8823 == 255u);
        bool v8828 = (v8824 == 0u);
        uint v8829 = (v8813 & 4194304u);
        bool v8830 = (v8829 != 0u);
        uint v8831 = (v8828 ? 6u : 7u);
        uint v8832 = (v8826 ? v8831 : 8u);
        uint v8833 = (v8827 ? 9u : v8832);
        uint v8834 = (11u - v8833);
        bool v8835 = (v8825 != 0u);
        uint v8836 = (v8835 ? v8834 : v8833);
        uint v8837 = (v8830 ? 1u : 0u);
        bool v8838 = (v8824 != 0u);
        bool v8839 = (v8838 && v8827);
        uint v8840 = (v8839 ? v8837 : v8836);
        uint v8841 = (516u >> v8840);
        uint v8842 = (v8841 & 1u);
        bool v8843 = (v8842 != 0u);
        uint v8844 = (v8843 ? v8821 : v8813);
        float v8845 = (v8708 - v929);
        float v8846 = (v8712 - v929);
        float v8847 = asfloat(v8844);
        float v8848 = (v8847 * v8810);
        bool v8849 = (v8847 == 0.0f);
        bool v8850 = (v8810 == 0.0f);
        bool v8851 = (v8849 || v8850);
        float v8852 = (v8851 ? 0.0f : v8848);
        float v8853 = saturate(v8852);
        v8854 = asuint(v8853);
        float v8855 = (v8847 * v8845);
        bool v8856 = (v8845 == 0.0f);
        bool v8857 = (v8849 || v8856);
        float v8858 = (v8857 ? 0.0f : v8855);
        v8859 = saturate(v8858);
        v8860 = asuint(v8859);
        float v8861 = (v8847 * v8808);
        bool v8862 = (v8808 == 0.0f);
        bool v8863 = (v8849 || v8862);
        float v8864 = (v8863 ? 0.0f : v8861);
        v8865 = saturate(v8864);
        v8866 = asuint(v8865);
        float v8867 = (v8847 * v8807);
        bool v8868 = (v8807 == 0.0f);
        bool v8869 = (v8849 || v8868);
        float v8870 = (v8869 ? 0.0f : v8867);
        v8871 = saturate(v8870);
        v8872 = asuint(v8871);
        float v8873 = (v8847 * v8809);
        bool v8874 = (v8809 == 0.0f);
        bool v8875 = (v8849 || v8874);
        float v8876 = (v8875 ? 0.0f : v8873);
        float v8877 = saturate(v8876);
        v8878 = asuint(v8877);
        float v8879 = (v8847 * v8846);
        bool v8880 = (v8846 == 0.0f);
        bool v8881 = (v8849 || v8880);
        float v8882 = (v8881 ? 0.0f : v8879);
        float v8883 = saturate(v8882);
        v8884 = asuint(v8883);
        v8885 = asfloat(v8715);
        bool v8886 = (v8820 < v8885);
        bool v8887 = (!(0.0f < v8711));
        bool v8888 = (v8886 ? v8887 : true);
        if (v8888) {
            _t11 = 9030u;
        } else {
            _t11 = 8889u;
        }
    }
    if (_t11 == 8889u)
    {
        float v8890 = mad(v8885, v409, v642);
        float v8891 = mad(v8885, v410, v599);
        uint v8895 = (v147 + 1772u);
        float2 _cl17 = asfloat(h_ByteAddressBuffer(v137).Load2(v8895));
        float v8897 = _cl17.x;
        float v8898 = WaveReadLaneFirst(v8897);
        float v8904 = _cl17.y;
        float v8905 = WaveReadLaneFirst(v8904);
        uint v8909 = (v147 + 1760u);
        float2 _cl16 = asfloat(h_ByteAddressBuffer(v137).Load2(v8909));
        float v8911 = _cl16.x;
        float v8912 = WaveReadLaneFirst(v8911);
        float v8918 = _cl16.y;
        float v8919 = WaveReadLaneFirst(v8918);
        float v8920 = mad(v8912, v8890, v8898);
        float v8921 = mad(v8919, v8891, v8905);
        uint v8922 = (v16 + 608u);
        uint v8923 = (v8922 >> 5u);
        uint v8924 = (v8923 << 2u);
        uint v8925 = v8924;
        float4 v8926 = float4(asfloat(sr252.Load(v8925)), 0.0f, 0.0f, 0.0f);
        float v8927 = v8926.x;
        float v8928 = WaveReadLaneFirst(v8927);
        uint v8929 = asuint(v8928);
        uint v8930 = min(v8929, NULL_SLOT);
        float4 v8935 = h_Texture2D_float4(v8930).SampleLevel(s0, float2(v8920, v8921), 0.0f);
        float v8936 = v8935.x;
        float v8937 = v8935.y;
        float v8938 = v8935.z;
        uint v8939 = (v31 + 2576u);
        uint v8940 = min(v8939, 2147483584u);
        float4 v8941 = asfloat(h_ByteAddressBuffer(v32).Load4(v8940));
        float v8942 = v8941.x;
        float v8943 = WaveReadLaneFirst(v8942);
        float v8944 = v8941.y;
        float v8945 = WaveReadLaneFirst(v8944);
        float v8952 = WaveReadLaneFirst(asfloat(h_t252_11));
        uint v8953 = asuint(v8952);
        uint v8954 = (v8953 >> 31u);
        bool v8955 = (v8954 != 0u);
        uint v8956 = (v8955 ? HEAP_VIEW_SLOT : v8953);
        uint v8957 = (v8953 << 4u);
        uint v8958 = min(v8956, NULL_SLOT);
        float v8966 = WaveReadLaneFirst(asfloat(h_t253_33));
        uint v8967 = asuint(v8966);
        uint v8968 = (v8955 ? v8957 : v8967);
        uint v8972 = (v8968 + 8u);
        float4 v8973 = float4(asfloat(h_ByteAddressBuffer(v8958).Load(v8972)), 0.0f, 0.0f, 0.0f);
        float v8974 = v8973.x;
        float v8975 = WaveReadLaneFirst(v8974);
        float v8976 = mad(v8885, v8943, v8945);
        float v8977 = saturate(v8976);
        float v8978 = max(0.0500000007f, v8977);
        float v8983 = (v8975 * v8936);
        float v8988 = (v8975 * v8937);
        float v8993 = (v8975 * v8938);
        float v8999 = (v8983 * v8859);
        float v9004 = (v8988 * v8871);
        float v9009 = (v8993 * v8865);
        float v9016 = max(v8983, v8988);
        float v9024 = max(v9016, v8993);
        float v9025 = mad(v8999, v8978, v8694);
        float v9026 = mad(v9004, v8978, v8695);
        float v9027 = mad(v9009, v8978, v8696);
        float v9028 = mad(v9024, v8885, v8700);
        float v9029 = (v9024 + v8697);
        uint _t762 = 0u;
        uint _t763 = 0u;
        float _t764 = v9025;
        float _t765 = v9026;
        float _t766 = v9027;
        float _t767 = v9029;
        float _t768 = v9028;
        uint _t769 = v8715;
        uint _t770 = 0u;
        v9032 = _t762;
        v9033 = _t763;
        v9034 = _t764;
        v9035 = _t765;
        v9036 = _t766;
        v9037 = _t767;
        v9038 = _t768;
        v9039 = _t769;
        v9040 = _t770;
        _t11 = 9031u;
    }
    if (_t11 == 9030u)
    {
        uint _t771 = v8866;
        uint _t772 = v8872;
        float _t773 = v8694;
        float _t774 = v8695;
        float _t775 = v8696;
        float _t776 = v8697;
        float _t777 = v8700;
        uint _t778 = v8703;
        uint _t779 = v8860;
        v9032 = _t771;
        v9033 = _t772;
        v9034 = _t773;
        v9035 = _t774;
        v9036 = _t775;
        v9037 = _t776;
        v9038 = _t777;
        v9039 = _t778;
        v9040 = _t779;
        _t11 = 9031u;
    }
    if (_t11 == 9031u)
    {
        bool v9041 = (0u == v922);
        bool v9042 = (0u != v8704);
        float v9043 = (v576 + v576);
        bool v9044 = (v9042 || v9041);
        v9045 = (v9044 ? v8878 : v9040);
        v9046 = (v9044 ? v8707 : v9034);
        v9047 = (v9044 ? v8854 : v9033);
        v9048 = (v9044 ? v8884 : v9032);
        float v9049 = asfloat(v9039);
        float v9055 = min(v9049, v248);
        v9056 = (v9044 ? v8706 : v9035);
        v9057 = (v9044 ? v8705 : v9036);
        bool v9058 = (v9049 > v923);
        v9059 = (v9058 ? v9055 : v248);
        bool v9060 = (v9043 > v248);
        if (v9060) {
            _t11 = 9062u;
        } else {
            _t11 = 9061u;
        }
    }
    if (_t11 == 9061u)
    {
        uint _t780 = v9032;
        uint _t781 = v9033;
        uint _t782 = v9040;
        v9093 = _t780;
        v9094 = _t781;
        v9095 = _t782;
        _t11 = 9092u;
    }
    if (_t11 == 9062u)
    {
        uint v9063 = (v31 + 2576u);
        uint v9064 = min(v9063, 2147483584u);
        float4 v9065 = asfloat(h_ByteAddressBuffer(v32).Load4(v9064));
        float v9066 = v9065.x;
        float v9067 = WaveReadLaneFirst(v9066);
        float v9068 = v9065.y;
        float v9069 = WaveReadLaneFirst(v9068);
        float v9070 = mad(v248, v9067, v9069);
        float v9071 = saturate(v9070);
        float v9072 = max(0.0500000007f, v9071);
        float v9073 = asfloat(v9040);
        float v9078 = (v9072 * v9073);
        uint v9079 = asuint(v9078);
        float v9080 = asfloat(v9033);
        float v9084 = (v9072 * v9080);
        uint v9085 = asuint(v9084);
        float v9086 = asfloat(v9032);
        float v9090 = (v9072 * v9086);
        uint v9091 = asuint(v9090);
        uint _t783 = v9091;
        uint _t784 = v9085;
        uint _t785 = v9079;
        v9093 = _t783;
        v9094 = _t784;
        v9095 = _t785;
        _t11 = 9092u;
    }
    if (_t11 == 9092u)
    {
        float v9096 = (1.0f / v9037);
        bool v9097 = (0.0f < v9037);
        float v9098 = (1.0f / v8702);
        bool v9099 = (0.0f < v8702);
        float v9100 = max(1.0f, v8716);
        float v9101 = (v9038 * v9096);
        bool v9102 = (v9038 == 0.0f);
        bool v9103 = (v9096 == 0.0f);
        bool v9104 = (v9102 || v9103);
        float v9105 = (v9104 ? 0.0f : v9101);
        float v9106 = (v8701 * v9098);
        bool v9107 = (v8701 == 0.0f);
        bool v9108 = (v9098 == 0.0f);
        bool v9109 = (v9107 || v9108);
        float v9110 = (v9109 ? 0.0f : v9106);
        float v9111 = (v9097 ? v9105 : v9038);
        bool v9112 = (0.0f > v9037);
        bool v9113 = (v9097 || v9112);
        float v9114 = (v8699 * v9098);
        bool v9115 = (v8699 == 0.0f);
        bool v9116 = (v9115 || v9108);
        float v9117 = (v9116 ? 0.0f : v9114);
        float v9118 = (v8698 * v9098);
        bool v9119 = (v8698 == 0.0f);
        bool v9120 = (v9119 || v9108);
        float v9121 = (v9120 ? 0.0f : v9118);
        float v9122 = (0.5f - v349);
        float v9123 = (v9113 ? v9111 : v9059);
        uint v9124 = (v31 + 2576u);
        uint v9125 = min(v9124, 2147483584u);
        float4 v9126 = asfloat(h_ByteAddressBuffer(v32).Load4(v9125));
        float v9127 = v9126.x;
        float v9128 = WaveReadLaneFirst(v9127);
        float v9129 = v9126.y;
        float v9130 = WaveReadLaneFirst(v9129);
        uint v9131 = (v509 + 416u);
        uint v9132 = min(v9131, 2147483584u);
        float4 v9133 = asfloat(h_ByteAddressBuffer(v510).Load4(v9132));
        float v9134 = v9133.x;
        float v9135 = WaveReadLaneFirst(v9134);
        float v9136 = v9133.y;
        float v9137 = WaveReadLaneFirst(v9136);
        float v9138 = v9133.w;
        float v9139 = WaveReadLaneFirst(v9138);
        uint v9140 = (v509 + 432u);
        uint v9141 = min(v9140, 2147483584u);
        float4 v9142 = asfloat(h_ByteAddressBuffer(v510).Load4(v9141));
        float v9143 = v9142.x;
        float v9144 = WaveReadLaneFirst(v9143);
        float v9145 = v9142.y;
        float v9146 = WaveReadLaneFirst(v9145);
        float v9147 = v9142.w;
        float v9148 = WaveReadLaneFirst(v9147);
        uint v9149 = (v509 + 448u);
        uint v9150 = min(v9149, 2147483584u);
        float4 v9151 = asfloat(h_ByteAddressBuffer(v510).Load4(v9150));
        float v9152 = v9151.x;
        float v9153 = WaveReadLaneFirst(v9152);
        float v9154 = v9151.y;
        float v9155 = WaveReadLaneFirst(v9154);
        float v9156 = v9151.w;
        float v9157 = WaveReadLaneFirst(v9156);
        uint v9158 = (v509 + 464u);
        uint v9159 = min(v9158, 2147483584u);
        float4 v9160 = asfloat(h_ByteAddressBuffer(v510).Load4(v9159));
        float v9161 = v9160.x;
        float v9162 = WaveReadLaneFirst(v9161);
        float v9163 = v9160.y;
        float v9164 = WaveReadLaneFirst(v9163);
        float v9165 = v9160.w;
        float v9166 = WaveReadLaneFirst(v9165);
        float v9167 = mad(v9123, v409, v642);
        float v9168 = mad(v9123, v410, v599);
        float v9169 = mad(v9123, v411, v638);
        float v9176 = WaveReadLaneFirst(asfloat(h_t252_11));
        uint v9177 = asuint(v9176);
        uint v9178 = (v9177 >> 31u);
        bool v9179 = (v9178 != 0u);
        uint v9180 = (v9179 ? HEAP_VIEW_SLOT : v9177);
        uint v9181 = (v9177 << 4u);
        uint v9182 = min(v9180, NULL_SLOT);
        float v9190 = WaveReadLaneFirst(asfloat(h_t253_33));
        uint v9191 = asuint(v9190);
        uint v9192 = (v9179 ? v9181 : v9191);
        uint v9196 = (v9192 + 4u);
        float4 v9197 = float4(asfloat(h_ByteAddressBuffer(v9182).Load(v9196)), 0.0f, 0.0f, 0.0f);
        float v9198 = v9197.x;
        float v9199 = WaveReadLaneFirst(v9198);
        float v9200 = (0.5f - v332);
        float v9201 = (v9099 ? v9110 : 0.0f);
        float v9202 = (v9167 + v9201);
        float v9203 = (v9099 ? v9117 : 0.0f);
        float v9204 = (v9168 + v9203);
        float v9205 = (1.0f / v9100);
        float v9206 = (v9099 ? v9121 : 0.0f);
        float v9207 = (v9169 + v9206);
        float v9208 = (v517 + v9202);
        float v9209 = (v519 + v9204);
        float v9210 = (v521 + v9207);
        float v9211 = asfloat(v921);
        float v9212 = mad(v9211, v9128, v9130);
        float v9213 = saturate(v9212);
        float v9214 = (v9037 * v9205);
        bool v9215 = (v9037 == 0.0f);
        bool v9216 = (v9205 == 0.0f);
        bool v9217 = (v9215 || v9216);
        float v9218 = (v9217 ? 0.0f : v9214);
        float v9219 = (v9139 * v9208);
        bool v9220 = (v9139 == 0.0f);
        bool v9221 = (v9208 == 0.0f);
        bool v9222 = (v9220 || v9221);
        float v9223 = (v9222 ? 0.0f : v9219);
        float v9224 = (v9135 * v9208);
        bool v9225 = (v9135 == 0.0f);
        bool v9226 = (v9225 || v9221);
        float v9227 = (v9226 ? 0.0f : v9224);
        float v9228 = (v9137 * v9208);
        bool v9229 = (v9137 == 0.0f);
        bool v9230 = (v9229 || v9221);
        float v9231 = (v9230 ? 0.0f : v9228);
        float v9232 = max(0.0500000007f, v9213);
        float v9233 = mad(v9148, v9209, v9223);
        float v9234 = mad(v9144, v9209, v9227);
        float v9235 = mad(v9146, v9209, v9231);
        float v9236 = (v9199 * v9034);
        bool v9237 = (v9199 == 0.0f);
        bool v9238 = (v9034 == 0.0f);
        bool v9239 = (v9237 || v9238);
        float v9240 = (v9239 ? 0.0f : v9236);
        float v9241 = asfloat(v9045);
        float v9246 = (v9232 * v9241);
        float v9247 = mad(v9157, v9210, v9233);
        float v9248 = mad(v9153, v9210, v9234);
        float v9249 = mad(v9155, v9210, v9235);
        float v9250 = asfloat(v9048);
        float v9254 = (v9232 * v9250);
        float v9255 = asfloat(v9047);
        float v9259 = (v9232 * v9255);
        float v9260 = (v9166 + v9247);
        float v9261 = (v9162 + v9248);
        float v9262 = (v9164 + v9249);
        float v9263 = (v9199 * v9035);
        bool v9264 = (v9035 == 0.0f);
        bool v9265 = (v9237 || v9264);
        float v9266 = (v9265 ? 0.0f : v9263);
        float v9267 = (v9199 * v9036);
        bool v9268 = (v9036 == 0.0f);
        bool v9269 = (v9237 || v9268);
        float v9270 = (v9269 ? 0.0f : v9267);
        float v9271 = (1.0f / v9260);
        float v9272 = (v9199 * v9046);
        bool v9273 = (v9046 == 0.0f);
        bool v9274 = (v9237 || v9273);
        float v9275 = (v9274 ? 0.0f : v9272);
        float v9276 = (v9199 * v9056);
        bool v9277 = (v9056 == 0.0f);
        bool v9278 = (v9237 || v9277);
        float v9279 = (v9278 ? 0.0f : v9276);
        float v9280 = (v9199 * v9057);
        bool v9281 = (v9057 == 0.0f);
        bool v9282 = (v9237 || v9281);
        float v9283 = (v9282 ? 0.0f : v9280);
        uint v9284 = (v15 + 512u);
        uint v9285 = (v9284 >> 5u);
        uint v9286 = (v9285 << 2u);
        uint v9287 = v9286;
        float4 v9288 = float4(asfloat(sr252.Load(v9287)), 0.0f, 0.0f, 0.0f);
        float v9289 = v9288.x;
        float v9290 = WaveReadLaneFirst(v9289);
        uint v9291 = asuint(v9290);
        uint v9292 = min(v9291, NULL_SLOT);
        h_RWTexture2D_float4(v9292)[uint2(v233, v232)] = float4(v9240, v9266, v9270, 0.0f);
        float v9295 = (0.715399981f * v9266);
        bool v9296 = (v9266 == 0.0f);
        float v9297 = (v9296 ? 0.0f : v9295);
        uint v9298 = (v15 + 448u);
        uint v9299 = (v9298 >> 5u);
        uint v9300 = (v9299 << 2u);
        uint v9301 = v9300;
        float4 v9302 = float4(asfloat(sr252.Load(v9301)), 0.0f, 0.0f, 0.0f);
        float v9303 = v9302.x;
        float v9304 = WaveReadLaneFirst(v9303);
        uint v9305 = asuint(v9304);
        uint v9306 = min(v9305, NULL_SLOT);
        h_RWTexture2D_float4(v9306)[uint2(v233, v232)] = float4(v9275, v9279, v9283, 0.0f);
        float v9309 = asfloat(v9095);
        float v9310 = asfloat(v9094);
        float v9311 = asfloat(v9093);
        uint v9312 = (v15 + 320u);
        uint v9313 = (v9312 >> 5u);
        uint v9314 = (v9313 << 2u);
        uint v9315 = v9314;
        float4 v9316 = float4(asfloat(sr252.Load(v9315)), 0.0f, 0.0f, 0.0f);
        float v9317 = v9316.x;
        float v9318 = WaveReadLaneFirst(v9317);
        uint v9319 = asuint(v9318);
        uint v9320 = min(v9319, NULL_SLOT);
        h_RWTexture2D_float4(v9320)[uint2(v233, v232)] = float4(v9309, v9310, v9311, 0.0f);
        float v9323 = (v9261 * v9271);
        bool v9324 = (v9261 == 0.0f);
        bool v9325 = (v9271 == 0.0f);
        bool v9326 = (v9324 || v9325);
        float v9327 = (v9326 ? 0.0f : v9323);
        float v9328 = (v9262 * v9271);
        bool v9329 = (v9262 == 0.0f);
        bool v9330 = (v9329 || v9325);
        float v9331 = (v9330 ? 0.0f : v9328);
        uint v9332 = (v15 + 288u);
        uint v9333 = (v9332 >> 5u);
        uint v9334 = (v9333 << 2u);
        uint v9335 = v9334;
        float4 v9336 = float4(asfloat(sr252.Load(v9335)), 0.0f, 0.0f, 0.0f);
        float v9337 = v9336.x;
        float v9338 = WaveReadLaneFirst(v9337);
        uint v9339 = asuint(v9338);
        uint v9340 = min(v9339, NULL_SLOT);
        h_RWTexture2D_float4(v9340)[uint2(v233, v232)] = float4(v9246, v9259, v9254, 0.0f);
        float v9343 = mad(0.212500006f, v9240, v9297);
        float v9344 = asfloat(v8693);
        float v9345 = max(9.99999997e-07f, v9344);
        float v9346 = mad(0.5f, v9327, v9122);
        float v9347 = mad(-0.5f, v9331, v9200);
        float v9348 = mad(0.0720999986f, v9270, v9343);
        float v9355 = max(v9309, v9310);
        float v9363 = max(v9355, v9311);
        uint v9364 = (v15 + 480u);
        uint v9365 = (v9364 >> 5u);
        uint v9366 = (v9365 << 2u);
        uint v9367 = v9366;
        float4 v9368 = float4(asfloat(sr252.Load(v9367)), 0.0f, 0.0f, 0.0f);
        float v9369 = v9368.x;
        float v9370 = WaveReadLaneFirst(v9369);
        uint v9371 = asuint(v9370);
        uint v9372 = min(v9371, NULL_SLOT);
        h_RWTexture2D_float4(v9372)[uint2(v233, v232)] = float4(v9346, v9347, v9111, v9218);
        uint v9375 = (v15 + 576u);
        uint v9376 = (v9375 >> 5u);
        uint v9377 = (v9376 << 2u);
        uint v9378 = v9377;
        float4 v9379 = float4(asfloat(sr252.Load(v9378)), 0.0f, 0.0f, 0.0f);
        float v9380 = v9379.x;
        float v9381 = WaveReadLaneFirst(v9380);
        uint v9382 = asuint(v9381);
        uint v9383 = min(v9382, NULL_SLOT);
        float4 v9386 = h_RWTexture2D_float4(v9383)[uint2(v233, v232)];
        float v9387 = v9386.y;
        float v9388 = v9386.z;
        float v9389 = v9386.w;
        h_RWTexture2D_float4(v9383)[uint2(v233, v232)] = float4(v9345, v9387, v9388, v9389);
        uint v9390 = (v15 + 416u);
        uint v9391 = (v9390 >> 5u);
        uint v9392 = (v9391 << 2u);
        uint v9393 = v9392;
        float4 v9394 = float4(asfloat(sr252.Load(v9393)), 0.0f, 0.0f, 0.0f);
        float v9395 = v9394.x;
        float v9396 = WaveReadLaneFirst(v9395);
        uint v9397 = asuint(v9396);
        uint v9398 = min(v9397, NULL_SLOT);
        float4 v9401 = h_RWTexture2D_float4(v9398)[uint2(v233, v232)];
        float v9402 = v9401.x;
        float v9403 = v9401.y;
        float v9404 = v9401.z;
        float v9405 = v9401.w;
        float v9406 = mad(v9402, v9363, v9348);
        h_RWTexture2D_float4(v9398)[uint2(v233, v232)] = float4(v9406, v9403, v9404, v9405);
        uint v9407 = (v15 + 544u);
        uint v9408 = (v9407 >> 5u);
        uint v9409 = (v9408 << 2u);
        uint v9410 = v9409;
        float4 v9411 = float4(asfloat(sr252.Load(v9410)), 0.0f, 0.0f, 0.0f);
        float v9412 = v9411.x;
        float v9413 = WaveReadLaneFirst(v9412);
        uint v9414 = asuint(v9413);
        uint v9415 = min(v9414, NULL_SLOT);
        h_RWTexture2D_float4(v9415)[uint2(v233, v232)] = float4(0.0f, 0.0f, 0.0f, 0.0f);
        return;
    }
}
