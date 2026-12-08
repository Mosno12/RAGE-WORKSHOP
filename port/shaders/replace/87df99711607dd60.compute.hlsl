// larp-dxc: -Gis
// Lifted lossless optimization of 87df99711607dd60.compute (Batch 3: +7.8..+14.5% (+12.6% avg, bit-exact) vs Round 3).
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
Texture3D<uint4> h_Texture3D_uint4(uint i) { Texture3D<uint4> r = ResourceDescriptorHeap[i]; return r; }
Texture1D<float4> h_Texture1D_float4(uint i) { Texture1D<float4> r = ResourceDescriptorHeap[i]; return r; }
RWTexture3D<float4> h_RWTexture3D_float4(uint i) { RWTexture3D<float4> r = ResourceDescriptorHeap[i]; return r; }
RWTexture2D<float4> h_RWTexture2D_float4(uint i) { RWTexture2D<float4> r = ResourceDescriptorHeap[i]; return r; }

static const uint g_code[75] = { 0u, 2u, 1u, 3u, 0u, 0u, 0u, 1056964608u, 0u, 0u, 0u, 1056964608u, 0u, 0u, 0u, 1056964608u, 1056964608u, 1056964608u, 0u, 1056964608u, 0u, 1056964608u, 0u, 1056964608u, 1056964608u, 1056964608u, 1056964608u, 1056964608u, 0u, 0u, 0u, 3212902400u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u, 3214868480u };

[WaveSize(32)]
[numthreads(32, 1, 1)]
void main(uint3 _gid : SV_GroupID, uint3 _gtid : SV_GroupThreadID, uint _gidx : SV_GroupIndex)
{
    // Hoisted invariant table/shift loads
    uint h_t252_0 = sr252.Load(min(((ud[1].y >> 5u) << 2u), 2147483584u));
    uint h_t252_1 = sr252.Load(min((((ud[1].x + 1120u) >> 5u) << 2u), 2147483584u));
    uint h_t252_2 = sr252.Load(min((((ud[1].x + 1152u) >> 5u) << 2u), 2147483584u));
    uint h_t252_3 = sr252.Load(min((((ud[1].x + 1280u) >> 5u) << 2u), 2147483584u));
    uint h_t252_4 = sr252.Load(min((((ud[1].x + 1344u) >> 5u) << 2u), 2147483584u));
    uint h_t252_5 = sr252.Load(min((((ud[1].x + 1376u) >> 5u) << 2u), 2147483584u));
    uint h_t252_6 = sr252.Load(min((((ud[1].x + 160u) >> 5u) << 2u), 2147483584u));
    uint h_t252_7 = sr252.Load(min((((ud[1].x + 1600u) >> 5u) << 2u), 2147483584u));
    uint h_t252_8 = sr252.Load(min((((ud[1].x + 1696u) >> 5u) << 2u), 2147483584u));
    uint h_t252_9 = sr252.Load(min((((ud[1].x + 1856u) >> 5u) << 2u), 2147483584u));
    uint h_t252_10 = sr252.Load(min((((ud[1].x + 192u) >> 5u) << 2u), 2147483584u));
    uint h_t252_11 = sr252.Load(min((((ud[1].x + 2048u) >> 5u) << 2u), 2147483584u));
    uint h_t252_12 = sr252.Load(min((((ud[1].x + 2112u) >> 5u) << 2u), 2147483584u));
    uint h_t252_13 = sr252.Load(min((((ud[1].x + 2144u) >> 5u) << 2u), 2147483584u));
    uint h_t252_14 = sr252.Load(min((((ud[1].x + 2528u) >> 5u) << 2u), 2147483584u));
    uint h_t252_15 = sr252.Load(min((((ud[1].x + 2560u) >> 5u) << 2u), 2147483584u));
    uint h_t252_16 = sr252.Load(min((((ud[1].x + 2656u) >> 5u) << 2u), 2147483584u));
    uint h_t252_17 = sr252.Load(min((((ud[1].x + 2784u) >> 5u) << 2u), 2147483584u));
    uint h_t252_18 = sr252.Load(min((((ud[1].x + 2848u) >> 5u) << 2u), 2147483584u));
    uint h_t252_19 = sr252.Load(min((((ud[1].x + 2944u) >> 5u) << 2u), 2147483584u));
    uint h_t252_20 = sr252.Load(min((((ud[1].x + 3104u) >> 5u) << 2u), 2147483584u));
    uint h_t252_21 = sr252.Load(min((((ud[1].x + 352u) >> 5u) << 2u), 2147483584u));
    uint h_t252_22 = sr252.Load(min((((ud[1].x + 640u) >> 5u) << 2u), 2147483584u));
    uint h_t252_23 = sr252.Load(min((((ud[1].x + 768u) >> 5u) << 2u), 2147483584u));
    uint h_t252_24 = sr252.Load(min((((ud[1].x + 800u) >> 5u) << 2u), 2147483584u));
    uint h_t252_25 = sr252.Load(min((((ud[1].x + 832u) >> 5u) << 2u), 2147483584u));
    uint h_t252_26 = sr252.Load(min((((ud[1].x + 992u) >> 5u) << 2u), 2147483584u));
    uint h_t252_27 = sr252.Load(min((((ud[1].y + 352u) >> 5u) << 2u), 2147483584u));
    uint h_t252_28 = sr252.Load(min((((ud[1].y + 384u) >> 5u) << 2u), 2147483584u));
    uint h_t252_29 = sr252.Load(min((((ud[1].y + 608u) >> 5u) << 2u), 2147483584u));
    uint h_t253_30 = sr253.Load(min((min(h_t252_0, 2097151u) << 2u), 2147483584u));
    uint h_t253_31 = sr253.Load(min((min(h_t252_10, 2097151u) << 2u), 2147483584u));
    uint h_t253_32 = sr253.Load(min((min(h_t252_21, 2097151u) << 2u), 2147483584u));
    uint v490 = 0u;
    uint v755 = 0u;
    uint v756 = 0u;
    uint v918 = 0u;
    uint v919 = 0u;
    uint v1255 = 0u;
    uint v1256 = 0u;
    uint v1257 = 0u;
    uint v1258 = 0u;
    float v1259 = 0.0f;
    float v1260 = 0.0f;
    float v1261 = 0.0f;
    uint v1262 = 0u;
    float v1263 = 0.0f;
    float v1264 = 0.0f;
    float v1265 = 0.0f;
    float v1266 = 0.0f;
    float v1267 = 0.0f;
    float v1268 = 0.0f;
    uint v1269 = 0u;
    uint v1270 = 0u;
    float v1271 = 0.0f;
    float v1272 = 0.0f;
    float v1273 = 0.0f;
    uint v1274 = 0u;
    uint v1275 = 0u;
    uint v1276 = 0u;
    float v1277 = 0.0f;
    float v1278 = 0.0f;
    float v1279 = 0.0f;
    float v1280 = 0.0f;
    float v1281 = 0.0f;
    float v1282 = 0.0f;
    uint v1283 = 0u;
    uint v1284 = 0u;
    float v1386 = 0.0f;
    float v1387 = 0.0f;
    float v1388 = 0.0f;
    float v1859 = 0.0f;
    float v1860 = 0.0f;
    float v1939 = 0.0f;
    float v1940 = 0.0f;
    uint v2091 = 0u;
    uint v2240 = 0u;
    uint v2389 = 0u;
    uint v2539 = 0u;
    float v2660 = 0.0f;
    float v2661 = 0.0f;
    float v2662 = 0.0f;
    float v2663 = 0.0f;
    float v2664 = 0.0f;
    float v2665 = 0.0f;
    float v2666 = 0.0f;
    uint v2667 = 0u;
    uint v2668 = 0u;
    uint v2669 = 0u;
    float v2670 = 0.0f;
    float v2671 = 0.0f;
    float v2672 = 0.0f;
    float v2673 = 0.0f;
    float v2674 = 0.0f;
    float v2752 = 0.0f;
    float v2753 = 0.0f;
    float v2916 = 0.0f;
    float v2917 = 0.0f;
    float v2918 = 0.0f;
    float v2919 = 0.0f;
    uint v2920 = 0u;
    float v2921 = 0.0f;
    uint v2922 = 0u;
    uint v2923 = 0u;
    float v2924 = 0.0f;
    float v2925 = 0.0f;
    float v2926 = 0.0f;
    float v2927 = 0.0f;
    float v2928 = 0.0f;
    float v2929 = 0.0f;
    uint v3003 = 0u;
    float v3004 = 0.0f;
    float v3005 = 0.0f;
    float v3006 = 0.0f;
    float v3007 = 0.0f;
    float v3008 = 0.0f;
    float v3009 = 0.0f;
    uint v3010 = 0u;
    uint v3011 = 0u;
    uint v3012 = 0u;
    uint v3013 = 0u;
    uint v3014 = 0u;
    uint v3015 = 0u;
    float v3016 = 0.0f;
    float v3017 = 0.0f;
    float v3018 = 0.0f;
    float v3019 = 0.0f;
    float v3020 = 0.0f;
    float v3021 = 0.0f;
    float v3022 = 0.0f;
    float v3023 = 0.0f;
    float v3024 = 0.0f;
    float v3025 = 0.0f;
    uint v3026 = 0u;
    uint v3035 = 0u;
    float v3036 = 0.0f;
    float v3037 = 0.0f;
    float v3038 = 0.0f;
    float v3039 = 0.0f;
    float v3040 = 0.0f;
    float v3041 = 0.0f;
    uint v3042 = 0u;
    uint v3043 = 0u;
    uint v3044 = 0u;
    uint v3045 = 0u;
    uint v3046 = 0u;
    uint v3047 = 0u;
    float v3048 = 0.0f;
    float v3049 = 0.0f;
    float v3050 = 0.0f;
    float v3051 = 0.0f;
    float v3052 = 0.0f;
    float v3053 = 0.0f;
    float v3054 = 0.0f;
    float v3055 = 0.0f;
    float v3056 = 0.0f;
    float v3057 = 0.0f;
    uint v3058 = 0u;
    uint v3344 = 0u;
    uint v3345 = 0u;
    uint v3346 = 0u;
    float v3539 = 0.0f;
    float v3785 = 0.0f;
    float v3786 = 0.0f;
    float v3787 = 0.0f;
    uint v3788 = 0u;
    uint v3789 = 0u;
    uint v3790 = 0u;
    float v3791 = 0.0f;
    float v3792 = 0.0f;
    float v3793 = 0.0f;
    float v3794 = 0.0f;
    float v3795 = 0.0f;
    float v3796 = 0.0f;
    float v3797 = 0.0f;
    float v3798 = 0.0f;
    float v3799 = 0.0f;
    float v3800 = 0.0f;
    float v3801 = 0.0f;
    float v3802 = 0.0f;
    float v3803 = 0.0f;
    float v3804 = 0.0f;
    float v3805 = 0.0f;
    float v3837 = 0.0f;
    float v3838 = 0.0f;
    float v3839 = 0.0f;
    float v3840 = 0.0f;
    float v3841 = 0.0f;
    float v3842 = 0.0f;
    uint v3843 = 0u;
    uint v3844 = 0u;
    uint v3845 = 0u;
    uint v3846 = 0u;
    uint v3847 = 0u;
    uint v3848 = 0u;
    float v3849 = 0.0f;
    float v3850 = 0.0f;
    float v3851 = 0.0f;
    float v3852 = 0.0f;
    float v3853 = 0.0f;
    float v3854 = 0.0f;
    float v3855 = 0.0f;
    float v3856 = 0.0f;
    float v3857 = 0.0f;
    float v3858 = 0.0f;
    float v3868 = 0.0f;
    float v3869 = 0.0f;
    float v3870 = 0.0f;
    float v3871 = 0.0f;
    float v3872 = 0.0f;
    float v3873 = 0.0f;
    uint v3874 = 0u;
    uint v3875 = 0u;
    uint v3876 = 0u;
    uint v3877 = 0u;
    uint v3878 = 0u;
    uint v3879 = 0u;
    float v3880 = 0.0f;
    float v3881 = 0.0f;
    float v3882 = 0.0f;
    float v3883 = 0.0f;
    float v3884 = 0.0f;
    float v3885 = 0.0f;
    float v3886 = 0.0f;
    float v3887 = 0.0f;
    float v3888 = 0.0f;
    float v3889 = 0.0f;
    float v4189 = 0.0f;
    float v4190 = 0.0f;
    float v4191 = 0.0f;
    uint v4192 = 0u;
    uint v4193 = 0u;
    uint v4194 = 0u;
    float v4310 = 0.0f;
    float v4311 = 0.0f;
    float v4312 = 0.0f;
    uint v4313 = 0u;
    float v4617 = 0.0f;
    uint v4632 = 0u;
    float v4670 = 0.0f;
    float v4711 = 0.0f;
    float v4752 = 0.0f;
    float v4879 = 0.0f;
    uint v4894 = 0u;
    float v4932 = 0.0f;
    float v4973 = 0.0f;
    float v5014 = 0.0f;
    float v5072 = 0.0f;
    uint v5087 = 0u;
    float v5125 = 0.0f;
    float v5166 = 0.0f;
    float v5240 = 0.0f;
    float v5241 = 0.0f;
    float v5242 = 0.0f;
    uint v5266 = 0u;
    float v5267 = 0.0f;
    float v5268 = 0.0f;
    float v5294 = 0.0f;
    float v5295 = 0.0f;
    float v5296 = 0.0f;
    float v5297 = 0.0f;
    float v5298 = 0.0f;
    float v5303 = 0.0f;
    float v5304 = 0.0f;
    float v5305 = 0.0f;
    float v5306 = 0.0f;
    float v5307 = 0.0f;
    float v5308 = 0.0f;
    uint v5313 = 0u;
    float v5314 = 0.0f;
    float v5315 = 0.0f;
    float v5380 = 0.0f;
    uint v5395 = 0u;
    float v5433 = 0.0f;
    float v5474 = 0.0f;
    float v5511 = 0.0f;
    float v5512 = 0.0f;
    float v5518 = 0.0f;
    float v5519 = 0.0f;
    float v5520 = 0.0f;
    float v5539 = 0.0f;
    float v5540 = 0.0f;
    float v5541 = 0.0f;
    float v5542 = 0.0f;
    float v5543 = 0.0f;
    float v5544 = 0.0f;
    float v5545 = 0.0f;
    float v5547 = 0.0f;
    float v5548 = 0.0f;
    float v5549 = 0.0f;
    float v5550 = 0.0f;
    float v5551 = 0.0f;
    float v5552 = 0.0f;
    float v5553 = 0.0f;
    float v5554 = 0.0f;
    float v5555 = 0.0f;
    float v5556 = 0.0f;
    float v5557 = 0.0f;
    float v5558 = 0.0f;
    float v5624 = 0.0f;
    float v5625 = 0.0f;
    float v5626 = 0.0f;
    float v5659 = 0.0f;
    float v5660 = 0.0f;
    float v5661 = 0.0f;
    float v5663 = 0.0f;
    float v5664 = 0.0f;
    float v5665 = 0.0f;
    float v5668 = 0.0f;
    float v5669 = 0.0f;
    float v5670 = 0.0f;
    float v5671 = 0.0f;
    float v5672 = 0.0f;
    float v5673 = 0.0f;
    float v5676 = 0.0f;
    float v5677 = 0.0f;
    float v5678 = 0.0f;
    float v5679 = 0.0f;
    float v5680 = 0.0f;
    float v5681 = 0.0f;
    float v6151 = 0.0f;
    float v6152 = 0.0f;
    float v6153 = 0.0f;
    float v6230 = 0.0f;
    float v6231 = 0.0f;
    float v6232 = 0.0f;
    float v6310 = 0.0f;
    float v6311 = 0.0f;
    float v6312 = 0.0f;
    uint v6552 = 0u;
    uint v6553 = 0u;
    float v6554 = 0.0f;
    float v6555 = 0.0f;
    float v6556 = 0.0f;
    float v6557 = 0.0f;
    uint v6840 = 0u;
    uint v6988 = 0u;
    uint v7136 = 0u;
    uint v7282 = 0u;
    float v7309 = 0.0f;
    float v7310 = 0.0f;
    float v7311 = 0.0f;
    float v7361 = 0.0f;
    float v7362 = 0.0f;
    float v7363 = 0.0f;
    float v7560 = 0.0f;
    float v7561 = 0.0f;
    float v7562 = 0.0f;
    float v7730 = 0.0f;
    uint v7992 = 0u;
    float v7993 = 0.0f;
    float v7994 = 0.0f;
    float v7995 = 0.0f;
    float v7996 = 0.0f;
    float v7997 = 0.0f;
    float v7998 = 0.0f;
    float v8344 = 0.0f;
    float v8345 = 0.0f;
    uint v8402 = 0u;
    uint v8403 = 0u;
    uint v8463 = 0u;
    float v8464 = 0.0f;
    float v8465 = 0.0f;
    float v8466 = 0.0f;
    float v8467 = 0.0f;
    float v8468 = 0.0f;
    float v8469 = 0.0f;
    float v8470 = 0.0f;
    float v8471 = 0.0f;
    float v8472 = 0.0f;
    uint v8473 = 0u;
    uint v8474 = 0u;
    float v8475 = 0.0f;
    float v8476 = 0.0f;
    float v8477 = 0.0f;
    float v8478 = 0.0f;
    float v8479 = 0.0f;
    float v8480 = 0.0f;
    float v8481 = 0.0f;
    float v8482 = 0.0f;
    float v8483 = 0.0f;
    float v8484 = 0.0f;
    uint v8485 = 0u;
    uint v8486 = 0u;
    float v8487 = 0.0f;
    uint v8543 = 0u;
    uint v8544 = 0u;
    uint v8802 = 0u;
    uint v8803 = 0u;
    float v8804 = 0.0f;
    float v8805 = 0.0f;
    float v8806 = 0.0f;
    float v8807 = 0.0f;
    float v8808 = 0.0f;
    uint v8809 = 0u;
    uint v8810 = 0u;
    uint v8863 = 0u;
    uint v8864 = 0u;
    uint v8865 = 0u;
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
    float v719 = 0.0f;
    float v720 = 0.0f;
    uint v715 = 0u;
    uint v718 = 0u;
    bool v723 = false;
    bool v613 = false;
    float v628 = 0.0f;
    float v633 = 0.0f;
    uint v635 = 0u;
    uint v293 = 0u;
    uint v303 = 0u;
    uint v47 = 0u;
    uint v233 = 0u;
    uint v232 = 0u;
    uint v889 = 0u;
    float v855 = 0.0f;
    float v493 = 0.0f;
    bool v592 = false;
    uint v857 = 0u;
    uint v858 = 0u;
    uint v658 = 0u;
    uint v659 = 0u;
    bool v929 = false;
    bool v921 = false;
    uint v814 = 0u;
    uint v815 = 0u;
    float v108 = 0.0f;
    float v665 = 0.0f;
    float v897 = 0.0f;
    float v596 = 0.0f;
    float v639 = 0.0f;
    float v598 = 0.0f;
    float v573 = 0.0f;
    float v557 = 0.0f;
    float v550 = 0.0f;
    float v562 = 0.0f;
    float v566 = 0.0f;
    float v1325 = 0.0f;
    float v1310 = 0.0f;
    float v1313 = 0.0f;
    float v1315 = 0.0f;
    float v837 = 0.0f;
    float v1304 = 0.0f;
    float v951 = 0.0f;
    bool v1020 = false;
    float v949 = 0.0f;
    float v953 = 0.0f;
    float v1121 = 0.0f;
    float v1238 = 0.0f;
    float v1323 = 0.0f;
    float v1001 = 0.0f;
    float v1333 = 0.0f;
    float v1306 = 0.0f;
    float v1305 = 0.0f;
    float v518 = 0.0f;
    float v516 = 0.0f;
    float v520 = 0.0f;
    float v1307 = 0.0f;
    float v1739 = 0.0f;
    float v1740 = 0.0f;
    float v1741 = 0.0f;
    float v1742 = 0.0f;
    float v1765 = 0.0f;
    float v958 = 0.0f;
    float v960 = 0.0f;
    float v962 = 0.0f;
    float v1784 = 0.0f;
    float v1788 = 0.0f;
    float v1776 = 0.0f;
    float v1780 = 0.0f;
    float v1790 = 0.0f;
    bool v1744 = false;
    bool v1743 = false;
    bool v1745 = false;
    bool v1746 = false;
    bool v1791 = false;
    float4 v44 = float4(0.0f, 0.0f, 0.0f, 0.0f);
    float v832 = 0.0f;
    float v1767 = 0.0f;
    float v1892 = 0.0f;
    float v1869 = 0.0f;
    float v1868 = 0.0f;
    float v1867 = 0.0f;
    uint v1908 = 0u;
    float v1917 = 0.0f;
    float v1914 = 0.0f;
    float v1918 = 0.0f;
    float v1915 = 0.0f;
    float v1942 = 0.0f;
    float v1941 = 0.0f;
    float v1945 = 0.0f;
    float v1943 = 0.0f;
    float v1944 = 0.0f;
    float v1946 = 0.0f;
    float v1674 = 0.0f;
    float v1678 = 0.0f;
    float v1682 = 0.0f;
    float v1701 = 0.0f;
    uint v147 = 0u;
    uint v137 = 0u;
    float v2703 = 0.0f;
    float v1285 = 0.0f;
    float v2830 = 0.0f;
    float v1081 = 0.0f;
    float v1239 = 0.0f;
    float v1631 = 0.0f;
    float v1714 = 0.0f;
    float v2939 = 0.0f;
    uint v2994 = 0u;
    uint v2979 = 0u;
    uint v2989 = 0u;
    uint v3027 = 0u;
    float v2933 = 0.0f;
    float v2932 = 0.0f;
    float v2940 = 0.0f;
    uint v3332 = 0u;
    uint v3315 = 0u;
    uint v3324 = 0u;
    float v3314 = 0.0f;
    float v3323 = 0.0f;
    float v3331 = 0.0f;
    uint v3071 = 0u;
    uint v3059 = 0u;
    float v3184 = 0.0f;
    float v3212 = 0.0f;
    uint v3126 = 0u;
    float v3240 = 0.0f;
    uint v3065 = 0u;
    uint v3158 = 0u;
    uint v3142 = 0u;
    uint v3435 = 0u;
    float v3434 = 0.0f;
    float v3414 = 0.0f;
    float v3406 = 0.0f;
    float v3085 = 0.0f;
    float v3087 = 0.0f;
    float v3089 = 0.0f;
    float v3093 = 0.0f;
    float v3095 = 0.0f;
    float v3097 = 0.0f;
    uint v3134 = 0u;
    uint v3150 = 0u;
    float v3547 = 0.0f;
    float v3553 = 0.0f;
    float v3558 = 0.0f;
    float v3563 = 0.0f;
    float v3567 = 0.0f;
    float v3571 = 0.0f;
    float v3629 = 0.0f;
    float v3636 = 0.0f;
    float v3643 = 0.0f;
    float v3647 = 0.0f;
    float v3667 = 0.0f;
    float v3663 = 0.0f;
    float v3671 = 0.0f;
    float v3586 = 0.0f;
    float v3632 = 0.0f;
    float v3639 = 0.0f;
    uint v2999 = 0u;
    float v2945 = 0.0f;
    float v2947 = 0.0f;
    float v3913 = 0.0f;
    float v3918 = 0.0f;
    uint v2951 = 0u;
    float v2957 = 0.0f;
    float v3908 = 0.0f;
    float v2952 = 0.0f;
    float v2959 = 0.0f;
    float v2961 = 0.0f;
    float v3935 = 0.0f;
    float v4263 = 0.0f;
    float v4264 = 0.0f;
    uint v4274 = 0u;
    uint v4275 = 0u;
    float v4265 = 0.0f;
    uint v4207 = 0u;
    uint v4208 = 0u;
    float v3903 = 0.0f;
    float v987 = 0.0f;
    float v1297 = 0.0f;
    float v937 = 0.0f;
    bool v1021 = false;
    float v941 = 0.0f;
    float v945 = 0.0f;
    float v1003 = 0.0f;
    float v4582 = 0.0f;
    float v4593 = 0.0f;
    float v4445 = 0.0f;
    float v4512 = 0.0f;
    float v4574 = 0.0f;
    float v4548 = 0.0f;
    float v4514 = 0.0f;
    float v4575 = 0.0f;
    float v4550 = 0.0f;
    float v4516 = 0.0f;
    float v4576 = 0.0f;
    float v4552 = 0.0f;
    bool v4440 = false;
    float v4635 = 0.0f;
    float v4646 = 0.0f;
    float v4521 = 0.0f;
    float v4557 = 0.0f;
    float v4523 = 0.0f;
    float v4559 = 0.0f;
    float v4525 = 0.0f;
    float v4561 = 0.0f;
    float v4676 = 0.0f;
    float v4687 = 0.0f;
    uint v4673 = 0u;
    float v4532 = 0.0f;
    float v4568 = 0.0f;
    float v4530 = 0.0f;
    float v4566 = 0.0f;
    float v4534 = 0.0f;
    float v4570 = 0.0f;
    float v4717 = 0.0f;
    float v4728 = 0.0f;
    uint v4714 = 0u;
    float v4634 = 0.0f;
    float v4581 = 0.0f;
    float v4633 = 0.0f;
    float v4580 = 0.0f;
    float v4675 = 0.0f;
    float v4674 = 0.0f;
    float v4715 = 0.0f;
    float v4716 = 0.0f;
    float v4579 = 0.0f;
    float v1296 = 0.0f;
    float v4450 = 0.0f;
    float v4452 = 0.0f;
    float v4454 = 0.0f;
    float v4459 = 0.0f;
    float v4461 = 0.0f;
    float v4463 = 0.0f;
    float v4468 = 0.0f;
    float v4470 = 0.0f;
    float v4472 = 0.0f;
    float v4503 = 0.0f;
    float v4539 = 0.0f;
    float v4505 = 0.0f;
    float v4541 = 0.0f;
    float v4507 = 0.0f;
    float v4543 = 0.0f;
    float v4844 = 0.0f;
    float v4855 = 0.0f;
    float v4832 = 0.0f;
    float v4833 = 0.0f;
    float v4838 = 0.0f;
    float v4897 = 0.0f;
    float v4908 = 0.0f;
    float v4938 = 0.0f;
    float v4949 = 0.0f;
    uint v4935 = 0u;
    float v4979 = 0.0f;
    float v4990 = 0.0f;
    uint v4976 = 0u;
    float v4896 = 0.0f;
    float v4840 = 0.0f;
    float v4895 = 0.0f;
    float v4839 = 0.0f;
    float v4937 = 0.0f;
    float v4936 = 0.0f;
    float v4978 = 0.0f;
    float v4977 = 0.0f;
    float v4841 = 0.0f;
    float v4842 = 0.0f;
    float v4843 = 0.0f;
    float v5033 = 0.0f;
    float v5045 = 0.0f;
    float v5090 = 0.0f;
    float v5101 = 0.0f;
    float v5131 = 0.0f;
    float v5142 = 0.0f;
    uint v5128 = 0u;
    float v5032 = 0.0f;
    float v5089 = 0.0f;
    float v5030 = 0.0f;
    float v5088 = 0.0f;
    float v5029 = 0.0f;
    float v5130 = 0.0f;
    float v5129 = 0.0f;
    bool v5016 = false;
    bool v5017 = false;
    bool v5018 = false;
    float v4769 = 0.0f;
    float v4772 = 0.0f;
    float v4767 = 0.0f;
    float v5034 = 0.0f;
    float v5049 = 0.0f;
    uint v5015 = 0u;
    uint v5171 = 0u;
    bool v5244 = false;
    float v5243 = 0.0f;
    float v5188 = 0.0f;
    float v5031 = 0.0f;
    float v5190 = 0.0f;
    float v5189 = 0.0f;
    uint v5253 = 0u;
    float v5193 = 0.0f;
    bool v5260 = false;
    float v4780 = 0.0f;
    float v4828 = 0.0f;
    float v4829 = 0.0f;
    float v4831 = 0.0f;
    float v5345 = 0.0f;
    float v5356 = 0.0f;
    float v5340 = 0.0f;
    float v5341 = 0.0f;
    float v5342 = 0.0f;
    float v5398 = 0.0f;
    float v5409 = 0.0f;
    float v5439 = 0.0f;
    float v5450 = 0.0f;
    uint v5436 = 0u;
    float v5397 = 0.0f;
    float v5344 = 0.0f;
    float v5396 = 0.0f;
    float v5343 = 0.0f;
    float v5438 = 0.0f;
    float v5437 = 0.0f;
    bool v4773 = false;
    bool v4754 = false;
    bool v4755 = false;
    bool v4756 = false;
    float v5587 = 0.0f;
    float v4364 = 0.0f;
    float v989 = 0.0f;
    uint v544 = 0u;
    uint v534 = 0u;
    bool v4362 = false;
    uint v5726 = 0u;
    uint v5716 = 0u;
    float v6034 = 0.0f;
    float v5980 = 0.0f;
    float v5964 = 0.0f;
    float v5973 = 0.0f;
    float v1624 = 0.0f;
    float v5732 = 0.0f;
    float v3898 = 0.0f;
    float v1072 = 0.0f;
    float v3923 = 0.0f;
    float v3928 = 0.0f;
    uint v1104 = 0u;
    float v1217 = 0.0f;
    float v3933 = 0.0f;
    float v1245 = 0.0f;
    float v1249 = 0.0f;
    float v1253 = 0.0f;
    float v6036 = 0.0f;
    float v4371 = 0.0f;
    float v5689 = 0.0f;
    float v1213 = 0.0f;
    bool v6162 = false;
    float v6018 = 0.0f;
    bool v6048 = false;
    float v6029 = 0.0f;
    bool v6044 = false;
    float v6285 = 0.0f;
    float v5990 = 0.0f;
    float v6035 = 0.0f;
    float v5974 = 0.0f;
    bool v6000 = false;
    float v5918 = 0.0f;
    bool v6011 = false;
    float v5919 = 0.0f;
    bool v6005 = false;
    float v6037 = 0.0f;
    float v6023 = 0.0f;
    bool v6040 = false;
    float v5819 = 0.0f;
    float v5826 = 0.0f;
    float v5833 = 0.0f;
    bool v6154 = false;
    uint v6518 = 0u;
    float v6527 = 0.0f;
    float v6525 = 0.0f;
    float v6529 = 0.0f;
    bool v1330 = false;
    float v6572 = 0.0f;
    float v6571 = 0.0f;
    float v6587 = 0.0f;
    float v6576 = 0.0f;
    float v6613 = 0.0f;
    float v6614 = 0.0f;
    float v6615 = 0.0f;
    float v6616 = 0.0f;
    float v6696 = 0.0f;
    float v6693 = 0.0f;
    float v6680 = 0.0f;
    float v6695 = 0.0f;
    float v6694 = 0.0f;
    float v6534 = 0.0f;
    float v6684 = 0.0f;
    float v6539 = 0.0f;
    float v6688 = 0.0f;
    float v6544 = 0.0f;
    float v6692 = 0.0f;
    float v6549 = 0.0f;
    float v6570 = 0.0f;
    float v4357 = 0.0f;
    float v4370 = 0.0f;
    float v6448 = 0.0f;
    bool v6465 = false;
    float v6458 = 0.0f;
    bool v6475 = false;
    float v6463 = 0.0f;
    bool v6479 = false;
    float v5866 = 0.0f;
    float v6050 = 0.0f;
    float v6046 = 0.0f;
    float v6042 = 0.0f;
    float v1218 = 0.0f;
    float v6365 = 0.0f;
    float v6380 = 0.0f;
    float v6384 = 0.0f;
    bool v5683 = false;
    float v6256 = 0.0f;
    float v7607 = 0.0f;
    float v7605 = 0.0f;
    float v7611 = 0.0f;
    float v7609 = 0.0f;
    float v7703 = 0.0f;
    bool v4356 = false;
    float v6177 = 0.0f;
    float v6481 = 0.0f;
    float v7699 = 0.0f;
    float v7707 = 0.0f;
    float v6173 = 0.0f;
    float v6468 = 0.0f;
    float v1709 = 0.0f;
    bool v6350 = false;
    float v6421 = 0.0f;
    float v6169 = 0.0f;
    float v6477 = 0.0f;
    float v6394 = 0.0f;
    float v6473 = 0.0f;
    float v1705 = 0.0f;
    bool v6342 = false;
    float v1686 = 0.0f;
    bool v6403 = false;
    float v6182 = 0.0f;
    float v6186 = 0.0f;
    float v6190 = 0.0f;
    float v6233 = 0.0f;
    float v6234 = 0.0f;
    float v6235 = 0.0f;
    float v7886 = 0.0f;
    float v7907 = 0.0f;
    float v7909 = 0.0f;
    float v7908 = 0.0f;
    float v7888 = 0.0f;
    float v7889 = 0.0f;
    float v7890 = 0.0f;
    float v927 = 0.0f;
    float v7873 = 0.0f;
    float v1012 = 0.0f;
    float v1010 = 0.0f;
    float v8119 = 0.0f;
    float v1008 = 0.0f;
    float v8073 = 0.0f;
    float v8125 = 0.0f;
    float v8111 = 0.0f;
    bool v408 = false;
    bool v8115 = false;
    uint v261 = 0u;
    uint v262 = 0u;
    float v8068 = 0.0f;
    float v8105 = 0.0f;
    float v8088 = 0.0f;
    uint v8398 = 0u;
    float v925 = 0.0f;
    float v7905 = 0.0f;
    float v872 = 0.0f;
    float v8510 = 0.0f;
    bool v8513 = false;
    float v8508 = 0.0f;
    float v8520 = 0.0f;
    bool v8523 = false;
    uint v8541 = 0u;
    float v8655 = 0.0f;
    float v8629 = 0.0f;
    float v8641 = 0.0f;
    float v8635 = 0.0f;
    float v575 = 0.0f;
    uint v8648 = 0u;
    uint v8624 = 0u;
    uint v8654 = 0u;
    float v920 = 0.0f;
    float v8829 = 0.0f;
    uint v509 = 0u;
    uint v510 = 0u;
    uint v8815 = 0u;
    uint v8818 = 0u;
    uint v8817 = 0u;
    float v8816 = 0.0f;
    float v8826 = 0.0f;
    float v8827 = 0.0f;
    float v571 = 0.0f;
    uint v8036 = 0u;
    uint v8444 = 0u;
    uint v8450 = 0u;
    uint v7874 = 0u;
    float v8128 = 0.0f;
    float v8134 = 0.0f;
    float v8132 = 0.0f;
    float v8127 = 0.0f;
    float v8130 = 0.0f;
    float v8137 = 0.0f;
    uint v8136 = 0u;
    uint v8074 = 0u;
    uint v8126 = 0u;
    uint v8112 = 0u;
    uint v8347 = 0u;
    float v2831 = 0.0f;
    float v2824 = 0.0f;
    float v1669 = 0.0f;
    float v1664 = 0.0f;
    float v1659 = 0.0f;
    float v2941 = 0.0f;
    float v2969 = 0.0f;
    float v2930 = 0.0f;
    uint v2998 = 0u;
    uint v3859 = 0u;
    uint v3031 = 0u;
    float v3826 = 0.0f;
    float v3827 = 0.0f;
    float v3825 = 0.0f;
    uint v3808 = 0u;
    uint v3811 = 0u;
    uint v3816 = 0u;
    float v3824 = 0.0f;
    float v3822 = 0.0f;
    float v3821 = 0.0f;
    float v3817 = 0.0f;
    float v3818 = 0.0f;
    float v3819 = 0.0f;
    float v3829 = 0.0f;
    float v3828 = 0.0f;
    float v3823 = 0.0f;
    uint v3347 = 0u;
    float v5259 = 0.0f;
    float v5281 = 0.0f;
    float v5287 = 0.0f;
    float v4830 = 0.0f;
    float v5283 = 0.0f;
    float v5282 = 0.0f;
    float v5272 = 0.0f;
    float v5504 = 0.0f;
    float v5478 = 0.0f;
    float v5503 = 0.0f;
    float v4764 = 0.0f;
    float v4766 = 0.0f;
    float v5978 = 0.0f;
    float v5984 = 0.0f;
    float v5997 = 0.0f;
    uint v7353 = 0u;
    float v7347 = 0.0f;
    float v7341 = 0.0f;
    float v7336 = 0.0f;
    uint v8397 = 0u;
    uint v8426 = 0u;
    uint v8527 = 0u;
    uint v8569 = 0u;
    uint v8636 = 0u;
    uint v8642 = 0u;
    uint v8630 = 0u;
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
    uint v26 = asuint(v24);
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
    float v40 = v37.y;
    uint v42 = (v31 + 2400u);
    uint v43 = min(v42, 2147483584u);
    v44 = asfloat(h_ByteAddressBuffer(v32).Load4(v43));
    float v45 = v44.w;
    v47 = asuint(v45);
    uint v48 = (v31 + 2416u);
    uint v49 = min(v48, 2147483584u);
    float4 v50 = asfloat(h_ByteAddressBuffer(v32).Load4(v49));
    float v51 = v50.x;
    uint v53 = asuint(v51);
    float v54 = v50.y;
    uint v56 = asuint(v54);
    uint v57 = (v15 + 64u);
    uint v58 = (v57 >> 5u);
    uint v59 = (v58 << 2u);
    uint v60 = v59;
    float4 v61 = float4(asfloat(sr252.Load(v60)), 0.0f, 0.0f, 0.0f);
    float v62 = v61.x;
    uint v64 = asuint(v62);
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
    uint v80 = asuint(v78);
    v81 = (v66 ? v68 : v80);
    uint _t2 = 32u;
    uint _t1 = _t2 + v81;
    float4 _cl1 = asfloat(h_ByteAddressBuffer(v69).Load4(min((_t1 < v81) ? _t2 : _t1, 2147483584u)));
    float v87 = _cl1.z;
    float v94 = _cl1.w;
    uint v99 = (v81 + 48u);
    float2 _cl2 = asfloat(h_ByteAddressBuffer(v69).Load2(v99));
    float v101 = _cl2.x;
    v108 = _cl2.y;
    uint v114 = (v81 + 68u);
    float2 _cl3 = asfloat(h_ByteAddressBuffer(v69).Load2(v114));
    float v116 = _cl3.x;
    float v123 = _cl3.y;
    uint v125 = (v16 + 288u);
    uint v126 = (v125 >> 5u);
    uint v127 = (v126 << 2u);
    uint v128 = v127;
    float4 v129 = float4(asfloat(sr252.Load(v128)), 0.0f, 0.0f, 0.0f);
    float v130 = v129.x;
    uint v132 = asuint(v130);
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
    uint v146 = asuint(v144);
    v147 = (v134 ? v136 : v146);
    uint v151 = (v147 + 900u);
    float2 _cl4 = asfloat(h_ByteAddressBuffer(v137).Load2(v151));
    float v153 = _cl4.x;
    uint v155 = asuint(v153);
    float v161 = _cl4.y;
    uint v163 = asuint(v161);
    uint v167 = (v81 + 16u);
    float4 _cl0 = asfloat(h_ByteAddressBuffer(v69).Load4(v167));
    float v169 = _cl0.x;
    float v176 = _cl0.y;
    float v183 = _cl0.z;
    float v190 = _cl0.w;
    float v197 = _cl1.x;
    float v204 = _cl1.y;
    uint v206 = (v53 * v56);
    uint v207 = (v206 * 19u);
    uint v208 = (v155 + 4294967295u);
    uint v209 = (v207 + v6);
    uint v210 = (v163 + 4294967295u);
    uint v211 = (v15 + 32u);
    uint v212 = (v211 >> 5u);
    uint v213 = (v212 << 2u);
    uint v214 = v213;
    float4 v215 = float4(asfloat(sr252.Load(v214)), 0.0f, 0.0f, 0.0f);
    float v216 = v215.x;
    uint v218 = asuint(v216);
    uint v219 = min(v218, NULL_SLOT);
    uint v222 = min(v209, 134217727u);
    float4 v223 = h_Buffer_float4(v219).Load(int(v222));
    float v224 = v223.x;
    uint v226 = asuint(v224);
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
    uint v242 = asuint(v240);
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
    v332 = (v40 * v314);
    float v339 = max(v329, v281);
    float v347 = max(v339, v284);
    v349 = (v38 * v331);
    float v350 = (v123 * v332);
    float v351 = (v116 * v349);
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
    uint v366 = asuint(v364);
    uint v367 = min(v366, NULL_SLOT);
    uint4 v370 = h_Texture2D_uint4(v367).Load(int3(int(v357), int(v358), int(0u)));
    uint v371 = v370.x;
    float v378 = max(v347, v298);
    float v386 = max(v378, v295);
    float v388 = mad(v332, -2.0f, 1.0f);
    float v395 = max(v386, v301);
    float v403 = max(v395, v306);
    float v404 = mad(v388, v176, v183);
    float v405 = mad(v388, v197, v204);
    float v406 = mad(v388, v94, v101);
    uint v407 = (1u << v356);
    v408 = (v248 == v403);
    v409 = mad(v169, v353, v404);
    v410 = mad(v190, v353, v405);
    v411 = mad(v87, v353, v406);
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
        uint v423 = asuint(v421);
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
            float v473 = _cl5.y;
            float v475 = (v473 + 1.0f);
            float v476 = (v475 - v457);
            float v477 = (1.0f / v476);
            float v478 = (v466 * v477);
            bool v479 = (v466 == 0.0f);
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
    uint v504 = asuint(v502);
    uint v505 = (v504 >> 31u);
    bool v506 = (v505 != 0u);
    uint v507 = (v506 ? HEAP_VIEW_SLOT : v504);
    uint v508 = (v504 << 4u);
    v509 = (v506 ? v508 : 0u);
    v510 = min(v507, NULL_SLOT);
    uint v513 = (v509 + 192u);
    uint v514 = min(v513, 2147483584u);
    float4 v515 = asfloat(h_ByteAddressBuffer(v510).Load4(v514));
    v516 = v515.x;
    v518 = v515.y;
    v520 = v515.z;
    uint v522 = (v16 + 256u);
    uint v523 = (v522 >> 5u);
    uint v524 = (v523 << 2u);
    uint v525 = v524;
    float4 v526 = float4(asfloat(sr252.Load(v525)), 0.0f, 0.0f, 0.0f);
    float v527 = v526.x;
    uint v529 = asuint(v527);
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
    uint v543 = asuint(v541);
    v544 = (v531 ? v533 : v543);
    uint v548 = (v544 + 600u);
    float2 _cl6 = asfloat(h_ByteAddressBuffer(v534).Load2(v548));
    v550 = _cl6.x;
    v557 = _cl6.y;
    uint v559 = (v31 + 992u);
    uint v560 = min(v559, 2147483584u);
    float4 v561 = asfloat(h_ByteAddressBuffer(v32).Load4(v560));
    v562 = v561.x;
    float v564 = v561.y;
    v566 = v561.z;
    uint v568 = (v31 + 2320u);
    uint v569 = min(v568, 2147483584u);
    float4 v570 = asfloat(h_ByteAddressBuffer(v32).Load4(v569));
    v571 = v570.y;
    v573 = v570.z;
    v575 = v570.w;
    float v577 = (0.0f - v516);
    uint v578 = asuint(v577);
    float v579 = (asfloat(0x80000000u) - v518);
    float v580 = (v579 - v557);
    float v581 = (asfloat(0x80000000u) - v516);
    float v582 = (v581 - v550);
    float v583 = (asfloat(0x80000000u) - v520);
    float v584 = (v573 + v583);
    float v585 = (v564 + v573);
    uint v586 = WaveReadLaneFirst(v578);
    float v587 = (v580 * v580);
    float v588 = (v582 * v582);
    float v589 = (v584 * v584);
    v592 = (v410 == 0.0f);
    float v594 = (v580 * v410);
    float v595 = (v585 * v585);
    v596 = (0.0f - v518);
    float v597 = (v587 + v588);
    v598 = (0.0f - v520);
    float v599 = mad(v582, v409, v594);
    float v600 = (v589 + v597);
    float v601 = mad(v584, v411, v599);
    float v602 = (v601 * 2.0f);
    float v603 = (v600 - v595);
    float v608 = (v603 * v496);
    float v609 = (asfloat(0x80000000u) - v608);
    float v610 = mad(v602, v602, v609);
    bool v611 = (0.0f > v610);
    bool v612 = (v493 != 0.0f);
    v613 = (v611 ? false : v612);
    float v614 = sqrt(v610);
    float v615 = (v493 + v493);
    float v616 = (v613 ? v615 : -1.0f);
    float v617 = (1.0f / v616);
    float v618 = (v613 ? v617 : v610);
    float v619 = (asfloat(0x80000000u) - v602);
    float v620 = (v613 ? v614 : -1.0f);
    float v621 = (v619 - v620);
    float v622 = (v613 ? v621 : v580);
    float v623 = (v620 - v602);
    float v624 = (v622 * v618);
    bool v625 = (v622 == 0.0f);
    bool v626 = (v618 == 0.0f);
    bool v627 = (v625 || v626);
    v628 = (v627 ? 0.0f : v624);
    float v629 = (v613 ? v623 : -1.0f);
    float v630 = (v629 * v618);
    bool v631 = (v629 == 0.0f);
    bool v632 = (v631 || v626);
    v633 = (v632 ? 0.0f : v630);
    uint v634 = asuint(v633);
    v635 = (v613 ? v634 : 3212836864u);
    float v638 = (0.00100000005f * v598);
    v639 = asfloat(v586);
    float v642 = (0.00100000005f * v639);
    float v645 = (0.00100000005f * v596);
    uint v646 = (v16 + 3168u);
    uint v647 = (v646 >> 5u);
    uint v648 = (v647 << 2u);
    uint v649 = v648;
    float4 v650 = float4(asfloat(sr252.Load(v649)), 0.0f, 0.0f, 0.0f);
    float v651 = v650.x;
    uint v653 = asuint(v651);
    uint v654 = (v653 >> 31u);
    bool v655 = (v654 != 0u);
    uint v656 = (v655 ? HEAP_VIEW_SLOT : v653);
    uint v657 = (v653 << 4u);
    v658 = (v655 ? v657 : 0u);
    v659 = min(v656, NULL_SLOT);
    uint v662 = (v658 + 32u);
    uint v663 = min(v662, 2147483584u);
    float4 v664 = asfloat(h_ByteAddressBuffer(v659).Load4(v663));
    v665 = v664.x;
    float v667 = v664.y;
    float v669 = v664.z;
    float v671 = v664.w;
    float v673 = (v638 - v671);
    float v674 = (v642 - v667);
    float v675 = (v645 - v669);
    float v676 = (v665 + v673);
    float v677 = (v674 * v674);
    float v678 = (v675 * v675);
    float v682 = (v675 * v410);
    float v683 = (v676 * v676);
    float v684 = (v678 + v677);
    float v685 = (v665 * v665);
    float v686 = mad(v674, v409, v682);
    float v687 = (v683 + v684);
    float v688 = mad(v676, v411, v686);
    float v689 = (v688 * 2.0f);
    float v690 = (v687 - v685);
    float v694 = (v690 * v496);
    float v695 = (asfloat(0x80000000u) - v694);
    float v696 = mad(v689, v689, v695);
    bool v697 = (0.0f > v696);
    bool v698 = (v697 ? false : v612);
    float v699 = sqrt(v696);
    float v700 = (1.0f / v615);
    float v701 = (asfloat(0x80000000u) - v689);
    float v702 = (v701 - v699);
    float v703 = (v699 - v689);
    float v704 = (v703 * v700);
    bool v705 = (v703 == 0.0f);
    bool v706 = (v700 == 0.0f);
    bool v707 = (v705 || v706);
    float v708 = (v707 ? 0.0f : v704);
    float v709 = (v702 * v700);
    bool v710 = (v702 == 0.0f);
    bool v711 = (v710 || v706);
    float v712 = (v711 ? 0.0f : v709);
    float v713 = (1000.0f * v708);
    uint v714 = asuint(v713);
    v715 = (v698 ? v714 : 3296329728u);
    float v716 = (1000.0f * v712);
    uint v717 = asuint(v716);
    v718 = (v698 ? v717 : 3296329728u);
    v719 = (v698 ? v716 : -1000.0f);
    v720 = (v698 ? v713 : -1000.0f);
    bool v721 = (0.0f < v720);
    bool v722 = (!(0.0f < v719));
    v723 = (v721 ? v722 : true);
    if (v723)
    {
        uint _t3 = v715;
        uint _t4 = v718;
        v755 = _t3;
        v756 = _t4;
    }
    else
    {
        uint v728 = (v81 + 56u);
        float4 v729 = float4(asfloat(h_ByteAddressBuffer(v69).Load(v728)), 0.0f, 0.0f, 0.0f);
        float v730 = v729.x;
        bool v732 = (v730 < v248);
        float v739 = min(v248, v719);
        float v747 = min(v739, v720);
        uint v748 = asuint(v747);
        uint v749 = (v732 ? v748 : v715);
        uint v750 = (v732 ? 0u : v718);
        bool v751 = (!(v730 < v248));
        uint v752 = (v751 ? 1u : v750);
        uint _t5 = v749;
        uint _t6 = v752;
        v755 = _t5;
        v756 = _t6;
    }
    uint v757 = (v723 ? 1u : v756);
    bool v758 = (0u != v757);
    float v759 = (v613 ? v628 : -1.0f);
    float v760 = (v613 ? v633 : -1.0f);
    float v769 = max(v759, v760);
    uint v770 = asuint(v769);
    uint v771 = (v758 ? v770 : v755);
    bool v772 = (0.0f < v760);
    bool v773 = (0.0f < v759);
    float v774 = asfloat(v771);
    float v780 = min(v248, v774);
    uint v781 = asuint(v780);
    uint v782 = (v758 ? v781 : v635);
    bool v783 = (v772 && v758);
    bool v784 = (v773 ? v758 : v783);
    uint v785 = (v784 ? v782 : 0u);
    uint v786 = (v758 ? v785 : v755);
    uint v787 = (63u & v293);
    uint v788 = (63u & v303);
    uint v789 = (v16 + 2400u);
    uint v790 = (v789 >> 5u);
    uint v791 = (v790 << 2u);
    uint v792 = v791;
    float4 v793 = float4(asfloat(sr252.Load(v792)), 0.0f, 0.0f, 0.0f);
    float v794 = v793.x;
    uint v796 = asuint(v794);
    uint v797 = min(v796, NULL_SLOT);
    float4 v800 = h_Texture2DArray_float4(v797).Load(int4(int(v788), int(v787), int(0u), int(0u)));
    float v801 = v800.x;
    uint v802 = (v16 + 3200u);
    uint v803 = (v802 >> 5u);
    uint v804 = (v803 << 2u);
    uint v805 = v804;
    float4 v806 = float4(asfloat(sr252.Load(v805)), 0.0f, 0.0f, 0.0f);
    float v807 = v806.x;
    uint v809 = asuint(v807);
    uint v810 = (v809 >> 31u);
    bool v811 = (v810 != 0u);
    uint v812 = (v811 ? HEAP_VIEW_SLOT : v809);
    uint v813 = (v809 << 4u);
    v814 = (v811 ? v813 : 0u);
    v815 = min(v812, NULL_SLOT);
    uint v818 = min(v814, 2147483584u);
    float4 v819 = asfloat(h_ByteAddressBuffer(v815).Load4(v818));
    float v820 = v819.z;
    float v822 = v819.w;
    uint v824 = (v31 + 1200u);
    uint v825 = min(v824, 2147483584u);
    float4 v826 = asfloat(h_ByteAddressBuffer(v32).Load4(v825));
    float v827 = v826.x;
    uint v829 = (v31 + 2048u);
    uint v830 = min(v829, 2147483584u);
    float4 v831 = asfloat(h_ByteAddressBuffer(v32).Load4(v830));
    v832 = v831.y;
    float v834 = v831.z;
    v837 = v831.w;
    float v843 = (v820 * v349);
    float v848 = (v822 * v332);
    float v849 = asfloat(v786);
    v855 = min(v834, v849);
    v857 = uint(v843);
    v858 = uint(v848);
    uint v859 = uint(int(v827));
    uint v860 = (v15 + 192u);
    uint v861 = (v860 >> 5u);
    uint v862 = (v861 << 2u);
    uint v863 = v862;
    float4 v864 = float4(asfloat(sr252.Load(v863)), 0.0f, 0.0f, 0.0f);
    float v865 = v864.x;
    uint v867 = asuint(v865);
    uint v868 = min(v867, NULL_SLOT);
    float4 v871 = h_Texture2D_float4(v868).Load(int3(int(v857), int(v858), int(0u)));
    v872 = v871.x;
    uint v873 = WaveReadLaneFirst(v859);
    uint v874 = uint(int(v873) >> int(31u));
    uint64_t v875 = uint64_t(v873);
    uint64_t v876 = uint64_t(v874);
    uint64_t v877 = (v876 << 32ull);
    uint64_t v878 = (v875 | v877);
    uint64_t v879 = (v878 << 2ull);
    uint v880 = uint(v879);
    uint v881 = (v880 >> 2u);
    bool v882 = (v881 > 74u);
    uint v883 = (v882 ? 74u : v881);
    uint v885 = g_code[v883];
    uint v887 = (v47 & 512u);
    float v888 = float(int(v885));
    v889 = ((v47 >> 9u) & 1u);
    bool v890 = (v887 == 0u);
    float v893 = (0.25f * v888);
    float v894 = (v893 + v801);
    float v895 = frac(v894);
    bool v896 = (v895 >= 1.0f);
    v897 = (v896 ? 0.99999994f : v895);
    if (v890)
    {
        uint _t7 = 4294967295u;
        uint _t8 = v889;
        v918 = _t7;
        v919 = _t8;
    }
    else
    {
        uint v899 = (v15 + 256u);
        uint v900 = (v899 >> 5u);
        uint v901 = (v900 << 2u);
        uint v902 = v901;
        float4 v903 = float4(asfloat(sr252.Load(v902)), 0.0f, 0.0f, 0.0f);
        float v904 = v903.x;
        uint v906 = asuint(v904);
        uint v907 = min(v906, NULL_SLOT);
        float4 v910 = h_Texture2D_float4(v907).Load(int3(int(v233), int(v232), int(0u)));
        float v911 = v910.x;
        uint v912 = asuint(v911);
        bool v913 = (4294967295u != v912);
        uint v914 = (v913 ? 1u : 0u);
        uint v915 = (v889 & v914);
        uint _t9 = v912;
        uint _t10 = v915;
        v918 = _t9;
        v919 = _t10;
    }
    v920 = asfloat(v490);
    v921 = (v920 <= v855);
    uint v922 = (v31 + 1040u);
    uint v923 = min(v922, 2147483584u);
    float4 v924 = asfloat(h_ByteAddressBuffer(v32).Load4(v923));
    v925 = v924.z;
    v927 = v924.w;
    v929 = (v925 < 1.0f);
    bool v930 = (!(v920 <= v855));
    bool v931 = (v929 ? v930 : true);
    uint _t11;
    if (v931) {
        _t11 = 8461u;
    } else {
        _t11 = 932u;
    }
    if (_t11 == 932u)
    {
        float v933 = rsqrt(v493);
        float v934 = (v933 * v410);
        bool v935 = (v933 == 0.0f);
        bool v936 = (v935 || v592);
        v937 = (v936 ? 0.0f : v934);
        float v938 = (v933 * v409);
        bool v939 = (v409 == 0.0f);
        bool v940 = (v935 || v939);
        v941 = (v940 ? 0.0f : v938);
        float v942 = (v933 * v411);
        bool v943 = (v411 == 0.0f);
        bool v944 = (v935 || v943);
        v945 = (v944 ? 0.0f : v942);
        uint v946 = (v31 + 1168u);
        uint v947 = min(v946, 2147483584u);
        float4 v948 = asfloat(h_ByteAddressBuffer(v32).Load4(v947));
        v949 = v948.x;
        v951 = v948.y;
        v953 = v948.z;
        uint v955 = (v31 + 2016u);
        uint v956 = min(v955, 2147483584u);
        float4 v957 = asfloat(h_ByteAddressBuffer(v32).Load4(v956));
        v958 = v957.x;
        v960 = v957.y;
        v962 = v957.z;
        float v964 = v957.w;
        uint v966 = (v16 + 1728u);
        uint v967 = (v966 >> 5u);
        uint v968 = (v967 << 2u);
        uint v969 = v968;
        float4 v970 = float4(asfloat(sr252.Load(v969)), 0.0f, 0.0f, 0.0f);
        float v971 = v970.x;
        uint v973 = asuint(v971);
        uint v974 = min(v973, NULL_SLOT);
        float4 v977 = h_Texture2D_float4(v974).Load(int3(int(v857), int(v858), int(0u)));
        float v978 = v977.y;
        uint v980 = (v31 + 2560u);
        uint v981 = min(v980, 2147483584u);
        float4 v982 = asfloat(h_ByteAddressBuffer(v32).Load4(v981));
        float v983 = v982.x;
        float v985 = v982.y;
        v987 = v982.z;
        v989 = v982.w;
        uint v991 = (v31 + 1136u);
        uint v992 = min(v991, 2147483584u);
        float4 v993 = asfloat(h_ByteAddressBuffer(v32).Load4(v992));
        float v994 = v993.x;
        float v996 = v993.y;
        uint v998 = (v31 + 2848u);
        uint v999 = min(v998, 2147483584u);
        float4 v1000 = asfloat(h_ByteAddressBuffer(v32).Load4(v999));
        v1001 = v1000.x;
        v1003 = v1000.y;
        uint v1005 = (v31 + 2448u);
        uint v1006 = min(v1005, 2147483584u);
        float4 v1007 = asfloat(h_ByteAddressBuffer(v32).Load4(v1006));
        v1008 = v1007.x;
        v1010 = v1007.y;
        v1012 = v1007.z;
        uint v1014 = (v658 + 96u);
        uint v1015 = min(v1014, 2147483584u);
        float4 v1016 = asfloat(h_ByteAddressBuffer(v659).Load4(v1015));
        float v1017 = v1016.w;
        float v1019 = (v951 * v937);
        v1020 = (v951 == 0.0f);
        v1021 = (v937 == 0.0f);
        bool v1022 = (v1020 || v1021);
        float v1023 = (v1022 ? 0.0f : v1019);
        float v1024 = (3.91029f + v964);
        float v1025 = (-1.67154002f + v964);
        float v1026 = (5.52825022f + v964);
        float v1027 = (-0.641583025f + v964);
        float v1028 = mad(v949, v941, v1023);
        float v1029 = (1.0f / v1024);
        float v1030 = (v983 * v983);
        float v1031 = mad(v953, v945, v1028);
        float v1032 = (1.0f / v1025);
        float v1033 = (v1017 * v1017);
        float v1034 = (1.0f - v1030);
        float v1035 = (1.0f + v1030);
        float v1036 = max(v1031, -1.0f);
        float v1037 = min(v1036, 1.0f);
        float v1038 = (3.18372488f * v1029);
        bool v1039 = (v1029 == 0.0f);
        float v1040 = (v1039 ? 0.0f : v1038);
        float v1041 = (1.0f / v1026);
        float v1042 = (2.0f + v1033);
        float v1043 = (1.0f - v1033);
        float v1044 = abs(v1037);
        float v1045 = mad(v1044, -0.0187292993f, 0.0742610022f);
        float v1046 = (1.0f - v1044);
        bool v1047 = (!(v1044 >= 0.0f));
        bool v1048 = (0.0f < v1037);
        float v1049 = (-0.618820965f - v1040);
        float v1050 = mad(v1044, v1045, -0.212114394f);
        float v1051 = sqrt(v1046);
        float v1052 = (-0.142908603f * v1032);
        bool v1053 = (v1032 == 0.0f);
        float v1054 = (v1053 ? 0.0f : v1052);
        bool v1055 = (v929 && v921);
        bool v1056 = (v1048 && v1055);
        float v1057 = (11.964097f * v1041);
        bool v1058 = (v1041 == 0.0f);
        float v1059 = (v1058 ? 0.0f : v1057);
        float v1060 = mad(v1044, v1050, 1.57072878f);
        float v1061 = exp2(v1049);
        float v1062 = (v1037 + v1037);
        float v1065 = (0.119366206f * v1043);
        float v1066 = (5.22961092f - v1059);
        float v1067 = (1.0f + v1033);
        float v1068 = (v1051 * v1060);
        float v1069 = (asfloat(0x80000000u) - v1051);
        float v1070 = mad(v1069, v1060, 3.14159274f);
        float v1071 = exp2(v1054);
        v1072 = (asfloat(0x80000000u) - v1062);
        float v1073 = mad(v983, v1072, v1035);
        float v1074 = mad(v1017, v1072, v1067);
        float v1075 = (v1061 * v1061);
        bool v1076 = (v1047 && v1055);
        float v1077 = (1.0f / v1027);
        uint v1078 = (v814 + 16u);
        uint v1079 = min(v1078, 2147483584u);
        float4 v1080 = asfloat(h_ByteAddressBuffer(v815).Load4(v1079));
        v1081 = v1080.x;
        float v1083 = v1080.y;
        float v1086 = (1.0f + v1075);
        float v1087 = (v1076 ? v1070 : v1068);
        float v1088 = (2.86478901f * v1087);
        bool v1089 = (v1087 == 0.0f);
        float v1090 = (v1089 ? 0.0f : v1088);
        float v1091 = saturate(v1090);
        float v1092 = (v1071 * v1071);
        float v1093 = (1.0f / v1042);
        float v1094 = mad(v1037, v1037, 1.0f);
        float v1095 = mad(v1072, v1061, v1086);
        uint v1096 = (v16 + 1088u);
        uint v1097 = (v1096 >> 5u);
        uint v1098 = (v1097 << 2u);
        uint v1099 = v1098;
        float4 v1100 = float4(asfloat(sr252.Load(v1099)), 0.0f, 0.0f, 0.0f);
        float v1101 = v1100.x;
        uint v1103 = asuint(v1101);
        v1104 = min(v1103, NULL_SLOT);
        float v1109 = (v1056 ? 0.4375f : 0.5625f);
        float4 v1110 = h_Texture2D_float4(v1104).SampleLevel(s0, float2(v1109, v1091), 0.0f);
        float v1111 = v1110.x;
        float v1112 = v1110.y;
        float v1113 = v1110.z;
        float v1114 = (1.0f + v1092);
        float v1115 = (0.864296913f * v1077);
        bool v1116 = (v1077 == 0.0f);
        float v1117 = (v1116 ? 0.0f : v1115);
        float v1118 = log2(v1073);
        v1121 = (0.0596831031f * v1094);
        float v1122 = mad(v1072, v1071, v1114);
        float v1127 = (v1065 * v1093);
        float v1128 = log2(v1095);
        float v1129 = (v1075 + v1075);
        float v1130 = (-0.960673332f - v1117);
        float v1131 = (v1037 * v1037);
        float v1135 = (v1127 * v1094);
        float v1136 = exp2(v1066);
        float v1137 = (1.5f * v1118);
        bool v1138 = (v1118 == 0.0f);
        float v1139 = (v1138 ? 0.0f : v1137);
        float v1140 = (1.0f + v1129);
        float v1141 = (1.0f - v1075);
        bool v1142 = (!(asfloat(0x80000000u) >= v1037));
        float v1143 = log2(v1122);
        float v1144 = (1.5f * v1128);
        bool v1145 = (v1128 == 0.0f);
        float v1146 = (v1145 ? 0.0f : v1144);
        float v1147 = (0.0795774683f * v1141);
        bool v1148 = (v1141 == 0.0f);
        float v1149 = (v1148 ? 0.0f : v1147);
        bool v1150 = (v1142 && v1055);
        float v1151 = exp2(v1130);
        float v1152 = (0.333333343f * v1136);
        bool v1153 = (v1136 == 0.0f);
        float v1154 = (v1153 ? 0.0f : v1152);
        float v1155 = mad(v1131, v1136, 1.0f);
        float v1156 = (v1150 ? v1070 : v1068);
        float v1157 = (-0.52359879f + v1156);
        float v1158 = log2(v1074);
        float v1159 = (v1140 * v1154);
        bool v1160 = (v1140 == 0.0f);
        bool v1161 = (v1154 == 0.0f);
        bool v1162 = (v1160 || v1161);
        float v1163 = (v1162 ? 0.0f : v1159);
        float v1164 = (1.5f * v1143);
        bool v1165 = (v1143 == 0.0f);
        float v1166 = (v1165 ? 0.0f : v1164);
        float v1167 = exp2(v1146);
        float v1168 = (1.0f - v1092);
        float v1169 = (1.0f + v1163);
        float v1170 = exp2(v1139);
        float v1171 = (1.5f * v1158);
        bool v1172 = (v1158 == 0.0f);
        float v1173 = (v1172 ? 0.0f : v1171);
        float v1174 = (0.0795774683f * v1168);
        bool v1175 = (v1168 == 0.0f);
        float v1176 = (v1175 ? 0.0f : v1174);
        float v1177 = exp2(v1166);
        float v1178 = (1.0f / v1170);
        float v1179 = (1.0f / v1167);
        float v1180 = exp2(v1173);
        float v1181 = (v1034 * v1178);
        bool v1182 = (v1034 == 0.0f);
        bool v1183 = (v1178 == 0.0f);
        bool v1184 = (v1182 || v1183);
        float v1185 = (v1184 ? 0.0f : v1181);
        float v1186 = (1.0f / v1177);
        float v1187 = (1.0f / v1169);
        float v1188 = (v1149 * v1179);
        bool v1189 = (v1149 == 0.0f);
        bool v1190 = (v1179 == 0.0f);
        bool v1191 = (v1189 || v1190);
        float v1192 = (v1191 ? 0.0f : v1188);
        float v1193 = (1.0f / v1180);
        float v1194 = (v1192 * v1155);
        bool v1195 = (v1192 == 0.0f);
        bool v1196 = (v1155 == 0.0f);
        bool v1197 = (v1195 || v1196);
        float v1198 = (v1197 ? 0.0f : v1194);
        float v1199 = (v1176 * v1186);
        bool v1200 = (v1176 == 0.0f);
        bool v1201 = (v1186 == 0.0f);
        bool v1202 = (v1200 || v1201);
        float v1203 = (v1202 ? 0.0f : v1199);
        float v1204 = (0.0795774683f * v1185);
        bool v1205 = (v1185 == 0.0f);
        float v1206 = (v1205 ? 0.0f : v1204);
        float v1207 = (asfloat(0x80000000u) - v1203);
        float v1208 = mad(v1198, v1187, v1207);
        float v1209 = (v985 * v1206);
        bool v1210 = (v985 == 0.0f);
        bool v1211 = (v1206 == 0.0f);
        bool v1212 = (v1210 || v1211);
        v1213 = (v1212 ? 0.0f : v1209);
        float v1214 = (1.9098593f * v1157);
        bool v1215 = (v1157 == 0.0f);
        float v1216 = (v1215 ? 0.0f : v1214);
        v1217 = saturate(v1216);
        v1218 = mad(v1151, v1208, v1203);
        float v1232 = max(min(v978, v108), min(max(v978, v108), v1083));
        float v1233 = (v1232 - v1081);
        float v1234 = (v1135 * v1193);
        bool v1235 = (v1135 == 0.0f);
        bool v1236 = (v1193 == 0.0f);
        bool v1237 = (v1235 || v1236);
        v1238 = (v1237 ? 0.0f : v1234);
        v1239 = (1.0f / v1233);
        float v1240 = (v1056 ? v994 : v996);
        v1245 = (v1240 * v1111);
        v1249 = (v1240 * v1112);
        v1253 = (v1240 * v1113);
        uint _t12 = 0u;
        uint _t13 = 0u;
        uint _t14 = 0u;
        uint _t15 = 0u;
        float _t16 = 0.0f;
        float _t17 = 0.0f;
        float _t18 = 0.0f;
        uint _t19 = v490;
        float _t20 = 0.0f;
        float _t21 = 0.0f;
        float _t22 = 0.0f;
        float _t23 = 0.0f;
        float _t24 = 0.0f;
        float _t25 = 0.0f;
        uint _t26 = v490;
        uint _t27 = 0u;
        float _t28 = 0.0f;
        float _t29 = 0.0f;
        float _t30 = 0.0f;
        uint _t31 = 1065353216u;
        uint _t32 = 1065353216u;
        uint _t33 = 1065353216u;
        float _t34 = 0.0f;
        float _t35 = 0.0f;
        float _t36 = 1.0f;
        float _t37 = 1.0f;
        float _t38 = 1.0f;
        float _t39 = v571;
        uint _t40 = 1036831949u;
        uint _t41 = 0u;
        v1255 = _t12;
        v1256 = _t13;
        v1257 = _t14;
        v1258 = _t15;
        v1259 = _t16;
        v1260 = _t17;
        v1261 = _t18;
        v1262 = _t19;
        v1263 = _t20;
        v1264 = _t21;
        v1265 = _t22;
        v1266 = _t23;
        v1267 = _t24;
        v1268 = _t25;
        v1269 = _t26;
        v1270 = _t27;
        v1271 = _t28;
        v1272 = _t29;
        v1273 = _t30;
        v1274 = _t31;
        v1275 = _t32;
        v1276 = _t33;
        v1277 = _t34;
        v1278 = _t35;
        v1279 = _t36;
        v1280 = _t37;
        v1281 = _t38;
        v1282 = _t39;
        v1283 = _t40;
        v1284 = _t41;
        _t11 = 1254u;
    }
    if (_t11 == 1254u)
    {
        uint _t42 = 0u;
        for (;;)
        {
            v1285 = asfloat(v1262);
            float v1286 = (v855 - v1285);
            float v1287 = (0.0500000007f + v665);
            float v1288 = max(0.00999999978f, v1286);
            float v1290 = asfloat(v1283);
            v1296 = min(v1290, v1288);
            v1297 = mad(v1296, v897, v1285);
            v1304 = min(v1297, v855);
            v1305 = mad(v1304, v410, v596);
            v1306 = mad(v1304, v409, v639);
            v1307 = mad(v1304, v411, v598);
            v1310 = (0.00100000005f * v1305);
            v1313 = (0.00100000005f * v1306);
            float v1314 = (v573 + v1307);
            v1315 = mad(0.00100000005f, v1307, v665);
            float v1316 = (v1305 - v557);
            float v1317 = (v1306 - v550);
            float v1318 = (v1316 * v1316);
            float v1319 = mad(v1317, v1317, v1318);
            float v1320 = (v1310 * v1310);
            float v1321 = mad(v1314, v1314, v1319);
            float v1322 = mad(v1313, v1313, v1320);
            v1323 = sqrt(v1321);
            float v1324 = mad(v1315, v1315, v1322);
            v1325 = sqrt(v1324);
            float v1326 = (v1323 - v573);
            float v1327 = (v1326 - v562);
            v1330 = (v566 == 0.0f);
            float v1332 = (v1327 * v566);
            v1333 = saturate(v1332);
            bool v1334 = (v1287 >= v1325);
            if (v1334) {
                _t42 = 1336u;
            } else {
                _t42 = 1335u;
            }
            if (_t42 == 1335u)
            {
                float _t43 = v1315;
                float _t44 = v1313;
                float _t45 = v1310;
                v1386 = _t43;
                v1387 = _t44;
                v1388 = _t45;
                _t42 = 1385u;
            }
            if (_t42 == 1336u)
            {
                float v1337 = (v1325 - v665);
                float v1339 = (1.0f / v1325);
                float v1340 = (v1310 * v1339);
                bool v1341 = (v1310 == 0.0f);
                bool v1342 = (v1339 == 0.0f);
                bool v1343 = (v1341 || v1342);
                float v1344 = (v1343 ? 0.0f : v1340);
                uint v1345 = (v658 + 80u);
                uint v1346 = min(v1345, 2147483584u);
                float4 v1347 = asfloat(h_ByteAddressBuffer(v659).Load4(v1346));
                float v1348 = v1347.x;
                float v1350 = (v1348 - v665);
                float v1362 = max(min(v1337, 0.0500000007f), min(max(v1337, 0.0500000007f), v1350));
                float v1363 = (v1313 * v1339);
                bool v1364 = (v1313 == 0.0f);
                bool v1365 = (v1364 || v1342);
                float v1366 = (v1365 ? 0.0f : v1363);
                float v1367 = (v1315 * v1339);
                bool v1368 = (v1315 == 0.0f);
                bool v1369 = (v1368 || v1342);
                float v1370 = (v1369 ? 0.0f : v1367);
                float v1371 = (v665 + v1362);
                float v1372 = (v1371 * v1366);
                bool v1373 = (v1371 == 0.0f);
                bool v1374 = (v1366 == 0.0f);
                bool v1375 = (v1373 || v1374);
                float v1376 = (v1375 ? 0.0f : v1372);
                float v1377 = (v1371 * v1344);
                bool v1378 = (v1344 == 0.0f);
                bool v1379 = (v1373 || v1378);
                float v1380 = (v1379 ? 0.0f : v1377);
                float v1381 = (v1371 * v1370);
                bool v1382 = (v1370 == 0.0f);
                bool v1383 = (v1373 || v1382);
                float v1384 = (v1383 ? 0.0f : v1381);
                float _t46 = v1384;
                float _t47 = v1376;
                float _t48 = v1380;
                v1386 = _t46;
                v1387 = _t47;
                v1388 = _t48;
                _t42 = 1385u;
            }
            if (_t42 == 1385u)
            {
                float v1393 = (v837 * v1304);
                float v1394 = sqrt(v1393);
                float v1395 = (v951 * v1388);
                bool v1396 = (v1388 == 0.0f);
                bool v1397 = (v1020 || v1396);
                float v1398 = (v1397 ? 0.0f : v1395);
                float v1399 = mad(v949, v1387, v1398);
                uint v1407 = asuint(asfloat(h_t252_17));
                uint v1408 = min(v1407, NULL_SLOT);
                float4 v1413 = h_Texture3D_float4(v1408).SampleLevel(s1, float3(v349, v332, v1394), 0.0f);
                float v1414 = v1413.x;
                float v1415 = v1413.y;
                float v1416 = v1413.z;
                uint v1424 = asuint(asfloat(h_t252_3));
                uint v1425 = min(v1424, NULL_SLOT);
                float4 v1428 = h_Texture3D_float4(v1425).SampleLevel(s1, float3(v349, v332, v1394), 0.0f);
                float v1429 = v1428.x;
                float v1430 = v1428.y;
                float v1431 = v1428.z;
                float v1432 = mad(v953, v1386, v1399);
                uint v1440 = asuint(asfloat(h_t252_15));
                uint v1441 = min(v1440, NULL_SLOT);
                float4 v1444 = h_Texture3D_float4(v1441).SampleLevel(s1, float3(v349, v332, v1394), 0.0f);
                float v1445 = v1444.x;
                float v1446 = v1444.y;
                float v1447 = v1444.z;
                uint v1455 = asuint(asfloat(h_t252_19));
                uint v1456 = min(v1455, NULL_SLOT);
                float4 v1459 = h_Texture3D_float4(v1456).SampleLevel(s1, float3(v349, v332, v1394), 0.0f);
                float v1460 = v1459.x;
                float v1461 = v1459.y;
                float v1462 = v1459.z;
                uint v1470 = asuint(asfloat(h_t252_16));
                uint v1471 = min(v1470, NULL_SLOT);
                float4 v1474 = h_Texture3D_float4(v1471).SampleLevel(s1, float3(v349, v332, v1394), 0.0f);
                float v1475 = v1474.x;
                float v1476 = v1474.y;
                float v1477 = v1474.z;
                float v1478 = (asfloat(0x80000000u) - v1432);
                float v1479 = mad(v1478, v951, v1388);
                float v1480 = mad(v1478, v949, v1387);
                float v1481 = mad(v1478, v953, v1386);
                bool v1482 = (0.0f < v1432);
                float v1483 = (v1479 * v1479);
                float v1484 = mad(v1480, v1480, v1483);
                float v1485 = mad(v1481, v1481, v1484);
                float v1486 = (1.0f - v665);
                uint v1487 = (v658 + 176u);
                uint v1488 = min(v1487, 2147483584u);
                float4 v1489 = asfloat(h_ByteAddressBuffer(v659).Load4(v1488));
                float v1490 = v1489.y;
                float v1492 = v1489.z;
                float v1494 = v1489.w;
                uint v1496 = (v658 + 192u);
                uint v1497 = min(v1496, 2147483584u);
                float4 v1498 = asfloat(h_ByteAddressBuffer(v659).Load4(v1497));
                float v1499 = v1498.x;
                uint v1501 = (v658 + 224u);
                uint v1502 = min(v1501, 2147483584u);
                float4 v1503 = asfloat(h_ByteAddressBuffer(v659).Load4(v1502));
                float v1504 = v1503.x;
                float v1506 = v1503.y;
                float v1508 = v1503.z;
                float v1510 = sqrt(v1485);
                float v1512 = (v1486 + v1510);
                float v1513 = saturate(v1512);
                float v1515 = (v1482 ? 1.0f : 0.0f);
                float v1522 = max(v1515, v1513);
                float v1526 = (v1504 * v1304);
                float v1527 = saturate(v1526);
                float v1528 = (v1492 - v1527);
                float v1533 = (v1494 * v1528);
                float v1538 = (v1414 * v1121);
                float v1542 = (v1415 * v1121);
                float v1546 = (v1416 * v1121);
                float v1547 = (v1429 * v1238);
                bool v1548 = (v1429 == 0.0f);
                bool v1549 = (v1238 == 0.0f);
                bool v1550 = (v1548 || v1549);
                float v1551 = (v1550 ? 0.0f : v1547);
                float v1552 = (v1430 * v1238);
                bool v1553 = (v1430 == 0.0f);
                bool v1554 = (v1553 || v1549);
                float v1555 = (v1554 ? 0.0f : v1552);
                float v1556 = (v1431 * v1238);
                bool v1557 = (v1431 == 0.0f);
                bool v1558 = (v1557 || v1549);
                float v1559 = (v1558 ? 0.0f : v1556);
                bool v1560 = (v1492 > v1527);
                float v1561 = (v1533 + v1527);
                float v1562 = (v1560 ? v1561 : v1533);
                float v1567 = (v1492 * v1527);
                float v1568 = (v1560 ? v1567 : v1527);
                float v1569 = (1.0f / v1562);
                float v1570 = (v1560 ? v1569 : v1533);
                float v1571 = (v1568 * v1570);
                bool v1572 = (v1568 == 0.0f);
                bool v1573 = (v1570 == 0.0f);
                bool v1574 = (v1572 || v1573);
                float v1575 = (v1574 ? 0.0f : v1571);
                float v1576 = (v1560 ? v1575 : v1527);
                bool v1577 = (!(v1492 > v1527));
                float v1578 = (1.00000095f - v1576);
                uint v1579 = asuint(v1578);
                uint v1580 = (v1577 ? v1579 : v1284);
                float v1581 = (1.0f - v1492);
                float v1582 = (-1.0f + v1576);
                float v1583 = (v1577 ? v1582 : v1576);
                float v1584 = asfloat(v1580);
                float v1585 = (v1584 - v1570);
                float v1586 = (v1577 ? v1585 : v1570);
                float v1587 = (v1577 ? v1581 : v1429);
                float v1588 = (v1587 * v1583);
                bool v1589 = (v1587 == 0.0f);
                bool v1590 = (v1583 == 0.0f);
                bool v1591 = (v1589 || v1590);
                float v1592 = (v1591 ? 0.0f : v1588);
                float v1593 = (v1577 ? v1592 : v1576);
                float v1594 = (1.0f / v1586);
                float v1595 = (v1577 ? v1594 : v1570);
                float v1596 = mad(v1593, v1595, 1.0f);
                float v1597 = (v1577 ? v1596 : v1576);
                float v1598 = (v1551 + v1538);
                float v1599 = (v1559 + v1546);
                float v1600 = (v1555 + v1542);
                float v1601 = saturate(v1597);
                float v1602 = (v1490 + -1.0f);
                float v1603 = mad(v1323, v1506, v1508);
                float v1604 = saturate(v1603);
                float v1605 = mad(v1598, v1522, v1475);
                float v1606 = mad(v1600, v1522, v1476);
                float v1607 = mad(v1599, v1522, v1477);
                float v1608 = mad(v1602, v1601, 1.0f);
                bool v1609 = (v1001 > v1333);
                float v1612 = (9.99999975e-05f * v1608);
                float v1613 = v1498.y;
                uint v1615 = (v31 + 2592u);
                uint v1616 = min(v1615, 2147483584u);
                float4 v1617 = asfloat(h_ByteAddressBuffer(v32).Load4(v1616));
                float v1618 = v1617.x;
                float v1620 = v1617.y;
                float v1622 = v1617.z;
                v1624 = v1617.w;
                uint v1626 = (v31 + 1152u);
                uint v1627 = min(v1626, 2147483584u);
                float4 v1628 = asfloat(h_ByteAddressBuffer(v32).Load4(v1627));
                float v1629 = v1628.x;
                v1631 = v1628.y;
                float v1633 = (v1613 - v1499);
                float v1634 = (v1618 * v1605);
                bool v1635 = (v1618 == 0.0f);
                bool v1636 = (v1605 == 0.0f);
                bool v1637 = (v1635 || v1636);
                float v1638 = (v1637 ? 0.0f : v1634);
                float v1639 = (v1620 * v1606);
                bool v1640 = (v1620 == 0.0f);
                bool v1641 = (v1606 == 0.0f);
                bool v1642 = (v1640 || v1641);
                float v1643 = (v1642 ? 0.0f : v1639);
                float v1644 = (v1622 * v1607);
                bool v1645 = (v1622 == 0.0f);
                bool v1646 = (v1607 == 0.0f);
                bool v1647 = (v1645 || v1646);
                float v1648 = (v1647 ? 0.0f : v1644);
                float v1649 = mad(v1633, v1604, v1499);
                float v1654 = (v1612 * v1649);
                bool v1656 = (v1654 == 0.0f);
                v1659 = (v1654 * v1445);
                v1664 = (v1654 * v1446);
                v1669 = (v1654 * v1447);
                v1674 = (v1654 * v1460);
                v1678 = (v1654 * v1461);
                v1682 = (v1654 * v1462);
                float v1683 = (v1648 * v1654);
                bool v1684 = (v1648 == 0.0f);
                bool v1685 = (v1684 || v1656);
                v1686 = (v1685 ? 0.0f : v1683);
                float v1693 = max(v1659, v1664);
                v1701 = max(v1693, v1669);
                float v1702 = (v1638 * v1654);
                bool v1703 = (v1638 == 0.0f);
                bool v1704 = (v1703 || v1656);
                v1705 = (v1704 ? 0.0f : v1702);
                float v1706 = (v1643 * v1654);
                bool v1707 = (v1643 == 0.0f);
                bool v1708 = (v1707 || v1656);
                v1709 = (v1708 ? 0.0f : v1706);
                v1714 = (v1629 * v1701);
                bool v1715 = (!(0.0f < v1333));
                bool v1716 = (v1609 ? v1715 : true);
                if (v1716) {
                    _t42 = 2658u;
                } else {
                    _t42 = 1717u;
                }
            }
            if (_t42 == 1717u)
            {
                uint v1718 = (v31 + 1008u);
                uint v1719 = min(v1718, 2147483584u);
                float4 v1720 = asfloat(h_ByteAddressBuffer(v32).Load4(v1719));
                float v1721 = v1720.x;
                float v1723 = mad(v1721, v1306, 0.5f);
                float v1724 = mad(v1721, v1305, 0.5f);
                uint v1732 = asuint(asfloat(h_t252_25));
                uint v1733 = min(v1732, NULL_SLOT);
                float4 v1738 = h_Texture3D_float4(v1733).SampleLevel(s2, float3(v1723, v1724, v1333), 0.0f);
                v1739 = v1738.x;
                v1740 = v1738.y;
                v1741 = v1738.z;
                v1742 = v1738.w;
                v1743 = (0.0f < v1740);
                v1744 = (0.0f < v1739);
                v1745 = (0.0f < v1741);
                v1746 = (0.0f < v1742);
                bool v1747 = (!(0.0f < v1740));
                bool v1748 = (v1744 ? false : v1747);
                bool v1749 = (v1745 ? false : v1748);
                bool v1750 = (v1746 ? false : v1749);
                if (v1750) {
                    _t42 = 2537u;
                } else {
                    _t42 = 1751u;
                }
            }
            if (_t42 == 1751u)
            {
                float v1752 = (v518 + v1305);
                float v1753 = (v516 + v1306);
                float v1754 = (v520 + v1307);
                float v1755 = (v1752 * v1752);
                float v1756 = mad(v1753, v1753, v1755);
                float v1757 = mad(v1754, v1754, v1756);
                uint v1758 = (v31 + 2624u);
                uint v1759 = min(v1758, 2147483584u);
                float4 v1760 = asfloat(h_ByteAddressBuffer(v32).Load4(v1759));
                float v1761 = v1760.x;
                float v1763 = v1760.y;
                v1765 = v1760.z;
                v1767 = sqrt(v1757);
                float v1770 = (32.0f * v1333);
                float v1771 = saturate(v1770);
                v1776 = (v1771 * v1739);
                v1780 = (v1771 * v1740);
                v1784 = (v1771 * v1741);
                v1788 = (v1771 * v1742);
                float v1789 = mad(v1767, v1761, v1763);
                v1790 = saturate(v1789);
                v1791 = (0.0f < v1790);
                bool v1792 = (!(0.0f < v1790));
                if (v1792) {
                    _t42 = 1857u;
                } else {
                    _t42 = 1793u;
                }
            }
            if (_t42 == 1793u)
            {
                float v1794 = mad(v1765, v1306, v958);
                float v1795 = mad(v1765, v1305, v960);
                float v1796 = mad(v1765, v1307, v962);
                float v1797 = (v1784 + v1788);
                uint v1805 = asuint(asfloat(h_t252_23));
                uint v1806 = min(v1805, NULL_SLOT);
                float4 v1811 = h_Texture3D_float4(v1806).SampleLevel(s3, float3(v1794, v1795, v1796), 0.0f);
                float v1812 = v1811.x;
                float v1813 = v1811.y;
                float v1814 = (v1776 + v1780);
                float v1815 = (v1814 + v1797);
                float v1816 = (1.0f / v1815);
                uint v1817 = (v31 + 2608u);
                uint v1818 = min(v1817, 2147483584u);
                float4 v1819 = asfloat(h_ByteAddressBuffer(v32).Load4(v1818));
                float v1820 = v1819.x;
                float v1822 = v1819.y;
                float v1824 = v1819.z;
                float v1826 = v1819.w;
                float v1832 = (v1822 * v1780);
                float v1833 = mad(v1820, v1776, v1832);
                float v1834 = mad(v1826, v1788, v1833);
                float v1835 = mad(v1824, v1784, v1834);
                float v1836 = (v1835 * v1816);
                bool v1837 = (v1835 == 0.0f);
                bool v1838 = (v1816 == 0.0f);
                bool v1839 = (v1837 || v1838);
                float v1840 = (v1839 ? 0.0f : v1836);
                float v1841 = (v1840 * v1790);
                bool v1842 = (v1840 == 0.0f);
                bool v1843 = (v1790 == 0.0f);
                bool v1844 = (v1842 || v1843);
                float v1845 = (v1844 ? 0.0f : v1841);
                float v1846 = (-0.5f + v1812);
                float v1847 = (-0.5f + v1813);
                float v1848 = (v1846 * v1845);
                bool v1849 = (v1846 == 0.0f);
                bool v1850 = (v1845 == 0.0f);
                bool v1851 = (v1849 || v1850);
                float v1852 = (v1851 ? 0.0f : v1848);
                float v1853 = (v1847 * v1845);
                bool v1854 = (v1847 == 0.0f);
                bool v1855 = (v1854 || v1850);
                float v1856 = (v1855 ? 0.0f : v1853);
                float _t49 = v1856;
                float _t50 = v1852;
                v1859 = _t49;
                v1860 = _t50;
                _t42 = 1858u;
            }
            if (_t42 == 1857u)
            {
                float _t51 = 0.0f;
                float _t52 = 0.0f;
                v1859 = _t51;
                v1860 = _t52;
                _t42 = 1858u;
            }
            if (_t42 == 1858u)
            {
                bool v1861 = (v1744 || v1743);
                bool v1862 = (v1745 || v1861);
                bool v1863 = (v1746 || v1862);
                bool v1864 = (v1791 ? false : v1863);
                float v1865 = (v1864 ? 0.0f : v1859);
                float v1866 = (v1864 ? 0.0f : v1860);
                v1867 = (v1866 + v1307);
                v1868 = (v1865 + v1305);
                v1869 = (v1866 + v1306);
                uint v1870 = (v31 + 1968u);
                uint v1871 = min(v1870, 2147483584u);
                float4 v1872 = asfloat(h_ByteAddressBuffer(v32).Load4(v1871));
                float v1873 = v1872.x;
                float v1875 = v1872.y;
                float v1877 = v1872.z;
                uint v1879 = (v31 + 1984u);
                uint v1880 = min(v1879, 2147483584u);
                float4 v1881 = asfloat(h_ByteAddressBuffer(v32).Load4(v1880));
                float v1882 = v1881.x;
                float v1884 = v1881.y;
                float v1886 = v1881.z;
                float v1888 = v44.x;
                float v1890 = v44.y;
                v1892 = v44.z;
                float v1894 = mad(v1890, v1868, v1884);
                float v1895 = mad(v1890, v1869, v1882);
                float v1896 = mad(v1888, v1869, v1873);
                float v1897 = mad(v1888, v1868, v1875);
                float v1898 = mad(v1888, v1867, v1877);
                float v1899 = mad(v1890, v1867, v1886);
                uint v1907 = asuint(asfloat(h_t252_23));
                v1908 = min(v1907, NULL_SLOT);
                float4 v1913 = h_Texture3D_float4(v1908).SampleLevel(s4, float3(v1895, v1894, v1899), 0.0f);
                v1914 = v1913.x;
                v1915 = v1913.y;
                float4 v1916 = h_Texture3D_float4(v1908).SampleLevel(s4, float3(v1896, v1897, v1898), 0.0f);
                v1917 = v1916.x;
                v1918 = v1916.y;
                float v1919 = abs(v832);
                bool v1920 = (!(v1767 < v1919));
                if (v1920) {
                    _t42 = 1937u;
                } else {
                    _t42 = 1921u;
                }
            }
            if (_t42 == 1921u)
            {
                uint v1922 = (v31 + 2000u);
                uint v1923 = min(v1922, 2147483584u);
                float4 v1924 = asfloat(h_ByteAddressBuffer(v32).Load4(v1923));
                float v1925 = v1924.x;
                float v1927 = v1924.y;
                float v1929 = v1924.z;
                float v1931 = mad(v1892, v1869, v1925);
                float v1932 = mad(v1892, v1868, v1927);
                float v1933 = mad(v1892, v1867, v1929);
                float4 v1934 = h_Texture3D_float4(v1908).SampleLevel(s4, float3(v1931, v1932, v1933), 0.0f);
                float v1935 = v1934.x;
                float v1936 = v1934.y;
                float _t53 = v1935;
                float _t54 = v1936;
                v1939 = _t53;
                v1940 = _t54;
                _t42 = 1938u;
            }
            if (_t42 == 1937u)
            {
                float _t55 = 0.5f;
                float _t56 = 0.5f;
                v1939 = _t55;
                v1940 = _t56;
                _t42 = 1938u;
            }
            if (_t42 == 1938u)
            {
                v1941 = mad(v1917, 2.0f, -1.0f);
                v1942 = mad(v1914, 2.0f, -1.0f);
                v1943 = mad(v1939, 2.0f, -1.0f);
                v1944 = mad(v1918, 2.0f, -1.0f);
                v1945 = mad(v1915, 2.0f, -1.0f);
                v1946 = mad(v1940, 2.0f, -1.0f);
                bool v1947 = (!(0.0f < v1776));
                if (v1947) {
                    _t42 = 2089u;
                } else {
                    _t42 = 1948u;
                }
            }
            if (_t42 == 1948u)
            {
                uint v1949 = (v31 + 2384u);
                uint v1950 = min(v1949, 2147483584u);
                float4 v1951 = asfloat(h_ByteAddressBuffer(v32).Load4(v1950));
                float v1952 = v1951.x;
                float v1954 = v1951.y;
                float v1956 = v1951.z;
                float v1958 = v1951.w;
                uint v1960 = (v31 + 2976u);
                uint v1961 = min(v1960, 2147483584u);
                float4 v1962 = asfloat(h_ByteAddressBuffer(v32).Load4(v1961));
                float v1963 = v1962.x;
                float v1965 = v1962.y;
                float v1967 = v1962.z;
                float v1969 = v1962.w;
                uint v1971 = (v31 + 2992u);
                uint v1972 = min(v1971, 2147483584u);
                float4 v1973 = asfloat(h_ByteAddressBuffer(v32).Load4(v1972));
                float v1974 = v1973.x;
                float v1976 = v1973.y;
                float v1978 = v1973.z;
                float v1980 = v1973.w;
                uint v1982 = (v31 + 3008u);
                uint v1983 = min(v1982, 2147483584u);
                float4 v1984 = asfloat(h_ByteAddressBuffer(v32).Load4(v1983));
                float v1985 = v1984.x;
                float v1987 = v1984.z;
                float v1989 = v1984.w;
                uint v1991 = (v31 + 3024u);
                uint v1992 = min(v1991, 2147483584u);
                float4 v1993 = asfloat(h_ByteAddressBuffer(v32).Load4(v1992));
                float v1994 = v1993.x;
                float v1996 = v1993.y;
                float v1998 = v1993.z;
                float v2000 = v1993.w;
                uint v2002 = (v31 + 3040u);
                uint v2003 = min(v2002, 2147483584u);
                float4 v2004 = asfloat(h_ByteAddressBuffer(v32).Load4(v2003));
                float v2005 = v2004.x;
                float v2007 = v2004.y;
                float v2009 = v2004.z;
                float v2011 = v2004.w;
                float v2013 = (v1958 - v1956);
                float v2018 = (v1996 * v1942);
                float v2019 = (v1976 - v1965);
                float v2020 = mad(v1333, v1989, v1987);
                float v2021 = saturate(v2020);
                float v2022 = (v1974 - v1963);
                float v2027 = (v1994 * v1941);
                float v2028 = mad(v2007, v1945, v2018);
                float v2033 = (v1998 * v1943);
                float v2034 = mad(v2019, v2021, v1965);
                float v2035 = (v1978 - v1967);
                float v2036 = mad(v2022, v2021, v1963);
                float v2037 = mad(v2005, v1944, v2027);
                float v2038 = (v2011 - v2000);
                float v2043 = (v2028 * v2034);
                float v2044 = mad(v2035, v2021, v1967);
                float v2045 = (v1980 - v1969);
                float v2046 = mad(v2009, v1946, v2033);
                float v2047 = mad(v2038, v1776, v2000);
                float v2048 = mad(v2037, v2036, v2043);
                float v2053 = (v1985 * v1776);
                float v2054 = saturate(v2053);
                float v2055 = mad(v2045, v2021, v1969);
                float v2056 = mad(v2046, v2044, v2048);
                float v2061 = (v2055 * v2054);
                float v2062 = (v2047 + v2056);
                float v2067 = (v2061 * v2062);
                float v2072 = max(0.0f, v2067);
                float v2073 = (v1776 - v2072);
                float v2074 = abs(v2073);
                float v2075 = mad(v2074, v1954, v1952);
                float v2076 = saturate(v2075);
                float v2077 = mad(v2013, v2076, v1956);
                float v2082 = (v2077 * v2072);
                float v2087 = max(0.0f, v2082);
                uint v2088 = asuint(v2087);
                v2091 = v2088;
                _t42 = 2090u;
            }
            if (_t42 == 2089u)
            {
                v2091 = 0u;
                _t42 = 2090u;
            }
            if (_t42 == 2090u)
            {
                bool v2092 = (!(0.0f < v1780));
                if (v2092) {
                    _t42 = 2238u;
                } else {
                    _t42 = 2093u;
                }
            }
            if (_t42 == 2093u)
            {
                uint v2094 = (v31 + 2384u);
                uint v2095 = min(v2094, 2147483584u);
                float4 v2096 = asfloat(h_ByteAddressBuffer(v32).Load4(v2095));
                float v2097 = v2096.x;
                float v2099 = v2096.y;
                float v2101 = v2096.z;
                float v2103 = v2096.w;
                uint v2105 = (v31 + 3088u);
                uint v2106 = min(v2105, 2147483584u);
                float4 v2107 = asfloat(h_ByteAddressBuffer(v32).Load4(v2106));
                float v2108 = v2107.x;
                float v2110 = v2107.y;
                float v2112 = v2107.z;
                float v2114 = v2107.w;
                uint v2116 = (v31 + 3104u);
                uint v2117 = min(v2116, 2147483584u);
                float4 v2118 = asfloat(h_ByteAddressBuffer(v32).Load4(v2117));
                float v2119 = v2118.x;
                float v2121 = v2118.y;
                float v2123 = v2118.z;
                float v2125 = v2118.w;
                uint v2127 = (v31 + 3120u);
                uint v2128 = min(v2127, 2147483584u);
                float4 v2129 = asfloat(h_ByteAddressBuffer(v32).Load4(v2128));
                float v2130 = v2129.x;
                float v2132 = v2129.z;
                float v2134 = v2129.w;
                uint v2136 = (v31 + 3136u);
                uint v2137 = min(v2136, 2147483584u);
                float4 v2138 = asfloat(h_ByteAddressBuffer(v32).Load4(v2137));
                float v2139 = v2138.x;
                float v2141 = v2138.y;
                float v2143 = v2138.z;
                float v2145 = v2138.w;
                uint v2147 = (v31 + 3152u);
                uint v2148 = min(v2147, 2147483584u);
                float4 v2149 = asfloat(h_ByteAddressBuffer(v32).Load4(v2148));
                float v2150 = v2149.x;
                float v2152 = v2149.y;
                float v2154 = v2149.z;
                float v2156 = v2149.w;
                float v2158 = (v2103 - v2101);
                float v2163 = (v2141 * v1942);
                float v2164 = (v2121 - v2110);
                float v2165 = mad(v1333, v2134, v2132);
                float v2166 = saturate(v2165);
                float v2167 = (v2119 - v2108);
                float v2172 = (v2139 * v1941);
                float v2173 = mad(v2152, v1945, v2163);
                float v2178 = (v2143 * v1943);
                float v2179 = mad(v2164, v2166, v2110);
                float v2180 = (v2123 - v2112);
                float v2181 = mad(v2167, v2166, v2108);
                float v2182 = mad(v2150, v1944, v2172);
                float v2183 = (v2156 - v2145);
                float v2188 = (v2173 * v2179);
                float v2189 = mad(v2180, v2166, v2112);
                float v2190 = (v2125 - v2114);
                float v2191 = mad(v2154, v1946, v2178);
                float v2192 = mad(v2183, v1780, v2145);
                float v2193 = mad(v2182, v2181, v2188);
                float v2198 = (v2130 * v1780);
                float v2199 = saturate(v2198);
                float v2200 = mad(v2190, v2166, v2114);
                float v2201 = mad(v2191, v2189, v2193);
                float v2206 = (v2200 * v2199);
                float v2207 = (v2192 + v2201);
                float v2212 = (v2206 * v2207);
                float v2217 = max(0.0f, v2212);
                float v2218 = (v1780 - v2217);
                float v2219 = abs(v2218);
                float v2220 = mad(v2219, v2099, v2097);
                float v2221 = saturate(v2220);
                float v2222 = mad(v2158, v2221, v2101);
                float v2227 = (v2222 * v2217);
                float v2229 = asfloat(v2091);
                float v2236 = max(v2229, v2227);
                uint v2237 = asuint(v2236);
                v2240 = v2237;
                _t42 = 2239u;
            }
            if (_t42 == 2238u)
            {
                v2240 = v2091;
                _t42 = 2239u;
            }
            if (_t42 == 2239u)
            {
                bool v2241 = (!(0.0f < v1784));
                if (v2241) {
                    _t42 = 2387u;
                } else {
                    _t42 = 2242u;
                }
            }
            if (_t42 == 2242u)
            {
                uint v2243 = (v31 + 2384u);
                uint v2244 = min(v2243, 2147483584u);
                float4 v2245 = asfloat(h_ByteAddressBuffer(v32).Load4(v2244));
                float v2246 = v2245.x;
                float v2248 = v2245.y;
                float v2250 = v2245.z;
                float v2252 = v2245.w;
                uint v2254 = (v31 + 3200u);
                uint v2255 = min(v2254, 2147483584u);
                float4 v2256 = asfloat(h_ByteAddressBuffer(v32).Load4(v2255));
                float v2257 = v2256.x;
                float v2259 = v2256.y;
                float v2261 = v2256.z;
                float v2263 = v2256.w;
                uint v2265 = (v31 + 3216u);
                uint v2266 = min(v2265, 2147483584u);
                float4 v2267 = asfloat(h_ByteAddressBuffer(v32).Load4(v2266));
                float v2268 = v2267.x;
                float v2270 = v2267.y;
                float v2272 = v2267.z;
                float v2274 = v2267.w;
                uint v2276 = (v31 + 3232u);
                uint v2277 = min(v2276, 2147483584u);
                float4 v2278 = asfloat(h_ByteAddressBuffer(v32).Load4(v2277));
                float v2279 = v2278.x;
                float v2281 = v2278.z;
                float v2283 = v2278.w;
                uint v2285 = (v31 + 3248u);
                uint v2286 = min(v2285, 2147483584u);
                float4 v2287 = asfloat(h_ByteAddressBuffer(v32).Load4(v2286));
                float v2288 = v2287.x;
                float v2290 = v2287.y;
                float v2292 = v2287.z;
                float v2294 = v2287.w;
                uint v2296 = (v31 + 3264u);
                uint v2297 = min(v2296, 2147483584u);
                float4 v2298 = asfloat(h_ByteAddressBuffer(v32).Load4(v2297));
                float v2299 = v2298.x;
                float v2301 = v2298.y;
                float v2303 = v2298.z;
                float v2305 = v2298.w;
                float v2307 = (v2252 - v2250);
                float v2312 = (v2290 * v1942);
                float v2313 = (v2270 - v2259);
                float v2314 = mad(v1333, v2283, v2281);
                float v2315 = saturate(v2314);
                float v2316 = (v2268 - v2257);
                float v2321 = (v2288 * v1941);
                float v2322 = mad(v2301, v1945, v2312);
                float v2327 = (v2292 * v1943);
                float v2328 = mad(v2313, v2315, v2259);
                float v2329 = (v2272 - v2261);
                float v2330 = mad(v2316, v2315, v2257);
                float v2331 = mad(v2299, v1944, v2321);
                float v2332 = (v2305 - v2294);
                float v2337 = (v2322 * v2328);
                float v2338 = mad(v2329, v2315, v2261);
                float v2339 = (v2274 - v2263);
                float v2340 = mad(v2303, v1946, v2327);
                float v2341 = mad(v2332, v1784, v2294);
                float v2342 = mad(v2331, v2330, v2337);
                float v2347 = (v2279 * v1784);
                float v2348 = saturate(v2347);
                float v2349 = mad(v2339, v2315, v2263);
                float v2350 = mad(v2340, v2338, v2342);
                float v2355 = (v2349 * v2348);
                float v2356 = (v2341 + v2350);
                float v2361 = (v2355 * v2356);
                float v2366 = max(0.0f, v2361);
                float v2367 = (v1784 - v2366);
                float v2368 = abs(v2367);
                float v2369 = mad(v2368, v2248, v2246);
                float v2370 = saturate(v2369);
                float v2371 = mad(v2307, v2370, v2250);
                float v2376 = (v2371 * v2366);
                float v2378 = asfloat(v2240);
                float v2385 = max(v2378, v2376);
                uint v2386 = asuint(v2385);
                v2389 = v2386;
                _t42 = 2388u;
            }
            if (_t42 == 2387u)
            {
                v2389 = v2240;
                _t42 = 2388u;
            }
            if (_t42 == 2388u)
            {
                bool v2390 = (!(0.0f < v1788));
                if (v2390) {
                    _t42 = 2536u;
                } else {
                    _t42 = 2391u;
                }
            }
            if (_t42 == 2391u)
            {
                uint v2392 = (v31 + 2384u);
                uint v2393 = min(v2392, 2147483584u);
                float4 v2394 = asfloat(h_ByteAddressBuffer(v32).Load4(v2393));
                float v2395 = v2394.x;
                float v2397 = v2394.y;
                float v2399 = v2394.z;
                float v2401 = v2394.w;
                uint v2403 = (v31 + 3312u);
                uint v2404 = min(v2403, 2147483584u);
                float4 v2405 = asfloat(h_ByteAddressBuffer(v32).Load4(v2404));
                float v2406 = v2405.x;
                float v2408 = v2405.y;
                float v2410 = v2405.z;
                float v2412 = v2405.w;
                uint v2414 = (v31 + 3328u);
                uint v2415 = min(v2414, 2147483584u);
                float4 v2416 = asfloat(h_ByteAddressBuffer(v32).Load4(v2415));
                float v2417 = v2416.x;
                float v2419 = v2416.y;
                float v2421 = v2416.z;
                float v2423 = v2416.w;
                uint v2425 = (v31 + 3344u);
                uint v2426 = min(v2425, 2147483584u);
                float4 v2427 = asfloat(h_ByteAddressBuffer(v32).Load4(v2426));
                float v2428 = v2427.x;
                float v2430 = v2427.z;
                float v2432 = v2427.w;
                uint v2434 = (v31 + 3360u);
                uint v2435 = min(v2434, 2147483584u);
                float4 v2436 = asfloat(h_ByteAddressBuffer(v32).Load4(v2435));
                float v2437 = v2436.x;
                float v2439 = v2436.y;
                float v2441 = v2436.z;
                float v2443 = v2436.w;
                uint v2445 = (v31 + 3376u);
                uint v2446 = min(v2445, 2147483584u);
                float4 v2447 = asfloat(h_ByteAddressBuffer(v32).Load4(v2446));
                float v2448 = v2447.x;
                float v2450 = v2447.y;
                float v2452 = v2447.z;
                float v2454 = v2447.w;
                float v2456 = (v2401 - v2399);
                float v2461 = (v2439 * v1942);
                float v2462 = (v2419 - v2408);
                float v2463 = mad(v1333, v2432, v2430);
                float v2464 = saturate(v2463);
                float v2465 = (v2417 - v2406);
                float v2470 = (v2437 * v1941);
                float v2471 = mad(v2450, v1945, v2461);
                float v2476 = (v2441 * v1943);
                float v2477 = mad(v2462, v2464, v2408);
                float v2478 = (v2421 - v2410);
                float v2479 = mad(v2448, v1944, v2470);
                float v2480 = mad(v2465, v2464, v2406);
                float v2481 = mad(v2452, v1946, v2476);
                float v2486 = (v2471 * v2477);
                float v2487 = (v2423 - v2412);
                float v2488 = (v2454 - v2443);
                float v2489 = mad(v2478, v2464, v2410);
                float v2494 = (v2428 * v1788);
                float v2495 = saturate(v2494);
                float v2496 = mad(v2479, v2480, v2486);
                float v2497 = mad(v2487, v2464, v2412);
                float v2498 = mad(v2488, v1788, v2443);
                float v2499 = mad(v2481, v2489, v2496);
                float v2504 = (v2497 * v2495);
                float v2505 = (v2498 + v2499);
                float v2510 = (v2504 * v2505);
                float v2515 = max(0.0f, v2510);
                float v2516 = (v1788 - v2515);
                float v2517 = abs(v2516);
                float v2518 = mad(v2517, v2397, v2395);
                float v2519 = saturate(v2518);
                float v2520 = mad(v2456, v2519, v2399);
                float v2525 = (v2520 * v2515);
                float v2527 = asfloat(v2389);
                float v2534 = max(v2527, v2525);
                uint v2535 = asuint(v2534);
                v2539 = v2535;
                _t42 = 2538u;
            }
            if (_t42 == 2536u)
            {
                v2539 = v2389;
                _t42 = 2538u;
            }
            if (_t42 == 2537u)
            {
                v2539 = 0u;
                _t42 = 2538u;
            }
            if (_t42 == 2538u)
            {
                float v2540 = asfloat(v2539);
                float v2541 = saturate(v2540);
                uint v2542 = (v31 + 656u);
                uint v2543 = min(v2542, 2147483584u);
                float4 v2544 = asfloat(h_ByteAddressBuffer(v32).Load4(v2543));
                float v2545 = v2544.x;
                float v2547 = v2544.y;
                float v2549 = v2544.z;
                uint v2551 = (v31 + 848u);
                uint v2552 = min(v2551, 2147483584u);
                float4 v2553 = asfloat(h_ByteAddressBuffer(v32).Load4(v2552));
                float v2554 = v2553.x;
                float v2556 = v2553.y;
                float v2558 = v2553.z;
                uint v2560 = (v31 + 944u);
                uint v2561 = min(v2560, 2147483584u);
                float4 v2562 = asfloat(h_ByteAddressBuffer(v32).Load4(v2561));
                float v2563 = v2562.x;
                float v2565 = v2562.y;
                float v2567 = v2562.z;
                uint v2569 = (v31 + 1952u);
                uint v2570 = min(v2569, 2147483584u);
                float4 v2571 = asfloat(h_ByteAddressBuffer(v32).Load4(v2570));
                float v2572 = v2571.x;
                float v2574 = v2571.y;
                float v2576 = v2571.z;
                float v2582 = (v2554 * v2541);
                uint v2583 = asuint(v2582);
                float v2587 = (v2556 * v2541);
                uint v2588 = asuint(v2587);
                float v2592 = (v2558 * v2541);
                uint v2593 = asuint(v2592);
                float v2594 = mad(v2563, v2541, v1674);
                float v2595 = mad(v2565, v2541, v1678);
                float v2596 = mad(v2567, v2541, v1682);
                float v2603 = max(v2582, v2587);
                float v2611 = max(v2603, v2592);
                float v2616 = (v2565 * v2611);
                float v2620 = (v2563 * v2611);
                float v2624 = (v2567 * v2611);
                float v2628 = (v2545 * v2611);
                float v2632 = (v2547 * v2611);
                float v2633 = (v2616 * v2616);
                float v2637 = (v2549 * v2611);
                float v2638 = (v2611 + v1701);
                float v2639 = mad(v2620, v2620, v2633);
                float v2640 = mad(v2624, v2624, v2639);
                float v2641 = sqrt(v2640);
                float v2642 = (asfloat(0x80000000u) - v2572);
                float v2647 = (v2641 * v2642);
                float v2648 = (asfloat(0x80000000u) - v2574);
                float v2652 = (v2641 * v2648);
                float v2653 = (asfloat(0x80000000u) - v2576);
                float v2657 = (v2641 * v2653);
                float _t57 = v2595;
                float _t58 = v2594;
                float _t59 = v2596;
                float _t60 = v2657;
                float _t61 = v2641;
                float _t62 = v2652;
                float _t63 = v2647;
                uint _t64 = v2593;
                uint _t65 = v2588;
                uint _t66 = v2583;
                float _t67 = v2638;
                float _t68 = v2637;
                float _t69 = v2628;
                float _t70 = v2632;
                float _t71 = v2541;
                v2660 = _t57;
                v2661 = _t58;
                v2662 = _t59;
                v2663 = _t60;
                v2664 = _t61;
                v2665 = _t62;
                v2666 = _t63;
                v2667 = _t64;
                v2668 = _t65;
                v2669 = _t66;
                v2670 = _t67;
                v2671 = _t68;
                v2672 = _t69;
                v2673 = _t70;
                v2674 = _t71;
                _t42 = 2659u;
            }
            if (_t42 == 2658u)
            {
                float _t72 = v1678;
                float _t73 = v1674;
                float _t74 = v1682;
                float _t75 = 0.0f;
                float _t76 = 0.0f;
                float _t77 = 0.0f;
                float _t78 = 0.0f;
                uint _t79 = 0u;
                uint _t80 = 0u;
                uint _t81 = 0u;
                float _t82 = v1701;
                float _t83 = 0.0f;
                float _t84 = 0.0f;
                float _t85 = 0.0f;
                float _t86 = 0.0f;
                v2660 = _t72;
                v2661 = _t73;
                v2662 = _t74;
                v2663 = _t75;
                v2664 = _t76;
                v2665 = _t77;
                v2666 = _t78;
                v2667 = _t79;
                v2668 = _t80;
                v2669 = _t81;
                v2670 = _t82;
                v2671 = _t83;
                v2672 = _t84;
                v2673 = _t85;
                v2674 = _t86;
                _t42 = 2659u;
            }
            if (_t42 == 2659u)
            {
                uint v2678 = (v147 + 1756u);
                float4 v2679 = float4(asfloat(h_ByteAddressBuffer(v137).Load(v2678)), 0.0f, 0.0f, 0.0f);
                float v2680 = v2679.x;
                bool v2682 = (v2680 > v1307);
                if (v2682) {
                    _t42 = 2684u;
                } else {
                    _t42 = 2683u;
                }
            }
            if (_t42 == 2683u)
            {
                float _t87 = v1278;
                float _t88 = v2660;
                float _t89 = v2661;
                float _t90 = v2662;
                uint _t91 = 0u;
                float _t92 = 1.0f;
                uint _t93 = 0u;
                uint _t94 = 0u;
                float _t95 = 0.0f;
                float _t96 = v2671;
                float _t97 = v2672;
                float _t98 = v2673;
                float _t99 = 0.0f;
                float _t100 = 0.0f;
                v2916 = _t87;
                v2917 = _t88;
                v2918 = _t89;
                v2919 = _t90;
                v2920 = _t91;
                v2921 = _t92;
                v2922 = _t93;
                v2923 = _t94;
                v2924 = _t95;
                v2925 = _t96;
                v2926 = _t97;
                v2927 = _t98;
                v2928 = _t99;
                v2929 = _t100;
                _t42 = 2915u;
            }
            if (_t42 == 2684u)
            {
                uint v2685 = (v31 + 1968u);
                uint v2686 = min(v2685, 2147483584u);
                float4 v2687 = asfloat(h_ByteAddressBuffer(v32).Load4(v2686));
                float v2688 = v2687.w;
                uint v2690 = (v31 + 2624u);
                uint v2691 = min(v2690, 2147483584u);
                float4 v2692 = asfloat(h_ByteAddressBuffer(v32).Load4(v2691));
                float v2693 = v2692.x;
                float v2695 = v2692.y;
                float v2697 = mad(v1304, v2693, v2695);
                float v2698 = saturate(v2697);
                v2703 = (v2688 * v2698);
                bool v2704 = (0.0f < v2703);
                if (v2704) {
                    _t42 = 2706u;
                } else {
                    _t42 = 2705u;
                }
            }
            if (_t42 == 2705u)
            {
                float _t101 = 0.0f;
                float _t102 = 0.0f;
                v2752 = _t101;
                v2753 = _t102;
                _t42 = 2751u;
            }
            if (_t42 == 2706u)
            {
                uint v2707 = (v31 + 2032u);
                uint v2708 = min(v2707, 2147483584u);
                float4 v2709 = asfloat(h_ByteAddressBuffer(v32).Load4(v2708));
                float v2710 = v2709.x;
                float v2712 = v2709.y;
                float v2714 = v2709.z;
                uint v2716 = (v31 + 2640u);
                uint v2717 = min(v2716, 2147483584u);
                float4 v2718 = asfloat(h_ByteAddressBuffer(v32).Load4(v2717));
                float v2719 = v2718.z;
                float v2721 = mad(v2719, v1306, v2710);
                float v2722 = mad(v2719, v1305, v2712);
                float v2723 = mad(v2719, v1307, v2714);
                uint v2731 = asuint(asfloat(h_t252_23));
                uint v2732 = min(v2731, NULL_SLOT);
                float4 v2737 = h_Texture3D_float4(v2732).SampleLevel(s3, float3(v2721, v2722, v2723), 0.0f);
                float v2738 = v2737.x;
                float v2739 = v2737.y;
                float v2740 = (-0.5f + v2738);
                float v2741 = (-0.5f + v2739);
                float v2746 = (v2740 * v2703);
                float v2750 = (v2741 * v2703);
                float _t103 = v2746;
                float _t104 = v2750;
                v2752 = _t103;
                v2753 = _t104;
                _t42 = 2751u;
            }
            if (_t42 == 2751u)
            {
                float v2754 = (v2752 + v1306);
                float v2755 = (v2753 + v1305);
                float v2756 = (v2752 + v1307);
                uint v2757 = (v31 + 528u);
                uint v2758 = min(v2757, 2147483584u);
                float4 v2759 = asfloat(h_ByteAddressBuffer(v32).Load4(v2758));
                float v2760 = v2759.x;
                float v2762 = v2759.y;
                uint v2764 = (v31 + 544u);
                uint v2765 = min(v2764, 2147483584u);
                float4 v2766 = asfloat(h_ByteAddressBuffer(v32).Load4(v2765));
                float v2767 = v2766.x;
                float v2769 = v2766.y;
                uint v2771 = (v31 + 2672u);
                uint v2772 = min(v2771, 2147483584u);
                float4 v2773 = asfloat(h_ByteAddressBuffer(v32).Load4(v2772));
                float v2774 = v2773.w;
                uint v2776 = (v31 + 2864u);
                uint v2777 = min(v2776, 2147483584u);
                float4 v2778 = asfloat(h_ByteAddressBuffer(v32).Load4(v2777));
                float v2779 = v2778.x;
                uint v2784 = (v81 + 56u);
                float4 v2785 = float4(asfloat(h_ByteAddressBuffer(v69).Load(v2784)), 0.0f, 0.0f, 0.0f);
                float v2786 = v2785.x;
                float v2788 = (1.0f - v2769);
                float v2789 = mad(v2760, v2754, v2767);
                float v2790 = (1.00000001e-07f + v2774);
                float v2791 = (asfloat(0x80000000u) - v2762);
                float v2792 = mad(v2755, v2791, v2788);
                float v2793 = (1.0f / v2790);
                uint v2801 = asuint(asfloat(h_t252_24));
                uint v2802 = min(v2801, NULL_SLOT);
                float4 v2807 = h_Texture2D_float4(v2802).SampleLevel(s5, float2(v2789, v2792), 0.0f);
                float v2808 = v2807.x;
                float v2809 = v2807.y;
                float v2810 = v2807.z;
                bool v2811 = (0.0f < v2809);
                bool v2812 = (v2756 < v2809);
                float v2813 = (v2809 - v2779);
                float v2814 = (v2808 - v2756);
                bool v2815 = (v1307 < v2813);
                float v2816 = (v2814 * v2793);
                bool v2817 = (v2814 == 0.0f);
                bool v2818 = (v2793 == 0.0f);
                bool v2819 = (v2817 || v2818);
                float v2820 = (v2819 ? 0.0f : v2816);
                float v2821 = saturate(v2820);
                bool v2822 = (v2812 && v2811);
                float v2823 = (v2822 ? 1.0f : 0.0f);
                v2824 = (v2815 ? 0.0f : 1.0f);
                bool v2825 = (v2786 < v1285);
                v2830 = (v2821 * v2810);
                v2831 = (v2825 ? v2823 : v1278);
                bool v2832 = (0.0f < v2830);
                if (v2832) {
                    _t42 = 2834u;
                } else {
                    _t42 = 2833u;
                }
            }
            if (_t42 == 2833u)
            {
                float _t105 = v2831;
                float _t106 = v2660;
                float _t107 = v2661;
                float _t108 = v2662;
                uint _t109 = 0u;
                float _t110 = v2824;
                uint _t111 = 0u;
                uint _t112 = 0u;
                float _t113 = 0.0f;
                float _t114 = v2671;
                float _t115 = v2672;
                float _t116 = v2673;
                float _t117 = 0.0f;
                float _t118 = 0.0f;
                v2916 = _t105;
                v2917 = _t106;
                v2918 = _t107;
                v2919 = _t108;
                v2920 = _t109;
                v2921 = _t110;
                v2922 = _t111;
                v2923 = _t112;
                v2924 = _t113;
                v2925 = _t114;
                v2926 = _t115;
                v2927 = _t116;
                v2928 = _t117;
                v2929 = _t118;
                _t42 = 2915u;
            }
            if (_t42 == 2834u)
            {
                uint v2835 = (v31 + 624u);
                uint v2836 = min(v2835, 2147483584u);
                float4 v2837 = asfloat(h_ByteAddressBuffer(v32).Load4(v2836));
                float v2838 = v2837.x;
                float v2840 = v2837.y;
                float v2842 = v2837.z;
                uint v2844 = (v31 + 720u);
                uint v2845 = min(v2844, 2147483584u);
                float4 v2846 = asfloat(h_ByteAddressBuffer(v32).Load4(v2845));
                float v2847 = v2846.x;
                float v2849 = v2846.y;
                uint v2851 = (v31 + 816u);
                uint v2852 = min(v2851, 2147483584u);
                float4 v2853 = asfloat(h_ByteAddressBuffer(v32).Load4(v2852));
                float v2854 = v2853.x;
                float v2856 = v2853.y;
                float v2858 = v2853.z;
                uint v2860 = (v31 + 912u);
                uint v2861 = min(v2860, 2147483584u);
                float4 v2862 = asfloat(h_ByteAddressBuffer(v32).Load4(v2861));
                float v2863 = v2862.x;
                float v2865 = v2862.y;
                float v2867 = v2862.z;
                float v2873 = (v2854 * v2830);
                uint v2874 = asuint(v2873);
                float v2878 = (v2856 * v2830);
                uint v2879 = asuint(v2878);
                float v2883 = (v2858 * v2830);
                uint v2884 = asuint(v2883);
                float v2885 = mad(v2863, v2830, v2661);
                float v2886 = mad(v2865, v2830, v2660);
                float v2887 = mad(v2867, v2830, v2662);
                float v2894 = max(v2873, v2878);
                float v2902 = max(v2894, v2883);
                float v2903 = mad(v2838, v2902, v2672);
                float v2904 = mad(v2840, v2902, v2673);
                float v2905 = mad(v2842, v2902, v2671);
                float v2910 = (v2847 * v2902);
                float v2914 = (v2849 * v2902);
                float _t119 = v2831;
                float _t120 = v2886;
                float _t121 = v2885;
                float _t122 = v2887;
                uint _t123 = v2884;
                float _t124 = v2824;
                uint _t125 = v2879;
                uint _t126 = v2874;
                float _t127 = v2902;
                float _t128 = v2905;
                float _t129 = v2903;
                float _t130 = v2904;
                float _t131 = v2914;
                float _t132 = v2910;
                v2916 = _t119;
                v2917 = _t120;
                v2918 = _t121;
                v2919 = _t122;
                v2920 = _t123;
                v2921 = _t124;
                v2922 = _t125;
                v2923 = _t126;
                v2924 = _t127;
                v2925 = _t128;
                v2926 = _t129;
                v2927 = _t130;
                v2928 = _t131;
                v2929 = _t132;
                _t42 = 2915u;
            }
            if (_t42 == 2915u)
            {
                v2930 = (v2924 + v2670);
                float v2931 = (v1304 - v1081);
                v2932 = (v518 + v1305);
                v2933 = (v516 + v1306);
                float v2934 = (v2931 * v1239);
                bool v2935 = (v2931 == 0.0f);
                bool v2936 = (v1239 == 0.0f);
                bool v2937 = (v2935 || v2936);
                float v2938 = (v2937 ? 0.0f : v2934);
                v2939 = saturate(v2938);
                v2940 = (v520 + v1307);
                v2941 = mad(v1631, v2924, v1714);
                uint v2942 = (v31 + 496u);
                uint v2943 = min(v2942, 2147483584u);
                float4 v2944 = asfloat(h_ByteAddressBuffer(v32).Load4(v2943));
                v2945 = v2944.x;
                v2947 = v2944.y;
                float v2949 = v2944.z;
                v2951 = asuint(v2949);
                v2952 = v2944.w;
                uint v2954 = (v31 + 512u);
                uint v2955 = min(v2954, 2147483584u);
                float4 v2956 = asfloat(h_ByteAddressBuffer(v32).Load4(v2955));
                v2957 = v2956.x;
                v2959 = v2956.y;
                v2961 = v2956.z;
                float v2963 = v2956.w;
                v2969 = (v2963 * v2924);
                bool v2970 = (1.00000012f > v2939);
                if (v2970) {
                    _t42 = 2972u;
                } else {
                    _t42 = 2971u;
                }
            }
            if (_t42 == 2971u)
            {
                float _t133 = v2917;
                float _t134 = v2918;
                float _t135 = v2919;
                float _t136 = v1669;
                float _t137 = v1664;
                float _t138 = v1659;
                uint _t139 = v2667;
                uint _t140 = v2668;
                uint _t141 = v2669;
                uint _t142 = v2920;
                uint _t143 = v2922;
                uint _t144 = v2923;
                float _t145 = v2941;
                float _t146 = v2925;
                float _t147 = v2926;
                float _t148 = v2927;
                float _t149 = v2928;
                float _t150 = v2929;
                float _t151 = v2969;
                float _t152 = 0.0f;
                float _t153 = v2930;
                float _t154 = v2930;
                v3868 = _t133;
                v3869 = _t134;
                v3870 = _t135;
                v3871 = _t136;
                v3872 = _t137;
                v3873 = _t138;
                v3874 = _t139;
                v3875 = _t140;
                v3876 = _t141;
                v3877 = _t142;
                v3878 = _t143;
                v3879 = _t144;
                v3880 = _t145;
                v3881 = _t146;
                v3882 = _t147;
                v3883 = _t148;
                v3884 = _t149;
                v3885 = _t150;
                v3886 = _t151;
                v3887 = _t152;
                v3888 = _t153;
                v3889 = _t154;
                _t42 = 3867u;
            }
            if (_t42 == 2972u)
            {
                float v2975 = (32.0f * v2939);
                uint v2976 = uint(v2975);
                uint v2977 = (v2976 << 1u);
                uint v2978 = (v2976 << 2u);
                v2979 = (v2978 + v2977);
                uint v2980 = (5u + v2979);
                uint v2988 = asuint(asfloat(h_t252_9));
                v2989 = min(v2988, NULL_SLOT);
                uint4 v2992 = h_Texture3D_uint4(v2989).Load(int4(int(v857), int(v858), int(v2980), int(0u)));
                uint v2993 = v2992.x;
                v2994 = WaveActiveBitOr(v2993);
                bool v2995 = (v2994 == 0u);
                if (v2995) {
                    _t42 = 3866u;
                } else {
                    _t42 = 2996u;
                }
            }
            if (_t42 == 2996u)
            {
                uint v2997 = firstbithigh(v2994);
                v2998 = firstbitlow(v2994);
                v2999 = (31u - v2997);
                bool v3000 = (v2998 > v2999);
                if (v3000) {
                    _t42 = 3865u;
                } else {
                    _t42 = 3001u;
                }
            }
            if (_t42 == 3001u)
            {
                uint _t155 = 0u;
                float _t156 = v2917;
                float _t157 = v2918;
                float _t158 = v2919;
                float _t159 = v1669;
                float _t160 = v1664;
                float _t161 = v1659;
                uint _t162 = v2667;
                uint _t163 = v2668;
                uint _t164 = v2669;
                uint _t165 = v2920;
                uint _t166 = v2922;
                uint _t167 = v2923;
                float _t168 = v2941;
                float _t169 = v2925;
                float _t170 = v2926;
                float _t171 = v2927;
                float _t172 = v2928;
                float _t173 = v2929;
                float _t174 = v2969;
                float _t175 = 0.0f;
                float _t176 = v2930;
                float _t177 = v2930;
                uint _t178 = v2998;
                v3003 = _t155;
                v3004 = _t156;
                v3005 = _t157;
                v3006 = _t158;
                v3007 = _t159;
                v3008 = _t160;
                v3009 = _t161;
                v3010 = _t162;
                v3011 = _t163;
                v3012 = _t164;
                v3013 = _t165;
                v3014 = _t166;
                v3015 = _t167;
                v3016 = _t168;
                v3017 = _t169;
                v3018 = _t170;
                v3019 = _t171;
                v3020 = _t172;
                v3021 = _t173;
                v3022 = _t174;
                v3023 = _t175;
                v3024 = _t176;
                v3025 = _t177;
                v3026 = _t178;
                _t42 = 3002u;
            }
            if (_t42 == 3002u)
            {
                uint _t179 = 0u;
                for (;;)
                {
                    v3027 = WaveReadLaneFirst(v3026);
                    uint v3028 = (v3027 + v2979);
                    uint4 v3029 = h_Texture3D_uint4(v2989).Load(int4(int(v857), int(v858), int(v3028), int(0u)));
                    uint v3030 = v3029.x;
                    v3031 = WaveActiveBitOr(v3030);
                    bool v3032 = (v3031 == 0u);
                    if (v3032) {
                        _t179 = 3835u;
                    } else {
                        _t179 = 3033u;
                    }
                    if (_t179 == 3033u)
                    {
                        uint _t180 = 0u;
                        float _t181 = v3004;
                        float _t182 = v3005;
                        float _t183 = v3006;
                        float _t184 = v3007;
                        float _t185 = v3008;
                        float _t186 = v3009;
                        uint _t187 = v3010;
                        uint _t188 = v3011;
                        uint _t189 = v3012;
                        uint _t190 = v3013;
                        uint _t191 = v3014;
                        uint _t192 = v3015;
                        float _t193 = v3016;
                        float _t194 = v3017;
                        float _t195 = v3018;
                        float _t196 = v3019;
                        float _t197 = v3020;
                        float _t198 = v3021;
                        float _t199 = v3022;
                        float _t200 = v3023;
                        float _t201 = v3024;
                        float _t202 = v3025;
                        uint _t203 = v3031;
                        v3035 = _t180;
                        v3036 = _t181;
                        v3037 = _t182;
                        v3038 = _t183;
                        v3039 = _t184;
                        v3040 = _t185;
                        v3041 = _t186;
                        v3042 = _t187;
                        v3043 = _t188;
                        v3044 = _t189;
                        v3045 = _t190;
                        v3046 = _t191;
                        v3047 = _t192;
                        v3048 = _t193;
                        v3049 = _t194;
                        v3050 = _t195;
                        v3051 = _t196;
                        v3052 = _t197;
                        v3053 = _t198;
                        v3054 = _t199;
                        v3055 = _t200;
                        v3056 = _t201;
                        v3057 = _t202;
                        v3058 = _t203;
                        _t179 = 3034u;
                    }
                    if (_t179 == 3034u)
                    {
                        uint _t204 = 0u;
                        for (;;)
                        {
                            v3059 = WaveReadLaneFirst(v3058);
                            uint v3060 = (v3027 << 5u);
                            uint v3061 = firstbitlow(v3059);
                            uint v3062 = (v3061 + v3060);
                            uint v3063 = (v3061 & 31u);
                            uint v3064 = (v3062 << 1u);
                            v3065 = (v3062 * 9u);
                            uint v3066 = (v3064 | 1u);
                            uint v3067 = (v3065 + 2u);
                            uint v3068 = (v3065 + 7u);
                            uint v3069 = (v3067 << 4u);
                            uint v3070 = (v3068 << 4u);
                            v3071 = (1u << v3063);
                            uint v3079 = asuint(asfloat(h_t252_6));
                            uint v3080 = min(v3079, NULL_SLOT);
                            uint v3083 = min(v3064, 134217727u);
                            float4 v3084 = h_Buffer_float4(v3080).Load(int(v3083));
                            v3085 = v3084.x;
                            v3087 = v3084.y;
                            v3089 = v3084.z;
                            uint v3091 = min(v3066, 134217727u);
                            float4 v3092 = h_Buffer_float4(v3080).Load(int(v3091));
                            v3093 = v3092.x;
                            v3095 = v3092.y;
                            v3097 = v3092.z;
                            uint v3099 = (v3069 & 4294967292u);
                            uint v3100 = (v814 + v3099);
                            uint v3101 = min(v3100, 2147483584u);
                            float4 v3102 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3101)), 0.0f, 0.0f, 0.0f);
                            float v3103 = v3102.x;
                            uint v3105 = (v3069 + 4u);
                            uint v3106 = (v3105 & 4294967292u);
                            uint v3107 = (v814 + v3106);
                            uint v3108 = min(v3107, 2147483584u);
                            float4 v3109 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3108)), 0.0f, 0.0f, 0.0f);
                            float v3110 = v3109.x;
                            uint v3112 = (v3069 + 8u);
                            uint v3113 = (v3112 & 4294967292u);
                            uint v3114 = (v814 + v3113);
                            uint v3115 = min(v3114, 2147483584u);
                            float4 v3116 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3115)), 0.0f, 0.0f, 0.0f);
                            float v3117 = v3116.x;
                            uint v3119 = (v3069 + 12u);
                            uint v3120 = (v3119 & 4294967292u);
                            uint v3121 = (v814 + v3120);
                            uint v3122 = min(v3121, 2147483584u);
                            float4 v3123 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3122)), 0.0f, 0.0f, 0.0f);
                            float v3124 = v3123.x;
                            v3126 = asuint(v3124);
                            uint v3127 = (v3069 + 16u);
                            uint v3128 = (v3127 & 4294967292u);
                            uint v3129 = (v814 + v3128);
                            uint v3130 = min(v3129, 2147483584u);
                            float4 v3131 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3130)), 0.0f, 0.0f, 0.0f);
                            float v3132 = v3131.x;
                            v3134 = asuint(v3132);
                            uint v3135 = (v3069 + 20u);
                            uint v3136 = (v3135 & 4294967292u);
                            uint v3137 = (v814 + v3136);
                            uint v3138 = min(v3137, 2147483584u);
                            float4 v3139 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3138)), 0.0f, 0.0f, 0.0f);
                            float v3140 = v3139.x;
                            v3142 = asuint(v3140);
                            uint v3143 = (v3069 + 24u);
                            uint v3144 = (v3143 & 4294967292u);
                            uint v3145 = (v814 + v3144);
                            uint v3146 = min(v3145, 2147483584u);
                            float4 v3147 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3146)), 0.0f, 0.0f, 0.0f);
                            float v3148 = v3147.x;
                            v3150 = asuint(v3148);
                            uint v3151 = (v3069 + 28u);
                            uint v3152 = (v3151 & 4294967292u);
                            uint v3153 = (v814 + v3152);
                            uint v3154 = min(v3153, 2147483584u);
                            float4 v3155 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3154)), 0.0f, 0.0f, 0.0f);
                            float v3156 = v3155.x;
                            v3158 = asuint(v3156);
                            uint v3159 = (v3070 & 4294967292u);
                            uint v3160 = (v814 + v3159);
                            uint v3161 = min(v3160, 2147483584u);
                            float4 v3162 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3161)), 0.0f, 0.0f, 0.0f);
                            float v3163 = v3162.x;
                            uint v3165 = (v3070 + 4u);
                            uint v3166 = (v3165 & 4294967292u);
                            uint v3167 = (v814 + v3166);
                            uint v3168 = min(v3167, 2147483584u);
                            float4 v3169 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3168)), 0.0f, 0.0f, 0.0f);
                            float v3170 = v3169.x;
                            uint v3172 = (v3070 + 8u);
                            uint v3173 = (v3172 & 4294967292u);
                            uint v3174 = (v814 + v3173);
                            uint v3175 = min(v3174, 2147483584u);
                            float4 v3176 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3175)), 0.0f, 0.0f, 0.0f);
                            float v3177 = v3176.x;
                            uint v3179 = (v3070 + 12u);
                            uint v3180 = (v3179 & 4294967292u);
                            uint v3181 = (v814 + v3180);
                            uint v3182 = min(v3181, 2147483584u);
                            float4 v3183 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3182)), 0.0f, 0.0f, 0.0f);
                            v3184 = v3183.x;
                            uint v3186 = (v3070 + 16u);
                            uint v3187 = (v3186 & 4294967292u);
                            uint v3188 = (v814 + v3187);
                            uint v3189 = min(v3188, 2147483584u);
                            float4 v3190 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3189)), 0.0f, 0.0f, 0.0f);
                            float v3191 = v3190.x;
                            uint v3193 = (v3070 + 20u);
                            uint v3194 = (v3193 & 4294967292u);
                            uint v3195 = (v814 + v3194);
                            uint v3196 = min(v3195, 2147483584u);
                            float4 v3197 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3196)), 0.0f, 0.0f, 0.0f);
                            float v3198 = v3197.x;
                            uint v3200 = (v3070 + 24u);
                            uint v3201 = (v3200 & 4294967292u);
                            uint v3202 = (v814 + v3201);
                            uint v3203 = min(v3202, 2147483584u);
                            float4 v3204 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3203)), 0.0f, 0.0f, 0.0f);
                            float v3205 = v3204.x;
                            uint v3207 = (v3070 + 28u);
                            uint v3208 = (v3207 & 4294967292u);
                            uint v3209 = (v814 + v3208);
                            uint v3210 = min(v3209, 2147483584u);
                            float4 v3211 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3210)), 0.0f, 0.0f, 0.0f);
                            v3212 = v3211.x;
                            uint v3214 = (v3070 + 32u);
                            uint v3215 = (v3214 & 4294967292u);
                            uint v3216 = (v814 + v3215);
                            uint v3217 = min(v3216, 2147483584u);
                            float4 v3218 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3217)), 0.0f, 0.0f, 0.0f);
                            float v3219 = v3218.x;
                            uint v3221 = (v3070 + 36u);
                            uint v3222 = (v3221 & 4294967292u);
                            uint v3223 = (v814 + v3222);
                            uint v3224 = min(v3223, 2147483584u);
                            float4 v3225 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3224)), 0.0f, 0.0f, 0.0f);
                            float v3226 = v3225.x;
                            uint v3228 = (v3070 + 40u);
                            uint v3229 = (v3228 & 4294967292u);
                            uint v3230 = (v814 + v3229);
                            uint v3231 = min(v3230, 2147483584u);
                            float4 v3232 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3231)), 0.0f, 0.0f, 0.0f);
                            float v3233 = v3232.x;
                            uint v3235 = (v3070 + 44u);
                            uint v3236 = (v3235 & 4294967292u);
                            uint v3237 = (v814 + v3236);
                            uint v3238 = min(v3237, 2147483584u);
                            float4 v3239 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3238)), 0.0f, 0.0f, 0.0f);
                            v3240 = v3239.x;
                            uint v3242 = (v3070 + 48u);
                            uint v3243 = (v3242 & 4294967292u);
                            uint v3244 = (v814 + v3243);
                            uint v3245 = min(v3244, 2147483584u);
                            float4 v3246 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3245)), 0.0f, 0.0f, 0.0f);
                            float v3247 = v3246.x;
                            uint v3249 = (v3070 + 52u);
                            uint v3250 = (v3249 & 4294967292u);
                            uint v3251 = (v814 + v3250);
                            uint v3252 = min(v3251, 2147483584u);
                            float4 v3253 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3252)), 0.0f, 0.0f, 0.0f);
                            float v3254 = v3253.x;
                            uint v3256 = (v3070 + 56u);
                            uint v3257 = (v3256 & 4294967292u);
                            uint v3258 = (v814 + v3257);
                            uint v3259 = min(v3258, 2147483584u);
                            float4 v3260 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3259)), 0.0f, 0.0f, 0.0f);
                            float v3261 = v3260.x;
                            uint v3263 = (v3070 + 60u);
                            uint v3264 = (v3263 & 4294967292u);
                            uint v3265 = (v814 + v3264);
                            uint v3266 = min(v3265, 2147483584u);
                            float4 v3267 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3266)), 0.0f, 0.0f, 0.0f);
                            float v3268 = v3267.x;
                            float v3270 = (v2933 - v3103);
                            float v3271 = (v2932 - v3110);
                            float v3272 = (v2940 - v3117);
                            bool v3273 = (v3261 < 0.0f);
                            bool v3274 = (v3261 > 0.0f);
                            bool v3275 = (v3273 || v3274);
                            float v3280 = (v3177 * v3270);
                            float v3284 = (v3170 * v3270);
                            float v3288 = (v3163 * v3270);
                            uint v3289 = ((v3158 >> 2u) & 1u);
                            float v3290 = mad(v3205, v3271, v3280);
                            float v3291 = mad(v3198, v3271, v3284);
                            float v3292 = mad(v3191, v3271, v3288);
                            bool v3293 = (v3289 != 1u);
                            float v3294 = (v3275 ? v3261 : 9.99999975e-05f);
                            float v3295 = (v3294 + v3294);
                            float v3296 = mad(v3233, v3272, v3290);
                            float v3297 = mad(v3226, v3272, v3291);
                            float v3298 = mad(v3219, v3272, v3292);
                            float v3299 = (1.0f / v3295);
                            float v3300 = mad(v3254, v3296, 1.0f);
                            float v3303 = (4.0f * v3297);
                            float v3304 = (asfloat(0x80000000u) - v3261);
                            float v3305 = mad(v3304, v3297, v3300);
                            float v3306 = (v3305 * v3305);
                            float v3307 = mad(v3294, v3303, v3306);
                            float v3308 = sqrt(v3307);
                            float v3309 = (v3308 - v3305);
                            float v3310 = (v3309 * v3299);
                            bool v3311 = (v3309 == 0.0f);
                            bool v3312 = (v3299 == 0.0f);
                            bool v3313 = (v3311 || v3312);
                            v3314 = (v3313 ? 0.0f : v3310);
                            v3315 = asuint(v3314);
                            float v3316 = mad(v3314, v3261, 1.0f);
                            float v3317 = mad(v3314, v3268, 1.0f);
                            float v3318 = (1.0f / v3316);
                            float v3319 = (v3296 * v3318);
                            bool v3320 = (v3296 == 0.0f);
                            bool v3321 = (v3318 == 0.0f);
                            bool v3322 = (v3320 || v3321);
                            v3323 = (v3322 ? 0.0f : v3319);
                            v3324 = asuint(v3323);
                            float v3325 = mad(v3247, v3323, v3317);
                            float v3326 = (1.0f / v3325);
                            float v3327 = (v3298 * v3326);
                            bool v3328 = (v3298 == 0.0f);
                            bool v3329 = (v3326 == 0.0f);
                            bool v3330 = (v3328 || v3329);
                            v3331 = (v3330 ? 0.0f : v3327);
                            v3332 = asuint(v3331);
                            if (v3293) {
                                _t204 = 3337u;
                            } else {
                                _t204 = 3333u;
                            }
                            if (_t204 == 3333u)
                            {
                                uint v3334 = (2147483647u & v3332);
                                uint v3335 = (2147483647u & v3315);
                                uint v3336 = (2147483647u & v3324);
                                uint _t205 = v3336;
                                uint _t206 = v3335;
                                uint _t207 = v3334;
                                v3344 = _t205;
                                v3345 = _t206;
                                v3346 = _t207;
                                _t204 = 3343u;
                            }
                            if (_t204 == 3337u)
                            {
                                float v3338 = (v3314 * v3314);
                                float v3339 = mad(v3323, v3323, v3338);
                                float v3340 = mad(v3331, v3331, v3339);
                                float v3341 = sqrt(v3340);
                                uint v3342 = asuint(v3341);
                                uint _t208 = v3342;
                                uint _t209 = v3342;
                                uint _t210 = v3342;
                                v3344 = _t208;
                                v3345 = _t209;
                                v3346 = _t210;
                                _t204 = 3343u;
                            }
                            if (_t204 == 3343u)
                            {
                                v3347 = (v3071 ^ v3059);
                                float v3348 = asfloat(v3346);
                                float v3349 = (asfloat(0x80000000u) - v3348);
                                float v3350 = mad(v3184, v3349, v3184);
                                float v3351 = saturate(v3350);
                                float v3352 = asfloat(v3345);
                                float v3353 = (asfloat(0x80000000u) - v3352);
                                float v3354 = mad(v3212, v3353, v3212);
                                float v3355 = saturate(v3354);
                                uint v3356 = (v3126 >> 16u);
                                float v3357 = asfloat(v3344);
                                float v3358 = (asfloat(0x80000000u) - v3357);
                                float v3359 = mad(v3240, v3358, v3240);
                                float v3360 = saturate(v3359);
                                uint16_t v3361 = uint16_t(v3356);
                                float16_t v3362 = asfloat16(v3361);
                                float v3363 = float(v3362);
                                float v3364 = log2(v3351);
                                uint v3365 = (v3065 + 6u);
                                uint16_t v3366 = uint16_t(v3126);
                                float16_t v3367 = asfloat16(v3366);
                                float v3368 = float(v3367);
                                uint v3369 = (v3365 << 4u);
                                uint v3370 = (v3158 >> 16u);
                                float v3371 = log2(v3355);
                                uint v3372 = (v3369 | 12u);
                                uint16_t v3373 = uint16_t(v3370);
                                float16_t v3374 = asfloat16(v3373);
                                float v3375 = float(v3374);
                                uint v3376 = (v3372 & 4294967292u);
                                uint v3377 = (v814 + v3376);
                                uint v3378 = min(v3377, 2147483584u);
                                float4 v3379 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3378)), 0.0f, 0.0f, 0.0f);
                                float v3380 = v3379.x;
                                uint v3382 = asuint(v3380);
                                uint v3383 = (v3142 >> 16u);
                                float v3384 = log2(v3360);
                                float v3385 = (v3363 * v3364);
                                bool v3386 = (v3363 == 0.0f);
                                bool v3387 = (v3364 == 0.0f);
                                bool v3388 = (v3386 || v3387);
                                float v3389 = (v3388 ? 0.0f : v3385);
                                float v3390 = (v3368 * v3371);
                                bool v3391 = (v3368 == 0.0f);
                                bool v3392 = (v3371 == 0.0f);
                                bool v3393 = (v3391 || v3392);
                                float v3394 = (v3393 ? 0.0f : v3390);
                                float v3395 = exp2(v3389);
                                float v3396 = saturate(v3395);
                                float v3397 = (v3375 * v3384);
                                bool v3398 = (v3375 == 0.0f);
                                bool v3399 = (v3384 == 0.0f);
                                bool v3400 = (v3398 || v3399);
                                float v3401 = (v3400 ? 0.0f : v3397);
                                float v3402 = exp2(v3394);
                                float v3403 = saturate(v3402);
                                uint16_t v3404 = uint16_t(v3142);
                                float16_t v3405 = asfloat16(v3404);
                                v3406 = float(v3405);
                                float v3409 = (0.00392156886f * v3396);
                                float v3410 = exp2(v3401);
                                float v3411 = saturate(v3410);
                                uint16_t v3412 = uint16_t(v3383);
                                float16_t v3413 = asfloat16(v3412);
                                v3414 = float(v3413);
                                uint v3415 = (v3382 & 255u);
                                float v3416 = float(v3415);
                                bool v3417 = (0.0f == v3406);
                                float v3422 = (v3409 * v3403);
                                bool v3423 = (10000.0f <= v3414);
                                float v3428 = (v3422 * v3411);
                                uint v3429 = (v3065 + 4u);
                                v3434 = (v3416 * v3428);
                                v3435 = (v3429 << 4u);
                                bool v3436 = (v3423 || v3417);
                                if (v3436) {
                                    _t204 = 3537u;
                                } else {
                                    _t204 = 3437u;
                                }
                            }
                            if (_t204 == 3437u)
                            {
                                uint v3438 = (v3435 & 4294967292u);
                                uint v3439 = (v814 + v3438);
                                uint v3440 = min(v3439, 2147483584u);
                                float4 v3441 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3440)), 0.0f, 0.0f, 0.0f);
                                float v3442 = v3441.x;
                                uint v3444 = asuint(v3442);
                                uint v3445 = (v3435 + 4u);
                                uint v3446 = (v3445 & 4294967292u);
                                uint v3447 = (v814 + v3446);
                                uint v3448 = min(v3447, 2147483584u);
                                float4 v3449 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3448)), 0.0f, 0.0f, 0.0f);
                                float v3450 = v3449.x;
                                uint v3452 = asuint(v3450);
                                uint v3453 = (v3435 + 12u);
                                uint v3454 = (v3453 & 4294967292u);
                                uint v3455 = (v814 + v3454);
                                uint v3456 = min(v3455, 2147483584u);
                                float4 v3457 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3456)), 0.0f, 0.0f, 0.0f);
                                float v3458 = v3457.x;
                                uint v3460 = asuint(v3458);
                                uint v3461 = (v3452 >> 16u);
                                uint v3462 = (v3460 >> 16u);
                                uint v3463 = (v3444 >> 16u);
                                uint16_t v3464 = uint16_t(v3460);
                                float16_t v3465 = asfloat16(v3464);
                                float v3466 = float(v3465);
                                uint16_t v3467 = uint16_t(v3452);
                                float16_t v3468 = asfloat16(v3467);
                                float v3469 = float(v3468);
                                uint16_t v3470 = uint16_t(v3444);
                                float16_t v3471 = asfloat16(v3470);
                                float v3472 = float(v3471);
                                uint16_t v3473 = uint16_t(v3463);
                                float16_t v3474 = asfloat16(v3473);
                                float v3475 = float(v3474);
                                uint16_t v3476 = uint16_t(v3461);
                                float16_t v3477 = asfloat16(v3476);
                                float v3478 = float(v3477);
                                uint16_t v3479 = uint16_t(v3462);
                                float16_t v3480 = asfloat16(v3479);
                                float v3481 = float(v3480);
                                float v3482 = mad(v3466, v3323, v3469);
                                float v3483 = mad(v3475, v3331, v3472);
                                float v3484 = mad(v3481, v3314, v3478);
                                uint v3492 = asuint(asfloat(h_t252_5));
                                uint v3493 = min(v3492, NULL_SLOT);
                                float4 v3498 = h_Texture3D_float4(v3493).SampleLevel(s4, float3(v3483, v3484, v3482), 0.0f);
                                float v3499 = v3498.x;
                                float v3500 = (-1.0f + v3434);
                                float v3501 = mad(v3499, v3414, v3406);
                                float v3502 = saturate(v3501);
                                float v3503 = (1.0f / v3502);
                                uint v3504 = asuint(v3503);
                                float v3505 = (v3500 + v3502);
                                uint v3506 = (2147483647u & v3504);
                                uint v3507 = (v3504 >> 23u);
                                uint v3508 = (v3507 & 255u);
                                uint v3509 = (v3504 & 8388607u);
                                uint v3510 = (v3504 >> 31u);
                                bool v3511 = (v3508 == 0u);
                                bool v3512 = (v3508 == 255u);
                                bool v3513 = (v3509 == 0u);
                                uint v3514 = (v3504 & 4194304u);
                                bool v3515 = (v3514 != 0u);
                                uint v3516 = (v3513 ? 6u : 7u);
                                uint v3517 = (v3511 ? v3516 : 8u);
                                uint v3518 = (v3512 ? 9u : v3517);
                                uint v3519 = (11u - v3518);
                                bool v3520 = (v3510 != 0u);
                                uint v3521 = (v3520 ? v3519 : v3518);
                                uint v3522 = (v3515 ? 1u : 0u);
                                bool v3523 = (v3509 != 0u);
                                bool v3524 = (v3523 && v3512);
                                uint v3525 = (v3524 ? v3522 : v3521);
                                uint v3526 = (516u >> v3525);
                                uint v3527 = (v3526 & 1u);
                                bool v3528 = (v3527 != 0u);
                                uint v3529 = (v3528 ? v3506 : v3504);
                                float v3530 = asfloat(v3529);
                                float v3535 = (v3530 * v3505);
                                float v3536 = saturate(v3535);
                                v3539 = v3536;
                                _t204 = 3538u;
                            }
                            if (_t204 == 3537u)
                            {
                                v3539 = v3434;
                                _t204 = 3538u;
                            }
                            if (_t204 == 3538u)
                            {
                                uint v3540 = (v3065 + 5u);
                                uint v3541 = (v3435 + 8u);
                                uint v3542 = (v3540 << 4u);
                                v3547 = (v3085 * v3539);
                                uint v3549 = (v3542 | 12u);
                                v3553 = (v3087 * v3539);
                                v3558 = (v3089 * v3539);
                                v3563 = (v3093 * v3539);
                                v3567 = (v3095 * v3539);
                                v3571 = (v3097 * v3539);
                                float v3578 = max(v3547, v3553);
                                v3586 = max(v3578, v3558);
                                uint16_t v3587 = uint16_t(v3134);
                                float16_t v3588 = asfloat16(v3587);
                                float v3589 = float(v3588);
                                uint v3590 = (v3541 & 4294967292u);
                                uint v3591 = (v814 + v3590);
                                uint v3592 = min(v3591, 2147483584u);
                                float4 v3593 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3592)), 0.0f, 0.0f, 0.0f);
                                float v3594 = v3593.x;
                                uint v3596 = asuint(v3594);
                                uint v3597 = (v3549 & 4294967292u);
                                uint v3598 = (v814 + v3597);
                                uint v3599 = min(v3598, 2147483584u);
                                float4 v3600 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3599)), 0.0f, 0.0f, 0.0f);
                                float v3601 = v3600.x;
                                uint v3603 = asuint(v3601);
                                uint v3604 = (v3150 >> 8u);
                                uint v3605 = (v3604 & 255u);
                                float v3606 = float(v3605);
                                uint v3607 = (v3150 & 255u);
                                float v3608 = float(v3607);
                                uint v3609 = ((v3158 >> 3u) & 31u);
                                uint v3610 = (v3150 >> 16u);
                                uint v3611 = ((v3158 >> 8u) & 31u);
                                uint v3612 = (v3609 & 255u);
                                float v3613 = float(v3612);
                                uint16_t v3614 = uint16_t(v3610);
                                float16_t v3615 = asfloat16(v3614);
                                float v3616 = float(v3615);
                                float v3619 = (0.00392156886f * v3608);
                                uint v3620 = (v3611 & 255u);
                                float v3621 = float(v3620);
                                float v3624 = (0.00392156886f * v3606);
                                v3629 = (v3589 * v3586);
                                v3632 = (0.0322580636f * v3613);
                                v3636 = (v3616 * v3586);
                                v3639 = (0.0322580636f * v3621);
                                v3643 = (v3624 * v3586);
                                v3647 = (v3619 * v3586);
                                uint v3648 = ((v3158 >> 0u) & 3u);
                                uint16_t v3649 = uint16_t(v3596);
                                float16_t v3650 = asfloat16(v3649);
                                float v3651 = float(v3650);
                                uint v3652 = (v3603 >> 16u);
                                uint16_t v3653 = uint16_t(v3603);
                                float16_t v3654 = asfloat16(v3653);
                                float v3655 = float(v3654);
                                uint16_t v3656 = uint16_t(v3652);
                                float16_t v3657 = asfloat16(v3656);
                                float v3658 = float(v3657);
                                bool v3659 = (v3648 == 0u);
                                v3663 = (v3655 * v3586);
                                v3667 = (v3658 * v3586);
                                v3671 = (v3651 * v3586);
                                if (v3659) {
                                    _t204 = 3783u;
                                } else {
                                    _t204 = 3672u;
                                }
                            }
                            if (_t204 == 3672u)
                            {
                                float v3673 = (1.0f - v3434);
                                float v3674 = asfloat(v3047);
                                float v3675 = (v3547 - v3674);
                                float v3676 = asfloat(v3046);
                                float v3677 = (v3553 - v3676);
                                float v3678 = asfloat(v3045);
                                float v3679 = (v3558 - v3678);
                                float v3680 = (v3563 - v3037);
                                float v3681 = (v3567 - v3036);
                                float v3682 = (v3571 - v3038);
                                float v3683 = (v3629 - v3057);
                                float v3684 = (v3636 - v3048);
                                float v3685 = (v3643 - v3051);
                                float v3686 = (v3647 - v3050);
                                float v3687 = (v3667 - v3053);
                                float v3688 = (v3663 - v3052);
                                float v3689 = (v3671 - v3054);
                                float v3690 = (v3586 - v3056);
                                float v3695 = (v3675 * v3434);
                                float v3699 = (v3677 * v3434);
                                float v3703 = (v3679 * v3434);
                                float v3704 = asfloat(v3044);
                                float v3709 = (v3673 * v3704);
                                uint v3710 = asuint(v3709);
                                float v3711 = asfloat(v3043);
                                float v3715 = (v3673 * v3711);
                                uint v3716 = asuint(v3715);
                                float v3717 = asfloat(v3042);
                                float v3721 = (v3673 * v3717);
                                uint v3722 = asuint(v3721);
                                float v3726 = (v3673 * v3041);
                                float v3730 = (v3673 * v3040);
                                float v3734 = (v3673 * v3039);
                                float v3738 = (v3673 * v3049);
                                float v3742 = (v3680 * v3434);
                                float v3746 = (v3681 * v3434);
                                float v3750 = (v3682 * v3434);
                                float v3754 = (v3683 * v3434);
                                float v3758 = (v3684 * v3434);
                                float v3762 = (v3685 * v3434);
                                float v3766 = (v3686 * v3434);
                                float v3770 = (v3687 * v3434);
                                float v3774 = (v3688 * v3434);
                                float v3778 = (v3689 * v3434);
                                float v3782 = (v3690 * v3434);
                                float _t211 = v3734;
                                float _t212 = v3730;
                                float _t213 = v3726;
                                uint _t214 = v3722;
                                uint _t215 = v3716;
                                uint _t216 = v3710;
                                float _t217 = v3738;
                                float _t218 = v3742;
                                float _t219 = v3746;
                                float _t220 = v3750;
                                float _t221 = v3782;
                                float _t222 = v3699;
                                float _t223 = v3703;
                                float _t224 = v3695;
                                float _t225 = v3754;
                                float _t226 = v3758;
                                float _t227 = v3762;
                                float _t228 = v3766;
                                float _t229 = v3774;
                                float _t230 = v3770;
                                float _t231 = v3778;
                                v3785 = _t211;
                                v3786 = _t212;
                                v3787 = _t213;
                                v3788 = _t214;
                                v3789 = _t215;
                                v3790 = _t216;
                                v3791 = _t217;
                                v3792 = _t218;
                                v3793 = _t219;
                                v3794 = _t220;
                                v3795 = _t221;
                                v3796 = _t222;
                                v3797 = _t223;
                                v3798 = _t224;
                                v3799 = _t225;
                                v3800 = _t226;
                                v3801 = _t227;
                                v3802 = _t228;
                                v3803 = _t229;
                                v3804 = _t230;
                                v3805 = _t231;
                                _t204 = 3784u;
                            }
                            if (_t204 == 3783u)
                            {
                                float _t232 = v3039;
                                float _t233 = v3040;
                                float _t234 = v3041;
                                uint _t235 = v3042;
                                uint _t236 = v3043;
                                uint _t237 = v3044;
                                float _t238 = v3049;
                                float _t239 = v3563;
                                float _t240 = v3567;
                                float _t241 = v3571;
                                float _t242 = v3586;
                                float _t243 = v3553;
                                float _t244 = v3558;
                                float _t245 = v3547;
                                float _t246 = v3629;
                                float _t247 = v3636;
                                float _t248 = v3643;
                                float _t249 = v3647;
                                float _t250 = v3663;
                                float _t251 = v3667;
                                float _t252 = v3671;
                                v3785 = _t232;
                                v3786 = _t233;
                                v3787 = _t234;
                                v3788 = _t235;
                                v3789 = _t236;
                                v3790 = _t237;
                                v3791 = _t238;
                                v3792 = _t239;
                                v3793 = _t240;
                                v3794 = _t241;
                                v3795 = _t242;
                                v3796 = _t243;
                                v3797 = _t244;
                                v3798 = _t245;
                                v3799 = _t246;
                                v3800 = _t247;
                                v3801 = _t248;
                                v3802 = _t249;
                                v3803 = _t250;
                                v3804 = _t251;
                                v3805 = _t252;
                                _t204 = 3784u;
                            }
                            if (_t204 == 3784u)
                            {
                                float v3806 = asfloat(v3045);
                                float v3807 = (v3806 + v3797);
                                v3808 = asuint(v3807);
                                float v3809 = asfloat(v3046);
                                float v3810 = (v3809 + v3796);
                                v3811 = asuint(v3810);
                                float v3812 = (v3055 - v3632);
                                float v3813 = (v3632 - v3055);
                                float v3814 = asfloat(v3047);
                                float v3815 = (v3814 + v3798);
                                v3816 = asuint(v3815);
                                v3817 = (v3052 + v3803);
                                v3818 = (v3053 + v3804);
                                v3819 = (v3054 + v3805);
                                float v3820 = mad(v3639, v3812, v3813);
                                v3821 = (v3051 + v3801);
                                v3822 = (v3050 + v3802);
                                v3823 = (v3057 + v3799);
                                v3824 = (v3048 + v3800);
                                v3825 = (v3038 + v3794);
                                v3826 = (v3036 + v3793);
                                v3827 = (v3037 + v3792);
                                v3828 = (v3795 + v3056);
                                v3829 = mad(v3820, v3434, v3055);
                                bool v3830 = (v3059 == v3071);
                                if (v3830) {
                                    break;
                                } else {
                                    _t204 = 3831u;
                                }
                            }
                            if (_t204 == 3831u)
                            {
                                uint v3832 = (v3035 + 1u);
                                bool v3833 = (v3832 < 65536u);
                                if (v3833) {
                                    uint _t253 = v3832;
                                    float _t254 = v3826;
                                    float _t255 = v3827;
                                    float _t256 = v3825;
                                    float _t257 = v3785;
                                    float _t258 = v3786;
                                    float _t259 = v3787;
                                    uint _t260 = v3788;
                                    uint _t261 = v3789;
                                    uint _t262 = v3790;
                                    uint _t263 = v3808;
                                    uint _t264 = v3811;
                                    uint _t265 = v3816;
                                    float _t266 = v3824;
                                    float _t267 = v3791;
                                    float _t268 = v3822;
                                    float _t269 = v3821;
                                    float _t270 = v3817;
                                    float _t271 = v3818;
                                    float _t272 = v3819;
                                    float _t273 = v3829;
                                    float _t274 = v3828;
                                    float _t275 = v3823;
                                    uint _t276 = v3347;
                                    v3035 = _t253;
                                    v3036 = _t254;
                                    v3037 = _t255;
                                    v3038 = _t256;
                                    v3039 = _t257;
                                    v3040 = _t258;
                                    v3041 = _t259;
                                    v3042 = _t260;
                                    v3043 = _t261;
                                    v3044 = _t262;
                                    v3045 = _t263;
                                    v3046 = _t264;
                                    v3047 = _t265;
                                    v3048 = _t266;
                                    v3049 = _t267;
                                    v3050 = _t268;
                                    v3051 = _t269;
                                    v3052 = _t270;
                                    v3053 = _t271;
                                    v3054 = _t272;
                                    v3055 = _t273;
                                    v3056 = _t274;
                                    v3057 = _t275;
                                    v3058 = _t276;
                                    continue;
                                } else {
                                    return;
                                }
                            }
                        }
                        _t179 = 3834u;
                    }
                    if (_t179 == 3834u)
                    {
                        float _t277 = v3826;
                        float _t278 = v3827;
                        float _t279 = v3825;
                        float _t280 = v3785;
                        float _t281 = v3786;
                        float _t282 = v3787;
                        uint _t283 = v3788;
                        uint _t284 = v3789;
                        uint _t285 = v3790;
                        uint _t286 = v3808;
                        uint _t287 = v3811;
                        uint _t288 = v3816;
                        float _t289 = v3824;
                        float _t290 = v3791;
                        float _t291 = v3822;
                        float _t292 = v3821;
                        float _t293 = v3817;
                        float _t294 = v3818;
                        float _t295 = v3819;
                        float _t296 = v3829;
                        float _t297 = v3828;
                        float _t298 = v3823;
                        v3837 = _t277;
                        v3838 = _t278;
                        v3839 = _t279;
                        v3840 = _t280;
                        v3841 = _t281;
                        v3842 = _t282;
                        v3843 = _t283;
                        v3844 = _t284;
                        v3845 = _t285;
                        v3846 = _t286;
                        v3847 = _t287;
                        v3848 = _t288;
                        v3849 = _t289;
                        v3850 = _t290;
                        v3851 = _t291;
                        v3852 = _t292;
                        v3853 = _t293;
                        v3854 = _t294;
                        v3855 = _t295;
                        v3856 = _t296;
                        v3857 = _t297;
                        v3858 = _t298;
                        _t179 = 3836u;
                    }
                    if (_t179 == 3835u)
                    {
                        float _t299 = v3004;
                        float _t300 = v3005;
                        float _t301 = v3006;
                        float _t302 = v3007;
                        float _t303 = v3008;
                        float _t304 = v3009;
                        uint _t305 = v3010;
                        uint _t306 = v3011;
                        uint _t307 = v3012;
                        uint _t308 = v3013;
                        uint _t309 = v3014;
                        uint _t310 = v3015;
                        float _t311 = v3016;
                        float _t312 = v3017;
                        float _t313 = v3018;
                        float _t314 = v3019;
                        float _t315 = v3020;
                        float _t316 = v3021;
                        float _t317 = v3022;
                        float _t318 = v3023;
                        float _t319 = v3024;
                        float _t320 = v3025;
                        v3837 = _t299;
                        v3838 = _t300;
                        v3839 = _t301;
                        v3840 = _t302;
                        v3841 = _t303;
                        v3842 = _t304;
                        v3843 = _t305;
                        v3844 = _t306;
                        v3845 = _t307;
                        v3846 = _t308;
                        v3847 = _t309;
                        v3848 = _t310;
                        v3849 = _t311;
                        v3850 = _t312;
                        v3851 = _t313;
                        v3852 = _t314;
                        v3853 = _t315;
                        v3854 = _t316;
                        v3855 = _t317;
                        v3856 = _t318;
                        v3857 = _t319;
                        v3858 = _t320;
                        _t179 = 3836u;
                    }
                    if (_t179 == 3836u)
                    {
                        v3859 = (v3027 + 1u);
                        bool v3860 = (v3859 > v2999);
                        if (v3860) {
                            break;
                        } else {
                            _t179 = 3861u;
                        }
                    }
                    if (_t179 == 3861u)
                    {
                        uint v3862 = (v3003 + 1u);
                        bool v3863 = (v3862 < 65536u);
                        if (v3863) {
                            uint _t321 = v3862;
                            float _t322 = v3837;
                            float _t323 = v3838;
                            float _t324 = v3839;
                            float _t325 = v3840;
                            float _t326 = v3841;
                            float _t327 = v3842;
                            uint _t328 = v3843;
                            uint _t329 = v3844;
                            uint _t330 = v3845;
                            uint _t331 = v3846;
                            uint _t332 = v3847;
                            uint _t333 = v3848;
                            float _t334 = v3849;
                            float _t335 = v3850;
                            float _t336 = v3851;
                            float _t337 = v3852;
                            float _t338 = v3853;
                            float _t339 = v3854;
                            float _t340 = v3855;
                            float _t341 = v3856;
                            float _t342 = v3857;
                            float _t343 = v3858;
                            uint _t344 = v3859;
                            v3003 = _t321;
                            v3004 = _t322;
                            v3005 = _t323;
                            v3006 = _t324;
                            v3007 = _t325;
                            v3008 = _t326;
                            v3009 = _t327;
                            v3010 = _t328;
                            v3011 = _t329;
                            v3012 = _t330;
                            v3013 = _t331;
                            v3014 = _t332;
                            v3015 = _t333;
                            v3016 = _t334;
                            v3017 = _t335;
                            v3018 = _t336;
                            v3019 = _t337;
                            v3020 = _t338;
                            v3021 = _t339;
                            v3022 = _t340;
                            v3023 = _t341;
                            v3024 = _t342;
                            v3025 = _t343;
                            v3026 = _t344;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t42 = 3864u;
            }
            if (_t42 == 3864u)
            {
                float _t345 = v3837;
                float _t346 = v3838;
                float _t347 = v3839;
                float _t348 = v3840;
                float _t349 = v3841;
                float _t350 = v3842;
                uint _t351 = v3843;
                uint _t352 = v3844;
                uint _t353 = v3845;
                uint _t354 = v3846;
                uint _t355 = v3847;
                uint _t356 = v3848;
                float _t357 = v3849;
                float _t358 = v3850;
                float _t359 = v3851;
                float _t360 = v3852;
                float _t361 = v3853;
                float _t362 = v3854;
                float _t363 = v3855;
                float _t364 = v3856;
                float _t365 = v3857;
                float _t366 = v3858;
                v3868 = _t345;
                v3869 = _t346;
                v3870 = _t347;
                v3871 = _t348;
                v3872 = _t349;
                v3873 = _t350;
                v3874 = _t351;
                v3875 = _t352;
                v3876 = _t353;
                v3877 = _t354;
                v3878 = _t355;
                v3879 = _t356;
                v3880 = _t357;
                v3881 = _t358;
                v3882 = _t359;
                v3883 = _t360;
                v3884 = _t361;
                v3885 = _t362;
                v3886 = _t363;
                v3887 = _t364;
                v3888 = _t365;
                v3889 = _t366;
                _t42 = 3867u;
            }
            if (_t42 == 3865u)
            {
                float _t367 = v2917;
                float _t368 = v2918;
                float _t369 = v2919;
                float _t370 = v1669;
                float _t371 = v1664;
                float _t372 = v1659;
                uint _t373 = v2667;
                uint _t374 = v2668;
                uint _t375 = v2669;
                uint _t376 = v2920;
                uint _t377 = v2922;
                uint _t378 = v2923;
                float _t379 = v2941;
                float _t380 = v2925;
                float _t381 = v2926;
                float _t382 = v2927;
                float _t383 = v2928;
                float _t384 = v2929;
                float _t385 = v2969;
                float _t386 = 0.0f;
                float _t387 = v2930;
                float _t388 = v2930;
                v3868 = _t367;
                v3869 = _t368;
                v3870 = _t369;
                v3871 = _t370;
                v3872 = _t371;
                v3873 = _t372;
                v3874 = _t373;
                v3875 = _t374;
                v3876 = _t375;
                v3877 = _t376;
                v3878 = _t377;
                v3879 = _t378;
                v3880 = _t379;
                v3881 = _t380;
                v3882 = _t381;
                v3883 = _t382;
                v3884 = _t383;
                v3885 = _t384;
                v3886 = _t385;
                v3887 = _t386;
                v3888 = _t387;
                v3889 = _t388;
                _t42 = 3867u;
            }
            if (_t42 == 3866u)
            {
                float _t389 = v2917;
                float _t390 = v2918;
                float _t391 = v2919;
                float _t392 = v1669;
                float _t393 = v1664;
                float _t394 = v1659;
                uint _t395 = v2667;
                uint _t396 = v2668;
                uint _t397 = v2669;
                uint _t398 = v2920;
                uint _t399 = v2922;
                uint _t400 = v2923;
                float _t401 = v2941;
                float _t402 = v2925;
                float _t403 = v2926;
                float _t404 = v2927;
                float _t405 = v2928;
                float _t406 = v2929;
                float _t407 = v2969;
                float _t408 = 0.0f;
                float _t409 = v2930;
                float _t410 = v2930;
                v3868 = _t389;
                v3869 = _t390;
                v3870 = _t391;
                v3871 = _t392;
                v3872 = _t393;
                v3873 = _t394;
                v3874 = _t395;
                v3875 = _t396;
                v3876 = _t397;
                v3877 = _t398;
                v3878 = _t399;
                v3879 = _t400;
                v3880 = _t401;
                v3881 = _t402;
                v3882 = _t403;
                v3883 = _t404;
                v3884 = _t405;
                v3885 = _t406;
                v3886 = _t407;
                v3887 = _t408;
                v3888 = _t409;
                v3889 = _t410;
                _t42 = 3867u;
            }
            if (_t42 == 3867u)
            {
                bool v3890 = (0.0f < v3888);
                float v3891 = (1.0f / v3888);
                float v3892 = (v3890 ? v3891 : v3888);
                float v3893 = (v3892 * v3880);
                bool v3894 = (v3892 == 0.0f);
                bool v3895 = (v3880 == 0.0f);
                bool v3896 = (v3894 || v3895);
                float v3897 = (v3896 ? 0.0f : v3893);
                v3898 = (v3890 ? v3897 : v3880);
                float v3899 = (v3892 * v3889);
                bool v3900 = (v3889 == 0.0f);
                bool v3901 = (v3894 || v3900);
                float v3902 = (v3901 ? 0.0f : v3899);
                v3903 = (v3890 ? v3902 : 1.0f);
                float v3904 = (v3891 * v3886);
                bool v3905 = (v3886 == 0.0f);
                bool v3906 = (v3894 || v3905);
                float v3907 = (v3906 ? 0.0f : v3904);
                v3908 = (v3890 ? v3907 : v3886);
                float v3909 = (v3891 * v3885);
                bool v3910 = (v3885 == 0.0f);
                bool v3911 = (v3894 || v3910);
                float v3912 = (v3911 ? 0.0f : v3909);
                v3913 = (v3890 ? v3912 : v3885);
                float v3914 = (v3892 * v3884);
                bool v3915 = (v3884 == 0.0f);
                bool v3916 = (v3894 || v3915);
                float v3917 = (v3916 ? 0.0f : v3914);
                v3918 = (v3890 ? v3917 : v3884);
                float v3919 = (v3892 * v3882);
                bool v3920 = (v3882 == 0.0f);
                bool v3921 = (v3894 || v3920);
                float v3922 = (v3921 ? 0.0f : v3919);
                v3923 = (v3890 ? v3922 : v3882);
                float v3924 = (v3892 * v3883);
                bool v3925 = (v3883 == 0.0f);
                bool v3926 = (v3894 || v3925);
                float v3927 = (v3926 ? 0.0f : v3924);
                v3928 = (v3890 ? v3927 : v3883);
                float v3929 = (v3892 * v3881);
                bool v3930 = (v3881 == 0.0f);
                bool v3931 = (v3894 || v3930);
                float v3932 = (v3931 ? 0.0f : v3929);
                v3933 = (v3890 ? v3932 : v3881);
                float v3934 = mad(v2945, v1285, v2947);
                v3935 = saturate(v3934);
                bool v3936 = (1.0f > v3935);
                if (v3936) {
                    _t42 = 3938u;
                } else {
                    _t42 = 3937u;
                }
            }
            if (_t42 == 3937u)
            {
                float _t411 = v3868;
                float _t412 = v3869;
                float _t413 = v3870;
                uint _t414 = v3877;
                uint _t415 = v3878;
                uint _t416 = v3879;
                v4189 = _t411;
                v4190 = _t412;
                v4191 = _t413;
                v4192 = _t414;
                v4193 = _t415;
                v4194 = _t416;
                _t42 = 4188u;
            }
            if (_t42 == 3938u)
            {
                bool v3939 = (0.0f < v3913);
                bool v3940 = (0.0f > v3913);
                bool v3941 = (v3939 || v3940);
                bool v3942 = (0.0f < v3918);
                bool v3943 = (0.0f > v3918);
                bool v3944 = (v3942 || v3943);
                bool v3945 = (v3941 != true);
                bool v3946 = (v3944 ? v3945 : true);
                if (v3946) {
                    _t42 = 4187u;
                } else {
                    _t42 = 3947u;
                }
            }
            if (_t42 == 3947u)
            {
                float v3948 = (1.0f / v3918);
                uint v3949 = (v31 + 480u);
                uint v3950 = min(v3949, 2147483584u);
                float4 v3951 = asfloat(h_ByteAddressBuffer(v32).Load4(v3950));
                float v3952 = v3951.z;
                float v3954 = v3951.w;
                float v3959 = (v3952 * v1306);
                uint v3960 = (v2951 * 3u);
                float v3963 = (v3952 * v1305);
                uint v3964 = uint(int(v3960) >> int(31u));
                float v3969 = (v3954 * v1307);
                uint64_t v3970 = uint64_t(v3960);
                uint64_t v3971 = uint64_t(v3964);
                uint64_t v3972 = (v3971 << 32ull);
                uint64_t v3973 = (v3970 | v3972);
                uint64_t v3974 = (v3973 << 2ull);
                uint v3975 = uint(v3974);
                float v3976 = (v2957 * v3908);
                bool v3977 = (v2957 == 0.0f);
                bool v3978 = (v3908 == 0.0f);
                bool v3979 = (v3977 || v3978);
                float v3980 = (v3979 ? 0.0f : v3976);
                uint v3981 = (v3975 + 16u);
                uint v3982 = (v3981 >> 2u);
                bool v3983 = (v3982 > 74u);
                uint v3984 = (v3983 ? 74u : v3982);
                uint v3986 = g_code[v3984];
                uint v3988 = (v3960 + 1u);
                float v3989 = (v2952 + -1.0f);
                uint v3990 = uint(int(v3988) >> int(31u));
                float v3991 = (v2959 * v3908);
                bool v3992 = (v2959 == 0.0f);
                bool v3993 = (v3992 || v3978);
                float v3994 = (v3993 ? 0.0f : v3991);
                uint64_t v3995 = uint64_t(v3988);
                uint64_t v3996 = uint64_t(v3990);
                uint64_t v3997 = (v3996 << 32ull);
                uint64_t v3998 = (v3995 | v3997);
                uint64_t v3999 = (v3998 << 2ull);
                uint v4000 = uint(v3999);
                float v4001 = (v2961 * v3908);
                bool v4002 = (v2961 == 0.0f);
                bool v4003 = (v4002 || v3978);
                float v4004 = (v4003 ? 0.0f : v4001);
                float v4005 = (v3989 * v3980);
                bool v4006 = (v3989 == 0.0f);
                bool v4007 = (v3980 == 0.0f);
                bool v4008 = (v4006 || v4007);
                float v4009 = (v4008 ? 0.0f : v4005);
                uint v4010 = (v4000 + 16u);
                uint v4011 = (v4010 >> 2u);
                bool v4012 = (v4011 > 74u);
                uint v4013 = (v4012 ? 74u : v4011);
                uint v4015 = g_code[v4013];
                uint v4017 = (v3960 + 2u);
                float v4018 = (v3989 * v3994);
                bool v4019 = (v3994 == 0.0f);
                bool v4020 = (v4006 || v4019);
                float v4021 = (v4020 ? 0.0f : v4018);
                uint v4022 = uint(int(v4017) >> int(31u));
                float v4023 = (asfloat(0x80000000u) - v4009);
                float v4024 = mad(v3959, 4.0f, v4023);
                uint64_t v4025 = uint64_t(v4017);
                uint64_t v4026 = uint64_t(v4022);
                uint64_t v4027 = (v4026 << 32ull);
                uint64_t v4028 = (v4025 | v4027);
                uint64_t v4029 = (v4028 << 2ull);
                uint v4030 = uint(v4029);
                float v4031 = (v3989 * v4004);
                bool v4032 = (v4004 == 0.0f);
                bool v4033 = (v4006 || v4032);
                float v4034 = (v4033 ? 0.0f : v4031);
                float v4035 = (v2952 * v3980);
                bool v4036 = (v2952 == 0.0f);
                bool v4037 = (v4036 || v4007);
                float v4038 = (v4037 ? 0.0f : v4035);
                uint v4039 = (v4030 + 16u);
                uint v4040 = (v4039 >> 2u);
                bool v4041 = (v4040 > 74u);
                uint v4042 = (v4041 ? 74u : v4040);
                uint v4044 = g_code[v4042];
                uint v4046 = (v3960 + 3u);
                float v4047 = (v2952 * v3994);
                bool v4048 = (v4036 || v4019);
                float v4049 = (v4048 ? 0.0f : v4047);
                uint v4050 = uint(int(v4046) >> int(31u));
                float v4051 = (v2952 * v4004);
                bool v4052 = (v4036 || v4032);
                float v4053 = (v4052 ? 0.0f : v4051);
                uint64_t v4054 = uint64_t(v4046);
                uint64_t v4055 = uint64_t(v4050);
                uint64_t v4056 = (v4055 << 32ull);
                uint64_t v4057 = (v4054 | v4056);
                uint64_t v4058 = (v4057 << 2ull);
                uint v4059 = uint(v4058);
                float v4060 = (asfloat(0x80000000u) - v4038);
                float v4061 = mad(v3959, 4.0f, v4060);
                float v4062 = (asfloat(0x80000000u) - v4021);
                float v4063 = mad(v3963, 4.0f, v4062);
                uint v4064 = (v4059 + 16u);
                uint v4065 = (v4064 >> 2u);
                bool v4066 = (v4065 > 74u);
                uint v4067 = (v4066 ? 74u : v4065);
                uint v4069 = g_code[v4067];
                uint v4071 = (v3960 + 4u);
                float v4072 = (asfloat(0x80000000u) - v4049);
                float v4073 = mad(v3963, 4.0f, v4072);
                uint v4074 = uint(int(v4071) >> int(31u));
                float v4075 = (asfloat(0x80000000u) - v4034);
                float v4076 = mad(v3969, 4.0f, v4075);
                uint64_t v4077 = uint64_t(v4071);
                uint64_t v4078 = uint64_t(v4074);
                uint64_t v4079 = (v4078 << 32ull);
                uint64_t v4080 = (v4077 | v4079);
                uint64_t v4081 = (v4080 << 2ull);
                uint v4082 = uint(v4081);
                float v4083 = (asfloat(0x80000000u) - v4053);
                float v4084 = mad(v3969, 4.0f, v4083);
                uint v4085 = (v3960 + 5u);
                uint v4086 = (v4082 + 16u);
                uint v4087 = (v4086 >> 2u);
                bool v4088 = (v4087 > 74u);
                uint v4089 = (v4088 ? 74u : v4087);
                uint v4091 = g_code[v4089];
                uint v4093 = uint(int(v4085) >> int(31u));
                float v4094 = asfloat(v3986);
                float v4095 = mad(v4094, v3908, v4061);
                uint64_t v4096 = uint64_t(v4085);
                uint64_t v4097 = uint64_t(v4093);
                uint64_t v4098 = (v4097 << 32ull);
                uint64_t v4099 = (v4096 | v4098);
                uint64_t v4100 = (v4099 << 2ull);
                uint v4101 = uint(v4100);
                float v4102 = asfloat(v4015);
                float v4103 = mad(v4102, v3908, v4073);
                float v4104 = asfloat(v4044);
                float v4105 = mad(v4104, v3908, v4084);
                uint v4106 = (v4101 + 16u);
                uint v4107 = (v4106 >> 2u);
                bool v4108 = (v4107 > 74u);
                uint v4109 = (v4108 ? 74u : v4107);
                uint v4111 = g_code[v4109];
                float v4113 = asfloat(v4069);
                float v4114 = mad(v4113, v3908, v4024);
                float v4115 = asfloat(v4091);
                float v4116 = mad(v4115, v3908, v4063);
                float v4117 = asfloat(v4111);
                float v4118 = mad(v4117, v3908, v4076);
                uint v4126 = asuint(asfloat(h_t252_5));
                uint v4127 = min(v4126, NULL_SLOT);
                float4 v4132 = h_Texture3D_float4(v4127).SampleLevel(s4, float3(v4095, v4103, v4105), 0.0f);
                float v4133 = v4132.x;
                float4 v4134 = h_Texture3D_float4(v4127).SampleLevel(s4, float3(v4114, v4116, v4118), 0.0f);
                float v4135 = v4134.x;
                float v4136 = (v4133 - v3913);
                float v4137 = (v4135 - v4133);
                float v4138 = mad(v2952, v4137, v4136);
                float v4139 = (v4138 * v3948);
                bool v4140 = (v4138 == 0.0f);
                bool v4141 = (v3948 == 0.0f);
                bool v4142 = (v4140 || v4141);
                float v4143 = (v4142 ? 0.0f : v4139);
                float v4144 = saturate(v4143);
                float v4145 = (v4144 * v4144);
                float v4146 = (-2.0f * v4144);
                float v4147 = (v4146 + 3.0f);
                float v4152 = (v4145 * v4147);
                float v4153 = (asfloat(0x80000000u) - v4145);
                float v4154 = mad(v4153, v4147, 1.0f);
                float v4155 = mad(v4154, v3935, v4152);
                float v4156 = asfloat(v3879);
                float v4161 = (v4155 * v4156);
                uint v4162 = asuint(v4161);
                float v4163 = asfloat(v3878);
                float v4167 = (v4155 * v4163);
                uint v4168 = asuint(v4167);
                float v4169 = asfloat(v3877);
                float v4173 = (v4155 * v4169);
                uint v4174 = asuint(v4173);
                float v4178 = (v4155 * v3869);
                float v4182 = (v4155 * v3868);
                float v4186 = (v4155 * v3870);
                float _t417 = v4182;
                float _t418 = v4178;
                float _t419 = v4186;
                uint _t420 = v4174;
                uint _t421 = v4168;
                uint _t422 = v4162;
                v4189 = _t417;
                v4190 = _t418;
                v4191 = _t419;
                v4192 = _t420;
                v4193 = _t421;
                v4194 = _t422;
                _t42 = 4188u;
            }
            if (_t42 == 4187u)
            {
                float _t423 = v3868;
                float _t424 = v3869;
                float _t425 = v3870;
                uint _t426 = v3877;
                uint _t427 = v3878;
                uint _t428 = v3879;
                v4189 = _t423;
                v4190 = _t424;
                v4191 = _t425;
                v4192 = _t426;
                v4193 = _t427;
                v4194 = _t428;
                _t42 = 4188u;
            }
            if (_t42 == 4188u)
            {
                uint v4202 = asuint(asfloat(h_t252_29));
                uint v4203 = (v4202 >> 31u);
                bool v4204 = (v4203 != 0u);
                uint v4205 = (v4204 ? HEAP_VIEW_SLOT : v4202);
                uint v4206 = (v4202 << 4u);
                v4207 = (v4204 ? v4206 : 0u);
                v4208 = min(v4205, NULL_SLOT);
                uint v4211 = (v4207 + 528u);
                uint v4212 = min(v4211, 2147483584u);
                float4 v4213 = asfloat(h_ByteAddressBuffer(v4208).Load4(v4212));
                float v4214 = v4213.x;
                float v4216 = v4213.y;
                float v4218 = v4213.z;
                float v4220 = v4213.w;
                uint v4222 = (v4207 + 544u);
                uint v4223 = min(v4222, 2147483584u);
                float4 v4224 = asfloat(h_ByteAddressBuffer(v4208).Load4(v4223));
                float v4225 = v4224.x;
                float v4227 = v4224.y;
                float v4229 = v4224.z;
                float v4231 = v4224.w;
                uint v4233 = (v4207 + 560u);
                uint v4234 = min(v4233, 2147483584u);
                float4 v4235 = asfloat(h_ByteAddressBuffer(v4208).Load4(v4234));
                float v4236 = v4235.x;
                float v4238 = v4235.y;
                float v4240 = v4235.z;
                float v4242 = v4235.w;
                float v4248 = (v4214 * v2933);
                float v4252 = (v4225 * v2933);
                float v4256 = (v4236 * v2933);
                float v4257 = mad(v4216, v2932, v4248);
                float v4258 = mad(v4227, v2932, v4252);
                float v4259 = mad(v4238, v2932, v4256);
                float v4260 = mad(v4218, v2940, v4257);
                float v4261 = mad(v4229, v2940, v4258);
                float v4262 = mad(v4240, v2940, v4259);
                v4263 = (v4220 + v4260);
                v4264 = (v4231 + v4261);
                v4265 = (v4242 + v4262);
                float v4266 = mad(v4263, 2.0f, -1.0f);
                uint v4267 = asuint(v4266);
                float v4268 = mad(v4264, 2.0f, -1.0f);
                uint v4269 = asuint(v4268);
                float v4270 = abs(v4266);
                bool v4271 = (v4270 > 1.0f);
                float v4272 = abs(v4268);
                bool v4273 = (v4272 > 1.0f);
                v4274 = (2147483647u & v4267);
                v4275 = (2147483647u & v4269);
                bool v4276 = (v4273 || v4271);
                if (v4276) {
                    _t42 = 4308u;
                } else {
                    _t42 = 4277u;
                }
            }
            if (_t42 == 4277u)
            {
                uint v4285 = asuint(asfloat(h_t252_11));
                uint v4286 = min(v4285, NULL_SLOT);
                float4 v4289 = h_Texture2D_float4(v4286).SampleLevel(s0, float2(v4263, v4264), 1.0f);
                float v4290 = v4289.x;
                float v4291 = v4289.y;
                float v4292 = v4289.z;
                uint v4293 = asuint(v4292);
                float v4294 = asfloat(v4274);
                float v4295 = asfloat(v4275);
                float v4302 = max(v4294, v4295);
                float v4303 = (-0.899999976f + v4302);
                float v4306 = (10.0f * v4303);
                float v4307 = saturate(v4306);
                float _t429 = v4307;
                float _t430 = v4290;
                float _t431 = v4291;
                uint _t432 = v4293;
                v4310 = _t429;
                v4311 = _t430;
                v4312 = _t431;
                v4313 = _t432;
                _t42 = 4309u;
            }
            if (_t42 == 4308u)
            {
                float _t433 = 1.0f;
                float _t434 = 0.0f;
                float _t435 = 0.0f;
                uint _t436 = 0u;
                v4310 = _t433;
                v4311 = _t434;
                v4312 = _t435;
                v4313 = _t436;
                _t42 = 4309u;
            }
            if (_t42 == 4309u)
            {
                float v4314 = (asfloat(0x80000000u) - v4311);
                float v4315 = mad(v4312, v4265, v4314);
                float v4320 = max(0.0f, v4315);
                float v4322 = asfloat(v4313);
                float v4328 = min(v4322, v4320);
                float v4331 = (-1.44269502f * v4328);
                uint v4332 = (v31 + 1088u);
                uint v4333 = min(v4332, 2147483584u);
                float4 v4334 = asfloat(h_ByteAddressBuffer(v32).Load4(v4333));
                float v4335 = v4334.y;
                float v4337 = v4334.z;
                uint v4339 = (v31 + 2960u);
                uint v4340 = min(v4339, 2147483584u);
                float4 v4341 = asfloat(h_ByteAddressBuffer(v32).Load4(v4340));
                float v4342 = v4341.z;
                float v4344 = v4341.w;
                float v4346 = exp2(v4331);
                uint v4347 = (v4207 + 48u);
                uint v4348 = min(v4347, 2147483584u);
                float4 v4349 = asfloat(h_ByteAddressBuffer(v4208).Load4(v4348));
                float v4350 = v4349.w;
                uint v4352 = asuint(v4350);
                float v4353 = (v4335 + v4346);
                float v4354 = mad(v1285, v4342, v4344);
                float v4355 = saturate(v4354);
                v4356 = (v4352 == 0u);
                v4357 = saturate(v4353);
                float v4358 = (1.0f - v4353);
                float v4359 = saturate(v4358);
                float v4360 = (v4355 * v3903);
                bool v4361 = (v4355 == 0.0f);
                v4362 = (v3903 == 0.0f);
                bool v4363 = (v4361 || v4362);
                v4364 = (v4363 ? 0.0f : v4360);
                float v4365 = (v4337 - v4357);
                v4370 = (v4359 * v4310);
                v4371 = mad(v4365, v4310, v4357);
                if (v4356) {
                    _t42 = 5674u;
                } else {
                    _t42 = 4372u;
                }
            }
            if (_t42 == 4372u)
            {
                bool v4373 = (v987 > v1297);
                if (v4373) {
                    _t42 = 4375u;
                } else {
                    _t42 = 4374u;
                }
            }
            if (_t42 == 4374u)
            {
                float _t437 = 1.0f;
                float _t438 = 1.0f;
                float _t439 = 1.0f;
                float _t440 = v3903;
                float _t441 = v3903;
                float _t442 = v3903;
                v5668 = _t437;
                v5669 = _t438;
                v5670 = _t439;
                v5671 = _t440;
                v5672 = _t441;
                v5673 = _t442;
                _t42 = 5667u;
            }
            if (_t42 == 4375u)
            {
                float v4376 = (-16.0f + v1285);
                float v4379 = (0.0714285746f * v4376);
                float v4380 = saturate(v4379);
                uint v4387 = asuint(asfloat(h_t252_0));
                uint v4388 = (v4387 >> 31u);
                bool v4389 = (v4388 != 0u);
                uint v4390 = (v4389 ? HEAP_VIEW_SLOT : v4387);
                uint v4391 = (v4387 << 4u);
                uint v4392 = min(v4390, NULL_SLOT);
                uint v4401 = asuint(asfloat(h_t253_30));
                uint v4402 = (v4389 ? v4391 : v4401);
                uint v4406 = (v4402 + 272u);
                float3 _cl7 = asfloat(h_ByteAddressBuffer(v4392).Load3(v4406));
                float v4408 = _cl7.x;
                float v4415 = _cl7.y;
                float v4422 = _cl7.z;
                uint v4424 = (v4207 + 448u);
                uint v4425 = min(v4424, 2147483584u);
                float4 v4426 = asfloat(h_ByteAddressBuffer(v4208).Load4(v4425));
                float v4427 = v4426.y;
                uint v4429 = asuint(v4427);
                uint v4430 = (v4207 + 368u);
                uint v4431 = min(v4430, 2147483584u);
                float4 v4432 = asfloat(h_ByteAddressBuffer(v4208).Load4(v4431));
                float v4433 = v4432.z;
                float v4435 = (asfloat(0x80000000u) - v4415);
                float v4436 = (v937 * v4435);
                bool v4437 = (v4435 == 0.0f);
                bool v4438 = (v1021 || v4437);
                float v4439 = (v4438 ? 0.0f : v4436);
                v4440 = (v4429 != 0u);
                float v4441 = (v4433 + v4433);
                float v4442 = (asfloat(0x80000000u) - v4408);
                float v4443 = mad(v941, v4442, v4439);
                bool v4444 = (v4429 == 0u);
                v4445 = (0.5f - v4441);
                float v4446 = (asfloat(0x80000000u) - v4422);
                float v4447 = mad(v945, v4446, v4443);
                uint v4448 = min(v4207, 2147483584u);
                float4 v4449 = asfloat(h_ByteAddressBuffer(v4208).Load4(v4448));
                v4450 = v4449.x;
                v4452 = v4449.y;
                v4454 = v4449.z;
                uint v4456 = (v4207 + 16u);
                uint v4457 = min(v4456, 2147483584u);
                float4 v4458 = asfloat(h_ByteAddressBuffer(v4208).Load4(v4457));
                v4459 = v4458.x;
                v4461 = v4458.y;
                v4463 = v4458.z;
                uint v4465 = (v4207 + 32u);
                uint v4466 = min(v4465, 2147483584u);
                float4 v4467 = asfloat(h_ByteAddressBuffer(v4208).Load4(v4466));
                v4468 = v4467.x;
                v4470 = v4467.y;
                v4472 = v4467.z;
                float v4474 = (v4447 * v4447);
                float v4475 = mad(v4474, -0.698131025f, -0.872663975f);
                float v4476 = mad(v4475, v4447, 1.57079637f);
                float v4477 = (v1003 + -2.0f);
                float v4478 = (asfloat(0x80000000u) - v4476);
                float v4479 = (0.318309873f * v4478);
                bool v4480 = (v4478 == 0.0f);
                float v4481 = (v4480 ? 0.0f : v4479);
                float v4482 = (v4481 + 1.0f);
                float v4483 = saturate(v4482);
                float v4487 = (v4450 * v2933);
                float v4491 = (v4452 * v2933);
                float v4495 = (v4454 * v2933);
                float v4496 = mad(v4483, v4477, 2.0f);
                float v4497 = mad(v4459, v2932, v4487);
                float v4498 = mad(v4461, v2932, v4491);
                float v4499 = mad(v4463, v2932, v4495);
                uint v4500 = (v4207 + 144u);
                uint v4501 = min(v4500, 2147483584u);
                float4 v4502 = asfloat(h_ByteAddressBuffer(v4208).Load4(v4501));
                v4503 = v4502.x;
                v4505 = v4502.y;
                v4507 = v4502.z;
                uint v4509 = (v4207 + 160u);
                uint v4510 = min(v4509, 2147483584u);
                float4 v4511 = asfloat(h_ByteAddressBuffer(v4208).Load4(v4510));
                v4512 = v4511.x;
                v4514 = v4511.y;
                v4516 = v4511.z;
                uint v4518 = (v4207 + 176u);
                uint v4519 = min(v4518, 2147483584u);
                float4 v4520 = asfloat(h_ByteAddressBuffer(v4208).Load4(v4519));
                v4521 = v4520.x;
                v4523 = v4520.y;
                v4525 = v4520.z;
                uint v4527 = (v4207 + 192u);
                uint v4528 = min(v4527, 2147483584u);
                float4 v4529 = asfloat(h_ByteAddressBuffer(v4208).Load4(v4528));
                v4530 = v4529.x;
                v4532 = v4529.y;
                v4534 = v4529.z;
                uint v4536 = (v4207 + 208u);
                uint v4537 = min(v4536, 2147483584u);
                float4 v4538 = asfloat(h_ByteAddressBuffer(v4208).Load4(v4537));
                v4539 = v4538.x;
                v4541 = v4538.y;
                v4543 = v4538.z;
                uint v4545 = (v4207 + 224u);
                uint v4546 = min(v4545, 2147483584u);
                float4 v4547 = asfloat(h_ByteAddressBuffer(v4208).Load4(v4546));
                v4548 = v4547.x;
                v4550 = v4547.y;
                v4552 = v4547.z;
                uint v4554 = (v4207 + 240u);
                uint v4555 = min(v4554, 2147483584u);
                float4 v4556 = asfloat(h_ByteAddressBuffer(v4208).Load4(v4555));
                v4557 = v4556.x;
                v4559 = v4556.y;
                v4561 = v4556.z;
                uint v4563 = (v4207 + 256u);
                uint v4564 = min(v4563, 2147483584u);
                float4 v4565 = asfloat(h_ByteAddressBuffer(v4208).Load4(v4564));
                v4566 = v4565.x;
                v4568 = v4565.y;
                v4570 = v4565.z;
                float v4572 = (asfloat(0x80000000u) - v4483);
                float v4573 = mad(v4572, v4477, -1.0f);
                v4574 = mad(v4468, v2940, v4497);
                v4575 = mad(v4470, v2940, v4498);
                v4576 = mad(v4472, v2940, v4499);
                float v4577 = mad(v4573, v4380, v4496);
                float v4578 = round(v4577);
                v4579 = max(1.0f, v4578);
                v4580 = mad(v4503, v4574, v4539);
                v4581 = mad(v4505, v4575, v4541);
                v4582 = mad(v4507, v4576, v4543);
                float v4583 = abs(v4580);
                float v4584 = abs(v4581);
                v4593 = max(v4583, v4584);
                if (v4444) {
                    _t42 = 4615u;
                } else {
                    _t42 = 4595u;
                }
            }
            if (_t42 == 4595u)
            {
                float v4596 = (-0.5f + v4582);
                float v4597 = abs(v4596);
                float v4598 = (-0.400000006f + v4597);
                float v4603 = max(0.0f, v4598);
                float v4606 = (5.00000048f * v4603);
                float v4614 = max(v4606, v4593);
                v4617 = v4614;
                _t42 = 4616u;
            }
            if (_t42 == 4615u)
            {
                v4617 = v4593;
                _t42 = 4616u;
            }
            if (_t42 == 4616u)
            {
                bool v4618 = (v4445 > v4617);
                if (v4618) {
                    _t42 = 4620u;
                } else {
                    _t42 = 4619u;
                }
            }
            if (_t42 == 4619u)
            {
                v4632 = 8u;
                _t42 = 4631u;
            }
            if (_t42 == 4620u)
            {
                uint v4624 = (v147 + 1324u);
                float4 v4625 = float4(asfloat(h_ByteAddressBuffer(v137).Load(v4624)), 0.0f, 0.0f, 0.0f);
                float v4626 = v4625.x;
                uint v4628 = asuint(v4626);
                bool v4629 = (v4628 == 1065353216u);
                uint v4630 = (v4629 ? 9u : 8u);
                v4632 = v4630;
                _t42 = 4631u;
            }
            if (_t42 == 4631u)
            {
                v4633 = mad(v4512, v4574, v4548);
                v4634 = mad(v4514, v4575, v4550);
                v4635 = mad(v4516, v4576, v4552);
                float v4636 = abs(v4633);
                float v4637 = abs(v4634);
                v4646 = max(v4636, v4637);
                if (v4440) {
                    _t42 = 4649u;
                } else {
                    _t42 = 4648u;
                }
            }
            if (_t42 == 4648u)
            {
                v4670 = v4646;
                _t42 = 4669u;
            }
            if (_t42 == 4649u)
            {
                float v4650 = (-0.5f + v4635);
                float v4651 = abs(v4650);
                float v4652 = (-0.400000006f + v4651);
                float v4657 = max(0.0f, v4652);
                float v4660 = (5.00000048f * v4657);
                float v4668 = max(v4660, v4646);
                v4670 = v4668;
                _t42 = 4669u;
            }
            if (_t42 == 4669u)
            {
                uint v4671 = (2u | v4632);
                bool v4672 = (v4445 > v4670);
                v4673 = (v4672 ? v4671 : v4632);
                v4674 = mad(v4521, v4574, v4557);
                v4675 = mad(v4523, v4575, v4559);
                v4676 = mad(v4525, v4576, v4561);
                float v4677 = abs(v4674);
                float v4678 = abs(v4675);
                v4687 = max(v4677, v4678);
                if (v4440) {
                    _t42 = 4690u;
                } else {
                    _t42 = 4689u;
                }
            }
            if (_t42 == 4689u)
            {
                v4711 = v4687;
                _t42 = 4710u;
            }
            if (_t42 == 4690u)
            {
                float v4691 = (-0.5f + v4676);
                float v4692 = abs(v4691);
                float v4693 = (-0.400000006f + v4692);
                float v4698 = max(0.0f, v4693);
                float v4701 = (5.00000048f * v4698);
                float v4709 = max(v4701, v4687);
                v4711 = v4709;
                _t42 = 4710u;
            }
            if (_t42 == 4710u)
            {
                uint v4712 = (4u | v4673);
                bool v4713 = (v4445 > v4711);
                v4714 = (v4713 ? v4712 : v4673);
                v4715 = mad(v4532, v4575, v4568);
                v4716 = mad(v4530, v4574, v4566);
                v4717 = mad(v4534, v4576, v4570);
                float v4718 = abs(v4716);
                float v4719 = abs(v4715);
                v4728 = max(v4718, v4719);
                if (v4440) {
                    _t42 = 4731u;
                } else {
                    _t42 = 4730u;
                }
            }
            if (_t42 == 4730u)
            {
                v4752 = v4728;
                _t42 = 4751u;
            }
            if (_t42 == 4731u)
            {
                float v4732 = (-0.5f + v4717);
                float v4733 = abs(v4732);
                float v4734 = (-0.400000006f + v4733);
                float v4739 = max(0.0f, v4734);
                float v4742 = (5.00000048f * v4739);
                float v4750 = max(v4742, v4728);
                v4752 = v4750;
                _t42 = 4751u;
            }
            if (_t42 == 4751u)
            {
                uint v4753 = firstbitlow(v4714);
                v4754 = (1u == v4753);
                v4755 = (2u == v4753);
                v4756 = (3u == v4753);
                float v4757 = float(int(v4753));
                float v4758 = (v4754 ? v4634 : v4581);
                float v4759 = (v4754 ? v4633 : v4580);
                float v4760 = (v4754 ? v4635 : v4582);
                float v4761 = (0.5f + v4757);
                float v4762 = (v4755 ? v4675 : v4758);
                float v4763 = (v4755 ? v4674 : v4759);
                v4764 = (v4755 ? v4676 : v4760);
                float v4765 = (v4756 ? v4715 : v4762);
                v4766 = (v4756 ? v4716 : v4763);
                v4767 = (v4756 ? v4717 : v4764);
                float v4768 = (v4761 + v4765);
                v4769 = (0.5f + v4766);
                v4772 = (0.25f * v4768);
                v4773 = (1.0f < v4579);
                if (v4773) {
                    _t42 = 4775u;
                } else {
                    _t42 = 4774u;
                }
            }
            if (_t42 == 4774u)
            {
                float _t443 = v4617;
                float _t444 = v4764;
                float _t445 = v4766;
                float _t446 = v4579;
                float _t447 = v4539;
                float _t448 = v4541;
                float _t449 = v4670;
                float _t450 = v4752;
                float _t451 = v4711;
                float _t452 = v4769;
                float _t453 = v4772;
                float _t454 = v4767;
                v5547 = _t443;
                v5548 = _t444;
                v5549 = _t445;
                v5550 = _t446;
                v5551 = _t447;
                v5552 = _t448;
                v5553 = _t449;
                v5554 = _t450;
                v5555 = _t451;
                v5556 = _t452;
                v5557 = _t453;
                v5558 = _t454;
                _t42 = 5546u;
            }
            if (_t42 == 4775u)
            {
                float v4776 = (v1296 + v1285);
                float v4777 = mad(v1285, v409, v639);
                float v4778 = mad(v1285, v410, v596);
                float v4779 = mad(v1285, v411, v598);
                v4780 = (1.0f / v4579);
                float v4781 = mad(v4776, v409, v639);
                float v4782 = mad(v4776, v410, v596);
                float v4783 = (v516 + v4777);
                float v4784 = mad(v4776, v411, v598);
                float v4785 = (v518 + v4778);
                float v4786 = (v516 + v4781);
                float v4787 = (v518 + v4782);
                float v4788 = (v520 + v4784);
                float v4789 = (v520 + v4779);
                float v4794 = (v897 * v4780);
                float v4798 = (v4450 * v4783);
                float v4801 = (v4452 * v4783);
                float v4804 = (v4454 * v4783);
                float v4808 = (v4450 * v4786);
                float v4811 = (v4452 * v4786);
                float v4814 = (v4454 * v4786);
                float v4815 = mad(v4459, v4785, v4798);
                float v4816 = mad(v4461, v4785, v4801);
                float v4817 = mad(v4459, v4787, v4808);
                float v4818 = mad(v4461, v4787, v4811);
                float v4819 = mad(v4463, v4785, v4804);
                float v4820 = mad(v4463, v4787, v4814);
                float v4821 = mad(v4468, v4789, v4815);
                float v4822 = mad(v4468, v4788, v4817);
                float v4823 = mad(v4470, v4789, v4816);
                float v4824 = mad(v4470, v4788, v4818);
                float v4825 = (-1.0f + v897);
                float v4826 = mad(v4472, v4788, v4820);
                float v4827 = mad(v4472, v4789, v4819);
                v4828 = (v4822 - v4821);
                v4829 = (v4824 - v4823);
                v4830 = (v4825 + v4579);
                v4831 = (v4826 - v4827);
                v4832 = mad(v4794, v4828, v4821);
                v4833 = mad(v4794, v4829, v4823);
                float v4837 = (v4830 * v4780);
                v4838 = mad(v4794, v4831, v4827);
                v4839 = mad(v4503, v4832, v4539);
                v4840 = mad(v4505, v4833, v4541);
                v4841 = mad(v4837, v4828, v4821);
                v4842 = mad(v4837, v4829, v4823);
                v4843 = mad(v4837, v4831, v4827);
                v4844 = mad(v4507, v4838, v4543);
                float v4845 = abs(v4839);
                float v4846 = abs(v4840);
                v4855 = max(v4845, v4846);
                if (v4440) {
                    _t42 = 4858u;
                } else {
                    _t42 = 4857u;
                }
            }
            if (_t42 == 4857u)
            {
                v4879 = v4855;
                _t42 = 4878u;
            }
            if (_t42 == 4858u)
            {
                float v4859 = (-0.5f + v4844);
                float v4860 = abs(v4859);
                float v4861 = (-0.400000006f + v4860);
                float v4866 = max(0.0f, v4861);
                float v4869 = (5.00000048f * v4866);
                float v4877 = max(v4869, v4855);
                v4879 = v4877;
                _t42 = 4878u;
            }
            if (_t42 == 4878u)
            {
                bool v4880 = (v4445 > v4879);
                if (v4880) {
                    _t42 = 4882u;
                } else {
                    _t42 = 4881u;
                }
            }
            if (_t42 == 4881u)
            {
                v4894 = 8u;
                _t42 = 4893u;
            }
            if (_t42 == 4882u)
            {
                uint v4886 = (v147 + 1324u);
                float4 v4887 = float4(asfloat(h_ByteAddressBuffer(v137).Load(v4886)), 0.0f, 0.0f, 0.0f);
                float v4888 = v4887.x;
                uint v4890 = asuint(v4888);
                bool v4891 = (v4890 == 1065353216u);
                uint v4892 = (v4891 ? 9u : 8u);
                v4894 = v4892;
                _t42 = 4893u;
            }
            if (_t42 == 4893u)
            {
                v4895 = mad(v4512, v4832, v4548);
                v4896 = mad(v4514, v4833, v4550);
                v4897 = mad(v4516, v4838, v4552);
                float v4898 = abs(v4895);
                float v4899 = abs(v4896);
                v4908 = max(v4898, v4899);
                if (v4440) {
                    _t42 = 4911u;
                } else {
                    _t42 = 4910u;
                }
            }
            if (_t42 == 4910u)
            {
                v4932 = v4908;
                _t42 = 4931u;
            }
            if (_t42 == 4911u)
            {
                float v4912 = (-0.5f + v4897);
                float v4913 = abs(v4912);
                float v4914 = (-0.400000006f + v4913);
                float v4919 = max(0.0f, v4914);
                float v4922 = (5.00000048f * v4919);
                float v4930 = max(v4922, v4908);
                v4932 = v4930;
                _t42 = 4931u;
            }
            if (_t42 == 4931u)
            {
                uint v4933 = (2u | v4894);
                bool v4934 = (v4445 > v4932);
                v4935 = (v4934 ? v4933 : v4894);
                v4936 = mad(v4521, v4832, v4557);
                v4937 = mad(v4523, v4833, v4559);
                v4938 = mad(v4525, v4838, v4561);
                float v4939 = abs(v4936);
                float v4940 = abs(v4937);
                v4949 = max(v4939, v4940);
                if (v4440) {
                    _t42 = 4952u;
                } else {
                    _t42 = 4951u;
                }
            }
            if (_t42 == 4951u)
            {
                v4973 = v4949;
                _t42 = 4972u;
            }
            if (_t42 == 4952u)
            {
                float v4953 = (-0.5f + v4938);
                float v4954 = abs(v4953);
                float v4955 = (-0.400000006f + v4954);
                float v4960 = max(0.0f, v4955);
                float v4963 = (5.00000048f * v4960);
                float v4971 = max(v4963, v4949);
                v4973 = v4971;
                _t42 = 4972u;
            }
            if (_t42 == 4972u)
            {
                uint v4974 = (4u | v4935);
                bool v4975 = (v4445 > v4973);
                v4976 = (v4975 ? v4974 : v4935);
                v4977 = mad(v4530, v4832, v4566);
                v4978 = mad(v4532, v4833, v4568);
                v4979 = mad(v4534, v4838, v4570);
                float v4980 = abs(v4977);
                float v4981 = abs(v4978);
                v4990 = max(v4980, v4981);
                if (v4440) {
                    _t42 = 4993u;
                } else {
                    _t42 = 4992u;
                }
            }
            if (_t42 == 4992u)
            {
                v5014 = v4990;
                _t42 = 5013u;
            }
            if (_t42 == 4993u)
            {
                float v4994 = (-0.5f + v4979);
                float v4995 = abs(v4994);
                float v4996 = (-0.400000006f + v4995);
                float v5001 = max(0.0f, v4996);
                float v5004 = (5.00000048f * v5001);
                float v5012 = max(v5004, v4990);
                v5014 = v5012;
                _t42 = 5013u;
            }
            if (_t42 == 5013u)
            {
                v5015 = firstbitlow(v4976);
                v5016 = (1u == v5015);
                v5017 = (2u == v5015);
                v5018 = (3u == v5015);
                float v5019 = (v5016 ? v4896 : v4840);
                float v5020 = (v5016 ? v4895 : v4839);
                float v5021 = float(int(v5015));
                float v5022 = (v5016 ? v4897 : v4844);
                float v5023 = (v5017 ? v4937 : v5019);
                float v5024 = (v5017 ? v4936 : v5020);
                float v5025 = (0.5f + v5021);
                float v5026 = (v5017 ? v4938 : v5022);
                float v5027 = (v5018 ? v4978 : v5023);
                float v5028 = (v5018 ? v4977 : v5024);
                v5029 = mad(v4503, v4841, v4539);
                v5030 = mad(v4505, v4842, v4541);
                v5031 = (v5025 + v5027);
                v5032 = (v5018 ? v4979 : v5026);
                v5033 = mad(v4507, v4843, v4543);
                v5034 = (0.5f + v5028);
                float v5035 = abs(v5029);
                float v5036 = abs(v5030);
                v5045 = max(v5035, v5036);
                v5049 = (0.25f * v5031);
                if (v4440) {
                    _t42 = 5051u;
                } else {
                    _t42 = 5050u;
                }
            }
            if (_t42 == 5050u)
            {
                v5072 = v5045;
                _t42 = 5071u;
            }
            if (_t42 == 5051u)
            {
                float v5052 = (-0.5f + v5033);
                float v5053 = abs(v5052);
                float v5054 = (-0.400000006f + v5053);
                float v5059 = max(0.0f, v5054);
                float v5062 = (5.00000048f * v5059);
                float v5070 = max(v5062, v5045);
                v5072 = v5070;
                _t42 = 5071u;
            }
            if (_t42 == 5071u)
            {
                bool v5073 = (v4445 > v5072);
                if (v5073) {
                    _t42 = 5075u;
                } else {
                    _t42 = 5074u;
                }
            }
            if (_t42 == 5074u)
            {
                v5087 = 8u;
                _t42 = 5086u;
            }
            if (_t42 == 5075u)
            {
                uint v5079 = (v147 + 1324u);
                float4 v5080 = float4(asfloat(h_ByteAddressBuffer(v137).Load(v5079)), 0.0f, 0.0f, 0.0f);
                float v5081 = v5080.x;
                uint v5083 = asuint(v5081);
                bool v5084 = (v5083 == 1065353216u);
                uint v5085 = (v5084 ? 9u : 8u);
                v5087 = v5085;
                _t42 = 5086u;
            }
            if (_t42 == 5086u)
            {
                v5088 = mad(v4512, v4841, v4548);
                v5089 = mad(v4514, v4842, v4550);
                v5090 = mad(v4516, v4843, v4552);
                float v5091 = abs(v5088);
                float v5092 = abs(v5089);
                v5101 = max(v5091, v5092);
                if (v4440) {
                    _t42 = 5104u;
                } else {
                    _t42 = 5103u;
                }
            }
            if (_t42 == 5103u)
            {
                v5125 = v5101;
                _t42 = 5124u;
            }
            if (_t42 == 5104u)
            {
                float v5105 = (-0.5f + v5090);
                float v5106 = abs(v5105);
                float v5107 = (-0.400000006f + v5106);
                float v5112 = max(0.0f, v5107);
                float v5115 = (5.00000048f * v5112);
                float v5123 = max(v5115, v5101);
                v5125 = v5123;
                _t42 = 5124u;
            }
            if (_t42 == 5124u)
            {
                bool v5126 = (v4445 > v5125);
                uint v5127 = (2u | v5087);
                v5128 = (v5126 ? v5127 : v5087);
                v5129 = mad(v4521, v4841, v4557);
                v5130 = mad(v4523, v4842, v4559);
                v5131 = mad(v4525, v4843, v4561);
                float v5132 = abs(v5129);
                float v5133 = abs(v5130);
                v5142 = max(v5132, v5133);
                if (v4440) {
                    _t42 = 5145u;
                } else {
                    _t42 = 5144u;
                }
            }
            if (_t42 == 5144u)
            {
                v5166 = v5142;
                _t42 = 5165u;
            }
            if (_t42 == 5145u)
            {
                float v5146 = (-0.5f + v5131);
                float v5147 = abs(v5146);
                float v5148 = (-0.400000006f + v5147);
                float v5153 = max(0.0f, v5148);
                float v5156 = (5.00000048f * v5153);
                float v5164 = max(v5156, v5142);
                v5166 = v5164;
                _t42 = 5165u;
            }
            if (_t42 == 5165u)
            {
                uint v5167 = (4u | v5128);
                bool v5168 = (v4445 > v5166);
                uint v5169 = (v5168 ? v5167 : v5128);
                bool v5170 = (0.0f > v5032);
                v5171 = firstbitlow(v5169);
                bool v5172 = (1u == v5171);
                bool v5173 = (2u == v5171);
                bool v5174 = (3u == v5171);
                float v5175 = (v5172 ? v5089 : v5030);
                float v5176 = (v5172 ? v5088 : v5029);
                float v5177 = float(int(v5171));
                float v5178 = mad(v4532, v4842, v4568);
                float v5179 = (v5172 ? v5090 : v5033);
                float v5180 = (v5173 ? v5130 : v5175);
                float v5181 = mad(v4530, v4841, v4566);
                float v5182 = (v5173 ? v5129 : v5176);
                float v5183 = (0.5f + v5177);
                float v5184 = (v5173 ? v5131 : v5179);
                float v5185 = (v5174 ? v5178 : v5180);
                float v5186 = mad(v4534, v4843, v4570);
                float v5187 = (v5174 ? v5181 : v5182);
                v5188 = (v5183 + v5185);
                v5189 = (v5174 ? v5186 : v5184);
                v5190 = (0.5f + v5187);
                v5193 = (0.25f * v5188);
                bool v5194 = (!(1.0f < v5032));
                bool v5195 = (v5170 ? false : v5194);
                float v5196 = (v5016 ? v4932 : v4879);
                float v5197 = (v5017 ? v4973 : v5196);
                float v5198 = (v5018 ? v5014 : v5197);
                float v5199 = abs(v5198);
                bool v5200 = (v5199 <= 0.5f);
                uint v5201 = (v5200 ? 4294967295u : 0u);
                uint v5202 = (v5195 ? v5201 : 0u);
                bool v5203 = (4294967295u == v5202);
                if (v5203) {
                    _t42 = 5205u;
                } else {
                    _t42 = 5204u;
                }
            }
            if (_t42 == 5204u)
            {
                float _t455 = v3903;
                float _t456 = v3903;
                float _t457 = v3903;
                float _t458 = v4830;
                float _t459 = v4769;
                float _t460 = v4772;
                float _t461 = v4767;
                v5539 = _t455;
                v5540 = _t456;
                v5541 = _t457;
                v5542 = _t458;
                v5543 = _t459;
                v5544 = _t460;
                v5545 = _t461;
                _t42 = 5538u;
            }
            if (_t42 == 5205u)
            {
                uint v5213 = asuint(asfloat(h_t252_7));
                uint v5214 = min(v5213, NULL_SLOT);
                float4 v5219 = h_Texture2D_float4(v5214).SampleLevel(s6, float2(v4769, v4772), 0.0f);
                float v5220 = v5219.x;
                bool v5221 = (v5220 < v4767);
                if (v5221) {
                    _t42 = 5223u;
                } else {
                    _t42 = 5222u;
                }
            }
            if (_t42 == 5222u)
            {
                float _t462 = 1.0f;
                float _t463 = 1.0f;
                float _t464 = 1.0f;
                v5240 = _t462;
                v5241 = _t463;
                v5242 = _t464;
                _t42 = 5239u;
            }
            if (_t42 == 5223u)
            {
                uint v5231 = asuint(asfloat(h_t252_4));
                uint v5232 = min(v5231, NULL_SLOT);
                float4 v5235 = h_Texture2D_float4(v5232).SampleLevel(s0, float2(v4769, v4772), 0.0f);
                float v5236 = v5235.x;
                float v5237 = v5235.y;
                float v5238 = v5235.z;
                float _t465 = v5236;
                float _t466 = v5237;
                float _t467 = v5238;
                v5240 = _t465;
                v5241 = _t466;
                v5242 = _t467;
                _t42 = 5239u;
            }
            if (_t42 == 5239u)
            {
                v5243 = (-1.0f + v4579);
                v5244 = (1.0f < v5243);
                uint v5252 = asuint(asfloat(h_t252_22));
                v5253 = min(v5252, NULL_SLOT);
                float4 v5258 = float4(h_Texture2D_float4(v5253).SampleCmpLevelZero(s7, float2(v5034, v5049), v5032), 0.0f, 0.0f, 0.0f);
                v5259 = v5258.x;
                v5260 = (v5015 == v5171);
                if (v5260) {
                    _t42 = 5262u;
                } else {
                    _t42 = 5261u;
                }
            }
            if (_t42 == 5261u)
            {
                float _t468 = v4539;
                float _t469 = v4541;
                float _t470 = v4543;
                float _t471 = v4832;
                float _t472 = v4830;
                float _t473 = v5259;
                v5303 = _t468;
                v5304 = _t469;
                v5305 = _t470;
                v5306 = _t471;
                v5307 = _t472;
                v5308 = _t473;
                _t42 = 5302u;
            }
            if (_t42 == 5262u)
            {
                if (v5244) {
                    _t42 = 5264u;
                } else {
                    _t42 = 5263u;
                }
            }
            if (_t42 == 5263u)
            {
                float _t474 = v4541;
                float _t475 = v4543;
                float _t476 = v4832;
                float _t477 = v4830;
                float _t478 = v5259;
                v5294 = _t474;
                v5295 = _t475;
                v5296 = _t476;
                v5297 = _t477;
                v5298 = _t478;
                _t42 = 5293u;
            }
            if (_t42 == 5264u)
            {
                uint _t479 = 0u;
                float _t480 = 1.0f;
                float _t481 = v5259;
                v5266 = _t479;
                v5267 = _t480;
                v5268 = _t481;
                _t42 = 5265u;
            }
            if (_t42 == 5265u)
            {
                uint _t482 = 0u;
                for (;;)
                {
                    float v5269 = (1.0f / v5243);
                    float v5270 = (v5188 - v5031);
                    float v5271 = (v5190 - v5034);
                    v5272 = (v5189 - v5032);
                    float v5275 = (0.25f * v5270);
                    float v5276 = (v5267 * v5269);
                    bool v5277 = (v5267 == 0.0f);
                    bool v5278 = (v5269 == 0.0f);
                    bool v5279 = (v5277 || v5278);
                    float v5280 = (v5279 ? 0.0f : v5276);
                    v5281 = (1.0f + v5267);
                    v5282 = mad(v5280, v5271, v5034);
                    v5283 = mad(v5275, v5280, v5049);
                    float v5284 = mad(v5280, v5272, v5032);
                    float4 v5285 = float4(h_Texture2D_float4(v5253).SampleCmpLevelZero(s7, float2(v5282, v5283), v5284), 0.0f, 0.0f, 0.0f);
                    float v5286 = v5285.x;
                    v5287 = (v5286 + v5268);
                    bool v5288 = (v5281 >= v5243);
                    if (v5288) {
                        break;
                    } else {
                        _t482 = 5289u;
                    }
                    if (_t482 == 5289u)
                    {
                        uint v5290 = (v5266 + 1u);
                        bool v5291 = (v5290 < 65536u);
                        if (v5291) {
                            uint _t483 = v5290;
                            float _t484 = v5281;
                            float _t485 = v5287;
                            v5266 = _t483;
                            v5267 = _t484;
                            v5268 = _t485;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t42 = 5292u;
            }
            if (_t42 == 5292u)
            {
                float _t486 = v5283;
                float _t487 = v5282;
                float _t488 = v5272;
                float _t489 = v5281;
                float _t490 = v5287;
                v5294 = _t486;
                v5295 = _t487;
                v5296 = _t488;
                v5297 = _t489;
                v5298 = _t490;
                _t42 = 5293u;
            }
            if (_t42 == 5293u)
            {
                float4 v5299 = float4(h_Texture2D_float4(v5253).SampleCmpLevelZero(s7, float2(v5190, v5193), v5189), 0.0f, 0.0f, 0.0f);
                float v5300 = v5299.x;
                float v5301 = (v5300 + v5298);
                float _t491 = v5301;
                float _t492 = v5294;
                float _t493 = v5295;
                float _t494 = v5296;
                float _t495 = v5297;
                float _t496 = v5298;
                v5303 = _t491;
                v5304 = _t492;
                v5305 = _t493;
                v5306 = _t494;
                v5307 = _t495;
                v5308 = _t496;
                _t42 = 5302u;
            }
            if (_t42 == 5302u)
            {
                if (v5260) {
                    _t42 = 5516u;
                } else {
                    _t42 = 5309u;
                }
            }
            if (_t42 == 5309u)
            {
                if (v5244) {
                    _t42 = 5311u;
                } else {
                    _t42 = 5310u;
                }
            }
            if (_t42 == 5310u)
            {
                float _t497 = v5308;
                float _t498 = v4767;
                v5511 = _t497;
                v5512 = _t498;
                _t42 = 5510u;
            }
            if (_t42 == 5311u)
            {
                uint _t499 = 0u;
                float _t500 = v5308;
                float _t501 = 1.0f;
                v5313 = _t499;
                v5314 = _t500;
                v5315 = _t501;
                _t42 = 5312u;
            }
            if (_t42 == 5312u)
            {
                uint _t502 = 0u;
                for (;;)
                {
                    float v5316 = (v5307 - v897);
                    float v5317 = (1.0f / v5243);
                    float v5321 = (v5316 * v4780);
                    float v5322 = (v5315 * v5317);
                    bool v5323 = (v5315 == 0.0f);
                    bool v5324 = (v5317 == 0.0f);
                    bool v5325 = (v5323 || v5324);
                    float v5326 = (v5325 ? 0.0f : v5322);
                    float v5331 = (v4828 * v5321);
                    float v5335 = (v4829 * v5321);
                    float v5339 = (v4831 * v5321);
                    v5340 = mad(v5326, v5331, v5306);
                    v5341 = mad(v5326, v5335, v4833);
                    v5342 = mad(v5326, v5339, v4838);
                    v5343 = mad(v4503, v5340, v5303);
                    v5344 = mad(v4505, v5341, v5304);
                    v5345 = mad(v4507, v5342, v5305);
                    float v5346 = abs(v5343);
                    float v5347 = abs(v5344);
                    v5356 = max(v5346, v5347);
                    if (v4440) {
                        _t502 = 5359u;
                    } else {
                        _t502 = 5358u;
                    }
                    if (_t502 == 5358u)
                    {
                        v5380 = v5356;
                        _t502 = 5379u;
                    }
                    if (_t502 == 5359u)
                    {
                        float v5360 = (-0.5f + v5345);
                        float v5361 = abs(v5360);
                        float v5362 = (-0.400000006f + v5361);
                        float v5367 = max(0.0f, v5362);
                        float v5368 = (5.00000048f * v5367);
                        bool v5369 = (v5367 == 0.0f);
                        float v5370 = (v5369 ? 0.0f : v5368);
                        float v5378 = max(v5370, v5356);
                        v5380 = v5378;
                        _t502 = 5379u;
                    }
                    if (_t502 == 5379u)
                    {
                        bool v5381 = (v4445 > v5380);
                        if (v5381) {
                            _t502 = 5383u;
                        } else {
                            _t502 = 5382u;
                        }
                    }
                    if (_t502 == 5382u)
                    {
                        v5395 = 8u;
                        _t502 = 5394u;
                    }
                    if (_t502 == 5383u)
                    {
                        uint v5387 = (v147 + 1324u);
                        float4 v5388 = float4(asfloat(h_ByteAddressBuffer(v137).Load(v5387)), 0.0f, 0.0f, 0.0f);
                        float v5389 = v5388.x;
                        uint v5391 = asuint(v5389);
                        bool v5392 = (v5391 == 1065353216u);
                        uint v5393 = (v5392 ? 9u : 8u);
                        v5395 = v5393;
                        _t502 = 5394u;
                    }
                    if (_t502 == 5394u)
                    {
                        v5396 = mad(v4512, v5340, v4548);
                        v5397 = mad(v4514, v5341, v4550);
                        v5398 = mad(v4516, v5342, v4552);
                        float v5399 = abs(v5396);
                        float v5400 = abs(v5397);
                        v5409 = max(v5399, v5400);
                        if (v4440) {
                            _t502 = 5412u;
                        } else {
                            _t502 = 5411u;
                        }
                    }
                    if (_t502 == 5411u)
                    {
                        v5433 = v5409;
                        _t502 = 5432u;
                    }
                    if (_t502 == 5412u)
                    {
                        float v5413 = (-0.5f + v5398);
                        float v5414 = abs(v5413);
                        float v5415 = (-0.400000006f + v5414);
                        float v5420 = max(0.0f, v5415);
                        float v5421 = (5.00000048f * v5420);
                        bool v5422 = (v5420 == 0.0f);
                        float v5423 = (v5422 ? 0.0f : v5421);
                        float v5431 = max(v5423, v5409);
                        v5433 = v5431;
                        _t502 = 5432u;
                    }
                    if (_t502 == 5432u)
                    {
                        uint v5434 = (2u | v5395);
                        bool v5435 = (v4445 > v5433);
                        v5436 = (v5435 ? v5434 : v5395);
                        v5437 = mad(v4521, v5340, v4557);
                        v5438 = mad(v4523, v5341, v4559);
                        v5439 = mad(v4525, v5342, v4561);
                        float v5440 = abs(v5437);
                        float v5441 = abs(v5438);
                        v5450 = max(v5440, v5441);
                        if (v4440) {
                            _t502 = 5453u;
                        } else {
                            _t502 = 5452u;
                        }
                    }
                    if (_t502 == 5452u)
                    {
                        v5474 = v5450;
                        _t502 = 5473u;
                    }
                    if (_t502 == 5453u)
                    {
                        float v5454 = (-0.5f + v5439);
                        float v5455 = abs(v5454);
                        float v5456 = (-0.400000006f + v5455);
                        float v5461 = max(0.0f, v5456);
                        float v5462 = (5.00000048f * v5461);
                        bool v5463 = (v5461 == 0.0f);
                        float v5464 = (v5463 ? 0.0f : v5462);
                        float v5472 = max(v5464, v5450);
                        v5474 = v5472;
                        _t502 = 5473u;
                    }
                    if (_t502 == 5473u)
                    {
                        uint v5475 = (4u | v5436);
                        bool v5476 = (v4445 > v5474);
                        uint v5477 = (v5476 ? v5475 : v5436);
                        v5478 = (1.0f + v5315);
                        uint v5479 = firstbitlow(v5477);
                        bool v5480 = (1u == v5479);
                        bool v5481 = (2u == v5479);
                        bool v5482 = (3u == v5479);
                        float v5483 = (v5480 ? v5397 : v5344);
                        float v5484 = (v5480 ? v5396 : v5343);
                        float v5485 = float(int(v5479));
                        float v5486 = mad(v4532, v5341, v4568);
                        float v5487 = (v5480 ? v5398 : v5345);
                        float v5488 = (v5481 ? v5438 : v5483);
                        float v5489 = mad(v4530, v5340, v4566);
                        float v5490 = (v5481 ? v5437 : v5484);
                        float v5491 = (0.5f + v5485);
                        float v5492 = (v5481 ? v5439 : v5487);
                        float v5493 = (v5482 ? v5486 : v5488);
                        float v5494 = mad(v4534, v5342, v4570);
                        float v5495 = (v5482 ? v5489 : v5490);
                        float v5496 = (v5491 + v5493);
                        float v5497 = (v5482 ? v5494 : v5492);
                        float v5498 = (0.5f + v5495);
                        float v5499 = (0.25f * v5496);
                        bool v5500 = (v5496 == 0.0f);
                        float v5501 = (v5500 ? 0.0f : v5499);
                        float4 v5502 = float4(h_Texture2D_float4(v5253).SampleCmpLevelZero(s7, float2(v5498, v5501), v5497), 0.0f, 0.0f, 0.0f);
                        v5503 = v5502.x;
                        v5504 = (v5503 + v5314);
                        bool v5505 = (v5478 >= v5243);
                        if (v5505) {
                            break;
                        } else {
                            _t502 = 5506u;
                        }
                    }
                    if (_t502 == 5506u)
                    {
                        uint v5507 = (v5313 + 1u);
                        bool v5508 = (v5507 < 65536u);
                        if (v5508) {
                            uint _t503 = v5507;
                            float _t504 = v5504;
                            float _t505 = v5478;
                            v5313 = _t503;
                            v5314 = _t504;
                            v5315 = _t505;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t42 = 5509u;
            }
            if (_t42 == 5509u)
            {
                float _t506 = v5504;
                float _t507 = v5503;
                v5511 = _t506;
                v5512 = _t507;
                _t42 = 5510u;
            }
            if (_t42 == 5510u)
            {
                float4 v5513 = float4(h_Texture2D_float4(v5253).SampleCmpLevelZero(s7, float2(v5190, v5193), v5189), 0.0f, 0.0f, 0.0f);
                float v5514 = v5513.x;
                float v5515 = (v5514 + v5511);
                float _t508 = v5515;
                float _t509 = v5511;
                float _t510 = v5512;
                v5518 = _t508;
                v5519 = _t509;
                v5520 = _t510;
                _t42 = 5517u;
            }
            if (_t42 == 5516u)
            {
                float _t511 = v5303;
                float _t512 = v5308;
                float _t513 = v4767;
                v5518 = _t511;
                v5519 = _t512;
                v5520 = _t513;
                _t42 = 5517u;
            }
            if (_t42 == 5517u)
            {
                float v5524 = (v5518 * v4780);
                float v5529 = (v5524 * v5240);
                float v5533 = (v5524 * v5241);
                float v5537 = (v5524 * v5242);
                float _t514 = v5529;
                float _t515 = v5533;
                float _t516 = v5537;
                float _t517 = v5307;
                float _t518 = v5519;
                float _t519 = v5243;
                float _t520 = v5520;
                v5539 = _t514;
                v5540 = _t515;
                v5541 = _t516;
                v5542 = _t517;
                v5543 = _t518;
                v5544 = _t519;
                v5545 = _t520;
                _t42 = 5538u;
            }
            if (_t42 == 5538u)
            {
                float _t521 = v5539;
                float _t522 = v5540;
                float _t523 = v5541;
                float _t524 = v5540;
                float _t525 = v5539;
                float _t526 = v5541;
                float _t527 = v5542;
                float _t528 = v4828;
                float _t529 = v4838;
                float _t530 = v5543;
                float _t531 = v5544;
                float _t532 = v5545;
                v5547 = _t521;
                v5548 = _t522;
                v5549 = _t523;
                v5550 = _t524;
                v5551 = _t525;
                v5552 = _t526;
                v5553 = _t527;
                v5554 = _t528;
                v5555 = _t529;
                v5556 = _t530;
                v5557 = _t531;
                v5558 = _t532;
                _t42 = 5546u;
            }
            if (_t42 == 5546u)
            {
                if (v4773) {
                    _t42 = 5666u;
                } else {
                    _t42 = 5559u;
                }
            }
            if (_t42 == 5559u)
            {
                bool v5560 = (1.0f < v5558);
                bool v5561 = (!(0.0f > v5558));
                bool v5562 = (v5560 ? false : v5561);
                float v5563 = (v4754 ? v5553 : v5547);
                float v5564 = (v4755 ? v5555 : v5563);
                float v5565 = (v4756 ? v5554 : v5564);
                float v5566 = abs(v5565);
                bool v5567 = (v5566 <= 0.5f);
                uint v5568 = (v5567 ? 4294967295u : 0u);
                uint v5569 = (v5562 ? v5568 : 0u);
                bool v5570 = (4294967295u == v5569);
                if (v5570) {
                    _t42 = 5572u;
                } else {
                    _t42 = 5571u;
                }
            }
            if (_t42 == 5571u)
            {
                float _t533 = v3903;
                float _t534 = v3903;
                float _t535 = v3903;
                float _t536 = v3903;
                float _t537 = v3903;
                float _t538 = v3903;
                v5668 = _t533;
                v5669 = _t534;
                v5670 = _t535;
                v5671 = _t536;
                v5672 = _t537;
                v5673 = _t538;
                _t42 = 5667u;
            }
            if (_t42 == 5572u)
            {
                uint v5580 = asuint(asfloat(h_t252_13));
                uint v5581 = min(v5580, NULL_SLOT);
                float4 v5586 = h_Texture2D_float4(v5581).SampleLevel(s6, float2(v5556, v5557), 0.0f);
                v5587 = v5586.x;
                float v5588 = v5586.y;
                bool v5589 = (v5558 <= v5588);
                if (v5589) {
                    _t42 = 5591u;
                } else {
                    _t42 = 5590u;
                }
            }
            if (_t42 == 5590u)
            {
                float _t539 = 0.0f;
                float _t540 = 0.0f;
                float _t541 = 0.0f;
                v5663 = _t539;
                v5664 = _t540;
                v5665 = _t541;
                _t42 = 5662u;
            }
            if (_t42 == 5591u)
            {
                uint v5599 = asuint(asfloat(h_t252_7));
                uint v5600 = min(v5599, NULL_SLOT);
                float4 v5603 = h_Texture2D_float4(v5600).SampleLevel(s6, float2(v5556, v5557), 0.0f);
                float v5604 = v5603.x;
                bool v5605 = (v5604 < v5558);
                if (v5605) {
                    _t42 = 5607u;
                } else {
                    _t42 = 5606u;
                }
            }
            if (_t42 == 5606u)
            {
                float _t542 = 1.0f;
                float _t543 = 1.0f;
                float _t544 = 1.0f;
                v5624 = _t542;
                v5625 = _t543;
                v5626 = _t544;
                _t42 = 5623u;
            }
            if (_t42 == 5607u)
            {
                uint v5615 = asuint(asfloat(h_t252_4));
                uint v5616 = min(v5615, NULL_SLOT);
                float4 v5619 = h_Texture2D_float4(v5616).SampleLevel(s0, float2(v5556, v5557), 0.0f);
                float v5620 = v5619.x;
                float v5621 = v5619.y;
                float v5622 = v5619.z;
                float _t545 = v5620;
                float _t546 = v5621;
                float _t547 = v5622;
                v5624 = _t545;
                v5625 = _t546;
                v5626 = _t547;
                _t42 = 5623u;
            }
            if (_t42 == 5623u)
            {
                bool v5627 = (v5558 >= v5587);
                if (v5627) {
                    _t42 = 5629u;
                } else {
                    _t42 = 5628u;
                }
            }
            if (_t42 == 5628u)
            {
                float _t548 = v5624;
                float _t549 = v5625;
                float _t550 = v5626;
                v5659 = _t548;
                v5660 = _t549;
                v5661 = _t550;
                _t42 = 5658u;
            }
            if (_t42 == 5629u)
            {
                uint v5637 = asuint(asfloat(h_t252_22));
                uint v5638 = min(v5637, NULL_SLOT);
                float4 v5643 = float4(h_Texture2D_float4(v5638).SampleCmpLevelZero(s7, float2(v5556, v5557), v5558), 0.0f, 0.0f, 0.0f);
                float v5644 = v5643.x;
                float v5649 = (v5644 * v5624);
                float v5653 = (v5644 * v5625);
                float v5657 = (v5644 * v5626);
                float _t551 = v5649;
                float _t552 = v5653;
                float _t553 = v5657;
                v5659 = _t551;
                v5660 = _t552;
                v5661 = _t553;
                _t42 = 5658u;
            }
            if (_t42 == 5658u)
            {
                float _t554 = v5659;
                float _t555 = v5660;
                float _t556 = v5661;
                v5663 = _t554;
                v5664 = _t555;
                v5665 = _t556;
                _t42 = 5662u;
            }
            if (_t42 == 5662u)
            {
                float _t557 = v5663;
                float _t558 = v5664;
                float _t559 = v5665;
                float _t560 = v5664;
                float _t561 = v5663;
                float _t562 = v5665;
                v5668 = _t557;
                v5669 = _t558;
                v5670 = _t559;
                v5671 = _t560;
                v5672 = _t561;
                v5673 = _t562;
                _t42 = 5667u;
            }
            if (_t42 == 5666u)
            {
                float _t563 = v5547;
                float _t564 = v5548;
                float _t565 = v5549;
                float _t566 = v5550;
                float _t567 = v5551;
                float _t568 = v5552;
                v5668 = _t563;
                v5669 = _t564;
                v5670 = _t565;
                v5671 = _t566;
                v5672 = _t567;
                v5673 = _t568;
                _t42 = 5667u;
            }
            if (_t42 == 5667u)
            {
                float _t569 = v5668;
                float _t570 = v5669;
                float _t571 = v5670;
                float _t572 = v5671;
                float _t573 = v5672;
                float _t574 = v5673;
                v5676 = _t569;
                v5677 = _t570;
                v5678 = _t571;
                v5679 = _t572;
                v5680 = _t573;
                v5681 = _t574;
                _t42 = 5675u;
            }
            if (_t42 == 5674u)
            {
                float _t575 = 1.0f;
                float _t576 = 1.0f;
                float _t577 = 1.0f;
                float _t578 = v4364;
                float _t579 = v4364;
                float _t580 = v4364;
                v5676 = _t575;
                v5677 = _t576;
                v5678 = _t577;
                v5679 = _t578;
                v5680 = _t579;
                v5681 = _t580;
                _t42 = 5675u;
            }
            if (_t42 == 5675u)
            {
                v5683 = (v1307 == 0.0f);
                float v5684 = (0.000125000006f * v1307);
                float v5685 = (v5679 - v4364);
                float v5686 = (v5680 - v4364);
                float v5687 = (v5681 - v4364);
                float v5688 = log2(v5684);
                v5689 = mad(v989, v5685, v4364);
                uint v5693 = (v544 + 1024u);
                float2 _cl8 = asfloat(h_ByteAddressBuffer(v534).Load2(v5693));
                float v5695 = _cl8.x;
                float v5702 = _cl8.y;
                uint v5711 = asuint(asfloat(h_t252_10));
                uint v5712 = (v5711 >> 31u);
                bool v5713 = (v5712 != 0u);
                uint v5714 = (v5713 ? HEAP_VIEW_SLOT : v5711);
                uint v5715 = (v5711 << 4u);
                v5716 = min(v5714, NULL_SLOT);
                uint v5725 = asuint(asfloat(h_t253_31));
                v5726 = (v5713 ? v5715 : v5725);
                uint v5730 = (v5726 + 8u);
                float4 v5731 = float4(asfloat(h_ByteAddressBuffer(v5716).Load(v5730)), 0.0f, 0.0f, 0.0f);
                v5732 = v5731.x;
                uint v5737 = (v544 + 1996u);
                float3 _cl9 = asfloat(h_ByteAddressBuffer(v534).Load3(v5737));
                float v5739 = _cl9.x;
                float v5746 = _cl9.y;
                float v5753 = _cl9.z;
                float v5755 = (0.25f * v5688);
                bool v5756 = (v5688 == 0.0f);
                float v5757 = (v5756 ? 0.0f : v5755);
                float v5758 = exp2(v5757);
                float v5759 = mad(v5753, v2933, v5739);
                float v5760 = mad(v5753, v2932, v5746);
                uint v5768 = asuint(asfloat(h_t252_26));
                uint v5769 = min(v5768, NULL_SLOT);
                float4 v5772 = h_Texture2DArray_float4(v5769).SampleLevel(s0, float3(v5759, v5760, 0.0f), 0.0f);
                float v5773 = v5772.x;
                float v5774 = v5772.y;
                float v5775 = v5772.z;
                uint v5783 = asuint(asfloat(h_t252_2));
                uint v5784 = min(v5783, NULL_SLOT);
                float4 v5787 = h_Texture2DArray_float4(v5784).SampleLevel(s0, float3(v5759, v5760, 0.0f), 0.0f);
                float v5788 = v5787.x;
                float v5789 = v5787.y;
                float v5790 = v5787.z;
                uint v5798 = asuint(asfloat(h_t252_21));
                uint v5799 = (v5798 >> 31u);
                bool v5800 = (v5799 != 0u);
                uint v5801 = (v5800 ? HEAP_VIEW_SLOT : v5798);
                uint v5802 = (v5798 << 4u);
                uint v5803 = min(v5801, NULL_SLOT);
                uint v5812 = asuint(asfloat(h_t253_32));
                uint v5813 = (v5800 ? v5802 : v5812);
                uint v5817 = (v5813 + 144u);
                float4 _cl10 = asfloat(h_ByteAddressBuffer(v5803).Load4(v5817));
                v5819 = _cl10.x;
                v5826 = _cl10.y;
                v5833 = _cl10.z;
                float v5840 = _cl10.w;
                uint v5849 = asuint(asfloat(h_t252_18));
                uint v5850 = min(v5849, NULL_SLOT);
                float4 v5853 = h_Texture1D_float4(v5850).SampleLevel(s0, v5758, 0.0f);
                float v5854 = v5853.x;
                float v5855 = v5853.y;
                float v5856 = v5853.z;
                uint v5857 = (v31 + 1104u);
                uint v5858 = min(v5857, 2147483584u);
                float4 v5859 = asfloat(h_ByteAddressBuffer(v32).Load4(v5858));
                float v5860 = v5859.x;
                float v5862 = v5859.y;
                float v5864 = v5859.z;
                v5866 = v5859.w;
                uint v5868 = (v31 + 2144u);
                uint v5869 = min(v5868, 2147483584u);
                float4 v5870 = asfloat(h_ByteAddressBuffer(v32).Load4(v5869));
                float v5871 = v5870.w;
                uint v5879 = asuint(asfloat(h_t252_0));
                uint v5880 = (v5879 >> 31u);
                bool v5881 = (v5880 != 0u);
                uint v5882 = (v5881 ? HEAP_VIEW_SLOT : v5879);
                uint v5883 = (v5879 << 4u);
                uint v5884 = min(v5882, NULL_SLOT);
                uint v5893 = asuint(asfloat(h_t253_30));
                uint v5894 = (v5881 ? v5883 : v5893);
                uint v5898 = (v5894 + 328u);
                float3 _cl11 = asfloat(h_ByteAddressBuffer(v5884).Load3(v5898));
                float v5900 = _cl11.x;
                float v5907 = _cl11.y;
                float v5914 = _cl11.z;
                float v5916 = (v5907 + -1.0f);
                float v5917 = (v5914 + -1.0f);
                v5918 = mad(v5916, v3887, 1.0f);
                v5919 = mad(v5917, v3887, 1.0f);
                float v5920 = (v5774 - v5789);
                float v5921 = (v5773 - v5788);
                float v5924 = (0.886227548f * v5789);
                float v5925 = (v5775 - v5790);
                float v5929 = (v5871 * v1307);
                float v5930 = saturate(v5929);
                float v5933 = (0.886227548f * v5920);
                float v5936 = (0.886227548f * v5788);
                float v5941 = (v5732 * v5924);
                float v5944 = (0.886227548f * v5921);
                float v5947 = (0.886227548f * v5925);
                float v5951 = (v5732 * v5933);
                float v5955 = (v5732 * v5936);
                float v5958 = (0.886227548f * v5790);
                float v5962 = (v5732 * v5944);
                float v5963 = (v5900 + -1.0f);
                v5964 = mad(v5951, v5930, v5941);
                float v5968 = (v5732 * v5947);
                float v5972 = (v5732 * v5958);
                v5973 = mad(v5962, v5930, v5955);
                v5974 = mad(v5963, v3887, 1.0f);
                float v5975 = (v5964 * v3903);
                bool v5976 = (v5964 == 0.0f);
                bool v5977 = (v5976 || v4362);
                v5978 = (v5977 ? 0.0f : v5975);
                float v5979 = mad(v5702, v1297, 1.0f);
                v5980 = mad(v5968, v5930, v5972);
                float v5981 = (v5973 * v3903);
                bool v5982 = (v5973 == 0.0f);
                bool v5983 = (v5982 || v4362);
                v5984 = (v5983 ? 0.0f : v5981);
                uint v5988 = (v5813 + 240u);
                float4 v5989 = float4(asfloat(h_ByteAddressBuffer(v5803).Load(v5988)), 0.0f, 0.0f, 0.0f);
                v5990 = v5989.x;
                float v5992 = (v5978 * v5978);
                float v5993 = log2(v5979);
                float v5994 = (v5980 * v3903);
                bool v5995 = (v5980 == 0.0f);
                bool v5996 = (v5995 || v4362);
                v5997 = (v5996 ? 0.0f : v5994);
                v6000 = (v5974 == 0.0f);
                float v6002 = (v5860 * v5974);
                v6005 = (v5919 == 0.0f);
                float v6007 = (v5864 * v5919);
                float v6008 = mad(v5984, v5984, v5992);
                v6011 = (v5918 == 0.0f);
                float v6013 = (v5862 * v5918);
                v6018 = (v6002 * v5854);
                v6023 = (v6007 * v5856);
                float v6024 = mad(v5997, v5997, v6008);
                v6029 = (v6013 * v5855);
                float v6030 = (v5695 * v5993);
                bool v6031 = (v5695 == 0.0f);
                bool v6032 = (v5993 == 0.0f);
                bool v6033 = (v6031 || v6032);
                v6034 = (v6033 ? 0.0f : v6030);
                v6035 = mad(v989, v5687, v4364);
                v6036 = mad(v989, v5686, v4364);
                v6037 = sqrt(v6024);
                v6040 = (v6023 == 0.0f);
                v6042 = (v5840 * v6023);
                v6044 = (v6029 == 0.0f);
                v6046 = (v5840 * v6029);
                v6048 = (v6018 == 0.0f);
                v6050 = (v5840 * v6018);
                bool v6051 = (1.0f > v6034);
                if (v6051) {
                    _t42 = 6053u;
                } else {
                    _t42 = 6052u;
                }
            }
            if (_t42 == 6052u)
            {
                float _t581 = v5978;
                float _t582 = v5984;
                float _t583 = v5997;
                v6151 = _t581;
                v6152 = _t582;
                v6153 = _t583;
                _t42 = 6150u;
            }
            if (_t42 == 6053u)
            {
                uint v6054 = min(v5726, 2147483584u);
                float4 v6055 = float4(asfloat(h_ByteAddressBuffer(v5716).Load(v6054)), 0.0f, 0.0f, 0.0f);
                float v6056 = v6055.x;
                uint v6061 = (v544 + 1012u);
                float4 v6062 = float4(asfloat(h_ByteAddressBuffer(v534).Load(v6061)), 0.0f, 0.0f, 0.0f);
                float v6063 = v6062.x;
                uint v6065 = asuint(v6063);
                float v6066 = float(v6065);
                float v6067 = (1.0f / v6066);
                float v6068 = (v6034 - v6067);
                float v6070 = (-0.949999988f + v6034);
                float v6074 = max(0.0f, v6068);
                float v6075 = (19.9999962f * v6070);
                bool v6076 = (v6070 == 0.0f);
                float v6077 = (v6076 ? 0.0f : v6075);
                float v6078 = saturate(v6077);
                uint v6086 = asuint(asfloat(h_t252_14));
                uint v6087 = min(v6086, NULL_SLOT);
                float4 v6090 = h_Texture3D_float4(v6087).SampleLevel(s0, float3(v349, v332, v6074), 0.0f);
                float v6091 = v6090.x;
                float v6092 = v6090.y;
                float v6093 = v6090.z;
                float v6096 = (0.886227548f * v6093);
                float v6100 = (0.886227548f * v6092);
                float v6104 = (0.886227548f * v6091);
                float v6109 = max(0.0f, v6096);
                float v6113 = max(0.0f, v6100);
                float v6117 = max(0.0f, v6104);
                float v6118 = (asfloat(0x80000000u) - v6056);
                float v6119 = mad(v6118, v6109, v5980);
                float v6124 = (v6056 * v6109);
                float v6125 = mad(v6118, v6113, v5964);
                float v6129 = (v6056 * v6113);
                float v6130 = mad(v6118, v6117, v5973);
                float v6134 = (v6056 * v6117);
                float v6135 = mad(v6119, v6078, v6124);
                float v6136 = mad(v6125, v6078, v6129);
                float v6137 = mad(v6130, v6078, v6134);
                float v6138 = (v6135 * v3903);
                bool v6139 = (v6135 == 0.0f);
                bool v6140 = (v6139 || v4362);
                float v6141 = (v6140 ? 0.0f : v6138);
                float v6142 = (v6136 * v3903);
                bool v6143 = (v6136 == 0.0f);
                bool v6144 = (v6143 || v4362);
                float v6145 = (v6144 ? 0.0f : v6142);
                float v6146 = (v6137 * v3903);
                bool v6147 = (v6137 == 0.0f);
                bool v6148 = (v6147 || v4362);
                float v6149 = (v6148 ? 0.0f : v6146);
                float _t584 = v6145;
                float _t585 = v6149;
                float _t586 = v6141;
                v6151 = _t584;
                v6152 = _t585;
                v6153 = _t586;
                _t42 = 6150u;
            }
            if (_t42 == 6150u)
            {
                v6154 = (0.0f < v2674);
                uint v6155 = (v31 + 2576u);
                uint v6156 = min(v6155, 2147483584u);
                float4 v6157 = asfloat(h_ByteAddressBuffer(v32).Load4(v6156));
                float v6158 = v6157.z;
                v6162 = (v2921 == 0.0f);
                float v6164 = (v6158 * v2921);
                float v6165 = (v6164 * v6151);
                bool v6166 = (v6164 == 0.0f);
                bool v6167 = (v6151 == 0.0f);
                bool v6168 = (v6166 || v6167);
                v6169 = (v6168 ? 0.0f : v6165);
                float v6170 = (v6164 * v6152);
                bool v6171 = (v6152 == 0.0f);
                bool v6172 = (v6166 || v6171);
                v6173 = (v6172 ? 0.0f : v6170);
                float v6174 = (v6164 * v6153);
                bool v6175 = (v6153 == 0.0f);
                bool v6176 = (v6166 || v6175);
                v6177 = (v6176 ? 0.0f : v6174);
                float v6178 = (v1624 * v6169);
                bool v6179 = (v1624 == 0.0f);
                bool v6180 = (v6169 == 0.0f);
                bool v6181 = (v6179 || v6180);
                v6182 = (v6181 ? 0.0f : v6178);
                float v6183 = (v1624 * v6173);
                bool v6184 = (v6173 == 0.0f);
                bool v6185 = (v6179 || v6184);
                v6186 = (v6185 ? 0.0f : v6183);
                float v6187 = (v1624 * v6177);
                bool v6188 = (v6177 == 0.0f);
                bool v6189 = (v6179 || v6188);
                v6190 = (v6189 ? 0.0f : v6187);
                if (v6154) {
                    _t42 = 6192u;
                } else {
                    _t42 = 6191u;
                }
            }
            if (_t42 == 6191u)
            {
                float _t587 = 0.0f;
                float _t588 = 0.0f;
                float _t589 = 0.0f;
                v6230 = _t587;
                v6231 = _t588;
                v6232 = _t589;
                _t42 = 6229u;
            }
            if (_t42 == 6192u)
            {
                uint v6193 = (v31 + 1008u);
                uint v6194 = min(v6193, 2147483584u);
                float4 v6195 = asfloat(h_ByteAddressBuffer(v32).Load4(v6194));
                float v6196 = v6195.x;
                float v6198 = mad(v6196, v1306, 0.5f);
                float v6199 = mad(v6196, v1305, 0.5f);
                uint v6207 = asuint(asfloat(h_t252_20));
                uint v6208 = min(v6207, NULL_SLOT);
                float4 v6213 = h_Texture3D_float4(v6208).SampleLevel(s2, float3(v6198, v6199, v1333), 0.0f);
                float v6214 = v6213.x;
                float v6215 = v6213.y;
                float v6216 = v6213.z;
                float v6220 = (v5732 * v6214);
                float v6224 = (v5732 * v6215);
                float v6228 = (v5732 * v6216);
                float _t590 = v6228;
                float _t591 = v6224;
                float _t592 = v6220;
                v6230 = _t590;
                v6231 = _t591;
                v6232 = _t592;
                _t42 = 6229u;
            }
            if (_t42 == 6229u)
            {
                v6233 = asfloat(v4194);
                v6234 = asfloat(v4193);
                v6235 = asfloat(v4192);
                float v6242 = max(v6233, v6234);
                float v6250 = max(v6242, v6235);
                uint v6251 = (v31 + 2368u);
                uint v6252 = min(v6251, 2147483584u);
                float4 v6253 = asfloat(h_ByteAddressBuffer(v32).Load4(v6252));
                float v6254 = v6253.z;
                v6256 = v6253.w;
                float v6258 = mad(v6254, v6250, -1.0f);
                float v6261 = (v6258 * -2.0f);
                float v6262 = saturate(v6261);
                float v6263 = (v6262 * v3898);
                bool v6264 = (v6262 == 0.0f);
                bool v6265 = (v3898 == 0.0f);
                bool v6266 = (v6264 || v6265);
                float v6267 = (v6266 ? 0.0f : v6263);
                float v6268 = mad(v6267, v6267, 1.0f);
                float v6269 = mad(v1072, v6267, v6268);
                float v6270 = (asfloat(0x80000000u) - v6267);
                float v6271 = mad(v6270, v6267, 1.0f);
                float v6272 = log2(v6269);
                float v6273 = (1.5f * v6272);
                bool v6274 = (v6272 == 0.0f);
                float v6275 = (v6274 ? 0.0f : v6273);
                float v6276 = exp2(v6275);
                float v6277 = (1.0f / v6276);
                float v6278 = (v6271 * v6277);
                bool v6279 = (v6271 == 0.0f);
                bool v6280 = (v6277 == 0.0f);
                bool v6281 = (v6279 || v6280);
                float v6282 = (v6281 ? 0.0f : v6278);
                float v6283 = (0.0795774683f * v6282);
                bool v6284 = (v6282 == 0.0f);
                v6285 = (v6284 ? 0.0f : v6283);
                bool v6286 = (0.0f < v3923);
                if (v6286) {
                    _t42 = 6288u;
                } else {
                    _t42 = 6287u;
                }
            }
            if (_t42 == 6287u)
            {
                float _t593 = 0.0f;
                float _t594 = 0.0f;
                float _t595 = 0.0f;
                v6310 = _t593;
                v6311 = _t594;
                v6312 = _t595;
                _t42 = 6309u;
            }
            if (_t42 == 6288u)
            {
                float v6289 = (0.3125f * v3928);
                bool v6290 = (v3928 == 0.0f);
                float v6291 = (v6290 ? 0.0f : v6289);
                float4 v6292 = h_Texture2D_float4(v1104).SampleLevel(s0, float2(v6291, v1217), 0.0f);
                float v6293 = v6292.x;
                float v6294 = v6292.y;
                float v6295 = v6292.z;
                float v6296 = (v6293 * v3923);
                bool v6297 = (v6293 == 0.0f);
                bool v6298 = (v3923 == 0.0f);
                bool v6299 = (v6297 || v6298);
                float v6300 = (v6299 ? 0.0f : v6296);
                float v6301 = (v6294 * v3923);
                bool v6302 = (v6294 == 0.0f);
                bool v6303 = (v6302 || v6298);
                float v6304 = (v6303 ? 0.0f : v6301);
                float v6305 = (v6295 * v3923);
                bool v6306 = (v6295 == 0.0f);
                bool v6307 = (v6306 || v6298);
                float v6308 = (v6307 ? 0.0f : v6305);
                float _t596 = v6308;
                float _t597 = v6304;
                float _t598 = v6300;
                v6310 = _t596;
                v6311 = _t597;
                v6312 = _t598;
                _t42 = 6309u;
            }
            if (_t42 == 6309u)
            {
                bool v6313 = (0.0f < v3933);
                float v6316 = (1.25f * v1333);
                float v6317 = saturate(v6316);
                float v6318 = (v6313 ? v6317 : v1333);
                float v6319 = (v1245 * v3933);
                bool v6320 = (v1245 == 0.0f);
                bool v6321 = (v3933 == 0.0f);
                bool v6322 = (v6320 || v6321);
                float v6323 = (v6322 ? 0.0f : v6319);
                float v6324 = (v6313 ? v6323 : v3923);
                float v6325 = (v1249 * v3933);
                bool v6326 = (v1249 == 0.0f);
                bool v6327 = (v6326 || v6321);
                float v6328 = (v6327 ? 0.0f : v6325);
                float v6329 = (v6313 ? v6328 : v3928);
                float v6330 = (v1253 * v3933);
                bool v6331 = (v1253 == 0.0f);
                bool v6332 = (v6331 || v6321);
                float v6333 = (v6332 ? 0.0f : v6330);
                float v6334 = (v6313 ? v6333 : v3933);
                float v6335 = mad(v6324, v6318, v6312);
                float v6336 = (v6313 ? v6335 : v6312);
                float v6337 = mad(v6329, v6318, v6311);
                float v6338 = (v6313 ? v6337 : v6311);
                float v6339 = mad(v6334, v6318, v6310);
                float v6340 = (v6313 ? v6339 : v6310);
                float v6341 = (v6036 * v4371);
                v6342 = (v6036 == 0.0f);
                bool v6343 = (v4371 == 0.0f);
                bool v6344 = (v6342 || v6343);
                float v6345 = (v6344 ? 0.0f : v6341);
                float v6346 = (v4371 + -0.5f);
                float v6347 = (v6346 * 2.0f);
                float v6348 = saturate(v6347);
                float v6349 = (v5689 * v4371);
                v6350 = (v5689 == 0.0f);
                bool v6351 = (v6350 || v6343);
                float v6352 = (v6351 ? 0.0f : v6349);
                float v6353 = (v2921 * v1213);
                bool v6354 = (v1213 == 0.0f);
                bool v6355 = (v6162 || v6354);
                float v6356 = (v6355 ? 0.0f : v6353);
                float v6357 = (v6345 * v6018);
                bool v6358 = (v6345 == 0.0f);
                bool v6359 = (v6358 || v6048);
                float v6360 = (v6359 ? 0.0f : v6357);
                float v6361 = (v6348 * v6336);
                bool v6362 = (v6348 == 0.0f);
                bool v6363 = (v6336 == 0.0f);
                bool v6364 = (v6362 || v6363);
                v6365 = (v6364 ? 0.0f : v6361);
                float v6366 = (v6352 * v6029);
                bool v6367 = (v6352 == 0.0f);
                bool v6368 = (v6367 || v6044);
                float v6369 = (v6368 ? 0.0f : v6366);
                float v6370 = mad(v6348, v6336, v6285);
                float v6371 = mad(v6348, v6338, v6285);
                float v6372 = (v5990 * v6360);
                bool v6373 = (v5990 == 0.0f);
                bool v6374 = (v6360 == 0.0f);
                bool v6375 = (v6373 || v6374);
                float v6376 = (v6375 ? 0.0f : v6372);
                float v6377 = (v6348 * v6338);
                bool v6378 = (v6338 == 0.0f);
                bool v6379 = (v6362 || v6378);
                v6380 = (v6379 ? 0.0f : v6377);
                float v6381 = (v6348 * v6340);
                bool v6382 = (v6340 == 0.0f);
                bool v6383 = (v6362 || v6382);
                v6384 = (v6383 ? 0.0f : v6381);
                float v6385 = mad(v6348, v6340, v6285);
                float v6386 = (v6356 * v6036);
                bool v6387 = (v6356 == 0.0f);
                bool v6388 = (v6387 || v6342);
                float v6389 = (v6388 ? 0.0f : v6386);
                float v6390 = (v6376 * v6370);
                bool v6391 = (v6376 == 0.0f);
                bool v6392 = (v6370 == 0.0f);
                bool v6393 = (v6391 || v6392);
                v6394 = (v6393 ? 0.0f : v6390);
                float v6395 = (v6356 * v5689);
                bool v6396 = (v6387 || v6350);
                float v6397 = (v6396 ? 0.0f : v6395);
                float v6398 = (v5990 * v6369);
                bool v6399 = (v6369 == 0.0f);
                bool v6400 = (v6373 || v6399);
                float v6401 = (v6400 ? 0.0f : v6398);
                float v6402 = (v6356 * v6035);
                v6403 = (v6035 == 0.0f);
                bool v6404 = (v6387 || v6403);
                float v6405 = (v6404 ? 0.0f : v6402);
                float v6406 = (v6389 * v5974);
                bool v6407 = (v6389 == 0.0f);
                bool v6408 = (v6407 || v6000);
                float v6409 = (v6408 ? 0.0f : v6406);
                float v6410 = (v6035 * v4371);
                bool v6411 = (v6403 || v6343);
                float v6412 = (v6411 ? 0.0f : v6410);
                float v6413 = (v6397 * v5918);
                bool v6414 = (v6397 == 0.0f);
                bool v6415 = (v6414 || v6011);
                float v6416 = (v6415 ? 0.0f : v6413);
                float v6417 = (v6401 * v6371);
                bool v6418 = (v6401 == 0.0f);
                bool v6419 = (v6371 == 0.0f);
                bool v6420 = (v6418 || v6419);
                v6421 = (v6420 ? 0.0f : v6417);
                float v6422 = (v6405 * v5919);
                bool v6423 = (v6405 == 0.0f);
                bool v6424 = (v6423 || v6005);
                float v6425 = (v6424 ? 0.0f : v6422);
                float v6426 = (v6409 * v6037);
                bool v6427 = (v6409 == 0.0f);
                bool v6428 = (v6037 == 0.0f);
                bool v6429 = (v6427 || v6428);
                float v6430 = (v6429 ? 0.0f : v6426);
                float v6431 = (v6412 * v6023);
                bool v6432 = (v6412 == 0.0f);
                bool v6433 = (v6432 || v6040);
                float v6434 = (v6433 ? 0.0f : v6431);
                float v6435 = (1.0f - v4371);
                float v6436 = (v6416 * v6037);
                bool v6437 = (v6416 == 0.0f);
                bool v6438 = (v6437 || v6428);
                float v6439 = (v6438 ? 0.0f : v6436);
                float v6440 = (v6425 * v6037);
                bool v6441 = (v6425 == 0.0f);
                bool v6442 = (v6441 || v6428);
                float v6443 = (v6442 ? 0.0f : v6440);
                float v6444 = (v5819 * v6430);
                bool v6445 = (v5819 == 0.0f);
                bool v6446 = (v6430 == 0.0f);
                bool v6447 = (v6445 || v6446);
                v6448 = (v6447 ? 0.0f : v6444);
                float v6449 = mad(0.5f, v6435, v4371);
                float v6450 = (v5990 * v6434);
                bool v6451 = (v6434 == 0.0f);
                bool v6452 = (v6373 || v6451);
                float v6453 = (v6452 ? 0.0f : v6450);
                float v6454 = (v5826 * v6439);
                bool v6455 = (v5826 == 0.0f);
                bool v6456 = (v6439 == 0.0f);
                bool v6457 = (v6455 || v6456);
                v6458 = (v6457 ? 0.0f : v6454);
                float v6459 = (v5833 * v6443);
                bool v6460 = (v5833 == 0.0f);
                bool v6461 = (v6443 == 0.0f);
                bool v6462 = (v6460 || v6461);
                v6463 = (v6462 ? 0.0f : v6459);
                float v6464 = (v6448 * v6449);
                v6465 = (v6448 == 0.0f);
                bool v6466 = (v6449 == 0.0f);
                bool v6467 = (v6465 || v6466);
                v6468 = (v6467 ? 0.0f : v6464);
                float v6469 = (v6453 * v6385);
                bool v6470 = (v6453 == 0.0f);
                bool v6471 = (v6385 == 0.0f);
                bool v6472 = (v6470 || v6471);
                v6473 = (v6472 ? 0.0f : v6469);
                float v6474 = (v6458 * v6449);
                v6475 = (v6458 == 0.0f);
                bool v6476 = (v6475 || v6466);
                v6477 = (v6476 ? 0.0f : v6474);
                float v6478 = (v6463 * v6449);
                v6479 = (v6463 == 0.0f);
                bool v6480 = (v6479 || v6466);
                v6481 = (v6480 ? 0.0f : v6478);
                if (v6154) {
                    _t42 = 6483u;
                } else {
                    _t42 = 6482u;
                }
            }
            if (_t42 == 6482u)
            {
                float _t599 = 0.0f;
                float _t600 = 0.0f;
                float _t601 = 0.0f;
                v7560 = _t599;
                v7561 = _t600;
                v7562 = _t601;
                _t42 = 7559u;
            }
            if (_t42 == 6483u)
            {
                float v6484 = asfloat(v1274);
                float v6485 = asfloat(v1275);
                float v6486 = asfloat(v1276);
                float v6493 = max(v6484, v6485);
                float v6501 = max(v6493, v6486);
                float v6502 = (asfloat(0x80000000u) - v1297);
                float v6505 = (0.000199999995f * v6502);
                float v6506 = (v6505 + 1.0f);
                float v6507 = saturate(v6506);
                float v6508 = sqrt(v6501);
                float v6511 = (8.0f * v6507);
                float v6512 = (v6511 * v6508);
                bool v6513 = (v6511 == 0.0f);
                bool v6514 = (v6508 == 0.0f);
                bool v6515 = (v6513 || v6514);
                float v6516 = (v6515 ? 0.0f : v6512);
                float v6517 = max(4.0f, v6516);
                v6518 = uint(int(v6517));
                bool v6519 = (int(0u) < int(v6518));
                if (v6519) {
                    _t42 = 6521u;
                } else {
                    _t42 = 6520u;
                }
            }
            if (_t42 == 6520u)
            {
                float _t602 = 1.0f;
                float _t603 = 1.0f;
                float _t604 = 1.0f;
                v7361 = _t602;
                v7362 = _t603;
                v7363 = _t604;
                _t42 = 7360u;
            }
            if (_t42 == 6521u)
            {
                uint v6522 = (v31 + 1184u);
                uint v6523 = min(v6522, 2147483584u);
                float4 v6524 = asfloat(h_ByteAddressBuffer(v32).Load4(v6523));
                v6525 = v6524.x;
                v6527 = v6524.y;
                v6529 = v6524.z;
                uint v6531 = (v31 + 3072u);
                uint v6532 = min(v6531, 2147483584u);
                float4 v6533 = asfloat(h_ByteAddressBuffer(v32).Load4(v6532));
                v6534 = v6533.x;
                uint v6536 = (v31 + 3184u);
                uint v6537 = min(v6536, 2147483584u);
                float4 v6538 = asfloat(h_ByteAddressBuffer(v32).Load4(v6537));
                v6539 = v6538.x;
                uint v6541 = (v31 + 3296u);
                uint v6542 = min(v6541, 2147483584u);
                float4 v6543 = asfloat(h_ByteAddressBuffer(v32).Load4(v6542));
                v6544 = v6543.x;
                uint v6546 = (v31 + 3408u);
                uint v6547 = min(v6546, 2147483584u);
                float4 v6548 = asfloat(h_ByteAddressBuffer(v32).Load4(v6547));
                v6549 = v6548.x;
                uint _t605 = 0u;
                uint _t606 = 0u;
                float _t607 = 1.0f;
                float _t608 = 1.0f;
                float _t609 = 1.0f;
                float _t610 = 0.0f;
                v6552 = _t605;
                v6553 = _t606;
                v6554 = _t607;
                v6555 = _t608;
                v6556 = _t609;
                v6557 = _t610;
                _t42 = 6551u;
            }
            if (_t42 == 6551u)
            {
                uint _t611 = 0u;
                uint _t612 = 0u;
                for (;;)
                {
                    float v6558 = float(int(v6553));
                    float v6559 = (0.5f + v6558);
                    float v6560 = float(int(v6518));
                    float v6561 = (1.0f / v6560);
                    float v6562 = (v6559 * v6561);
                    bool v6563 = (v6559 == 0.0f);
                    bool v6564 = (v6561 == 0.0f);
                    bool v6565 = (v6563 || v6564);
                    float v6566 = (v6565 ? 0.0f : v6562);
                    float v6567 = (v6566 * v6566);
                    float v6568 = (500.0f * v6567);
                    bool v6569 = (v6567 == 0.0f);
                    v6570 = (v6569 ? 0.0f : v6568);
                    v6571 = mad(v6527, v6570, v1305);
                    v6572 = mad(v6525, v6570, v1306);
                    float v6573 = (v6571 - v557);
                    float v6574 = (v6572 - v550);
                    float v6575 = (v6573 * v6573);
                    v6576 = mad(v6529, v6570, v1307);
                    float v6577 = mad(v6574, v6574, v6575);
                    float v6578 = (v573 + v6576);
                    float v6579 = mad(v6578, v6578, v6577);
                    float v6580 = sqrt(v6579);
                    float v6581 = (v6580 - v573);
                    float v6582 = (v6581 - v562);
                    float v6583 = (v6582 * v566);
                    bool v6584 = (v6582 == 0.0f);
                    bool v6585 = (v6584 || v1330);
                    float v6586 = (v6585 ? 0.0f : v6583);
                    v6587 = saturate(v6586);
                    bool v6588 = (1.0f > v6587);
                    bool v6589 = (!(0.0f < v6587));
                    bool v6590 = (v6588 ? v6589 : true);
                    if (v6590) {
                        _t612 = 7307u;
                    } else {
                        _t612 = 6591u;
                    }
                    if (_t612 == 6591u)
                    {
                        uint v6592 = (v31 + 1008u);
                        uint v6593 = min(v6592, 2147483584u);
                        float4 v6594 = asfloat(h_ByteAddressBuffer(v32).Load4(v6593));
                        float v6595 = v6594.x;
                        float v6597 = mad(v6595, v6572, 0.5f);
                        float v6598 = mad(v6595, v6571, 0.5f);
                        uint v6606 = asuint(asfloat(h_t252_25));
                        uint v6607 = min(v6606, NULL_SLOT);
                        float4 v6612 = h_Texture3D_float4(v6607).SampleLevel(s2, float3(v6597, v6598, v6587), 0.0f);
                        v6613 = v6612.x;
                        v6614 = v6612.y;
                        v6615 = v6612.z;
                        v6616 = v6612.w;
                        bool v6617 = (0.0f < v6613);
                        bool v6618 = (0.0f < v6615);
                        bool v6619 = (0.0f < v6616);
                        bool v6620 = (!(0.0f < v6614));
                        bool v6621 = (v6617 ? false : v6620);
                        bool v6622 = (v6618 ? false : v6621);
                        bool v6623 = (v6619 ? false : v6622);
                        if (v6623) {
                            _t612 = 7280u;
                        } else {
                            _t612 = 6624u;
                        }
                    }
                    if (_t612 == 6624u)
                    {
                        uint v6625 = (v31 + 1968u);
                        uint v6626 = min(v6625, 2147483584u);
                        float4 v6627 = asfloat(h_ByteAddressBuffer(v32).Load4(v6626));
                        float v6628 = v6627.x;
                        float v6630 = v6627.y;
                        float v6632 = v6627.z;
                        float v6634 = v44.x;
                        float v6636 = v44.y;
                        uint v6638 = (v31 + 1984u);
                        uint v6639 = min(v6638, 2147483584u);
                        float4 v6640 = asfloat(h_ByteAddressBuffer(v32).Load4(v6639));
                        float v6641 = v6640.x;
                        float v6643 = v6640.y;
                        float v6645 = v6640.z;
                        float v6647 = mad(v6634, v6572, v6628);
                        float v6648 = mad(v6634, v6571, v6630);
                        float v6649 = mad(v6636, v6572, v6641);
                        float v6650 = mad(v6634, v6576, v6632);
                        float v6651 = mad(v6636, v6571, v6643);
                        float v6652 = mad(v6636, v6576, v6645);
                        uint v6660 = asuint(asfloat(h_t252_23));
                        uint v6661 = min(v6660, NULL_SLOT);
                        float4 v6666 = h_Texture3D_float4(v6661).SampleLevel(s4, float3(v6647, v6648, v6650), 2.0f);
                        float v6667 = v6666.x;
                        float v6668 = v6666.y;
                        float4 v6669 = h_Texture3D_float4(v6661).SampleLevel(s4, float3(v6649, v6651, v6652), 2.0f);
                        float v6670 = v6669.x;
                        float v6671 = v6669.y;
                        float v6674 = (32.0f * v6587);
                        float v6675 = saturate(v6674);
                        v6680 = (v6675 * v6613);
                        v6684 = (v6675 * v6614);
                        v6688 = (v6675 * v6615);
                        v6692 = (v6675 * v6616);
                        v6693 = mad(v6667, 2.0f, -1.0f);
                        v6694 = mad(v6668, 2.0f, -1.0f);
                        v6695 = mad(v6671, 2.0f, -1.0f);
                        v6696 = mad(v6670, 2.0f, -1.0f);
                        bool v6697 = (!(0.0f < v6680));
                        if (v6697) {
                            _t612 = 6838u;
                        } else {
                            _t612 = 6698u;
                        }
                    }
                    if (_t612 == 6698u)
                    {
                        uint v6699 = (v31 + 2384u);
                        uint v6700 = min(v6699, 2147483584u);
                        float4 v6701 = asfloat(h_ByteAddressBuffer(v32).Load4(v6700));
                        float v6702 = v6701.x;
                        float v6704 = v6701.y;
                        float v6706 = v6701.z;
                        float v6708 = v6701.w;
                        uint v6710 = (v31 + 2976u);
                        uint v6711 = min(v6710, 2147483584u);
                        float4 v6712 = asfloat(h_ByteAddressBuffer(v32).Load4(v6711));
                        float v6713 = v6712.x;
                        float v6715 = v6712.y;
                        float v6717 = v6712.w;
                        uint v6719 = (v31 + 2992u);
                        uint v6720 = min(v6719, 2147483584u);
                        float4 v6721 = asfloat(h_ByteAddressBuffer(v32).Load4(v6720));
                        float v6722 = v6721.x;
                        float v6724 = v6721.y;
                        float v6726 = v6721.w;
                        uint v6728 = (v31 + 3008u);
                        uint v6729 = min(v6728, 2147483584u);
                        float4 v6730 = asfloat(h_ByteAddressBuffer(v32).Load4(v6729));
                        float v6731 = v6730.x;
                        float v6733 = v6730.z;
                        float v6735 = v6730.w;
                        uint v6737 = (v31 + 3024u);
                        uint v6738 = min(v6737, 2147483584u);
                        float4 v6739 = asfloat(h_ByteAddressBuffer(v32).Load4(v6738));
                        float v6740 = v6739.x;
                        float v6742 = v6739.y;
                        float v6744 = v6739.w;
                        uint v6746 = (v31 + 3040u);
                        uint v6747 = min(v6746, 2147483584u);
                        float4 v6748 = asfloat(h_ByteAddressBuffer(v32).Load4(v6747));
                        float v6749 = v6748.x;
                        float v6751 = v6748.y;
                        float v6753 = v6748.w;
                        float v6755 = (v6724 - v6715);
                        uint v6756 = asuint(v6755);
                        float v6757 = (v6753 - v6744);
                        uint v6758 = asuint(v6757);
                        float v6759 = (v6722 - v6713);
                        uint v6760 = asuint(v6759);
                        float v6761 = (v6726 - v6717);
                        uint v6762 = asuint(v6761);
                        float v6767 = (v6742 * v6696);
                        float v6768 = mad(v6587, v6735, v6733);
                        float v6769 = saturate(v6768);
                        uint v6770 = WaveReadLaneFirst(v6758);
                        uint v6771 = WaveReadLaneFirst(v6756);
                        uint v6772 = WaveReadLaneFirst(v6762);
                        uint v6773 = WaveReadLaneFirst(v6760);
                        float v6778 = (v6740 * v6693);
                        float v6779 = asfloat(v6770);
                        float v6780 = mad(v6779, v6680, v6744);
                        float v6781 = asfloat(v6771);
                        float v6782 = mad(v6781, v6769, v6715);
                        float v6783 = mad(v6751, v6695, v6767);
                        float v6784 = asfloat(v6772);
                        float v6785 = mad(v6784, v6769, v6717);
                        float v6790 = (v6731 * v6680);
                        float v6791 = saturate(v6790);
                        float v6792 = mad(v6749, v6694, v6778);
                        float v6793 = asfloat(v6773);
                        float v6794 = mad(v6793, v6769, v6713);
                        float v6795 = mad(v6783, v6782, v6780);
                        float v6800 = (v6785 * v6791);
                        float v6801 = mad(v6792, v6794, v6795);
                        float v6802 = (v6708 - v6706);
                        uint v6803 = asuint(v6802);
                        float v6808 = (v6800 * v6801);
                        uint v6810 = WaveReadLaneFirst(v6803);
                        float v6814 = max(0.0f, v6808);
                        float v6815 = (asfloat(0x80000000u) - v6814);
                        float v6816 = mad(v6815, v6534, v6680);
                        float v6821 = (v6534 * v6814);
                        float v6822 = abs(v6816);
                        float v6823 = mad(v6822, v6704, v6702);
                        float v6824 = saturate(v6823);
                        float v6825 = asfloat(v6810);
                        float v6826 = mad(v6825, v6824, v6706);
                        float v6831 = (v6826 * v6821);
                        float v6836 = max(0.0f, v6831);
                        uint v6837 = asuint(v6836);
                        v6840 = v6837;
                        _t612 = 6839u;
                    }
                    if (_t612 == 6838u)
                    {
                        v6840 = 0u;
                        _t612 = 6839u;
                    }
                    if (_t612 == 6839u)
                    {
                        bool v6841 = (!(0.0f < v6684));
                        if (v6841) {
                            _t612 = 6986u;
                        } else {
                            _t612 = 6842u;
                        }
                    }
                    if (_t612 == 6842u)
                    {
                        uint v6843 = (v31 + 2384u);
                        uint v6844 = min(v6843, 2147483584u);
                        float4 v6845 = asfloat(h_ByteAddressBuffer(v32).Load4(v6844));
                        float v6846 = v6845.x;
                        float v6848 = v6845.y;
                        float v6850 = v6845.z;
                        float v6852 = v6845.w;
                        uint v6854 = (v31 + 3088u);
                        uint v6855 = min(v6854, 2147483584u);
                        float4 v6856 = asfloat(h_ByteAddressBuffer(v32).Load4(v6855));
                        float v6857 = v6856.x;
                        float v6859 = v6856.y;
                        float v6861 = v6856.w;
                        uint v6863 = (v31 + 3104u);
                        uint v6864 = min(v6863, 2147483584u);
                        float4 v6865 = asfloat(h_ByteAddressBuffer(v32).Load4(v6864));
                        float v6866 = v6865.x;
                        float v6868 = v6865.y;
                        float v6870 = v6865.w;
                        uint v6872 = (v31 + 3120u);
                        uint v6873 = min(v6872, 2147483584u);
                        float4 v6874 = asfloat(h_ByteAddressBuffer(v32).Load4(v6873));
                        float v6875 = v6874.x;
                        float v6877 = v6874.z;
                        float v6879 = v6874.w;
                        uint v6881 = (v31 + 3136u);
                        uint v6882 = min(v6881, 2147483584u);
                        float4 v6883 = asfloat(h_ByteAddressBuffer(v32).Load4(v6882));
                        float v6884 = v6883.x;
                        float v6886 = v6883.y;
                        float v6888 = v6883.w;
                        uint v6890 = (v31 + 3152u);
                        uint v6891 = min(v6890, 2147483584u);
                        float4 v6892 = asfloat(h_ByteAddressBuffer(v32).Load4(v6891));
                        float v6893 = v6892.x;
                        float v6895 = v6892.y;
                        float v6897 = v6892.w;
                        float v6899 = (v6868 - v6859);
                        uint v6900 = asuint(v6899);
                        float v6901 = (v6897 - v6888);
                        uint v6902 = asuint(v6901);
                        float v6903 = (v6866 - v6857);
                        uint v6904 = asuint(v6903);
                        float v6905 = (v6870 - v6861);
                        uint v6906 = asuint(v6905);
                        float v6911 = (v6886 * v6696);
                        float v6912 = mad(v6587, v6879, v6877);
                        float v6913 = saturate(v6912);
                        uint v6914 = WaveReadLaneFirst(v6902);
                        uint v6915 = WaveReadLaneFirst(v6900);
                        uint v6916 = WaveReadLaneFirst(v6906);
                        uint v6917 = WaveReadLaneFirst(v6904);
                        float v6922 = (v6884 * v6693);
                        float v6923 = asfloat(v6914);
                        float v6924 = mad(v6923, v6684, v6888);
                        float v6925 = asfloat(v6915);
                        float v6926 = mad(v6925, v6913, v6859);
                        float v6927 = mad(v6895, v6695, v6911);
                        float v6928 = asfloat(v6916);
                        float v6929 = mad(v6928, v6913, v6861);
                        float v6934 = (v6875 * v6684);
                        float v6935 = saturate(v6934);
                        float v6936 = mad(v6893, v6694, v6922);
                        float v6937 = asfloat(v6917);
                        float v6938 = mad(v6937, v6913, v6857);
                        float v6939 = mad(v6927, v6926, v6924);
                        float v6944 = (v6929 * v6935);
                        float v6945 = mad(v6936, v6938, v6939);
                        float v6946 = (v6852 - v6850);
                        uint v6947 = asuint(v6946);
                        float v6952 = (v6944 * v6945);
                        uint v6954 = WaveReadLaneFirst(v6947);
                        float v6958 = max(0.0f, v6952);
                        float v6959 = (asfloat(0x80000000u) - v6958);
                        float v6960 = mad(v6959, v6539, v6684);
                        float v6965 = (v6539 * v6958);
                        float v6966 = abs(v6960);
                        float v6967 = mad(v6966, v6848, v6846);
                        float v6968 = saturate(v6967);
                        float v6969 = asfloat(v6954);
                        float v6970 = mad(v6969, v6968, v6850);
                        float v6975 = (v6970 * v6965);
                        float v6977 = asfloat(v6840);
                        float v6984 = max(v6977, v6975);
                        uint v6985 = asuint(v6984);
                        v6988 = v6985;
                        _t612 = 6987u;
                    }
                    if (_t612 == 6986u)
                    {
                        v6988 = v6840;
                        _t612 = 6987u;
                    }
                    if (_t612 == 6987u)
                    {
                        bool v6989 = (!(0.0f < v6688));
                        if (v6989) {
                            _t612 = 7134u;
                        } else {
                            _t612 = 6990u;
                        }
                    }
                    if (_t612 == 6990u)
                    {
                        uint v6991 = (v31 + 2384u);
                        uint v6992 = min(v6991, 2147483584u);
                        float4 v6993 = asfloat(h_ByteAddressBuffer(v32).Load4(v6992));
                        float v6994 = v6993.x;
                        float v6996 = v6993.y;
                        float v6998 = v6993.z;
                        float v7000 = v6993.w;
                        uint v7002 = (v31 + 3200u);
                        uint v7003 = min(v7002, 2147483584u);
                        float4 v7004 = asfloat(h_ByteAddressBuffer(v32).Load4(v7003));
                        float v7005 = v7004.x;
                        float v7007 = v7004.y;
                        float v7009 = v7004.w;
                        uint v7011 = (v31 + 3216u);
                        uint v7012 = min(v7011, 2147483584u);
                        float4 v7013 = asfloat(h_ByteAddressBuffer(v32).Load4(v7012));
                        float v7014 = v7013.x;
                        float v7016 = v7013.y;
                        float v7018 = v7013.w;
                        uint v7020 = (v31 + 3232u);
                        uint v7021 = min(v7020, 2147483584u);
                        float4 v7022 = asfloat(h_ByteAddressBuffer(v32).Load4(v7021));
                        float v7023 = v7022.x;
                        float v7025 = v7022.z;
                        float v7027 = v7022.w;
                        uint v7029 = (v31 + 3248u);
                        uint v7030 = min(v7029, 2147483584u);
                        float4 v7031 = asfloat(h_ByteAddressBuffer(v32).Load4(v7030));
                        float v7032 = v7031.x;
                        float v7034 = v7031.y;
                        float v7036 = v7031.w;
                        uint v7038 = (v31 + 3264u);
                        uint v7039 = min(v7038, 2147483584u);
                        float4 v7040 = asfloat(h_ByteAddressBuffer(v32).Load4(v7039));
                        float v7041 = v7040.x;
                        float v7043 = v7040.y;
                        float v7045 = v7040.w;
                        float v7047 = (v7016 - v7007);
                        uint v7048 = asuint(v7047);
                        float v7049 = (v7045 - v7036);
                        uint v7050 = asuint(v7049);
                        float v7051 = (v7014 - v7005);
                        uint v7052 = asuint(v7051);
                        float v7053 = (v7018 - v7009);
                        uint v7054 = asuint(v7053);
                        float v7059 = (v7034 * v6696);
                        float v7060 = mad(v6587, v7027, v7025);
                        float v7061 = saturate(v7060);
                        uint v7062 = WaveReadLaneFirst(v7050);
                        uint v7063 = WaveReadLaneFirst(v7048);
                        uint v7064 = WaveReadLaneFirst(v7054);
                        uint v7065 = WaveReadLaneFirst(v7052);
                        float v7070 = (v7032 * v6693);
                        float v7071 = asfloat(v7062);
                        float v7072 = mad(v7071, v6688, v7036);
                        float v7073 = asfloat(v7063);
                        float v7074 = mad(v7073, v7061, v7007);
                        float v7075 = mad(v7043, v6695, v7059);
                        float v7076 = asfloat(v7064);
                        float v7077 = mad(v7076, v7061, v7009);
                        float v7082 = (v7023 * v6688);
                        float v7083 = saturate(v7082);
                        float v7084 = mad(v7041, v6694, v7070);
                        float v7085 = asfloat(v7065);
                        float v7086 = mad(v7085, v7061, v7005);
                        float v7087 = mad(v7075, v7074, v7072);
                        float v7092 = (v7077 * v7083);
                        float v7093 = mad(v7084, v7086, v7087);
                        float v7094 = (v7000 - v6998);
                        uint v7095 = asuint(v7094);
                        float v7100 = (v7092 * v7093);
                        uint v7102 = WaveReadLaneFirst(v7095);
                        float v7106 = max(0.0f, v7100);
                        float v7107 = (asfloat(0x80000000u) - v7106);
                        float v7108 = mad(v7107, v6544, v6688);
                        float v7113 = (v6544 * v7106);
                        float v7114 = abs(v7108);
                        float v7115 = mad(v7114, v6996, v6994);
                        float v7116 = saturate(v7115);
                        float v7117 = asfloat(v7102);
                        float v7118 = mad(v7117, v7116, v6998);
                        float v7123 = (v7118 * v7113);
                        float v7125 = asfloat(v6988);
                        float v7132 = max(v7125, v7123);
                        uint v7133 = asuint(v7132);
                        v7136 = v7133;
                        _t612 = 7135u;
                    }
                    if (_t612 == 7134u)
                    {
                        v7136 = v6988;
                        _t612 = 7135u;
                    }
                    if (_t612 == 7135u)
                    {
                        bool v7137 = (!(0.0f < v6692));
                        if (v7137) {
                            _t612 = 7279u;
                        } else {
                            _t612 = 7138u;
                        }
                    }
                    if (_t612 == 7138u)
                    {
                        uint v7139 = (v31 + 2384u);
                        uint v7140 = min(v7139, 2147483584u);
                        float4 v7141 = asfloat(h_ByteAddressBuffer(v32).Load4(v7140));
                        float v7142 = v7141.x;
                        float v7144 = v7141.y;
                        float v7146 = v7141.z;
                        float v7148 = v7141.w;
                        uint v7150 = (v31 + 3312u);
                        uint v7151 = min(v7150, 2147483584u);
                        float4 v7152 = asfloat(h_ByteAddressBuffer(v32).Load4(v7151));
                        float v7153 = v7152.x;
                        float v7155 = v7152.y;
                        float v7157 = v7152.w;
                        uint v7159 = (v31 + 3328u);
                        uint v7160 = min(v7159, 2147483584u);
                        float4 v7161 = asfloat(h_ByteAddressBuffer(v32).Load4(v7160));
                        float v7162 = v7161.x;
                        float v7164 = v7161.y;
                        float v7166 = v7161.w;
                        uint v7168 = (v31 + 3344u);
                        uint v7169 = min(v7168, 2147483584u);
                        float4 v7170 = asfloat(h_ByteAddressBuffer(v32).Load4(v7169));
                        float v7171 = v7170.x;
                        float v7173 = v7170.z;
                        float v7175 = v7170.w;
                        uint v7177 = (v31 + 3360u);
                        uint v7178 = min(v7177, 2147483584u);
                        float4 v7179 = asfloat(h_ByteAddressBuffer(v32).Load4(v7178));
                        float v7180 = v7179.x;
                        float v7182 = v7179.y;
                        float v7184 = v7179.w;
                        uint v7186 = (v31 + 3376u);
                        uint v7187 = min(v7186, 2147483584u);
                        float4 v7188 = asfloat(h_ByteAddressBuffer(v32).Load4(v7187));
                        float v7189 = v7188.x;
                        float v7191 = v7188.y;
                        float v7193 = v7188.w;
                        float v7195 = (v7148 - v7146);
                        float v7196 = (v7164 - v7155);
                        uint v7197 = asuint(v7196);
                        float v7198 = (v7193 - v7184);
                        uint v7199 = asuint(v7198);
                        float v7200 = (v7162 - v7153);
                        uint v7201 = asuint(v7200);
                        float v7202 = (v7166 - v7157);
                        uint v7203 = asuint(v7202);
                        float v7208 = (v7182 * v6696);
                        float v7209 = mad(v6587, v7175, v7173);
                        float v7210 = saturate(v7209);
                        uint v7211 = WaveReadLaneFirst(v7197);
                        uint v7212 = WaveReadLaneFirst(v7199);
                        uint v7213 = WaveReadLaneFirst(v7203);
                        uint v7214 = WaveReadLaneFirst(v7201);
                        float v7219 = (v7180 * v6693);
                        float v7220 = asfloat(v7211);
                        float v7221 = mad(v7220, v7210, v7155);
                        float v7222 = asfloat(v7212);
                        float v7223 = mad(v7222, v6692, v7184);
                        float v7224 = mad(v7191, v6695, v7208);
                        float v7225 = mad(v7189, v6694, v7219);
                        float v7226 = asfloat(v7213);
                        float v7227 = mad(v7226, v7210, v7157);
                        float v7232 = (v7171 * v6692);
                        float v7233 = saturate(v7232);
                        float v7234 = asfloat(v7214);
                        float v7235 = mad(v7234, v7210, v7153);
                        float v7236 = mad(v7224, v7221, v7223);
                        float v7241 = (v7227 * v7233);
                        float v7242 = mad(v7225, v7235, v7236);
                        float v7247 = (v7241 * v7242);
                        float v7252 = max(0.0f, v7247);
                        float v7253 = (asfloat(0x80000000u) - v7252);
                        float v7254 = mad(v7253, v6549, v6692);
                        float v7259 = (v6549 * v7252);
                        float v7260 = abs(v7254);
                        float v7261 = mad(v7260, v7144, v7142);
                        float v7262 = saturate(v7261);
                        float v7263 = mad(v7195, v7262, v7146);
                        float v7268 = (v7263 * v7259);
                        float v7270 = asfloat(v7136);
                        float v7277 = max(v7270, v7268);
                        uint v7278 = asuint(v7277);
                        v7282 = v7278;
                        _t612 = 7281u;
                    }
                    if (_t612 == 7279u)
                    {
                        v7282 = v7136;
                        _t612 = 7281u;
                    }
                    if (_t612 == 7280u)
                    {
                        v7282 = 0u;
                        _t612 = 7281u;
                    }
                    if (_t612 == 7281u)
                    {
                        float v7283 = asfloat(v7282);
                        float v7284 = saturate(v7283);
                        uint v7285 = (v31 + 944u);
                        uint v7286 = min(v7285, 2147483584u);
                        float4 v7287 = asfloat(h_ByteAddressBuffer(v32).Load4(v7286));
                        float v7288 = v7287.x;
                        float v7290 = v7287.y;
                        float v7292 = v7287.z;
                        float v7298 = (v7288 * v7284);
                        float v7302 = (v7290 * v7284);
                        float v7306 = (v7292 * v7284);
                        float _t613 = v7306;
                        float _t614 = v7302;
                        float _t615 = v7298;
                        v7309 = _t613;
                        v7310 = _t614;
                        v7311 = _t615;
                        _t612 = 7308u;
                    }
                    if (_t612 == 7307u)
                    {
                        float _t616 = 0.0f;
                        float _t617 = 0.0f;
                        float _t618 = 0.0f;
                        v7309 = _t616;
                        v7310 = _t617;
                        v7311 = _t618;
                        _t612 = 7308u;
                    }
                    if (_t612 == 7308u)
                    {
                        float v7312 = (v6570 - v6557);
                        float v7313 = (-1.44269502f * v7312);
                        bool v7314 = (v7312 == 0.0f);
                        float v7315 = (v7314 ? 0.0f : v7313);
                        float v7316 = (v7315 * v7311);
                        bool v7317 = (v7315 == 0.0f);
                        bool v7318 = (v7311 == 0.0f);
                        bool v7319 = (v7317 || v7318);
                        float v7320 = (v7319 ? 0.0f : v7316);
                        float v7321 = (v7315 * v7310);
                        bool v7322 = (v7310 == 0.0f);
                        bool v7323 = (v7317 || v7322);
                        float v7324 = (v7323 ? 0.0f : v7321);
                        float v7325 = (v7315 * v7309);
                        bool v7326 = (v7309 == 0.0f);
                        bool v7327 = (v7317 || v7326);
                        float v7328 = (v7327 ? 0.0f : v7325);
                        float v7329 = exp2(v7320);
                        float v7330 = exp2(v7324);
                        float v7331 = exp2(v7328);
                        float v7332 = (v7329 * v6556);
                        bool v7333 = (v7329 == 0.0f);
                        bool v7334 = (v6556 == 0.0f);
                        bool v7335 = (v7333 || v7334);
                        v7336 = (v7335 ? 0.0f : v7332);
                        float v7337 = (v7330 * v6555);
                        bool v7338 = (v7330 == 0.0f);
                        bool v7339 = (v6555 == 0.0f);
                        bool v7340 = (v7338 || v7339);
                        v7341 = (v7340 ? 0.0f : v7337);
                        bool v7342 = (0.0f == v7336);
                        float v7343 = (v7331 * v6554);
                        bool v7344 = (v7331 == 0.0f);
                        bool v7345 = (v6554 == 0.0f);
                        bool v7346 = (v7344 || v7345);
                        v7347 = (v7346 ? 0.0f : v7343);
                        bool v7348 = (0.0f == v7341);
                        bool v7349 = (0.0f == v7347);
                        bool v7350 = (v7348 || v7342);
                        bool v7351 = (v7349 || v7350);
                        if (v7351) {
                            _t611 = 7359u; break;
                        } else {
                            _t612 = 7352u;
                        }
                    }
                    if (_t612 == 7352u)
                    {
                        v7353 = (v6553 + 1u);
                        bool v7354 = (int(v7353) >= int(v6518));
                        if (v7354) {
                            _t611 = 7358u; break;
                        } else {
                            _t612 = 7355u;
                        }
                    }
                    if (_t612 == 7355u)
                    {
                        uint v7356 = (v6552 + 1u);
                        bool v7357 = (v7356 < 65536u);
                        if (v7357) {
                            uint _t619 = v7356;
                            uint _t620 = v7353;
                            float _t621 = v7347;
                            float _t622 = v7341;
                            float _t623 = v7336;
                            float _t624 = v6570;
                            v6552 = _t619;
                            v6553 = _t620;
                            v6554 = _t621;
                            v6555 = _t622;
                            v6556 = _t623;
                            v6557 = _t624;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t42 = _t611;
            }
            if (_t42 == 7358u)
            {
                float _t625 = v7347;
                float _t626 = v7341;
                float _t627 = v7336;
                v7361 = _t625;
                v7362 = _t626;
                v7363 = _t627;
                _t42 = 7360u;
            }
            if (_t42 == 7359u)
            {
                float _t628 = v7347;
                float _t629 = v7341;
                float _t630 = v7336;
                v7361 = _t628;
                v7362 = _t629;
                v7363 = _t630;
                _t42 = 7360u;
            }
            if (_t42 == 7360u)
            {
                float v7364 = (-0.100000001f + v4357);
                float v7365 = (-0.00999999978f + v7363);
                float v7366 = (-0.00999999978f + v7362);
                float v7367 = (-0.00999999978f + v7361);
                float v7368 = (v7364 + v4370);
                float v7369 = (1.01010096f * v7365);
                bool v7370 = (v7365 == 0.0f);
                float v7371 = (v7370 ? 0.0f : v7369);
                float v7372 = saturate(v7371);
                float v7373 = (asfloat(0x80000000u) - v7365);
                float v7374 = (v7373 * 1.01010096f);
                bool v7375 = (v7373 == 0.0f);
                float v7376 = (v7375 ? 0.0f : v7374);
                float v7377 = (v7376 + 1.0f);
                float v7378 = saturate(v7377);
                float v7379 = (1.01010096f * v7367);
                bool v7380 = (v7367 == 0.0f);
                float v7381 = (v7380 ? 0.0f : v7379);
                float v7382 = saturate(v7381);
                float v7383 = (asfloat(0x80000000u) - v7367);
                float v7384 = (v7383 * 1.01010096f);
                bool v7385 = (v7383 == 0.0f);
                float v7386 = (v7385 ? 0.0f : v7384);
                float v7387 = (v7386 + 1.0f);
                float v7388 = saturate(v7387);
                float v7389 = (1.01010096f * v7366);
                bool v7390 = (v7366 == 0.0f);
                float v7391 = (v7390 ? 0.0f : v7389);
                float v7392 = saturate(v7391);
                float v7393 = (asfloat(0x80000000u) - v7366);
                float v7394 = (v7393 * 1.01010096f);
                bool v7395 = (v7393 == 0.0f);
                float v7396 = (v7395 ? 0.0f : v7394);
                float v7397 = (v7396 + 1.0f);
                float v7398 = saturate(v7397);
                float v7401 = (1.11111116f * v7368);
                float v7402 = saturate(v7401);
                float v7403 = asfloat(v3876);
                float v7404 = asfloat(v3875);
                float v7405 = asfloat(v3874);
                float v7412 = max(v7403, v7404);
                float v7420 = max(v7412, v7405);
                float v7421 = mad(0.5f, v7388, v7382);
                float v7422 = mad(0.5f, v7378, v7372);
                float v7423 = mad(0.5f, v7398, v7392);
                float v7424 = (v7402 * v5676);
                bool v7425 = (v7402 == 0.0f);
                bool v7426 = (v5676 == 0.0f);
                bool v7427 = (v7425 || v7426);
                float v7428 = (v7427 ? 0.0f : v7424);
                float v7429 = mad(v7402, v5676, -1.0f);
                uint v7430 = (v31 + 2080u);
                uint v7431 = min(v7430, 2147483584u);
                float4 v7432 = asfloat(h_ByteAddressBuffer(v32).Load4(v7431));
                float v7433 = v7432.x;
                float v7435 = v7432.y;
                float v7437 = v7432.z;
                uint v7439 = (v31 + 2096u);
                uint v7440 = min(v7439, 2147483584u);
                float4 v7441 = asfloat(h_ByteAddressBuffer(v32).Load4(v7440));
                float v7442 = v7441.x;
                float v7444 = v7441.y;
                float v7446 = v7441.z;
                float v7448 = (v7422 * v6448);
                bool v7449 = (v7422 == 0.0f);
                bool v7450 = (v7449 || v6465);
                float v7451 = (v7450 ? 0.0f : v7448);
                float v7452 = (v7423 * v6458);
                bool v7453 = (v7423 == 0.0f);
                bool v7454 = (v7453 || v6475);
                float v7455 = (v7454 ? 0.0f : v7452);
                float v7456 = (v7421 * v6463);
                bool v7457 = (v7421 == 0.0f);
                bool v7458 = (v7457 || v6479);
                float v7459 = (v7458 ? 0.0f : v7456);
                float v7460 = mad(v7402, v5677, -1.0f);
                float v7461 = (v7402 * v5677);
                bool v7462 = (v5677 == 0.0f);
                bool v7463 = (v7425 || v7462);
                float v7464 = (v7463 ? 0.0f : v7461);
                float v7465 = (v7402 * v5678);
                bool v7466 = (v5678 == 0.0f);
                bool v7467 = (v7425 || v7466);
                float v7468 = (v7467 ? 0.0f : v7465);
                float v7469 = mad(v7402, v5678, -1.0f);
                float v7470 = abs(v5866);
                float v7471 = mad(v7470, v7429, 1.0f);
                float v7472 = mad(v7470, v7460, 1.0f);
                bool v7475 = (v7372 == 0.0f);
                float v7477 = (v6050 * v7372);
                bool v7480 = (v7392 == 0.0f);
                float v7482 = (v6046 * v7392);
                float v7483 = mad(v7470, v7469, 1.0f);
                float v7484 = (v7471 * v7372);
                bool v7485 = (v7471 == 0.0f);
                bool v7486 = (v7485 || v7475);
                float v7487 = (v7486 ? 0.0f : v7484);
                float v7488 = (asfloat(0x80000000u) - v7471);
                float v7489 = mad(v7488, v7372, 1.0f);
                float v7490 = (v7472 * v7392);
                bool v7491 = (v7472 == 0.0f);
                bool v7492 = (v7491 || v7480);
                float v7493 = (v7492 ? 0.0f : v7490);
                float v7494 = (asfloat(0x80000000u) - v7472);
                float v7495 = mad(v7494, v7392, 1.0f);
                bool v7498 = (v7382 == 0.0f);
                float v7500 = (v6042 * v7382);
                float v7501 = (v7483 * v7382);
                bool v7502 = (v7483 == 0.0f);
                bool v7503 = (v7502 || v7498);
                float v7504 = (v7503 ? 0.0f : v7501);
                float v7505 = mad(0.75f, v7489, v7487);
                float v7506 = mad(v7420, v7433, v7442);
                float v7507 = saturate(v7506);
                float v7508 = mad(v7420, v7435, v7444);
                float v7509 = saturate(v7508);
                float v7510 = (asfloat(0x80000000u) - v7483);
                float v7511 = mad(v7510, v7382, 1.0f);
                float v7512 = mad(0.75f, v7495, v7493);
                float v7513 = mad(v7420, v7437, v7446);
                float v7514 = saturate(v7513);
                float v7515 = (v7507 * v1218);
                bool v7516 = (v7507 == 0.0f);
                bool v7517 = (v1218 == 0.0f);
                bool v7518 = (v7516 || v7517);
                float v7519 = (v7518 ? 0.0f : v7515);
                float v7520 = mad(0.75f, v7511, v7504);
                float v7525 = (v7514 * v6232);
                float v7526 = mad(0.318309873f, v7509, v7519);
                float v7527 = (v7526 + v6365);
                float v7528 = (v7526 + v6380);
                float v7529 = (v7526 + v6384);
                float v7530 = (v7477 * v7527);
                bool v7531 = (v7477 == 0.0f);
                bool v7532 = (v7527 == 0.0f);
                bool v7533 = (v7531 || v7532);
                float v7534 = (v7533 ? 0.0f : v7530);
                float v7535 = (v7482 * v7528);
                bool v7536 = (v7482 == 0.0f);
                bool v7537 = (v7528 == 0.0f);
                bool v7538 = (v7536 || v7537);
                float v7539 = (v7538 ? 0.0f : v7535);
                float v7540 = (v7500 * v7529);
                bool v7541 = (v7500 == 0.0f);
                bool v7542 = (v7529 == 0.0f);
                bool v7543 = (v7541 || v7542);
                float v7544 = (v7543 ? 0.0f : v7540);
                float v7548 = (v7514 * v6231);
                float v7552 = (v7514 * v6230);
                float v7553 = mad(v7534, v7428, v7451);
                float v7554 = mad(v7539, v7464, v7455);
                float v7555 = mad(v7544, v7468, v7459);
                float v7556 = mad(v7525, v7505, v7553);
                float v7557 = mad(v7548, v7512, v7554);
                float v7558 = mad(v7552, v7520, v7555);
                float _t631 = v7558;
                float _t632 = v7557;
                float _t633 = v7556;
                v7560 = _t631;
                v7561 = _t632;
                v7562 = _t633;
                _t42 = 7559u;
            }
            if (_t42 == 7559u)
            {
                uint v7563 = (v31 + 2176u);
                uint v7564 = min(v7563, 2147483584u);
                float4 v7565 = asfloat(h_ByteAddressBuffer(v32).Load4(v7564));
                float v7566 = v7565.x;
                float v7568 = v7565.y;
                float v7570 = v7565.z;
                uint v7572 = (v31 + 2208u);
                uint v7573 = min(v7572, 2147483584u);
                float4 v7574 = asfloat(h_ByteAddressBuffer(v32).Load4(v7573));
                float v7575 = v7574.z;
                uint v7577 = (v31 + 2224u);
                uint v7578 = min(v7577, 2147483584u);
                float4 v7579 = asfloat(h_ByteAddressBuffer(v32).Load4(v7578));
                float v7580 = v7579.x;
                float v7582 = v7579.y;
                float v7584 = v7579.z;
                float v7586 = v7579.w;
                uint v7588 = (v31 + 2240u);
                uint v7589 = min(v7588, 2147483584u);
                float4 v7590 = asfloat(h_ByteAddressBuffer(v32).Load4(v7589));
                float v7591 = v7590.x;
                float v7593 = v7590.y;
                float v7595 = v7590.z;
                float v7597 = v7590.w;
                float v7599 = (1.0f / v7575);
                float v7600 = mad(v7584, v1306, v7580);
                float v7601 = mad(v7586, v1305, v7582);
                uint v7602 = (v31 + 2256u);
                uint v7603 = min(v7602, 2147483584u);
                float4 v7604 = asfloat(h_ByteAddressBuffer(v32).Load4(v7603));
                v7605 = v7604.x;
                v7607 = v7604.y;
                v7609 = v7604.z;
                v7611 = v7604.w;
                float v7613 = (v1307 * v7599);
                bool v7614 = (v7599 == 0.0f);
                bool v7615 = (v5683 || v7614);
                float v7616 = (v7615 ? 0.0f : v7613);
                float v7617 = log2(v7616);
                bool v7618 = (v7609 == -1.0f);
                float v7619 = (1.0f + v7617);
                float v7620 = (v6256 + v7619);
                float v7625 = max(0.0f, v7620);
                uint v7633 = asuint(asfloat(h_t252_12));
                uint v7634 = min(v7633, NULL_SLOT);
                float4 v7639 = h_Texture2D_float4(v7634).SampleLevel(s5, float2(v7600, v7601), v7625);
                float v7640 = v7639.x;
                float v7641 = v7639.y;
                float v7642 = v7639.z;
                uint v7643 = (v31 + 2192u);
                uint v7644 = min(v7643, 2147483584u);
                float4 v7645 = asfloat(h_ByteAddressBuffer(v32).Load4(v7644));
                float v7646 = v7645.y;
                float v7648 = v7645.z;
                float v7650 = v7645.w;
                float v7652 = (v2932 * v2932);
                uint v7653 = (v31 + 2880u);
                uint v7654 = min(v7653, 2147483584u);
                float4 v7655 = asfloat(h_ByteAddressBuffer(v32).Load4(v7654));
                float v7656 = v7655.y;
                float v7658 = v7655.z;
                float v7660 = v7655.w;
                float v7662 = mad(v2933, v2933, v7652);
                float v7663 = mad(v2940, v2940, v7662);
                float v7664 = (v7597 - v7595);
                float v7665 = sqrt(v7663);
                float v7666 = mad(v7648, v1307, v7646);
                float v7667 = (1.0f - v7666);
                float v7668 = saturate(v7667);
                float v7669 = mad(v7665, v7591, v7593);
                float v7670 = saturate(v7669);
                float v7671 = log2(v7668);
                float v7672 = mad(v7664, v7670, v7595);
                float v7673 = (v7650 * v7671);
                bool v7674 = (v7650 == 0.0f);
                bool v7675 = (v7671 == 0.0f);
                bool v7676 = (v7674 || v7675);
                float v7677 = (v7676 ? 0.0f : v7673);
                float v7678 = exp2(v7677);
                float v7679 = mad(v7566, v7640, v7656);
                float v7680 = mad(v7568, v7641, v7658);
                float v7681 = mad(v7570, v7642, v7660);
                float v7682 = (v7678 * v7679);
                bool v7683 = (v7678 == 0.0f);
                bool v7684 = (v7679 == 0.0f);
                bool v7685 = (v7683 || v7684);
                float v7686 = (v7685 ? 0.0f : v7682);
                float v7687 = (v7678 * v7680);
                bool v7688 = (v7680 == 0.0f);
                bool v7689 = (v7683 || v7688);
                float v7690 = (v7689 ? 0.0f : v7687);
                float v7691 = (v7678 * v7681);
                bool v7692 = (v7681 == 0.0f);
                bool v7693 = (v7683 || v7692);
                float v7694 = (v7693 ? 0.0f : v7691);
                float v7695 = (v7686 * v7672);
                bool v7696 = (v7686 == 0.0f);
                bool v7697 = (v7672 == 0.0f);
                bool v7698 = (v7696 || v7697);
                v7699 = (v7698 ? 0.0f : v7695);
                float v7700 = (v7690 * v7672);
                bool v7701 = (v7690 == 0.0f);
                bool v7702 = (v7701 || v7697);
                v7703 = (v7702 ? 0.0f : v7700);
                float v7704 = (v7694 * v7672);
                bool v7705 = (v7694 == 0.0f);
                bool v7706 = (v7705 || v7697);
                v7707 = (v7706 ? 0.0f : v7704);
                if (v7618) {
                    _t42 = 7728u;
                } else {
                    _t42 = 7708u;
                }
            }
            if (_t42 == 7708u)
            {
                float v7709 = (v1305 - v7607);
                float v7710 = (v1306 - v7605);
                float v7711 = (1.0f - v7611);
                float v7712 = (v7709 * v7709);
                float v7713 = mad(v7710, v7710, v7712);
                float v7714 = sqrt(v7713);
                float v7715 = (1.0f / v7711);
                float v7716 = (asfloat(0x80000000u) - v7611);
                float v7717 = mad(v7609, v7714, v7716);
                float v7718 = (v7717 * v7715);
                bool v7719 = (v7717 == 0.0f);
                bool v7720 = (v7715 == 0.0f);
                bool v7721 = (v7719 || v7720);
                float v7722 = (v7721 ? 0.0f : v7718);
                float v7723 = saturate(v7722);
                float v7724 = (-2.0f * v7723);
                float v7725 = (v7724 + 3.0f);
                float v7726 = (v7723 * v7723);
                float v7727 = mad(v7726, v7725, 9.99999975e-05f);
                v7730 = v7727;
                _t42 = 7729u;
            }
            if (_t42 == 7728u)
            {
                v7730 = 1.0f;
                _t42 = 7729u;
            }
            if (_t42 == 7729u)
            {
                float v7731 = (v7703 * v7730);
                bool v7732 = (v7703 == 0.0f);
                bool v7733 = (v7730 == 0.0f);
                bool v7734 = (v7732 || v7733);
                float v7735 = (v7734 ? 0.0f : v7731);
                float v7736 = (v4356 ? v3903 : 1.0f);
                float v7737 = (v6177 + v6481);
                float v7738 = (-0.25f + v4371);
                float v7739 = (v7699 * v7730);
                bool v7740 = (v7699 == 0.0f);
                bool v7741 = (v7740 || v7733);
                float v7742 = (v7741 ? 0.0f : v7739);
                float v7743 = (v7707 * v7730);
                bool v7744 = (v7707 == 0.0f);
                bool v7745 = (v7744 || v7733);
                float v7746 = (v7745 ? 0.0f : v7743);
                float v7747 = (v6173 + v6468);
                float v7748 = (v1709 * v5689);
                bool v7749 = (v1709 == 0.0f);
                bool v7750 = (v7749 || v6350);
                float v7751 = (v7750 ? 0.0f : v7748);
                float v7752 = mad(v7736, v7735, v6421);
                float v7753 = (v7735 * v2921);
                bool v7754 = (v7735 == 0.0f);
                bool v7755 = (v7754 || v6162);
                float v7756 = (v7755 ? 0.0f : v7753);
                float v7759 = (1.33333337f * v7738);
                float v7760 = saturate(v7759);
                float v7761 = (v6169 + v6477);
                float v7762 = mad(v7736, v7742, v6394);
                float v7763 = mad(v7736, v7746, v6473);
                float v7764 = (v1705 * v6036);
                bool v7765 = (v1705 == 0.0f);
                bool v7766 = (v7765 || v6342);
                float v7767 = (v7766 ? 0.0f : v7764);
                float v7768 = (v1686 * v6035);
                bool v7769 = (v1686 == 0.0f);
                bool v7770 = (v7769 || v6403);
                float v7771 = (v7770 ? 0.0f : v7768);
                float v7772 = (v7742 * v2921);
                bool v7773 = (v7742 == 0.0f);
                bool v7774 = (v7773 || v6162);
                float v7775 = (v7774 ? 0.0f : v7772);
                float v7776 = (v7746 * v2921);
                bool v7777 = (v7746 == 0.0f);
                bool v7778 = (v7777 || v6162);
                float v7779 = (v7778 ? 0.0f : v7776);
                float v7780 = mad(v7756, v7736, v6182);
                uint v7784 = (v147 + 1224u);
                float4 v7785 = float4(asfloat(h_ByteAddressBuffer(v137).Load(v7784)), 0.0f, 0.0f, 0.0f);
                float v7786 = v7785.x;
                uint v7788 = asuint(v7786);
                float v7789 = (v7751 * v7760);
                bool v7790 = (v7751 == 0.0f);
                bool v7791 = (v7760 == 0.0f);
                bool v7792 = (v7790 || v7791);
                float v7793 = (v7792 ? 0.0f : v7789);
                uint v7794 = asuint(v7793);
                float v7795 = asfloat(v3875);
                float v7796 = (v7561 * v7795);
                bool v7797 = (v7561 == 0.0f);
                bool v7798 = (v7795 == 0.0f);
                bool v7799 = (v7797 || v7798);
                float v7800 = (v7799 ? 0.0f : v7796);
                float v7801 = asfloat(v3876);
                float v7802 = (v7562 * v7801);
                bool v7803 = (v7562 == 0.0f);
                bool v7804 = (v7801 == 0.0f);
                bool v7805 = (v7803 || v7804);
                float v7806 = (v7805 ? 0.0f : v7802);
                float v7807 = mad(v7775, v7736, v6186);
                float v7808 = (v7767 * v7760);
                bool v7809 = (v7767 == 0.0f);
                bool v7810 = (v7809 || v7791);
                float v7811 = (v7810 ? 0.0f : v7808);
                uint v7812 = asuint(v7811);
                float v7813 = asfloat(v3874);
                float v7814 = (v7560 * v7813);
                bool v7815 = (v7560 == 0.0f);
                bool v7816 = (v7813 == 0.0f);
                bool v7817 = (v7815 || v7816);
                float v7818 = (v7817 ? 0.0f : v7814);
                float v7819 = mad(v7779, v7736, v6190);
                float v7820 = (v7771 * v7760);
                bool v7821 = (v7771 == 0.0f);
                bool v7822 = (v7821 || v7791);
                float v7823 = (v7822 ? 0.0f : v7820);
                uint v7824 = asuint(v7823);
                float v7825 = (v7801 + v3873);
                float v7826 = (v7795 + v3872);
                float v7827 = (v7813 + v3871);
                float v7828 = mad(v7780, v3872, v7800);
                float v7829 = mad(v7752, v2921, v7761);
                float v7830 = mad(v7762, v2921, v7747);
                float v7831 = mad(v7807, v3873, v7806);
                float v7832 = mad(v7763, v2921, v7737);
                float v7833 = mad(v7819, v3871, v7818);
                float v7834 = (v7825 + v6233);
                float v7836 = (v7826 + v6234);
                float v7838 = min(v7793, 0.0f);
                float v7839 = max(v7793, 0.0f);
                float v7840 = min(v7839, v7786);
                float v7841 = max(v7838, v7840);
                float v7842 = min(v7838, v7786);
                uint v7843 = (v7794 & 2147483647u);
                bool v7844 = (v7843 > 2139095040u);
                uint v7845 = (v7788 & 2147483647u);
                bool v7846 = (v7845 > 2139095040u);
                bool v7847 = (v7844 || v7846);
                float v7848 = (v7847 ? v7842 : v7841);
                float v7849 = min(v7811, 0.0f);
                float v7850 = max(v7811, 0.0f);
                float v7851 = min(v7850, v7786);
                float v7852 = max(v7849, v7851);
                float v7853 = min(v7849, v7786);
                uint v7854 = (v7812 & 2147483647u);
                bool v7855 = (v7854 > 2139095040u);
                bool v7856 = (v7855 || v7846);
                float v7857 = (v7856 ? v7853 : v7852);
                float v7858 = min(v7823, 0.0f);
                float v7859 = max(v7823, 0.0f);
                float v7860 = min(v7859, v7786);
                float v7861 = max(v7858, v7860);
                float v7862 = min(v7858, v7786);
                uint v7863 = (v7824 & 2147483647u);
                bool v7864 = (v7863 > 2139095040u);
                bool v7865 = (v7864 || v7846);
                float v7866 = (v7865 ? v7862 : v7861);
                float v7867 = mad(v7830, v6233, v7831);
                float v7868 = mad(v7829, v6234, v7828);
                float v7869 = (v7848 * v2921);
                bool v7870 = (v7848 == 0.0f);
                bool v7871 = (v7870 || v6162);
                float v7872 = (v7871 ? 0.0f : v7869);
                v7873 = (v1296 + v1285);
                v7874 = asuint(v7873);
                float v7875 = (v7857 * v2921);
                bool v7876 = (v7857 == 0.0f);
                bool v7877 = (v7876 || v6162);
                float v7878 = (v7877 ? 0.0f : v7875);
                float v7879 = mad(v7832, v6235, v7833);
                float v7880 = (v7866 * v2921);
                bool v7881 = (v7866 == 0.0f);
                bool v7882 = (v7881 || v6162);
                float v7883 = (v7882 ? 0.0f : v7880);
                float v7884 = (v7827 + v6235);
                v7886 = asfloat(v918);
                bool v7887 = (v7886 < v7873);
                v7888 = mad(v7878, v7736, v7867);
                v7889 = mad(v7872, v7736, v7868);
                v7890 = mad(v7883, v7736, v7879);
                float v7897 = max(v7834, v7836);
                v7905 = max(v7897, v7884);
                v7907 = max(9.99999997e-07f, v4190);
                v7908 = max(9.99999997e-07f, v4189);
                v7909 = max(9.99999997e-07f, v4191);
                bool v7910 = (!(v1285 < v7886));
                bool v7911 = (v7887 ? v7910 : true);
                if (v7911) {
                    _t42 = 7990u;
                } else {
                    _t42 = 7912u;
                }
            }
            if (_t42 == 7912u)
            {
                float v7913 = (v7886 - v1285);
                float v7914 = (1.0f / v7907);
                float v7917 = (-1.44269502f * v7913);
                float v7918 = (1.0f / v7909);
                float v7923 = (v7917 * v4190);
                float v7927 = (v7917 * v4189);
                float v7931 = (v7917 * v4191);
                float v7932 = (1.0f / v7908);
                float v7933 = exp2(v7923);
                float v7934 = exp2(v7927);
                float v7935 = exp2(v7931);
                float v7936 = (1.0f - v7933);
                float v7937 = (1.0f - v7934);
                float v7938 = (v7936 * v7888);
                bool v7939 = (v7936 == 0.0f);
                bool v7940 = (v7888 == 0.0f);
                bool v7941 = (v7939 || v7940);
                float v7942 = (v7941 ? 0.0f : v7938);
                float v7943 = asfloat(v1274);
                float v7944 = (v7933 * v7943);
                bool v7945 = (v7933 == 0.0f);
                bool v7946 = (v7943 == 0.0f);
                bool v7947 = (v7945 || v7946);
                float v7948 = (v7947 ? 0.0f : v7944);
                float v7949 = (1.0f - v7935);
                float v7950 = (v7937 * v7889);
                bool v7951 = (v7937 == 0.0f);
                bool v7952 = (v7889 == 0.0f);
                bool v7953 = (v7951 || v7952);
                float v7954 = (v7953 ? 0.0f : v7950);
                float v7955 = (v7942 * v7914);
                bool v7956 = (v7942 == 0.0f);
                bool v7957 = (v7914 == 0.0f);
                bool v7958 = (v7956 || v7957);
                float v7959 = (v7958 ? 0.0f : v7955);
                float v7960 = (v7949 * v7890);
                bool v7961 = (v7949 == 0.0f);
                bool v7962 = (v7890 == 0.0f);
                bool v7963 = (v7961 || v7962);
                float v7964 = (v7963 ? 0.0f : v7960);
                float v7965 = (v7954 * v7932);
                bool v7966 = (v7954 == 0.0f);
                bool v7967 = (v7932 == 0.0f);
                bool v7968 = (v7966 || v7967);
                float v7969 = (v7968 ? 0.0f : v7965);
                float v7970 = asfloat(v1276);
                float v7971 = (v7935 * v7970);
                bool v7972 = (v7935 == 0.0f);
                bool v7973 = (v7970 == 0.0f);
                bool v7974 = (v7972 || v7973);
                float v7975 = (v7974 ? 0.0f : v7971);
                float v7976 = mad(v7959, v7943, v1259);
                float v7977 = (v7964 * v7918);
                bool v7978 = (v7964 == 0.0f);
                bool v7979 = (v7918 == 0.0f);
                bool v7980 = (v7978 || v7979);
                float v7981 = (v7980 ? 0.0f : v7977);
                float v7982 = asfloat(v1275);
                float v7983 = (v7934 * v7982);
                bool v7984 = (v7934 == 0.0f);
                bool v7985 = (v7982 == 0.0f);
                bool v7986 = (v7984 || v7985);
                float v7987 = (v7986 ? 0.0f : v7983);
                float v7988 = mad(v7969, v7982, v1260);
                float v7989 = mad(v7981, v7970, v1261);
                uint _t634 = 1u;
                float _t635 = v7989;
                float _t636 = v7988;
                float _t637 = v7976;
                float _t638 = v7975;
                float _t639 = v7948;
                float _t640 = v7987;
                v7992 = _t634;
                v7993 = _t635;
                v7994 = _t636;
                v7995 = _t637;
                v7996 = _t638;
                v7997 = _t639;
                v7998 = _t640;
                _t42 = 7991u;
            }
            if (_t42 == 7990u)
            {
                uint _t641 = v1270;
                float _t642 = v1271;
                float _t643 = v1272;
                float _t644 = v1273;
                float _t645 = v1279;
                float _t646 = v1280;
                float _t647 = v1281;
                v7992 = _t641;
                v7993 = _t642;
                v7994 = _t643;
                v7995 = _t644;
                v7996 = _t645;
                v7997 = _t646;
                v7998 = _t647;
                _t42 = 7991u;
            }
            if (_t42 == 7991u)
            {
                float v8001 = (-1.44269502f * v1296);
                float v8002 = (1.0f / v2664);
                bool v8003 = (0.0f < v2664);
                float v8004 = asfloat(v1269);
                float v8005 = (v1285 - v8004);
                float v8010 = (v8001 * v4190);
                float v8014 = (v8001 * v4191);
                float v8018 = (v8001 * v4189);
                float v8019 = (1.0f / v7907);
                float v8020 = (v2666 * v8002);
                bool v8021 = (v2666 == 0.0f);
                bool v8022 = (v8002 == 0.0f);
                bool v8023 = (v8021 || v8022);
                float v8024 = (v8023 ? 0.0f : v8020);
                float v8025 = (v2663 * v8002);
                bool v8026 = (v2663 == 0.0f);
                bool v8027 = (v8026 || v8022);
                float v8028 = (v8027 ? 0.0f : v8025);
                float v8029 = exp2(v8010);
                float v8030 = exp2(v8018);
                float v8031 = asfloat(v1256);
                float v8032 = (v8031 + 1.0f);
                uint v8033 = asuint(v8032);
                float v8034 = exp2(v8014);
                float v8035 = (1.0f - v8029);
                v8036 = WaveReadLaneFirst(v8033);
                float v8037 = (1.0f / v7909);
                float v8038 = (v8035 * v7888);
                bool v8039 = (v8035 == 0.0f);
                bool v8040 = (v7888 == 0.0f);
                bool v8041 = (v8039 || v8040);
                float v8042 = (v8041 ? 0.0f : v8038);
                float v8043 = (1.0f - v8030);
                float v8044 = (v2665 * v8002);
                bool v8045 = (v2665 == 0.0f);
                bool v8046 = (v8045 || v8022);
                float v8047 = (v8046 ? 0.0f : v8044);
                float v8048 = (1.0f - v8034);
                float v8049 = (1.0f / v7908);
                float v8050 = (v8043 * v7889);
                bool v8051 = (v8043 == 0.0f);
                bool v8052 = (v7889 == 0.0f);
                bool v8053 = (v8051 || v8052);
                float v8054 = (v8053 ? 0.0f : v8050);
                float v8055 = (v8042 * v8019);
                bool v8056 = (v8042 == 0.0f);
                bool v8057 = (v8019 == 0.0f);
                bool v8058 = (v8056 || v8057);
                float v8059 = (v8058 ? 0.0f : v8055);
                float v8061 = (v8048 * v7890);
                bool v8062 = (v8048 == 0.0f);
                bool v8063 = (v7890 == 0.0f);
                bool v8064 = (v8062 || v8063);
                float v8065 = (v8064 ? 0.0f : v8061);
                float v8066 = (1.0f / v927);
                float v8067 = asfloat(v1274);
                v8068 = mad(v8059, v8067, v1259);
                float v8069 = (v8029 * v8067);
                bool v8070 = (v8029 == 0.0f);
                bool v8071 = (v8067 == 0.0f);
                bool v8072 = (v8070 || v8071);
                v8073 = (v8072 ? 0.0f : v8069);
                v8074 = asuint(v8073);
                float v8075 = (v8065 * v8037);
                bool v8076 = (v8065 == 0.0f);
                bool v8077 = (v8037 == 0.0f);
                bool v8078 = (v8076 || v8077);
                float v8079 = (v8078 ? 0.0f : v8075);
                float v8081 = (v8054 * v8049);
                bool v8082 = (v8054 == 0.0f);
                bool v8083 = (v8049 == 0.0f);
                bool v8084 = (v8082 || v8083);
                float v8085 = (v8084 ? 0.0f : v8081);
                float v8087 = asfloat(v1276);
                v8088 = mad(v8079, v8087, v1261);
                float v8095 = max(v8059, v8085);
                float v8103 = max(v8095, v8079);
                float v8104 = asfloat(v1275);
                v8105 = mad(v8085, v8104, v1260);
                float v8106 = (v8073 * v8073);
                float v8107 = (v8034 * v8087);
                bool v8108 = (v8034 == 0.0f);
                bool v8109 = (v8087 == 0.0f);
                bool v8110 = (v8108 || v8109);
                v8111 = (v8110 ? 0.0f : v8107);
                v8112 = asuint(v8111);
                float v8113 = max(9.99999996e-13f, v8103);
                float v8114 = (v7873 * v8066);
                v8115 = (v7873 == 0.0f);
                bool v8116 = (v8066 == 0.0f);
                bool v8117 = (v8115 || v8116);
                float v8118 = (v8117 ? 0.0f : v8114);
                v8119 = saturate(v8118);
                float v8120 = (v8106 * v8106);
                float v8121 = (v8030 * v8104);
                bool v8122 = (v8030 == 0.0f);
                bool v8123 = (v8104 == 0.0f);
                bool v8124 = (v8122 || v8123);
                v8125 = (v8124 ? 0.0f : v8121);
                v8126 = asuint(v8125);
                v8127 = mad(v8113, v1285, v1266);
                v8128 = (v8113 + v1263);
                float v8129 = (v8003 ? v8024 : 0.0f);
                v8130 = mad(v8129, v8113, v1267);
                float v8131 = (v8003 ? v8047 : 0.0f);
                v8132 = mad(v8131, v8113, v1265);
                float v8133 = (v8003 ? v8028 : 0.0f);
                v8134 = mad(v8133, v8113, v1264);
                float v8135 = mad(v8120, v8005, v8004);
                v8136 = asuint(v8135);
                v8137 = (v8113 + v1268);
                bool v8138 = (1.0f > v8119);
                if (v8138) {
                    _t42 = 8140u;
                } else {
                    _t42 = 8139u;
                }
            }
            if (_t42 == 8139u)
            {
                float _t648 = v1282;
                float _t649 = v1296;
                v8344 = _t648;
                v8345 = _t649;
                _t42 = 8343u;
            }
            if (_t42 == 8140u)
            {
                float v8141 = (v1012 + -1.0f);
                uint v8142 = (v31 + 2464u);
                uint v8143 = min(v8142, 2147483584u);
                float4 v8144 = asfloat(h_ByteAddressBuffer(v32).Load4(v8143));
                float v8145 = v8144.x;
                float v8147 = v8144.y;
                float v8149 = v8144.z;
                float v8151 = v8144.w;
                uint v8153 = (v31 + 2480u);
                uint v8154 = min(v8153, 2147483584u);
                float4 v8155 = asfloat(h_ByteAddressBuffer(v32).Load4(v8154));
                float v8156 = v8155.x;
                uint v8158 = asuint(v8156);
                float v8159 = v8155.y;
                uint v8161 = asuint(v8159);
                float v8162 = v8155.z;
                uint v8164 = asuint(v8162);
                float v8165 = v8155.w;
                uint v8167 = (v31 + 2496u);
                uint v8168 = min(v8167, 2147483584u);
                float4 v8169 = asfloat(h_ByteAddressBuffer(v32).Load4(v8168));
                float v8170 = v8169.z;
                uint v8172 = (v31 + 2512u);
                uint v8173 = min(v8172, 2147483584u);
                float4 v8174 = asfloat(h_ByteAddressBuffer(v32).Load4(v8173));
                float v8175 = v8174.x;
                float v8177 = mad(v8149, v7873, 1.0f);
                float v8178 = float(v8161);
                float v8179 = float(v8158);
                float v8180 = float(v8164);
                float v8181 = log2(v8177);
                float v8182 = (-1.0f + v8178);
                float v8187 = (v8178 * v332);
                float v8188 = (-1.0f + v8179);
                float v8193 = (v8179 * v349);
                float v8194 = (-1.0f + v8180);
                float v8196 = floor(v8187);
                float v8198 = floor(v8193);
                float v8200 = (v8151 * v8181);
                bool v8201 = (v8151 == 0.0f);
                bool v8202 = (v8181 == 0.0f);
                bool v8203 = (v8201 || v8202);
                float v8204 = (v8203 ? 0.0f : v8200);
                float v8210 = min(v8182, v8196);
                float v8211 = (v1010 + -1.0f);
                float v8217 = min(v8188, v8198);
                float v8218 = (v8180 * v8204);
                bool v8219 = (v8180 == 0.0f);
                bool v8220 = (v8204 == 0.0f);
                bool v8221 = (v8219 || v8220);
                float v8222 = (v8221 ? 0.0f : v8218);
                uint v8230 = asuint(asfloat(h_t252_1));
                uint v8231 = min(v8230, NULL_SLOT);
                float4 v8234 = h_Texture3D_float4(v8231).SampleLevel(s0, float3(v349, v332, v8204), 0.0f);
                float v8235 = v8234.x;
                uint v8236 = uint(int(v8210));
                float v8237 = mad(v8119, v8211, 1.0f);
                uint v8238 = uint(int(v8217));
                float v8239 = floor(v8222);
                float v8241 = (1.0f - v1282);
                float v8242 = saturate(v8241);
                float v8243 = mad(v8237, v1008, -0.100000001f);
                float v8249 = min(v8194, v8239);
                float v8256 = max(v8073, v8125);
                float v8264 = max(v8256, v8111);
                uint v8265 = uint(int(v8249));
                float v8266 = (1.0f - v8264);
                uint v8274 = asuint(asfloat(h_t252_8));
                uint v8275 = min(v8274, NULL_SLOT);
                float4 v8278 = h_Texture3D_float4(v8275).Load(int4(int(v8238), int(v8236), int(v8265), int(0u)));
                float v8279 = v8278.x;
                float v8280 = float(int(v8265));
                float v8284 = (v8145 * v7873);
                float v8289 = (v8170 * v8280);
                float v8290 = exp2(v8284);
                float v8295 = (v8165 * v8289);
                float v8296 = exp2(v8295);
                float v8297 = (-1.0f + v8290);
                float v8298 = (v8147 * v8297);
                bool v8299 = (v8147 == 0.0f);
                bool v8300 = (v8297 == 0.0f);
                bool v8301 = (v8299 || v8300);
                float v8302 = (v8301 ? 0.0f : v8298);
                float v8303 = saturate(v8302);
                float v8304 = (-1.0f + v8296);
                float v8305 = mad(v8303, v8243, 0.100000001f);
                float v8306 = (asfloat(0x80000000u) - v8175);
                float v8307 = mad(v8304, v8306, v7873);
                float v8312 = max(0.0f, v8307);
                float v8313 = (asfloat(0x80000000u) - v8242);
                float v8314 = mad(v8313, v8119, v8235);
                float v8315 = saturate(v8314);
                float v8316 = mad(0.100000001f, v8266, 1.0f);
                float v8317 = mad(v8141, v8315, 1.0f);
                float v8318 = (v1282 - v8315);
                float v8323 = max(0.0f, v8318);
                float v8324 = (v8279 - v8312);
                float v8329 = (v8317 * v8305);
                float v8331 = (v8316 * v8324);
                bool v8332 = (v8316 == 0.0f);
                bool v8333 = (v8324 == 0.0f);
                bool v8334 = (v8332 || v8333);
                float v8335 = (v8334 ? 0.0f : v8331);
                float v8342 = min(v8329, v8335);
                float _t650 = v8323;
                float _t651 = v8342;
                v8344 = _t650;
                v8345 = _t651;
                _t42 = 8343u;
            }
            if (_t42 == 8343u)
            {
                float v8346 = max(0.100000001f, v8345);
                v8347 = asuint(v8346);
                if (v408) {
                    _t42 = 8348u;
                } else {
                    _t42 = 8431u;
                }
            }
            if (_t42 == 8348u)
            {
                uint v8352 = (v544 + 576u);
                float4 v8353 = float4(asfloat(h_ByteAddressBuffer(v534).Load(v8352)), 0.0f, 0.0f, 0.0f);
                float v8354 = v8353.x;
                uint v8359 = (v544 + 592u);
                float2 _cl12 = asfloat(h_ByteAddressBuffer(v534).Load2(v8359));
                float v8361 = _cl12.x;
                float v8368 = _cl12.y;
                float v8370 = (1.0f / v8354);
                float v8373 = (68.0f * v8361);
                float v8374 = (v1277 * v8370);
                bool v8375 = (v1277 == 0.0f);
                bool v8376 = (v8370 == 0.0f);
                bool v8377 = (v8375 || v8376);
                float v8378 = (v8377 ? 0.0f : v8374);
                float v8379 = saturate(v8378);
                float v8380 = (v7873 * v8370);
                bool v8381 = (v8115 || v8376);
                float v8382 = (v8381 ? 0.0f : v8380);
                float v8383 = saturate(v8382);
                float v8384 = mad(v8379, v8368, 1.0f);
                float v8385 = mad(v8383, v8368, 1.0f);
                float v8386 = log2(v8384);
                float v8387 = log2(v8385);
                float v8388 = (v8373 * v8386);
                bool v8389 = (v8373 == 0.0f);
                bool v8390 = (v8386 == 0.0f);
                bool v8391 = (v8389 || v8390);
                float v8392 = (v8391 ? 0.0f : v8388);
                float v8393 = (v8373 * v8387);
                bool v8394 = (v8387 == 0.0f);
                bool v8395 = (v8389 || v8394);
                float v8396 = (v8395 ? 0.0f : v8393);
                v8397 = uint(int(v8392));
                v8398 = uint(int(v8396));
                bool v8399 = (int(v8397) < int(v8398));
                if (v8399) {
                    _t42 = 8400u;
                } else {
                    _t42 = 8431u;
                }
            }
            if (_t42 == 8400u)
            {
                uint _t652 = 0u;
                uint _t653 = v8397;
                v8402 = _t652;
                v8403 = _t653;
                _t42 = 8401u;
            }
            if (_t42 == 8401u)
            {
                uint _t654 = 0u;
                for (;;)
                {
                    uint v8411 = asuint(asfloat(h_t252_28));
                    uint v8412 = min(v8411, NULL_SLOT);
                    h_RWTexture3D_float4(v8412)[uint3(v261, v262, v8403)] = float4(v8068, v8105, v8088, 0.0f);
                    uint v8422 = asuint(asfloat(h_t252_27));
                    uint v8423 = min(v8422, NULL_SLOT);
                    h_RWTexture3D_float4(v8423)[uint3(v261, v262, v8403)] = float4(v8073, v8125, v8111, 1.0f);
                    v8426 = (1u + v8403);
                    bool v8427 = (v8426 == v8398);
                    if (v8427) {
                        break;
                    } else {
                        _t654 = 8428u;
                    }
                    if (_t654 == 8428u)
                    {
                        uint v8429 = (v8402 + 1u);
                        bool v8430 = (v8429 < 65536u);
                        if (v8430) {
                            uint _t655 = v8429;
                            uint _t656 = v8426;
                            v8402 = _t655;
                            v8403 = _t656;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t42 = 8431u;
            }
            if (_t42 == 8431u)
            {
                bool v8432 = (v925 >= v8125);
                bool v8433 = (v925 >= v8111);
                bool v8434 = (v7873 > v855);
                float v8435 = asfloat(v1258);
                float v8442 = max(v8435, v7905);
                uint v8443 = asuint(v8442);
                v8444 = (v1257 + 1u);
                bool v8445 = (0.0f < v2916);
                bool v8446 = (0.0f > v2916);
                bool v8447 = (v8445 || v8446);
                bool v8448 = (v7873 > v872);
                bool v8449 = (int(v8444) > int(9999u));
                v8450 = (v8448 ? v1258 : v8443);
                bool v8451 = (!(v925 >= v8073));
                bool v8452 = (v8432 ? v8451 : true);
                bool v8453 = (v8433 ? v8452 : true);
                bool v8454 = (v8434 ? false : v8453);
                bool v8455 = (v8447 ? false : v8454);
                bool v8456 = (v8449 ? false : v8455);
                if (v8456) {
                    _t42 = 8458u;
                } else {
                    break;
                }
            }
            if (_t42 == 8458u)
            {
                uint v8459 = (v1255 + 1u);
                bool v8460 = (v8459 < 65536u);
                if (v8460) {
                    uint _t657 = v8459;
                    uint _t658 = v8036;
                    uint _t659 = v8444;
                    uint _t660 = v8450;
                    float _t661 = v8068;
                    float _t662 = v8105;
                    float _t663 = v8088;
                    uint _t664 = v7874;
                    float _t665 = v8128;
                    float _t666 = v8134;
                    float _t667 = v8132;
                    float _t668 = v8127;
                    float _t669 = v8130;
                    float _t670 = v8137;
                    uint _t671 = v8136;
                    uint _t672 = v7992;
                    float _t673 = v7993;
                    float _t674 = v7994;
                    float _t675 = v7995;
                    uint _t676 = v8074;
                    uint _t677 = v8126;
                    uint _t678 = v8112;
                    float _t679 = v7873;
                    float _t680 = v2916;
                    float _t681 = v7996;
                    float _t682 = v7997;
                    float _t683 = v7998;
                    float _t684 = v8344;
                    uint _t685 = v8347;
                    uint _t686 = v4194;
                    v1255 = _t657;
                    v1256 = _t658;
                    v1257 = _t659;
                    v1258 = _t660;
                    v1259 = _t661;
                    v1260 = _t662;
                    v1261 = _t663;
                    v1262 = _t664;
                    v1263 = _t665;
                    v1264 = _t666;
                    v1265 = _t667;
                    v1266 = _t668;
                    v1267 = _t669;
                    v1268 = _t670;
                    v1269 = _t671;
                    v1270 = _t672;
                    v1271 = _t673;
                    v1272 = _t674;
                    v1273 = _t675;
                    v1274 = _t676;
                    v1275 = _t677;
                    v1276 = _t678;
                    v1277 = _t679;
                    v1278 = _t680;
                    v1279 = _t681;
                    v1280 = _t682;
                    v1281 = _t683;
                    v1282 = _t684;
                    v1283 = _t685;
                    v1284 = _t686;
                    continue;
                } else {
                    return;
                }
            }
        }
        _t11 = 8457u;
    }
    if (_t11 == 8457u)
    {
        uint _t687 = v8450;
        float _t688 = v8068;
        float _t689 = v8105;
        float _t690 = v8088;
        float _t691 = v8128;
        float _t692 = v8134;
        float _t693 = v8132;
        float _t694 = v8127;
        float _t695 = v8130;
        float _t696 = v8137;
        uint _t697 = v8136;
        uint _t698 = v7992;
        float _t699 = v7993;
        float _t700 = v7994;
        float _t701 = v7995;
        float _t702 = v8073;
        float _t703 = v8125;
        float _t704 = v8111;
        float _t705 = v2916;
        float _t706 = v7996;
        float _t707 = v7997;
        float _t708 = v7998;
        uint _t709 = v7874;
        uint _t710 = v8036;
        float _t711 = v7873;
        v8463 = _t687;
        v8464 = _t688;
        v8465 = _t689;
        v8466 = _t690;
        v8467 = _t691;
        v8468 = _t692;
        v8469 = _t693;
        v8470 = _t694;
        v8471 = _t695;
        v8472 = _t696;
        v8473 = _t697;
        v8474 = _t698;
        v8475 = _t699;
        v8476 = _t700;
        v8477 = _t701;
        v8478 = _t702;
        v8479 = _t703;
        v8480 = _t704;
        v8481 = _t705;
        v8482 = _t706;
        v8483 = _t707;
        v8484 = _t708;
        v8485 = _t709;
        v8486 = _t710;
        v8487 = _t711;
        _t11 = 8462u;
    }
    if (_t11 == 8461u)
    {
        uint _t712 = 0u;
        float _t713 = 0.0f;
        float _t714 = 0.0f;
        float _t715 = 0.0f;
        float _t716 = 0.0f;
        float _t717 = 0.0f;
        float _t718 = 0.0f;
        float _t719 = 0.0f;
        float _t720 = 0.0f;
        float _t721 = 0.0f;
        uint _t722 = v490;
        uint _t723 = 0u;
        float _t724 = 0.0f;
        float _t725 = 0.0f;
        float _t726 = 0.0f;
        float _t727 = 1.0f;
        float _t728 = 1.0f;
        float _t729 = 1.0f;
        float _t730 = 0.0f;
        float _t731 = 1.0f;
        float _t732 = 1.0f;
        float _t733 = 1.0f;
        uint _t734 = v490;
        uint _t735 = 0u;
        float _t736 = 0.0f;
        v8463 = _t712;
        v8464 = _t713;
        v8465 = _t714;
        v8466 = _t715;
        v8467 = _t716;
        v8468 = _t717;
        v8469 = _t718;
        v8470 = _t719;
        v8471 = _t720;
        v8472 = _t721;
        v8473 = _t722;
        v8474 = _t723;
        v8475 = _t724;
        v8476 = _t725;
        v8477 = _t726;
        v8478 = _t727;
        v8479 = _t728;
        v8480 = _t729;
        v8481 = _t730;
        v8482 = _t731;
        v8483 = _t732;
        v8484 = _t733;
        v8485 = _t734;
        v8486 = _t735;
        v8487 = _t736;
        _t11 = 8462u;
    }
    if (_t11 == 8462u)
    {
        if (v408) {
            _t11 = 8488u;
        } else {
            _t11 = 8575u;
        }
    }
    if (_t11 == 8488u)
    {
        uint v8492 = (v544 + 576u);
        float4 v8493 = float4(asfloat(h_ByteAddressBuffer(v534).Load(v8492)), 0.0f, 0.0f, 0.0f);
        float v8494 = v8493.x;
        uint v8499 = (v544 + 592u);
        float2 _cl13 = asfloat(h_ByteAddressBuffer(v534).Load2(v8499));
        float v8501 = _cl13.x;
        v8508 = _cl13.y;
        v8510 = (1.0f / v8494);
        float v8511 = (v8487 * v8510);
        bool v8512 = (v8487 == 0.0f);
        v8513 = (v8510 == 0.0f);
        bool v8514 = (v8512 || v8513);
        float v8515 = (v8514 ? 0.0f : v8511);
        float v8516 = saturate(v8515);
        float v8517 = mad(v8516, v8508, 1.0f);
        v8520 = (68.0f * v8501);
        float v8521 = log2(v8517);
        float v8522 = (v8520 * v8521);
        v8523 = (v8520 == 0.0f);
        bool v8524 = (v8521 == 0.0f);
        bool v8525 = (v8523 || v8524);
        float v8526 = (v8525 ? 0.0f : v8522);
        v8527 = uint(int(v8526));
        bool v8528 = (int(68u) > int(v8527));
        if (v8528) {
            _t11 = 8529u;
        } else {
            _t11 = 8575u;
        }
    }
    if (_t11 == 8529u)
    {
        float v8530 = (v855 * v8510);
        bool v8531 = (v855 == 0.0f);
        bool v8532 = (v8531 || v8513);
        float v8533 = (v8532 ? 0.0f : v8530);
        float v8534 = saturate(v8533);
        float v8535 = mad(v8534, v8508, 1.0f);
        float v8536 = log2(v8535);
        float v8537 = (v8520 * v8536);
        bool v8538 = (v8536 == 0.0f);
        bool v8539 = (v8523 || v8538);
        float v8540 = (v8539 ? 0.0f : v8537);
        v8541 = uint(int(v8540));
        uint _t737 = 0u;
        uint _t738 = v8527;
        v8543 = _t737;
        v8544 = _t738;
        _t11 = 8542u;
    }
    if (_t11 == 8542u)
    {
        uint _t739 = 0u;
        for (;;)
        {
            bool v8545 = (int(v8544) > int(v8541));
            uint v8553 = asuint(asfloat(h_t252_28));
            uint v8554 = min(v8553, NULL_SLOT);
            h_RWTexture3D_float4(v8554)[uint3(v261, v262, v8544)] = float4(v8464, v8465, v8466, 0.0f);
            float v8557 = (v8545 ? 0.0f : 1.0f);
            uint v8565 = asuint(asfloat(h_t252_27));
            uint v8566 = min(v8565, NULL_SLOT);
            h_RWTexture3D_float4(v8566)[uint3(v261, v262, v8544)] = float4(v8478, v8479, v8480, v8557);
            v8569 = (1u + v8544);
            bool v8570 = (v8544 == 67u);
            if (v8570) {
                break;
            } else {
                _t739 = 8571u;
            }
            if (_t739 == 8571u)
            {
                uint v8572 = (v8543 + 1u);
                bool v8573 = (v8572 < 65536u);
                if (v8573) {
                    uint _t740 = v8572;
                    uint _t741 = v8569;
                    v8543 = _t740;
                    v8544 = _t741;
                    continue;
                } else {
                    return;
                }
            }
        }
        _t11 = 8575u;
    }
    if (_t11 == 8574u)
    {
        return;
    }
    if (_t11 == 8575u)
    {
        float v8576 = (1.0f - v925);
        float v8577 = (v8479 - v925);
        float v8578 = (v8480 - v925);
        float v8579 = (v8483 - v925);
        float v8580 = (v8484 - v925);
        float v8581 = (1.0f / v8576);
        uint v8582 = asuint(v8581);
        uint v8583 = WaveReadLaneFirst(v8582);
        uint v8587 = (v81 + 56u);
        float4 v8588 = float4(asfloat(h_ByteAddressBuffer(v69).Load(v8587)), 0.0f, 0.0f, 0.0f);
        float v8589 = v8588.x;
        uint v8591 = (v8583 & 2147483647u);
        uint v8592 = (v8583 >> 23u);
        uint v8593 = (v8592 & 255u);
        uint v8594 = (v8583 & 8388607u);
        uint v8595 = (v8583 >> 31u);
        bool v8596 = (v8593 == 0u);
        bool v8597 = (v8593 == 255u);
        bool v8598 = (v8594 == 0u);
        uint v8599 = (v8583 & 4194304u);
        bool v8600 = (v8599 != 0u);
        uint v8601 = (v8598 ? 6u : 7u);
        uint v8602 = (v8596 ? v8601 : 8u);
        uint v8603 = (v8597 ? 9u : v8602);
        uint v8604 = (11u - v8603);
        bool v8605 = (v8595 != 0u);
        uint v8606 = (v8605 ? v8604 : v8603);
        uint v8607 = (v8600 ? 1u : 0u);
        bool v8608 = (v8594 != 0u);
        bool v8609 = (v8608 && v8597);
        uint v8610 = (v8609 ? v8607 : v8606);
        uint v8611 = (516u >> v8610);
        uint v8612 = (v8611 & 1u);
        bool v8613 = (v8612 != 0u);
        uint v8614 = (v8613 ? v8591 : v8583);
        float v8615 = (v8478 - v925);
        float v8616 = (v8482 - v925);
        float v8617 = asfloat(v8614);
        float v8618 = (v8617 * v8580);
        bool v8619 = (v8617 == 0.0f);
        bool v8620 = (v8580 == 0.0f);
        bool v8621 = (v8619 || v8620);
        float v8622 = (v8621 ? 0.0f : v8618);
        float v8623 = saturate(v8622);
        v8624 = asuint(v8623);
        float v8625 = (v8617 * v8615);
        bool v8626 = (v8615 == 0.0f);
        bool v8627 = (v8619 || v8626);
        float v8628 = (v8627 ? 0.0f : v8625);
        v8629 = saturate(v8628);
        v8630 = asuint(v8629);
        float v8631 = (v8617 * v8578);
        bool v8632 = (v8578 == 0.0f);
        bool v8633 = (v8619 || v8632);
        float v8634 = (v8633 ? 0.0f : v8631);
        v8635 = saturate(v8634);
        v8636 = asuint(v8635);
        float v8637 = (v8617 * v8577);
        bool v8638 = (v8577 == 0.0f);
        bool v8639 = (v8619 || v8638);
        float v8640 = (v8639 ? 0.0f : v8637);
        v8641 = saturate(v8640);
        v8642 = asuint(v8641);
        float v8643 = (v8617 * v8579);
        bool v8644 = (v8579 == 0.0f);
        bool v8645 = (v8619 || v8644);
        float v8646 = (v8645 ? 0.0f : v8643);
        float v8647 = saturate(v8646);
        v8648 = asuint(v8647);
        float v8649 = (v8617 * v8616);
        bool v8650 = (v8616 == 0.0f);
        bool v8651 = (v8619 || v8650);
        float v8652 = (v8651 ? 0.0f : v8649);
        float v8653 = saturate(v8652);
        v8654 = asuint(v8653);
        v8655 = asfloat(v8485);
        bool v8656 = (v8589 < v8655);
        bool v8657 = (!(0.0f < v8481));
        bool v8658 = (v8656 ? v8657 : true);
        if (v8658) {
            _t11 = 8800u;
        } else {
            _t11 = 8659u;
        }
    }
    if (_t11 == 8659u)
    {
        float v8660 = mad(v8655, v409, v639);
        float v8661 = mad(v8655, v410, v596);
        uint v8665 = (v147 + 1772u);
        float2 _cl15 = asfloat(h_ByteAddressBuffer(v137).Load2(v8665));
        float v8667 = _cl15.x;
        float v8674 = _cl15.y;
        uint v8679 = (v147 + 1760u);
        float2 _cl14 = asfloat(h_ByteAddressBuffer(v137).Load2(v8679));
        float v8681 = _cl14.x;
        float v8688 = _cl14.y;
        float v8690 = mad(v8681, v8660, v8667);
        float v8691 = mad(v8688, v8661, v8674);
        uint v8692 = (v16 + 608u);
        uint v8693 = (v8692 >> 5u);
        uint v8694 = (v8693 << 2u);
        uint v8695 = v8694;
        float4 v8696 = float4(asfloat(sr252.Load(v8695)), 0.0f, 0.0f, 0.0f);
        float v8697 = v8696.x;
        uint v8699 = asuint(v8697);
        uint v8700 = min(v8699, NULL_SLOT);
        float4 v8705 = h_Texture2D_float4(v8700).SampleLevel(s0, float2(v8690, v8691), 0.0f);
        float v8706 = v8705.x;
        float v8707 = v8705.y;
        float v8708 = v8705.z;
        uint v8709 = (v31 + 2576u);
        uint v8710 = min(v8709, 2147483584u);
        float4 v8711 = asfloat(h_ByteAddressBuffer(v32).Load4(v8710));
        float v8712 = v8711.x;
        float v8714 = v8711.y;
        uint v8723 = asuint(asfloat(h_t252_10));
        uint v8724 = (v8723 >> 31u);
        bool v8725 = (v8724 != 0u);
        uint v8726 = (v8725 ? HEAP_VIEW_SLOT : v8723);
        uint v8727 = (v8723 << 4u);
        uint v8728 = min(v8726, NULL_SLOT);
        uint v8737 = asuint(asfloat(h_t253_31));
        uint v8738 = (v8725 ? v8727 : v8737);
        uint v8742 = (v8738 + 8u);
        float4 v8743 = float4(asfloat(h_ByteAddressBuffer(v8728).Load(v8742)), 0.0f, 0.0f, 0.0f);
        float v8744 = v8743.x;
        float v8746 = mad(v8655, v8712, v8714);
        float v8747 = saturate(v8746);
        float v8748 = max(0.0500000007f, v8747);
        float v8753 = (v8744 * v8706);
        float v8758 = (v8744 * v8707);
        float v8763 = (v8744 * v8708);
        float v8769 = (v8753 * v8629);
        float v8774 = (v8758 * v8641);
        float v8779 = (v8763 * v8635);
        float v8786 = max(v8753, v8758);
        float v8794 = max(v8786, v8763);
        float v8795 = mad(v8769, v8748, v8464);
        float v8796 = mad(v8774, v8748, v8465);
        float v8797 = mad(v8779, v8748, v8466);
        float v8798 = mad(v8794, v8655, v8470);
        float v8799 = (v8794 + v8467);
        uint _t742 = 0u;
        uint _t743 = 0u;
        float _t744 = v8795;
        float _t745 = v8796;
        float _t746 = v8797;
        float _t747 = v8799;
        float _t748 = v8798;
        uint _t749 = v8485;
        uint _t750 = 0u;
        v8802 = _t742;
        v8803 = _t743;
        v8804 = _t744;
        v8805 = _t745;
        v8806 = _t746;
        v8807 = _t747;
        v8808 = _t748;
        v8809 = _t749;
        v8810 = _t750;
        _t11 = 8801u;
    }
    if (_t11 == 8800u)
    {
        uint _t751 = v8636;
        uint _t752 = v8642;
        float _t753 = v8464;
        float _t754 = v8465;
        float _t755 = v8466;
        float _t756 = v8467;
        float _t757 = v8470;
        uint _t758 = v8473;
        uint _t759 = v8630;
        v8802 = _t751;
        v8803 = _t752;
        v8804 = _t753;
        v8805 = _t754;
        v8806 = _t755;
        v8807 = _t756;
        v8808 = _t757;
        v8809 = _t758;
        v8810 = _t759;
        _t11 = 8801u;
    }
    if (_t11 == 8801u)
    {
        bool v8811 = (0u == v919);
        bool v8812 = (0u != v8474);
        float v8813 = (v575 + v575);
        bool v8814 = (v8812 || v8811);
        v8815 = (v8814 ? v8648 : v8810);
        v8816 = (v8814 ? v8477 : v8804);
        v8817 = (v8814 ? v8624 : v8803);
        v8818 = (v8814 ? v8654 : v8802);
        float v8819 = asfloat(v8809);
        float v8825 = min(v8819, v248);
        v8826 = (v8814 ? v8476 : v8805);
        v8827 = (v8814 ? v8475 : v8806);
        bool v8828 = (v8819 > v920);
        v8829 = (v8828 ? v8825 : v248);
        bool v8830 = (v8813 > v248);
        if (v8830) {
            _t11 = 8832u;
        } else {
            _t11 = 8831u;
        }
    }
    if (_t11 == 8831u)
    {
        uint _t760 = v8802;
        uint _t761 = v8803;
        uint _t762 = v8810;
        v8863 = _t760;
        v8864 = _t761;
        v8865 = _t762;
        _t11 = 8862u;
    }
    if (_t11 == 8832u)
    {
        uint v8833 = (v31 + 2576u);
        uint v8834 = min(v8833, 2147483584u);
        float4 v8835 = asfloat(h_ByteAddressBuffer(v32).Load4(v8834));
        float v8836 = v8835.x;
        float v8838 = v8835.y;
        float v8840 = mad(v248, v8836, v8838);
        float v8841 = saturate(v8840);
        float v8842 = max(0.0500000007f, v8841);
        float v8843 = asfloat(v8810);
        float v8848 = (v8842 * v8843);
        uint v8849 = asuint(v8848);
        float v8850 = asfloat(v8803);
        float v8854 = (v8842 * v8850);
        uint v8855 = asuint(v8854);
        float v8856 = asfloat(v8802);
        float v8860 = (v8842 * v8856);
        uint v8861 = asuint(v8860);
        uint _t763 = v8861;
        uint _t764 = v8855;
        uint _t765 = v8849;
        v8863 = _t763;
        v8864 = _t764;
        v8865 = _t765;
        _t11 = 8862u;
    }
    if (_t11 == 8862u)
    {
        float v8866 = (1.0f / v8807);
        bool v8867 = (0.0f < v8807);
        float v8868 = (1.0f / v8472);
        bool v8869 = (0.0f < v8472);
        float v8870 = asfloat(v8486);
        float v8871 = max(1.0f, v8870);
        float v8872 = (v8808 * v8866);
        bool v8873 = (v8808 == 0.0f);
        bool v8874 = (v8866 == 0.0f);
        bool v8875 = (v8873 || v8874);
        float v8876 = (v8875 ? 0.0f : v8872);
        float v8877 = (v8471 * v8868);
        bool v8878 = (v8471 == 0.0f);
        bool v8879 = (v8868 == 0.0f);
        bool v8880 = (v8878 || v8879);
        float v8881 = (v8880 ? 0.0f : v8877);
        float v8882 = (v8867 ? v8876 : v8808);
        bool v8883 = (0.0f > v8807);
        bool v8884 = (v8867 || v8883);
        float v8885 = (v8469 * v8868);
        bool v8886 = (v8469 == 0.0f);
        bool v8887 = (v8886 || v8879);
        float v8888 = (v8887 ? 0.0f : v8885);
        float v8889 = (v8468 * v8868);
        bool v8890 = (v8468 == 0.0f);
        bool v8891 = (v8890 || v8879);
        float v8892 = (v8891 ? 0.0f : v8889);
        float v8893 = (0.5f - v349);
        float v8894 = (v8884 ? v8882 : v8829);
        uint v8895 = (v31 + 2576u);
        uint v8896 = min(v8895, 2147483584u);
        float4 v8897 = asfloat(h_ByteAddressBuffer(v32).Load4(v8896));
        float v8898 = v8897.x;
        float v8900 = v8897.y;
        uint v8902 = (v509 + 416u);
        uint v8903 = min(v8902, 2147483584u);
        float4 v8904 = asfloat(h_ByteAddressBuffer(v510).Load4(v8903));
        float v8905 = v8904.x;
        float v8907 = v8904.y;
        float v8909 = v8904.w;
        uint v8911 = (v509 + 432u);
        uint v8912 = min(v8911, 2147483584u);
        float4 v8913 = asfloat(h_ByteAddressBuffer(v510).Load4(v8912));
        float v8914 = v8913.x;
        float v8916 = v8913.y;
        float v8918 = v8913.w;
        uint v8920 = (v509 + 448u);
        uint v8921 = min(v8920, 2147483584u);
        float4 v8922 = asfloat(h_ByteAddressBuffer(v510).Load4(v8921));
        float v8923 = v8922.x;
        float v8925 = v8922.y;
        float v8927 = v8922.w;
        uint v8929 = (v509 + 464u);
        uint v8930 = min(v8929, 2147483584u);
        float4 v8931 = asfloat(h_ByteAddressBuffer(v510).Load4(v8930));
        float v8932 = v8931.x;
        float v8934 = v8931.y;
        float v8936 = v8931.w;
        float v8938 = mad(v8894, v409, v639);
        float v8939 = mad(v8894, v410, v596);
        float v8940 = mad(v8894, v411, v598);
        uint v8948 = asuint(asfloat(h_t252_10));
        uint v8949 = (v8948 >> 31u);
        bool v8950 = (v8949 != 0u);
        uint v8951 = (v8950 ? HEAP_VIEW_SLOT : v8948);
        uint v8952 = (v8948 << 4u);
        uint v8953 = min(v8951, NULL_SLOT);
        uint v8962 = asuint(asfloat(h_t253_31));
        uint v8963 = (v8950 ? v8952 : v8962);
        uint v8967 = (v8963 + 4u);
        float4 v8968 = float4(asfloat(h_ByteAddressBuffer(v8953).Load(v8967)), 0.0f, 0.0f, 0.0f);
        float v8969 = v8968.x;
        float v8971 = (0.5f - v332);
        float v8972 = (v8869 ? v8881 : 0.0f);
        float v8973 = (v8938 + v8972);
        float v8974 = (v8869 ? v8888 : 0.0f);
        float v8975 = (v8939 + v8974);
        float v8976 = (1.0f / v8871);
        float v8977 = (v8869 ? v8892 : 0.0f);
        float v8978 = (v8940 + v8977);
        float v8979 = (v516 + v8973);
        float v8980 = (v518 + v8975);
        float v8981 = (v520 + v8978);
        float v8982 = asfloat(v918);
        float v8983 = mad(v8982, v8898, v8900);
        float v8984 = saturate(v8983);
        float v8985 = (v8807 * v8976);
        bool v8986 = (v8807 == 0.0f);
        bool v8987 = (v8976 == 0.0f);
        bool v8988 = (v8986 || v8987);
        float v8989 = (v8988 ? 0.0f : v8985);
        float v8990 = (v8909 * v8979);
        bool v8991 = (v8909 == 0.0f);
        bool v8992 = (v8979 == 0.0f);
        bool v8993 = (v8991 || v8992);
        float v8994 = (v8993 ? 0.0f : v8990);
        float v8995 = (v8905 * v8979);
        bool v8996 = (v8905 == 0.0f);
        bool v8997 = (v8996 || v8992);
        float v8998 = (v8997 ? 0.0f : v8995);
        float v8999 = (v8907 * v8979);
        bool v9000 = (v8907 == 0.0f);
        bool v9001 = (v9000 || v8992);
        float v9002 = (v9001 ? 0.0f : v8999);
        float v9003 = max(0.0500000007f, v8984);
        float v9004 = mad(v8918, v8980, v8994);
        float v9005 = mad(v8914, v8980, v8998);
        float v9006 = mad(v8916, v8980, v9002);
        float v9007 = (v8969 * v8804);
        bool v9008 = (v8969 == 0.0f);
        bool v9009 = (v8804 == 0.0f);
        bool v9010 = (v9008 || v9009);
        float v9011 = (v9010 ? 0.0f : v9007);
        float v9012 = asfloat(v8815);
        float v9017 = (v9003 * v9012);
        float v9018 = mad(v8927, v8981, v9004);
        float v9019 = mad(v8923, v8981, v9005);
        float v9020 = mad(v8925, v8981, v9006);
        float v9021 = asfloat(v8818);
        float v9025 = (v9003 * v9021);
        float v9026 = asfloat(v8817);
        float v9030 = (v9003 * v9026);
        float v9031 = (v8936 + v9018);
        float v9032 = (v8932 + v9019);
        float v9033 = (v8934 + v9020);
        float v9034 = (v8969 * v8805);
        bool v9035 = (v8805 == 0.0f);
        bool v9036 = (v9008 || v9035);
        float v9037 = (v9036 ? 0.0f : v9034);
        float v9038 = (v8969 * v8806);
        bool v9039 = (v8806 == 0.0f);
        bool v9040 = (v9008 || v9039);
        float v9041 = (v9040 ? 0.0f : v9038);
        float v9042 = (1.0f / v9031);
        float v9043 = (v8969 * v8816);
        bool v9044 = (v8816 == 0.0f);
        bool v9045 = (v9008 || v9044);
        float v9046 = (v9045 ? 0.0f : v9043);
        float v9047 = (v8969 * v8826);
        bool v9048 = (v8826 == 0.0f);
        bool v9049 = (v9008 || v9048);
        float v9050 = (v9049 ? 0.0f : v9047);
        float v9051 = (v8969 * v8827);
        bool v9052 = (v8827 == 0.0f);
        bool v9053 = (v9008 || v9052);
        float v9054 = (v9053 ? 0.0f : v9051);
        uint v9055 = (v15 + 512u);
        uint v9056 = (v9055 >> 5u);
        uint v9057 = (v9056 << 2u);
        uint v9058 = v9057;
        float4 v9059 = float4(asfloat(sr252.Load(v9058)), 0.0f, 0.0f, 0.0f);
        float v9060 = v9059.x;
        uint v9062 = asuint(v9060);
        uint v9063 = min(v9062, NULL_SLOT);
        h_RWTexture2D_float4(v9063)[uint2(v233, v232)] = float4(v9011, v9037, v9041, 0.0f);
        float v9066 = (0.715399981f * v9037);
        bool v9067 = (v9037 == 0.0f);
        float v9068 = (v9067 ? 0.0f : v9066);
        uint v9069 = (v15 + 448u);
        uint v9070 = (v9069 >> 5u);
        uint v9071 = (v9070 << 2u);
        uint v9072 = v9071;
        float4 v9073 = float4(asfloat(sr252.Load(v9072)), 0.0f, 0.0f, 0.0f);
        float v9074 = v9073.x;
        uint v9076 = asuint(v9074);
        uint v9077 = min(v9076, NULL_SLOT);
        h_RWTexture2D_float4(v9077)[uint2(v233, v232)] = float4(v9046, v9050, v9054, 0.0f);
        float v9080 = asfloat(v8865);
        float v9081 = asfloat(v8864);
        float v9082 = asfloat(v8863);
        uint v9083 = (v15 + 320u);
        uint v9084 = (v9083 >> 5u);
        uint v9085 = (v9084 << 2u);
        uint v9086 = v9085;
        float4 v9087 = float4(asfloat(sr252.Load(v9086)), 0.0f, 0.0f, 0.0f);
        float v9088 = v9087.x;
        uint v9090 = asuint(v9088);
        uint v9091 = min(v9090, NULL_SLOT);
        h_RWTexture2D_float4(v9091)[uint2(v233, v232)] = float4(v9080, v9081, v9082, 0.0f);
        float v9094 = (v9032 * v9042);
        bool v9095 = (v9032 == 0.0f);
        bool v9096 = (v9042 == 0.0f);
        bool v9097 = (v9095 || v9096);
        float v9098 = (v9097 ? 0.0f : v9094);
        float v9099 = (v9033 * v9042);
        bool v9100 = (v9033 == 0.0f);
        bool v9101 = (v9100 || v9096);
        float v9102 = (v9101 ? 0.0f : v9099);
        uint v9103 = (v15 + 288u);
        uint v9104 = (v9103 >> 5u);
        uint v9105 = (v9104 << 2u);
        uint v9106 = v9105;
        float4 v9107 = float4(asfloat(sr252.Load(v9106)), 0.0f, 0.0f, 0.0f);
        float v9108 = v9107.x;
        uint v9110 = asuint(v9108);
        uint v9111 = min(v9110, NULL_SLOT);
        h_RWTexture2D_float4(v9111)[uint2(v233, v232)] = float4(v9017, v9030, v9025, 0.0f);
        float v9114 = mad(0.212500006f, v9011, v9068);
        float v9115 = asfloat(v8463);
        float v9116 = max(9.99999997e-07f, v9115);
        float v9117 = mad(0.5f, v9098, v8893);
        float v9118 = mad(-0.5f, v9102, v8971);
        float v9119 = mad(0.0720999986f, v9041, v9114);
        float v9126 = max(v9080, v9081);
        float v9134 = max(v9126, v9082);
        uint v9135 = (v15 + 480u);
        uint v9136 = (v9135 >> 5u);
        uint v9137 = (v9136 << 2u);
        uint v9138 = v9137;
        float4 v9139 = float4(asfloat(sr252.Load(v9138)), 0.0f, 0.0f, 0.0f);
        float v9140 = v9139.x;
        uint v9142 = asuint(v9140);
        uint v9143 = min(v9142, NULL_SLOT);
        h_RWTexture2D_float4(v9143)[uint2(v233, v232)] = float4(v9117, v9118, v8882, v8989);
        uint v9146 = (v15 + 576u);
        uint v9147 = (v9146 >> 5u);
        uint v9148 = (v9147 << 2u);
        uint v9149 = v9148;
        float4 v9150 = float4(asfloat(sr252.Load(v9149)), 0.0f, 0.0f, 0.0f);
        float v9151 = v9150.x;
        uint v9153 = asuint(v9151);
        uint v9154 = min(v9153, NULL_SLOT);
        float4 v9157 = h_RWTexture2D_float4(v9154)[uint2(v233, v232)];
        float v9158 = v9157.y;
        float v9159 = v9157.z;
        float v9160 = v9157.w;
        h_RWTexture2D_float4(v9154)[uint2(v233, v232)] = float4(v9116, v9158, v9159, v9160);
        uint v9161 = (v15 + 416u);
        uint v9162 = (v9161 >> 5u);
        uint v9163 = (v9162 << 2u);
        uint v9164 = v9163;
        float4 v9165 = float4(asfloat(sr252.Load(v9164)), 0.0f, 0.0f, 0.0f);
        float v9166 = v9165.x;
        uint v9168 = asuint(v9166);
        uint v9169 = min(v9168, NULL_SLOT);
        float4 v9172 = h_RWTexture2D_float4(v9169)[uint2(v233, v232)];
        float v9173 = v9172.x;
        float v9174 = v9172.y;
        float v9175 = v9172.z;
        float v9176 = v9172.w;
        float v9177 = mad(v9173, v9134, v9119);
        h_RWTexture2D_float4(v9169)[uint2(v233, v232)] = float4(v9177, v9174, v9175, v9176);
        uint v9178 = (v15 + 544u);
        uint v9179 = (v9178 >> 5u);
        uint v9180 = (v9179 << 2u);
        uint v9181 = v9180;
        float4 v9182 = float4(asfloat(sr252.Load(v9181)), 0.0f, 0.0f, 0.0f);
        float v9183 = v9182.x;
        uint v9185 = asuint(v9183);
        uint v9186 = min(v9185, NULL_SLOT);
        h_RWTexture2D_float4(v9186)[uint2(v233, v232)] = float4(0.0f, 0.0f, 0.0f, 0.0f);
        return;
    }
}
