// larp-dxc: -Gis
// Lifted lossless optimization of 915ed81ea580a276.compute (v1.2.3-rtx5060 sync: preserves 0a53b79/0d2f75b/214411c).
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
    float v1283 = 0.0f;
    uint v1284 = 0u;
    float v1379 = 0.0f;
    float v1380 = 0.0f;
    float v1381 = 0.0f;
    float v1852 = 0.0f;
    float v1853 = 0.0f;
    float v1932 = 0.0f;
    float v1933 = 0.0f;
    uint v2084 = 0u;
    uint v2233 = 0u;
    uint v2382 = 0u;
    uint v2532 = 0u;
    float v2653 = 0.0f;
    float v2654 = 0.0f;
    float v2655 = 0.0f;
    float v2656 = 0.0f;
    float v2657 = 0.0f;
    float v2658 = 0.0f;
    float v2659 = 0.0f;
    uint v2660 = 0u;
    uint v2661 = 0u;
    uint v2662 = 0u;
    float v2663 = 0.0f;
    float v2664 = 0.0f;
    float v2665 = 0.0f;
    float v2666 = 0.0f;
    float v2667 = 0.0f;
    float v2745 = 0.0f;
    float v2746 = 0.0f;
    float v2909 = 0.0f;
    float v2910 = 0.0f;
    float v2911 = 0.0f;
    float v2912 = 0.0f;
    uint v2913 = 0u;
    float v2914 = 0.0f;
    uint v2915 = 0u;
    uint v2916 = 0u;
    float v2917 = 0.0f;
    float v2918 = 0.0f;
    float v2919 = 0.0f;
    float v2920 = 0.0f;
    float v2921 = 0.0f;
    float v2922 = 0.0f;
    uint v2996 = 0u;
    float v2997 = 0.0f;
    float v2998 = 0.0f;
    float v2999 = 0.0f;
    float v3000 = 0.0f;
    float v3001 = 0.0f;
    float v3002 = 0.0f;
    uint v3003 = 0u;
    uint v3004 = 0u;
    uint v3005 = 0u;
    uint v3006 = 0u;
    uint v3007 = 0u;
    uint v3008 = 0u;
    float v3009 = 0.0f;
    float v3010 = 0.0f;
    float v3011 = 0.0f;
    float v3012 = 0.0f;
    float v3013 = 0.0f;
    float v3014 = 0.0f;
    float v3015 = 0.0f;
    float v3016 = 0.0f;
    float v3017 = 0.0f;
    float v3018 = 0.0f;
    uint v3019 = 0u;
    uint v3028 = 0u;
    float v3029 = 0.0f;
    float v3030 = 0.0f;
    float v3031 = 0.0f;
    float v3032 = 0.0f;
    float v3033 = 0.0f;
    float v3034 = 0.0f;
    uint v3035 = 0u;
    uint v3036 = 0u;
    uint v3037 = 0u;
    uint v3038 = 0u;
    uint v3039 = 0u;
    uint v3040 = 0u;
    float v3041 = 0.0f;
    float v3042 = 0.0f;
    float v3043 = 0.0f;
    float v3044 = 0.0f;
    float v3045 = 0.0f;
    float v3046 = 0.0f;
    float v3047 = 0.0f;
    float v3048 = 0.0f;
    float v3049 = 0.0f;
    float v3050 = 0.0f;
    uint v3051 = 0u;
    uint v3337 = 0u;
    uint v3338 = 0u;
    uint v3339 = 0u;
    float v3532 = 0.0f;
    float v3778 = 0.0f;
    float v3779 = 0.0f;
    float v3780 = 0.0f;
    uint v3781 = 0u;
    uint v3782 = 0u;
    uint v3783 = 0u;
    float v3784 = 0.0f;
    float v3785 = 0.0f;
    float v3786 = 0.0f;
    float v3787 = 0.0f;
    float v3788 = 0.0f;
    float v3789 = 0.0f;
    float v3790 = 0.0f;
    float v3791 = 0.0f;
    float v3792 = 0.0f;
    float v3793 = 0.0f;
    float v3794 = 0.0f;
    float v3795 = 0.0f;
    float v3796 = 0.0f;
    float v3797 = 0.0f;
    float v3798 = 0.0f;
    float v3830 = 0.0f;
    float v3831 = 0.0f;
    float v3832 = 0.0f;
    float v3833 = 0.0f;
    float v3834 = 0.0f;
    float v3835 = 0.0f;
    uint v3836 = 0u;
    uint v3837 = 0u;
    uint v3838 = 0u;
    uint v3839 = 0u;
    uint v3840 = 0u;
    uint v3841 = 0u;
    float v3842 = 0.0f;
    float v3843 = 0.0f;
    float v3844 = 0.0f;
    float v3845 = 0.0f;
    float v3846 = 0.0f;
    float v3847 = 0.0f;
    float v3848 = 0.0f;
    float v3849 = 0.0f;
    float v3850 = 0.0f;
    float v3851 = 0.0f;
    float v3861 = 0.0f;
    float v3862 = 0.0f;
    float v3863 = 0.0f;
    float v3864 = 0.0f;
    float v3865 = 0.0f;
    float v3866 = 0.0f;
    uint v3867 = 0u;
    uint v3868 = 0u;
    uint v3869 = 0u;
    uint v3870 = 0u;
    uint v3871 = 0u;
    uint v3872 = 0u;
    float v3873 = 0.0f;
    float v3874 = 0.0f;
    float v3875 = 0.0f;
    float v3876 = 0.0f;
    float v3877 = 0.0f;
    float v3878 = 0.0f;
    float v3879 = 0.0f;
    float v3880 = 0.0f;
    float v3881 = 0.0f;
    float v3882 = 0.0f;
    float v4182 = 0.0f;
    float v4183 = 0.0f;
    float v4184 = 0.0f;
    uint v4185 = 0u;
    uint v4186 = 0u;
    uint v4187 = 0u;
    float v4303 = 0.0f;
    float v4304 = 0.0f;
    float v4305 = 0.0f;
    uint v4306 = 0u;
    float v4602 = 0.0f;
    uint v4617 = 0u;
    float v4647 = 0.0f;
    float v4680 = 0.0f;
    float v4713 = 0.0f;
    float v4832 = 0.0f;
    uint v4847 = 0u;
    float v4877 = 0.0f;
    float v4910 = 0.0f;
    float v4943 = 0.0f;
    float v4993 = 0.0f;
    uint v5008 = 0u;
    float v5038 = 0.0f;
    float v5071 = 0.0f;
    float v5145 = 0.0f;
    float v5146 = 0.0f;
    float v5147 = 0.0f;
    uint v5171 = 0u;
    float v5172 = 0.0f;
    float v5173 = 0.0f;
    float v5199 = 0.0f;
    float v5200 = 0.0f;
    float v5201 = 0.0f;
    float v5202 = 0.0f;
    float v5203 = 0.0f;
    float v5208 = 0.0f;
    float v5209 = 0.0f;
    float v5210 = 0.0f;
    float v5211 = 0.0f;
    float v5212 = 0.0f;
    float v5213 = 0.0f;
    uint v5218 = 0u;
    float v5219 = 0.0f;
    float v5220 = 0.0f;
    float v5277 = 0.0f;
    uint v5292 = 0u;
    float v5322 = 0.0f;
    float v5355 = 0.0f;
    float v5392 = 0.0f;
    float v5393 = 0.0f;
    float v5399 = 0.0f;
    float v5400 = 0.0f;
    float v5401 = 0.0f;
    float v5420 = 0.0f;
    float v5421 = 0.0f;
    float v5422 = 0.0f;
    float v5423 = 0.0f;
    float v5424 = 0.0f;
    float v5425 = 0.0f;
    float v5426 = 0.0f;
    float v5428 = 0.0f;
    float v5429 = 0.0f;
    float v5430 = 0.0f;
    float v5431 = 0.0f;
    float v5432 = 0.0f;
    float v5433 = 0.0f;
    float v5434 = 0.0f;
    float v5435 = 0.0f;
    float v5436 = 0.0f;
    float v5437 = 0.0f;
    float v5438 = 0.0f;
    float v5439 = 0.0f;
    float v5505 = 0.0f;
    float v5506 = 0.0f;
    float v5507 = 0.0f;
    float v5540 = 0.0f;
    float v5541 = 0.0f;
    float v5542 = 0.0f;
    float v5544 = 0.0f;
    float v5545 = 0.0f;
    float v5546 = 0.0f;
    float v5549 = 0.0f;
    float v5550 = 0.0f;
    float v5551 = 0.0f;
    float v5552 = 0.0f;
    float v5553 = 0.0f;
    float v5554 = 0.0f;
    float v5557 = 0.0f;
    float v5558 = 0.0f;
    float v5559 = 0.0f;
    float v5560 = 0.0f;
    float v5561 = 0.0f;
    float v5562 = 0.0f;
    float v6032 = 0.0f;
    float v6033 = 0.0f;
    float v6034 = 0.0f;
    float v6111 = 0.0f;
    float v6112 = 0.0f;
    float v6113 = 0.0f;
    float v6191 = 0.0f;
    float v6192 = 0.0f;
    float v6193 = 0.0f;
    uint v6433 = 0u;
    uint v6434 = 0u;
    float v6435 = 0.0f;
    float v6436 = 0.0f;
    float v6437 = 0.0f;
    float v6438 = 0.0f;
    uint v6721 = 0u;
    uint v6869 = 0u;
    uint v7017 = 0u;
    uint v7163 = 0u;
    float v7190 = 0.0f;
    float v7191 = 0.0f;
    float v7192 = 0.0f;
    float v7242 = 0.0f;
    float v7243 = 0.0f;
    float v7244 = 0.0f;
    float v7441 = 0.0f;
    float v7442 = 0.0f;
    float v7443 = 0.0f;
    float v7611 = 0.0f;
    uint v7873 = 0u;
    float v7874 = 0.0f;
    float v7875 = 0.0f;
    float v7876 = 0.0f;
    float v7877 = 0.0f;
    float v7878 = 0.0f;
    float v7879 = 0.0f;
    float v8225 = 0.0f;
    float v8226 = 0.0f;
    uint v8282 = 0u;
    uint v8283 = 0u;
    uint v8343 = 0u;
    float v8344 = 0.0f;
    float v8345 = 0.0f;
    float v8346 = 0.0f;
    float v8347 = 0.0f;
    float v8348 = 0.0f;
    float v8349 = 0.0f;
    float v8350 = 0.0f;
    float v8351 = 0.0f;
    float v8352 = 0.0f;
    uint v8353 = 0u;
    uint v8354 = 0u;
    float v8355 = 0.0f;
    float v8356 = 0.0f;
    float v8357 = 0.0f;
    float v8358 = 0.0f;
    float v8359 = 0.0f;
    float v8360 = 0.0f;
    float v8361 = 0.0f;
    float v8362 = 0.0f;
    float v8363 = 0.0f;
    float v8364 = 0.0f;
    uint v8365 = 0u;
    uint v8366 = 0u;
    float v8367 = 0.0f;
    uint v8423 = 0u;
    uint v8424 = 0u;
    uint v8682 = 0u;
    uint v8683 = 0u;
    float v8684 = 0.0f;
    float v8685 = 0.0f;
    float v8686 = 0.0f;
    float v8687 = 0.0f;
    float v8688 = 0.0f;
    uint v8689 = 0u;
    uint v8690 = 0u;
    uint v8743 = 0u;
    uint v8744 = 0u;
    uint v8745 = 0u;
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
    float v109 = 0.0f;
    float v666 = 0.0f;
    float v897 = 0.0f;
    float v596 = 0.0f;
    float v639 = 0.0f;
    float v598 = 0.0f;
    float v574 = 0.0f;
    float v558 = 0.0f;
    float v551 = 0.0f;
    float v563 = 0.0f;
    float v567 = 0.0f;
    float v1318 = 0.0f;
    float v1303 = 0.0f;
    float v1306 = 0.0f;
    float v1308 = 0.0f;
    float v838 = 0.0f;
    float v1297 = 0.0f;
    float v952 = 0.0f;
    bool v1020 = false;
    float v950 = 0.0f;
    float v954 = 0.0f;
    float v1121 = 0.0f;
    float v1238 = 0.0f;
    float v1316 = 0.0f;
    float v1002 = 0.0f;
    float v1326 = 0.0f;
    float v1299 = 0.0f;
    float v1298 = 0.0f;
    float v519 = 0.0f;
    float v517 = 0.0f;
    float v521 = 0.0f;
    float v1300 = 0.0f;
    float v1732 = 0.0f;
    float v1733 = 0.0f;
    float v1734 = 0.0f;
    float v1735 = 0.0f;
    float v1759 = 0.0f;
    float v959 = 0.0f;
    float v961 = 0.0f;
    float v963 = 0.0f;
    float v1777 = 0.0f;
    float v1781 = 0.0f;
    float v1769 = 0.0f;
    float v1773 = 0.0f;
    float v1783 = 0.0f;
    bool v1737 = false;
    bool v1736 = false;
    bool v1738 = false;
    bool v1739 = false;
    bool v1784 = false;
    float4 v44 = float4(0.0f, 0.0f, 0.0f, 0.0f);
    float v833 = 0.0f;
    float v1760 = 0.0f;
    float v1886 = 0.0f;
    float v1862 = 0.0f;
    float v1861 = 0.0f;
    float v1860 = 0.0f;
    uint v1901 = 0u;
    float v1910 = 0.0f;
    float v1907 = 0.0f;
    float v1911 = 0.0f;
    float v1908 = 0.0f;
    float v1935 = 0.0f;
    float v1934 = 0.0f;
    float v1938 = 0.0f;
    float v1936 = 0.0f;
    float v1937 = 0.0f;
    float v1939 = 0.0f;
    float v1667 = 0.0f;
    float v1671 = 0.0f;
    float v1675 = 0.0f;
    float v1694 = 0.0f;
    uint v147 = 0u;
    uint v137 = 0u;
    float v2696 = 0.0f;
    float v1285 = 0.0f;
    float v2823 = 0.0f;
    float v1082 = 0.0f;
    float v1239 = 0.0f;
    float v1625 = 0.0f;
    float v1707 = 0.0f;
    float v2932 = 0.0f;
    uint v2987 = 0u;
    uint v2972 = 0u;
    uint v2982 = 0u;
    uint v3020 = 0u;
    float v2926 = 0.0f;
    float v2925 = 0.0f;
    float v2933 = 0.0f;
    uint v3325 = 0u;
    uint v3308 = 0u;
    uint v3317 = 0u;
    float v3307 = 0.0f;
    float v3316 = 0.0f;
    float v3324 = 0.0f;
    uint v3064 = 0u;
    uint v3052 = 0u;
    float v3178 = 0.0f;
    float v3206 = 0.0f;
    uint v3119 = 0u;
    float v3234 = 0.0f;
    uint v3058 = 0u;
    uint v3151 = 0u;
    uint v3135 = 0u;
    uint v3428 = 0u;
    float v3427 = 0.0f;
    float v3407 = 0.0f;
    float v3399 = 0.0f;
    float v3079 = 0.0f;
    float v3081 = 0.0f;
    float v3083 = 0.0f;
    float v3087 = 0.0f;
    float v3089 = 0.0f;
    float v3091 = 0.0f;
    uint v3127 = 0u;
    uint v3143 = 0u;
    float v3540 = 0.0f;
    float v3546 = 0.0f;
    float v3551 = 0.0f;
    float v3556 = 0.0f;
    float v3560 = 0.0f;
    float v3564 = 0.0f;
    float v3622 = 0.0f;
    float v3629 = 0.0f;
    float v3636 = 0.0f;
    float v3640 = 0.0f;
    float v3660 = 0.0f;
    float v3656 = 0.0f;
    float v3664 = 0.0f;
    float v3579 = 0.0f;
    float v3625 = 0.0f;
    float v3632 = 0.0f;
    uint v2992 = 0u;
    float v2939 = 0.0f;
    float v2941 = 0.0f;
    float v3906 = 0.0f;
    float v3911 = 0.0f;
    bool v1305 = false;
    uint v2944 = 0u;
    bool v1302 = false;
    float v2951 = 0.0f;
    float v3901 = 0.0f;
    float v2946 = 0.0f;
    float v2953 = 0.0f;
    float v2955 = 0.0f;
    float v3928 = 0.0f;
    float v4256 = 0.0f;
    float v4257 = 0.0f;
    uint v4267 = 0u;
    uint v4268 = 0u;
    float v4258 = 0.0f;
    uint v4200 = 0u;
    uint v4201 = 0u;
    float v3896 = 0.0f;
    float v988 = 0.0f;
    float v1290 = 0.0f;
    float v937 = 0.0f;
    bool v1021 = false;
    float v941 = 0.0f;
    float v945 = 0.0f;
    float v1004 = 0.0f;
    bool v4239 = false;
    float v4575 = 0.0f;
    float v4578 = 0.0f;
    float v4438 = 0.0f;
    float v4506 = 0.0f;
    float v4567 = 0.0f;
    float v4542 = 0.0f;
    float v4508 = 0.0f;
    float v4568 = 0.0f;
    float v4544 = 0.0f;
    float v4510 = 0.0f;
    float v4569 = 0.0f;
    float v4546 = 0.0f;
    bool v4433 = false;
    float v4620 = 0.0f;
    float v4623 = 0.0f;
    float v4515 = 0.0f;
    float v4551 = 0.0f;
    float v4517 = 0.0f;
    float v4553 = 0.0f;
    float v4519 = 0.0f;
    float v4555 = 0.0f;
    float v4653 = 0.0f;
    float v4656 = 0.0f;
    uint v4650 = 0u;
    float v4526 = 0.0f;
    float v4562 = 0.0f;
    float v4524 = 0.0f;
    float v4560 = 0.0f;
    float v4528 = 0.0f;
    float v4564 = 0.0f;
    float v4686 = 0.0f;
    float v4689 = 0.0f;
    uint v4683 = 0u;
    float v4619 = 0.0f;
    float v4574 = 0.0f;
    float v4618 = 0.0f;
    float v4573 = 0.0f;
    float v4652 = 0.0f;
    float v4651 = 0.0f;
    float v4684 = 0.0f;
    float v4685 = 0.0f;
    float v4572 = 0.0f;
    float v1289 = 0.0f;
    float v4444 = 0.0f;
    float v4446 = 0.0f;
    float v4448 = 0.0f;
    bool v4478 = false;
    bool v4482 = false;
    bool v4486 = false;
    float v4453 = 0.0f;
    float v4455 = 0.0f;
    float v4457 = 0.0f;
    float v4462 = 0.0f;
    float v4464 = 0.0f;
    float v4466 = 0.0f;
    float v4497 = 0.0f;
    float v4533 = 0.0f;
    float v4499 = 0.0f;
    float v4535 = 0.0f;
    float v4501 = 0.0f;
    float v4537 = 0.0f;
    float v4805 = 0.0f;
    float v4808 = 0.0f;
    float v4793 = 0.0f;
    float v4794 = 0.0f;
    float v4799 = 0.0f;
    float v4850 = 0.0f;
    float v4853 = 0.0f;
    float v4883 = 0.0f;
    float v4886 = 0.0f;
    uint v4880 = 0u;
    float v4916 = 0.0f;
    float v4919 = 0.0f;
    uint v4913 = 0u;
    float v4849 = 0.0f;
    float v4801 = 0.0f;
    float v4848 = 0.0f;
    float v4800 = 0.0f;
    float v4882 = 0.0f;
    float v4881 = 0.0f;
    float v4915 = 0.0f;
    float v4914 = 0.0f;
    float v4802 = 0.0f;
    float v4803 = 0.0f;
    float v4804 = 0.0f;
    float v4962 = 0.0f;
    float v4966 = 0.0f;
    float v5011 = 0.0f;
    float v5014 = 0.0f;
    float v5044 = 0.0f;
    float v5047 = 0.0f;
    uint v5041 = 0u;
    float v4961 = 0.0f;
    float v5010 = 0.0f;
    float v4959 = 0.0f;
    float v5009 = 0.0f;
    float v4958 = 0.0f;
    float v5043 = 0.0f;
    float v5042 = 0.0f;
    bool v4945 = false;
    bool v4946 = false;
    bool v4947 = false;
    float v4730 = 0.0f;
    float v4733 = 0.0f;
    float v4728 = 0.0f;
    float v4963 = 0.0f;
    float v4970 = 0.0f;
    uint v4944 = 0u;
    uint v5076 = 0u;
    bool v5149 = false;
    float v5148 = 0.0f;
    float v5093 = 0.0f;
    float v4960 = 0.0f;
    float v5095 = 0.0f;
    float v5094 = 0.0f;
    uint v5158 = 0u;
    float v5098 = 0.0f;
    bool v5165 = false;
    float v4741 = 0.0f;
    float v4789 = 0.0f;
    float v4790 = 0.0f;
    float v4792 = 0.0f;
    float v5250 = 0.0f;
    float v5253 = 0.0f;
    float v5245 = 0.0f;
    float v5246 = 0.0f;
    float v5247 = 0.0f;
    float v5295 = 0.0f;
    float v5298 = 0.0f;
    float v5328 = 0.0f;
    float v5331 = 0.0f;
    uint v5325 = 0u;
    float v5294 = 0.0f;
    float v5249 = 0.0f;
    float v5293 = 0.0f;
    float v5248 = 0.0f;
    float v5327 = 0.0f;
    float v5326 = 0.0f;
    bool v4734 = false;
    bool v4715 = false;
    bool v4716 = false;
    bool v4717 = false;
    float v5468 = 0.0f;
    float v4357 = 0.0f;
    float v990 = 0.0f;
    uint v544 = 0u;
    uint v534 = 0u;
    bool v4355 = false;
    uint v5607 = 0u;
    uint v5597 = 0u;
    float v5915 = 0.0f;
    float v5861 = 0.0f;
    float v5845 = 0.0f;
    float v5854 = 0.0f;
    float v1618 = 0.0f;
    float v5614 = 0.0f;
    float v3891 = 0.0f;
    float v1072 = 0.0f;
    float v3916 = 0.0f;
    float v3921 = 0.0f;
    uint v1104 = 0u;
    float v1217 = 0.0f;
    float v3926 = 0.0f;
    float v1245 = 0.0f;
    float v1249 = 0.0f;
    float v1253 = 0.0f;
    float v5917 = 0.0f;
    float v4364 = 0.0f;
    float v5570 = 0.0f;
    float v1213 = 0.0f;
    bool v6043 = false;
    float v5899 = 0.0f;
    bool v5929 = false;
    float v5910 = 0.0f;
    bool v5925 = false;
    float v6166 = 0.0f;
    float v5872 = 0.0f;
    float v5916 = 0.0f;
    float v5855 = 0.0f;
    bool v5881 = false;
    float v5799 = 0.0f;
    bool v5892 = false;
    float v5800 = 0.0f;
    bool v5886 = false;
    float v5918 = 0.0f;
    float v5904 = 0.0f;
    bool v5921 = false;
    float v5701 = 0.0f;
    float v5708 = 0.0f;
    float v5715 = 0.0f;
    bool v6035 = false;
    uint v6399 = 0u;
    float v6409 = 0.0f;
    float v6407 = 0.0f;
    float v6411 = 0.0f;
    bool v1323 = false;
    float v6453 = 0.0f;
    float v6452 = 0.0f;
    float v6468 = 0.0f;
    float v6457 = 0.0f;
    float v6494 = 0.0f;
    float v6495 = 0.0f;
    float v6496 = 0.0f;
    float v6497 = 0.0f;
    float v6577 = 0.0f;
    float v6574 = 0.0f;
    float v6561 = 0.0f;
    float v6576 = 0.0f;
    float v6575 = 0.0f;
    float v6416 = 0.0f;
    float v6565 = 0.0f;
    float v6421 = 0.0f;
    float v6569 = 0.0f;
    float v6426 = 0.0f;
    float v6573 = 0.0f;
    float v6431 = 0.0f;
    float v6451 = 0.0f;
    float v4350 = 0.0f;
    float v4363 = 0.0f;
    float v6329 = 0.0f;
    bool v6346 = false;
    float v6339 = 0.0f;
    bool v6356 = false;
    float v6344 = 0.0f;
    bool v6360 = false;
    float v5748 = 0.0f;
    float v5931 = 0.0f;
    float v5927 = 0.0f;
    float v5923 = 0.0f;
    float v1218 = 0.0f;
    float v6246 = 0.0f;
    float v6261 = 0.0f;
    float v6265 = 0.0f;
    bool v5564 = false;
    float v6138 = 0.0f;
    float v7489 = 0.0f;
    float v7487 = 0.0f;
    float v7493 = 0.0f;
    float v7491 = 0.0f;
    float v7584 = 0.0f;
    bool v4349 = false;
    float v6058 = 0.0f;
    float v6362 = 0.0f;
    float v7580 = 0.0f;
    float v7588 = 0.0f;
    float v6054 = 0.0f;
    float v6349 = 0.0f;
    float v1702 = 0.0f;
    bool v6231 = false;
    float v6302 = 0.0f;
    float v6050 = 0.0f;
    float v6358 = 0.0f;
    float v6275 = 0.0f;
    float v6354 = 0.0f;
    float v1698 = 0.0f;
    bool v6223 = false;
    float v1679 = 0.0f;
    bool v6284 = false;
    float v6063 = 0.0f;
    float v6067 = 0.0f;
    float v6071 = 0.0f;
    float v6114 = 0.0f;
    float v6115 = 0.0f;
    float v6116 = 0.0f;
    float v7767 = 0.0f;
    float v7788 = 0.0f;
    float v7790 = 0.0f;
    float v7789 = 0.0f;
    float v7769 = 0.0f;
    float v7770 = 0.0f;
    float v7771 = 0.0f;
    float v928 = 0.0f;
    float v7754 = 0.0f;
    float v1013 = 0.0f;
    float v1011 = 0.0f;
    float v8000 = 0.0f;
    float v1009 = 0.0f;
    float v7954 = 0.0f;
    float v8006 = 0.0f;
    float v7992 = 0.0f;
    bool v7996 = false;
    bool v408 = false;
    uint v261 = 0u;
    uint v262 = 0u;
    float v7949 = 0.0f;
    float v7986 = 0.0f;
    float v7969 = 0.0f;
    uint v8278 = 0u;
    float v926 = 0.0f;
    float v7786 = 0.0f;
    float v872 = 0.0f;
    float v8390 = 0.0f;
    bool v8393 = false;
    float v8389 = 0.0f;
    float v8400 = 0.0f;
    bool v8403 = false;
    uint v8421 = 0u;
    float v8535 = 0.0f;
    float v8509 = 0.0f;
    float v8521 = 0.0f;
    float v8515 = 0.0f;
    float v576 = 0.0f;
    uint v8528 = 0u;
    uint v8504 = 0u;
    uint v8534 = 0u;
    float v920 = 0.0f;
    float v8709 = 0.0f;
    uint v509 = 0u;
    uint v510 = 0u;
    uint v8695 = 0u;
    uint v8698 = 0u;
    uint v8697 = 0u;
    float v8696 = 0.0f;
    float v8706 = 0.0f;
    float v8707 = 0.0f;
    float v572 = 0.0f;
    uint v7917 = 0u;
    uint v8324 = 0u;
    uint v8330 = 0u;
    uint v7755 = 0u;
    float v8009 = 0.0f;
    float v8015 = 0.0f;
    float v8013 = 0.0f;
    float v8008 = 0.0f;
    float v8011 = 0.0f;
    float v8018 = 0.0f;
    uint v8017 = 0u;
    uint v7955 = 0u;
    uint v8007 = 0u;
    uint v7993 = 0u;
    float v8227 = 0.0f;
    float v2824 = 0.0f;
    float v2817 = 0.0f;
    float v1662 = 0.0f;
    float v1657 = 0.0f;
    float v1652 = 0.0f;
    float v2934 = 0.0f;
    float v2962 = 0.0f;
    float v2923 = 0.0f;
    uint v2991 = 0u;
    uint v3852 = 0u;
    uint v3024 = 0u;
    float v3819 = 0.0f;
    float v3820 = 0.0f;
    float v3818 = 0.0f;
    uint v3801 = 0u;
    uint v3804 = 0u;
    uint v3809 = 0u;
    float v3817 = 0.0f;
    float v3815 = 0.0f;
    float v3814 = 0.0f;
    float v3810 = 0.0f;
    float v3811 = 0.0f;
    float v3812 = 0.0f;
    float v3822 = 0.0f;
    float v3821 = 0.0f;
    float v3816 = 0.0f;
    uint v3340 = 0u;
    float v5164 = 0.0f;
    float v5186 = 0.0f;
    float v5192 = 0.0f;
    float v4791 = 0.0f;
    float v5188 = 0.0f;
    float v5187 = 0.0f;
    float v5177 = 0.0f;
    float v5385 = 0.0f;
    float v5359 = 0.0f;
    float v5384 = 0.0f;
    float v4725 = 0.0f;
    float v4727 = 0.0f;
    float v5859 = 0.0f;
    float v5865 = 0.0f;
    float v5878 = 0.0f;
    uint v7234 = 0u;
    float v7228 = 0.0f;
    float v7222 = 0.0f;
    float v7217 = 0.0f;
    uint v8277 = 0u;
    uint v8306 = 0u;
    uint v8407 = 0u;
    uint v8449 = 0u;
    uint v8516 = 0u;
    uint v8522 = 0u;
    uint v8510 = 0u;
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
    uint v207 = (v206 * 3u);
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
    v596 = (0.0f - v519);
    float v597 = (v587 + v588);
    v598 = (0.0f - v521);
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
    float v652 = WaveReadLaneFirst(v651);
    uint v653 = asuint(v652);
    uint v654 = (v653 >> 31u);
    bool v655 = (v654 != 0u);
    uint v656 = (v655 ? HEAP_VIEW_SLOT : v653);
    uint v657 = (v653 << 4u);
    v658 = (v655 ? v657 : 0u);
    v659 = min(v656, NULL_SLOT);
    uint v662 = (v658 + 32u);
    uint v663 = min(v662, 2147483584u);
    float4 v664 = asfloat(h_ByteAddressBuffer(v659).Load4(v663));
    float v665 = v664.x;
    v666 = WaveReadLaneFirst(v665);
    float v667 = v664.y;
    float v668 = WaveReadLaneFirst(v667);
    float v669 = v664.z;
    float v670 = WaveReadLaneFirst(v669);
    float v671 = v664.w;
    float v672 = WaveReadLaneFirst(v671);
    float v673 = (v638 - v672);
    float v674 = (v642 - v668);
    float v675 = (v645 - v670);
    float v676 = (v666 + v673);
    float v677 = (v674 * v674);
    float v678 = (v675 * v675);
    float v682 = (v675 * v410);
    float v683 = (v676 * v676);
    float v684 = (v678 + v677);
    float v685 = (v666 * v666);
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
        float v731 = WaveReadLaneFirst(v730);
        bool v732 = (v731 < v248);
        float v739 = min(v248, v719);
        float v747 = min(v739, v720);
        uint v748 = asuint(v747);
        uint v749 = (v732 ? v748 : v715);
        uint v750 = (v732 ? 0u : v718);
        bool v751 = (!(v731 < v248));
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
    float v795 = WaveReadLaneFirst(v794);
    uint v796 = asuint(v795);
    uint v797 = min(v796, NULL_SLOT);
    float4 v800 = h_Texture2DArray_float4(v797).Load(int4(int(v788), int(v787), int(0u), int(0u)));
    float v801 = v800.x;
    uint v802 = (v16 + 3200u);
    uint v803 = (v802 >> 5u);
    uint v804 = (v803 << 2u);
    uint v805 = v804;
    float4 v806 = float4(asfloat(sr252.Load(v805)), 0.0f, 0.0f, 0.0f);
    float v807 = v806.x;
    float v808 = WaveReadLaneFirst(v807);
    uint v809 = asuint(v808);
    uint v810 = (v809 >> 31u);
    bool v811 = (v810 != 0u);
    uint v812 = (v811 ? HEAP_VIEW_SLOT : v809);
    uint v813 = (v809 << 4u);
    v814 = (v811 ? v813 : 0u);
    v815 = min(v812, NULL_SLOT);
    uint v818 = min(v814, 2147483584u);
    float4 v819 = asfloat(h_ByteAddressBuffer(v815).Load4(v818));
    float v820 = v819.z;
    float v821 = WaveReadLaneFirst(v820);
    float v822 = v819.w;
    float v823 = WaveReadLaneFirst(v822);
    uint v824 = (v31 + 1200u);
    uint v825 = min(v824, 2147483584u);
    float4 v826 = asfloat(h_ByteAddressBuffer(v32).Load4(v825));
    float v827 = v826.x;
    float v828 = WaveReadLaneFirst(v827);
    uint v829 = (v31 + 2048u);
    uint v830 = min(v829, 2147483584u);
    float4 v831 = asfloat(h_ByteAddressBuffer(v32).Load4(v830));
    float v832 = v831.y;
    v833 = WaveReadLaneFirst(v832);
    float v834 = v831.z;
    float v835 = WaveReadLaneFirst(v834);
    float v837 = v831.w;
    v838 = WaveReadLaneFirst(v837);
    float v843 = (v821 * v349);
    float v848 = (v823 * v332);
    float v849 = asfloat(v786);
    v855 = min(v835, v849);
    v857 = uint(v843);
    v858 = uint(v848);
    uint v859 = uint(int(v828));
    uint v860 = (v15 + 192u);
    uint v861 = (v860 >> 5u);
    uint v862 = (v861 << 2u);
    uint v863 = v862;
    float4 v864 = float4(asfloat(sr252.Load(v863)), 0.0f, 0.0f, 0.0f);
    float v865 = v864.x;
    float v866 = WaveReadLaneFirst(v865);
    uint v867 = asuint(v866);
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
    uint v886 = WaveReadLaneFirst(v885);
    uint v887 = (v47 & 512u);
    float v888 = float(int(v886));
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
        float v905 = WaveReadLaneFirst(v904);
        uint v906 = asuint(v905);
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
    float v925 = v924.z;
    v926 = WaveReadLaneFirst(v925);
    float v927 = v924.w;
    v928 = WaveReadLaneFirst(v927);
    v929 = (v926 < 1.0f);
    bool v930 = (!(v920 <= v855));
    bool v931 = (v929 ? v930 : true);
    uint _t11;
    if (v931) {
        _t11 = 8341u;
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
        float v949 = v948.x;
        v950 = WaveReadLaneFirst(v949);
        float v951 = v948.y;
        v952 = WaveReadLaneFirst(v951);
        float v953 = v948.z;
        v954 = WaveReadLaneFirst(v953);
        uint v955 = (v31 + 2016u);
        uint v956 = min(v955, 2147483584u);
        float4 v957 = asfloat(h_ByteAddressBuffer(v32).Load4(v956));
        float v958 = v957.x;
        v959 = WaveReadLaneFirst(v958);
        float v960 = v957.y;
        v961 = WaveReadLaneFirst(v960);
        float v962 = v957.z;
        v963 = WaveReadLaneFirst(v962);
        float v964 = v957.w;
        float v965 = WaveReadLaneFirst(v964);
        uint v966 = (v16 + 1728u);
        uint v967 = (v966 >> 5u);
        uint v968 = (v967 << 2u);
        uint v969 = v968;
        float4 v970 = float4(asfloat(sr252.Load(v969)), 0.0f, 0.0f, 0.0f);
        float v971 = v970.x;
        float v972 = WaveReadLaneFirst(v971);
        uint v973 = asuint(v972);
        uint v974 = min(v973, NULL_SLOT);
        float4 v977 = h_Texture2D_float4(v974).Load(int3(int(v857), int(v858), int(0u)));
        float v978 = v977.y;
        uint v980 = (v31 + 2560u);
        uint v981 = min(v980, 2147483584u);
        float4 v982 = asfloat(h_ByteAddressBuffer(v32).Load4(v981));
        float v983 = v982.x;
        float v984 = WaveReadLaneFirst(v983);
        float v985 = v982.y;
        float v986 = WaveReadLaneFirst(v985);
        float v987 = v982.z;
        v988 = WaveReadLaneFirst(v987);
        float v989 = v982.w;
        v990 = WaveReadLaneFirst(v989);
        uint v991 = (v31 + 1136u);
        uint v992 = min(v991, 2147483584u);
        float4 v993 = asfloat(h_ByteAddressBuffer(v32).Load4(v992));
        float v994 = v993.x;
        float v995 = WaveReadLaneFirst(v994);
        float v996 = v993.y;
        float v997 = WaveReadLaneFirst(v996);
        uint v998 = (v31 + 2848u);
        uint v999 = min(v998, 2147483584u);
        float4 v1000 = asfloat(h_ByteAddressBuffer(v32).Load4(v999));
        float v1001 = v1000.x;
        v1002 = WaveReadLaneFirst(v1001);
        float v1003 = v1000.y;
        v1004 = WaveReadLaneFirst(v1003);
        uint v1005 = (v31 + 2448u);
        uint v1006 = min(v1005, 2147483584u);
        float4 v1007 = asfloat(h_ByteAddressBuffer(v32).Load4(v1006));
        float v1008 = v1007.x;
        v1009 = WaveReadLaneFirst(v1008);
        float v1010 = v1007.y;
        v1011 = WaveReadLaneFirst(v1010);
        float v1012 = v1007.z;
        v1013 = WaveReadLaneFirst(v1012);
        uint v1014 = (v658 + 96u);
        uint v1015 = min(v1014, 2147483584u);
        float4 v1016 = asfloat(h_ByteAddressBuffer(v659).Load4(v1015));
        float v1017 = v1016.w;
        float v1018 = WaveReadLaneFirst(v1017);
        float v1019 = (v952 * v937);
        v1020 = (v952 == 0.0f);
        v1021 = (v937 == 0.0f);
        bool v1022 = (v1020 || v1021);
        float v1023 = (v1022 ? 0.0f : v1019);
        float v1024 = (3.91029f + v965);
        float v1025 = (-1.67154002f + v965);
        float v1026 = (5.52825022f + v965);
        float v1027 = (-0.641583025f + v965);
        float v1028 = mad(v950, v941, v1023);
        float v1029 = (1.0f / v1024);
        float v1030 = (v984 * v984);
        float v1031 = mad(v954, v945, v1028);
        float v1032 = (1.0f / v1025);
        float v1033 = (v1018 * v1018);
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
        float v1073 = mad(v984, v1072, v1035);
        float v1074 = mad(v1018, v1072, v1067);
        float v1075 = (v1061 * v1061);
        bool v1076 = (v1047 && v1055);
        float v1077 = (1.0f / v1027);
        uint v1078 = (v814 + 16u);
        uint v1079 = min(v1078, 2147483584u);
        float4 v1080 = asfloat(h_ByteAddressBuffer(v815).Load4(v1079));
        float v1081 = v1080.x;
        v1082 = WaveReadLaneFirst(v1081);
        float v1083 = v1080.y;
        float v1084 = WaveReadLaneFirst(v1083);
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
        float v1102 = WaveReadLaneFirst(v1101);
        uint v1103 = asuint(v1102);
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
        float v1209 = (v986 * v1206);
        bool v1210 = (v986 == 0.0f);
        bool v1211 = (v1206 == 0.0f);
        bool v1212 = (v1210 || v1211);
        v1213 = (v1212 ? 0.0f : v1209);
        float v1214 = (1.9098593f * v1157);
        bool v1215 = (v1157 == 0.0f);
        float v1216 = (v1215 ? 0.0f : v1214);
        v1217 = saturate(v1216);
        v1218 = mad(v1151, v1208, v1203);
        float v1232 = max(min(v978, v109), min(max(v978, v109), v1084));
        float v1233 = (v1232 - v1082);
        float v1234 = (v1135 * v1193);
        bool v1235 = (v1135 == 0.0f);
        bool v1236 = (v1193 == 0.0f);
        bool v1237 = (v1235 || v1236);
        v1238 = (v1237 ? 0.0f : v1234);
        v1239 = (1.0f / v1233);
        float v1240 = (v1056 ? v995 : v997);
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
        float _t39 = v572;
        float _t40 = 0.100000001f;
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
            float v1287 = (0.0500000007f + v666);
            float v1288 = max(0.00999999978f, v1286);
            v1289 = min(v1283, v1288);
            v1290 = mad(v1289, v897, v1285);
            v1297 = min(v1290, v855);
            v1298 = mad(v1297, v410, v596);
            v1299 = mad(v1297, v409, v639);
            v1300 = mad(v1297, v411, v598);
            float v1301 = (0.00100000005f * v1298);
            v1302 = (v1298 == 0.0f);
            v1303 = (v1302 ? 0.0f : v1301);
            float v1304 = (0.00100000005f * v1299);
            v1305 = (v1299 == 0.0f);
            v1306 = (v1305 ? 0.0f : v1304);
            float v1307 = (v574 + v1300);
            v1308 = mad(0.00100000005f, v1300, v666);
            float v1309 = (v1298 - v558);
            float v1310 = (v1299 - v551);
            float v1311 = (v1309 * v1309);
            float v1312 = mad(v1310, v1310, v1311);
            float v1313 = (v1303 * v1303);
            float v1314 = mad(v1307, v1307, v1312);
            float v1315 = mad(v1306, v1306, v1313);
            v1316 = sqrt(v1314);
            float v1317 = mad(v1308, v1308, v1315);
            v1318 = sqrt(v1317);
            float v1319 = (v1316 - v574);
            float v1320 = (v1319 - v563);
            float v1321 = (v1320 * v567);
            bool v1322 = (v1320 == 0.0f);
            v1323 = (v567 == 0.0f);
            bool v1324 = (v1322 || v1323);
            float v1325 = (v1324 ? 0.0f : v1321);
            v1326 = saturate(v1325);
            bool v1327 = (v1287 >= v1318);
            if (v1327) {
                _t42 = 1329u;
            } else {
                _t42 = 1328u;
            }
            if (_t42 == 1328u)
            {
                float _t43 = v1308;
                float _t44 = v1306;
                float _t45 = v1303;
                v1379 = _t43;
                v1380 = _t44;
                v1381 = _t45;
                _t42 = 1378u;
            }
            if (_t42 == 1329u)
            {
                float v1330 = (v1318 - v666);
                uint v1331 = asuint(v1330);
                float v1332 = (1.0f / v1318);
                float v1333 = (v1303 * v1332);
                bool v1334 = (v1303 == 0.0f);
                bool v1335 = (v1332 == 0.0f);
                bool v1336 = (v1334 || v1335);
                float v1337 = (v1336 ? 0.0f : v1333);
                uint v1338 = (v658 + 80u);
                uint v1339 = min(v1338, 2147483584u);
                float4 v1340 = asfloat(h_ByteAddressBuffer(v659).Load4(v1339));
                float v1341 = v1340.x;
                float v1342 = WaveReadLaneFirst(v1341);
                float v1343 = (v1342 - v666);
                uint v1344 = asuint(v1343);
                float v1345 = min(v1330, 0.0500000007f);
                float v1346 = max(v1330, 0.0500000007f);
                float v1347 = min(v1346, v1343);
                float v1348 = max(v1345, v1347);
                float v1349 = min(v1345, v1343);
                uint v1350 = (v1331 & 2147483647u);
                bool v1351 = (v1350 > 2139095040u);
                uint v1352 = (v1344 & 2147483647u);
                bool v1353 = (v1352 > 2139095040u);
                bool v1354 = (v1351 || v1353);
                float v1355 = (v1354 ? v1349 : v1348);
                float v1356 = (v1306 * v1332);
                bool v1357 = (v1306 == 0.0f);
                bool v1358 = (v1357 || v1335);
                float v1359 = (v1358 ? 0.0f : v1356);
                float v1360 = (v1308 * v1332);
                bool v1361 = (v1308 == 0.0f);
                bool v1362 = (v1361 || v1335);
                float v1363 = (v1362 ? 0.0f : v1360);
                float v1364 = (v666 + v1355);
                float v1365 = (v1364 * v1359);
                bool v1366 = (v1364 == 0.0f);
                bool v1367 = (v1359 == 0.0f);
                bool v1368 = (v1366 || v1367);
                float v1369 = (v1368 ? 0.0f : v1365);
                float v1370 = (v1364 * v1337);
                bool v1371 = (v1337 == 0.0f);
                bool v1372 = (v1366 || v1371);
                float v1373 = (v1372 ? 0.0f : v1370);
                float v1374 = (v1364 * v1363);
                bool v1375 = (v1363 == 0.0f);
                bool v1376 = (v1366 || v1375);
                float v1377 = (v1376 ? 0.0f : v1374);
                float _t46 = v1377;
                float _t47 = v1369;
                float _t48 = v1373;
                v1379 = _t46;
                v1380 = _t47;
                v1381 = _t48;
                _t42 = 1378u;
            }
            if (_t42 == 1378u)
            {
                float v1382 = (v838 * v1297);
                bool v1383 = (v838 == 0.0f);
                bool v1384 = (v1297 == 0.0f);
                bool v1385 = (v1383 || v1384);
                float v1386 = (v1385 ? 0.0f : v1382);
                float v1387 = sqrt(v1386);
                float v1388 = (v952 * v1381);
                bool v1389 = (v1381 == 0.0f);
                bool v1390 = (v1020 || v1389);
                float v1391 = (v1390 ? 0.0f : v1388);
                float v1392 = mad(v950, v1380, v1391);
                float v1399 = WaveReadLaneFirst(asfloat(h_t252_17));
                uint v1400 = asuint(v1399);
                uint v1401 = min(v1400, NULL_SLOT);
                float4 v1406 = h_Texture3D_float4(v1401).SampleLevel(s1, float3(v349, v332, v1387), 0.0f);
                float v1407 = v1406.x;
                float v1408 = v1406.y;
                float v1409 = v1406.z;
                float v1416 = WaveReadLaneFirst(asfloat(h_t252_3));
                uint v1417 = asuint(v1416);
                uint v1418 = min(v1417, NULL_SLOT);
                float4 v1421 = h_Texture3D_float4(v1418).SampleLevel(s1, float3(v349, v332, v1387), 0.0f);
                float v1422 = v1421.x;
                float v1423 = v1421.y;
                float v1424 = v1421.z;
                float v1425 = mad(v954, v1379, v1392);
                float v1432 = WaveReadLaneFirst(asfloat(h_t252_15));
                uint v1433 = asuint(v1432);
                uint v1434 = min(v1433, NULL_SLOT);
                float4 v1437 = h_Texture3D_float4(v1434).SampleLevel(s1, float3(v349, v332, v1387), 0.0f);
                float v1438 = v1437.x;
                float v1439 = v1437.y;
                float v1440 = v1437.z;
                float v1447 = WaveReadLaneFirst(asfloat(h_t252_19));
                uint v1448 = asuint(v1447);
                uint v1449 = min(v1448, NULL_SLOT);
                float4 v1452 = h_Texture3D_float4(v1449).SampleLevel(s1, float3(v349, v332, v1387), 0.0f);
                float v1453 = v1452.x;
                float v1454 = v1452.y;
                float v1455 = v1452.z;
                float v1462 = WaveReadLaneFirst(asfloat(h_t252_16));
                uint v1463 = asuint(v1462);
                uint v1464 = min(v1463, NULL_SLOT);
                float4 v1467 = h_Texture3D_float4(v1464).SampleLevel(s1, float3(v349, v332, v1387), 0.0f);
                float v1468 = v1467.x;
                float v1469 = v1467.y;
                float v1470 = v1467.z;
                float v1471 = (asfloat(0x80000000u) - v1425);
                float v1472 = mad(v1471, v952, v1381);
                float v1473 = mad(v1471, v950, v1380);
                float v1474 = mad(v1471, v954, v1379);
                bool v1475 = (0.0f < v1425);
                float v1476 = (v1472 * v1472);
                float v1477 = mad(v1473, v1473, v1476);
                float v1478 = mad(v1474, v1474, v1477);
                float v1479 = (1.0f - v666);
                uint v1480 = (v658 + 176u);
                uint v1481 = min(v1480, 2147483584u);
                float4 v1482 = asfloat(h_ByteAddressBuffer(v659).Load4(v1481));
                float v1483 = v1482.y;
                float v1484 = WaveReadLaneFirst(v1483);
                float v1485 = v1482.z;
                float v1486 = WaveReadLaneFirst(v1485);
                float v1487 = v1482.w;
                float v1488 = WaveReadLaneFirst(v1487);
                uint v1489 = (v658 + 192u);
                uint v1490 = min(v1489, 2147483584u);
                float4 v1491 = asfloat(h_ByteAddressBuffer(v659).Load4(v1490));
                float v1492 = v1491.x;
                float v1493 = WaveReadLaneFirst(v1492);
                uint v1494 = (v658 + 224u);
                uint v1495 = min(v1494, 2147483584u);
                float4 v1496 = asfloat(h_ByteAddressBuffer(v659).Load4(v1495));
                float v1497 = v1496.x;
                float v1498 = WaveReadLaneFirst(v1497);
                float v1499 = v1496.y;
                float v1500 = WaveReadLaneFirst(v1499);
                float v1501 = v1496.z;
                float v1502 = WaveReadLaneFirst(v1501);
                float v1503 = sqrt(v1478);
                float v1505 = (v1479 + v1503);
                float v1506 = saturate(v1505);
                float v1508 = (v1475 ? 1.0f : 0.0f);
                float v1515 = max(v1508, v1506);
                float v1516 = (v1498 * v1297);
                bool v1517 = (v1498 == 0.0f);
                bool v1518 = (v1517 || v1384);
                float v1519 = (v1518 ? 0.0f : v1516);
                float v1520 = saturate(v1519);
                float v1521 = (v1486 - v1520);
                float v1526 = (v1488 * v1521);
                float v1531 = (v1407 * v1121);
                float v1535 = (v1408 * v1121);
                float v1539 = (v1409 * v1121);
                float v1540 = (v1422 * v1238);
                bool v1541 = (v1422 == 0.0f);
                bool v1542 = (v1238 == 0.0f);
                bool v1543 = (v1541 || v1542);
                float v1544 = (v1543 ? 0.0f : v1540);
                float v1545 = (v1423 * v1238);
                bool v1546 = (v1423 == 0.0f);
                bool v1547 = (v1546 || v1542);
                float v1548 = (v1547 ? 0.0f : v1545);
                float v1549 = (v1424 * v1238);
                bool v1550 = (v1424 == 0.0f);
                bool v1551 = (v1550 || v1542);
                float v1552 = (v1551 ? 0.0f : v1549);
                bool v1553 = (v1486 > v1520);
                float v1554 = (v1526 + v1520);
                float v1555 = (v1553 ? v1554 : v1526);
                float v1560 = (v1486 * v1520);
                float v1561 = (v1553 ? v1560 : v1520);
                float v1562 = (1.0f / v1555);
                float v1563 = (v1553 ? v1562 : v1526);
                float v1564 = (v1561 * v1563);
                bool v1565 = (v1561 == 0.0f);
                bool v1566 = (v1563 == 0.0f);
                bool v1567 = (v1565 || v1566);
                float v1568 = (v1567 ? 0.0f : v1564);
                float v1569 = (v1553 ? v1568 : v1520);
                bool v1570 = (!(v1486 > v1520));
                float v1571 = (1.00000095f - v1569);
                uint v1572 = asuint(v1571);
                uint v1573 = (v1570 ? v1572 : v1284);
                float v1574 = (1.0f - v1486);
                float v1575 = (-1.0f + v1569);
                float v1576 = (v1570 ? v1575 : v1569);
                float v1577 = asfloat(v1573);
                float v1578 = (v1577 - v1563);
                float v1579 = (v1570 ? v1578 : v1563);
                float v1580 = (v1570 ? v1574 : v1422);
                float v1581 = (v1580 * v1576);
                bool v1582 = (v1580 == 0.0f);
                bool v1583 = (v1576 == 0.0f);
                bool v1584 = (v1582 || v1583);
                float v1585 = (v1584 ? 0.0f : v1581);
                float v1586 = (v1570 ? v1585 : v1569);
                float v1587 = (1.0f / v1579);
                float v1588 = (v1570 ? v1587 : v1563);
                float v1589 = mad(v1586, v1588, 1.0f);
                float v1590 = (v1570 ? v1589 : v1569);
                float v1591 = (v1544 + v1531);
                float v1592 = (v1552 + v1539);
                float v1593 = (v1548 + v1535);
                float v1594 = saturate(v1590);
                float v1595 = (v1484 + -1.0f);
                float v1596 = mad(v1316, v1500, v1502);
                float v1597 = saturate(v1596);
                float v1598 = mad(v1591, v1515, v1468);
                float v1599 = mad(v1593, v1515, v1469);
                float v1600 = mad(v1592, v1515, v1470);
                float v1601 = mad(v1595, v1594, 1.0f);
                bool v1602 = (v1002 > v1326);
                float v1605 = (9.99999975e-05f * v1601);
                float v1606 = v1491.y;
                float v1607 = WaveReadLaneFirst(v1606);
                uint v1608 = (v31 + 2592u);
                uint v1609 = min(v1608, 2147483584u);
                float4 v1610 = asfloat(h_ByteAddressBuffer(v32).Load4(v1609));
                float v1611 = v1610.x;
                float v1612 = WaveReadLaneFirst(v1611);
                float v1613 = v1610.y;
                float v1614 = WaveReadLaneFirst(v1613);
                float v1615 = v1610.z;
                float v1616 = WaveReadLaneFirst(v1615);
                float v1617 = v1610.w;
                v1618 = WaveReadLaneFirst(v1617);
                uint v1619 = (v31 + 1152u);
                uint v1620 = min(v1619, 2147483584u);
                float4 v1621 = asfloat(h_ByteAddressBuffer(v32).Load4(v1620));
                float v1622 = v1621.x;
                float v1623 = WaveReadLaneFirst(v1622);
                float v1624 = v1621.y;
                v1625 = WaveReadLaneFirst(v1624);
                float v1626 = (v1607 - v1493);
                float v1627 = (v1612 * v1598);
                bool v1628 = (v1612 == 0.0f);
                bool v1629 = (v1598 == 0.0f);
                bool v1630 = (v1628 || v1629);
                float v1631 = (v1630 ? 0.0f : v1627);
                float v1632 = (v1614 * v1599);
                bool v1633 = (v1614 == 0.0f);
                bool v1634 = (v1599 == 0.0f);
                bool v1635 = (v1633 || v1634);
                float v1636 = (v1635 ? 0.0f : v1632);
                float v1637 = (v1616 * v1600);
                bool v1638 = (v1616 == 0.0f);
                bool v1639 = (v1600 == 0.0f);
                bool v1640 = (v1638 || v1639);
                float v1641 = (v1640 ? 0.0f : v1637);
                float v1642 = mad(v1626, v1597, v1493);
                float v1647 = (v1605 * v1642);
                bool v1649 = (v1647 == 0.0f);
                v1652 = (v1647 * v1438);
                v1657 = (v1647 * v1439);
                v1662 = (v1647 * v1440);
                v1667 = (v1647 * v1453);
                v1671 = (v1647 * v1454);
                v1675 = (v1647 * v1455);
                float v1676 = (v1641 * v1647);
                bool v1677 = (v1641 == 0.0f);
                bool v1678 = (v1677 || v1649);
                v1679 = (v1678 ? 0.0f : v1676);
                float v1686 = max(v1652, v1657);
                v1694 = max(v1686, v1662);
                float v1695 = (v1631 * v1647);
                bool v1696 = (v1631 == 0.0f);
                bool v1697 = (v1696 || v1649);
                v1698 = (v1697 ? 0.0f : v1695);
                float v1699 = (v1636 * v1647);
                bool v1700 = (v1636 == 0.0f);
                bool v1701 = (v1700 || v1649);
                v1702 = (v1701 ? 0.0f : v1699);
                v1707 = (v1623 * v1694);
                bool v1708 = (!(0.0f < v1326));
                bool v1709 = (v1602 ? v1708 : true);
                if (v1709) {
                    _t42 = 2651u;
                } else {
                    _t42 = 1710u;
                }
            }
            if (_t42 == 1710u)
            {
                uint v1711 = (v31 + 1008u);
                uint v1712 = min(v1711, 2147483584u);
                float4 v1713 = asfloat(h_ByteAddressBuffer(v32).Load4(v1712));
                float v1714 = v1713.x;
                float v1715 = WaveReadLaneFirst(v1714);
                float v1716 = mad(v1715, v1299, 0.5f);
                float v1717 = mad(v1715, v1298, 0.5f);
                float v1724 = WaveReadLaneFirst(asfloat(h_t252_25));
                uint v1725 = asuint(v1724);
                uint v1726 = min(v1725, NULL_SLOT);
                float4 v1731 = h_Texture3D_float4(v1726).SampleLevel(s2, float3(v1716, v1717, v1326), 0.0f);
                v1732 = v1731.x;
                v1733 = v1731.y;
                v1734 = v1731.z;
                v1735 = v1731.w;
                v1736 = (0.0f < v1733);
                v1737 = (0.0f < v1732);
                v1738 = (0.0f < v1734);
                v1739 = (0.0f < v1735);
                bool v1740 = (!(0.0f < v1733));
                bool v1741 = (v1737 ? false : v1740);
                bool v1742 = (v1738 ? false : v1741);
                bool v1743 = (v1739 ? false : v1742);
                if (v1743) {
                    _t42 = 2530u;
                } else {
                    _t42 = 1744u;
                }
            }
            if (_t42 == 1744u)
            {
                float v1745 = (v519 + v1298);
                float v1746 = (v517 + v1299);
                float v1747 = (v521 + v1300);
                float v1748 = (v1745 * v1745);
                float v1749 = mad(v1746, v1746, v1748);
                float v1750 = mad(v1747, v1747, v1749);
                uint v1751 = (v31 + 2624u);
                uint v1752 = min(v1751, 2147483584u);
                float4 v1753 = asfloat(h_ByteAddressBuffer(v32).Load4(v1752));
                float v1754 = v1753.x;
                float v1755 = WaveReadLaneFirst(v1754);
                float v1756 = v1753.y;
                float v1757 = WaveReadLaneFirst(v1756);
                float v1758 = v1753.z;
                v1759 = WaveReadLaneFirst(v1758);
                v1760 = sqrt(v1750);
                float v1763 = (32.0f * v1326);
                float v1764 = saturate(v1763);
                v1769 = (v1764 * v1732);
                v1773 = (v1764 * v1733);
                v1777 = (v1764 * v1734);
                v1781 = (v1764 * v1735);
                float v1782 = mad(v1760, v1755, v1757);
                v1783 = saturate(v1782);
                v1784 = (0.0f < v1783);
                bool v1785 = (!(0.0f < v1783));
                if (v1785) {
                    _t42 = 1850u;
                } else {
                    _t42 = 1786u;
                }
            }
            if (_t42 == 1786u)
            {
                float v1787 = mad(v1759, v1299, v959);
                float v1788 = mad(v1759, v1298, v961);
                float v1789 = mad(v1759, v1300, v963);
                float v1790 = (v1777 + v1781);
                float v1797 = WaveReadLaneFirst(asfloat(h_t252_23));
                uint v1798 = asuint(v1797);
                uint v1799 = min(v1798, NULL_SLOT);
                float4 v1804 = h_Texture3D_float4(v1799).SampleLevel(s3, float3(v1787, v1788, v1789), 0.0f);
                float v1805 = v1804.x;
                float v1806 = v1804.y;
                float v1807 = (v1769 + v1773);
                float v1808 = (v1807 + v1790);
                float v1809 = (1.0f / v1808);
                uint v1810 = (v31 + 2608u);
                uint v1811 = min(v1810, 2147483584u);
                float4 v1812 = asfloat(h_ByteAddressBuffer(v32).Load4(v1811));
                float v1813 = v1812.x;
                float v1814 = WaveReadLaneFirst(v1813);
                float v1815 = v1812.y;
                float v1816 = WaveReadLaneFirst(v1815);
                float v1817 = v1812.z;
                float v1818 = WaveReadLaneFirst(v1817);
                float v1819 = v1812.w;
                float v1820 = WaveReadLaneFirst(v1819);
                float v1825 = (v1816 * v1773);
                float v1826 = mad(v1814, v1769, v1825);
                float v1827 = mad(v1820, v1781, v1826);
                float v1828 = mad(v1818, v1777, v1827);
                float v1829 = (v1828 * v1809);
                bool v1830 = (v1828 == 0.0f);
                bool v1831 = (v1809 == 0.0f);
                bool v1832 = (v1830 || v1831);
                float v1833 = (v1832 ? 0.0f : v1829);
                float v1834 = (v1833 * v1783);
                bool v1835 = (v1833 == 0.0f);
                bool v1836 = (v1783 == 0.0f);
                bool v1837 = (v1835 || v1836);
                float v1838 = (v1837 ? 0.0f : v1834);
                float v1839 = (-0.5f + v1805);
                float v1840 = (-0.5f + v1806);
                float v1841 = (v1839 * v1838);
                bool v1842 = (v1839 == 0.0f);
                bool v1843 = (v1838 == 0.0f);
                bool v1844 = (v1842 || v1843);
                float v1845 = (v1844 ? 0.0f : v1841);
                float v1846 = (v1840 * v1838);
                bool v1847 = (v1840 == 0.0f);
                bool v1848 = (v1847 || v1843);
                float v1849 = (v1848 ? 0.0f : v1846);
                float _t49 = v1849;
                float _t50 = v1845;
                v1852 = _t49;
                v1853 = _t50;
                _t42 = 1851u;
            }
            if (_t42 == 1850u)
            {
                float _t51 = 0.0f;
                float _t52 = 0.0f;
                v1852 = _t51;
                v1853 = _t52;
                _t42 = 1851u;
            }
            if (_t42 == 1851u)
            {
                bool v1854 = (v1737 || v1736);
                bool v1855 = (v1738 || v1854);
                bool v1856 = (v1739 || v1855);
                bool v1857 = (v1784 ? false : v1856);
                float v1858 = (v1857 ? 0.0f : v1852);
                float v1859 = (v1857 ? 0.0f : v1853);
                v1860 = (v1859 + v1300);
                v1861 = (v1858 + v1298);
                v1862 = (v1859 + v1299);
                uint v1863 = (v31 + 1968u);
                uint v1864 = min(v1863, 2147483584u);
                float4 v1865 = asfloat(h_ByteAddressBuffer(v32).Load4(v1864));
                float v1866 = v1865.x;
                float v1867 = WaveReadLaneFirst(v1866);
                float v1868 = v1865.y;
                float v1869 = WaveReadLaneFirst(v1868);
                float v1870 = v1865.z;
                float v1871 = WaveReadLaneFirst(v1870);
                uint v1872 = (v31 + 1984u);
                uint v1873 = min(v1872, 2147483584u);
                float4 v1874 = asfloat(h_ByteAddressBuffer(v32).Load4(v1873));
                float v1875 = v1874.x;
                float v1876 = WaveReadLaneFirst(v1875);
                float v1877 = v1874.y;
                float v1878 = WaveReadLaneFirst(v1877);
                float v1879 = v1874.z;
                float v1880 = WaveReadLaneFirst(v1879);
                float v1881 = v44.x;
                float v1882 = WaveReadLaneFirst(v1881);
                float v1883 = v44.y;
                float v1884 = WaveReadLaneFirst(v1883);
                float v1885 = v44.z;
                v1886 = WaveReadLaneFirst(v1885);
                float v1887 = mad(v1884, v1861, v1878);
                float v1888 = mad(v1884, v1862, v1876);
                float v1889 = mad(v1882, v1862, v1867);
                float v1890 = mad(v1882, v1861, v1869);
                float v1891 = mad(v1882, v1860, v1871);
                float v1892 = mad(v1884, v1860, v1880);
                float v1899 = WaveReadLaneFirst(asfloat(h_t252_23));
                uint v1900 = asuint(v1899);
                v1901 = min(v1900, NULL_SLOT);
                float4 v1906 = h_Texture3D_float4(v1901).SampleLevel(s4, float3(v1888, v1887, v1892), 0.0f);
                v1907 = v1906.x;
                v1908 = v1906.y;
                float4 v1909 = h_Texture3D_float4(v1901).SampleLevel(s4, float3(v1889, v1890, v1891), 0.0f);
                v1910 = v1909.x;
                v1911 = v1909.y;
                float v1912 = abs(v833);
                bool v1913 = (!(v1760 < v1912));
                if (v1913) {
                    _t42 = 1930u;
                } else {
                    _t42 = 1914u;
                }
            }
            if (_t42 == 1914u)
            {
                uint v1915 = (v31 + 2000u);
                uint v1916 = min(v1915, 2147483584u);
                float4 v1917 = asfloat(h_ByteAddressBuffer(v32).Load4(v1916));
                float v1918 = v1917.x;
                float v1919 = WaveReadLaneFirst(v1918);
                float v1920 = v1917.y;
                float v1921 = WaveReadLaneFirst(v1920);
                float v1922 = v1917.z;
                float v1923 = WaveReadLaneFirst(v1922);
                float v1924 = mad(v1886, v1862, v1919);
                float v1925 = mad(v1886, v1861, v1921);
                float v1926 = mad(v1886, v1860, v1923);
                float4 v1927 = h_Texture3D_float4(v1901).SampleLevel(s4, float3(v1924, v1925, v1926), 0.0f);
                float v1928 = v1927.x;
                float v1929 = v1927.y;
                float _t53 = v1928;
                float _t54 = v1929;
                v1932 = _t53;
                v1933 = _t54;
                _t42 = 1931u;
            }
            if (_t42 == 1930u)
            {
                float _t55 = 0.5f;
                float _t56 = 0.5f;
                v1932 = _t55;
                v1933 = _t56;
                _t42 = 1931u;
            }
            if (_t42 == 1931u)
            {
                v1934 = mad(v1910, 2.0f, -1.0f);
                v1935 = mad(v1907, 2.0f, -1.0f);
                v1936 = mad(v1932, 2.0f, -1.0f);
                v1937 = mad(v1911, 2.0f, -1.0f);
                v1938 = mad(v1908, 2.0f, -1.0f);
                v1939 = mad(v1933, 2.0f, -1.0f);
                bool v1940 = (!(0.0f < v1769));
                if (v1940) {
                    _t42 = 2082u;
                } else {
                    _t42 = 1941u;
                }
            }
            if (_t42 == 1941u)
            {
                uint v1942 = (v31 + 2384u);
                uint v1943 = min(v1942, 2147483584u);
                float4 v1944 = asfloat(h_ByteAddressBuffer(v32).Load4(v1943));
                float v1945 = v1944.x;
                float v1946 = WaveReadLaneFirst(v1945);
                float v1947 = v1944.y;
                float v1948 = WaveReadLaneFirst(v1947);
                float v1949 = v1944.z;
                float v1950 = WaveReadLaneFirst(v1949);
                float v1951 = v1944.w;
                float v1952 = WaveReadLaneFirst(v1951);
                uint v1953 = (v31 + 2976u);
                uint v1954 = min(v1953, 2147483584u);
                float4 v1955 = asfloat(h_ByteAddressBuffer(v32).Load4(v1954));
                float v1956 = v1955.x;
                float v1957 = WaveReadLaneFirst(v1956);
                float v1958 = v1955.y;
                float v1959 = WaveReadLaneFirst(v1958);
                float v1960 = v1955.z;
                float v1961 = WaveReadLaneFirst(v1960);
                float v1962 = v1955.w;
                float v1963 = WaveReadLaneFirst(v1962);
                uint v1964 = (v31 + 2992u);
                uint v1965 = min(v1964, 2147483584u);
                float4 v1966 = asfloat(h_ByteAddressBuffer(v32).Load4(v1965));
                float v1967 = v1966.x;
                float v1968 = WaveReadLaneFirst(v1967);
                float v1969 = v1966.y;
                float v1970 = WaveReadLaneFirst(v1969);
                float v1971 = v1966.z;
                float v1972 = WaveReadLaneFirst(v1971);
                float v1973 = v1966.w;
                float v1974 = WaveReadLaneFirst(v1973);
                uint v1975 = (v31 + 3008u);
                uint v1976 = min(v1975, 2147483584u);
                float4 v1977 = asfloat(h_ByteAddressBuffer(v32).Load4(v1976));
                float v1978 = v1977.x;
                float v1979 = WaveReadLaneFirst(v1978);
                float v1980 = v1977.z;
                float v1981 = WaveReadLaneFirst(v1980);
                float v1982 = v1977.w;
                float v1983 = WaveReadLaneFirst(v1982);
                uint v1984 = (v31 + 3024u);
                uint v1985 = min(v1984, 2147483584u);
                float4 v1986 = asfloat(h_ByteAddressBuffer(v32).Load4(v1985));
                float v1987 = v1986.x;
                float v1988 = WaveReadLaneFirst(v1987);
                float v1989 = v1986.y;
                float v1990 = WaveReadLaneFirst(v1989);
                float v1991 = v1986.z;
                float v1992 = WaveReadLaneFirst(v1991);
                float v1993 = v1986.w;
                float v1994 = WaveReadLaneFirst(v1993);
                uint v1995 = (v31 + 3040u);
                uint v1996 = min(v1995, 2147483584u);
                float4 v1997 = asfloat(h_ByteAddressBuffer(v32).Load4(v1996));
                float v1998 = v1997.x;
                float v1999 = WaveReadLaneFirst(v1998);
                float v2000 = v1997.y;
                float v2001 = WaveReadLaneFirst(v2000);
                float v2002 = v1997.z;
                float v2003 = WaveReadLaneFirst(v2002);
                float v2004 = v1997.w;
                float v2005 = WaveReadLaneFirst(v2004);
                float v2006 = (v1952 - v1950);
                float v2011 = (v1990 * v1935);
                float v2012 = (v1970 - v1959);
                float v2013 = mad(v1326, v1983, v1981);
                float v2014 = saturate(v2013);
                float v2015 = (v1968 - v1957);
                float v2020 = (v1988 * v1934);
                float v2021 = mad(v2001, v1938, v2011);
                float v2026 = (v1992 * v1936);
                float v2027 = mad(v2012, v2014, v1959);
                float v2028 = (v1972 - v1961);
                float v2029 = mad(v2015, v2014, v1957);
                float v2030 = mad(v1999, v1937, v2020);
                float v2031 = (v2005 - v1994);
                float v2036 = (v2021 * v2027);
                float v2037 = mad(v2028, v2014, v1961);
                float v2038 = (v1974 - v1963);
                float v2039 = mad(v2003, v1939, v2026);
                float v2040 = mad(v2031, v1769, v1994);
                float v2041 = mad(v2030, v2029, v2036);
                float v2046 = (v1979 * v1769);
                float v2047 = saturate(v2046);
                float v2048 = mad(v2038, v2014, v1963);
                float v2049 = mad(v2039, v2037, v2041);
                float v2054 = (v2048 * v2047);
                float v2055 = (v2040 + v2049);
                float v2060 = (v2054 * v2055);
                float v2065 = max(0.0f, v2060);
                float v2066 = (v1769 - v2065);
                float v2067 = abs(v2066);
                float v2068 = mad(v2067, v1948, v1946);
                float v2069 = saturate(v2068);
                float v2070 = mad(v2006, v2069, v1950);
                float v2075 = (v2070 * v2065);
                float v2080 = max(0.0f, v2075);
                uint v2081 = asuint(v2080);
                v2084 = v2081;
                _t42 = 2083u;
            }
            if (_t42 == 2082u)
            {
                v2084 = 0u;
                _t42 = 2083u;
            }
            if (_t42 == 2083u)
            {
                bool v2085 = (!(0.0f < v1773));
                if (v2085) {
                    _t42 = 2231u;
                } else {
                    _t42 = 2086u;
                }
            }
            if (_t42 == 2086u)
            {
                uint v2087 = (v31 + 2384u);
                uint v2088 = min(v2087, 2147483584u);
                float4 v2089 = asfloat(h_ByteAddressBuffer(v32).Load4(v2088));
                float v2090 = v2089.x;
                float v2091 = WaveReadLaneFirst(v2090);
                float v2092 = v2089.y;
                float v2093 = WaveReadLaneFirst(v2092);
                float v2094 = v2089.z;
                float v2095 = WaveReadLaneFirst(v2094);
                float v2096 = v2089.w;
                float v2097 = WaveReadLaneFirst(v2096);
                uint v2098 = (v31 + 3088u);
                uint v2099 = min(v2098, 2147483584u);
                float4 v2100 = asfloat(h_ByteAddressBuffer(v32).Load4(v2099));
                float v2101 = v2100.x;
                float v2102 = WaveReadLaneFirst(v2101);
                float v2103 = v2100.y;
                float v2104 = WaveReadLaneFirst(v2103);
                float v2105 = v2100.z;
                float v2106 = WaveReadLaneFirst(v2105);
                float v2107 = v2100.w;
                float v2108 = WaveReadLaneFirst(v2107);
                uint v2109 = (v31 + 3104u);
                uint v2110 = min(v2109, 2147483584u);
                float4 v2111 = asfloat(h_ByteAddressBuffer(v32).Load4(v2110));
                float v2112 = v2111.x;
                float v2113 = WaveReadLaneFirst(v2112);
                float v2114 = v2111.y;
                float v2115 = WaveReadLaneFirst(v2114);
                float v2116 = v2111.z;
                float v2117 = WaveReadLaneFirst(v2116);
                float v2118 = v2111.w;
                float v2119 = WaveReadLaneFirst(v2118);
                uint v2120 = (v31 + 3120u);
                uint v2121 = min(v2120, 2147483584u);
                float4 v2122 = asfloat(h_ByteAddressBuffer(v32).Load4(v2121));
                float v2123 = v2122.x;
                float v2124 = WaveReadLaneFirst(v2123);
                float v2125 = v2122.z;
                float v2126 = WaveReadLaneFirst(v2125);
                float v2127 = v2122.w;
                float v2128 = WaveReadLaneFirst(v2127);
                uint v2129 = (v31 + 3136u);
                uint v2130 = min(v2129, 2147483584u);
                float4 v2131 = asfloat(h_ByteAddressBuffer(v32).Load4(v2130));
                float v2132 = v2131.x;
                float v2133 = WaveReadLaneFirst(v2132);
                float v2134 = v2131.y;
                float v2135 = WaveReadLaneFirst(v2134);
                float v2136 = v2131.z;
                float v2137 = WaveReadLaneFirst(v2136);
                float v2138 = v2131.w;
                float v2139 = WaveReadLaneFirst(v2138);
                uint v2140 = (v31 + 3152u);
                uint v2141 = min(v2140, 2147483584u);
                float4 v2142 = asfloat(h_ByteAddressBuffer(v32).Load4(v2141));
                float v2143 = v2142.x;
                float v2144 = WaveReadLaneFirst(v2143);
                float v2145 = v2142.y;
                float v2146 = WaveReadLaneFirst(v2145);
                float v2147 = v2142.z;
                float v2148 = WaveReadLaneFirst(v2147);
                float v2149 = v2142.w;
                float v2150 = WaveReadLaneFirst(v2149);
                float v2151 = (v2097 - v2095);
                float v2156 = (v2135 * v1935);
                float v2157 = (v2115 - v2104);
                float v2158 = mad(v1326, v2128, v2126);
                float v2159 = saturate(v2158);
                float v2160 = (v2113 - v2102);
                float v2165 = (v2133 * v1934);
                float v2166 = mad(v2146, v1938, v2156);
                float v2171 = (v2137 * v1936);
                float v2172 = mad(v2157, v2159, v2104);
                float v2173 = (v2117 - v2106);
                float v2174 = mad(v2160, v2159, v2102);
                float v2175 = mad(v2144, v1937, v2165);
                float v2176 = (v2150 - v2139);
                float v2181 = (v2166 * v2172);
                float v2182 = mad(v2173, v2159, v2106);
                float v2183 = (v2119 - v2108);
                float v2184 = mad(v2148, v1939, v2171);
                float v2185 = mad(v2176, v1773, v2139);
                float v2186 = mad(v2175, v2174, v2181);
                float v2191 = (v2124 * v1773);
                float v2192 = saturate(v2191);
                float v2193 = mad(v2183, v2159, v2108);
                float v2194 = mad(v2184, v2182, v2186);
                float v2199 = (v2193 * v2192);
                float v2200 = (v2185 + v2194);
                float v2205 = (v2199 * v2200);
                float v2210 = max(0.0f, v2205);
                float v2211 = (v1773 - v2210);
                float v2212 = abs(v2211);
                float v2213 = mad(v2212, v2093, v2091);
                float v2214 = saturate(v2213);
                float v2215 = mad(v2151, v2214, v2095);
                float v2220 = (v2215 * v2210);
                float v2222 = asfloat(v2084);
                float v2229 = max(v2222, v2220);
                uint v2230 = asuint(v2229);
                v2233 = v2230;
                _t42 = 2232u;
            }
            if (_t42 == 2231u)
            {
                v2233 = v2084;
                _t42 = 2232u;
            }
            if (_t42 == 2232u)
            {
                bool v2234 = (!(0.0f < v1777));
                if (v2234) {
                    _t42 = 2380u;
                } else {
                    _t42 = 2235u;
                }
            }
            if (_t42 == 2235u)
            {
                uint v2236 = (v31 + 2384u);
                uint v2237 = min(v2236, 2147483584u);
                float4 v2238 = asfloat(h_ByteAddressBuffer(v32).Load4(v2237));
                float v2239 = v2238.x;
                float v2240 = WaveReadLaneFirst(v2239);
                float v2241 = v2238.y;
                float v2242 = WaveReadLaneFirst(v2241);
                float v2243 = v2238.z;
                float v2244 = WaveReadLaneFirst(v2243);
                float v2245 = v2238.w;
                float v2246 = WaveReadLaneFirst(v2245);
                uint v2247 = (v31 + 3200u);
                uint v2248 = min(v2247, 2147483584u);
                float4 v2249 = asfloat(h_ByteAddressBuffer(v32).Load4(v2248));
                float v2250 = v2249.x;
                float v2251 = WaveReadLaneFirst(v2250);
                float v2252 = v2249.y;
                float v2253 = WaveReadLaneFirst(v2252);
                float v2254 = v2249.z;
                float v2255 = WaveReadLaneFirst(v2254);
                float v2256 = v2249.w;
                float v2257 = WaveReadLaneFirst(v2256);
                uint v2258 = (v31 + 3216u);
                uint v2259 = min(v2258, 2147483584u);
                float4 v2260 = asfloat(h_ByteAddressBuffer(v32).Load4(v2259));
                float v2261 = v2260.x;
                float v2262 = WaveReadLaneFirst(v2261);
                float v2263 = v2260.y;
                float v2264 = WaveReadLaneFirst(v2263);
                float v2265 = v2260.z;
                float v2266 = WaveReadLaneFirst(v2265);
                float v2267 = v2260.w;
                float v2268 = WaveReadLaneFirst(v2267);
                uint v2269 = (v31 + 3232u);
                uint v2270 = min(v2269, 2147483584u);
                float4 v2271 = asfloat(h_ByteAddressBuffer(v32).Load4(v2270));
                float v2272 = v2271.x;
                float v2273 = WaveReadLaneFirst(v2272);
                float v2274 = v2271.z;
                float v2275 = WaveReadLaneFirst(v2274);
                float v2276 = v2271.w;
                float v2277 = WaveReadLaneFirst(v2276);
                uint v2278 = (v31 + 3248u);
                uint v2279 = min(v2278, 2147483584u);
                float4 v2280 = asfloat(h_ByteAddressBuffer(v32).Load4(v2279));
                float v2281 = v2280.x;
                float v2282 = WaveReadLaneFirst(v2281);
                float v2283 = v2280.y;
                float v2284 = WaveReadLaneFirst(v2283);
                float v2285 = v2280.z;
                float v2286 = WaveReadLaneFirst(v2285);
                float v2287 = v2280.w;
                float v2288 = WaveReadLaneFirst(v2287);
                uint v2289 = (v31 + 3264u);
                uint v2290 = min(v2289, 2147483584u);
                float4 v2291 = asfloat(h_ByteAddressBuffer(v32).Load4(v2290));
                float v2292 = v2291.x;
                float v2293 = WaveReadLaneFirst(v2292);
                float v2294 = v2291.y;
                float v2295 = WaveReadLaneFirst(v2294);
                float v2296 = v2291.z;
                float v2297 = WaveReadLaneFirst(v2296);
                float v2298 = v2291.w;
                float v2299 = WaveReadLaneFirst(v2298);
                float v2300 = (v2246 - v2244);
                float v2305 = (v2284 * v1935);
                float v2306 = (v2264 - v2253);
                float v2307 = mad(v1326, v2277, v2275);
                float v2308 = saturate(v2307);
                float v2309 = (v2262 - v2251);
                float v2314 = (v2282 * v1934);
                float v2315 = mad(v2295, v1938, v2305);
                float v2320 = (v2286 * v1936);
                float v2321 = mad(v2306, v2308, v2253);
                float v2322 = (v2266 - v2255);
                float v2323 = mad(v2309, v2308, v2251);
                float v2324 = mad(v2293, v1937, v2314);
                float v2325 = (v2299 - v2288);
                float v2330 = (v2315 * v2321);
                float v2331 = mad(v2322, v2308, v2255);
                float v2332 = (v2268 - v2257);
                float v2333 = mad(v2297, v1939, v2320);
                float v2334 = mad(v2325, v1777, v2288);
                float v2335 = mad(v2324, v2323, v2330);
                float v2340 = (v2273 * v1777);
                float v2341 = saturate(v2340);
                float v2342 = mad(v2332, v2308, v2257);
                float v2343 = mad(v2333, v2331, v2335);
                float v2348 = (v2342 * v2341);
                float v2349 = (v2334 + v2343);
                float v2354 = (v2348 * v2349);
                float v2359 = max(0.0f, v2354);
                float v2360 = (v1777 - v2359);
                float v2361 = abs(v2360);
                float v2362 = mad(v2361, v2242, v2240);
                float v2363 = saturate(v2362);
                float v2364 = mad(v2300, v2363, v2244);
                float v2369 = (v2364 * v2359);
                float v2371 = asfloat(v2233);
                float v2378 = max(v2371, v2369);
                uint v2379 = asuint(v2378);
                v2382 = v2379;
                _t42 = 2381u;
            }
            if (_t42 == 2380u)
            {
                v2382 = v2233;
                _t42 = 2381u;
            }
            if (_t42 == 2381u)
            {
                bool v2383 = (!(0.0f < v1781));
                if (v2383) {
                    _t42 = 2529u;
                } else {
                    _t42 = 2384u;
                }
            }
            if (_t42 == 2384u)
            {
                uint v2385 = (v31 + 2384u);
                uint v2386 = min(v2385, 2147483584u);
                float4 v2387 = asfloat(h_ByteAddressBuffer(v32).Load4(v2386));
                float v2388 = v2387.x;
                float v2389 = WaveReadLaneFirst(v2388);
                float v2390 = v2387.y;
                float v2391 = WaveReadLaneFirst(v2390);
                float v2392 = v2387.z;
                float v2393 = WaveReadLaneFirst(v2392);
                float v2394 = v2387.w;
                float v2395 = WaveReadLaneFirst(v2394);
                uint v2396 = (v31 + 3312u);
                uint v2397 = min(v2396, 2147483584u);
                float4 v2398 = asfloat(h_ByteAddressBuffer(v32).Load4(v2397));
                float v2399 = v2398.x;
                float v2400 = WaveReadLaneFirst(v2399);
                float v2401 = v2398.y;
                float v2402 = WaveReadLaneFirst(v2401);
                float v2403 = v2398.z;
                float v2404 = WaveReadLaneFirst(v2403);
                float v2405 = v2398.w;
                float v2406 = WaveReadLaneFirst(v2405);
                uint v2407 = (v31 + 3328u);
                uint v2408 = min(v2407, 2147483584u);
                float4 v2409 = asfloat(h_ByteAddressBuffer(v32).Load4(v2408));
                float v2410 = v2409.x;
                float v2411 = WaveReadLaneFirst(v2410);
                float v2412 = v2409.y;
                float v2413 = WaveReadLaneFirst(v2412);
                float v2414 = v2409.z;
                float v2415 = WaveReadLaneFirst(v2414);
                float v2416 = v2409.w;
                float v2417 = WaveReadLaneFirst(v2416);
                uint v2418 = (v31 + 3344u);
                uint v2419 = min(v2418, 2147483584u);
                float4 v2420 = asfloat(h_ByteAddressBuffer(v32).Load4(v2419));
                float v2421 = v2420.x;
                float v2422 = WaveReadLaneFirst(v2421);
                float v2423 = v2420.z;
                float v2424 = WaveReadLaneFirst(v2423);
                float v2425 = v2420.w;
                float v2426 = WaveReadLaneFirst(v2425);
                uint v2427 = (v31 + 3360u);
                uint v2428 = min(v2427, 2147483584u);
                float4 v2429 = asfloat(h_ByteAddressBuffer(v32).Load4(v2428));
                float v2430 = v2429.x;
                float v2431 = WaveReadLaneFirst(v2430);
                float v2432 = v2429.y;
                float v2433 = WaveReadLaneFirst(v2432);
                float v2434 = v2429.z;
                float v2435 = WaveReadLaneFirst(v2434);
                float v2436 = v2429.w;
                float v2437 = WaveReadLaneFirst(v2436);
                uint v2438 = (v31 + 3376u);
                uint v2439 = min(v2438, 2147483584u);
                float4 v2440 = asfloat(h_ByteAddressBuffer(v32).Load4(v2439));
                float v2441 = v2440.x;
                float v2442 = WaveReadLaneFirst(v2441);
                float v2443 = v2440.y;
                float v2444 = WaveReadLaneFirst(v2443);
                float v2445 = v2440.z;
                float v2446 = WaveReadLaneFirst(v2445);
                float v2447 = v2440.w;
                float v2448 = WaveReadLaneFirst(v2447);
                float v2449 = (v2395 - v2393);
                float v2454 = (v2433 * v1935);
                float v2455 = (v2413 - v2402);
                float v2456 = mad(v1326, v2426, v2424);
                float v2457 = saturate(v2456);
                float v2458 = (v2411 - v2400);
                float v2463 = (v2431 * v1934);
                float v2464 = mad(v2444, v1938, v2454);
                float v2469 = (v2435 * v1936);
                float v2470 = mad(v2455, v2457, v2402);
                float v2471 = (v2415 - v2404);
                float v2472 = mad(v2442, v1937, v2463);
                float v2473 = mad(v2458, v2457, v2400);
                float v2474 = mad(v2446, v1939, v2469);
                float v2479 = (v2464 * v2470);
                float v2480 = (v2417 - v2406);
                float v2481 = (v2448 - v2437);
                float v2482 = mad(v2471, v2457, v2404);
                float v2487 = (v2422 * v1781);
                float v2488 = saturate(v2487);
                float v2489 = mad(v2472, v2473, v2479);
                float v2490 = mad(v2480, v2457, v2406);
                float v2491 = mad(v2481, v1781, v2437);
                float v2492 = mad(v2474, v2482, v2489);
                float v2497 = (v2490 * v2488);
                float v2498 = (v2491 + v2492);
                float v2503 = (v2497 * v2498);
                float v2508 = max(0.0f, v2503);
                float v2509 = (v1781 - v2508);
                float v2510 = abs(v2509);
                float v2511 = mad(v2510, v2391, v2389);
                float v2512 = saturate(v2511);
                float v2513 = mad(v2449, v2512, v2393);
                float v2518 = (v2513 * v2508);
                float v2520 = asfloat(v2382);
                float v2527 = max(v2520, v2518);
                uint v2528 = asuint(v2527);
                v2532 = v2528;
                _t42 = 2531u;
            }
            if (_t42 == 2529u)
            {
                v2532 = v2382;
                _t42 = 2531u;
            }
            if (_t42 == 2530u)
            {
                v2532 = 0u;
                _t42 = 2531u;
            }
            if (_t42 == 2531u)
            {
                float v2533 = asfloat(v2532);
                float v2534 = saturate(v2533);
                uint v2535 = (v31 + 656u);
                uint v2536 = min(v2535, 2147483584u);
                float4 v2537 = asfloat(h_ByteAddressBuffer(v32).Load4(v2536));
                float v2538 = v2537.x;
                float v2539 = WaveReadLaneFirst(v2538);
                float v2540 = v2537.y;
                float v2541 = WaveReadLaneFirst(v2540);
                float v2542 = v2537.z;
                float v2543 = WaveReadLaneFirst(v2542);
                uint v2544 = (v31 + 848u);
                uint v2545 = min(v2544, 2147483584u);
                float4 v2546 = asfloat(h_ByteAddressBuffer(v32).Load4(v2545));
                float v2547 = v2546.x;
                float v2548 = WaveReadLaneFirst(v2547);
                float v2549 = v2546.y;
                float v2550 = WaveReadLaneFirst(v2549);
                float v2551 = v2546.z;
                float v2552 = WaveReadLaneFirst(v2551);
                uint v2553 = (v31 + 944u);
                uint v2554 = min(v2553, 2147483584u);
                float4 v2555 = asfloat(h_ByteAddressBuffer(v32).Load4(v2554));
                float v2556 = v2555.x;
                float v2557 = WaveReadLaneFirst(v2556);
                float v2558 = v2555.y;
                float v2559 = WaveReadLaneFirst(v2558);
                float v2560 = v2555.z;
                float v2561 = WaveReadLaneFirst(v2560);
                uint v2562 = (v31 + 1952u);
                uint v2563 = min(v2562, 2147483584u);
                float4 v2564 = asfloat(h_ByteAddressBuffer(v32).Load4(v2563));
                float v2565 = v2564.x;
                float v2566 = WaveReadLaneFirst(v2565);
                float v2567 = v2564.y;
                float v2568 = WaveReadLaneFirst(v2567);
                float v2569 = v2564.z;
                float v2570 = WaveReadLaneFirst(v2569);
                float v2575 = (v2548 * v2534);
                uint v2576 = asuint(v2575);
                float v2580 = (v2550 * v2534);
                uint v2581 = asuint(v2580);
                float v2585 = (v2552 * v2534);
                uint v2586 = asuint(v2585);
                float v2587 = mad(v2557, v2534, v1667);
                float v2588 = mad(v2559, v2534, v1671);
                float v2589 = mad(v2561, v2534, v1675);
                float v2596 = max(v2575, v2580);
                float v2604 = max(v2596, v2585);
                float v2609 = (v2559 * v2604);
                float v2613 = (v2557 * v2604);
                float v2617 = (v2561 * v2604);
                float v2621 = (v2539 * v2604);
                float v2625 = (v2541 * v2604);
                float v2626 = (v2609 * v2609);
                float v2630 = (v2543 * v2604);
                float v2631 = (v2604 + v1694);
                float v2632 = mad(v2613, v2613, v2626);
                float v2633 = mad(v2617, v2617, v2632);
                float v2634 = sqrt(v2633);
                float v2635 = (asfloat(0x80000000u) - v2566);
                float v2640 = (v2634 * v2635);
                float v2641 = (asfloat(0x80000000u) - v2568);
                float v2645 = (v2634 * v2641);
                float v2646 = (asfloat(0x80000000u) - v2570);
                float v2650 = (v2634 * v2646);
                float _t57 = v2588;
                float _t58 = v2587;
                float _t59 = v2589;
                float _t60 = v2650;
                float _t61 = v2634;
                float _t62 = v2645;
                float _t63 = v2640;
                uint _t64 = v2586;
                uint _t65 = v2581;
                uint _t66 = v2576;
                float _t67 = v2631;
                float _t68 = v2630;
                float _t69 = v2621;
                float _t70 = v2625;
                float _t71 = v2534;
                v2653 = _t57;
                v2654 = _t58;
                v2655 = _t59;
                v2656 = _t60;
                v2657 = _t61;
                v2658 = _t62;
                v2659 = _t63;
                v2660 = _t64;
                v2661 = _t65;
                v2662 = _t66;
                v2663 = _t67;
                v2664 = _t68;
                v2665 = _t69;
                v2666 = _t70;
                v2667 = _t71;
                _t42 = 2652u;
            }
            if (_t42 == 2651u)
            {
                float _t72 = v1671;
                float _t73 = v1667;
                float _t74 = v1675;
                float _t75 = 0.0f;
                float _t76 = 0.0f;
                float _t77 = 0.0f;
                float _t78 = 0.0f;
                uint _t79 = 0u;
                uint _t80 = 0u;
                uint _t81 = 0u;
                float _t82 = v1694;
                float _t83 = 0.0f;
                float _t84 = 0.0f;
                float _t85 = 0.0f;
                float _t86 = 0.0f;
                v2653 = _t72;
                v2654 = _t73;
                v2655 = _t74;
                v2656 = _t75;
                v2657 = _t76;
                v2658 = _t77;
                v2659 = _t78;
                v2660 = _t79;
                v2661 = _t80;
                v2662 = _t81;
                v2663 = _t82;
                v2664 = _t83;
                v2665 = _t84;
                v2666 = _t85;
                v2667 = _t86;
                _t42 = 2652u;
            }
            if (_t42 == 2652u)
            {
                uint v2671 = (v147 + 1756u);
                float4 v2672 = float4(asfloat(h_ByteAddressBuffer(v137).Load(v2671)), 0.0f, 0.0f, 0.0f);
                float v2673 = v2672.x;
                float v2674 = WaveReadLaneFirst(v2673);
                bool v2675 = (v2674 > v1300);
                if (v2675) {
                    _t42 = 2677u;
                } else {
                    _t42 = 2676u;
                }
            }
            if (_t42 == 2676u)
            {
                float _t87 = v1278;
                float _t88 = v2653;
                float _t89 = v2654;
                float _t90 = v2655;
                uint _t91 = 0u;
                float _t92 = 1.0f;
                uint _t93 = 0u;
                uint _t94 = 0u;
                float _t95 = 0.0f;
                float _t96 = v2664;
                float _t97 = v2665;
                float _t98 = v2666;
                float _t99 = 0.0f;
                float _t100 = 0.0f;
                v2909 = _t87;
                v2910 = _t88;
                v2911 = _t89;
                v2912 = _t90;
                v2913 = _t91;
                v2914 = _t92;
                v2915 = _t93;
                v2916 = _t94;
                v2917 = _t95;
                v2918 = _t96;
                v2919 = _t97;
                v2920 = _t98;
                v2921 = _t99;
                v2922 = _t100;
                _t42 = 2908u;
            }
            if (_t42 == 2677u)
            {
                uint v2678 = (v31 + 1968u);
                uint v2679 = min(v2678, 2147483584u);
                float4 v2680 = asfloat(h_ByteAddressBuffer(v32).Load4(v2679));
                float v2681 = v2680.w;
                float v2682 = WaveReadLaneFirst(v2681);
                uint v2683 = (v31 + 2624u);
                uint v2684 = min(v2683, 2147483584u);
                float4 v2685 = asfloat(h_ByteAddressBuffer(v32).Load4(v2684));
                float v2686 = v2685.x;
                float v2687 = WaveReadLaneFirst(v2686);
                float v2688 = v2685.y;
                float v2689 = WaveReadLaneFirst(v2688);
                float v2690 = mad(v1297, v2687, v2689);
                float v2691 = saturate(v2690);
                v2696 = (v2682 * v2691);
                bool v2697 = (0.0f < v2696);
                if (v2697) {
                    _t42 = 2699u;
                } else {
                    _t42 = 2698u;
                }
            }
            if (_t42 == 2698u)
            {
                float _t101 = 0.0f;
                float _t102 = 0.0f;
                v2745 = _t101;
                v2746 = _t102;
                _t42 = 2744u;
            }
            if (_t42 == 2699u)
            {
                uint v2700 = (v31 + 2032u);
                uint v2701 = min(v2700, 2147483584u);
                float4 v2702 = asfloat(h_ByteAddressBuffer(v32).Load4(v2701));
                float v2703 = v2702.x;
                float v2704 = WaveReadLaneFirst(v2703);
                float v2705 = v2702.y;
                float v2706 = WaveReadLaneFirst(v2705);
                float v2707 = v2702.z;
                float v2708 = WaveReadLaneFirst(v2707);
                uint v2709 = (v31 + 2640u);
                uint v2710 = min(v2709, 2147483584u);
                float4 v2711 = asfloat(h_ByteAddressBuffer(v32).Load4(v2710));
                float v2712 = v2711.z;
                float v2713 = WaveReadLaneFirst(v2712);
                float v2714 = mad(v2713, v1299, v2704);
                float v2715 = mad(v2713, v1298, v2706);
                float v2716 = mad(v2713, v1300, v2708);
                float v2723 = WaveReadLaneFirst(asfloat(h_t252_23));
                uint v2724 = asuint(v2723);
                uint v2725 = min(v2724, NULL_SLOT);
                float4 v2730 = h_Texture3D_float4(v2725).SampleLevel(s3, float3(v2714, v2715, v2716), 0.0f);
                float v2731 = v2730.x;
                float v2732 = v2730.y;
                float v2733 = (-0.5f + v2731);
                float v2734 = (-0.5f + v2732);
                float v2739 = (v2733 * v2696);
                float v2743 = (v2734 * v2696);
                float _t103 = v2739;
                float _t104 = v2743;
                v2745 = _t103;
                v2746 = _t104;
                _t42 = 2744u;
            }
            if (_t42 == 2744u)
            {
                float v2747 = (v2745 + v1299);
                float v2748 = (v2746 + v1298);
                float v2749 = (v2745 + v1300);
                uint v2750 = (v31 + 528u);
                uint v2751 = min(v2750, 2147483584u);
                float4 v2752 = asfloat(h_ByteAddressBuffer(v32).Load4(v2751));
                float v2753 = v2752.x;
                float v2754 = WaveReadLaneFirst(v2753);
                float v2755 = v2752.y;
                float v2756 = WaveReadLaneFirst(v2755);
                uint v2757 = (v31 + 544u);
                uint v2758 = min(v2757, 2147483584u);
                float4 v2759 = asfloat(h_ByteAddressBuffer(v32).Load4(v2758));
                float v2760 = v2759.x;
                float v2761 = WaveReadLaneFirst(v2760);
                float v2762 = v2759.y;
                float v2763 = WaveReadLaneFirst(v2762);
                uint v2764 = (v31 + 2672u);
                uint v2765 = min(v2764, 2147483584u);
                float4 v2766 = asfloat(h_ByteAddressBuffer(v32).Load4(v2765));
                float v2767 = v2766.w;
                float v2768 = WaveReadLaneFirst(v2767);
                uint v2769 = (v31 + 2864u);
                uint v2770 = min(v2769, 2147483584u);
                float4 v2771 = asfloat(h_ByteAddressBuffer(v32).Load4(v2770));
                float v2772 = v2771.x;
                float v2773 = WaveReadLaneFirst(v2772);
                uint v2777 = (v81 + 56u);
                float4 v2778 = float4(asfloat(h_ByteAddressBuffer(v69).Load(v2777)), 0.0f, 0.0f, 0.0f);
                float v2779 = v2778.x;
                float v2780 = WaveReadLaneFirst(v2779);
                float v2781 = (1.0f - v2763);
                float v2782 = mad(v2754, v2747, v2761);
                float v2783 = (1.00000001e-07f + v2768);
                float v2784 = (asfloat(0x80000000u) - v2756);
                float v2785 = mad(v2748, v2784, v2781);
                float v2786 = (1.0f / v2783);
                float v2793 = WaveReadLaneFirst(asfloat(h_t252_24));
                uint v2794 = asuint(v2793);
                uint v2795 = min(v2794, NULL_SLOT);
                float4 v2800 = h_Texture2D_float4(v2795).SampleLevel(s5, float2(v2782, v2785), 0.0f);
                float v2801 = v2800.x;
                float v2802 = v2800.y;
                float v2803 = v2800.z;
                bool v2804 = (0.0f < v2802);
                bool v2805 = (v2749 < v2802);
                float v2806 = (v2802 - v2773);
                float v2807 = (v2801 - v2749);
                bool v2808 = (v1300 < v2806);
                float v2809 = (v2807 * v2786);
                bool v2810 = (v2807 == 0.0f);
                bool v2811 = (v2786 == 0.0f);
                bool v2812 = (v2810 || v2811);
                float v2813 = (v2812 ? 0.0f : v2809);
                float v2814 = saturate(v2813);
                bool v2815 = (v2805 && v2804);
                float v2816 = (v2815 ? 1.0f : 0.0f);
                v2817 = (v2808 ? 0.0f : 1.0f);
                bool v2818 = (v2780 < v1285);
                v2823 = (v2814 * v2803);
                v2824 = (v2818 ? v2816 : v1278);
                bool v2825 = (0.0f < v2823);
                if (v2825) {
                    _t42 = 2827u;
                } else {
                    _t42 = 2826u;
                }
            }
            if (_t42 == 2826u)
            {
                float _t105 = v2824;
                float _t106 = v2653;
                float _t107 = v2654;
                float _t108 = v2655;
                uint _t109 = 0u;
                float _t110 = v2817;
                uint _t111 = 0u;
                uint _t112 = 0u;
                float _t113 = 0.0f;
                float _t114 = v2664;
                float _t115 = v2665;
                float _t116 = v2666;
                float _t117 = 0.0f;
                float _t118 = 0.0f;
                v2909 = _t105;
                v2910 = _t106;
                v2911 = _t107;
                v2912 = _t108;
                v2913 = _t109;
                v2914 = _t110;
                v2915 = _t111;
                v2916 = _t112;
                v2917 = _t113;
                v2918 = _t114;
                v2919 = _t115;
                v2920 = _t116;
                v2921 = _t117;
                v2922 = _t118;
                _t42 = 2908u;
            }
            if (_t42 == 2827u)
            {
                uint v2828 = (v31 + 624u);
                uint v2829 = min(v2828, 2147483584u);
                float4 v2830 = asfloat(h_ByteAddressBuffer(v32).Load4(v2829));
                float v2831 = v2830.x;
                float v2832 = WaveReadLaneFirst(v2831);
                float v2833 = v2830.y;
                float v2834 = WaveReadLaneFirst(v2833);
                float v2835 = v2830.z;
                float v2836 = WaveReadLaneFirst(v2835);
                uint v2837 = (v31 + 720u);
                uint v2838 = min(v2837, 2147483584u);
                float4 v2839 = asfloat(h_ByteAddressBuffer(v32).Load4(v2838));
                float v2840 = v2839.x;
                float v2841 = WaveReadLaneFirst(v2840);
                float v2842 = v2839.y;
                float v2843 = WaveReadLaneFirst(v2842);
                uint v2844 = (v31 + 816u);
                uint v2845 = min(v2844, 2147483584u);
                float4 v2846 = asfloat(h_ByteAddressBuffer(v32).Load4(v2845));
                float v2847 = v2846.x;
                float v2848 = WaveReadLaneFirst(v2847);
                float v2849 = v2846.y;
                float v2850 = WaveReadLaneFirst(v2849);
                float v2851 = v2846.z;
                float v2852 = WaveReadLaneFirst(v2851);
                uint v2853 = (v31 + 912u);
                uint v2854 = min(v2853, 2147483584u);
                float4 v2855 = asfloat(h_ByteAddressBuffer(v32).Load4(v2854));
                float v2856 = v2855.x;
                float v2857 = WaveReadLaneFirst(v2856);
                float v2858 = v2855.y;
                float v2859 = WaveReadLaneFirst(v2858);
                float v2860 = v2855.z;
                float v2861 = WaveReadLaneFirst(v2860);
                float v2866 = (v2848 * v2823);
                uint v2867 = asuint(v2866);
                float v2871 = (v2850 * v2823);
                uint v2872 = asuint(v2871);
                float v2876 = (v2852 * v2823);
                uint v2877 = asuint(v2876);
                float v2878 = mad(v2857, v2823, v2654);
                float v2879 = mad(v2859, v2823, v2653);
                float v2880 = mad(v2861, v2823, v2655);
                float v2887 = max(v2866, v2871);
                float v2895 = max(v2887, v2876);
                float v2896 = mad(v2832, v2895, v2665);
                float v2897 = mad(v2834, v2895, v2666);
                float v2898 = mad(v2836, v2895, v2664);
                float v2903 = (v2841 * v2895);
                float v2907 = (v2843 * v2895);
                float _t119 = v2824;
                float _t120 = v2879;
                float _t121 = v2878;
                float _t122 = v2880;
                uint _t123 = v2877;
                float _t124 = v2817;
                uint _t125 = v2872;
                uint _t126 = v2867;
                float _t127 = v2895;
                float _t128 = v2898;
                float _t129 = v2896;
                float _t130 = v2897;
                float _t131 = v2907;
                float _t132 = v2903;
                v2909 = _t119;
                v2910 = _t120;
                v2911 = _t121;
                v2912 = _t122;
                v2913 = _t123;
                v2914 = _t124;
                v2915 = _t125;
                v2916 = _t126;
                v2917 = _t127;
                v2918 = _t128;
                v2919 = _t129;
                v2920 = _t130;
                v2921 = _t131;
                v2922 = _t132;
                _t42 = 2908u;
            }
            if (_t42 == 2908u)
            {
                v2923 = (v2917 + v2663);
                float v2924 = (v1297 - v1082);
                v2925 = (v519 + v1298);
                v2926 = (v517 + v1299);
                float v2927 = (v2924 * v1239);
                bool v2928 = (v2924 == 0.0f);
                bool v2929 = (v1239 == 0.0f);
                bool v2930 = (v2928 || v2929);
                float v2931 = (v2930 ? 0.0f : v2927);
                v2932 = saturate(v2931);
                v2933 = (v521 + v1300);
                v2934 = mad(v1625, v2917, v1707);
                uint v2935 = (v31 + 496u);
                uint v2936 = min(v2935, 2147483584u);
                float4 v2937 = asfloat(h_ByteAddressBuffer(v32).Load4(v2936));
                float v2938 = v2937.x;
                v2939 = WaveReadLaneFirst(v2938);
                float v2940 = v2937.y;
                v2941 = WaveReadLaneFirst(v2940);
                float v2942 = v2937.z;
                float v2943 = WaveReadLaneFirst(v2942);
                v2944 = asuint(v2943);
                float v2945 = v2937.w;
                v2946 = WaveReadLaneFirst(v2945);
                uint v2947 = (v31 + 512u);
                uint v2948 = min(v2947, 2147483584u);
                float4 v2949 = asfloat(h_ByteAddressBuffer(v32).Load4(v2948));
                float v2950 = v2949.x;
                v2951 = WaveReadLaneFirst(v2950);
                float v2952 = v2949.y;
                v2953 = WaveReadLaneFirst(v2952);
                float v2954 = v2949.z;
                v2955 = WaveReadLaneFirst(v2954);
                float v2956 = v2949.w;
                float v2957 = WaveReadLaneFirst(v2956);
                v2962 = (v2957 * v2917);
                bool v2963 = (1.00000012f > v2932);
                if (v2963) {
                    _t42 = 2965u;
                } else {
                    _t42 = 2964u;
                }
            }
            if (_t42 == 2964u)
            {
                float _t133 = v2910;
                float _t134 = v2911;
                float _t135 = v2912;
                float _t136 = v1662;
                float _t137 = v1657;
                float _t138 = v1652;
                uint _t139 = v2660;
                uint _t140 = v2661;
                uint _t141 = v2662;
                uint _t142 = v2913;
                uint _t143 = v2915;
                uint _t144 = v2916;
                float _t145 = v2934;
                float _t146 = v2918;
                float _t147 = v2919;
                float _t148 = v2920;
                float _t149 = v2921;
                float _t150 = v2922;
                float _t151 = v2962;
                float _t152 = 0.0f;
                float _t153 = v2923;
                float _t154 = v2923;
                v3861 = _t133;
                v3862 = _t134;
                v3863 = _t135;
                v3864 = _t136;
                v3865 = _t137;
                v3866 = _t138;
                v3867 = _t139;
                v3868 = _t140;
                v3869 = _t141;
                v3870 = _t142;
                v3871 = _t143;
                v3872 = _t144;
                v3873 = _t145;
                v3874 = _t146;
                v3875 = _t147;
                v3876 = _t148;
                v3877 = _t149;
                v3878 = _t150;
                v3879 = _t151;
                v3880 = _t152;
                v3881 = _t153;
                v3882 = _t154;
                _t42 = 3860u;
            }
            if (_t42 == 2965u)
            {
                float v2968 = (32.0f * v2932);
                uint v2969 = uint(v2968);
                uint v2970 = (v2969 << 1u);
                uint v2971 = (v2969 << 2u);
                v2972 = (v2971 + v2970);
                uint v2973 = (5u + v2972);
                float v2980 = WaveReadLaneFirst(asfloat(h_t252_9));
                uint v2981 = asuint(v2980);
                v2982 = min(v2981, NULL_SLOT);
                uint4 v2985 = h_Texture3D_uint4(v2982).Load(int4(int(v857), int(v858), int(v2973), int(0u)));
                uint v2986 = v2985.x;
                v2987 = WaveActiveBitOr(v2986);
                bool v2988 = (v2987 == 0u);
                if (v2988) {
                    _t42 = 3859u;
                } else {
                    _t42 = 2989u;
                }
            }
            if (_t42 == 2989u)
            {
                uint v2990 = firstbithigh(v2987);
                v2991 = firstbitlow(v2987);
                v2992 = (31u - v2990);
                bool v2993 = (v2991 > v2992);
                if (v2993) {
                    _t42 = 3858u;
                } else {
                    _t42 = 2994u;
                }
            }
            if (_t42 == 2994u)
            {
                uint _t155 = 0u;
                float _t156 = v2910;
                float _t157 = v2911;
                float _t158 = v2912;
                float _t159 = v1662;
                float _t160 = v1657;
                float _t161 = v1652;
                uint _t162 = v2660;
                uint _t163 = v2661;
                uint _t164 = v2662;
                uint _t165 = v2913;
                uint _t166 = v2915;
                uint _t167 = v2916;
                float _t168 = v2934;
                float _t169 = v2918;
                float _t170 = v2919;
                float _t171 = v2920;
                float _t172 = v2921;
                float _t173 = v2922;
                float _t174 = v2962;
                float _t175 = 0.0f;
                float _t176 = v2923;
                float _t177 = v2923;
                uint _t178 = v2991;
                v2996 = _t155;
                v2997 = _t156;
                v2998 = _t157;
                v2999 = _t158;
                v3000 = _t159;
                v3001 = _t160;
                v3002 = _t161;
                v3003 = _t162;
                v3004 = _t163;
                v3005 = _t164;
                v3006 = _t165;
                v3007 = _t166;
                v3008 = _t167;
                v3009 = _t168;
                v3010 = _t169;
                v3011 = _t170;
                v3012 = _t171;
                v3013 = _t172;
                v3014 = _t173;
                v3015 = _t174;
                v3016 = _t175;
                v3017 = _t176;
                v3018 = _t177;
                v3019 = _t178;
                _t42 = 2995u;
            }
            if (_t42 == 2995u)
            {
                uint _t179 = 0u;
                for (;;)
                {
                    v3020 = WaveReadLaneFirst(v3019);
                    uint v3021 = (v3020 + v2972);
                    uint4 v3022 = h_Texture3D_uint4(v2982).Load(int4(int(v857), int(v858), int(v3021), int(0u)));
                    uint v3023 = v3022.x;
                    v3024 = WaveActiveBitOr(v3023);
                    bool v3025 = (v3024 == 0u);
                    if (v3025) {
                        _t179 = 3828u;
                    } else {
                        _t179 = 3026u;
                    }
                    if (_t179 == 3026u)
                    {
                        uint _t180 = 0u;
                        float _t181 = v2997;
                        float _t182 = v2998;
                        float _t183 = v2999;
                        float _t184 = v3000;
                        float _t185 = v3001;
                        float _t186 = v3002;
                        uint _t187 = v3003;
                        uint _t188 = v3004;
                        uint _t189 = v3005;
                        uint _t190 = v3006;
                        uint _t191 = v3007;
                        uint _t192 = v3008;
                        float _t193 = v3009;
                        float _t194 = v3010;
                        float _t195 = v3011;
                        float _t196 = v3012;
                        float _t197 = v3013;
                        float _t198 = v3014;
                        float _t199 = v3015;
                        float _t200 = v3016;
                        float _t201 = v3017;
                        float _t202 = v3018;
                        uint _t203 = v3024;
                        v3028 = _t180;
                        v3029 = _t181;
                        v3030 = _t182;
                        v3031 = _t183;
                        v3032 = _t184;
                        v3033 = _t185;
                        v3034 = _t186;
                        v3035 = _t187;
                        v3036 = _t188;
                        v3037 = _t189;
                        v3038 = _t190;
                        v3039 = _t191;
                        v3040 = _t192;
                        v3041 = _t193;
                        v3042 = _t194;
                        v3043 = _t195;
                        v3044 = _t196;
                        v3045 = _t197;
                        v3046 = _t198;
                        v3047 = _t199;
                        v3048 = _t200;
                        v3049 = _t201;
                        v3050 = _t202;
                        v3051 = _t203;
                        _t179 = 3027u;
                    }
                    if (_t179 == 3027u)
                    {
                        uint _t204 = 0u;
                        for (;;)
                        {
                            v3052 = WaveReadLaneFirst(v3051);
                            uint v3053 = (v3020 << 5u);
                            uint v3054 = firstbitlow(v3052);
                            uint v3055 = (v3054 + v3053);
                            uint v3056 = (v3054 & 31u);
                            uint v3057 = (v3055 << 1u);
                            v3058 = (v3055 * 9u);
                            uint v3059 = (v3057 | 1u);
                            uint v3060 = (v3058 + 2u);
                            uint v3061 = (v3058 + 7u);
                            uint v3062 = (v3060 << 4u);
                            uint v3063 = (v3061 << 4u);
                            v3064 = (1u << v3056);
                            float v3071 = WaveReadLaneFirst(asfloat(h_t252_6));
                            uint v3072 = asuint(v3071);
                            uint v3073 = min(v3072, NULL_SLOT);
                            uint v3076 = min(v3057, 134217727u);
                            float4 v3077 = h_Buffer_float4(v3073).Load(int(v3076));
                            float v3078 = v3077.x;
                            v3079 = WaveReadLaneFirst(v3078);
                            float v3080 = v3077.y;
                            v3081 = WaveReadLaneFirst(v3080);
                            float v3082 = v3077.z;
                            v3083 = WaveReadLaneFirst(v3082);
                            uint v3084 = min(v3059, 134217727u);
                            float4 v3085 = h_Buffer_float4(v3073).Load(int(v3084));
                            float v3086 = v3085.x;
                            v3087 = WaveReadLaneFirst(v3086);
                            float v3088 = v3085.y;
                            v3089 = WaveReadLaneFirst(v3088);
                            float v3090 = v3085.z;
                            v3091 = WaveReadLaneFirst(v3090);
                            uint v3092 = (v3062 & 4294967292u);
                            uint v3093 = (v814 + v3092);
                            uint v3094 = min(v3093, 2147483584u);
                            float4 v3095 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3094)), 0.0f, 0.0f, 0.0f);
                            float v3096 = v3095.x;
                            float v3097 = WaveReadLaneFirst(v3096);
                            uint v3098 = (v3062 + 4u);
                            uint v3099 = (v3098 & 4294967292u);
                            uint v3100 = (v814 + v3099);
                            uint v3101 = min(v3100, 2147483584u);
                            float4 v3102 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3101)), 0.0f, 0.0f, 0.0f);
                            float v3103 = v3102.x;
                            float v3104 = WaveReadLaneFirst(v3103);
                            uint v3105 = (v3062 + 8u);
                            uint v3106 = (v3105 & 4294967292u);
                            uint v3107 = (v814 + v3106);
                            uint v3108 = min(v3107, 2147483584u);
                            float4 v3109 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3108)), 0.0f, 0.0f, 0.0f);
                            float v3110 = v3109.x;
                            float v3111 = WaveReadLaneFirst(v3110);
                            uint v3112 = (v3062 + 12u);
                            uint v3113 = (v3112 & 4294967292u);
                            uint v3114 = (v814 + v3113);
                            uint v3115 = min(v3114, 2147483584u);
                            float4 v3116 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3115)), 0.0f, 0.0f, 0.0f);
                            float v3117 = v3116.x;
                            float v3118 = WaveReadLaneFirst(v3117);
                            v3119 = asuint(v3118);
                            uint v3120 = (v3062 + 16u);
                            uint v3121 = (v3120 & 4294967292u);
                            uint v3122 = (v814 + v3121);
                            uint v3123 = min(v3122, 2147483584u);
                            float4 v3124 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3123)), 0.0f, 0.0f, 0.0f);
                            float v3125 = v3124.x;
                            float v3126 = WaveReadLaneFirst(v3125);
                            v3127 = asuint(v3126);
                            uint v3128 = (v3062 + 20u);
                            uint v3129 = (v3128 & 4294967292u);
                            uint v3130 = (v814 + v3129);
                            uint v3131 = min(v3130, 2147483584u);
                            float4 v3132 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3131)), 0.0f, 0.0f, 0.0f);
                            float v3133 = v3132.x;
                            float v3134 = WaveReadLaneFirst(v3133);
                            v3135 = asuint(v3134);
                            uint v3136 = (v3062 + 24u);
                            uint v3137 = (v3136 & 4294967292u);
                            uint v3138 = (v814 + v3137);
                            uint v3139 = min(v3138, 2147483584u);
                            float4 v3140 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3139)), 0.0f, 0.0f, 0.0f);
                            float v3141 = v3140.x;
                            float v3142 = WaveReadLaneFirst(v3141);
                            v3143 = asuint(v3142);
                            uint v3144 = (v3062 + 28u);
                            uint v3145 = (v3144 & 4294967292u);
                            uint v3146 = (v814 + v3145);
                            uint v3147 = min(v3146, 2147483584u);
                            float4 v3148 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3147)), 0.0f, 0.0f, 0.0f);
                            float v3149 = v3148.x;
                            float v3150 = WaveReadLaneFirst(v3149);
                            v3151 = asuint(v3150);
                            uint v3152 = (v3063 & 4294967292u);
                            uint v3153 = (v814 + v3152);
                            uint v3154 = min(v3153, 2147483584u);
                            float4 v3155 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3154)), 0.0f, 0.0f, 0.0f);
                            float v3156 = v3155.x;
                            float v3157 = WaveReadLaneFirst(v3156);
                            uint v3158 = (v3063 + 4u);
                            uint v3159 = (v3158 & 4294967292u);
                            uint v3160 = (v814 + v3159);
                            uint v3161 = min(v3160, 2147483584u);
                            float4 v3162 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3161)), 0.0f, 0.0f, 0.0f);
                            float v3163 = v3162.x;
                            float v3164 = WaveReadLaneFirst(v3163);
                            uint v3165 = (v3063 + 8u);
                            uint v3166 = (v3165 & 4294967292u);
                            uint v3167 = (v814 + v3166);
                            uint v3168 = min(v3167, 2147483584u);
                            float4 v3169 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3168)), 0.0f, 0.0f, 0.0f);
                            float v3170 = v3169.x;
                            float v3171 = WaveReadLaneFirst(v3170);
                            uint v3172 = (v3063 + 12u);
                            uint v3173 = (v3172 & 4294967292u);
                            uint v3174 = (v814 + v3173);
                            uint v3175 = min(v3174, 2147483584u);
                            float4 v3176 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3175)), 0.0f, 0.0f, 0.0f);
                            float v3177 = v3176.x;
                            v3178 = WaveReadLaneFirst(v3177);
                            uint v3179 = (v3063 + 16u);
                            uint v3180 = (v3179 & 4294967292u);
                            uint v3181 = (v814 + v3180);
                            uint v3182 = min(v3181, 2147483584u);
                            float4 v3183 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3182)), 0.0f, 0.0f, 0.0f);
                            float v3184 = v3183.x;
                            float v3185 = WaveReadLaneFirst(v3184);
                            uint v3186 = (v3063 + 20u);
                            uint v3187 = (v3186 & 4294967292u);
                            uint v3188 = (v814 + v3187);
                            uint v3189 = min(v3188, 2147483584u);
                            float4 v3190 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3189)), 0.0f, 0.0f, 0.0f);
                            float v3191 = v3190.x;
                            float v3192 = WaveReadLaneFirst(v3191);
                            uint v3193 = (v3063 + 24u);
                            uint v3194 = (v3193 & 4294967292u);
                            uint v3195 = (v814 + v3194);
                            uint v3196 = min(v3195, 2147483584u);
                            float4 v3197 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3196)), 0.0f, 0.0f, 0.0f);
                            float v3198 = v3197.x;
                            float v3199 = WaveReadLaneFirst(v3198);
                            uint v3200 = (v3063 + 28u);
                            uint v3201 = (v3200 & 4294967292u);
                            uint v3202 = (v814 + v3201);
                            uint v3203 = min(v3202, 2147483584u);
                            float4 v3204 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3203)), 0.0f, 0.0f, 0.0f);
                            float v3205 = v3204.x;
                            v3206 = WaveReadLaneFirst(v3205);
                            uint v3207 = (v3063 + 32u);
                            uint v3208 = (v3207 & 4294967292u);
                            uint v3209 = (v814 + v3208);
                            uint v3210 = min(v3209, 2147483584u);
                            float4 v3211 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3210)), 0.0f, 0.0f, 0.0f);
                            float v3212 = v3211.x;
                            float v3213 = WaveReadLaneFirst(v3212);
                            uint v3214 = (v3063 + 36u);
                            uint v3215 = (v3214 & 4294967292u);
                            uint v3216 = (v814 + v3215);
                            uint v3217 = min(v3216, 2147483584u);
                            float4 v3218 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3217)), 0.0f, 0.0f, 0.0f);
                            float v3219 = v3218.x;
                            float v3220 = WaveReadLaneFirst(v3219);
                            uint v3221 = (v3063 + 40u);
                            uint v3222 = (v3221 & 4294967292u);
                            uint v3223 = (v814 + v3222);
                            uint v3224 = min(v3223, 2147483584u);
                            float4 v3225 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3224)), 0.0f, 0.0f, 0.0f);
                            float v3226 = v3225.x;
                            float v3227 = WaveReadLaneFirst(v3226);
                            uint v3228 = (v3063 + 44u);
                            uint v3229 = (v3228 & 4294967292u);
                            uint v3230 = (v814 + v3229);
                            uint v3231 = min(v3230, 2147483584u);
                            float4 v3232 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3231)), 0.0f, 0.0f, 0.0f);
                            float v3233 = v3232.x;
                            v3234 = WaveReadLaneFirst(v3233);
                            uint v3235 = (v3063 + 48u);
                            uint v3236 = (v3235 & 4294967292u);
                            uint v3237 = (v814 + v3236);
                            uint v3238 = min(v3237, 2147483584u);
                            float4 v3239 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3238)), 0.0f, 0.0f, 0.0f);
                            float v3240 = v3239.x;
                            float v3241 = WaveReadLaneFirst(v3240);
                            uint v3242 = (v3063 + 52u);
                            uint v3243 = (v3242 & 4294967292u);
                            uint v3244 = (v814 + v3243);
                            uint v3245 = min(v3244, 2147483584u);
                            float4 v3246 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3245)), 0.0f, 0.0f, 0.0f);
                            float v3247 = v3246.x;
                            float v3248 = WaveReadLaneFirst(v3247);
                            uint v3249 = (v3063 + 56u);
                            uint v3250 = (v3249 & 4294967292u);
                            uint v3251 = (v814 + v3250);
                            uint v3252 = min(v3251, 2147483584u);
                            float4 v3253 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3252)), 0.0f, 0.0f, 0.0f);
                            float v3254 = v3253.x;
                            float v3255 = WaveReadLaneFirst(v3254);
                            uint v3256 = (v3063 + 60u);
                            uint v3257 = (v3256 & 4294967292u);
                            uint v3258 = (v814 + v3257);
                            uint v3259 = min(v3258, 2147483584u);
                            float4 v3260 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3259)), 0.0f, 0.0f, 0.0f);
                            float v3261 = v3260.x;
                            float v3262 = WaveReadLaneFirst(v3261);
                            float v3263 = (v2926 - v3097);
                            float v3264 = (v2925 - v3104);
                            float v3265 = (v2933 - v3111);
                            bool v3266 = (v3255 < 0.0f);
                            bool v3267 = (v3255 > 0.0f);
                            bool v3268 = (v3266 || v3267);
                            float v3269 = (v3171 * v3263);
                            bool v3270 = (v3171 == 0.0f);
                            bool v3271 = (v3263 == 0.0f);
                            bool v3272 = (v3270 || v3271);
                            float v3273 = (v3272 ? 0.0f : v3269);
                            float v3274 = (v3164 * v3263);
                            bool v3275 = (v3164 == 0.0f);
                            bool v3276 = (v3275 || v3271);
                            float v3277 = (v3276 ? 0.0f : v3274);
                            float v3278 = (v3157 * v3263);
                            bool v3279 = (v3157 == 0.0f);
                            bool v3280 = (v3279 || v3271);
                            float v3281 = (v3280 ? 0.0f : v3278);
                            uint v3282 = ((v3151 >> 2u) & 1u);
                            float v3283 = mad(v3199, v3264, v3273);
                            float v3284 = mad(v3192, v3264, v3277);
                            float v3285 = mad(v3185, v3264, v3281);
                            bool v3286 = (v3282 != 1u);
                            float v3287 = (v3268 ? v3255 : 9.99999975e-05f);
                            float v3288 = (v3287 + v3287);
                            float v3289 = mad(v3227, v3265, v3283);
                            float v3290 = mad(v3220, v3265, v3284);
                            float v3291 = mad(v3213, v3265, v3285);
                            float v3292 = (1.0f / v3288);
                            float v3293 = mad(v3248, v3289, 1.0f);
                            float v3294 = (4.0f * v3290);
                            bool v3295 = (v3290 == 0.0f);
                            float v3296 = (v3295 ? 0.0f : v3294);
                            float v3297 = (asfloat(0x80000000u) - v3255);
                            float v3298 = mad(v3297, v3290, v3293);
                            float v3299 = (v3298 * v3298);
                            float v3300 = mad(v3287, v3296, v3299);
                            float v3301 = sqrt(v3300);
                            float v3302 = (v3301 - v3298);
                            float v3303 = (v3302 * v3292);
                            bool v3304 = (v3302 == 0.0f);
                            bool v3305 = (v3292 == 0.0f);
                            bool v3306 = (v3304 || v3305);
                            v3307 = (v3306 ? 0.0f : v3303);
                            v3308 = asuint(v3307);
                            float v3309 = mad(v3307, v3255, 1.0f);
                            float v3310 = mad(v3307, v3262, 1.0f);
                            float v3311 = (1.0f / v3309);
                            float v3312 = (v3289 * v3311);
                            bool v3313 = (v3289 == 0.0f);
                            bool v3314 = (v3311 == 0.0f);
                            bool v3315 = (v3313 || v3314);
                            v3316 = (v3315 ? 0.0f : v3312);
                            v3317 = asuint(v3316);
                            float v3318 = mad(v3241, v3316, v3310);
                            float v3319 = (1.0f / v3318);
                            float v3320 = (v3291 * v3319);
                            bool v3321 = (v3291 == 0.0f);
                            bool v3322 = (v3319 == 0.0f);
                            bool v3323 = (v3321 || v3322);
                            v3324 = (v3323 ? 0.0f : v3320);
                            v3325 = asuint(v3324);
                            if (v3286) {
                                _t204 = 3330u;
                            } else {
                                _t204 = 3326u;
                            }
                            if (_t204 == 3326u)
                            {
                                uint v3327 = (2147483647u & v3325);
                                uint v3328 = (2147483647u & v3308);
                                uint v3329 = (2147483647u & v3317);
                                uint _t205 = v3329;
                                uint _t206 = v3328;
                                uint _t207 = v3327;
                                v3337 = _t205;
                                v3338 = _t206;
                                v3339 = _t207;
                                _t204 = 3336u;
                            }
                            if (_t204 == 3330u)
                            {
                                float v3331 = (v3307 * v3307);
                                float v3332 = mad(v3316, v3316, v3331);
                                float v3333 = mad(v3324, v3324, v3332);
                                float v3334 = sqrt(v3333);
                                uint v3335 = asuint(v3334);
                                uint _t208 = v3335;
                                uint _t209 = v3335;
                                uint _t210 = v3335;
                                v3337 = _t208;
                                v3338 = _t209;
                                v3339 = _t210;
                                _t204 = 3336u;
                            }
                            if (_t204 == 3336u)
                            {
                                v3340 = (v3064 ^ v3052);
                                float v3341 = asfloat(v3339);
                                float v3342 = (asfloat(0x80000000u) - v3341);
                                float v3343 = mad(v3178, v3342, v3178);
                                float v3344 = saturate(v3343);
                                float v3345 = asfloat(v3338);
                                float v3346 = (asfloat(0x80000000u) - v3345);
                                float v3347 = mad(v3206, v3346, v3206);
                                float v3348 = saturate(v3347);
                                uint v3349 = (v3119 >> 16u);
                                float v3350 = asfloat(v3337);
                                float v3351 = (asfloat(0x80000000u) - v3350);
                                float v3352 = mad(v3234, v3351, v3234);
                                float v3353 = saturate(v3352);
                                uint16_t v3354 = uint16_t(v3349);
                                float16_t v3355 = asfloat16(v3354);
                                float v3356 = float(v3355);
                                float v3357 = log2(v3344);
                                uint v3358 = (v3058 + 6u);
                                uint16_t v3359 = uint16_t(v3119);
                                float16_t v3360 = asfloat16(v3359);
                                float v3361 = float(v3360);
                                uint v3362 = (v3358 << 4u);
                                uint v3363 = (v3151 >> 16u);
                                float v3364 = log2(v3348);
                                uint v3365 = (v3362 | 12u);
                                uint16_t v3366 = uint16_t(v3363);
                                float16_t v3367 = asfloat16(v3366);
                                float v3368 = float(v3367);
                                uint v3369 = (v3365 & 4294967292u);
                                uint v3370 = (v814 + v3369);
                                uint v3371 = min(v3370, 2147483584u);
                                float4 v3372 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3371)), 0.0f, 0.0f, 0.0f);
                                float v3373 = v3372.x;
                                float v3374 = WaveReadLaneFirst(v3373);
                                uint v3375 = asuint(v3374);
                                uint v3376 = (v3135 >> 16u);
                                float v3377 = log2(v3353);
                                float v3378 = (v3356 * v3357);
                                bool v3379 = (v3356 == 0.0f);
                                bool v3380 = (v3357 == 0.0f);
                                bool v3381 = (v3379 || v3380);
                                float v3382 = (v3381 ? 0.0f : v3378);
                                float v3383 = (v3361 * v3364);
                                bool v3384 = (v3361 == 0.0f);
                                bool v3385 = (v3364 == 0.0f);
                                bool v3386 = (v3384 || v3385);
                                float v3387 = (v3386 ? 0.0f : v3383);
                                float v3388 = exp2(v3382);
                                float v3389 = saturate(v3388);
                                float v3390 = (v3368 * v3377);
                                bool v3391 = (v3368 == 0.0f);
                                bool v3392 = (v3377 == 0.0f);
                                bool v3393 = (v3391 || v3392);
                                float v3394 = (v3393 ? 0.0f : v3390);
                                float v3395 = exp2(v3387);
                                float v3396 = saturate(v3395);
                                uint16_t v3397 = uint16_t(v3135);
                                float16_t v3398 = asfloat16(v3397);
                                v3399 = float(v3398);
                                float v3402 = (0.00392156886f * v3389);
                                float v3403 = exp2(v3394);
                                float v3404 = saturate(v3403);
                                uint16_t v3405 = uint16_t(v3376);
                                float16_t v3406 = asfloat16(v3405);
                                v3407 = float(v3406);
                                uint v3408 = (v3375 & 255u);
                                float v3409 = float(v3408);
                                bool v3410 = (0.0f == v3399);
                                float v3415 = (v3402 * v3396);
                                bool v3416 = (10000.0f <= v3407);
                                float v3421 = (v3415 * v3404);
                                uint v3422 = (v3058 + 4u);
                                v3427 = (v3409 * v3421);
                                v3428 = (v3422 << 4u);
                                bool v3429 = (v3416 || v3410);
                                if (v3429) {
                                    _t204 = 3530u;
                                } else {
                                    _t204 = 3430u;
                                }
                            }
                            if (_t204 == 3430u)
                            {
                                uint v3431 = (v3428 & 4294967292u);
                                uint v3432 = (v814 + v3431);
                                uint v3433 = min(v3432, 2147483584u);
                                float4 v3434 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3433)), 0.0f, 0.0f, 0.0f);
                                float v3435 = v3434.x;
                                float v3436 = WaveReadLaneFirst(v3435);
                                uint v3437 = asuint(v3436);
                                uint v3438 = (v3428 + 4u);
                                uint v3439 = (v3438 & 4294967292u);
                                uint v3440 = (v814 + v3439);
                                uint v3441 = min(v3440, 2147483584u);
                                float4 v3442 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3441)), 0.0f, 0.0f, 0.0f);
                                float v3443 = v3442.x;
                                float v3444 = WaveReadLaneFirst(v3443);
                                uint v3445 = asuint(v3444);
                                uint v3446 = (v3428 + 12u);
                                uint v3447 = (v3446 & 4294967292u);
                                uint v3448 = (v814 + v3447);
                                uint v3449 = min(v3448, 2147483584u);
                                float4 v3450 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3449)), 0.0f, 0.0f, 0.0f);
                                float v3451 = v3450.x;
                                float v3452 = WaveReadLaneFirst(v3451);
                                uint v3453 = asuint(v3452);
                                uint v3454 = (v3445 >> 16u);
                                uint v3455 = (v3453 >> 16u);
                                uint v3456 = (v3437 >> 16u);
                                uint16_t v3457 = uint16_t(v3453);
                                float16_t v3458 = asfloat16(v3457);
                                float v3459 = float(v3458);
                                uint16_t v3460 = uint16_t(v3445);
                                float16_t v3461 = asfloat16(v3460);
                                float v3462 = float(v3461);
                                uint16_t v3463 = uint16_t(v3437);
                                float16_t v3464 = asfloat16(v3463);
                                float v3465 = float(v3464);
                                uint16_t v3466 = uint16_t(v3456);
                                float16_t v3467 = asfloat16(v3466);
                                float v3468 = float(v3467);
                                uint16_t v3469 = uint16_t(v3454);
                                float16_t v3470 = asfloat16(v3469);
                                float v3471 = float(v3470);
                                uint16_t v3472 = uint16_t(v3455);
                                float16_t v3473 = asfloat16(v3472);
                                float v3474 = float(v3473);
                                float v3475 = mad(v3459, v3316, v3462);
                                float v3476 = mad(v3468, v3324, v3465);
                                float v3477 = mad(v3474, v3307, v3471);
                                float v3484 = WaveReadLaneFirst(asfloat(h_t252_5));
                                uint v3485 = asuint(v3484);
                                uint v3486 = min(v3485, NULL_SLOT);
                                float4 v3491 = h_Texture3D_float4(v3486).SampleLevel(s4, float3(v3476, v3477, v3475), 0.0f);
                                float v3492 = v3491.x;
                                float v3493 = (-1.0f + v3427);
                                float v3494 = mad(v3492, v3407, v3399);
                                float v3495 = saturate(v3494);
                                float v3496 = (1.0f / v3495);
                                uint v3497 = asuint(v3496);
                                float v3498 = (v3493 + v3495);
                                uint v3499 = (2147483647u & v3497);
                                uint v3500 = (v3497 >> 23u);
                                uint v3501 = (v3500 & 255u);
                                uint v3502 = (v3497 & 8388607u);
                                uint v3503 = (v3497 >> 31u);
                                bool v3504 = (v3501 == 0u);
                                bool v3505 = (v3501 == 255u);
                                bool v3506 = (v3502 == 0u);
                                uint v3507 = (v3497 & 4194304u);
                                bool v3508 = (v3507 != 0u);
                                uint v3509 = (v3506 ? 6u : 7u);
                                uint v3510 = (v3504 ? v3509 : 8u);
                                uint v3511 = (v3505 ? 9u : v3510);
                                uint v3512 = (11u - v3511);
                                bool v3513 = (v3503 != 0u);
                                uint v3514 = (v3513 ? v3512 : v3511);
                                uint v3515 = (v3508 ? 1u : 0u);
                                bool v3516 = (v3502 != 0u);
                                bool v3517 = (v3516 && v3505);
                                uint v3518 = (v3517 ? v3515 : v3514);
                                uint v3519 = (516u >> v3518);
                                uint v3520 = (v3519 & 1u);
                                bool v3521 = (v3520 != 0u);
                                uint v3522 = (v3521 ? v3499 : v3497);
                                float v3523 = asfloat(v3522);
                                float v3528 = (v3523 * v3498);
                                float v3529 = saturate(v3528);
                                v3532 = v3529;
                                _t204 = 3531u;
                            }
                            if (_t204 == 3530u)
                            {
                                v3532 = v3427;
                                _t204 = 3531u;
                            }
                            if (_t204 == 3531u)
                            {
                                uint v3533 = (v3058 + 5u);
                                uint v3534 = (v3428 + 8u);
                                uint v3535 = (v3533 << 4u);
                                v3540 = (v3079 * v3532);
                                uint v3542 = (v3535 | 12u);
                                v3546 = (v3081 * v3532);
                                v3551 = (v3083 * v3532);
                                v3556 = (v3087 * v3532);
                                v3560 = (v3089 * v3532);
                                v3564 = (v3091 * v3532);
                                float v3571 = max(v3540, v3546);
                                v3579 = max(v3571, v3551);
                                uint16_t v3580 = uint16_t(v3127);
                                float16_t v3581 = asfloat16(v3580);
                                float v3582 = float(v3581);
                                uint v3583 = (v3534 & 4294967292u);
                                uint v3584 = (v814 + v3583);
                                uint v3585 = min(v3584, 2147483584u);
                                float4 v3586 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3585)), 0.0f, 0.0f, 0.0f);
                                float v3587 = v3586.x;
                                float v3588 = WaveReadLaneFirst(v3587);
                                uint v3589 = asuint(v3588);
                                uint v3590 = (v3542 & 4294967292u);
                                uint v3591 = (v814 + v3590);
                                uint v3592 = min(v3591, 2147483584u);
                                float4 v3593 = float4(asfloat(h_ByteAddressBuffer(v815).Load(v3592)), 0.0f, 0.0f, 0.0f);
                                float v3594 = v3593.x;
                                float v3595 = WaveReadLaneFirst(v3594);
                                uint v3596 = asuint(v3595);
                                uint v3597 = (v3143 >> 8u);
                                uint v3598 = (v3597 & 255u);
                                float v3599 = float(v3598);
                                uint v3600 = (v3143 & 255u);
                                float v3601 = float(v3600);
                                uint v3602 = ((v3151 >> 3u) & 31u);
                                uint v3603 = (v3143 >> 16u);
                                uint v3604 = ((v3151 >> 8u) & 31u);
                                uint v3605 = (v3602 & 255u);
                                float v3606 = float(v3605);
                                uint16_t v3607 = uint16_t(v3603);
                                float16_t v3608 = asfloat16(v3607);
                                float v3609 = float(v3608);
                                float v3612 = (0.00392156886f * v3601);
                                uint v3613 = (v3604 & 255u);
                                float v3614 = float(v3613);
                                float v3617 = (0.00392156886f * v3599);
                                v3622 = (v3582 * v3579);
                                v3625 = (0.0322580636f * v3606);
                                v3629 = (v3609 * v3579);
                                v3632 = (0.0322580636f * v3614);
                                v3636 = (v3617 * v3579);
                                v3640 = (v3612 * v3579);
                                uint v3641 = ((v3151 >> 0u) & 3u);
                                uint16_t v3642 = uint16_t(v3589);
                                float16_t v3643 = asfloat16(v3642);
                                float v3644 = float(v3643);
                                uint v3645 = (v3596 >> 16u);
                                uint16_t v3646 = uint16_t(v3596);
                                float16_t v3647 = asfloat16(v3646);
                                float v3648 = float(v3647);
                                uint16_t v3649 = uint16_t(v3645);
                                float16_t v3650 = asfloat16(v3649);
                                float v3651 = float(v3650);
                                bool v3652 = (v3641 == 0u);
                                v3656 = (v3648 * v3579);
                                v3660 = (v3651 * v3579);
                                v3664 = (v3644 * v3579);
                                if (v3652) {
                                    _t204 = 3776u;
                                } else {
                                    _t204 = 3665u;
                                }
                            }
                            if (_t204 == 3665u)
                            {
                                float v3666 = (1.0f - v3427);
                                float v3667 = asfloat(v3040);
                                float v3668 = (v3540 - v3667);
                                float v3669 = asfloat(v3039);
                                float v3670 = (v3546 - v3669);
                                float v3671 = asfloat(v3038);
                                float v3672 = (v3551 - v3671);
                                float v3673 = (v3556 - v3030);
                                float v3674 = (v3560 - v3029);
                                float v3675 = (v3564 - v3031);
                                float v3676 = (v3622 - v3050);
                                float v3677 = (v3629 - v3041);
                                float v3678 = (v3636 - v3044);
                                float v3679 = (v3640 - v3043);
                                float v3680 = (v3660 - v3046);
                                float v3681 = (v3656 - v3045);
                                float v3682 = (v3664 - v3047);
                                float v3683 = (v3579 - v3049);
                                float v3688 = (v3668 * v3427);
                                float v3692 = (v3670 * v3427);
                                float v3696 = (v3672 * v3427);
                                float v3697 = asfloat(v3037);
                                float v3702 = (v3666 * v3697);
                                uint v3703 = asuint(v3702);
                                float v3704 = asfloat(v3036);
                                float v3708 = (v3666 * v3704);
                                uint v3709 = asuint(v3708);
                                float v3710 = asfloat(v3035);
                                float v3714 = (v3666 * v3710);
                                uint v3715 = asuint(v3714);
                                float v3719 = (v3666 * v3034);
                                float v3723 = (v3666 * v3033);
                                float v3727 = (v3666 * v3032);
                                float v3731 = (v3666 * v3042);
                                float v3735 = (v3673 * v3427);
                                float v3739 = (v3674 * v3427);
                                float v3743 = (v3675 * v3427);
                                float v3747 = (v3676 * v3427);
                                float v3751 = (v3677 * v3427);
                                float v3755 = (v3678 * v3427);
                                float v3759 = (v3679 * v3427);
                                float v3763 = (v3680 * v3427);
                                float v3767 = (v3681 * v3427);
                                float v3771 = (v3682 * v3427);
                                float v3775 = (v3683 * v3427);
                                float _t211 = v3727;
                                float _t212 = v3723;
                                float _t213 = v3719;
                                uint _t214 = v3715;
                                uint _t215 = v3709;
                                uint _t216 = v3703;
                                float _t217 = v3731;
                                float _t218 = v3735;
                                float _t219 = v3739;
                                float _t220 = v3743;
                                float _t221 = v3775;
                                float _t222 = v3692;
                                float _t223 = v3696;
                                float _t224 = v3688;
                                float _t225 = v3747;
                                float _t226 = v3751;
                                float _t227 = v3755;
                                float _t228 = v3759;
                                float _t229 = v3767;
                                float _t230 = v3763;
                                float _t231 = v3771;
                                v3778 = _t211;
                                v3779 = _t212;
                                v3780 = _t213;
                                v3781 = _t214;
                                v3782 = _t215;
                                v3783 = _t216;
                                v3784 = _t217;
                                v3785 = _t218;
                                v3786 = _t219;
                                v3787 = _t220;
                                v3788 = _t221;
                                v3789 = _t222;
                                v3790 = _t223;
                                v3791 = _t224;
                                v3792 = _t225;
                                v3793 = _t226;
                                v3794 = _t227;
                                v3795 = _t228;
                                v3796 = _t229;
                                v3797 = _t230;
                                v3798 = _t231;
                                _t204 = 3777u;
                            }
                            if (_t204 == 3776u)
                            {
                                float _t232 = v3032;
                                float _t233 = v3033;
                                float _t234 = v3034;
                                uint _t235 = v3035;
                                uint _t236 = v3036;
                                uint _t237 = v3037;
                                float _t238 = v3042;
                                float _t239 = v3556;
                                float _t240 = v3560;
                                float _t241 = v3564;
                                float _t242 = v3579;
                                float _t243 = v3546;
                                float _t244 = v3551;
                                float _t245 = v3540;
                                float _t246 = v3622;
                                float _t247 = v3629;
                                float _t248 = v3636;
                                float _t249 = v3640;
                                float _t250 = v3656;
                                float _t251 = v3660;
                                float _t252 = v3664;
                                v3778 = _t232;
                                v3779 = _t233;
                                v3780 = _t234;
                                v3781 = _t235;
                                v3782 = _t236;
                                v3783 = _t237;
                                v3784 = _t238;
                                v3785 = _t239;
                                v3786 = _t240;
                                v3787 = _t241;
                                v3788 = _t242;
                                v3789 = _t243;
                                v3790 = _t244;
                                v3791 = _t245;
                                v3792 = _t246;
                                v3793 = _t247;
                                v3794 = _t248;
                                v3795 = _t249;
                                v3796 = _t250;
                                v3797 = _t251;
                                v3798 = _t252;
                                _t204 = 3777u;
                            }
                            if (_t204 == 3777u)
                            {
                                float v3799 = asfloat(v3038);
                                float v3800 = (v3799 + v3790);
                                v3801 = asuint(v3800);
                                float v3802 = asfloat(v3039);
                                float v3803 = (v3802 + v3789);
                                v3804 = asuint(v3803);
                                float v3805 = (v3048 - v3625);
                                float v3806 = (v3625 - v3048);
                                float v3807 = asfloat(v3040);
                                float v3808 = (v3807 + v3791);
                                v3809 = asuint(v3808);
                                v3810 = (v3045 + v3796);
                                v3811 = (v3046 + v3797);
                                v3812 = (v3047 + v3798);
                                float v3813 = mad(v3632, v3805, v3806);
                                v3814 = (v3044 + v3794);
                                v3815 = (v3043 + v3795);
                                v3816 = (v3050 + v3792);
                                v3817 = (v3041 + v3793);
                                v3818 = (v3031 + v3787);
                                v3819 = (v3029 + v3786);
                                v3820 = (v3030 + v3785);
                                v3821 = (v3788 + v3049);
                                v3822 = mad(v3813, v3427, v3048);
                                bool v3823 = (v3052 == v3064);
                                if (v3823) {
                                    break;
                                } else {
                                    _t204 = 3824u;
                                }
                            }
                            if (_t204 == 3824u)
                            {
                                uint v3825 = (v3028 + 1u);
                                bool v3826 = (v3825 < 65536u);
                                if (v3826) {
                                    uint _t253 = v3825;
                                    float _t254 = v3819;
                                    float _t255 = v3820;
                                    float _t256 = v3818;
                                    float _t257 = v3778;
                                    float _t258 = v3779;
                                    float _t259 = v3780;
                                    uint _t260 = v3781;
                                    uint _t261 = v3782;
                                    uint _t262 = v3783;
                                    uint _t263 = v3801;
                                    uint _t264 = v3804;
                                    uint _t265 = v3809;
                                    float _t266 = v3817;
                                    float _t267 = v3784;
                                    float _t268 = v3815;
                                    float _t269 = v3814;
                                    float _t270 = v3810;
                                    float _t271 = v3811;
                                    float _t272 = v3812;
                                    float _t273 = v3822;
                                    float _t274 = v3821;
                                    float _t275 = v3816;
                                    uint _t276 = v3340;
                                    v3028 = _t253;
                                    v3029 = _t254;
                                    v3030 = _t255;
                                    v3031 = _t256;
                                    v3032 = _t257;
                                    v3033 = _t258;
                                    v3034 = _t259;
                                    v3035 = _t260;
                                    v3036 = _t261;
                                    v3037 = _t262;
                                    v3038 = _t263;
                                    v3039 = _t264;
                                    v3040 = _t265;
                                    v3041 = _t266;
                                    v3042 = _t267;
                                    v3043 = _t268;
                                    v3044 = _t269;
                                    v3045 = _t270;
                                    v3046 = _t271;
                                    v3047 = _t272;
                                    v3048 = _t273;
                                    v3049 = _t274;
                                    v3050 = _t275;
                                    v3051 = _t276;
                                    continue;
                                } else {
                                    return;
                                }
                            }
                        }
                        _t179 = 3827u;
                    }
                    if (_t179 == 3827u)
                    {
                        float _t277 = v3819;
                        float _t278 = v3820;
                        float _t279 = v3818;
                        float _t280 = v3778;
                        float _t281 = v3779;
                        float _t282 = v3780;
                        uint _t283 = v3781;
                        uint _t284 = v3782;
                        uint _t285 = v3783;
                        uint _t286 = v3801;
                        uint _t287 = v3804;
                        uint _t288 = v3809;
                        float _t289 = v3817;
                        float _t290 = v3784;
                        float _t291 = v3815;
                        float _t292 = v3814;
                        float _t293 = v3810;
                        float _t294 = v3811;
                        float _t295 = v3812;
                        float _t296 = v3822;
                        float _t297 = v3821;
                        float _t298 = v3816;
                        v3830 = _t277;
                        v3831 = _t278;
                        v3832 = _t279;
                        v3833 = _t280;
                        v3834 = _t281;
                        v3835 = _t282;
                        v3836 = _t283;
                        v3837 = _t284;
                        v3838 = _t285;
                        v3839 = _t286;
                        v3840 = _t287;
                        v3841 = _t288;
                        v3842 = _t289;
                        v3843 = _t290;
                        v3844 = _t291;
                        v3845 = _t292;
                        v3846 = _t293;
                        v3847 = _t294;
                        v3848 = _t295;
                        v3849 = _t296;
                        v3850 = _t297;
                        v3851 = _t298;
                        _t179 = 3829u;
                    }
                    if (_t179 == 3828u)
                    {
                        float _t299 = v2997;
                        float _t300 = v2998;
                        float _t301 = v2999;
                        float _t302 = v3000;
                        float _t303 = v3001;
                        float _t304 = v3002;
                        uint _t305 = v3003;
                        uint _t306 = v3004;
                        uint _t307 = v3005;
                        uint _t308 = v3006;
                        uint _t309 = v3007;
                        uint _t310 = v3008;
                        float _t311 = v3009;
                        float _t312 = v3010;
                        float _t313 = v3011;
                        float _t314 = v3012;
                        float _t315 = v3013;
                        float _t316 = v3014;
                        float _t317 = v3015;
                        float _t318 = v3016;
                        float _t319 = v3017;
                        float _t320 = v3018;
                        v3830 = _t299;
                        v3831 = _t300;
                        v3832 = _t301;
                        v3833 = _t302;
                        v3834 = _t303;
                        v3835 = _t304;
                        v3836 = _t305;
                        v3837 = _t306;
                        v3838 = _t307;
                        v3839 = _t308;
                        v3840 = _t309;
                        v3841 = _t310;
                        v3842 = _t311;
                        v3843 = _t312;
                        v3844 = _t313;
                        v3845 = _t314;
                        v3846 = _t315;
                        v3847 = _t316;
                        v3848 = _t317;
                        v3849 = _t318;
                        v3850 = _t319;
                        v3851 = _t320;
                        _t179 = 3829u;
                    }
                    if (_t179 == 3829u)
                    {
                        v3852 = (v3020 + 1u);
                        bool v3853 = (v3852 > v2992);
                        if (v3853) {
                            break;
                        } else {
                            _t179 = 3854u;
                        }
                    }
                    if (_t179 == 3854u)
                    {
                        uint v3855 = (v2996 + 1u);
                        bool v3856 = (v3855 < 65536u);
                        if (v3856) {
                            uint _t321 = v3855;
                            float _t322 = v3830;
                            float _t323 = v3831;
                            float _t324 = v3832;
                            float _t325 = v3833;
                            float _t326 = v3834;
                            float _t327 = v3835;
                            uint _t328 = v3836;
                            uint _t329 = v3837;
                            uint _t330 = v3838;
                            uint _t331 = v3839;
                            uint _t332 = v3840;
                            uint _t333 = v3841;
                            float _t334 = v3842;
                            float _t335 = v3843;
                            float _t336 = v3844;
                            float _t337 = v3845;
                            float _t338 = v3846;
                            float _t339 = v3847;
                            float _t340 = v3848;
                            float _t341 = v3849;
                            float _t342 = v3850;
                            float _t343 = v3851;
                            uint _t344 = v3852;
                            v2996 = _t321;
                            v2997 = _t322;
                            v2998 = _t323;
                            v2999 = _t324;
                            v3000 = _t325;
                            v3001 = _t326;
                            v3002 = _t327;
                            v3003 = _t328;
                            v3004 = _t329;
                            v3005 = _t330;
                            v3006 = _t331;
                            v3007 = _t332;
                            v3008 = _t333;
                            v3009 = _t334;
                            v3010 = _t335;
                            v3011 = _t336;
                            v3012 = _t337;
                            v3013 = _t338;
                            v3014 = _t339;
                            v3015 = _t340;
                            v3016 = _t341;
                            v3017 = _t342;
                            v3018 = _t343;
                            v3019 = _t344;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t42 = 3857u;
            }
            if (_t42 == 3857u)
            {
                float _t345 = v3830;
                float _t346 = v3831;
                float _t347 = v3832;
                float _t348 = v3833;
                float _t349 = v3834;
                float _t350 = v3835;
                uint _t351 = v3836;
                uint _t352 = v3837;
                uint _t353 = v3838;
                uint _t354 = v3839;
                uint _t355 = v3840;
                uint _t356 = v3841;
                float _t357 = v3842;
                float _t358 = v3843;
                float _t359 = v3844;
                float _t360 = v3845;
                float _t361 = v3846;
                float _t362 = v3847;
                float _t363 = v3848;
                float _t364 = v3849;
                float _t365 = v3850;
                float _t366 = v3851;
                v3861 = _t345;
                v3862 = _t346;
                v3863 = _t347;
                v3864 = _t348;
                v3865 = _t349;
                v3866 = _t350;
                v3867 = _t351;
                v3868 = _t352;
                v3869 = _t353;
                v3870 = _t354;
                v3871 = _t355;
                v3872 = _t356;
                v3873 = _t357;
                v3874 = _t358;
                v3875 = _t359;
                v3876 = _t360;
                v3877 = _t361;
                v3878 = _t362;
                v3879 = _t363;
                v3880 = _t364;
                v3881 = _t365;
                v3882 = _t366;
                _t42 = 3860u;
            }
            if (_t42 == 3858u)
            {
                float _t367 = v2910;
                float _t368 = v2911;
                float _t369 = v2912;
                float _t370 = v1662;
                float _t371 = v1657;
                float _t372 = v1652;
                uint _t373 = v2660;
                uint _t374 = v2661;
                uint _t375 = v2662;
                uint _t376 = v2913;
                uint _t377 = v2915;
                uint _t378 = v2916;
                float _t379 = v2934;
                float _t380 = v2918;
                float _t381 = v2919;
                float _t382 = v2920;
                float _t383 = v2921;
                float _t384 = v2922;
                float _t385 = v2962;
                float _t386 = 0.0f;
                float _t387 = v2923;
                float _t388 = v2923;
                v3861 = _t367;
                v3862 = _t368;
                v3863 = _t369;
                v3864 = _t370;
                v3865 = _t371;
                v3866 = _t372;
                v3867 = _t373;
                v3868 = _t374;
                v3869 = _t375;
                v3870 = _t376;
                v3871 = _t377;
                v3872 = _t378;
                v3873 = _t379;
                v3874 = _t380;
                v3875 = _t381;
                v3876 = _t382;
                v3877 = _t383;
                v3878 = _t384;
                v3879 = _t385;
                v3880 = _t386;
                v3881 = _t387;
                v3882 = _t388;
                _t42 = 3860u;
            }
            if (_t42 == 3859u)
            {
                float _t389 = v2910;
                float _t390 = v2911;
                float _t391 = v2912;
                float _t392 = v1662;
                float _t393 = v1657;
                float _t394 = v1652;
                uint _t395 = v2660;
                uint _t396 = v2661;
                uint _t397 = v2662;
                uint _t398 = v2913;
                uint _t399 = v2915;
                uint _t400 = v2916;
                float _t401 = v2934;
                float _t402 = v2918;
                float _t403 = v2919;
                float _t404 = v2920;
                float _t405 = v2921;
                float _t406 = v2922;
                float _t407 = v2962;
                float _t408 = 0.0f;
                float _t409 = v2923;
                float _t410 = v2923;
                v3861 = _t389;
                v3862 = _t390;
                v3863 = _t391;
                v3864 = _t392;
                v3865 = _t393;
                v3866 = _t394;
                v3867 = _t395;
                v3868 = _t396;
                v3869 = _t397;
                v3870 = _t398;
                v3871 = _t399;
                v3872 = _t400;
                v3873 = _t401;
                v3874 = _t402;
                v3875 = _t403;
                v3876 = _t404;
                v3877 = _t405;
                v3878 = _t406;
                v3879 = _t407;
                v3880 = _t408;
                v3881 = _t409;
                v3882 = _t410;
                _t42 = 3860u;
            }
            if (_t42 == 3860u)
            {
                bool v3883 = (0.0f < v3881);
                float v3884 = (1.0f / v3881);
                float v3885 = (v3883 ? v3884 : v3881);
                float v3886 = (v3885 * v3873);
                bool v3887 = (v3885 == 0.0f);
                bool v3888 = (v3873 == 0.0f);
                bool v3889 = (v3887 || v3888);
                float v3890 = (v3889 ? 0.0f : v3886);
                v3891 = (v3883 ? v3890 : v3873);
                float v3892 = (v3885 * v3882);
                bool v3893 = (v3882 == 0.0f);
                bool v3894 = (v3887 || v3893);
                float v3895 = (v3894 ? 0.0f : v3892);
                v3896 = (v3883 ? v3895 : 1.0f);
                float v3897 = (v3884 * v3879);
                bool v3898 = (v3879 == 0.0f);
                bool v3899 = (v3887 || v3898);
                float v3900 = (v3899 ? 0.0f : v3897);
                v3901 = (v3883 ? v3900 : v3879);
                float v3902 = (v3884 * v3878);
                bool v3903 = (v3878 == 0.0f);
                bool v3904 = (v3887 || v3903);
                float v3905 = (v3904 ? 0.0f : v3902);
                v3906 = (v3883 ? v3905 : v3878);
                float v3907 = (v3885 * v3877);
                bool v3908 = (v3877 == 0.0f);
                bool v3909 = (v3887 || v3908);
                float v3910 = (v3909 ? 0.0f : v3907);
                v3911 = (v3883 ? v3910 : v3877);
                float v3912 = (v3885 * v3875);
                bool v3913 = (v3875 == 0.0f);
                bool v3914 = (v3887 || v3913);
                float v3915 = (v3914 ? 0.0f : v3912);
                v3916 = (v3883 ? v3915 : v3875);
                float v3917 = (v3885 * v3876);
                bool v3918 = (v3876 == 0.0f);
                bool v3919 = (v3887 || v3918);
                float v3920 = (v3919 ? 0.0f : v3917);
                v3921 = (v3883 ? v3920 : v3876);
                float v3922 = (v3885 * v3874);
                bool v3923 = (v3874 == 0.0f);
                bool v3924 = (v3887 || v3923);
                float v3925 = (v3924 ? 0.0f : v3922);
                v3926 = (v3883 ? v3925 : v3874);
                float v3927 = mad(v2939, v1285, v2941);
                v3928 = saturate(v3927);
                bool v3929 = (1.0f > v3928);
                if (v3929) {
                    _t42 = 3931u;
                } else {
                    _t42 = 3930u;
                }
            }
            if (_t42 == 3930u)
            {
                float _t411 = v3861;
                float _t412 = v3862;
                float _t413 = v3863;
                uint _t414 = v3870;
                uint _t415 = v3871;
                uint _t416 = v3872;
                v4182 = _t411;
                v4183 = _t412;
                v4184 = _t413;
                v4185 = _t414;
                v4186 = _t415;
                v4187 = _t416;
                _t42 = 4181u;
            }
            if (_t42 == 3931u)
            {
                bool v3932 = (0.0f < v3906);
                bool v3933 = (0.0f > v3906);
                bool v3934 = (v3932 || v3933);
                bool v3935 = (0.0f < v3911);
                bool v3936 = (0.0f > v3911);
                bool v3937 = (v3935 || v3936);
                bool v3938 = (v3934 != true);
                bool v3939 = (v3937 ? v3938 : true);
                if (v3939) {
                    _t42 = 4180u;
                } else {
                    _t42 = 3940u;
                }
            }
            if (_t42 == 3940u)
            {
                float v3941 = (1.0f / v3911);
                uint v3942 = (v31 + 480u);
                uint v3943 = min(v3942, 2147483584u);
                float4 v3944 = asfloat(h_ByteAddressBuffer(v32).Load4(v3943));
                float v3945 = v3944.z;
                float v3946 = WaveReadLaneFirst(v3945);
                float v3947 = v3944.w;
                float v3948 = WaveReadLaneFirst(v3947);
                float v3949 = (v3946 * v1299);
                bool v3950 = (v3946 == 0.0f);
                bool v3951 = (v3950 || v1305);
                float v3952 = (v3951 ? 0.0f : v3949);
                uint v3953 = (v2944 * 3u);
                float v3954 = (v3946 * v1298);
                bool v3955 = (v3950 || v1302);
                float v3956 = (v3955 ? 0.0f : v3954);
                uint v3957 = uint(int(v3953) >> int(31u));
                float v3958 = (v3948 * v1300);
                bool v3959 = (v3948 == 0.0f);
                bool v3960 = (v1300 == 0.0f);
                bool v3961 = (v3959 || v3960);
                float v3962 = (v3961 ? 0.0f : v3958);
                uint64_t v3963 = uint64_t(v3953);
                uint64_t v3964 = uint64_t(v3957);
                uint64_t v3965 = (v3964 << 32ull);
                uint64_t v3966 = (v3963 | v3965);
                uint64_t v3967 = (v3966 << 2ull);
                uint v3968 = uint(v3967);
                float v3969 = (v2951 * v3901);
                bool v3970 = (v2951 == 0.0f);
                bool v3971 = (v3901 == 0.0f);
                bool v3972 = (v3970 || v3971);
                float v3973 = (v3972 ? 0.0f : v3969);
                uint v3974 = (v3968 + 16u);
                uint v3975 = (v3974 >> 2u);
                bool v3976 = (v3975 > 74u);
                uint v3977 = (v3976 ? 74u : v3975);
                uint v3979 = g_code[v3977];
                uint v3980 = WaveReadLaneFirst(v3979);
                uint v3981 = (v3953 + 1u);
                float v3982 = (v2946 + -1.0f);
                uint v3983 = uint(int(v3981) >> int(31u));
                float v3984 = (v2953 * v3901);
                bool v3985 = (v2953 == 0.0f);
                bool v3986 = (v3985 || v3971);
                float v3987 = (v3986 ? 0.0f : v3984);
                uint64_t v3988 = uint64_t(v3981);
                uint64_t v3989 = uint64_t(v3983);
                uint64_t v3990 = (v3989 << 32ull);
                uint64_t v3991 = (v3988 | v3990);
                uint64_t v3992 = (v3991 << 2ull);
                uint v3993 = uint(v3992);
                float v3994 = (v2955 * v3901);
                bool v3995 = (v2955 == 0.0f);
                bool v3996 = (v3995 || v3971);
                float v3997 = (v3996 ? 0.0f : v3994);
                float v3998 = (v3982 * v3973);
                bool v3999 = (v3982 == 0.0f);
                bool v4000 = (v3973 == 0.0f);
                bool v4001 = (v3999 || v4000);
                float v4002 = (v4001 ? 0.0f : v3998);
                uint v4003 = (v3993 + 16u);
                uint v4004 = (v4003 >> 2u);
                bool v4005 = (v4004 > 74u);
                uint v4006 = (v4005 ? 74u : v4004);
                uint v4008 = g_code[v4006];
                uint v4009 = WaveReadLaneFirst(v4008);
                uint v4010 = (v3953 + 2u);
                float v4011 = (v3982 * v3987);
                bool v4012 = (v3987 == 0.0f);
                bool v4013 = (v3999 || v4012);
                float v4014 = (v4013 ? 0.0f : v4011);
                uint v4015 = uint(int(v4010) >> int(31u));
                float v4016 = (asfloat(0x80000000u) - v4002);
                float v4017 = mad(v3952, 4.0f, v4016);
                uint64_t v4018 = uint64_t(v4010);
                uint64_t v4019 = uint64_t(v4015);
                uint64_t v4020 = (v4019 << 32ull);
                uint64_t v4021 = (v4018 | v4020);
                uint64_t v4022 = (v4021 << 2ull);
                uint v4023 = uint(v4022);
                float v4024 = (v3982 * v3997);
                bool v4025 = (v3997 == 0.0f);
                bool v4026 = (v3999 || v4025);
                float v4027 = (v4026 ? 0.0f : v4024);
                float v4028 = (v2946 * v3973);
                bool v4029 = (v2946 == 0.0f);
                bool v4030 = (v4029 || v4000);
                float v4031 = (v4030 ? 0.0f : v4028);
                uint v4032 = (v4023 + 16u);
                uint v4033 = (v4032 >> 2u);
                bool v4034 = (v4033 > 74u);
                uint v4035 = (v4034 ? 74u : v4033);
                uint v4037 = g_code[v4035];
                uint v4038 = WaveReadLaneFirst(v4037);
                uint v4039 = (v3953 + 3u);
                float v4040 = (v2946 * v3987);
                bool v4041 = (v4029 || v4012);
                float v4042 = (v4041 ? 0.0f : v4040);
                uint v4043 = uint(int(v4039) >> int(31u));
                float v4044 = (v2946 * v3997);
                bool v4045 = (v4029 || v4025);
                float v4046 = (v4045 ? 0.0f : v4044);
                uint64_t v4047 = uint64_t(v4039);
                uint64_t v4048 = uint64_t(v4043);
                uint64_t v4049 = (v4048 << 32ull);
                uint64_t v4050 = (v4047 | v4049);
                uint64_t v4051 = (v4050 << 2ull);
                uint v4052 = uint(v4051);
                float v4053 = (asfloat(0x80000000u) - v4031);
                float v4054 = mad(v3952, 4.0f, v4053);
                float v4055 = (asfloat(0x80000000u) - v4014);
                float v4056 = mad(v3956, 4.0f, v4055);
                uint v4057 = (v4052 + 16u);
                uint v4058 = (v4057 >> 2u);
                bool v4059 = (v4058 > 74u);
                uint v4060 = (v4059 ? 74u : v4058);
                uint v4062 = g_code[v4060];
                uint v4063 = WaveReadLaneFirst(v4062);
                uint v4064 = (v3953 + 4u);
                float v4065 = (asfloat(0x80000000u) - v4042);
                float v4066 = mad(v3956, 4.0f, v4065);
                uint v4067 = uint(int(v4064) >> int(31u));
                float v4068 = (asfloat(0x80000000u) - v4027);
                float v4069 = mad(v3962, 4.0f, v4068);
                uint64_t v4070 = uint64_t(v4064);
                uint64_t v4071 = uint64_t(v4067);
                uint64_t v4072 = (v4071 << 32ull);
                uint64_t v4073 = (v4070 | v4072);
                uint64_t v4074 = (v4073 << 2ull);
                uint v4075 = uint(v4074);
                float v4076 = (asfloat(0x80000000u) - v4046);
                float v4077 = mad(v3962, 4.0f, v4076);
                uint v4078 = (v3953 + 5u);
                uint v4079 = (v4075 + 16u);
                uint v4080 = (v4079 >> 2u);
                bool v4081 = (v4080 > 74u);
                uint v4082 = (v4081 ? 74u : v4080);
                uint v4084 = g_code[v4082];
                uint v4085 = WaveReadLaneFirst(v4084);
                uint v4086 = uint(int(v4078) >> int(31u));
                float v4087 = asfloat(v3980);
                float v4088 = mad(v4087, v3901, v4054);
                uint64_t v4089 = uint64_t(v4078);
                uint64_t v4090 = uint64_t(v4086);
                uint64_t v4091 = (v4090 << 32ull);
                uint64_t v4092 = (v4089 | v4091);
                uint64_t v4093 = (v4092 << 2ull);
                uint v4094 = uint(v4093);
                float v4095 = asfloat(v4009);
                float v4096 = mad(v4095, v3901, v4066);
                float v4097 = asfloat(v4038);
                float v4098 = mad(v4097, v3901, v4077);
                uint v4099 = (v4094 + 16u);
                uint v4100 = (v4099 >> 2u);
                bool v4101 = (v4100 > 74u);
                uint v4102 = (v4101 ? 74u : v4100);
                uint v4104 = g_code[v4102];
                uint v4105 = WaveReadLaneFirst(v4104);
                float v4106 = asfloat(v4063);
                float v4107 = mad(v4106, v3901, v4017);
                float v4108 = asfloat(v4085);
                float v4109 = mad(v4108, v3901, v4056);
                float v4110 = asfloat(v4105);
                float v4111 = mad(v4110, v3901, v4069);
                float v4118 = WaveReadLaneFirst(asfloat(h_t252_5));
                uint v4119 = asuint(v4118);
                uint v4120 = min(v4119, NULL_SLOT);
                float4 v4125 = h_Texture3D_float4(v4120).SampleLevel(s4, float3(v4088, v4096, v4098), 0.0f);
                float v4126 = v4125.x;
                float4 v4127 = h_Texture3D_float4(v4120).SampleLevel(s4, float3(v4107, v4109, v4111), 0.0f);
                float v4128 = v4127.x;
                float v4129 = (v4126 - v3906);
                float v4130 = (v4128 - v4126);
                float v4131 = mad(v2946, v4130, v4129);
                float v4132 = (v4131 * v3941);
                bool v4133 = (v4131 == 0.0f);
                bool v4134 = (v3941 == 0.0f);
                bool v4135 = (v4133 || v4134);
                float v4136 = (v4135 ? 0.0f : v4132);
                float v4137 = saturate(v4136);
                float v4138 = (v4137 * v4137);
                float v4139 = (-2.0f * v4137);
                float v4140 = (v4139 + 3.0f);
                float v4145 = (v4138 * v4140);
                float v4146 = (asfloat(0x80000000u) - v4138);
                float v4147 = mad(v4146, v4140, 1.0f);
                float v4148 = mad(v4147, v3928, v4145);
                float v4149 = asfloat(v3872);
                float v4154 = (v4148 * v4149);
                uint v4155 = asuint(v4154);
                float v4156 = asfloat(v3871);
                float v4160 = (v4148 * v4156);
                uint v4161 = asuint(v4160);
                float v4162 = asfloat(v3870);
                float v4166 = (v4148 * v4162);
                uint v4167 = asuint(v4166);
                float v4171 = (v4148 * v3862);
                float v4175 = (v4148 * v3861);
                float v4179 = (v4148 * v3863);
                float _t417 = v4175;
                float _t418 = v4171;
                float _t419 = v4179;
                uint _t420 = v4167;
                uint _t421 = v4161;
                uint _t422 = v4155;
                v4182 = _t417;
                v4183 = _t418;
                v4184 = _t419;
                v4185 = _t420;
                v4186 = _t421;
                v4187 = _t422;
                _t42 = 4181u;
            }
            if (_t42 == 4180u)
            {
                float _t423 = v3861;
                float _t424 = v3862;
                float _t425 = v3863;
                uint _t426 = v3870;
                uint _t427 = v3871;
                uint _t428 = v3872;
                v4182 = _t423;
                v4183 = _t424;
                v4184 = _t425;
                v4185 = _t426;
                v4186 = _t427;
                v4187 = _t428;
                _t42 = 4181u;
            }
            if (_t42 == 4181u)
            {
                float v4194 = WaveReadLaneFirst(asfloat(h_t252_29));
                uint v4195 = asuint(v4194);
                uint v4196 = (v4195 >> 31u);
                bool v4197 = (v4196 != 0u);
                uint v4198 = (v4197 ? HEAP_VIEW_SLOT : v4195);
                uint v4199 = (v4195 << 4u);
                v4200 = (v4197 ? v4199 : 0u);
                v4201 = min(v4198, NULL_SLOT);
                uint v4204 = (v4200 + 528u);
                uint v4205 = min(v4204, 2147483584u);
                float4 v4206 = asfloat(h_ByteAddressBuffer(v4201).Load4(v4205));
                float v4207 = v4206.x;
                float v4208 = WaveReadLaneFirst(v4207);
                float v4209 = v4206.y;
                float v4210 = WaveReadLaneFirst(v4209);
                float v4211 = v4206.z;
                float v4212 = WaveReadLaneFirst(v4211);
                float v4213 = v4206.w;
                float v4214 = WaveReadLaneFirst(v4213);
                uint v4215 = (v4200 + 544u);
                uint v4216 = min(v4215, 2147483584u);
                float4 v4217 = asfloat(h_ByteAddressBuffer(v4201).Load4(v4216));
                float v4218 = v4217.x;
                float v4219 = WaveReadLaneFirst(v4218);
                float v4220 = v4217.y;
                float v4221 = WaveReadLaneFirst(v4220);
                float v4222 = v4217.z;
                float v4223 = WaveReadLaneFirst(v4222);
                float v4224 = v4217.w;
                float v4225 = WaveReadLaneFirst(v4224);
                uint v4226 = (v4200 + 560u);
                uint v4227 = min(v4226, 2147483584u);
                float4 v4228 = asfloat(h_ByteAddressBuffer(v4201).Load4(v4227));
                float v4229 = v4228.x;
                float v4230 = WaveReadLaneFirst(v4229);
                float v4231 = v4228.y;
                float v4232 = WaveReadLaneFirst(v4231);
                float v4233 = v4228.z;
                float v4234 = WaveReadLaneFirst(v4233);
                float v4235 = v4228.w;
                float v4236 = WaveReadLaneFirst(v4235);
                float v4237 = (v4208 * v2926);
                bool v4238 = (v4208 == 0.0f);
                v4239 = (v2926 == 0.0f);
                bool v4240 = (v4238 || v4239);
                float v4241 = (v4240 ? 0.0f : v4237);
                float v4242 = (v4219 * v2926);
                bool v4243 = (v4219 == 0.0f);
                bool v4244 = (v4243 || v4239);
                float v4245 = (v4244 ? 0.0f : v4242);
                float v4246 = (v4230 * v2926);
                bool v4247 = (v4230 == 0.0f);
                bool v4248 = (v4247 || v4239);
                float v4249 = (v4248 ? 0.0f : v4246);
                float v4250 = mad(v4210, v2925, v4241);
                float v4251 = mad(v4221, v2925, v4245);
                float v4252 = mad(v4232, v2925, v4249);
                float v4253 = mad(v4212, v2933, v4250);
                float v4254 = mad(v4223, v2933, v4251);
                float v4255 = mad(v4234, v2933, v4252);
                v4256 = (v4214 + v4253);
                v4257 = (v4225 + v4254);
                v4258 = (v4236 + v4255);
                float v4259 = mad(v4256, 2.0f, -1.0f);
                uint v4260 = asuint(v4259);
                float v4261 = mad(v4257, 2.0f, -1.0f);
                uint v4262 = asuint(v4261);
                float v4263 = abs(v4259);
                bool v4264 = (v4263 > 1.0f);
                float v4265 = abs(v4261);
                bool v4266 = (v4265 > 1.0f);
                v4267 = (2147483647u & v4260);
                v4268 = (2147483647u & v4262);
                bool v4269 = (v4266 || v4264);
                if (v4269) {
                    _t42 = 4301u;
                } else {
                    _t42 = 4270u;
                }
            }
            if (_t42 == 4270u)
            {
                float v4277 = WaveReadLaneFirst(asfloat(h_t252_11));
                uint v4278 = asuint(v4277);
                uint v4279 = min(v4278, NULL_SLOT);
                float4 v4282 = h_Texture2D_float4(v4279).SampleLevel(s0, float2(v4256, v4257), 1.0f);
                float v4283 = v4282.x;
                float v4284 = v4282.y;
                float v4285 = v4282.z;
                uint v4286 = asuint(v4285);
                float v4287 = asfloat(v4267);
                float v4288 = asfloat(v4268);
                float v4295 = max(v4287, v4288);
                float v4296 = (-0.899999976f + v4295);
                float v4299 = (10.0f * v4296);
                float v4300 = saturate(v4299);
                float _t429 = v4300;
                float _t430 = v4283;
                float _t431 = v4284;
                uint _t432 = v4286;
                v4303 = _t429;
                v4304 = _t430;
                v4305 = _t431;
                v4306 = _t432;
                _t42 = 4302u;
            }
            if (_t42 == 4301u)
            {
                float _t433 = 1.0f;
                float _t434 = 0.0f;
                float _t435 = 0.0f;
                uint _t436 = 0u;
                v4303 = _t433;
                v4304 = _t434;
                v4305 = _t435;
                v4306 = _t436;
                _t42 = 4302u;
            }
            if (_t42 == 4302u)
            {
                float v4307 = (asfloat(0x80000000u) - v4304);
                float v4308 = mad(v4305, v4258, v4307);
                float v4313 = max(0.0f, v4308);
                float v4315 = asfloat(v4306);
                float v4321 = min(v4315, v4313);
                float v4322 = (-1.44269502f * v4321);
                bool v4323 = (v4321 == 0.0f);
                float v4324 = (v4323 ? 0.0f : v4322);
                uint v4325 = (v31 + 1088u);
                uint v4326 = min(v4325, 2147483584u);
                float4 v4327 = asfloat(h_ByteAddressBuffer(v32).Load4(v4326));
                float v4328 = v4327.y;
                float v4329 = WaveReadLaneFirst(v4328);
                float v4330 = v4327.z;
                float v4331 = WaveReadLaneFirst(v4330);
                uint v4332 = (v31 + 2960u);
                uint v4333 = min(v4332, 2147483584u);
                float4 v4334 = asfloat(h_ByteAddressBuffer(v32).Load4(v4333));
                float v4335 = v4334.z;
                float v4336 = WaveReadLaneFirst(v4335);
                float v4337 = v4334.w;
                float v4338 = WaveReadLaneFirst(v4337);
                float v4339 = exp2(v4324);
                uint v4340 = (v4200 + 48u);
                uint v4341 = min(v4340, 2147483584u);
                float4 v4342 = asfloat(h_ByteAddressBuffer(v4201).Load4(v4341));
                float v4343 = v4342.w;
                float v4344 = WaveReadLaneFirst(v4343);
                uint v4345 = asuint(v4344);
                float v4346 = (v4329 + v4339);
                float v4347 = mad(v1285, v4336, v4338);
                float v4348 = saturate(v4347);
                v4349 = (v4345 == 0u);
                v4350 = saturate(v4346);
                float v4351 = (1.0f - v4346);
                float v4352 = saturate(v4351);
                float v4353 = (v4348 * v3896);
                bool v4354 = (v4348 == 0.0f);
                v4355 = (v3896 == 0.0f);
                bool v4356 = (v4354 || v4355);
                v4357 = (v4356 ? 0.0f : v4353);
                float v4358 = (v4331 - v4350);
                v4363 = (v4352 * v4303);
                v4364 = mad(v4358, v4303, v4350);
                if (v4349) {
                    _t42 = 5555u;
                } else {
                    _t42 = 4365u;
                }
            }
            if (_t42 == 4365u)
            {
                bool v4366 = (v988 > v1290);
                if (v4366) {
                    _t42 = 4368u;
                } else {
                    _t42 = 4367u;
                }
            }
            if (_t42 == 4367u)
            {
                float _t437 = 1.0f;
                float _t438 = 1.0f;
                float _t439 = 1.0f;
                float _t440 = v3896;
                float _t441 = v3896;
                float _t442 = v3896;
                v5549 = _t437;
                v5550 = _t438;
                v5551 = _t439;
                v5552 = _t440;
                v5553 = _t441;
                v5554 = _t442;
                _t42 = 5548u;
            }
            if (_t42 == 4368u)
            {
                float v4369 = (-16.0f + v1285);
                float v4372 = (0.0714285746f * v4369);
                float v4373 = saturate(v4372);
                float v4379 = WaveReadLaneFirst(asfloat(h_t252_0));
                uint v4380 = asuint(v4379);
                uint v4381 = (v4380 >> 31u);
                bool v4382 = (v4381 != 0u);
                uint v4383 = (v4382 ? HEAP_VIEW_SLOT : v4380);
                uint v4384 = (v4380 << 4u);
                uint v4385 = min(v4383, NULL_SLOT);
                float v4393 = WaveReadLaneFirst(asfloat(h_t253_30));
                uint v4394 = asuint(v4393);
                uint v4395 = (v4382 ? v4384 : v4394);
                uint v4399 = (v4395 + 272u);
                float3 _cl7 = asfloat(h_ByteAddressBuffer(v4385).Load3(v4399));
                float v4401 = _cl7.x;
                float v4402 = WaveReadLaneFirst(v4401);
                float v4408 = _cl7.y;
                float v4409 = WaveReadLaneFirst(v4408);
                float v4415 = _cl7.z;
                float v4416 = WaveReadLaneFirst(v4415);
                uint v4417 = (v4200 + 448u);
                uint v4418 = min(v4417, 2147483584u);
                float4 v4419 = asfloat(h_ByteAddressBuffer(v4201).Load4(v4418));
                float v4420 = v4419.y;
                float v4421 = WaveReadLaneFirst(v4420);
                uint v4422 = asuint(v4421);
                uint v4423 = (v4200 + 368u);
                uint v4424 = min(v4423, 2147483584u);
                float4 v4425 = asfloat(h_ByteAddressBuffer(v4201).Load4(v4424));
                float v4426 = v4425.z;
                float v4427 = WaveReadLaneFirst(v4426);
                float v4428 = (asfloat(0x80000000u) - v4409);
                float v4429 = (v937 * v4428);
                bool v4430 = (v4428 == 0.0f);
                bool v4431 = (v1021 || v4430);
                float v4432 = (v4431 ? 0.0f : v4429);
                v4433 = (v4422 != 0u);
                float v4434 = (v4427 + v4427);
                float v4435 = (asfloat(0x80000000u) - v4402);
                float v4436 = mad(v941, v4435, v4432);
                bool v4437 = (v4422 == 0u);
                v4438 = (0.5f - v4434);
                float v4439 = (asfloat(0x80000000u) - v4416);
                float v4440 = mad(v945, v4439, v4436);
                uint v4441 = min(v4200, 2147483584u);
                float4 v4442 = asfloat(h_ByteAddressBuffer(v4201).Load4(v4441));
                float v4443 = v4442.x;
                v4444 = WaveReadLaneFirst(v4443);
                float v4445 = v4442.y;
                v4446 = WaveReadLaneFirst(v4445);
                float v4447 = v4442.z;
                v4448 = WaveReadLaneFirst(v4447);
                uint v4449 = (v4200 + 16u);
                uint v4450 = min(v4449, 2147483584u);
                float4 v4451 = asfloat(h_ByteAddressBuffer(v4201).Load4(v4450));
                float v4452 = v4451.x;
                v4453 = WaveReadLaneFirst(v4452);
                float v4454 = v4451.y;
                v4455 = WaveReadLaneFirst(v4454);
                float v4456 = v4451.z;
                v4457 = WaveReadLaneFirst(v4456);
                uint v4458 = (v4200 + 32u);
                uint v4459 = min(v4458, 2147483584u);
                float4 v4460 = asfloat(h_ByteAddressBuffer(v4201).Load4(v4459));
                float v4461 = v4460.x;
                v4462 = WaveReadLaneFirst(v4461);
                float v4463 = v4460.y;
                v4464 = WaveReadLaneFirst(v4463);
                float v4465 = v4460.z;
                v4466 = WaveReadLaneFirst(v4465);
                float v4467 = (v4440 * v4440);
                float v4468 = mad(v4467, -0.698131025f, -0.872663975f);
                float v4469 = mad(v4468, v4440, 1.57079637f);
                float v4470 = (v1004 + -2.0f);
                float v4471 = (asfloat(0x80000000u) - v4469);
                float v4472 = (0.318309873f * v4471);
                bool v4473 = (v4471 == 0.0f);
                float v4474 = (v4473 ? 0.0f : v4472);
                float v4475 = (v4474 + 1.0f);
                float v4476 = saturate(v4475);
                float v4477 = (v4444 * v2926);
                v4478 = (v4444 == 0.0f);
                bool v4479 = (v4478 || v4239);
                float v4480 = (v4479 ? 0.0f : v4477);
                float v4481 = (v4446 * v2926);
                v4482 = (v4446 == 0.0f);
                bool v4483 = (v4482 || v4239);
                float v4484 = (v4483 ? 0.0f : v4481);
                float v4485 = (v4448 * v2926);
                v4486 = (v4448 == 0.0f);
                bool v4487 = (v4486 || v4239);
                float v4488 = (v4487 ? 0.0f : v4485);
                float v4489 = mad(v4476, v4470, 2.0f);
                float v4490 = mad(v4453, v2925, v4480);
                float v4491 = mad(v4455, v2925, v4484);
                float v4492 = mad(v4457, v2925, v4488);
                uint v4493 = (v4200 + 144u);
                uint v4494 = min(v4493, 2147483584u);
                float4 v4495 = asfloat(h_ByteAddressBuffer(v4201).Load4(v4494));
                float v4496 = v4495.x;
                v4497 = WaveReadLaneFirst(v4496);
                float v4498 = v4495.y;
                v4499 = WaveReadLaneFirst(v4498);
                float v4500 = v4495.z;
                v4501 = WaveReadLaneFirst(v4500);
                uint v4502 = (v4200 + 160u);
                uint v4503 = min(v4502, 2147483584u);
                float4 v4504 = asfloat(h_ByteAddressBuffer(v4201).Load4(v4503));
                float v4505 = v4504.x;
                v4506 = WaveReadLaneFirst(v4505);
                float v4507 = v4504.y;
                v4508 = WaveReadLaneFirst(v4507);
                float v4509 = v4504.z;
                v4510 = WaveReadLaneFirst(v4509);
                uint v4511 = (v4200 + 176u);
                uint v4512 = min(v4511, 2147483584u);
                float4 v4513 = asfloat(h_ByteAddressBuffer(v4201).Load4(v4512));
                float v4514 = v4513.x;
                v4515 = WaveReadLaneFirst(v4514);
                float v4516 = v4513.y;
                v4517 = WaveReadLaneFirst(v4516);
                float v4518 = v4513.z;
                v4519 = WaveReadLaneFirst(v4518);
                uint v4520 = (v4200 + 192u);
                uint v4521 = min(v4520, 2147483584u);
                float4 v4522 = asfloat(h_ByteAddressBuffer(v4201).Load4(v4521));
                float v4523 = v4522.x;
                v4524 = WaveReadLaneFirst(v4523);
                float v4525 = v4522.y;
                v4526 = WaveReadLaneFirst(v4525);
                float v4527 = v4522.z;
                v4528 = WaveReadLaneFirst(v4527);
                uint v4529 = (v4200 + 208u);
                uint v4530 = min(v4529, 2147483584u);
                float4 v4531 = asfloat(h_ByteAddressBuffer(v4201).Load4(v4530));
                float v4532 = v4531.x;
                v4533 = WaveReadLaneFirst(v4532);
                float v4534 = v4531.y;
                v4535 = WaveReadLaneFirst(v4534);
                float v4536 = v4531.z;
                v4537 = WaveReadLaneFirst(v4536);
                uint v4538 = (v4200 + 224u);
                uint v4539 = min(v4538, 2147483584u);
                float4 v4540 = asfloat(h_ByteAddressBuffer(v4201).Load4(v4539));
                float v4541 = v4540.x;
                v4542 = WaveReadLaneFirst(v4541);
                float v4543 = v4540.y;
                v4544 = WaveReadLaneFirst(v4543);
                float v4545 = v4540.z;
                v4546 = WaveReadLaneFirst(v4545);
                uint v4547 = (v4200 + 240u);
                uint v4548 = min(v4547, 2147483584u);
                float4 v4549 = asfloat(h_ByteAddressBuffer(v4201).Load4(v4548));
                float v4550 = v4549.x;
                v4551 = WaveReadLaneFirst(v4550);
                float v4552 = v4549.y;
                v4553 = WaveReadLaneFirst(v4552);
                float v4554 = v4549.z;
                v4555 = WaveReadLaneFirst(v4554);
                uint v4556 = (v4200 + 256u);
                uint v4557 = min(v4556, 2147483584u);
                float4 v4558 = asfloat(h_ByteAddressBuffer(v4201).Load4(v4557));
                float v4559 = v4558.x;
                v4560 = WaveReadLaneFirst(v4559);
                float v4561 = v4558.y;
                v4562 = WaveReadLaneFirst(v4561);
                float v4563 = v4558.z;
                v4564 = WaveReadLaneFirst(v4563);
                float v4565 = (asfloat(0x80000000u) - v4476);
                float v4566 = mad(v4565, v4470, -1.0f);
                v4567 = mad(v4462, v2933, v4490);
                v4568 = mad(v4464, v2933, v4491);
                v4569 = mad(v4466, v2933, v4492);
                float v4570 = mad(v4566, v4373, v4489);
                float v4571 = round(v4570);
                v4572 = max(1.0f, v4571);
                v4573 = mad(v4497, v4567, v4533);
                v4574 = mad(v4499, v4568, v4535);
                v4575 = mad(v4501, v4569, v4537);
                float v4576 = abs(v4573);
                float v4577 = abs(v4574);
                v4578 = max(v4576, v4577);
                if (v4437) {
                    _t42 = 4600u;
                } else {
                    _t42 = 4580u;
                }
            }
            if (_t42 == 4580u)
            {
                float v4581 = (-0.5f + v4575);
                float v4582 = abs(v4581);
                float v4583 = (-0.400000006f + v4582);
                float v4588 = max(0.0f, v4583);
                float v4589 = (5.00000048f * v4588);
                bool v4590 = (v4588 == 0.0f);
                float v4591 = (v4590 ? 0.0f : v4589);
                float v4599 = max(v4591, v4578);
                v4602 = v4599;
                _t42 = 4601u;
            }
            if (_t42 == 4600u)
            {
                v4602 = v4578;
                _t42 = 4601u;
            }
            if (_t42 == 4601u)
            {
                bool v4603 = (v4438 > v4602);
                if (v4603) {
                    _t42 = 4605u;
                } else {
                    _t42 = 4604u;
                }
            }
            if (_t42 == 4604u)
            {
                v4617 = 8u;
                _t42 = 4616u;
            }
            if (_t42 == 4605u)
            {
                uint v4609 = (v147 + 1324u);
                float4 v4610 = float4(asfloat(h_ByteAddressBuffer(v137).Load(v4609)), 0.0f, 0.0f, 0.0f);
                float v4611 = v4610.x;
                float v4612 = WaveReadLaneFirst(v4611);
                uint v4613 = asuint(v4612);
                bool v4614 = (v4613 == 1065353216u);
                uint v4615 = (v4614 ? 9u : 8u);
                v4617 = v4615;
                _t42 = 4616u;
            }
            if (_t42 == 4616u)
            {
                v4618 = mad(v4506, v4567, v4542);
                v4619 = mad(v4508, v4568, v4544);
                v4620 = mad(v4510, v4569, v4546);
                float v4621 = abs(v4618);
                float v4622 = abs(v4619);
                v4623 = max(v4621, v4622);
                if (v4433) {
                    _t42 = 4626u;
                } else {
                    _t42 = 4625u;
                }
            }
            if (_t42 == 4625u)
            {
                v4647 = v4623;
                _t42 = 4646u;
            }
            if (_t42 == 4626u)
            {
                float v4627 = (-0.5f + v4620);
                float v4628 = abs(v4627);
                float v4629 = (-0.400000006f + v4628);
                float v4634 = max(0.0f, v4629);
                float v4635 = (5.00000048f * v4634);
                bool v4636 = (v4634 == 0.0f);
                float v4637 = (v4636 ? 0.0f : v4635);
                float v4645 = max(v4637, v4623);
                v4647 = v4645;
                _t42 = 4646u;
            }
            if (_t42 == 4646u)
            {
                uint v4648 = (2u | v4617);
                bool v4649 = (v4438 > v4647);
                v4650 = (v4649 ? v4648 : v4617);
                v4651 = mad(v4515, v4567, v4551);
                v4652 = mad(v4517, v4568, v4553);
                v4653 = mad(v4519, v4569, v4555);
                float v4654 = abs(v4651);
                float v4655 = abs(v4652);
                v4656 = max(v4654, v4655);
                if (v4433) {
                    _t42 = 4659u;
                } else {
                    _t42 = 4658u;
                }
            }
            if (_t42 == 4658u)
            {
                v4680 = v4656;
                _t42 = 4679u;
            }
            if (_t42 == 4659u)
            {
                float v4660 = (-0.5f + v4653);
                float v4661 = abs(v4660);
                float v4662 = (-0.400000006f + v4661);
                float v4667 = max(0.0f, v4662);
                float v4668 = (5.00000048f * v4667);
                bool v4669 = (v4667 == 0.0f);
                float v4670 = (v4669 ? 0.0f : v4668);
                float v4678 = max(v4670, v4656);
                v4680 = v4678;
                _t42 = 4679u;
            }
            if (_t42 == 4679u)
            {
                uint v4681 = (4u | v4650);
                bool v4682 = (v4438 > v4680);
                v4683 = (v4682 ? v4681 : v4650);
                v4684 = mad(v4526, v4568, v4562);
                v4685 = mad(v4524, v4567, v4560);
                v4686 = mad(v4528, v4569, v4564);
                float v4687 = abs(v4685);
                float v4688 = abs(v4684);
                v4689 = max(v4687, v4688);
                if (v4433) {
                    _t42 = 4692u;
                } else {
                    _t42 = 4691u;
                }
            }
            if (_t42 == 4691u)
            {
                v4713 = v4689;
                _t42 = 4712u;
            }
            if (_t42 == 4692u)
            {
                float v4693 = (-0.5f + v4686);
                float v4694 = abs(v4693);
                float v4695 = (-0.400000006f + v4694);
                float v4700 = max(0.0f, v4695);
                float v4701 = (5.00000048f * v4700);
                bool v4702 = (v4700 == 0.0f);
                float v4703 = (v4702 ? 0.0f : v4701);
                float v4711 = max(v4703, v4689);
                v4713 = v4711;
                _t42 = 4712u;
            }
            if (_t42 == 4712u)
            {
                uint v4714 = firstbitlow(v4683);
                v4715 = (1u == v4714);
                v4716 = (2u == v4714);
                v4717 = (3u == v4714);
                float v4718 = float(int(v4714));
                float v4719 = (v4715 ? v4619 : v4574);
                float v4720 = (v4715 ? v4618 : v4573);
                float v4721 = (v4715 ? v4620 : v4575);
                float v4722 = (0.5f + v4718);
                float v4723 = (v4716 ? v4652 : v4719);
                float v4724 = (v4716 ? v4651 : v4720);
                v4725 = (v4716 ? v4653 : v4721);
                float v4726 = (v4717 ? v4684 : v4723);
                v4727 = (v4717 ? v4685 : v4724);
                v4728 = (v4717 ? v4686 : v4725);
                float v4729 = (v4722 + v4726);
                v4730 = (0.5f + v4727);
                float v4731 = (0.25f * v4729);
                bool v4732 = (v4729 == 0.0f);
                v4733 = (v4732 ? 0.0f : v4731);
                v4734 = (1.0f < v4572);
                if (v4734) {
                    _t42 = 4736u;
                } else {
                    _t42 = 4735u;
                }
            }
            if (_t42 == 4735u)
            {
                float _t443 = v4602;
                float _t444 = v4725;
                float _t445 = v4727;
                float _t446 = v4572;
                float _t447 = v4533;
                float _t448 = v4535;
                float _t449 = v4647;
                float _t450 = v4713;
                float _t451 = v4680;
                float _t452 = v4730;
                float _t453 = v4733;
                float _t454 = v4728;
                v5428 = _t443;
                v5429 = _t444;
                v5430 = _t445;
                v5431 = _t446;
                v5432 = _t447;
                v5433 = _t448;
                v5434 = _t449;
                v5435 = _t450;
                v5436 = _t451;
                v5437 = _t452;
                v5438 = _t453;
                v5439 = _t454;
                _t42 = 5427u;
            }
            if (_t42 == 4736u)
            {
                float v4737 = (v1289 + v1285);
                float v4738 = mad(v1285, v409, v639);
                float v4739 = mad(v1285, v410, v596);
                float v4740 = mad(v1285, v411, v598);
                v4741 = (1.0f / v4572);
                float v4742 = mad(v4737, v409, v639);
                float v4743 = mad(v4737, v410, v596);
                float v4744 = (v517 + v4738);
                float v4745 = mad(v4737, v411, v598);
                float v4746 = (v519 + v4739);
                float v4747 = (v517 + v4742);
                float v4748 = (v519 + v4743);
                float v4749 = (v521 + v4745);
                float v4750 = (v521 + v4740);
                float v4755 = (v897 * v4741);
                float v4759 = (v4444 * v4744);
                float v4762 = (v4446 * v4744);
                float v4765 = (v4448 * v4744);
                float v4766 = (v4444 * v4747);
                bool v4767 = (v4747 == 0.0f);
                bool v4768 = (v4478 || v4767);
                float v4769 = (v4768 ? 0.0f : v4766);
                float v4770 = (v4446 * v4747);
                bool v4771 = (v4482 || v4767);
                float v4772 = (v4771 ? 0.0f : v4770);
                float v4773 = (v4448 * v4747);
                bool v4774 = (v4486 || v4767);
                float v4775 = (v4774 ? 0.0f : v4773);
                float v4776 = mad(v4453, v4746, v4759);
                float v4777 = mad(v4455, v4746, v4762);
                float v4778 = mad(v4453, v4748, v4769);
                float v4779 = mad(v4455, v4748, v4772);
                float v4780 = mad(v4457, v4746, v4765);
                float v4781 = mad(v4457, v4748, v4775);
                float v4782 = mad(v4462, v4750, v4776);
                float v4783 = mad(v4462, v4749, v4778);
                float v4784 = mad(v4464, v4750, v4777);
                float v4785 = mad(v4464, v4749, v4779);
                float v4786 = (-1.0f + v897);
                float v4787 = mad(v4466, v4749, v4781);
                float v4788 = mad(v4466, v4750, v4780);
                v4789 = (v4783 - v4782);
                v4790 = (v4785 - v4784);
                v4791 = (v4786 + v4572);
                v4792 = (v4787 - v4788);
                v4793 = mad(v4755, v4789, v4782);
                v4794 = mad(v4755, v4790, v4784);
                float v4798 = (v4791 * v4741);
                v4799 = mad(v4755, v4792, v4788);
                v4800 = mad(v4497, v4793, v4533);
                v4801 = mad(v4499, v4794, v4535);
                v4802 = mad(v4798, v4789, v4782);
                v4803 = mad(v4798, v4790, v4784);
                v4804 = mad(v4798, v4792, v4788);
                v4805 = mad(v4501, v4799, v4537);
                float v4806 = abs(v4800);
                float v4807 = abs(v4801);
                v4808 = max(v4806, v4807);
                if (v4433) {
                    _t42 = 4811u;
                } else {
                    _t42 = 4810u;
                }
            }
            if (_t42 == 4810u)
            {
                v4832 = v4808;
                _t42 = 4831u;
            }
            if (_t42 == 4811u)
            {
                float v4812 = (-0.5f + v4805);
                float v4813 = abs(v4812);
                float v4814 = (-0.400000006f + v4813);
                float v4819 = max(0.0f, v4814);
                float v4820 = (5.00000048f * v4819);
                bool v4821 = (v4819 == 0.0f);
                float v4822 = (v4821 ? 0.0f : v4820);
                float v4830 = max(v4822, v4808);
                v4832 = v4830;
                _t42 = 4831u;
            }
            if (_t42 == 4831u)
            {
                bool v4833 = (v4438 > v4832);
                if (v4833) {
                    _t42 = 4835u;
                } else {
                    _t42 = 4834u;
                }
            }
            if (_t42 == 4834u)
            {
                v4847 = 8u;
                _t42 = 4846u;
            }
            if (_t42 == 4835u)
            {
                uint v4839 = (v147 + 1324u);
                float4 v4840 = float4(asfloat(h_ByteAddressBuffer(v137).Load(v4839)), 0.0f, 0.0f, 0.0f);
                float v4841 = v4840.x;
                float v4842 = WaveReadLaneFirst(v4841);
                uint v4843 = asuint(v4842);
                bool v4844 = (v4843 == 1065353216u);
                uint v4845 = (v4844 ? 9u : 8u);
                v4847 = v4845;
                _t42 = 4846u;
            }
            if (_t42 == 4846u)
            {
                v4848 = mad(v4506, v4793, v4542);
                v4849 = mad(v4508, v4794, v4544);
                v4850 = mad(v4510, v4799, v4546);
                float v4851 = abs(v4848);
                float v4852 = abs(v4849);
                v4853 = max(v4851, v4852);
                if (v4433) {
                    _t42 = 4856u;
                } else {
                    _t42 = 4855u;
                }
            }
            if (_t42 == 4855u)
            {
                v4877 = v4853;
                _t42 = 4876u;
            }
            if (_t42 == 4856u)
            {
                float v4857 = (-0.5f + v4850);
                float v4858 = abs(v4857);
                float v4859 = (-0.400000006f + v4858);
                float v4864 = max(0.0f, v4859);
                float v4865 = (5.00000048f * v4864);
                bool v4866 = (v4864 == 0.0f);
                float v4867 = (v4866 ? 0.0f : v4865);
                float v4875 = max(v4867, v4853);
                v4877 = v4875;
                _t42 = 4876u;
            }
            if (_t42 == 4876u)
            {
                uint v4878 = (2u | v4847);
                bool v4879 = (v4438 > v4877);
                v4880 = (v4879 ? v4878 : v4847);
                v4881 = mad(v4515, v4793, v4551);
                v4882 = mad(v4517, v4794, v4553);
                v4883 = mad(v4519, v4799, v4555);
                float v4884 = abs(v4881);
                float v4885 = abs(v4882);
                v4886 = max(v4884, v4885);
                if (v4433) {
                    _t42 = 4889u;
                } else {
                    _t42 = 4888u;
                }
            }
            if (_t42 == 4888u)
            {
                v4910 = v4886;
                _t42 = 4909u;
            }
            if (_t42 == 4889u)
            {
                float v4890 = (-0.5f + v4883);
                float v4891 = abs(v4890);
                float v4892 = (-0.400000006f + v4891);
                float v4897 = max(0.0f, v4892);
                float v4898 = (5.00000048f * v4897);
                bool v4899 = (v4897 == 0.0f);
                float v4900 = (v4899 ? 0.0f : v4898);
                float v4908 = max(v4900, v4886);
                v4910 = v4908;
                _t42 = 4909u;
            }
            if (_t42 == 4909u)
            {
                uint v4911 = (4u | v4880);
                bool v4912 = (v4438 > v4910);
                v4913 = (v4912 ? v4911 : v4880);
                v4914 = mad(v4524, v4793, v4560);
                v4915 = mad(v4526, v4794, v4562);
                v4916 = mad(v4528, v4799, v4564);
                float v4917 = abs(v4914);
                float v4918 = abs(v4915);
                v4919 = max(v4917, v4918);
                if (v4433) {
                    _t42 = 4922u;
                } else {
                    _t42 = 4921u;
                }
            }
            if (_t42 == 4921u)
            {
                v4943 = v4919;
                _t42 = 4942u;
            }
            if (_t42 == 4922u)
            {
                float v4923 = (-0.5f + v4916);
                float v4924 = abs(v4923);
                float v4925 = (-0.400000006f + v4924);
                float v4930 = max(0.0f, v4925);
                float v4931 = (5.00000048f * v4930);
                bool v4932 = (v4930 == 0.0f);
                float v4933 = (v4932 ? 0.0f : v4931);
                float v4941 = max(v4933, v4919);
                v4943 = v4941;
                _t42 = 4942u;
            }
            if (_t42 == 4942u)
            {
                v4944 = firstbitlow(v4913);
                v4945 = (1u == v4944);
                v4946 = (2u == v4944);
                v4947 = (3u == v4944);
                float v4948 = (v4945 ? v4849 : v4801);
                float v4949 = (v4945 ? v4848 : v4800);
                float v4950 = float(int(v4944));
                float v4951 = (v4945 ? v4850 : v4805);
                float v4952 = (v4946 ? v4882 : v4948);
                float v4953 = (v4946 ? v4881 : v4949);
                float v4954 = (0.5f + v4950);
                float v4955 = (v4946 ? v4883 : v4951);
                float v4956 = (v4947 ? v4915 : v4952);
                float v4957 = (v4947 ? v4914 : v4953);
                v4958 = mad(v4497, v4802, v4533);
                v4959 = mad(v4499, v4803, v4535);
                v4960 = (v4954 + v4956);
                v4961 = (v4947 ? v4916 : v4955);
                v4962 = mad(v4501, v4804, v4537);
                v4963 = (0.5f + v4957);
                float v4964 = abs(v4958);
                float v4965 = abs(v4959);
                v4966 = max(v4964, v4965);
                float v4968 = (0.25f * v4960);
                bool v4969 = (v4960 == 0.0f);
                v4970 = (v4969 ? 0.0f : v4968);
                if (v4433) {
                    _t42 = 4972u;
                } else {
                    _t42 = 4971u;
                }
            }
            if (_t42 == 4971u)
            {
                v4993 = v4966;
                _t42 = 4992u;
            }
            if (_t42 == 4972u)
            {
                float v4973 = (-0.5f + v4962);
                float v4974 = abs(v4973);
                float v4975 = (-0.400000006f + v4974);
                float v4980 = max(0.0f, v4975);
                float v4981 = (5.00000048f * v4980);
                bool v4982 = (v4980 == 0.0f);
                float v4983 = (v4982 ? 0.0f : v4981);
                float v4991 = max(v4983, v4966);
                v4993 = v4991;
                _t42 = 4992u;
            }
            if (_t42 == 4992u)
            {
                bool v4994 = (v4438 > v4993);
                if (v4994) {
                    _t42 = 4996u;
                } else {
                    _t42 = 4995u;
                }
            }
            if (_t42 == 4995u)
            {
                v5008 = 8u;
                _t42 = 5007u;
            }
            if (_t42 == 4996u)
            {
                uint v5000 = (v147 + 1324u);
                float4 v5001 = float4(asfloat(h_ByteAddressBuffer(v137).Load(v5000)), 0.0f, 0.0f, 0.0f);
                float v5002 = v5001.x;
                float v5003 = WaveReadLaneFirst(v5002);
                uint v5004 = asuint(v5003);
                bool v5005 = (v5004 == 1065353216u);
                uint v5006 = (v5005 ? 9u : 8u);
                v5008 = v5006;
                _t42 = 5007u;
            }
            if (_t42 == 5007u)
            {
                v5009 = mad(v4506, v4802, v4542);
                v5010 = mad(v4508, v4803, v4544);
                v5011 = mad(v4510, v4804, v4546);
                float v5012 = abs(v5009);
                float v5013 = abs(v5010);
                v5014 = max(v5012, v5013);
                if (v4433) {
                    _t42 = 5017u;
                } else {
                    _t42 = 5016u;
                }
            }
            if (_t42 == 5016u)
            {
                v5038 = v5014;
                _t42 = 5037u;
            }
            if (_t42 == 5017u)
            {
                float v5018 = (-0.5f + v5011);
                float v5019 = abs(v5018);
                float v5020 = (-0.400000006f + v5019);
                float v5025 = max(0.0f, v5020);
                float v5026 = (5.00000048f * v5025);
                bool v5027 = (v5025 == 0.0f);
                float v5028 = (v5027 ? 0.0f : v5026);
                float v5036 = max(v5028, v5014);
                v5038 = v5036;
                _t42 = 5037u;
            }
            if (_t42 == 5037u)
            {
                bool v5039 = (v4438 > v5038);
                uint v5040 = (2u | v5008);
                v5041 = (v5039 ? v5040 : v5008);
                v5042 = mad(v4515, v4802, v4551);
                v5043 = mad(v4517, v4803, v4553);
                v5044 = mad(v4519, v4804, v4555);
                float v5045 = abs(v5042);
                float v5046 = abs(v5043);
                v5047 = max(v5045, v5046);
                if (v4433) {
                    _t42 = 5050u;
                } else {
                    _t42 = 5049u;
                }
            }
            if (_t42 == 5049u)
            {
                v5071 = v5047;
                _t42 = 5070u;
            }
            if (_t42 == 5050u)
            {
                float v5051 = (-0.5f + v5044);
                float v5052 = abs(v5051);
                float v5053 = (-0.400000006f + v5052);
                float v5058 = max(0.0f, v5053);
                float v5059 = (5.00000048f * v5058);
                bool v5060 = (v5058 == 0.0f);
                float v5061 = (v5060 ? 0.0f : v5059);
                float v5069 = max(v5061, v5047);
                v5071 = v5069;
                _t42 = 5070u;
            }
            if (_t42 == 5070u)
            {
                uint v5072 = (4u | v5041);
                bool v5073 = (v4438 > v5071);
                uint v5074 = (v5073 ? v5072 : v5041);
                bool v5075 = (0.0f > v4961);
                v5076 = firstbitlow(v5074);
                bool v5077 = (1u == v5076);
                bool v5078 = (2u == v5076);
                bool v5079 = (3u == v5076);
                float v5080 = (v5077 ? v5010 : v4959);
                float v5081 = (v5077 ? v5009 : v4958);
                float v5082 = float(int(v5076));
                float v5083 = mad(v4526, v4803, v4562);
                float v5084 = (v5077 ? v5011 : v4962);
                float v5085 = (v5078 ? v5043 : v5080);
                float v5086 = mad(v4524, v4802, v4560);
                float v5087 = (v5078 ? v5042 : v5081);
                float v5088 = (0.5f + v5082);
                float v5089 = (v5078 ? v5044 : v5084);
                float v5090 = (v5079 ? v5083 : v5085);
                float v5091 = mad(v4528, v4804, v4564);
                float v5092 = (v5079 ? v5086 : v5087);
                v5093 = (v5088 + v5090);
                v5094 = (v5079 ? v5091 : v5089);
                v5095 = (0.5f + v5092);
                float v5096 = (0.25f * v5093);
                bool v5097 = (v5093 == 0.0f);
                v5098 = (v5097 ? 0.0f : v5096);
                bool v5099 = (!(1.0f < v4961));
                bool v5100 = (v5075 ? false : v5099);
                float v5101 = (v4945 ? v4877 : v4832);
                float v5102 = (v4946 ? v4910 : v5101);
                float v5103 = (v4947 ? v4943 : v5102);
                float v5104 = abs(v5103);
                bool v5105 = (v5104 <= 0.5f);
                uint v5106 = (v5105 ? 4294967295u : 0u);
                uint v5107 = (v5100 ? v5106 : 0u);
                bool v5108 = (4294967295u == v5107);
                if (v5108) {
                    _t42 = 5110u;
                } else {
                    _t42 = 5109u;
                }
            }
            if (_t42 == 5109u)
            {
                float _t455 = v3896;
                float _t456 = v3896;
                float _t457 = v3896;
                float _t458 = v4791;
                float _t459 = v4730;
                float _t460 = v4733;
                float _t461 = v4728;
                v5420 = _t455;
                v5421 = _t456;
                v5422 = _t457;
                v5423 = _t458;
                v5424 = _t459;
                v5425 = _t460;
                v5426 = _t461;
                _t42 = 5419u;
            }
            if (_t42 == 5110u)
            {
                float v5117 = WaveReadLaneFirst(asfloat(h_t252_7));
                uint v5118 = asuint(v5117);
                uint v5119 = min(v5118, NULL_SLOT);
                float4 v5124 = h_Texture2D_float4(v5119).SampleLevel(s6, float2(v4730, v4733), 0.0f);
                float v5125 = v5124.x;
                bool v5126 = (v5125 < v4728);
                if (v5126) {
                    _t42 = 5128u;
                } else {
                    _t42 = 5127u;
                }
            }
            if (_t42 == 5127u)
            {
                float _t462 = 1.0f;
                float _t463 = 1.0f;
                float _t464 = 1.0f;
                v5145 = _t462;
                v5146 = _t463;
                v5147 = _t464;
                _t42 = 5144u;
            }
            if (_t42 == 5128u)
            {
                float v5135 = WaveReadLaneFirst(asfloat(h_t252_4));
                uint v5136 = asuint(v5135);
                uint v5137 = min(v5136, NULL_SLOT);
                float4 v5140 = h_Texture2D_float4(v5137).SampleLevel(s0, float2(v4730, v4733), 0.0f);
                float v5141 = v5140.x;
                float v5142 = v5140.y;
                float v5143 = v5140.z;
                float _t465 = v5141;
                float _t466 = v5142;
                float _t467 = v5143;
                v5145 = _t465;
                v5146 = _t466;
                v5147 = _t467;
                _t42 = 5144u;
            }
            if (_t42 == 5144u)
            {
                v5148 = (-1.0f + v4572);
                v5149 = (1.0f < v5148);
                float v5156 = WaveReadLaneFirst(asfloat(h_t252_22));
                uint v5157 = asuint(v5156);
                v5158 = min(v5157, NULL_SLOT);
                float4 v5163 = float4(h_Texture2D_float4(v5158).SampleCmpLevelZero(s7, float2(v4963, v4970), v4961), 0.0f, 0.0f, 0.0f);
                v5164 = v5163.x;
                v5165 = (v4944 == v5076);
                if (v5165) {
                    _t42 = 5167u;
                } else {
                    _t42 = 5166u;
                }
            }
            if (_t42 == 5166u)
            {
                float _t468 = v4533;
                float _t469 = v4535;
                float _t470 = v4537;
                float _t471 = v4793;
                float _t472 = v4791;
                float _t473 = v5164;
                v5208 = _t468;
                v5209 = _t469;
                v5210 = _t470;
                v5211 = _t471;
                v5212 = _t472;
                v5213 = _t473;
                _t42 = 5207u;
            }
            if (_t42 == 5167u)
            {
                if (v5149) {
                    _t42 = 5169u;
                } else {
                    _t42 = 5168u;
                }
            }
            if (_t42 == 5168u)
            {
                float _t474 = v4535;
                float _t475 = v4537;
                float _t476 = v4793;
                float _t477 = v4791;
                float _t478 = v5164;
                v5199 = _t474;
                v5200 = _t475;
                v5201 = _t476;
                v5202 = _t477;
                v5203 = _t478;
                _t42 = 5198u;
            }
            if (_t42 == 5169u)
            {
                uint _t479 = 0u;
                float _t480 = 1.0f;
                float _t481 = v5164;
                v5171 = _t479;
                v5172 = _t480;
                v5173 = _t481;
                _t42 = 5170u;
            }
            if (_t42 == 5170u)
            {
                uint _t482 = 0u;
                for (;;)
                {
                    float v5174 = (1.0f / v5148);
                    float v5175 = (v5093 - v4960);
                    float v5176 = (v5095 - v4963);
                    v5177 = (v5094 - v4961);
                    float v5178 = (0.25f * v5175);
                    bool v5179 = (v5175 == 0.0f);
                    float v5180 = (v5179 ? 0.0f : v5178);
                    float v5181 = (v5172 * v5174);
                    bool v5182 = (v5172 == 0.0f);
                    bool v5183 = (v5174 == 0.0f);
                    bool v5184 = (v5182 || v5183);
                    float v5185 = (v5184 ? 0.0f : v5181);
                    v5186 = (1.0f + v5172);
                    v5187 = mad(v5185, v5176, v4963);
                    v5188 = mad(v5180, v5185, v4970);
                    float v5189 = mad(v5185, v5177, v4961);
                    float4 v5190 = float4(h_Texture2D_float4(v5158).SampleCmpLevelZero(s7, float2(v5187, v5188), v5189), 0.0f, 0.0f, 0.0f);
                    float v5191 = v5190.x;
                    v5192 = (v5191 + v5173);
                    bool v5193 = (v5186 >= v5148);
                    if (v5193) {
                        break;
                    } else {
                        _t482 = 5194u;
                    }
                    if (_t482 == 5194u)
                    {
                        uint v5195 = (v5171 + 1u);
                        bool v5196 = (v5195 < 65536u);
                        if (v5196) {
                            uint _t483 = v5195;
                            float _t484 = v5186;
                            float _t485 = v5192;
                            v5171 = _t483;
                            v5172 = _t484;
                            v5173 = _t485;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t42 = 5197u;
            }
            if (_t42 == 5197u)
            {
                float _t486 = v5188;
                float _t487 = v5187;
                float _t488 = v5177;
                float _t489 = v5186;
                float _t490 = v5192;
                v5199 = _t486;
                v5200 = _t487;
                v5201 = _t488;
                v5202 = _t489;
                v5203 = _t490;
                _t42 = 5198u;
            }
            if (_t42 == 5198u)
            {
                float4 v5204 = float4(h_Texture2D_float4(v5158).SampleCmpLevelZero(s7, float2(v5095, v5098), v5094), 0.0f, 0.0f, 0.0f);
                float v5205 = v5204.x;
                float v5206 = (v5205 + v5203);
                float _t491 = v5206;
                float _t492 = v5199;
                float _t493 = v5200;
                float _t494 = v5201;
                float _t495 = v5202;
                float _t496 = v5203;
                v5208 = _t491;
                v5209 = _t492;
                v5210 = _t493;
                v5211 = _t494;
                v5212 = _t495;
                v5213 = _t496;
                _t42 = 5207u;
            }
            if (_t42 == 5207u)
            {
                if (v5165) {
                    _t42 = 5397u;
                } else {
                    _t42 = 5214u;
                }
            }
            if (_t42 == 5214u)
            {
                if (v5149) {
                    _t42 = 5216u;
                } else {
                    _t42 = 5215u;
                }
            }
            if (_t42 == 5215u)
            {
                float _t497 = v5213;
                float _t498 = v4728;
                v5392 = _t497;
                v5393 = _t498;
                _t42 = 5391u;
            }
            if (_t42 == 5216u)
            {
                uint _t499 = 0u;
                float _t500 = v5213;
                float _t501 = 1.0f;
                v5218 = _t499;
                v5219 = _t500;
                v5220 = _t501;
                _t42 = 5217u;
            }
            if (_t42 == 5217u)
            {
                uint _t502 = 0u;
                for (;;)
                {
                    float v5221 = (v5212 - v897);
                    float v5222 = (1.0f / v5148);
                    float v5226 = (v5221 * v4741);
                    float v5227 = (v5220 * v5222);
                    bool v5228 = (v5220 == 0.0f);
                    bool v5229 = (v5222 == 0.0f);
                    bool v5230 = (v5228 || v5229);
                    float v5231 = (v5230 ? 0.0f : v5227);
                    float v5232 = (v4789 * v5226);
                    bool v5233 = (v4789 == 0.0f);
                    bool v5234 = (v5226 == 0.0f);
                    bool v5235 = (v5233 || v5234);
                    float v5236 = (v5235 ? 0.0f : v5232);
                    float v5237 = (v4790 * v5226);
                    bool v5238 = (v4790 == 0.0f);
                    bool v5239 = (v5238 || v5234);
                    float v5240 = (v5239 ? 0.0f : v5237);
                    float v5241 = (v4792 * v5226);
                    bool v5242 = (v4792 == 0.0f);
                    bool v5243 = (v5242 || v5234);
                    float v5244 = (v5243 ? 0.0f : v5241);
                    v5245 = mad(v5231, v5236, v5211);
                    v5246 = mad(v5231, v5240, v4794);
                    v5247 = mad(v5231, v5244, v4799);
                    v5248 = mad(v4497, v5245, v5208);
                    v5249 = mad(v4499, v5246, v5209);
                    v5250 = mad(v4501, v5247, v5210);
                    float v5251 = abs(v5248);
                    float v5252 = abs(v5249);
                    v5253 = max(v5251, v5252);
                    if (v4433) {
                        _t502 = 5256u;
                    } else {
                        _t502 = 5255u;
                    }
                    if (_t502 == 5255u)
                    {
                        v5277 = v5253;
                        _t502 = 5276u;
                    }
                    if (_t502 == 5256u)
                    {
                        float v5257 = (-0.5f + v5250);
                        float v5258 = abs(v5257);
                        float v5259 = (-0.400000006f + v5258);
                        float v5264 = max(0.0f, v5259);
                        float v5265 = (5.00000048f * v5264);
                        bool v5266 = (v5264 == 0.0f);
                        float v5267 = (v5266 ? 0.0f : v5265);
                        float v5275 = max(v5267, v5253);
                        v5277 = v5275;
                        _t502 = 5276u;
                    }
                    if (_t502 == 5276u)
                    {
                        bool v5278 = (v4438 > v5277);
                        if (v5278) {
                            _t502 = 5280u;
                        } else {
                            _t502 = 5279u;
                        }
                    }
                    if (_t502 == 5279u)
                    {
                        v5292 = 8u;
                        _t502 = 5291u;
                    }
                    if (_t502 == 5280u)
                    {
                        uint v5284 = (v147 + 1324u);
                        float4 v5285 = float4(asfloat(h_ByteAddressBuffer(v137).Load(v5284)), 0.0f, 0.0f, 0.0f);
                        float v5286 = v5285.x;
                        float v5287 = WaveReadLaneFirst(v5286);
                        uint v5288 = asuint(v5287);
                        bool v5289 = (v5288 == 1065353216u);
                        uint v5290 = (v5289 ? 9u : 8u);
                        v5292 = v5290;
                        _t502 = 5291u;
                    }
                    if (_t502 == 5291u)
                    {
                        v5293 = mad(v4506, v5245, v4542);
                        v5294 = mad(v4508, v5246, v4544);
                        v5295 = mad(v4510, v5247, v4546);
                        float v5296 = abs(v5293);
                        float v5297 = abs(v5294);
                        v5298 = max(v5296, v5297);
                        if (v4433) {
                            _t502 = 5301u;
                        } else {
                            _t502 = 5300u;
                        }
                    }
                    if (_t502 == 5300u)
                    {
                        v5322 = v5298;
                        _t502 = 5321u;
                    }
                    if (_t502 == 5301u)
                    {
                        float v5302 = (-0.5f + v5295);
                        float v5303 = abs(v5302);
                        float v5304 = (-0.400000006f + v5303);
                        float v5309 = max(0.0f, v5304);
                        float v5310 = (5.00000048f * v5309);
                        bool v5311 = (v5309 == 0.0f);
                        float v5312 = (v5311 ? 0.0f : v5310);
                        float v5320 = max(v5312, v5298);
                        v5322 = v5320;
                        _t502 = 5321u;
                    }
                    if (_t502 == 5321u)
                    {
                        uint v5323 = (2u | v5292);
                        bool v5324 = (v4438 > v5322);
                        v5325 = (v5324 ? v5323 : v5292);
                        v5326 = mad(v4515, v5245, v4551);
                        v5327 = mad(v4517, v5246, v4553);
                        v5328 = mad(v4519, v5247, v4555);
                        float v5329 = abs(v5326);
                        float v5330 = abs(v5327);
                        v5331 = max(v5329, v5330);
                        if (v4433) {
                            _t502 = 5334u;
                        } else {
                            _t502 = 5333u;
                        }
                    }
                    if (_t502 == 5333u)
                    {
                        v5355 = v5331;
                        _t502 = 5354u;
                    }
                    if (_t502 == 5334u)
                    {
                        float v5335 = (-0.5f + v5328);
                        float v5336 = abs(v5335);
                        float v5337 = (-0.400000006f + v5336);
                        float v5342 = max(0.0f, v5337);
                        float v5343 = (5.00000048f * v5342);
                        bool v5344 = (v5342 == 0.0f);
                        float v5345 = (v5344 ? 0.0f : v5343);
                        float v5353 = max(v5345, v5331);
                        v5355 = v5353;
                        _t502 = 5354u;
                    }
                    if (_t502 == 5354u)
                    {
                        uint v5356 = (4u | v5325);
                        bool v5357 = (v4438 > v5355);
                        uint v5358 = (v5357 ? v5356 : v5325);
                        v5359 = (1.0f + v5220);
                        uint v5360 = firstbitlow(v5358);
                        bool v5361 = (1u == v5360);
                        bool v5362 = (2u == v5360);
                        bool v5363 = (3u == v5360);
                        float v5364 = (v5361 ? v5294 : v5249);
                        float v5365 = (v5361 ? v5293 : v5248);
                        float v5366 = float(int(v5360));
                        float v5367 = mad(v4526, v5246, v4562);
                        float v5368 = (v5361 ? v5295 : v5250);
                        float v5369 = (v5362 ? v5327 : v5364);
                        float v5370 = mad(v4524, v5245, v4560);
                        float v5371 = (v5362 ? v5326 : v5365);
                        float v5372 = (0.5f + v5366);
                        float v5373 = (v5362 ? v5328 : v5368);
                        float v5374 = (v5363 ? v5367 : v5369);
                        float v5375 = mad(v4528, v5247, v4564);
                        float v5376 = (v5363 ? v5370 : v5371);
                        float v5377 = (v5372 + v5374);
                        float v5378 = (v5363 ? v5375 : v5373);
                        float v5379 = (0.5f + v5376);
                        float v5380 = (0.25f * v5377);
                        bool v5381 = (v5377 == 0.0f);
                        float v5382 = (v5381 ? 0.0f : v5380);
                        float4 v5383 = float4(h_Texture2D_float4(v5158).SampleCmpLevelZero(s7, float2(v5379, v5382), v5378), 0.0f, 0.0f, 0.0f);
                        v5384 = v5383.x;
                        v5385 = (v5384 + v5219);
                        bool v5386 = (v5359 >= v5148);
                        if (v5386) {
                            break;
                        } else {
                            _t502 = 5387u;
                        }
                    }
                    if (_t502 == 5387u)
                    {
                        uint v5388 = (v5218 + 1u);
                        bool v5389 = (v5388 < 65536u);
                        if (v5389) {
                            uint _t503 = v5388;
                            float _t504 = v5385;
                            float _t505 = v5359;
                            v5218 = _t503;
                            v5219 = _t504;
                            v5220 = _t505;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t42 = 5390u;
            }
            if (_t42 == 5390u)
            {
                float _t506 = v5385;
                float _t507 = v5384;
                v5392 = _t506;
                v5393 = _t507;
                _t42 = 5391u;
            }
            if (_t42 == 5391u)
            {
                float4 v5394 = float4(h_Texture2D_float4(v5158).SampleCmpLevelZero(s7, float2(v5095, v5098), v5094), 0.0f, 0.0f, 0.0f);
                float v5395 = v5394.x;
                float v5396 = (v5395 + v5392);
                float _t508 = v5396;
                float _t509 = v5392;
                float _t510 = v5393;
                v5399 = _t508;
                v5400 = _t509;
                v5401 = _t510;
                _t42 = 5398u;
            }
            if (_t42 == 5397u)
            {
                float _t511 = v5208;
                float _t512 = v5213;
                float _t513 = v4728;
                v5399 = _t511;
                v5400 = _t512;
                v5401 = _t513;
                _t42 = 5398u;
            }
            if (_t42 == 5398u)
            {
                float v5405 = (v5399 * v4741);
                float v5410 = (v5405 * v5145);
                float v5414 = (v5405 * v5146);
                float v5418 = (v5405 * v5147);
                float _t514 = v5410;
                float _t515 = v5414;
                float _t516 = v5418;
                float _t517 = v5212;
                float _t518 = v5400;
                float _t519 = v5148;
                float _t520 = v5401;
                v5420 = _t514;
                v5421 = _t515;
                v5422 = _t516;
                v5423 = _t517;
                v5424 = _t518;
                v5425 = _t519;
                v5426 = _t520;
                _t42 = 5419u;
            }
            if (_t42 == 5419u)
            {
                float _t521 = v5420;
                float _t522 = v5421;
                float _t523 = v5422;
                float _t524 = v5421;
                float _t525 = v5420;
                float _t526 = v5422;
                float _t527 = v5423;
                float _t528 = v4789;
                float _t529 = v4799;
                float _t530 = v5424;
                float _t531 = v5425;
                float _t532 = v5426;
                v5428 = _t521;
                v5429 = _t522;
                v5430 = _t523;
                v5431 = _t524;
                v5432 = _t525;
                v5433 = _t526;
                v5434 = _t527;
                v5435 = _t528;
                v5436 = _t529;
                v5437 = _t530;
                v5438 = _t531;
                v5439 = _t532;
                _t42 = 5427u;
            }
            if (_t42 == 5427u)
            {
                if (v4734) {
                    _t42 = 5547u;
                } else {
                    _t42 = 5440u;
                }
            }
            if (_t42 == 5440u)
            {
                bool v5441 = (1.0f < v5439);
                bool v5442 = (!(0.0f > v5439));
                bool v5443 = (v5441 ? false : v5442);
                float v5444 = (v4715 ? v5434 : v5428);
                float v5445 = (v4716 ? v5436 : v5444);
                float v5446 = (v4717 ? v5435 : v5445);
                float v5447 = abs(v5446);
                bool v5448 = (v5447 <= 0.5f);
                uint v5449 = (v5448 ? 4294967295u : 0u);
                uint v5450 = (v5443 ? v5449 : 0u);
                bool v5451 = (4294967295u == v5450);
                if (v5451) {
                    _t42 = 5453u;
                } else {
                    _t42 = 5452u;
                }
            }
            if (_t42 == 5452u)
            {
                float _t533 = v3896;
                float _t534 = v3896;
                float _t535 = v3896;
                float _t536 = v3896;
                float _t537 = v3896;
                float _t538 = v3896;
                v5549 = _t533;
                v5550 = _t534;
                v5551 = _t535;
                v5552 = _t536;
                v5553 = _t537;
                v5554 = _t538;
                _t42 = 5548u;
            }
            if (_t42 == 5453u)
            {
                float v5460 = WaveReadLaneFirst(asfloat(h_t252_13));
                uint v5461 = asuint(v5460);
                uint v5462 = min(v5461, NULL_SLOT);
                float4 v5467 = h_Texture2D_float4(v5462).SampleLevel(s6, float2(v5437, v5438), 0.0f);
                v5468 = v5467.x;
                float v5469 = v5467.y;
                bool v5470 = (v5439 <= v5469);
                if (v5470) {
                    _t42 = 5472u;
                } else {
                    _t42 = 5471u;
                }
            }
            if (_t42 == 5471u)
            {
                float _t539 = 0.0f;
                float _t540 = 0.0f;
                float _t541 = 0.0f;
                v5544 = _t539;
                v5545 = _t540;
                v5546 = _t541;
                _t42 = 5543u;
            }
            if (_t42 == 5472u)
            {
                float v5479 = WaveReadLaneFirst(asfloat(h_t252_7));
                uint v5480 = asuint(v5479);
                uint v5481 = min(v5480, NULL_SLOT);
                float4 v5484 = h_Texture2D_float4(v5481).SampleLevel(s6, float2(v5437, v5438), 0.0f);
                float v5485 = v5484.x;
                bool v5486 = (v5485 < v5439);
                if (v5486) {
                    _t42 = 5488u;
                } else {
                    _t42 = 5487u;
                }
            }
            if (_t42 == 5487u)
            {
                float _t542 = 1.0f;
                float _t543 = 1.0f;
                float _t544 = 1.0f;
                v5505 = _t542;
                v5506 = _t543;
                v5507 = _t544;
                _t42 = 5504u;
            }
            if (_t42 == 5488u)
            {
                float v5495 = WaveReadLaneFirst(asfloat(h_t252_4));
                uint v5496 = asuint(v5495);
                uint v5497 = min(v5496, NULL_SLOT);
                float4 v5500 = h_Texture2D_float4(v5497).SampleLevel(s0, float2(v5437, v5438), 0.0f);
                float v5501 = v5500.x;
                float v5502 = v5500.y;
                float v5503 = v5500.z;
                float _t545 = v5501;
                float _t546 = v5502;
                float _t547 = v5503;
                v5505 = _t545;
                v5506 = _t546;
                v5507 = _t547;
                _t42 = 5504u;
            }
            if (_t42 == 5504u)
            {
                bool v5508 = (v5439 >= v5468);
                if (v5508) {
                    _t42 = 5510u;
                } else {
                    _t42 = 5509u;
                }
            }
            if (_t42 == 5509u)
            {
                float _t548 = v5505;
                float _t549 = v5506;
                float _t550 = v5507;
                v5540 = _t548;
                v5541 = _t549;
                v5542 = _t550;
                _t42 = 5539u;
            }
            if (_t42 == 5510u)
            {
                float v5517 = WaveReadLaneFirst(asfloat(h_t252_22));
                uint v5518 = asuint(v5517);
                uint v5519 = min(v5518, NULL_SLOT);
                float4 v5524 = float4(h_Texture2D_float4(v5519).SampleCmpLevelZero(s7, float2(v5437, v5438), v5439), 0.0f, 0.0f, 0.0f);
                float v5525 = v5524.x;
                float v5530 = (v5525 * v5505);
                float v5534 = (v5525 * v5506);
                float v5538 = (v5525 * v5507);
                float _t551 = v5530;
                float _t552 = v5534;
                float _t553 = v5538;
                v5540 = _t551;
                v5541 = _t552;
                v5542 = _t553;
                _t42 = 5539u;
            }
            if (_t42 == 5539u)
            {
                float _t554 = v5540;
                float _t555 = v5541;
                float _t556 = v5542;
                v5544 = _t554;
                v5545 = _t555;
                v5546 = _t556;
                _t42 = 5543u;
            }
            if (_t42 == 5543u)
            {
                float _t557 = v5544;
                float _t558 = v5545;
                float _t559 = v5546;
                float _t560 = v5545;
                float _t561 = v5544;
                float _t562 = v5546;
                v5549 = _t557;
                v5550 = _t558;
                v5551 = _t559;
                v5552 = _t560;
                v5553 = _t561;
                v5554 = _t562;
                _t42 = 5548u;
            }
            if (_t42 == 5547u)
            {
                float _t563 = v5428;
                float _t564 = v5429;
                float _t565 = v5430;
                float _t566 = v5431;
                float _t567 = v5432;
                float _t568 = v5433;
                v5549 = _t563;
                v5550 = _t564;
                v5551 = _t565;
                v5552 = _t566;
                v5553 = _t567;
                v5554 = _t568;
                _t42 = 5548u;
            }
            if (_t42 == 5548u)
            {
                float _t569 = v5549;
                float _t570 = v5550;
                float _t571 = v5551;
                float _t572 = v5552;
                float _t573 = v5553;
                float _t574 = v5554;
                v5557 = _t569;
                v5558 = _t570;
                v5559 = _t571;
                v5560 = _t572;
                v5561 = _t573;
                v5562 = _t574;
                _t42 = 5556u;
            }
            if (_t42 == 5555u)
            {
                float _t575 = 1.0f;
                float _t576 = 1.0f;
                float _t577 = 1.0f;
                float _t578 = v4357;
                float _t579 = v4357;
                float _t580 = v4357;
                v5557 = _t575;
                v5558 = _t576;
                v5559 = _t577;
                v5560 = _t578;
                v5561 = _t579;
                v5562 = _t580;
                _t42 = 5556u;
            }
            if (_t42 == 5556u)
            {
                float v5563 = (0.000125000006f * v1300);
                v5564 = (v1300 == 0.0f);
                float v5565 = (v5564 ? 0.0f : v5563);
                float v5566 = (v5560 - v4357);
                float v5567 = (v5561 - v4357);
                float v5568 = (v5562 - v4357);
                float v5569 = log2(v5565);
                v5570 = mad(v990, v5566, v4357);
                uint v5574 = (v544 + 1024u);
                float2 _cl8 = asfloat(h_ByteAddressBuffer(v534).Load2(v5574));
                float v5576 = _cl8.x;
                float v5577 = WaveReadLaneFirst(v5576);
                float v5583 = _cl8.y;
                float v5584 = WaveReadLaneFirst(v5583);
                float v5591 = WaveReadLaneFirst(asfloat(h_t252_10));
                uint v5592 = asuint(v5591);
                uint v5593 = (v5592 >> 31u);
                bool v5594 = (v5593 != 0u);
                uint v5595 = (v5594 ? HEAP_VIEW_SLOT : v5592);
                uint v5596 = (v5592 << 4u);
                v5597 = min(v5595, NULL_SLOT);
                float v5605 = WaveReadLaneFirst(asfloat(h_t253_31));
                uint v5606 = asuint(v5605);
                v5607 = (v5594 ? v5596 : v5606);
                uint v5611 = (v5607 + 8u);
                float4 v5612 = float4(asfloat(h_ByteAddressBuffer(v5597).Load(v5611)), 0.0f, 0.0f, 0.0f);
                float v5613 = v5612.x;
                v5614 = WaveReadLaneFirst(v5613);
                uint v5618 = (v544 + 1996u);
                float3 _cl9 = asfloat(h_ByteAddressBuffer(v534).Load3(v5618));
                float v5620 = _cl9.x;
                float v5621 = WaveReadLaneFirst(v5620);
                float v5627 = _cl9.y;
                float v5628 = WaveReadLaneFirst(v5627);
                float v5634 = _cl9.z;
                float v5635 = WaveReadLaneFirst(v5634);
                float v5636 = (0.25f * v5569);
                bool v5637 = (v5569 == 0.0f);
                float v5638 = (v5637 ? 0.0f : v5636);
                float v5639 = exp2(v5638);
                float v5640 = mad(v5635, v2926, v5621);
                float v5641 = mad(v5635, v2925, v5628);
                float v5648 = WaveReadLaneFirst(asfloat(h_t252_26));
                uint v5649 = asuint(v5648);
                uint v5650 = min(v5649, NULL_SLOT);
                float4 v5653 = h_Texture2DArray_float4(v5650).SampleLevel(s0, float3(v5640, v5641, 0.0f), 0.0f);
                float v5654 = v5653.x;
                float v5655 = v5653.y;
                float v5656 = v5653.z;
                float v5663 = WaveReadLaneFirst(asfloat(h_t252_2));
                uint v5664 = asuint(v5663);
                uint v5665 = min(v5664, NULL_SLOT);
                float4 v5668 = h_Texture2DArray_float4(v5665).SampleLevel(s0, float3(v5640, v5641, 0.0f), 0.0f);
                float v5669 = v5668.x;
                float v5670 = v5668.y;
                float v5671 = v5668.z;
                float v5678 = WaveReadLaneFirst(asfloat(h_t252_21));
                uint v5679 = asuint(v5678);
                uint v5680 = (v5679 >> 31u);
                bool v5681 = (v5680 != 0u);
                uint v5682 = (v5681 ? HEAP_VIEW_SLOT : v5679);
                uint v5683 = (v5679 << 4u);
                uint v5684 = min(v5682, NULL_SLOT);
                float v5692 = WaveReadLaneFirst(asfloat(h_t253_32));
                uint v5693 = asuint(v5692);
                uint v5694 = (v5681 ? v5683 : v5693);
                uint v5698 = (v5694 + 144u);
                float4 _cl10 = asfloat(h_ByteAddressBuffer(v5684).Load4(v5698));
                float v5700 = _cl10.x;
                v5701 = WaveReadLaneFirst(v5700);
                float v5707 = _cl10.y;
                v5708 = WaveReadLaneFirst(v5707);
                float v5714 = _cl10.z;
                v5715 = WaveReadLaneFirst(v5714);
                float v5721 = _cl10.w;
                float v5722 = WaveReadLaneFirst(v5721);
                float v5729 = WaveReadLaneFirst(asfloat(h_t252_18));
                uint v5730 = asuint(v5729);
                uint v5731 = min(v5730, NULL_SLOT);
                float4 v5734 = h_Texture1D_float4(v5731).SampleLevel(s0, v5639, 0.0f);
                float v5735 = v5734.x;
                float v5736 = v5734.y;
                float v5737 = v5734.z;
                uint v5738 = (v31 + 1104u);
                uint v5739 = min(v5738, 2147483584u);
                float4 v5740 = asfloat(h_ByteAddressBuffer(v32).Load4(v5739));
                float v5741 = v5740.x;
                float v5742 = WaveReadLaneFirst(v5741);
                float v5743 = v5740.y;
                float v5744 = WaveReadLaneFirst(v5743);
                float v5745 = v5740.z;
                float v5746 = WaveReadLaneFirst(v5745);
                float v5747 = v5740.w;
                v5748 = WaveReadLaneFirst(v5747);
                uint v5749 = (v31 + 2144u);
                uint v5750 = min(v5749, 2147483584u);
                float4 v5751 = asfloat(h_ByteAddressBuffer(v32).Load4(v5750));
                float v5752 = v5751.w;
                float v5753 = WaveReadLaneFirst(v5752);
                float v5759 = WaveReadLaneFirst(asfloat(h_t252_0));
                uint v5760 = asuint(v5759);
                uint v5761 = (v5760 >> 31u);
                bool v5762 = (v5761 != 0u);
                uint v5763 = (v5762 ? HEAP_VIEW_SLOT : v5760);
                uint v5764 = (v5760 << 4u);
                uint v5765 = min(v5763, NULL_SLOT);
                float v5773 = WaveReadLaneFirst(asfloat(h_t253_30));
                uint v5774 = asuint(v5773);
                uint v5775 = (v5762 ? v5764 : v5774);
                uint v5779 = (v5775 + 328u);
                float3 _cl11 = asfloat(h_ByteAddressBuffer(v5765).Load3(v5779));
                float v5781 = _cl11.x;
                float v5782 = WaveReadLaneFirst(v5781);
                float v5788 = _cl11.y;
                float v5789 = WaveReadLaneFirst(v5788);
                float v5795 = _cl11.z;
                float v5796 = WaveReadLaneFirst(v5795);
                float v5797 = (v5789 + -1.0f);
                float v5798 = (v5796 + -1.0f);
                v5799 = mad(v5797, v3880, 1.0f);
                v5800 = mad(v5798, v3880, 1.0f);
                float v5801 = (v5655 - v5670);
                float v5802 = (v5654 - v5669);
                float v5805 = (0.886227548f * v5670);
                float v5806 = (v5656 - v5671);
                float v5807 = (v5753 * v1300);
                bool v5808 = (v5753 == 0.0f);
                bool v5809 = (v5808 || v5564);
                float v5810 = (v5809 ? 0.0f : v5807);
                float v5811 = saturate(v5810);
                float v5814 = (0.886227548f * v5801);
                float v5817 = (0.886227548f * v5669);
                float v5822 = (v5614 * v5805);
                float v5825 = (0.886227548f * v5802);
                float v5828 = (0.886227548f * v5806);
                float v5832 = (v5614 * v5814);
                float v5836 = (v5614 * v5817);
                float v5839 = (0.886227548f * v5671);
                float v5843 = (v5614 * v5825);
                float v5844 = (v5782 + -1.0f);
                v5845 = mad(v5832, v5811, v5822);
                float v5849 = (v5614 * v5828);
                float v5853 = (v5614 * v5839);
                v5854 = mad(v5843, v5811, v5836);
                v5855 = mad(v5844, v3880, 1.0f);
                float v5856 = (v5845 * v3896);
                bool v5857 = (v5845 == 0.0f);
                bool v5858 = (v5857 || v4355);
                v5859 = (v5858 ? 0.0f : v5856);
                float v5860 = mad(v5584, v1290, 1.0f);
                v5861 = mad(v5849, v5811, v5853);
                float v5862 = (v5854 * v3896);
                bool v5863 = (v5854 == 0.0f);
                bool v5864 = (v5863 || v4355);
                v5865 = (v5864 ? 0.0f : v5862);
                uint v5869 = (v5694 + 240u);
                float4 v5870 = float4(asfloat(h_ByteAddressBuffer(v5684).Load(v5869)), 0.0f, 0.0f, 0.0f);
                float v5871 = v5870.x;
                v5872 = WaveReadLaneFirst(v5871);
                float v5873 = (v5859 * v5859);
                float v5874 = log2(v5860);
                float v5875 = (v5861 * v3896);
                bool v5876 = (v5861 == 0.0f);
                bool v5877 = (v5876 || v4355);
                v5878 = (v5877 ? 0.0f : v5875);
                v5881 = (v5855 == 0.0f);
                float v5883 = (v5742 * v5855);
                v5886 = (v5800 == 0.0f);
                float v5888 = (v5746 * v5800);
                float v5889 = mad(v5865, v5865, v5873);
                v5892 = (v5799 == 0.0f);
                float v5894 = (v5744 * v5799);
                v5899 = (v5883 * v5735);
                v5904 = (v5888 * v5737);
                float v5905 = mad(v5878, v5878, v5889);
                v5910 = (v5894 * v5736);
                float v5911 = (v5577 * v5874);
                bool v5912 = (v5577 == 0.0f);
                bool v5913 = (v5874 == 0.0f);
                bool v5914 = (v5912 || v5913);
                v5915 = (v5914 ? 0.0f : v5911);
                v5916 = mad(v990, v5568, v4357);
                v5917 = mad(v990, v5567, v4357);
                v5918 = sqrt(v5905);
                v5921 = (v5904 == 0.0f);
                v5923 = (v5722 * v5904);
                v5925 = (v5910 == 0.0f);
                v5927 = (v5722 * v5910);
                v5929 = (v5899 == 0.0f);
                v5931 = (v5722 * v5899);
                bool v5932 = (1.0f > v5915);
                if (v5932) {
                    _t42 = 5934u;
                } else {
                    _t42 = 5933u;
                }
            }
            if (_t42 == 5933u)
            {
                float _t581 = v5859;
                float _t582 = v5865;
                float _t583 = v5878;
                v6032 = _t581;
                v6033 = _t582;
                v6034 = _t583;
                _t42 = 6031u;
            }
            if (_t42 == 5934u)
            {
                uint v5935 = min(v5607, 2147483584u);
                float4 v5936 = float4(asfloat(h_ByteAddressBuffer(v5597).Load(v5935)), 0.0f, 0.0f, 0.0f);
                float v5937 = v5936.x;
                float v5938 = WaveReadLaneFirst(v5937);
                uint v5942 = (v544 + 1012u);
                float4 v5943 = float4(asfloat(h_ByteAddressBuffer(v534).Load(v5942)), 0.0f, 0.0f, 0.0f);
                float v5944 = v5943.x;
                float v5945 = WaveReadLaneFirst(v5944);
                uint v5946 = asuint(v5945);
                float v5947 = float(v5946);
                float v5948 = (1.0f / v5947);
                float v5949 = (v5915 - v5948);
                float v5951 = (-0.949999988f + v5915);
                float v5955 = max(0.0f, v5949);
                float v5956 = (19.9999962f * v5951);
                bool v5957 = (v5951 == 0.0f);
                float v5958 = (v5957 ? 0.0f : v5956);
                float v5959 = saturate(v5958);
                float v5966 = WaveReadLaneFirst(asfloat(h_t252_14));
                uint v5967 = asuint(v5966);
                uint v5968 = min(v5967, NULL_SLOT);
                float4 v5971 = h_Texture3D_float4(v5968).SampleLevel(s0, float3(v349, v332, v5955), 0.0f);
                float v5972 = v5971.x;
                float v5973 = v5971.y;
                float v5974 = v5971.z;
                float v5977 = (0.886227548f * v5974);
                float v5981 = (0.886227548f * v5973);
                float v5985 = (0.886227548f * v5972);
                float v5990 = max(0.0f, v5977);
                float v5994 = max(0.0f, v5981);
                float v5998 = max(0.0f, v5985);
                float v5999 = (asfloat(0x80000000u) - v5938);
                float v6000 = mad(v5999, v5990, v5861);
                float v6005 = (v5938 * v5990);
                float v6006 = mad(v5999, v5994, v5845);
                float v6010 = (v5938 * v5994);
                float v6011 = mad(v5999, v5998, v5854);
                float v6015 = (v5938 * v5998);
                float v6016 = mad(v6000, v5959, v6005);
                float v6017 = mad(v6006, v5959, v6010);
                float v6018 = mad(v6011, v5959, v6015);
                float v6019 = (v6016 * v3896);
                bool v6020 = (v6016 == 0.0f);
                bool v6021 = (v6020 || v4355);
                float v6022 = (v6021 ? 0.0f : v6019);
                float v6023 = (v6017 * v3896);
                bool v6024 = (v6017 == 0.0f);
                bool v6025 = (v6024 || v4355);
                float v6026 = (v6025 ? 0.0f : v6023);
                float v6027 = (v6018 * v3896);
                bool v6028 = (v6018 == 0.0f);
                bool v6029 = (v6028 || v4355);
                float v6030 = (v6029 ? 0.0f : v6027);
                float _t584 = v6026;
                float _t585 = v6030;
                float _t586 = v6022;
                v6032 = _t584;
                v6033 = _t585;
                v6034 = _t586;
                _t42 = 6031u;
            }
            if (_t42 == 6031u)
            {
                v6035 = (0.0f < v2667);
                uint v6036 = (v31 + 2576u);
                uint v6037 = min(v6036, 2147483584u);
                float4 v6038 = asfloat(h_ByteAddressBuffer(v32).Load4(v6037));
                float v6039 = v6038.z;
                float v6040 = WaveReadLaneFirst(v6039);
                v6043 = (v2914 == 0.0f);
                float v6045 = (v6040 * v2914);
                float v6046 = (v6045 * v6032);
                bool v6047 = (v6045 == 0.0f);
                bool v6048 = (v6032 == 0.0f);
                bool v6049 = (v6047 || v6048);
                v6050 = (v6049 ? 0.0f : v6046);
                float v6051 = (v6045 * v6033);
                bool v6052 = (v6033 == 0.0f);
                bool v6053 = (v6047 || v6052);
                v6054 = (v6053 ? 0.0f : v6051);
                float v6055 = (v6045 * v6034);
                bool v6056 = (v6034 == 0.0f);
                bool v6057 = (v6047 || v6056);
                v6058 = (v6057 ? 0.0f : v6055);
                float v6059 = (v1618 * v6050);
                bool v6060 = (v1618 == 0.0f);
                bool v6061 = (v6050 == 0.0f);
                bool v6062 = (v6060 || v6061);
                v6063 = (v6062 ? 0.0f : v6059);
                float v6064 = (v1618 * v6054);
                bool v6065 = (v6054 == 0.0f);
                bool v6066 = (v6060 || v6065);
                v6067 = (v6066 ? 0.0f : v6064);
                float v6068 = (v1618 * v6058);
                bool v6069 = (v6058 == 0.0f);
                bool v6070 = (v6060 || v6069);
                v6071 = (v6070 ? 0.0f : v6068);
                if (v6035) {
                    _t42 = 6073u;
                } else {
                    _t42 = 6072u;
                }
            }
            if (_t42 == 6072u)
            {
                float _t587 = 0.0f;
                float _t588 = 0.0f;
                float _t589 = 0.0f;
                v6111 = _t587;
                v6112 = _t588;
                v6113 = _t589;
                _t42 = 6110u;
            }
            if (_t42 == 6073u)
            {
                uint v6074 = (v31 + 1008u);
                uint v6075 = min(v6074, 2147483584u);
                float4 v6076 = asfloat(h_ByteAddressBuffer(v32).Load4(v6075));
                float v6077 = v6076.x;
                float v6078 = WaveReadLaneFirst(v6077);
                float v6079 = mad(v6078, v1299, 0.5f);
                float v6080 = mad(v6078, v1298, 0.5f);
                float v6087 = WaveReadLaneFirst(asfloat(h_t252_20));
                uint v6088 = asuint(v6087);
                uint v6089 = min(v6088, NULL_SLOT);
                float4 v6094 = h_Texture3D_float4(v6089).SampleLevel(s2, float3(v6079, v6080, v1326), 0.0f);
                float v6095 = v6094.x;
                float v6096 = v6094.y;
                float v6097 = v6094.z;
                float v6101 = (v5614 * v6095);
                float v6105 = (v5614 * v6096);
                float v6109 = (v5614 * v6097);
                float _t590 = v6109;
                float _t591 = v6105;
                float _t592 = v6101;
                v6111 = _t590;
                v6112 = _t591;
                v6113 = _t592;
                _t42 = 6110u;
            }
            if (_t42 == 6110u)
            {
                v6114 = asfloat(v4187);
                v6115 = asfloat(v4186);
                v6116 = asfloat(v4185);
                float v6123 = max(v6114, v6115);
                float v6131 = max(v6123, v6116);
                uint v6132 = (v31 + 2368u);
                uint v6133 = min(v6132, 2147483584u);
                float4 v6134 = asfloat(h_ByteAddressBuffer(v32).Load4(v6133));
                float v6135 = v6134.z;
                float v6136 = WaveReadLaneFirst(v6135);
                float v6137 = v6134.w;
                v6138 = WaveReadLaneFirst(v6137);
                float v6139 = mad(v6136, v6131, -1.0f);
                float v6142 = (v6139 * -2.0f);
                float v6143 = saturate(v6142);
                float v6144 = (v6143 * v3891);
                bool v6145 = (v6143 == 0.0f);
                bool v6146 = (v3891 == 0.0f);
                bool v6147 = (v6145 || v6146);
                float v6148 = (v6147 ? 0.0f : v6144);
                float v6149 = mad(v6148, v6148, 1.0f);
                float v6150 = mad(v1072, v6148, v6149);
                float v6151 = (asfloat(0x80000000u) - v6148);
                float v6152 = mad(v6151, v6148, 1.0f);
                float v6153 = log2(v6150);
                float v6154 = (1.5f * v6153);
                bool v6155 = (v6153 == 0.0f);
                float v6156 = (v6155 ? 0.0f : v6154);
                float v6157 = exp2(v6156);
                float v6158 = (1.0f / v6157);
                float v6159 = (v6152 * v6158);
                bool v6160 = (v6152 == 0.0f);
                bool v6161 = (v6158 == 0.0f);
                bool v6162 = (v6160 || v6161);
                float v6163 = (v6162 ? 0.0f : v6159);
                float v6164 = (0.0795774683f * v6163);
                bool v6165 = (v6163 == 0.0f);
                v6166 = (v6165 ? 0.0f : v6164);
                bool v6167 = (0.0f < v3916);
                if (v6167) {
                    _t42 = 6169u;
                } else {
                    _t42 = 6168u;
                }
            }
            if (_t42 == 6168u)
            {
                float _t593 = 0.0f;
                float _t594 = 0.0f;
                float _t595 = 0.0f;
                v6191 = _t593;
                v6192 = _t594;
                v6193 = _t595;
                _t42 = 6190u;
            }
            if (_t42 == 6169u)
            {
                float v6170 = (0.3125f * v3921);
                bool v6171 = (v3921 == 0.0f);
                float v6172 = (v6171 ? 0.0f : v6170);
                float4 v6173 = h_Texture2D_float4(v1104).SampleLevel(s0, float2(v6172, v1217), 0.0f);
                float v6174 = v6173.x;
                float v6175 = v6173.y;
                float v6176 = v6173.z;
                float v6177 = (v6174 * v3916);
                bool v6178 = (v6174 == 0.0f);
                bool v6179 = (v3916 == 0.0f);
                bool v6180 = (v6178 || v6179);
                float v6181 = (v6180 ? 0.0f : v6177);
                float v6182 = (v6175 * v3916);
                bool v6183 = (v6175 == 0.0f);
                bool v6184 = (v6183 || v6179);
                float v6185 = (v6184 ? 0.0f : v6182);
                float v6186 = (v6176 * v3916);
                bool v6187 = (v6176 == 0.0f);
                bool v6188 = (v6187 || v6179);
                float v6189 = (v6188 ? 0.0f : v6186);
                float _t596 = v6189;
                float _t597 = v6185;
                float _t598 = v6181;
                v6191 = _t596;
                v6192 = _t597;
                v6193 = _t598;
                _t42 = 6190u;
            }
            if (_t42 == 6190u)
            {
                bool v6194 = (0.0f < v3926);
                float v6197 = (1.25f * v1326);
                float v6198 = saturate(v6197);
                float v6199 = (v6194 ? v6198 : v1326);
                float v6200 = (v1245 * v3926);
                bool v6201 = (v1245 == 0.0f);
                bool v6202 = (v3926 == 0.0f);
                bool v6203 = (v6201 || v6202);
                float v6204 = (v6203 ? 0.0f : v6200);
                float v6205 = (v6194 ? v6204 : v3916);
                float v6206 = (v1249 * v3926);
                bool v6207 = (v1249 == 0.0f);
                bool v6208 = (v6207 || v6202);
                float v6209 = (v6208 ? 0.0f : v6206);
                float v6210 = (v6194 ? v6209 : v3921);
                float v6211 = (v1253 * v3926);
                bool v6212 = (v1253 == 0.0f);
                bool v6213 = (v6212 || v6202);
                float v6214 = (v6213 ? 0.0f : v6211);
                float v6215 = (v6194 ? v6214 : v3926);
                float v6216 = mad(v6205, v6199, v6193);
                float v6217 = (v6194 ? v6216 : v6193);
                float v6218 = mad(v6210, v6199, v6192);
                float v6219 = (v6194 ? v6218 : v6192);
                float v6220 = mad(v6215, v6199, v6191);
                float v6221 = (v6194 ? v6220 : v6191);
                float v6222 = (v5917 * v4364);
                v6223 = (v5917 == 0.0f);
                bool v6224 = (v4364 == 0.0f);
                bool v6225 = (v6223 || v6224);
                float v6226 = (v6225 ? 0.0f : v6222);
                float v6227 = (v4364 + -0.5f);
                float v6228 = (v6227 * 2.0f);
                float v6229 = saturate(v6228);
                float v6230 = (v5570 * v4364);
                v6231 = (v5570 == 0.0f);
                bool v6232 = (v6231 || v6224);
                float v6233 = (v6232 ? 0.0f : v6230);
                float v6234 = (v2914 * v1213);
                bool v6235 = (v1213 == 0.0f);
                bool v6236 = (v6043 || v6235);
                float v6237 = (v6236 ? 0.0f : v6234);
                float v6238 = (v6226 * v5899);
                bool v6239 = (v6226 == 0.0f);
                bool v6240 = (v6239 || v5929);
                float v6241 = (v6240 ? 0.0f : v6238);
                float v6242 = (v6229 * v6217);
                bool v6243 = (v6229 == 0.0f);
                bool v6244 = (v6217 == 0.0f);
                bool v6245 = (v6243 || v6244);
                v6246 = (v6245 ? 0.0f : v6242);
                float v6247 = (v6233 * v5910);
                bool v6248 = (v6233 == 0.0f);
                bool v6249 = (v6248 || v5925);
                float v6250 = (v6249 ? 0.0f : v6247);
                float v6251 = mad(v6229, v6217, v6166);
                float v6252 = mad(v6229, v6219, v6166);
                float v6253 = (v5872 * v6241);
                bool v6254 = (v5872 == 0.0f);
                bool v6255 = (v6241 == 0.0f);
                bool v6256 = (v6254 || v6255);
                float v6257 = (v6256 ? 0.0f : v6253);
                float v6258 = (v6229 * v6219);
                bool v6259 = (v6219 == 0.0f);
                bool v6260 = (v6243 || v6259);
                v6261 = (v6260 ? 0.0f : v6258);
                float v6262 = (v6229 * v6221);
                bool v6263 = (v6221 == 0.0f);
                bool v6264 = (v6243 || v6263);
                v6265 = (v6264 ? 0.0f : v6262);
                float v6266 = mad(v6229, v6221, v6166);
                float v6267 = (v6237 * v5917);
                bool v6268 = (v6237 == 0.0f);
                bool v6269 = (v6268 || v6223);
                float v6270 = (v6269 ? 0.0f : v6267);
                float v6271 = (v6257 * v6251);
                bool v6272 = (v6257 == 0.0f);
                bool v6273 = (v6251 == 0.0f);
                bool v6274 = (v6272 || v6273);
                v6275 = (v6274 ? 0.0f : v6271);
                float v6276 = (v6237 * v5570);
                bool v6277 = (v6268 || v6231);
                float v6278 = (v6277 ? 0.0f : v6276);
                float v6279 = (v5872 * v6250);
                bool v6280 = (v6250 == 0.0f);
                bool v6281 = (v6254 || v6280);
                float v6282 = (v6281 ? 0.0f : v6279);
                float v6283 = (v6237 * v5916);
                v6284 = (v5916 == 0.0f);
                bool v6285 = (v6268 || v6284);
                float v6286 = (v6285 ? 0.0f : v6283);
                float v6287 = (v6270 * v5855);
                bool v6288 = (v6270 == 0.0f);
                bool v6289 = (v6288 || v5881);
                float v6290 = (v6289 ? 0.0f : v6287);
                float v6291 = (v5916 * v4364);
                bool v6292 = (v6284 || v6224);
                float v6293 = (v6292 ? 0.0f : v6291);
                float v6294 = (v6278 * v5799);
                bool v6295 = (v6278 == 0.0f);
                bool v6296 = (v6295 || v5892);
                float v6297 = (v6296 ? 0.0f : v6294);
                float v6298 = (v6282 * v6252);
                bool v6299 = (v6282 == 0.0f);
                bool v6300 = (v6252 == 0.0f);
                bool v6301 = (v6299 || v6300);
                v6302 = (v6301 ? 0.0f : v6298);
                float v6303 = (v6286 * v5800);
                bool v6304 = (v6286 == 0.0f);
                bool v6305 = (v6304 || v5886);
                float v6306 = (v6305 ? 0.0f : v6303);
                float v6307 = (v6290 * v5918);
                bool v6308 = (v6290 == 0.0f);
                bool v6309 = (v5918 == 0.0f);
                bool v6310 = (v6308 || v6309);
                float v6311 = (v6310 ? 0.0f : v6307);
                float v6312 = (v6293 * v5904);
                bool v6313 = (v6293 == 0.0f);
                bool v6314 = (v6313 || v5921);
                float v6315 = (v6314 ? 0.0f : v6312);
                float v6316 = (1.0f - v4364);
                float v6317 = (v6297 * v5918);
                bool v6318 = (v6297 == 0.0f);
                bool v6319 = (v6318 || v6309);
                float v6320 = (v6319 ? 0.0f : v6317);
                float v6321 = (v6306 * v5918);
                bool v6322 = (v6306 == 0.0f);
                bool v6323 = (v6322 || v6309);
                float v6324 = (v6323 ? 0.0f : v6321);
                float v6325 = (v5701 * v6311);
                bool v6326 = (v5701 == 0.0f);
                bool v6327 = (v6311 == 0.0f);
                bool v6328 = (v6326 || v6327);
                v6329 = (v6328 ? 0.0f : v6325);
                float v6330 = mad(0.5f, v6316, v4364);
                float v6331 = (v5872 * v6315);
                bool v6332 = (v6315 == 0.0f);
                bool v6333 = (v6254 || v6332);
                float v6334 = (v6333 ? 0.0f : v6331);
                float v6335 = (v5708 * v6320);
                bool v6336 = (v5708 == 0.0f);
                bool v6337 = (v6320 == 0.0f);
                bool v6338 = (v6336 || v6337);
                v6339 = (v6338 ? 0.0f : v6335);
                float v6340 = (v5715 * v6324);
                bool v6341 = (v5715 == 0.0f);
                bool v6342 = (v6324 == 0.0f);
                bool v6343 = (v6341 || v6342);
                v6344 = (v6343 ? 0.0f : v6340);
                float v6345 = (v6329 * v6330);
                v6346 = (v6329 == 0.0f);
                bool v6347 = (v6330 == 0.0f);
                bool v6348 = (v6346 || v6347);
                v6349 = (v6348 ? 0.0f : v6345);
                float v6350 = (v6334 * v6266);
                bool v6351 = (v6334 == 0.0f);
                bool v6352 = (v6266 == 0.0f);
                bool v6353 = (v6351 || v6352);
                v6354 = (v6353 ? 0.0f : v6350);
                float v6355 = (v6339 * v6330);
                v6356 = (v6339 == 0.0f);
                bool v6357 = (v6356 || v6347);
                v6358 = (v6357 ? 0.0f : v6355);
                float v6359 = (v6344 * v6330);
                v6360 = (v6344 == 0.0f);
                bool v6361 = (v6360 || v6347);
                v6362 = (v6361 ? 0.0f : v6359);
                if (v6035) {
                    _t42 = 6364u;
                } else {
                    _t42 = 6363u;
                }
            }
            if (_t42 == 6363u)
            {
                float _t599 = 0.0f;
                float _t600 = 0.0f;
                float _t601 = 0.0f;
                v7441 = _t599;
                v7442 = _t600;
                v7443 = _t601;
                _t42 = 7440u;
            }
            if (_t42 == 6364u)
            {
                float v6365 = asfloat(v1274);
                float v6366 = asfloat(v1275);
                float v6367 = asfloat(v1276);
                float v6374 = max(v6365, v6366);
                float v6382 = max(v6374, v6367);
                float v6383 = (asfloat(0x80000000u) - v1290);
                float v6384 = (0.000199999995f * v6383);
                bool v6385 = (v6383 == 0.0f);
                float v6386 = (v6385 ? 0.0f : v6384);
                float v6387 = (v6386 + 1.0f);
                float v6388 = saturate(v6387);
                float v6389 = sqrt(v6382);
                float v6392 = (8.0f * v6388);
                float v6393 = (v6392 * v6389);
                bool v6394 = (v6392 == 0.0f);
                bool v6395 = (v6389 == 0.0f);
                bool v6396 = (v6394 || v6395);
                float v6397 = (v6396 ? 0.0f : v6393);
                float v6398 = max(4.0f, v6397);
                v6399 = uint(int(v6398));
                bool v6400 = (int(0u) < int(v6399));
                if (v6400) {
                    _t42 = 6402u;
                } else {
                    _t42 = 6401u;
                }
            }
            if (_t42 == 6401u)
            {
                float _t602 = 1.0f;
                float _t603 = 1.0f;
                float _t604 = 1.0f;
                v7242 = _t602;
                v7243 = _t603;
                v7244 = _t604;
                _t42 = 7241u;
            }
            if (_t42 == 6402u)
            {
                uint v6403 = (v31 + 1184u);
                uint v6404 = min(v6403, 2147483584u);
                float4 v6405 = asfloat(h_ByteAddressBuffer(v32).Load4(v6404));
                float v6406 = v6405.x;
                v6407 = WaveReadLaneFirst(v6406);
                float v6408 = v6405.y;
                v6409 = WaveReadLaneFirst(v6408);
                float v6410 = v6405.z;
                v6411 = WaveReadLaneFirst(v6410);
                uint v6412 = (v31 + 3072u);
                uint v6413 = min(v6412, 2147483584u);
                float4 v6414 = asfloat(h_ByteAddressBuffer(v32).Load4(v6413));
                float v6415 = v6414.x;
                v6416 = WaveReadLaneFirst(v6415);
                uint v6417 = (v31 + 3184u);
                uint v6418 = min(v6417, 2147483584u);
                float4 v6419 = asfloat(h_ByteAddressBuffer(v32).Load4(v6418));
                float v6420 = v6419.x;
                v6421 = WaveReadLaneFirst(v6420);
                uint v6422 = (v31 + 3296u);
                uint v6423 = min(v6422, 2147483584u);
                float4 v6424 = asfloat(h_ByteAddressBuffer(v32).Load4(v6423));
                float v6425 = v6424.x;
                v6426 = WaveReadLaneFirst(v6425);
                uint v6427 = (v31 + 3408u);
                uint v6428 = min(v6427, 2147483584u);
                float4 v6429 = asfloat(h_ByteAddressBuffer(v32).Load4(v6428));
                float v6430 = v6429.x;
                v6431 = WaveReadLaneFirst(v6430);
                uint _t605 = 0u;
                uint _t606 = 0u;
                float _t607 = 1.0f;
                float _t608 = 1.0f;
                float _t609 = 1.0f;
                float _t610 = 0.0f;
                v6433 = _t605;
                v6434 = _t606;
                v6435 = _t607;
                v6436 = _t608;
                v6437 = _t609;
                v6438 = _t610;
                _t42 = 6432u;
            }
            if (_t42 == 6432u)
            {
                uint _t611 = 0u;
                uint _t612 = 0u;
                for (;;)
                {
                    float v6439 = float(int(v6434));
                    float v6440 = (0.5f + v6439);
                    float v6441 = float(int(v6399));
                    float v6442 = (1.0f / v6441);
                    float v6443 = (v6440 * v6442);
                    bool v6444 = (v6440 == 0.0f);
                    bool v6445 = (v6442 == 0.0f);
                    bool v6446 = (v6444 || v6445);
                    float v6447 = (v6446 ? 0.0f : v6443);
                    float v6448 = (v6447 * v6447);
                    float v6449 = (500.0f * v6448);
                    bool v6450 = (v6448 == 0.0f);
                    v6451 = (v6450 ? 0.0f : v6449);
                    v6452 = mad(v6409, v6451, v1298);
                    v6453 = mad(v6407, v6451, v1299);
                    float v6454 = (v6452 - v558);
                    float v6455 = (v6453 - v551);
                    float v6456 = (v6454 * v6454);
                    v6457 = mad(v6411, v6451, v1300);
                    float v6458 = mad(v6455, v6455, v6456);
                    float v6459 = (v574 + v6457);
                    float v6460 = mad(v6459, v6459, v6458);
                    float v6461 = sqrt(v6460);
                    float v6462 = (v6461 - v574);
                    float v6463 = (v6462 - v563);
                    float v6464 = (v6463 * v567);
                    bool v6465 = (v6463 == 0.0f);
                    bool v6466 = (v6465 || v1323);
                    float v6467 = (v6466 ? 0.0f : v6464);
                    v6468 = saturate(v6467);
                    bool v6469 = (1.0f > v6468);
                    bool v6470 = (!(0.0f < v6468));
                    bool v6471 = (v6469 ? v6470 : true);
                    if (v6471) {
                        _t612 = 7188u;
                    } else {
                        _t612 = 6472u;
                    }
                    if (_t612 == 6472u)
                    {
                        uint v6473 = (v31 + 1008u);
                        uint v6474 = min(v6473, 2147483584u);
                        float4 v6475 = asfloat(h_ByteAddressBuffer(v32).Load4(v6474));
                        float v6476 = v6475.x;
                        float v6477 = WaveReadLaneFirst(v6476);
                        float v6478 = mad(v6477, v6453, 0.5f);
                        float v6479 = mad(v6477, v6452, 0.5f);
                        float v6486 = WaveReadLaneFirst(asfloat(h_t252_25));
                        uint v6487 = asuint(v6486);
                        uint v6488 = min(v6487, NULL_SLOT);
                        float4 v6493 = h_Texture3D_float4(v6488).SampleLevel(s2, float3(v6478, v6479, v6468), 0.0f);
                        v6494 = v6493.x;
                        v6495 = v6493.y;
                        v6496 = v6493.z;
                        v6497 = v6493.w;
                        bool v6498 = (0.0f < v6494);
                        bool v6499 = (0.0f < v6496);
                        bool v6500 = (0.0f < v6497);
                        bool v6501 = (!(0.0f < v6495));
                        bool v6502 = (v6498 ? false : v6501);
                        bool v6503 = (v6499 ? false : v6502);
                        bool v6504 = (v6500 ? false : v6503);
                        if (v6504) {
                            _t612 = 7161u;
                        } else {
                            _t612 = 6505u;
                        }
                    }
                    if (_t612 == 6505u)
                    {
                        uint v6506 = (v31 + 1968u);
                        uint v6507 = min(v6506, 2147483584u);
                        float4 v6508 = asfloat(h_ByteAddressBuffer(v32).Load4(v6507));
                        float v6509 = v6508.x;
                        float v6510 = WaveReadLaneFirst(v6509);
                        float v6511 = v6508.y;
                        float v6512 = WaveReadLaneFirst(v6511);
                        float v6513 = v6508.z;
                        float v6514 = WaveReadLaneFirst(v6513);
                        float v6515 = v44.x;
                        float v6516 = WaveReadLaneFirst(v6515);
                        float v6517 = v44.y;
                        float v6518 = WaveReadLaneFirst(v6517);
                        uint v6519 = (v31 + 1984u);
                        uint v6520 = min(v6519, 2147483584u);
                        float4 v6521 = asfloat(h_ByteAddressBuffer(v32).Load4(v6520));
                        float v6522 = v6521.x;
                        float v6523 = WaveReadLaneFirst(v6522);
                        float v6524 = v6521.y;
                        float v6525 = WaveReadLaneFirst(v6524);
                        float v6526 = v6521.z;
                        float v6527 = WaveReadLaneFirst(v6526);
                        float v6528 = mad(v6516, v6453, v6510);
                        float v6529 = mad(v6516, v6452, v6512);
                        float v6530 = mad(v6518, v6453, v6523);
                        float v6531 = mad(v6516, v6457, v6514);
                        float v6532 = mad(v6518, v6452, v6525);
                        float v6533 = mad(v6518, v6457, v6527);
                        float v6540 = WaveReadLaneFirst(asfloat(h_t252_23));
                        uint v6541 = asuint(v6540);
                        uint v6542 = min(v6541, NULL_SLOT);
                        float4 v6547 = h_Texture3D_float4(v6542).SampleLevel(s4, float3(v6528, v6529, v6531), 2.0f);
                        float v6548 = v6547.x;
                        float v6549 = v6547.y;
                        float4 v6550 = h_Texture3D_float4(v6542).SampleLevel(s4, float3(v6530, v6532, v6533), 2.0f);
                        float v6551 = v6550.x;
                        float v6552 = v6550.y;
                        float v6555 = (32.0f * v6468);
                        float v6556 = saturate(v6555);
                        v6561 = (v6556 * v6494);
                        v6565 = (v6556 * v6495);
                        v6569 = (v6556 * v6496);
                        v6573 = (v6556 * v6497);
                        v6574 = mad(v6548, 2.0f, -1.0f);
                        v6575 = mad(v6549, 2.0f, -1.0f);
                        v6576 = mad(v6552, 2.0f, -1.0f);
                        v6577 = mad(v6551, 2.0f, -1.0f);
                        bool v6578 = (!(0.0f < v6561));
                        if (v6578) {
                            _t612 = 6719u;
                        } else {
                            _t612 = 6579u;
                        }
                    }
                    if (_t612 == 6579u)
                    {
                        uint v6580 = (v31 + 2384u);
                        uint v6581 = min(v6580, 2147483584u);
                        float4 v6582 = asfloat(h_ByteAddressBuffer(v32).Load4(v6581));
                        float v6583 = v6582.x;
                        float v6584 = WaveReadLaneFirst(v6583);
                        float v6585 = v6582.y;
                        float v6586 = WaveReadLaneFirst(v6585);
                        float v6587 = v6582.z;
                        float v6588 = WaveReadLaneFirst(v6587);
                        float v6589 = v6582.w;
                        float v6590 = WaveReadLaneFirst(v6589);
                        uint v6591 = (v31 + 2976u);
                        uint v6592 = min(v6591, 2147483584u);
                        float4 v6593 = asfloat(h_ByteAddressBuffer(v32).Load4(v6592));
                        float v6594 = v6593.x;
                        float v6595 = WaveReadLaneFirst(v6594);
                        float v6596 = v6593.y;
                        float v6597 = WaveReadLaneFirst(v6596);
                        float v6598 = v6593.w;
                        float v6599 = WaveReadLaneFirst(v6598);
                        uint v6600 = (v31 + 2992u);
                        uint v6601 = min(v6600, 2147483584u);
                        float4 v6602 = asfloat(h_ByteAddressBuffer(v32).Load4(v6601));
                        float v6603 = v6602.x;
                        float v6604 = WaveReadLaneFirst(v6603);
                        float v6605 = v6602.y;
                        float v6606 = WaveReadLaneFirst(v6605);
                        float v6607 = v6602.w;
                        float v6608 = WaveReadLaneFirst(v6607);
                        uint v6609 = (v31 + 3008u);
                        uint v6610 = min(v6609, 2147483584u);
                        float4 v6611 = asfloat(h_ByteAddressBuffer(v32).Load4(v6610));
                        float v6612 = v6611.x;
                        float v6613 = WaveReadLaneFirst(v6612);
                        float v6614 = v6611.z;
                        float v6615 = WaveReadLaneFirst(v6614);
                        float v6616 = v6611.w;
                        float v6617 = WaveReadLaneFirst(v6616);
                        uint v6618 = (v31 + 3024u);
                        uint v6619 = min(v6618, 2147483584u);
                        float4 v6620 = asfloat(h_ByteAddressBuffer(v32).Load4(v6619));
                        float v6621 = v6620.x;
                        float v6622 = WaveReadLaneFirst(v6621);
                        float v6623 = v6620.y;
                        float v6624 = WaveReadLaneFirst(v6623);
                        float v6625 = v6620.w;
                        float v6626 = WaveReadLaneFirst(v6625);
                        uint v6627 = (v31 + 3040u);
                        uint v6628 = min(v6627, 2147483584u);
                        float4 v6629 = asfloat(h_ByteAddressBuffer(v32).Load4(v6628));
                        float v6630 = v6629.x;
                        float v6631 = WaveReadLaneFirst(v6630);
                        float v6632 = v6629.y;
                        float v6633 = WaveReadLaneFirst(v6632);
                        float v6634 = v6629.w;
                        float v6635 = WaveReadLaneFirst(v6634);
                        float v6636 = (v6606 - v6597);
                        uint v6637 = asuint(v6636);
                        float v6638 = (v6635 - v6626);
                        uint v6639 = asuint(v6638);
                        float v6640 = (v6604 - v6595);
                        uint v6641 = asuint(v6640);
                        float v6642 = (v6608 - v6599);
                        uint v6643 = asuint(v6642);
                        float v6648 = (v6624 * v6577);
                        float v6649 = mad(v6468, v6617, v6615);
                        float v6650 = saturate(v6649);
                        uint v6651 = WaveReadLaneFirst(v6639);
                        uint v6652 = WaveReadLaneFirst(v6637);
                        uint v6653 = WaveReadLaneFirst(v6643);
                        uint v6654 = WaveReadLaneFirst(v6641);
                        float v6659 = (v6622 * v6574);
                        float v6660 = asfloat(v6651);
                        float v6661 = mad(v6660, v6561, v6626);
                        float v6662 = asfloat(v6652);
                        float v6663 = mad(v6662, v6650, v6597);
                        float v6664 = mad(v6633, v6576, v6648);
                        float v6665 = asfloat(v6653);
                        float v6666 = mad(v6665, v6650, v6599);
                        float v6671 = (v6613 * v6561);
                        float v6672 = saturate(v6671);
                        float v6673 = mad(v6631, v6575, v6659);
                        float v6674 = asfloat(v6654);
                        float v6675 = mad(v6674, v6650, v6595);
                        float v6676 = mad(v6664, v6663, v6661);
                        float v6681 = (v6666 * v6672);
                        float v6682 = mad(v6673, v6675, v6676);
                        float v6683 = (v6590 - v6588);
                        uint v6684 = asuint(v6683);
                        float v6689 = (v6681 * v6682);
                        uint v6691 = WaveReadLaneFirst(v6684);
                        float v6695 = max(0.0f, v6689);
                        float v6696 = (asfloat(0x80000000u) - v6695);
                        float v6697 = mad(v6696, v6416, v6561);
                        float v6702 = (v6416 * v6695);
                        float v6703 = abs(v6697);
                        float v6704 = mad(v6703, v6586, v6584);
                        float v6705 = saturate(v6704);
                        float v6706 = asfloat(v6691);
                        float v6707 = mad(v6706, v6705, v6588);
                        float v6712 = (v6707 * v6702);
                        float v6717 = max(0.0f, v6712);
                        uint v6718 = asuint(v6717);
                        v6721 = v6718;
                        _t612 = 6720u;
                    }
                    if (_t612 == 6719u)
                    {
                        v6721 = 0u;
                        _t612 = 6720u;
                    }
                    if (_t612 == 6720u)
                    {
                        bool v6722 = (!(0.0f < v6565));
                        if (v6722) {
                            _t612 = 6867u;
                        } else {
                            _t612 = 6723u;
                        }
                    }
                    if (_t612 == 6723u)
                    {
                        uint v6724 = (v31 + 2384u);
                        uint v6725 = min(v6724, 2147483584u);
                        float4 v6726 = asfloat(h_ByteAddressBuffer(v32).Load4(v6725));
                        float v6727 = v6726.x;
                        float v6728 = WaveReadLaneFirst(v6727);
                        float v6729 = v6726.y;
                        float v6730 = WaveReadLaneFirst(v6729);
                        float v6731 = v6726.z;
                        float v6732 = WaveReadLaneFirst(v6731);
                        float v6733 = v6726.w;
                        float v6734 = WaveReadLaneFirst(v6733);
                        uint v6735 = (v31 + 3088u);
                        uint v6736 = min(v6735, 2147483584u);
                        float4 v6737 = asfloat(h_ByteAddressBuffer(v32).Load4(v6736));
                        float v6738 = v6737.x;
                        float v6739 = WaveReadLaneFirst(v6738);
                        float v6740 = v6737.y;
                        float v6741 = WaveReadLaneFirst(v6740);
                        float v6742 = v6737.w;
                        float v6743 = WaveReadLaneFirst(v6742);
                        uint v6744 = (v31 + 3104u);
                        uint v6745 = min(v6744, 2147483584u);
                        float4 v6746 = asfloat(h_ByteAddressBuffer(v32).Load4(v6745));
                        float v6747 = v6746.x;
                        float v6748 = WaveReadLaneFirst(v6747);
                        float v6749 = v6746.y;
                        float v6750 = WaveReadLaneFirst(v6749);
                        float v6751 = v6746.w;
                        float v6752 = WaveReadLaneFirst(v6751);
                        uint v6753 = (v31 + 3120u);
                        uint v6754 = min(v6753, 2147483584u);
                        float4 v6755 = asfloat(h_ByteAddressBuffer(v32).Load4(v6754));
                        float v6756 = v6755.x;
                        float v6757 = WaveReadLaneFirst(v6756);
                        float v6758 = v6755.z;
                        float v6759 = WaveReadLaneFirst(v6758);
                        float v6760 = v6755.w;
                        float v6761 = WaveReadLaneFirst(v6760);
                        uint v6762 = (v31 + 3136u);
                        uint v6763 = min(v6762, 2147483584u);
                        float4 v6764 = asfloat(h_ByteAddressBuffer(v32).Load4(v6763));
                        float v6765 = v6764.x;
                        float v6766 = WaveReadLaneFirst(v6765);
                        float v6767 = v6764.y;
                        float v6768 = WaveReadLaneFirst(v6767);
                        float v6769 = v6764.w;
                        float v6770 = WaveReadLaneFirst(v6769);
                        uint v6771 = (v31 + 3152u);
                        uint v6772 = min(v6771, 2147483584u);
                        float4 v6773 = asfloat(h_ByteAddressBuffer(v32).Load4(v6772));
                        float v6774 = v6773.x;
                        float v6775 = WaveReadLaneFirst(v6774);
                        float v6776 = v6773.y;
                        float v6777 = WaveReadLaneFirst(v6776);
                        float v6778 = v6773.w;
                        float v6779 = WaveReadLaneFirst(v6778);
                        float v6780 = (v6750 - v6741);
                        uint v6781 = asuint(v6780);
                        float v6782 = (v6779 - v6770);
                        uint v6783 = asuint(v6782);
                        float v6784 = (v6748 - v6739);
                        uint v6785 = asuint(v6784);
                        float v6786 = (v6752 - v6743);
                        uint v6787 = asuint(v6786);
                        float v6792 = (v6768 * v6577);
                        float v6793 = mad(v6468, v6761, v6759);
                        float v6794 = saturate(v6793);
                        uint v6795 = WaveReadLaneFirst(v6783);
                        uint v6796 = WaveReadLaneFirst(v6781);
                        uint v6797 = WaveReadLaneFirst(v6787);
                        uint v6798 = WaveReadLaneFirst(v6785);
                        float v6803 = (v6766 * v6574);
                        float v6804 = asfloat(v6795);
                        float v6805 = mad(v6804, v6565, v6770);
                        float v6806 = asfloat(v6796);
                        float v6807 = mad(v6806, v6794, v6741);
                        float v6808 = mad(v6777, v6576, v6792);
                        float v6809 = asfloat(v6797);
                        float v6810 = mad(v6809, v6794, v6743);
                        float v6815 = (v6757 * v6565);
                        float v6816 = saturate(v6815);
                        float v6817 = mad(v6775, v6575, v6803);
                        float v6818 = asfloat(v6798);
                        float v6819 = mad(v6818, v6794, v6739);
                        float v6820 = mad(v6808, v6807, v6805);
                        float v6825 = (v6810 * v6816);
                        float v6826 = mad(v6817, v6819, v6820);
                        float v6827 = (v6734 - v6732);
                        uint v6828 = asuint(v6827);
                        float v6833 = (v6825 * v6826);
                        uint v6835 = WaveReadLaneFirst(v6828);
                        float v6839 = max(0.0f, v6833);
                        float v6840 = (asfloat(0x80000000u) - v6839);
                        float v6841 = mad(v6840, v6421, v6565);
                        float v6846 = (v6421 * v6839);
                        float v6847 = abs(v6841);
                        float v6848 = mad(v6847, v6730, v6728);
                        float v6849 = saturate(v6848);
                        float v6850 = asfloat(v6835);
                        float v6851 = mad(v6850, v6849, v6732);
                        float v6856 = (v6851 * v6846);
                        float v6858 = asfloat(v6721);
                        float v6865 = max(v6858, v6856);
                        uint v6866 = asuint(v6865);
                        v6869 = v6866;
                        _t612 = 6868u;
                    }
                    if (_t612 == 6867u)
                    {
                        v6869 = v6721;
                        _t612 = 6868u;
                    }
                    if (_t612 == 6868u)
                    {
                        bool v6870 = (!(0.0f < v6569));
                        if (v6870) {
                            _t612 = 7015u;
                        } else {
                            _t612 = 6871u;
                        }
                    }
                    if (_t612 == 6871u)
                    {
                        uint v6872 = (v31 + 2384u);
                        uint v6873 = min(v6872, 2147483584u);
                        float4 v6874 = asfloat(h_ByteAddressBuffer(v32).Load4(v6873));
                        float v6875 = v6874.x;
                        float v6876 = WaveReadLaneFirst(v6875);
                        float v6877 = v6874.y;
                        float v6878 = WaveReadLaneFirst(v6877);
                        float v6879 = v6874.z;
                        float v6880 = WaveReadLaneFirst(v6879);
                        float v6881 = v6874.w;
                        float v6882 = WaveReadLaneFirst(v6881);
                        uint v6883 = (v31 + 3200u);
                        uint v6884 = min(v6883, 2147483584u);
                        float4 v6885 = asfloat(h_ByteAddressBuffer(v32).Load4(v6884));
                        float v6886 = v6885.x;
                        float v6887 = WaveReadLaneFirst(v6886);
                        float v6888 = v6885.y;
                        float v6889 = WaveReadLaneFirst(v6888);
                        float v6890 = v6885.w;
                        float v6891 = WaveReadLaneFirst(v6890);
                        uint v6892 = (v31 + 3216u);
                        uint v6893 = min(v6892, 2147483584u);
                        float4 v6894 = asfloat(h_ByteAddressBuffer(v32).Load4(v6893));
                        float v6895 = v6894.x;
                        float v6896 = WaveReadLaneFirst(v6895);
                        float v6897 = v6894.y;
                        float v6898 = WaveReadLaneFirst(v6897);
                        float v6899 = v6894.w;
                        float v6900 = WaveReadLaneFirst(v6899);
                        uint v6901 = (v31 + 3232u);
                        uint v6902 = min(v6901, 2147483584u);
                        float4 v6903 = asfloat(h_ByteAddressBuffer(v32).Load4(v6902));
                        float v6904 = v6903.x;
                        float v6905 = WaveReadLaneFirst(v6904);
                        float v6906 = v6903.z;
                        float v6907 = WaveReadLaneFirst(v6906);
                        float v6908 = v6903.w;
                        float v6909 = WaveReadLaneFirst(v6908);
                        uint v6910 = (v31 + 3248u);
                        uint v6911 = min(v6910, 2147483584u);
                        float4 v6912 = asfloat(h_ByteAddressBuffer(v32).Load4(v6911));
                        float v6913 = v6912.x;
                        float v6914 = WaveReadLaneFirst(v6913);
                        float v6915 = v6912.y;
                        float v6916 = WaveReadLaneFirst(v6915);
                        float v6917 = v6912.w;
                        float v6918 = WaveReadLaneFirst(v6917);
                        uint v6919 = (v31 + 3264u);
                        uint v6920 = min(v6919, 2147483584u);
                        float4 v6921 = asfloat(h_ByteAddressBuffer(v32).Load4(v6920));
                        float v6922 = v6921.x;
                        float v6923 = WaveReadLaneFirst(v6922);
                        float v6924 = v6921.y;
                        float v6925 = WaveReadLaneFirst(v6924);
                        float v6926 = v6921.w;
                        float v6927 = WaveReadLaneFirst(v6926);
                        float v6928 = (v6898 - v6889);
                        uint v6929 = asuint(v6928);
                        float v6930 = (v6927 - v6918);
                        uint v6931 = asuint(v6930);
                        float v6932 = (v6896 - v6887);
                        uint v6933 = asuint(v6932);
                        float v6934 = (v6900 - v6891);
                        uint v6935 = asuint(v6934);
                        float v6940 = (v6916 * v6577);
                        float v6941 = mad(v6468, v6909, v6907);
                        float v6942 = saturate(v6941);
                        uint v6943 = WaveReadLaneFirst(v6931);
                        uint v6944 = WaveReadLaneFirst(v6929);
                        uint v6945 = WaveReadLaneFirst(v6935);
                        uint v6946 = WaveReadLaneFirst(v6933);
                        float v6951 = (v6914 * v6574);
                        float v6952 = asfloat(v6943);
                        float v6953 = mad(v6952, v6569, v6918);
                        float v6954 = asfloat(v6944);
                        float v6955 = mad(v6954, v6942, v6889);
                        float v6956 = mad(v6925, v6576, v6940);
                        float v6957 = asfloat(v6945);
                        float v6958 = mad(v6957, v6942, v6891);
                        float v6963 = (v6905 * v6569);
                        float v6964 = saturate(v6963);
                        float v6965 = mad(v6923, v6575, v6951);
                        float v6966 = asfloat(v6946);
                        float v6967 = mad(v6966, v6942, v6887);
                        float v6968 = mad(v6956, v6955, v6953);
                        float v6973 = (v6958 * v6964);
                        float v6974 = mad(v6965, v6967, v6968);
                        float v6975 = (v6882 - v6880);
                        uint v6976 = asuint(v6975);
                        float v6981 = (v6973 * v6974);
                        uint v6983 = WaveReadLaneFirst(v6976);
                        float v6987 = max(0.0f, v6981);
                        float v6988 = (asfloat(0x80000000u) - v6987);
                        float v6989 = mad(v6988, v6426, v6569);
                        float v6994 = (v6426 * v6987);
                        float v6995 = abs(v6989);
                        float v6996 = mad(v6995, v6878, v6876);
                        float v6997 = saturate(v6996);
                        float v6998 = asfloat(v6983);
                        float v6999 = mad(v6998, v6997, v6880);
                        float v7004 = (v6999 * v6994);
                        float v7006 = asfloat(v6869);
                        float v7013 = max(v7006, v7004);
                        uint v7014 = asuint(v7013);
                        v7017 = v7014;
                        _t612 = 7016u;
                    }
                    if (_t612 == 7015u)
                    {
                        v7017 = v6869;
                        _t612 = 7016u;
                    }
                    if (_t612 == 7016u)
                    {
                        bool v7018 = (!(0.0f < v6573));
                        if (v7018) {
                            _t612 = 7160u;
                        } else {
                            _t612 = 7019u;
                        }
                    }
                    if (_t612 == 7019u)
                    {
                        uint v7020 = (v31 + 2384u);
                        uint v7021 = min(v7020, 2147483584u);
                        float4 v7022 = asfloat(h_ByteAddressBuffer(v32).Load4(v7021));
                        float v7023 = v7022.x;
                        float v7024 = WaveReadLaneFirst(v7023);
                        float v7025 = v7022.y;
                        float v7026 = WaveReadLaneFirst(v7025);
                        float v7027 = v7022.z;
                        float v7028 = WaveReadLaneFirst(v7027);
                        float v7029 = v7022.w;
                        float v7030 = WaveReadLaneFirst(v7029);
                        uint v7031 = (v31 + 3312u);
                        uint v7032 = min(v7031, 2147483584u);
                        float4 v7033 = asfloat(h_ByteAddressBuffer(v32).Load4(v7032));
                        float v7034 = v7033.x;
                        float v7035 = WaveReadLaneFirst(v7034);
                        float v7036 = v7033.y;
                        float v7037 = WaveReadLaneFirst(v7036);
                        float v7038 = v7033.w;
                        float v7039 = WaveReadLaneFirst(v7038);
                        uint v7040 = (v31 + 3328u);
                        uint v7041 = min(v7040, 2147483584u);
                        float4 v7042 = asfloat(h_ByteAddressBuffer(v32).Load4(v7041));
                        float v7043 = v7042.x;
                        float v7044 = WaveReadLaneFirst(v7043);
                        float v7045 = v7042.y;
                        float v7046 = WaveReadLaneFirst(v7045);
                        float v7047 = v7042.w;
                        float v7048 = WaveReadLaneFirst(v7047);
                        uint v7049 = (v31 + 3344u);
                        uint v7050 = min(v7049, 2147483584u);
                        float4 v7051 = asfloat(h_ByteAddressBuffer(v32).Load4(v7050));
                        float v7052 = v7051.x;
                        float v7053 = WaveReadLaneFirst(v7052);
                        float v7054 = v7051.z;
                        float v7055 = WaveReadLaneFirst(v7054);
                        float v7056 = v7051.w;
                        float v7057 = WaveReadLaneFirst(v7056);
                        uint v7058 = (v31 + 3360u);
                        uint v7059 = min(v7058, 2147483584u);
                        float4 v7060 = asfloat(h_ByteAddressBuffer(v32).Load4(v7059));
                        float v7061 = v7060.x;
                        float v7062 = WaveReadLaneFirst(v7061);
                        float v7063 = v7060.y;
                        float v7064 = WaveReadLaneFirst(v7063);
                        float v7065 = v7060.w;
                        float v7066 = WaveReadLaneFirst(v7065);
                        uint v7067 = (v31 + 3376u);
                        uint v7068 = min(v7067, 2147483584u);
                        float4 v7069 = asfloat(h_ByteAddressBuffer(v32).Load4(v7068));
                        float v7070 = v7069.x;
                        float v7071 = WaveReadLaneFirst(v7070);
                        float v7072 = v7069.y;
                        float v7073 = WaveReadLaneFirst(v7072);
                        float v7074 = v7069.w;
                        float v7075 = WaveReadLaneFirst(v7074);
                        float v7076 = (v7030 - v7028);
                        float v7077 = (v7046 - v7037);
                        uint v7078 = asuint(v7077);
                        float v7079 = (v7075 - v7066);
                        uint v7080 = asuint(v7079);
                        float v7081 = (v7044 - v7035);
                        uint v7082 = asuint(v7081);
                        float v7083 = (v7048 - v7039);
                        uint v7084 = asuint(v7083);
                        float v7089 = (v7064 * v6577);
                        float v7090 = mad(v6468, v7057, v7055);
                        float v7091 = saturate(v7090);
                        uint v7092 = WaveReadLaneFirst(v7078);
                        uint v7093 = WaveReadLaneFirst(v7080);
                        uint v7094 = WaveReadLaneFirst(v7084);
                        uint v7095 = WaveReadLaneFirst(v7082);
                        float v7100 = (v7062 * v6574);
                        float v7101 = asfloat(v7092);
                        float v7102 = mad(v7101, v7091, v7037);
                        float v7103 = asfloat(v7093);
                        float v7104 = mad(v7103, v6573, v7066);
                        float v7105 = mad(v7073, v6576, v7089);
                        float v7106 = mad(v7071, v6575, v7100);
                        float v7107 = asfloat(v7094);
                        float v7108 = mad(v7107, v7091, v7039);
                        float v7113 = (v7053 * v6573);
                        float v7114 = saturate(v7113);
                        float v7115 = asfloat(v7095);
                        float v7116 = mad(v7115, v7091, v7035);
                        float v7117 = mad(v7105, v7102, v7104);
                        float v7122 = (v7108 * v7114);
                        float v7123 = mad(v7106, v7116, v7117);
                        float v7128 = (v7122 * v7123);
                        float v7133 = max(0.0f, v7128);
                        float v7134 = (asfloat(0x80000000u) - v7133);
                        float v7135 = mad(v7134, v6431, v6573);
                        float v7140 = (v6431 * v7133);
                        float v7141 = abs(v7135);
                        float v7142 = mad(v7141, v7026, v7024);
                        float v7143 = saturate(v7142);
                        float v7144 = mad(v7076, v7143, v7028);
                        float v7149 = (v7144 * v7140);
                        float v7151 = asfloat(v7017);
                        float v7158 = max(v7151, v7149);
                        uint v7159 = asuint(v7158);
                        v7163 = v7159;
                        _t612 = 7162u;
                    }
                    if (_t612 == 7160u)
                    {
                        v7163 = v7017;
                        _t612 = 7162u;
                    }
                    if (_t612 == 7161u)
                    {
                        v7163 = 0u;
                        _t612 = 7162u;
                    }
                    if (_t612 == 7162u)
                    {
                        float v7164 = asfloat(v7163);
                        float v7165 = saturate(v7164);
                        uint v7166 = (v31 + 944u);
                        uint v7167 = min(v7166, 2147483584u);
                        float4 v7168 = asfloat(h_ByteAddressBuffer(v32).Load4(v7167));
                        float v7169 = v7168.x;
                        float v7170 = WaveReadLaneFirst(v7169);
                        float v7171 = v7168.y;
                        float v7172 = WaveReadLaneFirst(v7171);
                        float v7173 = v7168.z;
                        float v7174 = WaveReadLaneFirst(v7173);
                        float v7179 = (v7170 * v7165);
                        float v7183 = (v7172 * v7165);
                        float v7187 = (v7174 * v7165);
                        float _t613 = v7187;
                        float _t614 = v7183;
                        float _t615 = v7179;
                        v7190 = _t613;
                        v7191 = _t614;
                        v7192 = _t615;
                        _t612 = 7189u;
                    }
                    if (_t612 == 7188u)
                    {
                        float _t616 = 0.0f;
                        float _t617 = 0.0f;
                        float _t618 = 0.0f;
                        v7190 = _t616;
                        v7191 = _t617;
                        v7192 = _t618;
                        _t612 = 7189u;
                    }
                    if (_t612 == 7189u)
                    {
                        float v7193 = (v6451 - v6438);
                        float v7194 = (-1.44269502f * v7193);
                        bool v7195 = (v7193 == 0.0f);
                        float v7196 = (v7195 ? 0.0f : v7194);
                        float v7197 = (v7196 * v7192);
                        bool v7198 = (v7196 == 0.0f);
                        bool v7199 = (v7192 == 0.0f);
                        bool v7200 = (v7198 || v7199);
                        float v7201 = (v7200 ? 0.0f : v7197);
                        float v7202 = (v7196 * v7191);
                        bool v7203 = (v7191 == 0.0f);
                        bool v7204 = (v7198 || v7203);
                        float v7205 = (v7204 ? 0.0f : v7202);
                        float v7206 = (v7196 * v7190);
                        bool v7207 = (v7190 == 0.0f);
                        bool v7208 = (v7198 || v7207);
                        float v7209 = (v7208 ? 0.0f : v7206);
                        float v7210 = exp2(v7201);
                        float v7211 = exp2(v7205);
                        float v7212 = exp2(v7209);
                        float v7213 = (v7210 * v6437);
                        bool v7214 = (v7210 == 0.0f);
                        bool v7215 = (v6437 == 0.0f);
                        bool v7216 = (v7214 || v7215);
                        v7217 = (v7216 ? 0.0f : v7213);
                        float v7218 = (v7211 * v6436);
                        bool v7219 = (v7211 == 0.0f);
                        bool v7220 = (v6436 == 0.0f);
                        bool v7221 = (v7219 || v7220);
                        v7222 = (v7221 ? 0.0f : v7218);
                        bool v7223 = (0.0f == v7217);
                        float v7224 = (v7212 * v6435);
                        bool v7225 = (v7212 == 0.0f);
                        bool v7226 = (v6435 == 0.0f);
                        bool v7227 = (v7225 || v7226);
                        v7228 = (v7227 ? 0.0f : v7224);
                        bool v7229 = (0.0f == v7222);
                        bool v7230 = (0.0f == v7228);
                        bool v7231 = (v7229 || v7223);
                        bool v7232 = (v7230 || v7231);
                        if (v7232) {
                            _t611 = 7240u; break;
                        } else {
                            _t612 = 7233u;
                        }
                    }
                    if (_t612 == 7233u)
                    {
                        v7234 = (v6434 + 1u);
                        bool v7235 = (int(v7234) >= int(v6399));
                        if (v7235) {
                            _t611 = 7239u; break;
                        } else {
                            _t612 = 7236u;
                        }
                    }
                    if (_t612 == 7236u)
                    {
                        uint v7237 = (v6433 + 1u);
                        bool v7238 = (v7237 < 65536u);
                        if (v7238) {
                            uint _t619 = v7237;
                            uint _t620 = v7234;
                            float _t621 = v7228;
                            float _t622 = v7222;
                            float _t623 = v7217;
                            float _t624 = v6451;
                            v6433 = _t619;
                            v6434 = _t620;
                            v6435 = _t621;
                            v6436 = _t622;
                            v6437 = _t623;
                            v6438 = _t624;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t42 = _t611;
            }
            if (_t42 == 7239u)
            {
                float _t625 = v7228;
                float _t626 = v7222;
                float _t627 = v7217;
                v7242 = _t625;
                v7243 = _t626;
                v7244 = _t627;
                _t42 = 7241u;
            }
            if (_t42 == 7240u)
            {
                float _t628 = v7228;
                float _t629 = v7222;
                float _t630 = v7217;
                v7242 = _t628;
                v7243 = _t629;
                v7244 = _t630;
                _t42 = 7241u;
            }
            if (_t42 == 7241u)
            {
                float v7245 = (-0.100000001f + v4350);
                float v7246 = (-0.00999999978f + v7244);
                float v7247 = (-0.00999999978f + v7243);
                float v7248 = (-0.00999999978f + v7242);
                float v7249 = (v7245 + v4363);
                float v7250 = (1.01010096f * v7246);
                bool v7251 = (v7246 == 0.0f);
                float v7252 = (v7251 ? 0.0f : v7250);
                float v7253 = saturate(v7252);
                float v7254 = (asfloat(0x80000000u) - v7246);
                float v7255 = (v7254 * 1.01010096f);
                bool v7256 = (v7254 == 0.0f);
                float v7257 = (v7256 ? 0.0f : v7255);
                float v7258 = (v7257 + 1.0f);
                float v7259 = saturate(v7258);
                float v7260 = (1.01010096f * v7248);
                bool v7261 = (v7248 == 0.0f);
                float v7262 = (v7261 ? 0.0f : v7260);
                float v7263 = saturate(v7262);
                float v7264 = (asfloat(0x80000000u) - v7248);
                float v7265 = (v7264 * 1.01010096f);
                bool v7266 = (v7264 == 0.0f);
                float v7267 = (v7266 ? 0.0f : v7265);
                float v7268 = (v7267 + 1.0f);
                float v7269 = saturate(v7268);
                float v7270 = (1.01010096f * v7247);
                bool v7271 = (v7247 == 0.0f);
                float v7272 = (v7271 ? 0.0f : v7270);
                float v7273 = saturate(v7272);
                float v7274 = (asfloat(0x80000000u) - v7247);
                float v7275 = (v7274 * 1.01010096f);
                bool v7276 = (v7274 == 0.0f);
                float v7277 = (v7276 ? 0.0f : v7275);
                float v7278 = (v7277 + 1.0f);
                float v7279 = saturate(v7278);
                float v7282 = (1.11111116f * v7249);
                float v7283 = saturate(v7282);
                float v7284 = asfloat(v3869);
                float v7285 = asfloat(v3868);
                float v7286 = asfloat(v3867);
                float v7293 = max(v7284, v7285);
                float v7301 = max(v7293, v7286);
                float v7302 = mad(0.5f, v7269, v7263);
                float v7303 = mad(0.5f, v7259, v7253);
                float v7304 = mad(0.5f, v7279, v7273);
                float v7305 = (v7283 * v5557);
                bool v7306 = (v7283 == 0.0f);
                bool v7307 = (v5557 == 0.0f);
                bool v7308 = (v7306 || v7307);
                float v7309 = (v7308 ? 0.0f : v7305);
                float v7310 = mad(v7283, v5557, -1.0f);
                uint v7311 = (v31 + 2080u);
                uint v7312 = min(v7311, 2147483584u);
                float4 v7313 = asfloat(h_ByteAddressBuffer(v32).Load4(v7312));
                float v7314 = v7313.x;
                float v7315 = WaveReadLaneFirst(v7314);
                float v7316 = v7313.y;
                float v7317 = WaveReadLaneFirst(v7316);
                float v7318 = v7313.z;
                float v7319 = WaveReadLaneFirst(v7318);
                uint v7320 = (v31 + 2096u);
                uint v7321 = min(v7320, 2147483584u);
                float4 v7322 = asfloat(h_ByteAddressBuffer(v32).Load4(v7321));
                float v7323 = v7322.x;
                float v7324 = WaveReadLaneFirst(v7323);
                float v7325 = v7322.y;
                float v7326 = WaveReadLaneFirst(v7325);
                float v7327 = v7322.z;
                float v7328 = WaveReadLaneFirst(v7327);
                float v7329 = (v7303 * v6329);
                bool v7330 = (v7303 == 0.0f);
                bool v7331 = (v7330 || v6346);
                float v7332 = (v7331 ? 0.0f : v7329);
                float v7333 = (v7304 * v6339);
                bool v7334 = (v7304 == 0.0f);
                bool v7335 = (v7334 || v6356);
                float v7336 = (v7335 ? 0.0f : v7333);
                float v7337 = (v7302 * v6344);
                bool v7338 = (v7302 == 0.0f);
                bool v7339 = (v7338 || v6360);
                float v7340 = (v7339 ? 0.0f : v7337);
                float v7341 = mad(v7283, v5558, -1.0f);
                float v7342 = (v7283 * v5558);
                bool v7343 = (v5558 == 0.0f);
                bool v7344 = (v7306 || v7343);
                float v7345 = (v7344 ? 0.0f : v7342);
                float v7346 = (v7283 * v5559);
                bool v7347 = (v5559 == 0.0f);
                bool v7348 = (v7306 || v7347);
                float v7349 = (v7348 ? 0.0f : v7346);
                float v7350 = mad(v7283, v5559, -1.0f);
                float v7351 = abs(v5748);
                float v7352 = mad(v7351, v7310, 1.0f);
                float v7353 = mad(v7351, v7341, 1.0f);
                bool v7356 = (v7253 == 0.0f);
                float v7358 = (v5931 * v7253);
                bool v7361 = (v7273 == 0.0f);
                float v7363 = (v5927 * v7273);
                float v7364 = mad(v7351, v7350, 1.0f);
                float v7365 = (v7352 * v7253);
                bool v7366 = (v7352 == 0.0f);
                bool v7367 = (v7366 || v7356);
                float v7368 = (v7367 ? 0.0f : v7365);
                float v7369 = (asfloat(0x80000000u) - v7352);
                float v7370 = mad(v7369, v7253, 1.0f);
                float v7371 = (v7353 * v7273);
                bool v7372 = (v7353 == 0.0f);
                bool v7373 = (v7372 || v7361);
                float v7374 = (v7373 ? 0.0f : v7371);
                float v7375 = (asfloat(0x80000000u) - v7353);
                float v7376 = mad(v7375, v7273, 1.0f);
                bool v7379 = (v7263 == 0.0f);
                float v7381 = (v5923 * v7263);
                float v7382 = (v7364 * v7263);
                bool v7383 = (v7364 == 0.0f);
                bool v7384 = (v7383 || v7379);
                float v7385 = (v7384 ? 0.0f : v7382);
                float v7386 = mad(0.75f, v7370, v7368);
                float v7387 = mad(v7301, v7315, v7324);
                float v7388 = saturate(v7387);
                float v7389 = mad(v7301, v7317, v7326);
                float v7390 = saturate(v7389);
                float v7391 = (asfloat(0x80000000u) - v7364);
                float v7392 = mad(v7391, v7263, 1.0f);
                float v7393 = mad(0.75f, v7376, v7374);
                float v7394 = mad(v7301, v7319, v7328);
                float v7395 = saturate(v7394);
                float v7396 = (v7388 * v1218);
                bool v7397 = (v7388 == 0.0f);
                bool v7398 = (v1218 == 0.0f);
                bool v7399 = (v7397 || v7398);
                float v7400 = (v7399 ? 0.0f : v7396);
                float v7401 = mad(0.75f, v7392, v7385);
                float v7406 = (v7395 * v6113);
                float v7407 = mad(0.318309873f, v7390, v7400);
                float v7408 = (v7407 + v6246);
                float v7409 = (v7407 + v6261);
                float v7410 = (v7407 + v6265);
                float v7411 = (v7358 * v7408);
                bool v7412 = (v7358 == 0.0f);
                bool v7413 = (v7408 == 0.0f);
                bool v7414 = (v7412 || v7413);
                float v7415 = (v7414 ? 0.0f : v7411);
                float v7416 = (v7363 * v7409);
                bool v7417 = (v7363 == 0.0f);
                bool v7418 = (v7409 == 0.0f);
                bool v7419 = (v7417 || v7418);
                float v7420 = (v7419 ? 0.0f : v7416);
                float v7421 = (v7381 * v7410);
                bool v7422 = (v7381 == 0.0f);
                bool v7423 = (v7410 == 0.0f);
                bool v7424 = (v7422 || v7423);
                float v7425 = (v7424 ? 0.0f : v7421);
                float v7429 = (v7395 * v6112);
                float v7433 = (v7395 * v6111);
                float v7434 = mad(v7415, v7309, v7332);
                float v7435 = mad(v7420, v7345, v7336);
                float v7436 = mad(v7425, v7349, v7340);
                float v7437 = mad(v7406, v7386, v7434);
                float v7438 = mad(v7429, v7393, v7435);
                float v7439 = mad(v7433, v7401, v7436);
                float _t631 = v7439;
                float _t632 = v7438;
                float _t633 = v7437;
                v7441 = _t631;
                v7442 = _t632;
                v7443 = _t633;
                _t42 = 7440u;
            }
            if (_t42 == 7440u)
            {
                uint v7444 = (v31 + 2176u);
                uint v7445 = min(v7444, 2147483584u);
                float4 v7446 = asfloat(h_ByteAddressBuffer(v32).Load4(v7445));
                float v7447 = v7446.x;
                float v7448 = WaveReadLaneFirst(v7447);
                float v7449 = v7446.y;
                float v7450 = WaveReadLaneFirst(v7449);
                float v7451 = v7446.z;
                float v7452 = WaveReadLaneFirst(v7451);
                uint v7453 = (v31 + 2208u);
                uint v7454 = min(v7453, 2147483584u);
                float4 v7455 = asfloat(h_ByteAddressBuffer(v32).Load4(v7454));
                float v7456 = v7455.z;
                float v7457 = WaveReadLaneFirst(v7456);
                uint v7458 = (v31 + 2224u);
                uint v7459 = min(v7458, 2147483584u);
                float4 v7460 = asfloat(h_ByteAddressBuffer(v32).Load4(v7459));
                float v7461 = v7460.x;
                float v7462 = WaveReadLaneFirst(v7461);
                float v7463 = v7460.y;
                float v7464 = WaveReadLaneFirst(v7463);
                float v7465 = v7460.z;
                float v7466 = WaveReadLaneFirst(v7465);
                float v7467 = v7460.w;
                float v7468 = WaveReadLaneFirst(v7467);
                uint v7469 = (v31 + 2240u);
                uint v7470 = min(v7469, 2147483584u);
                float4 v7471 = asfloat(h_ByteAddressBuffer(v32).Load4(v7470));
                float v7472 = v7471.x;
                float v7473 = WaveReadLaneFirst(v7472);
                float v7474 = v7471.y;
                float v7475 = WaveReadLaneFirst(v7474);
                float v7476 = v7471.z;
                float v7477 = WaveReadLaneFirst(v7476);
                float v7478 = v7471.w;
                float v7479 = WaveReadLaneFirst(v7478);
                float v7480 = (1.0f / v7457);
                float v7481 = mad(v7466, v1299, v7462);
                float v7482 = mad(v7468, v1298, v7464);
                uint v7483 = (v31 + 2256u);
                uint v7484 = min(v7483, 2147483584u);
                float4 v7485 = asfloat(h_ByteAddressBuffer(v32).Load4(v7484));
                float v7486 = v7485.x;
                v7487 = WaveReadLaneFirst(v7486);
                float v7488 = v7485.y;
                v7489 = WaveReadLaneFirst(v7488);
                float v7490 = v7485.z;
                v7491 = WaveReadLaneFirst(v7490);
                float v7492 = v7485.w;
                v7493 = WaveReadLaneFirst(v7492);
                float v7494 = (v1300 * v7480);
                bool v7495 = (v7480 == 0.0f);
                bool v7496 = (v5564 || v7495);
                float v7497 = (v7496 ? 0.0f : v7494);
                float v7498 = log2(v7497);
                bool v7499 = (v7491 == -1.0f);
                float v7500 = (1.0f + v7498);
                float v7501 = (v6138 + v7500);
                float v7506 = max(0.0f, v7501);
                float v7513 = WaveReadLaneFirst(asfloat(h_t252_12));
                uint v7514 = asuint(v7513);
                uint v7515 = min(v7514, NULL_SLOT);
                float4 v7520 = h_Texture2D_float4(v7515).SampleLevel(s5, float2(v7481, v7482), v7506);
                float v7521 = v7520.x;
                float v7522 = v7520.y;
                float v7523 = v7520.z;
                uint v7524 = (v31 + 2192u);
                uint v7525 = min(v7524, 2147483584u);
                float4 v7526 = asfloat(h_ByteAddressBuffer(v32).Load4(v7525));
                float v7527 = v7526.y;
                float v7528 = WaveReadLaneFirst(v7527);
                float v7529 = v7526.z;
                float v7530 = WaveReadLaneFirst(v7529);
                float v7531 = v7526.w;
                float v7532 = WaveReadLaneFirst(v7531);
                float v7533 = (v2925 * v2925);
                uint v7534 = (v31 + 2880u);
                uint v7535 = min(v7534, 2147483584u);
                float4 v7536 = asfloat(h_ByteAddressBuffer(v32).Load4(v7535));
                float v7537 = v7536.y;
                float v7538 = WaveReadLaneFirst(v7537);
                float v7539 = v7536.z;
                float v7540 = WaveReadLaneFirst(v7539);
                float v7541 = v7536.w;
                float v7542 = WaveReadLaneFirst(v7541);
                float v7543 = mad(v2926, v2926, v7533);
                float v7544 = mad(v2933, v2933, v7543);
                float v7545 = (v7479 - v7477);
                float v7546 = sqrt(v7544);
                float v7547 = mad(v7530, v1300, v7528);
                float v7548 = (1.0f - v7547);
                float v7549 = saturate(v7548);
                float v7550 = mad(v7546, v7473, v7475);
                float v7551 = saturate(v7550);
                float v7552 = log2(v7549);
                float v7553 = mad(v7545, v7551, v7477);
                float v7554 = (v7532 * v7552);
                bool v7555 = (v7532 == 0.0f);
                bool v7556 = (v7552 == 0.0f);
                bool v7557 = (v7555 || v7556);
                float v7558 = (v7557 ? 0.0f : v7554);
                float v7559 = exp2(v7558);
                float v7560 = mad(v7448, v7521, v7538);
                float v7561 = mad(v7450, v7522, v7540);
                float v7562 = mad(v7452, v7523, v7542);
                float v7563 = (v7559 * v7560);
                bool v7564 = (v7559 == 0.0f);
                bool v7565 = (v7560 == 0.0f);
                bool v7566 = (v7564 || v7565);
                float v7567 = (v7566 ? 0.0f : v7563);
                float v7568 = (v7559 * v7561);
                bool v7569 = (v7561 == 0.0f);
                bool v7570 = (v7564 || v7569);
                float v7571 = (v7570 ? 0.0f : v7568);
                float v7572 = (v7559 * v7562);
                bool v7573 = (v7562 == 0.0f);
                bool v7574 = (v7564 || v7573);
                float v7575 = (v7574 ? 0.0f : v7572);
                float v7576 = (v7567 * v7553);
                bool v7577 = (v7567 == 0.0f);
                bool v7578 = (v7553 == 0.0f);
                bool v7579 = (v7577 || v7578);
                v7580 = (v7579 ? 0.0f : v7576);
                float v7581 = (v7571 * v7553);
                bool v7582 = (v7571 == 0.0f);
                bool v7583 = (v7582 || v7578);
                v7584 = (v7583 ? 0.0f : v7581);
                float v7585 = (v7575 * v7553);
                bool v7586 = (v7575 == 0.0f);
                bool v7587 = (v7586 || v7578);
                v7588 = (v7587 ? 0.0f : v7585);
                if (v7499) {
                    _t42 = 7609u;
                } else {
                    _t42 = 7589u;
                }
            }
            if (_t42 == 7589u)
            {
                float v7590 = (v1298 - v7489);
                float v7591 = (v1299 - v7487);
                float v7592 = (1.0f - v7493);
                float v7593 = (v7590 * v7590);
                float v7594 = mad(v7591, v7591, v7593);
                float v7595 = sqrt(v7594);
                float v7596 = (1.0f / v7592);
                float v7597 = (asfloat(0x80000000u) - v7493);
                float v7598 = mad(v7491, v7595, v7597);
                float v7599 = (v7598 * v7596);
                bool v7600 = (v7598 == 0.0f);
                bool v7601 = (v7596 == 0.0f);
                bool v7602 = (v7600 || v7601);
                float v7603 = (v7602 ? 0.0f : v7599);
                float v7604 = saturate(v7603);
                float v7605 = (-2.0f * v7604);
                float v7606 = (v7605 + 3.0f);
                float v7607 = (v7604 * v7604);
                float v7608 = mad(v7607, v7606, 9.99999975e-05f);
                v7611 = v7608;
                _t42 = 7610u;
            }
            if (_t42 == 7609u)
            {
                v7611 = 1.0f;
                _t42 = 7610u;
            }
            if (_t42 == 7610u)
            {
                float v7612 = (v7584 * v7611);
                bool v7613 = (v7584 == 0.0f);
                bool v7614 = (v7611 == 0.0f);
                bool v7615 = (v7613 || v7614);
                float v7616 = (v7615 ? 0.0f : v7612);
                float v7617 = (v4349 ? v3896 : 1.0f);
                float v7618 = (v6058 + v6362);
                float v7619 = (-0.25f + v4364);
                float v7620 = (v7580 * v7611);
                bool v7621 = (v7580 == 0.0f);
                bool v7622 = (v7621 || v7614);
                float v7623 = (v7622 ? 0.0f : v7620);
                float v7624 = (v7588 * v7611);
                bool v7625 = (v7588 == 0.0f);
                bool v7626 = (v7625 || v7614);
                float v7627 = (v7626 ? 0.0f : v7624);
                float v7628 = (v6054 + v6349);
                float v7629 = (v1702 * v5570);
                bool v7630 = (v1702 == 0.0f);
                bool v7631 = (v7630 || v6231);
                float v7632 = (v7631 ? 0.0f : v7629);
                float v7633 = mad(v7617, v7616, v6302);
                float v7634 = (v7616 * v2914);
                bool v7635 = (v7616 == 0.0f);
                bool v7636 = (v7635 || v6043);
                float v7637 = (v7636 ? 0.0f : v7634);
                float v7640 = (1.33333337f * v7619);
                float v7641 = saturate(v7640);
                float v7642 = (v6050 + v6358);
                float v7643 = mad(v7617, v7623, v6275);
                float v7644 = mad(v7617, v7627, v6354);
                float v7645 = (v1698 * v5917);
                bool v7646 = (v1698 == 0.0f);
                bool v7647 = (v7646 || v6223);
                float v7648 = (v7647 ? 0.0f : v7645);
                float v7649 = (v1679 * v5916);
                bool v7650 = (v1679 == 0.0f);
                bool v7651 = (v7650 || v6284);
                float v7652 = (v7651 ? 0.0f : v7649);
                float v7653 = (v7623 * v2914);
                bool v7654 = (v7623 == 0.0f);
                bool v7655 = (v7654 || v6043);
                float v7656 = (v7655 ? 0.0f : v7653);
                float v7657 = (v7627 * v2914);
                bool v7658 = (v7627 == 0.0f);
                bool v7659 = (v7658 || v6043);
                float v7660 = (v7659 ? 0.0f : v7657);
                float v7661 = mad(v7637, v7617, v6063);
                uint v7665 = (v147 + 1224u);
                float4 v7666 = float4(asfloat(h_ByteAddressBuffer(v137).Load(v7665)), 0.0f, 0.0f, 0.0f);
                float v7667 = v7666.x;
                float v7668 = WaveReadLaneFirst(v7667);
                uint v7669 = asuint(v7668);
                float v7670 = (v7632 * v7641);
                bool v7671 = (v7632 == 0.0f);
                bool v7672 = (v7641 == 0.0f);
                bool v7673 = (v7671 || v7672);
                float v7674 = (v7673 ? 0.0f : v7670);
                uint v7675 = asuint(v7674);
                float v7676 = asfloat(v3868);
                float v7677 = (v7442 * v7676);
                bool v7678 = (v7442 == 0.0f);
                bool v7679 = (v7676 == 0.0f);
                bool v7680 = (v7678 || v7679);
                float v7681 = (v7680 ? 0.0f : v7677);
                float v7682 = asfloat(v3869);
                float v7683 = (v7443 * v7682);
                bool v7684 = (v7443 == 0.0f);
                bool v7685 = (v7682 == 0.0f);
                bool v7686 = (v7684 || v7685);
                float v7687 = (v7686 ? 0.0f : v7683);
                float v7688 = mad(v7656, v7617, v6067);
                float v7689 = (v7648 * v7641);
                bool v7690 = (v7648 == 0.0f);
                bool v7691 = (v7690 || v7672);
                float v7692 = (v7691 ? 0.0f : v7689);
                uint v7693 = asuint(v7692);
                float v7694 = asfloat(v3867);
                float v7695 = (v7441 * v7694);
                bool v7696 = (v7441 == 0.0f);
                bool v7697 = (v7694 == 0.0f);
                bool v7698 = (v7696 || v7697);
                float v7699 = (v7698 ? 0.0f : v7695);
                float v7700 = mad(v7660, v7617, v6071);
                float v7701 = (v7652 * v7641);
                bool v7702 = (v7652 == 0.0f);
                bool v7703 = (v7702 || v7672);
                float v7704 = (v7703 ? 0.0f : v7701);
                uint v7705 = asuint(v7704);
                float v7706 = (v7682 + v3866);
                float v7707 = (v7676 + v3865);
                float v7708 = (v7694 + v3864);
                float v7709 = mad(v7661, v3865, v7681);
                float v7710 = mad(v7633, v2914, v7642);
                float v7711 = mad(v7643, v2914, v7628);
                float v7712 = mad(v7688, v3866, v7687);
                float v7713 = mad(v7644, v2914, v7618);
                float v7714 = mad(v7700, v3864, v7699);
                float v7715 = (v7706 + v6114);
                float v7717 = (v7707 + v6115);
                float v7719 = min(v7674, 0.0f);
                float v7720 = max(v7674, 0.0f);
                float v7721 = min(v7720, v7668);
                float v7722 = max(v7719, v7721);
                float v7723 = min(v7719, v7668);
                uint v7724 = (v7675 & 2147483647u);
                bool v7725 = (v7724 > 2139095040u);
                uint v7726 = (v7669 & 2147483647u);
                bool v7727 = (v7726 > 2139095040u);
                bool v7728 = (v7725 || v7727);
                float v7729 = (v7728 ? v7723 : v7722);
                float v7730 = min(v7692, 0.0f);
                float v7731 = max(v7692, 0.0f);
                float v7732 = min(v7731, v7668);
                float v7733 = max(v7730, v7732);
                float v7734 = min(v7730, v7668);
                uint v7735 = (v7693 & 2147483647u);
                bool v7736 = (v7735 > 2139095040u);
                bool v7737 = (v7736 || v7727);
                float v7738 = (v7737 ? v7734 : v7733);
                float v7739 = min(v7704, 0.0f);
                float v7740 = max(v7704, 0.0f);
                float v7741 = min(v7740, v7668);
                float v7742 = max(v7739, v7741);
                float v7743 = min(v7739, v7668);
                uint v7744 = (v7705 & 2147483647u);
                bool v7745 = (v7744 > 2139095040u);
                bool v7746 = (v7745 || v7727);
                float v7747 = (v7746 ? v7743 : v7742);
                float v7748 = mad(v7711, v6114, v7712);
                float v7749 = mad(v7710, v6115, v7709);
                float v7750 = (v7729 * v2914);
                bool v7751 = (v7729 == 0.0f);
                bool v7752 = (v7751 || v6043);
                float v7753 = (v7752 ? 0.0f : v7750);
                v7754 = (v1289 + v1285);
                v7755 = asuint(v7754);
                float v7756 = (v7738 * v2914);
                bool v7757 = (v7738 == 0.0f);
                bool v7758 = (v7757 || v6043);
                float v7759 = (v7758 ? 0.0f : v7756);
                float v7760 = mad(v7713, v6116, v7714);
                float v7761 = (v7747 * v2914);
                bool v7762 = (v7747 == 0.0f);
                bool v7763 = (v7762 || v6043);
                float v7764 = (v7763 ? 0.0f : v7761);
                float v7765 = (v7708 + v6116);
                v7767 = asfloat(v918);
                bool v7768 = (v7767 < v7754);
                v7769 = mad(v7759, v7617, v7748);
                v7770 = mad(v7753, v7617, v7749);
                v7771 = mad(v7764, v7617, v7760);
                float v7778 = max(v7715, v7717);
                v7786 = max(v7778, v7765);
                v7788 = max(9.99999997e-07f, v4183);
                v7789 = max(9.99999997e-07f, v4182);
                v7790 = max(9.99999997e-07f, v4184);
                bool v7791 = (!(v1285 < v7767));
                bool v7792 = (v7768 ? v7791 : true);
                if (v7792) {
                    _t42 = 7871u;
                } else {
                    _t42 = 7793u;
                }
            }
            if (_t42 == 7793u)
            {
                float v7794 = (v7767 - v1285);
                float v7795 = (1.0f / v7788);
                float v7798 = (-1.44269502f * v7794);
                float v7799 = (1.0f / v7790);
                float v7804 = (v7798 * v4183);
                float v7808 = (v7798 * v4182);
                float v7812 = (v7798 * v4184);
                float v7813 = (1.0f / v7789);
                float v7814 = exp2(v7804);
                float v7815 = exp2(v7808);
                float v7816 = exp2(v7812);
                float v7817 = (1.0f - v7814);
                float v7818 = (1.0f - v7815);
                float v7819 = (v7817 * v7769);
                bool v7820 = (v7817 == 0.0f);
                bool v7821 = (v7769 == 0.0f);
                bool v7822 = (v7820 || v7821);
                float v7823 = (v7822 ? 0.0f : v7819);
                float v7824 = asfloat(v1274);
                float v7825 = (v7814 * v7824);
                bool v7826 = (v7814 == 0.0f);
                bool v7827 = (v7824 == 0.0f);
                bool v7828 = (v7826 || v7827);
                float v7829 = (v7828 ? 0.0f : v7825);
                float v7830 = (1.0f - v7816);
                float v7831 = (v7818 * v7770);
                bool v7832 = (v7818 == 0.0f);
                bool v7833 = (v7770 == 0.0f);
                bool v7834 = (v7832 || v7833);
                float v7835 = (v7834 ? 0.0f : v7831);
                float v7836 = (v7823 * v7795);
                bool v7837 = (v7823 == 0.0f);
                bool v7838 = (v7795 == 0.0f);
                bool v7839 = (v7837 || v7838);
                float v7840 = (v7839 ? 0.0f : v7836);
                float v7841 = (v7830 * v7771);
                bool v7842 = (v7830 == 0.0f);
                bool v7843 = (v7771 == 0.0f);
                bool v7844 = (v7842 || v7843);
                float v7845 = (v7844 ? 0.0f : v7841);
                float v7846 = (v7835 * v7813);
                bool v7847 = (v7835 == 0.0f);
                bool v7848 = (v7813 == 0.0f);
                bool v7849 = (v7847 || v7848);
                float v7850 = (v7849 ? 0.0f : v7846);
                float v7851 = asfloat(v1276);
                float v7852 = (v7816 * v7851);
                bool v7853 = (v7816 == 0.0f);
                bool v7854 = (v7851 == 0.0f);
                bool v7855 = (v7853 || v7854);
                float v7856 = (v7855 ? 0.0f : v7852);
                float v7857 = mad(v7840, v7824, v1259);
                float v7858 = (v7845 * v7799);
                bool v7859 = (v7845 == 0.0f);
                bool v7860 = (v7799 == 0.0f);
                bool v7861 = (v7859 || v7860);
                float v7862 = (v7861 ? 0.0f : v7858);
                float v7863 = asfloat(v1275);
                float v7864 = (v7815 * v7863);
                bool v7865 = (v7815 == 0.0f);
                bool v7866 = (v7863 == 0.0f);
                bool v7867 = (v7865 || v7866);
                float v7868 = (v7867 ? 0.0f : v7864);
                float v7869 = mad(v7850, v7863, v1260);
                float v7870 = mad(v7862, v7851, v1261);
                uint _t634 = 1u;
                float _t635 = v7870;
                float _t636 = v7869;
                float _t637 = v7857;
                float _t638 = v7856;
                float _t639 = v7829;
                float _t640 = v7868;
                v7873 = _t634;
                v7874 = _t635;
                v7875 = _t636;
                v7876 = _t637;
                v7877 = _t638;
                v7878 = _t639;
                v7879 = _t640;
                _t42 = 7872u;
            }
            if (_t42 == 7871u)
            {
                uint _t641 = v1270;
                float _t642 = v1271;
                float _t643 = v1272;
                float _t644 = v1273;
                float _t645 = v1279;
                float _t646 = v1280;
                float _t647 = v1281;
                v7873 = _t641;
                v7874 = _t642;
                v7875 = _t643;
                v7876 = _t644;
                v7877 = _t645;
                v7878 = _t646;
                v7879 = _t647;
                _t42 = 7872u;
            }
            if (_t42 == 7872u)
            {
                float v7880 = (-1.44269502f * v1289);
                bool v7881 = (v1289 == 0.0f);
                float v7882 = (v7881 ? 0.0f : v7880);
                float v7883 = (1.0f / v2657);
                bool v7884 = (0.0f < v2657);
                float v7885 = asfloat(v1269);
                float v7886 = (v1285 - v7885);
                float v7887 = (v7882 * v4183);
                bool v7888 = (v7882 == 0.0f);
                bool v7889 = (v4183 == 0.0f);
                bool v7890 = (v7888 || v7889);
                float v7891 = (v7890 ? 0.0f : v7887);
                float v7892 = (v7882 * v4184);
                bool v7893 = (v4184 == 0.0f);
                bool v7894 = (v7888 || v7893);
                float v7895 = (v7894 ? 0.0f : v7892);
                float v7896 = (v7882 * v4182);
                bool v7897 = (v4182 == 0.0f);
                bool v7898 = (v7888 || v7897);
                float v7899 = (v7898 ? 0.0f : v7896);
                float v7900 = (1.0f / v7788);
                float v7901 = (v2659 * v7883);
                bool v7902 = (v2659 == 0.0f);
                bool v7903 = (v7883 == 0.0f);
                bool v7904 = (v7902 || v7903);
                float v7905 = (v7904 ? 0.0f : v7901);
                float v7906 = (v2656 * v7883);
                bool v7907 = (v2656 == 0.0f);
                bool v7908 = (v7907 || v7903);
                float v7909 = (v7908 ? 0.0f : v7906);
                float v7910 = exp2(v7891);
                float v7911 = exp2(v7899);
                float v7912 = asfloat(v1256);
                float v7913 = (v7912 + 1.0f);
                uint v7914 = asuint(v7913);
                float v7915 = exp2(v7895);
                float v7916 = (1.0f - v7910);
                v7917 = WaveReadLaneFirst(v7914);
                float v7918 = (1.0f / v7790);
                float v7919 = (v7916 * v7769);
                bool v7920 = (v7916 == 0.0f);
                bool v7921 = (v7769 == 0.0f);
                bool v7922 = (v7920 || v7921);
                float v7923 = (v7922 ? 0.0f : v7919);
                float v7924 = (1.0f - v7911);
                float v7925 = (v2658 * v7883);
                bool v7926 = (v2658 == 0.0f);
                bool v7927 = (v7926 || v7903);
                float v7928 = (v7927 ? 0.0f : v7925);
                float v7929 = (1.0f - v7915);
                float v7930 = (1.0f / v7789);
                float v7931 = (v7924 * v7770);
                bool v7932 = (v7924 == 0.0f);
                bool v7933 = (v7770 == 0.0f);
                bool v7934 = (v7932 || v7933);
                float v7935 = (v7934 ? 0.0f : v7931);
                float v7936 = (v7923 * v7900);
                bool v7937 = (v7923 == 0.0f);
                bool v7938 = (v7900 == 0.0f);
                bool v7939 = (v7937 || v7938);
                float v7940 = (v7939 ? 0.0f : v7936);
                float v7942 = (v7929 * v7771);
                bool v7943 = (v7929 == 0.0f);
                bool v7944 = (v7771 == 0.0f);
                bool v7945 = (v7943 || v7944);
                float v7946 = (v7945 ? 0.0f : v7942);
                float v7947 = (1.0f / v928);
                float v7948 = asfloat(v1274);
                v7949 = mad(v7940, v7948, v1259);
                float v7950 = (v7910 * v7948);
                bool v7951 = (v7910 == 0.0f);
                bool v7952 = (v7948 == 0.0f);
                bool v7953 = (v7951 || v7952);
                v7954 = (v7953 ? 0.0f : v7950);
                v7955 = asuint(v7954);
                float v7956 = (v7946 * v7918);
                bool v7957 = (v7946 == 0.0f);
                bool v7958 = (v7918 == 0.0f);
                bool v7959 = (v7957 || v7958);
                float v7960 = (v7959 ? 0.0f : v7956);
                float v7962 = (v7935 * v7930);
                bool v7963 = (v7935 == 0.0f);
                bool v7964 = (v7930 == 0.0f);
                bool v7965 = (v7963 || v7964);
                float v7966 = (v7965 ? 0.0f : v7962);
                float v7968 = asfloat(v1276);
                v7969 = mad(v7960, v7968, v1261);
                float v7976 = max(v7940, v7966);
                float v7984 = max(v7976, v7960);
                float v7985 = asfloat(v1275);
                v7986 = mad(v7966, v7985, v1260);
                float v7987 = (v7954 * v7954);
                float v7988 = (v7915 * v7968);
                bool v7989 = (v7915 == 0.0f);
                bool v7990 = (v7968 == 0.0f);
                bool v7991 = (v7989 || v7990);
                v7992 = (v7991 ? 0.0f : v7988);
                v7993 = asuint(v7992);
                float v7994 = max(9.99999996e-13f, v7984);
                float v7995 = (v7754 * v7947);
                v7996 = (v7754 == 0.0f);
                bool v7997 = (v7947 == 0.0f);
                bool v7998 = (v7996 || v7997);
                float v7999 = (v7998 ? 0.0f : v7995);
                v8000 = saturate(v7999);
                float v8001 = (v7987 * v7987);
                float v8002 = (v7911 * v7985);
                bool v8003 = (v7911 == 0.0f);
                bool v8004 = (v7985 == 0.0f);
                bool v8005 = (v8003 || v8004);
                v8006 = (v8005 ? 0.0f : v8002);
                v8007 = asuint(v8006);
                v8008 = mad(v7994, v1285, v1266);
                v8009 = (v7994 + v1263);
                float v8010 = (v7884 ? v7905 : 0.0f);
                v8011 = mad(v8010, v7994, v1267);
                float v8012 = (v7884 ? v7928 : 0.0f);
                v8013 = mad(v8012, v7994, v1265);
                float v8014 = (v7884 ? v7909 : 0.0f);
                v8015 = mad(v8014, v7994, v1264);
                float v8016 = mad(v8001, v7886, v7885);
                v8017 = asuint(v8016);
                v8018 = (v7994 + v1268);
                bool v8019 = (1.0f > v8000);
                if (v8019) {
                    _t42 = 8021u;
                } else {
                    _t42 = 8020u;
                }
            }
            if (_t42 == 8020u)
            {
                float _t648 = v1282;
                float _t649 = v1289;
                v8225 = _t648;
                v8226 = _t649;
                _t42 = 8224u;
            }
            if (_t42 == 8021u)
            {
                float v8022 = (v1013 + -1.0f);
                uint v8023 = (v31 + 2464u);
                uint v8024 = min(v8023, 2147483584u);
                float4 v8025 = asfloat(h_ByteAddressBuffer(v32).Load4(v8024));
                float v8026 = v8025.x;
                float v8027 = WaveReadLaneFirst(v8026);
                float v8028 = v8025.y;
                float v8029 = WaveReadLaneFirst(v8028);
                float v8030 = v8025.z;
                float v8031 = WaveReadLaneFirst(v8030);
                float v8032 = v8025.w;
                float v8033 = WaveReadLaneFirst(v8032);
                uint v8034 = (v31 + 2480u);
                uint v8035 = min(v8034, 2147483584u);
                float4 v8036 = asfloat(h_ByteAddressBuffer(v32).Load4(v8035));
                float v8037 = v8036.x;
                float v8038 = WaveReadLaneFirst(v8037);
                uint v8039 = asuint(v8038);
                float v8040 = v8036.y;
                float v8041 = WaveReadLaneFirst(v8040);
                uint v8042 = asuint(v8041);
                float v8043 = v8036.z;
                float v8044 = WaveReadLaneFirst(v8043);
                uint v8045 = asuint(v8044);
                float v8046 = v8036.w;
                float v8047 = WaveReadLaneFirst(v8046);
                uint v8048 = (v31 + 2496u);
                uint v8049 = min(v8048, 2147483584u);
                float4 v8050 = asfloat(h_ByteAddressBuffer(v32).Load4(v8049));
                float v8051 = v8050.z;
                float v8052 = WaveReadLaneFirst(v8051);
                uint v8053 = (v31 + 2512u);
                uint v8054 = min(v8053, 2147483584u);
                float4 v8055 = asfloat(h_ByteAddressBuffer(v32).Load4(v8054));
                float v8056 = v8055.x;
                float v8057 = WaveReadLaneFirst(v8056);
                float v8058 = mad(v8031, v7754, 1.0f);
                float v8059 = float(v8042);
                float v8060 = float(v8039);
                float v8061 = float(v8045);
                float v8062 = log2(v8058);
                float v8063 = (-1.0f + v8059);
                float v8068 = (v8059 * v332);
                float v8069 = (-1.0f + v8060);
                float v8074 = (v8060 * v349);
                float v8075 = (-1.0f + v8061);
                float v8077 = floor(v8068);
                float v8079 = floor(v8074);
                float v8081 = (v8033 * v8062);
                bool v8082 = (v8033 == 0.0f);
                bool v8083 = (v8062 == 0.0f);
                bool v8084 = (v8082 || v8083);
                float v8085 = (v8084 ? 0.0f : v8081);
                float v8091 = min(v8063, v8077);
                float v8092 = (v1011 + -1.0f);
                float v8098 = min(v8069, v8079);
                float v8099 = (v8061 * v8085);
                bool v8100 = (v8061 == 0.0f);
                bool v8101 = (v8085 == 0.0f);
                bool v8102 = (v8100 || v8101);
                float v8103 = (v8102 ? 0.0f : v8099);
                float v8110 = WaveReadLaneFirst(asfloat(h_t252_1));
                uint v8111 = asuint(v8110);
                uint v8112 = min(v8111, NULL_SLOT);
                float4 v8115 = h_Texture3D_float4(v8112).SampleLevel(s0, float3(v349, v332, v8085), 0.0f);
                float v8116 = v8115.x;
                uint v8117 = uint(int(v8091));
                float v8118 = mad(v8000, v8092, 1.0f);
                uint v8119 = uint(int(v8098));
                float v8120 = floor(v8103);
                float v8122 = (1.0f - v1282);
                float v8123 = saturate(v8122);
                float v8124 = mad(v8118, v1009, -0.100000001f);
                float v8130 = min(v8075, v8120);
                float v8137 = max(v7954, v8006);
                float v8145 = max(v8137, v7992);
                uint v8146 = uint(int(v8130));
                float v8147 = (1.0f - v8145);
                float v8154 = WaveReadLaneFirst(asfloat(h_t252_8));
                uint v8155 = asuint(v8154);
                uint v8156 = min(v8155, NULL_SLOT);
                float4 v8159 = h_Texture3D_float4(v8156).Load(int4(int(v8119), int(v8117), int(v8146), int(0u)));
                float v8160 = v8159.x;
                float v8161 = float(int(v8146));
                float v8162 = (v8027 * v7754);
                bool v8163 = (v8027 == 0.0f);
                bool v8164 = (v8163 || v7996);
                float v8165 = (v8164 ? 0.0f : v8162);
                float v8170 = (v8052 * v8161);
                float v8171 = exp2(v8165);
                float v8176 = (v8047 * v8170);
                float v8177 = exp2(v8176);
                float v8178 = (-1.0f + v8171);
                float v8179 = (v8029 * v8178);
                bool v8180 = (v8029 == 0.0f);
                bool v8181 = (v8178 == 0.0f);
                bool v8182 = (v8180 || v8181);
                float v8183 = (v8182 ? 0.0f : v8179);
                float v8184 = saturate(v8183);
                float v8185 = (-1.0f + v8177);
                float v8186 = mad(v8184, v8124, 0.100000001f);
                float v8187 = (asfloat(0x80000000u) - v8057);
                float v8188 = mad(v8185, v8187, v7754);
                float v8193 = max(0.0f, v8188);
                float v8194 = (asfloat(0x80000000u) - v8123);
                float v8195 = mad(v8194, v8000, v8116);
                float v8196 = saturate(v8195);
                float v8197 = mad(0.100000001f, v8147, 1.0f);
                float v8198 = mad(v8022, v8196, 1.0f);
                float v8199 = (v1282 - v8196);
                float v8204 = max(0.0f, v8199);
                float v8205 = (v8160 - v8193);
                float v8210 = (v8198 * v8186);
                float v8212 = (v8197 * v8205);
                bool v8213 = (v8197 == 0.0f);
                bool v8214 = (v8205 == 0.0f);
                bool v8215 = (v8213 || v8214);
                float v8216 = (v8215 ? 0.0f : v8212);
                float v8223 = min(v8210, v8216);
                float _t650 = v8204;
                float _t651 = v8223;
                v8225 = _t650;
                v8226 = _t651;
                _t42 = 8224u;
            }
            if (_t42 == 8224u)
            {
                v8227 = max(0.100000001f, v8226);
                if (v408) {
                    _t42 = 8228u;
                } else {
                    _t42 = 8311u;
                }
            }
            if (_t42 == 8228u)
            {
                uint v8232 = (v544 + 576u);
                float4 v8233 = float4(asfloat(h_ByteAddressBuffer(v534).Load(v8232)), 0.0f, 0.0f, 0.0f);
                float v8234 = v8233.x;
                float v8235 = WaveReadLaneFirst(v8234);
                uint v8239 = (v544 + 592u);
                float2 _cl12 = asfloat(h_ByteAddressBuffer(v534).Load2(v8239));
                float v8241 = _cl12.x;
                float v8242 = WaveReadLaneFirst(v8241);
                float v8248 = _cl12.y;
                float v8249 = WaveReadLaneFirst(v8248);
                float v8250 = (1.0f / v8235);
                float v8253 = (68.0f * v8242);
                float v8254 = (v1277 * v8250);
                bool v8255 = (v1277 == 0.0f);
                bool v8256 = (v8250 == 0.0f);
                bool v8257 = (v8255 || v8256);
                float v8258 = (v8257 ? 0.0f : v8254);
                float v8259 = saturate(v8258);
                float v8260 = (v7754 * v8250);
                bool v8261 = (v7996 || v8256);
                float v8262 = (v8261 ? 0.0f : v8260);
                float v8263 = saturate(v8262);
                float v8264 = mad(v8259, v8249, 1.0f);
                float v8265 = mad(v8263, v8249, 1.0f);
                float v8266 = log2(v8264);
                float v8267 = log2(v8265);
                float v8268 = (v8253 * v8266);
                bool v8269 = (v8253 == 0.0f);
                bool v8270 = (v8266 == 0.0f);
                bool v8271 = (v8269 || v8270);
                float v8272 = (v8271 ? 0.0f : v8268);
                float v8273 = (v8253 * v8267);
                bool v8274 = (v8267 == 0.0f);
                bool v8275 = (v8269 || v8274);
                float v8276 = (v8275 ? 0.0f : v8273);
                v8277 = uint(int(v8272));
                v8278 = uint(int(v8276));
                bool v8279 = (int(v8277) < int(v8278));
                if (v8279) {
                    _t42 = 8280u;
                } else {
                    _t42 = 8311u;
                }
            }
            if (_t42 == 8280u)
            {
                uint _t652 = 0u;
                uint _t653 = v8277;
                v8282 = _t652;
                v8283 = _t653;
                _t42 = 8281u;
            }
            if (_t42 == 8281u)
            {
                uint _t654 = 0u;
                for (;;)
                {
                    float v8290 = WaveReadLaneFirst(asfloat(h_t252_28));
                    uint v8291 = asuint(v8290);
                    uint v8292 = min(v8291, NULL_SLOT);
                    h_RWTexture3D_float4(v8292)[uint3(v261, v262, v8283)] = float4(v7949, v7986, v7969, 0.0f);
                    float v8301 = WaveReadLaneFirst(asfloat(h_t252_27));
                    uint v8302 = asuint(v8301);
                    uint v8303 = min(v8302, NULL_SLOT);
                    h_RWTexture3D_float4(v8303)[uint3(v261, v262, v8283)] = float4(v7954, v8006, v7992, 1.0f);
                    v8306 = (1u + v8283);
                    bool v8307 = (v8306 == v8278);
                    if (v8307) {
                        break;
                    } else {
                        _t654 = 8308u;
                    }
                    if (_t654 == 8308u)
                    {
                        uint v8309 = (v8282 + 1u);
                        bool v8310 = (v8309 < 65536u);
                        if (v8310) {
                            uint _t655 = v8309;
                            uint _t656 = v8306;
                            v8282 = _t655;
                            v8283 = _t656;
                            continue;
                        } else {
                            return;
                        }
                    }
                }
                _t42 = 8311u;
            }
            if (_t42 == 8311u)
            {
                bool v8312 = (v926 >= v8006);
                bool v8313 = (v926 >= v7992);
                bool v8314 = (v7754 > v855);
                float v8315 = asfloat(v1258);
                float v8322 = max(v8315, v7786);
                uint v8323 = asuint(v8322);
                v8324 = (v1257 + 1u);
                bool v8325 = (0.0f < v2909);
                bool v8326 = (0.0f > v2909);
                bool v8327 = (v8325 || v8326);
                bool v8328 = (v7754 > v872);
                bool v8329 = (int(v8324) > int(9999u));
                v8330 = (v8328 ? v1258 : v8323);
                bool v8331 = (!(v926 >= v7954));
                bool v8332 = (v8312 ? v8331 : true);
                bool v8333 = (v8313 ? v8332 : true);
                bool v8334 = (v8314 ? false : v8333);
                bool v8335 = (v8327 ? false : v8334);
                bool v8336 = (v8329 ? false : v8335);
                if (v8336) {
                    _t42 = 8338u;
                } else {
                    break;
                }
            }
            if (_t42 == 8338u)
            {
                uint v8339 = (v1255 + 1u);
                bool v8340 = (v8339 < 65536u);
                if (v8340) {
                    uint _t657 = v8339;
                    uint _t658 = v7917;
                    uint _t659 = v8324;
                    uint _t660 = v8330;
                    float _t661 = v7949;
                    float _t662 = v7986;
                    float _t663 = v7969;
                    uint _t664 = v7755;
                    float _t665 = v8009;
                    float _t666 = v8015;
                    float _t667 = v8013;
                    float _t668 = v8008;
                    float _t669 = v8011;
                    float _t670 = v8018;
                    uint _t671 = v8017;
                    uint _t672 = v7873;
                    float _t673 = v7874;
                    float _t674 = v7875;
                    float _t675 = v7876;
                    uint _t676 = v7955;
                    uint _t677 = v8007;
                    uint _t678 = v7993;
                    float _t679 = v7754;
                    float _t680 = v2909;
                    float _t681 = v7877;
                    float _t682 = v7878;
                    float _t683 = v7879;
                    float _t684 = v8225;
                    float _t685 = v8227;
                    uint _t686 = v4187;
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
        _t11 = 8337u;
    }
    if (_t11 == 8337u)
    {
        uint _t687 = v8330;
        float _t688 = v7949;
        float _t689 = v7986;
        float _t690 = v7969;
        float _t691 = v8009;
        float _t692 = v8015;
        float _t693 = v8013;
        float _t694 = v8008;
        float _t695 = v8011;
        float _t696 = v8018;
        uint _t697 = v8017;
        uint _t698 = v7873;
        float _t699 = v7874;
        float _t700 = v7875;
        float _t701 = v7876;
        float _t702 = v7954;
        float _t703 = v8006;
        float _t704 = v7992;
        float _t705 = v2909;
        float _t706 = v7877;
        float _t707 = v7878;
        float _t708 = v7879;
        uint _t709 = v7755;
        uint _t710 = v7917;
        float _t711 = v7754;
        v8343 = _t687;
        v8344 = _t688;
        v8345 = _t689;
        v8346 = _t690;
        v8347 = _t691;
        v8348 = _t692;
        v8349 = _t693;
        v8350 = _t694;
        v8351 = _t695;
        v8352 = _t696;
        v8353 = _t697;
        v8354 = _t698;
        v8355 = _t699;
        v8356 = _t700;
        v8357 = _t701;
        v8358 = _t702;
        v8359 = _t703;
        v8360 = _t704;
        v8361 = _t705;
        v8362 = _t706;
        v8363 = _t707;
        v8364 = _t708;
        v8365 = _t709;
        v8366 = _t710;
        v8367 = _t711;
        _t11 = 8342u;
    }
    if (_t11 == 8341u)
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
        v8343 = _t712;
        v8344 = _t713;
        v8345 = _t714;
        v8346 = _t715;
        v8347 = _t716;
        v8348 = _t717;
        v8349 = _t718;
        v8350 = _t719;
        v8351 = _t720;
        v8352 = _t721;
        v8353 = _t722;
        v8354 = _t723;
        v8355 = _t724;
        v8356 = _t725;
        v8357 = _t726;
        v8358 = _t727;
        v8359 = _t728;
        v8360 = _t729;
        v8361 = _t730;
        v8362 = _t731;
        v8363 = _t732;
        v8364 = _t733;
        v8365 = _t734;
        v8366 = _t735;
        v8367 = _t736;
        _t11 = 8342u;
    }
    if (_t11 == 8342u)
    {
        if (v408) {
            _t11 = 8368u;
        } else {
            _t11 = 8455u;
        }
    }
    if (_t11 == 8368u)
    {
        uint v8372 = (v544 + 576u);
        float4 v8373 = float4(asfloat(h_ByteAddressBuffer(v534).Load(v8372)), 0.0f, 0.0f, 0.0f);
        float v8374 = v8373.x;
        float v8375 = WaveReadLaneFirst(v8374);
        uint v8379 = (v544 + 592u);
        float2 _cl13 = asfloat(h_ByteAddressBuffer(v534).Load2(v8379));
        float v8381 = _cl13.x;
        float v8382 = WaveReadLaneFirst(v8381);
        float v8388 = _cl13.y;
        v8389 = WaveReadLaneFirst(v8388);
        v8390 = (1.0f / v8375);
        float v8391 = (v8367 * v8390);
        bool v8392 = (v8367 == 0.0f);
        v8393 = (v8390 == 0.0f);
        bool v8394 = (v8392 || v8393);
        float v8395 = (v8394 ? 0.0f : v8391);
        float v8396 = saturate(v8395);
        float v8397 = mad(v8396, v8389, 1.0f);
        v8400 = (68.0f * v8382);
        float v8401 = log2(v8397);
        float v8402 = (v8400 * v8401);
        v8403 = (v8400 == 0.0f);
        bool v8404 = (v8401 == 0.0f);
        bool v8405 = (v8403 || v8404);
        float v8406 = (v8405 ? 0.0f : v8402);
        v8407 = uint(int(v8406));
        bool v8408 = (int(68u) > int(v8407));
        if (v8408) {
            _t11 = 8409u;
        } else {
            _t11 = 8455u;
        }
    }
    if (_t11 == 8409u)
    {
        float v8410 = (v855 * v8390);
        bool v8411 = (v855 == 0.0f);
        bool v8412 = (v8411 || v8393);
        float v8413 = (v8412 ? 0.0f : v8410);
        float v8414 = saturate(v8413);
        float v8415 = mad(v8414, v8389, 1.0f);
        float v8416 = log2(v8415);
        float v8417 = (v8400 * v8416);
        bool v8418 = (v8416 == 0.0f);
        bool v8419 = (v8403 || v8418);
        float v8420 = (v8419 ? 0.0f : v8417);
        v8421 = uint(int(v8420));
        uint _t737 = 0u;
        uint _t738 = v8407;
        v8423 = _t737;
        v8424 = _t738;
        _t11 = 8422u;
    }
    if (_t11 == 8422u)
    {
        uint _t739 = 0u;
        for (;;)
        {
            bool v8425 = (int(v8424) > int(v8421));
            float v8432 = WaveReadLaneFirst(asfloat(h_t252_28));
            uint v8433 = asuint(v8432);
            uint v8434 = min(v8433, NULL_SLOT);
            h_RWTexture3D_float4(v8434)[uint3(v261, v262, v8424)] = float4(v8344, v8345, v8346, 0.0f);
            float v8437 = (v8425 ? 0.0f : 1.0f);
            float v8444 = WaveReadLaneFirst(asfloat(h_t252_27));
            uint v8445 = asuint(v8444);
            uint v8446 = min(v8445, NULL_SLOT);
            h_RWTexture3D_float4(v8446)[uint3(v261, v262, v8424)] = float4(v8358, v8359, v8360, v8437);
            v8449 = (1u + v8424);
            bool v8450 = (v8424 == 67u);
            if (v8450) {
                break;
            } else {
                _t739 = 8451u;
            }
            if (_t739 == 8451u)
            {
                uint v8452 = (v8423 + 1u);
                bool v8453 = (v8452 < 65536u);
                if (v8453) {
                    uint _t740 = v8452;
                    uint _t741 = v8449;
                    v8423 = _t740;
                    v8424 = _t741;
                    continue;
                } else {
                    return;
                }
            }
        }
        _t11 = 8455u;
    }
    if (_t11 == 8454u)
    {
        return;
    }
    if (_t11 == 8455u)
    {
        float v8456 = (1.0f - v926);
        float v8457 = (v8359 - v926);
        float v8458 = (v8360 - v926);
        float v8459 = (v8363 - v926);
        float v8460 = (v8364 - v926);
        float v8461 = (1.0f / v8456);
        uint v8462 = asuint(v8461);
        uint v8463 = WaveReadLaneFirst(v8462);
        uint v8467 = (v81 + 56u);
        float4 v8468 = float4(asfloat(h_ByteAddressBuffer(v69).Load(v8467)), 0.0f, 0.0f, 0.0f);
        float v8469 = v8468.x;
        float v8470 = WaveReadLaneFirst(v8469);
        uint v8471 = (v8463 & 2147483647u);
        uint v8472 = (v8463 >> 23u);
        uint v8473 = (v8472 & 255u);
        uint v8474 = (v8463 & 8388607u);
        uint v8475 = (v8463 >> 31u);
        bool v8476 = (v8473 == 0u);
        bool v8477 = (v8473 == 255u);
        bool v8478 = (v8474 == 0u);
        uint v8479 = (v8463 & 4194304u);
        bool v8480 = (v8479 != 0u);
        uint v8481 = (v8478 ? 6u : 7u);
        uint v8482 = (v8476 ? v8481 : 8u);
        uint v8483 = (v8477 ? 9u : v8482);
        uint v8484 = (11u - v8483);
        bool v8485 = (v8475 != 0u);
        uint v8486 = (v8485 ? v8484 : v8483);
        uint v8487 = (v8480 ? 1u : 0u);
        bool v8488 = (v8474 != 0u);
        bool v8489 = (v8488 && v8477);
        uint v8490 = (v8489 ? v8487 : v8486);
        uint v8491 = (516u >> v8490);
        uint v8492 = (v8491 & 1u);
        bool v8493 = (v8492 != 0u);
        uint v8494 = (v8493 ? v8471 : v8463);
        float v8495 = (v8358 - v926);
        float v8496 = (v8362 - v926);
        float v8497 = asfloat(v8494);
        float v8498 = (v8497 * v8460);
        bool v8499 = (v8497 == 0.0f);
        bool v8500 = (v8460 == 0.0f);
        bool v8501 = (v8499 || v8500);
        float v8502 = (v8501 ? 0.0f : v8498);
        float v8503 = saturate(v8502);
        v8504 = asuint(v8503);
        float v8505 = (v8497 * v8495);
        bool v8506 = (v8495 == 0.0f);
        bool v8507 = (v8499 || v8506);
        float v8508 = (v8507 ? 0.0f : v8505);
        v8509 = saturate(v8508);
        v8510 = asuint(v8509);
        float v8511 = (v8497 * v8458);
        bool v8512 = (v8458 == 0.0f);
        bool v8513 = (v8499 || v8512);
        float v8514 = (v8513 ? 0.0f : v8511);
        v8515 = saturate(v8514);
        v8516 = asuint(v8515);
        float v8517 = (v8497 * v8457);
        bool v8518 = (v8457 == 0.0f);
        bool v8519 = (v8499 || v8518);
        float v8520 = (v8519 ? 0.0f : v8517);
        v8521 = saturate(v8520);
        v8522 = asuint(v8521);
        float v8523 = (v8497 * v8459);
        bool v8524 = (v8459 == 0.0f);
        bool v8525 = (v8499 || v8524);
        float v8526 = (v8525 ? 0.0f : v8523);
        float v8527 = saturate(v8526);
        v8528 = asuint(v8527);
        float v8529 = (v8497 * v8496);
        bool v8530 = (v8496 == 0.0f);
        bool v8531 = (v8499 || v8530);
        float v8532 = (v8531 ? 0.0f : v8529);
        float v8533 = saturate(v8532);
        v8534 = asuint(v8533);
        v8535 = asfloat(v8365);
        bool v8536 = (v8470 < v8535);
        bool v8537 = (!(0.0f < v8361));
        bool v8538 = (v8536 ? v8537 : true);
        if (v8538) {
            _t11 = 8680u;
        } else {
            _t11 = 8539u;
        }
    }
    if (_t11 == 8539u)
    {
        float v8540 = mad(v8535, v409, v639);
        float v8541 = mad(v8535, v410, v596);
        uint v8545 = (v147 + 1772u);
        float2 _cl15 = asfloat(h_ByteAddressBuffer(v137).Load2(v8545));
        float v8547 = _cl15.x;
        float v8548 = WaveReadLaneFirst(v8547);
        float v8554 = _cl15.y;
        float v8555 = WaveReadLaneFirst(v8554);
        uint v8559 = (v147 + 1760u);
        float2 _cl14 = asfloat(h_ByteAddressBuffer(v137).Load2(v8559));
        float v8561 = _cl14.x;
        float v8562 = WaveReadLaneFirst(v8561);
        float v8568 = _cl14.y;
        float v8569 = WaveReadLaneFirst(v8568);
        float v8570 = mad(v8562, v8540, v8548);
        float v8571 = mad(v8569, v8541, v8555);
        uint v8572 = (v16 + 608u);
        uint v8573 = (v8572 >> 5u);
        uint v8574 = (v8573 << 2u);
        uint v8575 = v8574;
        float4 v8576 = float4(asfloat(sr252.Load(v8575)), 0.0f, 0.0f, 0.0f);
        float v8577 = v8576.x;
        float v8578 = WaveReadLaneFirst(v8577);
        uint v8579 = asuint(v8578);
        uint v8580 = min(v8579, NULL_SLOT);
        float4 v8585 = h_Texture2D_float4(v8580).SampleLevel(s0, float2(v8570, v8571), 0.0f);
        float v8586 = v8585.x;
        float v8587 = v8585.y;
        float v8588 = v8585.z;
        uint v8589 = (v31 + 2576u);
        uint v8590 = min(v8589, 2147483584u);
        float4 v8591 = asfloat(h_ByteAddressBuffer(v32).Load4(v8590));
        float v8592 = v8591.x;
        float v8593 = WaveReadLaneFirst(v8592);
        float v8594 = v8591.y;
        float v8595 = WaveReadLaneFirst(v8594);
        float v8602 = WaveReadLaneFirst(asfloat(h_t252_10));
        uint v8603 = asuint(v8602);
        uint v8604 = (v8603 >> 31u);
        bool v8605 = (v8604 != 0u);
        uint v8606 = (v8605 ? HEAP_VIEW_SLOT : v8603);
        uint v8607 = (v8603 << 4u);
        uint v8608 = min(v8606, NULL_SLOT);
        float v8616 = WaveReadLaneFirst(asfloat(h_t253_31));
        uint v8617 = asuint(v8616);
        uint v8618 = (v8605 ? v8607 : v8617);
        uint v8622 = (v8618 + 8u);
        float4 v8623 = float4(asfloat(h_ByteAddressBuffer(v8608).Load(v8622)), 0.0f, 0.0f, 0.0f);
        float v8624 = v8623.x;
        float v8625 = WaveReadLaneFirst(v8624);
        float v8626 = mad(v8535, v8593, v8595);
        float v8627 = saturate(v8626);
        float v8628 = max(0.0500000007f, v8627);
        float v8633 = (v8625 * v8586);
        float v8638 = (v8625 * v8587);
        float v8643 = (v8625 * v8588);
        float v8649 = (v8633 * v8509);
        float v8654 = (v8638 * v8521);
        float v8659 = (v8643 * v8515);
        float v8666 = max(v8633, v8638);
        float v8674 = max(v8666, v8643);
        float v8675 = mad(v8649, v8628, v8344);
        float v8676 = mad(v8654, v8628, v8345);
        float v8677 = mad(v8659, v8628, v8346);
        float v8678 = mad(v8674, v8535, v8350);
        float v8679 = (v8674 + v8347);
        uint _t742 = 0u;
        uint _t743 = 0u;
        float _t744 = v8675;
        float _t745 = v8676;
        float _t746 = v8677;
        float _t747 = v8679;
        float _t748 = v8678;
        uint _t749 = v8365;
        uint _t750 = 0u;
        v8682 = _t742;
        v8683 = _t743;
        v8684 = _t744;
        v8685 = _t745;
        v8686 = _t746;
        v8687 = _t747;
        v8688 = _t748;
        v8689 = _t749;
        v8690 = _t750;
        _t11 = 8681u;
    }
    if (_t11 == 8680u)
    {
        uint _t751 = v8516;
        uint _t752 = v8522;
        float _t753 = v8344;
        float _t754 = v8345;
        float _t755 = v8346;
        float _t756 = v8347;
        float _t757 = v8350;
        uint _t758 = v8353;
        uint _t759 = v8510;
        v8682 = _t751;
        v8683 = _t752;
        v8684 = _t753;
        v8685 = _t754;
        v8686 = _t755;
        v8687 = _t756;
        v8688 = _t757;
        v8689 = _t758;
        v8690 = _t759;
        _t11 = 8681u;
    }
    if (_t11 == 8681u)
    {
        bool v8691 = (0u == v919);
        bool v8692 = (0u != v8354);
        float v8693 = (v576 + v576);
        bool v8694 = (v8692 || v8691);
        v8695 = (v8694 ? v8528 : v8690);
        v8696 = (v8694 ? v8357 : v8684);
        v8697 = (v8694 ? v8504 : v8683);
        v8698 = (v8694 ? v8534 : v8682);
        float v8699 = asfloat(v8689);
        float v8705 = min(v8699, v248);
        v8706 = (v8694 ? v8356 : v8685);
        v8707 = (v8694 ? v8355 : v8686);
        bool v8708 = (v8699 > v920);
        v8709 = (v8708 ? v8705 : v248);
        bool v8710 = (v8693 > v248);
        if (v8710) {
            _t11 = 8712u;
        } else {
            _t11 = 8711u;
        }
    }
    if (_t11 == 8711u)
    {
        uint _t760 = v8682;
        uint _t761 = v8683;
        uint _t762 = v8690;
        v8743 = _t760;
        v8744 = _t761;
        v8745 = _t762;
        _t11 = 8742u;
    }
    if (_t11 == 8712u)
    {
        uint v8713 = (v31 + 2576u);
        uint v8714 = min(v8713, 2147483584u);
        float4 v8715 = asfloat(h_ByteAddressBuffer(v32).Load4(v8714));
        float v8716 = v8715.x;
        float v8717 = WaveReadLaneFirst(v8716);
        float v8718 = v8715.y;
        float v8719 = WaveReadLaneFirst(v8718);
        float v8720 = mad(v248, v8717, v8719);
        float v8721 = saturate(v8720);
        float v8722 = max(0.0500000007f, v8721);
        float v8723 = asfloat(v8690);
        float v8728 = (v8722 * v8723);
        uint v8729 = asuint(v8728);
        float v8730 = asfloat(v8683);
        float v8734 = (v8722 * v8730);
        uint v8735 = asuint(v8734);
        float v8736 = asfloat(v8682);
        float v8740 = (v8722 * v8736);
        uint v8741 = asuint(v8740);
        uint _t763 = v8741;
        uint _t764 = v8735;
        uint _t765 = v8729;
        v8743 = _t763;
        v8744 = _t764;
        v8745 = _t765;
        _t11 = 8742u;
    }
    if (_t11 == 8742u)
    {
        float v8746 = (1.0f / v8687);
        bool v8747 = (0.0f < v8687);
        float v8748 = (1.0f / v8352);
        bool v8749 = (0.0f < v8352);
        float v8750 = asfloat(v8366);
        float v8751 = max(1.0f, v8750);
        float v8752 = (v8688 * v8746);
        bool v8753 = (v8688 == 0.0f);
        bool v8754 = (v8746 == 0.0f);
        bool v8755 = (v8753 || v8754);
        float v8756 = (v8755 ? 0.0f : v8752);
        float v8757 = (v8351 * v8748);
        bool v8758 = (v8351 == 0.0f);
        bool v8759 = (v8748 == 0.0f);
        bool v8760 = (v8758 || v8759);
        float v8761 = (v8760 ? 0.0f : v8757);
        float v8762 = (v8747 ? v8756 : v8688);
        bool v8763 = (0.0f > v8687);
        bool v8764 = (v8747 || v8763);
        float v8765 = (v8349 * v8748);
        bool v8766 = (v8349 == 0.0f);
        bool v8767 = (v8766 || v8759);
        float v8768 = (v8767 ? 0.0f : v8765);
        float v8769 = (v8348 * v8748);
        bool v8770 = (v8348 == 0.0f);
        bool v8771 = (v8770 || v8759);
        float v8772 = (v8771 ? 0.0f : v8769);
        float v8773 = (0.5f - v349);
        float v8774 = (v8764 ? v8762 : v8709);
        uint v8775 = (v31 + 2576u);
        uint v8776 = min(v8775, 2147483584u);
        float4 v8777 = asfloat(h_ByteAddressBuffer(v32).Load4(v8776));
        float v8778 = v8777.x;
        float v8779 = WaveReadLaneFirst(v8778);
        float v8780 = v8777.y;
        float v8781 = WaveReadLaneFirst(v8780);
        uint v8782 = (v509 + 416u);
        uint v8783 = min(v8782, 2147483584u);
        float4 v8784 = asfloat(h_ByteAddressBuffer(v510).Load4(v8783));
        float v8785 = v8784.x;
        float v8786 = WaveReadLaneFirst(v8785);
        float v8787 = v8784.y;
        float v8788 = WaveReadLaneFirst(v8787);
        float v8789 = v8784.w;
        float v8790 = WaveReadLaneFirst(v8789);
        uint v8791 = (v509 + 432u);
        uint v8792 = min(v8791, 2147483584u);
        float4 v8793 = asfloat(h_ByteAddressBuffer(v510).Load4(v8792));
        float v8794 = v8793.x;
        float v8795 = WaveReadLaneFirst(v8794);
        float v8796 = v8793.y;
        float v8797 = WaveReadLaneFirst(v8796);
        float v8798 = v8793.w;
        float v8799 = WaveReadLaneFirst(v8798);
        uint v8800 = (v509 + 448u);
        uint v8801 = min(v8800, 2147483584u);
        float4 v8802 = asfloat(h_ByteAddressBuffer(v510).Load4(v8801));
        float v8803 = v8802.x;
        float v8804 = WaveReadLaneFirst(v8803);
        float v8805 = v8802.y;
        float v8806 = WaveReadLaneFirst(v8805);
        float v8807 = v8802.w;
        float v8808 = WaveReadLaneFirst(v8807);
        uint v8809 = (v509 + 464u);
        uint v8810 = min(v8809, 2147483584u);
        float4 v8811 = asfloat(h_ByteAddressBuffer(v510).Load4(v8810));
        float v8812 = v8811.x;
        float v8813 = WaveReadLaneFirst(v8812);
        float v8814 = v8811.y;
        float v8815 = WaveReadLaneFirst(v8814);
        float v8816 = v8811.w;
        float v8817 = WaveReadLaneFirst(v8816);
        float v8818 = mad(v8774, v409, v639);
        float v8819 = mad(v8774, v410, v596);
        float v8820 = mad(v8774, v411, v598);
        float v8827 = WaveReadLaneFirst(asfloat(h_t252_10));
        uint v8828 = asuint(v8827);
        uint v8829 = (v8828 >> 31u);
        bool v8830 = (v8829 != 0u);
        uint v8831 = (v8830 ? HEAP_VIEW_SLOT : v8828);
        uint v8832 = (v8828 << 4u);
        uint v8833 = min(v8831, NULL_SLOT);
        float v8841 = WaveReadLaneFirst(asfloat(h_t253_31));
        uint v8842 = asuint(v8841);
        uint v8843 = (v8830 ? v8832 : v8842);
        uint v8847 = (v8843 + 4u);
        float4 v8848 = float4(asfloat(h_ByteAddressBuffer(v8833).Load(v8847)), 0.0f, 0.0f, 0.0f);
        float v8849 = v8848.x;
        float v8850 = WaveReadLaneFirst(v8849);
        float v8851 = (0.5f - v332);
        float v8852 = (v8749 ? v8761 : 0.0f);
        float v8853 = (v8818 + v8852);
        float v8854 = (v8749 ? v8768 : 0.0f);
        float v8855 = (v8819 + v8854);
        float v8856 = (1.0f / v8751);
        float v8857 = (v8749 ? v8772 : 0.0f);
        float v8858 = (v8820 + v8857);
        float v8859 = (v517 + v8853);
        float v8860 = (v519 + v8855);
        float v8861 = (v521 + v8858);
        float v8862 = asfloat(v918);
        float v8863 = mad(v8862, v8779, v8781);
        float v8864 = saturate(v8863);
        float v8865 = (v8687 * v8856);
        bool v8866 = (v8687 == 0.0f);
        bool v8867 = (v8856 == 0.0f);
        bool v8868 = (v8866 || v8867);
        float v8869 = (v8868 ? 0.0f : v8865);
        float v8870 = (v8790 * v8859);
        bool v8871 = (v8790 == 0.0f);
        bool v8872 = (v8859 == 0.0f);
        bool v8873 = (v8871 || v8872);
        float v8874 = (v8873 ? 0.0f : v8870);
        float v8875 = (v8786 * v8859);
        bool v8876 = (v8786 == 0.0f);
        bool v8877 = (v8876 || v8872);
        float v8878 = (v8877 ? 0.0f : v8875);
        float v8879 = (v8788 * v8859);
        bool v8880 = (v8788 == 0.0f);
        bool v8881 = (v8880 || v8872);
        float v8882 = (v8881 ? 0.0f : v8879);
        float v8883 = max(0.0500000007f, v8864);
        float v8884 = mad(v8799, v8860, v8874);
        float v8885 = mad(v8795, v8860, v8878);
        float v8886 = mad(v8797, v8860, v8882);
        float v8887 = (v8850 * v8684);
        bool v8888 = (v8850 == 0.0f);
        bool v8889 = (v8684 == 0.0f);
        bool v8890 = (v8888 || v8889);
        float v8891 = (v8890 ? 0.0f : v8887);
        float v8892 = asfloat(v8695);
        float v8897 = (v8883 * v8892);
        float v8898 = mad(v8808, v8861, v8884);
        float v8899 = mad(v8804, v8861, v8885);
        float v8900 = mad(v8806, v8861, v8886);
        float v8901 = asfloat(v8698);
        float v8905 = (v8883 * v8901);
        float v8906 = asfloat(v8697);
        float v8910 = (v8883 * v8906);
        float v8911 = (v8817 + v8898);
        float v8912 = (v8813 + v8899);
        float v8913 = (v8815 + v8900);
        float v8914 = (v8850 * v8685);
        bool v8915 = (v8685 == 0.0f);
        bool v8916 = (v8888 || v8915);
        float v8917 = (v8916 ? 0.0f : v8914);
        float v8918 = (v8850 * v8686);
        bool v8919 = (v8686 == 0.0f);
        bool v8920 = (v8888 || v8919);
        float v8921 = (v8920 ? 0.0f : v8918);
        float v8922 = (1.0f / v8911);
        float v8923 = (v8850 * v8696);
        bool v8924 = (v8696 == 0.0f);
        bool v8925 = (v8888 || v8924);
        float v8926 = (v8925 ? 0.0f : v8923);
        float v8927 = (v8850 * v8706);
        bool v8928 = (v8706 == 0.0f);
        bool v8929 = (v8888 || v8928);
        float v8930 = (v8929 ? 0.0f : v8927);
        float v8931 = (v8850 * v8707);
        bool v8932 = (v8707 == 0.0f);
        bool v8933 = (v8888 || v8932);
        float v8934 = (v8933 ? 0.0f : v8931);
        uint v8935 = (v15 + 512u);
        uint v8936 = (v8935 >> 5u);
        uint v8937 = (v8936 << 2u);
        uint v8938 = v8937;
        float4 v8939 = float4(asfloat(sr252.Load(v8938)), 0.0f, 0.0f, 0.0f);
        float v8940 = v8939.x;
        float v8941 = WaveReadLaneFirst(v8940);
        uint v8942 = asuint(v8941);
        uint v8943 = min(v8942, NULL_SLOT);
        h_RWTexture2D_float4(v8943)[uint2(v233, v232)] = float4(v8891, v8917, v8921, 0.0f);
        float v8946 = (0.715399981f * v8917);
        bool v8947 = (v8917 == 0.0f);
        float v8948 = (v8947 ? 0.0f : v8946);
        uint v8949 = (v15 + 448u);
        uint v8950 = (v8949 >> 5u);
        uint v8951 = (v8950 << 2u);
        uint v8952 = v8951;
        float4 v8953 = float4(asfloat(sr252.Load(v8952)), 0.0f, 0.0f, 0.0f);
        float v8954 = v8953.x;
        float v8955 = WaveReadLaneFirst(v8954);
        uint v8956 = asuint(v8955);
        uint v8957 = min(v8956, NULL_SLOT);
        h_RWTexture2D_float4(v8957)[uint2(v233, v232)] = float4(v8926, v8930, v8934, 0.0f);
        float v8960 = asfloat(v8745);
        float v8961 = asfloat(v8744);
        float v8962 = asfloat(v8743);
        uint v8963 = (v15 + 320u);
        uint v8964 = (v8963 >> 5u);
        uint v8965 = (v8964 << 2u);
        uint v8966 = v8965;
        float4 v8967 = float4(asfloat(sr252.Load(v8966)), 0.0f, 0.0f, 0.0f);
        float v8968 = v8967.x;
        float v8969 = WaveReadLaneFirst(v8968);
        uint v8970 = asuint(v8969);
        uint v8971 = min(v8970, NULL_SLOT);
        h_RWTexture2D_float4(v8971)[uint2(v233, v232)] = float4(v8960, v8961, v8962, 0.0f);
        float v8974 = (v8912 * v8922);
        bool v8975 = (v8912 == 0.0f);
        bool v8976 = (v8922 == 0.0f);
        bool v8977 = (v8975 || v8976);
        float v8978 = (v8977 ? 0.0f : v8974);
        float v8979 = (v8913 * v8922);
        bool v8980 = (v8913 == 0.0f);
        bool v8981 = (v8980 || v8976);
        float v8982 = (v8981 ? 0.0f : v8979);
        uint v8983 = (v15 + 288u);
        uint v8984 = (v8983 >> 5u);
        uint v8985 = (v8984 << 2u);
        uint v8986 = v8985;
        float4 v8987 = float4(asfloat(sr252.Load(v8986)), 0.0f, 0.0f, 0.0f);
        float v8988 = v8987.x;
        float v8989 = WaveReadLaneFirst(v8988);
        uint v8990 = asuint(v8989);
        uint v8991 = min(v8990, NULL_SLOT);
        h_RWTexture2D_float4(v8991)[uint2(v233, v232)] = float4(v8897, v8910, v8905, 0.0f);
        float v8994 = mad(0.212500006f, v8891, v8948);
        float v8995 = asfloat(v8343);
        float v8996 = max(9.99999997e-07f, v8995);
        float v8997 = mad(0.5f, v8978, v8773);
        float v8998 = mad(-0.5f, v8982, v8851);
        float v8999 = mad(0.0720999986f, v8921, v8994);
        float v9006 = max(v8960, v8961);
        float v9014 = max(v9006, v8962);
        uint v9015 = (v15 + 480u);
        uint v9016 = (v9015 >> 5u);
        uint v9017 = (v9016 << 2u);
        uint v9018 = v9017;
        float4 v9019 = float4(asfloat(sr252.Load(v9018)), 0.0f, 0.0f, 0.0f);
        float v9020 = v9019.x;
        float v9021 = WaveReadLaneFirst(v9020);
        uint v9022 = asuint(v9021);
        uint v9023 = min(v9022, NULL_SLOT);
        h_RWTexture2D_float4(v9023)[uint2(v233, v232)] = float4(v8997, v8998, v8762, v8869);
        uint v9026 = (v15 + 576u);
        uint v9027 = (v9026 >> 5u);
        uint v9028 = (v9027 << 2u);
        uint v9029 = v9028;
        float4 v9030 = float4(asfloat(sr252.Load(v9029)), 0.0f, 0.0f, 0.0f);
        float v9031 = v9030.x;
        float v9032 = WaveReadLaneFirst(v9031);
        uint v9033 = asuint(v9032);
        uint v9034 = min(v9033, NULL_SLOT);
        float4 v9037 = h_RWTexture2D_float4(v9034)[uint2(v233, v232)];
        float v9038 = v9037.y;
        float v9039 = v9037.z;
        float v9040 = v9037.w;
        h_RWTexture2D_float4(v9034)[uint2(v233, v232)] = float4(v8996, v9038, v9039, v9040);
        uint v9041 = (v15 + 416u);
        uint v9042 = (v9041 >> 5u);
        uint v9043 = (v9042 << 2u);
        uint v9044 = v9043;
        float4 v9045 = float4(asfloat(sr252.Load(v9044)), 0.0f, 0.0f, 0.0f);
        float v9046 = v9045.x;
        float v9047 = WaveReadLaneFirst(v9046);
        uint v9048 = asuint(v9047);
        uint v9049 = min(v9048, NULL_SLOT);
        float4 v9052 = h_RWTexture2D_float4(v9049)[uint2(v233, v232)];
        float v9053 = v9052.x;
        float v9054 = v9052.y;
        float v9055 = v9052.z;
        float v9056 = v9052.w;
        float v9057 = mad(v9053, v9014, v8999);
        h_RWTexture2D_float4(v9049)[uint2(v233, v232)] = float4(v9057, v9054, v9055, v9056);
        uint v9058 = (v15 + 544u);
        uint v9059 = (v9058 >> 5u);
        uint v9060 = (v9059 << 2u);
        uint v9061 = v9060;
        float4 v9062 = float4(asfloat(sr252.Load(v9061)), 0.0f, 0.0f, 0.0f);
        float v9063 = v9062.x;
        float v9064 = WaveReadLaneFirst(v9063);
        uint v9065 = asuint(v9064);
        uint v9066 = min(v9065, NULL_SLOT);
        h_RWTexture2D_float4(v9066)[uint2(v233, v232)] = float4(0.0f, 0.0f, 0.0f, 0.0f);
        return;
    }
}
