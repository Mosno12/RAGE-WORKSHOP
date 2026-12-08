// larp-dxc: -Gis
// // Lifted lossless exact optimization of 6695d7f5e3f6d351.pixel (v1.2.4-rtx5060, GIS_H).
#include "view_heap_layout.hlsli"

cbuffer UserData : register(b0, space0) { uint4 ud[4]; };
ByteAddressBuffer sr252 : register(t252, space1);
ByteAddressBuffer sr253 : register(t253, space1);
SamplerState s0 : register(s0, space0);
SamplerState s1 : register(s1, space0);
SamplerState s2 : register(s2, space0);

ByteAddressBuffer h_ByteAddressBuffer(uint i) { ByteAddressBuffer r = ResourceDescriptorHeap[i]; return r; }
Texture2D<float4> h_Texture2D_float4(uint i) { Texture2D<float4> r = ResourceDescriptorHeap[i]; return r; }
Texture2DArray<float4> h_Texture2DArray_float4(uint i) { Texture2DArray<float4> r = ResourceDescriptorHeap[i]; return r; }
Texture3D<float4> h_Texture3D_float4(uint i) { Texture3D<float4> r = ResourceDescriptorHeap[i]; return r; }
SamplerState heap_samp(uint i) { SamplerState r = SamplerDescriptorHeap[i]; return r; }
SamplerComparisonState heap_cmp_samp(uint i) { SamplerComparisonState r = SamplerDescriptorHeap[i]; return r; }

struct PSIn
{
    float4 f0 : SV_Position;
    float4 f1 : TEXCOORD0;
    float4 f2 : TEXCOORD1;
    float4 f3 : TEXCOORD2;
    float4 f4 : TEXCOORD3;
    float3 f5 : TEXCOORD4;
    float f6 : TEXCOORD7;
    float3 f7 : TEXCOORD5;
    float f8 : TEXCOORD8;
    float3 f9 : TEXCOORD6;
    float f10 : TEXCOORD14;
    float4 f11 : TEXCOORD11;
    float3 f12 : TEXCOORD12;
    float f13 : TEXCOORD15;
    float f14 : TEXCOORD16;
    float3 f15 : TANGENT0;
    float4 f16 : TEXCOORD18;
    float3 f17 : TANGENT1;
    float f18 : COLOR1;
    bool f19 : SV_IsFrontFace;
};

struct PSOut
{
    float4 f0 : SV_Target0;
    float4 f1 : SV_Target1;
    float4 f2 : SV_Target2;
    float4 f3 : SV_Target3;
    float2 f4 : SV_Target4;
    float4 f5 : SV_Target5;
};

PSOut main(PSIn _in)
{
    PSOut _out = (PSOut)0;
    // Hoisted invariant table/shift loads
    uint h_t252_0 = sr252.Load(min(((ud[2].y >> 5u) << 2u), 2147483584u));
    uint h_t252_1 = sr252.Load(min((((ud[2].x + 1760u) >> 5u) << 2u), 2147483584u));
    uint h_t252_2 = sr252.Load(min((((ud[2].x + 2624u) >> 5u) << 2u), 2147483584u));
    uint h_t252_3 = sr252.Load(min((((ud[2].x + 32u) >> 5u) << 2u), 2147483584u));
    uint h_t252_4 = sr252.Load(min((((ud[2].x + 6144u) >> 5u) << 2u), 2147483584u));
    uint h_t252_5 = sr252.Load(min((((ud[2].x + 64u) >> 5u) << 2u), 2147483584u));
    uint h_t252_6 = sr252.Load(min((((ud[2].x + 768u) >> 5u) << 2u), 2147483584u));
    uint h_t252_7 = sr252.Load(min((((ud[2].y + 192u) >> 5u) << 2u), 2147483584u));
    uint h_t252_8 = sr252.Load(min((((ud[2].y + 256u) >> 5u) << 2u), 2147483584u));
    uint h_t252_9 = sr252.Load(min((((ud[2].y + 288u) >> 5u) << 2u), 2147483584u));
    uint h_t252_10 = sr252.Load(min((((ud[2].y + 320u) >> 5u) << 2u), 2147483584u));
    uint h_t252_11 = sr252.Load(min((((ud[2].y + 64u) >> 5u) << 2u), 2147483584u));
    uint h_t252_12 = sr252.Load(min((((ud[2].y + 96u) >> 5u) << 2u), 2147483584u));
    uint h_t253_13 = sr253.Load(min((min(h_t252_0, 2097151u) << 2u), 2147483584u));
    uint h_t253_14 = sr253.Load(min((min(h_t252_1, 2097151u) << 2u), 2147483584u));
    uint h_t253_15 = sr253.Load(min((min(h_t252_2, 2097151u) << 2u), 2147483584u));
    uint h_t253_16 = sr253.Load(min((min(h_t252_3, 2097151u) << 2u), 2147483584u));
    uint h_t253_17 = sr253.Load(min((min(h_t252_5, 2097151u) << 2u), 2147483584u));
    uint h_t253_18 = sr253.Load(min((min(h_t252_6, 2097151u) << 2u), 2147483584u));
    uint h_t253_19 = sr253.Load(min((min(h_t252_7, 2097151u) << 2u), 2147483584u));
    uint h_t253_20 = sr253.Load(min((min(h_t252_11, 2097151u) << 2u), 2147483584u));
    uint h_t253_21 = sr253.Load(min((min(h_t252_12, 2097151u) << 2u), 2147483584u));
    float v341 = 0.0f;
    float v342 = 0.0f;
    float v760 = 0.0f;
    float v761 = 0.0f;
    float v762 = 0.0f;
    float v819 = 0.0f;
    float v820 = 0.0f;
    float v821 = 0.0f;
    uint v847 = 0u;
    float v848 = 0.0f;
    float v849 = 0.0f;
    uint v850 = 0u;
    float v851 = 0.0f;
    float v852 = 0.0f;
    float v1173 = 0.0f;
    float v1174 = 0.0f;
    uint v1175 = 0u;
    float v1176 = 0.0f;
    float v1177 = 0.0f;
    uint v1382 = 0u;
    float v1383 = 0.0f;
    float v1384 = 0.0f;
    float v1385 = 0.0f;
    float v1386 = 0.0f;
    float v1387 = 0.0f;
    float v1388 = 0.0f;
    float v1389 = 0.0f;
    float v1390 = 0.0f;
    float v1391 = 0.0f;
    float v1392 = 0.0f;
    float v1393 = 0.0f;
    uint v1432 = 0u;
    float v1433 = 0.0f;
    float v1434 = 0.0f;
    float v1435 = 0.0f;
    float v1436 = 0.0f;
    float v1437 = 0.0f;
    float v1438 = 0.0f;
    float v1439 = 0.0f;
    float v1440 = 0.0f;
    float v1441 = 0.0f;
    uint v1442 = 0u;
    float v1443 = 0.0f;
    float v1444 = 0.0f;
    uint v1565 = 0u;
    uint v1566 = 0u;
    uint v1567 = 0u;
    uint v1568 = 0u;
    uint v1569 = 0u;
    uint v1570 = 0u;
    uint v1571 = 0u;
    uint v1572 = 0u;
    uint v1573 = 0u;
    uint v1574 = 0u;
    uint v1575 = 0u;
    float v1576 = 0.0f;
    float v1577 = 0.0f;
    float v1578 = 0.0f;
    float v1579 = 0.0f;
    float v1580 = 0.0f;
    float v1581 = 0.0f;
    float v1582 = 0.0f;
    float v1583 = 0.0f;
    float v1584 = 0.0f;
    float v1585 = 0.0f;
    float v1586 = 0.0f;
    float v1587 = 0.0f;
    float v1588 = 0.0f;
    float v1589 = 0.0f;
    float v1590 = 0.0f;
    float v1591 = 0.0f;
    float v1592 = 0.0f;
    float v2079 = 0.0f;
    float v2224 = 0.0f;
    float v2225 = 0.0f;
    float v2226 = 0.0f;
    float v2227 = 0.0f;
    float v2228 = 0.0f;
    float v2229 = 0.0f;
    uint v2293 = 0u;
    float v2294 = 0.0f;
    float v2377 = 0.0f;
    float v2378 = 0.0f;
    float v2379 = 0.0f;
    float v2458 = 0.0f;
    float v2459 = 0.0f;
    float v2460 = 0.0f;
    float v2461 = 0.0f;
    float v2462 = 0.0f;
    float v2463 = 0.0f;
    float v2464 = 0.0f;
    float v2465 = 0.0f;
    float v2466 = 0.0f;
    float v2467 = 0.0f;
    float v2468 = 0.0f;
    float v2469 = 0.0f;
    float v2470 = 0.0f;
    float v2471 = 0.0f;
    float v2472 = 0.0f;
    uint v2475 = 0u;
    uint v2476 = 0u;
    uint v2477 = 0u;
    uint v2478 = 0u;
    uint v2479 = 0u;
    uint v2480 = 0u;
    uint v2481 = 0u;
    uint v2482 = 0u;
    uint v2483 = 0u;
    float v2484 = 0.0f;
    float v2485 = 0.0f;
    float v2486 = 0.0f;
    float v2487 = 0.0f;
    float v2488 = 0.0f;
    float v2489 = 0.0f;
    float v2490 = 0.0f;
    float v2491 = 0.0f;
    float v2492 = 0.0f;
    float v2493 = 0.0f;
    float v2494 = 0.0f;
    float v2495 = 0.0f;
    float v2496 = 0.0f;
    float v2497 = 0.0f;
    float v2498 = 0.0f;
    float v2499 = 0.0f;
    float v2500 = 0.0f;
    uint v2509 = 0u;
    uint v2510 = 0u;
    uint v2511 = 0u;
    uint v2512 = 0u;
    uint v2513 = 0u;
    uint v2514 = 0u;
    uint v2515 = 0u;
    uint v2516 = 0u;
    uint v2517 = 0u;
    float v2518 = 0.0f;
    float v2519 = 0.0f;
    float v2520 = 0.0f;
    float v2521 = 0.0f;
    float v2522 = 0.0f;
    float v2523 = 0.0f;
    float v2524 = 0.0f;
    float v2525 = 0.0f;
    float v2526 = 0.0f;
    float v2527 = 0.0f;
    float v2528 = 0.0f;
    float v2529 = 0.0f;
    float v2530 = 0.0f;
    float v2531 = 0.0f;
    float v2532 = 0.0f;
    float v2533 = 0.0f;
    float v2534 = 0.0f;
    float v2665 = 0.0f;
    float v2666 = 0.0f;
    float v2667 = 0.0f;
    float v2668 = 0.0f;
    float v2669 = 0.0f;
    float v2670 = 0.0f;
    float v2671 = 0.0f;
    uint v2880 = 0u;
    uint v2881 = 0u;
    uint v2882 = 0u;
    uint v2883 = 0u;
    uint v2884 = 0u;
    uint v2885 = 0u;
    uint v2886 = 0u;
    float v2887 = 0.0f;
    float v2888 = 0.0f;
    float v2889 = 0.0f;
    uint v2971 = 0u;
    uint v2972 = 0u;
    uint v2973 = 0u;
    uint v2974 = 0u;
    float v2975 = 0.0f;
    uint v2999 = 0u;
    uint v3000 = 0u;
    uint v3001 = 0u;
    uint v3002 = 0u;
    float v3003 = 0.0f;
    float v3004 = 0.0f;
    uint v3056 = 0u;
    uint v3057 = 0u;
    uint v3058 = 0u;
    uint v3059 = 0u;
    uint v3060 = 0u;
    float v3061 = 0.0f;
    float v3062 = 0.0f;
    float v3063 = 0.0f;
    uint v3153 = 0u;
    uint v3154 = 0u;
    uint v3155 = 0u;
    uint v3156 = 0u;
    uint v3157 = 0u;
    float v3158 = 0.0f;
    float v3159 = 0.0f;
    float v3160 = 0.0f;
    uint v3179 = 0u;
    uint v3180 = 0u;
    uint v3181 = 0u;
    uint v3182 = 0u;
    uint v3183 = 0u;
    uint v3184 = 0u;
    uint v3185 = 0u;
    float v3186 = 0.0f;
    float v3187 = 0.0f;
    float v3188 = 0.0f;
    uint v3189 = 0u;
    uint v3245 = 0u;
    uint v3246 = 0u;
    uint v3247 = 0u;
    uint v3248 = 0u;
    float v3249 = 0.0f;
    uint v3287 = 0u;
    uint v3288 = 0u;
    uint v3289 = 0u;
    uint v3290 = 0u;
    uint v3291 = 0u;
    float v3292 = 0.0f;
    float v3293 = 0.0f;
    float v3294 = 0.0f;
    uint v3295 = 0u;
    uint v3491 = 0u;
    uint v3492 = 0u;
    uint v3493 = 0u;
    uint v3494 = 0u;
    uint v3495 = 0u;
    uint v3496 = 0u;
    uint v3497 = 0u;
    uint v3498 = 0u;
    uint v3499 = 0u;
    float v3500 = 0.0f;
    float v3501 = 0.0f;
    uint v3502 = 0u;
    uint v3539 = 0u;
    uint v3540 = 0u;
    uint v3541 = 0u;
    uint v3542 = 0u;
    uint v3543 = 0u;
    float v3544 = 0.0f;
    float v3545 = 0.0f;
    float v3546 = 0.0f;
    float v3547 = 0.0f;
    float v3548 = 0.0f;
    float v3549 = 0.0f;
    float v3550 = 0.0f;
    uint v3751 = 0u;
    uint v3752 = 0u;
    float v3753 = 0.0f;
    uint v3767 = 0u;
    uint v3768 = 0u;
    float v3769 = 0.0f;
    float v3833 = 0.0f;
    float v3834 = 0.0f;
    float v3835 = 0.0f;
    float v3836 = 0.0f;
    uint v3852 = 0u;
    uint v3853 = 0u;
    uint v3854 = 0u;
    uint v3855 = 0u;
    uint v3856 = 0u;
    uint v3857 = 0u;
    float v3858 = 0.0f;
    float v3859 = 0.0f;
    uint v3930 = 0u;
    uint v3931 = 0u;
    uint v3932 = 0u;
    uint v3933 = 0u;
    uint v3934 = 0u;
    uint v3935 = 0u;
    uint v3936 = 0u;
    uint v3937 = 0u;
    float v3938 = 0.0f;
    uint v3950 = 0u;
    uint v3951 = 0u;
    uint v3952 = 0u;
    uint v3953 = 0u;
    uint v3954 = 0u;
    uint v3955 = 0u;
    uint v3956 = 0u;
    uint v3957 = 0u;
    uint v3958 = 0u;
    uint v3959 = 0u;
    uint v3960 = 0u;
    uint v3961 = 0u;
    float v3962 = 0.0f;
    float v3963 = 0.0f;
    float v3964 = 0.0f;
    float v3965 = 0.0f;
    float v3966 = 0.0f;
    float v3967 = 0.0f;
    float v3968 = 0.0f;
    uint v4023 = 0u;
    uint v4024 = 0u;
    uint v4025 = 0u;
    uint v4026 = 0u;
    uint v4027 = 0u;
    uint v4028 = 0u;
    uint v4029 = 0u;
    uint v4030 = 0u;
    float v4031 = 0.0f;
    float v4032 = 0.0f;
    float v4033 = 0.0f;
    uint v4111 = 0u;
    uint v4112 = 0u;
    uint v4113 = 0u;
    uint v4114 = 0u;
    uint v4115 = 0u;
    uint v4116 = 0u;
    uint v4117 = 0u;
    uint v4118 = 0u;
    float v4119 = 0.0f;
    float v4120 = 0.0f;
    float v4121 = 0.0f;
    uint v4164 = 0u;
    uint v4165 = 0u;
    uint v4166 = 0u;
    float v4167 = 0.0f;
    float v4168 = 0.0f;
    float v4169 = 0.0f;
    float v4170 = 0.0f;
    float v4171 = 0.0f;
    float v4323 = 0.0f;
    float v4337 = 0.0f;
    uint v4414 = 0u;
    uint v4415 = 0u;
    uint v4416 = 0u;
    uint v4417 = 0u;
    float v4418 = 0.0f;
    float v4419 = 0.0f;
    uint v4476 = 0u;
    uint v4477 = 0u;
    uint v4478 = 0u;
    uint v4479 = 0u;
    uint v4480 = 0u;
    uint v4481 = 0u;
    uint v4482 = 0u;
    uint v4483 = 0u;
    uint v4484 = 0u;
    uint v4485 = 0u;
    float v4486 = 0.0f;
    float v4487 = 0.0f;
    float v4488 = 0.0f;
    float v4489 = 0.0f;
    float v4490 = 0.0f;
    float v4491 = 0.0f;
    float v4492 = 0.0f;
    float v4493 = 0.0f;
    uint v4511 = 0u;
    uint v4512 = 0u;
    uint v4513 = 0u;
    uint v4514 = 0u;
    uint v4515 = 0u;
    uint v4516 = 0u;
    uint v4517 = 0u;
    uint v4518 = 0u;
    uint v4519 = 0u;
    uint v4520 = 0u;
    uint v4521 = 0u;
    uint v4522 = 0u;
    uint v4523 = 0u;
    float v4524 = 0.0f;
    float v4525 = 0.0f;
    float v4526 = 0.0f;
    uint v4682 = 0u;
    uint v4683 = 0u;
    uint v4684 = 0u;
    uint v4685 = 0u;
    uint v4686 = 0u;
    uint v4687 = 0u;
    uint v4688 = 0u;
    uint v4689 = 0u;
    uint v4690 = 0u;
    uint v4691 = 0u;
    float v4692 = 0.0f;
    uint v4720 = 0u;
    uint v4721 = 0u;
    uint v4722 = 0u;
    uint v4723 = 0u;
    uint v4724 = 0u;
    uint v4725 = 0u;
    uint v4726 = 0u;
    uint v4727 = 0u;
    float v4728 = 0.0f;
    uint v4782 = 0u;
    uint v4783 = 0u;
    uint v4784 = 0u;
    uint v4785 = 0u;
    uint v4786 = 0u;
    uint v4787 = 0u;
    uint v4788 = 0u;
    uint v4789 = 0u;
    uint v4790 = 0u;
    uint v4791 = 0u;
    float v4792 = 0.0f;
    float v4793 = 0.0f;
    float v4794 = 0.0f;
    float v4795 = 0.0f;
    float v4796 = 0.0f;
    float v4797 = 0.0f;
    uint v4900 = 0u;
    uint v4901 = 0u;
    uint v4907 = 0u;
    uint v4908 = 0u;
    uint v5059 = 0u;
    uint v5060 = 0u;
    uint v5061 = 0u;
    uint v5062 = 0u;
    uint v5063 = 0u;
    uint v5064 = 0u;
    uint v5065 = 0u;
    uint v5066 = 0u;
    uint v5067 = 0u;
    uint v5068 = 0u;
    uint v5069 = 0u;
    uint v5070 = 0u;
    uint v5071 = 0u;
    uint v5072 = 0u;
    uint v5073 = 0u;
    uint v5123 = 0u;
    uint v5124 = 0u;
    uint v5125 = 0u;
    float v5126 = 0.0f;
    float v5176 = 0.0f;
    float v5177 = 0.0f;
    float v5178 = 0.0f;
    uint v5179 = 0u;
    uint v5180 = 0u;
    uint v5181 = 0u;
    float v5182 = 0.0f;
    uint v5205 = 0u;
    uint v5206 = 0u;
    uint v5207 = 0u;
    float v5208 = 0.0f;
    float v5234 = 0.0f;
    uint v5235 = 0u;
    float v5236 = 0.0f;
    float v5237 = 0.0f;
    uint v5238 = 0u;
    uint v5239 = 0u;
    uint v5240 = 0u;
    float v5241 = 0.0f;
    float v5274 = 0.0f;
    float v5275 = 0.0f;
    float v5276 = 0.0f;
    float v5277 = 0.0f;
    float v5278 = 0.0f;
    float v5279 = 0.0f;
    float v5299 = 0.0f;
    float v5300 = 0.0f;
    float v5301 = 0.0f;
    float v5356 = 0.0f;
    uint v5357 = 0u;
    float v5358 = 0.0f;
    float v5359 = 0.0f;
    float v5360 = 0.0f;
    float v5361 = 0.0f;
    float v5362 = 0.0f;
    float v5363 = 0.0f;
    float v5394 = 0.0f;
    float v5395 = 0.0f;
    float v5396 = 0.0f;
    float v5397 = 0.0f;
    float v5398 = 0.0f;
    float v5399 = 0.0f;
    float v5400 = 0.0f;
    float v5420 = 0.0f;
    float v5421 = 0.0f;
    float v5422 = 0.0f;
    float v5471 = 0.0f;
    uint v5472 = 0u;
    uint v5473 = 0u;
    uint v5474 = 0u;
    float v5475 = 0.0f;
    float v5476 = 0.0f;
    float v5477 = 0.0f;
    float v5478 = 0.0f;
    uint v5573 = 0u;
    uint v5574 = 0u;
    uint v5575 = 0u;
    uint v5629 = 0u;
    uint v5630 = 0u;
    float v5631 = 0.0f;
    float v5632 = 0.0f;
    float v5633 = 0.0f;
    uint v5634 = 0u;
    uint v5635 = 0u;
    float v5636 = 0.0f;
    float v5637 = 0.0f;
    float v5638 = 0.0f;
    float v5639 = 0.0f;
    uint v5657 = 0u;
    uint v5658 = 0u;
    uint v5659 = 0u;
    uint v5660 = 0u;
    uint v5661 = 0u;
    uint v5666 = 0u;
    uint v5667 = 0u;
    uint v5668 = 0u;
    uint v5669 = 0u;
    uint v5670 = 0u;
    uint v5822 = 0u;
    uint v5823 = 0u;
    uint v5824 = 0u;
    uint v5825 = 0u;
    uint v5826 = 0u;
    uint v5827 = 0u;
    uint v5828 = 0u;
    uint v5829 = 0u;
    uint v5830 = 0u;
    uint v5831 = 0u;
    uint v5832 = 0u;
    uint v5833 = 0u;
    uint v5834 = 0u;
    uint v5835 = 0u;
    uint v5836 = 0u;
    uint v5886 = 0u;
    uint v5887 = 0u;
    uint v5888 = 0u;
    float v5889 = 0.0f;
    float v5940 = 0.0f;
    float v5941 = 0.0f;
    float v5942 = 0.0f;
    uint v5943 = 0u;
    uint v5944 = 0u;
    uint v5945 = 0u;
    uint v5946 = 0u;
    uint v5970 = 0u;
    uint v5971 = 0u;
    uint v5972 = 0u;
    uint v5973 = 0u;
    uint v5999 = 0u;
    float v6000 = 0.0f;
    uint v6001 = 0u;
    float v6002 = 0.0f;
    float v6003 = 0.0f;
    uint v6004 = 0u;
    uint v6005 = 0u;
    uint v6006 = 0u;
    uint v6007 = 0u;
    float v6041 = 0.0f;
    float v6042 = 0.0f;
    float v6043 = 0.0f;
    uint v6044 = 0u;
    float v6045 = 0.0f;
    float v6046 = 0.0f;
    float v6047 = 0.0f;
    uint v6068 = 0u;
    float v6069 = 0.0f;
    float v6070 = 0.0f;
    float v6071 = 0.0f;
    float v6129 = 0.0f;
    uint v6130 = 0u;
    float v6131 = 0.0f;
    float v6132 = 0.0f;
    uint v6133 = 0u;
    uint v6134 = 0u;
    float v6135 = 0.0f;
    float v6136 = 0.0f;
    float v6137 = 0.0f;
    float v6170 = 0.0f;
    float v6171 = 0.0f;
    float v6172 = 0.0f;
    uint v6173 = 0u;
    uint v6174 = 0u;
    float v6175 = 0.0f;
    float v6176 = 0.0f;
    uint v6198 = 0u;
    uint v6199 = 0u;
    float v6200 = 0.0f;
    uint v6251 = 0u;
    float v6252 = 0.0f;
    uint v6253 = 0u;
    uint v6254 = 0u;
    uint v6255 = 0u;
    float v6256 = 0.0f;
    float v6257 = 0.0f;
    float v6258 = 0.0f;
    uint v6353 = 0u;
    uint v6354 = 0u;
    uint v6355 = 0u;
    uint v6409 = 0u;
    uint v6410 = 0u;
    float v6411 = 0.0f;
    float v6412 = 0.0f;
    float v6413 = 0.0f;
    float v6414 = 0.0f;
    float v6415 = 0.0f;
    float v6416 = 0.0f;
    uint v6440 = 0u;
    uint v6441 = 0u;
    uint v6442 = 0u;
    uint v6443 = 0u;
    uint v6444 = 0u;
    uint v6445 = 0u;
    uint v6446 = 0u;
    uint v6447 = 0u;
    uint v6448 = 0u;
    float v6449 = 0.0f;
    float v6450 = 0.0f;
    float v6451 = 0.0f;
    float v6452 = 0.0f;
    float v6453 = 0.0f;
    float v6454 = 0.0f;
    float v6455 = 0.0f;
    float v6456 = 0.0f;
    float v6457 = 0.0f;
    float v6458 = 0.0f;
    float v6459 = 0.0f;
    float v6460 = 0.0f;
    uint v6636 = 0u;
    uint v6637 = 0u;
    uint v6638 = 0u;
    uint v6639 = 0u;
    float v6640 = 0.0f;
    float v6641 = 0.0f;
    float v6642 = 0.0f;
    float v6643 = 0.0f;
    uint v6658 = 0u;
    uint v6659 = 0u;
    uint v6660 = 0u;
    uint v6661 = 0u;
    float v6662 = 0.0f;
    uint v6770 = 0u;
    uint v6771 = 0u;
    uint v6772 = 0u;
    uint v6773 = 0u;
    float v6774 = 0.0f;
    float v6775 = 0.0f;
    float v6776 = 0.0f;
    uint v6838 = 0u;
    uint v6839 = 0u;
    uint v6840 = 0u;
    uint v6841 = 0u;
    float v6842 = 0.0f;
    float v6843 = 0.0f;
    float v6844 = 0.0f;
    uint v6927 = 0u;
    uint v6928 = 0u;
    uint v6929 = 0u;
    uint v6930 = 0u;
    uint v6931 = 0u;
    float v6932 = 0.0f;
    float v6933 = 0.0f;
    float v6934 = 0.0f;
    uint v6996 = 0u;
    uint v6997 = 0u;
    uint v6998 = 0u;
    uint v6999 = 0u;
    float v7000 = 0.0f;
    float v7001 = 0.0f;
    float v7002 = 0.0f;
    uint v7083 = 0u;
    uint v7084 = 0u;
    uint v7085 = 0u;
    uint v7086 = 0u;
    uint v7087 = 0u;
    float v7088 = 0.0f;
    float v7089 = 0.0f;
    float v7090 = 0.0f;
    float v7091 = 0.0f;
    uint v7153 = 0u;
    uint v7154 = 0u;
    uint v7155 = 0u;
    uint v7156 = 0u;
    float v7157 = 0.0f;
    float v7158 = 0.0f;
    float v7159 = 0.0f;
    float v7160 = 0.0f;
    uint v7184 = 0u;
    uint v7185 = 0u;
    uint v7186 = 0u;
    uint v7187 = 0u;
    uint v7188 = 0u;
    uint v7189 = 0u;
    uint v7190 = 0u;
    uint v7191 = 0u;
    float v7192 = 0.0f;
    float v7193 = 0.0f;
    float v7194 = 0.0f;
    float v7195 = 0.0f;
    float v7196 = 0.0f;
    float v7197 = 0.0f;
    uint v7225 = 0u;
    uint v7226 = 0u;
    uint v7227 = 0u;
    uint v7228 = 0u;
    float v7229 = 0.0f;
    float v7230 = 0.0f;
    uint v7302 = 0u;
    uint v7303 = 0u;
    uint v7304 = 0u;
    uint v7305 = 0u;
    uint v7306 = 0u;
    uint v7307 = 0u;
    uint v7308 = 0u;
    uint v7309 = 0u;
    uint v7310 = 0u;
    uint v7311 = 0u;
    float v7312 = 0.0f;
    uint v7344 = 0u;
    uint v7345 = 0u;
    uint v7346 = 0u;
    uint v7347 = 0u;
    uint v7348 = 0u;
    uint v7349 = 0u;
    uint v7350 = 0u;
    uint v7351 = 0u;
    uint v7352 = 0u;
    uint v7353 = 0u;
    uint v7354 = 0u;
    uint v7355 = 0u;
    uint v7356 = 0u;
    uint v7357 = 0u;
    uint v7358 = 0u;
    uint v7359 = 0u;
    uint v7360 = 0u;
    float v7361 = 0.0f;
    uint v7362 = 0u;
    float v7363 = 0.0f;
    float v7364 = 0.0f;
    float v7365 = 0.0f;
    float v7366 = 0.0f;
    float v7367 = 0.0f;
    float v7368 = 0.0f;
    float v7369 = 0.0f;
    float v7370 = 0.0f;
    float v7371 = 0.0f;
    float v7372 = 0.0f;
    uint v7379 = 0u;
    uint v7380 = 0u;
    uint v7381 = 0u;
    uint v7382 = 0u;
    uint v7383 = 0u;
    uint v7384 = 0u;
    uint v7385 = 0u;
    uint v7386 = 0u;
    uint v7387 = 0u;
    uint v7388 = 0u;
    uint v7389 = 0u;
    uint v7390 = 0u;
    uint v7391 = 0u;
    uint v7392 = 0u;
    uint v7393 = 0u;
    uint v7394 = 0u;
    uint v7395 = 0u;
    uint v7396 = 0u;
    float v7397 = 0.0f;
    uint v7398 = 0u;
    float v7399 = 0.0f;
    float v7400 = 0.0f;
    float v7401 = 0.0f;
    float v7402 = 0.0f;
    float v7403 = 0.0f;
    float v7404 = 0.0f;
    float v7405 = 0.0f;
    float v7406 = 0.0f;
    float v7407 = 0.0f;
    float v7408 = 0.0f;
    uint v7424 = 0u;
    uint v7425 = 0u;
    uint v7426 = 0u;
    uint v7427 = 0u;
    uint v7428 = 0u;
    uint v7433 = 0u;
    uint v7434 = 0u;
    uint v7435 = 0u;
    uint v7436 = 0u;
    uint v7437 = 0u;
    uint v7438 = 0u;
    uint v7439 = 0u;
    uint v7440 = 0u;
    uint v7441 = 0u;
    uint v7442 = 0u;
    uint v7443 = 0u;
    uint v7444 = 0u;
    uint v7445 = 0u;
    uint v7446 = 0u;
    uint v7447 = 0u;
    uint v7448 = 0u;
    uint v7449 = 0u;
    uint v7450 = 0u;
    uint v7451 = 0u;
    float v7452 = 0.0f;
    uint v7453 = 0u;
    float v7454 = 0.0f;
    float v7455 = 0.0f;
    float v7456 = 0.0f;
    float v7457 = 0.0f;
    float v7458 = 0.0f;
    float v7459 = 0.0f;
    float v7460 = 0.0f;
    float v7461 = 0.0f;
    float v7462 = 0.0f;
    float v7463 = 0.0f;
    uint v7639 = 0u;
    uint v7640 = 0u;
    uint v7641 = 0u;
    uint v7642 = 0u;
    uint v7643 = 0u;
    uint v7644 = 0u;
    uint v7645 = 0u;
    uint v7646 = 0u;
    uint v7647 = 0u;
    uint v7648 = 0u;
    uint v7649 = 0u;
    uint v7650 = 0u;
    uint v7651 = 0u;
    uint v7652 = 0u;
    uint v7653 = 0u;
    uint v7654 = 0u;
    uint v7655 = 0u;
    uint v7656 = 0u;
    uint v7657 = 0u;
    uint v7708 = 0u;
    uint v7709 = 0u;
    uint v7710 = 0u;
    float v7711 = 0.0f;
    float v7761 = 0.0f;
    float v7762 = 0.0f;
    float v7763 = 0.0f;
    uint v7764 = 0u;
    uint v7765 = 0u;
    uint v7766 = 0u;
    float v7767 = 0.0f;
    uint v7790 = 0u;
    uint v7791 = 0u;
    uint v7792 = 0u;
    float v7793 = 0.0f;
    float v7819 = 0.0f;
    uint v7820 = 0u;
    float v7821 = 0.0f;
    float v7822 = 0.0f;
    uint v7823 = 0u;
    uint v7824 = 0u;
    uint v7825 = 0u;
    float v7826 = 0.0f;
    float v7859 = 0.0f;
    float v7860 = 0.0f;
    float v7861 = 0.0f;
    float v7862 = 0.0f;
    float v7863 = 0.0f;
    float v7864 = 0.0f;
    float v7884 = 0.0f;
    float v7885 = 0.0f;
    float v7886 = 0.0f;
    float v7941 = 0.0f;
    uint v7942 = 0u;
    float v7943 = 0.0f;
    float v7944 = 0.0f;
    float v7945 = 0.0f;
    float v7946 = 0.0f;
    float v7947 = 0.0f;
    float v7978 = 0.0f;
    float v7979 = 0.0f;
    float v7980 = 0.0f;
    float v7981 = 0.0f;
    float v7982 = 0.0f;
    float v7983 = 0.0f;
    float v8003 = 0.0f;
    float v8004 = 0.0f;
    float v8005 = 0.0f;
    float v8054 = 0.0f;
    uint v8055 = 0u;
    uint v8056 = 0u;
    uint v8057 = 0u;
    uint v8152 = 0u;
    uint v8153 = 0u;
    uint v8154 = 0u;
    float v8208 = 0.0f;
    float v8209 = 0.0f;
    float v8210 = 0.0f;
    float v8211 = 0.0f;
    float v8243 = 0.0f;
    float v8244 = 0.0f;
    float v8268 = 0.0f;
    float v8269 = 0.0f;
    float v8270 = 0.0f;
    float v8277 = 0.0f;
    float v8278 = 0.0f;
    float v8279 = 0.0f;
    float v8280 = 0.0f;
    float v8281 = 0.0f;
    float v8282 = 0.0f;
    float v8318 = 0.0f;
    float v8319 = 0.0f;
    float v8320 = 0.0f;
    float v8337 = 0.0f;
    uint v8338 = 0u;
    float v8339 = 0.0f;
    float v8376 = 0.0f;
    float v8377 = 0.0f;
    float v8378 = 0.0f;
    float v8871 = 0.0f;
    float v8872 = 0.0f;
    uint v8873 = 0u;
    float v8880 = 0.0f;
    float v8881 = 0.0f;
    float v8970 = 0.0f;
    float v8971 = 0.0f;
    float v8972 = 0.0f;
    float v8973 = 0.0f;
    float v8974 = 0.0f;
    float v8975 = 0.0f;
    float v8988 = 0.0f;
    float v8989 = 0.0f;
    uint v8990 = 0u;
    float v8991 = 0.0f;
    float v8992 = 0.0f;
    float v8993 = 0.0f;
    float v8994 = 0.0f;
    float v8995 = 0.0f;
    float v8996 = 0.0f;
    float v8997 = 0.0f;
    float v8998 = 0.0f;
    float v8999 = 0.0f;
    float v9000 = 0.0f;
    float v9001 = 0.0f;
    float v9002 = 0.0f;
    float v9003 = 0.0f;
    float v9130 = 0.0f;
    float v9144 = 0.0f;
    float v9178 = 0.0f;
    float v9183 = 0.0f;
    uint v9202 = 0u;
    uint v9203 = 0u;
    uint v9204 = 0u;
    float v9205 = 0.0f;
    float v9206 = 0.0f;
    float v9207 = 0.0f;
    float v9208 = 0.0f;
    float v9209 = 0.0f;
    float v9210 = 0.0f;
    float v9211 = 0.0f;
    float v9212 = 0.0f;
    float v9213 = 0.0f;
    float v9379 = 0.0f;
    float v9391 = 0.0f;
    float v9405 = 0.0f;
    float v9458 = 0.0f;
    float v9459 = 0.0f;
    float v9517 = 0.0f;
    float v9547 = 0.0f;
    float v9548 = 0.0f;
    float v9549 = 0.0f;
    float v9550 = 0.0f;
    float v9551 = 0.0f;
    float v9552 = 0.0f;
    float v9553 = 0.0f;
    float v9554 = 0.0f;
    float v9555 = 0.0f;
    uint v9753 = 0u;
    uint v9754 = 0u;
    uint v9755 = 0u;
    uint v9756 = 0u;
    uint v9757 = 0u;
    uint v9758 = 0u;
    uint v9759 = 0u;
    uint v9760 = 0u;
    uint v9761 = 0u;
    float v9762 = 0.0f;
    uint v9763 = 0u;
    uint v9829 = 0u;
    uint v9830 = 0u;
    uint v9831 = 0u;
    uint v9832 = 0u;
    uint v9833 = 0u;
    uint v9834 = 0u;
    uint v9835 = 0u;
    uint v9836 = 0u;
    float v9837 = 0.0f;
    float v9838 = 0.0f;
    float v9839 = 0.0f;
    uint v9949 = 0u;
    uint v9950 = 0u;
    uint v9956 = 0u;
    uint v9957 = 0u;
    uint v10108 = 0u;
    uint v10109 = 0u;
    uint v10110 = 0u;
    uint v10111 = 0u;
    uint v10112 = 0u;
    uint v10113 = 0u;
    uint v10114 = 0u;
    uint v10115 = 0u;
    uint v10116 = 0u;
    uint v10117 = 0u;
    uint v10118 = 0u;
    uint v10119 = 0u;
    uint v10120 = 0u;
    uint v10121 = 0u;
    uint v10122 = 0u;
    uint v10172 = 0u;
    uint v10173 = 0u;
    uint v10174 = 0u;
    float v10175 = 0.0f;
    float v10225 = 0.0f;
    float v10226 = 0.0f;
    float v10227 = 0.0f;
    uint v10228 = 0u;
    uint v10229 = 0u;
    uint v10230 = 0u;
    float v10231 = 0.0f;
    uint v10254 = 0u;
    uint v10255 = 0u;
    uint v10256 = 0u;
    float v10257 = 0.0f;
    float v10283 = 0.0f;
    uint v10284 = 0u;
    float v10285 = 0.0f;
    float v10286 = 0.0f;
    uint v10287 = 0u;
    uint v10288 = 0u;
    uint v10289 = 0u;
    float v10290 = 0.0f;
    float v10323 = 0.0f;
    float v10324 = 0.0f;
    float v10325 = 0.0f;
    float v10326 = 0.0f;
    float v10327 = 0.0f;
    float v10328 = 0.0f;
    float v10348 = 0.0f;
    float v10349 = 0.0f;
    float v10350 = 0.0f;
    float v10405 = 0.0f;
    uint v10406 = 0u;
    float v10407 = 0.0f;
    float v10408 = 0.0f;
    float v10409 = 0.0f;
    float v10410 = 0.0f;
    float v10411 = 0.0f;
    float v10442 = 0.0f;
    float v10443 = 0.0f;
    float v10444 = 0.0f;
    float v10445 = 0.0f;
    float v10446 = 0.0f;
    float v10447 = 0.0f;
    float v10467 = 0.0f;
    float v10468 = 0.0f;
    float v10469 = 0.0f;
    float v10518 = 0.0f;
    uint v10519 = 0u;
    uint v10520 = 0u;
    uint v10521 = 0u;
    float v10522 = 0.0f;
    float v10523 = 0.0f;
    uint v10618 = 0u;
    uint v10619 = 0u;
    uint v10620 = 0u;
    uint v10674 = 0u;
    uint v10675 = 0u;
    float v10676 = 0.0f;
    float v10677 = 0.0f;
    float v10678 = 0.0f;
    uint v10679 = 0u;
    uint v10680 = 0u;
    float v10681 = 0.0f;
    float v10682 = 0.0f;
    uint v10700 = 0u;
    uint v10701 = 0u;
    uint v10702 = 0u;
    uint v10703 = 0u;
    uint v10704 = 0u;
    uint v10709 = 0u;
    uint v10710 = 0u;
    uint v10711 = 0u;
    uint v10712 = 0u;
    uint v10713 = 0u;
    uint v10865 = 0u;
    uint v10866 = 0u;
    uint v10867 = 0u;
    uint v10868 = 0u;
    uint v10869 = 0u;
    uint v10870 = 0u;
    uint v10871 = 0u;
    uint v10872 = 0u;
    uint v10873 = 0u;
    uint v10874 = 0u;
    uint v10875 = 0u;
    uint v10876 = 0u;
    uint v10877 = 0u;
    uint v10878 = 0u;
    uint v10879 = 0u;
    uint v10929 = 0u;
    uint v10930 = 0u;
    uint v10931 = 0u;
    float v10932 = 0.0f;
    float v10983 = 0.0f;
    float v10984 = 0.0f;
    float v10985 = 0.0f;
    uint v10986 = 0u;
    uint v10987 = 0u;
    uint v10988 = 0u;
    uint v10989 = 0u;
    uint v11013 = 0u;
    uint v11014 = 0u;
    uint v11015 = 0u;
    uint v11016 = 0u;
    uint v11042 = 0u;
    float v11043 = 0.0f;
    uint v11044 = 0u;
    float v11045 = 0.0f;
    float v11046 = 0.0f;
    uint v11047 = 0u;
    uint v11048 = 0u;
    uint v11049 = 0u;
    uint v11050 = 0u;
    float v11084 = 0.0f;
    float v11085 = 0.0f;
    float v11086 = 0.0f;
    uint v11087 = 0u;
    float v11088 = 0.0f;
    float v11089 = 0.0f;
    uint v11110 = 0u;
    float v11111 = 0.0f;
    float v11112 = 0.0f;
    float v11170 = 0.0f;
    uint v11171 = 0u;
    float v11172 = 0.0f;
    float v11173 = 0.0f;
    uint v11174 = 0u;
    uint v11175 = 0u;
    float v11176 = 0.0f;
    float v11177 = 0.0f;
    float v11210 = 0.0f;
    float v11211 = 0.0f;
    float v11212 = 0.0f;
    uint v11213 = 0u;
    uint v11214 = 0u;
    float v11215 = 0.0f;
    float v11216 = 0.0f;
    uint v11238 = 0u;
    uint v11239 = 0u;
    float v11240 = 0.0f;
    uint v11292 = 0u;
    float v11293 = 0.0f;
    uint v11294 = 0u;
    uint v11295 = 0u;
    uint v11296 = 0u;
    uint v11297 = 0u;
    uint v11298 = 0u;
    float v11299 = 0.0f;
    float v11300 = 0.0f;
    uint v11395 = 0u;
    uint v11396 = 0u;
    uint v11397 = 0u;
    uint v11451 = 0u;
    uint v11452 = 0u;
    uint v11453 = 0u;
    float v11454 = 0.0f;
    float v11455 = 0.0f;
    float v11456 = 0.0f;
    uint v11457 = 0u;
    uint v11458 = 0u;
    float v11459 = 0.0f;
    float v11460 = 0.0f;
    uint v11478 = 0u;
    uint v11479 = 0u;
    uint v11480 = 0u;
    uint v11481 = 0u;
    uint v11482 = 0u;
    uint v11483 = 0u;
    uint v11488 = 0u;
    uint v11489 = 0u;
    uint v11490 = 0u;
    uint v11491 = 0u;
    uint v11492 = 0u;
    uint v11493 = 0u;
    uint v11669 = 0u;
    uint v11670 = 0u;
    uint v11671 = 0u;
    uint v11672 = 0u;
    uint v11673 = 0u;
    uint v11674 = 0u;
    uint v11675 = 0u;
    uint v11676 = 0u;
    uint v11677 = 0u;
    uint v11678 = 0u;
    uint v11679 = 0u;
    uint v11680 = 0u;
    uint v11681 = 0u;
    uint v11682 = 0u;
    uint v11683 = 0u;
    uint v11684 = 0u;
    uint v11685 = 0u;
    uint v11686 = 0u;
    uint v11687 = 0u;
    uint v11738 = 0u;
    uint v11739 = 0u;
    uint v11740 = 0u;
    float v11741 = 0.0f;
    float v11792 = 0.0f;
    float v11793 = 0.0f;
    float v11794 = 0.0f;
    uint v11795 = 0u;
    uint v11796 = 0u;
    uint v11797 = 0u;
    uint v11798 = 0u;
    uint v11822 = 0u;
    uint v11823 = 0u;
    uint v11824 = 0u;
    uint v11825 = 0u;
    float v11851 = 0.0f;
    uint v11852 = 0u;
    float v11853 = 0.0f;
    float v11854 = 0.0f;
    uint v11855 = 0u;
    uint v11856 = 0u;
    uint v11857 = 0u;
    uint v11858 = 0u;
    float v11892 = 0.0f;
    float v11893 = 0.0f;
    float v11894 = 0.0f;
    uint v11895 = 0u;
    float v11896 = 0.0f;
    float v11897 = 0.0f;
    uint v11918 = 0u;
    float v11919 = 0.0f;
    float v11920 = 0.0f;
    float v11978 = 0.0f;
    uint v11979 = 0u;
    float v11980 = 0.0f;
    float v11981 = 0.0f;
    uint v11982 = 0u;
    uint v11983 = 0u;
    float v11984 = 0.0f;
    float v12017 = 0.0f;
    float v12018 = 0.0f;
    float v12019 = 0.0f;
    uint v12020 = 0u;
    uint v12021 = 0u;
    float v12022 = 0.0f;
    uint v12044 = 0u;
    uint v12045 = 0u;
    float v12046 = 0.0f;
    float v12097 = 0.0f;
    uint v12098 = 0u;
    uint v12099 = 0u;
    uint v12100 = 0u;
    uint v12195 = 0u;
    uint v12196 = 0u;
    uint v12197 = 0u;
    float v12251 = 0.0f;
    float v12252 = 0.0f;
    float v12253 = 0.0f;
    float v12254 = 0.0f;
    float v12286 = 0.0f;
    float v12287 = 0.0f;
    float v12310 = 0.0f;
    float v12311 = 0.0f;
    float v12312 = 0.0f;
    float v12326 = 0.0f;
    float v12327 = 0.0f;
    float v12328 = 0.0f;
    float v12329 = 0.0f;
    float v12330 = 0.0f;
    float v12331 = 0.0f;
    float v12367 = 0.0f;
    float v12368 = 0.0f;
    float v12369 = 0.0f;
    float v12386 = 0.0f;
    uint v12387 = 0u;
    float v12388 = 0.0f;
    float v12425 = 0.0f;
    float v12426 = 0.0f;
    float v12427 = 0.0f;
    float v12920 = 0.0f;
    float v12921 = 0.0f;
    uint v12922 = 0u;
    float v12929 = 0.0f;
    float v12930 = 0.0f;
    float v13019 = 0.0f;
    float v13020 = 0.0f;
    float v13021 = 0.0f;
    float v13022 = 0.0f;
    float v13023 = 0.0f;
    float v13024 = 0.0f;
    float v13036 = 0.0f;
    float v13037 = 0.0f;
    uint v13038 = 0u;
    float v13039 = 0.0f;
    float v13040 = 0.0f;
    float v13041 = 0.0f;
    float v13042 = 0.0f;
    float v13043 = 0.0f;
    float v13044 = 0.0f;
    float v13045 = 0.0f;
    float v13046 = 0.0f;
    float v13047 = 0.0f;
    float v13048 = 0.0f;
    float v13049 = 0.0f;
    float v13050 = 0.0f;
    float v13051 = 0.0f;
    float v13059 = 0.0f;
    float v13060 = 0.0f;
    uint v13061 = 0u;
    float v13062 = 0.0f;
    float v13063 = 0.0f;
    float v13064 = 0.0f;
    float v13065 = 0.0f;
    float v13066 = 0.0f;
    float v13067 = 0.0f;
    float v13068 = 0.0f;
    float v13069 = 0.0f;
    float v13070 = 0.0f;
    float v13071 = 0.0f;
    float v13072 = 0.0f;
    float v13212 = 0.0f;
    float v13213 = 0.0f;
    float v13214 = 0.0f;
    float v13215 = 0.0f;
    float v13216 = 0.0f;
    float v13217 = 0.0f;
    float v13218 = 0.0f;
    float v13219 = 0.0f;
    float v13220 = 0.0f;
    float v13221 = 0.0f;
    float v13222 = 0.0f;
    float v13223 = 0.0f;
    float v13224 = 0.0f;
    float v13435 = 0.0f;
    float v13436 = 0.0f;
    uint v13437 = 0u;
    float v13438 = 0.0f;
    uint v13439 = 0u;
    uint v13440 = 0u;
    uint v13441 = 0u;
    float v13442 = 0.0f;
    float v13443 = 0.0f;
    float v13444 = 0.0f;
    float v13445 = 0.0f;
    uint v13601 = 0u;
    float v13848 = 0.0f;
    float v13849 = 0.0f;
    float v13850 = 0.0f;
    float v13853 = 0.0f;
    float v13854 = 0.0f;
    uint v13855 = 0u;
    float v13856 = 0.0f;
    uint v13857 = 0u;
    uint v13858 = 0u;
    uint v13859 = 0u;
    float v13860 = 0.0f;
    float v13861 = 0.0f;
    float v13862 = 0.0f;
    float v13863 = 0.0f;
    float v13866 = 0.0f;
    float v13867 = 0.0f;
    uint v13868 = 0u;
    float v13869 = 0.0f;
    uint v13870 = 0u;
    uint v13871 = 0u;
    uint v13872 = 0u;
    float v13873 = 0.0f;
    float v13874 = 0.0f;
    float v13875 = 0.0f;
    float v13876 = 0.0f;
    uint v13877 = 0u;
    uint v13966 = 0u;
    uint v13967 = 0u;
    uint v13968 = 0u;
    float v13984 = 0.0f;
    uint v14043 = 0u;
    uint v14044 = 0u;
    uint v14045 = 0u;
    float v14060 = 0.0f;
    uint v14106 = 0u;
    uint v14107 = 0u;
    uint v14108 = 0u;
    float v14123 = 0.0f;
    uint v14166 = 0u;
    uint v14167 = 0u;
    uint v14168 = 0u;
    float v14183 = 0.0f;
    float v14200 = 0.0f;
    float v14201 = 0.0f;
    float v14202 = 0.0f;
    float v14203 = 0.0f;
    float v14635 = 0.0f;
    float v14649 = 0.0f;
    float v14681 = 0.0f;
    uint v14787 = 0u;
    uint v14788 = 0u;
    uint v14789 = 0u;
    float v14790 = 0.0f;
    float v14791 = 0.0f;
    float v14792 = 0.0f;
    float v15151 = 0.0f;
    float v15152 = 0.0f;
    float v15153 = 0.0f;
    float v15154 = 0.0f;
    float v15273 = 0.0f;
    float v15274 = 0.0f;
    float v15275 = 0.0f;
    float v15535 = 0.0f;
    float v15536 = 0.0f;
    float v15537 = 0.0f;
    float v15538 = 0.0f;
    float v15539 = 0.0f;
    float v15540 = 0.0f;
    float v15541 = 0.0f;
    float v15542 = 0.0f;
    uint v15543 = 0u;
    uint v15544 = 0u;
    uint v15545 = 0u;
    float v15546 = 0.0f;
    float v15547 = 0.0f;
    float v15548 = 0.0f;
    float v15549 = 0.0f;
    float v15550 = 0.0f;
    float v15551 = 0.0f;
    float v15552 = 0.0f;
    float v15553 = 0.0f;
    uint v15554 = 0u;
    uint v15555 = 0u;
    uint v15556 = 0u;
    float v15557 = 0.0f;
    float v15558 = 0.0f;
    float v15559 = 0.0f;
    float v15560 = 0.0f;
    float v15862 = 0.0f;
    float v15863 = 0.0f;
    float v15870 = 0.0f;
    float v15871 = 0.0f;
    float v15872 = 0.0f;
    float v15873 = 0.0f;
    float v15874 = 0.0f;
    float v15875 = 0.0f;
    float v15876 = 0.0f;
    uint v15877 = 0u;
    float v15878 = 0.0f;
    uint v15879 = 0u;
    uint v15880 = 0u;
    uint v15881 = 0u;
    uint v15882 = 0u;
    uint v15883 = 0u;
    float v15884 = 0.0f;
    float v15885 = 0.0f;
    float v15886 = 0.0f;
    float v15887 = 0.0f;
    uint v256 = 0u;
    uint v137 = 0u;
    uint v138 = 0u;
    uint v228 = 0u;
    float v258 = 0.0f;
    float v259 = 0.0f;
    uint v253 = 0u;
    float v177 = 0.0f;
    float v178 = 0.0f;
    uint v252 = 0u;
    uint v255 = 0u;
    float v260 = 0.0f;
    float v261 = 0.0f;
    float v263 = 0.0f;
    float v262 = 0.0f;
    uint v116 = 0u;
    uint v254 = 0u;
    uint v249 = 0u;
    float v233 = 0.0f;
    float v264 = 0.0f;
    uint v6 = 0u;
    float v265 = 0.0f;
    float v266 = 0.0f;
    float v241 = 0.0f;
    float v267 = 0.0f;
    float v239 = 0.0f;
    uint v220 = 0u;
    float v409 = 0.0f;
    float v401 = 0.0f;
    float v411 = 0.0f;
    float v616 = 0.0f;
    float v410 = 0.0f;
    uint v626 = 0u;
    uint v487 = 0u;
    uint v488 = 0u;
    uint v495 = 0u;
    uint v833 = 0u;
    uint v830 = 0u;
    uint v845 = 0u;
    float v13 = 0.0f;
    float v14 = 0.0f;
    uint v843 = 0u;
    float v853 = 0.0f;
    uint v844 = 0u;
    bool v863 = false;
    bool v862 = false;
    bool v864 = false;
    uint v842 = 0u;
    float v859 = 0.0f;
    float v860 = 0.0f;
    float v861 = 0.0f;
    uint v836 = 0u;
    uint v368 = 0u;
    float v353 = 0.0f;
    float v354 = 0.0f;
    bool v440 = false;
    float v420 = 0.0f;
    bool v448 = false;
    float v416 = 0.0f;
    bool v435 = false;
    float v428 = 0.0f;
    bool v452 = false;
    float v515 = 0.0f;
    float v519 = 0.0f;
    float v523 = 0.0f;
    float v635 = 0.0f;
    float v639 = 0.0f;
    float v631 = 0.0f;
    float v400 = 0.0f;
    float v399 = 0.0f;
    uint v1593 = 0u;
    uint v1632 = 0u;
    uint v1617 = 0u;
    uint v1607 = 0u;
    uint v22 = 0u;
    uint v18 = 0u;
    uint v20 = 0u;
    uint v16 = 0u;
    float v21 = 0.0f;
    float v17 = 0.0f;
    float v19 = 0.0f;
    float v15 = 0.0f;
    float v2 = 0.0f;
    float v1 = 0.0f;
    uint v1640 = 0u;
    uint v1624 = 0u;
    uint v2044 = 0u;
    float v1773 = 0.0f;
    float v1761 = 0.0f;
    bool v1760 = false;
    float v1976 = 0.0f;
    float v1983 = 0.0f;
    float v2033 = 0.0f;
    float v2034 = 0.0f;
    float v2017 = 0.0f;
    float v2029 = 0.0f;
    float v2025 = 0.0f;
    float v2021 = 0.0f;
    bool v1756 = false;
    float v272 = 0.0f;
    float v274 = 0.0f;
    float v273 = 0.0f;
    float v269 = 0.0f;
    float v271 = 0.0f;
    float v270 = 0.0f;
    float v2036 = 0.0f;
    float v1776 = 0.0f;
    uint v1695 = 0u;
    float v2037 = 0.0f;
    float v1736 = 0.0f;
    float v1743 = 0.0f;
    float v1715 = 0.0f;
    float v1722 = 0.0f;
    float v1729 = 0.0f;
    uint v1687 = 0u;
    float v2272 = 0.0f;
    float v2255 = 0.0f;
    float v2051 = 0.0f;
    uint v1949 = 0u;
    float v1750 = 0.0f;
    float v1775 = 0.0f;
    float v2259 = 0.0f;
    float v2241 = 0.0f;
    float v2324 = 0.0f;
    uint v2393 = 0u;
    float v2386 = 0.0f;
    bool v2398 = false;
    uint v1536 = 0u;
    float v1554 = 0.0f;
    float v2576 = 0.0f;
    uint v1445 = 0u;
    uint v1473 = 0u;
    uint v1463 = 0u;
    uint v25 = 0u;
    uint v2728 = 0u;
    uint v2720 = 0u;
    uint v2710 = 0u;
    float v2831 = 0.0f;
    float v2696 = 0.0f;
    uint v2832 = 0u;
    uint v2873 = 0u;
    uint v2933 = 0u;
    float v2948 = 0.0f;
    uint v2941 = 0u;
    float v2955 = 0.0f;
    float v2956 = 0.0f;
    float v2957 = 0.0f;
    uint v2918 = 0u;
    float v2917 = 0.0f;
    uint v2926 = 0u;
    float v2897 = 0.0f;
    float v2987 = 0.0f;
    float v2925 = 0.0f;
    uint v2874 = 0u;
    uint v2877 = 0u;
    bool v525 = false;
    float v1504 = 0.0f;
    float v1450 = 0.0f;
    uint v3171 = 0u;
    uint v3197 = 0u;
    float v3224 = 0.0f;
    uint v3172 = 0u;
    float v3231 = 0.0f;
    float v3175 = 0.0f;
    float v3204 = 0.0f;
    float v3211 = 0.0f;
    float v3218 = 0.0f;
    uint v3177 = 0u;
    uint v3304 = 0u;
    uint v3310 = 0u;
    float v1562 = 0.0f;
    bool v2846 = false;
    float v2863 = 0.0f;
    uint v3532 = 0u;
    uint v3701 = 0u;
    float v3739 = 0.0f;
    float v3740 = 0.0f;
    uint v3693 = 0u;
    float v3589 = 0.0f;
    float v3581 = 0.0f;
    uint v3566 = 0u;
    uint v3558 = 0u;
    uint v3574 = 0u;
    float v3597 = 0.0f;
    float v3613 = 0.0f;
    float v3621 = 0.0f;
    float v3685 = 0.0f;
    float v3678 = 0.0f;
    float v3672 = 0.0f;
    float v3520 = 0.0f;
    float v3814 = 0.0f;
    float v3557 = 0.0f;
    float v3565 = 0.0f;
    float v3573 = 0.0f;
    uint v3725 = 0u;
    uint v3709 = 0u;
    float v3788 = 0.0f;
    uint v3643 = 0u;
    float v3642 = 0.0f;
    uint v3651 = 0u;
    float v3605 = 0.0f;
    float v3840 = 0.0f;
    float v3650 = 0.0f;
    uint v3717 = 0u;
    float v3658 = 0.0f;
    float v3665 = 0.0f;
    uint v3533 = 0u;
    uint v3536 = 0u;
    float v2806 = 0.0f;
    float v2790 = 0.0f;
    float v2798 = 0.0f;
    float v3969 = 0.0f;
    float v3970 = 0.0f;
    float v3523 = 0.0f;
    float v2829 = 0.0f;
    float v2837 = 0.0f;
    float v2842 = 0.0f;
    bool v4066 = false;
    bool v4061 = false;
    bool v4056 = false;
    uint v4157 = 0u;
    uint v4208 = 0u;
    float v4311 = 0.0f;
    float v4312 = 0.0f;
    uint v4200 = 0u;
    float v4239 = 0.0f;
    float v4307 = 0.0f;
    float v4231 = 0.0f;
    uint v4224 = 0u;
    uint v4193 = 0u;
    float v4310 = 0.0f;
    float v4138 = 0.0f;
    float v4143 = 0.0f;
    float v4148 = 0.0f;
    uint v4216 = 0u;
    uint v4278 = 0u;
    float v4277 = 0.0f;
    uint v4286 = 0u;
    bool v4389 = false;
    float v4358 = 0.0f;
    float v4368 = 0.0f;
    float v4255 = 0.0f;
    float v4285 = 0.0f;
    uint v4158 = 0u;
    float v4178 = 0.0f;
    float v4185 = 0.0f;
    uint v4161 = 0u;
    uint v4504 = 0u;
    uint v4564 = 0u;
    uint v4542 = 0u;
    float v4583 = 0.0f;
    float v4549 = 0.0f;
    float v4595 = 0.0f;
    float v4598 = 0.0f;
    float v4571 = 0.0f;
    uint v4505 = 0u;
    float v4586 = 0.0f;
    float v4589 = 0.0f;
    float v4592 = 0.0f;
    uint v4508 = 0u;
    uint v343 = 0u;
    float v4068 = 0.0f;
    float v4063 = 0.0f;
    float v4058 = 0.0f;
    float v275 = 0.0f;
    uint v4885 = 0u;
    uint v4826 = 0u;
    uint v4822 = 0u;
    uint v4810 = 0u;
    float v23 = 0.0f;
    float v24 = 0.0f;
    float v5153 = 0.0f;
    float v5144 = 0.0f;
    float v5147 = 0.0f;
    float v5150 = 0.0f;
    bool v5154 = false;
    float v5152 = 0.0f;
    float v5254 = 0.0f;
    float v5245 = 0.0f;
    float v5248 = 0.0f;
    float v5251 = 0.0f;
    bool v5255 = false;
    float v5253 = 0.0f;
    float v5138 = 0.0f;
    float v5374 = 0.0f;
    float v5365 = 0.0f;
    float v5368 = 0.0f;
    float v5371 = 0.0f;
    bool v5375 = false;
    float v5373 = 0.0f;
    float v5479 = 0.0f;
    float v4837 = 0.0f;
    float v4838 = 0.0f;
    float v4839 = 0.0f;
    bool v4882 = false;
    uint v5642 = 0u;
    float v149 = 0.0f;
    float v176 = 0.0f;
    float v5916 = 0.0f;
    float v5907 = 0.0f;
    float v5910 = 0.0f;
    float v5913 = 0.0f;
    bool v5917 = false;
    float v5915 = 0.0f;
    float v6020 = 0.0f;
    float v6011 = 0.0f;
    float v6014 = 0.0f;
    float v6017 = 0.0f;
    bool v6021 = false;
    float v6019 = 0.0f;
    float v5901 = 0.0f;
    float v6148 = 0.0f;
    float v6139 = 0.0f;
    float v6142 = 0.0f;
    float v6145 = 0.0f;
    bool v6149 = false;
    float v6147 = 0.0f;
    float v6259 = 0.0f;
    uint v6433 = 0u;
    uint v6476 = 0u;
    float v6621 = 0.0f;
    float v6622 = 0.0f;
    uint v6468 = 0u;
    float v6507 = 0.0f;
    float v6499 = 0.0f;
    uint v6596 = 0u;
    float v6620 = 0.0f;
    float v6575 = 0.0f;
    float v6582 = 0.0f;
    uint v6644 = 0u;
    float v6708 = 0.0f;
    bool v6705 = false;
    uint v6846 = 0u;
    float v6857 = 0.0f;
    float v6861 = 0.0f;
    float v6865 = 0.0f;
    uint v7013 = 0u;
    float v7021 = 0.0f;
    float v7020 = 0.0f;
    float v7019 = 0.0f;
    float v6617 = 0.0f;
    uint v6484 = 0u;
    float v6703 = 0.0f;
    uint v6546 = 0u;
    float v6545 = 0.0f;
    uint v6554 = 0u;
    bool v7200 = false;
    float v6682 = 0.0f;
    float v6523 = 0.0f;
    float v6553 = 0.0f;
    uint v6492 = 0u;
    float v6561 = 0.0f;
    float v6568 = 0.0f;
    float v6588 = 0.0f;
    uint v6434 = 0u;
    uint v6438 = 0u;
    uint v7409 = 0u;
    float v7738 = 0.0f;
    float v7729 = 0.0f;
    float v7732 = 0.0f;
    float v7735 = 0.0f;
    bool v7739 = false;
    float v7737 = 0.0f;
    float v7839 = 0.0f;
    float v7830 = 0.0f;
    float v7833 = 0.0f;
    float v7836 = 0.0f;
    bool v7840 = false;
    float v7838 = 0.0f;
    float v7723 = 0.0f;
    float v7958 = 0.0f;
    float v7949 = 0.0f;
    float v7952 = 0.0f;
    float v7955 = 0.0f;
    bool v7959 = false;
    float v7957 = 0.0f;
    float v8058 = 0.0f;
    bool v8213 = false;
    bool v8212 = false;
    bool v8214 = false;
    bool v8340 = false;
    float v8777 = 0.0f;
    uint v8779 = 0u;
    uint v8776 = 0u;
    uint v8758 = 0u;
    uint v2558 = 0u;
    uint v2548 = 0u;
    float v8893 = 0.0f;
    float v8907 = 0.0f;
    uint v2824 = 0u;
    uint v9024 = 0u;
    float v9118 = 0.0f;
    float v9119 = 0.0f;
    uint v9015 = 0u;
    float v9104 = 0.0f;
    float v9096 = 0.0f;
    uint v9033 = 0u;
    float v9041 = 0.0f;
    float v9167 = 0.0f;
    uint v9194 = 0u;
    uint v9200 = 0u;
    float v9360 = 0.0f;
    uint v9258 = 0u;
    float v9357 = 0.0f;
    float v9361 = 0.0f;
    uint v9250 = 0u;
    float v9296 = 0.0f;
    float v9356 = 0.0f;
    uint v9325 = 0u;
    float v9353 = 0.0f;
    float v9350 = 0.0f;
    float v9289 = 0.0f;
    float v1506 = 0.0f;
    uint v9266 = 0u;
    uint v9221 = 0u;
    float v9220 = 0.0f;
    uint v9229 = 0u;
    bool v9428 = false;
    float v9443 = 0.0f;
    float v9440 = 0.0f;
    float v9303 = 0.0f;
    float v9228 = 0.0f;
    uint v9274 = 0u;
    float v9236 = 0.0f;
    float v9243 = 0.0f;
    uint v9195 = 0u;
    uint v9198 = 0u;
    uint v9574 = 0u;
    uint v9580 = 0u;
    float v9566 = 0.0f;
    float v9564 = 0.0f;
    float v9782 = 0.0f;
    float v9784 = 0.0f;
    uint v9934 = 0u;
    uint v9843 = 0u;
    uint v9903 = 0u;
    uint v9891 = 0u;
    float v10202 = 0.0f;
    float v10193 = 0.0f;
    float v10196 = 0.0f;
    float v10199 = 0.0f;
    bool v10203 = false;
    float v10201 = 0.0f;
    float v10303 = 0.0f;
    float v10294 = 0.0f;
    float v10297 = 0.0f;
    float v10300 = 0.0f;
    bool v10304 = false;
    float v10302 = 0.0f;
    float v10187 = 0.0f;
    float v10422 = 0.0f;
    float v10413 = 0.0f;
    float v10416 = 0.0f;
    float v10419 = 0.0f;
    bool v10423 = false;
    float v10421 = 0.0f;
    float v10524 = 0.0f;
    float v9916 = 0.0f;
    float v9917 = 0.0f;
    float v9918 = 0.0f;
    bool v9931 = false;
    uint v10685 = 0u;
    float v10959 = 0.0f;
    float v10950 = 0.0f;
    float v10953 = 0.0f;
    float v10956 = 0.0f;
    bool v10960 = false;
    float v10958 = 0.0f;
    float v11063 = 0.0f;
    float v11054 = 0.0f;
    float v11057 = 0.0f;
    float v11060 = 0.0f;
    bool v11064 = false;
    float v11062 = 0.0f;
    float v10944 = 0.0f;
    float v11188 = 0.0f;
    float v11179 = 0.0f;
    float v11182 = 0.0f;
    float v11185 = 0.0f;
    bool v11189 = false;
    float v11187 = 0.0f;
    float v11301 = 0.0f;
    uint v11463 = 0u;
    float v11768 = 0.0f;
    float v11759 = 0.0f;
    float v11762 = 0.0f;
    float v11765 = 0.0f;
    bool v11769 = false;
    float v11767 = 0.0f;
    float v11871 = 0.0f;
    float v11862 = 0.0f;
    float v11865 = 0.0f;
    float v11868 = 0.0f;
    bool v11872 = false;
    float v11870 = 0.0f;
    float v11753 = 0.0f;
    float v11995 = 0.0f;
    float v11986 = 0.0f;
    float v11989 = 0.0f;
    float v11992 = 0.0f;
    bool v11996 = false;
    float v11994 = 0.0f;
    float v12101 = 0.0f;
    bool v12256 = false;
    bool v12255 = false;
    float v374 = 0.0f;
    bool v12257 = false;
    bool v12389 = false;
    float v12826 = 0.0f;
    uint v12828 = 0u;
    uint v12825 = 0u;
    uint v12807 = 0u;
    float v12942 = 0.0f;
    float v12956 = 0.0f;
    float v2592 = 0.0f;
    float v2535 = 0.0f;
    bool v2597 = false;
    uint v2566 = 0u;
    float v624 = 0.0f;
    float v597 = 0.0f;
    float v276 = 0.0f;
    float v13093 = 0.0f;
    float v13250 = 0.0f;
    float v13249 = 0.0f;
    float v13091 = 0.0f;
    float v13095 = 0.0f;
    float v393 = 0.0f;
    float v13251 = 0.0f;
    float v278 = 0.0f;
    float v279 = 0.0f;
    float v13457 = 0.0f;
    float v13465 = 0.0f;
    float v13473 = 0.0f;
    float v13602 = 0.0f;
    float v13797 = 0.0f;
    float v13805 = 0.0f;
    float v13806 = 0.0f;
    float v13790 = 0.0f;
    float v13796 = 0.0f;
    float v13081 = 0.0f;
    float v654 = 0.0f;
    float v13090 = 0.0f;
    float v13085 = 0.0f;
    float v664 = 0.0f;
    float v13897 = 0.0f;
    uint v498 = 0u;
    uint v13938 = 0u;
    float v13913 = 0.0f;
    float v13915 = 0.0f;
    uint v250 = 0u;
    uint v251 = 0u;
    bool v13935 = false;
    uint v14015 = 0u;
    float v13881 = 0.0f;
    uint v14078 = 0u;
    float v14069 = 0.0f;
    uint v14138 = 0u;
    float v14009 = 0.0f;
    uint v13996 = 0u;
    float v13989 = 0.0f;
    float v13993 = 0.0f;
    uint v14003 = 0u;
    float v14008 = 0.0f;
    float v14007 = 0.0f;
    uint v2697 = 0u;
    float v13909 = 0.0f;
    uint v1494 = 0u;
    uint v1495 = 0u;
    uint v2752 = 0u;
    uint v2742 = 0u;
    float v280 = 0.0f;
    float v468 = 0.0f;
    float v282 = 0.0f;
    float v281 = 0.0f;
    float v1508 = 0.0f;
    float v13927 = 0.0f;
    float v13933 = 0.0f;
    float v13922 = 0.0f;
    float v466 = 0.0f;
    float v283 = 0.0f;
    float v578 = 0.0f;
    float4 v14275 = float4(0.0f, 0.0f, 0.0f, 0.0f);
    uint v14270 = 0u;
    uint v14271 = 0u;
    uint v14580 = 0u;
    float v14587 = 0.0f;
    float v14585 = 0.0f;
    uint v14577 = 0u;
    float v14591 = 0.0f;
    float v14589 = 0.0f;
    float v14551 = 0.0f;
    float v14568 = 0.0f;
    float v13911 = 0.0f;
    float v14692 = 0.0f;
    float v14394 = 0.0f;
    bool v14410 = false;
    bool v14206 = false;
    float v14699 = 0.0f;
    float v14472 = 0.0f;
    float v14555 = 0.0f;
    float v14561 = 0.0f;
    float v13889 = 0.0f;
    float v14529 = 0.0f;
    float v14332 = 0.0f;
    float v14336 = 0.0f;
    float v14223 = 0.0f;
    float v14891 = 0.0f;
    float v14385 = 0.0f;
    float v14900 = 0.0f;
    float v14389 = 0.0f;
    float v14893 = 0.0f;
    float v14393 = 0.0f;
    float v14557 = 0.0f;
    float v14556 = 0.0f;
    uint v14843 = 0u;
    uint v14833 = 0u;
    float v14562 = 0.0f;
    uint v14926 = 0u;
    uint v14931 = 0u;
    uint v14921 = 0u;
    float v15160 = 0.0f;
    float v14563 = 0.0f;
    float v14478 = 0.0f;
    float v284 = 0.0f;
    float v285 = 0.0f;
    float v286 = 0.0f;
    float v14418 = 0.0f;
    bool v15170 = false;
    float v15282 = 0.0f;
    float v15286 = 0.0f;
    float v14877 = 0.0f;
    uint v107 = 0u;
    float v15772 = 0.0f;
    float v15764 = 0.0f;
    float v15768 = 0.0f;
    bool v15811 = false;
    bool v15800 = false;
    float v15826 = 0.0f;
    float v15824 = 0.0f;
    float v15749 = 0.0f;
    float v15743 = 0.0f;
    float v147 = 0.0f;
    float v145 = 0.0f;
    float v582 = 0.0f;
    float v545 = 0.0f;
    float v585 = 0.0f;
    float v546 = 0.0f;
    float v588 = 0.0f;
    uint v234 = 0u;
    float v669 = 0.0f;
    float v677 = 0.0f;
    float v673 = 0.0f;
    uint v1481 = 0u;
    uint v474 = 0u;
    float v2403 = 0.0f;
    float v2404 = 0.0f;
    float v2405 = 0.0f;
    float v2402 = 0.0f;
    uint v2052 = 0u;
    float v2326 = 0.0f;
    float v2325 = 0.0f;
    uint v3023 = 0u;
    float v3047 = 0.0f;
    float v3048 = 0.0f;
    float v3042 = 0.0f;
    uint v2864 = 0u;
    uint v3256 = 0u;
    float v3279 = 0.0f;
    float v3271 = 0.0f;
    float v3270 = 0.0f;
    uint v3274 = 0u;
    uint v3940 = 0u;
    float v3942 = 0.0f;
    float v3904 = 0.0f;
    float v3905 = 0.0f;
    uint v3582 = 0u;
    uint v3590 = 0u;
    uint v3598 = 0u;
    uint v3606 = 0u;
    uint v3614 = 0u;
    float v2783 = 0.0f;
    float v2814 = 0.0f;
    float v2822 = 0.0f;
    uint v4439 = 0u;
    float v4466 = 0.0f;
    float v4467 = 0.0f;
    float v4402 = 0.0f;
    float v4401 = 0.0f;
    float v4400 = 0.0f;
    float v4053 = 0.0f;
    uint v4232 = 0u;
    uint v4240 = 0u;
    uint v4248 = 0u;
    uint v4256 = 0u;
    float v4456 = 0.0f;
    float v4462 = 0.0f;
    float v4448 = 0.0f;
    uint v4739 = 0u;
    float v4773 = 0.0f;
    float v4772 = 0.0f;
    float v4771 = 0.0f;
    float v4768 = 0.0f;
    float v4770 = 0.0f;
    float v4761 = 0.0f;
    uint v4881 = 0u;
    uint v4825 = 0u;
    uint v5139 = 0u;
    float v5343 = 0.0f;
    uint v5329 = 0u;
    float v5345 = 0.0f;
    float v5347 = 0.0f;
    float v5320 = 0.0f;
    float v5305 = 0.0f;
    float v5322 = 0.0f;
    float v5328 = 0.0f;
    uint v5348 = 0u;
    uint v5344 = 0u;
    uint v5346 = 0u;
    uint v4144 = 0u;
    uint v4139 = 0u;
    uint v5895 = 0u;
    uint v5902 = 0u;
    float v6116 = 0.0f;
    uint v6102 = 0u;
    float v6118 = 0.0f;
    float v6120 = 0.0f;
    uint v6093 = 0u;
    uint v6077 = 0u;
    float v6095 = 0.0f;
    float v6101 = 0.0f;
    uint v6121 = 0u;
    uint v6117 = 0u;
    uint v6119 = 0u;
    uint v7322 = 0u;
    float v7321 = 0.0f;
    float v7327 = 0.0f;
    float v7213 = 0.0f;
    float v7212 = 0.0f;
    float v7211 = 0.0f;
    float v7336 = 0.0f;
    float v7317 = 0.0f;
    float v7276 = 0.0f;
    float v7277 = 0.0f;
    uint v6425 = 0u;
    uint v6589 = 0u;
    float v6706 = 0.0f;
    float v6692 = 0.0f;
    float v6674 = 0.0f;
    uint v6845 = 0u;
    float v7018 = 0.0f;
    float v7004 = 0.0f;
    float v7005 = 0.0f;
    float v7006 = 0.0f;
    uint v6500 = 0u;
    uint v6508 = 0u;
    uint v6516 = 0u;
    uint v6524 = 0u;
    uint v2593 = 0u;
    uint v7328 = 0u;
    uint v6417 = 0u;
    uint v7724 = 0u;
    float v7928 = 0.0f;
    uint v7914 = 0u;
    float v7930 = 0.0f;
    float v7932 = 0.0f;
    float v7905 = 0.0f;
    float v7890 = 0.0f;
    float v7907 = 0.0f;
    float v7913 = 0.0f;
    uint v7933 = 0u;
    uint v7929 = 0u;
    uint v7931 = 0u;
    float v8256 = 0.0f;
    float v8902 = 0.0f;
    float v8899 = 0.0f;
    uint v9533 = 0u;
    float v9532 = 0.0f;
    float v9537 = 0.0f;
    float v9444 = 0.0f;
    float v9446 = 0.0f;
    float v9445 = 0.0f;
    float v9534 = 0.0f;
    float v9526 = 0.0f;
    float v9505 = 0.0f;
    float v9506 = 0.0f;
    uint v2729 = 0u;
    uint v9565 = 0u;
    uint v9930 = 0u;
    uint v9906 = 0u;
    uint v10188 = 0u;
    float v10392 = 0.0f;
    uint v10378 = 0u;
    float v10394 = 0.0f;
    float v10396 = 0.0f;
    float v10369 = 0.0f;
    float v10354 = 0.0f;
    float v10371 = 0.0f;
    float v10377 = 0.0f;
    uint v10397 = 0u;
    uint v10393 = 0u;
    uint v10395 = 0u;
    uint v2830 = 0u;
    uint v10938 = 0u;
    uint v10945 = 0u;
    float v11157 = 0.0f;
    uint v11143 = 0u;
    float v11159 = 0.0f;
    float v11161 = 0.0f;
    uint v11134 = 0u;
    uint v11118 = 0u;
    float v11136 = 0.0f;
    float v11142 = 0.0f;
    uint v11162 = 0u;
    uint v11158 = 0u;
    uint v11160 = 0u;
    uint v11754 = 0u;
    float v11965 = 0.0f;
    uint v11951 = 0u;
    float v11967 = 0.0f;
    float v11969 = 0.0f;
    uint v11942 = 0u;
    uint v11926 = 0u;
    float v11944 = 0.0f;
    float v11950 = 0.0f;
    uint v11970 = 0u;
    uint v11966 = 0u;
    uint v11968 = 0u;
    float v12298 = 0.0f;
    float v12951 = 0.0f;
    float v12948 = 0.0f;
    float v610 = 0.0f;
    uint v13092 = 0u;
    uint v13094 = 0u;
    uint v13096 = 0u;
    float v13793 = 0.0f;
    float v13795 = 0.0f;
    uint v13812 = 0u;
    float v13624 = 0.0f;
    uint v13810 = 0u;
    uint v13808 = 0u;
    uint v13804 = 0u;
    uint v13944 = 0u;
    uint v13947 = 0u;
    float v13904 = 0.0f;
    uint v14021 = 0u;
    uint v14024 = 0u;
    uint v14084 = 0u;
    uint v14087 = 0u;
    uint v14147 = 0u;
    uint v14144 = 0u;
    float v14010 = 0.0f;
    float v14011 = 0.0f;
    float v14134 = 0.0f;
    uint v13934 = 0u;
    uint v13923 = 0u;
    uint v13928 = 0u;
    float v611 = 0.0f;
    float v14915 = 0.0f;
    uint v14889 = 0u;
    uint v14899 = 0u;
    uint v14907 = 0u;
    float v14930 = 0.0f;
    float v14925 = 0.0f;
    float v14920 = 0.0f;
    float v15276 = 0.0f;
    float v15277 = 0.0f;
    float v15783 = 0.0f;
    float v15782 = 0.0f;
    float v15746 = 0.0f;
    float v15682 = 0.0f;
    float v15677 = 0.0f;
    float v15707 = 0.0f;
    float v15759 = 0.0f;
    uint v15713 = 0u;
    uint v15740 = 0u;
    uint v15756 = 0u;
    float v15736 = 0.0f;
    float v15586 = 0.0f;
    float v15686 = 0.0f;
    v1 = _in.f0.x;
    v2 = _in.f0.y;
    v6 = ud[2].y;
    uint v8 = ud[3].z;
    v13 = _in.f16.z;
    v14 = _in.f16.w;
    v15 = _in.f11.x;
    v16 = asuint(v15);
    v17 = _in.f11.y;
    v18 = asuint(v17);
    v19 = _in.f11.z;
    v20 = asuint(v19);
    v21 = _in.f11.w;
    v22 = asuint(v21);
    v23 = _in.f3.x;
    v24 = _in.f3.y;
    v25 = ud[2].x;
    uint v26 = (v25 + 2752u);
    uint v27 = (v26 >> 5u);
    uint v28 = (v27 << 2u);
    uint v31 = v28;
    float4 v32 = float4(asfloat(sr252.Load(v31)), 0.0f, 0.0f, 0.0f);
    float v33 = v32.x;
    float v34 = WaveReadLaneFirst(v33);
    uint v35 = asuint(v34);
    uint v36 = (v35 >> 31u);
    bool v37 = (v36 != 0u);
    uint v38 = (v37 ? HEAP_VIEW_SLOT : v35);
    uint v39 = (v35 << 4u);
    uint v40 = min(v38, NULL_SLOT);
    uint v43 = min(v35, 2097151u);
    uint v44 = (v43 << 2u);
    uint v47 = v44;
    float4 v48 = float4(asfloat(sr253.Load(v47)), 0.0f, 0.0f, 0.0f);
    float v49 = v48.x;
    float v50 = WaveReadLaneFirst(v49);
    uint v51 = asuint(v50);
    uint v52 = (v37 ? v39 : v51);
    uint v53 = (v8 + v52);
    bool v54 = (v53 < v52);
    uint v55 = (v54 ? v8 : v53);
    uint v56 = min(v55, 2147483584u);
    float4 _cl0 = asfloat(h_ByteAddressBuffer(v40).Load4(v56));
    float v58 = _cl0.x;
    float v59 = WaveReadLaneFirst(v58);
    uint v60 = asuint(v59);
    float v66 = _cl0.y;
    float v67 = WaveReadLaneFirst(v66);
    uint v68 = asuint(v67);
    float v74 = _cl0.z;
    float v75 = WaveReadLaneFirst(v74);
    uint v76 = asuint(v75);
    uint v77 = (v6 + 32u);
    uint v78 = (v77 >> 5u);
    uint v79 = (v78 << 2u);
    uint v80 = v79;
    float4 v81 = float4(asfloat(sr252.Load(v80)), 0.0f, 0.0f, 0.0f);
    float v82 = v81.x;
    float v83 = WaveReadLaneFirst(v82);
    uint v84 = asuint(v83);
    uint v85 = (v84 >> 31u);
    bool v86 = (v85 != 0u);
    uint v87 = (v86 ? HEAP_VIEW_SLOT : v84);
    uint v88 = (v84 << 4u);
    uint v89 = min(v87, NULL_SLOT);
    uint v92 = min(v84, 2097151u);
    uint v93 = (v92 << 2u);
    uint v94 = v93;
    float4 v95 = float4(asfloat(sr253.Load(v94)), 0.0f, 0.0f, 0.0f);
    float v96 = v95.x;
    float v97 = WaveReadLaneFirst(v96);
    uint v98 = asuint(v97);
    uint v99 = (v86 ? v88 : v98);
    uint v103 = (v99 + 20u);
    float4 v104 = float4(asfloat(h_ByteAddressBuffer(v89).Load(v103)), 0.0f, 0.0f, 0.0f);
    float v105 = v104.x;
    float v106 = WaveReadLaneFirst(v105);
    v107 = asuint(v106);
    uint v108 = (v8 + 16u);
    float v114 = _cl0.w;
    float v115 = WaveReadLaneFirst(v114);
    v116 = asuint(v115);
    uint v117 = (v108 + v52);
    bool v118 = (v117 < v52);
    uint v119 = (v118 ? v108 : v117);
    uint v120 = min(v119, 2147483584u);
    float4 _cl1 = asfloat(h_ByteAddressBuffer(v40).Load4(v120));
    float v122 = _cl1.x;
    float v123 = WaveReadLaneFirst(v122);
    uint v124 = asuint(v123);
    uint v125 = ud[2].z;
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
    v137 = (v134 ? v136 : 0u);
    v138 = min(v135, NULL_SLOT);
    uint v141 = (v137 + 128u);
    uint v142 = min(v141, 2147483584u);
    float4 v143 = asfloat(h_ByteAddressBuffer(v138).Load4(v142));
    float v144 = v143.x;
    v145 = WaveReadLaneFirst(v144);
    float v146 = v143.y;
    v147 = WaveReadLaneFirst(v146);
    v149 = _in.f3.z;
    float v155 = _cl1.z;
    float v156 = WaveReadLaneFirst(v155);
    uint v157 = asuint(v156);
    float v163 = _cl1.w;
    float v164 = WaveReadLaneFirst(v163);
    uint v165 = asuint(v164);
    uint v166 = (v8 + 32u);
    uint v168 = (v166 + v52);
    bool v169 = (v168 < v52);
    uint v170 = (v169 ? v166 : v168);
    uint v171 = min(v170, 2147483584u);
    float4 v172 = float4(asfloat(h_ByteAddressBuffer(v40).Load(v171)), 0.0f, 0.0f, 0.0f);
    float v173 = v172.x;
    float v174 = WaveReadLaneFirst(v173);
    uint v175 = asuint(v174);
    v176 = _in.f3.w;
    v177 = _in.f1.x;
    v178 = _in.f1.y;
    uint v179 = (v107 * 48u);
    uint v180 = (v179 + 28u);
    uint v181 = (v179 | 4u);
    uint v182 = (v25 + 2848u);
    uint v183 = (v182 >> 5u);
    uint v184 = (v183 << 2u);
    uint v185 = v184;
    float4 v186 = float4(asfloat(sr252.Load(v185)), 0.0f, 0.0f, 0.0f);
    float v187 = v186.x;
    float v188 = WaveReadLaneFirst(v187);
    uint v189 = asuint(v188);
    uint v190 = (v189 >> 31u);
    bool v191 = (v190 != 0u);
    uint v192 = (v191 ? HEAP_VIEW_SLOT : v189);
    uint v193 = (v189 << 4u);
    uint v194 = min(v192, NULL_SLOT);
    uint v197 = min(v189, 2097151u);
    uint v198 = (v197 << 2u);
    uint v199 = v198;
    float4 v200 = float4(asfloat(sr253.Load(v199)), 0.0f, 0.0f, 0.0f);
    float v201 = v200.x;
    float v202 = WaveReadLaneFirst(v201);
    uint v203 = asuint(v202);
    uint v204 = (v191 ? v193 : v203);
    uint v205 = (v180 + v204);
    bool v206 = (v205 < v204);
    uint v207 = (v206 ? v180 : v205);
    uint v208 = min(v207, 2147483584u);
    float4 v209 = float4(asfloat(h_ByteAddressBuffer(v194).Load(v208)), 0.0f, 0.0f, 0.0f);
    float v210 = v209.x;
    float v211 = WaveReadLaneFirst(v210);
    uint v212 = asuint(v211);
    float v218 = _cl1.y;
    float v219 = WaveReadLaneFirst(v218);
    v220 = asuint(v219);
    uint v221 = (v181 + v204);
    bool v222 = (v221 < v204);
    uint v223 = (v222 ? v181 : v221);
    uint v224 = min(v223, 2147483584u);
    float4 v225 = float4(asfloat(h_ByteAddressBuffer(v194).Load(v224)), 0.0f, 0.0f, 0.0f);
    float v226 = v225.x;
    float v227 = WaveReadLaneFirst(v226);
    v228 = asuint(v227);
    uint v229 = (v137 + 64u);
    uint v230 = min(v229, 2147483584u);
    float4 v231 = asfloat(h_ByteAddressBuffer(v138).Load4(v230));
    float v232 = v231.w;
    v233 = WaveReadLaneFirst(v232);
    v234 = asuint(v233);
    uint v235 = (v137 + 96u);
    uint v236 = min(v235, 2147483584u);
    float4 v237 = asfloat(h_ByteAddressBuffer(v138).Load4(v236));
    float v238 = v237.x;
    v239 = WaveReadLaneFirst(v238);
    float v240 = v237.z;
    v241 = WaveReadLaneFirst(v240);
    bool v243 = (v145 < 0.0f);
    bool v244 = (v145 > 0.0f);
    bool v245 = (v243 || v244);
    bool v246 = (v147 < 0.0f);
    bool v247 = (v147 > 0.0f);
    bool v248 = (v246 || v247);
    v249 = (v157 << 5u);
    v250 = (v68 << 5u);
    v251 = (v76 << 5u);
    v252 = (v124 << 5u);
    v253 = (v165 << 5u);
    v254 = (v60 << 5u);
    v255 = (v175 << 5u);
    v256 = (v212 >> 16u);
    bool v257 = (v248 && v245);
    v258 = _in.f2.y;
    v259 = _in.f7.y;
    v260 = _in.f7.x;
    v261 = _in.f2.x;
    v262 = _in.f2.z;
    v263 = _in.f7.z;
    v264 = _in.f9.y;
    v265 = _in.f9.x;
    v266 = _in.f9.z;
    v267 = _in.f1.z;
    v269 = _in.f15.y;
    v270 = _in.f15.z;
    v271 = _in.f15.x;
    v272 = _in.f17.y;
    v273 = _in.f17.z;
    v274 = _in.f17.x;
    v275 = _in.f18;
    v276 = _in.f4.w;
    v278 = _in.f8;
    v279 = _in.f6;
    v280 = _in.f5.y;
    v281 = _in.f5.z;
    v282 = _in.f5.x;
    v283 = _in.f1.w;
    v284 = _in.f14;
    v285 = _in.f10;
    v286 = _in.f13;
    if (v257)
    {
        float _t1 = v147;
        float _t2 = v145;
        v341 = _t1;
        v342 = _t2;
    }
    else
    {
        uint v288 = (v256 * 416u);
        uint v289 = (v288 + 332u);
        float v296 = WaveReadLaneFirst(asfloat(h_t252_3));
        uint v297 = asuint(v296);
        uint v298 = (v297 >> 31u);
        bool v299 = (v298 != 0u);
        uint v300 = (v299 ? HEAP_VIEW_SLOT : v297);
        uint v301 = (v297 << 4u);
        uint v302 = min(v300, NULL_SLOT);
        float v310 = WaveReadLaneFirst(asfloat(h_t253_16));
        uint v311 = asuint(v310);
        uint v312 = (v299 ? v301 : v311);
        uint v313 = (v289 + v312);
        bool v314 = (v313 < v312);
        uint v315 = (v314 ? v289 : v313);
        uint v316 = min(v315, 2147483584u);
        float2 _cl2 = asfloat(h_ByteAddressBuffer(v302).Load2(v316));
        float v318 = _cl2.x;
        float v319 = WaveReadLaneFirst(v318);
        float v326 = _cl2.y;
        float v327 = WaveReadLaneFirst(v326);
        uint v328 = (v137 + 160u);
        uint v329 = min(v328, 2147483584u);
        float4 v330 = asfloat(h_ByteAddressBuffer(v138).Load4(v329));
        float v331 = v330.z;
        float v332 = WaveReadLaneFirst(v331);
        float v333 = v330.w;
        float v334 = WaveReadLaneFirst(v333);
        float v335 = mad(v319, v334, -1.0f);
        float v336 = mad(v319, v332, -1.0f);
        float v337 = mad(v335, v327, 1.0f);
        float v338 = mad(v336, v327, 1.0f);
        float _t3 = v337;
        float _t4 = v338;
        v341 = _t3;
        v342 = _t4;
    }
    v343 = (v228 & 65535u);
    float v344 = (v258 * v258);
    float v345 = (v259 * v259);
    uint v346 = (v253 >> 5u);
    uint v347 = min(v346, TITLE_LIMIT);
    float4 v352 = h_Texture2D_float4(v347).Sample(heap_samp(75u), float2(v177, v178));
    v353 = v352.x;
    v354 = v352.y;
    uint v355 = (v252 >> 5u);
    uint v356 = min(v355, TITLE_LIMIT);
    uint v359 = (v255 >> 5u);
    uint v360 = min(v359, TITLE_LIMIT);
    float v363 = mad(v260, v260, v345);
    float v364 = mad(v261, v261, v344);
    float v365 = mad(v263, v263, v363);
    float v366 = mad(v262, v262, v364);
    float v367 = rsqrt(v365);
    v368 = (v116 << 5u);
    float v369 = rsqrt(v366);
    float4 v372 = h_Texture2D_float4(v356).Sample(s0, float2(v177, v178));
    float v373 = v372.x;
    v374 = v372.y;
    float v375 = v372.z;
    float v376 = (v367 * v259);
    bool v377 = (v367 == 0.0f);
    bool v378 = (v259 == 0.0f);
    bool v379 = (v377 || v378);
    float v380 = (v379 ? 0.0f : v376);
    float4 v383 = h_Texture2D_float4(v360).GatherGreen(s1, float2(v177, v178));
    float v384 = v383.x;
    float v386 = v383.y;
    float v388 = v383.z;
    float v390 = v383.w;
    float4 v392 = h_Texture2D_float4(v360).Sample(s0, float2(v177, v178));
    v393 = v392.x;
    uint v394 = (v254 >> 5u);
    uint v395 = min(v394, TITLE_LIMIT);
    float4 v398 = h_Texture2D_float4(v395).Sample(s0, float2(v177, v178));
    v399 = v398.x;
    v400 = v398.y;
    v401 = v398.z;
    uint v402 = (v249 >> 5u);
    uint v403 = min(v402, TITLE_LIMIT);
    float4 v408 = h_Texture2D_float4(v403).Sample(heap_samp(82u), float2(v177, v178));
    v409 = v408.x;
    v410 = v408.y;
    v411 = v408.z;
    float v412 = (v369 * v258);
    bool v413 = (v369 == 0.0f);
    bool v414 = (v258 == 0.0f);
    bool v415 = (v413 || v414);
    v416 = (v415 ? 0.0f : v412);
    float v417 = (v369 * v261);
    bool v418 = (v261 == 0.0f);
    bool v419 = (v413 || v418);
    v420 = (v419 ? 0.0f : v417);
    float v421 = (v367 * v260);
    bool v422 = (v260 == 0.0f);
    bool v423 = (v377 || v422);
    float v424 = (v423 ? 0.0f : v421);
    float v425 = (v369 * v262);
    bool v426 = (v262 == 0.0f);
    bool v427 = (v413 || v426);
    v428 = (v427 ? 0.0f : v425);
    float v429 = (v367 * v263);
    bool v430 = (v263 == 0.0f);
    bool v431 = (v377 || v430);
    float v432 = (v431 ? 0.0f : v429);
    float v433 = (v380 * v416);
    bool v434 = (v380 == 0.0f);
    v435 = (v416 == 0.0f);
    bool v436 = (v434 || v435);
    float v437 = (v436 ? 0.0f : v433);
    bool v438 = (v233 < 1.0f);
    bool v439 = (v233 > 1.0f);
    v440 = (v438 || v439);
    float v441 = mad(v424, v420, v437);
    float v442 = mad(v432, v428, v441);
    float v443 = (v442 * v416);
    bool v444 = (v442 == 0.0f);
    bool v445 = (v444 || v435);
    float v446 = (v445 ? 0.0f : v443);
    float v447 = (v442 * v420);
    v448 = (v420 == 0.0f);
    bool v449 = (v444 || v448);
    float v450 = (v449 ? 0.0f : v447);
    float v451 = (v442 * v428);
    v452 = (v428 == 0.0f);
    bool v453 = (v444 || v452);
    float v454 = (v453 ? 0.0f : v451);
    float v455 = (asfloat(0x80000000u) - v446);
    float v456 = mad(v367, v259, v455);
    float v457 = (asfloat(0x80000000u) - v450);
    float v458 = mad(v367, v260, v457);
    float v459 = (asfloat(0x80000000u) - v454);
    float v460 = mad(v367, v263, v459);
    float v461 = (v264 * v264);
    uint v462 = (v137 + 16u);
    uint v463 = min(v462, 2147483584u);
    float4 v464 = asfloat(h_ByteAddressBuffer(v138).Load4(v463));
    float v465 = v464.x;
    v466 = WaveReadLaneFirst(v465);
    float v467 = v464.y;
    v468 = WaveReadLaneFirst(v467);
    float v469 = (v456 * v456);
    uint v470 = min(v137, 2147483584u);
    float4 v471 = asfloat(h_ByteAddressBuffer(v138).Load4(v470));
    float v472 = v471.z;
    float v473 = WaveReadLaneFirst(v472);
    v474 = asuint(v473);
    uint v475 = (v6 + 416u);
    uint v476 = (v475 >> 5u);
    uint v477 = (v476 << 2u);
    uint v478 = v477;
    float4 v479 = float4(asfloat(sr252.Load(v478)), 0.0f, 0.0f, 0.0f);
    float v480 = v479.x;
    float v481 = WaveReadLaneFirst(v480);
    uint v482 = asuint(v481);
    uint v483 = (v482 >> 31u);
    bool v484 = (v483 != 0u);
    uint v485 = (v484 ? HEAP_VIEW_SLOT : v482);
    uint v486 = (v482 << 4u);
    v487 = (v484 ? v486 : 0u);
    v488 = min(v485, NULL_SLOT);
    uint v491 = min(v487, 2147483584u);
    float4 v492 = asfloat(h_ByteAddressBuffer(v488).Load4(v491));
    float v493 = v492.z;
    float v494 = WaveReadLaneFirst(v493);
    v495 = asuint(v494);
    float v496 = v492.w;
    float v497 = WaveReadLaneFirst(v496);
    v498 = asuint(v497);
    float v499 = mad(v265, v265, v461);
    float v500 = mad(v458, v458, v469);
    float v501 = mad(v266, v266, v499);
    float v502 = mad(v460, v460, v500);
    float v503 = rsqrt(v501);
    float v504 = rsqrt(v502);
    bool v505 = (v473 > 0.0f);
    float v506 = (v503 * v264);
    bool v507 = (v503 == 0.0f);
    bool v508 = (v264 == 0.0f);
    bool v509 = (v507 || v508);
    float v510 = (v509 ? 0.0f : v506);
    float v511 = (v456 * v504);
    bool v512 = (v456 == 0.0f);
    bool v513 = (v504 == 0.0f);
    bool v514 = (v512 || v513);
    v515 = (v514 ? 0.0f : v511);
    float v516 = (v458 * v504);
    bool v517 = (v458 == 0.0f);
    bool v518 = (v517 || v513);
    v519 = (v518 ? 0.0f : v516);
    float v520 = (v460 * v504);
    bool v521 = (v460 == 0.0f);
    bool v522 = (v521 || v513);
    v523 = (v522 ? 0.0f : v520);
    float v524 = (v264 * v515);
    v525 = (v515 == 0.0f);
    bool v526 = (v508 || v525);
    float v527 = (v526 ? 0.0f : v524);
    float v528 = mad(v265, v519, v527);
    float v529 = mad(v266, v523, v528);
    float v530 = mad(v354, 2.0f, -1.0f);
    float v531 = mad(v353, 2.0f, -1.0f);
    float v532 = (asfloat(0x80000000u) - v530);
    float v533 = mad(v532, v530, 1.0f);
    float v538 = (v233 * v530);
    float v542 = (v233 * v531);
    float v543 = (asfloat(0x80000000u) - v531);
    float v544 = mad(v543, v531, v533);
    v545 = (v440 ? v538 : v530);
    v546 = (v440 ? v542 : v531);
    float v547 = (v503 * v265);
    bool v548 = (v265 == 0.0f);
    bool v549 = (v507 || v548);
    float v550 = (v549 ? 0.0f : v547);
    float v551 = (v503 * v266);
    bool v552 = (v266 == 0.0f);
    bool v553 = (v507 || v552);
    float v554 = (v553 ? 0.0f : v551);
    float v555 = max(9.99999975e-05f, v544);
    float v556 = (asfloat(0x80000000u) - v515);
    float v557 = mad(v529, v556, v264);
    float v558 = sqrt(v555);
    float v559 = (-1.0f + v375);
    float v560 = mad(v473, v559, 1.0f);
    float v566 = min(v386, v390);
    float v571 = max(v386, v390);
    v578 = min(v241, v267);
    float v579 = (v416 * v558);
    bool v580 = (v558 == 0.0f);
    bool v581 = (v435 || v580);
    v582 = (v581 ? 0.0f : v579);
    float v583 = (v420 * v558);
    bool v584 = (v448 || v580);
    v585 = (v584 ? 0.0f : v583);
    float v586 = (v428 * v558);
    bool v587 = (v452 || v580);
    v588 = (v587 ? 0.0f : v586);
    float v589 = mad(v510, v545, v582);
    float v590 = mad(v550, v545, v585);
    float v591 = mad(v554, v545, v588);
    float v592 = (v557 * v557);
    v597 = (v341 * v178);
    float v598 = mad(v380, v546, v589);
    float v599 = (asfloat(0x80000000u) - v519);
    float v600 = mad(v529, v599, v265);
    float v601 = mad(v424, v546, v590);
    float v602 = mad(v432, v546, v591);
    float v603 = (asfloat(0x80000000u) - v523);
    float v604 = mad(v529, v603, v266);
    float v605 = (v598 * v598);
    float v606 = mad(v600, v600, v592);
    uint v607 = (v495 & 255u);
    float v608 = float(v607);
    float v609 = (v373 - v239);
    v610 = saturate(v609);
    v611 = (v505 ? v560 : 1.0f);
    float v612 = mad(v601, v601, v605);
    float v613 = mad(v604, v604, v606);
    v616 = (0.00392156886f * v608);
    float v617 = mad(v602, v602, v612);
    float v618 = rsqrt(v613);
    bool v619 = (0.0f == v616);
    v624 = (v342 * v177);
    float v625 = rsqrt(v617);
    v626 = (v220 << 5u);
    float v627 = (v604 * v618);
    bool v628 = (v604 == 0.0f);
    bool v629 = (v618 == 0.0f);
    bool v630 = (v628 || v629);
    v631 = (v630 ? 0.0f : v627);
    float v632 = (v557 * v618);
    bool v633 = (v557 == 0.0f);
    bool v634 = (v633 || v629);
    v635 = (v634 ? 0.0f : v632);
    float v636 = (v600 * v618);
    bool v637 = (v600 == 0.0f);
    bool v638 = (v637 || v629);
    v639 = (v638 ? 0.0f : v636);
    float v646 = max(v384, v388);
    v654 = max(v646, v571);
    float v657 = min(v384, v388);
    v664 = min(v657, v566);
    float v665 = (v602 * v625);
    bool v666 = (v602 == 0.0f);
    bool v667 = (v625 == 0.0f);
    bool v668 = (v666 || v667);
    v669 = (v668 ? 0.0f : v665);
    float v670 = (v598 * v625);
    bool v671 = (v598 == 0.0f);
    bool v672 = (v671 || v667);
    v673 = (v672 ? 0.0f : v670);
    float v674 = (v601 * v625);
    bool v675 = (v601 == 0.0f);
    bool v676 = (v675 || v667);
    v677 = (v676 ? 0.0f : v674);
    if (v619)
    {
        float _t5 = v409;
        float _t6 = v410;
        float _t7 = v411;
        v760 = _t5;
        v761 = _t6;
        v762 = _t7;
    }
    else
    {
        float v679 = sqrt(v409);
        float v680 = (-0.5f + v401);
        float v681 = (1.0f - v679);
        float v682 = saturate(v681);
        float v683 = (v679 + v679);
        float v684 = round(v679);
        float v691 = WaveReadLaneFirst(asfloat(h_t252_4));
        uint v692 = asuint(v691);
        uint v693 = (v692 >> 31u);
        bool v694 = (v693 != 0u);
        uint v695 = (v694 ? HEAP_VIEW_SLOT : v692);
        uint v696 = (v692 << 4u);
        uint v697 = (v694 ? v696 : 0u);
        uint v698 = min(v695, NULL_SLOT);
        uint v701 = (v697 + 112u);
        uint v702 = min(v701, 2147483584u);
        float4 v703 = asfloat(h_ByteAddressBuffer(v698).Load4(v702));
        float v704 = v703.z;
        float v705 = WaveReadLaneFirst(v704);
        float v706 = mad(v705, v680, 0.5f);
        float v707 = (1.0f - v706);
        float v708 = saturate(v707);
        float v709 = (asfloat(0x80000000u) - v683);
        float v710 = mad(v709, v706, -1.0f);
        float v711 = (asfloat(0x80000000u) - v708);
        float v712 = mad(v711, v682, 1.0f);
        float v713 = mad(2.0f, v712, v710);
        float v714 = (v683 * v706);
        bool v715 = (v683 == 0.0f);
        bool v716 = (v706 == 0.0f);
        bool v717 = (v715 || v716);
        float v718 = (v717 ? 0.0f : v714);
        float v719 = mad(v713, v684, v718);
        float v720 = (asfloat(0x80000000u) - v409);
        float v721 = mad(v719, v719, v720);
        float v722 = sqrt(v411);
        float v723 = mad(v721, v616, v409);
        float v724 = (v706 + v706);
        float v725 = (1.0f - v722);
        float v726 = saturate(v725);
        float v727 = (asfloat(0x80000000u) - v724);
        float v728 = mad(v727, v722, -1.0f);
        float v729 = (v724 * v722);
        bool v730 = (v724 == 0.0f);
        bool v731 = (v722 == 0.0f);
        bool v732 = (v730 || v731);
        float v733 = (v732 ? 0.0f : v729);
        float v734 = mad(v711, v726, 1.0f);
        float v735 = mad(2.0f, v734, v728);
        float v736 = round(v722);
        float v737 = mad(v735, v736, v733);
        float v738 = (asfloat(0x80000000u) - v411);
        float v739 = mad(v737, v737, v738);
        float v740 = mad(v739, v616, v411);
        float v741 = sqrt(v410);
        float v742 = (v741 + v741);
        float v743 = (1.0f - v741);
        float v744 = saturate(v743);
        float v745 = round(v741);
        float v746 = (v742 * v706);
        bool v747 = (v742 == 0.0f);
        bool v748 = (v747 || v716);
        float v749 = (v748 ? 0.0f : v746);
        float v750 = mad(v711, v744, 1.0f);
        float v751 = (asfloat(0x80000000u) - v742);
        float v752 = mad(v751, v706, -1.0f);
        float v753 = mad(2.0f, v750, v752);
        float v754 = mad(v753, v745, v749);
        float v755 = (asfloat(0x80000000u) - v410);
        float v756 = mad(v754, v754, v755);
        float v757 = mad(v756, v616, v410);
        float _t8 = v723;
        float _t9 = v757;
        float _t10 = v740;
        v760 = _t8;
        v761 = _t9;
        v762 = _t10;
    }
    uint v763 = (v137 + 144u);
    uint v764 = min(v763, 2147483584u);
    float4 v765 = asfloat(h_ByteAddressBuffer(v138).Load4(v764));
    float v766 = v765.w;
    float v767 = WaveReadLaneFirst(v766);
    uint v768 = asuint(v767);
    bool v769 = (v768 == 0u);
    if (v769)
    {
        float _t11 = v760;
        float _t12 = v761;
        float _t13 = v762;
        v819 = _t11;
        v820 = _t12;
        v821 = _t13;
    }
    else
    {
        uint v771 = (v626 >> 5u);
        uint v772 = min(v771, TITLE_LIMIT);
        uint v775 = (v256 * 416u);
        uint v776 = (v775 + 392u);
        float4 v777 = h_Texture2D_float4(v772).Sample(heap_samp(82u), float2(v177, v178));
        float v778 = v777.x;
        float v779 = v777.y;
        float v780 = v777.z;
        float v787 = WaveReadLaneFirst(asfloat(h_t252_3));
        uint v788 = asuint(v787);
        uint v789 = (v788 >> 31u);
        bool v790 = (v789 != 0u);
        uint v791 = (v790 ? HEAP_VIEW_SLOT : v788);
        uint v792 = (v788 << 4u);
        uint v793 = min(v791, NULL_SLOT);
        float v801 = WaveReadLaneFirst(asfloat(h_t253_16));
        uint v802 = asuint(v801);
        uint v803 = (v790 ? v792 : v802);
        uint v804 = (v776 + v803);
        bool v805 = (v804 < v803);
        uint v806 = (v805 ? v776 : v804);
        uint v807 = min(v806, 2147483584u);
        float4 v808 = float4(asfloat(h_ByteAddressBuffer(v793).Load(v807)), 0.0f, 0.0f, 0.0f);
        float v809 = v808.x;
        float v810 = WaveReadLaneFirst(v809);
        float v811 = (v778 - v760);
        float v812 = (v779 - v761);
        float v813 = (v780 - v762);
        float v814 = mad(v810, v811, v760);
        float v815 = mad(v810, v812, v761);
        float v816 = mad(v810, v813, v762);
        float _t14 = v814;
        float _t15 = v815;
        float _t16 = v816;
        v819 = _t14;
        v820 = _t15;
        v821 = _t16;
    }
    uint v822 = (v487 + 32u);
    uint v823 = min(v822, 2147483584u);
    float4 v824 = asfloat(h_ByteAddressBuffer(v488).Load4(v823));
    float v825 = v824.x;
    float v826 = WaveReadLaneFirst(v825);
    uint v827 = asuint(v826);
    float v828 = v824.y;
    float v829 = WaveReadLaneFirst(v828);
    v830 = asuint(v829);
    float v831 = v824.z;
    float v832 = WaveReadLaneFirst(v831);
    v833 = asuint(v832);
    float v834 = v824.w;
    float v835 = WaveReadLaneFirst(v834);
    v836 = asuint(v835);
    bool v837 = (int(v827) < int(0u));
    if (v837)
    {
        uint _t17 = v228;
        float _t18 = v821;
        float _t19 = v669;
        float _t20 = v677;
        float _t21 = v673;
        float _t22 = v820;
        float _t23 = v819;
        float _t24 = 1.0f;
        float _t25 = 0.0f;
        float _t26 = 0.0f;
        uint _t27 = 0u;
        float _t28 = 0.0f;
        float _t29 = 0.0f;
        v1432 = _t17;
        v1433 = _t18;
        v1434 = _t19;
        v1435 = _t20;
        v1436 = _t21;
        v1437 = _t22;
        v1438 = _t23;
        v1439 = _t24;
        v1440 = _t25;
        v1441 = _t26;
        v1442 = _t27;
        v1443 = _t28;
        v1444 = _t29;
    }
    else
    {
        uint v839 = (v495 & 65280u);
        bool v840 = (v839 == 0u);
        if (v840)
        {
            uint _t30 = v228;
            float _t31 = 1.0f;
            float _t32 = v582;
            float _t33 = v545;
            float _t34 = v585;
            float _t35 = 1.0f;
            float _t36 = v546;
            float _t37 = v588;
            float _t38 = 0.0f;
            float _t39 = 0.0f;
            float _t40 = 0.0f;
            float _t41 = 0.0f;
            v1382 = _t30;
            v1383 = _t31;
            v1384 = _t32;
            v1385 = _t33;
            v1386 = _t34;
            v1387 = _t35;
            v1388 = _t36;
            v1389 = _t37;
            v1390 = _t38;
            v1391 = _t39;
            v1392 = _t40;
            v1393 = _t41;
        }
        else
        {
            v842 = ((v495 >> 8u) & 255u);
            v843 = (v833 << 5u);
            v844 = (v842 + 4294967295u);
            v845 = (v830 << 5u);
            uint _t42 = 0u;
            float _t43 = 0.0f;
            float _t44 = 0.0f;
            uint _t45 = 0u;
            float _t46 = 0.0f;
            float _t47 = 0.0f;
            v847 = _t42;
            v848 = _t43;
            v849 = _t44;
            v850 = _t45;
            v851 = _t46;
            v852 = _t47;
            uint _t48 = 0u;
            for (;;)
            {
                v853 = float(int(v847));
                uint v854 = (v845 >> 5u);
                uint v855 = min(v854, TITLE_LIMIT);
                float4 v858 = h_Texture2DArray_float4(v855).Sample(s0, float3(v13, v14, v853));
                v859 = v858.x;
                v860 = v858.y;
                v861 = v858.z;
                v862 = (0.0f < v859);
                v863 = (0.0f < v860);
                v864 = (0.0f < v861);
                bool v865 = (!(0.0f < v859));
                bool v866 = (v863 ? false : v865);
                bool v867 = (v864 ? false : v866);
                if (v867) {
                    _t48 = 1171u;
                } else {
                    _t48 = 868u;
                }
                if (_t48 == 868u)
                {
                    uint v869 = (v843 >> 5u);
                    uint v870 = min(v869, TITLE_LIMIT);
                    float4 v873 = h_Texture2DArray_float4(v870).SampleLevel(s1, float3(v13, v14, v853), 0.0f);
                    float v874 = v873.x;
                    float v875 = v873.y;
                    float v876 = v873.z;
                    float v877 = mad(255.0f, v875, -1.0f);
                    float v878 = mad(255.0f, v874, -1.0f);
                    float v879 = mad(255.0f, v876, -1.0f);
                    uint v880 = uint(int(v877));
                    uint v881 = uint(int(v878));
                    uint v882 = uint(int(v879));
                    uint v883 = uint(min(int(v844), int(v880)));
                    uint v884 = uint(min(int(v844), int(v881)));
                    uint v885 = uint(min(int(v844), int(v882)));
                    uint v886 = uint(max(int(0u), int(v883)));
                    uint v887 = uint(max(int(0u), int(v884)));
                    bool v888 = (int(0u) > int(v884));
                    uint v889 = uint(max(int(0u), int(v885)));
                    uint v890 = (v886 >> 1u);
                    uint v891 = (v887 >> 1u);
                    bool v892 = (v863 || v862);
                    bool v893 = (v864 || v892);
                    bool v894 = (v888 && v893);
                    bool v895 = (int(0u) > int(v883));
                    uint v896 = (v889 >> 1u);
                    uint v897 = (v842 + v890);
                    uint v898 = (v842 + v891);
                    float v899 = (v894 ? 0.0f : 1.0f);
                    float v904 = (v899 * v859);
                    bool v905 = (v895 && v893);
                    bool v906 = (int(0u) > int(v885));
                    uint v907 = (v897 << 2u);
                    float v914 = WaveReadLaneFirst(asfloat(h_t252_12));
                    uint v915 = asuint(v914);
                    uint v916 = (v915 >> 31u);
                    bool v917 = (v916 != 0u);
                    uint v918 = (v917 ? HEAP_VIEW_SLOT : v915);
                    uint v919 = (v915 << 4u);
                    float v925 = WaveReadLaneFirst(asfloat(h_t253_21));
                    uint v926 = asuint(v925);
                    uint v927 = (v917 ? v919 : v926);
                    uint v928 = (v907 + v927);
                    bool v929 = (v928 < v927);
                    uint v930 = (v929 ? v907 : v928);
                    uint v931 = min(v918, NULL_SLOT);
                    uint v934 = min(v930, 2147483584u);
                    float4 v935 = float4(asfloat(h_ByteAddressBuffer(v931).Load(v934)), 0.0f, 0.0f, 0.0f);
                    float v936 = v935.x;
                    uint v937 = asuint(v936);
                    uint v938 = (v898 << 2u);
                    uint v939 = (v938 + v927);
                    bool v940 = (v939 < v927);
                    uint v941 = (v940 ? v938 : v939);
                    uint v942 = min(v941, 2147483584u);
                    float4 v943 = float4(asfloat(h_ByteAddressBuffer(v931).Load(v942)), 0.0f, 0.0f, 0.0f);
                    float v944 = v943.x;
                    uint v945 = asuint(v944);
                    uint v946 = (v842 + v896);
                    float v947 = (v905 ? 0.0f : 1.0f);
                    float v952 = (v947 * v860);
                    bool v953 = (v906 && v893);
                    uint v954 = (v887 << 2u);
                    uint v955 = (v954 + v927);
                    bool v956 = (v955 < v927);
                    uint v957 = (v956 ? v954 : v955);
                    uint v958 = min(v957, 2147483584u);
                    float4 v959 = float4(asfloat(h_ByteAddressBuffer(v931).Load(v958)), 0.0f, 0.0f, 0.0f);
                    float v960 = v959.x;
                    uint v961 = asuint(v960);
                    uint v962 = (v946 << 2u);
                    uint v963 = (v962 + v927);
                    bool v964 = (v963 < v927);
                    uint v965 = (v964 ? v962 : v963);
                    uint v966 = min(v965, 2147483584u);
                    float4 v967 = float4(asfloat(h_ByteAddressBuffer(v931).Load(v966)), 0.0f, 0.0f, 0.0f);
                    float v968 = v967.x;
                    uint v969 = asuint(v968);
                    uint v970 = (v887 << 4u);
                    float v971 = (v953 ? 0.0f : 1.0f);
                    float v976 = (v971 * v861);
                    uint v977 = (v886 << 2u);
                    uint v978 = (v977 + v927);
                    bool v979 = (v978 < v927);
                    uint v980 = (v979 ? v977 : v978);
                    uint v981 = min(v980, 2147483584u);
                    float4 v982 = float4(asfloat(h_ByteAddressBuffer(v931).Load(v981)), 0.0f, 0.0f, 0.0f);
                    float v983 = v982.x;
                    uint v984 = asuint(v983);
                    uint v985 = (v889 << 2u);
                    uint v986 = (v985 + v927);
                    bool v987 = (v986 < v927);
                    uint v988 = (v987 ? v985 : v986);
                    uint v989 = min(v988, 2147483584u);
                    float4 v990 = float4(asfloat(h_ByteAddressBuffer(v931).Load(v989)), 0.0f, 0.0f, 0.0f);
                    float v991 = v990.x;
                    uint v992 = asuint(v991);
                    uint v993 = (v886 << 4u);
                    uint v994 = (16u & v970);
                    uint v995 = (v889 << 4u);
                    uint v996 = (16u & v993);
                    uint v997 = (16u & v995);
                    uint v998 = (8u | v996);
                    uint v999 = (v937 >> v996);
                    uint v1000 = (v998 & 31u);
                    uint v1001 = (v937 >> v1000);
                    uint v1002 = (8u | v994);
                    uint v1003 = (v945 >> v994);
                    uint v1004 = (v999 & 255u);
                    float v1005 = float(v1004);
                    uint v1006 = (v1001 & 255u);
                    float v1007 = float(v1006);
                    uint v1008 = (v1002 & 31u);
                    uint v1009 = (v945 >> v1008);
                    float v1012 = (0.00392156886f * v952);
                    uint v1013 = (v1003 & 255u);
                    float v1014 = float(v1013);
                    float v1017 = (0.00392156886f * v1005);
                    uint v1018 = (v1009 & 255u);
                    float v1019 = float(v1018);
                    float v1020 = (asfloat(0x80000000u) - v1012);
                    float v1021 = mad(v1020, v1007, 1.0f);
                    float v1024 = (0.00392156886f * v904);
                    float v1028 = (v1017 * v952);
                    float v1031 = (0.00392156886f * v1014);
                    float v1035 = (v1021 * v952);
                    float v1036 = (asfloat(0x80000000u) - v1024);
                    float v1037 = mad(v1036, v1019, 1.0f);
                    uint v1038 = (8u | v997);
                    float v1039 = mad(v1031, v904, v1028);
                    float v1042 = (0.00392156886f * v976);
                    float v1045 = (0.00392156886f * v1035);
                    float v1049 = (v1037 * v904);
                    uint v1050 = (v984 & 255u);
                    float v1051 = float(v1050);
                    uint v1052 = (v1038 & 31u);
                    uint v1053 = (v969 >> v1052);
                    uint v1054 = (v969 >> v997);
                    uint v1055 = (v961 & 255u);
                    float v1056 = float(v1055);
                    float v1059 = (0.00392156886f * v1049);
                    float v1064 = (v1045 * v1051);
                    uint v1065 = (v1053 & 255u);
                    float v1066 = float(v1065);
                    uint v1067 = (v984 >> 8u);
                    uint v1068 = (v1067 & 255u);
                    float v1069 = float(v1068);
                    uint v1070 = (v1054 & 255u);
                    float v1071 = float(v1070);
                    float v1072 = mad(v1059, v1056, v1064);
                    float v1073 = (asfloat(0x80000000u) - v1042);
                    float v1074 = mad(v1073, v1066, 1.0f);
                    uint v1075 = (v984 >> 16u);
                    uint v1076 = (v1075 & 255u);
                    float v1077 = float(v1076);
                    uint v1078 = (v961 >> 8u);
                    uint v1079 = (v1078 & 255u);
                    float v1080 = float(v1079);
                    float v1084 = (v1045 * v1069);
                    uint v1085 = (v984 >> 24u);
                    float v1086 = float(v1085);
                    float v1090 = (v1074 * v976);
                    float v1094 = (v1045 * v1077);
                    float v1097 = (0.00392156886f * v1071);
                    float v1098 = mad(v1059, v1080, v1084);
                    uint v1099 = (v961 >> 16u);
                    uint v1100 = (v1099 & 255u);
                    float v1101 = float(v1100);
                    uint v1102 = (v961 >> 24u);
                    float v1103 = float(v1102);
                    float v1106 = (0.00392156886f * v1090);
                    float v1110 = (v1045 * v1086);
                    uint v1112 = (v992 >> 8u);
                    uint v1113 = (v1112 & 255u);
                    float v1114 = float(v1113);
                    float v1115 = mad(v1059, v1101, v1094);
                    float v1120 = (v1059 * v1103);
                    uint v1122 = (v992 >> 24u);
                    float v1123 = float(v1122);
                    uint v1124 = (v992 & 255u);
                    float v1125 = float(v1124);
                    uint v1126 = (v992 >> 16u);
                    uint v1127 = (v1126 & 255u);
                    float v1128 = float(v1127);
                    float v1129 = mad(v1097, v976, v1039);
                    float v1130 = mad(v1106, v1114, v1098);
                    float v1131 = saturate(v1130);
                    float v1136 = (v1106 * v1123);
                    float v1138 = mad(v1106, v1125, v1072);
                    float v1139 = saturate(v1138);
                    float v1140 = mad(v1106, v1128, v1115);
                    float v1141 = saturate(v1140);
                    float v1142 = (v1129 + v852);
                    float v1143 = (v1131 + v851);
                    float v1150 = max(v1120, v1110);
                    float v1158 = max(v1150, v1136);
                    float v1160 = (v1139 + v849);
                    float v1161 = (v1141 + v848);
                    float v1162 = asfloat(v850);
                    float v1169 = max(v1158, v1162);
                    uint v1170 = asuint(v1169);
                    float _t49 = v1161;
                    float _t50 = v1160;
                    uint _t51 = v1170;
                    float _t52 = v1143;
                    float _t53 = v1142;
                    v1173 = _t49;
                    v1174 = _t50;
                    v1175 = _t51;
                    v1176 = _t52;
                    v1177 = _t53;
                    _t48 = 1172u;
                }
                if (_t48 == 1171u)
                {
                    float _t54 = v848;
                    float _t55 = v849;
                    uint _t56 = v850;
                    float _t57 = v851;
                    float _t58 = v852;
                    v1173 = _t54;
                    v1174 = _t55;
                    v1175 = _t56;
                    v1176 = _t57;
                    v1177 = _t58;
                    _t48 = 1172u;
                }
                if (_t48 == 1172u)
                {
                    uint v1178 = (v847 + 1u);
                    bool v1179 = (v847 == 2u);
                    if (v1179) {
                        break;
                    } else {
                        uint _t59 = v1178;
                        float _t60 = v1173;
                        float _t61 = v1174;
                        uint _t62 = v1175;
                        float _t63 = v1176;
                        float _t64 = v1177;
                        v847 = _t59;
                        v848 = _t60;
                        v849 = _t61;
                        v850 = _t62;
                        v851 = _t63;
                        v852 = _t64;
                        continue;
                    }
                }
            }
            uint v1181 = (v836 << 5u);
            float v1182 = (1.0f - v1177);
            float v1183 = saturate(v1182);
            uint v1184 = (v1181 >> 5u);
            uint v1185 = min(v1184, TITLE_LIMIT);
            float4 v1188 = h_Texture2DArray_float4(v1185).Sample(s0, float3(v13, v14, 0.0f));
            float v1189 = v1188.x;
            float v1190 = v1188.y;
            float4 v1191 = h_Texture2DArray_float4(v1185).Sample(s0, float3(v13, v14, 1.0f));
            float v1192 = v1191.x;
            float v1193 = v1191.y;
            float4 v1194 = h_Texture2DArray_float4(v1185).Sample(s0, float3(v13, v14, 2.0f));
            float v1195 = v1194.x;
            float v1196 = v1194.y;
            uint v1197 = (v368 >> 5u);
            uint v1198 = min(v1197, TITLE_LIMIT);
            float4 v1201 = h_Texture2D_float4(v1198).Sample(s0, float2(v13, v14));
            float v1202 = v1201.x;
            float v1204 = v1201.y;
            float v1206 = v1201.z;
            float v1208 = (-0.5f + v353);
            float v1209 = (-0.5f + v354);
            float v1210 = mad(v1183, v1208, 0.5f);
            float v1211 = mad(v1183, v1209, 0.5f);
            float v1218 = WaveReadLaneFirst(asfloat(h_t252_4));
            uint v1219 = asuint(v1218);
            uint v1220 = (v1219 >> 31u);
            bool v1221 = (v1220 != 0u);
            uint v1222 = (v1221 ? HEAP_VIEW_SLOT : v1219);
            uint v1223 = (v1219 << 4u);
            uint v1224 = (v1221 ? v1223 : 0u);
            uint v1225 = min(v1222, NULL_SLOT);
            uint v1228 = (v1224 + 32u);
            uint v1229 = min(v1228, 2147483584u);
            float4 v1230 = asfloat(h_ByteAddressBuffer(v1225).Load4(v1229));
            float v1231 = v1230.y;
            float v1232 = WaveReadLaneFirst(v1231);
            uint v1233 = (v1224 + 112u);
            uint v1234 = min(v1233, 2147483584u);
            float4 v1235 = asfloat(h_ByteAddressBuffer(v1225).Load4(v1234));
            float v1236 = v1235.w;
            float v1237 = WaveReadLaneFirst(v1236);
            float v1238 = (-0.5f + v1189);
            float v1239 = (-0.5f + v1192);
            float v1240 = (-0.5f + v1193);
            float v1241 = (-0.5f + v1190);
            float v1242 = (-0.5f + v1195);
            float v1243 = (-0.5f + v1196);
            float v1244 = mad(v1239, v1176, v1210);
            float v1245 = mad(v1240, v1176, v1211);
            float v1246 = mad(v1238, v1174, v1210);
            float v1247 = mad(v1241, v1174, v1211);
            float v1248 = mad(v1242, v1173, v1210);
            float v1249 = mad(v1243, v1173, v1211);
            float v1254 = (v1244 * v1245);
            float v1255 = mad(v1238, v1174, 0.5f);
            float v1256 = mad(v1241, v1174, 0.5f);
            float v1261 = (v1246 * v1247);
            float v1266 = (v1248 * v1249);
            float v1267 = log2(v1254);
            float v1268 = mad(v1239, v1176, v1255);
            float v1269 = mad(v1240, v1176, v1256);
            float v1270 = log2(v1261);
            float v1271 = mad(v1242, v1173, v1268);
            float v1272 = mad(v1243, v1173, v1269);
            float v1273 = log2(v1266);
            float v1274 = (4.19999981f * v1267);
            bool v1275 = (v1267 == 0.0f);
            float v1276 = (v1275 ? 0.0f : v1274);
            float v1277 = mad(v1271, 2.0f, -1.0f);
            float v1278 = mad(v1183, v1208, v1271);
            float v1279 = mad(v1272, 2.0f, -1.0f);
            float v1280 = mad(v1183, v1209, v1272);
            float v1281 = exp2(v1276);
            float v1282 = (4.19999981f * v1270);
            bool v1283 = (v1270 == 0.0f);
            float v1284 = (v1283 ? 0.0f : v1282);
            float v1285 = mad(v1278, 2.0f, -1.0f);
            float v1286 = abs(v1279);
            float v1287 = abs(v1277);
            float v1288 = (v1286 + v1287);
            float v1289 = (4.19999981f * v1273);
            bool v1290 = (v1273 == 0.0f);
            float v1291 = (v1290 ? 0.0f : v1289);
            float v1292 = mad(v1280, 2.0f, -1.0f);
            float v1293 = exp2(v1284);
            float v1300 = max(v1202, v1204);
            float v1308 = max(v1300, v1206);
            float v1312 = (v233 * v1285);
            float v1313 = (asfloat(0x80000000u) - v1292);
            float v1314 = mad(v1313, v1292, 1.0f);
            float v1315 = log2(v1288);
            float v1316 = (40.0f * v1281);
            bool v1317 = (v1281 == 0.0f);
            float v1318 = (v1317 ? 0.0f : v1316);
            float v1319 = saturate(v1318);
            float v1320 = (v440 ? v1312 : v1285);
            float v1321 = (asfloat(0x80000000u) - v1285);
            float v1322 = mad(v1321, v1285, v1314);
            float v1323 = exp2(v1291);
            float v1324 = (40.0f * v1293);
            bool v1325 = (v1293 == 0.0f);
            float v1326 = (v1325 ? 0.0f : v1324);
            float v1327 = saturate(v1326);
            float v1328 = (v1319 + v1319);
            float v1329 = max(9.99999975e-05f, v1322);
            float v1330 = (v1237 * v1315);
            bool v1331 = (v1237 == 0.0f);
            bool v1332 = (v1315 == 0.0f);
            bool v1333 = (v1331 || v1332);
            float v1334 = (v1333 ? 0.0f : v1330);
            float v1335 = (v1327 + v1327);
            float v1336 = (asfloat(0x80000000u) - v1204);
            float v1337 = mad(v1328, v1336, v1204);
            float v1338 = asfloat(v1175);
            float v1343 = (v1308 * v1338);
            float v1344 = sqrt(v1329);
            float v1345 = (40.0f * v1323);
            bool v1346 = (v1323 == 0.0f);
            float v1347 = (v1346 ? 0.0f : v1345);
            float v1348 = saturate(v1347);
            float v1349 = (asfloat(0x80000000u) - v1202);
            float v1350 = mad(v1335, v1349, v1202);
            float v1355 = (v1337 * v1176);
            float v1359 = (v233 * v1292);
            float v1360 = exp2(v1334);
            float v1361 = saturate(v1360);
            float v1362 = (v1348 + v1348);
            float v1363 = mad(v1350, v1174, v1355);
            float v1364 = (v440 ? v1359 : v1292);
            float v1365 = (v1344 * v420);
            bool v1366 = (v1344 == 0.0f);
            bool v1367 = (v1366 || v448);
            float v1368 = (v1367 ? 0.0f : v1365);
            float v1369 = (asfloat(0x80000000u) - v1206);
            float v1370 = mad(v1362, v1369, v1206);
            float v1371 = (v1344 * v416);
            bool v1372 = (v1366 || v435);
            float v1373 = (v1372 ? 0.0f : v1371);
            float v1374 = (v1344 * v428);
            bool v1375 = (v1366 || v452);
            float v1376 = (v1375 ? 0.0f : v1374);
            float v1377 = (asfloat(0x80000000u) - v1232);
            float v1378 = mad(v1377, v1361, 1.0f);
            float v1379 = mad(v1370, v1173, v1363);
            uint _t65 = v844;
            float _t66 = v1378;
            float _t67 = v1373;
            float _t68 = v1364;
            float _t69 = v1368;
            float _t70 = v1183;
            float _t71 = v1320;
            float _t72 = v1376;
            float _t73 = v1279;
            float _t74 = v1277;
            float _t75 = v1343;
            float _t76 = v1379;
            v1382 = _t65;
            v1383 = _t66;
            v1384 = _t67;
            v1385 = _t68;
            v1386 = _t69;
            v1387 = _t70;
            v1388 = _t71;
            v1389 = _t72;
            v1390 = _t73;
            v1391 = _t74;
            v1392 = _t75;
            v1393 = _t76;
        }
        float v1394 = mad(v1388, v515, v1384);
        float v1395 = mad(v1388, v519, v1386);
        float v1396 = mad(v1388, v523, v1389);
        float v1397 = (v1383 * v819);
        bool v1398 = (v1383 == 0.0f);
        bool v1399 = (v819 == 0.0f);
        bool v1400 = (v1398 || v1399);
        float v1401 = (v1400 ? 0.0f : v1397);
        float v1402 = (v1383 * v820);
        bool v1403 = (v820 == 0.0f);
        bool v1404 = (v1398 || v1403);
        float v1405 = (v1404 ? 0.0f : v1402);
        float v1406 = mad(v1385, v635, v1394);
        float v1407 = mad(v1385, v639, v1395);
        float v1408 = mad(v1385, v631, v1396);
        float v1409 = (v1383 * v821);
        bool v1410 = (v821 == 0.0f);
        bool v1411 = (v1398 || v1410);
        float v1412 = (v1411 ? 0.0f : v1409);
        float v1413 = (v1406 * v1406);
        float v1414 = mad(v1407, v1407, v1413);
        float v1415 = mad(v1408, v1408, v1414);
        float v1416 = rsqrt(v1415);
        float v1417 = (v1407 * v1416);
        bool v1418 = (v1407 == 0.0f);
        bool v1419 = (v1416 == 0.0f);
        bool v1420 = (v1418 || v1419);
        float v1421 = (v1420 ? 0.0f : v1417);
        float v1422 = (v1406 * v1416);
        bool v1423 = (v1406 == 0.0f);
        bool v1424 = (v1423 || v1419);
        float v1425 = (v1424 ? 0.0f : v1422);
        float v1426 = (v1408 * v1416);
        bool v1427 = (v1408 == 0.0f);
        bool v1428 = (v1427 || v1419);
        float v1429 = (v1428 ? 0.0f : v1426);
        uint _t77 = v1382;
        float _t78 = v1412;
        float _t79 = v1429;
        float _t80 = v1421;
        float _t81 = v1425;
        float _t82 = v1405;
        float _t83 = v1401;
        float _t84 = v1387;
        float _t85 = v1390;
        float _t86 = v1391;
        uint _t87 = v234;
        float _t88 = v1392;
        float _t89 = v1393;
        v1432 = _t77;
        v1433 = _t78;
        v1434 = _t79;
        v1435 = _t80;
        v1436 = _t81;
        v1437 = _t82;
        v1438 = _t83;
        v1439 = _t84;
        v1440 = _t85;
        v1441 = _t86;
        v1442 = _t87;
        v1443 = _t88;
        v1444 = _t89;
    }
    v1445 = (v256 * 416u);
    uint v1446 = (v1445 + 388u);
    uint v1447 = (v1445 + 412u);
    float v1448 = (v1443 + v1443);
    v1450 = (-1.0f + v400);
    float v1457 = WaveReadLaneFirst(asfloat(h_t252_3));
    uint v1458 = asuint(v1457);
    uint v1459 = (v1458 >> 31u);
    bool v1460 = (v1459 != 0u);
    uint v1461 = (v1460 ? HEAP_VIEW_SLOT : v1458);
    uint v1462 = (v1458 << 4u);
    v1463 = min(v1461, NULL_SLOT);
    float v1471 = WaveReadLaneFirst(asfloat(h_t253_16));
    uint v1472 = asuint(v1471);
    v1473 = (v1460 ? v1462 : v1472);
    uint v1474 = (v1446 + v1473);
    bool v1475 = (v1474 < v1473);
    uint v1476 = (v1475 ? v1446 : v1474);
    uint v1477 = min(v1476, 2147483584u);
    float4 v1478 = float4(asfloat(h_ByteAddressBuffer(v1463).Load(v1477)), 0.0f, 0.0f, 0.0f);
    float v1479 = v1478.x;
    float v1480 = WaveReadLaneFirst(v1479);
    v1481 = asuint(v1480);
    float v1488 = WaveReadLaneFirst(asfloat(h_t252_4));
    uint v1489 = asuint(v1488);
    uint v1490 = (v1489 >> 31u);
    bool v1491 = (v1490 != 0u);
    uint v1492 = (v1491 ? HEAP_VIEW_SLOT : v1489);
    uint v1493 = (v1489 << 4u);
    v1494 = (v1491 ? v1493 : 0u);
    v1495 = min(v1492, NULL_SLOT);
    uint v1498 = (v1494 + 96u);
    uint v1499 = min(v1498, 2147483584u);
    float4 v1500 = asfloat(h_ByteAddressBuffer(v1495).Load4(v1499));
    float v1501 = v1500.x;
    float v1502 = WaveReadLaneFirst(v1501);
    float v1503 = v1500.y;
    v1504 = WaveReadLaneFirst(v1503);
    float v1505 = v1500.z;
    v1506 = WaveReadLaneFirst(v1505);
    float v1507 = v1500.w;
    v1508 = WaveReadLaneFirst(v1507);
    uint v1509 = (v1447 + v1473);
    bool v1510 = (v1509 < v1473);
    uint v1511 = (v1510 ? v1447 : v1509);
    uint v1512 = min(v1511, 2147483584u);
    float4 v1513 = float4(asfloat(h_ByteAddressBuffer(v1463).Load(v1512)), 0.0f, 0.0f, 0.0f);
    float v1514 = v1513.x;
    float v1515 = WaveReadLaneFirst(v1514);
    uint v1516 = (v6 + 384u);
    uint v1517 = (v1516 >> 5u);
    uint v1518 = (v1517 << 2u);
    uint v1519 = v1518;
    float4 v1520 = float4(asfloat(sr252.Load(v1519)), 0.0f, 0.0f, 0.0f);
    float v1521 = v1520.x;
    float v1522 = WaveReadLaneFirst(v1521);
    uint v1523 = asuint(v1522);
    uint v1524 = (v1523 >> 31u);
    bool v1525 = (v1524 != 0u);
    uint v1526 = (v1525 ? HEAP_VIEW_SLOT : v1523);
    uint v1527 = (v1523 << 4u);
    uint v1528 = (v1525 ? v1527 : 0u);
    uint v1529 = min(v1526, NULL_SLOT);
    uint v1532 = min(v1528, 2147483584u);
    float4 v1533 = asfloat(h_ByteAddressBuffer(v1529).Load4(v1532));
    float v1534 = v1533.x;
    float v1535 = WaveReadLaneFirst(v1534);
    v1536 = asuint(v1535);
    float v1539 = (0.699999988f * v1480);
    float v1541 = mad(v1502, v1450, 1.0f);
    bool v1542 = (v1536 == 0u);
    float v1549 = max(v1448, v1539);
    v1554 = (v1541 * v399);
    float v1555 = mad(0.800000012f, v1444, v1549);
    float v1560 = (v1515 * v1555);
    float v1561 = max(v1560, -1.0f);
    v1562 = min(v1561, 1.0f);
    if (v1542)
    {
        uint _t90 = v1481;
        uint _t91 = v1432;
        uint _t92 = v474;
        uint _t93 = 0u;
        uint _t94 = 0u;
        uint _t95 = 0u;
        uint _t96 = 0u;
        uint _t97 = 0u;
        uint _t98 = 0u;
        float _t99 = 0.0f;
        float _t100 = 0.0f;
        float _t101 = 0.0f;
        float _t102 = 0.0f;
        float _t103 = 0.0f;
        float _t104 = 0.0f;
        float _t105 = 0.0f;
        float _t106 = 0.0f;
        float _t107 = 0.0f;
        float _t108 = 0.0f;
        float _t109 = 0.0f;
        float _t110 = 0.0f;
        float _t111 = 0.0f;
        float _t112 = 0.0f;
        float _t113 = 0.0f;
        float _t114 = 0.0f;
        float _t115 = 0.0f;
        v2509 = _t90;
        v2510 = _t91;
        v2511 = _t92;
        v2512 = _t93;
        v2513 = _t94;
        v2514 = _t95;
        v2515 = _t96;
        v2516 = _t97;
        v2517 = _t98;
        v2518 = _t99;
        v2519 = _t100;
        v2520 = _t101;
        v2521 = _t102;
        v2522 = _t103;
        v2523 = _t104;
        v2524 = _t105;
        v2525 = _t106;
        v2526 = _t107;
        v2527 = _t108;
        v2528 = _t109;
        v2529 = _t110;
        v2530 = _t111;
        v2531 = _t112;
        v2532 = _t113;
        v2533 = _t114;
        v2534 = _t115;
    }
    else
    {
        uint _t116 = 0u;
        uint _t117 = v1481;
        uint _t118 = v1432;
        uint _t119 = v474;
        uint _t120 = 0u;
        uint _t121 = 0u;
        uint _t122 = 0u;
        uint _t123 = 0u;
        uint _t124 = 0u;
        uint _t125 = 0u;
        uint _t126 = 0u;
        float _t127 = 0.0f;
        float _t128 = 0.0f;
        float _t129 = 0.0f;
        float _t130 = 0.0f;
        float _t131 = 0.0f;
        float _t132 = 0.0f;
        float _t133 = 0.0f;
        float _t134 = 0.0f;
        float _t135 = 0.0f;
        float _t136 = 0.0f;
        float _t137 = 0.0f;
        float _t138 = 0.0f;
        float _t139 = 0.0f;
        float _t140 = 0.0f;
        float _t141 = 0.0f;
        float _t142 = 0.0f;
        float _t143 = 0.0f;
        v1565 = _t116;
        v1566 = _t117;
        v1567 = _t118;
        v1568 = _t119;
        v1569 = _t120;
        v1570 = _t121;
        v1571 = _t122;
        v1572 = _t123;
        v1573 = _t124;
        v1574 = _t125;
        v1575 = _t126;
        v1576 = _t127;
        v1577 = _t128;
        v1578 = _t129;
        v1579 = _t130;
        v1580 = _t131;
        v1581 = _t132;
        v1582 = _t133;
        v1583 = _t134;
        v1584 = _t135;
        v1585 = _t136;
        v1586 = _t137;
        v1587 = _t138;
        v1588 = _t139;
        v1589 = _t140;
        v1590 = _t141;
        v1591 = _t142;
        v1592 = _t143;
        uint _t144 = 0u;
        for (;;)
        {
            v1593 = (v1573 << 7u);
            uint v1594 = (v1593 | 28u);
            float v1601 = WaveReadLaneFirst(asfloat(h_t252_11));
            uint v1602 = asuint(v1601);
            uint v1603 = (v1602 >> 31u);
            bool v1604 = (v1603 != 0u);
            uint v1605 = (v1604 ? HEAP_VIEW_SLOT : v1602);
            uint v1606 = (v1602 << 4u);
            v1607 = min(v1605, NULL_SLOT);
            float v1615 = WaveReadLaneFirst(asfloat(h_t253_20));
            uint v1616 = asuint(v1615);
            v1617 = (v1604 ? v1606 : v1616);
            uint v1618 = (v1594 + v1617);
            bool v1619 = (v1618 < v1617);
            uint v1620 = (v1619 ? v1594 : v1618);
            uint v1621 = min(v1620, 2147483584u);
            float2 _cl3 = asfloat(h_ByteAddressBuffer(v1607).Load2(v1621));
            float v1623 = _cl3.x;
            v1624 = asuint(v1623);
            float v1631 = _cl3.y;
            v1632 = asuint(v1631);
            uint v1633 = (v1593 | 12u);
            uint v1634 = (v1633 + v1617);
            bool v1635 = (v1634 < v1617);
            uint v1636 = (v1635 ? v1633 : v1634);
            uint v1637 = min(v1636, 2147483584u);
            float4 v1638 = float4(asfloat(h_ByteAddressBuffer(v1607).Load(v1637)), 0.0f, 0.0f, 0.0f);
            float v1639 = v1638.x;
            v1640 = asuint(v1639);
            bool v1641 = (v1632 == 0u);
            bool v1642 = (v1640 == 0u);
            bool v1643 = (v1624 == 0u);
            bool v1644 = (v1642 || v1641);
            bool v1645 = (v1643 || v1644);
            if (v1645) {
                _t144 = 2473u;
            } else {
                _t144 = 1646u;
            }
            if (_t144 == 1646u)
            {
                uint v1647 = (v1593 + 120u);
                uint v1648 = (v1632 << 5u);
                uint v1649 = (v1593 + 44u);
                float v1656 = WaveReadLaneFirst(asfloat(h_t252_1));
                uint v1657 = asuint(v1656);
                uint v1658 = (v1657 >> 31u);
                bool v1659 = (v1658 != 0u);
                uint v1660 = (v1659 ? HEAP_VIEW_SLOT : v1657);
                uint v1661 = (v1657 << 4u);
                uint v1662 = min(v1660, NULL_SLOT);
                float v1670 = WaveReadLaneFirst(asfloat(h_t253_14));
                uint v1671 = asuint(v1670);
                uint v1672 = (v1659 ? v1661 : v1671);
                uint v1676 = (v1672 + 1520u);
                float4 v1677 = float4(asfloat(h_ByteAddressBuffer(v1662).Load(v1676)), 0.0f, 0.0f, 0.0f);
                float v1678 = v1677.x;
                float v1679 = WaveReadLaneFirst(v1678);
                uint v1680 = asuint(v1679);
                uint v1681 = (v1647 + v1617);
                bool v1682 = (v1681 < v1617);
                uint v1683 = (v1682 ? v1647 : v1681);
                uint v1684 = min(v1683, 2147483584u);
                float2 _cl8 = asfloat(h_ByteAddressBuffer(v1607).Load2(v1684));
                float v1686 = _cl8.x;
                v1687 = asuint(v1686);
                float v1694 = _cl8.y;
                v1695 = asuint(v1694);
                uint v1696 = (v1649 + v1617);
                bool v1697 = (v1696 < v1617);
                uint v1698 = (v1697 ? v1649 : v1696);
                uint v1699 = min(v1698, 2147483584u);
                float4 _cl4 = asfloat(h_ByteAddressBuffer(v1607).Load4(v1699));
                float v1701 = _cl4.x;
                float v1708 = _cl4.y;
                v1715 = _cl4.z;
                v1722 = _cl4.w;
                uint v1723 = (v1593 + 60u);
                uint v1724 = (v1723 + v1617);
                bool v1725 = (v1724 < v1617);
                uint v1726 = (v1725 ? v1723 : v1724);
                uint v1727 = min(v1726, 2147483584u);
                float4 _cl5 = asfloat(h_ByteAddressBuffer(v1607).Load4(v1727));
                v1729 = _cl5.x;
                v1736 = _cl5.y;
                v1743 = _cl5.z;
                v1750 = _cl5.w;
                uint v1751 = (v1687 >> 1u);
                float v1754 = (3.46409988f * v1701);
                uint v1755 = (1u & v1751);
                v1756 = (v1755 == 1u);
                uint v1757 = (v1687 & 1u);
                uint v1758 = (v1756 ? v22 : v18);
                uint v1759 = (v1756 ? v20 : v16);
                v1760 = (v1757 == 0u);
                v1761 = (v1756 ? v21 : v17);
                float v1766 = (v1761 * v1754);
                uint v1767 = (v1648 >> 5u);
                uint v1768 = min(v1767, TITLE_LIMIT);
                v1773 = (v1756 ? v19 : v15);
                float4 v1774 = h_Texture2D_float4(v1768).SampleLevel(s2, float2(v1773, v1761), 0.0f);
                v1775 = v1774.x;
                v1776 = v1774.y;
                uint v1777 = (v1687 >> 2u);
                uint v1778 = (1u & v1777);
                float v1781 = (-0.577350259f * v1766);
                float v1783 = (1.15470052f * v1766);
                bool v1784 = (v1778 == 1u);
                float v1785 = mad(v1773, v1754, v1781);
                float v1786 = frac(v1783);
                bool v1787 = (v1786 >= 1.0f);
                float v1788 = (v1787 ? 0.99999994f : v1786);
                uint v1789 = (v1687 >> 3u);
                uint v1790 = (1u & v1789);
                float v1791 = frac(v1785);
                bool v1792 = (v1791 >= 1.0f);
                float v1793 = (v1792 ? 0.99999994f : v1791);
                bool v1794 = (v1790 == 1u);
                uint v1795 = (v1680 + 5u);
                float v1796 = (1.0f - v1793);
                uint v1797 = (v1795 & 63u);
                float v1798 = float(v1797);
                float v1799 = (v1796 - v1788);
                float v1800 = mad(5.58823776f, v1798, v2);
                bool v1801 = (asfloat(0x80000000u) < v1799);
                float v1804 = (0.00583714992f * v1800);
                float v1805 = (v1801 ? 0.0f : 1.0f);
                float v1806 = mad(v1805, -2.0f, 1.0f);
                float v1811 = (v1799 * v1806);
                float v1812 = mad(v1806, v1788, v1805);
                float v1813 = mad(v1806, v1793, v1805);
                uint v1814 = uint(int(v1805));
                float v1815 = log2(v1811);
                float v1816 = log2(v1812);
                float v1817 = (v1708 * v1815);
                bool v1818 = (v1708 == 0.0f);
                bool v1819 = (v1815 == 0.0f);
                bool v1820 = (v1818 || v1819);
                float v1821 = (v1820 ? 0.0f : v1817);
                float v1822 = log2(v1813);
                float v1823 = (v1708 * v1816);
                bool v1824 = (v1816 == 0.0f);
                bool v1825 = (v1818 || v1824);
                float v1826 = (v1825 ? 0.0f : v1823);
                float v1827 = exp2(v1821);
                float v1828 = (v1708 * v1822);
                bool v1829 = (v1822 == 0.0f);
                bool v1830 = (v1818 || v1829);
                float v1831 = (v1830 ? 0.0f : v1828);
                float v1832 = exp2(v1826);
                float v1833 = exp2(v1831);
                float v1834 = (v1827 * v1811);
                bool v1835 = (v1827 == 0.0f);
                bool v1836 = (v1811 == 0.0f);
                bool v1837 = (v1835 || v1836);
                float v1838 = (v1837 ? 0.0f : v1834);
                uint v1839 = asuint(v1838);
                float v1840 = mad(5.58823776f, v1798, v1);
                float v1841 = mad(v1832, v1812, v1838);
                float v1842 = mad(0.0671105608f, v1840, v1804);
                float v1843 = mad(v1833, v1813, v1841);
                uint v1844 = asuint(v1843);
                float v1845 = frac(v1842);
                bool v1846 = (v1845 >= 1.0f);
                float v1847 = (v1846 ? 0.99999994f : v1845);
                float v1848 = (1.0f / v1843);
                float v1851 = (52.9829178f * v1847);
                float v1852 = frac(v1851);
                bool v1853 = (v1852 >= 1.0f);
                float v1854 = (v1853 ? 0.99999994f : v1852);
                uint v1855 = (v1640 << 5u);
                float v1856 = (v1841 * v1848);
                bool v1857 = (v1841 == 0.0f);
                bool v1858 = (v1848 == 0.0f);
                bool v1859 = (v1857 || v1858);
                float v1860 = (v1859 ? 0.0f : v1856);
                bool v1861 = (v1854 > v1860);
                uint v1862 = (1u - v1814);
                uint v1863 = (v1861 ? v1862 : v1844);
                uint v1864 = (v1861 ? v1814 : v1839);
                uint v1865 = (v1861 ? v1862 : v1814);
                bool v1866 = (!(v1854 > v1860));
                float v1867 = asfloat(v1863);
                float v1868 = (1.0f / v1867);
                uint v1869 = asuint(v1868);
                uint v1870 = (v1866 ? v1869 : v1863);
                float v1871 = asfloat(v1864);
                float v1872 = asfloat(v1870);
                float v1877 = (v1871 * v1872);
                uint v1878 = asuint(v1877);
                uint v1879 = (v1866 ? v1878 : v1864);
                uint v1880 = (1u - v1865);
                float v1881 = asfloat(v1879);
                bool v1882 = (v1854 > v1881);
                bool v1883 = (v1882 && v1866);
                uint v1884 = (v1883 ? v1880 : v1865);
                uint v1885 = (v1866 ? v1884 : v1864);
                float v1886 = floor(v1785);
                float v1887 = floor(v1783);
                float v1888 = (1.0f / v1754);
                uint v1889 = uint(int(v1886));
                uint v1890 = uint(int(v1887));
                uint v1891 = (v1889 + v1865);
                uint v1892 = (v1890 + v1885);
                uint v1893 = QuadReadLaneAt(v1758, 2u);
                uint v1894 = QuadReadLaneAt(v1759, 2u);
                float v1895 = float(int(v1891));
                float v1896 = float(int(v1892));
                uint v1897 = QuadReadLaneAt(v1759, 0u);
                uint v1898 = QuadReadLaneAt(v1758, 1u);
                uint v1899 = QuadReadLaneAt(v1758, 0u);
                float v1900 = mad(0.5f, v1896, v1895);
                float v1903 = (0.866025388f * v1896);
                float v1905 = (78.2330017f * v1896);
                float v1906 = (v1900 * v1888);
                bool v1907 = (v1900 == 0.0f);
                bool v1908 = (v1888 == 0.0f);
                bool v1909 = (v1907 || v1908);
                float v1910 = (v1909 ? 0.0f : v1906);
                float v1911 = (v1903 * v1888);
                bool v1912 = (v1903 == 0.0f);
                bool v1913 = (v1912 || v1908);
                float v1914 = (v1913 ? 0.0f : v1911);
                float v1915 = mad(12.9898005f, v1895, v1905);
                float v1916 = (asfloat(0x80000000u) - v1900);
                float v1917 = mad(v1888, v1916, v1773);
                float v1918 = (asfloat(0x80000000u) - v1903);
                float v1919 = mad(v1888, v1918, v1761);
                uint v1920 = (v1855 >> 5u);
                uint v1921 = min(v1920, TITLE_LIMIT);
                float4 v1924 = h_Texture2D_float4(v1921).Sample(s2, float2(v1910, v1914));
                float v1925 = v1924.x;
                float v1926 = v1924.y;
                float v1929 = (0.159154937f * v1915);
                uint v1930 = (v1593 + 88u);
                float v1931 = trunc(v1929);
                float v1932 = (asfloat(0x80000000u) - v1931);
                float v1933 = mad(v1915, 0.159154937f, v1932);
                float v1934 = round(v1933);
                float v1935 = (v1933 - v1934);
                bool v1936 = (v1933 == 0.0f);
                float v1937 = (v1936 ? v1933 : v1935);
                float v1938 = (v1937 * 6.28318548f);
                float v1939 = sin(v1938);
                float v1940 = abs(v1937);
                bool v1941 = (v1940 == 0.5f);
                float v1942 = (v1941 ? 0.0f : v1939);
                uint v1943 = (v1930 + v1617);
                bool v1944 = (v1943 < v1617);
                uint v1945 = (v1944 ? v1930 : v1943);
                uint v1946 = min(v1945, 2147483584u);
                float2 _cl6 = asfloat(h_ByteAddressBuffer(v1607).Load2(v1946));
                float v1948 = _cl6.x;
                v1949 = asuint(v1948);
                float v1956 = _cl6.y;
                uint v1957 = (v1624 << 5u);
                uint v1958 = (v1957 >> 5u);
                uint v1959 = min(v1958, TITLE_LIMIT);
                float v1964 = (43758.5469f * v1942);
                float v1965 = mad(v1925, 2.0f, -1.0f);
                float v1966 = mad(v1926, 2.0f, -1.0f);
                float v1967 = (v1965 * v1965);
                float v1968 = mad(v1966, v1966, v1967);
                float v1969 = rsqrt(v1968);
                uint v1970 = QuadReadLaneAt(v1759, 1u);
                float v1971 = (asfloat(0x80000000u) - v1965);
                float v1972 = (v1969 * v1971);
                bool v1973 = (v1969 == 0.0f);
                bool v1974 = (v1971 == 0.0f);
                bool v1975 = (v1973 || v1974);
                v1976 = (v1975 ? 0.0f : v1972);
                float v1977 = frac(v1964);
                bool v1978 = (v1977 >= 1.0f);
                float v1979 = (v1978 ? 0.99999994f : v1977);
                float v1980 = (v1966 * v1969);
                bool v1981 = (v1966 == 0.0f);
                bool v1982 = (v1981 || v1973);
                v1983 = (v1982 ? 0.0f : v1980);
                float v1984 = (v1976 * v1919);
                bool v1985 = (v1976 == 0.0f);
                bool v1986 = (v1919 == 0.0f);
                bool v1987 = (v1985 || v1986);
                float v1988 = (v1987 ? 0.0f : v1984);
                float v1989 = (v1976 * v1917);
                bool v1990 = (v1917 == 0.0f);
                bool v1991 = (v1985 || v1990);
                float v1992 = (v1991 ? 0.0f : v1989);
                float v1993 = mad(v1900, v1888, v1979);
                float v1994 = mad(v1903, v1888, v1979);
                bool v1995 = (0.0f > v1976);
                float v1996 = (asfloat(0x80000000u) - v1988);
                float v1997 = mad(v1983, v1917, v1996);
                float v1998 = mad(v1983, v1919, v1992);
                float v1999 = asfloat(v1893);
                float v2000 = asfloat(v1899);
                float v2001 = (v1999 - v2000);
                float v2002 = asfloat(v1970);
                float v2003 = asfloat(v1897);
                float v2004 = (v2002 - v2003);
                float v2005 = mad(v1956, v1997, v1993);
                float v2006 = mad(v1956, v1998, v1994);
                float v2007 = asfloat(v1894);
                float v2008 = (v2007 - v2003);
                float v2009 = asfloat(v1898);
                float v2010 = (v2009 - v2000);
                float v2011 = (1.0f - v2005);
                float v2012 = (1.0f - v2006);
                v2017 = (v1956 * v2004);
                v2021 = (v1956 * v2001);
                v2025 = (v1956 * v2008);
                v2029 = (v1956 * v2010);
                bool v2030 = (v1995 && v1794);
                bool v2031 = (v1995 && v1784);
                uint v2032 = (v1593 + 100u);
                v2033 = (v2031 ? v2011 : v2005);
                v2034 = (v2030 ? v2012 : v2006);
                float4 v2035 = h_Texture2D_float4(v1959).SampleGrad(s0, float2(v2033, v2034), float2(v2017, v2029), float2(v2025, v2021));
                v2036 = v2035.x;
                v2037 = v2035.z;
                uint v2038 = (v2032 + v1617);
                bool v2039 = (v2038 < v1617);
                uint v2040 = (v2039 ? v2032 : v2038);
                uint v2041 = min(v2040, 2147483584u);
                float2 _cl7 = asfloat(h_ByteAddressBuffer(v1607).Load2(v2041));
                float v2043 = _cl7.x;
                v2044 = asuint(v2043);
                v2051 = _cl7.y;
                v2052 = asuint(v2051);
                bool v2053 = (v2044 == 0u);
                if (v2053) {
                    _t144 = 2077u;
                } else {
                    _t144 = 2054u;
                }
            }
            if (_t144 == 2054u)
            {
                uint v2055 = (v1593 + 108u);
                uint v2056 = (v2055 + v1617);
                bool v2057 = (v2056 < v1617);
                uint v2058 = (v2057 ? v2055 : v2056);
                uint v2059 = min(v2058, 2147483584u);
                float4 v2060 = float4(asfloat(h_ByteAddressBuffer(v1607).Load(v2059)), 0.0f, 0.0f, 0.0f);
                float v2061 = v2060.x;
                uint v2062 = (v2044 << 5u);
                float v2067 = (v2061 * v1773);
                float v2070 = (v2061 * v1761);
                uint v2071 = (v2062 >> 5u);
                uint v2072 = min(v2071, TITLE_LIMIT);
                float4 v2075 = h_Texture2D_float4(v2072).Sample(s0, float2(v2067, v2070));
                float v2076 = v2075.y;
                v2079 = v2076;
                _t144 = 2078u;
            }
            if (_t144 == 2077u)
            {
                v2079 = 0.0f;
                _t144 = 2078u;
            }
            if (_t144 == 2078u)
            {
                if (v1760) {
                    _t144 = 2222u;
                } else {
                    _t144 = 2080u;
                }
            }
            if (_t144 == 2080u)
            {
                uint v2081 = (v1593 + 96u);
                float v2082 = (v1976 * v1976);
                float v2083 = mad(v1983, v1983, v2082);
                float v2084 = rsqrt(v2083);
                uint v2085 = (v2081 + v1617);
                bool v2086 = (v2085 < v1617);
                uint v2087 = (v2086 ? v2081 : v2085);
                uint v2088 = min(v2087, 2147483584u);
                float4 v2089 = float4(asfloat(h_ByteAddressBuffer(v1607).Load(v2088)), 0.0f, 0.0f, 0.0f);
                float v2090 = v2089.x;
                uint v2091 = asuint(v2090);
                float v2092 = (asfloat(0x80000000u) - v1976);
                float v2093 = (v2084 * v2092);
                bool v2094 = (v2084 == 0.0f);
                bool v2095 = (v2092 == 0.0f);
                bool v2096 = (v2094 || v2095);
                float v2097 = (v2096 ? 0.0f : v2093);
                float v2098 = (asfloat(0x80000000u) - v1983);
                float v2099 = (v2084 * v2098);
                bool v2100 = (v2098 == 0.0f);
                bool v2101 = (v2094 || v2100);
                float v2102 = (v2101 ? 0.0f : v2099);
                uint v2103 = (v2091 << 5u);
                uint v2104 = (v2103 >> 5u);
                uint v2105 = min(v2104, TITLE_LIMIT);
                float4 v2108 = h_Texture2D_float4(v2105).SampleGrad(s0, float2(v2033, v2034), float2(v2017, v2029), float2(v2025, v2021));
                float v2109 = v2108.x;
                float v2110 = v2108.y;
                float v2111 = v2108.z;
                float v2112 = v2108.w;
                float v2113 = mad(v2109, 2.0f, -1.0f);
                float v2114 = mad(v2110, 2.0f, -1.0f);
                float v2115 = mad(v2111, 2.0f, -1.0f);
                float v2116 = (v2113 * v2097);
                bool v2117 = (v2113 == 0.0f);
                bool v2118 = (v2097 == 0.0f);
                bool v2119 = (v2117 || v2118);
                float v2120 = (v2119 ? 0.0f : v2116);
                float v2121 = (v2113 * v2102);
                bool v2122 = (v2102 == 0.0f);
                bool v2123 = (v2117 || v2122);
                float v2124 = (v2123 ? 0.0f : v2121);
                float v2125 = (v2114 * v416);
                bool v2126 = (v2114 == 0.0f);
                bool v2127 = (v2126 || v435);
                float v2128 = (v2127 ? 0.0f : v2125);
                float v2129 = (v2114 * v420);
                bool v2130 = (v2126 || v448);
                float v2131 = (v2130 ? 0.0f : v2129);
                float v2132 = mad(v2115, v2102, v2120);
                float v2133 = (asfloat(0x80000000u) - v2124);
                float v2134 = mad(v2115, v2097, v2133);
                float v2135 = (v2114 * v428);
                bool v2136 = (v2126 || v452);
                float v2137 = (v2136 ? 0.0f : v2135);
                float v2138 = (v1756 ? v272 : v635);
                float v2139 = mad(v2132, v2138, v2128);
                float v2140 = (v1756 ? v274 : v639);
                float v2141 = mad(v2132, v2140, v2131);
                float v2142 = (v1756 ? v273 : v631);
                float v2143 = mad(v2132, v2142, v2137);
                float v2144 = (v1756 ? v269 : v515);
                float v2145 = mad(v2134, v2144, v2139);
                float v2146 = (v1756 ? v271 : v519);
                float v2147 = mad(v2134, v2146, v2141);
                float v2148 = (v1756 ? v270 : v523);
                float v2149 = mad(v2134, v2148, v2143);
                float v2150 = mad(v2112, 2.0f, -1.0f);
                float v2151 = (v2145 * v2145);
                float v2152 = (asfloat(0x80000000u) - v2150);
                float v2153 = mad(v2152, v2150, 1.0f);
                uint v2154 = asuint(v2153);
                float v2155 = mad(v2147, v2147, v2151);
                uint v2156 = uint(int(v2154) >> int(1u));
                float v2157 = mad(v2149, v2149, v2155);
                uint v2158 = (532487669u + v2156);
                float v2159 = rsqrt(v2157);
                float v2160 = asfloat(v2158);
                float v2161 = (v2160 * v416);
                bool v2162 = (v2160 == 0.0f);
                bool v2163 = (v2162 || v435);
                float v2164 = (v2163 ? 0.0f : v2161);
                float v2165 = (v2160 * v420);
                bool v2166 = (v2162 || v448);
                float v2167 = (v2166 ? 0.0f : v2165);
                float v2168 = (v2149 * v2159);
                bool v2169 = (v2149 == 0.0f);
                bool v2170 = (v2159 == 0.0f);
                bool v2171 = (v2169 || v2170);
                float v2172 = (v2171 ? 0.0f : v2168);
                float v2173 = (v2147 * v2159);
                bool v2174 = (v2147 == 0.0f);
                bool v2175 = (v2174 || v2170);
                float v2176 = (v2175 ? 0.0f : v2173);
                float v2177 = (v2145 * v2159);
                bool v2178 = (v2145 == 0.0f);
                bool v2179 = (v2178 || v2170);
                float v2180 = (v2179 ? 0.0f : v2177);
                float v2181 = (v2172 * v420);
                bool v2182 = (v2172 == 0.0f);
                bool v2183 = (v2182 || v448);
                float v2184 = (v2183 ? 0.0f : v2181);
                float v2185 = (v2176 * v416);
                bool v2186 = (v2176 == 0.0f);
                bool v2187 = (v2186 || v435);
                float v2188 = (v2187 ? 0.0f : v2185);
                float v2189 = (v2180 * v428);
                bool v2190 = (v2180 == 0.0f);
                bool v2191 = (v2190 || v452);
                float v2192 = (v2191 ? 0.0f : v2189);
                float v2193 = (asfloat(0x80000000u) - v2184);
                float v2194 = mad(v2176, v428, v2193);
                float v2195 = (asfloat(0x80000000u) - v2192);
                float v2196 = mad(v2172, v416, v2195);
                float v2197 = mad(v2194, v2150, v2164);
                float v2198 = (v2160 * v428);
                bool v2199 = (v2162 || v452);
                float v2200 = (v2199 ? 0.0f : v2198);
                float v2201 = (asfloat(0x80000000u) - v2188);
                float v2202 = mad(v2180, v420, v2201);
                float v2203 = mad(v2196, v2150, v2167);
                float v2204 = (v2197 * v2197);
                float v2205 = mad(v2202, v2150, v2200);
                float v2206 = mad(v2203, v2203, v2204);
                float v2207 = mad(v2205, v2205, v2206);
                float v2208 = rsqrt(v2207);
                float v2209 = (v2203 * v2208);
                bool v2210 = (v2203 == 0.0f);
                bool v2211 = (v2208 == 0.0f);
                bool v2212 = (v2210 || v2211);
                float v2213 = (v2212 ? 0.0f : v2209);
                float v2214 = (v2197 * v2208);
                bool v2215 = (v2197 == 0.0f);
                bool v2216 = (v2215 || v2211);
                float v2217 = (v2216 ? 0.0f : v2214);
                float v2218 = (v2205 * v2208);
                bool v2219 = (v2205 == 0.0f);
                bool v2220 = (v2219 || v2211);
                float v2221 = (v2220 ? 0.0f : v2218);
                float _t145 = v2172;
                float _t146 = v2180;
                float _t147 = v2176;
                float _t148 = v2217;
                float _t149 = v2221;
                float _t150 = v2213;
                v2224 = _t145;
                v2225 = _t146;
                v2226 = _t147;
                v2227 = _t148;
                v2228 = _t149;
                v2229 = _t150;
                _t144 = 2223u;
            }
            if (_t144 == 2222u)
            {
                float _t151 = 0.0f;
                float _t152 = 0.0f;
                float _t153 = 1.0f;
                float _t154 = 0.0f;
                float _t155 = 1.0f;
                float _t156 = 0.0f;
                v2224 = _t151;
                v2225 = _t152;
                v2226 = _t153;
                v2227 = _t154;
                v2228 = _t155;
                v2229 = _t156;
                _t144 = 2223u;
            }
            if (_t144 == 2223u)
            {
                float v2230 = log2(v2036);
                float v2231 = (1.0f - v1776);
                bool v2232 = (v1695 == 0u);
                float v2233 = log2(v2079);
                float v2234 = (2.20000005f * v2230);
                bool v2235 = (v2230 == 0.0f);
                float v2236 = (v2235 ? 0.0f : v2234);
                float v2237 = log2(v2037);
                float v2238 = (2.20000005f * v2233);
                bool v2239 = (v2233 == 0.0f);
                float v2240 = (v2239 ? 0.0f : v2238);
                v2241 = exp2(v2236);
                float v2246 = (v1736 * v1776);
                float v2251 = (v1743 * v2231);
                float v2252 = (2.20000005f * v2237);
                bool v2253 = (v2237 == 0.0f);
                float v2254 = (v2253 ? 0.0f : v2252);
                v2255 = exp2(v2240);
                float v2256 = mad(v1715, v1776, v1722);
                bool v2257 = (1.0f < v2246);
                float v2258 = mad(v2241, 2.0f, -1.0f);
                v2259 = exp2(v2254);
                float v2260 = (v1729 * v2258);
                bool v2261 = (v1729 == 0.0f);
                bool v2262 = (v2258 == 0.0f);
                bool v2263 = (v2261 || v2262);
                float v2264 = (v2263 ? 0.0f : v2260);
                float v2265 = (v2257 ? v2251 : v2246);
                float v2270 = max(0.0f, v2265);
                float v2271 = mad(v2264, v2270, v2256);
                v2272 = saturate(v2271);
                if (v2232) {
                    _t144 = 2291u;
                } else {
                    _t144 = 2273u;
                }
            }
            if (_t144 == 2273u)
            {
                uint v2274 = (v1695 << 5u);
                uint v2275 = (v1687 >> 5u);
                uint v2276 = (1u & v2275);
                bool v2277 = (v2276 == 1u);
                uint v2278 = (v2274 >> 5u);
                uint v2279 = min(v2278, TITLE_LIMIT);
                float v2282 = (v2277 ? v19 : v15);
                float v2283 = (v2277 ? v21 : v17);
                float4 v2284 = h_Texture2D_float4(v2279).Sample(s0, float2(v2282, v2283));
                float v2285 = v2284.y;
                float v2290 = (v2285 * v2272);
                uint _t157 = v2276;
                float _t158 = v2290;
                v2293 = _t157;
                v2294 = _t158;
                _t144 = 2292u;
            }
            if (_t144 == 2291u)
            {
                uint _t159 = v1695;
                float _t160 = v2272;
                v2293 = _t159;
                v2294 = _t160;
                _t144 = 2292u;
            }
            if (_t144 == 2292u)
            {
                uint v2295 = (v1593 + 76u);
                float v2296 = (asfloat(0x80000000u) - v2255);
                float v2297 = mad(v2296, v2051, 1.0f);
                uint v2298 = (v2295 + v1617);
                bool v2299 = (v2298 < v1617);
                uint v2300 = (v2299 ? v2295 : v2298);
                uint v2301 = min(v2300, 2147483584u);
                float4 v2302 = float4(asfloat(h_ByteAddressBuffer(v1607).Load(v2301)), 0.0f, 0.0f, 0.0f);
                float v2303 = v2302.x;
                uint v2304 = (v1949 >> 16u);
                uint v2305 = ((v1949 >> 0u) & 65535u);
                float v2306 = float(v2304);
                float v2311 = (v1750 * v1775);
                float v2312 = float(v2305);
                float v2313 = mad(v2311, v2297, v2303);
                float v2314 = saturate(v2313);
                uint v2315 = (v1687 & 16u);
                bool v2316 = (v2315 != 0u);
                float v2319 = (1.52590219e-05f * v2314);
                float v2320 = (v2294 * v2259);
                bool v2321 = (v2294 == 0.0f);
                bool v2322 = (v2259 == 0.0f);
                bool v2323 = (v2321 || v2322);
                v2324 = (v2323 ? 0.0f : v2320);
                v2325 = mad(v2319, v2312, v1583);
                v2326 = mad(v2319, v2306, v1582);
                if (v2316) {
                    _t144 = 2375u;
                } else {
                    _t144 = 2327u;
                }
            }
            if (_t144 == 2327u)
            {
                uint v2328 = (v1593 + 16u);
                uint v2329 = (v2328 + v1617);
                bool v2330 = (v2329 < v1617);
                uint v2331 = (v2330 ? v2328 : v2329);
                uint v2332 = min(v2331, 2147483584u);
                float3 _cl10 = asfloat(h_ByteAddressBuffer(v1607).Load3(v2332));
                float v2334 = _cl10.x;
                float v2341 = _cl10.y;
                float v2348 = _cl10.z;
                uint v2349 = (v1593 + v1617);
                bool v2350 = (v2349 < v1617);
                uint v2351 = (v2350 ? v1593 : v2349);
                uint v2352 = min(v2351, 2147483584u);
                float3 _cl9 = asfloat(h_ByteAddressBuffer(v1607).Load3(v2352));
                float v2354 = _cl9.x;
                float v2361 = _cl9.y;
                float v2368 = _cl9.z;
                float v2369 = (v2348 - v2368);
                float v2370 = (v2334 - v2354);
                float v2371 = (v2341 - v2361);
                float v2372 = mad(v2241, v2369, v2368);
                float v2373 = mad(v2241, v2370, v2354);
                float v2374 = mad(v2241, v2371, v2361);
                float _t161 = v2373;
                float _t162 = v2374;
                float _t163 = v2372;
                v2377 = _t161;
                v2378 = _t162;
                v2379 = _t163;
                _t144 = 2376u;
            }
            if (_t144 == 2375u)
            {
                float _t164 = v1438;
                float _t165 = v1437;
                float _t166 = v1433;
                v2377 = _t164;
                v2378 = _t165;
                v2379 = _t166;
                _t144 = 2376u;
            }
            if (_t144 == 2376u)
            {
                bool v2380 = (9.99999975e-05f < v2324);
                if (v2380) {
                    _t144 = 2382u;
                } else {
                    _t144 = 2381u;
                }
            }
            if (_t144 == 2381u)
            {
                float _t167 = v1576;
                float _t168 = v1577;
                float _t169 = v1578;
                float _t170 = v1579;
                float _t171 = v1580;
                float _t172 = v1581;
                float _t173 = v1584;
                float _t174 = v1585;
                float _t175 = v1586;
                float _t176 = v1587;
                float _t177 = v1588;
                float _t178 = v1589;
                float _t179 = v1590;
                float _t180 = v1591;
                float _t181 = v1592;
                v2458 = _t167;
                v2459 = _t168;
                v2460 = _t169;
                v2461 = _t170;
                v2462 = _t171;
                v2463 = _t172;
                v2464 = _t173;
                v2465 = _t174;
                v2466 = _t175;
                v2467 = _t176;
                v2468 = _t177;
                v2469 = _t178;
                v2470 = _t179;
                v2471 = _t180;
                v2472 = _t181;
                _t144 = 2457u;
            }
            if (_t144 == 2382u)
            {
                uint v2383 = (v1593 + 112u);
                float v2384 = (0.00392156886f * v2324);
                bool v2385 = (v2324 == 0.0f);
                v2386 = (v2385 ? 0.0f : v2384);
                uint v2387 = (v2383 + v1617);
                bool v2388 = (v2387 < v1617);
                uint v2389 = (v2388 ? v2383 : v2387);
                uint v2390 = min(v2389, 2147483584u);
                float4 v2391 = float4(asfloat(h_ByteAddressBuffer(v1607).Load(v2390)), 0.0f, 0.0f, 0.0f);
                float v2392 = v2391.x;
                v2393 = asuint(v2392);
                uint v2394 = (v2393 >> 16u);
                uint v2395 = (v2394 & 255u);
                float v2396 = float(v2395);
                float v2397 = (v2386 * v2396);
                v2398 = (v2386 == 0.0f);
                bool v2399 = (v2396 == 0.0f);
                bool v2400 = (v2398 || v2399);
                float v2401 = (v2400 ? 0.0f : v2397);
                v2402 = mad(v2386, v2396, v1581);
                v2403 = mad(v2401, v2377, v1576);
                v2404 = mad(v2401, v2378, v1577);
                v2405 = mad(v2401, v2379, v1578);
                if (v1760) {
                    _t144 = 2456u;
                } else {
                    _t144 = 2406u;
                }
            }
            if (_t144 == 2406u)
            {
                uint v2407 = (v1593 + 36u);
                uint v2408 = (v2393 >> 24u);
                float v2409 = float(v2408);
                uint v2410 = (v2393 >> 8u);
                uint v2411 = (v2410 & 255u);
                float v2412 = float(v2411);
                float v2413 = (v2229 - v1590);
                float v2414 = (v2227 - v1589);
                float v2415 = (v2225 - v1584);
                float v2416 = mad(v2386, v2409, v1580);
                float v2417 = (v2386 * v2409);
                bool v2418 = (v2409 == 0.0f);
                bool v2419 = (v2398 || v2418);
                float v2420 = (v2419 ? 0.0f : v2417);
                uint v2421 = (v2393 & 255u);
                float v2422 = float(v2421);
                float v2423 = (v2228 - v1586);
                float v2424 = (v2226 - v1585);
                float v2425 = (v2224 - v1579);
                float v2428 = (0.00392156886f * v2412);
                float v2431 = (0.00392156886f * v2422);
                float v2432 = mad(v2420, v2415, v1584);
                float v2433 = mad(v2420, v2413, v1590);
                float v2434 = mad(v2420, v2414, v1589);
                float v2435 = (1.52590219e-05f * v2420);
                bool v2436 = (v2420 == 0.0f);
                float v2437 = (v2436 ? 0.0f : v2435);
                float v2438 = mad(v2420, v2423, v1586);
                uint v2439 = (v2407 + v1617);
                bool v2440 = (v2439 < v1617);
                uint v2441 = (v2440 ? v2407 : v2439);
                uint v2442 = min(v2441, 2147483584u);
                float4 v2443 = float4(asfloat(h_ByteAddressBuffer(v1607).Load(v2442)), 0.0f, 0.0f, 0.0f);
                float v2444 = v2443.x;
                uint v2445 = asuint(v2444);
                float v2446 = mad(v2420, v2424, v1585);
                float v2447 = mad(v2420, v2425, v1579);
                float v2448 = mad(v2431, v2420, v1592);
                float v2449 = mad(v2428, v2420, v1591);
                uint v2450 = ((v2445 >> 0u) & 65535u);
                uint v2451 = (v2445 >> 16u);
                float v2452 = float(v2450);
                float v2453 = float(v2451);
                float v2454 = mad(v2437, v2452, v1588);
                float v2455 = mad(v2437, v2453, v1587);
                float _t182 = v2403;
                float _t183 = v2404;
                float _t184 = v2405;
                float _t185 = v2447;
                float _t186 = v2416;
                float _t187 = v2402;
                float _t188 = v2432;
                float _t189 = v2446;
                float _t190 = v2438;
                float _t191 = v2455;
                float _t192 = v2454;
                float _t193 = v2434;
                float _t194 = v2433;
                float _t195 = v2449;
                float _t196 = v2448;
                v2458 = _t182;
                v2459 = _t183;
                v2460 = _t184;
                v2461 = _t185;
                v2462 = _t186;
                v2463 = _t187;
                v2464 = _t188;
                v2465 = _t189;
                v2466 = _t190;
                v2467 = _t191;
                v2468 = _t192;
                v2469 = _t193;
                v2470 = _t194;
                v2471 = _t195;
                v2472 = _t196;
                _t144 = 2457u;
            }
            if (_t144 == 2456u)
            {
                float _t197 = v2403;
                float _t198 = v2404;
                float _t199 = v2405;
                float _t200 = v1579;
                float _t201 = v1580;
                float _t202 = v2402;
                float _t203 = v1584;
                float _t204 = v1585;
                float _t205 = v1586;
                float _t206 = v1587;
                float _t207 = v1588;
                float _t208 = v1589;
                float _t209 = v1590;
                float _t210 = v1591;
                float _t211 = v1592;
                v2458 = _t197;
                v2459 = _t198;
                v2460 = _t199;
                v2461 = _t200;
                v2462 = _t201;
                v2463 = _t202;
                v2464 = _t203;
                v2465 = _t204;
                v2466 = _t205;
                v2467 = _t206;
                v2468 = _t207;
                v2469 = _t208;
                v2470 = _t209;
                v2471 = _t210;
                v2472 = _t211;
                _t144 = 2457u;
            }
            if (_t144 == 2457u)
            {
                uint _t212 = 0u;
                uint _t213 = v1687;
                uint _t214 = v2293;
                uint _t215 = v2044;
                uint _t216 = v2052;
                uint _t217 = 0u;
                uint _t218 = 0u;
                uint _t219 = 0u;
                uint _t220 = 0u;
                float _t221 = v2458;
                float _t222 = v2459;
                float _t223 = v2460;
                float _t224 = v2461;
                float _t225 = v2462;
                float _t226 = v2463;
                float _t227 = v2326;
                float _t228 = v2325;
                float _t229 = v2464;
                float _t230 = v2465;
                float _t231 = v2466;
                float _t232 = v2467;
                float _t233 = v2468;
                float _t234 = v2469;
                float _t235 = v2470;
                float _t236 = v2471;
                float _t237 = v2472;
                v2475 = _t212;
                v2476 = _t213;
                v2477 = _t214;
                v2478 = _t215;
                v2479 = _t216;
                v2480 = _t217;
                v2481 = _t218;
                v2482 = _t219;
                v2483 = _t220;
                v2484 = _t221;
                v2485 = _t222;
                v2486 = _t223;
                v2487 = _t224;
                v2488 = _t225;
                v2489 = _t226;
                v2490 = _t227;
                v2491 = _t228;
                v2492 = _t229;
                v2493 = _t230;
                v2494 = _t231;
                v2495 = _t232;
                v2496 = _t233;
                v2497 = _t234;
                v2498 = _t235;
                v2499 = _t236;
                v2500 = _t237;
                _t144 = 2474u;
            }
            if (_t144 == 2473u)
            {
                uint _t238 = v1566;
                uint _t239 = v1567;
                uint _t240 = v1568;
                uint _t241 = v1569;
                uint _t242 = v1570;
                uint _t243 = v1571;
                uint _t244 = v1572;
                uint _t245 = v1574;
                uint _t246 = v1575;
                float _t247 = v1576;
                float _t248 = v1577;
                float _t249 = v1578;
                float _t250 = v1579;
                float _t251 = v1580;
                float _t252 = v1581;
                float _t253 = v1582;
                float _t254 = v1583;
                float _t255 = v1584;
                float _t256 = v1585;
                float _t257 = v1586;
                float _t258 = v1587;
                float _t259 = v1588;
                float _t260 = v1589;
                float _t261 = v1590;
                float _t262 = v1591;
                float _t263 = v1592;
                v2475 = _t238;
                v2476 = _t239;
                v2477 = _t240;
                v2478 = _t241;
                v2479 = _t242;
                v2480 = _t243;
                v2481 = _t244;
                v2482 = _t245;
                v2483 = _t246;
                v2484 = _t247;
                v2485 = _t248;
                v2486 = _t249;
                v2487 = _t250;
                v2488 = _t251;
                v2489 = _t252;
                v2490 = _t253;
                v2491 = _t254;
                v2492 = _t255;
                v2493 = _t256;
                v2494 = _t257;
                v2495 = _t258;
                v2496 = _t259;
                v2497 = _t260;
                v2498 = _t261;
                v2499 = _t262;
                v2500 = _t263;
                _t144 = 2474u;
            }
            if (_t144 == 2474u)
            {
                uint v2501 = (v1573 + 1u);
                bool v2502 = (v2501 >= v1536);
                uint v2503 = (v1565 + 1u);
                bool v2504 = (v2503 >= 16384u);
                bool v2505 = (v2502 || v2504);
                if (v2505) {
                    break;
                } else {
                    uint _t264 = v2503;
                    uint _t265 = v2475;
                    uint _t266 = v2476;
                    uint _t267 = v2477;
                    uint _t268 = v2478;
                    uint _t269 = v2479;
                    uint _t270 = v2480;
                    uint _t271 = v2481;
                    uint _t272 = v2501;
                    uint _t273 = v2482;
                    uint _t274 = v2483;
                    float _t275 = v2484;
                    float _t276 = v2485;
                    float _t277 = v2486;
                    float _t278 = v2487;
                    float _t279 = v2488;
                    float _t280 = v2489;
                    float _t281 = v2490;
                    float _t282 = v2491;
                    float _t283 = v2492;
                    float _t284 = v2493;
                    float _t285 = v2494;
                    float _t286 = v2495;
                    float _t287 = v2496;
                    float _t288 = v2497;
                    float _t289 = v2498;
                    float _t290 = v2499;
                    float _t291 = v2500;
                    v1565 = _t264;
                    v1566 = _t265;
                    v1567 = _t266;
                    v1568 = _t267;
                    v1569 = _t268;
                    v1570 = _t269;
                    v1571 = _t270;
                    v1572 = _t271;
                    v1573 = _t272;
                    v1574 = _t273;
                    v1575 = _t274;
                    v1576 = _t275;
                    v1577 = _t276;
                    v1578 = _t277;
                    v1579 = _t278;
                    v1580 = _t279;
                    v1581 = _t280;
                    v1582 = _t281;
                    v1583 = _t282;
                    v1584 = _t283;
                    v1585 = _t284;
                    v1586 = _t285;
                    v1587 = _t286;
                    v1588 = _t287;
                    v1589 = _t288;
                    v1590 = _t289;
                    v1591 = _t290;
                    v1592 = _t291;
                    continue;
                }
            }
        }
        uint _t292 = v2475;
        uint _t293 = v2476;
        uint _t294 = v2477;
        uint _t295 = v2478;
        uint _t296 = v2479;
        uint _t297 = v2480;
        uint _t298 = v2481;
        uint _t299 = v2482;
        uint _t300 = v2483;
        float _t301 = v2484;
        float _t302 = v2485;
        float _t303 = v2486;
        float _t304 = v2487;
        float _t305 = v2488;
        float _t306 = v2489;
        float _t307 = v2490;
        float _t308 = v2491;
        float _t309 = v2492;
        float _t310 = v2493;
        float _t311 = v2494;
        float _t312 = v2495;
        float _t313 = v2496;
        float _t314 = v2497;
        float _t315 = v2498;
        float _t316 = v2499;
        float _t317 = v2500;
        v2509 = _t292;
        v2510 = _t293;
        v2511 = _t294;
        v2512 = _t295;
        v2513 = _t296;
        v2514 = _t297;
        v2515 = _t298;
        v2516 = _t299;
        v2517 = _t300;
        v2518 = _t301;
        v2519 = _t302;
        v2520 = _t303;
        v2521 = _t304;
        v2522 = _t305;
        v2523 = _t306;
        v2524 = _t307;
        v2525 = _t308;
        v2526 = _t309;
        v2527 = _t310;
        v2528 = _t311;
        v2529 = _t312;
        v2530 = _t313;
        v2531 = _t314;
        v2532 = _t315;
        v2533 = _t316;
        v2534 = _t317;
    }
    v2535 = saturate(v2523);
    float v2542 = WaveReadLaneFirst(asfloat(h_t252_1));
    uint v2543 = asuint(v2542);
    uint v2544 = (v2543 >> 31u);
    bool v2545 = (v2544 != 0u);
    uint v2546 = (v2545 ? HEAP_VIEW_SLOT : v2543);
    uint v2547 = (v2543 << 4u);
    v2548 = min(v2546, NULL_SLOT);
    float v2556 = WaveReadLaneFirst(asfloat(h_t253_14));
    uint v2557 = asuint(v2556);
    v2558 = (v2545 ? v2547 : v2557);
    uint v2562 = (v2558 + 1520u);
    float4 v2563 = float4(asfloat(h_ByteAddressBuffer(v2548).Load(v2562)), 0.0f, 0.0f, 0.0f);
    float v2564 = v2563.x;
    float v2565 = WaveReadLaneFirst(v2564);
    v2566 = asuint(v2565);
    uint v2567 = (v2566 + 56u);
    uint v2568 = (v2567 & 63u);
    float v2569 = float(v2568);
    float v2570 = mad(5.58823776f, v2569, v2);
    float v2571 = mad(5.58823776f, v2569, v1);
    float v2572 = max(9.99999997e-07f, v2522);
    float v2575 = (0.00583714992f * v2570);
    v2576 = (1.0f / v2572);
    float v2577 = mad(0.0671105608f, v2571, v2575);
    float v2578 = saturate(v2522);
    float v2579 = frac(v2577);
    bool v2580 = (v2579 >= 1.0f);
    float v2581 = (v2580 ? 0.99999994f : v2579);
    float v2582 = (asfloat(0x80000000u) - v2578);
    float v2583 = mad(v2582, v2535, 1.0f);
    float v2584 = saturate(v2583);
    float v2587 = (52.9829178f * v2581);
    v2592 = (v1554 * v2584);
    v2593 = asuint(v2592);
    float v2594 = frac(v2587);
    bool v2595 = (v2594 >= 1.0f);
    float v2596 = (v2595 ? 0.99999994f : v2594);
    v2597 = (v2578 > v2596);
    if (v2597)
    {
        float v2600 = (v2531 * v2531);
        float v2601 = (v2576 * v2533);
        bool v2602 = (v2576 == 0.0f);
        bool v2603 = (v2533 == 0.0f);
        bool v2604 = (v2602 || v2603);
        float v2605 = (v2604 ? 0.0f : v2601);
        float v2606 = (v2576 * v2529);
        bool v2607 = (v2529 == 0.0f);
        bool v2608 = (v2602 || v2607);
        float v2609 = (v2608 ? 0.0f : v2606);
        float v2610 = mad(v2532, v2532, v2600);
        float v2611 = mad(v2528, v2528, v2610);
        float v2612 = rsqrt(v2611);
        float v2613 = (v2612 * v2531);
        bool v2614 = (v2612 == 0.0f);
        bool v2615 = (v2531 == 0.0f);
        bool v2616 = (v2614 || v2615);
        float v2617 = (v2616 ? 0.0f : v2613);
        float v2618 = (v2612 * v2532);
        bool v2619 = (v2532 == 0.0f);
        bool v2620 = (v2614 || v2619);
        float v2621 = (v2620 ? 0.0f : v2618);
        float v2622 = (v2612 * v2528);
        bool v2623 = (v2528 == 0.0f);
        bool v2624 = (v2614 || v2623);
        float v2625 = (v2624 ? 0.0f : v2622);
        float v2626 = (v2526 * v2617);
        bool v2627 = (v2526 == 0.0f);
        bool v2628 = (v2617 == 0.0f);
        bool v2629 = (v2627 || v2628);
        float v2630 = (v2629 ? 0.0f : v2626);
        float v2631 = mad(v2527, v2621, v2630);
        float v2632 = mad(v2521, v2625, v2631);
        float v2633 = (asfloat(0x80000000u) - v2617);
        float v2634 = mad(v2633, v2632, v2526);
        float v2635 = (asfloat(0x80000000u) - v2621);
        float v2636 = mad(v2635, v2632, v2527);
        float v2637 = (asfloat(0x80000000u) - v2625);
        float v2638 = mad(v2637, v2632, v2521);
        float v2639 = (v2576 * v2534);
        bool v2640 = (v2534 == 0.0f);
        bool v2641 = (v2602 || v2640);
        float v2642 = (v2641 ? 0.0f : v2639);
        float v2643 = (v2576 * v2530);
        bool v2644 = (v2530 == 0.0f);
        bool v2645 = (v2602 || v2644);
        float v2646 = (v2645 ? 0.0f : v2643);
        float v2647 = (v2634 * v2634);
        float v2648 = mad(v2636, v2636, v2647);
        float v2649 = mad(v2638, v2638, v2648);
        float v2650 = rsqrt(v2649);
        float v2651 = (v2636 * v2650);
        bool v2652 = (v2636 == 0.0f);
        bool v2653 = (v2650 == 0.0f);
        bool v2654 = (v2652 || v2653);
        float v2655 = (v2654 ? 0.0f : v2651);
        float v2656 = (v2634 * v2650);
        bool v2657 = (v2634 == 0.0f);
        bool v2658 = (v2657 || v2653);
        float v2659 = (v2658 ? 0.0f : v2656);
        float v2660 = (v2638 * v2650);
        bool v2661 = (v2638 == 0.0f);
        bool v2662 = (v2661 || v2653);
        float v2663 = (v2662 ? 0.0f : v2660);
        float _t318 = v2642;
        float _t319 = v2655;
        float _t320 = v2663;
        float _t321 = v2646;
        float _t322 = v2609;
        float _t323 = v2659;
        float _t324 = v2605;
        v2665 = _t318;
        v2666 = _t319;
        v2667 = _t320;
        v2668 = _t321;
        v2669 = _t322;
        v2670 = _t323;
        v2671 = _t324;
    }
    else
    {
        float _t325 = 0.5f;
        float _t326 = 1.0f;
        float _t327 = 0.0f;
        float _t328 = 1.0f;
        float _t329 = 1.0f;
        float _t330 = 0.0f;
        float _t331 = 0.5f;
        v2665 = _t325;
        v2666 = _t326;
        v2667 = _t327;
        v2668 = _t328;
        v2669 = _t329;
        v2670 = _t330;
        v2671 = _t331;
    }
    uint v2672 = (v1445 + 356u);
    uint v2673 = (v2672 + v1473);
    bool v2674 = (v2673 < v1473);
    uint v2675 = (v2674 ? v2672 : v2673);
    uint v2676 = min(v2675, 2147483584u);
    float4 v2677 = float4(asfloat(h_ByteAddressBuffer(v1463).Load(v2676)), 0.0f, 0.0f, 0.0f);
    float v2678 = v2677.x;
    float v2679 = WaveReadLaneFirst(v2678);
    uint v2680 = asuint(v2679);
    uint v2681 = (v1445 + 96u);
    uint v2682 = (v2681 + v1473);
    bool v2683 = (v2682 < v1473);
    uint v2684 = (v2683 ? v2681 : v2682);
    uint v2685 = min(v2684, 2147483584u);
    float2 _cl11 = asfloat(h_ByteAddressBuffer(v1463).Load2(v2685));
    float v2687 = _cl11.x;
    float v2688 = WaveReadLaneFirst(v2687);
    float v2695 = _cl11.y;
    v2696 = WaveReadLaneFirst(v2695);
    v2697 = (v2680 * 60u);
    uint v2698 = (v6 + 160u);
    uint v2699 = (v2698 >> 5u);
    uint v2700 = (v2699 << 2u);
    uint v2701 = v2700;
    float4 v2702 = float4(asfloat(sr252.Load(v2701)), 0.0f, 0.0f, 0.0f);
    float v2703 = v2702.x;
    float v2704 = WaveReadLaneFirst(v2703);
    uint v2705 = asuint(v2704);
    uint v2706 = (v2705 >> 31u);
    bool v2707 = (v2706 != 0u);
    uint v2708 = (v2707 ? HEAP_VIEW_SLOT : v2705);
    uint v2709 = (v2705 << 4u);
    v2710 = min(v2708, NULL_SLOT);
    uint v2713 = min(v2705, 2097151u);
    uint v2714 = (v2713 << 2u);
    uint v2715 = v2714;
    float4 v2716 = float4(asfloat(sr253.Load(v2715)), 0.0f, 0.0f, 0.0f);
    float v2717 = v2716.x;
    float v2718 = WaveReadLaneFirst(v2717);
    uint v2719 = asuint(v2718);
    v2720 = (v2707 ? v2709 : v2719);
    uint v2724 = (v2720 + 32u);
    float4 v2725 = float4(asfloat(h_ByteAddressBuffer(v2710).Load(v2724)), 0.0f, 0.0f, 0.0f);
    float v2726 = v2725.x;
    float v2727 = WaveReadLaneFirst(v2726);
    v2728 = asuint(v2727);
    v2729 = (v2697 + 36u);
    uint v2730 = (v25 + 704u);
    uint v2731 = (v2730 >> 5u);
    uint v2732 = (v2731 << 2u);
    uint v2733 = v2732;
    float4 v2734 = float4(asfloat(sr252.Load(v2733)), 0.0f, 0.0f, 0.0f);
    float v2735 = v2734.x;
    float v2736 = WaveReadLaneFirst(v2735);
    uint v2737 = asuint(v2736);
    uint v2738 = (v2737 >> 31u);
    bool v2739 = (v2738 != 0u);
    uint v2740 = (v2739 ? HEAP_VIEW_SLOT : v2737);
    uint v2741 = (v2737 << 4u);
    v2742 = min(v2740, NULL_SLOT);
    uint v2745 = min(v2737, 2097151u);
    uint v2746 = (v2745 << 2u);
    uint v2747 = v2746;
    float4 v2748 = float4(asfloat(sr253.Load(v2747)), 0.0f, 0.0f, 0.0f);
    float v2749 = v2748.x;
    float v2750 = WaveReadLaneFirst(v2749);
    uint v2751 = asuint(v2750);
    v2752 = (v2739 ? v2741 : v2751);
    uint v2753 = (v2697 + v2752);
    bool v2754 = (v2753 < v2752);
    uint v2755 = (v2754 ? v2697 : v2753);
    uint v2756 = min(v2755, 2147483584u);
    float4 _cl12 = asfloat(h_ByteAddressBuffer(v2742).Load4(v2756));
    float v2758 = _cl12.x;
    float v2759 = WaveReadLaneFirst(v2758);
    float v2766 = _cl12.y;
    float v2767 = WaveReadLaneFirst(v2766);
    float v2774 = _cl12.z;
    float v2775 = WaveReadLaneFirst(v2774);
    float v2782 = _cl12.w;
    v2783 = WaveReadLaneFirst(v2782);
    uint v2784 = (v2729 + v2752);
    bool v2785 = (v2784 < v2752);
    uint v2786 = (v2785 ? v2729 : v2784);
    uint v2787 = min(v2786, 2147483584u);
    float3 _cl14 = asfloat(h_ByteAddressBuffer(v2742).Load3(v2787));
    float v2789 = _cl14.x;
    v2790 = WaveReadLaneFirst(v2789);
    float v2797 = _cl14.y;
    v2798 = WaveReadLaneFirst(v2797);
    float v2805 = _cl14.z;
    v2806 = WaveReadLaneFirst(v2805);
    uint v2807 = (v2697 + 16u);
    uint v2808 = (v2807 + v2752);
    bool v2809 = (v2808 < v2752);
    uint v2810 = (v2809 ? v2807 : v2808);
    uint v2811 = min(v2810, 2147483584u);
    float2 _cl13 = asfloat(h_ByteAddressBuffer(v2742).Load2(v2811));
    float v2813 = _cl13.x;
    v2814 = WaveReadLaneFirst(v2813);
    float v2821 = _cl13.y;
    v2822 = WaveReadLaneFirst(v2821);
    uint v2823 = (v2728 & 65535u);
    v2824 = (v2728 >> 16u);
    float v2825 = (v2775 * v1433);
    bool v2826 = (v2775 == 0.0f);
    bool v2827 = (v1433 == 0.0f);
    bool v2828 = (v2826 || v2827);
    v2829 = (v2828 ? 0.0f : v2825);
    v2830 = asuint(v2829);
    v2831 = (v2688 + v2798);
    v2832 = asuint(v2831);
    float v2833 = (v2767 * v1437);
    bool v2834 = (v2767 == 0.0f);
    bool v2835 = (v1437 == 0.0f);
    bool v2836 = (v2834 || v2835);
    v2837 = (v2836 ? 0.0f : v2833);
    float v2838 = (v2759 * v1438);
    bool v2839 = (v2759 == 0.0f);
    bool v2840 = (v1438 == 0.0f);
    bool v2841 = (v2839 || v2840);
    v2842 = (v2841 ? 0.0f : v2838);
    bool v2843 = (v2823 == 0u);
    uint _t332;
    if (v2843) {
        _t332 = 9562u;
    } else {
        _t332 = 2844u;
    }
    if (_t332 == 2844u)
    {
        uint v2845 = (v2728 & 1u);
        v2846 = (v2845 == 0u);
        uint v2847 = (v2728 & 2u);
        bool v2848 = (v2847 == 0u);
        uint v2849 = min(v2720, 2147483584u);
        float4 v2850 = float4(asfloat(h_ByteAddressBuffer(v2710).Load(v2849)), 0.0f, 0.0f, 0.0f);
        float v2851 = v2850.x;
        float v2852 = WaveReadLaneFirst(v2851);
        uint v2856 = (v2720 + 4u);
        float4 v2857 = float4(asfloat(h_ByteAddressBuffer(v2710).Load(v2856)), 0.0f, 0.0f, 0.0f);
        float v2858 = v2857.x;
        float v2859 = WaveReadLaneFirst(v2858);
        float v2860 = (v2859 + v2831);
        uint v2861 = asuint(v2860);
        float v2862 = (v2696 + v2852);
        v2863 = saturate(v2862);
        v2864 = (v2846 ? v2832 : v2861);
        if (v2848) {
            _t332 = 3151u;
        } else {
            _t332 = 2865u;
        }
    }
    if (_t332 == 2865u)
    {
        uint v2869 = (v2720 + 8u);
        float4 v2870 = float4(asfloat(h_ByteAddressBuffer(v2710).Load(v2869)), 0.0f, 0.0f, 0.0f);
        float v2871 = v2870.x;
        float v2872 = WaveReadLaneFirst(v2871);
        v2873 = asuint(v2872);
        v2874 = (v2873 >> 28u);
        bool v2875 = (v2874 == 0u);
        if (v2875) {
            _t332 = 3054u;
        } else {
            _t332 = 2876u;
        }
    }
    if (_t332 == 2876u)
    {
        v2877 = ((v2873 >> 16u) & 4095u);
        uint v2878 = (v2873 & 65535u);
        uint _t333 = 0u;
        uint _t334 = v2878;
        uint _t335 = 0u;
        uint _t336 = v2512;
        uint _t337 = v2513;
        uint _t338 = v2514;
        uint _t339 = v2515;
        float _t340 = 1.0f;
        float _t341 = 0.0f;
        float _t342 = 0.0f;
        v2880 = _t333;
        v2881 = _t334;
        v2882 = _t335;
        v2883 = _t336;
        v2884 = _t337;
        v2885 = _t338;
        v2886 = _t339;
        v2887 = _t340;
        v2888 = _t341;
        v2889 = _t342;
        _t332 = 2879u;
    }
    if (_t332 == 2879u)
    {
        uint _t343 = 0u;
        for (;;)
        {
            uint v2890 = (v2881 + 28u);
            uint v2892 = (v2890 + v2720);
            bool v2893 = (v2892 < v2720);
            uint v2894 = (v2893 ? v2890 : v2892);
            uint v2895 = min(v2894, 2147483584u);
            float4 _cl16 = asfloat(h_ByteAddressBuffer(v2710).Load4(v2895));
            v2897 = _cl16.x;
            float v2904 = _cl16.y;
            float v2911 = _cl16.z;
            v2917 = _cl16.w;
            v2918 = asuint(v2917);
            uint v2919 = (v2881 + 44u);
            uint v2920 = (v2919 + v2720);
            bool v2921 = (v2920 < v2720);
            uint v2922 = (v2921 ? v2919 : v2920);
            uint v2923 = min(v2922, 2147483584u);
            float4 v2924 = float4(asfloat(h_ByteAddressBuffer(v2710).Load(v2923)), 0.0f, 0.0f, 0.0f);
            v2925 = v2924.x;
            v2926 = asuint(v2925);
            uint v2927 = (v2881 + v2720);
            bool v2928 = (v2927 < v2720);
            uint v2929 = (v2928 ? v2881 : v2927);
            uint v2930 = min(v2929, 2147483584u);
            float4 _cl15 = asfloat(h_ByteAddressBuffer(v2710).Load4(v2930));
            float v2932 = _cl15.x;
            v2933 = asuint(v2932);
            float v2940 = _cl15.y;
            v2941 = asuint(v2940);
            v2948 = _cl15.z;
            v2955 = _cl15.w;
            v2956 = mad(v2917, v15, v2904);
            v2957 = mad(v2925, v17, v2911);
            bool v2958 = (v2933 == 0u);
            if (v2958) {
                _t343 = 2969u;
            } else {
                _t343 = 2959u;
            }
            if (_t343 == 2959u)
            {
                uint v2960 = (v2933 << 5u);
                uint v2961 = (v2960 >> 5u);
                uint v2962 = min(v2961, TITLE_LIMIT);
                float4 v2967 = h_Texture2D_float4(v2962).Sample(s2, float2(v15, v17));
                float v2968 = v2967.x;
                uint _t344 = 0u;
                uint _t345 = 0u;
                uint _t346 = 0u;
                uint _t347 = 0u;
                float _t348 = v2968;
                v2971 = _t344;
                v2972 = _t345;
                v2973 = _t346;
                v2974 = _t347;
                v2975 = _t348;
                _t343 = 2970u;
            }
            if (_t343 == 2969u)
            {
                uint _t349 = v2883;
                uint _t350 = v2884;
                uint _t351 = v2885;
                uint _t352 = v2886;
                float _t353 = 1.0f;
                v2971 = _t349;
                v2972 = _t350;
                v2973 = _t351;
                v2974 = _t352;
                v2975 = _t353;
                _t343 = 2970u;
            }
            if (_t343 == 2970u)
            {
                float v2980 = (v2975 * v2948);
                float v2981 = saturate(v2980);
                bool v2982 = (v2941 == 0u);
                v2987 = (v2955 * v2981);
                if (v2982) {
                    _t343 = 2997u;
                } else {
                    _t343 = 2988u;
                }
            }
            if (_t343 == 2988u)
            {
                uint v2989 = (v2941 << 5u);
                uint v2990 = (v2989 >> 5u);
                uint v2991 = min(v2990, TITLE_LIMIT);
                float4 v2994 = h_Texture2D_float4(v2991).Sample(s0, float2(v2956, v2957));
                float v2995 = v2994.x;
                float v2996 = v2994.y;
                uint _t354 = 0u;
                uint _t355 = 0u;
                uint _t356 = 0u;
                uint _t357 = 0u;
                float _t358 = v2995;
                float _t359 = v2996;
                v2999 = _t354;
                v3000 = _t355;
                v3001 = _t356;
                v3002 = _t357;
                v3003 = _t358;
                v3004 = _t359;
                _t343 = 2998u;
            }
            if (_t343 == 2997u)
            {
                uint _t360 = v2971;
                uint _t361 = v2972;
                uint _t362 = v2973;
                uint _t363 = v2974;
                float _t364 = 0.5f;
                float _t365 = 0.5f;
                v2999 = _t360;
                v3000 = _t361;
                v3001 = _t362;
                v3002 = _t363;
                v3003 = _t364;
                v3004 = _t365;
                _t343 = 2998u;
            }
            if (_t343 == 2998u)
            {
                uint v3005 = (2147483648u & v2918);
                uint v3006 = (1065353216u | v3005);
                bool v3007 = (v2917 < 0.0f);
                bool v3008 = (v2917 > 0.0f);
                bool v3009 = (v3007 || v3008);
                uint v3010 = (2147483648u & v2926);
                uint v3011 = (1065353216u | v3010);
                float v3012 = mad(v3003, 2.0f, -1.0f);
                float v3017 = (v2897 * v2987);
                float v3018 = mad(v3004, 2.0f, -1.0f);
                uint v3019 = (v3009 ? v3006 : 0u);
                bool v3020 = (v2925 < 0.0f);
                bool v3021 = (v2925 > 0.0f);
                bool v3022 = (v3020 || v3021);
                v3023 = (v2882 + 1u);
                float v3028 = (v3017 * v3012);
                float v3032 = (v3017 * v3018);
                bool v3033 = (v3023 == v2874);
                uint v3034 = (v3022 ? v3011 : 0u);
                float v3035 = asfloat(v3019);
                float v3036 = (asfloat(0x80000000u) - v2889);
                float v3037 = mad(v3028, v3035, v3036);
                float v3038 = (1.0f - v2987);
                float v3039 = asfloat(v3034);
                float v3040 = (asfloat(0x80000000u) - v2888);
                float v3041 = mad(v3032, v3039, v3040);
                v3042 = mad(v3037, v2987, v2889);
                v3047 = (v3038 * v2887);
                v3048 = mad(v3041, v2987, v2888);
                if (v3033) {
                    break;
                } else {
                    _t343 = 3049u;
                }
            }
            if (_t343 == 3049u)
            {
                uint v3050 = (v2881 + v2877);
                uint v3051 = (v2880 + 1u);
                bool v3052 = (v3051 < 16384u);
                if (v3052) {
                    uint _t366 = v3051;
                    uint _t367 = v3050;
                    uint _t368 = v3023;
                    uint _t369 = v2999;
                    uint _t370 = v3000;
                    uint _t371 = v3001;
                    uint _t372 = v3002;
                    float _t373 = v3047;
                    float _t374 = v3048;
                    float _t375 = v3042;
                    v2880 = _t366;
                    v2881 = _t367;
                    v2882 = _t368;
                    v2883 = _t369;
                    v2884 = _t370;
                    v2885 = _t371;
                    v2886 = _t372;
                    v2887 = _t373;
                    v2888 = _t374;
                    v2889 = _t375;
                    continue;
                } else {
                    if (true) discard;
                    return _out;
                }
            }
        }
        _t332 = 3053u;
    }
    if (_t332 == 3053u)
    {
        uint _t376 = v2881;
        uint _t377 = v2999;
        uint _t378 = v3000;
        uint _t379 = v3001;
        uint _t380 = v3002;
        float _t381 = v3047;
        float _t382 = v3048;
        float _t383 = v3042;
        v3056 = _t376;
        v3057 = _t377;
        v3058 = _t378;
        v3059 = _t379;
        v3060 = _t380;
        v3061 = _t381;
        v3062 = _t382;
        v3063 = _t383;
        _t332 = 3055u;
    }
    if (_t332 == 3054u)
    {
        uint _t384 = v2509;
        uint _t385 = v2512;
        uint _t386 = v2513;
        uint _t387 = v2514;
        uint _t388 = v2515;
        float _t389 = 1.0f;
        float _t390 = 0.0f;
        float _t391 = 0.0f;
        v3056 = _t384;
        v3057 = _t385;
        v3058 = _t386;
        v3059 = _t387;
        v3060 = _t388;
        v3061 = _t389;
        v3062 = _t390;
        v3063 = _t391;
        _t332 = 3055u;
    }
    if (_t332 == 3055u)
    {
        float v3068 = (v3063 * v1439);
        float v3072 = (v3062 * v1439);
        float v3073 = (v3068 * v515);
        bool v3074 = (v3068 == 0.0f);
        bool v3075 = (v3074 || v525);
        float v3076 = (v3075 ? 0.0f : v3073);
        float v3077 = (v3068 * v519);
        bool v3078 = (v519 == 0.0f);
        bool v3079 = (v3074 || v3078);
        float v3080 = (v3079 ? 0.0f : v3077);
        float v3081 = (v3068 * v523);
        bool v3082 = (v523 == 0.0f);
        bool v3083 = (v3074 || v3082);
        float v3084 = (v3083 ? 0.0f : v3081);
        float v3085 = mad(v3072, v635, v3076);
        float v3086 = mad(v3072, v639, v3080);
        float v3087 = mad(v3072, v631, v3084);
        float v3088 = (v3085 * v635);
        bool v3089 = (v3085 == 0.0f);
        bool v3090 = (v635 == 0.0f);
        bool v3091 = (v3089 || v3090);
        float v3092 = (v3091 ? 0.0f : v3088);
        float v3093 = (v3085 * v515);
        bool v3094 = (v3089 || v525);
        float v3095 = (v3094 ? 0.0f : v3093);
        float v3096 = (v1436 * v635);
        bool v3097 = (v1436 == 0.0f);
        bool v3098 = (v3097 || v3090);
        float v3099 = (v3098 ? 0.0f : v3096);
        float v3100 = (v1436 * v515);
        bool v3101 = (v3097 || v525);
        float v3102 = (v3101 ? 0.0f : v3100);
        float v3103 = mad(v3086, v639, v3092);
        float v3104 = mad(v3086, v519, v3095);
        float v3105 = mad(v1435, v639, v3099);
        float v3106 = mad(v1435, v519, v3102);
        float v3107 = mad(v3087, v631, v3103);
        float v3108 = mad(v3087, v523, v3104);
        float v3109 = mad(v1434, v631, v3105);
        float v3110 = mad(v1434, v523, v3106);
        float v3111 = (v3107 + v1440);
        float v3112 = (v3108 + v1441);
        float v3113 = asfloat(v1442);
        float v3114 = (v3111 * v3113);
        bool v3115 = (v3111 == 0.0f);
        bool v3116 = (v3113 == 0.0f);
        bool v3117 = (v3115 || v3116);
        float v3118 = (v3117 ? 0.0f : v3114);
        float v3119 = (asfloat(0x80000000u) - v3111);
        float v3120 = mad(v3119, v3113, v3109);
        float v3121 = (v3112 * v3113);
        bool v3122 = (v3112 == 0.0f);
        bool v3123 = (v3122 || v3116);
        float v3124 = (v3123 ? 0.0f : v3121);
        float v3125 = (asfloat(0x80000000u) - v3112);
        float v3126 = mad(v3125, v3113, v3110);
        float v3127 = mad(v3120, v3061, v3118);
        float v3128 = mad(v3126, v3061, v3124);
        float v3129 = (asfloat(0x80000000u) - v3127);
        float v3130 = mad(v3129, v3127, 1.0f);
        float v3131 = (v3128 * v519);
        bool v3132 = (v3128 == 0.0f);
        bool v3133 = (v3132 || v3078);
        float v3134 = (v3133 ? 0.0f : v3131);
        float v3135 = (v3128 * v515);
        bool v3136 = (v3132 || v525);
        float v3137 = (v3136 ? 0.0f : v3135);
        float v3138 = (asfloat(0x80000000u) - v3128);
        float v3139 = mad(v3138, v3128, v3130);
        float v3140 = mad(v3127, v639, v3134);
        float v3141 = mad(v3127, v635, v3137);
        float v3142 = max(9.99999975e-05f, v3139);
        float v3143 = sqrt(v3142);
        float v3144 = (v3128 * v523);
        bool v3145 = (v3132 || v3082);
        float v3146 = (v3145 ? 0.0f : v3144);
        float v3147 = mad(v3127, v631, v3146);
        float v3148 = mad(v3143, v420, v3140);
        float v3149 = mad(v3143, v416, v3141);
        float v3150 = mad(v3143, v428, v3147);
        uint _t392 = v3056;
        uint _t393 = v3057;
        uint _t394 = v3058;
        uint _t395 = v3059;
        uint _t396 = v3060;
        float _t397 = v3150;
        float _t398 = v3148;
        float _t399 = v3149;
        v3153 = _t392;
        v3154 = _t393;
        v3155 = _t394;
        v3156 = _t395;
        v3157 = _t396;
        v3158 = _t397;
        v3159 = _t398;
        v3160 = _t399;
        _t332 = 3152u;
    }
    if (_t332 == 3151u)
    {
        uint _t400 = v2509;
        uint _t401 = v2512;
        uint _t402 = v2513;
        uint _t403 = v2514;
        uint _t404 = v2515;
        float _t405 = v1434;
        float _t406 = v1435;
        float _t407 = v1436;
        v3153 = _t400;
        v3154 = _t401;
        v3155 = _t402;
        v3156 = _t403;
        v3157 = _t404;
        v3158 = _t405;
        v3159 = _t406;
        v3160 = _t407;
        _t332 = 3152u;
    }
    if (_t332 == 3152u)
    {
        uint v3161 = (v2728 & 16u);
        bool v3162 = (v3161 == 0u);
        if (v3162) {
            _t332 = 3285u;
        } else {
            _t332 = 3163u;
        }
    }
    if (_t332 == 3163u)
    {
        uint v3167 = (v2720 + 12u);
        float4 v3168 = float4(asfloat(h_ByteAddressBuffer(v2710).Load(v3167)), 0.0f, 0.0f, 0.0f);
        float v3169 = v3168.x;
        float v3170 = WaveReadLaneFirst(v3169);
        v3171 = asuint(v3170);
        v3172 = (v3171 >> 28u);
        bool v3173 = (v3172 == 0u);
        if (v3173) {
            _t332 = 3285u;
        } else {
            _t332 = 3174u;
        }
    }
    if (_t332 == 3174u)
    {
        v3175 = mad(v1504, v1450, 1.0f);
        uint v3176 = (v3171 & 65535u);
        v3177 = ((v3171 >> 16u) & 4095u);
        uint _t408 = 0u;
        uint _t409 = 0u;
        uint _t410 = v3176;
        uint _t411 = v3154;
        uint _t412 = v3155;
        uint _t413 = v3156;
        uint _t414 = v3157;
        float _t415 = 1.0f;
        float _t416 = v2806;
        float _t417 = v2790;
        uint _t418 = v2864;
        v3179 = _t408;
        v3180 = _t409;
        v3181 = _t410;
        v3182 = _t411;
        v3183 = _t412;
        v3184 = _t413;
        v3185 = _t414;
        v3186 = _t415;
        v3187 = _t416;
        v3188 = _t417;
        v3189 = _t418;
        _t332 = 3178u;
    }
    if (_t332 == 3178u)
    {
        uint _t419 = 0u;
        for (;;)
        {
            uint v3190 = (v3181 + 16u);
            uint v3191 = (v3181 + v2720);
            bool v3192 = (v3191 < v2720);
            uint v3193 = (v3192 ? v3181 : v3191);
            uint v3194 = min(v3193, 2147483584u);
            float4 _cl17 = asfloat(h_ByteAddressBuffer(v2710).Load4(v3194));
            float v3196 = _cl17.x;
            v3197 = asuint(v3196);
            v3204 = _cl17.y;
            v3211 = _cl17.z;
            v3218 = _cl17.w;
            uint v3219 = (v3190 + v2720);
            bool v3220 = (v3219 < v2720);
            uint v3221 = (v3220 ? v3190 : v3219);
            uint v3222 = min(v3221, 2147483584u);
            float2 _cl18 = asfloat(h_ByteAddressBuffer(v2710).Load2(v3222));
            v3224 = _cl18.x;
            v3231 = _cl18.y;
            bool v3232 = (v3197 == 0u);
            if (v3232) {
                _t419 = 3243u;
            } else {
                _t419 = 3233u;
            }
            if (_t419 == 3233u)
            {
                uint v3234 = (v3197 << 5u);
                uint v3235 = (v3234 >> 5u);
                uint v3236 = min(v3235, TITLE_LIMIT);
                float4 v3241 = h_Texture2D_float4(v3236).Sample(s2, float2(v15, v17));
                float v3242 = v3241.x;
                uint _t420 = 0u;
                uint _t421 = 0u;
                uint _t422 = 0u;
                uint _t423 = 0u;
                float _t424 = v3242;
                v3245 = _t420;
                v3246 = _t421;
                v3247 = _t422;
                v3248 = _t423;
                v3249 = _t424;
                _t419 = 3244u;
            }
            if (_t419 == 3243u)
            {
                uint _t425 = v3182;
                uint _t426 = v3183;
                uint _t427 = v3184;
                uint _t428 = v3185;
                float _t429 = 1.0f;
                v3245 = _t425;
                v3246 = _t426;
                v3247 = _t427;
                v3248 = _t428;
                v3249 = _t429;
                _t419 = 3244u;
            }
            if (_t419 == 3244u)
            {
                float v3254 = (v3249 * v3224);
                float v3255 = saturate(v3254);
                v3256 = (v3180 + 1u);
                bool v3257 = (v3256 == v3172);
                float v3262 = (v3231 * v3255);
                float v3267 = (v3262 * v3175);
                float v3268 = (asfloat(0x80000000u) - v3262);
                float v3269 = mad(v3268, v3175, 1.0f);
                v3270 = mad(v3204, v3267, v3188);
                v3271 = mad(v3211, v3267, v3187);
                float v3272 = asfloat(v3189);
                float v3273 = mad(v3218, v3267, v3272);
                v3274 = asuint(v3273);
                v3279 = (v3269 * v3186);
                if (v3257) {
                    break;
                } else {
                    _t419 = 3280u;
                }
            }
            if (_t419 == 3280u)
            {
                uint v3281 = (v3181 + v3177);
                uint v3282 = (v3179 + 1u);
                bool v3283 = (v3282 < 16384u);
                if (v3283) {
                    uint _t430 = v3282;
                    uint _t431 = v3256;
                    uint _t432 = v3281;
                    uint _t433 = v3245;
                    uint _t434 = v3246;
                    uint _t435 = v3247;
                    uint _t436 = v3248;
                    float _t437 = v3279;
                    float _t438 = v3271;
                    float _t439 = v3270;
                    uint _t440 = v3274;
                    v3179 = _t430;
                    v3180 = _t431;
                    v3181 = _t432;
                    v3182 = _t433;
                    v3183 = _t434;
                    v3184 = _t435;
                    v3185 = _t436;
                    v3186 = _t437;
                    v3187 = _t438;
                    v3188 = _t439;
                    v3189 = _t440;
                    continue;
                } else {
                    if (true) discard;
                    return _out;
                }
            }
        }
        _t332 = 3284u;
    }
    if (_t332 == 3284u)
    {
        uint _t441 = v3256;
        uint _t442 = v3245;
        uint _t443 = v3246;
        uint _t444 = v3247;
        uint _t445 = v3248;
        float _t446 = v3279;
        float _t447 = v3271;
        float _t448 = v3270;
        uint _t449 = v3274;
        v3287 = _t441;
        v3288 = _t442;
        v3289 = _t443;
        v3290 = _t444;
        v3291 = _t445;
        v3292 = _t446;
        v3293 = _t447;
        v3294 = _t448;
        v3295 = _t449;
        _t332 = 3286u;
    }
    if (_t332 == 3285u)
    {
        uint _t450 = v3153;
        uint _t451 = v3154;
        uint _t452 = v3155;
        uint _t453 = v3156;
        uint _t454 = v3157;
        float _t455 = 1.0f;
        float _t456 = v2806;
        float _t457 = v2790;
        uint _t458 = v2864;
        v3287 = _t450;
        v3288 = _t451;
        v3289 = _t452;
        v3290 = _t453;
        v3291 = _t454;
        v3292 = _t455;
        v3293 = _t456;
        v3294 = _t457;
        v3295 = _t458;
        _t332 = 3286u;
    }
    if (_t332 == 3286u)
    {
        uint v3296 = (v1445 + 360u);
        uint v3297 = (v3296 + v1473);
        bool v3298 = (v3297 < v1473);
        uint v3299 = (v3298 ? v3296 : v3297);
        uint v3300 = min(v3299, 2147483584u);
        float4 v3301 = float4(asfloat(h_ByteAddressBuffer(v1463).Load(v3300)), 0.0f, 0.0f, 0.0f);
        float v3302 = v3301.x;
        float v3303 = WaveReadLaneFirst(v3302);
        v3304 = asuint(v3303);
        uint v3305 = (v487 + 16u);
        uint v3306 = min(v3305, 2147483584u);
        float4 v3307 = asfloat(h_ByteAddressBuffer(v488).Load4(v3306));
        float v3308 = v3307.z;
        float v3309 = WaveReadLaneFirst(v3308);
        v3310 = asuint(v3309);
        bool v3311 = (v3304 == 0u);
        bool v3312 = (v3310 == 0u);
        bool v3313 = (v3312 || v3311);
        if (v3313) {
            _t332 = 3489u;
        } else {
            _t332 = 3314u;
        }
    }
    if (_t332 == 3314u)
    {
        uint v3315 = (v3304 * 48u);
        bool v3316 = (v3310 == 2u);
        bool v3317 = (v3310 == 3u);
        float v3324 = WaveReadLaneFirst(asfloat(h_t252_8));
        uint v3325 = asuint(v3324);
        uint v3326 = min(v3325, NULL_SLOT);
        float4 v3331 = h_Texture2D_float4(v3326).Sample(s2, float2(v15, v17));
        float v3332 = v3331.x;
        float v3333 = v3331.y;
        float v3334 = v3331.z;
        float v3335 = (v3316 ? v3333 : v3332);
        uint v3336 = (v3315 + 32u);
        float v3343 = WaveReadLaneFirst(asfloat(h_t252_5));
        uint v3344 = asuint(v3343);
        uint v3345 = (v3344 >> 31u);
        bool v3346 = (v3345 != 0u);
        uint v3347 = (v3346 ? HEAP_VIEW_SLOT : v3344);
        uint v3348 = (v3344 << 4u);
        uint v3349 = min(v3347, NULL_SLOT);
        float v3357 = WaveReadLaneFirst(asfloat(h_t253_17));
        uint v3358 = asuint(v3357);
        uint v3359 = (v3346 ? v3348 : v3358);
        uint v3360 = (v3315 + v3359);
        bool v3361 = (v3360 < v3359);
        uint v3362 = (v3361 ? v3315 : v3360);
        uint v3363 = min(v3362, 2147483584u);
        float4 _cl19 = asfloat(h_ByteAddressBuffer(v3349).Load4(v3363));
        float v3365 = _cl19.x;
        float v3366 = WaveReadLaneFirst(v3365);
        uint v3367 = asuint(v3366);
        float v3374 = _cl19.y;
        float v3375 = WaveReadLaneFirst(v3374);
        uint v3376 = asuint(v3375);
        float v3383 = _cl19.z;
        float v3384 = WaveReadLaneFirst(v3383);
        uint v3385 = asuint(v3384);
        float v3392 = _cl19.w;
        float v3393 = WaveReadLaneFirst(v3392);
        uint v3394 = asuint(v3393);
        uint v3395 = (v3315 + 16u);
        uint v3396 = (v3395 + v3359);
        bool v3397 = (v3396 < v3359);
        uint v3398 = (v3397 ? v3395 : v3396);
        uint v3399 = min(v3398, 2147483584u);
        float4 _cl20 = asfloat(h_ByteAddressBuffer(v3349).Load4(v3399));
        float v3401 = _cl20.x;
        float v3402 = WaveReadLaneFirst(v3401);
        uint v3403 = asuint(v3402);
        float v3410 = _cl20.y;
        float v3411 = WaveReadLaneFirst(v3410);
        uint v3412 = asuint(v3411);
        float v3419 = _cl20.z;
        float v3420 = WaveReadLaneFirst(v3419);
        uint v3421 = asuint(v3420);
        float v3428 = _cl20.w;
        float v3429 = WaveReadLaneFirst(v3428);
        uint v3430 = asuint(v3429);
        uint v3431 = (v3336 + v3359);
        bool v3432 = (v3431 < v3359);
        uint v3433 = (v3432 ? v3336 : v3431);
        uint v3434 = min(v3433, 2147483584u);
        float4 _cl21 = asfloat(h_ByteAddressBuffer(v3349).Load4(v3434));
        float v3436 = _cl21.x;
        float v3437 = WaveReadLaneFirst(v3436);
        float v3444 = _cl21.y;
        float v3445 = WaveReadLaneFirst(v3444);
        float v3452 = _cl21.z;
        float v3453 = WaveReadLaneFirst(v3452);
        float v3460 = _cl21.w;
        float v3461 = WaveReadLaneFirst(v3460);
        float v3462 = (v3317 ? v3334 : v3335);
        float v3463 = mad(v3462, 2.0f, -1.0f);
        float v3464 = mad(v3463, v3375, v3384);
        float v3465 = saturate(v3464);
        float v3466 = mad(v3463, v3429, v3437);
        float v3467 = saturate(v3466);
        float v3468 = (asfloat(0x80000000u) - v3402);
        float v3469 = mad(v3463, v3468, v3411);
        float v3470 = saturate(v3469);
        float v3471 = mad(v3366, v3465, v3294);
        float v3472 = abs(v3463);
        float v3473 = (1.0f - v3472);
        float v3474 = (asfloat(0x80000000u) - v3453);
        float v3475 = mad(v3463, v3474, v3461);
        float v3476 = saturate(v3475);
        float v3477 = asfloat(v3295);
        float v3478 = mad(v3420, v3467, v3477);
        float v3479 = (asfloat(0x80000000u) - v3470);
        float v3480 = mad(v3479, v3393, v3471);
        float v3485 = (v3473 * v3292);
        float v3486 = (asfloat(0x80000000u) - v3476);
        float v3487 = mad(v3486, v3445, v3478);
        uint v3488 = asuint(v3487);
        uint _t459 = v3336;
        uint _t460 = v3367;
        uint _t461 = v3376;
        uint _t462 = v3385;
        uint _t463 = v3394;
        uint _t464 = v3403;
        uint _t465 = v3412;
        uint _t466 = v3421;
        uint _t467 = v3430;
        float _t468 = v3485;
        float _t469 = v3480;
        uint _t470 = v3488;
        v3491 = _t459;
        v3492 = _t460;
        v3493 = _t461;
        v3494 = _t462;
        v3495 = _t463;
        v3496 = _t464;
        v3497 = _t465;
        v3498 = _t466;
        v3499 = _t467;
        v3500 = _t468;
        v3501 = _t469;
        v3502 = _t470;
        _t332 = 3490u;
    }
    if (_t332 == 3489u)
    {
        uint _t471 = v3310;
        uint _t472 = 0u;
        uint _t473 = 0u;
        uint _t474 = 0u;
        uint _t475 = 0u;
        uint _t476 = v3288;
        uint _t477 = v3289;
        uint _t478 = v3290;
        uint _t479 = v3291;
        float _t480 = v3292;
        float _t481 = v3294;
        uint _t482 = v3295;
        v3491 = _t471;
        v3492 = _t472;
        v3493 = _t473;
        v3494 = _t474;
        v3495 = _t475;
        v3496 = _t476;
        v3497 = _t477;
        v3498 = _t478;
        v3499 = _t479;
        v3500 = _t480;
        v3501 = _t481;
        v3502 = _t482;
        _t332 = 3490u;
    }
    if (_t332 == 3490u)
    {
        float v3503 = saturate(v1562);
        float v3505 = (asfloat(0x80000000u) - v1562);
        float v3506 = saturate(v3505);
        uint v3507 = (v2728 & 32u);
        bool v3508 = (v3507 == 0u);
        float v3509 = asfloat(v3502);
        float v3516 = max(v3509, v3503);
        float v3517 = (v3516 - v3506);
        float v3518 = (asfloat(0x80000000u) - v3517);
        float v3519 = saturate(v3518);
        v3520 = saturate(v3517);
        float v3521 = (v2846 ? v2696 : v2863);
        float v3522 = mad(v3519, 0.5f, v3521);
        v3523 = saturate(v3522);
        if (v3508) {
            _t332 = 3948u;
        } else {
            _t332 = 3524u;
        }
    }
    if (_t332 == 3524u)
    {
        uint v3528 = (v2720 + 16u);
        float4 v3529 = float4(asfloat(h_ByteAddressBuffer(v2710).Load(v3528)), 0.0f, 0.0f, 0.0f);
        float v3530 = v3529.x;
        float v3531 = WaveReadLaneFirst(v3530);
        v3532 = asuint(v3531);
        v3533 = (v3532 >> 28u);
        bool v3534 = (v3533 == 0u);
        if (v3534) {
            _t332 = 3948u;
        } else {
            _t332 = 3535u;
        }
    }
    if (_t332 == 3535u)
    {
        v3536 = ((v3532 >> 16u) & 4095u);
        uint v3537 = (v3532 & 65535u);
        uint _t483 = 0u;
        uint _t484 = v3537;
        uint _t485 = 0u;
        uint _t486 = v2516;
        uint _t487 = v2517;
        float _t488 = v374;
        float _t489 = 0.0f;
        float _t490 = 0.0f;
        float _t491 = v3500;
        float _t492 = v3293;
        float _t493 = v3520;
        float _t494 = v3501;
        v3539 = _t483;
        v3540 = _t484;
        v3541 = _t485;
        v3542 = _t486;
        v3543 = _t487;
        v3544 = _t488;
        v3545 = _t489;
        v3546 = _t490;
        v3547 = _t491;
        v3548 = _t492;
        v3549 = _t493;
        v3550 = _t494;
        _t332 = 3538u;
    }
    if (_t332 == 3538u)
    {
        uint _t495 = 0u;
        for (;;)
        {
            uint v3551 = (v3540 + 64u);
            uint v3552 = (v3540 + v2720);
            bool v3553 = (v3552 < v2720);
            uint v3554 = (v3553 ? v3540 : v3552);
            uint v3555 = min(v3554, 2147483584u);
            float4 _cl22 = asfloat(h_ByteAddressBuffer(v2710).Load4(v3555));
            v3557 = _cl22.x;
            v3558 = asuint(v3557);
            v3565 = _cl22.y;
            v3566 = asuint(v3565);
            v3573 = _cl22.z;
            v3574 = asuint(v3573);
            v3581 = _cl22.w;
            v3582 = asuint(v3581);
            uint v3583 = (v3540 + 16u);
            uint v3584 = (v3583 + v2720);
            bool v3585 = (v3584 < v2720);
            uint v3586 = (v3585 ? v3583 : v3584);
            uint v3587 = min(v3586, 2147483584u);
            float4 _cl23 = asfloat(h_ByteAddressBuffer(v2710).Load4(v3587));
            v3589 = _cl23.x;
            v3590 = asuint(v3589);
            v3597 = _cl23.y;
            v3598 = asuint(v3597);
            v3605 = _cl23.z;
            v3606 = asuint(v3605);
            v3613 = _cl23.w;
            v3614 = asuint(v3613);
            uint v3615 = (v3540 + 32u);
            uint v3616 = (v3615 + v2720);
            bool v3617 = (v3616 < v2720);
            uint v3618 = (v3617 ? v3615 : v3616);
            uint v3619 = min(v3618, 2147483584u);
            float4 _cl24 = asfloat(h_ByteAddressBuffer(v2710).Load4(v3619));
            v3621 = _cl24.x;
            float v3628 = _cl24.y;
            float v3635 = _cl24.z;
            v3642 = _cl24.w;
            v3643 = asuint(v3642);
            uint v3644 = (v3540 + 48u);
            uint v3645 = (v3644 + v2720);
            bool v3646 = (v3645 < v2720);
            uint v3647 = (v3646 ? v3644 : v3645);
            uint v3648 = min(v3647, 2147483584u);
            float4 _cl25 = asfloat(h_ByteAddressBuffer(v2710).Load4(v3648));
            v3650 = _cl25.x;
            v3651 = asuint(v3650);
            v3658 = _cl25.y;
            v3665 = _cl25.z;
            v3672 = _cl25.w;
            uint v3673 = (v3551 + v2720);
            bool v3674 = (v3673 < v2720);
            uint v3675 = (v3674 ? v3551 : v3673);
            uint v3676 = min(v3675, 2147483584u);
            float4 _cl26 = asfloat(h_ByteAddressBuffer(v2710).Load4(v3676));
            v3678 = _cl26.x;
            v3685 = _cl26.y;
            float v3692 = _cl26.z;
            v3693 = asuint(v3692);
            float v3700 = _cl26.w;
            v3701 = asuint(v3700);
            uint v3702 = (v3540 + 80u);
            uint v3703 = (v3702 + v2720);
            bool v3704 = (v3703 < v2720);
            uint v3705 = (v3704 ? v3702 : v3703);
            uint v3706 = min(v3705, 2147483584u);
            float3 _cl27 = asfloat(h_ByteAddressBuffer(v2710).Load3(v3706));
            float v3708 = _cl27.x;
            v3709 = asuint(v3708);
            float v3716 = _cl27.y;
            v3717 = asuint(v3716);
            float v3724 = _cl27.z;
            v3725 = asuint(v3724);
            float v3730 = (v3658 * v17);
            float v3734 = (v3665 * v17);
            bool v3735 = (v3701 == 0u);
            float v3736 = (asfloat(0x80000000u) - v3730);
            float v3737 = mad(v3665, v15, v3736);
            float v3738 = mad(v3658, v15, v3734);
            v3739 = mad(v3642, v3737, v3628);
            v3740 = mad(v3650, v3738, v3635);
            if (v3735) {
                _t495 = 3749u;
            } else {
                _t495 = 3741u;
            }
            if (_t495 == 3741u)
            {
                uint v3742 = (v3701 << 5u);
                uint v3743 = (v3742 >> 5u);
                uint v3744 = min(v3743, TITLE_LIMIT);
                float4 v3747 = h_Texture2D_float4(v3744).Sample(s0, float2(v3739, v3740));
                float v3748 = v3747.x;
                uint _t496 = 0u;
                uint _t497 = 0u;
                float _t498 = v3748;
                v3751 = _t496;
                v3752 = _t497;
                v3753 = _t498;
                _t495 = 3750u;
            }
            if (_t495 == 3749u)
            {
                uint _t499 = v3542;
                uint _t500 = v3543;
                float _t501 = 1.0f;
                v3751 = _t499;
                v3752 = _t500;
                v3753 = _t501;
                _t495 = 3750u;
            }
            if (_t495 == 3750u)
            {
                bool v3754 = (v3693 == 0u);
                if (v3754) {
                    _t495 = 3765u;
                } else {
                    _t495 = 3755u;
                }
            }
            if (_t495 == 3755u)
            {
                uint v3756 = (v3693 << 5u);
                uint v3757 = (v3756 >> 5u);
                uint v3758 = min(v3757, TITLE_LIMIT);
                float4 v3763 = h_Texture2D_float4(v3758).Sample(s2, float2(v15, v17));
                float v3764 = v3763.x;
                uint _t502 = 0u;
                uint _t503 = 0u;
                float _t504 = v3764;
                v3767 = _t502;
                v3768 = _t503;
                v3769 = _t504;
                _t495 = 3766u;
            }
            if (_t495 == 3765u)
            {
                uint _t505 = v3751;
                uint _t506 = v3752;
                float _t507 = 1.0f;
                v3767 = _t505;
                v3768 = _t506;
                v3769 = _t507;
                _t495 = 3766u;
            }
            if (_t495 == 3766u)
            {
                float v3774 = (v3769 * v3589);
                float v3775 = saturate(v3774);
                float v3780 = (v3753 * v3581);
                float v3781 = saturate(v3780);
                uint v3782 = (v3566 | v3558);
                uint v3783 = (v3782 | v3574);
                v3788 = (v3597 * v3775);
                float v3789 = log2(v3775);
                bool v3790 = (v3783 == 0u);
                float v3791 = (v3613 * v3789);
                bool v3792 = (v3613 == 0.0f);
                bool v3793 = (v3789 == 0.0f);
                bool v3794 = (v3792 || v3793);
                float v3795 = (v3794 ? 0.0f : v3791);
                float v3796 = exp2(v3795);
                float v3797 = (v3621 + v3796);
                float v3798 = (1.0f - v3797);
                float v3799 = saturate(v3798);
                float v3800 = (1.0f / v3799);
                float v3801 = (v3781 * v3800);
                bool v3802 = (v3781 == 0.0f);
                bool v3803 = (v3800 == 0.0f);
                bool v3804 = (v3802 || v3803);
                float v3805 = (v3804 ? 0.0f : v3801);
                float v3806 = saturate(v3805);
                float v3811 = (v3685 * v3788);
                float v3812 = mad(v3811, v3806, v3678);
                bool v3813 = (v3672 <= v3812);
                v3814 = (v3813 ? v3812 : 0.0f);
                if (v3790) {
                    _t495 = 3831u;
                } else {
                    _t495 = 3815u;
                }
            }
            if (_t495 == 3815u)
            {
                float v3816 = (v3501 - v3550);
                float v3817 = (v3293 - v3548);
                float v3818 = (v3520 - v3549);
                float v3819 = (1.0f - v3814);
                float v3820 = (v3557 + v3816);
                float v3821 = (v3565 + v3817);
                float v3822 = (v3573 + v3818);
                float v3827 = (v3819 * v3547);
                float v3828 = mad(v3814, v3820, v3550);
                float v3829 = mad(v3814, v3821, v3548);
                float v3830 = mad(v3814, v3822, v3549);
                float _t508 = v3827;
                float _t509 = v3829;
                float _t510 = v3830;
                float _t511 = v3828;
                v3833 = _t508;
                v3834 = _t509;
                v3835 = _t510;
                v3836 = _t511;
                _t495 = 3832u;
            }
            if (_t495 == 3831u)
            {
                float _t512 = v3547;
                float _t513 = v3548;
                float _t514 = v3549;
                float _t515 = v3550;
                v3833 = _t512;
                v3834 = _t513;
                v3835 = _t514;
                v3836 = _t515;
                _t495 = 3832u;
            }
            if (_t495 == 3832u)
            {
                uint v3837 = (1u & v3725);
                bool v3838 = (v3837 == 1u);
                bool v3839 = (v3709 == 0u);
                v3840 = (v3838 ? v3788 : v3814);
                if (v3839) {
                    _t495 = 3850u;
                } else {
                    _t495 = 3841u;
                }
            }
            if (_t495 == 3841u)
            {
                uint v3842 = (v3709 << 5u);
                uint v3843 = (v3842 >> 5u);
                uint v3844 = min(v3843, TITLE_LIMIT);
                float4 v3847 = h_Texture2D_float4(v3844).Sample(s0, float2(v3739, v3740));
                float v3848 = v3847.x;
                float v3849 = v3847.y;
                uint _t516 = 0u;
                uint _t517 = 12582912u;
                uint _t518 = 407896064u;
                uint _t519 = 0u;
                uint _t520 = 0u;
                uint _t521 = 0u;
                float _t522 = v3848;
                float _t523 = v3849;
                v3852 = _t516;
                v3853 = _t517;
                v3854 = _t518;
                v3855 = _t519;
                v3856 = _t520;
                v3857 = _t521;
                v3858 = _t522;
                v3859 = _t523;
                _t495 = 3851u;
            }
            if (_t495 == 3850u)
            {
                uint _t524 = v3558;
                uint _t525 = v3566;
                uint _t526 = v3574;
                uint _t527 = v3582;
                uint _t528 = v3767;
                uint _t529 = v3768;
                float _t530 = 0.5f;
                float _t531 = 0.5f;
                v3852 = _t524;
                v3853 = _t525;
                v3854 = _t526;
                v3855 = _t527;
                v3856 = _t528;
                v3857 = _t529;
                v3858 = _t530;
                v3859 = _t531;
                _t495 = 3851u;
            }
            if (_t495 == 3851u)
            {
                uint v3860 = (2147483648u & v3643);
                uint v3861 = (1065353216u | v3860);
                bool v3862 = (v3642 < 0.0f);
                bool v3863 = (v3642 > 0.0f);
                bool v3864 = (v3862 || v3863);
                uint v3865 = (2147483648u & v3651);
                uint v3866 = (1065353216u | v3865);
                float v3867 = mad(v3858, 2.0f, -1.0f);
                float v3872 = (v3605 * v3840);
                float v3873 = mad(v3859, 2.0f, -1.0f);
                uint v3874 = (v3864 ? v3861 : 0u);
                bool v3875 = (v3650 < 0.0f);
                bool v3876 = (v3650 > 0.0f);
                bool v3877 = (v3875 || v3876);
                bool v3878 = (v3717 == 0u);
                float v3883 = (v3872 * v3867);
                float v3887 = (v3872 * v3873);
                uint v3888 = (v3877 ? v3866 : 0u);
                float v3889 = asfloat(v3874);
                float v3894 = (v3883 * v3889);
                float v3895 = asfloat(v3888);
                float v3900 = (v3887 * v3895);
                float v3901 = (asfloat(0x80000000u) - v3894);
                float v3902 = mad(v3901, v3658, v3545);
                float v3903 = mad(v3658, v3900, v3546);
                v3904 = mad(v3665, v3900, v3902);
                v3905 = mad(v3665, v3894, v3903);
                if (v3878) {
                    _t495 = 3928u;
                } else {
                    _t495 = 3906u;
                }
            }
            if (_t495 == 3906u)
            {
                uint v3907 = (v3717 << 5u);
                uint v3908 = (v3907 >> 5u);
                uint v3909 = min(v3908, TITLE_LIMIT);
                uint4 v3912 = uint4(0u, 0u, 0u, 0u);
                h_Texture2D_float4(v3909).GetDimensions(0u, v3912.x, v3912.y, v3912.w);
                uint v3913 = v3912.x;
                uint v3914 = v3912.y;
                uint v3915 = v3912.w;
                uint v3916 = (v3913 - 1u);
                uint v3917 = (v3914 - 1u);
                uint v3918 = (v3915 - 1u);
                uint v3919 = (v3916 << 30u);
                uint v3920 = (v3916 >> 2u);
                uint v3921 = (v3920 & 16383u);
                uint v3922 = (v3917 << 14u);
                uint v3923 = (v3921 | v3922);
                uint v3924 = (v3918 << 16u);
                uint v3925 = (2415923116u | v3924);
                float4 v3926 = h_Texture2D_float4(v3909).Sample(s0, float2(v3739, v3740));
                float v3927 = v3926.x;
                uint _t532 = 0u;
                uint _t533 = v3919;
                uint _t534 = v3923;
                uint _t535 = v3925;
                uint _t536 = 0u;
                uint _t537 = 0u;
                uint _t538 = 0u;
                uint _t539 = 0u;
                float _t540 = v3927;
                v3930 = _t532;
                v3931 = _t533;
                v3932 = _t534;
                v3933 = _t535;
                v3934 = _t536;
                v3935 = _t537;
                v3936 = _t538;
                v3937 = _t539;
                v3938 = _t540;
                _t495 = 3929u;
            }
            if (_t495 == 3928u)
            {
                uint _t541 = v3852;
                uint _t542 = v3853;
                uint _t543 = v3854;
                uint _t544 = v3855;
                uint _t545 = v3590;
                uint _t546 = v3598;
                uint _t547 = v3606;
                uint _t548 = v3614;
                float _t549 = v3544;
                v3930 = _t541;
                v3931 = _t542;
                v3932 = _t543;
                v3933 = _t544;
                v3934 = _t545;
                v3935 = _t546;
                v3936 = _t547;
                v3937 = _t548;
                v3938 = _t549;
                _t495 = 3929u;
            }
            if (_t495 == 3929u)
            {
                float v3939 = (v3938 - v3544);
                v3940 = (v3541 + 1u);
                bool v3941 = (v3940 == v3533);
                v3942 = mad(v3939, v3814, v3544);
                if (v3941) {
                    break;
                } else {
                    _t495 = 3943u;
                }
            }
            if (_t495 == 3943u)
            {
                uint v3944 = (v3540 + v3536);
                uint v3945 = (v3539 + 1u);
                bool v3946 = (v3945 < 16384u);
                if (v3946) {
                    uint _t550 = v3945;
                    uint _t551 = v3944;
                    uint _t552 = v3940;
                    uint _t553 = v3856;
                    uint _t554 = v3857;
                    float _t555 = v3942;
                    float _t556 = v3904;
                    float _t557 = v3905;
                    float _t558 = v3833;
                    float _t559 = v3834;
                    float _t560 = v3835;
                    float _t561 = v3836;
                    v3539 = _t550;
                    v3540 = _t551;
                    v3541 = _t552;
                    v3542 = _t553;
                    v3543 = _t554;
                    v3544 = _t555;
                    v3545 = _t556;
                    v3546 = _t557;
                    v3547 = _t558;
                    v3548 = _t559;
                    v3549 = _t560;
                    v3550 = _t561;
                    continue;
                } else {
                    if (true) discard;
                    return _out;
                }
            }
        }
        _t332 = 3947u;
    }
    if (_t332 == 3947u)
    {
        uint _t562 = v3536;
        uint _t563 = v3540;
        uint _t564 = v3930;
        uint _t565 = v3931;
        uint _t566 = v3932;
        uint _t567 = v3933;
        uint _t568 = v3934;
        uint _t569 = v3935;
        uint _t570 = v3936;
        uint _t571 = v3937;
        uint _t572 = v3856;
        uint _t573 = v3857;
        float _t574 = v3942;
        float _t575 = v3904;
        float _t576 = v3905;
        float _t577 = v3833;
        float _t578 = v3834;
        float _t579 = v3835;
        float _t580 = v3836;
        v3950 = _t562;
        v3951 = _t563;
        v3952 = _t564;
        v3953 = _t565;
        v3954 = _t566;
        v3955 = _t567;
        v3956 = _t568;
        v3957 = _t569;
        v3958 = _t570;
        v3959 = _t571;
        v3960 = _t572;
        v3961 = _t573;
        v3962 = _t574;
        v3963 = _t575;
        v3964 = _t576;
        v3965 = _t577;
        v3966 = _t578;
        v3967 = _t579;
        v3968 = _t580;
        _t332 = 3949u;
    }
    if (_t332 == 3948u)
    {
        uint _t581 = v3491;
        uint _t582 = v3287;
        uint _t583 = v3492;
        uint _t584 = v3493;
        uint _t585 = v3494;
        uint _t586 = v3495;
        uint _t587 = v3496;
        uint _t588 = v3497;
        uint _t589 = v3498;
        uint _t590 = v3499;
        uint _t591 = v2516;
        uint _t592 = v2517;
        float _t593 = v374;
        float _t594 = 0.0f;
        float _t595 = 0.0f;
        float _t596 = v3500;
        float _t597 = v3293;
        float _t598 = v3520;
        float _t599 = v3501;
        v3950 = _t581;
        v3951 = _t582;
        v3952 = _t583;
        v3953 = _t584;
        v3954 = _t585;
        v3955 = _t586;
        v3956 = _t587;
        v3957 = _t588;
        v3958 = _t589;
        v3959 = _t590;
        v3960 = _t591;
        v3961 = _t592;
        v3962 = _t593;
        v3963 = _t594;
        v3964 = _t595;
        v3965 = _t596;
        v3966 = _t597;
        v3967 = _t598;
        v3968 = _t599;
        _t332 = 3949u;
    }
    if (_t332 == 3949u)
    {
        v3969 = (v3968 - v2524);
        v3970 = (v3967 - v2525);
        bool v3971 = (v2806 < v3966);
        bool v3972 = (v2806 > v3966);
        bool v3973 = (v3971 || v3972);
        bool v3974 = (v2790 < v3969);
        bool v3975 = (v2790 > v3969);
        bool v3976 = (v3974 || v3975);
        bool v3977 = (v2798 < v3970);
        bool v3978 = (v2798 > v3970);
        bool v3979 = (v3977 || v3978);
        bool v3980 = (v3973 != true);
        bool v3981 = (v3976 ? false : v3980);
        bool v3982 = (v3979 ? false : v3981);
        if (v3982) {
            _t332 = 4021u;
        } else {
            _t332 = 3983u;
        }
    }
    if (_t332 == 3983u)
    {
        float v3990 = WaveReadLaneFirst(asfloat(h_t252_9));
        uint v3991 = asuint(v3990);
        uint v3992 = min(v3991, NULL_SLOT);
        uint4 v3995 = uint4(0u, 0u, 0u, 0u);
        h_Texture3D_float4(v3992).GetDimensions(0u, v3995.x, v3995.y, v3995.z, v3995.w);
        uint v3996 = v3995.x;
        uint v3997 = v3995.y;
        uint v3998 = v3995.z;
        uint v3999 = v3995.w;
        uint v4000 = (v3996 - 1u);
        uint v4001 = (v3997 - 1u);
        uint v4002 = (v3998 - 1u);
        uint v4003 = (v3999 - 1u);
        uint v4004 = (v4000 << 30u);
        uint v4005 = (v4000 >> 2u);
        uint v4006 = (v4005 & 16383u);
        uint v4007 = (v4001 << 14u);
        uint v4008 = (v4006 | v4007);
        uint v4009 = (v4003 << 16u);
        uint v4010 = (2684358572u | v4009);
        float v4011 = (v3969 + v3969);
        float v4012 = saturate(v4011);
        float v4013 = saturate(v3966);
        float v4014 = saturate(v3970);
        float4 v4017 = h_Texture3D_float4(v3992).Sample(s2, float3(v4012, v4013, v4014));
        float v4018 = v4017.x;
        float v4019 = v4017.y;
        float v4020 = v4017.z;
        uint _t600 = 0u;
        uint _t601 = v4004;
        uint _t602 = v4008;
        uint _t603 = v4010;
        uint _t604 = v4002;
        uint _t605 = 0u;
        uint _t606 = 0u;
        uint _t607 = 0u;
        float _t608 = v4018;
        float _t609 = v4019;
        float _t610 = v4020;
        v4023 = _t600;
        v4024 = _t601;
        v4025 = _t602;
        v4026 = _t603;
        v4027 = _t604;
        v4028 = _t605;
        v4029 = _t606;
        v4030 = _t607;
        v4031 = _t608;
        v4032 = _t609;
        v4033 = _t610;
        _t332 = 4022u;
    }
    if (_t332 == 4021u)
    {
        uint _t611 = v3952;
        uint _t612 = v3953;
        uint _t613 = v3954;
        uint _t614 = v3955;
        uint _t615 = v3956;
        uint _t616 = v3957;
        uint _t617 = v3958;
        uint _t618 = v3959;
        float _t619 = v2783;
        float _t620 = v2814;
        float _t621 = v2822;
        v4023 = _t611;
        v4024 = _t612;
        v4025 = _t613;
        v4026 = _t614;
        v4027 = _t615;
        v4028 = _t616;
        v4029 = _t617;
        v4030 = _t618;
        v4031 = _t619;
        v4032 = _t620;
        v4033 = _t621;
        _t332 = 4022u;
    }
    if (_t332 == 4022u)
    {
        float v4036 = (0.715399981f * v4032);
        bool v4037 = (v2806 < v3293);
        bool v4038 = (v2806 > v3293);
        bool v4039 = (v4037 || v4038);
        bool v4040 = (v2790 < v3501);
        bool v4041 = (v2790 > v3501);
        bool v4042 = (v4040 || v4041);
        bool v4043 = (v2798 < v3520);
        bool v4044 = (v2798 > v3520);
        bool v4045 = (v4043 || v4044);
        float v4046 = mad(0.212500006f, v4031, v4036);
        float v4047 = mad(0.0720999986f, v4033, v4046);
        float v4048 = (v4047 - v4033);
        float v4049 = (v4047 - v4032);
        float v4050 = (v4047 - v4031);
        float v4051 = mad(v4048, v3523, v4033);
        float v4052 = mad(v4049, v3523, v4032);
        v4053 = mad(v4050, v3523, v4031);
        float v4054 = (v4051 * v2829);
        bool v4055 = (v4051 == 0.0f);
        v4056 = (v2829 == 0.0f);
        bool v4057 = (v4055 || v4056);
        v4058 = (v4057 ? 0.0f : v4054);
        float v4059 = (v4052 * v2837);
        bool v4060 = (v4052 == 0.0f);
        v4061 = (v2837 == 0.0f);
        bool v4062 = (v4060 || v4061);
        v4063 = (v4062 ? 0.0f : v4059);
        float v4064 = (v4053 * v2842);
        bool v4065 = (v4053 == 0.0f);
        v4066 = (v2842 == 0.0f);
        bool v4067 = (v4065 || v4066);
        v4068 = (v4067 ? 0.0f : v4064);
        bool v4069 = (v4039 != true);
        bool v4070 = (v4042 ? false : v4069);
        bool v4071 = (v4045 ? false : v4070);
        if (v4071) {
            _t332 = 4109u;
        } else {
            _t332 = 4072u;
        }
    }
    if (_t332 == 4072u)
    {
        float v4079 = WaveReadLaneFirst(asfloat(h_t252_9));
        uint v4080 = asuint(v4079);
        uint v4081 = min(v4080, NULL_SLOT);
        uint4 v4084 = uint4(0u, 0u, 0u, 0u);
        h_Texture3D_float4(v4081).GetDimensions(0u, v4084.x, v4084.y, v4084.z, v4084.w);
        uint v4085 = v4084.x;
        uint v4086 = v4084.y;
        uint v4087 = v4084.z;
        uint v4088 = v4084.w;
        uint v4089 = (v4085 - 1u);
        uint v4090 = (v4086 - 1u);
        uint v4091 = (v4087 - 1u);
        uint v4092 = (v4088 - 1u);
        uint v4093 = (v4089 << 30u);
        uint v4094 = (v4089 >> 2u);
        uint v4095 = (v4094 & 16383u);
        uint v4096 = (v4090 << 14u);
        uint v4097 = (v4095 | v4096);
        uint v4098 = (v4092 << 16u);
        uint v4099 = (2684358572u | v4098);
        float v4100 = (v3501 + v3501);
        float v4101 = saturate(v4100);
        float v4102 = saturate(v3293);
        float4 v4105 = h_Texture3D_float4(v4081).Sample(s2, float3(v4101, v4102, v3520));
        float v4106 = v4105.x;
        float v4107 = v4105.y;
        float v4108 = v4105.z;
        uint _t622 = 0u;
        uint _t623 = v4093;
        uint _t624 = v4097;
        uint _t625 = v4099;
        uint _t626 = v4091;
        uint _t627 = 0u;
        uint _t628 = 0u;
        uint _t629 = 0u;
        float _t630 = v4106;
        float _t631 = v4107;
        float _t632 = v4108;
        v4111 = _t622;
        v4112 = _t623;
        v4113 = _t624;
        v4114 = _t625;
        v4115 = _t626;
        v4116 = _t627;
        v4117 = _t628;
        v4118 = _t629;
        v4119 = _t630;
        v4120 = _t631;
        v4121 = _t632;
        _t332 = 4110u;
    }
    if (_t332 == 4109u)
    {
        uint _t633 = v4023;
        uint _t634 = v4024;
        uint _t635 = v4025;
        uint _t636 = v4026;
        uint _t637 = v4027;
        uint _t638 = v4028;
        uint _t639 = v4029;
        uint _t640 = v4030;
        float _t641 = v2783;
        float _t642 = v2814;
        float _t643 = v2822;
        v4111 = _t633;
        v4112 = _t634;
        v4113 = _t635;
        v4114 = _t636;
        v4115 = _t637;
        v4116 = _t638;
        v4117 = _t639;
        v4118 = _t640;
        v4119 = _t641;
        v4120 = _t642;
        v4121 = _t643;
        _t332 = 4110u;
    }
    if (_t332 == 4110u)
    {
        float v4124 = (0.715399981f * v4120);
        uint v4125 = (v2728 & 4u);
        bool v4126 = (v4125 == 0u);
        float v4127 = mad(0.212500006f, v4119, v4124);
        float v4128 = mad(0.0720999986f, v4121, v4127);
        float v4129 = (v4128 - v4119);
        float v4130 = (v4128 - v4120);
        float v4131 = (v4128 - v4121);
        float v4132 = mad(v4129, v3523, v4119);
        float v4133 = mad(v4130, v3523, v4120);
        float v4134 = mad(v4131, v3523, v4121);
        float v4135 = (v4132 * v2842);
        bool v4136 = (v4132 == 0.0f);
        bool v4137 = (v4136 || v4066);
        v4138 = (v4137 ? 0.0f : v4135);
        v4139 = asuint(v4138);
        float v4140 = (v4133 * v2837);
        bool v4141 = (v4133 == 0.0f);
        bool v4142 = (v4141 || v4061);
        v4143 = (v4142 ? 0.0f : v4140);
        v4144 = asuint(v4143);
        float v4145 = (v4134 * v2829);
        bool v4146 = (v4134 == 0.0f);
        bool v4147 = (v4146 || v4056);
        v4148 = (v4147 ? 0.0f : v4145);
        if (v4126) {
            _t332 = 4474u;
        } else {
            _t332 = 4149u;
        }
    }
    if (_t332 == 4149u)
    {
        uint v4153 = (v2720 + 20u);
        float4 v4154 = float4(asfloat(h_ByteAddressBuffer(v2710).Load(v4153)), 0.0f, 0.0f, 0.0f);
        float v4155 = v4154.x;
        float v4156 = WaveReadLaneFirst(v4155);
        v4157 = asuint(v4156);
        v4158 = (v4157 >> 28u);
        bool v4159 = (v4158 == 0u);
        if (v4159) {
            _t332 = 4473u;
        } else {
            _t332 = 4160u;
        }
    }
    if (_t332 == 4160u)
    {
        v4161 = ((v4157 >> 16u) & 4095u);
        uint v4162 = (v4157 & 65535u);
        uint _t644 = 0u;
        uint _t645 = v4162;
        uint _t646 = 0u;
        float _t647 = v3963;
        float _t648 = v3964;
        float _t649 = v4148;
        float _t650 = v4143;
        float _t651 = v4138;
        v4164 = _t644;
        v4165 = _t645;
        v4166 = _t646;
        v4167 = _t647;
        v4168 = _t648;
        v4169 = _t649;
        v4170 = _t650;
        v4171 = _t651;
        _t332 = 4163u;
    }
    if (_t332 == 4163u)
    {
        uint _t652 = 0u;
        for (;;)
        {
            uint v4172 = (v4165 + 48u);
            uint v4173 = (v4172 + v2720);
            bool v4174 = (v4173 < v2720);
            uint v4175 = (v4174 ? v4172 : v4173);
            uint v4176 = min(v4175, 2147483584u);
            float3 _cl31 = asfloat(h_ByteAddressBuffer(v2710).Load3(v4176));
            v4178 = _cl31.x;
            v4185 = _cl31.y;
            float v4192 = _cl31.z;
            v4193 = asuint(v4192);
            uint v4194 = (v4165 + v2720);
            bool v4195 = (v4194 < v2720);
            uint v4196 = (v4195 ? v4165 : v4194);
            uint v4197 = min(v4196, 2147483584u);
            float4 _cl28 = asfloat(h_ByteAddressBuffer(v2710).Load4(v4197));
            float v4199 = _cl28.x;
            v4200 = asuint(v4199);
            float v4207 = _cl28.y;
            v4208 = asuint(v4207);
            float v4215 = _cl28.z;
            v4216 = asuint(v4215);
            float v4223 = _cl28.w;
            v4224 = asuint(v4223);
            uint v4225 = (v4165 + 16u);
            uint v4226 = (v4225 + v2720);
            bool v4227 = (v4226 < v2720);
            uint v4228 = (v4227 ? v4225 : v4226);
            uint v4229 = min(v4228, 2147483584u);
            float4 _cl29 = asfloat(h_ByteAddressBuffer(v2710).Load4(v4229));
            v4231 = _cl29.x;
            v4232 = asuint(v4231);
            v4239 = _cl29.y;
            v4240 = asuint(v4239);
            float v4247 = _cl29.z;
            v4248 = asuint(v4247);
            v4255 = _cl29.w;
            v4256 = asuint(v4255);
            uint v4257 = (v4165 + 32u);
            uint v4258 = (v4257 + v2720);
            bool v4259 = (v4258 < v2720);
            uint v4260 = (v4259 ? v4257 : v4258);
            uint v4261 = min(v4260, 2147483584u);
            float4 _cl30 = asfloat(h_ByteAddressBuffer(v2710).Load4(v4261));
            float v4263 = _cl30.x;
            float v4270 = _cl30.y;
            v4277 = _cl30.z;
            v4278 = asuint(v4277);
            v4285 = _cl30.w;
            v4286 = asuint(v4285);
            float v4291 = (v4178 * v17);
            float v4295 = (v4185 * v17);
            uint v4296 = (v4248 & 255u);
            float v4297 = float(v4296);
            uint v4298 = (v4248 >> 8u);
            uint v4299 = (v4298 & 255u);
            float v4300 = float(v4299);
            bool v4301 = (v4208 == 0u);
            float v4302 = (asfloat(0x80000000u) - v4291);
            float v4303 = mad(v4185, v15, v4302);
            float v4304 = mad(v4178, v15, v4295);
            v4307 = (0.00392156886f * v4297);
            v4310 = (0.00392156886f * v4300);
            v4311 = mad(v4277, v4303, v4263);
            v4312 = mad(v4285, v4304, v4270);
            if (v4301) {
                _t652 = 4321u;
            } else {
                _t652 = 4313u;
            }
            if (_t652 == 4313u)
            {
                uint v4314 = (v4208 << 5u);
                uint v4315 = (v4314 >> 5u);
                uint v4316 = min(v4315, TITLE_LIMIT);
                float4 v4319 = h_Texture2D_float4(v4316).Sample(s0, float2(v4311, v4312));
                float v4320 = v4319.x;
                v4323 = v4320;
                _t652 = 4322u;
            }
            if (_t652 == 4321u)
            {
                v4323 = 1.0f;
                _t652 = 4322u;
            }
            if (_t652 == 4322u)
            {
                bool v4324 = (v4200 == 0u);
                if (v4324) {
                    _t652 = 4335u;
                } else {
                    _t652 = 4325u;
                }
            }
            if (_t652 == 4325u)
            {
                uint v4326 = (v4200 << 5u);
                uint v4327 = (v4326 >> 5u);
                uint v4328 = min(v4327, TITLE_LIMIT);
                float4 v4333 = h_Texture2D_float4(v4328).Sample(s2, float2(v15, v17));
                float v4334 = v4333.x;
                v4337 = v4334;
                _t652 = 4336u;
            }
            if (_t652 == 4335u)
            {
                v4337 = 1.0f;
                _t652 = 4336u;
            }
            if (_t652 == 4336u)
            {
                float v4342 = (v4337 * v4239);
                float v4343 = saturate(v4342);
                float v4344 = (1.0f - v4307);
                float v4349 = (v4323 * v4231);
                float v4350 = saturate(v4349);
                uint v4351 = (v4224 >> 24u);
                float v4352 = float(v4351);
                uint v4353 = (1u & v4193);
                v4358 = (v4310 * v4343);
                float v4359 = mad(v4307, v4138, v4344);
                float v4360 = mad(v4307, v4143, v4344);
                float v4361 = mad(v4307, v4148, v4344);
                uint v4362 = (v4224 & 255u);
                float v4363 = float(v4362);
                v4368 = (v4358 * v4350);
                float v4369 = (0.00392156886f * v4359);
                bool v4370 = (v4359 == 0.0f);
                float v4371 = (v4370 ? 0.0f : v4369);
                float v4372 = (0.00392156886f * v4360);
                bool v4373 = (v4360 == 0.0f);
                float v4374 = (v4373 ? 0.0f : v4372);
                uint v4375 = (v4224 >> 8u);
                uint v4376 = (v4375 & 255u);
                float v4377 = float(v4376);
                uint v4378 = (v4224 >> 16u);
                uint v4379 = (v4378 & 255u);
                float v4380 = float(v4379);
                float v4383 = (0.00392156886f * v4368);
                float v4384 = (asfloat(0x80000000u) - v4171);
                float v4385 = mad(v4371, v4363, v4384);
                float v4386 = (0.00392156886f * v4361);
                bool v4387 = (v4361 == 0.0f);
                float v4388 = (v4387 ? 0.0f : v4386);
                v4389 = (v4353 == 1u);
                float v4390 = (asfloat(0x80000000u) - v4170);
                float v4391 = mad(v4374, v4377, v4390);
                float v4396 = (v4383 * v4352);
                float v4397 = (asfloat(0x80000000u) - v4169);
                float v4398 = mad(v4388, v4380, v4397);
                bool v4399 = (v4216 == 0u);
                v4400 = mad(v4396, v4385, v4171);
                v4401 = mad(v4396, v4391, v4170);
                v4402 = mad(v4396, v4398, v4169);
                if (v4399) {
                    _t652 = 4412u;
                } else {
                    _t652 = 4403u;
                }
            }
            if (_t652 == 4403u)
            {
                uint v4404 = (v4216 << 5u);
                uint v4405 = (v4404 >> 5u);
                uint v4406 = min(v4405, TITLE_LIMIT);
                float4 v4409 = h_Texture2D_float4(v4406).Sample(s0, float2(v4311, v4312));
                float v4410 = v4409.x;
                float v4411 = v4409.y;
                uint _t653 = 0u;
                uint _t654 = 12582912u;
                uint _t655 = 407896064u;
                uint _t656 = 0u;
                float _t657 = v4410;
                float _t658 = v4411;
                v4414 = _t653;
                v4415 = _t654;
                v4416 = _t655;
                v4417 = _t656;
                v4418 = _t657;
                v4419 = _t658;
                _t652 = 4413u;
            }
            if (_t652 == 4412u)
            {
                uint _t659 = v4200;
                uint _t660 = v4208;
                uint _t661 = v4216;
                uint _t662 = v4224;
                float _t663 = 0.5f;
                float _t664 = 0.5f;
                v4414 = _t659;
                v4415 = _t660;
                v4416 = _t661;
                v4417 = _t662;
                v4418 = _t663;
                v4419 = _t664;
                _t652 = 4413u;
            }
            if (_t652 == 4413u)
            {
                uint v4420 = (2147483648u & v4278);
                uint v4421 = (1065353216u | v4420);
                bool v4422 = (v4277 < 0.0f);
                bool v4423 = (v4277 > 0.0f);
                bool v4424 = (v4422 || v4423);
                uint v4425 = (2147483648u & v4286);
                uint v4426 = (1065353216u | v4425);
                float v4427 = mad(v4418, 2.0f, -1.0f);
                float v4428 = mad(v4419, 2.0f, -1.0f);
                float v4429 = (v4389 ? v4358 : v4368);
                float v4434 = (v4255 * v4429);
                uint v4435 = (v4424 ? v4421 : 0u);
                bool v4436 = (v4285 < 0.0f);
                bool v4437 = (v4285 > 0.0f);
                bool v4438 = (v4436 || v4437);
                v4439 = (v4166 + 1u);
                float v4444 = (v4434 * v4428);
                v4448 = (v4434 * v4427);
                uint v4449 = (v4438 ? v4426 : 0u);
                bool v4450 = (v4439 == v4158);
                float v4451 = asfloat(v4435);
                v4456 = (v4448 * v4451);
                float v4457 = asfloat(v4449);
                v4462 = (v4444 * v4457);
                float v4463 = (asfloat(0x80000000u) - v4456);
                float v4464 = mad(v4463, v4178, v4167);
                float v4465 = mad(v4178, v4462, v4168);
                v4466 = mad(v4185, v4462, v4464);
                v4467 = mad(v4185, v4456, v4465);
                if (v4450) {
                    break;
                } else {
                    _t652 = 4468u;
                }
            }
            if (_t652 == 4468u)
            {
                uint v4469 = (v4165 + v4161);
                uint v4470 = (v4164 + 1u);
                bool v4471 = (v4470 < 16384u);
                if (v4471) {
                    uint _t665 = v4470;
                    uint _t666 = v4469;
                    uint _t667 = v4439;
                    float _t668 = v4466;
                    float _t669 = v4467;
                    float _t670 = v4402;
                    float _t671 = v4401;
                    float _t672 = v4400;
                    v4164 = _t665;
                    v4165 = _t666;
                    v4166 = _t667;
                    v4167 = _t668;
                    v4168 = _t669;
                    v4169 = _t670;
                    v4170 = _t671;
                    v4171 = _t672;
                    continue;
                } else {
                    if (true) discard;
                    return _out;
                }
            }
        }
        _t332 = 4472u;
    }
    if (_t332 == 4472u)
    {
        uint _t673 = v4158;
        uint _t674 = v4161;
        uint _t675 = v4414;
        uint _t676 = v4415;
        uint _t677 = v4416;
        uint _t678 = v4417;
        uint _t679 = v4232;
        uint _t680 = v4240;
        uint _t681 = v4248;
        uint _t682 = v4256;
        float _t683 = v4466;
        float _t684 = v4467;
        float _t685 = v4402;
        float _t686 = v4401;
        float _t687 = v4400;
        float _t688 = v4456;
        float _t689 = v4462;
        float _t690 = v4448;
        v4476 = _t673;
        v4477 = _t674;
        v4478 = _t675;
        v4479 = _t676;
        v4480 = _t677;
        v4481 = _t678;
        v4482 = _t679;
        v4483 = _t680;
        v4484 = _t681;
        v4485 = _t682;
        v4486 = _t683;
        v4487 = _t684;
        v4488 = _t685;
        v4489 = _t686;
        v4490 = _t687;
        v4491 = _t688;
        v4492 = _t689;
        v4493 = _t690;
        _t332 = 4475u;
    }
    if (_t332 == 4473u)
    {
        uint _t691 = v4158;
        uint _t692 = v3951;
        uint _t693 = v4111;
        uint _t694 = v4112;
        uint _t695 = v4113;
        uint _t696 = v4114;
        uint _t697 = v4115;
        uint _t698 = v4116;
        uint _t699 = v4117;
        uint _t700 = v4118;
        float _t701 = v3963;
        float _t702 = v3964;
        float _t703 = v4148;
        float _t704 = v4143;
        float _t705 = v4138;
        float _t706 = v3523;
        float _t707 = v3520;
        float _t708 = v4053;
        v4476 = _t691;
        v4477 = _t692;
        v4478 = _t693;
        v4479 = _t694;
        v4480 = _t695;
        v4481 = _t696;
        v4482 = _t697;
        v4483 = _t698;
        v4484 = _t699;
        v4485 = _t700;
        v4486 = _t701;
        v4487 = _t702;
        v4488 = _t703;
        v4489 = _t704;
        v4490 = _t705;
        v4491 = _t706;
        v4492 = _t707;
        v4493 = _t708;
        _t332 = 4475u;
    }
    if (_t332 == 4474u)
    {
        uint _t709 = v3950;
        uint _t710 = v3951;
        uint _t711 = v4111;
        uint _t712 = v4112;
        uint _t713 = v4113;
        uint _t714 = v4114;
        uint _t715 = v4115;
        uint _t716 = v4116;
        uint _t717 = v4117;
        uint _t718 = v4118;
        float _t719 = v3963;
        float _t720 = v3964;
        float _t721 = v4148;
        float _t722 = v4143;
        float _t723 = v4138;
        float _t724 = v3523;
        float _t725 = v3520;
        float _t726 = v4053;
        v4476 = _t709;
        v4477 = _t710;
        v4478 = _t711;
        v4479 = _t712;
        v4480 = _t713;
        v4481 = _t714;
        v4482 = _t715;
        v4483 = _t716;
        v4484 = _t717;
        v4485 = _t718;
        v4486 = _t719;
        v4487 = _t720;
        v4488 = _t721;
        v4489 = _t722;
        v4490 = _t723;
        v4491 = _t724;
        v4492 = _t725;
        v4493 = _t726;
        _t332 = 4475u;
    }
    if (_t332 == 4475u)
    {
        uint v4494 = (v2728 & 8u);
        bool v4495 = (v4494 == 0u);
        if (v4495) {
            _t332 = 4780u;
        } else {
            _t332 = 4496u;
        }
    }
    if (_t332 == 4496u)
    {
        uint v4500 = (v2720 + 24u);
        float4 v4501 = float4(asfloat(h_ByteAddressBuffer(v2710).Load(v4500)), 0.0f, 0.0f, 0.0f);
        float v4502 = v4501.x;
        float v4503 = WaveReadLaneFirst(v4502);
        v4504 = asuint(v4503);
        v4505 = (v4504 >> 28u);
        bool v4506 = (v4505 == 0u);
        if (v4506) {
            _t332 = 4779u;
        } else {
            _t332 = 4507u;
        }
    }
    if (_t332 == 4507u)
    {
        v4508 = ((v4504 >> 16u) & 4095u);
        uint v4509 = (v4504 & 65535u);
        uint _t727 = 0u;
        uint _t728 = v4476;
        uint _t729 = v4477;
        uint _t730 = v4478;
        uint _t731 = v4479;
        uint _t732 = v4480;
        uint _t733 = v4481;
        uint _t734 = v4482;
        uint _t735 = v4483;
        uint _t736 = v4484;
        uint _t737 = v4485;
        uint _t738 = v4509;
        uint _t739 = 0u;
        float _t740 = v4488;
        float _t741 = v4489;
        float _t742 = v4490;
        v4511 = _t727;
        v4512 = _t728;
        v4513 = _t729;
        v4514 = _t730;
        v4515 = _t731;
        v4516 = _t732;
        v4517 = _t733;
        v4518 = _t734;
        v4519 = _t735;
        v4520 = _t736;
        v4521 = _t737;
        v4522 = _t738;
        v4523 = _t739;
        v4524 = _t740;
        v4525 = _t741;
        v4526 = _t742;
        _t332 = 4510u;
    }
    if (_t332 == 4510u)
    {
        uint _t743 = 0u;
        for (;;)
        {
            uint v4527 = (v4522 + 40u);
            uint v4528 = (v4522 + v2720);
            bool v4529 = (v4528 < v2720);
            uint v4530 = (v4529 ? v4522 : v4528);
            uint v4531 = min(v4530, 2147483584u);
            float4 _cl32 = asfloat(h_ByteAddressBuffer(v2710).Load4(v4531));
            float v4533 = _cl32.x;
            uint v4534 = asuint(v4533);
            float v4541 = _cl32.y;
            v4542 = asuint(v4541);
            v4549 = _cl32.z;
            float v4556 = _cl32.w;
            uint v4557 = asuint(v4556);
            uint v4558 = (v4527 + v2720);
            bool v4559 = (v4558 < v2720);
            uint v4560 = (v4559 ? v4527 : v4558);
            uint v4561 = min(v4560, 2147483584u);
            float2 _cl33 = asfloat(h_ByteAddressBuffer(v2710).Load2(v4561));
            float v4563 = _cl33.x;
            v4564 = asuint(v4563);
            v4571 = _cl33.y;
            uint v4572 = (v4534 & 255u);
            float v4573 = float(v4572);
            uint v4574 = (v4534 >> 8u);
            uint v4575 = (v4574 & 255u);
            float v4576 = float(v4575);
            uint v4577 = (v4534 >> 16u);
            uint v4578 = (v4577 & 255u);
            float v4579 = float(v4578);
            uint v4580 = (v4557 & 255u);
            float v4581 = float(v4580);
            uint v4582 = (v4534 >> 24u);
            v4583 = float(v4582);
            v4586 = (0.00392156886f * v4573);
            v4589 = (0.00392156886f * v4576);
            v4592 = (0.00392156886f * v4579);
            v4595 = (0.00392156886f * v4581);
            uint v4596 = (v4557 >> 8u);
            uint v4597 = (v4596 & 255u);
            v4598 = float(v4597);
            bool v4599 = (v4564 == 0u);
            if (v4599) {
                _t743 = 4680u;
            } else {
                _t743 = 4600u;
            }
            if (_t743 == 4600u)
            {
                uint v4601 = (v4522 + 32u);
                uint v4602 = (v4564 << 5u);
                uint v4603 = (v4602 >> 5u);
                uint v4604 = min(v4603, TITLE_LIMIT);
                uint4 v4607 = uint4(0u, 0u, 0u, 0u);
                h_Texture2D_float4(v4604).GetDimensions(0u, v4607.x, v4607.y, v4607.w);
                uint v4608 = v4607.x;
                uint v4609 = v4607.y;
                uint v4610 = v4607.w;
                uint v4611 = (v4608 - 1u);
                uint v4612 = (v4609 - 1u);
                uint v4613 = (v4610 - 1u);
                uint v4614 = (v4611 << 30u);
                uint v4615 = (v4611 >> 2u);
                uint v4616 = (v4615 & 16383u);
                uint v4617 = (v4612 << 14u);
                uint v4618 = (v4616 | v4617);
                uint v4619 = (v4613 << 16u);
                uint v4620 = (2415923116u | v4619);
                uint v4621 = (v4601 + v2720);
                bool v4622 = (v4621 < v2720);
                uint v4623 = (v4622 ? v4601 : v4621);
                uint v4624 = min(v4623, 2147483584u);
                float2 _cl35 = asfloat(h_ByteAddressBuffer(v2710).Load2(v4624));
                float v4626 = _cl35.x;
                uint v4627 = asuint(v4626);
                float v4634 = _cl35.y;
                uint v4635 = asuint(v4634);
                uint v4636 = (v4522 + 16u);
                uint v4637 = (v4636 + v2720);
                bool v4638 = (v4637 < v2720);
                uint v4639 = (v4638 ? v4636 : v4637);
                uint v4640 = min(v4639, 2147483584u);
                float4 _cl34 = asfloat(h_ByteAddressBuffer(v2710).Load4(v4640));
                float v4642 = _cl34.x;
                float v4649 = _cl34.y;
                float v4656 = _cl34.z;
                float v4663 = _cl34.w;
                float v4668 = (v4634 * v17);
                float v4672 = (v4626 * v17);
                float v4673 = mad(v4626, v15, v4668);
                float v4674 = (asfloat(0x80000000u) - v4672);
                float v4675 = mad(v4634, v15, v4674);
                float v4676 = mad(v4663, v4673, v4649);
                float v4677 = mad(v4656, v4675, v4642);
                float4 v4678 = h_Texture2D_float4(v4604).Sample(s0, float2(v4677, v4676));
                float v4679 = v4678.x;
                uint _t744 = v4627;
                uint _t745 = v4635;
                uint _t746 = 0u;
                uint _t747 = v4614;
                uint _t748 = v4618;
                uint _t749 = v4620;
                uint _t750 = 0u;
                uint _t751 = 0u;
                uint _t752 = 0u;
                uint _t753 = 0u;
                float _t754 = v4679;
                v4682 = _t744;
                v4683 = _t745;
                v4684 = _t746;
                v4685 = _t747;
                v4686 = _t748;
                v4687 = _t749;
                v4688 = _t750;
                v4689 = _t751;
                v4690 = _t752;
                v4691 = _t753;
                v4692 = _t754;
                _t743 = 4681u;
            }
            if (_t743 == 4680u)
            {
                uint _t755 = v4512;
                uint _t756 = v4513;
                uint _t757 = v4514;
                uint _t758 = v4515;
                uint _t759 = v4516;
                uint _t760 = v4517;
                uint _t761 = v4518;
                uint _t762 = v4519;
                uint _t763 = v4520;
                uint _t764 = v4521;
                float _t765 = 1.0f;
                v4682 = _t755;
                v4683 = _t756;
                v4684 = _t757;
                v4685 = _t758;
                v4686 = _t759;
                v4687 = _t760;
                v4688 = _t761;
                v4689 = _t762;
                v4690 = _t763;
                v4691 = _t764;
                v4692 = _t765;
                _t743 = 4681u;
            }
            if (_t743 == 4681u)
            {
                bool v4693 = (v4542 == 0u);
                if (v4693) {
                    _t743 = 4718u;
                } else {
                    _t743 = 4694u;
                }
            }
            if (_t743 == 4694u)
            {
                uint v4695 = (v4542 << 5u);
                uint v4696 = (v4695 >> 5u);
                uint v4697 = min(v4696, TITLE_LIMIT);
                uint4 v4700 = uint4(0u, 0u, 0u, 0u);
                h_Texture2D_float4(v4697).GetDimensions(0u, v4700.x, v4700.y, v4700.w);
                uint v4701 = v4700.x;
                uint v4702 = v4700.y;
                uint v4703 = v4700.w;
                uint v4704 = (v4701 - 1u);
                uint v4705 = (v4702 - 1u);
                uint v4706 = (v4703 - 1u);
                uint v4707 = (v4704 << 30u);
                uint v4708 = (v4704 >> 2u);
                uint v4709 = (v4708 & 16383u);
                uint v4710 = (v4705 << 14u);
                uint v4711 = (v4709 | v4710);
                uint v4712 = (v4706 << 16u);
                uint v4713 = (2415923116u | v4712);
                float4 v4716 = h_Texture2D_float4(v4697).Sample(s2, float2(v15, v17));
                float v4717 = v4716.x;
                uint _t766 = 0u;
                uint _t767 = v4707;
                uint _t768 = v4711;
                uint _t769 = v4713;
                uint _t770 = 0u;
                uint _t771 = 0u;
                uint _t772 = 0u;
                uint _t773 = 0u;
                float _t774 = v4717;
                v4720 = _t766;
                v4721 = _t767;
                v4722 = _t768;
                v4723 = _t769;
                v4724 = _t770;
                v4725 = _t771;
                v4726 = _t772;
                v4727 = _t773;
                v4728 = _t774;
                _t743 = 4719u;
            }
            if (_t743 == 4718u)
            {
                uint _t775 = v4684;
                uint _t776 = v4685;
                uint _t777 = v4686;
                uint _t778 = v4687;
                uint _t779 = v4688;
                uint _t780 = v4689;
                uint _t781 = v4690;
                uint _t782 = v4691;
                float _t783 = 1.0f;
                v4720 = _t775;
                v4721 = _t776;
                v4722 = _t777;
                v4723 = _t778;
                v4724 = _t779;
                v4725 = _t780;
                v4726 = _t781;
                v4727 = _t782;
                v4728 = _t783;
                _t743 = 4719u;
            }
            if (_t743 == 4719u)
            {
                float v4731 = (1.53787023e-05f * v4583);
                float v4736 = (v4728 * v4549);
                float v4737 = saturate(v4736);
                float v4738 = (1.0f - v4595);
                v4739 = (v4523 + 1u);
                float v4744 = (v4731 * v4598);
                float v4749 = (v4692 * v4571);
                float v4750 = saturate(v4749);
                float v4751 = mad(v4595, v4138, v4738);
                bool v4752 = (v4739 == v4505);
                float v4757 = (v4744 * v4737);
                float v4758 = mad(v4595, v4143, v4738);
                float v4759 = mad(v4595, v4148, v4738);
                float v4760 = (asfloat(0x80000000u) - v4526);
                v4761 = mad(v4586, v4751, v4760);
                float v4766 = (v4757 * v4750);
                float v4767 = (asfloat(0x80000000u) - v4525);
                v4768 = mad(v4589, v4758, v4767);
                float v4769 = (asfloat(0x80000000u) - v4524);
                v4770 = mad(v4592, v4759, v4769);
                v4771 = mad(v4766, v4761, v4526);
                v4772 = mad(v4766, v4768, v4525);
                v4773 = mad(v4766, v4770, v4524);
                if (v4752) {
                    break;
                } else {
                    _t743 = 4774u;
                }
            }
            if (_t743 == 4774u)
            {
                uint v4775 = (v4522 + v4508);
                uint v4776 = (v4511 + 1u);
                bool v4777 = (v4776 < 16384u);
                if (v4777) {
                    uint _t784 = v4776;
                    uint _t785 = v4682;
                    uint _t786 = v4683;
                    uint _t787 = v4720;
                    uint _t788 = v4721;
                    uint _t789 = v4722;
                    uint _t790 = v4723;
                    uint _t791 = v4724;
                    uint _t792 = v4725;
                    uint _t793 = v4726;
                    uint _t794 = v4727;
                    uint _t795 = v4775;
                    uint _t796 = v4739;
                    float _t797 = v4773;
                    float _t798 = v4772;
                    float _t799 = v4771;
                    v4511 = _t784;
                    v4512 = _t785;
                    v4513 = _t786;
                    v4514 = _t787;
                    v4515 = _t788;
                    v4516 = _t789;
                    v4517 = _t790;
                    v4518 = _t791;
                    v4519 = _t792;
                    v4520 = _t793;
                    v4521 = _t794;
                    v4522 = _t795;
                    v4523 = _t796;
                    v4524 = _t797;
                    v4525 = _t798;
                    v4526 = _t799;
                    continue;
                } else {
                    if (true) discard;
                    return _out;
                }
            }
        }
        _t332 = 4778u;
    }
    if (_t332 == 4778u)
    {
        uint _t800 = v4682;
        uint _t801 = v4683;
        uint _t802 = v4720;
        uint _t803 = v4721;
        uint _t804 = v4722;
        uint _t805 = v4723;
        uint _t806 = v4724;
        uint _t807 = v4725;
        uint _t808 = v4726;
        uint _t809 = v4727;
        float _t810 = v4773;
        float _t811 = v4772;
        float _t812 = v4771;
        float _t813 = v4768;
        float _t814 = v4770;
        float _t815 = v4761;
        v4782 = _t800;
        v4783 = _t801;
        v4784 = _t802;
        v4785 = _t803;
        v4786 = _t804;
        v4787 = _t805;
        v4788 = _t806;
        v4789 = _t807;
        v4790 = _t808;
        v4791 = _t809;
        v4792 = _t810;
        v4793 = _t811;
        v4794 = _t812;
        v4795 = _t813;
        v4796 = _t814;
        v4797 = _t815;
        _t332 = 4781u;
    }
    if (_t332 == 4779u)
    {
        uint _t816 = v4476;
        uint _t817 = v4477;
        uint _t818 = v4478;
        uint _t819 = v4479;
        uint _t820 = v4480;
        uint _t821 = v4481;
        uint _t822 = v4482;
        uint _t823 = v4483;
        uint _t824 = v4484;
        uint _t825 = v4485;
        float _t826 = v4488;
        float _t827 = v4489;
        float _t828 = v4490;
        float _t829 = v4491;
        float _t830 = v4492;
        float _t831 = v4493;
        v4782 = _t816;
        v4783 = _t817;
        v4784 = _t818;
        v4785 = _t819;
        v4786 = _t820;
        v4787 = _t821;
        v4788 = _t822;
        v4789 = _t823;
        v4790 = _t824;
        v4791 = _t825;
        v4792 = _t826;
        v4793 = _t827;
        v4794 = _t828;
        v4795 = _t829;
        v4796 = _t830;
        v4797 = _t831;
        _t332 = 4781u;
    }
    if (_t332 == 4780u)
    {
        uint _t832 = v4476;
        uint _t833 = v4477;
        uint _t834 = v4478;
        uint _t835 = v4479;
        uint _t836 = v4480;
        uint _t837 = v4481;
        uint _t838 = v4482;
        uint _t839 = v4483;
        uint _t840 = v4484;
        uint _t841 = v4485;
        float _t842 = v4488;
        float _t843 = v4489;
        float _t844 = v4490;
        float _t845 = v4491;
        float _t846 = v4492;
        float _t847 = v4493;
        v4782 = _t832;
        v4783 = _t833;
        v4784 = _t834;
        v4785 = _t835;
        v4786 = _t836;
        v4787 = _t837;
        v4788 = _t838;
        v4789 = _t839;
        v4790 = _t840;
        v4791 = _t841;
        v4792 = _t842;
        v4793 = _t843;
        v4794 = _t844;
        v4795 = _t845;
        v4796 = _t846;
        v4797 = _t847;
        _t332 = 4781u;
    }
    if (_t332 == 4781u)
    {
        float v4804 = WaveReadLaneFirst(asfloat(h_t252_2));
        uint v4805 = asuint(v4804);
        uint v4806 = (v4805 >> 31u);
        bool v4807 = (v4806 != 0u);
        uint v4808 = (v4807 ? HEAP_VIEW_SLOT : v4805);
        uint v4809 = (v4805 << 4u);
        v4810 = min(v4808, NULL_SLOT);
        uint4 v4813 = uint4(0u, 0u, 0u, 0u);
        h_ByteAddressBuffer(NonUniformResourceIndex(v4810)).GetDimensions(v4813.x);
        uint v4814 = v4813.x;
        float v4820 = WaveReadLaneFirst(asfloat(h_t253_15));
        uint v4821 = asuint(v4820);
        v4822 = (v4807 ? v4809 : v4821);
        uint v4823 = max(v4814, v4822);
        uint v4824 = (v4823 - v4822);
        v4825 = (v4824 >> 8u);
        v4826 = (v343 << 8u);
        float v4827 = (v4794 - v4068);
        float v4828 = (v4793 - v4063);
        float v4829 = (v4792 - v4058);
        float v4830 = saturate(v3965);
        float v4831 = (v4068 - v1438);
        float v4832 = (v4063 - v1437);
        float v4833 = (v4058 - v1433);
        float v4834 = mad(v4830, v4827, v4831);
        float v4835 = mad(v4830, v4828, v4832);
        float v4836 = mad(v4830, v4829, v4833);
        v4837 = mad(v4834, v275, v1438);
        v4838 = mad(v4835, v275, v1437);
        v4839 = mad(v4836, v275, v1433);
        float v4845 = WaveReadLaneFirst(asfloat(h_t252_0));
        uint v4846 = asuint(v4845);
        uint v4847 = (v4846 >> 31u);
        bool v4848 = (v4847 != 0u);
        uint v4849 = (v4848 ? HEAP_VIEW_SLOT : v4846);
        uint v4850 = (v4846 << 4u);
        uint v4851 = min(v4849, NULL_SLOT);
        float v4859 = WaveReadLaneFirst(asfloat(h_t253_13));
        uint v4860 = asuint(v4859);
        uint v4861 = (v4848 ? v4850 : v4860);
        uint v4865 = (v4861 + 72u);
        float4 v4866 = float4(asfloat(h_ByteAddressBuffer(v4851).Load(v4865)), 0.0f, 0.0f, 0.0f);
        float v4867 = v4866.x;
        float v4868 = WaveReadLaneFirst(v4867);
        uint v4869 = asuint(v4868);
        uint v4870 = (v4869 << 2u);
        uint v4871 = (v4826 + v4870);
        uint v4874 = (v4871 + v4822);
        bool v4875 = (v4874 < v4822);
        uint v4876 = (v4875 ? v4871 : v4874);
        uint v4877 = min(v4876, 2147483584u);
        float4 v4878 = float4(asfloat(h_ByteAddressBuffer(v4810).Load(v4877)), 0.0f, 0.0f, 0.0f);
        float v4879 = v4878.x;
        float v4880 = WaveReadLaneFirst(v4879);
        v4881 = asuint(v4880);
        v4882 = (int(v4881) < int(0u));
        bool v4883 = (int(v4881) > int(4294967295u));
        if (v4883) {
            _t332 = 4905u;
        } else {
            _t332 = 4884u;
        }
    }
    if (_t332 == 4884u)
    {
        v4885 = ((v495 >> 16u) & 255u);
        bool v4886 = (v4885 == 255u);
        if (v4886) {
            _t332 = 4898u;
        } else {
            _t332 = 4887u;
        }
    }
    if (_t332 == 4887u)
    {
        uint v4888 = (v4885 << 2u);
        uint v4889 = (v4826 + v4888);
        uint v4890 = (v4889 + v4822);
        bool v4891 = (v4890 < v4822);
        uint v4892 = (v4891 ? v4889 : v4890);
        uint v4893 = min(v4892, 2147483584u);
        float4 v4894 = float4(asfloat(h_ByteAddressBuffer(v4810).Load(v4893)), 0.0f, 0.0f, 0.0f);
        float v4895 = v4894.x;
        float v4896 = WaveReadLaneFirst(v4895);
        uint v4897 = asuint(v4896);
        uint _t848 = v4897;
        uint _t849 = v4897;
        v4900 = _t848;
        v4901 = _t849;
        _t332 = 4899u;
    }
    if (_t332 == 4898u)
    {
        uint _t850 = 0u;
        uint _t851 = v4881;
        v4900 = _t850;
        v4901 = _t851;
        _t332 = 4899u;
    }
    if (_t332 == 4899u)
    {
        uint v4902 = WaveReadLaneFirst(v4901);
        bool v4903 = IsHelperLane();
        uint v4904 = (v4903 ? v4901 : v4902);
        uint _t852 = v4900;
        uint _t853 = v4904;
        v4907 = _t852;
        v4908 = _t853;
        _t332 = 4906u;
    }
    if (_t332 == 4905u)
    {
        uint _t854 = 0u;
        uint _t855 = v4881;
        v4907 = _t854;
        v4908 = _t855;
        _t332 = 4906u;
    }
    if (_t332 == 4906u)
    {
        bool v4909 = (int(v4908) < int(0u));
        if (v4909) {
            _t332 = 5057u;
        } else {
            _t332 = 4910u;
        }
    }
    if (_t332 == 4910u)
    {
        uint v4911 = (v4908 * 100u);
        uint v4912 = (v4911 + 8u);
        uint v4913 = (v4911 + 32u);
        float v4920 = WaveReadLaneFirst(asfloat(h_t252_6));
        uint v4921 = asuint(v4920);
        uint v4922 = (v4921 >> 31u);
        bool v4923 = (v4922 != 0u);
        uint v4924 = (v4923 ? HEAP_VIEW_SLOT : v4921);
        uint v4925 = (v4921 << 4u);
        uint v4926 = min(v4924, NULL_SLOT);
        float v4934 = WaveReadLaneFirst(asfloat(h_t253_18));
        uint v4935 = asuint(v4934);
        uint v4936 = (v4923 ? v4925 : v4935);
        uint v4937 = (v4911 + v4936);
        bool v4938 = (v4937 < v4936);
        uint v4939 = (v4938 ? v4911 : v4937);
        uint v4940 = min(v4939, 2147483584u);
        float4 v4941 = float4(asfloat(h_ByteAddressBuffer(v4926).Load(v4940)), 0.0f, 0.0f, 0.0f);
        float v4942 = v4941.x;
        uint v4943 = asuint(v4942);
        uint v4944 = (v4912 + v4936);
        bool v4945 = (v4944 < v4936);
        uint v4946 = (v4945 ? v4912 : v4944);
        uint v4947 = min(v4946, 2147483584u);
        float4 v4948 = float4(asfloat(h_ByteAddressBuffer(v4926).Load(v4947)), 0.0f, 0.0f, 0.0f);
        float v4949 = v4948.x;
        uint v4950 = asuint(v4949);
        uint v4951 = (v4913 + v4936);
        bool v4952 = (v4951 < v4936);
        uint v4953 = (v4952 ? v4913 : v4951);
        uint v4954 = min(v4953, 2147483584u);
        float4 v4955 = float4(asfloat(h_ByteAddressBuffer(v4926).Load(v4954)), 0.0f, 0.0f, 0.0f);
        float v4956 = v4955.x;
        uint v4957 = asuint(v4956);
        uint v4958 = (v4911 + 52u);
        uint v4959 = (v4911 + 84u);
        uint v4960 = (v4958 + v4936);
        bool v4961 = (v4960 < v4936);
        uint v4962 = (v4961 ? v4958 : v4960);
        uint v4963 = min(v4962, 2147483584u);
        float4 _cl36 = asfloat(h_ByteAddressBuffer(v4926).Load4(v4963));
        float v4965 = _cl36.x;
        uint v4966 = asuint(v4965);
        float v4973 = _cl36.y;
        uint v4974 = asuint(v4973);
        float v4981 = _cl36.z;
        uint v4982 = asuint(v4981);
        float v4989 = _cl36.w;
        uint v4990 = asuint(v4989);
        uint v4991 = (v4911 + 68u);
        uint v4992 = (v4991 + v4936);
        bool v4993 = (v4992 < v4936);
        uint v4994 = (v4993 ? v4991 : v4992);
        uint v4995 = min(v4994, 2147483584u);
        float4 _cl37 = asfloat(h_ByteAddressBuffer(v4926).Load4(v4995));
        float v4997 = _cl37.x;
        uint v4998 = asuint(v4997);
        float v5005 = _cl37.y;
        uint v5006 = asuint(v5005);
        float v5013 = _cl37.z;
        uint v5014 = asuint(v5013);
        float v5021 = _cl37.w;
        uint v5022 = asuint(v5021);
        uint v5023 = (v4959 + v4936);
        bool v5024 = (v5023 < v4936);
        uint v5025 = (v5024 ? v4959 : v5023);
        uint v5026 = min(v5025, 2147483584u);
        float4 _cl38 = asfloat(h_ByteAddressBuffer(v4926).Load4(v5026));
        float v5028 = _cl38.x;
        uint v5029 = asuint(v5028);
        float v5036 = _cl38.y;
        uint v5037 = asuint(v5036);
        float v5044 = _cl38.z;
        uint v5045 = asuint(v5044);
        float v5052 = _cl38.w;
        uint v5053 = asuint(v5052);
        uint v5054 = (v4950 | v4943);
        bool v5055 = (v5054 != 0u);
        uint v5056 = (v5055 ? 4294967295u : 0u);
        uint _t856 = v5029;
        uint _t857 = v5037;
        uint _t858 = v5045;
        uint _t859 = v5053;
        uint _t860 = v4957;
        uint _t861 = v4943;
        uint _t862 = v4966;
        uint _t863 = v4974;
        uint _t864 = v4982;
        uint _t865 = v4990;
        uint _t866 = v4998;
        uint _t867 = v5006;
        uint _t868 = v5014;
        uint _t869 = v5022;
        uint _t870 = v5056;
        v5059 = _t856;
        v5060 = _t857;
        v5061 = _t858;
        v5062 = _t859;
        v5063 = _t860;
        v5064 = _t861;
        v5065 = _t862;
        v5066 = _t863;
        v5067 = _t864;
        v5068 = _t865;
        v5069 = _t866;
        v5070 = _t867;
        v5071 = _t868;
        v5072 = _t869;
        v5073 = _t870;
        _t332 = 5058u;
    }
    if (_t332 == 5057u)
    {
        uint _t871 = v4907;
        uint _t872 = 0u;
        uint _t873 = v4825;
        uint _t874 = 0u;
        uint _t875 = v4782;
        uint _t876 = v4783;
        uint _t877 = v4784;
        uint _t878 = v4785;
        uint _t879 = v4786;
        uint _t880 = v4787;
        uint _t881 = v4788;
        uint _t882 = v4789;
        uint _t883 = v4790;
        uint _t884 = v4791;
        uint _t885 = 0u;
        v5059 = _t871;
        v5060 = _t872;
        v5061 = _t873;
        v5062 = _t874;
        v5063 = _t875;
        v5064 = _t876;
        v5065 = _t877;
        v5066 = _t878;
        v5067 = _t879;
        v5068 = _t880;
        v5069 = _t881;
        v5070 = _t882;
        v5071 = _t883;
        v5072 = _t884;
        v5073 = _t885;
        _t332 = 5058u;
    }
    if (_t332 == 5058u)
    {
        bool v5074 = (v5064 == 0u);
        bool v5075 = (4294967295u != v5073);
        bool v5076 = (v5074 || v5075);
        if (v5076) {
            _t332 = 5627u;
        } else {
            _t332 = 5077u;
        }
    }
    if (_t332 == 5077u)
    {
        uint v5078 = (v5072 & 1048576u);
        bool v5079 = (v5078 == 0u);
        if (v5079) {
            _t332 = 5106u;
        } else {
            _t332 = 5080u;
        }
    }
    if (_t332 == 5080u)
    {
        uint v5081 = (v5064 & 255u);
        float v5082 = float(v5081);
        uint v5083 = (v5064 >> 8u);
        uint v5084 = (v5083 & 255u);
        float v5085 = float(v5084);
        uint v5086 = (v5064 >> 16u);
        uint v5087 = (v5086 & 255u);
        float v5088 = float(v5087);
        uint v5089 = (v5064 >> 24u);
        float v5090 = float(v5089);
        float v5093 = (0.00392156886f * v5082);
        uint v5094 = asuint(v5093);
        float v5097 = (0.00392156886f * v5085);
        uint v5098 = asuint(v5097);
        float v5101 = (0.00392156886f * v5088);
        uint v5102 = asuint(v5101);
        float v5105 = (0.00392156886f * v5090);
        uint _t886 = v5094;
        uint _t887 = v5098;
        uint _t888 = v5102;
        float _t889 = v5105;
        v5123 = _t886;
        v5124 = _t887;
        v5125 = _t888;
        v5126 = _t889;
        _t332 = 5122u;
    }
    if (_t332 == 5106u)
    {
        uint v5107 = (v5064 << 5u);
        uint v5108 = (v5107 >> 5u);
        uint v5109 = min(v5108, TITLE_LIMIT);
        float4 v5114 = h_Texture2D_float4(v5109).Sample(heap_samp(80u), float2(v23, v24));
        float v5115 = v5114.x;
        uint v5116 = asuint(v5115);
        float v5117 = v5114.y;
        uint v5118 = asuint(v5117);
        float v5119 = v5114.z;
        uint v5120 = asuint(v5119);
        float v5121 = v5114.w;
        uint _t890 = v5116;
        uint _t891 = v5118;
        uint _t892 = v5120;
        float _t893 = v5121;
        v5123 = _t890;
        v5124 = _t891;
        v5125 = _t892;
        v5126 = _t893;
        _t332 = 5122u;
    }
    if (_t332 == 5122u)
    {
        uint v5127 = (v5063 >> 24u);
        float v5128 = float(v5127);
        float v5131 = (0.00392156886f * v5126);
        uint v5132 = (v5072 & 4096u);
        bool v5133 = (v5132 != 0u);
        v5138 = (v5131 * v5128);
        v5139 = asuint(v5138);
        if (v5133) {
            _t332 = 5626u;
        } else {
            _t332 = 5140u;
        }
    }
    if (_t332 == 5140u)
    {
        bool v5141 = (v5066 < 16777216u);
        if (v5141) {
            _t332 = 5232u;
        } else {
            _t332 = 5142u;
        }
    }
    if (_t332 == 5142u)
    {
        uint v5143 = (v5066 & 255u);
        v5144 = float(v5143);
        uint v5145 = (v5066 >> 8u);
        uint v5146 = (v5145 & 255u);
        v5147 = float(v5146);
        uint v5148 = (v5066 >> 16u);
        uint v5149 = (v5148 & 255u);
        v5150 = float(v5149);
        uint v5151 = (v5066 >> 24u);
        v5152 = float(v5151);
        v5153 = asfloat(v5124);
        v5154 = (0.5f > v5153);
        if (v5154) {
            _t332 = 5156u;
        } else {
            _t332 = 5155u;
        }
    }
    if (_t332 == 5155u)
    {
        float _t894 = v5144;
        float _t895 = v5150;
        float _t896 = v5147;
        uint _t897 = v5123;
        uint _t898 = v5125;
        uint _t899 = v5124;
        float _t900 = v4794;
        v5176 = _t894;
        v5177 = _t895;
        v5178 = _t896;
        v5179 = _t897;
        v5180 = _t898;
        v5181 = _t899;
        v5182 = _t900;
        _t332 = 5175u;
    }
    if (_t332 == 5156u)
    {
        uint v5157 = (v5065 & 255u);
        float v5158 = float(v5157);
        uint v5159 = (v5065 >> 8u);
        uint v5160 = (v5159 & 255u);
        float v5161 = float(v5160);
        uint v5162 = (v5065 >> 16u);
        uint v5163 = (v5162 & 255u);
        float v5164 = float(v5163);
        float v5165 = (v5153 + v5153);
        float v5166 = (v5144 - v5158);
        float v5167 = (v5147 - v5161);
        float v5168 = (v5150 - v5164);
        float v5169 = mad(v5166, v5165, v5158);
        uint v5170 = asuint(v5169);
        float v5171 = mad(v5167, v5165, v5161);
        uint v5172 = asuint(v5171);
        float v5173 = mad(v5168, v5165, v5164);
        uint v5174 = asuint(v5173);
        float _t901 = v5166;
        float _t902 = v5168;
        float _t903 = v5167;
        uint _t904 = v5170;
        uint _t905 = v5172;
        uint _t906 = v5174;
        float _t907 = v5165;
        v5176 = _t901;
        v5177 = _t902;
        v5178 = _t903;
        v5179 = _t904;
        v5180 = _t905;
        v5181 = _t906;
        v5182 = _t907;
        _t332 = 5175u;
    }
    if (_t332 == 5175u)
    {
        if (v5154) {
            _t332 = 5203u;
        } else {
            _t332 = 5183u;
        }
    }
    if (_t332 == 5183u)
    {
        uint v5184 = (v5067 >> 16u);
        uint v5185 = (v5184 & 255u);
        float v5186 = float(v5185);
        uint v5187 = (v5067 >> 8u);
        uint v5188 = (v5187 & 255u);
        float v5189 = float(v5188);
        uint v5190 = (v5067 & 255u);
        float v5191 = float(v5190);
        float v5192 = (v5153 + -0.5f);
        float v5193 = (v5192 * 2.0f);
        float v5194 = (v5186 - v5177);
        float v5195 = (v5189 - v5178);
        float v5196 = (v5191 - v5176);
        float v5197 = mad(v5194, v5193, v5177);
        uint v5198 = asuint(v5197);
        float v5199 = mad(v5195, v5193, v5178);
        uint v5200 = asuint(v5199);
        float v5201 = mad(v5196, v5193, v5176);
        uint v5202 = asuint(v5201);
        uint _t908 = v5202;
        uint _t909 = v5200;
        uint _t910 = v5198;
        float _t911 = v5193;
        v5205 = _t908;
        v5206 = _t909;
        v5207 = _t910;
        v5208 = _t911;
        _t332 = 5204u;
    }
    if (_t332 == 5203u)
    {
        uint _t912 = v5179;
        uint _t913 = v5180;
        uint _t914 = v5181;
        float _t915 = v5182;
        v5205 = _t912;
        v5206 = _t913;
        v5207 = _t914;
        v5208 = _t915;
        _t332 = 5204u;
    }
    if (_t332 == 5204u)
    {
        float v5209 = asfloat(v5207);
        float v5210 = (0.00392156886f * v5209);
        float v5211 = (0.00392156886f * v5152);
        float v5212 = asfloat(v5206);
        float v5213 = (0.00392156886f * v5212);
        float v5214 = asfloat(v5205);
        float v5215 = (0.00392156886f * v5214);
        float v5220 = (v5210 * v5211);
        uint v5221 = asuint(v5220);
        float v5225 = (v5213 * v5211);
        uint v5226 = asuint(v5225);
        float v5230 = (v5215 * v5211);
        uint v5231 = asuint(v5230);
        float _t916 = v5220;
        uint _t917 = v5139;
        float _t918 = v5225;
        float _t919 = v5230;
        uint _t920 = v5231;
        uint _t921 = v5221;
        uint _t922 = v5226;
        float _t923 = v5208;
        v5234 = _t916;
        v5235 = _t917;
        v5236 = _t918;
        v5237 = _t919;
        v5238 = _t920;
        v5239 = _t921;
        v5240 = _t922;
        v5241 = _t923;
        _t332 = 5233u;
    }
    if (_t332 == 5232u)
    {
        float _t924 = 0.0f;
        uint _t925 = 0u;
        float _t926 = 0.0f;
        float _t927 = 0.0f;
        uint _t928 = v5123;
        uint _t929 = v5125;
        uint _t930 = v5124;
        float _t931 = v4794;
        v5234 = _t924;
        v5235 = _t925;
        v5236 = _t926;
        v5237 = _t927;
        v5238 = _t928;
        v5239 = _t929;
        v5240 = _t930;
        v5241 = _t931;
        _t332 = 5233u;
    }
    if (_t332 == 5233u)
    {
        bool v5242 = (v5070 < 16777216u);
        if (v5242) {
            _t332 = 5352u;
        } else {
            _t332 = 5243u;
        }
    }
    if (_t332 == 5243u)
    {
        uint v5244 = (v5070 & 255u);
        v5245 = float(v5244);
        uint v5246 = (v5070 >> 8u);
        uint v5247 = (v5246 & 255u);
        v5248 = float(v5247);
        uint v5249 = (v5070 >> 16u);
        uint v5250 = (v5249 & 255u);
        v5251 = float(v5250);
        uint v5252 = (v5070 >> 24u);
        v5253 = float(v5252);
        v5254 = asfloat(v5124);
        v5255 = (0.5f > v5254);
        if (v5255) {
            _t332 = 5257u;
        } else {
            _t332 = 5256u;
        }
    }
    if (_t332 == 5256u)
    {
        float _t932 = v5245;
        float _t933 = v5248;
        float _t934 = v5251;
        float _t935 = v4795;
        float _t936 = v4796;
        float _t937 = v4797;
        v5274 = _t932;
        v5275 = _t933;
        v5276 = _t934;
        v5277 = _t935;
        v5278 = _t936;
        v5279 = _t937;
        _t332 = 5273u;
    }
    if (_t332 == 5257u)
    {
        uint v5258 = (v5069 & 255u);
        float v5259 = float(v5258);
        uint v5260 = (v5069 >> 8u);
        uint v5261 = (v5260 & 255u);
        float v5262 = float(v5261);
        uint v5263 = (v5069 >> 16u);
        uint v5264 = (v5263 & 255u);
        float v5265 = float(v5264);
        float v5266 = (v5254 + v5254);
        float v5267 = (v5245 - v5259);
        float v5268 = (v5248 - v5262);
        float v5269 = (v5251 - v5265);
        float v5270 = mad(v5267, v5266, v5259);
        float v5271 = mad(v5268, v5266, v5262);
        float v5272 = mad(v5269, v5266, v5265);
        float _t938 = v5267;
        float _t939 = v5268;
        float _t940 = v5269;
        float _t941 = v5270;
        float _t942 = v5271;
        float _t943 = v5272;
        v5274 = _t938;
        v5275 = _t939;
        v5276 = _t940;
        v5277 = _t941;
        v5278 = _t942;
        v5279 = _t943;
        _t332 = 5273u;
    }
    if (_t332 == 5273u)
    {
        if (v5255) {
            _t332 = 5297u;
        } else {
            _t332 = 5280u;
        }
    }
    if (_t332 == 5280u)
    {
        uint v5281 = (v5071 >> 16u);
        uint v5282 = (v5281 & 255u);
        float v5283 = float(v5282);
        uint v5284 = (v5071 >> 8u);
        uint v5285 = (v5284 & 255u);
        float v5286 = float(v5285);
        uint v5287 = (v5071 & 255u);
        float v5288 = float(v5287);
        float v5289 = (v5254 + -0.5f);
        float v5290 = (v5289 * 2.0f);
        float v5291 = (v5283 - v5276);
        float v5292 = (v5286 - v5275);
        float v5293 = (v5288 - v5274);
        float v5294 = mad(v5291, v5290, v5276);
        float v5295 = mad(v5292, v5290, v5275);
        float v5296 = mad(v5293, v5290, v5274);
        float _t944 = v5296;
        float _t945 = v5295;
        float _t946 = v5294;
        v5299 = _t944;
        v5300 = _t945;
        v5301 = _t946;
        _t332 = 5298u;
    }
    if (_t332 == 5297u)
    {
        float _t947 = v5277;
        float _t948 = v5278;
        float _t949 = v5279;
        v5299 = _t947;
        v5300 = _t948;
        v5301 = _t949;
        _t332 = 5298u;
    }
    if (_t332 == 5298u)
    {
        float v5302 = (0.00392156886f * v5253);
        float v5303 = (0.00392156886f * v5300);
        float v5304 = (0.00392156886f * v5301);
        v5305 = (0.00392156886f * v5299);
        float v5306 = asfloat(v5235);
        float v5307 = asfloat(v5123);
        float v5314 = max(v5306, v5307);
        v5320 = (v5302 * v5307);
        float v5321 = (asfloat(0x80000000u) - v5302);
        v5322 = mad(v5321, v5307, 1.0f);
        v5328 = min(v5314, v5138);
        v5329 = asuint(v5328);
        float v5330 = (v5304 * v5320);
        bool v5331 = (v5304 == 0.0f);
        bool v5332 = (v5320 == 0.0f);
        bool v5333 = (v5331 || v5332);
        float v5334 = (v5333 ? 0.0f : v5330);
        float v5335 = (v5303 * v5320);
        bool v5336 = (v5303 == 0.0f);
        bool v5337 = (v5336 || v5332);
        float v5338 = (v5337 ? 0.0f : v5335);
        float v5339 = (v5320 * v5305);
        bool v5340 = (v5305 == 0.0f);
        bool v5341 = (v5332 || v5340);
        float v5342 = (v5341 ? 0.0f : v5339);
        v5343 = mad(v5322, v5234, v5334);
        v5344 = asuint(v5343);
        v5345 = mad(v5322, v5236, v5338);
        v5346 = asuint(v5345);
        v5347 = mad(v5322, v5237, v5342);
        v5348 = asuint(v5347);
        bool v5349 = (v5060 < 16777216u);
        if (v5349) {
            _t332 = 5351u;
        } else {
            _t332 = 5350u;
        }
    }
    if (_t332 == 5350u)
    {
        float _t950 = v5343;
        uint _t951 = v5329;
        float _t952 = v5345;
        float _t953 = v5347;
        float _t954 = v5320;
        float _t955 = v5305;
        float _t956 = v5322;
        float _t957 = v5301;
        v5356 = _t950;
        v5357 = _t951;
        v5358 = _t952;
        v5359 = _t953;
        v5360 = _t954;
        v5361 = _t955;
        v5362 = _t956;
        v5363 = _t957;
        _t332 = 5355u;
    }
    if (_t332 == 5351u)
    {
        float _t958 = v5328;
        uint _t959 = v5348;
        uint _t960 = v5344;
        uint _t961 = v5346;
        float _t962 = v5320;
        float _t963 = v5305;
        float _t964 = v5322;
        float _t965 = v5301;
        v5471 = _t958;
        v5472 = _t959;
        v5473 = _t960;
        v5474 = _t961;
        v5475 = _t962;
        v5476 = _t963;
        v5477 = _t964;
        v5478 = _t965;
        _t332 = 5470u;
    }
    if (_t332 == 5352u)
    {
        bool v5353 = (v5060 < 16777216u);
        if (v5353) {
            _t332 = 5469u;
        } else {
            _t332 = 5354u;
        }
    }
    if (_t332 == 5354u)
    {
        float _t966 = v5234;
        uint _t967 = v5235;
        float _t968 = v5236;
        float _t969 = v5237;
        float _t970 = v5241;
        float _t971 = v4795;
        float _t972 = v4796;
        float _t973 = v4797;
        v5356 = _t966;
        v5357 = _t967;
        v5358 = _t968;
        v5359 = _t969;
        v5360 = _t970;
        v5361 = _t971;
        v5362 = _t972;
        v5363 = _t973;
        _t332 = 5355u;
    }
    if (_t332 == 5355u)
    {
        uint v5364 = (v5060 & 255u);
        v5365 = float(v5364);
        uint v5366 = (v5060 >> 8u);
        uint v5367 = (v5366 & 255u);
        v5368 = float(v5367);
        uint v5369 = (v5060 >> 16u);
        uint v5370 = (v5369 & 255u);
        v5371 = float(v5370);
        uint v5372 = (v5060 >> 24u);
        v5373 = float(v5372);
        v5374 = asfloat(v5124);
        v5375 = (0.5f > v5374);
        if (v5375) {
            _t332 = 5377u;
        } else {
            _t332 = 5376u;
        }
    }
    if (_t332 == 5376u)
    {
        float _t974 = v5368;
        float _t975 = v5365;
        float _t976 = v5371;
        float _t977 = v5360;
        float _t978 = v5361;
        float _t979 = v5362;
        float _t980 = v5363;
        v5394 = _t974;
        v5395 = _t975;
        v5396 = _t976;
        v5397 = _t977;
        v5398 = _t978;
        v5399 = _t979;
        v5400 = _t980;
        _t332 = 5393u;
    }
    if (_t332 == 5377u)
    {
        uint v5378 = (v5059 & 255u);
        float v5379 = float(v5378);
        uint v5380 = (v5059 >> 8u);
        uint v5381 = (v5380 & 255u);
        float v5382 = float(v5381);
        uint v5383 = (v5059 >> 16u);
        uint v5384 = (v5383 & 255u);
        float v5385 = float(v5384);
        float v5386 = (v5374 + v5374);
        float v5387 = (v5365 - v5379);
        float v5388 = (v5368 - v5382);
        float v5389 = (v5371 - v5385);
        float v5390 = mad(v5387, v5386, v5379);
        float v5391 = mad(v5388, v5386, v5382);
        float v5392 = mad(v5389, v5386, v5385);
        float _t981 = v5388;
        float _t982 = v5387;
        float _t983 = v5389;
        float _t984 = v5392;
        float _t985 = v5391;
        float _t986 = v5390;
        float _t987 = v5386;
        v5394 = _t981;
        v5395 = _t982;
        v5396 = _t983;
        v5397 = _t984;
        v5398 = _t985;
        v5399 = _t986;
        v5400 = _t987;
        _t332 = 5393u;
    }
    if (_t332 == 5393u)
    {
        if (v5375) {
            _t332 = 5418u;
        } else {
            _t332 = 5401u;
        }
    }
    if (_t332 == 5401u)
    {
        uint v5402 = (v5061 >> 16u);
        uint v5403 = (v5402 & 255u);
        float v5404 = float(v5403);
        uint v5405 = (v5061 >> 8u);
        uint v5406 = (v5405 & 255u);
        float v5407 = float(v5406);
        uint v5408 = (v5061 & 255u);
        float v5409 = float(v5408);
        float v5410 = (v5374 + -0.5f);
        float v5411 = (v5410 * 2.0f);
        float v5412 = (v5404 - v5396);
        float v5413 = (v5407 - v5394);
        float v5414 = (v5409 - v5395);
        float v5415 = mad(v5412, v5411, v5396);
        float v5416 = mad(v5413, v5411, v5394);
        float v5417 = mad(v5414, v5411, v5395);
        float _t988 = v5415;
        float _t989 = v5416;
        float _t990 = v5417;
        v5420 = _t988;
        v5421 = _t989;
        v5422 = _t990;
        _t332 = 5419u;
    }
    if (_t332 == 5418u)
    {
        float _t991 = v5397;
        float _t992 = v5398;
        float _t993 = v5399;
        v5420 = _t991;
        v5421 = _t992;
        v5422 = _t993;
        _t332 = 5419u;
    }
    if (_t332 == 5419u)
    {
        float v5423 = (0.00392156886f * v5373);
        float v5424 = (0.00392156886f * v5422);
        float v5425 = (0.00392156886f * v5421);
        float v5426 = (0.00392156886f * v5420);
        float v5427 = asfloat(v5125);
        float v5432 = (v5423 * v5427);
        float v5433 = (asfloat(0x80000000u) - v5423);
        float v5434 = mad(v5433, v5427, 1.0f);
        float v5435 = (v5432 * v5424);
        bool v5436 = (v5432 == 0.0f);
        bool v5437 = (v5424 == 0.0f);
        bool v5438 = (v5436 || v5437);
        float v5439 = (v5438 ? 0.0f : v5435);
        float v5440 = (v5425 * v5432);
        bool v5441 = (v5425 == 0.0f);
        bool v5442 = (v5441 || v5436);
        float v5443 = (v5442 ? 0.0f : v5440);
        float v5444 = (v5426 * v5432);
        bool v5445 = (v5426 == 0.0f);
        bool v5446 = (v5445 || v5436);
        float v5447 = (v5446 ? 0.0f : v5444);
        float v5448 = asfloat(v5357);
        float v5455 = max(v5448, v5427);
        float v5457 = mad(v5434, v5359, v5439);
        uint v5458 = asuint(v5457);
        float v5459 = mad(v5434, v5358, v5443);
        uint v5460 = asuint(v5459);
        float v5461 = mad(v5434, v5356, v5447);
        uint v5462 = asuint(v5461);
        float v5468 = min(v5455, v5138);
        float _t994 = v5468;
        uint _t995 = v5458;
        uint _t996 = v5462;
        uint _t997 = v5460;
        float _t998 = v5426;
        float _t999 = v5421;
        float _t1000 = v5422;
        float _t1001 = v5400;
        v5471 = _t994;
        v5472 = _t995;
        v5473 = _t996;
        v5474 = _t997;
        v5475 = _t998;
        v5476 = _t999;
        v5477 = _t1000;
        v5478 = _t1001;
        _t332 = 5470u;
    }
    if (_t332 == 5469u)
    {
        float _t1002 = v5138;
        uint _t1003 = v5238;
        uint _t1004 = v5239;
        uint _t1005 = v5240;
        float _t1006 = v5241;
        float _t1007 = v4795;
        float _t1008 = v4796;
        float _t1009 = v4797;
        v5471 = _t1002;
        v5472 = _t1003;
        v5473 = _t1004;
        v5474 = _t1005;
        v5475 = _t1006;
        v5476 = _t1007;
        v5477 = _t1008;
        v5478 = _t1009;
        _t332 = 5470u;
    }
    if (_t332 == 5470u)
    {
        v5479 = asfloat(v5068);
        bool v5480 = (v5479 == 1.0f);
        if (v5480) {
            _t332 = 5571u;
        } else {
            _t332 = 5481u;
        }
    }
    if (_t332 == 5481u)
    {
        float v5482 = asfloat(v5474);
        float v5483 = asfloat(v5473);
        float v5490 = max(v5482, v5483);
        float v5494 = min(v5482, v5483);
        bool v5496 = (v5482 < v5483);
        float v5497 = asfloat(v5472);
        float v5503 = min(v5497, v5490);
        float v5508 = max(v5497, v5490);
        float v5509 = (v5496 ? -1.0f : 0.0f);
        float v5510 = (v5496 ? 0.666666687f : -0.333333343f);
        float v5516 = min(v5503, v5494);
        bool v5517 = (v5497 < v5490);
        float v5518 = (v5503 - v5494);
        float v5519 = (v5508 - v5516);
        float v5520 = (v5517 ? v5510 : v5509);
        float v5521 = (1.00000001e-10f + v5508);
        float v5522 = mad(6.0f, v5519, 1.00000001e-10f);
        float v5523 = (1.0f / v5521);
        float v5524 = (1.0f / v5522);
        float v5525 = (v5519 * v5523);
        bool v5526 = (v5519 == 0.0f);
        bool v5527 = (v5523 == 0.0f);
        bool v5528 = (v5526 || v5527);
        float v5529 = (v5528 ? 0.0f : v5525);
        float v5530 = mad(v5518, v5524, v5520);
        float v5531 = (v5479 * v5529);
        bool v5532 = (v5479 == 0.0f);
        bool v5533 = (v5529 == 0.0f);
        bool v5534 = (v5532 || v5533);
        float v5535 = (v5534 ? 0.0f : v5531);
        float v5536 = abs(v5530);
        float v5537 = mad(v5536, 6.0f, -3.0f);
        float v5538 = mad(6.0f, v5536, -2.0f);
        float v5539 = mad(6.0f, v5536, -4.0f);
        float v5540 = abs(v5537);
        float v5541 = (v5540 + -1.0f);
        float v5542 = saturate(v5541);
        float v5543 = abs(v5538);
        float v5544 = (2.0f - v5543);
        float v5545 = saturate(v5544);
        float v5546 = abs(v5539);
        float v5547 = (2.0f - v5546);
        float v5548 = saturate(v5547);
        float v5549 = (-1.0f + v5542);
        float v5550 = (-1.0f + v5545);
        float v5551 = (-1.0f + v5548);
        float v5552 = mad(v5549, v5535, 1.0f);
        float v5553 = mad(v5550, v5535, 1.0f);
        float v5554 = mad(v5551, v5535, 1.0f);
        float v5555 = (v5552 * v5508);
        bool v5556 = (v5552 == 0.0f);
        bool v5557 = (v5508 == 0.0f);
        bool v5558 = (v5556 || v5557);
        float v5559 = (v5558 ? 0.0f : v5555);
        uint v5560 = asuint(v5559);
        float v5561 = (v5553 * v5508);
        bool v5562 = (v5553 == 0.0f);
        bool v5563 = (v5562 || v5557);
        float v5564 = (v5563 ? 0.0f : v5561);
        uint v5565 = asuint(v5564);
        float v5566 = (v5554 * v5508);
        bool v5567 = (v5554 == 0.0f);
        bool v5568 = (v5567 || v5557);
        float v5569 = (v5568 ? 0.0f : v5566);
        uint v5570 = asuint(v5569);
        uint _t1010 = v5560;
        uint _t1011 = v5570;
        uint _t1012 = v5565;
        v5573 = _t1010;
        v5574 = _t1011;
        v5575 = _t1012;
        _t332 = 5572u;
    }
    if (_t332 == 5571u)
    {
        uint _t1013 = v5472;
        uint _t1014 = v5473;
        uint _t1015 = v5474;
        v5573 = _t1013;
        v5574 = _t1014;
        v5575 = _t1015;
        _t332 = 5572u;
    }
    if (_t332 == 5572u)
    {
        uint v5576 = (v5062 >> 8u);
        uint v5577 = (v5576 & 255u);
        float v5578 = float(v5577);
        uint v5579 = (v5072 & 65536u);
        bool v5580 = (v5579 == 0u);
        float v5583 = (0.00392156886f * v5578);
        float v5584 = mad(-0.00392156886f, v5578, 1.0f);
        float v5585 = mad(v5583, v4837, v5584);
        float v5586 = mad(v5583, v4838, v5584);
        float v5587 = mad(v5583, v4839, v5584);
        float v5588 = asfloat(v5573);
        float v5589 = (v5588 * v5585);
        bool v5590 = (v5588 == 0.0f);
        bool v5591 = (v5585 == 0.0f);
        bool v5592 = (v5590 || v5591);
        float v5593 = (v5592 ? 0.0f : v5589);
        float v5594 = asfloat(v5575);
        float v5595 = (v5594 * v5586);
        bool v5596 = (v5594 == 0.0f);
        bool v5597 = (v5586 == 0.0f);
        bool v5598 = (v5596 || v5597);
        float v5599 = (v5598 ? 0.0f : v5595);
        float v5600 = asfloat(v5574);
        float v5601 = (v5600 * v5587);
        bool v5602 = (v5600 == 0.0f);
        bool v5603 = (v5587 == 0.0f);
        bool v5604 = (v5602 || v5603);
        float v5605 = (v5604 ? 0.0f : v5601);
        float v5606 = (v5593 * v5471);
        bool v5607 = (v5593 == 0.0f);
        bool v5608 = (v5471 == 0.0f);
        bool v5609 = (v5607 || v5608);
        float v5610 = (v5609 ? 0.0f : v5606);
        float v5611 = (v5599 * v5471);
        bool v5612 = (v5599 == 0.0f);
        bool v5613 = (v5612 || v5608);
        float v5614 = (v5613 ? 0.0f : v5611);
        float v5615 = (v5605 * v5471);
        bool v5616 = (v5605 == 0.0f);
        bool v5617 = (v5616 || v5608);
        float v5618 = (v5617 ? 0.0f : v5615);
        float v5619 = (1.0f - v5471);
        float v5620 = (v5580 ? v5610 : v5593);
        float v5621 = mad(v5619, v4837, v5620);
        float v5622 = (v5580 ? v5614 : v5599);
        float v5623 = mad(v5619, v4838, v5622);
        float v5624 = (v5580 ? v5618 : v5605);
        float v5625 = mad(v5619, v4839, v5624);
        uint _t1016 = 0u;
        uint _t1017 = 0u;
        float _t1018 = v5625;
        float _t1019 = v5623;
        float _t1020 = v5621;
        uint _t1021 = v5574;
        uint _t1022 = v5575;
        float _t1023 = v5475;
        float _t1024 = v5476;
        float _t1025 = v5477;
        float _t1026 = v5478;
        v5629 = _t1016;
        v5630 = _t1017;
        v5631 = _t1018;
        v5632 = _t1019;
        v5633 = _t1020;
        v5634 = _t1021;
        v5635 = _t1022;
        v5636 = _t1023;
        v5637 = _t1024;
        v5638 = _t1025;
        v5639 = _t1026;
        _t332 = 5628u;
    }
    if (_t332 == 5626u)
    {
        uint _t1027 = v5059;
        uint _t1028 = v5060;
        float _t1029 = v4839;
        float _t1030 = v4838;
        float _t1031 = v4837;
        uint _t1032 = v4144;
        uint _t1033 = v4139;
        float _t1034 = v4794;
        float _t1035 = v4795;
        float _t1036 = v4796;
        float _t1037 = v4797;
        v5629 = _t1027;
        v5630 = _t1028;
        v5631 = _t1029;
        v5632 = _t1030;
        v5633 = _t1031;
        v5634 = _t1032;
        v5635 = _t1033;
        v5636 = _t1034;
        v5637 = _t1035;
        v5638 = _t1036;
        v5639 = _t1037;
        _t332 = 5628u;
    }
    if (_t332 == 5627u)
    {
        uint _t1038 = v5059;
        uint _t1039 = v5060;
        float _t1040 = v4839;
        float _t1041 = v4838;
        float _t1042 = v4837;
        uint _t1043 = v4144;
        uint _t1044 = v4139;
        float _t1045 = v4794;
        float _t1046 = v4795;
        float _t1047 = v4796;
        float _t1048 = v4797;
        v5629 = _t1038;
        v5630 = _t1039;
        v5631 = _t1040;
        v5632 = _t1041;
        v5633 = _t1042;
        v5634 = _t1043;
        v5635 = _t1044;
        v5636 = _t1045;
        v5637 = _t1046;
        v5638 = _t1047;
        v5639 = _t1048;
        _t332 = 5628u;
    }
    if (_t332 == 5628u)
    {
        if (v4882) {
            _t332 = 5641u;
        } else {
            _t332 = 5640u;
        }
    }
    if (_t332 == 5640u)
    {
        uint _t1049 = v5629;
        uint _t1050 = v5630;
        uint _t1051 = v5061;
        uint _t1052 = v5062;
        uint _t1053 = v4881;
        v5666 = _t1049;
        v5667 = _t1050;
        v5668 = _t1051;
        v5669 = _t1052;
        v5670 = _t1053;
        _t332 = 5665u;
    }
    if (_t332 == 5641u)
    {
        v5642 = ((v495 >> 16u) & 255u);
        bool v5643 = (v5642 == 255u);
        if (v5643) {
            _t332 = 5655u;
        } else {
            _t332 = 5644u;
        }
    }
    if (_t332 == 5644u)
    {
        uint v5645 = (v5642 << 2u);
        uint v5646 = (v4826 + v5645);
        uint v5647 = (v5646 + v4822);
        bool v5648 = (v5647 < v4822);
        uint v5649 = (v5648 ? v5646 : v5647);
        uint v5650 = min(v5649, 2147483584u);
        float4 v5651 = float4(asfloat(h_ByteAddressBuffer(v4810).Load(v5650)), 0.0f, 0.0f, 0.0f);
        float v5652 = v5651.x;
        float v5653 = WaveReadLaneFirst(v5652);
        uint v5654 = asuint(v5653);
        uint _t1054 = v5654;
        uint _t1055 = 0u;
        uint _t1056 = v4825;
        uint _t1057 = 0u;
        uint _t1058 = v5654;
        v5657 = _t1054;
        v5658 = _t1055;
        v5659 = _t1056;
        v5660 = _t1057;
        v5661 = _t1058;
        _t332 = 5656u;
    }
    if (_t332 == 5655u)
    {
        uint _t1059 = v5629;
        uint _t1060 = v5630;
        uint _t1061 = v5061;
        uint _t1062 = v5062;
        uint _t1063 = v4881;
        v5657 = _t1059;
        v5658 = _t1060;
        v5659 = _t1061;
        v5660 = _t1062;
        v5661 = _t1063;
        _t332 = 5656u;
    }
    if (_t332 == 5656u)
    {
        uint v5662 = WaveReadLaneFirst(v5661);
        bool v5663 = IsHelperLane();
        uint v5664 = (v5663 ? v5661 : v5662);
        uint _t1064 = v5657;
        uint _t1065 = v5658;
        uint _t1066 = v5659;
        uint _t1067 = v5660;
        uint _t1068 = v5664;
        v5666 = _t1064;
        v5667 = _t1065;
        v5668 = _t1066;
        v5669 = _t1067;
        v5670 = _t1068;
        _t332 = 5665u;
    }
    if (_t332 == 5665u)
    {
        bool v5671 = (int(v5670) < int(0u));
        if (v5671) {
            _t332 = 5820u;
        } else {
            _t332 = 5672u;
        }
    }
    if (_t332 == 5672u)
    {
        uint v5673 = (v5670 + 1u);
        uint v5674 = (v5673 * 100u);
        uint v5675 = (v5674 + 8u);
        uint v5676 = (v5674 + 32u);
        float v5683 = WaveReadLaneFirst(asfloat(h_t252_6));
        uint v5684 = asuint(v5683);
        uint v5685 = (v5684 >> 31u);
        bool v5686 = (v5685 != 0u);
        uint v5687 = (v5686 ? HEAP_VIEW_SLOT : v5684);
        uint v5688 = (v5684 << 4u);
        uint v5689 = min(v5687, NULL_SLOT);
        float v5697 = WaveReadLaneFirst(asfloat(h_t253_18));
        uint v5698 = asuint(v5697);
        uint v5699 = (v5686 ? v5688 : v5698);
        uint v5700 = (v5674 + v5699);
        bool v5701 = (v5700 < v5699);
        uint v5702 = (v5701 ? v5674 : v5700);
        uint v5703 = min(v5702, 2147483584u);
        float4 v5704 = float4(asfloat(h_ByteAddressBuffer(v5689).Load(v5703)), 0.0f, 0.0f, 0.0f);
        float v5705 = v5704.x;
        uint v5706 = asuint(v5705);
        uint v5707 = (v5675 + v5699);
        bool v5708 = (v5707 < v5699);
        uint v5709 = (v5708 ? v5675 : v5707);
        uint v5710 = min(v5709, 2147483584u);
        float4 v5711 = float4(asfloat(h_ByteAddressBuffer(v5689).Load(v5710)), 0.0f, 0.0f, 0.0f);
        float v5712 = v5711.x;
        uint v5713 = asuint(v5712);
        uint v5714 = (v5676 + v5699);
        bool v5715 = (v5714 < v5699);
        uint v5716 = (v5715 ? v5676 : v5714);
        uint v5717 = min(v5716, 2147483584u);
        float4 v5718 = float4(asfloat(h_ByteAddressBuffer(v5689).Load(v5717)), 0.0f, 0.0f, 0.0f);
        float v5719 = v5718.x;
        uint v5720 = asuint(v5719);
        uint v5721 = (v5674 + 52u);
        uint v5722 = (v5674 + 84u);
        uint v5723 = (v5721 + v5699);
        bool v5724 = (v5723 < v5699);
        uint v5725 = (v5724 ? v5721 : v5723);
        uint v5726 = min(v5725, 2147483584u);
        float4 _cl39 = asfloat(h_ByteAddressBuffer(v5689).Load4(v5726));
        float v5728 = _cl39.x;
        uint v5729 = asuint(v5728);
        float v5736 = _cl39.y;
        uint v5737 = asuint(v5736);
        float v5744 = _cl39.z;
        uint v5745 = asuint(v5744);
        float v5752 = _cl39.w;
        uint v5753 = asuint(v5752);
        uint v5754 = (v5674 + 68u);
        uint v5755 = (v5754 + v5699);
        bool v5756 = (v5755 < v5699);
        uint v5757 = (v5756 ? v5754 : v5755);
        uint v5758 = min(v5757, 2147483584u);
        float4 _cl40 = asfloat(h_ByteAddressBuffer(v5689).Load4(v5758));
        float v5760 = _cl40.x;
        uint v5761 = asuint(v5760);
        float v5768 = _cl40.y;
        uint v5769 = asuint(v5768);
        float v5776 = _cl40.z;
        uint v5777 = asuint(v5776);
        float v5784 = _cl40.w;
        uint v5785 = asuint(v5784);
        uint v5786 = (v5722 + v5699);
        bool v5787 = (v5786 < v5699);
        uint v5788 = (v5787 ? v5722 : v5786);
        uint v5789 = min(v5788, 2147483584u);
        float4 _cl41 = asfloat(h_ByteAddressBuffer(v5689).Load4(v5789));
        float v5791 = _cl41.x;
        uint v5792 = asuint(v5791);
        float v5799 = _cl41.y;
        uint v5800 = asuint(v5799);
        float v5807 = _cl41.z;
        uint v5808 = asuint(v5807);
        float v5815 = _cl41.w;
        uint v5816 = asuint(v5815);
        uint v5817 = (v5713 | v5706);
        bool v5818 = (v5817 != 0u);
        uint v5819 = (v5818 ? 4294967295u : 0u);
        uint _t1069 = v5792;
        uint _t1070 = v5800;
        uint _t1071 = v5808;
        uint _t1072 = v5816;
        uint _t1073 = v5720;
        uint _t1074 = v5706;
        uint _t1075 = v5729;
        uint _t1076 = v5737;
        uint _t1077 = v5745;
        uint _t1078 = v5753;
        uint _t1079 = v5761;
        uint _t1080 = v5769;
        uint _t1081 = v5777;
        uint _t1082 = v5785;
        uint _t1083 = v5819;
        v5822 = _t1069;
        v5823 = _t1070;
        v5824 = _t1071;
        v5825 = _t1072;
        v5826 = _t1073;
        v5827 = _t1074;
        v5828 = _t1075;
        v5829 = _t1076;
        v5830 = _t1077;
        v5831 = _t1078;
        v5832 = _t1079;
        v5833 = _t1080;
        v5834 = _t1081;
        v5835 = _t1082;
        v5836 = _t1083;
        _t332 = 5821u;
    }
    if (_t332 == 5820u)
    {
        uint _t1084 = v5666;
        uint _t1085 = v5667;
        uint _t1086 = v5668;
        uint _t1087 = v5669;
        uint _t1088 = v5063;
        uint _t1089 = v5064;
        uint _t1090 = v5065;
        uint _t1091 = v5066;
        uint _t1092 = v5067;
        uint _t1093 = v5068;
        uint _t1094 = v5069;
        uint _t1095 = v5070;
        uint _t1096 = v5071;
        uint _t1097 = v5072;
        uint _t1098 = 0u;
        v5822 = _t1084;
        v5823 = _t1085;
        v5824 = _t1086;
        v5825 = _t1087;
        v5826 = _t1088;
        v5827 = _t1089;
        v5828 = _t1090;
        v5829 = _t1091;
        v5830 = _t1092;
        v5831 = _t1093;
        v5832 = _t1094;
        v5833 = _t1095;
        v5834 = _t1096;
        v5835 = _t1097;
        v5836 = _t1098;
        _t332 = 5821u;
    }
    if (_t332 == 5821u)
    {
        bool v5837 = (v5827 == 0u);
        bool v5838 = (4294967295u != v5836);
        bool v5839 = (v5837 || v5838);
        if (v5839) {
            _t332 = 6407u;
        } else {
            _t332 = 5840u;
        }
    }
    if (_t332 == 5840u)
    {
        uint v5841 = (v5835 & 1048576u);
        bool v5842 = (v5841 == 0u);
        if (v5842) {
            _t332 = 5869u;
        } else {
            _t332 = 5843u;
        }
    }
    if (_t332 == 5843u)
    {
        uint v5844 = (v5827 >> 16u);
        uint v5845 = (v5844 & 255u);
        float v5846 = float(v5845);
        uint v5847 = (v5827 >> 24u);
        float v5848 = float(v5847);
        uint v5849 = (v5827 & 255u);
        float v5850 = float(v5849);
        uint v5851 = (v5827 >> 8u);
        uint v5852 = (v5851 & 255u);
        float v5853 = float(v5852);
        float v5856 = (0.00392156886f * v5846);
        uint v5857 = asuint(v5856);
        float v5860 = (0.00392156886f * v5848);
        float v5863 = (0.00392156886f * v5850);
        uint v5864 = asuint(v5863);
        float v5867 = (0.00392156886f * v5853);
        uint v5868 = asuint(v5867);
        uint _t1099 = v5864;
        uint _t1100 = v5868;
        uint _t1101 = v5857;
        float _t1102 = v5860;
        v5886 = _t1099;
        v5887 = _t1100;
        v5888 = _t1101;
        v5889 = _t1102;
        _t332 = 5885u;
    }
    if (_t332 == 5869u)
    {
        uint v5870 = (v5827 << 5u);
        uint v5871 = (v5870 >> 5u);
        uint v5872 = min(v5871, TITLE_LIMIT);
        float4 v5877 = h_Texture2D_float4(v5872).Sample(heap_samp(80u), float2(v149, v176));
        float v5878 = v5877.x;
        uint v5879 = asuint(v5878);
        float v5880 = v5877.y;
        uint v5881 = asuint(v5880);
        float v5882 = v5877.z;
        uint v5883 = asuint(v5882);
        float v5884 = v5877.w;
        uint _t1103 = v5879;
        uint _t1104 = v5881;
        uint _t1105 = v5883;
        float _t1106 = v5884;
        v5886 = _t1103;
        v5887 = _t1104;
        v5888 = _t1105;
        v5889 = _t1106;
        _t332 = 5885u;
    }
    if (_t332 == 5885u)
    {
        uint v5890 = (v5826 >> 24u);
        float v5891 = float(v5890);
        float v5894 = (0.00392156886f * v5889);
        v5895 = (v5835 & 4096u);
        bool v5896 = (v5895 != 0u);
        v5901 = (v5894 * v5891);
        v5902 = asuint(v5901);
        if (v5896) {
            _t332 = 6406u;
        } else {
            _t332 = 5903u;
        }
    }
    if (_t332 == 5903u)
    {
        bool v5904 = (v5829 < 16777216u);
        if (v5904) {
            _t332 = 5997u;
        } else {
            _t332 = 5905u;
        }
    }
    if (_t332 == 5905u)
    {
        uint v5906 = (v5829 & 255u);
        v5907 = float(v5906);
        uint v5908 = (v5829 >> 8u);
        uint v5909 = (v5908 & 255u);
        v5910 = float(v5909);
        uint v5911 = (v5829 >> 16u);
        uint v5912 = (v5911 & 255u);
        v5913 = float(v5912);
        uint v5914 = (v5829 >> 24u);
        v5915 = float(v5914);
        v5916 = asfloat(v5887);
        v5917 = (0.5f > v5916);
        if (v5917) {
            _t332 = 5919u;
        } else {
            _t332 = 5918u;
        }
    }
    if (_t332 == 5918u)
    {
        float _t1107 = v5907;
        float _t1108 = v5910;
        float _t1109 = v5913;
        uint _t1110 = v5886;
        uint _t1111 = v5888;
        uint _t1112 = v5887;
        uint _t1113 = v5634;
        v5940 = _t1107;
        v5941 = _t1108;
        v5942 = _t1109;
        v5943 = _t1110;
        v5944 = _t1111;
        v5945 = _t1112;
        v5946 = _t1113;
        _t332 = 5939u;
    }
    if (_t332 == 5919u)
    {
        uint v5920 = (v5828 & 255u);
        float v5921 = float(v5920);
        uint v5922 = (v5828 >> 8u);
        uint v5923 = (v5922 & 255u);
        float v5924 = float(v5923);
        uint v5925 = (v5828 >> 16u);
        uint v5926 = (v5925 & 255u);
        float v5927 = float(v5926);
        float v5928 = (v5916 + v5916);
        uint v5929 = asuint(v5928);
        float v5930 = (v5907 - v5921);
        float v5931 = (v5910 - v5924);
        float v5932 = (v5913 - v5927);
        float v5933 = mad(v5930, v5928, v5921);
        uint v5934 = asuint(v5933);
        float v5935 = mad(v5931, v5928, v5924);
        uint v5936 = asuint(v5935);
        float v5937 = mad(v5932, v5928, v5927);
        uint v5938 = asuint(v5937);
        float _t1114 = v5930;
        float _t1115 = v5931;
        float _t1116 = v5932;
        uint _t1117 = v5934;
        uint _t1118 = v5936;
        uint _t1119 = v5938;
        uint _t1120 = v5929;
        v5940 = _t1114;
        v5941 = _t1115;
        v5942 = _t1116;
        v5943 = _t1117;
        v5944 = _t1118;
        v5945 = _t1119;
        v5946 = _t1120;
        _t332 = 5939u;
    }
    if (_t332 == 5939u)
    {
        if (v5917) {
            _t332 = 5968u;
        } else {
            _t332 = 5947u;
        }
    }
    if (_t332 == 5947u)
    {
        uint v5948 = (v5830 >> 16u);
        uint v5949 = (v5948 & 255u);
        float v5950 = float(v5949);
        uint v5951 = (v5830 >> 8u);
        uint v5952 = (v5951 & 255u);
        float v5953 = float(v5952);
        uint v5954 = (v5830 & 255u);
        float v5955 = float(v5954);
        float v5956 = (v5916 + -0.5f);
        float v5957 = (v5956 * 2.0f);
        uint v5958 = asuint(v5957);
        float v5959 = (v5950 - v5942);
        float v5960 = (v5953 - v5941);
        float v5961 = (v5955 - v5940);
        float v5962 = mad(v5959, v5957, v5942);
        uint v5963 = asuint(v5962);
        float v5964 = mad(v5960, v5957, v5941);
        uint v5965 = asuint(v5964);
        float v5966 = mad(v5961, v5957, v5940);
        uint v5967 = asuint(v5966);
        uint _t1121 = v5967;
        uint _t1122 = v5965;
        uint _t1123 = v5963;
        uint _t1124 = v5958;
        v5970 = _t1121;
        v5971 = _t1122;
        v5972 = _t1123;
        v5973 = _t1124;
        _t332 = 5969u;
    }
    if (_t332 == 5968u)
    {
        uint _t1125 = v5943;
        uint _t1126 = v5944;
        uint _t1127 = v5945;
        uint _t1128 = v5946;
        v5970 = _t1125;
        v5971 = _t1126;
        v5972 = _t1127;
        v5973 = _t1128;
        _t332 = 5969u;
    }
    if (_t332 == 5969u)
    {
        float v5974 = asfloat(v5972);
        float v5975 = (0.00392156886f * v5974);
        float v5976 = (0.00392156886f * v5915);
        float v5977 = asfloat(v5971);
        float v5978 = (0.00392156886f * v5977);
        float v5979 = asfloat(v5970);
        float v5980 = (0.00392156886f * v5979);
        float v5985 = (v5975 * v5976);
        uint v5986 = asuint(v5985);
        float v5990 = (v5978 * v5976);
        uint v5991 = asuint(v5990);
        float v5995 = (v5980 * v5976);
        uint v5996 = asuint(v5995);
        uint _t1129 = 0u;
        float _t1130 = v5985;
        uint _t1131 = v5902;
        float _t1132 = v5990;
        float _t1133 = v5995;
        uint _t1134 = v5996;
        uint _t1135 = v5986;
        uint _t1136 = v5991;
        uint _t1137 = v5973;
        v5999 = _t1129;
        v6000 = _t1130;
        v6001 = _t1131;
        v6002 = _t1132;
        v6003 = _t1133;
        v6004 = _t1134;
        v6005 = _t1135;
        v6006 = _t1136;
        v6007 = _t1137;
        _t332 = 5998u;
    }
    if (_t332 == 5997u)
    {
        uint _t1138 = v5895;
        float _t1139 = 0.0f;
        uint _t1140 = 0u;
        float _t1141 = 0.0f;
        float _t1142 = 0.0f;
        uint _t1143 = v5886;
        uint _t1144 = v5888;
        uint _t1145 = v5887;
        uint _t1146 = v5634;
        v5999 = _t1138;
        v6000 = _t1139;
        v6001 = _t1140;
        v6002 = _t1141;
        v6003 = _t1142;
        v6004 = _t1143;
        v6005 = _t1144;
        v6006 = _t1145;
        v6007 = _t1146;
        _t332 = 5998u;
    }
    if (_t332 == 5998u)
    {
        bool v6008 = (v5833 < 16777216u);
        if (v6008) {
            _t332 = 6125u;
        } else {
            _t332 = 6009u;
        }
    }
    if (_t332 == 6009u)
    {
        uint v6010 = (v5833 & 255u);
        v6011 = float(v6010);
        uint v6012 = (v5833 >> 8u);
        uint v6013 = (v6012 & 255u);
        v6014 = float(v6013);
        uint v6015 = (v5833 >> 16u);
        uint v6016 = (v6015 & 255u);
        v6017 = float(v6016);
        uint v6018 = (v5833 >> 24u);
        v6019 = float(v6018);
        v6020 = asfloat(v5887);
        v6021 = (0.5f > v6020);
        if (v6021) {
            _t332 = 6023u;
        } else {
            _t332 = 6022u;
        }
    }
    if (_t332 == 6022u)
    {
        float _t1147 = v6014;
        float _t1148 = v6011;
        float _t1149 = v6017;
        uint _t1150 = v5635;
        float _t1151 = v5636;
        float _t1152 = v5637;
        float _t1153 = v5638;
        v6041 = _t1147;
        v6042 = _t1148;
        v6043 = _t1149;
        v6044 = _t1150;
        v6045 = _t1151;
        v6046 = _t1152;
        v6047 = _t1153;
        _t332 = 6040u;
    }
    if (_t332 == 6023u)
    {
        uint v6024 = (v5832 & 255u);
        float v6025 = float(v6024);
        uint v6026 = (v5832 >> 8u);
        uint v6027 = (v6026 & 255u);
        float v6028 = float(v6027);
        uint v6029 = (v5832 >> 16u);
        uint v6030 = (v6029 & 255u);
        float v6031 = float(v6030);
        float v6032 = (v6020 + v6020);
        float v6033 = (v6011 - v6025);
        float v6034 = (v6014 - v6028);
        float v6035 = (v6017 - v6031);
        float v6036 = mad(v6033, v6032, v6025);
        uint v6037 = asuint(v6036);
        float v6038 = mad(v6034, v6032, v6028);
        float v6039 = mad(v6035, v6032, v6031);
        float _t1154 = v6034;
        float _t1155 = v6033;
        float _t1156 = v6035;
        uint _t1157 = v6037;
        float _t1158 = v6038;
        float _t1159 = v6039;
        float _t1160 = v6032;
        v6041 = _t1154;
        v6042 = _t1155;
        v6043 = _t1156;
        v6044 = _t1157;
        v6045 = _t1158;
        v6046 = _t1159;
        v6047 = _t1160;
        _t332 = 6040u;
    }
    if (_t332 == 6040u)
    {
        if (v6021) {
            _t332 = 6066u;
        } else {
            _t332 = 6048u;
        }
    }
    if (_t332 == 6048u)
    {
        uint v6049 = (v5834 >> 16u);
        uint v6050 = (v6049 & 255u);
        float v6051 = float(v6050);
        uint v6052 = (v5834 >> 8u);
        uint v6053 = (v6052 & 255u);
        float v6054 = float(v6053);
        uint v6055 = (v5834 & 255u);
        float v6056 = float(v6055);
        float v6057 = (v6020 + -0.5f);
        float v6058 = (v6057 * 2.0f);
        float v6059 = (v6051 - v6043);
        float v6060 = (v6054 - v6041);
        float v6061 = (v6056 - v6042);
        float v6062 = mad(v6059, v6058, v6043);
        float v6063 = mad(v6060, v6058, v6041);
        float v6064 = mad(v6061, v6058, v6042);
        uint v6065 = asuint(v6064);
        uint _t1161 = v6065;
        float _t1162 = v6063;
        float _t1163 = v6062;
        float _t1164 = v6058;
        v6068 = _t1161;
        v6069 = _t1162;
        v6070 = _t1163;
        v6071 = _t1164;
        _t332 = 6067u;
    }
    if (_t332 == 6066u)
    {
        uint _t1165 = v6044;
        float _t1166 = v6045;
        float _t1167 = v6046;
        float _t1168 = v6047;
        v6068 = _t1165;
        v6069 = _t1166;
        v6070 = _t1167;
        v6071 = _t1168;
        _t332 = 6067u;
    }
    if (_t332 == 6067u)
    {
        float v6072 = (0.00392156886f * v6019);
        float v6073 = (0.00392156886f * v6069);
        float v6074 = (0.00392156886f * v6070);
        float v6075 = asfloat(v6068);
        float v6076 = (0.00392156886f * v6075);
        v6077 = asuint(v6076);
        float v6078 = asfloat(v6001);
        float v6079 = asfloat(v5886);
        float v6086 = max(v6078, v6079);
        float v6092 = (v6072 * v6079);
        v6093 = asuint(v6092);
        float v6094 = (asfloat(0x80000000u) - v6072);
        v6095 = mad(v6094, v6079, 1.0f);
        v6101 = min(v6086, v5901);
        v6102 = asuint(v6101);
        float v6103 = (v6074 * v6092);
        bool v6104 = (v6074 == 0.0f);
        bool v6105 = (v6092 == 0.0f);
        bool v6106 = (v6104 || v6105);
        float v6107 = (v6106 ? 0.0f : v6103);
        float v6108 = (v6073 * v6092);
        bool v6109 = (v6073 == 0.0f);
        bool v6110 = (v6109 || v6105);
        float v6111 = (v6110 ? 0.0f : v6108);
        float v6115 = (v6092 * v6076);
        v6116 = mad(v6095, v6000, v6107);
        v6117 = asuint(v6116);
        v6118 = mad(v6095, v6002, v6111);
        v6119 = asuint(v6118);
        v6120 = mad(v6095, v6003, v6115);
        v6121 = asuint(v6120);
        bool v6122 = (v5823 < 16777216u);
        if (v6122) {
            _t332 = 6124u;
        } else {
            _t332 = 6123u;
        }
    }
    if (_t332 == 6123u)
    {
        float _t1169 = v6116;
        uint _t1170 = v6102;
        float _t1171 = v6118;
        float _t1172 = v6120;
        uint _t1173 = v6093;
        uint _t1174 = v6077;
        float _t1175 = v6095;
        float _t1176 = v6070;
        float _t1177 = v6071;
        v6129 = _t1169;
        v6130 = _t1170;
        v6131 = _t1171;
        v6132 = _t1172;
        v6133 = _t1173;
        v6134 = _t1174;
        v6135 = _t1175;
        v6136 = _t1176;
        v6137 = _t1177;
        _t332 = 6128u;
    }
    if (_t332 == 6124u)
    {
        uint _t1178 = 0u;
        float _t1179 = v6101;
        uint _t1180 = v6121;
        uint _t1181 = v6117;
        uint _t1182 = v6119;
        float _t1183 = v6095;
        float _t1184 = v6070;
        float _t1185 = v6071;
        v6251 = _t1178;
        v6252 = _t1179;
        v6253 = _t1180;
        v6254 = _t1181;
        v6255 = _t1182;
        v6256 = _t1183;
        v6257 = _t1184;
        v6258 = _t1185;
        _t332 = 6250u;
    }
    if (_t332 == 6125u)
    {
        bool v6126 = (v5823 < 16777216u);
        if (v6126) {
            _t332 = 6249u;
        } else {
            _t332 = 6127u;
        }
    }
    if (_t332 == 6127u)
    {
        float _t1186 = v6000;
        uint _t1187 = v6001;
        float _t1188 = v6002;
        float _t1189 = v6003;
        uint _t1190 = v6007;
        uint _t1191 = v5635;
        float _t1192 = v5636;
        float _t1193 = v5637;
        float _t1194 = v5638;
        v6129 = _t1186;
        v6130 = _t1187;
        v6131 = _t1188;
        v6132 = _t1189;
        v6133 = _t1190;
        v6134 = _t1191;
        v6135 = _t1192;
        v6136 = _t1193;
        v6137 = _t1194;
        _t332 = 6128u;
    }
    if (_t332 == 6128u)
    {
        uint v6138 = (v5823 & 255u);
        v6139 = float(v6138);
        uint v6140 = (v5823 >> 8u);
        uint v6141 = (v6140 & 255u);
        v6142 = float(v6141);
        uint v6143 = (v5823 >> 16u);
        uint v6144 = (v6143 & 255u);
        v6145 = float(v6144);
        uint v6146 = (v5823 >> 24u);
        v6147 = float(v6146);
        v6148 = asfloat(v5887);
        v6149 = (0.5f > v6148);
        if (v6149) {
            _t332 = 6151u;
        } else {
            _t332 = 6150u;
        }
    }
    if (_t332 == 6150u)
    {
        float _t1195 = v6139;
        float _t1196 = v6142;
        float _t1197 = v6145;
        uint _t1198 = v6133;
        uint _t1199 = v6134;
        float _t1200 = v6135;
        float _t1201 = v6136;
        v6170 = _t1195;
        v6171 = _t1196;
        v6172 = _t1197;
        v6173 = _t1198;
        v6174 = _t1199;
        v6175 = _t1200;
        v6176 = _t1201;
        _t332 = 6169u;
    }
    if (_t332 == 6151u)
    {
        uint v6152 = (v5822 & 255u);
        float v6153 = float(v6152);
        uint v6154 = (v5822 >> 8u);
        uint v6155 = (v6154 & 255u);
        float v6156 = float(v6155);
        uint v6157 = (v5822 >> 16u);
        uint v6158 = (v6157 & 255u);
        float v6159 = float(v6158);
        float v6160 = (v6148 + v6148);
        float v6161 = (v6139 - v6153);
        float v6162 = (v6142 - v6156);
        float v6163 = (v6145 - v6159);
        float v6164 = mad(v6161, v6160, v6153);
        float v6165 = mad(v6162, v6160, v6156);
        uint v6166 = asuint(v6165);
        float v6167 = mad(v6163, v6160, v6159);
        uint v6168 = asuint(v6167);
        float _t1202 = v6161;
        float _t1203 = v6162;
        float _t1204 = v6163;
        uint _t1205 = v6168;
        uint _t1206 = v6166;
        float _t1207 = v6164;
        float _t1208 = v6160;
        v6170 = _t1202;
        v6171 = _t1203;
        v6172 = _t1204;
        v6173 = _t1205;
        v6174 = _t1206;
        v6175 = _t1207;
        v6176 = _t1208;
        _t332 = 6169u;
    }
    if (_t332 == 6169u)
    {
        if (v6149) {
            _t332 = 6196u;
        } else {
            _t332 = 6177u;
        }
    }
    if (_t332 == 6177u)
    {
        uint v6178 = (v5824 >> 16u);
        uint v6179 = (v6178 & 255u);
        float v6180 = float(v6179);
        uint v6181 = (v5824 >> 8u);
        uint v6182 = (v6181 & 255u);
        float v6183 = float(v6182);
        uint v6184 = (v5824 & 255u);
        float v6185 = float(v6184);
        float v6186 = (v6148 + -0.5f);
        float v6187 = (v6186 * 2.0f);
        float v6188 = (v6180 - v6172);
        float v6189 = (v6183 - v6171);
        float v6190 = (v6185 - v6170);
        float v6191 = mad(v6188, v6187, v6172);
        uint v6192 = asuint(v6191);
        float v6193 = mad(v6189, v6187, v6171);
        uint v6194 = asuint(v6193);
        float v6195 = mad(v6190, v6187, v6170);
        uint _t1209 = v6192;
        uint _t1210 = v6194;
        float _t1211 = v6195;
        v6198 = _t1209;
        v6199 = _t1210;
        v6200 = _t1211;
        _t332 = 6197u;
    }
    if (_t332 == 6196u)
    {
        uint _t1212 = v6173;
        uint _t1213 = v6174;
        float _t1214 = v6175;
        v6198 = _t1212;
        v6199 = _t1213;
        v6200 = _t1214;
        _t332 = 6197u;
    }
    if (_t332 == 6197u)
    {
        float v6201 = (0.00392156886f * v6147);
        float v6202 = (0.00392156886f * v6200);
        float v6203 = asfloat(v6199);
        float v6204 = (0.00392156886f * v6203);
        float v6205 = asfloat(v6198);
        float v6206 = (0.00392156886f * v6205);
        float v6207 = asfloat(v5888);
        float v6212 = (v6201 * v6207);
        float v6213 = (asfloat(0x80000000u) - v6201);
        float v6214 = mad(v6213, v6207, 1.0f);
        float v6215 = (v6212 * v6202);
        bool v6216 = (v6212 == 0.0f);
        bool v6217 = (v6202 == 0.0f);
        bool v6218 = (v6216 || v6217);
        float v6219 = (v6218 ? 0.0f : v6215);
        float v6223 = (v6204 * v6212);
        float v6227 = (v6206 * v6212);
        float v6228 = asfloat(v6130);
        float v6235 = max(v6228, v6207);
        float v6237 = mad(v6214, v6132, v6219);
        uint v6238 = asuint(v6237);
        float v6239 = mad(v6214, v6131, v6223);
        uint v6240 = asuint(v6239);
        float v6241 = mad(v6214, v6129, v6227);
        uint v6242 = asuint(v6241);
        float v6248 = min(v6235, v5901);
        uint _t1215 = 0u;
        float _t1216 = v6248;
        uint _t1217 = v6238;
        uint _t1218 = v6242;
        uint _t1219 = v6240;
        float _t1220 = v6200;
        float _t1221 = v6176;
        float _t1222 = v6137;
        v6251 = _t1215;
        v6252 = _t1216;
        v6253 = _t1217;
        v6254 = _t1218;
        v6255 = _t1219;
        v6256 = _t1220;
        v6257 = _t1221;
        v6258 = _t1222;
        _t332 = 6250u;
    }
    if (_t332 == 6249u)
    {
        uint _t1223 = v5999;
        float _t1224 = v5901;
        uint _t1225 = v6004;
        uint _t1226 = v6005;
        uint _t1227 = v6006;
        float _t1228 = v5636;
        float _t1229 = v5637;
        float _t1230 = v5638;
        v6251 = _t1223;
        v6252 = _t1224;
        v6253 = _t1225;
        v6254 = _t1226;
        v6255 = _t1227;
        v6256 = _t1228;
        v6257 = _t1229;
        v6258 = _t1230;
        _t332 = 6250u;
    }
    if (_t332 == 6250u)
    {
        v6259 = asfloat(v5831);
        bool v6260 = (v6259 == 1.0f);
        if (v6260) {
            _t332 = 6351u;
        } else {
            _t332 = 6261u;
        }
    }
    if (_t332 == 6261u)
    {
        float v6262 = asfloat(v6255);
        float v6263 = asfloat(v6254);
        float v6270 = max(v6262, v6263);
        float v6274 = min(v6262, v6263);
        bool v6276 = (v6262 < v6263);
        float v6277 = asfloat(v6253);
        float v6283 = min(v6277, v6270);
        float v6288 = max(v6277, v6270);
        float v6289 = (v6276 ? -1.0f : 0.0f);
        float v6290 = (v6276 ? 0.666666687f : -0.333333343f);
        float v6296 = min(v6283, v6274);
        bool v6297 = (v6277 < v6270);
        float v6298 = (v6283 - v6274);
        float v6299 = (v6288 - v6296);
        float v6300 = (v6297 ? v6290 : v6289);
        float v6301 = (1.00000001e-10f + v6288);
        float v6302 = mad(6.0f, v6299, 1.00000001e-10f);
        float v6303 = (1.0f / v6301);
        float v6304 = (1.0f / v6302);
        float v6305 = (v6299 * v6303);
        bool v6306 = (v6299 == 0.0f);
        bool v6307 = (v6303 == 0.0f);
        bool v6308 = (v6306 || v6307);
        float v6309 = (v6308 ? 0.0f : v6305);
        float v6310 = mad(v6298, v6304, v6300);
        float v6311 = (v6259 * v6309);
        bool v6312 = (v6259 == 0.0f);
        bool v6313 = (v6309 == 0.0f);
        bool v6314 = (v6312 || v6313);
        float v6315 = (v6314 ? 0.0f : v6311);
        float v6316 = abs(v6310);
        float v6317 = mad(v6316, 6.0f, -3.0f);
        float v6318 = mad(6.0f, v6316, -2.0f);
        float v6319 = mad(6.0f, v6316, -4.0f);
        float v6320 = abs(v6317);
        float v6321 = (v6320 + -1.0f);
        float v6322 = saturate(v6321);
        float v6323 = abs(v6318);
        float v6324 = (2.0f - v6323);
        float v6325 = saturate(v6324);
        float v6326 = abs(v6319);
        float v6327 = (2.0f - v6326);
        float v6328 = saturate(v6327);
        float v6329 = (-1.0f + v6322);
        float v6330 = (-1.0f + v6325);
        float v6331 = (-1.0f + v6328);
        float v6332 = mad(v6329, v6315, 1.0f);
        float v6333 = mad(v6330, v6315, 1.0f);
        float v6334 = mad(v6331, v6315, 1.0f);
        float v6335 = (v6332 * v6288);
        bool v6336 = (v6332 == 0.0f);
        bool v6337 = (v6288 == 0.0f);
        bool v6338 = (v6336 || v6337);
        float v6339 = (v6338 ? 0.0f : v6335);
        uint v6340 = asuint(v6339);
        float v6341 = (v6333 * v6288);
        bool v6342 = (v6333 == 0.0f);
        bool v6343 = (v6342 || v6337);
        float v6344 = (v6343 ? 0.0f : v6341);
        uint v6345 = asuint(v6344);
        float v6346 = (v6334 * v6288);
        bool v6347 = (v6334 == 0.0f);
        bool v6348 = (v6347 || v6337);
        float v6349 = (v6348 ? 0.0f : v6346);
        uint v6350 = asuint(v6349);
        uint _t1231 = v6340;
        uint _t1232 = v6350;
        uint _t1233 = v6345;
        v6353 = _t1231;
        v6354 = _t1232;
        v6355 = _t1233;
        _t332 = 6352u;
    }
    if (_t332 == 6351u)
    {
        uint _t1234 = v6253;
        uint _t1235 = v6254;
        uint _t1236 = v6255;
        v6353 = _t1234;
        v6354 = _t1235;
        v6355 = _t1236;
        _t332 = 6352u;
    }
    if (_t332 == 6352u)
    {
        uint v6356 = (v5825 >> 8u);
        uint v6357 = (v6356 & 255u);
        float v6358 = float(v6357);
        uint v6359 = (v5835 & 65536u);
        bool v6360 = (v6359 == 0u);
        float v6363 = (0.00392156886f * v6358);
        float v6364 = mad(-0.00392156886f, v6358, 1.0f);
        float v6365 = mad(v6363, v5633, v6364);
        float v6366 = mad(v6363, v5632, v6364);
        float v6367 = mad(v6363, v5631, v6364);
        float v6368 = asfloat(v6353);
        float v6369 = (v6368 * v6365);
        bool v6370 = (v6368 == 0.0f);
        bool v6371 = (v6365 == 0.0f);
        bool v6372 = (v6370 || v6371);
        float v6373 = (v6372 ? 0.0f : v6369);
        float v6374 = asfloat(v6355);
        float v6375 = (v6374 * v6366);
        bool v6376 = (v6374 == 0.0f);
        bool v6377 = (v6366 == 0.0f);
        bool v6378 = (v6376 || v6377);
        float v6379 = (v6378 ? 0.0f : v6375);
        float v6380 = asfloat(v6354);
        float v6381 = (v6380 * v6367);
        bool v6382 = (v6380 == 0.0f);
        bool v6383 = (v6367 == 0.0f);
        bool v6384 = (v6382 || v6383);
        float v6385 = (v6384 ? 0.0f : v6381);
        float v6386 = (v6373 * v6252);
        bool v6387 = (v6373 == 0.0f);
        bool v6388 = (v6252 == 0.0f);
        bool v6389 = (v6387 || v6388);
        float v6390 = (v6389 ? 0.0f : v6386);
        float v6391 = (v6379 * v6252);
        bool v6392 = (v6379 == 0.0f);
        bool v6393 = (v6392 || v6388);
        float v6394 = (v6393 ? 0.0f : v6391);
        float v6395 = (v6385 * v6252);
        bool v6396 = (v6385 == 0.0f);
        bool v6397 = (v6396 || v6388);
        float v6398 = (v6397 ? 0.0f : v6395);
        float v6399 = (1.0f - v6252);
        float v6400 = (v6360 ? v6390 : v6373);
        float v6401 = mad(v6399, v5633, v6400);
        float v6402 = (v6360 ? v6394 : v6379);
        float v6403 = mad(v6399, v5632, v6402);
        float v6404 = (v6360 ? v6398 : v6385);
        float v6405 = mad(v6399, v5631, v6404);
        uint _t1237 = 0u;
        uint _t1238 = v6251;
        float _t1239 = v6405;
        float _t1240 = v6403;
        float _t1241 = v6401;
        float _t1242 = v6256;
        float _t1243 = v6257;
        float _t1244 = v6258;
        v6409 = _t1237;
        v6410 = _t1238;
        v6411 = _t1239;
        v6412 = _t1240;
        v6413 = _t1241;
        v6414 = _t1242;
        v6415 = _t1243;
        v6416 = _t1244;
        _t332 = 6408u;
    }
    if (_t332 == 6406u)
    {
        uint _t1245 = v5823;
        uint _t1246 = v5895;
        float _t1247 = v5631;
        float _t1248 = v5632;
        float _t1249 = v5633;
        float _t1250 = v5636;
        float _t1251 = v5637;
        float _t1252 = v5638;
        v6409 = _t1245;
        v6410 = _t1246;
        v6411 = _t1247;
        v6412 = _t1248;
        v6413 = _t1249;
        v6414 = _t1250;
        v6415 = _t1251;
        v6416 = _t1252;
        _t332 = 6408u;
    }
    if (_t332 == 6407u)
    {
        uint _t1253 = v5823;
        uint _t1254 = 0u;
        float _t1255 = v5631;
        float _t1256 = v5632;
        float _t1257 = v5633;
        float _t1258 = v5636;
        float _t1259 = v5637;
        float _t1260 = v5638;
        v6409 = _t1253;
        v6410 = _t1254;
        v6411 = _t1255;
        v6412 = _t1256;
        v6413 = _t1257;
        v6414 = _t1258;
        v6415 = _t1259;
        v6416 = _t1260;
        _t332 = 6408u;
    }
    if (_t332 == 6408u)
    {
        v6417 = (v2728 & 64u);
        bool v6418 = (v6417 == 0u);
        if (v6418) {
            _t332 = 7375u;
        } else {
            _t332 = 6419u;
        }
    }
    if (_t332 == 6419u)
    {
        uint4 v6422 = uint4(0u, 0u, 0u, 0u);
        h_ByteAddressBuffer(NonUniformResourceIndex(v2710)).GetDimensions(v6422.x);
        uint v6423 = v6422.x;
        uint v6424 = max(v6423, v2720);
        v6425 = (v6424 - v2720);
        uint v6429 = (v2720 + 28u);
        float4 v6430 = float4(asfloat(h_ByteAddressBuffer(v2710).Load(v6429)), 0.0f, 0.0f, 0.0f);
        float v6431 = v6430.x;
        float v6432 = WaveReadLaneFirst(v6431);
        v6433 = asuint(v6432);
        v6434 = (v6433 >> 28u);
        bool v6435 = (v6434 == 0u);
        if (v6435) {
            _t332 = 7342u;
        } else {
            _t332 = 6436u;
        }
    }
    if (_t332 == 6436u)
    {
        uint v6437 = (v6433 & 65535u);
        v6438 = ((v6433 >> 16u) & 4095u);
        uint _t1261 = 0u;
        uint _t1262 = 0u;
        uint _t1263 = 0u;
        uint _t1264 = 0u;
        uint _t1265 = v5826;
        uint _t1266 = v3960;
        uint _t1267 = v3961;
        uint _t1268 = 0u;
        uint _t1269 = v6437;
        float _t1270 = v3962;
        float _t1271 = v2592;
        float _t1272 = v6411;
        float _t1273 = v6412;
        float _t1274 = v6413;
        float _t1275 = v233;
        float _t1276 = 0.0f;
        float _t1277 = v4486;
        float _t1278 = v4487;
        float _t1279 = v6414;
        float _t1280 = v6415;
        float _t1281 = v6416;
        v6440 = _t1261;
        v6441 = _t1262;
        v6442 = _t1263;
        v6443 = _t1264;
        v6444 = _t1265;
        v6445 = _t1266;
        v6446 = _t1267;
        v6447 = _t1268;
        v6448 = _t1269;
        v6449 = _t1270;
        v6450 = _t1271;
        v6451 = _t1272;
        v6452 = _t1273;
        v6453 = _t1274;
        v6454 = _t1275;
        v6455 = _t1276;
        v6456 = _t1277;
        v6457 = _t1278;
        v6458 = _t1279;
        v6459 = _t1280;
        v6460 = _t1281;
        _t332 = 6439u;
    }
    if (_t332 == 6439u)
    {
        uint _t1282 = 0u;
        for (;;)
        {
            uint v6461 = (v6448 + 64u);
            uint v6462 = (v6448 + v2720);
            bool v6463 = (v6462 < v2720);
            uint v6464 = (v6463 ? v6448 : v6462);
            uint v6465 = min(v6464, 2147483584u);
            float4 _cl42 = asfloat(h_ByteAddressBuffer(v2710).Load4(v6465));
            float v6467 = _cl42.x;
            v6468 = asuint(v6467);
            float v6475 = _cl42.y;
            v6476 = asuint(v6475);
            float v6483 = _cl42.z;
            v6484 = asuint(v6483);
            float v6491 = _cl42.w;
            v6492 = asuint(v6491);
            uint v6493 = (v6448 + 16u);
            uint v6494 = (v6493 + v2720);
            bool v6495 = (v6494 < v2720);
            uint v6496 = (v6495 ? v6493 : v6494);
            uint v6497 = min(v6496, 2147483584u);
            float4 _cl43 = asfloat(h_ByteAddressBuffer(v2710).Load4(v6497));
            v6499 = _cl43.x;
            v6500 = asuint(v6499);
            v6507 = _cl43.y;
            v6508 = asuint(v6507);
            float v6515 = _cl43.z;
            v6516 = asuint(v6515);
            v6523 = _cl43.w;
            v6524 = asuint(v6523);
            uint v6525 = (v6448 + 32u);
            uint v6526 = (v6525 + v2720);
            bool v6527 = (v6526 < v2720);
            uint v6528 = (v6527 ? v6525 : v6526);
            uint v6529 = min(v6528, 2147483584u);
            float4 _cl44 = asfloat(h_ByteAddressBuffer(v2710).Load4(v6529));
            float v6531 = _cl44.x;
            float v6538 = _cl44.y;
            v6545 = _cl44.z;
            v6546 = asuint(v6545);
            v6553 = _cl44.w;
            v6554 = asuint(v6553);
            uint v6555 = (v6448 + 48u);
            uint v6556 = (v6555 + v2720);
            bool v6557 = (v6556 < v2720);
            uint v6558 = (v6557 ? v6555 : v6556);
            uint v6559 = min(v6558, 2147483584u);
            float4 _cl45 = asfloat(h_ByteAddressBuffer(v2710).Load4(v6559));
            v6561 = _cl45.x;
            v6568 = _cl45.y;
            v6575 = _cl45.z;
            v6582 = _cl45.w;
            uint v6583 = (v6461 + v2720);
            bool v6584 = (v6583 < v2720);
            uint v6585 = (v6584 ? v6461 : v6583);
            uint v6586 = min(v6585, 2147483584u);
            float4 v6587 = float4(asfloat(h_ByteAddressBuffer(v2710).Load(v6586)), 0.0f, 0.0f, 0.0f);
            v6588 = v6587.x;
            v6589 = (v6448 + 76u);
            uint v6590 = (v6589 + v2720);
            bool v6591 = (v6590 < v2720);
            uint v6592 = (v6591 ? v6589 : v6590);
            uint v6593 = min(v6592, 2147483584u);
            float4 v6594 = float4(asfloat(h_ByteAddressBuffer(v2710).Load(v6593)), 0.0f, 0.0f, 0.0f);
            float v6595 = v6594.x;
            v6596 = asuint(v6595);
            float v6601 = (v6561 * v17);
            float v6605 = (v6568 * v17);
            uint v6606 = (v6516 & 255u);
            float v6607 = float(v6606);
            uint v6608 = (v6516 >> 8u);
            uint v6609 = (v6608 & 255u);
            float v6610 = float(v6609);
            bool v6611 = (v6476 == 0u);
            float v6612 = (asfloat(0x80000000u) - v6601);
            float v6613 = mad(v6568, v15, v6612);
            float v6614 = mad(v6561, v15, v6605);
            v6617 = (0.00392156886f * v6607);
            v6620 = (0.00392156886f * v6610);
            v6621 = mad(v6613, v6545, v6531);
            v6622 = mad(v6614, v6553, v6538);
            if (v6611) {
                _t1282 = 6634u;
            } else {
                _t1282 = 6623u;
            }
            if (_t1282 == 6623u)
            {
                uint v6624 = (v6476 << 5u);
                uint v6625 = (v6624 >> 5u);
                uint v6626 = min(v6625, TITLE_LIMIT);
                float4 v6629 = h_Texture2D_float4(v6626).Sample(s0, float2(v6621, v6622));
                float v6630 = v6629.x;
                float v6631 = v6629.y;
                float v6632 = v6629.z;
                float v6633 = v6629.w;
                uint _t1283 = 407896064u;
                uint _t1284 = v6624;
                uint _t1285 = 0u;
                uint _t1286 = 0u;
                float _t1287 = v6630;
                float _t1288 = v6631;
                float _t1289 = v6632;
                float _t1290 = v6633;
                v6636 = _t1283;
                v6637 = _t1284;
                v6638 = _t1285;
                v6639 = _t1286;
                v6640 = _t1287;
                v6641 = _t1288;
                v6642 = _t1289;
                v6643 = _t1290;
                _t1282 = 6635u;
            }
            if (_t1282 == 6634u)
            {
                uint _t1291 = v6425;
                uint _t1292 = v6442;
                uint _t1293 = v6445;
                uint _t1294 = v6446;
                float _t1295 = 1.0f;
                float _t1296 = 1.0f;
                float _t1297 = 1.0f;
                float _t1298 = 1.0f;
                v6636 = _t1291;
                v6637 = _t1292;
                v6638 = _t1293;
                v6639 = _t1294;
                v6640 = _t1295;
                v6641 = _t1296;
                v6642 = _t1297;
                v6643 = _t1298;
                _t1282 = 6635u;
            }
            if (_t1282 == 6635u)
            {
                v6644 = (v6448 + 80u);
                bool v6645 = (v6468 == 0u);
                if (v6645) {
                    _t1282 = 6656u;
                } else {
                    _t1282 = 6646u;
                }
            }
            if (_t1282 == 6646u)
            {
                uint v6647 = (v6468 << 5u);
                uint v6648 = (v6647 >> 5u);
                uint v6649 = min(v6648, TITLE_LIMIT);
                float4 v6654 = h_Texture2D_float4(v6649).Sample(s2, float2(v15, v17));
                float v6655 = v6654.x;
                uint _t1299 = 407896064u;
                uint _t1300 = v6647;
                uint _t1301 = 0u;
                uint _t1302 = 0u;
                float _t1303 = v6655;
                v6658 = _t1299;
                v6659 = _t1300;
                v6660 = _t1301;
                v6661 = _t1302;
                v6662 = _t1303;
                _t1282 = 6657u;
            }
            if (_t1282 == 6656u)
            {
                uint _t1304 = v6636;
                uint _t1305 = v6637;
                uint _t1306 = v6638;
                uint _t1307 = v6639;
                float _t1308 = 1.0f;
                v6658 = _t1304;
                v6659 = _t1305;
                v6660 = _t1306;
                v6661 = _t1307;
                v6662 = _t1308;
                _t1282 = 6657u;
            }
            if (_t1282 == 6657u)
            {
                float v6667 = (v6662 * v6507);
                float v6668 = saturate(v6667);
                float v6673 = (v6643 * v6499);
                v6674 = saturate(v6673);
                uint v6675 = (v6596 & 2u);
                bool v6676 = (v6675 == 0u);
                float v6677 = log2(v6668);
                v6682 = (v6620 * v6668);
                float v6683 = (v6575 * v6677);
                bool v6684 = (v6575 == 0.0f);
                bool v6685 = (v6677 == 0.0f);
                bool v6686 = (v6684 || v6685);
                float v6687 = (v6686 ? 0.0f : v6683);
                float v6688 = exp2(v6687);
                float v6689 = (v6582 + v6688);
                float v6690 = (1.0f - v6689);
                float v6691 = saturate(v6690);
                v6692 = (1.0f / v6691);
                float v6693 = (v6674 * v6692);
                bool v6694 = (v6674 == 0.0f);
                bool v6695 = (v6692 == 0.0f);
                bool v6696 = (v6694 || v6695);
                float v6697 = (v6696 ? 0.0f : v6693);
                float v6698 = saturate(v6697);
                v6703 = (v6698 * v6682);
                if (v6676) {
                    _t1282 = 7179u;
                } else {
                    _t1282 = 6704u;
                }
            }
            if (_t1282 == 6704u)
            {
                v6705 = (0.5f > v6641);
                v6706 = (-0.5f + v6641);
                float v6707 = (v6705 ? v6641 : v6706);
                v6708 = (v6707 + v6707);
                if (v6705) {
                    _t1282 = 6710u;
                } else {
                    _t1282 = 6709u;
                }
            }
            if (_t1282 == 6709u)
            {
                uint _t1309 = v6589;
                uint _t1310 = v6441;
                uint _t1311 = v6659;
                uint _t1312 = v6443;
                float _t1313 = v6706;
                float _t1314 = v6692;
                float _t1315 = v6674;
                v6770 = _t1309;
                v6771 = _t1310;
                v6772 = _t1311;
                v6773 = _t1312;
                v6774 = _t1313;
                v6775 = _t1314;
                v6776 = _t1315;
                _t1282 = 6769u;
            }
            if (_t1282 == 6710u)
            {
                uint v6711 = (v6448 + 96u);
                uint v6712 = (v6644 + v2720);
                bool v6713 = (v6712 < v2720);
                uint v6714 = (v6713 ? v6644 : v6712);
                uint v6715 = min(v6714, 2147483584u);
                float4 _cl46 = asfloat(h_ByteAddressBuffer(v2710).Load4(v6715));
                float v6717 = _cl46.x;
                uint v6718 = asuint(v6717);
                float v6725 = _cl46.y;
                uint v6726 = asuint(v6725);
                float v6733 = _cl46.z;
                uint v6734 = asuint(v6733);
                float v6741 = _cl46.w;
                uint v6742 = asuint(v6741);
                uint v6743 = (v6711 + v2720);
                bool v6744 = (v6743 < v2720);
                uint v6745 = (v6744 ? v6711 : v6743);
                uint v6746 = min(v6745, 2147483584u);
                float3 _cl47 = asfloat(h_ByteAddressBuffer(v2710).Load3(v6746));
                float v6748 = _cl47.x;
                float v6755 = _cl47.y;
                float v6762 = _cl47.z;
                float v6763 = (v6717 - v6748);
                float v6764 = (v6725 - v6755);
                float v6765 = (v6733 - v6762);
                float v6766 = mad(v6763, v6708, v6748);
                float v6767 = mad(v6764, v6708, v6755);
                float v6768 = mad(v6765, v6708, v6762);
                uint _t1316 = v6718;
                uint _t1317 = v6726;
                uint _t1318 = v6734;
                uint _t1319 = v6742;
                float _t1320 = v6766;
                float _t1321 = v6767;
                float _t1322 = v6768;
                v6770 = _t1316;
                v6771 = _t1317;
                v6772 = _t1318;
                v6773 = _t1319;
                v6774 = _t1320;
                v6775 = _t1321;
                v6776 = _t1322;
                _t1282 = 6769u;
            }
            if (_t1282 == 6769u)
            {
                if (v6705) {
                    _t1282 = 6836u;
                } else {
                    _t1282 = 6777u;
                }
            }
            if (_t1282 == 6777u)
            {
                uint v6778 = (v6448 + 112u);
                uint v6779 = (v6778 + v2720);
                bool v6780 = (v6779 < v2720);
                uint v6781 = (v6780 ? v6778 : v6779);
                uint v6782 = min(v6781, 2147483584u);
                float4 _cl49 = asfloat(h_ByteAddressBuffer(v2710).Load4(v6782));
                float v6784 = _cl49.x;
                uint v6785 = asuint(v6784);
                float v6792 = _cl49.y;
                uint v6793 = asuint(v6792);
                float v6800 = _cl49.z;
                uint v6801 = asuint(v6800);
                float v6808 = _cl49.w;
                uint v6809 = asuint(v6808);
                uint v6810 = (v6644 + v2720);
                bool v6811 = (v6810 < v2720);
                uint v6812 = (v6811 ? v6644 : v6810);
                uint v6813 = min(v6812, 2147483584u);
                float3 _cl48 = asfloat(h_ByteAddressBuffer(v2710).Load3(v6813));
                float v6815 = _cl48.x;
                float v6822 = _cl48.y;
                float v6829 = _cl48.z;
                float v6830 = (v6784 - v6815);
                float v6831 = (v6792 - v6822);
                float v6832 = (v6800 - v6829);
                float v6833 = mad(v6830, v6708, v6815);
                float v6834 = mad(v6831, v6708, v6822);
                float v6835 = mad(v6832, v6708, v6829);
                uint _t1323 = v6785;
                uint _t1324 = v6793;
                uint _t1325 = v6801;
                uint _t1326 = v6809;
                float _t1327 = v6833;
                float _t1328 = v6834;
                float _t1329 = v6835;
                v6838 = _t1323;
                v6839 = _t1324;
                v6840 = _t1325;
                v6841 = _t1326;
                v6842 = _t1327;
                v6843 = _t1328;
                v6844 = _t1329;
                _t1282 = 6837u;
            }
            if (_t1282 == 6836u)
            {
                uint _t1330 = v6770;
                uint _t1331 = v6771;
                uint _t1332 = v6772;
                uint _t1333 = v6773;
                float _t1334 = v6774;
                float _t1335 = v6775;
                float _t1336 = v6776;
                v6838 = _t1330;
                v6839 = _t1331;
                v6840 = _t1332;
                v6841 = _t1333;
                v6842 = _t1334;
                v6843 = _t1335;
                v6844 = _t1336;
                _t1282 = 6837u;
            }
            if (_t1282 == 6837u)
            {
                v6845 = (v6448 + 92u);
                v6846 = (v6448 + 128u);
                uint v6847 = (v6845 + v2720);
                bool v6848 = (v6847 < v2720);
                uint v6849 = (v6848 ? v6845 : v6847);
                uint v6850 = min(v6849, 2147483584u);
                float4 v6851 = float4(asfloat(h_ByteAddressBuffer(v2710).Load(v6850)), 0.0f, 0.0f, 0.0f);
                float v6852 = v6851.x;
                bool v6854 = (v6852 == 0.0f);
                v6857 = (v6852 * v6842);
                float v6858 = (v6852 * v6843);
                bool v6859 = (v6843 == 0.0f);
                bool v6860 = (v6854 || v6859);
                v6861 = (v6860 ? 0.0f : v6858);
                v6865 = (v6852 * v6844);
                if (v6705) {
                    _t1282 = 6867u;
                } else {
                    _t1282 = 6866u;
                }
            }
            if (_t1282 == 6866u)
            {
                uint _t1337 = v6838;
                uint _t1338 = v6839;
                uint _t1339 = v6840;
                uint _t1340 = v6841;
                uint _t1341 = v6845;
                float _t1342 = v6458;
                float _t1343 = v6459;
                float _t1344 = v6460;
                v6927 = _t1337;
                v6928 = _t1338;
                v6929 = _t1339;
                v6930 = _t1340;
                v6931 = _t1341;
                v6932 = _t1342;
                v6933 = _t1343;
                v6934 = _t1344;
                _t1282 = 6926u;
            }
            if (_t1282 == 6867u)
            {
                uint v6868 = (v6448 + 144u);
                uint v6869 = (v6846 + v2720);
                bool v6870 = (v6869 < v2720);
                uint v6871 = (v6870 ? v6846 : v6869);
                uint v6872 = min(v6871, 2147483584u);
                float4 _cl50 = asfloat(h_ByteAddressBuffer(v2710).Load4(v6872));
                float v6874 = _cl50.x;
                uint v6875 = asuint(v6874);
                float v6882 = _cl50.y;
                uint v6883 = asuint(v6882);
                float v6890 = _cl50.z;
                uint v6891 = asuint(v6890);
                float v6898 = _cl50.w;
                uint v6899 = asuint(v6898);
                uint v6900 = (v6868 + v2720);
                bool v6901 = (v6900 < v2720);
                uint v6902 = (v6901 ? v6868 : v6900);
                uint v6903 = min(v6902, 2147483584u);
                float3 _cl51 = asfloat(h_ByteAddressBuffer(v2710).Load3(v6903));
                float v6905 = _cl51.x;
                float v6912 = _cl51.y;
                float v6919 = _cl51.z;
                float v6920 = (v6874 - v6905);
                float v6921 = (v6882 - v6912);
                float v6922 = (v6890 - v6919);
                float v6923 = mad(v6920, v6708, v6905);
                float v6924 = mad(v6921, v6708, v6912);
                float v6925 = mad(v6922, v6708, v6919);
                uint _t1345 = v6875;
                uint _t1346 = v6883;
                uint _t1347 = v6891;
                uint _t1348 = v6899;
                uint _t1349 = v6868;
                float _t1350 = v6923;
                float _t1351 = v6924;
                float _t1352 = v6925;
                v6927 = _t1345;
                v6928 = _t1346;
                v6929 = _t1347;
                v6930 = _t1348;
                v6931 = _t1349;
                v6932 = _t1350;
                v6933 = _t1351;
                v6934 = _t1352;
                _t1282 = 6926u;
            }
            if (_t1282 == 6926u)
            {
                if (v6705) {
                    _t1282 = 6994u;
                } else {
                    _t1282 = 6935u;
                }
            }
            if (_t1282 == 6935u)
            {
                uint v6936 = (v6448 + 160u);
                uint v6937 = (v6936 + v2720);
                bool v6938 = (v6937 < v2720);
                uint v6939 = (v6938 ? v6936 : v6937);
                uint v6940 = min(v6939, 2147483584u);
                float4 _cl53 = asfloat(h_ByteAddressBuffer(v2710).Load4(v6940));
                float v6942 = _cl53.x;
                uint v6943 = asuint(v6942);
                float v6950 = _cl53.y;
                uint v6951 = asuint(v6950);
                float v6958 = _cl53.z;
                uint v6959 = asuint(v6958);
                float v6966 = _cl53.w;
                uint v6967 = asuint(v6966);
                uint v6968 = (v6846 + v2720);
                bool v6969 = (v6968 < v2720);
                uint v6970 = (v6969 ? v6846 : v6968);
                uint v6971 = min(v6970, 2147483584u);
                float3 _cl52 = asfloat(h_ByteAddressBuffer(v2710).Load3(v6971));
                float v6973 = _cl52.x;
                float v6980 = _cl52.y;
                float v6987 = _cl52.z;
                float v6988 = (v6942 - v6973);
                float v6989 = (v6950 - v6980);
                float v6990 = (v6958 - v6987);
                float v6991 = mad(v6988, v6708, v6973);
                float v6992 = mad(v6989, v6708, v6980);
                float v6993 = mad(v6990, v6708, v6987);
                uint _t1353 = v6943;
                uint _t1354 = v6951;
                uint _t1355 = v6959;
                uint _t1356 = v6967;
                float _t1357 = v6991;
                float _t1358 = v6992;
                float _t1359 = v6993;
                v6996 = _t1353;
                v6997 = _t1354;
                v6998 = _t1355;
                v6999 = _t1356;
                v7000 = _t1357;
                v7001 = _t1358;
                v7002 = _t1359;
                _t1282 = 6995u;
            }
            if (_t1282 == 6994u)
            {
                uint _t1360 = v6927;
                uint _t1361 = v6928;
                uint _t1362 = v6929;
                uint _t1363 = v6930;
                float _t1364 = v6932;
                float _t1365 = v6933;
                float _t1366 = v6934;
                v6996 = _t1360;
                v6997 = _t1361;
                v6998 = _t1362;
                v6999 = _t1363;
                v7000 = _t1364;
                v7001 = _t1365;
                v7002 = _t1366;
                _t1282 = 6995u;
            }
            if (_t1282 == 6995u)
            {
                uint v7003 = (v6448 + 140u);
                v7004 = (v7000 - v6857);
                v7005 = (v7001 - v6861);
                v7006 = (v7002 - v6865);
                uint v7007 = (v7003 + v2720);
                bool v7008 = (v7007 < v2720);
                uint v7009 = (v7008 ? v7003 : v7007);
                uint v7010 = min(v7009, 2147483584u);
                float4 v7011 = float4(asfloat(h_ByteAddressBuffer(v2710).Load(v7010)), 0.0f, 0.0f, 0.0f);
                float v7012 = v7011.x;
                v7013 = (v6448 + 176u);
                v7018 = (v7012 * v6640);
                v7019 = mad(v7018, v7006, v6865);
                v7020 = mad(v7018, v7005, v6861);
                v7021 = mad(v7018, v7004, v6857);
                if (v6705) {
                    _t1282 = 7023u;
                } else {
                    _t1282 = 7022u;
                }
            }
            if (_t1282 == 7022u)
            {
                uint _t1367 = v6996;
                uint _t1368 = v6997;
                uint _t1369 = v6998;
                uint _t1370 = v6999;
                uint _t1371 = v6931;
                float _t1372 = v7018;
                float _t1373 = v6708;
                float _t1374 = v7004;
                float _t1375 = v7005;
                v7083 = _t1367;
                v7084 = _t1368;
                v7085 = _t1369;
                v7086 = _t1370;
                v7087 = _t1371;
                v7088 = _t1372;
                v7089 = _t1373;
                v7090 = _t1374;
                v7091 = _t1375;
                _t1282 = 7082u;
            }
            if (_t1282 == 7023u)
            {
                uint v7024 = (v6448 + 192u);
                uint v7025 = (v7013 + v2720);
                bool v7026 = (v7025 < v2720);
                uint v7027 = (v7026 ? v7013 : v7025);
                uint v7028 = min(v7027, 2147483584u);
                float4 _cl54 = asfloat(h_ByteAddressBuffer(v2710).Load4(v7028));
                float v7030 = _cl54.x;
                uint v7031 = asuint(v7030);
                float v7038 = _cl54.y;
                uint v7039 = asuint(v7038);
                float v7046 = _cl54.z;
                uint v7047 = asuint(v7046);
                float v7054 = _cl54.w;
                uint v7055 = asuint(v7054);
                uint v7056 = (v7024 + v2720);
                bool v7057 = (v7056 < v2720);
                uint v7058 = (v7057 ? v7024 : v7056);
                uint v7059 = min(v7058, 2147483584u);
                float3 _cl55 = asfloat(h_ByteAddressBuffer(v2710).Load3(v7059));
                float v7061 = _cl55.x;
                float v7068 = _cl55.y;
                float v7075 = _cl55.z;
                float v7076 = (v7030 - v7061);
                float v7077 = (v7038 - v7068);
                float v7078 = (v7046 - v7075);
                float v7079 = mad(v7076, v6708, v7061);
                float v7080 = mad(v7077, v6708, v7068);
                float v7081 = mad(v7078, v6708, v7075);
                uint _t1376 = v7031;
                uint _t1377 = v7039;
                uint _t1378 = v7047;
                uint _t1379 = v7055;
                uint _t1380 = v7024;
                float _t1381 = v7079;
                float _t1382 = v7081;
                float _t1383 = v7080;
                float _t1384 = v7078;
                v7083 = _t1376;
                v7084 = _t1377;
                v7085 = _t1378;
                v7086 = _t1379;
                v7087 = _t1380;
                v7088 = _t1381;
                v7089 = _t1382;
                v7090 = _t1383;
                v7091 = _t1384;
                _t1282 = 7082u;
            }
            if (_t1282 == 7082u)
            {
                if (v6705) {
                    _t1282 = 7151u;
                } else {
                    _t1282 = 7092u;
                }
            }
            if (_t1282 == 7092u)
            {
                uint v7093 = (v6448 + 208u);
                uint v7094 = (v7093 + v2720);
                bool v7095 = (v7094 < v2720);
                uint v7096 = (v7095 ? v7093 : v7094);
                uint v7097 = min(v7096, 2147483584u);
                float4 _cl57 = asfloat(h_ByteAddressBuffer(v2710).Load4(v7097));
                float v7099 = _cl57.x;
                uint v7100 = asuint(v7099);
                float v7107 = _cl57.y;
                uint v7108 = asuint(v7107);
                float v7115 = _cl57.z;
                uint v7116 = asuint(v7115);
                float v7123 = _cl57.w;
                uint v7124 = asuint(v7123);
                uint v7125 = (v7013 + v2720);
                bool v7126 = (v7125 < v2720);
                uint v7127 = (v7126 ? v7013 : v7125);
                uint v7128 = min(v7127, 2147483584u);
                float3 _cl56 = asfloat(h_ByteAddressBuffer(v2710).Load3(v7128));
                float v7130 = _cl56.x;
                float v7137 = _cl56.y;
                float v7144 = _cl56.z;
                float v7145 = (v7099 - v7130);
                float v7146 = (v7107 - v7137);
                float v7147 = (v7115 - v7144);
                float v7148 = mad(v7145, v7089, v7130);
                float v7149 = mad(v7146, v7089, v7137);
                float v7150 = mad(v7147, v7089, v7144);
                uint _t1385 = v7100;
                uint _t1386 = v7108;
                uint _t1387 = v7116;
                uint _t1388 = v7124;
                float _t1389 = v7148;
                float _t1390 = v7150;
                float _t1391 = v7149;
                float _t1392 = v7147;
                v7153 = _t1385;
                v7154 = _t1386;
                v7155 = _t1387;
                v7156 = _t1388;
                v7157 = _t1389;
                v7158 = _t1390;
                v7159 = _t1391;
                v7160 = _t1392;
                _t1282 = 7152u;
            }
            if (_t1282 == 7151u)
            {
                uint _t1393 = v7083;
                uint _t1394 = v7084;
                uint _t1395 = v7085;
                uint _t1396 = v7086;
                float _t1397 = v7088;
                float _t1398 = v7089;
                float _t1399 = v7090;
                float _t1400 = v7091;
                v7153 = _t1393;
                v7154 = _t1394;
                v7155 = _t1395;
                v7156 = _t1396;
                v7157 = _t1397;
                v7158 = _t1398;
                v7159 = _t1399;
                v7160 = _t1400;
                _t1282 = 7152u;
            }
            if (_t1282 == 7152u)
            {
                uint v7161 = (v6448 + 188u);
                float v7162 = (v7157 - v7021);
                float v7163 = (v7159 - v7020);
                float v7164 = (v7158 - v7019);
                uint v7165 = (v7161 + v2720);
                bool v7166 = (v7165 < v2720);
                uint v7167 = (v7166 ? v7161 : v7165);
                uint v7168 = min(v7167, 2147483584u);
                float4 v7169 = float4(asfloat(h_ByteAddressBuffer(v2710).Load(v7168)), 0.0f, 0.0f, 0.0f);
                float v7170 = v7169.x;
                float v7175 = (v7170 * v6642);
                float v7176 = mad(v7175, v7164, v7019);
                float v7177 = mad(v7175, v7163, v7020);
                float v7178 = mad(v7175, v7162, v7021);
                uint _t1401 = v6425;
                uint _t1402 = v7153;
                uint _t1403 = v7154;
                uint _t1404 = v7155;
                uint _t1405 = v7156;
                uint _t1406 = 0u;
                uint _t1407 = v7161;
                uint _t1408 = v7087;
                float _t1409 = v7178;
                float _t1410 = v7177;
                float _t1411 = v7176;
                float _t1412 = v7163;
                float _t1413 = v7160;
                float _t1414 = v7006;
                v7184 = _t1401;
                v7185 = _t1402;
                v7186 = _t1403;
                v7187 = _t1404;
                v7188 = _t1405;
                v7189 = _t1406;
                v7190 = _t1407;
                v7191 = _t1408;
                v7192 = _t1409;
                v7193 = _t1410;
                v7194 = _t1411;
                v7195 = _t1412;
                v7196 = _t1413;
                v7197 = _t1414;
                _t1282 = 7183u;
            }
            if (_t1282 == 7179u)
            {
                float v7180 = (v6640 * v6640);
                float v7181 = (v6641 * v6641);
                float v7182 = (v6642 * v6642);
                uint _t1415 = v6658;
                uint _t1416 = v6589;
                uint _t1417 = v6441;
                uint _t1418 = v6659;
                uint _t1419 = v6443;
                uint _t1420 = v6444;
                uint _t1421 = v6468;
                uint _t1422 = v6644;
                float _t1423 = v7180;
                float _t1424 = v7181;
                float _t1425 = v7182;
                float _t1426 = v6458;
                float _t1427 = v6459;
                float _t1428 = v6460;
                v7184 = _t1415;
                v7185 = _t1416;
                v7186 = _t1417;
                v7187 = _t1418;
                v7188 = _t1419;
                v7189 = _t1420;
                v7190 = _t1421;
                v7191 = _t1422;
                v7192 = _t1423;
                v7193 = _t1424;
                v7194 = _t1425;
                v7195 = _t1426;
                v7196 = _t1427;
                v7197 = _t1428;
                _t1282 = 7183u;
            }
            if (_t1282 == 7183u)
            {
                float v7198 = (1.0f - v6617);
                uint v7199 = (1u & v6596);
                v7200 = (v7199 == 1u);
                float v7201 = mad(v6617, v6453, v7198);
                float v7202 = mad(v6617, v6452, v7198);
                float v7203 = mad(v6617, v6451, v7198);
                bool v7204 = (v6484 == 0u);
                float v7205 = (asfloat(0x80000000u) - v6453);
                float v7206 = mad(v7192, v7201, v7205);
                float v7207 = (asfloat(0x80000000u) - v6452);
                float v7208 = mad(v7193, v7202, v7207);
                float v7209 = (asfloat(0x80000000u) - v6451);
                float v7210 = mad(v7194, v7203, v7209);
                v7211 = mad(v7206, v6703, v6453);
                v7212 = mad(v7208, v6703, v6452);
                v7213 = mad(v7210, v6703, v6451);
                if (v7204) {
                    _t1282 = 7223u;
                } else {
                    _t1282 = 7214u;
                }
            }
            if (_t1282 == 7214u)
            {
                uint v7215 = (v6484 << 5u);
                uint v7216 = (v7215 >> 5u);
                uint v7217 = min(v7216, TITLE_LIMIT);
                float4 v7220 = h_Texture2D_float4(v7217).Sample(s0, float2(v6621, v6622));
                float v7221 = v7220.x;
                float v7222 = v7220.y;
                uint _t1429 = 407896064u;
                uint _t1430 = v7215;
                uint _t1431 = 0u;
                uint _t1432 = 0u;
                float _t1433 = v7221;
                float _t1434 = v7222;
                v7225 = _t1429;
                v7226 = _t1430;
                v7227 = _t1431;
                v7228 = _t1432;
                v7229 = _t1433;
                v7230 = _t1434;
                _t1282 = 7224u;
            }
            if (_t1282 == 7223u)
            {
                uint _t1435 = v7184;
                uint _t1436 = v7187;
                uint _t1437 = v6660;
                uint _t1438 = v6661;
                float _t1439 = 0.5f;
                float _t1440 = 0.5f;
                v7225 = _t1435;
                v7226 = _t1436;
                v7227 = _t1437;
                v7228 = _t1438;
                v7229 = _t1439;
                v7230 = _t1440;
                _t1282 = 7224u;
            }
            if (_t1282 == 7224u)
            {
                uint v7231 = (2147483648u & v6546);
                uint v7232 = (1065353216u | v7231);
                bool v7233 = (v6545 < 0.0f);
                bool v7234 = (v6545 > 0.0f);
                bool v7235 = (v7233 || v7234);
                uint v7236 = (2147483648u & v6554);
                uint v7237 = (1065353216u | v7236);
                float v7238 = mad(v7229, 2.0f, -1.0f);
                float v7239 = (v7200 ? v6682 : v6703);
                float v7244 = (v6523 * v7239);
                float v7245 = mad(v7230, 2.0f, -1.0f);
                uint v7246 = (v7235 ? v7232 : 0u);
                bool v7247 = (v6553 < 0.0f);
                bool v7248 = (v6553 > 0.0f);
                bool v7249 = (v7247 || v7248);
                bool v7250 = (v6492 == 0u);
                float v7255 = (v7244 * v7238);
                float v7259 = (v7244 * v7245);
                uint v7260 = (v7249 ? v7237 : 0u);
                float v7261 = asfloat(v7246);
                float v7266 = (v7255 * v7261);
                float v7267 = asfloat(v7260);
                float v7272 = (v7259 * v7267);
                float v7273 = (asfloat(0x80000000u) - v7266);
                float v7274 = mad(v7273, v6561, v6456);
                float v7275 = mad(v6561, v7272, v6457);
                v7276 = mad(v6568, v7272, v7274);
                v7277 = mad(v6568, v7266, v7275);
                if (v7250) {
                    _t1282 = 7300u;
                } else {
                    _t1282 = 7278u;
                }
            }
            if (_t1282 == 7278u)
            {
                uint v7279 = (v6492 << 5u);
                uint v7280 = (v7279 >> 5u);
                uint v7281 = min(v7280, TITLE_LIMIT);
                uint4 v7284 = uint4(0u, 0u, 0u, 0u);
                h_Texture2D_float4(v7281).GetDimensions(0u, v7284.x, v7284.y, v7284.w);
                uint v7285 = v7284.x;
                uint v7286 = v7284.y;
                uint v7287 = v7284.w;
                uint v7288 = (v7285 - 1u);
                uint v7289 = (v7286 - 1u);
                uint v7290 = (v7287 - 1u);
                uint v7291 = (v7288 << 30u);
                uint v7292 = (v7288 >> 2u);
                uint v7293 = (v7292 & 16383u);
                uint v7294 = (v7289 << 14u);
                uint v7295 = (v7293 | v7294);
                uint v7296 = (v7290 << 16u);
                uint v7297 = (2415923116u | v7296);
                float4 v7298 = h_Texture2D_float4(v7281).Sample(s0, float2(v6621, v6622));
                float v7299 = v7298.x;
                uint _t1441 = 407896064u;
                uint _t1442 = v7279;
                uint _t1443 = 0u;
                uint _t1444 = v7291;
                uint _t1445 = v7295;
                uint _t1446 = v7297;
                uint _t1447 = 0u;
                uint _t1448 = 0u;
                uint _t1449 = 0u;
                uint _t1450 = 0u;
                float _t1451 = v7299;
                v7302 = _t1441;
                v7303 = _t1442;
                v7304 = _t1443;
                v7305 = _t1444;
                v7306 = _t1445;
                v7307 = _t1446;
                v7308 = _t1447;
                v7309 = _t1448;
                v7310 = _t1449;
                v7311 = _t1450;
                v7312 = _t1451;
                _t1282 = 7301u;
            }
            if (_t1282 == 7300u)
            {
                uint _t1452 = v7225;
                uint _t1453 = v7226;
                uint _t1454 = v7190;
                uint _t1455 = v7191;
                uint _t1456 = v6484;
                uint _t1457 = v6492;
                uint _t1458 = v6500;
                uint _t1459 = v6508;
                uint _t1460 = v6516;
                uint _t1461 = v6524;
                float _t1462 = v6449;
                v7302 = _t1452;
                v7303 = _t1453;
                v7304 = _t1454;
                v7305 = _t1455;
                v7306 = _t1456;
                v7307 = _t1457;
                v7308 = _t1458;
                v7309 = _t1459;
                v7310 = _t1460;
                v7311 = _t1461;
                v7312 = _t1462;
                _t1282 = 7301u;
            }
            if (_t1282 == 7301u)
            {
                float v7313 = (v6588 - v6455);
                uint v7314 = (v6596 >> 2u);
                float v7315 = (v7312 - v6449);
                uint v7316 = (1u & v7314);
                v7317 = mad(v6703, v7313, v6455);
                float v7318 = (asfloat(0x80000000u) - v6703);
                float v7319 = mad(v7318, v6588, 1.0f);
                bool v7320 = (v7316 == 1u);
                v7321 = mad(v7315, v6703, v6449);
                v7322 = (v6447 + 1u);
                v7327 = (v7319 * v6450);
                v7328 = asuint(v7327);
                float v7329 = (1.0f - v6703);
                bool v7330 = (v7322 == v6434);
                float v7335 = (v7329 * v6454);
                v7336 = (v7320 ? v7335 : v6454);
                if (v7330) {
                    break;
                } else {
                    _t1282 = 7337u;
                }
            }
            if (_t1282 == 7337u)
            {
                uint v7338 = (v6448 + v6438);
                uint v7339 = (v6440 + 1u);
                bool v7340 = (v7339 < 16384u);
                if (v7340) {
                    uint _t1463 = v7339;
                    uint _t1464 = v7186;
                    uint _t1465 = v7303;
                    uint _t1466 = v7188;
                    uint _t1467 = v7189;
                    uint _t1468 = v7227;
                    uint _t1469 = v7228;
                    uint _t1470 = v7322;
                    uint _t1471 = v7338;
                    float _t1472 = v7321;
                    float _t1473 = v7327;
                    float _t1474 = v7213;
                    float _t1475 = v7212;
                    float _t1476 = v7211;
                    float _t1477 = v7336;
                    float _t1478 = v7317;
                    float _t1479 = v7276;
                    float _t1480 = v7277;
                    float _t1481 = v7195;
                    float _t1482 = v7196;
                    float _t1483 = v7197;
                    v6440 = _t1463;
                    v6441 = _t1464;
                    v6442 = _t1465;
                    v6443 = _t1466;
                    v6444 = _t1467;
                    v6445 = _t1468;
                    v6446 = _t1469;
                    v6447 = _t1470;
                    v6448 = _t1471;
                    v6449 = _t1472;
                    v6450 = _t1473;
                    v6451 = _t1474;
                    v6452 = _t1475;
                    v6453 = _t1476;
                    v6454 = _t1477;
                    v6455 = _t1478;
                    v6456 = _t1479;
                    v6457 = _t1480;
                    v6458 = _t1481;
                    v6459 = _t1482;
                    v6460 = _t1483;
                    continue;
                } else {
                    if (true) discard;
                    return _out;
                }
            }
        }
        _t332 = 7341u;
    }
    if (_t332 == 7341u)
    {
        uint _t1484 = 0u;
        uint _t1485 = v7302;
        uint _t1486 = v7185;
        uint _t1487 = v7186;
        uint _t1488 = v7303;
        uint _t1489 = v7188;
        uint _t1490 = v7189;
        uint _t1491 = v7304;
        uint _t1492 = v7305;
        uint _t1493 = v7306;
        uint _t1494 = v7307;
        uint _t1495 = v7308;
        uint _t1496 = v7309;
        uint _t1497 = v7310;
        uint _t1498 = v7311;
        uint _t1499 = v7227;
        uint _t1500 = v7228;
        float _t1501 = v7321;
        uint _t1502 = v7328;
        float _t1503 = v7213;
        float _t1504 = v7212;
        float _t1505 = v7211;
        float _t1506 = v7336;
        float _t1507 = v7317;
        float _t1508 = v7276;
        float _t1509 = v7277;
        float _t1510 = v7195;
        float _t1511 = v7196;
        float _t1512 = v7197;
        v7344 = _t1484;
        v7345 = _t1485;
        v7346 = _t1486;
        v7347 = _t1487;
        v7348 = _t1488;
        v7349 = _t1489;
        v7350 = _t1490;
        v7351 = _t1491;
        v7352 = _t1492;
        v7353 = _t1493;
        v7354 = _t1494;
        v7355 = _t1495;
        v7356 = _t1496;
        v7357 = _t1497;
        v7358 = _t1498;
        v7359 = _t1499;
        v7360 = _t1500;
        v7361 = _t1501;
        v7362 = _t1502;
        v7363 = _t1503;
        v7364 = _t1504;
        v7365 = _t1505;
        v7366 = _t1506;
        v7367 = _t1507;
        v7368 = _t1508;
        v7369 = _t1509;
        v7370 = _t1510;
        v7371 = _t1511;
        v7372 = _t1512;
        _t332 = 7343u;
    }
    if (_t332 == 7342u)
    {
        uint _t1513 = v6433;
        uint _t1514 = v6425;
        uint _t1515 = v6410;
        uint _t1516 = 0u;
        uint _t1517 = 0u;
        uint _t1518 = 0u;
        uint _t1519 = v5826;
        uint _t1520 = v5828;
        uint _t1521 = v5829;
        uint _t1522 = v5830;
        uint _t1523 = v5831;
        uint _t1524 = v5832;
        uint _t1525 = v5833;
        uint _t1526 = v5834;
        uint _t1527 = v5835;
        uint _t1528 = v3960;
        uint _t1529 = v3961;
        float _t1530 = v3962;
        uint _t1531 = v2593;
        float _t1532 = v6411;
        float _t1533 = v6412;
        float _t1534 = v6413;
        float _t1535 = v233;
        float _t1536 = 0.0f;
        float _t1537 = v4486;
        float _t1538 = v4487;
        float _t1539 = v6414;
        float _t1540 = v6415;
        float _t1541 = v6416;
        v7344 = _t1513;
        v7345 = _t1514;
        v7346 = _t1515;
        v7347 = _t1516;
        v7348 = _t1517;
        v7349 = _t1518;
        v7350 = _t1519;
        v7351 = _t1520;
        v7352 = _t1521;
        v7353 = _t1522;
        v7354 = _t1523;
        v7355 = _t1524;
        v7356 = _t1525;
        v7357 = _t1526;
        v7358 = _t1527;
        v7359 = _t1528;
        v7360 = _t1529;
        v7361 = _t1530;
        v7362 = _t1531;
        v7363 = _t1532;
        v7364 = _t1533;
        v7365 = _t1534;
        v7366 = _t1535;
        v7367 = _t1536;
        v7368 = _t1537;
        v7369 = _t1538;
        v7370 = _t1539;
        v7371 = _t1540;
        v7372 = _t1541;
        _t332 = 7343u;
    }
    if (_t332 == 7343u)
    {
        if (v4882) {
            _t332 = 7374u;
        } else {
            _t332 = 7373u;
        }
    }
    if (_t332 == 7373u)
    {
        uint _t1542 = v7344;
        uint _t1543 = 0u;
        uint _t1544 = v7345;
        uint _t1545 = v7346;
        uint _t1546 = v7347;
        uint _t1547 = v7348;
        uint _t1548 = v7349;
        uint _t1549 = v7350;
        uint _t1550 = v7351;
        uint _t1551 = v7352;
        uint _t1552 = v7353;
        uint _t1553 = v7354;
        uint _t1554 = v7355;
        uint _t1555 = v7356;
        uint _t1556 = v7357;
        uint _t1557 = v7358;
        uint _t1558 = v7359;
        uint _t1559 = v7360;
        uint _t1560 = v4881;
        float _t1561 = v7361;
        uint _t1562 = v7362;
        float _t1563 = v7363;
        float _t1564 = v7364;
        float _t1565 = v7365;
        float _t1566 = v7366;
        float _t1567 = v7367;
        float _t1568 = v7368;
        float _t1569 = v7369;
        float _t1570 = v7370;
        float _t1571 = v7371;
        float _t1572 = v7372;
        v7433 = _t1542;
        v7434 = _t1543;
        v7435 = _t1544;
        v7436 = _t1545;
        v7437 = _t1546;
        v7438 = _t1547;
        v7439 = _t1548;
        v7440 = _t1549;
        v7441 = _t1550;
        v7442 = _t1551;
        v7443 = _t1552;
        v7444 = _t1553;
        v7445 = _t1554;
        v7446 = _t1555;
        v7447 = _t1556;
        v7448 = _t1557;
        v7449 = _t1558;
        v7450 = _t1559;
        v7451 = _t1560;
        v7452 = _t1561;
        v7453 = _t1562;
        v7454 = _t1563;
        v7455 = _t1564;
        v7456 = _t1565;
        v7457 = _t1566;
        v7458 = _t1567;
        v7459 = _t1568;
        v7460 = _t1569;
        v7461 = _t1570;
        v7462 = _t1571;
        v7463 = _t1572;
        _t332 = 7432u;
    }
    if (_t332 == 7374u)
    {
        uint _t1573 = v7344;
        uint _t1574 = 0u;
        uint _t1575 = v7345;
        uint _t1576 = v7346;
        uint _t1577 = v7347;
        uint _t1578 = v7348;
        uint _t1579 = v7349;
        uint _t1580 = v7350;
        uint _t1581 = v7351;
        uint _t1582 = v7352;
        uint _t1583 = v7353;
        uint _t1584 = v7354;
        uint _t1585 = v7355;
        uint _t1586 = v7356;
        uint _t1587 = v7357;
        uint _t1588 = v7358;
        uint _t1589 = v7359;
        uint _t1590 = v7360;
        float _t1591 = v7361;
        uint _t1592 = v7362;
        float _t1593 = v7363;
        float _t1594 = v7364;
        float _t1595 = v7365;
        float _t1596 = v7366;
        float _t1597 = v7367;
        float _t1598 = v7368;
        float _t1599 = v7369;
        float _t1600 = v7370;
        float _t1601 = v7371;
        float _t1602 = v7372;
        v7379 = _t1573;
        v7380 = _t1574;
        v7381 = _t1575;
        v7382 = _t1576;
        v7383 = _t1577;
        v7384 = _t1578;
        v7385 = _t1579;
        v7386 = _t1580;
        v7387 = _t1581;
        v7388 = _t1582;
        v7389 = _t1583;
        v7390 = _t1584;
        v7391 = _t1585;
        v7392 = _t1586;
        v7393 = _t1587;
        v7394 = _t1588;
        v7395 = _t1589;
        v7396 = _t1590;
        v7397 = _t1591;
        v7398 = _t1592;
        v7399 = _t1593;
        v7400 = _t1594;
        v7401 = _t1595;
        v7402 = _t1596;
        v7403 = _t1597;
        v7404 = _t1598;
        v7405 = _t1599;
        v7406 = _t1600;
        v7407 = _t1601;
        v7408 = _t1602;
        _t332 = 7378u;
    }
    if (_t332 == 7375u)
    {
        if (v4882) {
            _t332 = 7377u;
        } else {
            _t332 = 7376u;
        }
    }
    if (_t332 == 7376u)
    {
        uint _t1603 = v6417;
        uint _t1604 = v6409;
        uint _t1605 = v5824;
        uint _t1606 = v6410;
        uint _t1607 = 0u;
        uint _t1608 = 0u;
        uint _t1609 = 0u;
        uint _t1610 = v5826;
        uint _t1611 = v5828;
        uint _t1612 = v5829;
        uint _t1613 = v5830;
        uint _t1614 = v5831;
        uint _t1615 = v5832;
        uint _t1616 = v5833;
        uint _t1617 = v5834;
        uint _t1618 = v5835;
        uint _t1619 = v3960;
        uint _t1620 = v3961;
        uint _t1621 = v4881;
        float _t1622 = v3962;
        uint _t1623 = v2593;
        float _t1624 = v6411;
        float _t1625 = v6412;
        float _t1626 = v6413;
        float _t1627 = v233;
        float _t1628 = 0.0f;
        float _t1629 = v4486;
        float _t1630 = v4487;
        float _t1631 = v6414;
        float _t1632 = v6415;
        float _t1633 = v6416;
        v7433 = _t1603;
        v7434 = _t1604;
        v7435 = _t1605;
        v7436 = _t1606;
        v7437 = _t1607;
        v7438 = _t1608;
        v7439 = _t1609;
        v7440 = _t1610;
        v7441 = _t1611;
        v7442 = _t1612;
        v7443 = _t1613;
        v7444 = _t1614;
        v7445 = _t1615;
        v7446 = _t1616;
        v7447 = _t1617;
        v7448 = _t1618;
        v7449 = _t1619;
        v7450 = _t1620;
        v7451 = _t1621;
        v7452 = _t1622;
        v7453 = _t1623;
        v7454 = _t1624;
        v7455 = _t1625;
        v7456 = _t1626;
        v7457 = _t1627;
        v7458 = _t1628;
        v7459 = _t1629;
        v7460 = _t1630;
        v7461 = _t1631;
        v7462 = _t1632;
        v7463 = _t1633;
        _t332 = 7432u;
    }
    if (_t332 == 7377u)
    {
        uint _t1634 = v6417;
        uint _t1635 = v6409;
        uint _t1636 = v5824;
        uint _t1637 = v6410;
        uint _t1638 = 0u;
        uint _t1639 = 0u;
        uint _t1640 = 0u;
        uint _t1641 = v5826;
        uint _t1642 = v5828;
        uint _t1643 = v5829;
        uint _t1644 = v5830;
        uint _t1645 = v5831;
        uint _t1646 = v5832;
        uint _t1647 = v5833;
        uint _t1648 = v5834;
        uint _t1649 = v5835;
        uint _t1650 = v3960;
        uint _t1651 = v3961;
        float _t1652 = v3962;
        uint _t1653 = v2593;
        float _t1654 = v6411;
        float _t1655 = v6412;
        float _t1656 = v6413;
        float _t1657 = v233;
        float _t1658 = 0.0f;
        float _t1659 = v4486;
        float _t1660 = v4487;
        float _t1661 = v6414;
        float _t1662 = v6415;
        float _t1663 = v6416;
        v7379 = _t1634;
        v7380 = _t1635;
        v7381 = _t1636;
        v7382 = _t1637;
        v7383 = _t1638;
        v7384 = _t1639;
        v7385 = _t1640;
        v7386 = _t1641;
        v7387 = _t1642;
        v7388 = _t1643;
        v7389 = _t1644;
        v7390 = _t1645;
        v7391 = _t1646;
        v7392 = _t1647;
        v7393 = _t1648;
        v7394 = _t1649;
        v7395 = _t1650;
        v7396 = _t1651;
        v7397 = _t1652;
        v7398 = _t1653;
        v7399 = _t1654;
        v7400 = _t1655;
        v7401 = _t1656;
        v7402 = _t1657;
        v7403 = _t1658;
        v7404 = _t1659;
        v7405 = _t1660;
        v7406 = _t1661;
        v7407 = _t1662;
        v7408 = _t1663;
        _t332 = 7378u;
    }
    if (_t332 == 7378u)
    {
        v7409 = ((v495 >> 16u) & 255u);
        bool v7410 = (v7409 == 255u);
        if (v7410) {
            _t332 = 7422u;
        } else {
            _t332 = 7411u;
        }
    }
    if (_t332 == 7411u)
    {
        uint v7412 = (v7409 << 2u);
        uint v7413 = (v4826 + v7412);
        uint v7414 = (v7413 + v4822);
        bool v7415 = (v7414 < v4822);
        uint v7416 = (v7415 ? v7413 : v7414);
        uint v7417 = min(v7416, 2147483584u);
        float4 v7418 = float4(asfloat(h_ByteAddressBuffer(v4810).Load(v7417)), 0.0f, 0.0f, 0.0f);
        float v7419 = v7418.x;
        float v7420 = WaveReadLaneFirst(v7419);
        uint v7421 = asuint(v7420);
        uint _t1664 = 0u;
        uint _t1665 = 0u;
        uint _t1666 = v4825;
        uint _t1667 = v7413;
        uint _t1668 = v7421;
        v7424 = _t1664;
        v7425 = _t1665;
        v7426 = _t1666;
        v7427 = _t1667;
        v7428 = _t1668;
        _t332 = 7423u;
    }
    if (_t332 == 7422u)
    {
        uint _t1669 = v7379;
        uint _t1670 = v7380;
        uint _t1671 = v7381;
        uint _t1672 = v7384;
        uint _t1673 = v4881;
        v7424 = _t1669;
        v7425 = _t1670;
        v7426 = _t1671;
        v7427 = _t1672;
        v7428 = _t1673;
        _t332 = 7423u;
    }
    if (_t332 == 7423u)
    {
        uint v7429 = WaveReadLaneFirst(v7428);
        bool v7430 = IsHelperLane();
        uint v7431 = (v7430 ? v7428 : v7429);
        uint _t1674 = v7424;
        uint _t1675 = v7425;
        uint _t1676 = v7426;
        uint _t1677 = v7382;
        uint _t1678 = v7383;
        uint _t1679 = v7427;
        uint _t1680 = v7385;
        uint _t1681 = v7386;
        uint _t1682 = v7387;
        uint _t1683 = v7388;
        uint _t1684 = v7389;
        uint _t1685 = v7390;
        uint _t1686 = v7391;
        uint _t1687 = v7392;
        uint _t1688 = v7393;
        uint _t1689 = v7394;
        uint _t1690 = v7395;
        uint _t1691 = v7396;
        uint _t1692 = v7431;
        float _t1693 = v7397;
        uint _t1694 = v7398;
        float _t1695 = v7399;
        float _t1696 = v7400;
        float _t1697 = v7401;
        float _t1698 = v7402;
        float _t1699 = v7403;
        float _t1700 = v7404;
        float _t1701 = v7405;
        float _t1702 = v7406;
        float _t1703 = v7407;
        float _t1704 = v7408;
        v7433 = _t1674;
        v7434 = _t1675;
        v7435 = _t1676;
        v7436 = _t1677;
        v7437 = _t1678;
        v7438 = _t1679;
        v7439 = _t1680;
        v7440 = _t1681;
        v7441 = _t1682;
        v7442 = _t1683;
        v7443 = _t1684;
        v7444 = _t1685;
        v7445 = _t1686;
        v7446 = _t1687;
        v7447 = _t1688;
        v7448 = _t1689;
        v7449 = _t1690;
        v7450 = _t1691;
        v7451 = _t1692;
        v7452 = _t1693;
        v7453 = _t1694;
        v7454 = _t1695;
        v7455 = _t1696;
        v7456 = _t1697;
        v7457 = _t1698;
        v7458 = _t1699;
        v7459 = _t1700;
        v7460 = _t1701;
        v7461 = _t1702;
        v7462 = _t1703;
        v7463 = _t1704;
        _t332 = 7432u;
    }
    if (_t332 == 7432u)
    {
        bool v7464 = (int(v7451) < int(0u));
        if (v7464) {
            _t332 = 7637u;
        } else {
            _t332 = 7465u;
        }
    }
    if (_t332 == 7465u)
    {
        uint v7466 = (v7451 + 2u);
        uint v7467 = (v7466 * 100u);
        uint v7468 = (v7467 + 16u);
        float v7475 = WaveReadLaneFirst(asfloat(h_t252_6));
        uint v7476 = asuint(v7475);
        uint v7477 = (v7476 >> 31u);
        bool v7478 = (v7477 != 0u);
        uint v7479 = (v7478 ? HEAP_VIEW_SLOT : v7476);
        uint v7480 = (v7476 << 4u);
        uint v7481 = min(v7479, NULL_SLOT);
        float v7489 = WaveReadLaneFirst(asfloat(h_t253_18));
        uint v7490 = asuint(v7489);
        uint v7491 = (v7478 ? v7480 : v7490);
        uint v7492 = (v7467 + v7491);
        bool v7493 = (v7492 < v7491);
        uint v7494 = (v7493 ? v7467 : v7492);
        uint v7495 = min(v7494, 2147483584u);
        float3 _cl58 = asfloat(h_ByteAddressBuffer(v7481).Load3(v7495));
        float v7497 = _cl58.x;
        uint v7498 = asuint(v7497);
        float v7505 = _cl58.y;
        uint v7506 = asuint(v7505);
        float v7513 = _cl58.z;
        uint v7514 = asuint(v7513);
        uint v7515 = (v7468 + v7491);
        bool v7516 = (v7515 < v7491);
        uint v7517 = (v7516 ? v7468 : v7515);
        uint v7518 = min(v7517, 2147483584u);
        float4 v7519 = float4(asfloat(h_ByteAddressBuffer(v7481).Load(v7518)), 0.0f, 0.0f, 0.0f);
        float v7520 = v7519.x;
        uint v7521 = asuint(v7520);
        uint v7522 = (v7467 + 32u);
        uint v7523 = (v7467 + 48u);
        uint v7524 = (v7522 + v7491);
        bool v7525 = (v7524 < v7491);
        uint v7526 = (v7525 ? v7522 : v7524);
        uint v7527 = min(v7526, 2147483584u);
        float4 v7528 = float4(asfloat(h_ByteAddressBuffer(v7481).Load(v7527)), 0.0f, 0.0f, 0.0f);
        float v7529 = v7528.x;
        uint v7530 = asuint(v7529);
        uint v7531 = (v7523 + v7491);
        bool v7532 = (v7531 < v7491);
        uint v7533 = (v7532 ? v7523 : v7531);
        uint v7534 = min(v7533, 2147483584u);
        float4 _cl59 = asfloat(h_ByteAddressBuffer(v7481).Load4(v7534));
        float v7536 = _cl59.x;
        uint v7537 = asuint(v7536);
        float v7545 = _cl59.y;
        uint v7546 = asuint(v7545);
        float v7553 = _cl59.z;
        uint v7554 = asuint(v7553);
        float v7561 = _cl59.w;
        uint v7562 = asuint(v7561);
        uint v7563 = (v7467 + 64u);
        uint v7564 = (v7563 + v7491);
        bool v7565 = (v7564 < v7491);
        uint v7566 = (v7565 ? v7563 : v7564);
        uint v7567 = min(v7566, 2147483584u);
        float4 _cl60 = asfloat(h_ByteAddressBuffer(v7481).Load4(v7567));
        float v7569 = _cl60.x;
        uint v7570 = asuint(v7569);
        float v7577 = _cl60.y;
        uint v7578 = asuint(v7577);
        float v7585 = _cl60.z;
        uint v7586 = asuint(v7585);
        float v7593 = _cl60.w;
        uint v7594 = asuint(v7593);
        uint v7595 = (v7467 + 80u);
        uint v7596 = (v7595 + v7491);
        bool v7597 = (v7596 < v7491);
        uint v7598 = (v7597 ? v7595 : v7596);
        uint v7599 = min(v7598, 2147483584u);
        float4 _cl61 = asfloat(h_ByteAddressBuffer(v7481).Load4(v7599));
        float v7601 = _cl61.x;
        uint v7602 = asuint(v7601);
        float v7608 = _cl61.y;
        uint v7609 = asuint(v7608);
        float v7616 = _cl61.z;
        uint v7617 = asuint(v7616);
        float v7624 = _cl61.w;
        uint v7625 = asuint(v7624);
        uint v7626 = (v7467 + 96u);
        uint v7627 = (v7626 + v7491);
        bool v7628 = (v7627 < v7491);
        uint v7629 = (v7628 ? v7626 : v7627);
        uint v7630 = min(v7629, 2147483584u);
        float4 v7631 = float4(asfloat(h_ByteAddressBuffer(v7481).Load(v7630)), 0.0f, 0.0f, 0.0f);
        float v7632 = v7631.x;
        uint v7633 = asuint(v7632);
        uint v7634 = (v7514 | v7498);
        bool v7635 = (v7634 != 0u);
        uint v7636 = (v7635 ? 4294967295u : 0u);
        uint _t1705 = v7498;
        uint _t1706 = v7506;
        uint _t1707 = v7514;
        uint _t1708 = v7609;
        uint _t1709 = v7617;
        uint _t1710 = v7625;
        uint _t1711 = v7633;
        uint _t1712 = v7521;
        uint _t1713 = v7546;
        uint _t1714 = v7554;
        uint _t1715 = v7562;
        uint _t1716 = v7570;
        uint _t1717 = v7578;
        uint _t1718 = v7586;
        uint _t1719 = v7594;
        uint _t1720 = v7602;
        uint _t1721 = v7537;
        uint _t1722 = v7530;
        uint _t1723 = v7636;
        v7639 = _t1705;
        v7640 = _t1706;
        v7641 = _t1707;
        v7642 = _t1708;
        v7643 = _t1709;
        v7644 = _t1710;
        v7645 = _t1711;
        v7646 = _t1712;
        v7647 = _t1713;
        v7648 = _t1714;
        v7649 = _t1715;
        v7650 = _t1716;
        v7651 = _t1717;
        v7652 = _t1718;
        v7653 = _t1719;
        v7654 = _t1720;
        v7655 = _t1721;
        v7656 = _t1722;
        v7657 = _t1723;
        _t332 = 7638u;
    }
    if (_t332 == 7637u)
    {
        uint _t1724 = v7433;
        uint _t1725 = v7434;
        uint _t1726 = v7435;
        uint _t1727 = v7436;
        uint _t1728 = v7437;
        uint _t1729 = v7438;
        uint _t1730 = v7439;
        uint _t1731 = v7440;
        uint _t1732 = v7441;
        uint _t1733 = v7442;
        uint _t1734 = v7443;
        uint _t1735 = v7444;
        uint _t1736 = v7445;
        uint _t1737 = v7446;
        uint _t1738 = v7447;
        uint _t1739 = v7448;
        uint _t1740 = v7449;
        uint _t1741 = v7450;
        uint _t1742 = 0u;
        v7639 = _t1724;
        v7640 = _t1725;
        v7641 = _t1726;
        v7642 = _t1727;
        v7643 = _t1728;
        v7644 = _t1729;
        v7645 = _t1730;
        v7646 = _t1731;
        v7647 = _t1732;
        v7648 = _t1733;
        v7649 = _t1734;
        v7650 = _t1735;
        v7651 = _t1736;
        v7652 = _t1737;
        v7653 = _t1738;
        v7654 = _t1739;
        v7655 = _t1740;
        v7656 = _t1741;
        v7657 = _t1742;
        _t332 = 7638u;
    }
    if (_t332 == 7638u)
    {
        bool v7658 = (4294967295u == v7657);
        if (v7658) {
            _t332 = 7660u;
        } else {
            _t332 = 7659u;
        }
    }
    if (_t332 == 7659u)
    {
        float _t1743 = v7452;
        float _t1744 = v400;
        uint _t1745 = v7453;
        float _t1746 = v7454;
        float _t1747 = v3158;
        float _t1748 = v3159;
        float _t1749 = v3160;
        float _t1750 = v7455;
        float _t1751 = v7456;
        float _t1752 = 0.0f;
        float _t1753 = v7457;
        float _t1754 = v7458;
        float _t1755 = v7459;
        float _t1756 = v7460;
        float _t1757 = 1.0f;
        float _t1758 = 0.0f;
        v8988 = _t1743;
        v8989 = _t1744;
        v8990 = _t1745;
        v8991 = _t1746;
        v8992 = _t1747;
        v8993 = _t1748;
        v8994 = _t1749;
        v8995 = _t1750;
        v8996 = _t1751;
        v8997 = _t1752;
        v8998 = _t1753;
        v8999 = _t1754;
        v9000 = _t1755;
        v9001 = _t1756;
        v9002 = _t1757;
        v9003 = _t1758;
        _t332 = 8987u;
    }
    if (_t332 == 7660u)
    {
        bool v7661 = (v7639 == 0u);
        if (v7661) {
            _t332 = 8206u;
        } else {
            _t332 = 7662u;
        }
    }
    if (_t332 == 7662u)
    {
        uint v7663 = (v7654 & 1048576u);
        bool v7664 = (v7663 == 0u);
        if (v7664) {
            _t332 = 7691u;
        } else {
            _t332 = 7665u;
        }
    }
    if (_t332 == 7665u)
    {
        uint v7666 = (v7639 >> 24u);
        float v7667 = float(v7666);
        uint v7668 = (v7639 & 255u);
        float v7669 = float(v7668);
        uint v7670 = (v7639 >> 8u);
        uint v7671 = (v7670 & 255u);
        float v7672 = float(v7671);
        uint v7673 = (v7639 >> 16u);
        uint v7674 = (v7673 & 255u);
        float v7675 = float(v7674);
        float v7678 = (0.00392156886f * v7667);
        float v7681 = (0.00392156886f * v7669);
        uint v7682 = asuint(v7681);
        float v7685 = (0.00392156886f * v7672);
        uint v7686 = asuint(v7685);
        float v7689 = (0.00392156886f * v7675);
        uint v7690 = asuint(v7689);
        uint _t1759 = v7682;
        uint _t1760 = v7686;
        uint _t1761 = v7690;
        float _t1762 = v7678;
        v7708 = _t1759;
        v7709 = _t1760;
        v7710 = _t1761;
        v7711 = _t1762;
        _t332 = 7707u;
    }
    if (_t332 == 7691u)
    {
        uint v7692 = (v7639 << 5u);
        uint v7693 = (v7692 >> 5u);
        uint v7694 = min(v7693, TITLE_LIMIT);
        float4 v7699 = h_Texture2D_float4(v7694).Sample(heap_samp(80u), float2(v177, v178));
        float v7700 = v7699.x;
        uint v7701 = asuint(v7700);
        float v7702 = v7699.y;
        uint v7703 = asuint(v7702);
        float v7704 = v7699.z;
        uint v7705 = asuint(v7704);
        float v7706 = v7699.w;
        uint _t1763 = v7701;
        uint _t1764 = v7703;
        uint _t1765 = v7705;
        float _t1766 = v7706;
        v7708 = _t1763;
        v7709 = _t1764;
        v7710 = _t1765;
        v7711 = _t1766;
        _t332 = 7707u;
    }
    if (_t332 == 7707u)
    {
        uint v7712 = (v7656 >> 24u);
        float v7713 = float(v7712);
        float v7716 = (0.00392156886f * v7711);
        uint v7717 = (v7654 & 4096u);
        bool v7718 = (v7717 != 0u);
        v7723 = (v7716 * v7713);
        v7724 = asuint(v7723);
        if (v7718) {
            _t332 = 8205u;
        } else {
            _t332 = 7725u;
        }
    }
    if (_t332 == 7725u)
    {
        bool v7726 = (v7648 < 16777216u);
        if (v7726) {
            _t332 = 7817u;
        } else {
            _t332 = 7727u;
        }
    }
    if (_t332 == 7727u)
    {
        uint v7728 = (v7648 & 255u);
        v7729 = float(v7728);
        uint v7730 = (v7648 >> 8u);
        uint v7731 = (v7730 & 255u);
        v7732 = float(v7731);
        uint v7733 = (v7648 >> 16u);
        uint v7734 = (v7733 & 255u);
        v7735 = float(v7734);
        uint v7736 = (v7648 >> 24u);
        v7737 = float(v7736);
        v7738 = asfloat(v7709);
        v7739 = (0.5f > v7738);
        if (v7739) {
            _t332 = 7741u;
        } else {
            _t332 = 7740u;
        }
    }
    if (_t332 == 7740u)
    {
        float _t1767 = v7729;
        float _t1768 = v7735;
        float _t1769 = v7732;
        uint _t1770 = v7708;
        uint _t1771 = v7710;
        uint _t1772 = v7709;
        float _t1773 = v7461;
        v7761 = _t1767;
        v7762 = _t1768;
        v7763 = _t1769;
        v7764 = _t1770;
        v7765 = _t1771;
        v7766 = _t1772;
        v7767 = _t1773;
        _t332 = 7760u;
    }
    if (_t332 == 7741u)
    {
        uint v7742 = (v7647 & 255u);
        float v7743 = float(v7742);
        uint v7744 = (v7647 >> 8u);
        uint v7745 = (v7744 & 255u);
        float v7746 = float(v7745);
        uint v7747 = (v7647 >> 16u);
        uint v7748 = (v7747 & 255u);
        float v7749 = float(v7748);
        float v7750 = (v7738 + v7738);
        float v7751 = (v7729 - v7743);
        float v7752 = (v7732 - v7746);
        float v7753 = (v7735 - v7749);
        float v7754 = mad(v7751, v7750, v7743);
        uint v7755 = asuint(v7754);
        float v7756 = mad(v7752, v7750, v7746);
        uint v7757 = asuint(v7756);
        float v7758 = mad(v7753, v7750, v7749);
        uint v7759 = asuint(v7758);
        float _t1774 = v7751;
        float _t1775 = v7753;
        float _t1776 = v7752;
        uint _t1777 = v7755;
        uint _t1778 = v7757;
        uint _t1779 = v7759;
        float _t1780 = v7750;
        v7761 = _t1774;
        v7762 = _t1775;
        v7763 = _t1776;
        v7764 = _t1777;
        v7765 = _t1778;
        v7766 = _t1779;
        v7767 = _t1780;
        _t332 = 7760u;
    }
    if (_t332 == 7760u)
    {
        if (v7739) {
            _t332 = 7788u;
        } else {
            _t332 = 7768u;
        }
    }
    if (_t332 == 7768u)
    {
        uint v7769 = (v7649 >> 16u);
        uint v7770 = (v7769 & 255u);
        float v7771 = float(v7770);
        uint v7772 = (v7649 >> 8u);
        uint v7773 = (v7772 & 255u);
        float v7774 = float(v7773);
        uint v7775 = (v7649 & 255u);
        float v7776 = float(v7775);
        float v7777 = (v7738 + -0.5f);
        float v7778 = (v7777 * 2.0f);
        float v7779 = (v7771 - v7762);
        float v7780 = (v7774 - v7763);
        float v7781 = (v7776 - v7761);
        float v7782 = mad(v7779, v7778, v7762);
        uint v7783 = asuint(v7782);
        float v7784 = mad(v7780, v7778, v7763);
        uint v7785 = asuint(v7784);
        float v7786 = mad(v7781, v7778, v7761);
        uint v7787 = asuint(v7786);
        uint _t1781 = v7787;
        uint _t1782 = v7785;
        uint _t1783 = v7783;
        float _t1784 = v7778;
        v7790 = _t1781;
        v7791 = _t1782;
        v7792 = _t1783;
        v7793 = _t1784;
        _t332 = 7789u;
    }
    if (_t332 == 7788u)
    {
        uint _t1785 = v7764;
        uint _t1786 = v7765;
        uint _t1787 = v7766;
        float _t1788 = v7767;
        v7790 = _t1785;
        v7791 = _t1786;
        v7792 = _t1787;
        v7793 = _t1788;
        _t332 = 7789u;
    }
    if (_t332 == 7789u)
    {
        float v7794 = asfloat(v7792);
        float v7795 = (0.00392156886f * v7794);
        float v7796 = (0.00392156886f * v7737);
        float v7797 = asfloat(v7791);
        float v7798 = (0.00392156886f * v7797);
        float v7799 = asfloat(v7790);
        float v7800 = (0.00392156886f * v7799);
        float v7805 = (v7795 * v7796);
        uint v7806 = asuint(v7805);
        float v7810 = (v7798 * v7796);
        uint v7811 = asuint(v7810);
        float v7815 = (v7800 * v7796);
        uint v7816 = asuint(v7815);
        float _t1789 = v7805;
        uint _t1790 = v7724;
        float _t1791 = v7810;
        float _t1792 = v7815;
        uint _t1793 = v7816;
        uint _t1794 = v7806;
        uint _t1795 = v7811;
        float _t1796 = v7793;
        v7819 = _t1789;
        v7820 = _t1790;
        v7821 = _t1791;
        v7822 = _t1792;
        v7823 = _t1793;
        v7824 = _t1794;
        v7825 = _t1795;
        v7826 = _t1796;
        _t332 = 7818u;
    }
    if (_t332 == 7817u)
    {
        float _t1797 = 0.0f;
        uint _t1798 = 0u;
        float _t1799 = 0.0f;
        float _t1800 = 0.0f;
        uint _t1801 = v7708;
        uint _t1802 = v7710;
        uint _t1803 = v7709;
        float _t1804 = v7461;
        v7819 = _t1797;
        v7820 = _t1798;
        v7821 = _t1799;
        v7822 = _t1800;
        v7823 = _t1801;
        v7824 = _t1802;
        v7825 = _t1803;
        v7826 = _t1804;
        _t332 = 7818u;
    }
    if (_t332 == 7818u)
    {
        bool v7827 = (v7652 < 16777216u);
        if (v7827) {
            _t332 = 7937u;
        } else {
            _t332 = 7828u;
        }
    }
    if (_t332 == 7828u)
    {
        uint v7829 = (v7652 & 255u);
        v7830 = float(v7829);
        uint v7831 = (v7652 >> 8u);
        uint v7832 = (v7831 & 255u);
        v7833 = float(v7832);
        uint v7834 = (v7652 >> 16u);
        uint v7835 = (v7834 & 255u);
        v7836 = float(v7835);
        uint v7837 = (v7652 >> 24u);
        v7838 = float(v7837);
        v7839 = asfloat(v7709);
        v7840 = (0.5f > v7839);
        if (v7840) {
            _t332 = 7842u;
        } else {
            _t332 = 7841u;
        }
    }
    if (_t332 == 7841u)
    {
        float _t1805 = v7830;
        float _t1806 = v7833;
        float _t1807 = v7836;
        float _t1808 = v7462;
        float _t1809 = v7463;
        float _t1810 = v5639;
        v7859 = _t1805;
        v7860 = _t1806;
        v7861 = _t1807;
        v7862 = _t1808;
        v7863 = _t1809;
        v7864 = _t1810;
        _t332 = 7858u;
    }
    if (_t332 == 7842u)
    {
        uint v7843 = (v7651 & 255u);
        float v7844 = float(v7843);
        uint v7845 = (v7651 >> 8u);
        uint v7846 = (v7845 & 255u);
        float v7847 = float(v7846);
        uint v7848 = (v7651 >> 16u);
        uint v7849 = (v7848 & 255u);
        float v7850 = float(v7849);
        float v7851 = (v7839 + v7839);
        float v7852 = (v7830 - v7844);
        float v7853 = (v7833 - v7847);
        float v7854 = (v7836 - v7850);
        float v7855 = mad(v7852, v7851, v7844);
        float v7856 = mad(v7853, v7851, v7847);
        float v7857 = mad(v7854, v7851, v7850);
        float _t1811 = v7852;
        float _t1812 = v7853;
        float _t1813 = v7854;
        float _t1814 = v7855;
        float _t1815 = v7856;
        float _t1816 = v7857;
        v7859 = _t1811;
        v7860 = _t1812;
        v7861 = _t1813;
        v7862 = _t1814;
        v7863 = _t1815;
        v7864 = _t1816;
        _t332 = 7858u;
    }
    if (_t332 == 7858u)
    {
        if (v7840) {
            _t332 = 7882u;
        } else {
            _t332 = 7865u;
        }
    }
    if (_t332 == 7865u)
    {
        uint v7866 = (v7653 >> 16u);
        uint v7867 = (v7866 & 255u);
        float v7868 = float(v7867);
        uint v7869 = (v7653 >> 8u);
        uint v7870 = (v7869 & 255u);
        float v7871 = float(v7870);
        uint v7872 = (v7653 & 255u);
        float v7873 = float(v7872);
        float v7874 = (v7839 + -0.5f);
        float v7875 = (v7874 * 2.0f);
        float v7876 = (v7868 - v7861);
        float v7877 = (v7871 - v7860);
        float v7878 = (v7873 - v7859);
        float v7879 = mad(v7876, v7875, v7861);
        float v7880 = mad(v7877, v7875, v7860);
        float v7881 = mad(v7878, v7875, v7859);
        float _t1817 = v7881;
        float _t1818 = v7880;
        float _t1819 = v7879;
        v7884 = _t1817;
        v7885 = _t1818;
        v7886 = _t1819;
        _t332 = 7883u;
    }
    if (_t332 == 7882u)
    {
        float _t1820 = v7862;
        float _t1821 = v7863;
        float _t1822 = v7864;
        v7884 = _t1820;
        v7885 = _t1821;
        v7886 = _t1822;
        _t332 = 7883u;
    }
    if (_t332 == 7883u)
    {
        float v7887 = (0.00392156886f * v7838);
        float v7888 = (0.00392156886f * v7885);
        float v7889 = (0.00392156886f * v7886);
        v7890 = (0.00392156886f * v7884);
        float v7891 = asfloat(v7820);
        float v7892 = asfloat(v7708);
        float v7899 = max(v7891, v7892);
        v7905 = (v7887 * v7892);
        float v7906 = (asfloat(0x80000000u) - v7887);
        v7907 = mad(v7906, v7892, 1.0f);
        v7913 = min(v7899, v7723);
        v7914 = asuint(v7913);
        float v7915 = (v7889 * v7905);
        bool v7916 = (v7889 == 0.0f);
        bool v7917 = (v7905 == 0.0f);
        bool v7918 = (v7916 || v7917);
        float v7919 = (v7918 ? 0.0f : v7915);
        float v7920 = (v7888 * v7905);
        bool v7921 = (v7888 == 0.0f);
        bool v7922 = (v7921 || v7917);
        float v7923 = (v7922 ? 0.0f : v7920);
        float v7924 = (v7905 * v7890);
        bool v7925 = (v7890 == 0.0f);
        bool v7926 = (v7917 || v7925);
        float v7927 = (v7926 ? 0.0f : v7924);
        v7928 = mad(v7907, v7819, v7919);
        v7929 = asuint(v7928);
        v7930 = mad(v7907, v7821, v7923);
        v7931 = asuint(v7930);
        v7932 = mad(v7907, v7822, v7927);
        v7933 = asuint(v7932);
        bool v7934 = (v7643 < 16777216u);
        if (v7934) {
            _t332 = 7936u;
        } else {
            _t332 = 7935u;
        }
    }
    if (_t332 == 7935u)
    {
        float _t1823 = v7928;
        uint _t1824 = v7914;
        float _t1825 = v7930;
        float _t1826 = v7932;
        float _t1827 = v7905;
        float _t1828 = v7890;
        float _t1829 = v7907;
        v7941 = _t1823;
        v7942 = _t1824;
        v7943 = _t1825;
        v7944 = _t1826;
        v7945 = _t1827;
        v7946 = _t1828;
        v7947 = _t1829;
        _t332 = 7940u;
    }
    if (_t332 == 7936u)
    {
        float _t1830 = v7913;
        uint _t1831 = v7933;
        uint _t1832 = v7929;
        uint _t1833 = v7931;
        v8054 = _t1830;
        v8055 = _t1831;
        v8056 = _t1832;
        v8057 = _t1833;
        _t332 = 8053u;
    }
    if (_t332 == 7937u)
    {
        bool v7938 = (v7643 < 16777216u);
        if (v7938) {
            _t332 = 8052u;
        } else {
            _t332 = 7939u;
        }
    }
    if (_t332 == 7939u)
    {
        float _t1834 = v7819;
        uint _t1835 = v7820;
        float _t1836 = v7821;
        float _t1837 = v7822;
        float _t1838 = v7826;
        float _t1839 = v7462;
        float _t1840 = v7463;
        v7941 = _t1834;
        v7942 = _t1835;
        v7943 = _t1836;
        v7944 = _t1837;
        v7945 = _t1838;
        v7946 = _t1839;
        v7947 = _t1840;
        _t332 = 7940u;
    }
    if (_t332 == 7940u)
    {
        uint v7948 = (v7643 & 255u);
        v7949 = float(v7948);
        uint v7950 = (v7643 >> 8u);
        uint v7951 = (v7950 & 255u);
        v7952 = float(v7951);
        uint v7953 = (v7643 >> 16u);
        uint v7954 = (v7953 & 255u);
        v7955 = float(v7954);
        uint v7956 = (v7643 >> 24u);
        v7957 = float(v7956);
        v7958 = asfloat(v7709);
        v7959 = (0.5f > v7958);
        if (v7959) {
            _t332 = 7961u;
        } else {
            _t332 = 7960u;
        }
    }
    if (_t332 == 7960u)
    {
        float _t1841 = v7949;
        float _t1842 = v7952;
        float _t1843 = v7955;
        float _t1844 = v7945;
        float _t1845 = v7946;
        float _t1846 = v7947;
        v7978 = _t1841;
        v7979 = _t1842;
        v7980 = _t1843;
        v7981 = _t1844;
        v7982 = _t1845;
        v7983 = _t1846;
        _t332 = 7977u;
    }
    if (_t332 == 7961u)
    {
        uint v7962 = (v7642 & 255u);
        float v7963 = float(v7962);
        uint v7964 = (v7642 >> 8u);
        uint v7965 = (v7964 & 255u);
        float v7966 = float(v7965);
        uint v7967 = (v7642 >> 16u);
        uint v7968 = (v7967 & 255u);
        float v7969 = float(v7968);
        float v7970 = (v7958 + v7958);
        float v7971 = (v7949 - v7963);
        float v7972 = (v7952 - v7966);
        float v7973 = (v7955 - v7969);
        float v7974 = mad(v7971, v7970, v7963);
        float v7975 = mad(v7972, v7970, v7966);
        float v7976 = mad(v7973, v7970, v7969);
        float _t1847 = v7971;
        float _t1848 = v7972;
        float _t1849 = v7973;
        float _t1850 = v7976;
        float _t1851 = v7975;
        float _t1852 = v7974;
        v7978 = _t1847;
        v7979 = _t1848;
        v7980 = _t1849;
        v7981 = _t1850;
        v7982 = _t1851;
        v7983 = _t1852;
        _t332 = 7977u;
    }
    if (_t332 == 7977u)
    {
        if (v7959) {
            _t332 = 8001u;
        } else {
            _t332 = 7984u;
        }
    }
    if (_t332 == 7984u)
    {
        uint v7985 = (v7644 >> 16u);
        uint v7986 = (v7985 & 255u);
        float v7987 = float(v7986);
        uint v7988 = (v7644 >> 8u);
        uint v7989 = (v7988 & 255u);
        float v7990 = float(v7989);
        uint v7991 = (v7644 & 255u);
        float v7992 = float(v7991);
        float v7993 = (v7958 + -0.5f);
        float v7994 = (v7993 * 2.0f);
        float v7995 = (v7987 - v7980);
        float v7996 = (v7990 - v7979);
        float v7997 = (v7992 - v7978);
        float v7998 = mad(v7995, v7994, v7980);
        float v7999 = mad(v7996, v7994, v7979);
        float v8000 = mad(v7997, v7994, v7978);
        float _t1853 = v7998;
        float _t1854 = v7999;
        float _t1855 = v8000;
        v8003 = _t1853;
        v8004 = _t1854;
        v8005 = _t1855;
        _t332 = 8002u;
    }
    if (_t332 == 8001u)
    {
        float _t1856 = v7981;
        float _t1857 = v7982;
        float _t1858 = v7983;
        v8003 = _t1856;
        v8004 = _t1857;
        v8005 = _t1858;
        _t332 = 8002u;
    }
    if (_t332 == 8002u)
    {
        float v8006 = (0.00392156886f * v7957);
        float v8007 = (0.00392156886f * v8005);
        float v8008 = (0.00392156886f * v8004);
        float v8009 = (0.00392156886f * v8003);
        float v8010 = asfloat(v7942);
        float v8011 = asfloat(v7710);
        float v8018 = max(v8010, v8011);
        float v8024 = (v8006 * v8011);
        float v8025 = (asfloat(0x80000000u) - v8006);
        float v8026 = mad(v8025, v8011, 1.0f);
        float v8027 = (v8024 * v8007);
        bool v8028 = (v8024 == 0.0f);
        bool v8029 = (v8007 == 0.0f);
        bool v8030 = (v8028 || v8029);
        float v8031 = (v8030 ? 0.0f : v8027);
        float v8032 = (v8008 * v8024);
        bool v8033 = (v8008 == 0.0f);
        bool v8034 = (v8033 || v8028);
        float v8035 = (v8034 ? 0.0f : v8032);
        float v8036 = (v8009 * v8024);
        bool v8037 = (v8009 == 0.0f);
        bool v8038 = (v8037 || v8028);
        float v8039 = (v8038 ? 0.0f : v8036);
        float v8040 = mad(v8026, v7944, v8031);
        uint v8041 = asuint(v8040);
        float v8042 = mad(v8026, v7943, v8035);
        uint v8043 = asuint(v8042);
        float v8044 = mad(v8026, v7941, v8039);
        uint v8045 = asuint(v8044);
        float v8051 = min(v8018, v7723);
        float _t1859 = v8051;
        uint _t1860 = v8041;
        uint _t1861 = v8045;
        uint _t1862 = v8043;
        v8054 = _t1859;
        v8055 = _t1860;
        v8056 = _t1861;
        v8057 = _t1862;
        _t332 = 8053u;
    }
    if (_t332 == 8052u)
    {
        float _t1863 = v7723;
        uint _t1864 = v7823;
        uint _t1865 = v7824;
        uint _t1866 = v7825;
        v8054 = _t1863;
        v8055 = _t1864;
        v8056 = _t1865;
        v8057 = _t1866;
        _t332 = 8053u;
    }
    if (_t332 == 8053u)
    {
        v8058 = asfloat(v7650);
        bool v8059 = (v8058 == 1.0f);
        if (v8059) {
            _t332 = 8150u;
        } else {
            _t332 = 8060u;
        }
    }
    if (_t332 == 8060u)
    {
        float v8061 = asfloat(v8057);
        float v8062 = asfloat(v8056);
        float v8069 = max(v8061, v8062);
        float v8073 = min(v8061, v8062);
        bool v8075 = (v8061 < v8062);
        float v8076 = asfloat(v8055);
        float v8082 = min(v8076, v8069);
        float v8087 = max(v8076, v8069);
        float v8088 = (v8075 ? -1.0f : 0.0f);
        float v8089 = (v8075 ? 0.666666687f : -0.333333343f);
        float v8095 = min(v8082, v8073);
        bool v8096 = (v8076 < v8069);
        float v8097 = (v8082 - v8073);
        float v8098 = (v8087 - v8095);
        float v8099 = (v8096 ? v8089 : v8088);
        float v8100 = (1.00000001e-10f + v8087);
        float v8101 = mad(6.0f, v8098, 1.00000001e-10f);
        float v8102 = (1.0f / v8100);
        float v8103 = (1.0f / v8101);
        float v8104 = (v8098 * v8102);
        bool v8105 = (v8098 == 0.0f);
        bool v8106 = (v8102 == 0.0f);
        bool v8107 = (v8105 || v8106);
        float v8108 = (v8107 ? 0.0f : v8104);
        float v8109 = mad(v8097, v8103, v8099);
        float v8110 = (v8058 * v8108);
        bool v8111 = (v8058 == 0.0f);
        bool v8112 = (v8108 == 0.0f);
        bool v8113 = (v8111 || v8112);
        float v8114 = (v8113 ? 0.0f : v8110);
        float v8115 = abs(v8109);
        float v8116 = mad(v8115, 6.0f, -3.0f);
        float v8117 = mad(6.0f, v8115, -2.0f);
        float v8118 = mad(6.0f, v8115, -4.0f);
        float v8119 = abs(v8116);
        float v8120 = (v8119 + -1.0f);
        float v8121 = saturate(v8120);
        float v8122 = abs(v8117);
        float v8123 = (2.0f - v8122);
        float v8124 = saturate(v8123);
        float v8125 = abs(v8118);
        float v8126 = (2.0f - v8125);
        float v8127 = saturate(v8126);
        float v8128 = (-1.0f + v8121);
        float v8129 = (-1.0f + v8124);
        float v8130 = (-1.0f + v8127);
        float v8131 = mad(v8128, v8114, 1.0f);
        float v8132 = mad(v8129, v8114, 1.0f);
        float v8133 = mad(v8130, v8114, 1.0f);
        float v8134 = (v8131 * v8087);
        bool v8135 = (v8131 == 0.0f);
        bool v8136 = (v8087 == 0.0f);
        bool v8137 = (v8135 || v8136);
        float v8138 = (v8137 ? 0.0f : v8134);
        uint v8139 = asuint(v8138);
        float v8140 = (v8132 * v8087);
        bool v8141 = (v8132 == 0.0f);
        bool v8142 = (v8141 || v8136);
        float v8143 = (v8142 ? 0.0f : v8140);
        uint v8144 = asuint(v8143);
        float v8145 = (v8133 * v8087);
        bool v8146 = (v8133 == 0.0f);
        bool v8147 = (v8146 || v8136);
        float v8148 = (v8147 ? 0.0f : v8145);
        uint v8149 = asuint(v8148);
        uint _t1867 = v8139;
        uint _t1868 = v8149;
        uint _t1869 = v8144;
        v8152 = _t1867;
        v8153 = _t1868;
        v8154 = _t1869;
        _t332 = 8151u;
    }
    if (_t332 == 8150u)
    {
        uint _t1870 = v8055;
        uint _t1871 = v8056;
        uint _t1872 = v8057;
        v8152 = _t1870;
        v8153 = _t1871;
        v8154 = _t1872;
        _t332 = 8151u;
    }
    if (_t332 == 8151u)
    {
        uint v8155 = (v7645 >> 8u);
        uint v8156 = (v8155 & 255u);
        float v8157 = float(v8156);
        uint v8158 = (v7654 & 65536u);
        float v8159 = (1.0f - v8054);
        bool v8160 = (v8158 == 0u);
        float v8163 = (0.00392156886f * v8157);
        float v8164 = mad(-0.00392156886f, v8157, 1.0f);
        float v8165 = mad(v8163, v7456, v8164);
        float v8166 = mad(v8163, v7455, v8164);
        float v8167 = mad(v8163, v7454, v8164);
        float v8168 = asfloat(v8152);
        float v8169 = (v8168 * v8165);
        bool v8170 = (v8168 == 0.0f);
        bool v8171 = (v8165 == 0.0f);
        bool v8172 = (v8170 || v8171);
        float v8173 = (v8172 ? 0.0f : v8169);
        float v8174 = asfloat(v8154);
        float v8175 = (v8174 * v8166);
        bool v8176 = (v8174 == 0.0f);
        bool v8177 = (v8166 == 0.0f);
        bool v8178 = (v8176 || v8177);
        float v8179 = (v8178 ? 0.0f : v8175);
        float v8180 = asfloat(v8153);
        float v8181 = (v8180 * v8167);
        bool v8182 = (v8180 == 0.0f);
        bool v8183 = (v8167 == 0.0f);
        bool v8184 = (v8182 || v8183);
        float v8185 = (v8184 ? 0.0f : v8181);
        float v8186 = (v8173 * v8054);
        bool v8187 = (v8173 == 0.0f);
        bool v8188 = (v8054 == 0.0f);
        bool v8189 = (v8187 || v8188);
        float v8190 = (v8189 ? 0.0f : v8186);
        float v8191 = (v8179 * v8054);
        bool v8192 = (v8179 == 0.0f);
        bool v8193 = (v8192 || v8188);
        float v8194 = (v8193 ? 0.0f : v8191);
        float v8195 = (v8185 * v8054);
        bool v8196 = (v8185 == 0.0f);
        bool v8197 = (v8196 || v8188);
        float v8198 = (v8197 ? 0.0f : v8195);
        float v8199 = (v8160 ? v8190 : v8173);
        float v8200 = mad(v8159, v7456, v8199);
        float v8201 = (v8160 ? v8194 : v8179);
        float v8202 = mad(v8159, v7455, v8201);
        float v8203 = (v8160 ? v8198 : v8185);
        float v8204 = mad(v8159, v7454, v8203);
        float _t1873 = v8204;
        float _t1874 = v8202;
        float _t1875 = v8200;
        float _t1876 = v8054;
        v8208 = _t1873;
        v8209 = _t1874;
        v8210 = _t1875;
        v8211 = _t1876;
        _t332 = 8207u;
    }
    if (_t332 == 8205u)
    {
        float _t1877 = v7454;
        float _t1878 = v7455;
        float _t1879 = v7456;
        float _t1880 = v7723;
        v8208 = _t1877;
        v8209 = _t1878;
        v8210 = _t1879;
        v8211 = _t1880;
        _t332 = 8207u;
    }
    if (_t332 == 8206u)
    {
        float _t1881 = v7454;
        float _t1882 = v7455;
        float _t1883 = v7456;
        float _t1884 = 0.0f;
        v8208 = _t1881;
        v8209 = _t1882;
        v8210 = _t1883;
        v8211 = _t1884;
        _t332 = 8207u;
    }
    if (_t332 == 8207u)
    {
        v8212 = (0.0f < v8211);
        v8213 = (v7640 != 0u);
        v8214 = (!(0.0f < v8211));
        bool v8215 = (v8213 ? v8214 : true);
        if (v8215) {
            _t332 = 8275u;
        } else {
            _t332 = 8216u;
        }
    }
    if (_t332 == 8216u)
    {
        uint v8217 = (v7654 & 2097152u);
        bool v8218 = (v8217 == 0u);
        if (v8218) {
            _t332 = 8231u;
        } else {
            _t332 = 8219u;
        }
    }
    if (_t332 == 8219u)
    {
        uint v8220 = (v7640 & 255u);
        float v8221 = float(v8220);
        uint v8222 = (v7640 >> 8u);
        uint v8223 = (v8222 & 255u);
        float v8224 = float(v8223);
        float v8227 = (0.00392156886f * v8221);
        float v8230 = (0.00392156886f * v8224);
        float _t1885 = v8227;
        float _t1886 = v8230;
        v8243 = _t1885;
        v8244 = _t1886;
        _t332 = 8242u;
    }
    if (_t332 == 8231u)
    {
        uint v8232 = (v7640 << 5u);
        uint v8233 = (v8232 >> 5u);
        uint v8234 = min(v8233, TITLE_LIMIT);
        float4 v8239 = h_Texture2D_float4(v8234).Sample(s2, float2(v177, v178));
        float v8240 = v8239.x;
        float v8241 = v8239.y;
        float _t1887 = v8240;
        float _t1888 = v8241;
        v8243 = _t1887;
        v8244 = _t1888;
        _t332 = 8242u;
    }
    if (_t332 == 8242u)
    {
        float v8245 = (1.0f - v8211);
        uint v8246 = (v7654 >> 15u);
        uint v8247 = (1u & v8246);
        float v8252 = (v8245 * v7457);
        bool v8253 = (v8247 == 1u);
        bool v8254 = (v8213 && v8212);
        bool v8255 = (v8253 && v8254);
        v8256 = (v8255 ? v8252 : v7457);
        uint v8257 = (v7654 & 512u);
        bool v8258 = (v8257 == 0u);
        if (v8258) {
            _t332 = 8266u;
        } else {
            _t332 = 8259u;
        }
    }
    if (_t332 == 8259u)
    {
        float v8260 = (v420 - v3159);
        float v8261 = (v416 - v3160);
        float v8262 = (v428 - v3158);
        float v8263 = mad(v8211, v8260, v3159);
        float v8264 = mad(v8211, v8261, v3160);
        float v8265 = mad(v8211, v8262, v3158);
        float _t1889 = v8265;
        float _t1890 = v8263;
        float _t1891 = v8264;
        v8268 = _t1889;
        v8269 = _t1890;
        v8270 = _t1891;
        _t332 = 8267u;
    }
    if (_t332 == 8266u)
    {
        float _t1892 = v3158;
        float _t1893 = v3159;
        float _t1894 = v3160;
        v8268 = _t1892;
        v8269 = _t1893;
        v8270 = _t1894;
        _t332 = 8267u;
    }
    if (_t332 == 8267u)
    {
        float v8271 = mad(v8243, 2.0f, -1.0f);
        float v8272 = mad(v8244, 2.0f, -1.0f);
        float v8273 = mad(v8271, v8211, v7460);
        float v8274 = mad(v8272, v8211, v7459);
        float _t1895 = v8268;
        float _t1896 = v8269;
        float _t1897 = v8270;
        float _t1898 = v8256;
        float _t1899 = v8274;
        float _t1900 = v8273;
        v8277 = _t1895;
        v8278 = _t1896;
        v8279 = _t1897;
        v8280 = _t1898;
        v8281 = _t1899;
        v8282 = _t1900;
        _t332 = 8276u;
    }
    if (_t332 == 8275u)
    {
        float _t1901 = v3158;
        float _t1902 = v3159;
        float _t1903 = v3160;
        float _t1904 = v7457;
        float _t1905 = v7459;
        float _t1906 = v7460;
        v8277 = _t1901;
        v8278 = _t1902;
        v8279 = _t1903;
        v8280 = _t1904;
        v8281 = _t1905;
        v8282 = _t1906;
        _t332 = 8276u;
    }
    if (_t332 == 8276u)
    {
        bool v8283 = (v7641 == 0u);
        if (v8283) {
            _t332 = 8335u;
        } else {
            _t332 = 8284u;
        }
    }
    if (_t332 == 8284u)
    {
        uint v8285 = (v7654 & 4194304u);
        bool v8286 = (v8285 == 0u);
        if (v8286) {
            _t332 = 8305u;
        } else {
            _t332 = 8287u;
        }
    }
    if (_t332 == 8287u)
    {
        uint v8288 = (v7641 & 255u);
        float v8289 = float(v8288);
        uint v8290 = (v7641 >> 8u);
        uint v8291 = (v8290 & 255u);
        float v8292 = float(v8291);
        uint v8293 = (v7641 >> 16u);
        uint v8294 = (v8293 & 255u);
        float v8295 = float(v8294);
        float v8298 = (0.00392156886f * v8289);
        float v8301 = (0.00392156886f * v8292);
        float v8304 = (0.00392156886f * v8295);
        float _t1907 = v8298;
        float _t1908 = v8301;
        float _t1909 = v8304;
        v8318 = _t1907;
        v8319 = _t1908;
        v8320 = _t1909;
        _t332 = 8317u;
    }
    if (_t332 == 8305u)
    {
        uint v8306 = (v7641 << 5u);
        uint v8307 = (v8306 >> 5u);
        uint v8308 = min(v8307, TITLE_LIMIT);
        float4 v8313 = h_Texture2D_float4(v8308).Sample(s2, float2(v177, v178));
        float v8314 = v8313.x;
        float v8315 = v8313.y;
        float v8316 = v8313.z;
        float _t1910 = v8314;
        float _t1911 = v8315;
        float _t1912 = v8316;
        v8318 = _t1910;
        v8319 = _t1911;
        v8320 = _t1912;
        _t332 = 8317u;
    }
    if (_t332 == 8317u)
    {
        float v8321 = (1.0f - v8211);
        float v8326 = (v8321 * v7458);
        float v8330 = (v8321 * v7452);
        float v8331 = mad(v8320, v8211, v8321);
        uint v8332 = asuint(v8331);
        float v8333 = mad(v8318, v8211, v8326);
        float v8334 = mad(v8319, v8211, v8330);
        float _t1913 = v8334;
        uint _t1914 = v8332;
        float _t1915 = v8333;
        v8337 = _t1913;
        v8338 = _t1914;
        v8339 = _t1915;
        _t332 = 8336u;
    }
    if (_t332 == 8335u)
    {
        float _t1916 = v7452;
        uint _t1917 = 1065353216u;
        float _t1918 = v7458;
        v8337 = _t1916;
        v8338 = _t1917;
        v8339 = _t1918;
        _t332 = 8336u;
    }
    if (_t332 == 8336u)
    {
        v8340 = (v7646 != 0u);
        bool v8341 = (v8340 ? v8214 : true);
        if (v8341) {
            _t332 = 8968u;
        } else {
            _t332 = 8342u;
        }
    }
    if (_t332 == 8342u)
    {
        uint v8343 = (v7654 & 16777216u);
        bool v8344 = (v8343 == 0u);
        if (v8344) {
            _t332 = 8363u;
        } else {
            _t332 = 8345u;
        }
    }
    if (_t332 == 8345u)
    {
        uint v8346 = (v7646 & 255u);
        float v8347 = float(v8346);
        uint v8348 = (v7646 >> 8u);
        uint v8349 = (v8348 & 255u);
        float v8350 = float(v8349);
        uint v8351 = (v7646 >> 16u);
        uint v8352 = (v8351 & 255u);
        float v8353 = float(v8352);
        float v8356 = (0.00392156886f * v8347);
        float v8359 = (0.00392156886f * v8350);
        float v8362 = (0.00392156886f * v8353);
        float _t1919 = v8356;
        float _t1920 = v8359;
        float _t1921 = v8362;
        v8376 = _t1919;
        v8377 = _t1920;
        v8378 = _t1921;
        _t332 = 8375u;
    }
    if (_t332 == 8363u)
    {
        uint v8364 = (v7646 << 5u);
        uint v8365 = (v8364 >> 5u);
        uint v8366 = min(v8365, TITLE_LIMIT);
        float4 v8371 = h_Texture2D_float4(v8366).Sample(s2, float2(v177, v178));
        float v8372 = v8371.x;
        float v8373 = v8371.y;
        float v8374 = v8371.z;
        float _t1922 = v8372;
        float _t1923 = v8373;
        float _t1924 = v8374;
        v8376 = _t1922;
        v8377 = _t1923;
        v8378 = _t1924;
        _t332 = 8375u;
    }
    if (_t332 == 8375u)
    {
        bool v8379 = (0.0f < v8376);
        if (v8379) {
            _t332 = 8381u;
        } else {
            _t332 = 8380u;
        }
    }
    if (_t332 == 8380u)
    {
        float _t1925 = v8281;
        float _t1926 = v8282;
        v8880 = _t1925;
        v8881 = _t1926;
        _t332 = 8879u;
    }
    if (_t332 == 8381u)
    {
        uint v8382 = (v7656 >> 8u);
        uint v8383 = (v8382 & 255u);
        float v8384 = float(v8383);
        float v8387 = (0.00392156886f * v8377);
        float v8388 = (256.0f + v178);
        float v8391 = (0.00392156886f * v8376);
        float v8396 = (v8387 * v8384);
        float v8397 = (256.0f + v177);
        float v8398 = (v8396 * v8396);
        float v8399 = max(9.99999975e-05f, v8398);
        float v8400 = (1.0f / v8399);
        float v8403 = (7698.00439f * v8400);
        float v8404 = max(1.0f, v8403);
        float v8405 = sqrt(v8404);
        float v8406 = ceil(v8405);
        uint v8407 = uint(v8406);
        float v8408 = float(v8407);
        float v8409 = (1.0f / v8408);
        float v8410 = (1.0f / v8409);
        float v8411 = (v8397 * v8410);
        bool v8412 = (v8397 == 0.0f);
        bool v8413 = (v8410 == 0.0f);
        bool v8414 = (v8412 || v8413);
        float v8415 = (v8414 ? 0.0f : v8411);
        float v8416 = (v8388 * v8410);
        bool v8417 = (v8388 == 0.0f);
        bool v8418 = (v8417 || v8413);
        float v8419 = (v8418 ? 0.0f : v8416);
        float v8420 = floor(v8415);
        float v8421 = floor(v8419);
        float v8422 = frac(v8415);
        bool v8423 = (v8422 >= 1.0f);
        float v8424 = (v8423 ? 0.99999994f : v8422);
        float v8425 = frac(v8419);
        bool v8426 = (v8425 >= 1.0f);
        float v8427 = (v8426 ? 0.99999994f : v8425);
        float v8428 = (-1.0f + v8420);
        float v8429 = (-1.0f + v8421);
        uint v8430 = uint(v8420);
        float v8431 = (1.0f + v8420);
        uint v8432 = uint(v8428);
        uint v8433 = uint(v8429);
        uint v8434 = (v8430 & 16777215u);
        uint v8435 = (12616645u * v8434);
        uint v8436 = (v8435 + 1013904223u);
        uint v8437 = uint(v8431);
        uint v8438 = (v8432 & 16777215u);
        uint v8439 = (12616645u * v8438);
        uint v8440 = (v8439 + 1013904223u);
        uint v8441 = (v8433 & 16777215u);
        uint v8442 = (12616645u * v8441);
        uint v8443 = (v8442 + 1013904223u);
        uint v8444 = (v8437 & 16777215u);
        uint v8445 = (12616645u * v8444);
        uint v8446 = (v8445 + 1013904223u);
        uint v8447 = (v8443 & 16777215u);
        uint v8448 = (12616645u * v8447);
        uint v8449 = (v8448 + v8440);
        uint v8450 = (v8448 + v8436);
        uint v8451 = (v8448 + v8446);
        uint v8452 = (v8449 >> 12u);
        uint v8453 = (v8450 >> 12u);
        uint v8454 = (v8451 >> 12u);
        uint v8455 = (v8452 ^ v8449);
        uint v8456 = (v8453 ^ v8450);
        uint v8457 = (v8449 & 16777215u);
        uint v8458 = (12616645u * v8457);
        uint v8459 = (v8458 + v8443);
        uint v8460 = (v8450 & 16777215u);
        uint v8461 = (12616645u * v8460);
        uint v8462 = (v8461 + v8443);
        uint v8463 = (v8451 & 16777215u);
        uint v8464 = (12616645u * v8463);
        uint v8465 = (v8464 + v8443);
        uint v8466 = (v8454 ^ v8451);
        uint v8467 = uint(v8421);
        float v8468 = (1.0f + v8421);
        uint v8469 = (v8467 & 16777215u);
        uint v8470 = (12616645u * v8469);
        uint v8471 = (v8470 + 1013904223u);
        uint v8472 = uint(v8468);
        uint v8473 = (v8471 & 16777215u);
        uint v8474 = (12616645u * v8473);
        uint v8475 = (v8474 + v8436);
        uint v8476 = (v8474 + v8446);
        uint v8477 = (v8475 >> 12u);
        uint v8478 = (v8476 >> 12u);
        uint v8479 = (v8477 ^ v8475);
        uint v8480 = (v8475 & 16777215u);
        uint v8481 = (12616645u * v8480);
        uint v8482 = (v8481 + v8471);
        uint v8483 = (v8482 >> 12u);
        uint v8484 = (v8483 ^ v8482);
        uint v8485 = (v8474 + v8440);
        uint v8486 = (v8484 & 16777215u);
        uint v8487 = (12616645u * v8486);
        uint v8488 = (v8487 + v8479);
        uint v8489 = (v8485 >> 12u);
        uint v8490 = (v8488 & 16777215u);
        uint v8491 = (12616645u * v8490);
        uint v8492 = (v8491 + v8484);
        uint v8493 = (v8489 ^ v8485);
        uint v8494 = (v8485 & 16777215u);
        uint v8495 = (12616645u * v8494);
        uint v8496 = (v8495 + v8471);
        uint v8497 = (v8476 & 16777215u);
        uint v8498 = (12616645u * v8497);
        uint v8499 = (v8498 + v8471);
        uint v8500 = (v8478 ^ v8476);
        uint v8501 = (v8459 >> 12u);
        uint v8502 = (v8501 ^ v8459);
        uint v8503 = (v8462 >> 12u);
        uint v8504 = (v8502 & 16777215u);
        uint v8505 = (12616645u * v8504);
        uint v8506 = (v8505 + v8455);
        uint v8507 = (v8503 ^ v8462);
        uint v8508 = (v8465 >> 12u);
        uint v8509 = (v8506 & 16777215u);
        uint v8510 = (12616645u * v8509);
        uint v8511 = (v8510 + v8502);
        uint v8512 = (v8507 & 16777215u);
        uint v8513 = (12616645u * v8512);
        uint v8514 = (v8513 + v8456);
        uint v8515 = (v8508 ^ v8465);
        uint v8516 = (v8496 >> 12u);
        uint v8517 = (v8514 & 16777215u);
        uint v8518 = (12616645u * v8517);
        uint v8519 = (v8518 + v8507);
        uint v8520 = (v8515 & 16777215u);
        uint v8521 = (12616645u * v8520);
        uint v8522 = (v8521 + v8466);
        uint v8523 = (v8516 ^ v8496);
        uint v8524 = (v8499 >> 12u);
        uint v8525 = (v8522 & 16777215u);
        uint v8526 = (12616645u * v8525);
        uint v8527 = (v8526 + v8515);
        uint v8528 = (v8523 & 16777215u);
        uint v8529 = (12616645u * v8528);
        uint v8530 = (v8529 + v8493);
        uint v8531 = (v8524 ^ v8499);
        uint v8532 = (v8488 >> 12u);
        uint v8533 = (v8530 & 16777215u);
        uint v8534 = (12616645u * v8533);
        uint v8535 = (v8534 + v8523);
        uint v8536 = (v8531 & 16777215u);
        uint v8537 = (12616645u * v8536);
        uint v8538 = (v8537 + v8500);
        uint v8539 = (v8490 ^ v8532);
        uint v8540 = (v8506 >> 12u);
        uint v8541 = (v8538 & 16777215u);
        uint v8542 = (12616645u * v8541);
        uint v8543 = (v8542 + v8531);
        uint v8544 = (v8509 ^ v8540);
        uint v8545 = (v8514 >> 12u);
        float v8546 = float(v8544);
        uint v8547 = (v8517 ^ v8545);
        uint v8548 = (v8522 >> 12u);
        float v8549 = float(v8547);
        uint v8550 = (v8525 ^ v8548);
        uint v8551 = (v8530 >> 12u);
        float v8552 = (asfloat(0x80000000u) - v8424);
        float v8553 = mad(5.96046448e-08f, v8549, v8552);
        uint v8554 = (v8533 ^ v8551);
        uint v8555 = (v8492 >> 12u);
        uint v8556 = (16777215u & v8492);
        uint v8557 = (v8556 ^ v8555);
        uint v8558 = (v8538 >> 12u);
        uint v8559 = (v8541 ^ v8558);
        uint v8560 = (v8511 >> 12u);
        uint v8561 = (16777215u & v8511);
        uint v8562 = (v8561 ^ v8560);
        uint v8563 = (v8519 >> 12u);
        uint v8564 = (16777215u & v8519);
        float v8565 = float(v8562);
        uint v8566 = (v8564 ^ v8563);
        uint v8567 = (v8527 >> 12u);
        uint v8568 = (16777215u & v8527);
        uint v8569 = (v8568 ^ v8567);
        uint v8570 = (v8535 >> 12u);
        uint v8571 = (16777215u & v8535);
        float v8572 = float(v8569);
        uint v8573 = (v8571 ^ v8570);
        uint v8574 = (v8543 >> 12u);
        uint v8575 = (16777215u & v8543);
        uint v8576 = (v8575 ^ v8574);
        float v8577 = (-1.0f - v8424);
        float v8578 = float(v8576);
        float v8579 = (asfloat(0x80000000u) - v8427);
        float v8580 = mad(5.96046448e-08f, v8578, v8579);
        float v8581 = mad(5.96046448e-08f, v8546, v8577);
        float v8582 = float(v8550);
        float v8583 = (1.0f - v8424);
        float v8584 = (v8580 * v8580);
        float v8585 = mad(5.96046448e-08f, v8582, v8583);
        float v8586 = float(v8554);
        float v8587 = mad(5.96046448e-08f, v8586, v8577);
        float v8588 = float(v8559);
        float v8589 = mad(5.96046448e-08f, v8588, v8583);
        float v8590 = (-1.0f - v8427);
        float v8591 = mad(v8589, v8589, v8584);
        float v8592 = mad(5.96046448e-08f, v8565, v8590);
        float v8593 = float(v8566);
        float v8594 = mad(5.96046448e-08f, v8572, v8590);
        float v8595 = float(v8557);
        uint v8596 = (v8472 & 16777215u);
        uint v8597 = (12616645u * v8596);
        uint v8598 = (v8597 + 1013904223u);
        float v8599 = mad(5.96046448e-08f, v8593, v8590);
        float v8600 = float(v8539);
        float v8601 = mad(5.96046448e-08f, v8595, v8579);
        uint v8602 = (v8598 & 16777215u);
        uint v8603 = (12616645u * v8602);
        uint v8604 = (v8603 + v8440);
        float v8605 = (v8594 * v8594);
        float v8606 = (v8599 * v8599);
        float v8607 = mad(5.96046448e-08f, v8600, v8552);
        float v8608 = (v8601 * v8601);
        uint v8609 = (v8604 >> 12u);
        uint v8610 = (v8603 + v8436);
        float v8611 = mad(v8553, v8553, v8606);
        float v8612 = float(v8573);
        float v8613 = mad(v8607, v8607, v8608);
        uint v8614 = (v8609 ^ v8604);
        uint v8615 = (v8604 & 16777215u);
        uint v8616 = (12616645u * v8615);
        uint v8617 = (v8616 + v8598);
        float v8618 = (v8592 * v8592);
        float v8619 = mad(5.96046448e-08f, v8612, v8579);
        float v8620 = (1.0f - v8427);
        float v8621 = mad(v8585, v8585, v8605);
        uint v8622 = (v8617 >> 12u);
        float v8623 = mad(v8581, v8581, v8618);
        float v8624 = (v8619 * v8619);
        uint v8625 = (v8622 ^ v8617);
        bool v8626 = (1.0f >= v8623);
        float v8627 = mad(v8587, v8587, v8624);
        uint v8628 = (v8625 & 16777215u);
        uint v8629 = (12616645u * v8628);
        uint v8630 = (v8629 + v8614);
        bool v8631 = (v8340 && v8212);
        bool v8632 = (v8626 && v8631);
        float v8633 = (v8632 ? v8623 : 1.0f);
        uint v8634 = (v8630 & 16777215u);
        uint v8635 = (12616645u * v8634);
        uint v8636 = (v8635 + v8625);
        uint v8637 = (v8630 >> 12u);
        bool v8638 = (v8611 <= v8633);
        uint v8639 = (v8634 ^ v8637);
        uint v8640 = (v8636 >> 12u);
        uint v8641 = (16777215u & v8636);
        bool v8642 = (v8638 && v8631);
        float v8643 = (v8642 ? v8611 : v8633);
        uint v8644 = (v8641 ^ v8640);
        bool v8645 = (v8621 <= v8643);
        float v8646 = float(v8644);
        bool v8647 = (v8645 && v8631);
        float v8648 = (v8647 ? v8621 : v8643);
        float v8649 = mad(5.96046448e-08f, v8646, v8620);
        float v8650 = float(v8639);
        bool v8651 = (v8627 <= v8648);
        float v8652 = mad(5.96046448e-08f, v8650, v8577);
        float v8653 = (v8649 * v8649);
        uint v8654 = (v8610 >> 12u);
        bool v8655 = (v8651 && v8631);
        float v8656 = (v8655 ? v8627 : v8648);
        float v8657 = mad(v8652, v8652, v8653);
        uint v8658 = (v8654 ^ v8610);
        uint v8659 = (v8610 & 16777215u);
        uint v8660 = (12616645u * v8659);
        uint v8661 = (v8660 + v8598);
        bool v8662 = (v8613 <= v8656);
        uint v8663 = (v8661 >> 12u);
        bool v8664 = (v8662 && v8631);
        float v8665 = (v8664 ? v8613 : v8656);
        uint v8666 = (v8603 + v8446);
        uint v8667 = (v8663 ^ v8661);
        bool v8668 = (v8591 <= v8665);
        uint v8669 = (v8667 & 16777215u);
        uint v8670 = (12616645u * v8669);
        uint v8671 = (v8670 + v8658);
        bool v8672 = (v8668 && v8631);
        float v8673 = (v8672 ? v8591 : v8665);
        uint v8674 = (v8671 & 16777215u);
        uint v8675 = (12616645u * v8674);
        uint v8676 = (v8675 + v8667);
        uint v8677 = (v8671 >> 12u);
        bool v8678 = (v8657 <= v8673);
        uint v8679 = (v8674 ^ v8677);
        uint v8680 = (v8676 >> 12u);
        uint v8681 = (16777215u & v8676);
        bool v8682 = (v8678 && v8631);
        float v8683 = (v8682 ? v8657 : v8673);
        float v8684 = float(v8679);
        uint v8685 = (v8681 ^ v8680);
        uint v8686 = (v8666 >> 12u);
        float v8687 = mad(5.96046448e-08f, v8684, v8552);
        uint v8688 = (v8666 & 16777215u);
        uint v8689 = (12616645u * v8688);
        uint v8690 = (v8689 + v8598);
        float v8691 = float(v8685);
        uint v8692 = (v8686 ^ v8666);
        uint v8693 = (v8690 >> 12u);
        uint v8694 = (v8693 ^ v8690);
        uint v8695 = (v8694 & 16777215u);
        uint v8696 = (12616645u * v8695);
        uint v8697 = (v8696 + v8692);
        float v8698 = mad(5.96046448e-08f, v8691, v8620);
        uint v8699 = (v8697 & 16777215u);
        uint v8700 = (12616645u * v8699);
        uint v8701 = (v8700 + v8694);
        uint v8702 = (v8697 >> 12u);
        float v8703 = (v8698 * v8698);
        uint v8704 = (v8699 ^ v8702);
        uint v8705 = (v8701 >> 12u);
        uint v8706 = (16777215u & v8701);
        float v8707 = mad(v8687, v8687, v8703);
        float v8708 = float(v8704);
        uint v8709 = (v8706 ^ v8705);
        uint v8710 = (v8632 ? v8432 : 0u);
        bool v8711 = (v8707 <= v8683);
        float v8712 = mad(5.96046448e-08f, v8708, v8583);
        float v8713 = float(v8709);
        uint v8714 = (v8642 ? v8430 : v8710);
        float v8715 = mad(5.96046448e-08f, v8713, v8620);
        uint v8716 = (v8647 ? v8437 : v8714);
        bool v8717 = (v8638 ? v8631 : v8632);
        bool v8718 = (v8645 ? v8631 : v8717);
        uint v8719 = (v8718 ? v8433 : 0u);
        float v8720 = (v8715 * v8715);
        uint v8721 = (v8655 ? v8432 : v8716);
        float v8722 = mad(v8712, v8712, v8720);
        uint v8723 = (v8664 ? v8430 : v8721);
        uint v8724 = (v8672 ? v8437 : v8723);
        uint v8725 = (v8682 ? v8432 : v8724);
        bool v8726 = (v8711 && v8631);
        float v8727 = (v8726 ? v8707 : v8683);
        uint v8728 = (v8726 ? v8430 : v8725);
        bool v8729 = (v8722 <= v8727);
        bool v8730 = (v8662 ? v8631 : v8655);
        bool v8731 = (v8668 ? v8631 : v8730);
        uint v8732 = (v8731 ? v8467 : v8719);
        bool v8733 = (v8729 && v8631);
        uint v8734 = (v8733 ? v8437 : v8728);
        bool v8735 = (v8711 ? v8631 : v8682);
        bool v8736 = (v8729 ? v8631 : v8735);
        uint v8737 = (v8736 ? v8472 : v8732);
        uint v8738 = (v8734 & 16777215u);
        uint v8739 = (12616645u * v8738);
        uint v8740 = (v8739 + 1013904223u);
        uint v8741 = (v8737 & 16777215u);
        uint v8742 = (12616645u * v8741);
        uint v8743 = (v8742 + 1013904223u);
        uint v8744 = (v8743 & 16777215u);
        uint v8745 = (v8744 * 4910730u);
        uint v8746 = (v8745 + v8740);
        uint v8747 = (v8746 & 16777215u);
        uint v8748 = (v8747 * 4910730u);
        uint v8749 = (v8748 + v8743);
        uint v8750 = (v8746 >> 12u);
        uint v8751 = (v8749 & 16777215u);
        uint v8752 = (v8747 * v8751);
        uint v8753 = (v8752 + 3125472906u);
        uint v8754 = (v8749 >> 12u);
        uint v8755 = (v8750 ^ v8746);
        uint v8756 = (v8753 >> 12u);
        uint v8757 = (v8754 ^ v8749);
        v8758 = (v8756 ^ v8753);
        uint v8759 = (v7656 >> 16u);
        uint v8760 = (v8759 & 255u);
        float v8761 = float(v8760);
        uint v8762 = (v7656 & 255u);
        float v8763 = float(v8762);
        uint v8764 = (v8757 & 16777215u);
        uint v8765 = (v8758 & 16777215u);
        uint v8766 = (v8764 * v8765);
        uint v8767 = (v8766 + v8755);
        float v8770 = (0.00392156886f * v8761);
        float v8775 = (v8391 * v8763);
        v8776 = (16777215u & v8767);
        v8777 = (v8770 * v8770);
        uint v8778 = (v8776 * v8765);
        v8779 = (v8778 + v8757);
        float v8780 = float(v8776);
        float v8783 = (5.96046448e-08f * v8780);
        bool v8784 = (v8783 < v8775);
        if (v8784) {
            _t332 = 8786u;
        } else {
            _t332 = 8785u;
        }
    }
    if (_t332 == 8785u)
    {
        float _t1927 = 0.0f;
        float _t1928 = 0.0f;
        uint _t1929 = 0u;
        v8871 = _t1927;
        v8872 = _t1928;
        v8873 = _t1929;
        _t332 = 8870u;
    }
    if (_t332 == 8786u)
    {
        float v8787 = (v8777 * v8777);
        float v8788 = (v8787 * 0.5f);
        uint v8789 = (16777215u & v8779);
        uint v8790 = (v8776 * v8789);
        uint v8791 = (v8790 + v8758);
        float v8792 = min(0.00374087133f, v8788);
        float v8793 = float(v8789);
        uint v8794 = (16777215u & v8791);
        float v8795 = (asfloat(0x80000000u) - v8792);
        float v8796 = mad(v8777, v8777, v8795);
        float v8799 = (5.96046448e-08f * v8793);
        float v8800 = float(v8794);
        float v8801 = sqrt(v8796);
        uint v8805 = (v2558 + 1660u);
        float2 _cl62 = asfloat(h_ByteAddressBuffer(v2548).Load2(v8805));
        float v8807 = _cl62.x;
        float v8808 = WaveReadLaneFirst(v8807);
        float v8814 = _cl62.y;
        float v8815 = WaveReadLaneFirst(v8814);
        float v8816 = (-1.0f + v8801);
        float v8821 = (v8815 * v8777);
        float v8822 = saturate(v8821);
        float v8823 = (1.0f - v8808);
        float v8824 = mad(v8808, v8822, v8823);
        float v8829 = (v8799 * v8824);
        float v8830 = (asfloat(0x80000000u) - v8799);
        float v8831 = mad(v8830, v8824, 1.0f);
        float v8832 = mad(v8829, v8816, 1.0f);
        float v8835 = (5.96046448e-08f * v8800);
        float v8836 = (1.0f / v8832);
        float v8837 = trunc(v8835);
        float v8838 = (asfloat(0x80000000u) - v8837);
        float v8839 = mad(5.96046448e-08f, v8800, v8838);
        float v8840 = (asfloat(0x80000000u) - v8831);
        float v8841 = (v8840 * v8836);
        bool v8842 = (v8840 == 0.0f);
        bool v8843 = (v8836 == 0.0f);
        bool v8844 = (v8842 || v8843);
        float v8845 = (v8844 ? 0.0f : v8841);
        float v8846 = (v8845 + 1.0f);
        float v8847 = saturate(v8846);
        float v8848 = round(v8839);
        float v8849 = (v8839 - v8848);
        bool v8850 = (v8839 == 0.0f);
        float v8851 = (v8850 ? v8839 : v8849);
        float v8852 = (v8851 * 6.28318548f);
        float v8853 = cos(v8852);
        float v8854 = abs(v8851);
        bool v8855 = (v8854 == 0.25f);
        float v8856 = (v8855 ? 0.0f : v8853);
        float v8857 = sqrt(v8847);
        float v8858 = sin(v8852);
        bool v8859 = (v8854 == 0.5f);
        float v8860 = (v8859 ? 0.0f : v8858);
        float v8865 = (v8856 * v8857);
        float v8869 = (v8860 * v8857);
        float _t1930 = v8869;
        float _t1931 = v8865;
        uint _t1932 = 4294967295u;
        v8871 = _t1930;
        v8872 = _t1931;
        v8873 = _t1932;
        _t332 = 8870u;
    }
    if (_t332 == 8870u)
    {
        bool v8874 = (4294967295u == v8873);
        float v8875 = mad(v8872, v8211, v8282);
        float v8876 = (v8874 ? v8875 : v8282);
        float v8877 = mad(v8871, v8211, v8281);
        float v8878 = (v8874 ? v8877 : v8281);
        float _t1933 = v8878;
        float _t1934 = v8876;
        v8880 = _t1933;
        v8881 = _t1934;
        _t332 = 8879u;
    }
    if (_t332 == 8879u)
    {
        bool v8882 = (0.0f < v8378);
        if (v8882) {
            _t332 = 8884u;
        } else {
            _t332 = 8883u;
        }
    }
    if (_t332 == 8883u)
    {
        float _t1935 = 0.0f;
        float _t1936 = v8339;
        float _t1937 = v8880;
        float _t1938 = v8881;
        float _t1939 = 1.0f;
        float _t1940 = 0.0f;
        v8970 = _t1935;
        v8971 = _t1936;
        v8972 = _t1937;
        v8973 = _t1938;
        v8974 = _t1939;
        v8975 = _t1940;
        _t332 = 8969u;
    }
    if (_t332 == 8884u)
    {
        uint v8885 = (v7655 >> 16u);
        uint v8886 = (v8885 & 255u);
        float v8887 = float(v8886);
        uint v8888 = (v7655 >> 8u);
        uint v8889 = (v8888 & 255u);
        float v8890 = float(v8889);
        v8893 = (0.00392156886f * v8887);
        uint v8894 = (v7655 & 255u);
        float v8895 = float(v8894);
        bool v8896 = (0.0f >= v8893);
        v8899 = (0.0196078438f * v8895);
        v8902 = (0.011764707f * v8890);
        v8907 = (v8378 * v8211);
        if (v8896) {
            _t332 = 8967u;
        } else {
            _t332 = 8908u;
        }
    }
    if (_t332 == 8908u)
    {
        float v8909 = (1.0f - v8893);
        float v8910 = (1.0f / v8909);
        float v8917 = WaveReadLaneFirst(asfloat(h_t252_10));
        uint v8918 = asuint(v8917);
        uint v8919 = (v8918 >> 31u);
        bool v8920 = (v8919 != 0u);
        uint v8921 = (v8920 ? HEAP_VIEW_SLOT : v8918);
        uint v8922 = (v8918 << 4u);
        uint v8923 = (v8920 ? v8922 : 0u);
        uint v8924 = min(v8921, NULL_SLOT);
        uint v8927 = (v8923 + 160u);
        uint v8928 = min(v8927, 2147483584u);
        float4 v8929 = asfloat(h_ByteAddressBuffer(v8924).Load4(v8928));
        float v8930 = v8929.x;
        float v8931 = WaveReadLaneFirst(v8930);
        float v8932 = v8929.y;
        float v8933 = WaveReadLaneFirst(v8932);
        float v8934 = v8929.z;
        float v8935 = WaveReadLaneFirst(v8934);
        float v8936 = (v8933 * v8279);
        bool v8937 = (v8933 == 0.0f);
        bool v8938 = (v8279 == 0.0f);
        bool v8939 = (v8937 || v8938);
        float v8940 = (v8939 ? 0.0f : v8936);
        float v8941 = mad(v8931, v8278, v8940);
        float v8942 = mad(v8935, v8277, v8941);
        float v8943 = (v8942 - v8893);
        float v8944 = (v8943 * v8910);
        bool v8945 = (v8943 == 0.0f);
        bool v8946 = (v8910 == 0.0f);
        bool v8947 = (v8945 || v8946);
        float v8948 = (v8947 ? 0.0f : v8944);
        float v8949 = saturate(v8948);
        float v8950 = (-2.0f * v8949);
        float v8951 = (v8950 + 3.0f);
        float v8952 = (v8949 * v8949);
        float v8957 = (v8952 * v8951);
        float v8962 = (v8957 * v8907);
        float v8966 = (v8957 * v8339);
        float _t1941 = v8902;
        float _t1942 = v8966;
        float _t1943 = v8880;
        float _t1944 = v8881;
        float _t1945 = v8962;
        float _t1946 = v8899;
        v8970 = _t1941;
        v8971 = _t1942;
        v8972 = _t1943;
        v8973 = _t1944;
        v8974 = _t1945;
        v8975 = _t1946;
        _t332 = 8969u;
    }
    if (_t332 == 8967u)
    {
        float _t1947 = v8902;
        float _t1948 = v8339;
        float _t1949 = v8880;
        float _t1950 = v8881;
        float _t1951 = v8907;
        float _t1952 = v8899;
        v8970 = _t1947;
        v8971 = _t1948;
        v8972 = _t1949;
        v8973 = _t1950;
        v8974 = _t1951;
        v8975 = _t1952;
        _t332 = 8969u;
    }
    if (_t332 == 8968u)
    {
        float _t1953 = 0.0f;
        float _t1954 = v8339;
        float _t1955 = v8281;
        float _t1956 = v8282;
        float _t1957 = 1.0f;
        float _t1958 = 0.0f;
        v8970 = _t1953;
        v8971 = _t1954;
        v8972 = _t1955;
        v8973 = _t1956;
        v8974 = _t1957;
        v8975 = _t1958;
        _t332 = 8969u;
    }
    if (_t332 == 8969u)
    {
        float v8976 = (1.0f - v400);
        float v8977 = asfloat(v7453);
        float v8978 = asfloat(v8338);
        float v8984 = min(v8977, v8978);
        uint v8985 = asuint(v8984);
        float v8986 = mad(v8211, v8976, v400);
        float _t1959 = v8337;
        float _t1960 = v8986;
        uint _t1961 = v8985;
        float _t1962 = v8208;
        float _t1963 = v8277;
        float _t1964 = v8278;
        float _t1965 = v8279;
        float _t1966 = v8209;
        float _t1967 = v8210;
        float _t1968 = v8970;
        float _t1969 = v8280;
        float _t1970 = v8971;
        float _t1971 = v8972;
        float _t1972 = v8973;
        float _t1973 = v8974;
        float _t1974 = v8975;
        v8988 = _t1959;
        v8989 = _t1960;
        v8990 = _t1961;
        v8991 = _t1962;
        v8992 = _t1963;
        v8993 = _t1964;
        v8994 = _t1965;
        v8995 = _t1966;
        v8996 = _t1967;
        v8997 = _t1968;
        v8998 = _t1969;
        v8999 = _t1970;
        v9000 = _t1971;
        v9001 = _t1972;
        v9002 = _t1973;
        v9003 = _t1974;
        _t332 = 8987u;
    }
    if (_t332 == 8987u)
    {
        uint v9004 = (v2728 & 128u);
        bool v9005 = (v9004 == 0u);
        if (v9005) {
            _t332 = 9181u;
        } else {
            _t332 = 9006u;
        }
    }
    if (_t332 == 9006u)
    {
        uint v9007 = (v2824 + 32u);
        uint v9008 = (v2824 + v2720);
        bool v9009 = (v9008 < v2720);
        uint v9010 = (v9009 ? v2824 : v9008);
        uint v9011 = min(v9010, 2147483584u);
        float4 _cl63 = asfloat(h_ByteAddressBuffer(v2710).Load4(v9011));
        float v9013 = _cl63.x;
        float v9014 = WaveReadLaneFirst(v9013);
        v9015 = asuint(v9014);
        float v9022 = _cl63.y;
        float v9023 = WaveReadLaneFirst(v9022);
        v9024 = asuint(v9023);
        float v9031 = _cl63.z;
        float v9032 = WaveReadLaneFirst(v9031);
        v9033 = asuint(v9032);
        float v9040 = _cl63.w;
        v9041 = WaveReadLaneFirst(v9040);
        uint v9042 = (v2824 + 16u);
        uint v9043 = (v9042 + v2720);
        bool v9044 = (v9043 < v2720);
        uint v9045 = (v9044 ? v9042 : v9043);
        uint v9046 = min(v9045, 2147483584u);
        float4 _cl64 = asfloat(h_ByteAddressBuffer(v2710).Load4(v9046));
        float v9048 = _cl64.x;
        float v9049 = WaveReadLaneFirst(v9048);
        float v9056 = _cl64.y;
        float v9057 = WaveReadLaneFirst(v9056);
        float v9064 = _cl64.z;
        float v9065 = WaveReadLaneFirst(v9064);
        float v9072 = _cl64.w;
        float v9073 = WaveReadLaneFirst(v9072);
        uint v9074 = (v9007 + v2720);
        bool v9075 = (v9074 < v2720);
        uint v9076 = (v9075 ? v9007 : v9074);
        uint v9077 = min(v9076, 2147483584u);
        float4 _cl65 = asfloat(h_ByteAddressBuffer(v2710).Load4(v9077));
        float v9079 = _cl65.x;
        float v9080 = WaveReadLaneFirst(v9079);
        float v9087 = _cl65.y;
        float v9088 = WaveReadLaneFirst(v9087);
        float v9095 = _cl65.z;
        v9096 = WaveReadLaneFirst(v9095);
        float v9103 = _cl65.w;
        v9104 = WaveReadLaneFirst(v9103);
        float v9109 = (v9065 * v17);
        float v9113 = (v9073 * v17);
        bool v9114 = (v9024 == 0u);
        float v9115 = (asfloat(0x80000000u) - v9109);
        float v9116 = mad(v9073, v15, v9115);
        float v9117 = mad(v9065, v15, v9113);
        v9118 = mad(v9049, v9116, v9080);
        v9119 = mad(v9057, v9117, v9088);
        if (v9114) {
            _t332 = 9128u;
        } else {
            _t332 = 9120u;
        }
    }
    if (_t332 == 9120u)
    {
        uint v9121 = (v9024 << 5u);
        uint v9122 = (v9121 >> 5u);
        uint v9123 = min(v9122, TITLE_LIMIT);
        float4 v9126 = h_Texture2D_float4(v9123).Sample(s0, float2(v9118, v9119));
        float v9127 = v9126.x;
        v9130 = v9127;
        _t332 = 9129u;
    }
    if (_t332 == 9128u)
    {
        v9130 = 1.0f;
        _t332 = 9129u;
    }
    if (_t332 == 9129u)
    {
        bool v9131 = (v9015 == 0u);
        if (v9131) {
            _t332 = 9142u;
        } else {
            _t332 = 9132u;
        }
    }
    if (_t332 == 9132u)
    {
        uint v9133 = (v9015 << 5u);
        uint v9134 = (v9133 >> 5u);
        uint v9135 = min(v9134, TITLE_LIMIT);
        float4 v9140 = h_Texture2D_float4(v9135).Sample(s2, float2(v15, v17));
        float v9141 = v9140.x;
        v9144 = v9141;
        _t332 = 9143u;
    }
    if (_t332 == 9142u)
    {
        v9144 = 1.0f;
        _t332 = 9143u;
    }
    if (_t332 == 9143u)
    {
        float v9149 = (v9144 * v9104);
        float v9150 = saturate(v9149);
        float v9155 = (v9130 * v9096);
        float v9156 = saturate(v9155);
        bool v9157 = (v9033 == 0u);
        float v9162 = (v9041 * v9150);
        v9167 = (v9162 * v9156);
        if (v9157) {
            _t332 = 9176u;
        } else {
            _t332 = 9168u;
        }
    }
    if (_t332 == 9168u)
    {
        uint v9169 = (v9033 << 5u);
        uint v9170 = (v9169 >> 5u);
        uint v9171 = min(v9170, TITLE_LIMIT);
        float4 v9174 = h_Texture2D_float4(v9171).Sample(s0, float2(v9118, v9119));
        float v9175 = v9174.x;
        v9178 = v9175;
        _t332 = 9177u;
    }
    if (_t332 == 9176u)
    {
        v9178 = v8988;
        _t332 = 9177u;
    }
    if (_t332 == 9177u)
    {
        float v9179 = (v9178 - v8988);
        float v9180 = mad(v9167, v9179, v8988);
        v9183 = v9180;
        _t332 = 9182u;
    }
    if (_t332 == 9181u)
    {
        v9183 = v8988;
        _t332 = 9182u;
    }
    if (_t332 == 9182u)
    {
        uint v9184 = (v2728 & 256u);
        bool v9185 = (v9184 == 0u);
        if (v9185) {
            _t332 = 9545u;
        } else {
            _t332 = 9186u;
        }
    }
    if (_t332 == 9186u)
    {
        uint v9190 = (v2720 + 36u);
        float4 v9191 = float4(asfloat(h_ByteAddressBuffer(v2710).Load(v9190)), 0.0f, 0.0f, 0.0f);
        float v9192 = v9191.x;
        float v9193 = WaveReadLaneFirst(v9192);
        v9194 = asuint(v9193);
        v9195 = (v9194 >> 28u);
        bool v9196 = (v9195 == 0u);
        if (v9196) {
            _t332 = 9544u;
        } else {
            _t332 = 9197u;
        }
    }
    if (_t332 == 9197u)
    {
        v9198 = ((v9194 >> 16u) & 4095u);
        uint v9199 = (v9194 & 65535u);
        v9200 = (v1445 + 132u);
        uint _t1975 = 0u;
        uint _t1976 = 0u;
        uint _t1977 = v9199;
        float _t1978 = v9183;
        float _t1979 = v8989;
        float _t1980 = v8991;
        float _t1981 = v8995;
        float _t1982 = v8996;
        float _t1983 = v8998;
        float _t1984 = v8999;
        float _t1985 = v9000;
        float _t1986 = v9001;
        v9202 = _t1975;
        v9203 = _t1976;
        v9204 = _t1977;
        v9205 = _t1978;
        v9206 = _t1979;
        v9207 = _t1980;
        v9208 = _t1981;
        v9209 = _t1982;
        v9210 = _t1983;
        v9211 = _t1984;
        v9212 = _t1985;
        v9213 = _t1986;
        _t332 = 9201u;
    }
    if (_t332 == 9201u)
    {
        uint _t1987 = 0u;
        for (;;)
        {
            uint v9214 = (v9204 + 32u);
            uint v9215 = (v9214 + v2720);
            bool v9216 = (v9215 < v2720);
            uint v9217 = (v9216 ? v9214 : v9215);
            uint v9218 = min(v9217, 2147483584u);
            float4 _cl68 = asfloat(h_ByteAddressBuffer(v2710).Load4(v9218));
            v9220 = _cl68.x;
            v9221 = asuint(v9220);
            v9228 = _cl68.y;
            v9229 = asuint(v9228);
            v9236 = _cl68.z;
            v9243 = _cl68.w;
            uint v9244 = (v9204 + v2720);
            bool v9245 = (v9244 < v2720);
            uint v9246 = (v9245 ? v9204 : v9244);
            uint v9247 = min(v9246, 2147483584u);
            float4 _cl66 = asfloat(h_ByteAddressBuffer(v2710).Load4(v9247));
            float v9249 = _cl66.x;
            v9250 = asuint(v9249);
            float v9257 = _cl66.y;
            v9258 = asuint(v9257);
            float v9265 = _cl66.z;
            v9266 = asuint(v9265);
            float v9273 = _cl66.w;
            v9274 = asuint(v9273);
            uint v9275 = (v9204 + 16u);
            uint v9276 = (v9275 + v2720);
            bool v9277 = (v9276 < v2720);
            uint v9278 = (v9277 ? v9275 : v9276);
            uint v9279 = min(v9278, 2147483584u);
            float4 _cl67 = asfloat(h_ByteAddressBuffer(v2710).Load4(v9279));
            float v9281 = _cl67.x;
            uint v9282 = asuint(v9281);
            v9289 = _cl67.y;
            v9296 = _cl67.z;
            v9303 = _cl67.w;
            uint v9304 = (v9204 + 48u);
            uint v9305 = (v9304 + v2720);
            bool v9306 = (v9305 < v2720);
            uint v9307 = (v9306 ? v9304 : v9305);
            uint v9308 = min(v9307, 2147483584u);
            float3 _cl69 = asfloat(h_ByteAddressBuffer(v2710).Load3(v9308));
            float v9310 = _cl69.x;
            float v9317 = _cl69.y;
            float v9324 = _cl69.z;
            v9325 = asuint(v9324);
            float v9330 = (v9236 * v17);
            float v9334 = (v9243 * v17);
            uint v9335 = (v9282 >> 8u);
            uint v9336 = (v9335 & 255u);
            float v9337 = float(v9336);
            uint v9338 = (v9282 >> 16u);
            uint v9339 = (v9338 & 255u);
            float v9340 = float(v9339);
            uint v9341 = (v9282 & 255u);
            float v9342 = float(v9341);
            float v9343 = (asfloat(0x80000000u) - v9330);
            float v9344 = mad(v9243, v15, v9343);
            float v9345 = mad(v9236, v15, v9334);
            uint v9346 = (v9282 >> 24u);
            float v9347 = float(v9346);
            v9350 = (0.00392156886f * v9337);
            v9353 = (0.00392156886f * v9342);
            v9356 = (0.00392156886f * v9340);
            v9357 = mad(v9344, v9220, v9310);
            v9360 = (0.00392156886f * v9347);
            v9361 = mad(v9345, v9228, v9317);
            uint v9362 = (v9325 & 4u);
            bool v9363 = (v9362 == 0u);
            if (v9363) {
                _t1987 = 9377u;
            } else {
                _t1987 = 9364u;
            }
            if (_t1987 == 9364u)
            {
                uint v9365 = (v9200 + v1473);
                bool v9366 = (v9365 < v1473);
                uint v9367 = (v9366 ? v9200 : v9365);
                uint v9368 = min(v9367, 2147483584u);
                float4 v9369 = float4(asfloat(h_ByteAddressBuffer(v1463).Load(v9368)), 0.0f, 0.0f, 0.0f);
                float v9370 = v9369.x;
                float v9371 = WaveReadLaneFirst(v9370);
                float v9376 = (v9371 * v9360);
                v9379 = v9376;
                _t1987 = 9378u;
            }
            if (_t1987 == 9377u)
            {
                v9379 = v9360;
                _t1987 = 9378u;
            }
            if (_t1987 == 9378u)
            {
                bool v9380 = (v9258 == 0u);
                if (v9380) {
                    _t1987 = 9389u;
                } else {
                    _t1987 = 9381u;
                }
            }
            if (_t1987 == 9381u)
            {
                uint v9382 = (v9258 << 5u);
                uint v9383 = (v9382 >> 5u);
                uint v9384 = min(v9383, TITLE_LIMIT);
                float4 v9387 = h_Texture2D_float4(v9384).Sample(s0, float2(v9357, v9361));
                float v9388 = v9387.x;
                v9391 = v9388;
                _t1987 = 9390u;
            }
            if (_t1987 == 9389u)
            {
                v9391 = 1.0f;
                _t1987 = 9390u;
            }
            if (_t1987 == 9390u)
            {
                bool v9392 = (v9250 == 0u);
                if (v9392) {
                    _t1987 = 9403u;
                } else {
                    _t1987 = 9393u;
                }
            }
            if (_t1987 == 9393u)
            {
                uint v9394 = (v9250 << 5u);
                uint v9395 = (v9394 >> 5u);
                uint v9396 = min(v9395, TITLE_LIMIT);
                float4 v9401 = h_Texture2D_float4(v9396).Sample(s2, float2(v15, v17));
                float v9402 = v9401.x;
                v9405 = v9402;
                _t1987 = 9404u;
            }
            if (_t1987 == 9403u)
            {
                v9405 = 1.0f;
                _t1987 = 9404u;
            }
            if (_t1987 == 9404u)
            {
                float v9410 = (v9405 * v9296);
                float v9411 = saturate(v9410);
                float v9412 = (v9356 - v9207);
                uint v9413 = (1u & v9325);
                float v9414 = (v9353 - v9209);
                float v9415 = (v9350 - v9208);
                float v9420 = (v9411 * v9379);
                float v9425 = (v9391 * v9289);
                float v9426 = saturate(v9425);
                float v9427 = (-1.0f + v9206);
                v9428 = (v9413 == 1u);
                float v9433 = (v9420 * v9426);
                float v9434 = mad(v1506, v9427, 1.0f);
                bool v9435 = (v9266 == 0u);
                v9440 = (v9433 * v9434);
                v9443 = (v9434 * v9420);
                v9444 = mad(v9440, v9412, v9207);
                v9445 = mad(v9440, v9414, v9209);
                v9446 = mad(v9440, v9415, v9208);
                if (v9435) {
                    _t1987 = 9456u;
                } else {
                    _t1987 = 9447u;
                }
            }
            if (_t1987 == 9447u)
            {
                uint v9448 = (v9266 << 5u);
                uint v9449 = (v9448 >> 5u);
                uint v9450 = min(v9449, TITLE_LIMIT);
                float4 v9453 = h_Texture2D_float4(v9450).Sample(s0, float2(v9357, v9361));
                float v9454 = v9453.x;
                float v9455 = v9453.y;
                float _t1988 = v9454;
                float _t1989 = v9455;
                v9458 = _t1988;
                v9459 = _t1989;
                _t1987 = 9457u;
            }
            if (_t1987 == 9456u)
            {
                float _t1990 = 0.5f;
                float _t1991 = 0.5f;
                v9458 = _t1990;
                v9459 = _t1991;
                _t1987 = 9457u;
            }
            if (_t1987 == 9457u)
            {
                uint v9460 = (2147483648u & v9221);
                uint v9461 = (1065353216u | v9460);
                bool v9462 = (v9220 < 0.0f);
                bool v9463 = (v9220 > 0.0f);
                bool v9464 = (v9462 || v9463);
                uint v9465 = (2147483648u & v9229);
                uint v9466 = (1065353216u | v9465);
                float v9467 = mad(v9458, 2.0f, -1.0f);
                float v9468 = (v9428 ? v9443 : v9440);
                float v9473 = (v9303 * v9468);
                float v9474 = mad(v9459, 2.0f, -1.0f);
                uint v9475 = (v9464 ? v9461 : 0u);
                bool v9476 = (v9228 < 0.0f);
                bool v9477 = (v9228 > 0.0f);
                bool v9478 = (v9476 || v9477);
                bool v9479 = (v9274 == 0u);
                float v9484 = (v9473 * v9467);
                float v9488 = (v9473 * v9474);
                uint v9489 = (v9478 ? v9466 : 0u);
                float v9490 = asfloat(v9475);
                float v9495 = (v9484 * v9490);
                float v9496 = asfloat(v9489);
                float v9501 = (v9488 * v9496);
                float v9502 = (asfloat(0x80000000u) - v9495);
                float v9503 = mad(v9502, v9236, v9212);
                float v9504 = mad(v9236, v9501, v9213);
                v9505 = mad(v9243, v9501, v9503);
                v9506 = mad(v9243, v9495, v9504);
                if (v9479) {
                    _t1987 = 9515u;
                } else {
                    _t1987 = 9507u;
                }
            }
            if (_t1987 == 9507u)
            {
                uint v9508 = (v9274 << 5u);
                uint v9509 = (v9508 >> 5u);
                uint v9510 = min(v9509, TITLE_LIMIT);
                float4 v9513 = h_Texture2D_float4(v9510).Sample(s0, float2(v9357, v9361));
                float v9514 = v9513.x;
                v9517 = v9514;
                _t1987 = 9516u;
            }
            if (_t1987 == 9515u)
            {
                v9517 = v9205;
                _t1987 = 9516u;
            }
            if (_t1987 == 9516u)
            {
                float v9518 = (1.0f - v9440);
                uint v9519 = (v9325 >> 1u);
                float v9520 = (v9517 - v9205);
                uint v9521 = (1u & v9519);
                v9526 = (v9518 * v9211);
                float v9530 = (v9518 * v9210);
                bool v9531 = (v9521 == 1u);
                v9532 = mad(v9520, v9440, v9205);
                v9533 = (v9203 + 1u);
                v9534 = (v9531 ? v9530 : v9210);
                float v9535 = (1.0f - v9206);
                bool v9536 = (v9533 == v9195);
                v9537 = mad(v9440, v9535, v9206);
                if (v9536) {
                    break;
                } else {
                    _t1987 = 9538u;
                }
            }
            if (_t1987 == 9538u)
            {
                uint v9539 = (v9204 + v9198);
                uint v9540 = (v9202 + 1u);
                bool v9541 = (v9540 < 16384u);
                if (v9541) {
                    uint _t1992 = v9540;
                    uint _t1993 = v9533;
                    uint _t1994 = v9539;
                    float _t1995 = v9532;
                    float _t1996 = v9537;
                    float _t1997 = v9444;
                    float _t1998 = v9446;
                    float _t1999 = v9445;
                    float _t2000 = v9534;
                    float _t2001 = v9526;
                    float _t2002 = v9505;
                    float _t2003 = v9506;
                    v9202 = _t1992;
                    v9203 = _t1993;
                    v9204 = _t1994;
                    v9205 = _t1995;
                    v9206 = _t1996;
                    v9207 = _t1997;
                    v9208 = _t1998;
                    v9209 = _t1999;
                    v9210 = _t2000;
                    v9211 = _t2001;
                    v9212 = _t2002;
                    v9213 = _t2003;
                    continue;
                } else {
                    if (true) discard;
                    return _out;
                }
            }
        }
        _t332 = 9543u;
    }
    if (_t332 == 9542u)
    {
        if (true) discard;
        return _out;
    }
    if (_t332 == 9543u)
    {
        float _t2004 = v9532;
        float _t2005 = v9537;
        float _t2006 = v9444;
        float _t2007 = v9446;
        float _t2008 = v9445;
        float _t2009 = v9534;
        float _t2010 = v9526;
        float _t2011 = v9505;
        float _t2012 = v9506;
        v9547 = _t2004;
        v9548 = _t2005;
        v9549 = _t2006;
        v9550 = _t2007;
        v9551 = _t2008;
        v9552 = _t2009;
        v9553 = _t2010;
        v9554 = _t2011;
        v9555 = _t2012;
        _t332 = 9546u;
    }
    if (_t332 == 9544u)
    {
        float _t2013 = v9183;
        float _t2014 = v8989;
        float _t2015 = v8991;
        float _t2016 = v8995;
        float _t2017 = v8996;
        float _t2018 = v8998;
        float _t2019 = v8999;
        float _t2020 = v9000;
        float _t2021 = v9001;
        v9547 = _t2013;
        v9548 = _t2014;
        v9549 = _t2015;
        v9550 = _t2016;
        v9551 = _t2017;
        v9552 = _t2018;
        v9553 = _t2019;
        v9554 = _t2020;
        v9555 = _t2021;
        _t332 = 9546u;
    }
    if (_t332 == 9545u)
    {
        float _t2022 = v9183;
        float _t2023 = v8989;
        float _t2024 = v8991;
        float _t2025 = v8995;
        float _t2026 = v8996;
        float _t2027 = v8998;
        float _t2028 = v8999;
        float _t2029 = v9000;
        float _t2030 = v9001;
        v9547 = _t2022;
        v9548 = _t2023;
        v9549 = _t2024;
        v9550 = _t2025;
        v9551 = _t2026;
        v9552 = _t2027;
        v9553 = _t2028;
        v9554 = _t2029;
        v9555 = _t2030;
        _t332 = 9546u;
    }
    if (_t332 == 9546u)
    {
        float v9556 = mad(v9555, v515, v8994);
        float v9557 = mad(v9555, v519, v8993);
        float v9558 = mad(v9555, v523, v8992);
        float v9559 = mad(v9554, v635, v9556);
        float v9560 = mad(v9554, v639, v9557);
        float v9561 = mad(v9554, v631, v9558);
        float _t2031 = v9547;
        float _t2032 = v9548;
        uint _t2033 = v8990;
        float _t2034 = v9549;
        float _t2035 = v9561;
        float _t2036 = v9560;
        float _t2037 = v9559;
        float _t2038 = v9550;
        float _t2039 = v9551;
        float _t2040 = v8997;
        float _t2041 = v9552;
        float _t2042 = v9553;
        float _t2043 = v9002;
        float _t2044 = v9003;
        v13059 = _t2031;
        v13060 = _t2032;
        v13061 = _t2033;
        v13062 = _t2034;
        v13063 = _t2035;
        v13064 = _t2036;
        v13065 = _t2037;
        v13066 = _t2038;
        v13067 = _t2039;
        v13068 = _t2040;
        v13069 = _t2041;
        v13070 = _t2042;
        v13071 = _t2043;
        v13072 = _t2044;
        _t332 = 13058u;
    }
    if (_t332 == 9562u)
    {
        uint v9563 = (v1445 + 360u);
        v9564 = (v2831 - v2525);
        v9565 = asuint(v9564);
        v9566 = (v2790 - v2524);
        uint v9567 = (v9563 + v1473);
        bool v9568 = (v9567 < v1473);
        uint v9569 = (v9568 ? v9563 : v9567);
        uint v9570 = min(v9569, 2147483584u);
        float4 v9571 = float4(asfloat(h_ByteAddressBuffer(v1463).Load(v9570)), 0.0f, 0.0f, 0.0f);
        float v9572 = v9571.x;
        float v9573 = WaveReadLaneFirst(v9572);
        v9574 = asuint(v9573);
        uint v9575 = (v487 + 16u);
        uint v9576 = min(v9575, 2147483584u);
        float4 v9577 = asfloat(h_ByteAddressBuffer(v488).Load4(v9576));
        float v9578 = v9577.z;
        float v9579 = WaveReadLaneFirst(v9578);
        v9580 = asuint(v9579);
        bool v9581 = (v9574 == 0u);
        bool v9582 = (v9580 == 0u);
        bool v9583 = (v9582 || v9581);
        if (v9583) {
            _t332 = 9751u;
        } else {
            _t332 = 9584u;
        }
    }
    if (_t332 == 9584u)
    {
        uint v9585 = (v9574 * 48u);
        bool v9586 = (v9580 == 2u);
        bool v9587 = (v9580 == 3u);
        float v9594 = WaveReadLaneFirst(asfloat(h_t252_8));
        uint v9595 = asuint(v9594);
        uint v9596 = min(v9595, NULL_SLOT);
        float4 v9601 = h_Texture2D_float4(v9596).Sample(s2, float2(v15, v17));
        float v9602 = v9601.x;
        float v9603 = v9601.y;
        float v9604 = v9601.z;
        float v9605 = (v9586 ? v9603 : v9602);
        uint v9606 = (v9585 + 32u);
        float v9613 = WaveReadLaneFirst(asfloat(h_t252_5));
        uint v9614 = asuint(v9613);
        uint v9615 = (v9614 >> 31u);
        bool v9616 = (v9615 != 0u);
        uint v9617 = (v9616 ? HEAP_VIEW_SLOT : v9614);
        uint v9618 = (v9614 << 4u);
        uint v9619 = min(v9617, NULL_SLOT);
        float v9627 = WaveReadLaneFirst(asfloat(h_t253_17));
        uint v9628 = asuint(v9627);
        uint v9629 = (v9616 ? v9618 : v9628);
        uint v9630 = (v9585 + v9629);
        bool v9631 = (v9630 < v9629);
        uint v9632 = (v9631 ? v9585 : v9630);
        uint v9633 = min(v9632, 2147483584u);
        float4 _cl70 = asfloat(h_ByteAddressBuffer(v9619).Load4(v9633));
        float v9635 = _cl70.x;
        float v9636 = WaveReadLaneFirst(v9635);
        uint v9637 = asuint(v9636);
        float v9644 = _cl70.y;
        float v9645 = WaveReadLaneFirst(v9644);
        uint v9646 = asuint(v9645);
        float v9653 = _cl70.z;
        float v9654 = WaveReadLaneFirst(v9653);
        uint v9655 = asuint(v9654);
        float v9662 = _cl70.w;
        float v9663 = WaveReadLaneFirst(v9662);
        uint v9664 = asuint(v9663);
        uint v9665 = (v9585 + 16u);
        uint v9666 = (v9665 + v9629);
        bool v9667 = (v9666 < v9629);
        uint v9668 = (v9667 ? v9665 : v9666);
        uint v9669 = min(v9668, 2147483584u);
        float4 _cl71 = asfloat(h_ByteAddressBuffer(v9619).Load4(v9669));
        float v9671 = _cl71.x;
        float v9672 = WaveReadLaneFirst(v9671);
        uint v9673 = asuint(v9672);
        float v9680 = _cl71.y;
        float v9681 = WaveReadLaneFirst(v9680);
        uint v9682 = asuint(v9681);
        float v9689 = _cl71.z;
        float v9690 = WaveReadLaneFirst(v9689);
        uint v9691 = asuint(v9690);
        float v9698 = _cl71.w;
        float v9699 = WaveReadLaneFirst(v9698);
        uint v9700 = asuint(v9699);
        uint v9701 = (v9606 + v9629);
        bool v9702 = (v9701 < v9629);
        uint v9703 = (v9702 ? v9606 : v9701);
        uint v9704 = min(v9703, 2147483584u);
        float4 _cl72 = asfloat(h_ByteAddressBuffer(v9619).Load4(v9704));
        float v9706 = _cl72.x;
        float v9707 = WaveReadLaneFirst(v9706);
        float v9714 = _cl72.y;
        float v9715 = WaveReadLaneFirst(v9714);
        float v9722 = _cl72.z;
        float v9723 = WaveReadLaneFirst(v9722);
        float v9730 = _cl72.w;
        float v9731 = WaveReadLaneFirst(v9730);
        float v9732 = (v9587 ? v9604 : v9605);
        float v9733 = mad(v9732, 2.0f, -1.0f);
        float v9734 = mad(v9733, v9645, v9654);
        float v9735 = saturate(v9734);
        float v9736 = mad(v9733, v9699, v9707);
        float v9737 = saturate(v9736);
        float v9738 = (asfloat(0x80000000u) - v9672);
        float v9739 = mad(v9733, v9738, v9681);
        float v9740 = saturate(v9739);
        float v9741 = (asfloat(0x80000000u) - v9723);
        float v9742 = mad(v9733, v9741, v9731);
        float v9743 = saturate(v9742);
        float v9744 = mad(v9636, v9735, v9566);
        float v9745 = mad(v9690, v9737, v9564);
        float v9746 = (asfloat(0x80000000u) - v9740);
        float v9747 = mad(v9746, v9663, v9744);
        float v9748 = (asfloat(0x80000000u) - v9743);
        float v9749 = mad(v9748, v9715, v9745);
        uint v9750 = asuint(v9749);
        uint _t2045 = 0u;
        uint _t2046 = v9637;
        uint _t2047 = v9646;
        uint _t2048 = v9655;
        uint _t2049 = v9664;
        uint _t2050 = v9673;
        uint _t2051 = v9682;
        uint _t2052 = v9691;
        uint _t2053 = v9700;
        float _t2054 = v9747;
        uint _t2055 = v9750;
        v9753 = _t2045;
        v9754 = _t2046;
        v9755 = _t2047;
        v9756 = _t2048;
        v9757 = _t2049;
        v9758 = _t2050;
        v9759 = _t2051;
        v9760 = _t2052;
        v9761 = _t2053;
        v9762 = _t2054;
        v9763 = _t2055;
        _t332 = 9752u;
    }
    if (_t332 == 9751u)
    {
        uint _t2056 = v2729;
        uint _t2057 = 0u;
        uint _t2058 = 0u;
        uint _t2059 = 0u;
        uint _t2060 = 0u;
        uint _t2061 = v2512;
        uint _t2062 = v2513;
        uint _t2063 = v2514;
        uint _t2064 = v2515;
        float _t2065 = v9566;
        uint _t2066 = v9565;
        v9753 = _t2056;
        v9754 = _t2057;
        v9755 = _t2058;
        v9756 = _t2059;
        v9757 = _t2060;
        v9758 = _t2061;
        v9759 = _t2062;
        v9760 = _t2063;
        v9761 = _t2064;
        v9762 = _t2065;
        v9763 = _t2066;
        _t332 = 9752u;
    }
    if (_t332 == 9752u)
    {
        float v9764 = (asfloat(0x80000000u) - v1562);
        float v9765 = saturate(v9764);
        float v9766 = saturate(v1562);
        bool v9768 = (v2790 < v9762);
        bool v9769 = (v2790 > v9762);
        bool v9770 = (v9768 || v9769);
        float v9771 = asfloat(v9763);
        float v9778 = max(v9771, v9766);
        float v9779 = (v9778 - v9765);
        float v9780 = (asfloat(0x80000000u) - v9779);
        float v9781 = saturate(v9780);
        v9782 = saturate(v9779);
        float v9783 = mad(0.5f, v9781, v2696);
        v9784 = saturate(v9783);
        bool v9785 = (v2798 < v9782);
        bool v9786 = (v2798 > v9782);
        bool v9787 = (v9785 || v9786);
        bool v9788 = (v9770 != true);
        bool v9789 = (v9787 ? false : v9788);
        if (v9789) {
            _t332 = 9827u;
        } else {
            _t332 = 9790u;
        }
    }
    if (_t332 == 9790u)
    {
        float v9797 = WaveReadLaneFirst(asfloat(h_t252_9));
        uint v9798 = asuint(v9797);
        uint v9799 = min(v9798, NULL_SLOT);
        uint4 v9802 = uint4(0u, 0u, 0u, 0u);
        h_Texture3D_float4(v9799).GetDimensions(0u, v9802.x, v9802.y, v9802.z, v9802.w);
        uint v9803 = v9802.x;
        uint v9804 = v9802.y;
        uint v9805 = v9802.z;
        uint v9806 = v9802.w;
        uint v9807 = (v9803 - 1u);
        uint v9808 = (v9804 - 1u);
        uint v9809 = (v9805 - 1u);
        uint v9810 = (v9806 - 1u);
        uint v9811 = (v9807 << 30u);
        uint v9812 = (v9807 >> 2u);
        uint v9813 = (v9812 & 16383u);
        uint v9814 = (v9808 << 14u);
        uint v9815 = (v9813 | v9814);
        uint v9816 = (v9810 << 16u);
        uint v9817 = (2684358572u | v9816);
        float v9818 = (v9762 + v9762);
        float v9819 = saturate(v9818);
        float v9820 = saturate(v2806);
        float4 v9823 = h_Texture3D_float4(v9799).Sample(s2, float3(v9819, v9820, v9782));
        float v9824 = v9823.x;
        float v9825 = v9823.y;
        float v9826 = v9823.z;
        uint _t2067 = 0u;
        uint _t2068 = v9811;
        uint _t2069 = v9815;
        uint _t2070 = v9817;
        uint _t2071 = v9809;
        uint _t2072 = 0u;
        uint _t2073 = 0u;
        uint _t2074 = 0u;
        float _t2075 = v9824;
        float _t2076 = v9825;
        float _t2077 = v9826;
        v9829 = _t2067;
        v9830 = _t2068;
        v9831 = _t2069;
        v9832 = _t2070;
        v9833 = _t2071;
        v9834 = _t2072;
        v9835 = _t2073;
        v9836 = _t2074;
        v9837 = _t2075;
        v9838 = _t2076;
        v9839 = _t2077;
        _t332 = 9828u;
    }
    if (_t332 == 9827u)
    {
        uint _t2078 = v9754;
        uint _t2079 = v9755;
        uint _t2080 = v9756;
        uint _t2081 = v9757;
        uint _t2082 = v9758;
        uint _t2083 = v9759;
        uint _t2084 = v9760;
        uint _t2085 = v9761;
        float _t2086 = v2783;
        float _t2087 = v2814;
        float _t2088 = v2822;
        v9829 = _t2078;
        v9830 = _t2079;
        v9831 = _t2080;
        v9832 = _t2081;
        v9833 = _t2082;
        v9834 = _t2083;
        v9835 = _t2084;
        v9836 = _t2085;
        v9837 = _t2086;
        v9838 = _t2087;
        v9839 = _t2088;
        _t332 = 9828u;
    }
    if (_t332 == 9828u)
    {
        float v9842 = (0.715399981f * v9838);
        v9843 = (v343 << 8u);
        float v9844 = mad(0.212500006f, v9837, v9842);
        float v9845 = mad(0.0720999986f, v9839, v9844);
        float v9846 = (v9845 - v9837);
        float v9847 = (v9845 - v9838);
        float v9848 = (v9845 - v9839);
        float v9854 = WaveReadLaneFirst(asfloat(h_t252_0));
        uint v9855 = asuint(v9854);
        uint v9856 = (v9855 >> 31u);
        bool v9857 = (v9856 != 0u);
        uint v9858 = (v9857 ? HEAP_VIEW_SLOT : v9855);
        uint v9859 = (v9855 << 4u);
        uint v9860 = min(v9858, NULL_SLOT);
        float v9868 = WaveReadLaneFirst(asfloat(h_t253_13));
        uint v9869 = asuint(v9868);
        uint v9870 = (v9857 ? v9859 : v9869);
        uint v9874 = (v9870 + 72u);
        float4 v9875 = float4(asfloat(h_ByteAddressBuffer(v9860).Load(v9874)), 0.0f, 0.0f, 0.0f);
        float v9876 = v9875.x;
        float v9877 = WaveReadLaneFirst(v9876);
        uint v9878 = asuint(v9877);
        float v9885 = WaveReadLaneFirst(asfloat(h_t252_2));
        uint v9886 = asuint(v9885);
        uint v9887 = (v9886 >> 31u);
        bool v9888 = (v9887 != 0u);
        uint v9889 = (v9888 ? HEAP_VIEW_SLOT : v9886);
        uint v9890 = (v9886 << 4u);
        v9891 = min(v9889, NULL_SLOT);
        uint4 v9894 = uint4(0u, 0u, 0u, 0u);
        h_ByteAddressBuffer(NonUniformResourceIndex(v9891)).GetDimensions(v9894.x);
        uint v9895 = v9894.x;
        float v9901 = WaveReadLaneFirst(asfloat(h_t253_15));
        uint v9902 = asuint(v9901);
        v9903 = (v9888 ? v9890 : v9902);
        uint v9904 = max(v9895, v9903);
        uint v9905 = (v9904 - v9903);
        v9906 = (v9905 >> 8u);
        float v9907 = mad(v9846, v9784, v9837);
        float v9908 = mad(v9847, v9784, v9838);
        float v9909 = mad(v9848, v9784, v9839);
        float v9910 = (asfloat(0x80000000u) - v1438);
        float v9911 = mad(v9907, v2842, v9910);
        float v9912 = (asfloat(0x80000000u) - v1437);
        float v9913 = mad(v9908, v2837, v9912);
        float v9914 = (asfloat(0x80000000u) - v1433);
        float v9915 = mad(v9909, v2829, v9914);
        v9916 = mad(v9911, v275, v1438);
        v9917 = mad(v9913, v275, v1437);
        v9918 = mad(v9915, v275, v1433);
        uint v9919 = (v9878 << 2u);
        uint v9920 = (v9843 + v9919);
        uint v9923 = (v9920 + v9903);
        bool v9924 = (v9923 < v9903);
        uint v9925 = (v9924 ? v9920 : v9923);
        uint v9926 = min(v9925, 2147483584u);
        float4 v9927 = float4(asfloat(h_ByteAddressBuffer(v9891).Load(v9926)), 0.0f, 0.0f, 0.0f);
        float v9928 = v9927.x;
        float v9929 = WaveReadLaneFirst(v9928);
        v9930 = asuint(v9929);
        v9931 = (int(v9930) < int(0u));
        bool v9932 = (int(v9930) > int(4294967295u));
        if (v9932) {
            _t332 = 9954u;
        } else {
            _t332 = 9933u;
        }
    }
    if (_t332 == 9933u)
    {
        v9934 = ((v495 >> 16u) & 255u);
        bool v9935 = (v9934 == 255u);
        if (v9935) {
            _t332 = 9947u;
        } else {
            _t332 = 9936u;
        }
    }
    if (_t332 == 9936u)
    {
        uint v9937 = (v9934 << 2u);
        uint v9938 = (v9843 + v9937);
        uint v9939 = (v9938 + v9903);
        bool v9940 = (v9939 < v9903);
        uint v9941 = (v9940 ? v9938 : v9939);
        uint v9942 = min(v9941, 2147483584u);
        float4 v9943 = float4(asfloat(h_ByteAddressBuffer(v9891).Load(v9942)), 0.0f, 0.0f, 0.0f);
        float v9944 = v9943.x;
        float v9945 = WaveReadLaneFirst(v9944);
        uint v9946 = asuint(v9945);
        uint _t2089 = v9946;
        uint _t2090 = v9946;
        v9949 = _t2089;
        v9950 = _t2090;
        _t332 = 9948u;
    }
    if (_t332 == 9947u)
    {
        uint _t2091 = 0u;
        uint _t2092 = v9930;
        v9949 = _t2091;
        v9950 = _t2092;
        _t332 = 9948u;
    }
    if (_t332 == 9948u)
    {
        uint v9951 = WaveReadLaneFirst(v9950);
        bool v9952 = IsHelperLane();
        uint v9953 = (v9952 ? v9950 : v9951);
        uint _t2093 = v9949;
        uint _t2094 = v9953;
        v9956 = _t2093;
        v9957 = _t2094;
        _t332 = 9955u;
    }
    if (_t332 == 9954u)
    {
        uint _t2095 = 0u;
        uint _t2096 = v9930;
        v9956 = _t2095;
        v9957 = _t2096;
        _t332 = 9955u;
    }
    if (_t332 == 9955u)
    {
        bool v9958 = (int(v9957) < int(0u));
        if (v9958) {
            _t332 = 10106u;
        } else {
            _t332 = 9959u;
        }
    }
    if (_t332 == 9959u)
    {
        uint v9960 = (v9957 * 100u);
        uint v9961 = (v9960 + 8u);
        uint v9962 = (v9960 + 32u);
        float v9969 = WaveReadLaneFirst(asfloat(h_t252_6));
        uint v9970 = asuint(v9969);
        uint v9971 = (v9970 >> 31u);
        bool v9972 = (v9971 != 0u);
        uint v9973 = (v9972 ? HEAP_VIEW_SLOT : v9970);
        uint v9974 = (v9970 << 4u);
        uint v9975 = min(v9973, NULL_SLOT);
        float v9983 = WaveReadLaneFirst(asfloat(h_t253_18));
        uint v9984 = asuint(v9983);
        uint v9985 = (v9972 ? v9974 : v9984);
        uint v9986 = (v9960 + v9985);
        bool v9987 = (v9986 < v9985);
        uint v9988 = (v9987 ? v9960 : v9986);
        uint v9989 = min(v9988, 2147483584u);
        float4 v9990 = float4(asfloat(h_ByteAddressBuffer(v9975).Load(v9989)), 0.0f, 0.0f, 0.0f);
        float v9991 = v9990.x;
        uint v9992 = asuint(v9991);
        uint v9993 = (v9961 + v9985);
        bool v9994 = (v9993 < v9985);
        uint v9995 = (v9994 ? v9961 : v9993);
        uint v9996 = min(v9995, 2147483584u);
        float4 v9997 = float4(asfloat(h_ByteAddressBuffer(v9975).Load(v9996)), 0.0f, 0.0f, 0.0f);
        float v9998 = v9997.x;
        uint v9999 = asuint(v9998);
        uint v10000 = (v9962 + v9985);
        bool v10001 = (v10000 < v9985);
        uint v10002 = (v10001 ? v9962 : v10000);
        uint v10003 = min(v10002, 2147483584u);
        float4 v10004 = float4(asfloat(h_ByteAddressBuffer(v9975).Load(v10003)), 0.0f, 0.0f, 0.0f);
        float v10005 = v10004.x;
        uint v10006 = asuint(v10005);
        uint v10007 = (v9960 + 52u);
        uint v10008 = (v9960 + 84u);
        uint v10009 = (v10007 + v9985);
        bool v10010 = (v10009 < v9985);
        uint v10011 = (v10010 ? v10007 : v10009);
        uint v10012 = min(v10011, 2147483584u);
        float4 _cl73 = asfloat(h_ByteAddressBuffer(v9975).Load4(v10012));
        float v10014 = _cl73.x;
        uint v10015 = asuint(v10014);
        float v10022 = _cl73.y;
        uint v10023 = asuint(v10022);
        float v10030 = _cl73.z;
        uint v10031 = asuint(v10030);
        float v10038 = _cl73.w;
        uint v10039 = asuint(v10038);
        uint v10040 = (v9960 + 68u);
        uint v10041 = (v10040 + v9985);
        bool v10042 = (v10041 < v9985);
        uint v10043 = (v10042 ? v10040 : v10041);
        uint v10044 = min(v10043, 2147483584u);
        float4 _cl74 = asfloat(h_ByteAddressBuffer(v9975).Load4(v10044));
        float v10046 = _cl74.x;
        uint v10047 = asuint(v10046);
        float v10054 = _cl74.y;
        uint v10055 = asuint(v10054);
        float v10062 = _cl74.z;
        uint v10063 = asuint(v10062);
        float v10070 = _cl74.w;
        uint v10071 = asuint(v10070);
        uint v10072 = (v10008 + v9985);
        bool v10073 = (v10072 < v9985);
        uint v10074 = (v10073 ? v10008 : v10072);
        uint v10075 = min(v10074, 2147483584u);
        float4 _cl75 = asfloat(h_ByteAddressBuffer(v9975).Load4(v10075));
        float v10077 = _cl75.x;
        uint v10078 = asuint(v10077);
        float v10085 = _cl75.y;
        uint v10086 = asuint(v10085);
        float v10093 = _cl75.z;
        uint v10094 = asuint(v10093);
        float v10101 = _cl75.w;
        uint v10102 = asuint(v10101);
        uint v10103 = (v9999 | v9992);
        bool v10104 = (v10103 != 0u);
        uint v10105 = (v10104 ? 4294967295u : 0u);
        uint _t2097 = v10078;
        uint _t2098 = v10086;
        uint _t2099 = v10094;
        uint _t2100 = v10102;
        uint _t2101 = v10006;
        uint _t2102 = v9992;
        uint _t2103 = v10015;
        uint _t2104 = v10023;
        uint _t2105 = v10031;
        uint _t2106 = v10039;
        uint _t2107 = v10047;
        uint _t2108 = v10055;
        uint _t2109 = v10063;
        uint _t2110 = v10071;
        uint _t2111 = v10105;
        v10108 = _t2097;
        v10109 = _t2098;
        v10110 = _t2099;
        v10111 = _t2100;
        v10112 = _t2101;
        v10113 = _t2102;
        v10114 = _t2103;
        v10115 = _t2104;
        v10116 = _t2105;
        v10117 = _t2106;
        v10118 = _t2107;
        v10119 = _t2108;
        v10120 = _t2109;
        v10121 = _t2110;
        v10122 = _t2111;
        _t332 = 10107u;
    }
    if (_t332 == 10106u)
    {
        uint _t2112 = v9956;
        uint _t2113 = 0u;
        uint _t2114 = v9906;
        uint _t2115 = 0u;
        uint _t2116 = v2510;
        uint _t2117 = v2511;
        uint _t2118 = v9829;
        uint _t2119 = v9830;
        uint _t2120 = v9831;
        uint _t2121 = v9832;
        uint _t2122 = v9833;
        uint _t2123 = v9834;
        uint _t2124 = v9835;
        uint _t2125 = v9836;
        uint _t2126 = 0u;
        v10108 = _t2112;
        v10109 = _t2113;
        v10110 = _t2114;
        v10111 = _t2115;
        v10112 = _t2116;
        v10113 = _t2117;
        v10114 = _t2118;
        v10115 = _t2119;
        v10116 = _t2120;
        v10117 = _t2121;
        v10118 = _t2122;
        v10119 = _t2123;
        v10120 = _t2124;
        v10121 = _t2125;
        v10122 = _t2126;
        _t332 = 10107u;
    }
    if (_t332 == 10107u)
    {
        bool v10123 = (v10113 == 0u);
        bool v10124 = (4294967295u != v10122);
        bool v10125 = (v10123 || v10124);
        if (v10125) {
            _t332 = 10672u;
        } else {
            _t332 = 10126u;
        }
    }
    if (_t332 == 10126u)
    {
        uint v10127 = (v10121 & 1048576u);
        bool v10128 = (v10127 == 0u);
        if (v10128) {
            _t332 = 10155u;
        } else {
            _t332 = 10129u;
        }
    }
    if (_t332 == 10129u)
    {
        uint v10130 = (v10113 & 255u);
        float v10131 = float(v10130);
        uint v10132 = (v10113 >> 8u);
        uint v10133 = (v10132 & 255u);
        float v10134 = float(v10133);
        uint v10135 = (v10113 >> 16u);
        uint v10136 = (v10135 & 255u);
        float v10137 = float(v10136);
        uint v10138 = (v10113 >> 24u);
        float v10139 = float(v10138);
        float v10142 = (0.00392156886f * v10131);
        uint v10143 = asuint(v10142);
        float v10146 = (0.00392156886f * v10134);
        uint v10147 = asuint(v10146);
        float v10150 = (0.00392156886f * v10137);
        uint v10151 = asuint(v10150);
        float v10154 = (0.00392156886f * v10139);
        uint _t2127 = v10143;
        uint _t2128 = v10147;
        uint _t2129 = v10151;
        float _t2130 = v10154;
        v10172 = _t2127;
        v10173 = _t2128;
        v10174 = _t2129;
        v10175 = _t2130;
        _t332 = 10171u;
    }
    if (_t332 == 10155u)
    {
        uint v10156 = (v10113 << 5u);
        uint v10157 = (v10156 >> 5u);
        uint v10158 = min(v10157, TITLE_LIMIT);
        float4 v10163 = h_Texture2D_float4(v10158).Sample(heap_samp(80u), float2(v23, v24));
        float v10164 = v10163.x;
        uint v10165 = asuint(v10164);
        float v10166 = v10163.y;
        uint v10167 = asuint(v10166);
        float v10168 = v10163.z;
        uint v10169 = asuint(v10168);
        float v10170 = v10163.w;
        uint _t2131 = v10165;
        uint _t2132 = v10167;
        uint _t2133 = v10169;
        float _t2134 = v10170;
        v10172 = _t2131;
        v10173 = _t2132;
        v10174 = _t2133;
        v10175 = _t2134;
        _t332 = 10171u;
    }
    if (_t332 == 10171u)
    {
        uint v10176 = (v10112 >> 24u);
        float v10177 = float(v10176);
        float v10180 = (0.00392156886f * v10175);
        uint v10181 = (v10121 & 4096u);
        bool v10182 = (v10181 != 0u);
        v10187 = (v10180 * v10177);
        v10188 = asuint(v10187);
        if (v10182) {
            _t332 = 10671u;
        } else {
            _t332 = 10189u;
        }
    }
    if (_t332 == 10189u)
    {
        bool v10190 = (v10115 < 16777216u);
        if (v10190) {
            _t332 = 10281u;
        } else {
            _t332 = 10191u;
        }
    }
    if (_t332 == 10191u)
    {
        uint v10192 = (v10115 & 255u);
        v10193 = float(v10192);
        uint v10194 = (v10115 >> 8u);
        uint v10195 = (v10194 & 255u);
        v10196 = float(v10195);
        uint v10197 = (v10115 >> 16u);
        uint v10198 = (v10197 & 255u);
        v10199 = float(v10198);
        uint v10200 = (v10115 >> 24u);
        v10201 = float(v10200);
        v10202 = asfloat(v10173);
        v10203 = (0.5f > v10202);
        if (v10203) {
            _t332 = 10205u;
        } else {
            _t332 = 10204u;
        }
    }
    if (_t332 == 10204u)
    {
        float _t2135 = v10196;
        float _t2136 = v10193;
        float _t2137 = v10199;
        uint _t2138 = v10172;
        uint _t2139 = v10174;
        uint _t2140 = v10173;
        float _t2141 = v2837;
        v10225 = _t2135;
        v10226 = _t2136;
        v10227 = _t2137;
        v10228 = _t2138;
        v10229 = _t2139;
        v10230 = _t2140;
        v10231 = _t2141;
        _t332 = 10224u;
    }
    if (_t332 == 10205u)
    {
        uint v10206 = (v10114 & 255u);
        float v10207 = float(v10206);
        uint v10208 = (v10114 >> 8u);
        uint v10209 = (v10208 & 255u);
        float v10210 = float(v10209);
        uint v10211 = (v10114 >> 16u);
        uint v10212 = (v10211 & 255u);
        float v10213 = float(v10212);
        float v10214 = (v10202 + v10202);
        float v10215 = (v10193 - v10207);
        float v10216 = (v10196 - v10210);
        float v10217 = (v10199 - v10213);
        float v10218 = mad(v10215, v10214, v10207);
        uint v10219 = asuint(v10218);
        float v10220 = mad(v10216, v10214, v10210);
        uint v10221 = asuint(v10220);
        float v10222 = mad(v10217, v10214, v10213);
        uint v10223 = asuint(v10222);
        float _t2142 = v10216;
        float _t2143 = v10215;
        float _t2144 = v10217;
        uint _t2145 = v10219;
        uint _t2146 = v10221;
        uint _t2147 = v10223;
        float _t2148 = v10214;
        v10225 = _t2142;
        v10226 = _t2143;
        v10227 = _t2144;
        v10228 = _t2145;
        v10229 = _t2146;
        v10230 = _t2147;
        v10231 = _t2148;
        _t332 = 10224u;
    }
    if (_t332 == 10224u)
    {
        if (v10203) {
            _t332 = 10252u;
        } else {
            _t332 = 10232u;
        }
    }
    if (_t332 == 10232u)
    {
        uint v10233 = (v10116 >> 16u);
        uint v10234 = (v10233 & 255u);
        float v10235 = float(v10234);
        uint v10236 = (v10116 >> 8u);
        uint v10237 = (v10236 & 255u);
        float v10238 = float(v10237);
        uint v10239 = (v10116 & 255u);
        float v10240 = float(v10239);
        float v10241 = (v10202 + -0.5f);
        float v10242 = (v10241 * 2.0f);
        float v10243 = (v10235 - v10227);
        float v10244 = (v10238 - v10225);
        float v10245 = (v10240 - v10226);
        float v10246 = mad(v10243, v10242, v10227);
        uint v10247 = asuint(v10246);
        float v10248 = mad(v10244, v10242, v10225);
        uint v10249 = asuint(v10248);
        float v10250 = mad(v10245, v10242, v10226);
        uint v10251 = asuint(v10250);
        uint _t2149 = v10251;
        uint _t2150 = v10249;
        uint _t2151 = v10247;
        float _t2152 = v10242;
        v10254 = _t2149;
        v10255 = _t2150;
        v10256 = _t2151;
        v10257 = _t2152;
        _t332 = 10253u;
    }
    if (_t332 == 10252u)
    {
        uint _t2153 = v10228;
        uint _t2154 = v10229;
        uint _t2155 = v10230;
        float _t2156 = v10231;
        v10254 = _t2153;
        v10255 = _t2154;
        v10256 = _t2155;
        v10257 = _t2156;
        _t332 = 10253u;
    }
    if (_t332 == 10253u)
    {
        float v10258 = asfloat(v10256);
        float v10259 = (0.00392156886f * v10258);
        float v10260 = (0.00392156886f * v10201);
        float v10261 = asfloat(v10255);
        float v10262 = (0.00392156886f * v10261);
        float v10263 = asfloat(v10254);
        float v10264 = (0.00392156886f * v10263);
        float v10269 = (v10259 * v10260);
        uint v10270 = asuint(v10269);
        float v10274 = (v10262 * v10260);
        uint v10275 = asuint(v10274);
        float v10279 = (v10264 * v10260);
        uint v10280 = asuint(v10279);
        float _t2157 = v10269;
        uint _t2158 = v10188;
        float _t2159 = v10274;
        float _t2160 = v10279;
        uint _t2161 = v10280;
        uint _t2162 = v10270;
        uint _t2163 = v10275;
        float _t2164 = v10257;
        v10283 = _t2157;
        v10284 = _t2158;
        v10285 = _t2159;
        v10286 = _t2160;
        v10287 = _t2161;
        v10288 = _t2162;
        v10289 = _t2163;
        v10290 = _t2164;
        _t332 = 10282u;
    }
    if (_t332 == 10281u)
    {
        float _t2165 = 0.0f;
        uint _t2166 = 0u;
        float _t2167 = 0.0f;
        float _t2168 = 0.0f;
        uint _t2169 = v10172;
        uint _t2170 = v10174;
        uint _t2171 = v10173;
        float _t2172 = v2837;
        v10283 = _t2165;
        v10284 = _t2166;
        v10285 = _t2167;
        v10286 = _t2168;
        v10287 = _t2169;
        v10288 = _t2170;
        v10289 = _t2171;
        v10290 = _t2172;
        _t332 = 10282u;
    }
    if (_t332 == 10282u)
    {
        bool v10291 = (v10119 < 16777216u);
        if (v10291) {
            _t332 = 10401u;
        } else {
            _t332 = 10292u;
        }
    }
    if (_t332 == 10292u)
    {
        uint v10293 = (v10119 & 255u);
        v10294 = float(v10293);
        uint v10295 = (v10119 >> 8u);
        uint v10296 = (v10295 & 255u);
        v10297 = float(v10296);
        uint v10298 = (v10119 >> 16u);
        uint v10299 = (v10298 & 255u);
        v10300 = float(v10299);
        uint v10301 = (v10119 >> 24u);
        v10302 = float(v10301);
        v10303 = asfloat(v10173);
        v10304 = (0.5f > v10303);
        if (v10304) {
            _t332 = 10306u;
        } else {
            _t332 = 10305u;
        }
    }
    if (_t332 == 10305u)
    {
        float _t2173 = v10294;
        float _t2174 = v10297;
        float _t2175 = v10300;
        float _t2176 = v2842;
        float _t2177 = v2806;
        float _t2178 = v2831;
        v10323 = _t2173;
        v10324 = _t2174;
        v10325 = _t2175;
        v10326 = _t2176;
        v10327 = _t2177;
        v10328 = _t2178;
        _t332 = 10322u;
    }
    if (_t332 == 10306u)
    {
        uint v10307 = (v10118 & 255u);
        float v10308 = float(v10307);
        uint v10309 = (v10118 >> 8u);
        uint v10310 = (v10309 & 255u);
        float v10311 = float(v10310);
        uint v10312 = (v10118 >> 16u);
        uint v10313 = (v10312 & 255u);
        float v10314 = float(v10313);
        float v10315 = (v10303 + v10303);
        float v10316 = (v10294 - v10308);
        float v10317 = (v10297 - v10311);
        float v10318 = (v10300 - v10314);
        float v10319 = mad(v10316, v10315, v10308);
        float v10320 = mad(v10317, v10315, v10311);
        float v10321 = mad(v10318, v10315, v10314);
        float _t2179 = v10316;
        float _t2180 = v10317;
        float _t2181 = v10318;
        float _t2182 = v10319;
        float _t2183 = v10320;
        float _t2184 = v10321;
        v10323 = _t2179;
        v10324 = _t2180;
        v10325 = _t2181;
        v10326 = _t2182;
        v10327 = _t2183;
        v10328 = _t2184;
        _t332 = 10322u;
    }
    if (_t332 == 10322u)
    {
        if (v10304) {
            _t332 = 10346u;
        } else {
            _t332 = 10329u;
        }
    }
    if (_t332 == 10329u)
    {
        uint v10330 = (v10120 >> 16u);
        uint v10331 = (v10330 & 255u);
        float v10332 = float(v10331);
        uint v10333 = (v10120 >> 8u);
        uint v10334 = (v10333 & 255u);
        float v10335 = float(v10334);
        uint v10336 = (v10120 & 255u);
        float v10337 = float(v10336);
        float v10338 = (v10303 + -0.5f);
        float v10339 = (v10338 * 2.0f);
        float v10340 = (v10332 - v10325);
        float v10341 = (v10335 - v10324);
        float v10342 = (v10337 - v10323);
        float v10343 = mad(v10340, v10339, v10325);
        float v10344 = mad(v10341, v10339, v10324);
        float v10345 = mad(v10342, v10339, v10323);
        float _t2185 = v10345;
        float _t2186 = v10344;
        float _t2187 = v10343;
        v10348 = _t2185;
        v10349 = _t2186;
        v10350 = _t2187;
        _t332 = 10347u;
    }
    if (_t332 == 10346u)
    {
        float _t2188 = v10326;
        float _t2189 = v10327;
        float _t2190 = v10328;
        v10348 = _t2188;
        v10349 = _t2189;
        v10350 = _t2190;
        _t332 = 10347u;
    }
    if (_t332 == 10347u)
    {
        float v10351 = (0.00392156886f * v10302);
        float v10352 = (0.00392156886f * v10349);
        float v10353 = (0.00392156886f * v10350);
        v10354 = (0.00392156886f * v10348);
        float v10355 = asfloat(v10284);
        float v10356 = asfloat(v10172);
        float v10363 = max(v10355, v10356);
        v10369 = (v10351 * v10356);
        float v10370 = (asfloat(0x80000000u) - v10351);
        v10371 = mad(v10370, v10356, 1.0f);
        v10377 = min(v10363, v10187);
        v10378 = asuint(v10377);
        bool v10381 = (v10369 == 0.0f);
        float v10383 = (v10353 * v10369);
        float v10387 = (v10352 * v10369);
        float v10388 = (v10369 * v10354);
        bool v10389 = (v10354 == 0.0f);
        bool v10390 = (v10381 || v10389);
        float v10391 = (v10390 ? 0.0f : v10388);
        v10392 = mad(v10371, v10283, v10383);
        v10393 = asuint(v10392);
        v10394 = mad(v10371, v10285, v10387);
        v10395 = asuint(v10394);
        v10396 = mad(v10371, v10286, v10391);
        v10397 = asuint(v10396);
        bool v10398 = (v10109 < 16777216u);
        if (v10398) {
            _t332 = 10400u;
        } else {
            _t332 = 10399u;
        }
    }
    if (_t332 == 10399u)
    {
        float _t2191 = v10392;
        uint _t2192 = v10378;
        float _t2193 = v10394;
        float _t2194 = v10396;
        float _t2195 = v10369;
        float _t2196 = v10354;
        float _t2197 = v10371;
        v10405 = _t2191;
        v10406 = _t2192;
        v10407 = _t2193;
        v10408 = _t2194;
        v10409 = _t2195;
        v10410 = _t2196;
        v10411 = _t2197;
        _t332 = 10404u;
    }
    if (_t332 == 10400u)
    {
        float _t2198 = v10377;
        uint _t2199 = v10397;
        uint _t2200 = v10393;
        uint _t2201 = v10395;
        float _t2202 = v10369;
        float _t2203 = v10354;
        v10518 = _t2198;
        v10519 = _t2199;
        v10520 = _t2200;
        v10521 = _t2201;
        v10522 = _t2202;
        v10523 = _t2203;
        _t332 = 10517u;
    }
    if (_t332 == 10401u)
    {
        bool v10402 = (v10109 < 16777216u);
        if (v10402) {
            _t332 = 10516u;
        } else {
            _t332 = 10403u;
        }
    }
    if (_t332 == 10403u)
    {
        float _t2204 = v10283;
        uint _t2205 = v10284;
        float _t2206 = v10285;
        float _t2207 = v10286;
        float _t2208 = v10290;
        float _t2209 = v2842;
        float _t2210 = v2806;
        v10405 = _t2204;
        v10406 = _t2205;
        v10407 = _t2206;
        v10408 = _t2207;
        v10409 = _t2208;
        v10410 = _t2209;
        v10411 = _t2210;
        _t332 = 10404u;
    }
    if (_t332 == 10404u)
    {
        uint v10412 = (v10109 & 255u);
        v10413 = float(v10412);
        uint v10414 = (v10109 >> 8u);
        uint v10415 = (v10414 & 255u);
        v10416 = float(v10415);
        uint v10417 = (v10109 >> 16u);
        uint v10418 = (v10417 & 255u);
        v10419 = float(v10418);
        uint v10420 = (v10109 >> 24u);
        v10421 = float(v10420);
        v10422 = asfloat(v10173);
        v10423 = (0.5f > v10422);
        if (v10423) {
            _t332 = 10425u;
        } else {
            _t332 = 10424u;
        }
    }
    if (_t332 == 10424u)
    {
        float _t2211 = v10413;
        float _t2212 = v10416;
        float _t2213 = v10419;
        float _t2214 = v10409;
        float _t2215 = v10410;
        float _t2216 = v10411;
        v10442 = _t2211;
        v10443 = _t2212;
        v10444 = _t2213;
        v10445 = _t2214;
        v10446 = _t2215;
        v10447 = _t2216;
        _t332 = 10441u;
    }
    if (_t332 == 10425u)
    {
        uint v10426 = (v10108 & 255u);
        float v10427 = float(v10426);
        uint v10428 = (v10108 >> 8u);
        uint v10429 = (v10428 & 255u);
        float v10430 = float(v10429);
        uint v10431 = (v10108 >> 16u);
        uint v10432 = (v10431 & 255u);
        float v10433 = float(v10432);
        float v10434 = (v10422 + v10422);
        float v10435 = (v10413 - v10427);
        float v10436 = (v10416 - v10430);
        float v10437 = (v10419 - v10433);
        float v10438 = mad(v10435, v10434, v10427);
        float v10439 = mad(v10436, v10434, v10430);
        float v10440 = mad(v10437, v10434, v10433);
        float _t2217 = v10435;
        float _t2218 = v10436;
        float _t2219 = v10437;
        float _t2220 = v10440;
        float _t2221 = v10439;
        float _t2222 = v10438;
        v10442 = _t2217;
        v10443 = _t2218;
        v10444 = _t2219;
        v10445 = _t2220;
        v10446 = _t2221;
        v10447 = _t2222;
        _t332 = 10441u;
    }
    if (_t332 == 10441u)
    {
        if (v10423) {
            _t332 = 10465u;
        } else {
            _t332 = 10448u;
        }
    }
    if (_t332 == 10448u)
    {
        uint v10449 = (v10110 >> 16u);
        uint v10450 = (v10449 & 255u);
        float v10451 = float(v10450);
        uint v10452 = (v10110 >> 8u);
        uint v10453 = (v10452 & 255u);
        float v10454 = float(v10453);
        uint v10455 = (v10110 & 255u);
        float v10456 = float(v10455);
        float v10457 = (v10422 + -0.5f);
        float v10458 = (v10457 * 2.0f);
        float v10459 = (v10451 - v10444);
        float v10460 = (v10454 - v10443);
        float v10461 = (v10456 - v10442);
        float v10462 = mad(v10459, v10458, v10444);
        float v10463 = mad(v10460, v10458, v10443);
        float v10464 = mad(v10461, v10458, v10442);
        float _t2223 = v10462;
        float _t2224 = v10463;
        float _t2225 = v10464;
        v10467 = _t2223;
        v10468 = _t2224;
        v10469 = _t2225;
        _t332 = 10466u;
    }
    if (_t332 == 10465u)
    {
        float _t2226 = v10445;
        float _t2227 = v10446;
        float _t2228 = v10447;
        v10467 = _t2226;
        v10468 = _t2227;
        v10469 = _t2228;
        _t332 = 10466u;
    }
    if (_t332 == 10466u)
    {
        float v10470 = (0.00392156886f * v10421);
        float v10471 = (0.00392156886f * v10469);
        float v10472 = (0.00392156886f * v10468);
        float v10473 = (0.00392156886f * v10467);
        float v10474 = asfloat(v10174);
        float v10479 = (v10470 * v10474);
        float v10480 = (asfloat(0x80000000u) - v10470);
        float v10481 = mad(v10480, v10474, 1.0f);
        bool v10483 = (v10479 == 0.0f);
        float v10486 = (v10479 * v10471);
        float v10487 = (v10472 * v10479);
        bool v10488 = (v10472 == 0.0f);
        bool v10489 = (v10488 || v10483);
        float v10490 = (v10489 ? 0.0f : v10487);
        float v10491 = (v10473 * v10479);
        bool v10492 = (v10473 == 0.0f);
        bool v10493 = (v10492 || v10483);
        float v10494 = (v10493 ? 0.0f : v10491);
        float v10495 = asfloat(v10406);
        float v10502 = max(v10495, v10474);
        float v10504 = mad(v10481, v10408, v10486);
        uint v10505 = asuint(v10504);
        float v10506 = mad(v10481, v10407, v10490);
        uint v10507 = asuint(v10506);
        float v10508 = mad(v10481, v10405, v10494);
        uint v10509 = asuint(v10508);
        float v10515 = min(v10502, v10187);
        float _t2229 = v10515;
        uint _t2230 = v10505;
        uint _t2231 = v10509;
        uint _t2232 = v10507;
        float _t2233 = v10473;
        float _t2234 = v10468;
        v10518 = _t2229;
        v10519 = _t2230;
        v10520 = _t2231;
        v10521 = _t2232;
        v10522 = _t2233;
        v10523 = _t2234;
        _t332 = 10517u;
    }
    if (_t332 == 10516u)
    {
        float _t2235 = v10187;
        uint _t2236 = v10287;
        uint _t2237 = v10288;
        uint _t2238 = v10289;
        float _t2239 = v10290;
        float _t2240 = v2842;
        v10518 = _t2235;
        v10519 = _t2236;
        v10520 = _t2237;
        v10521 = _t2238;
        v10522 = _t2239;
        v10523 = _t2240;
        _t332 = 10517u;
    }
    if (_t332 == 10517u)
    {
        v10524 = asfloat(v10117);
        bool v10525 = (v10524 == 1.0f);
        if (v10525) {
            _t332 = 10616u;
        } else {
            _t332 = 10526u;
        }
    }
    if (_t332 == 10526u)
    {
        float v10527 = asfloat(v10521);
        float v10528 = asfloat(v10520);
        float v10535 = max(v10527, v10528);
        float v10539 = min(v10527, v10528);
        bool v10541 = (v10527 < v10528);
        float v10542 = asfloat(v10519);
        float v10548 = min(v10542, v10535);
        float v10553 = max(v10542, v10535);
        float v10554 = (v10541 ? -1.0f : 0.0f);
        float v10555 = (v10541 ? 0.666666687f : -0.333333343f);
        float v10561 = min(v10548, v10539);
        bool v10562 = (v10542 < v10535);
        float v10563 = (v10548 - v10539);
        float v10564 = (v10553 - v10561);
        float v10565 = (v10562 ? v10555 : v10554);
        float v10566 = (1.00000001e-10f + v10553);
        float v10567 = mad(6.0f, v10564, 1.00000001e-10f);
        float v10568 = (1.0f / v10566);
        float v10569 = (1.0f / v10567);
        float v10570 = (v10564 * v10568);
        bool v10571 = (v10564 == 0.0f);
        bool v10572 = (v10568 == 0.0f);
        bool v10573 = (v10571 || v10572);
        float v10574 = (v10573 ? 0.0f : v10570);
        float v10575 = mad(v10563, v10569, v10565);
        float v10576 = (v10524 * v10574);
        bool v10577 = (v10524 == 0.0f);
        bool v10578 = (v10574 == 0.0f);
        bool v10579 = (v10577 || v10578);
        float v10580 = (v10579 ? 0.0f : v10576);
        float v10581 = abs(v10575);
        float v10582 = mad(v10581, 6.0f, -3.0f);
        float v10583 = mad(6.0f, v10581, -2.0f);
        float v10584 = mad(6.0f, v10581, -4.0f);
        float v10585 = abs(v10582);
        float v10586 = (v10585 + -1.0f);
        float v10587 = saturate(v10586);
        float v10588 = abs(v10583);
        float v10589 = (2.0f - v10588);
        float v10590 = saturate(v10589);
        float v10591 = abs(v10584);
        float v10592 = (2.0f - v10591);
        float v10593 = saturate(v10592);
        float v10594 = (-1.0f + v10587);
        float v10595 = (-1.0f + v10590);
        float v10596 = (-1.0f + v10593);
        float v10597 = mad(v10594, v10580, 1.0f);
        float v10598 = mad(v10595, v10580, 1.0f);
        float v10599 = mad(v10596, v10580, 1.0f);
        float v10600 = (v10597 * v10553);
        bool v10601 = (v10597 == 0.0f);
        bool v10602 = (v10553 == 0.0f);
        bool v10603 = (v10601 || v10602);
        float v10604 = (v10603 ? 0.0f : v10600);
        uint v10605 = asuint(v10604);
        float v10606 = (v10598 * v10553);
        bool v10607 = (v10598 == 0.0f);
        bool v10608 = (v10607 || v10602);
        float v10609 = (v10608 ? 0.0f : v10606);
        uint v10610 = asuint(v10609);
        float v10611 = (v10599 * v10553);
        bool v10612 = (v10599 == 0.0f);
        bool v10613 = (v10612 || v10602);
        float v10614 = (v10613 ? 0.0f : v10611);
        uint v10615 = asuint(v10614);
        uint _t2241 = v10605;
        uint _t2242 = v10615;
        uint _t2243 = v10610;
        v10618 = _t2241;
        v10619 = _t2242;
        v10620 = _t2243;
        _t332 = 10617u;
    }
    if (_t332 == 10616u)
    {
        uint _t2244 = v10519;
        uint _t2245 = v10520;
        uint _t2246 = v10521;
        v10618 = _t2244;
        v10619 = _t2245;
        v10620 = _t2246;
        _t332 = 10617u;
    }
    if (_t332 == 10617u)
    {
        uint v10621 = (v10111 >> 8u);
        uint v10622 = (v10621 & 255u);
        float v10623 = float(v10622);
        uint v10624 = (v10121 & 65536u);
        bool v10625 = (v10624 == 0u);
        float v10628 = (0.00392156886f * v10623);
        float v10629 = mad(-0.00392156886f, v10623, 1.0f);
        float v10630 = mad(v10628, v9916, v10629);
        float v10631 = mad(v10628, v9917, v10629);
        float v10632 = mad(v10628, v9918, v10629);
        float v10633 = asfloat(v10618);
        float v10634 = (v10633 * v10630);
        bool v10635 = (v10633 == 0.0f);
        bool v10636 = (v10630 == 0.0f);
        bool v10637 = (v10635 || v10636);
        float v10638 = (v10637 ? 0.0f : v10634);
        float v10639 = asfloat(v10620);
        float v10640 = (v10639 * v10631);
        bool v10641 = (v10639 == 0.0f);
        bool v10642 = (v10631 == 0.0f);
        bool v10643 = (v10641 || v10642);
        float v10644 = (v10643 ? 0.0f : v10640);
        float v10645 = asfloat(v10619);
        float v10646 = (v10645 * v10632);
        bool v10647 = (v10645 == 0.0f);
        bool v10648 = (v10632 == 0.0f);
        bool v10649 = (v10647 || v10648);
        float v10650 = (v10649 ? 0.0f : v10646);
        float v10651 = (v10638 * v10518);
        bool v10652 = (v10638 == 0.0f);
        bool v10653 = (v10518 == 0.0f);
        bool v10654 = (v10652 || v10653);
        float v10655 = (v10654 ? 0.0f : v10651);
        float v10656 = (v10644 * v10518);
        bool v10657 = (v10644 == 0.0f);
        bool v10658 = (v10657 || v10653);
        float v10659 = (v10658 ? 0.0f : v10656);
        float v10660 = (v10650 * v10518);
        bool v10661 = (v10650 == 0.0f);
        bool v10662 = (v10661 || v10653);
        float v10663 = (v10662 ? 0.0f : v10660);
        float v10664 = (1.0f - v10518);
        float v10665 = (v10625 ? v10655 : v10638);
        float v10666 = mad(v10664, v9916, v10665);
        float v10667 = (v10625 ? v10659 : v10644);
        float v10668 = mad(v10664, v9917, v10667);
        float v10669 = (v10625 ? v10663 : v10650);
        float v10670 = mad(v10664, v9918, v10669);
        uint _t2247 = 0u;
        uint _t2248 = 0u;
        float _t2249 = v10670;
        float _t2250 = v10668;
        float _t2251 = v10666;
        uint _t2252 = v10619;
        uint _t2253 = v10620;
        float _t2254 = v10522;
        float _t2255 = v10523;
        v10674 = _t2247;
        v10675 = _t2248;
        v10676 = _t2249;
        v10677 = _t2250;
        v10678 = _t2251;
        v10679 = _t2252;
        v10680 = _t2253;
        v10681 = _t2254;
        v10682 = _t2255;
        _t332 = 10673u;
    }
    if (_t332 == 10671u)
    {
        uint _t2256 = v10108;
        uint _t2257 = v10109;
        float _t2258 = v9918;
        float _t2259 = v9917;
        float _t2260 = v9916;
        uint _t2261 = v1442;
        uint _t2262 = v2830;
        float _t2263 = v2837;
        float _t2264 = v2842;
        v10674 = _t2256;
        v10675 = _t2257;
        v10676 = _t2258;
        v10677 = _t2259;
        v10678 = _t2260;
        v10679 = _t2261;
        v10680 = _t2262;
        v10681 = _t2263;
        v10682 = _t2264;
        _t332 = 10673u;
    }
    if (_t332 == 10672u)
    {
        uint _t2265 = v10108;
        uint _t2266 = v10109;
        float _t2267 = v9918;
        float _t2268 = v9917;
        float _t2269 = v9916;
        uint _t2270 = v1442;
        uint _t2271 = v2830;
        float _t2272 = v2837;
        float _t2273 = v2842;
        v10674 = _t2265;
        v10675 = _t2266;
        v10676 = _t2267;
        v10677 = _t2268;
        v10678 = _t2269;
        v10679 = _t2270;
        v10680 = _t2271;
        v10681 = _t2272;
        v10682 = _t2273;
        _t332 = 10673u;
    }
    if (_t332 == 10673u)
    {
        if (v9931) {
            _t332 = 10684u;
        } else {
            _t332 = 10683u;
        }
    }
    if (_t332 == 10683u)
    {
        uint _t2274 = v10674;
        uint _t2275 = v10675;
        uint _t2276 = v10110;
        uint _t2277 = v10111;
        uint _t2278 = v9930;
        v10709 = _t2274;
        v10710 = _t2275;
        v10711 = _t2276;
        v10712 = _t2277;
        v10713 = _t2278;
        _t332 = 10708u;
    }
    if (_t332 == 10684u)
    {
        v10685 = ((v495 >> 16u) & 255u);
        bool v10686 = (v10685 == 255u);
        if (v10686) {
            _t332 = 10698u;
        } else {
            _t332 = 10687u;
        }
    }
    if (_t332 == 10687u)
    {
        uint v10688 = (v10685 << 2u);
        uint v10689 = (v9843 + v10688);
        uint v10690 = (v10689 + v9903);
        bool v10691 = (v10690 < v9903);
        uint v10692 = (v10691 ? v10689 : v10690);
        uint v10693 = min(v10692, 2147483584u);
        float4 v10694 = float4(asfloat(h_ByteAddressBuffer(v9891).Load(v10693)), 0.0f, 0.0f, 0.0f);
        float v10695 = v10694.x;
        float v10696 = WaveReadLaneFirst(v10695);
        uint v10697 = asuint(v10696);
        uint _t2279 = v10697;
        uint _t2280 = 0u;
        uint _t2281 = v9906;
        uint _t2282 = 0u;
        uint _t2283 = v10697;
        v10700 = _t2279;
        v10701 = _t2280;
        v10702 = _t2281;
        v10703 = _t2282;
        v10704 = _t2283;
        _t332 = 10699u;
    }
    if (_t332 == 10698u)
    {
        uint _t2284 = v10674;
        uint _t2285 = v10675;
        uint _t2286 = v10110;
        uint _t2287 = v10111;
        uint _t2288 = v9930;
        v10700 = _t2284;
        v10701 = _t2285;
        v10702 = _t2286;
        v10703 = _t2287;
        v10704 = _t2288;
        _t332 = 10699u;
    }
    if (_t332 == 10699u)
    {
        uint v10705 = WaveReadLaneFirst(v10704);
        bool v10706 = IsHelperLane();
        uint v10707 = (v10706 ? v10704 : v10705);
        uint _t2289 = v10700;
        uint _t2290 = v10701;
        uint _t2291 = v10702;
        uint _t2292 = v10703;
        uint _t2293 = v10707;
        v10709 = _t2289;
        v10710 = _t2290;
        v10711 = _t2291;
        v10712 = _t2292;
        v10713 = _t2293;
        _t332 = 10708u;
    }
    if (_t332 == 10708u)
    {
        bool v10714 = (int(v10713) < int(0u));
        if (v10714) {
            _t332 = 10863u;
        } else {
            _t332 = 10715u;
        }
    }
    if (_t332 == 10715u)
    {
        uint v10716 = (v10713 + 1u);
        uint v10717 = (v10716 * 100u);
        uint v10718 = (v10717 + 8u);
        uint v10719 = (v10717 + 32u);
        float v10726 = WaveReadLaneFirst(asfloat(h_t252_6));
        uint v10727 = asuint(v10726);
        uint v10728 = (v10727 >> 31u);
        bool v10729 = (v10728 != 0u);
        uint v10730 = (v10729 ? HEAP_VIEW_SLOT : v10727);
        uint v10731 = (v10727 << 4u);
        uint v10732 = min(v10730, NULL_SLOT);
        float v10740 = WaveReadLaneFirst(asfloat(h_t253_18));
        uint v10741 = asuint(v10740);
        uint v10742 = (v10729 ? v10731 : v10741);
        uint v10743 = (v10717 + v10742);
        bool v10744 = (v10743 < v10742);
        uint v10745 = (v10744 ? v10717 : v10743);
        uint v10746 = min(v10745, 2147483584u);
        float4 v10747 = float4(asfloat(h_ByteAddressBuffer(v10732).Load(v10746)), 0.0f, 0.0f, 0.0f);
        float v10748 = v10747.x;
        uint v10749 = asuint(v10748);
        uint v10750 = (v10718 + v10742);
        bool v10751 = (v10750 < v10742);
        uint v10752 = (v10751 ? v10718 : v10750);
        uint v10753 = min(v10752, 2147483584u);
        float4 v10754 = float4(asfloat(h_ByteAddressBuffer(v10732).Load(v10753)), 0.0f, 0.0f, 0.0f);
        float v10755 = v10754.x;
        uint v10756 = asuint(v10755);
        uint v10757 = (v10719 + v10742);
        bool v10758 = (v10757 < v10742);
        uint v10759 = (v10758 ? v10719 : v10757);
        uint v10760 = min(v10759, 2147483584u);
        float4 v10761 = float4(asfloat(h_ByteAddressBuffer(v10732).Load(v10760)), 0.0f, 0.0f, 0.0f);
        float v10762 = v10761.x;
        uint v10763 = asuint(v10762);
        uint v10764 = (v10717 + 52u);
        uint v10765 = (v10717 + 84u);
        uint v10766 = (v10764 + v10742);
        bool v10767 = (v10766 < v10742);
        uint v10768 = (v10767 ? v10764 : v10766);
        uint v10769 = min(v10768, 2147483584u);
        float4 _cl76 = asfloat(h_ByteAddressBuffer(v10732).Load4(v10769));
        float v10771 = _cl76.x;
        uint v10772 = asuint(v10771);
        float v10779 = _cl76.y;
        uint v10780 = asuint(v10779);
        float v10787 = _cl76.z;
        uint v10788 = asuint(v10787);
        float v10795 = _cl76.w;
        uint v10796 = asuint(v10795);
        uint v10797 = (v10717 + 68u);
        uint v10798 = (v10797 + v10742);
        bool v10799 = (v10798 < v10742);
        uint v10800 = (v10799 ? v10797 : v10798);
        uint v10801 = min(v10800, 2147483584u);
        float4 _cl77 = asfloat(h_ByteAddressBuffer(v10732).Load4(v10801));
        float v10803 = _cl77.x;
        uint v10804 = asuint(v10803);
        float v10811 = _cl77.y;
        uint v10812 = asuint(v10811);
        float v10819 = _cl77.z;
        uint v10820 = asuint(v10819);
        float v10827 = _cl77.w;
        uint v10828 = asuint(v10827);
        uint v10829 = (v10765 + v10742);
        bool v10830 = (v10829 < v10742);
        uint v10831 = (v10830 ? v10765 : v10829);
        uint v10832 = min(v10831, 2147483584u);
        float4 _cl78 = asfloat(h_ByteAddressBuffer(v10732).Load4(v10832));
        float v10834 = _cl78.x;
        uint v10835 = asuint(v10834);
        float v10842 = _cl78.y;
        uint v10843 = asuint(v10842);
        float v10850 = _cl78.z;
        uint v10851 = asuint(v10850);
        float v10858 = _cl78.w;
        uint v10859 = asuint(v10858);
        uint v10860 = (v10756 | v10749);
        bool v10861 = (v10860 != 0u);
        uint v10862 = (v10861 ? 4294967295u : 0u);
        uint _t2294 = v10835;
        uint _t2295 = v10843;
        uint _t2296 = v10851;
        uint _t2297 = v10859;
        uint _t2298 = v10763;
        uint _t2299 = v10749;
        uint _t2300 = v10772;
        uint _t2301 = v10780;
        uint _t2302 = v10788;
        uint _t2303 = v10796;
        uint _t2304 = v10804;
        uint _t2305 = v10812;
        uint _t2306 = v10820;
        uint _t2307 = v10828;
        uint _t2308 = v10862;
        v10865 = _t2294;
        v10866 = _t2295;
        v10867 = _t2296;
        v10868 = _t2297;
        v10869 = _t2298;
        v10870 = _t2299;
        v10871 = _t2300;
        v10872 = _t2301;
        v10873 = _t2302;
        v10874 = _t2303;
        v10875 = _t2304;
        v10876 = _t2305;
        v10877 = _t2306;
        v10878 = _t2307;
        v10879 = _t2308;
        _t332 = 10864u;
    }
    if (_t332 == 10863u)
    {
        uint _t2309 = v10709;
        uint _t2310 = v10710;
        uint _t2311 = v10711;
        uint _t2312 = v10712;
        uint _t2313 = v10112;
        uint _t2314 = v10113;
        uint _t2315 = v10114;
        uint _t2316 = v10115;
        uint _t2317 = v10116;
        uint _t2318 = v10117;
        uint _t2319 = v10118;
        uint _t2320 = v10119;
        uint _t2321 = v10120;
        uint _t2322 = v10121;
        uint _t2323 = 0u;
        v10865 = _t2309;
        v10866 = _t2310;
        v10867 = _t2311;
        v10868 = _t2312;
        v10869 = _t2313;
        v10870 = _t2314;
        v10871 = _t2315;
        v10872 = _t2316;
        v10873 = _t2317;
        v10874 = _t2318;
        v10875 = _t2319;
        v10876 = _t2320;
        v10877 = _t2321;
        v10878 = _t2322;
        v10879 = _t2323;
        _t332 = 10864u;
    }
    if (_t332 == 10864u)
    {
        bool v10880 = (v10870 == 0u);
        bool v10881 = (4294967295u != v10879);
        bool v10882 = (v10880 || v10881);
        if (v10882) {
            _t332 = 11449u;
        } else {
            _t332 = 10883u;
        }
    }
    if (_t332 == 10883u)
    {
        uint v10884 = (v10878 & 1048576u);
        bool v10885 = (v10884 == 0u);
        if (v10885) {
            _t332 = 10912u;
        } else {
            _t332 = 10886u;
        }
    }
    if (_t332 == 10886u)
    {
        uint v10887 = (v10870 & 255u);
        float v10888 = float(v10887);
        uint v10889 = (v10870 >> 8u);
        uint v10890 = (v10889 & 255u);
        float v10891 = float(v10890);
        uint v10892 = (v10870 >> 16u);
        uint v10893 = (v10892 & 255u);
        float v10894 = float(v10893);
        uint v10895 = (v10870 >> 24u);
        float v10896 = float(v10895);
        float v10899 = (0.00392156886f * v10888);
        uint v10900 = asuint(v10899);
        float v10903 = (0.00392156886f * v10891);
        uint v10904 = asuint(v10903);
        float v10907 = (0.00392156886f * v10894);
        uint v10908 = asuint(v10907);
        float v10911 = (0.00392156886f * v10896);
        uint _t2324 = v10900;
        uint _t2325 = v10904;
        uint _t2326 = v10908;
        float _t2327 = v10911;
        v10929 = _t2324;
        v10930 = _t2325;
        v10931 = _t2326;
        v10932 = _t2327;
        _t332 = 10928u;
    }
    if (_t332 == 10912u)
    {
        uint v10913 = (v10870 << 5u);
        uint v10914 = (v10913 >> 5u);
        uint v10915 = min(v10914, TITLE_LIMIT);
        float4 v10920 = h_Texture2D_float4(v10915).Sample(heap_samp(80u), float2(v149, v176));
        float v10921 = v10920.x;
        uint v10922 = asuint(v10921);
        float v10923 = v10920.y;
        uint v10924 = asuint(v10923);
        float v10925 = v10920.z;
        uint v10926 = asuint(v10925);
        float v10927 = v10920.w;
        uint _t2328 = v10922;
        uint _t2329 = v10924;
        uint _t2330 = v10926;
        float _t2331 = v10927;
        v10929 = _t2328;
        v10930 = _t2329;
        v10931 = _t2330;
        v10932 = _t2331;
        _t332 = 10928u;
    }
    if (_t332 == 10928u)
    {
        uint v10933 = (v10869 >> 24u);
        float v10934 = float(v10933);
        float v10937 = (0.00392156886f * v10932);
        v10938 = (v10878 & 4096u);
        bool v10939 = (v10938 != 0u);
        v10944 = (v10937 * v10934);
        v10945 = asuint(v10944);
        if (v10939) {
            _t332 = 11448u;
        } else {
            _t332 = 10946u;
        }
    }
    if (_t332 == 10946u)
    {
        bool v10947 = (v10872 < 16777216u);
        if (v10947) {
            _t332 = 11040u;
        } else {
            _t332 = 10948u;
        }
    }
    if (_t332 == 10948u)
    {
        uint v10949 = (v10872 & 255u);
        v10950 = float(v10949);
        uint v10951 = (v10872 >> 8u);
        uint v10952 = (v10951 & 255u);
        v10953 = float(v10952);
        uint v10954 = (v10872 >> 16u);
        uint v10955 = (v10954 & 255u);
        v10956 = float(v10955);
        uint v10957 = (v10872 >> 24u);
        v10958 = float(v10957);
        v10959 = asfloat(v10930);
        v10960 = (0.5f > v10959);
        if (v10960) {
            _t332 = 10962u;
        } else {
            _t332 = 10961u;
        }
    }
    if (_t332 == 10961u)
    {
        float _t2332 = v10950;
        float _t2333 = v10953;
        float _t2334 = v10956;
        uint _t2335 = v10929;
        uint _t2336 = v10931;
        uint _t2337 = v10930;
        uint _t2338 = v10679;
        v10983 = _t2332;
        v10984 = _t2333;
        v10985 = _t2334;
        v10986 = _t2335;
        v10987 = _t2336;
        v10988 = _t2337;
        v10989 = _t2338;
        _t332 = 10982u;
    }
    if (_t332 == 10962u)
    {
        uint v10963 = (v10871 & 255u);
        float v10964 = float(v10963);
        uint v10965 = (v10871 >> 8u);
        uint v10966 = (v10965 & 255u);
        float v10967 = float(v10966);
        uint v10968 = (v10871 >> 16u);
        uint v10969 = (v10968 & 255u);
        float v10970 = float(v10969);
        float v10971 = (v10959 + v10959);
        uint v10972 = asuint(v10971);
        float v10973 = (v10950 - v10964);
        float v10974 = (v10953 - v10967);
        float v10975 = (v10956 - v10970);
        float v10976 = mad(v10973, v10971, v10964);
        uint v10977 = asuint(v10976);
        float v10978 = mad(v10974, v10971, v10967);
        uint v10979 = asuint(v10978);
        float v10980 = mad(v10975, v10971, v10970);
        uint v10981 = asuint(v10980);
        float _t2339 = v10973;
        float _t2340 = v10974;
        float _t2341 = v10975;
        uint _t2342 = v10977;
        uint _t2343 = v10979;
        uint _t2344 = v10981;
        uint _t2345 = v10972;
        v10983 = _t2339;
        v10984 = _t2340;
        v10985 = _t2341;
        v10986 = _t2342;
        v10987 = _t2343;
        v10988 = _t2344;
        v10989 = _t2345;
        _t332 = 10982u;
    }
    if (_t332 == 10982u)
    {
        if (v10960) {
            _t332 = 11011u;
        } else {
            _t332 = 10990u;
        }
    }
    if (_t332 == 10990u)
    {
        uint v10991 = (v10873 >> 16u);
        uint v10992 = (v10991 & 255u);
        float v10993 = float(v10992);
        uint v10994 = (v10873 >> 8u);
        uint v10995 = (v10994 & 255u);
        float v10996 = float(v10995);
        uint v10997 = (v10873 & 255u);
        float v10998 = float(v10997);
        float v10999 = (v10959 + -0.5f);
        float v11000 = (v10999 * 2.0f);
        uint v11001 = asuint(v11000);
        float v11002 = (v10993 - v10985);
        float v11003 = (v10996 - v10984);
        float v11004 = (v10998 - v10983);
        float v11005 = mad(v11002, v11000, v10985);
        uint v11006 = asuint(v11005);
        float v11007 = mad(v11003, v11000, v10984);
        uint v11008 = asuint(v11007);
        float v11009 = mad(v11004, v11000, v10983);
        uint v11010 = asuint(v11009);
        uint _t2346 = v11010;
        uint _t2347 = v11008;
        uint _t2348 = v11006;
        uint _t2349 = v11001;
        v11013 = _t2346;
        v11014 = _t2347;
        v11015 = _t2348;
        v11016 = _t2349;
        _t332 = 11012u;
    }
    if (_t332 == 11011u)
    {
        uint _t2350 = v10986;
        uint _t2351 = v10987;
        uint _t2352 = v10988;
        uint _t2353 = v10989;
        v11013 = _t2350;
        v11014 = _t2351;
        v11015 = _t2352;
        v11016 = _t2353;
        _t332 = 11012u;
    }
    if (_t332 == 11012u)
    {
        float v11017 = asfloat(v11015);
        float v11018 = (0.00392156886f * v11017);
        float v11019 = (0.00392156886f * v10958);
        float v11020 = asfloat(v11014);
        float v11021 = (0.00392156886f * v11020);
        float v11022 = asfloat(v11013);
        float v11023 = (0.00392156886f * v11022);
        float v11028 = (v11018 * v11019);
        uint v11029 = asuint(v11028);
        float v11033 = (v11021 * v11019);
        uint v11034 = asuint(v11033);
        float v11038 = (v11023 * v11019);
        uint v11039 = asuint(v11038);
        uint _t2354 = 0u;
        float _t2355 = v11028;
        uint _t2356 = v10945;
        float _t2357 = v11033;
        float _t2358 = v11038;
        uint _t2359 = v11039;
        uint _t2360 = v11029;
        uint _t2361 = v11034;
        uint _t2362 = v11016;
        v11042 = _t2354;
        v11043 = _t2355;
        v11044 = _t2356;
        v11045 = _t2357;
        v11046 = _t2358;
        v11047 = _t2359;
        v11048 = _t2360;
        v11049 = _t2361;
        v11050 = _t2362;
        _t332 = 11041u;
    }
    if (_t332 == 11040u)
    {
        uint _t2363 = v10938;
        float _t2364 = 0.0f;
        uint _t2365 = 0u;
        float _t2366 = 0.0f;
        float _t2367 = 0.0f;
        uint _t2368 = v10929;
        uint _t2369 = v10931;
        uint _t2370 = v10930;
        uint _t2371 = v10679;
        v11042 = _t2363;
        v11043 = _t2364;
        v11044 = _t2365;
        v11045 = _t2366;
        v11046 = _t2367;
        v11047 = _t2368;
        v11048 = _t2369;
        v11049 = _t2370;
        v11050 = _t2371;
        _t332 = 11041u;
    }
    if (_t332 == 11041u)
    {
        bool v11051 = (v10876 < 16777216u);
        if (v11051) {
            _t332 = 11166u;
        } else {
            _t332 = 11052u;
        }
    }
    if (_t332 == 11052u)
    {
        uint v11053 = (v10876 & 255u);
        v11054 = float(v11053);
        uint v11055 = (v10876 >> 8u);
        uint v11056 = (v11055 & 255u);
        v11057 = float(v11056);
        uint v11058 = (v10876 >> 16u);
        uint v11059 = (v11058 & 255u);
        v11060 = float(v11059);
        uint v11061 = (v10876 >> 24u);
        v11062 = float(v11061);
        v11063 = asfloat(v10930);
        v11064 = (0.5f > v11063);
        if (v11064) {
            _t332 = 11066u;
        } else {
            _t332 = 11065u;
        }
    }
    if (_t332 == 11065u)
    {
        float _t2372 = v11054;
        float _t2373 = v11057;
        float _t2374 = v11060;
        uint _t2375 = v10680;
        float _t2376 = v10681;
        float _t2377 = v10682;
        v11084 = _t2372;
        v11085 = _t2373;
        v11086 = _t2374;
        v11087 = _t2375;
        v11088 = _t2376;
        v11089 = _t2377;
        _t332 = 11083u;
    }
    if (_t332 == 11066u)
    {
        uint v11067 = (v10875 & 255u);
        float v11068 = float(v11067);
        uint v11069 = (v10875 >> 8u);
        uint v11070 = (v11069 & 255u);
        float v11071 = float(v11070);
        uint v11072 = (v10875 >> 16u);
        uint v11073 = (v11072 & 255u);
        float v11074 = float(v11073);
        float v11075 = (v11063 + v11063);
        float v11076 = (v11054 - v11068);
        float v11077 = (v11057 - v11071);
        float v11078 = (v11060 - v11074);
        float v11079 = mad(v11076, v11075, v11068);
        uint v11080 = asuint(v11079);
        float v11081 = mad(v11077, v11075, v11071);
        float v11082 = mad(v11078, v11075, v11074);
        float _t2378 = v11076;
        float _t2379 = v11077;
        float _t2380 = v11078;
        uint _t2381 = v11080;
        float _t2382 = v11081;
        float _t2383 = v11082;
        v11084 = _t2378;
        v11085 = _t2379;
        v11086 = _t2380;
        v11087 = _t2381;
        v11088 = _t2382;
        v11089 = _t2383;
        _t332 = 11083u;
    }
    if (_t332 == 11083u)
    {
        if (v11064) {
            _t332 = 11108u;
        } else {
            _t332 = 11090u;
        }
    }
    if (_t332 == 11090u)
    {
        uint v11091 = (v10877 >> 16u);
        uint v11092 = (v11091 & 255u);
        float v11093 = float(v11092);
        uint v11094 = (v10877 >> 8u);
        uint v11095 = (v11094 & 255u);
        float v11096 = float(v11095);
        uint v11097 = (v10877 & 255u);
        float v11098 = float(v11097);
        float v11099 = (v11063 + -0.5f);
        float v11100 = (v11099 * 2.0f);
        float v11101 = (v11093 - v11086);
        float v11102 = (v11096 - v11085);
        float v11103 = (v11098 - v11084);
        float v11104 = mad(v11101, v11100, v11086);
        float v11105 = mad(v11102, v11100, v11085);
        float v11106 = mad(v11103, v11100, v11084);
        uint v11107 = asuint(v11106);
        uint _t2384 = v11107;
        float _t2385 = v11105;
        float _t2386 = v11104;
        v11110 = _t2384;
        v11111 = _t2385;
        v11112 = _t2386;
        _t332 = 11109u;
    }
    if (_t332 == 11108u)
    {
        uint _t2387 = v11087;
        float _t2388 = v11088;
        float _t2389 = v11089;
        v11110 = _t2387;
        v11111 = _t2388;
        v11112 = _t2389;
        _t332 = 11109u;
    }
    if (_t332 == 11109u)
    {
        float v11113 = (0.00392156886f * v11062);
        float v11114 = (0.00392156886f * v11111);
        float v11115 = (0.00392156886f * v11112);
        float v11116 = asfloat(v11110);
        float v11117 = (0.00392156886f * v11116);
        v11118 = asuint(v11117);
        float v11119 = asfloat(v11044);
        float v11120 = asfloat(v10929);
        float v11127 = max(v11119, v11120);
        float v11133 = (v11113 * v11120);
        v11134 = asuint(v11133);
        float v11135 = (asfloat(0x80000000u) - v11113);
        v11136 = mad(v11135, v11120, 1.0f);
        v11142 = min(v11127, v10944);
        v11143 = asuint(v11142);
        float v11144 = (v11115 * v11133);
        bool v11145 = (v11115 == 0.0f);
        bool v11146 = (v11133 == 0.0f);
        bool v11147 = (v11145 || v11146);
        float v11148 = (v11147 ? 0.0f : v11144);
        float v11149 = (v11114 * v11133);
        bool v11150 = (v11114 == 0.0f);
        bool v11151 = (v11150 || v11146);
        float v11152 = (v11151 ? 0.0f : v11149);
        float v11156 = (v11133 * v11117);
        v11157 = mad(v11136, v11043, v11148);
        v11158 = asuint(v11157);
        v11159 = mad(v11136, v11045, v11152);
        v11160 = asuint(v11159);
        v11161 = mad(v11136, v11046, v11156);
        v11162 = asuint(v11161);
        bool v11163 = (v10866 < 16777216u);
        if (v11163) {
            _t332 = 11165u;
        } else {
            _t332 = 11164u;
        }
    }
    if (_t332 == 11164u)
    {
        float _t2390 = v11157;
        uint _t2391 = v11143;
        float _t2392 = v11159;
        float _t2393 = v11161;
        uint _t2394 = v11134;
        uint _t2395 = v11118;
        float _t2396 = v11136;
        float _t2397 = v11112;
        v11170 = _t2390;
        v11171 = _t2391;
        v11172 = _t2392;
        v11173 = _t2393;
        v11174 = _t2394;
        v11175 = _t2395;
        v11176 = _t2396;
        v11177 = _t2397;
        _t332 = 11169u;
    }
    if (_t332 == 11165u)
    {
        uint _t2398 = 0u;
        float _t2399 = v11142;
        uint _t2400 = v11162;
        uint _t2401 = v11158;
        uint _t2402 = v11160;
        uint _t2403 = v11134;
        uint _t2404 = v11118;
        float _t2405 = v11136;
        float _t2406 = v11112;
        v11292 = _t2398;
        v11293 = _t2399;
        v11294 = _t2400;
        v11295 = _t2401;
        v11296 = _t2402;
        v11297 = _t2403;
        v11298 = _t2404;
        v11299 = _t2405;
        v11300 = _t2406;
        _t332 = 11291u;
    }
    if (_t332 == 11166u)
    {
        bool v11167 = (v10866 < 16777216u);
        if (v11167) {
            _t332 = 11290u;
        } else {
            _t332 = 11168u;
        }
    }
    if (_t332 == 11168u)
    {
        float _t2407 = v11043;
        uint _t2408 = v11044;
        float _t2409 = v11045;
        float _t2410 = v11046;
        uint _t2411 = v11050;
        uint _t2412 = v10680;
        float _t2413 = v10681;
        float _t2414 = v10682;
        v11170 = _t2407;
        v11171 = _t2408;
        v11172 = _t2409;
        v11173 = _t2410;
        v11174 = _t2411;
        v11175 = _t2412;
        v11176 = _t2413;
        v11177 = _t2414;
        _t332 = 11169u;
    }
    if (_t332 == 11169u)
    {
        uint v11178 = (v10866 & 255u);
        v11179 = float(v11178);
        uint v11180 = (v10866 >> 8u);
        uint v11181 = (v11180 & 255u);
        v11182 = float(v11181);
        uint v11183 = (v10866 >> 16u);
        uint v11184 = (v11183 & 255u);
        v11185 = float(v11184);
        uint v11186 = (v10866 >> 24u);
        v11187 = float(v11186);
        v11188 = asfloat(v10930);
        v11189 = (0.5f > v11188);
        if (v11189) {
            _t332 = 11191u;
        } else {
            _t332 = 11190u;
        }
    }
    if (_t332 == 11190u)
    {
        float _t2415 = v11182;
        float _t2416 = v11179;
        float _t2417 = v11185;
        uint _t2418 = v11174;
        uint _t2419 = v11175;
        float _t2420 = v11176;
        float _t2421 = v11177;
        v11210 = _t2415;
        v11211 = _t2416;
        v11212 = _t2417;
        v11213 = _t2418;
        v11214 = _t2419;
        v11215 = _t2420;
        v11216 = _t2421;
        _t332 = 11209u;
    }
    if (_t332 == 11191u)
    {
        uint v11192 = (v10865 & 255u);
        float v11193 = float(v11192);
        uint v11194 = (v10865 >> 8u);
        uint v11195 = (v11194 & 255u);
        float v11196 = float(v11195);
        uint v11197 = (v10865 >> 16u);
        uint v11198 = (v11197 & 255u);
        float v11199 = float(v11198);
        float v11200 = (v11188 + v11188);
        float v11201 = (v11179 - v11193);
        float v11202 = (v11182 - v11196);
        float v11203 = (v11185 - v11199);
        float v11204 = mad(v11201, v11200, v11193);
        float v11205 = mad(v11202, v11200, v11196);
        uint v11206 = asuint(v11205);
        float v11207 = mad(v11203, v11200, v11199);
        uint v11208 = asuint(v11207);
        float _t2422 = v11202;
        float _t2423 = v11201;
        float _t2424 = v11203;
        uint _t2425 = v11208;
        uint _t2426 = v11206;
        float _t2427 = v11204;
        float _t2428 = v11200;
        v11210 = _t2422;
        v11211 = _t2423;
        v11212 = _t2424;
        v11213 = _t2425;
        v11214 = _t2426;
        v11215 = _t2427;
        v11216 = _t2428;
        _t332 = 11209u;
    }
    if (_t332 == 11209u)
    {
        if (v11189) {
            _t332 = 11236u;
        } else {
            _t332 = 11217u;
        }
    }
    if (_t332 == 11217u)
    {
        uint v11218 = (v10867 >> 16u);
        uint v11219 = (v11218 & 255u);
        float v11220 = float(v11219);
        uint v11221 = (v10867 >> 8u);
        uint v11222 = (v11221 & 255u);
        float v11223 = float(v11222);
        uint v11224 = (v10867 & 255u);
        float v11225 = float(v11224);
        float v11226 = (v11188 + -0.5f);
        float v11227 = (v11226 * 2.0f);
        float v11228 = (v11220 - v11212);
        float v11229 = (v11223 - v11210);
        float v11230 = (v11225 - v11211);
        float v11231 = mad(v11228, v11227, v11212);
        uint v11232 = asuint(v11231);
        float v11233 = mad(v11229, v11227, v11210);
        uint v11234 = asuint(v11233);
        float v11235 = mad(v11230, v11227, v11211);
        uint _t2429 = v11232;
        uint _t2430 = v11234;
        float _t2431 = v11235;
        v11238 = _t2429;
        v11239 = _t2430;
        v11240 = _t2431;
        _t332 = 11237u;
    }
    if (_t332 == 11236u)
    {
        uint _t2432 = v11213;
        uint _t2433 = v11214;
        float _t2434 = v11215;
        v11238 = _t2432;
        v11239 = _t2433;
        v11240 = _t2434;
        _t332 = 11237u;
    }
    if (_t332 == 11237u)
    {
        float v11241 = (0.00392156886f * v11187);
        float v11242 = (0.00392156886f * v11240);
        float v11243 = asfloat(v11239);
        float v11244 = (0.00392156886f * v11243);
        float v11245 = asfloat(v11238);
        float v11246 = (0.00392156886f * v11245);
        uint v11247 = asuint(v11246);
        float v11248 = asfloat(v10931);
        float v11253 = (v11241 * v11248);
        float v11254 = (asfloat(0x80000000u) - v11241);
        float v11255 = mad(v11254, v11248, 1.0f);
        float v11256 = (v11253 * v11242);
        bool v11257 = (v11253 == 0.0f);
        bool v11258 = (v11242 == 0.0f);
        bool v11259 = (v11257 || v11258);
        float v11260 = (v11259 ? 0.0f : v11256);
        float v11264 = (v11244 * v11253);
        float v11268 = (v11246 * v11253);
        float v11269 = asfloat(v11171);
        float v11276 = max(v11269, v11248);
        float v11278 = mad(v11255, v11173, v11260);
        uint v11279 = asuint(v11278);
        float v11280 = mad(v11255, v11172, v11264);
        uint v11281 = asuint(v11280);
        float v11282 = mad(v11255, v11170, v11268);
        uint v11283 = asuint(v11282);
        float v11289 = min(v11276, v10944);
        uint _t2435 = 0u;
        float _t2436 = v11289;
        uint _t2437 = v11279;
        uint _t2438 = v11283;
        uint _t2439 = v11281;
        uint _t2440 = v11247;
        uint _t2441 = v11239;
        float _t2442 = v11240;
        float _t2443 = v11216;
        v11292 = _t2435;
        v11293 = _t2436;
        v11294 = _t2437;
        v11295 = _t2438;
        v11296 = _t2439;
        v11297 = _t2440;
        v11298 = _t2441;
        v11299 = _t2442;
        v11300 = _t2443;
        _t332 = 11291u;
    }
    if (_t332 == 11290u)
    {
        uint _t2444 = v11042;
        float _t2445 = v10944;
        uint _t2446 = v11047;
        uint _t2447 = v11048;
        uint _t2448 = v11049;
        uint _t2449 = v11050;
        uint _t2450 = v10680;
        float _t2451 = v10681;
        float _t2452 = v10682;
        v11292 = _t2444;
        v11293 = _t2445;
        v11294 = _t2446;
        v11295 = _t2447;
        v11296 = _t2448;
        v11297 = _t2449;
        v11298 = _t2450;
        v11299 = _t2451;
        v11300 = _t2452;
        _t332 = 11291u;
    }
    if (_t332 == 11291u)
    {
        v11301 = asfloat(v10874);
        bool v11302 = (v11301 == 1.0f);
        if (v11302) {
            _t332 = 11393u;
        } else {
            _t332 = 11303u;
        }
    }
    if (_t332 == 11303u)
    {
        float v11304 = asfloat(v11296);
        float v11305 = asfloat(v11295);
        float v11312 = max(v11304, v11305);
        float v11316 = min(v11304, v11305);
        bool v11318 = (v11304 < v11305);
        float v11319 = asfloat(v11294);
        float v11325 = min(v11319, v11312);
        float v11330 = max(v11319, v11312);
        float v11331 = (v11318 ? -1.0f : 0.0f);
        float v11332 = (v11318 ? 0.666666687f : -0.333333343f);
        float v11338 = min(v11325, v11316);
        bool v11339 = (v11319 < v11312);
        float v11340 = (v11325 - v11316);
        float v11341 = (v11330 - v11338);
        float v11342 = (v11339 ? v11332 : v11331);
        float v11343 = (1.00000001e-10f + v11330);
        float v11344 = mad(6.0f, v11341, 1.00000001e-10f);
        float v11345 = (1.0f / v11343);
        float v11346 = (1.0f / v11344);
        float v11347 = (v11341 * v11345);
        bool v11348 = (v11341 == 0.0f);
        bool v11349 = (v11345 == 0.0f);
        bool v11350 = (v11348 || v11349);
        float v11351 = (v11350 ? 0.0f : v11347);
        float v11352 = mad(v11340, v11346, v11342);
        float v11353 = (v11301 * v11351);
        bool v11354 = (v11301 == 0.0f);
        bool v11355 = (v11351 == 0.0f);
        bool v11356 = (v11354 || v11355);
        float v11357 = (v11356 ? 0.0f : v11353);
        float v11358 = abs(v11352);
        float v11359 = mad(v11358, 6.0f, -3.0f);
        float v11360 = mad(6.0f, v11358, -2.0f);
        float v11361 = mad(6.0f, v11358, -4.0f);
        float v11362 = abs(v11359);
        float v11363 = (v11362 + -1.0f);
        float v11364 = saturate(v11363);
        float v11365 = abs(v11360);
        float v11366 = (2.0f - v11365);
        float v11367 = saturate(v11366);
        float v11368 = abs(v11361);
        float v11369 = (2.0f - v11368);
        float v11370 = saturate(v11369);
        float v11371 = (-1.0f + v11364);
        float v11372 = (-1.0f + v11367);
        float v11373 = (-1.0f + v11370);
        float v11374 = mad(v11371, v11357, 1.0f);
        float v11375 = mad(v11372, v11357, 1.0f);
        float v11376 = mad(v11373, v11357, 1.0f);
        float v11377 = (v11374 * v11330);
        bool v11378 = (v11374 == 0.0f);
        bool v11379 = (v11330 == 0.0f);
        bool v11380 = (v11378 || v11379);
        float v11381 = (v11380 ? 0.0f : v11377);
        uint v11382 = asuint(v11381);
        float v11383 = (v11375 * v11330);
        bool v11384 = (v11375 == 0.0f);
        bool v11385 = (v11384 || v11379);
        float v11386 = (v11385 ? 0.0f : v11383);
        uint v11387 = asuint(v11386);
        float v11388 = (v11376 * v11330);
        bool v11389 = (v11376 == 0.0f);
        bool v11390 = (v11389 || v11379);
        float v11391 = (v11390 ? 0.0f : v11388);
        uint v11392 = asuint(v11391);
        uint _t2453 = v11382;
        uint _t2454 = v11392;
        uint _t2455 = v11387;
        v11395 = _t2453;
        v11396 = _t2454;
        v11397 = _t2455;
        _t332 = 11394u;
    }
    if (_t332 == 11393u)
    {
        uint _t2456 = v11294;
        uint _t2457 = v11295;
        uint _t2458 = v11296;
        v11395 = _t2456;
        v11396 = _t2457;
        v11397 = _t2458;
        _t332 = 11394u;
    }
    if (_t332 == 11394u)
    {
        uint v11398 = (v10868 >> 8u);
        uint v11399 = (v11398 & 255u);
        float v11400 = float(v11399);
        uint v11401 = (v10878 & 65536u);
        bool v11402 = (v11401 == 0u);
        float v11405 = (0.00392156886f * v11400);
        float v11406 = mad(-0.00392156886f, v11400, 1.0f);
        float v11407 = mad(v11405, v10678, v11406);
        float v11408 = mad(v11405, v10677, v11406);
        float v11409 = mad(v11405, v10676, v11406);
        float v11410 = asfloat(v11395);
        float v11411 = (v11410 * v11407);
        bool v11412 = (v11410 == 0.0f);
        bool v11413 = (v11407 == 0.0f);
        bool v11414 = (v11412 || v11413);
        float v11415 = (v11414 ? 0.0f : v11411);
        float v11416 = asfloat(v11397);
        float v11417 = (v11416 * v11408);
        bool v11418 = (v11416 == 0.0f);
        bool v11419 = (v11408 == 0.0f);
        bool v11420 = (v11418 || v11419);
        float v11421 = (v11420 ? 0.0f : v11417);
        float v11422 = asfloat(v11396);
        float v11423 = (v11422 * v11409);
        bool v11424 = (v11422 == 0.0f);
        bool v11425 = (v11409 == 0.0f);
        bool v11426 = (v11424 || v11425);
        float v11427 = (v11426 ? 0.0f : v11423);
        float v11428 = (v11415 * v11293);
        bool v11429 = (v11415 == 0.0f);
        bool v11430 = (v11293 == 0.0f);
        bool v11431 = (v11429 || v11430);
        float v11432 = (v11431 ? 0.0f : v11428);
        float v11433 = (v11421 * v11293);
        bool v11434 = (v11421 == 0.0f);
        bool v11435 = (v11434 || v11430);
        float v11436 = (v11435 ? 0.0f : v11433);
        float v11437 = (v11427 * v11293);
        bool v11438 = (v11427 == 0.0f);
        bool v11439 = (v11438 || v11430);
        float v11440 = (v11439 ? 0.0f : v11437);
        float v11441 = (1.0f - v11293);
        float v11442 = (v11402 ? v11432 : v11415);
        float v11443 = mad(v11441, v10678, v11442);
        float v11444 = (v11402 ? v11436 : v11421);
        float v11445 = mad(v11441, v10677, v11444);
        float v11446 = (v11402 ? v11440 : v11427);
        float v11447 = mad(v11441, v10676, v11446);
        uint _t2459 = 0u;
        uint _t2460 = 0u;
        uint _t2461 = v11292;
        float _t2462 = v11447;
        float _t2463 = v11445;
        float _t2464 = v11443;
        uint _t2465 = v11297;
        uint _t2466 = v11298;
        float _t2467 = v11299;
        float _t2468 = v11300;
        v11451 = _t2459;
        v11452 = _t2460;
        v11453 = _t2461;
        v11454 = _t2462;
        v11455 = _t2463;
        v11456 = _t2464;
        v11457 = _t2465;
        v11458 = _t2466;
        v11459 = _t2467;
        v11460 = _t2468;
        _t332 = 11450u;
    }
    if (_t332 == 11448u)
    {
        uint _t2469 = v10865;
        uint _t2470 = v10866;
        uint _t2471 = v10938;
        float _t2472 = v10676;
        float _t2473 = v10677;
        float _t2474 = v10678;
        uint _t2475 = v10679;
        uint _t2476 = v10680;
        float _t2477 = v10681;
        float _t2478 = v10682;
        v11451 = _t2469;
        v11452 = _t2470;
        v11453 = _t2471;
        v11454 = _t2472;
        v11455 = _t2473;
        v11456 = _t2474;
        v11457 = _t2475;
        v11458 = _t2476;
        v11459 = _t2477;
        v11460 = _t2478;
        _t332 = 11450u;
    }
    if (_t332 == 11449u)
    {
        uint _t2479 = v10865;
        uint _t2480 = v10866;
        uint _t2481 = 0u;
        float _t2482 = v10676;
        float _t2483 = v10677;
        float _t2484 = v10678;
        uint _t2485 = v10679;
        uint _t2486 = v10680;
        float _t2487 = v10681;
        float _t2488 = v10682;
        v11451 = _t2479;
        v11452 = _t2480;
        v11453 = _t2481;
        v11454 = _t2482;
        v11455 = _t2483;
        v11456 = _t2484;
        v11457 = _t2485;
        v11458 = _t2486;
        v11459 = _t2487;
        v11460 = _t2488;
        _t332 = 11450u;
    }
    if (_t332 == 11450u)
    {
        if (v9931) {
            _t332 = 11462u;
        } else {
            _t332 = 11461u;
        }
    }
    if (_t332 == 11461u)
    {
        uint _t2489 = v11451;
        uint _t2490 = v11452;
        uint _t2491 = v10867;
        uint _t2492 = 0u;
        uint _t2493 = v9753;
        uint _t2494 = v9930;
        v11488 = _t2489;
        v11489 = _t2490;
        v11490 = _t2491;
        v11491 = _t2492;
        v11492 = _t2493;
        v11493 = _t2494;
        _t332 = 11487u;
    }
    if (_t332 == 11462u)
    {
        v11463 = ((v495 >> 16u) & 255u);
        bool v11464 = (v11463 == 255u);
        if (v11464) {
            _t332 = 11476u;
        } else {
            _t332 = 11465u;
        }
    }
    if (_t332 == 11465u)
    {
        uint v11466 = (v11463 << 2u);
        uint v11467 = (v9843 + v11466);
        uint v11468 = (v11467 + v9903);
        bool v11469 = (v11468 < v9903);
        uint v11470 = (v11469 ? v11467 : v11468);
        uint v11471 = min(v11470, 2147483584u);
        float4 v11472 = float4(asfloat(h_ByteAddressBuffer(v9891).Load(v11471)), 0.0f, 0.0f, 0.0f);
        float v11473 = v11472.x;
        float v11474 = WaveReadLaneFirst(v11473);
        uint v11475 = asuint(v11474);
        uint _t2495 = 0u;
        uint _t2496 = 0u;
        uint _t2497 = v9906;
        uint _t2498 = v11466;
        uint _t2499 = v11467;
        uint _t2500 = v11475;
        v11478 = _t2495;
        v11479 = _t2496;
        v11480 = _t2497;
        v11481 = _t2498;
        v11482 = _t2499;
        v11483 = _t2500;
        _t332 = 11477u;
    }
    if (_t332 == 11476u)
    {
        uint _t2501 = v11451;
        uint _t2502 = v11452;
        uint _t2503 = v10867;
        uint _t2504 = 0u;
        uint _t2505 = v9753;
        uint _t2506 = v9930;
        v11478 = _t2501;
        v11479 = _t2502;
        v11480 = _t2503;
        v11481 = _t2504;
        v11482 = _t2505;
        v11483 = _t2506;
        _t332 = 11477u;
    }
    if (_t332 == 11477u)
    {
        uint v11484 = WaveReadLaneFirst(v11483);
        bool v11485 = IsHelperLane();
        uint v11486 = (v11485 ? v11483 : v11484);
        uint _t2507 = v11478;
        uint _t2508 = v11479;
        uint _t2509 = v11480;
        uint _t2510 = v11481;
        uint _t2511 = v11482;
        uint _t2512 = v11486;
        v11488 = _t2507;
        v11489 = _t2508;
        v11490 = _t2509;
        v11491 = _t2510;
        v11492 = _t2511;
        v11493 = _t2512;
        _t332 = 11487u;
    }
    if (_t332 == 11487u)
    {
        bool v11494 = (int(v11493) < int(0u));
        if (v11494) {
            _t332 = 11667u;
        } else {
            _t332 = 11495u;
        }
    }
    if (_t332 == 11495u)
    {
        uint v11496 = (v11493 + 2u);
        uint v11497 = (v11496 * 100u);
        uint v11498 = (v11497 + 16u);
        float v11505 = WaveReadLaneFirst(asfloat(h_t252_6));
        uint v11506 = asuint(v11505);
        uint v11507 = (v11506 >> 31u);
        bool v11508 = (v11507 != 0u);
        uint v11509 = (v11508 ? HEAP_VIEW_SLOT : v11506);
        uint v11510 = (v11506 << 4u);
        uint v11511 = min(v11509, NULL_SLOT);
        float v11519 = WaveReadLaneFirst(asfloat(h_t253_18));
        uint v11520 = asuint(v11519);
        uint v11521 = (v11508 ? v11510 : v11520);
        uint v11522 = (v11497 + v11521);
        bool v11523 = (v11522 < v11521);
        uint v11524 = (v11523 ? v11497 : v11522);
        uint v11525 = min(v11524, 2147483584u);
        float3 _cl79 = asfloat(h_ByteAddressBuffer(v11511).Load3(v11525));
        float v11527 = _cl79.x;
        uint v11528 = asuint(v11527);
        float v11535 = _cl79.y;
        uint v11536 = asuint(v11535);
        float v11543 = _cl79.z;
        uint v11544 = asuint(v11543);
        uint v11545 = (v11498 + v11521);
        bool v11546 = (v11545 < v11521);
        uint v11547 = (v11546 ? v11498 : v11545);
        uint v11548 = min(v11547, 2147483584u);
        float4 v11549 = float4(asfloat(h_ByteAddressBuffer(v11511).Load(v11548)), 0.0f, 0.0f, 0.0f);
        float v11550 = v11549.x;
        uint v11551 = asuint(v11550);
        uint v11552 = (v11497 + 32u);
        uint v11553 = (v11497 + 48u);
        uint v11554 = (v11552 + v11521);
        bool v11555 = (v11554 < v11521);
        uint v11556 = (v11555 ? v11552 : v11554);
        uint v11557 = min(v11556, 2147483584u);
        float4 v11558 = float4(asfloat(h_ByteAddressBuffer(v11511).Load(v11557)), 0.0f, 0.0f, 0.0f);
        float v11559 = v11558.x;
        uint v11560 = asuint(v11559);
        uint v11561 = (v11553 + v11521);
        bool v11562 = (v11561 < v11521);
        uint v11563 = (v11562 ? v11553 : v11561);
        uint v11564 = min(v11563, 2147483584u);
        float4 _cl80 = asfloat(h_ByteAddressBuffer(v11511).Load4(v11564));
        float v11566 = _cl80.x;
        uint v11567 = asuint(v11566);
        float v11575 = _cl80.y;
        uint v11576 = asuint(v11575);
        float v11583 = _cl80.z;
        uint v11584 = asuint(v11583);
        float v11591 = _cl80.w;
        uint v11592 = asuint(v11591);
        uint v11593 = (v11497 + 64u);
        uint v11594 = (v11593 + v11521);
        bool v11595 = (v11594 < v11521);
        uint v11596 = (v11595 ? v11593 : v11594);
        uint v11597 = min(v11596, 2147483584u);
        float4 _cl81 = asfloat(h_ByteAddressBuffer(v11511).Load4(v11597));
        float v11599 = _cl81.x;
        uint v11600 = asuint(v11599);
        float v11607 = _cl81.y;
        uint v11608 = asuint(v11607);
        float v11615 = _cl81.z;
        uint v11616 = asuint(v11615);
        float v11623 = _cl81.w;
        uint v11624 = asuint(v11623);
        uint v11625 = (v11497 + 80u);
        uint v11626 = (v11625 + v11521);
        bool v11627 = (v11626 < v11521);
        uint v11628 = (v11627 ? v11625 : v11626);
        uint v11629 = min(v11628, 2147483584u);
        float4 _cl82 = asfloat(h_ByteAddressBuffer(v11511).Load4(v11629));
        float v11631 = _cl82.x;
        uint v11632 = asuint(v11631);
        float v11638 = _cl82.y;
        uint v11639 = asuint(v11638);
        float v11646 = _cl82.z;
        uint v11647 = asuint(v11646);
        float v11654 = _cl82.w;
        uint v11655 = asuint(v11654);
        uint v11656 = (v11497 + 96u);
        uint v11657 = (v11656 + v11521);
        bool v11658 = (v11657 < v11521);
        uint v11659 = (v11658 ? v11656 : v11657);
        uint v11660 = min(v11659, 2147483584u);
        float4 v11661 = float4(asfloat(h_ByteAddressBuffer(v11511).Load(v11660)), 0.0f, 0.0f, 0.0f);
        float v11662 = v11661.x;
        uint v11663 = asuint(v11662);
        uint v11664 = (v11544 | v11528);
        bool v11665 = (v11664 != 0u);
        uint v11666 = (v11665 ? 4294967295u : 0u);
        uint _t2513 = v11528;
        uint _t2514 = v11536;
        uint _t2515 = v11544;
        uint _t2516 = v11639;
        uint _t2517 = v11647;
        uint _t2518 = v11655;
        uint _t2519 = v11663;
        uint _t2520 = v11551;
        uint _t2521 = v11576;
        uint _t2522 = v11584;
        uint _t2523 = v11592;
        uint _t2524 = v11600;
        uint _t2525 = v11608;
        uint _t2526 = v11616;
        uint _t2527 = v11624;
        uint _t2528 = v11632;
        uint _t2529 = v11567;
        uint _t2530 = v11560;
        uint _t2531 = v11666;
        v11669 = _t2513;
        v11670 = _t2514;
        v11671 = _t2515;
        v11672 = _t2516;
        v11673 = _t2517;
        v11674 = _t2518;
        v11675 = _t2519;
        v11676 = _t2520;
        v11677 = _t2521;
        v11678 = _t2522;
        v11679 = _t2523;
        v11680 = _t2524;
        v11681 = _t2525;
        v11682 = _t2526;
        v11683 = _t2527;
        v11684 = _t2528;
        v11685 = _t2529;
        v11686 = _t2530;
        v11687 = _t2531;
        _t332 = 11668u;
    }
    if (_t332 == 11667u)
    {
        uint _t2532 = v11488;
        uint _t2533 = v11489;
        uint _t2534 = v11490;
        uint _t2535 = v11453;
        uint _t2536 = 0u;
        uint _t2537 = v11491;
        uint _t2538 = 0u;
        uint _t2539 = v11492;
        uint _t2540 = v10871;
        uint _t2541 = v10872;
        uint _t2542 = v10873;
        uint _t2543 = v10874;
        uint _t2544 = v10875;
        uint _t2545 = v10876;
        uint _t2546 = v10877;
        uint _t2547 = v10878;
        uint _t2548 = v2516;
        uint _t2549 = v2517;
        uint _t2550 = 0u;
        v11669 = _t2532;
        v11670 = _t2533;
        v11671 = _t2534;
        v11672 = _t2535;
        v11673 = _t2536;
        v11674 = _t2537;
        v11675 = _t2538;
        v11676 = _t2539;
        v11677 = _t2540;
        v11678 = _t2541;
        v11679 = _t2542;
        v11680 = _t2543;
        v11681 = _t2544;
        v11682 = _t2545;
        v11683 = _t2546;
        v11684 = _t2547;
        v11685 = _t2548;
        v11686 = _t2549;
        v11687 = _t2550;
        _t332 = 11668u;
    }
    if (_t332 == 11668u)
    {
        bool v11688 = (4294967295u == v11687);
        if (v11688) {
            _t332 = 11690u;
        } else {
            _t332 = 11689u;
        }
    }
    if (_t332 == 11689u)
    {
        float _t2551 = v374;
        float _t2552 = v400;
        uint _t2553 = v2593;
        float _t2554 = v11454;
        float _t2555 = v1434;
        float _t2556 = v1435;
        float _t2557 = v1436;
        float _t2558 = v11455;
        float _t2559 = v11456;
        float _t2560 = 0.0f;
        float _t2561 = v233;
        float _t2562 = 0.0f;
        float _t2563 = 0.0f;
        float _t2564 = 1.0f;
        float _t2565 = 0.0f;
        float _t2566 = 0.0f;
        v13036 = _t2551;
        v13037 = _t2552;
        v13038 = _t2553;
        v13039 = _t2554;
        v13040 = _t2555;
        v13041 = _t2556;
        v13042 = _t2557;
        v13043 = _t2558;
        v13044 = _t2559;
        v13045 = _t2560;
        v13046 = _t2561;
        v13047 = _t2562;
        v13048 = _t2563;
        v13049 = _t2564;
        v13050 = _t2565;
        v13051 = _t2566;
        _t332 = 13035u;
    }
    if (_t332 == 11690u)
    {
        bool v11691 = (v11669 == 0u);
        if (v11691) {
            _t332 = 12249u;
        } else {
            _t332 = 11692u;
        }
    }
    if (_t332 == 11692u)
    {
        uint v11693 = (v11684 & 1048576u);
        bool v11694 = (v11693 == 0u);
        if (v11694) {
            _t332 = 11721u;
        } else {
            _t332 = 11695u;
        }
    }
    if (_t332 == 11695u)
    {
        uint v11696 = (v11669 >> 24u);
        float v11697 = float(v11696);
        uint v11698 = (v11669 & 255u);
        float v11699 = float(v11698);
        uint v11700 = (v11669 >> 8u);
        uint v11701 = (v11700 & 255u);
        float v11702 = float(v11701);
        uint v11703 = (v11669 >> 16u);
        uint v11704 = (v11703 & 255u);
        float v11705 = float(v11704);
        float v11708 = (0.00392156886f * v11697);
        float v11711 = (0.00392156886f * v11699);
        uint v11712 = asuint(v11711);
        float v11715 = (0.00392156886f * v11702);
        uint v11716 = asuint(v11715);
        float v11719 = (0.00392156886f * v11705);
        uint v11720 = asuint(v11719);
        uint _t2567 = v11712;
        uint _t2568 = v11716;
        uint _t2569 = v11720;
        float _t2570 = v11708;
        v11738 = _t2567;
        v11739 = _t2568;
        v11740 = _t2569;
        v11741 = _t2570;
        _t332 = 11737u;
    }
    if (_t332 == 11721u)
    {
        uint v11722 = (v11669 << 5u);
        uint v11723 = (v11722 >> 5u);
        uint v11724 = min(v11723, TITLE_LIMIT);
        float4 v11729 = h_Texture2D_float4(v11724).Sample(heap_samp(80u), float2(v177, v178));
        float v11730 = v11729.x;
        uint v11731 = asuint(v11730);
        float v11732 = v11729.y;
        uint v11733 = asuint(v11732);
        float v11734 = v11729.z;
        uint v11735 = asuint(v11734);
        float v11736 = v11729.w;
        uint _t2571 = v11731;
        uint _t2572 = v11733;
        uint _t2573 = v11735;
        float _t2574 = v11736;
        v11738 = _t2571;
        v11739 = _t2572;
        v11740 = _t2573;
        v11741 = _t2574;
        _t332 = 11737u;
    }
    if (_t332 == 11737u)
    {
        uint v11742 = (v11686 >> 24u);
        float v11743 = float(v11742);
        float v11746 = (0.00392156886f * v11741);
        uint v11747 = (v11684 & 4096u);
        bool v11748 = (v11747 != 0u);
        v11753 = (v11746 * v11743);
        v11754 = asuint(v11753);
        if (v11748) {
            _t332 = 12248u;
        } else {
            _t332 = 11755u;
        }
    }
    if (_t332 == 11755u)
    {
        bool v11756 = (v11678 < 16777216u);
        if (v11756) {
            _t332 = 11849u;
        } else {
            _t332 = 11757u;
        }
    }
    if (_t332 == 11757u)
    {
        uint v11758 = (v11678 & 255u);
        v11759 = float(v11758);
        uint v11760 = (v11678 >> 8u);
        uint v11761 = (v11760 & 255u);
        v11762 = float(v11761);
        uint v11763 = (v11678 >> 16u);
        uint v11764 = (v11763 & 255u);
        v11765 = float(v11764);
        uint v11766 = (v11678 >> 24u);
        v11767 = float(v11766);
        v11768 = asfloat(v11739);
        v11769 = (0.5f > v11768);
        if (v11769) {
            _t332 = 11771u;
        } else {
            _t332 = 11770u;
        }
    }
    if (_t332 == 11770u)
    {
        float _t2575 = v11759;
        float _t2576 = v11762;
        float _t2577 = v11765;
        uint _t2578 = v11738;
        uint _t2579 = v11740;
        uint _t2580 = v11739;
        uint _t2581 = v11457;
        v11792 = _t2575;
        v11793 = _t2576;
        v11794 = _t2577;
        v11795 = _t2578;
        v11796 = _t2579;
        v11797 = _t2580;
        v11798 = _t2581;
        _t332 = 11791u;
    }
    if (_t332 == 11771u)
    {
        uint v11772 = (v11677 & 255u);
        float v11773 = float(v11772);
        uint v11774 = (v11677 >> 8u);
        uint v11775 = (v11774 & 255u);
        float v11776 = float(v11775);
        uint v11777 = (v11677 >> 16u);
        uint v11778 = (v11777 & 255u);
        float v11779 = float(v11778);
        float v11780 = (v11768 + v11768);
        uint v11781 = asuint(v11780);
        float v11782 = (v11759 - v11773);
        float v11783 = (v11762 - v11776);
        float v11784 = (v11765 - v11779);
        float v11785 = mad(v11782, v11780, v11773);
        uint v11786 = asuint(v11785);
        float v11787 = mad(v11783, v11780, v11776);
        uint v11788 = asuint(v11787);
        float v11789 = mad(v11784, v11780, v11779);
        uint v11790 = asuint(v11789);
        float _t2582 = v11782;
        float _t2583 = v11783;
        float _t2584 = v11784;
        uint _t2585 = v11786;
        uint _t2586 = v11788;
        uint _t2587 = v11790;
        uint _t2588 = v11781;
        v11792 = _t2582;
        v11793 = _t2583;
        v11794 = _t2584;
        v11795 = _t2585;
        v11796 = _t2586;
        v11797 = _t2587;
        v11798 = _t2588;
        _t332 = 11791u;
    }
    if (_t332 == 11791u)
    {
        if (v11769) {
            _t332 = 11820u;
        } else {
            _t332 = 11799u;
        }
    }
    if (_t332 == 11799u)
    {
        uint v11800 = (v11679 >> 16u);
        uint v11801 = (v11800 & 255u);
        float v11802 = float(v11801);
        uint v11803 = (v11679 >> 8u);
        uint v11804 = (v11803 & 255u);
        float v11805 = float(v11804);
        uint v11806 = (v11679 & 255u);
        float v11807 = float(v11806);
        float v11808 = (v11768 + -0.5f);
        float v11809 = (v11808 * 2.0f);
        uint v11810 = asuint(v11809);
        float v11811 = (v11802 - v11794);
        float v11812 = (v11805 - v11793);
        float v11813 = (v11807 - v11792);
        float v11814 = mad(v11811, v11809, v11794);
        uint v11815 = asuint(v11814);
        float v11816 = mad(v11812, v11809, v11793);
        uint v11817 = asuint(v11816);
        float v11818 = mad(v11813, v11809, v11792);
        uint v11819 = asuint(v11818);
        uint _t2589 = v11819;
        uint _t2590 = v11817;
        uint _t2591 = v11815;
        uint _t2592 = v11810;
        v11822 = _t2589;
        v11823 = _t2590;
        v11824 = _t2591;
        v11825 = _t2592;
        _t332 = 11821u;
    }
    if (_t332 == 11820u)
    {
        uint _t2593 = v11795;
        uint _t2594 = v11796;
        uint _t2595 = v11797;
        uint _t2596 = v11798;
        v11822 = _t2593;
        v11823 = _t2594;
        v11824 = _t2595;
        v11825 = _t2596;
        _t332 = 11821u;
    }
    if (_t332 == 11821u)
    {
        float v11826 = asfloat(v11824);
        float v11827 = (0.00392156886f * v11826);
        float v11828 = (0.00392156886f * v11767);
        float v11829 = asfloat(v11823);
        float v11830 = (0.00392156886f * v11829);
        float v11831 = asfloat(v11822);
        float v11832 = (0.00392156886f * v11831);
        float v11837 = (v11827 * v11828);
        uint v11838 = asuint(v11837);
        float v11842 = (v11830 * v11828);
        uint v11843 = asuint(v11842);
        float v11847 = (v11832 * v11828);
        uint v11848 = asuint(v11847);
        float _t2597 = v11837;
        uint _t2598 = v11754;
        float _t2599 = v11842;
        float _t2600 = v11847;
        uint _t2601 = v11848;
        uint _t2602 = v11838;
        uint _t2603 = v11843;
        uint _t2604 = v11825;
        v11851 = _t2597;
        v11852 = _t2598;
        v11853 = _t2599;
        v11854 = _t2600;
        v11855 = _t2601;
        v11856 = _t2602;
        v11857 = _t2603;
        v11858 = _t2604;
        _t332 = 11850u;
    }
    if (_t332 == 11849u)
    {
        float _t2605 = 0.0f;
        uint _t2606 = 0u;
        float _t2607 = 0.0f;
        float _t2608 = 0.0f;
        uint _t2609 = v11738;
        uint _t2610 = v11740;
        uint _t2611 = v11739;
        uint _t2612 = v11457;
        v11851 = _t2605;
        v11852 = _t2606;
        v11853 = _t2607;
        v11854 = _t2608;
        v11855 = _t2609;
        v11856 = _t2610;
        v11857 = _t2611;
        v11858 = _t2612;
        _t332 = 11850u;
    }
    if (_t332 == 11850u)
    {
        bool v11859 = (v11682 < 16777216u);
        if (v11859) {
            _t332 = 11974u;
        } else {
            _t332 = 11860u;
        }
    }
    if (_t332 == 11860u)
    {
        uint v11861 = (v11682 & 255u);
        v11862 = float(v11861);
        uint v11863 = (v11682 >> 8u);
        uint v11864 = (v11863 & 255u);
        v11865 = float(v11864);
        uint v11866 = (v11682 >> 16u);
        uint v11867 = (v11866 & 255u);
        v11868 = float(v11867);
        uint v11869 = (v11682 >> 24u);
        v11870 = float(v11869);
        v11871 = asfloat(v11739);
        v11872 = (0.5f > v11871);
        if (v11872) {
            _t332 = 11874u;
        } else {
            _t332 = 11873u;
        }
    }
    if (_t332 == 11873u)
    {
        float _t2613 = v11862;
        float _t2614 = v11865;
        float _t2615 = v11868;
        uint _t2616 = v11458;
        float _t2617 = v11459;
        float _t2618 = v11460;
        v11892 = _t2613;
        v11893 = _t2614;
        v11894 = _t2615;
        v11895 = _t2616;
        v11896 = _t2617;
        v11897 = _t2618;
        _t332 = 11891u;
    }
    if (_t332 == 11874u)
    {
        uint v11875 = (v11681 & 255u);
        float v11876 = float(v11875);
        uint v11877 = (v11681 >> 8u);
        uint v11878 = (v11877 & 255u);
        float v11879 = float(v11878);
        uint v11880 = (v11681 >> 16u);
        uint v11881 = (v11880 & 255u);
        float v11882 = float(v11881);
        float v11883 = (v11871 + v11871);
        float v11884 = (v11862 - v11876);
        float v11885 = (v11865 - v11879);
        float v11886 = (v11868 - v11882);
        float v11887 = mad(v11884, v11883, v11876);
        uint v11888 = asuint(v11887);
        float v11889 = mad(v11885, v11883, v11879);
        float v11890 = mad(v11886, v11883, v11882);
        float _t2619 = v11884;
        float _t2620 = v11885;
        float _t2621 = v11886;
        uint _t2622 = v11888;
        float _t2623 = v11889;
        float _t2624 = v11890;
        v11892 = _t2619;
        v11893 = _t2620;
        v11894 = _t2621;
        v11895 = _t2622;
        v11896 = _t2623;
        v11897 = _t2624;
        _t332 = 11891u;
    }
    if (_t332 == 11891u)
    {
        if (v11872) {
            _t332 = 11916u;
        } else {
            _t332 = 11898u;
        }
    }
    if (_t332 == 11898u)
    {
        uint v11899 = (v11683 >> 16u);
        uint v11900 = (v11899 & 255u);
        float v11901 = float(v11900);
        uint v11902 = (v11683 >> 8u);
        uint v11903 = (v11902 & 255u);
        float v11904 = float(v11903);
        uint v11905 = (v11683 & 255u);
        float v11906 = float(v11905);
        float v11907 = (v11871 + -0.5f);
        float v11908 = (v11907 * 2.0f);
        float v11909 = (v11901 - v11894);
        float v11910 = (v11904 - v11893);
        float v11911 = (v11906 - v11892);
        float v11912 = mad(v11909, v11908, v11894);
        float v11913 = mad(v11910, v11908, v11893);
        float v11914 = mad(v11911, v11908, v11892);
        uint v11915 = asuint(v11914);
        uint _t2625 = v11915;
        float _t2626 = v11913;
        float _t2627 = v11912;
        v11918 = _t2625;
        v11919 = _t2626;
        v11920 = _t2627;
        _t332 = 11917u;
    }
    if (_t332 == 11916u)
    {
        uint _t2628 = v11895;
        float _t2629 = v11896;
        float _t2630 = v11897;
        v11918 = _t2628;
        v11919 = _t2629;
        v11920 = _t2630;
        _t332 = 11917u;
    }
    if (_t332 == 11917u)
    {
        float v11921 = (0.00392156886f * v11870);
        float v11922 = (0.00392156886f * v11919);
        float v11923 = (0.00392156886f * v11920);
        float v11924 = asfloat(v11918);
        float v11925 = (0.00392156886f * v11924);
        v11926 = asuint(v11925);
        float v11927 = asfloat(v11852);
        float v11928 = asfloat(v11738);
        float v11935 = max(v11927, v11928);
        float v11941 = (v11921 * v11928);
        v11942 = asuint(v11941);
        float v11943 = (asfloat(0x80000000u) - v11921);
        v11944 = mad(v11943, v11928, 1.0f);
        v11950 = min(v11935, v11753);
        v11951 = asuint(v11950);
        float v11952 = (v11923 * v11941);
        bool v11953 = (v11923 == 0.0f);
        bool v11954 = (v11941 == 0.0f);
        bool v11955 = (v11953 || v11954);
        float v11956 = (v11955 ? 0.0f : v11952);
        float v11957 = (v11922 * v11941);
        bool v11958 = (v11922 == 0.0f);
        bool v11959 = (v11958 || v11954);
        float v11960 = (v11959 ? 0.0f : v11957);
        float v11964 = (v11941 * v11925);
        v11965 = mad(v11944, v11851, v11956);
        v11966 = asuint(v11965);
        v11967 = mad(v11944, v11853, v11960);
        v11968 = asuint(v11967);
        v11969 = mad(v11944, v11854, v11964);
        v11970 = asuint(v11969);
        bool v11971 = (v11673 < 16777216u);
        if (v11971) {
            _t332 = 11973u;
        } else {
            _t332 = 11972u;
        }
    }
    if (_t332 == 11972u)
    {
        float _t2631 = v11965;
        uint _t2632 = v11951;
        float _t2633 = v11967;
        float _t2634 = v11969;
        uint _t2635 = v11942;
        uint _t2636 = v11926;
        float _t2637 = v11944;
        v11978 = _t2631;
        v11979 = _t2632;
        v11980 = _t2633;
        v11981 = _t2634;
        v11982 = _t2635;
        v11983 = _t2636;
        v11984 = _t2637;
        _t332 = 11977u;
    }
    if (_t332 == 11973u)
    {
        float _t2638 = v11950;
        uint _t2639 = v11970;
        uint _t2640 = v11966;
        uint _t2641 = v11968;
        v12097 = _t2638;
        v12098 = _t2639;
        v12099 = _t2640;
        v12100 = _t2641;
        _t332 = 12096u;
    }
    if (_t332 == 11974u)
    {
        bool v11975 = (v11673 < 16777216u);
        if (v11975) {
            _t332 = 12095u;
        } else {
            _t332 = 11976u;
        }
    }
    if (_t332 == 11976u)
    {
        float _t2642 = v11851;
        uint _t2643 = v11852;
        float _t2644 = v11853;
        float _t2645 = v11854;
        uint _t2646 = v11858;
        uint _t2647 = v11458;
        float _t2648 = v11459;
        v11978 = _t2642;
        v11979 = _t2643;
        v11980 = _t2644;
        v11981 = _t2645;
        v11982 = _t2646;
        v11983 = _t2647;
        v11984 = _t2648;
        _t332 = 11977u;
    }
    if (_t332 == 11977u)
    {
        uint v11985 = (v11673 & 255u);
        v11986 = float(v11985);
        uint v11987 = (v11673 >> 8u);
        uint v11988 = (v11987 & 255u);
        v11989 = float(v11988);
        uint v11990 = (v11673 >> 16u);
        uint v11991 = (v11990 & 255u);
        v11992 = float(v11991);
        uint v11993 = (v11673 >> 24u);
        v11994 = float(v11993);
        v11995 = asfloat(v11739);
        v11996 = (0.5f > v11995);
        if (v11996) {
            _t332 = 11998u;
        } else {
            _t332 = 11997u;
        }
    }
    if (_t332 == 11997u)
    {
        float _t2649 = v11986;
        float _t2650 = v11989;
        float _t2651 = v11992;
        uint _t2652 = v11982;
        uint _t2653 = v11983;
        float _t2654 = v11984;
        v12017 = _t2649;
        v12018 = _t2650;
        v12019 = _t2651;
        v12020 = _t2652;
        v12021 = _t2653;
        v12022 = _t2654;
        _t332 = 12016u;
    }
    if (_t332 == 11998u)
    {
        uint v11999 = (v11672 & 255u);
        float v12000 = float(v11999);
        uint v12001 = (v11672 >> 8u);
        uint v12002 = (v12001 & 255u);
        float v12003 = float(v12002);
        uint v12004 = (v11672 >> 16u);
        uint v12005 = (v12004 & 255u);
        float v12006 = float(v12005);
        float v12007 = (v11995 + v11995);
        float v12008 = (v11986 - v12000);
        float v12009 = (v11989 - v12003);
        float v12010 = (v11992 - v12006);
        float v12011 = mad(v12008, v12007, v12000);
        float v12012 = mad(v12009, v12007, v12003);
        uint v12013 = asuint(v12012);
        float v12014 = mad(v12010, v12007, v12006);
        uint v12015 = asuint(v12014);
        float _t2655 = v12008;
        float _t2656 = v12009;
        float _t2657 = v12010;
        uint _t2658 = v12015;
        uint _t2659 = v12013;
        float _t2660 = v12011;
        v12017 = _t2655;
        v12018 = _t2656;
        v12019 = _t2657;
        v12020 = _t2658;
        v12021 = _t2659;
        v12022 = _t2660;
        _t332 = 12016u;
    }
    if (_t332 == 12016u)
    {
        if (v11996) {
            _t332 = 12042u;
        } else {
            _t332 = 12023u;
        }
    }
    if (_t332 == 12023u)
    {
        uint v12024 = (v11674 >> 16u);
        uint v12025 = (v12024 & 255u);
        float v12026 = float(v12025);
        uint v12027 = (v11674 >> 8u);
        uint v12028 = (v12027 & 255u);
        float v12029 = float(v12028);
        uint v12030 = (v11674 & 255u);
        float v12031 = float(v12030);
        float v12032 = (v11995 + -0.5f);
        float v12033 = (v12032 * 2.0f);
        float v12034 = (v12026 - v12019);
        float v12035 = (v12029 - v12018);
        float v12036 = (v12031 - v12017);
        float v12037 = mad(v12034, v12033, v12019);
        uint v12038 = asuint(v12037);
        float v12039 = mad(v12035, v12033, v12018);
        uint v12040 = asuint(v12039);
        float v12041 = mad(v12036, v12033, v12017);
        uint _t2661 = v12038;
        uint _t2662 = v12040;
        float _t2663 = v12041;
        v12044 = _t2661;
        v12045 = _t2662;
        v12046 = _t2663;
        _t332 = 12043u;
    }
    if (_t332 == 12042u)
    {
        uint _t2664 = v12020;
        uint _t2665 = v12021;
        float _t2666 = v12022;
        v12044 = _t2664;
        v12045 = _t2665;
        v12046 = _t2666;
        _t332 = 12043u;
    }
    if (_t332 == 12043u)
    {
        float v12047 = (0.00392156886f * v11994);
        float v12048 = (0.00392156886f * v12046);
        float v12049 = asfloat(v12045);
        float v12050 = (0.00392156886f * v12049);
        float v12051 = asfloat(v12044);
        float v12052 = (0.00392156886f * v12051);
        float v12053 = asfloat(v11979);
        float v12054 = asfloat(v11740);
        float v12061 = max(v12053, v12054);
        float v12067 = (v12047 * v12054);
        float v12068 = (asfloat(0x80000000u) - v12047);
        float v12069 = mad(v12068, v12054, 1.0f);
        float v12070 = (v12067 * v12048);
        bool v12071 = (v12067 == 0.0f);
        bool v12072 = (v12048 == 0.0f);
        bool v12073 = (v12071 || v12072);
        float v12074 = (v12073 ? 0.0f : v12070);
        float v12078 = (v12050 * v12067);
        float v12082 = (v12052 * v12067);
        float v12083 = mad(v12069, v11981, v12074);
        uint v12084 = asuint(v12083);
        float v12085 = mad(v12069, v11980, v12078);
        uint v12086 = asuint(v12085);
        float v12087 = mad(v12069, v11978, v12082);
        uint v12088 = asuint(v12087);
        float v12094 = min(v12061, v11753);
        float _t2667 = v12094;
        uint _t2668 = v12084;
        uint _t2669 = v12088;
        uint _t2670 = v12086;
        v12097 = _t2667;
        v12098 = _t2668;
        v12099 = _t2669;
        v12100 = _t2670;
        _t332 = 12096u;
    }
    if (_t332 == 12095u)
    {
        float _t2671 = v11753;
        uint _t2672 = v11855;
        uint _t2673 = v11856;
        uint _t2674 = v11857;
        v12097 = _t2671;
        v12098 = _t2672;
        v12099 = _t2673;
        v12100 = _t2674;
        _t332 = 12096u;
    }
    if (_t332 == 12096u)
    {
        v12101 = asfloat(v11680);
        bool v12102 = (v12101 == 1.0f);
        if (v12102) {
            _t332 = 12193u;
        } else {
            _t332 = 12103u;
        }
    }
    if (_t332 == 12103u)
    {
        float v12104 = asfloat(v12100);
        float v12105 = asfloat(v12099);
        float v12112 = max(v12104, v12105);
        float v12116 = min(v12104, v12105);
        bool v12118 = (v12104 < v12105);
        float v12119 = asfloat(v12098);
        float v12125 = min(v12119, v12112);
        float v12130 = max(v12119, v12112);
        float v12131 = (v12118 ? -1.0f : 0.0f);
        float v12132 = (v12118 ? 0.666666687f : -0.333333343f);
        float v12138 = min(v12125, v12116);
        bool v12139 = (v12119 < v12112);
        float v12140 = (v12125 - v12116);
        float v12141 = (v12130 - v12138);
        float v12142 = (v12139 ? v12132 : v12131);
        float v12143 = (1.00000001e-10f + v12130);
        float v12144 = mad(6.0f, v12141, 1.00000001e-10f);
        float v12145 = (1.0f / v12143);
        float v12146 = (1.0f / v12144);
        float v12147 = (v12141 * v12145);
        bool v12148 = (v12141 == 0.0f);
        bool v12149 = (v12145 == 0.0f);
        bool v12150 = (v12148 || v12149);
        float v12151 = (v12150 ? 0.0f : v12147);
        float v12152 = mad(v12140, v12146, v12142);
        float v12153 = (v12101 * v12151);
        bool v12154 = (v12101 == 0.0f);
        bool v12155 = (v12151 == 0.0f);
        bool v12156 = (v12154 || v12155);
        float v12157 = (v12156 ? 0.0f : v12153);
        float v12158 = abs(v12152);
        float v12159 = mad(v12158, 6.0f, -3.0f);
        float v12160 = mad(6.0f, v12158, -2.0f);
        float v12161 = mad(6.0f, v12158, -4.0f);
        float v12162 = abs(v12159);
        float v12163 = (v12162 + -1.0f);
        float v12164 = saturate(v12163);
        float v12165 = abs(v12160);
        float v12166 = (2.0f - v12165);
        float v12167 = saturate(v12166);
        float v12168 = abs(v12161);
        float v12169 = (2.0f - v12168);
        float v12170 = saturate(v12169);
        float v12171 = (-1.0f + v12164);
        float v12172 = (-1.0f + v12167);
        float v12173 = (-1.0f + v12170);
        float v12174 = mad(v12171, v12157, 1.0f);
        float v12175 = mad(v12172, v12157, 1.0f);
        float v12176 = mad(v12173, v12157, 1.0f);
        float v12177 = (v12174 * v12130);
        bool v12178 = (v12174 == 0.0f);
        bool v12179 = (v12130 == 0.0f);
        bool v12180 = (v12178 || v12179);
        float v12181 = (v12180 ? 0.0f : v12177);
        uint v12182 = asuint(v12181);
        float v12183 = (v12175 * v12130);
        bool v12184 = (v12175 == 0.0f);
        bool v12185 = (v12184 || v12179);
        float v12186 = (v12185 ? 0.0f : v12183);
        uint v12187 = asuint(v12186);
        float v12188 = (v12176 * v12130);
        bool v12189 = (v12176 == 0.0f);
        bool v12190 = (v12189 || v12179);
        float v12191 = (v12190 ? 0.0f : v12188);
        uint v12192 = asuint(v12191);
        uint _t2675 = v12182;
        uint _t2676 = v12192;
        uint _t2677 = v12187;
        v12195 = _t2675;
        v12196 = _t2676;
        v12197 = _t2677;
        _t332 = 12194u;
    }
    if (_t332 == 12193u)
    {
        uint _t2678 = v12098;
        uint _t2679 = v12099;
        uint _t2680 = v12100;
        v12195 = _t2678;
        v12196 = _t2679;
        v12197 = _t2680;
        _t332 = 12194u;
    }
    if (_t332 == 12194u)
    {
        uint v12198 = (v11675 >> 8u);
        uint v12199 = (v12198 & 255u);
        float v12200 = float(v12199);
        uint v12201 = (v11684 & 65536u);
        float v12202 = (1.0f - v12097);
        bool v12203 = (v12201 == 0u);
        float v12206 = (0.00392156886f * v12200);
        float v12207 = mad(-0.00392156886f, v12200, 1.0f);
        float v12208 = mad(v12206, v11456, v12207);
        float v12209 = mad(v12206, v11455, v12207);
        float v12210 = mad(v12206, v11454, v12207);
        float v12211 = asfloat(v12195);
        float v12212 = (v12211 * v12208);
        bool v12213 = (v12211 == 0.0f);
        bool v12214 = (v12208 == 0.0f);
        bool v12215 = (v12213 || v12214);
        float v12216 = (v12215 ? 0.0f : v12212);
        float v12217 = asfloat(v12197);
        float v12218 = (v12217 * v12209);
        bool v12219 = (v12217 == 0.0f);
        bool v12220 = (v12209 == 0.0f);
        bool v12221 = (v12219 || v12220);
        float v12222 = (v12221 ? 0.0f : v12218);
        float v12223 = asfloat(v12196);
        float v12224 = (v12223 * v12210);
        bool v12225 = (v12223 == 0.0f);
        bool v12226 = (v12210 == 0.0f);
        bool v12227 = (v12225 || v12226);
        float v12228 = (v12227 ? 0.0f : v12224);
        float v12229 = (v12216 * v12097);
        bool v12230 = (v12216 == 0.0f);
        bool v12231 = (v12097 == 0.0f);
        bool v12232 = (v12230 || v12231);
        float v12233 = (v12232 ? 0.0f : v12229);
        float v12234 = (v12222 * v12097);
        bool v12235 = (v12222 == 0.0f);
        bool v12236 = (v12235 || v12231);
        float v12237 = (v12236 ? 0.0f : v12234);
        float v12238 = (v12228 * v12097);
        bool v12239 = (v12228 == 0.0f);
        bool v12240 = (v12239 || v12231);
        float v12241 = (v12240 ? 0.0f : v12238);
        float v12242 = (v12203 ? v12233 : v12216);
        float v12243 = mad(v12202, v11456, v12242);
        float v12244 = (v12203 ? v12237 : v12222);
        float v12245 = mad(v12202, v11455, v12244);
        float v12246 = (v12203 ? v12241 : v12228);
        float v12247 = mad(v12202, v11454, v12246);
        float _t2681 = v12247;
        float _t2682 = v12245;
        float _t2683 = v12243;
        float _t2684 = v12097;
        v12251 = _t2681;
        v12252 = _t2682;
        v12253 = _t2683;
        v12254 = _t2684;
        _t332 = 12250u;
    }
    if (_t332 == 12248u)
    {
        float _t2685 = v11454;
        float _t2686 = v11455;
        float _t2687 = v11456;
        float _t2688 = v11753;
        v12251 = _t2685;
        v12252 = _t2686;
        v12253 = _t2687;
        v12254 = _t2688;
        _t332 = 12250u;
    }
    if (_t332 == 12249u)
    {
        float _t2689 = v11454;
        float _t2690 = v11455;
        float _t2691 = v11456;
        float _t2692 = 0.0f;
        v12251 = _t2689;
        v12252 = _t2690;
        v12253 = _t2691;
        v12254 = _t2692;
        _t332 = 12250u;
    }
    if (_t332 == 12250u)
    {
        v12255 = (0.0f < v12254);
        v12256 = (v11670 != 0u);
        v12257 = (!(0.0f < v12254));
        bool v12258 = (v12256 ? v12257 : true);
        if (v12258) {
            _t332 = 12324u;
        } else {
            _t332 = 12259u;
        }
    }
    if (_t332 == 12259u)
    {
        uint v12260 = (v11684 & 2097152u);
        bool v12261 = (v12260 == 0u);
        if (v12261) {
            _t332 = 12274u;
        } else {
            _t332 = 12262u;
        }
    }
    if (_t332 == 12262u)
    {
        uint v12263 = (v11670 & 255u);
        float v12264 = float(v12263);
        uint v12265 = (v11670 >> 8u);
        uint v12266 = (v12265 & 255u);
        float v12267 = float(v12266);
        float v12270 = (0.00392156886f * v12264);
        float v12273 = (0.00392156886f * v12267);
        float _t2693 = v12270;
        float _t2694 = v12273;
        v12286 = _t2693;
        v12287 = _t2694;
        _t332 = 12285u;
    }
    if (_t332 == 12274u)
    {
        uint v12275 = (v11670 << 5u);
        uint v12276 = (v12275 >> 5u);
        uint v12277 = min(v12276, TITLE_LIMIT);
        float4 v12282 = h_Texture2D_float4(v12277).Sample(s2, float2(v177, v178));
        float v12283 = v12282.x;
        float v12284 = v12282.y;
        float _t2695 = v12283;
        float _t2696 = v12284;
        v12286 = _t2695;
        v12287 = _t2696;
        _t332 = 12285u;
    }
    if (_t332 == 12285u)
    {
        float v12288 = (1.0f - v12254);
        uint v12289 = (v11684 >> 15u);
        uint v12290 = (1u & v12289);
        float v12294 = (v233 * v12288);
        bool v12295 = (v12290 == 1u);
        bool v12296 = (v12256 && v12255);
        bool v12297 = (v12295 && v12296);
        v12298 = (v12297 ? v12294 : v233);
        uint v12299 = (v11684 & 512u);
        bool v12300 = (v12299 == 0u);
        if (v12300) {
            _t332 = 12308u;
        } else {
            _t332 = 12301u;
        }
    }
    if (_t332 == 12301u)
    {
        float v12302 = (v420 - v1435);
        float v12303 = (v416 - v1436);
        float v12304 = (v428 - v1434);
        float v12305 = mad(v12254, v12302, v1435);
        float v12306 = mad(v12254, v12303, v1436);
        float v12307 = mad(v12254, v12304, v1434);
        float _t2697 = v12307;
        float _t2698 = v12305;
        float _t2699 = v12306;
        v12310 = _t2697;
        v12311 = _t2698;
        v12312 = _t2699;
        _t332 = 12309u;
    }
    if (_t332 == 12308u)
    {
        float _t2700 = v1434;
        float _t2701 = v1435;
        float _t2702 = v1436;
        v12310 = _t2700;
        v12311 = _t2701;
        v12312 = _t2702;
        _t332 = 12309u;
    }
    if (_t332 == 12309u)
    {
        float v12313 = mad(v12286, 2.0f, -1.0f);
        float v12314 = mad(v12287, 2.0f, -1.0f);
        float v12319 = (v12313 * v12254);
        float v12323 = (v12314 * v12254);
        float _t2703 = v12310;
        float _t2704 = v12311;
        float _t2705 = v12312;
        float _t2706 = v12298;
        float _t2707 = v12323;
        float _t2708 = v12319;
        v12326 = _t2703;
        v12327 = _t2704;
        v12328 = _t2705;
        v12329 = _t2706;
        v12330 = _t2707;
        v12331 = _t2708;
        _t332 = 12325u;
    }
    if (_t332 == 12324u)
    {
        float _t2709 = v1434;
        float _t2710 = v1435;
        float _t2711 = v1436;
        float _t2712 = v233;
        float _t2713 = 0.0f;
        float _t2714 = 0.0f;
        v12326 = _t2709;
        v12327 = _t2710;
        v12328 = _t2711;
        v12329 = _t2712;
        v12330 = _t2713;
        v12331 = _t2714;
        _t332 = 12325u;
    }
    if (_t332 == 12325u)
    {
        bool v12332 = (v11671 == 0u);
        if (v12332) {
            _t332 = 12384u;
        } else {
            _t332 = 12333u;
        }
    }
    if (_t332 == 12333u)
    {
        uint v12334 = (v11684 & 4194304u);
        bool v12335 = (v12334 == 0u);
        if (v12335) {
            _t332 = 12354u;
        } else {
            _t332 = 12336u;
        }
    }
    if (_t332 == 12336u)
    {
        uint v12337 = (v11671 & 255u);
        float v12338 = float(v12337);
        uint v12339 = (v11671 >> 8u);
        uint v12340 = (v12339 & 255u);
        float v12341 = float(v12340);
        uint v12342 = (v11671 >> 16u);
        uint v12343 = (v12342 & 255u);
        float v12344 = float(v12343);
        float v12347 = (0.00392156886f * v12338);
        float v12350 = (0.00392156886f * v12341);
        float v12353 = (0.00392156886f * v12344);
        float _t2715 = v12347;
        float _t2716 = v12350;
        float _t2717 = v12353;
        v12367 = _t2715;
        v12368 = _t2716;
        v12369 = _t2717;
        _t332 = 12366u;
    }
    if (_t332 == 12354u)
    {
        uint v12355 = (v11671 << 5u);
        uint v12356 = (v12355 >> 5u);
        uint v12357 = min(v12356, TITLE_LIMIT);
        float4 v12362 = h_Texture2D_float4(v12357).Sample(s2, float2(v177, v178));
        float v12363 = v12362.x;
        float v12364 = v12362.y;
        float v12365 = v12362.z;
        float _t2718 = v12363;
        float _t2719 = v12364;
        float _t2720 = v12365;
        v12367 = _t2718;
        v12368 = _t2719;
        v12369 = _t2720;
        _t332 = 12366u;
    }
    if (_t332 == 12366u)
    {
        float v12370 = (1.0f - v12254);
        float v12375 = (v12367 * v12254);
        float v12380 = (v12370 * v374);
        float v12381 = mad(v12369, v12254, v12370);
        uint v12382 = asuint(v12381);
        float v12383 = mad(v12368, v12254, v12380);
        float _t2721 = v12383;
        uint _t2722 = v12382;
        float _t2723 = v12375;
        v12386 = _t2721;
        v12387 = _t2722;
        v12388 = _t2723;
        _t332 = 12385u;
    }
    if (_t332 == 12384u)
    {
        float _t2724 = v374;
        uint _t2725 = 1065353216u;
        float _t2726 = 0.0f;
        v12386 = _t2724;
        v12387 = _t2725;
        v12388 = _t2726;
        _t332 = 12385u;
    }
    if (_t332 == 12385u)
    {
        v12389 = (v11676 != 0u);
        bool v12390 = (v12389 ? v12257 : true);
        if (v12390) {
            _t332 = 13017u;
        } else {
            _t332 = 12391u;
        }
    }
    if (_t332 == 12391u)
    {
        uint v12392 = (v11684 & 16777216u);
        bool v12393 = (v12392 == 0u);
        if (v12393) {
            _t332 = 12412u;
        } else {
            _t332 = 12394u;
        }
    }
    if (_t332 == 12394u)
    {
        uint v12395 = (v11676 & 255u);
        float v12396 = float(v12395);
        uint v12397 = (v11676 >> 8u);
        uint v12398 = (v12397 & 255u);
        float v12399 = float(v12398);
        uint v12400 = (v11676 >> 16u);
        uint v12401 = (v12400 & 255u);
        float v12402 = float(v12401);
        float v12405 = (0.00392156886f * v12396);
        float v12408 = (0.00392156886f * v12399);
        float v12411 = (0.00392156886f * v12402);
        float _t2727 = v12405;
        float _t2728 = v12408;
        float _t2729 = v12411;
        v12425 = _t2727;
        v12426 = _t2728;
        v12427 = _t2729;
        _t332 = 12424u;
    }
    if (_t332 == 12412u)
    {
        uint v12413 = (v11676 << 5u);
        uint v12414 = (v12413 >> 5u);
        uint v12415 = min(v12414, TITLE_LIMIT);
        float4 v12420 = h_Texture2D_float4(v12415).Sample(s2, float2(v177, v178));
        float v12421 = v12420.x;
        float v12422 = v12420.y;
        float v12423 = v12420.z;
        float _t2730 = v12421;
        float _t2731 = v12422;
        float _t2732 = v12423;
        v12425 = _t2730;
        v12426 = _t2731;
        v12427 = _t2732;
        _t332 = 12424u;
    }
    if (_t332 == 12424u)
    {
        bool v12428 = (0.0f < v12425);
        if (v12428) {
            _t332 = 12430u;
        } else {
            _t332 = 12429u;
        }
    }
    if (_t332 == 12429u)
    {
        float _t2733 = v12330;
        float _t2734 = v12331;
        v12929 = _t2733;
        v12930 = _t2734;
        _t332 = 12928u;
    }
    if (_t332 == 12430u)
    {
        uint v12431 = (v11686 >> 8u);
        uint v12432 = (v12431 & 255u);
        float v12433 = float(v12432);
        float v12436 = (0.00392156886f * v12426);
        float v12437 = (256.0f + v178);
        float v12440 = (0.00392156886f * v12425);
        float v12445 = (v12436 * v12433);
        float v12446 = (256.0f + v177);
        float v12447 = (v12445 * v12445);
        float v12448 = max(9.99999975e-05f, v12447);
        float v12449 = (1.0f / v12448);
        float v12452 = (7698.00439f * v12449);
        float v12453 = max(1.0f, v12452);
        float v12454 = sqrt(v12453);
        float v12455 = ceil(v12454);
        uint v12456 = uint(v12455);
        float v12457 = float(v12456);
        float v12458 = (1.0f / v12457);
        float v12459 = (1.0f / v12458);
        float v12460 = (v12446 * v12459);
        bool v12461 = (v12446 == 0.0f);
        bool v12462 = (v12459 == 0.0f);
        bool v12463 = (v12461 || v12462);
        float v12464 = (v12463 ? 0.0f : v12460);
        float v12465 = (v12437 * v12459);
        bool v12466 = (v12437 == 0.0f);
        bool v12467 = (v12466 || v12462);
        float v12468 = (v12467 ? 0.0f : v12465);
        float v12469 = floor(v12464);
        float v12470 = floor(v12468);
        float v12471 = frac(v12464);
        bool v12472 = (v12471 >= 1.0f);
        float v12473 = (v12472 ? 0.99999994f : v12471);
        float v12474 = frac(v12468);
        bool v12475 = (v12474 >= 1.0f);
        float v12476 = (v12475 ? 0.99999994f : v12474);
        float v12477 = (-1.0f + v12469);
        float v12478 = (-1.0f + v12470);
        uint v12479 = uint(v12469);
        float v12480 = (1.0f + v12469);
        uint v12481 = uint(v12477);
        uint v12482 = uint(v12478);
        uint v12483 = (v12479 & 16777215u);
        uint v12484 = (12616645u * v12483);
        uint v12485 = (v12484 + 1013904223u);
        uint v12486 = uint(v12480);
        uint v12487 = (v12481 & 16777215u);
        uint v12488 = (12616645u * v12487);
        uint v12489 = (v12488 + 1013904223u);
        uint v12490 = (v12482 & 16777215u);
        uint v12491 = (12616645u * v12490);
        uint v12492 = (v12491 + 1013904223u);
        uint v12493 = (v12486 & 16777215u);
        uint v12494 = (12616645u * v12493);
        uint v12495 = (v12494 + 1013904223u);
        uint v12496 = (v12492 & 16777215u);
        uint v12497 = (12616645u * v12496);
        uint v12498 = (v12497 + v12489);
        uint v12499 = (v12497 + v12485);
        uint v12500 = (v12497 + v12495);
        uint v12501 = (v12498 >> 12u);
        uint v12502 = (v12499 >> 12u);
        uint v12503 = (v12500 >> 12u);
        uint v12504 = (v12501 ^ v12498);
        uint v12505 = (v12502 ^ v12499);
        uint v12506 = (v12498 & 16777215u);
        uint v12507 = (12616645u * v12506);
        uint v12508 = (v12507 + v12492);
        uint v12509 = (v12499 & 16777215u);
        uint v12510 = (12616645u * v12509);
        uint v12511 = (v12510 + v12492);
        uint v12512 = (v12500 & 16777215u);
        uint v12513 = (12616645u * v12512);
        uint v12514 = (v12513 + v12492);
        uint v12515 = (v12503 ^ v12500);
        uint v12516 = uint(v12470);
        float v12517 = (1.0f + v12470);
        uint v12518 = (v12516 & 16777215u);
        uint v12519 = (12616645u * v12518);
        uint v12520 = (v12519 + 1013904223u);
        uint v12521 = uint(v12517);
        uint v12522 = (v12520 & 16777215u);
        uint v12523 = (12616645u * v12522);
        uint v12524 = (v12523 + v12485);
        uint v12525 = (v12523 + v12495);
        uint v12526 = (v12524 >> 12u);
        uint v12527 = (v12525 >> 12u);
        uint v12528 = (v12526 ^ v12524);
        uint v12529 = (v12524 & 16777215u);
        uint v12530 = (12616645u * v12529);
        uint v12531 = (v12530 + v12520);
        uint v12532 = (v12531 >> 12u);
        uint v12533 = (v12532 ^ v12531);
        uint v12534 = (v12523 + v12489);
        uint v12535 = (v12533 & 16777215u);
        uint v12536 = (12616645u * v12535);
        uint v12537 = (v12536 + v12528);
        uint v12538 = (v12534 >> 12u);
        uint v12539 = (v12537 & 16777215u);
        uint v12540 = (12616645u * v12539);
        uint v12541 = (v12540 + v12533);
        uint v12542 = (v12538 ^ v12534);
        uint v12543 = (v12534 & 16777215u);
        uint v12544 = (12616645u * v12543);
        uint v12545 = (v12544 + v12520);
        uint v12546 = (v12525 & 16777215u);
        uint v12547 = (12616645u * v12546);
        uint v12548 = (v12547 + v12520);
        uint v12549 = (v12527 ^ v12525);
        uint v12550 = (v12508 >> 12u);
        uint v12551 = (v12550 ^ v12508);
        uint v12552 = (v12511 >> 12u);
        uint v12553 = (v12551 & 16777215u);
        uint v12554 = (12616645u * v12553);
        uint v12555 = (v12554 + v12504);
        uint v12556 = (v12552 ^ v12511);
        uint v12557 = (v12514 >> 12u);
        uint v12558 = (v12555 & 16777215u);
        uint v12559 = (12616645u * v12558);
        uint v12560 = (v12559 + v12551);
        uint v12561 = (v12556 & 16777215u);
        uint v12562 = (12616645u * v12561);
        uint v12563 = (v12562 + v12505);
        uint v12564 = (v12557 ^ v12514);
        uint v12565 = (v12545 >> 12u);
        uint v12566 = (v12563 & 16777215u);
        uint v12567 = (12616645u * v12566);
        uint v12568 = (v12567 + v12556);
        uint v12569 = (v12564 & 16777215u);
        uint v12570 = (12616645u * v12569);
        uint v12571 = (v12570 + v12515);
        uint v12572 = (v12565 ^ v12545);
        uint v12573 = (v12548 >> 12u);
        uint v12574 = (v12571 & 16777215u);
        uint v12575 = (12616645u * v12574);
        uint v12576 = (v12575 + v12564);
        uint v12577 = (v12572 & 16777215u);
        uint v12578 = (12616645u * v12577);
        uint v12579 = (v12578 + v12542);
        uint v12580 = (v12573 ^ v12548);
        uint v12581 = (v12537 >> 12u);
        uint v12582 = (v12579 & 16777215u);
        uint v12583 = (12616645u * v12582);
        uint v12584 = (v12583 + v12572);
        uint v12585 = (v12580 & 16777215u);
        uint v12586 = (12616645u * v12585);
        uint v12587 = (v12586 + v12549);
        uint v12588 = (v12539 ^ v12581);
        uint v12589 = (v12555 >> 12u);
        uint v12590 = (v12587 & 16777215u);
        uint v12591 = (12616645u * v12590);
        uint v12592 = (v12591 + v12580);
        uint v12593 = (v12558 ^ v12589);
        uint v12594 = (v12563 >> 12u);
        float v12595 = float(v12593);
        uint v12596 = (v12566 ^ v12594);
        uint v12597 = (v12571 >> 12u);
        float v12598 = float(v12596);
        uint v12599 = (v12574 ^ v12597);
        uint v12600 = (v12579 >> 12u);
        float v12601 = (asfloat(0x80000000u) - v12473);
        float v12602 = mad(5.96046448e-08f, v12598, v12601);
        uint v12603 = (v12582 ^ v12600);
        uint v12604 = (v12541 >> 12u);
        uint v12605 = (16777215u & v12541);
        uint v12606 = (v12605 ^ v12604);
        uint v12607 = (v12587 >> 12u);
        uint v12608 = (v12590 ^ v12607);
        uint v12609 = (v12560 >> 12u);
        uint v12610 = (16777215u & v12560);
        uint v12611 = (v12610 ^ v12609);
        uint v12612 = (v12568 >> 12u);
        uint v12613 = (16777215u & v12568);
        float v12614 = float(v12611);
        uint v12615 = (v12613 ^ v12612);
        uint v12616 = (v12576 >> 12u);
        uint v12617 = (16777215u & v12576);
        uint v12618 = (v12617 ^ v12616);
        uint v12619 = (v12584 >> 12u);
        uint v12620 = (16777215u & v12584);
        float v12621 = float(v12618);
        uint v12622 = (v12620 ^ v12619);
        uint v12623 = (v12592 >> 12u);
        uint v12624 = (16777215u & v12592);
        uint v12625 = (v12624 ^ v12623);
        float v12626 = (-1.0f - v12473);
        float v12627 = float(v12625);
        float v12628 = (asfloat(0x80000000u) - v12476);
        float v12629 = mad(5.96046448e-08f, v12627, v12628);
        float v12630 = mad(5.96046448e-08f, v12595, v12626);
        float v12631 = float(v12599);
        float v12632 = (1.0f - v12473);
        float v12633 = (v12629 * v12629);
        float v12634 = mad(5.96046448e-08f, v12631, v12632);
        float v12635 = float(v12603);
        float v12636 = mad(5.96046448e-08f, v12635, v12626);
        float v12637 = float(v12608);
        float v12638 = mad(5.96046448e-08f, v12637, v12632);
        float v12639 = (-1.0f - v12476);
        float v12640 = mad(v12638, v12638, v12633);
        float v12641 = mad(5.96046448e-08f, v12614, v12639);
        float v12642 = float(v12615);
        float v12643 = mad(5.96046448e-08f, v12621, v12639);
        float v12644 = float(v12606);
        uint v12645 = (v12521 & 16777215u);
        uint v12646 = (12616645u * v12645);
        uint v12647 = (v12646 + 1013904223u);
        float v12648 = mad(5.96046448e-08f, v12642, v12639);
        float v12649 = float(v12588);
        float v12650 = mad(5.96046448e-08f, v12644, v12628);
        uint v12651 = (v12647 & 16777215u);
        uint v12652 = (12616645u * v12651);
        uint v12653 = (v12652 + v12489);
        float v12654 = (v12643 * v12643);
        float v12655 = (v12648 * v12648);
        float v12656 = mad(5.96046448e-08f, v12649, v12601);
        float v12657 = (v12650 * v12650);
        uint v12658 = (v12653 >> 12u);
        uint v12659 = (v12652 + v12485);
        float v12660 = mad(v12602, v12602, v12655);
        float v12661 = float(v12622);
        float v12662 = mad(v12656, v12656, v12657);
        uint v12663 = (v12658 ^ v12653);
        uint v12664 = (v12653 & 16777215u);
        uint v12665 = (12616645u * v12664);
        uint v12666 = (v12665 + v12647);
        float v12667 = (v12641 * v12641);
        float v12668 = mad(5.96046448e-08f, v12661, v12628);
        float v12669 = (1.0f - v12476);
        float v12670 = mad(v12634, v12634, v12654);
        uint v12671 = (v12666 >> 12u);
        float v12672 = mad(v12630, v12630, v12667);
        float v12673 = (v12668 * v12668);
        uint v12674 = (v12671 ^ v12666);
        bool v12675 = (1.0f >= v12672);
        float v12676 = mad(v12636, v12636, v12673);
        uint v12677 = (v12674 & 16777215u);
        uint v12678 = (12616645u * v12677);
        uint v12679 = (v12678 + v12663);
        bool v12680 = (v12389 && v12255);
        bool v12681 = (v12675 && v12680);
        float v12682 = (v12681 ? v12672 : 1.0f);
        uint v12683 = (v12679 & 16777215u);
        uint v12684 = (12616645u * v12683);
        uint v12685 = (v12684 + v12674);
        uint v12686 = (v12679 >> 12u);
        bool v12687 = (v12660 <= v12682);
        uint v12688 = (v12683 ^ v12686);
        uint v12689 = (v12685 >> 12u);
        uint v12690 = (16777215u & v12685);
        bool v12691 = (v12687 && v12680);
        float v12692 = (v12691 ? v12660 : v12682);
        uint v12693 = (v12690 ^ v12689);
        bool v12694 = (v12670 <= v12692);
        float v12695 = float(v12693);
        bool v12696 = (v12694 && v12680);
        float v12697 = (v12696 ? v12670 : v12692);
        float v12698 = mad(5.96046448e-08f, v12695, v12669);
        float v12699 = float(v12688);
        bool v12700 = (v12676 <= v12697);
        float v12701 = mad(5.96046448e-08f, v12699, v12626);
        float v12702 = (v12698 * v12698);
        uint v12703 = (v12659 >> 12u);
        bool v12704 = (v12700 && v12680);
        float v12705 = (v12704 ? v12676 : v12697);
        float v12706 = mad(v12701, v12701, v12702);
        uint v12707 = (v12703 ^ v12659);
        uint v12708 = (v12659 & 16777215u);
        uint v12709 = (12616645u * v12708);
        uint v12710 = (v12709 + v12647);
        bool v12711 = (v12662 <= v12705);
        uint v12712 = (v12710 >> 12u);
        bool v12713 = (v12711 && v12680);
        float v12714 = (v12713 ? v12662 : v12705);
        uint v12715 = (v12652 + v12495);
        uint v12716 = (v12712 ^ v12710);
        bool v12717 = (v12640 <= v12714);
        uint v12718 = (v12716 & 16777215u);
        uint v12719 = (12616645u * v12718);
        uint v12720 = (v12719 + v12707);
        bool v12721 = (v12717 && v12680);
        float v12722 = (v12721 ? v12640 : v12714);
        uint v12723 = (v12720 & 16777215u);
        uint v12724 = (12616645u * v12723);
        uint v12725 = (v12724 + v12716);
        uint v12726 = (v12720 >> 12u);
        bool v12727 = (v12706 <= v12722);
        uint v12728 = (v12723 ^ v12726);
        uint v12729 = (v12725 >> 12u);
        uint v12730 = (16777215u & v12725);
        bool v12731 = (v12727 && v12680);
        float v12732 = (v12731 ? v12706 : v12722);
        float v12733 = float(v12728);
        uint v12734 = (v12730 ^ v12729);
        uint v12735 = (v12715 >> 12u);
        float v12736 = mad(5.96046448e-08f, v12733, v12601);
        uint v12737 = (v12715 & 16777215u);
        uint v12738 = (12616645u * v12737);
        uint v12739 = (v12738 + v12647);
        float v12740 = float(v12734);
        uint v12741 = (v12735 ^ v12715);
        uint v12742 = (v12739 >> 12u);
        uint v12743 = (v12742 ^ v12739);
        uint v12744 = (v12743 & 16777215u);
        uint v12745 = (12616645u * v12744);
        uint v12746 = (v12745 + v12741);
        float v12747 = mad(5.96046448e-08f, v12740, v12669);
        uint v12748 = (v12746 & 16777215u);
        uint v12749 = (12616645u * v12748);
        uint v12750 = (v12749 + v12743);
        uint v12751 = (v12746 >> 12u);
        float v12752 = (v12747 * v12747);
        uint v12753 = (v12748 ^ v12751);
        uint v12754 = (v12750 >> 12u);
        uint v12755 = (16777215u & v12750);
        float v12756 = mad(v12736, v12736, v12752);
        float v12757 = float(v12753);
        uint v12758 = (v12755 ^ v12754);
        uint v12759 = (v12681 ? v12481 : 0u);
        bool v12760 = (v12756 <= v12732);
        float v12761 = mad(5.96046448e-08f, v12757, v12632);
        float v12762 = float(v12758);
        uint v12763 = (v12691 ? v12479 : v12759);
        float v12764 = mad(5.96046448e-08f, v12762, v12669);
        uint v12765 = (v12696 ? v12486 : v12763);
        bool v12766 = (v12687 ? v12680 : v12681);
        bool v12767 = (v12694 ? v12680 : v12766);
        uint v12768 = (v12767 ? v12482 : 0u);
        float v12769 = (v12764 * v12764);
        uint v12770 = (v12704 ? v12481 : v12765);
        float v12771 = mad(v12761, v12761, v12769);
        uint v12772 = (v12713 ? v12479 : v12770);
        uint v12773 = (v12721 ? v12486 : v12772);
        uint v12774 = (v12731 ? v12481 : v12773);
        bool v12775 = (v12760 && v12680);
        float v12776 = (v12775 ? v12756 : v12732);
        uint v12777 = (v12775 ? v12479 : v12774);
        bool v12778 = (v12771 <= v12776);
        bool v12779 = (v12711 ? v12680 : v12704);
        bool v12780 = (v12717 ? v12680 : v12779);
        uint v12781 = (v12780 ? v12516 : v12768);
        bool v12782 = (v12778 && v12680);
        uint v12783 = (v12782 ? v12486 : v12777);
        bool v12784 = (v12760 ? v12680 : v12731);
        bool v12785 = (v12778 ? v12680 : v12784);
        uint v12786 = (v12785 ? v12521 : v12781);
        uint v12787 = (v12783 & 16777215u);
        uint v12788 = (12616645u * v12787);
        uint v12789 = (v12788 + 1013904223u);
        uint v12790 = (v12786 & 16777215u);
        uint v12791 = (12616645u * v12790);
        uint v12792 = (v12791 + 1013904223u);
        uint v12793 = (v12792 & 16777215u);
        uint v12794 = (v12793 * 4910730u);
        uint v12795 = (v12794 + v12789);
        uint v12796 = (v12795 & 16777215u);
        uint v12797 = (v12796 * 4910730u);
        uint v12798 = (v12797 + v12792);
        uint v12799 = (v12795 >> 12u);
        uint v12800 = (v12798 & 16777215u);
        uint v12801 = (v12796 * v12800);
        uint v12802 = (v12801 + 3125472906u);
        uint v12803 = (v12798 >> 12u);
        uint v12804 = (v12799 ^ v12795);
        uint v12805 = (v12802 >> 12u);
        uint v12806 = (v12803 ^ v12798);
        v12807 = (v12805 ^ v12802);
        uint v12808 = (v11686 >> 16u);
        uint v12809 = (v12808 & 255u);
        float v12810 = float(v12809);
        uint v12811 = (v11686 & 255u);
        float v12812 = float(v12811);
        uint v12813 = (v12806 & 16777215u);
        uint v12814 = (v12807 & 16777215u);
        uint v12815 = (v12813 * v12814);
        uint v12816 = (v12815 + v12804);
        float v12819 = (0.00392156886f * v12810);
        float v12824 = (v12440 * v12812);
        v12825 = (16777215u & v12816);
        v12826 = (v12819 * v12819);
        uint v12827 = (v12825 * v12814);
        v12828 = (v12827 + v12806);
        float v12829 = float(v12825);
        float v12832 = (5.96046448e-08f * v12829);
        bool v12833 = (v12832 < v12824);
        if (v12833) {
            _t332 = 12835u;
        } else {
            _t332 = 12834u;
        }
    }
    if (_t332 == 12834u)
    {
        float _t2735 = 0.0f;
        float _t2736 = 0.0f;
        uint _t2737 = 0u;
        v12920 = _t2735;
        v12921 = _t2736;
        v12922 = _t2737;
        _t332 = 12919u;
    }
    if (_t332 == 12835u)
    {
        float v12836 = (v12826 * v12826);
        float v12837 = (v12836 * 0.5f);
        uint v12838 = (16777215u & v12828);
        uint v12839 = (v12825 * v12838);
        uint v12840 = (v12839 + v12807);
        float v12841 = min(0.00374087133f, v12837);
        float v12842 = float(v12838);
        uint v12843 = (16777215u & v12840);
        float v12844 = (asfloat(0x80000000u) - v12841);
        float v12845 = mad(v12826, v12826, v12844);
        float v12848 = (5.96046448e-08f * v12842);
        float v12849 = float(v12843);
        float v12850 = sqrt(v12845);
        uint v12854 = (v2558 + 1660u);
        float2 _cl83 = asfloat(h_ByteAddressBuffer(v2548).Load2(v12854));
        float v12856 = _cl83.x;
        float v12857 = WaveReadLaneFirst(v12856);
        float v12863 = _cl83.y;
        float v12864 = WaveReadLaneFirst(v12863);
        float v12865 = (-1.0f + v12850);
        float v12870 = (v12864 * v12826);
        float v12871 = saturate(v12870);
        float v12872 = (1.0f - v12857);
        float v12873 = mad(v12857, v12871, v12872);
        float v12878 = (v12848 * v12873);
        float v12879 = (asfloat(0x80000000u) - v12848);
        float v12880 = mad(v12879, v12873, 1.0f);
        float v12881 = mad(v12878, v12865, 1.0f);
        float v12884 = (5.96046448e-08f * v12849);
        float v12885 = (1.0f / v12881);
        float v12886 = trunc(v12884);
        float v12887 = (asfloat(0x80000000u) - v12886);
        float v12888 = mad(5.96046448e-08f, v12849, v12887);
        float v12889 = (asfloat(0x80000000u) - v12880);
        float v12890 = (v12889 * v12885);
        bool v12891 = (v12889 == 0.0f);
        bool v12892 = (v12885 == 0.0f);
        bool v12893 = (v12891 || v12892);
        float v12894 = (v12893 ? 0.0f : v12890);
        float v12895 = (v12894 + 1.0f);
        float v12896 = saturate(v12895);
        float v12897 = round(v12888);
        float v12898 = (v12888 - v12897);
        bool v12899 = (v12888 == 0.0f);
        float v12900 = (v12899 ? v12888 : v12898);
        float v12901 = (v12900 * 6.28318548f);
        float v12902 = cos(v12901);
        float v12903 = abs(v12900);
        bool v12904 = (v12903 == 0.25f);
        float v12905 = (v12904 ? 0.0f : v12902);
        float v12906 = sqrt(v12896);
        float v12907 = sin(v12901);
        bool v12908 = (v12903 == 0.5f);
        float v12909 = (v12908 ? 0.0f : v12907);
        float v12914 = (v12905 * v12906);
        float v12918 = (v12909 * v12906);
        float _t2738 = v12918;
        float _t2739 = v12914;
        uint _t2740 = 4294967295u;
        v12920 = _t2738;
        v12921 = _t2739;
        v12922 = _t2740;
        _t332 = 12919u;
    }
    if (_t332 == 12919u)
    {
        bool v12923 = (4294967295u == v12922);
        float v12924 = mad(v12921, v12254, v12331);
        float v12925 = (v12923 ? v12924 : v12331);
        float v12926 = mad(v12920, v12254, v12330);
        float v12927 = (v12923 ? v12926 : v12330);
        float _t2741 = v12927;
        float _t2742 = v12925;
        v12929 = _t2741;
        v12930 = _t2742;
        _t332 = 12928u;
    }
    if (_t332 == 12928u)
    {
        bool v12931 = (0.0f < v12427);
        if (v12931) {
            _t332 = 12933u;
        } else {
            _t332 = 12932u;
        }
    }
    if (_t332 == 12932u)
    {
        float _t2743 = 0.0f;
        float _t2744 = v12388;
        float _t2745 = v12929;
        float _t2746 = 1.0f;
        float _t2747 = 0.0f;
        float _t2748 = v12930;
        v13019 = _t2743;
        v13020 = _t2744;
        v13021 = _t2745;
        v13022 = _t2746;
        v13023 = _t2747;
        v13024 = _t2748;
        _t332 = 13018u;
    }
    if (_t332 == 12933u)
    {
        uint v12934 = (v11685 >> 16u);
        uint v12935 = (v12934 & 255u);
        float v12936 = float(v12935);
        uint v12937 = (v11685 >> 8u);
        uint v12938 = (v12937 & 255u);
        float v12939 = float(v12938);
        v12942 = (0.00392156886f * v12936);
        uint v12943 = (v11685 & 255u);
        float v12944 = float(v12943);
        bool v12945 = (0.0f >= v12942);
        v12948 = (0.0196078438f * v12944);
        v12951 = (0.011764707f * v12939);
        v12956 = (v12427 * v12254);
        if (v12945) {
            _t332 = 13016u;
        } else {
            _t332 = 12957u;
        }
    }
    if (_t332 == 12957u)
    {
        float v12958 = (1.0f - v12942);
        float v12959 = (1.0f / v12958);
        float v12966 = WaveReadLaneFirst(asfloat(h_t252_10));
        uint v12967 = asuint(v12966);
        uint v12968 = (v12967 >> 31u);
        bool v12969 = (v12968 != 0u);
        uint v12970 = (v12969 ? HEAP_VIEW_SLOT : v12967);
        uint v12971 = (v12967 << 4u);
        uint v12972 = (v12969 ? v12971 : 0u);
        uint v12973 = min(v12970, NULL_SLOT);
        uint v12976 = (v12972 + 160u);
        uint v12977 = min(v12976, 2147483584u);
        float4 v12978 = asfloat(h_ByteAddressBuffer(v12973).Load4(v12977));
        float v12979 = v12978.x;
        float v12980 = WaveReadLaneFirst(v12979);
        float v12981 = v12978.y;
        float v12982 = WaveReadLaneFirst(v12981);
        float v12983 = v12978.z;
        float v12984 = WaveReadLaneFirst(v12983);
        float v12985 = (v12982 * v12328);
        bool v12986 = (v12982 == 0.0f);
        bool v12987 = (v12328 == 0.0f);
        bool v12988 = (v12986 || v12987);
        float v12989 = (v12988 ? 0.0f : v12985);
        float v12990 = mad(v12980, v12327, v12989);
        float v12991 = mad(v12984, v12326, v12990);
        float v12992 = (v12991 - v12942);
        float v12993 = (v12992 * v12959);
        bool v12994 = (v12992 == 0.0f);
        bool v12995 = (v12959 == 0.0f);
        bool v12996 = (v12994 || v12995);
        float v12997 = (v12996 ? 0.0f : v12993);
        float v12998 = saturate(v12997);
        float v12999 = (-2.0f * v12998);
        float v13000 = (v12999 + 3.0f);
        float v13001 = (v12998 * v12998);
        float v13006 = (v13001 * v13000);
        float v13011 = (v13006 * v12956);
        float v13015 = (v13006 * v12388);
        float _t2749 = v12951;
        float _t2750 = v13015;
        float _t2751 = v12929;
        float _t2752 = v13011;
        float _t2753 = v12948;
        float _t2754 = v12930;
        v13019 = _t2749;
        v13020 = _t2750;
        v13021 = _t2751;
        v13022 = _t2752;
        v13023 = _t2753;
        v13024 = _t2754;
        _t332 = 13018u;
    }
    if (_t332 == 13016u)
    {
        float _t2755 = v12951;
        float _t2756 = v12388;
        float _t2757 = v12929;
        float _t2758 = v12956;
        float _t2759 = v12948;
        float _t2760 = v12930;
        v13019 = _t2755;
        v13020 = _t2756;
        v13021 = _t2757;
        v13022 = _t2758;
        v13023 = _t2759;
        v13024 = _t2760;
        _t332 = 13018u;
    }
    if (_t332 == 13017u)
    {
        float _t2761 = 0.0f;
        float _t2762 = v12388;
        float _t2763 = v12330;
        float _t2764 = 1.0f;
        float _t2765 = 0.0f;
        float _t2766 = v12331;
        v13019 = _t2761;
        v13020 = _t2762;
        v13021 = _t2763;
        v13022 = _t2764;
        v13023 = _t2765;
        v13024 = _t2766;
        _t332 = 13018u;
    }
    if (_t332 == 13018u)
    {
        float v13025 = (1.0f - v400);
        float v13026 = asfloat(v12387);
        float v13032 = min(v2592, v13026);
        uint v13033 = asuint(v13032);
        float v13034 = mad(v12254, v13025, v400);
        float _t2767 = v12386;
        float _t2768 = v13034;
        uint _t2769 = v13033;
        float _t2770 = v12251;
        float _t2771 = v12326;
        float _t2772 = v12327;
        float _t2773 = v12328;
        float _t2774 = v12252;
        float _t2775 = v12253;
        float _t2776 = v13019;
        float _t2777 = v12329;
        float _t2778 = v13020;
        float _t2779 = v13021;
        float _t2780 = v13022;
        float _t2781 = v13023;
        float _t2782 = v13024;
        v13036 = _t2767;
        v13037 = _t2768;
        v13038 = _t2769;
        v13039 = _t2770;
        v13040 = _t2771;
        v13041 = _t2772;
        v13042 = _t2773;
        v13043 = _t2774;
        v13044 = _t2775;
        v13045 = _t2776;
        v13046 = _t2777;
        v13047 = _t2778;
        v13048 = _t2779;
        v13049 = _t2780;
        v13050 = _t2781;
        v13051 = _t2782;
        _t332 = 13035u;
    }
    if (_t332 == 13035u)
    {
        float v13052 = mad(v13051, v515, v13042);
        float v13053 = mad(v13051, v519, v13041);
        float v13054 = mad(v13051, v523, v13040);
        float v13055 = mad(v13048, v635, v13052);
        float v13056 = mad(v13048, v639, v13053);
        float v13057 = mad(v13048, v631, v13054);
        float _t2783 = v13036;
        float _t2784 = v13037;
        uint _t2785 = v13038;
        float _t2786 = v13039;
        float _t2787 = v13057;
        float _t2788 = v13056;
        float _t2789 = v13055;
        float _t2790 = v13043;
        float _t2791 = v13044;
        float _t2792 = v13045;
        float _t2793 = v13046;
        float _t2794 = v13047;
        float _t2795 = v13049;
        float _t2796 = v13050;
        v13059 = _t2783;
        v13060 = _t2784;
        v13061 = _t2785;
        v13062 = _t2786;
        v13063 = _t2787;
        v13064 = _t2788;
        v13065 = _t2789;
        v13066 = _t2790;
        v13067 = _t2791;
        v13068 = _t2792;
        v13069 = _t2793;
        v13070 = _t2794;
        v13071 = _t2795;
        v13072 = _t2796;
        _t332 = 13058u;
    }
    if (_t332 == 13058u)
    {
        float v13073 = (v13065 * v13065);
        float v13074 = mad(v13064, v13064, v13073);
        float v13075 = mad(v13063, v13063, v13074);
        float v13076 = rsqrt(v13075);
        float v13077 = (v13076 * v13065);
        bool v13078 = (v13076 == 0.0f);
        bool v13079 = (v13065 == 0.0f);
        bool v13080 = (v13078 || v13079);
        v13081 = (v13080 ? 0.0f : v13077);
        float v13082 = (v13076 * v13063);
        bool v13083 = (v13063 == 0.0f);
        bool v13084 = (v13078 || v13083);
        v13085 = (v13084 ? 0.0f : v13082);
        float v13086 = (1.0f - v2535);
        float v13087 = (v13076 * v13064);
        bool v13088 = (v13064 == 0.0f);
        bool v13089 = (v13078 || v13088);
        v13090 = (v13089 ? 0.0f : v13087);
        v13091 = mad(v13067, v13086, v2518);
        v13092 = asuint(v13091);
        v13093 = mad(v13066, v13086, v2519);
        v13094 = asuint(v13093);
        v13095 = mad(v13062, v13086, v2520);
        v13096 = asuint(v13095);
        if (v2597) {
            _t332 = 13098u;
        } else {
            _t332 = 13097u;
        }
    }
    if (_t332 == 13097u)
    {
        float _t2797 = v610;
        float _t2798 = v13059;
        float _t2799 = 0.0f;
        float _t2800 = 0.0f;
        float _t2801 = 0.0f;
        float _t2802 = 0.0f;
        float _t2803 = 0.0f;
        float _t2804 = 0.0f;
        float _t2805 = 1.0f;
        float _t2806 = 0.0f;
        float _t2807 = 0.0f;
        float _t2808 = 0.0f;
        float _t2809 = 0.0f;
        v13212 = _t2797;
        v13213 = _t2798;
        v13214 = _t2799;
        v13215 = _t2800;
        v13216 = _t2801;
        v13217 = _t2802;
        v13218 = _t2803;
        v13219 = _t2804;
        v13220 = _t2805;
        v13221 = _t2806;
        v13222 = _t2807;
        v13223 = _t2808;
        v13224 = _t2809;
        _t332 = 13211u;
    }
    if (_t332 == 13098u)
    {
        uint v13099 = (v2566 + 18u);
        uint v13100 = (v13099 & 63u);
        float v13101 = float(v13100);
        float v13102 = mad(5.58823776f, v13101, v2);
        float v13103 = mad(5.58823776f, v13101, v1);
        float v13106 = (0.00583714992f * v13102);
        float v13113 = WaveReadLaneFirst(asfloat(h_t252_10));
        uint v13114 = asuint(v13113);
        uint v13115 = (v13114 >> 31u);
        bool v13116 = (v13115 != 0u);
        uint v13117 = (v13116 ? HEAP_VIEW_SLOT : v13114);
        uint v13118 = (v13114 << 4u);
        uint v13119 = (v13116 ? v13118 : 0u);
        uint v13120 = min(v13117, NULL_SLOT);
        uint v13123 = (v13119 + 160u);
        uint v13124 = min(v13123, 2147483584u);
        float4 v13125 = asfloat(h_ByteAddressBuffer(v13120).Load4(v13124));
        float v13126 = v13125.x;
        float v13127 = WaveReadLaneFirst(v13126);
        float v13128 = v13125.y;
        float v13129 = WaveReadLaneFirst(v13128);
        float v13130 = v13125.z;
        float v13131 = WaveReadLaneFirst(v13130);
        float v13132 = mad(0.0671105608f, v13103, v13106);
        float v13133 = frac(v13132);
        bool v13134 = (v13133 >= 1.0f);
        float v13135 = (v13134 ? 0.99999994f : v13133);
        float v13138 = (52.9829178f * v13135);
        float v13139 = frac(v13138);
        bool v13140 = (v13139 >= 1.0f);
        float v13141 = (v13140 ? 0.99999994f : v13139);
        float v13142 = (v13129 * v2670);
        bool v13143 = (v13129 == 0.0f);
        bool v13144 = (v2670 == 0.0f);
        bool v13145 = (v13143 || v13144);
        float v13146 = (v13145 ? 0.0f : v13142);
        float v13147 = mad(v13141, 2.0f, -1.0f);
        float v13148 = mad(v13127, v2666, v13146);
        float v13149 = (asfloat(0x80000000u) - v13147);
        float v13150 = mad(v13149, v13147, 1.0f);
        float v13151 = saturate(v13150);
        float v13152 = mad(v13131, v2667, v13148);
        float v13153 = sqrt(v13151);
        float v13154 = (asfloat(0x80000000u) - v13152);
        float v13155 = mad(v2670, v13154, v13129);
        float v13156 = mad(v2666, v13154, v13127);
        float v13157 = mad(v2667, v13154, v13131);
        float v13158 = (v13155 * v13155);
        float v13159 = mad(v13156, v13156, v13158);
        float v13160 = mad(v13157, v13157, v13159);
        float v13161 = rsqrt(v13160);
        float v13162 = (v13156 * v13161);
        bool v13163 = (v13156 == 0.0f);
        bool v13164 = (v13161 == 0.0f);
        bool v13165 = (v13163 || v13164);
        float v13166 = (v13165 ? 0.0f : v13162);
        float v13167 = (v13157 * v13161);
        bool v13168 = (v13157 == 0.0f);
        bool v13169 = (v13168 || v13164);
        float v13170 = (v13169 ? 0.0f : v13167);
        float v13171 = (v13155 * v13161);
        bool v13172 = (v13155 == 0.0f);
        bool v13173 = (v13172 || v13164);
        float v13174 = (v13173 ? 0.0f : v13171);
        float v13175 = (v13166 * v2670);
        bool v13176 = (v13166 == 0.0f);
        bool v13177 = (v13176 || v13144);
        float v13178 = (v13177 ? 0.0f : v13175);
        float v13179 = (v13170 * v2666);
        bool v13180 = (v13170 == 0.0f);
        bool v13181 = (v2666 == 0.0f);
        bool v13182 = (v13180 || v13181);
        float v13183 = (v13182 ? 0.0f : v13179);
        float v13184 = (asfloat(0x80000000u) - v13178);
        float v13185 = mad(v13174, v2666, v13184);
        float v13186 = (asfloat(0x80000000u) - v13183);
        float v13187 = mad(v13166, v2667, v13186);
        float v13188 = (v13147 * v13185);
        bool v13189 = (v13147 == 0.0f);
        bool v13190 = (v13185 == 0.0f);
        bool v13191 = (v13189 || v13190);
        float v13192 = (v13191 ? 0.0f : v13188);
        float v13193 = (v13147 * v13187);
        bool v13194 = (v13187 == 0.0f);
        bool v13195 = (v13189 || v13194);
        float v13196 = (v13195 ? 0.0f : v13193);
        float v13197 = mad(v13153, v13170, v13192);
        float v13198 = mad(v13153, v13174, v13196);
        float v13199 = (v13174 * v2667);
        bool v13200 = (v13174 == 0.0f);
        bool v13201 = (v2667 == 0.0f);
        bool v13202 = (v13200 || v13201);
        float v13203 = (v13202 ? 0.0f : v13199);
        float v13204 = (asfloat(0x80000000u) - v13203);
        float v13205 = mad(v13170, v2670, v13204);
        float v13206 = (v13147 * v13205);
        bool v13207 = (v13205 == 0.0f);
        bool v13208 = (v13189 || v13207);
        float v13209 = (v13208 ? 0.0f : v13206);
        float v13210 = mad(v13153, v13166, v13209);
        float _t2810 = v2668;
        float _t2811 = v2665;
        float _t2812 = v13081;
        float _t2813 = v13090;
        float _t2814 = v13085;
        float _t2815 = v2671;
        float _t2816 = v13198;
        float _t2817 = v13210;
        float _t2818 = v2667;
        float _t2819 = v2666;
        float _t2820 = v13197;
        float _t2821 = v2670;
        float _t2822 = v2669;
        v13212 = _t2810;
        v13213 = _t2811;
        v13214 = _t2812;
        v13215 = _t2813;
        v13216 = _t2814;
        v13217 = _t2815;
        v13218 = _t2816;
        v13219 = _t2817;
        v13220 = _t2818;
        v13221 = _t2819;
        v13222 = _t2820;
        v13223 = _t2821;
        v13224 = _t2822;
        _t332 = 13211u;
    }
    if (_t332 == 13211u)
    {
        uint v13225 = (v1445 + 364u);
        uint v13226 = (v13225 + v1473);
        bool v13227 = (v13226 < v1473);
        uint v13228 = (v13227 ? v13225 : v13226);
        uint v13229 = min(v13228, 2147483584u);
        float4 v13230 = float4(asfloat(h_ByteAddressBuffer(v1463).Load(v13229)), 0.0f, 0.0f, 0.0f);
        float v13231 = v13230.x;
        float v13232 = WaveReadLaneFirst(v13231);
        uint v13233 = asuint(v13232);
        uint v13234 = (v13233 & 32u);
        bool v13235 = (v13234 == 0u);
        if (v13235) {
            _t332 = 13864u;
        } else {
            _t332 = 13236u;
        }
    }
    if (_t332 == 13236u)
    {
        uint v13237 = (v25 + 4352u);
        uint v13238 = (v13237 >> 5u);
        uint v13239 = (v13238 << 2u);
        uint v13240 = v13239;
        float4 v13241 = float4(asfloat(sr252.Load(v13240)), 0.0f, 0.0f, 0.0f);
        float v13242 = v13241.x;
        float v13243 = WaveReadLaneFirst(v13242);
        uint v13244 = asuint(v13243);
        uint v13245 = min(v13244, NULL_SLOT);
        float4 v13248 = h_Texture2D_float4(v13245).Sample(s0, float2(v624, v597));
        v13249 = v13248.x;
        v13250 = v13248.y;
        v13251 = v13248.z;
        bool v13252 = (0.0f < v276);
        if (v13252) {
            _t332 = 13254u;
        } else {
            _t332 = 13253u;
        }
    }
    if (_t332 == 13253u)
    {
        float _t2823 = v13213;
        float _t2824 = v393;
        uint _t2825 = v13092;
        float _t2826 = v13060;
        uint _t2827 = v13094;
        uint _t2828 = v13096;
        uint _t2829 = v13061;
        float _t2830 = 0.0f;
        float _t2831 = 0.0f;
        float _t2832 = 0.0f;
        float _t2833 = 0.0f;
        v13435 = _t2823;
        v13436 = _t2824;
        v13437 = _t2825;
        v13438 = _t2826;
        v13439 = _t2827;
        v13440 = _t2828;
        v13441 = _t2829;
        v13442 = _t2830;
        v13443 = _t2831;
        v13444 = _t2832;
        v13445 = _t2833;
        _t332 = 13434u;
    }
    if (_t332 == 13254u)
    {
        uint v13255 = (v1445 + 20u);
        float v13256 = (0.715399981f * v13093);
        bool v13257 = (v13093 == 0.0f);
        float v13258 = (v13257 ? 0.0f : v13256);
        float v13259 = mad(v13250, 2.0f, -1.0f);
        float v13260 = mad(v13249, 2.0f, -1.0f);
        float v13263 = (0.5f * v276);
        float v13264 = (1.0f - v13060);
        float v13265 = mad(0.212500006f, v13091, v13258);
        float v13266 = saturate(v276);
        float v13267 = mad(v13264, v276, v13060);
        float v13268 = mad(0.0720999986f, v13095, v13265);
        float v13269 = (asfloat(0x80000000u) - v13266);
        float v13270 = mad(v13269, v393, v393);
        float v13271 = max(9.99999997e-07f, v13268);
        uint v13272 = (v13255 + v1473);
        bool v13273 = (v13272 < v1473);
        uint v13274 = (v13273 ? v13255 : v13272);
        uint v13275 = min(v13274, 2147483584u);
        float3 _cl84 = asfloat(h_ByteAddressBuffer(v1463).Load3(v13275));
        float v13277 = _cl84.x;
        float v13278 = WaveReadLaneFirst(v13277);
        float v13285 = _cl84.y;
        float v13286 = WaveReadLaneFirst(v13285);
        float v13293 = _cl84.z;
        float v13294 = WaveReadLaneFirst(v13293);
        uint v13295 = (v1445 + 276u);
        float v13296 = (1.0f / v13271);
        uint v13297 = (v13295 + v1473);
        bool v13298 = (v13297 < v1473);
        uint v13299 = (v13298 ? v13295 : v13297);
        uint v13300 = min(v13299, 2147483584u);
        float2 _cl86 = asfloat(h_ByteAddressBuffer(v1463).Load2(v13300));
        float v13302 = _cl86.x;
        float v13303 = WaveReadLaneFirst(v13302);
        float v13310 = _cl86.y;
        float v13311 = WaveReadLaneFirst(v13310);
        uint v13312 = (v1445 + 244u);
        uint v13313 = (v13312 + v1473);
        bool v13314 = (v13313 < v1473);
        uint v13315 = (v13314 ? v13312 : v13313);
        uint v13316 = min(v13315, 2147483584u);
        float2 _cl85 = asfloat(h_ByteAddressBuffer(v1463).Load2(v13316));
        float v13318 = _cl85.x;
        float v13319 = WaveReadLaneFirst(v13318);
        float v13326 = _cl85.y;
        float v13327 = WaveReadLaneFirst(v13326);
        float v13330 = (0.715399981f * v13286);
        float v13335 = (v13303 * v13259);
        float v13339 = (v13303 * v13260);
        float v13340 = mad(0.212500006f, v13278, v13330);
        float v13341 = (asfloat(0x80000000u) - v13335);
        float v13342 = mad(v13341, v13335, 1.0f);
        float v13343 = mad(0.0720999986f, v13294, v13340);
        float v13344 = (asfloat(0x80000000u) - v13339);
        float v13345 = mad(v13344, v13339, v13342);
        float v13346 = (asfloat(0x80000000u) - v13343);
        float v13347 = mad(v276, v13346, v13268);
        float v13348 = saturate(v13268);
        float v13352 = (v13343 * v276);
        float v13353 = (10.0f * v13347);
        bool v13354 = (v13347 == 0.0f);
        float v13355 = (v13354 ? 0.0f : v13353);
        float v13356 = saturate(v13355);
        float v13357 = mad(v13348, 2.0f, 1.0f);
        float v13358 = (v13352 * v13296);
        bool v13359 = (v13352 == 0.0f);
        bool v13360 = (v13296 == 0.0f);
        bool v13361 = (v13359 || v13360);
        float v13362 = (v13361 ? 0.0f : v13358);
        float v13363 = saturate(v13362);
        float v13368 = (v13263 * v13356);
        float v13369 = max(9.99999975e-05f, v13345);
        float v13370 = (-1.0f + v13363);
        float v13371 = (v13319 - v13213);
        float v13372 = (v13327 - v13319);
        float v13377 = (v13368 * v13357);
        float v13378 = saturate(v13377);
        float v13382 = (v13335 * v264);
        float v13383 = sqrt(v13369);
        float v13384 = mad(v13372, v13251, v13371);
        float v13385 = mad(v13370, v13378, 1.0f);
        float v13388 = (v13335 * v266);
        float v13391 = (v13335 * v265);
        float v13392 = mad(v13339, v259, v13382);
        float v13393 = mad(v13266, v13384, v13213);
        float v13394 = (asfloat(0x80000000u) - v13385);
        float v13395 = mad(v13394, v13091, v13278);
        float v13396 = (v13385 * v13091);
        bool v13397 = (v13385 == 0.0f);
        bool v13398 = (v13091 == 0.0f);
        bool v13399 = (v13397 || v13398);
        float v13400 = (v13399 ? 0.0f : v13396);
        float v13401 = mad(v13339, v260, v13391);
        float v13402 = mad(v13339, v263, v13388);
        float v13403 = mad(v13394, v13093, v13286);
        float v13404 = (v13385 * v13093);
        bool v13405 = (v13397 || v13257);
        float v13406 = (v13405 ? 0.0f : v13404);
        float v13407 = mad(v13394, v13095, v13294);
        float v13408 = (v13385 * v13095);
        bool v13409 = (v13095 == 0.0f);
        bool v13410 = (v13397 || v13409);
        float v13411 = (v13410 ? 0.0f : v13408);
        float v13412 = (1.0f - v276);
        float v13413 = mad(v13395, v276, v13400);
        uint v13414 = asuint(v13413);
        float v13415 = mad(v13403, v276, v13406);
        uint v13416 = asuint(v13415);
        float v13417 = mad(v13383, v262, v13402);
        float v13418 = mad(v13407, v276, v13411);
        uint v13419 = asuint(v13418);
        float v13420 = asfloat(v13061);
        float v13425 = (v13420 * v13412);
        uint v13426 = asuint(v13425);
        float v13430 = (v13311 * v276);
        float v13431 = saturate(v13430);
        float v13432 = mad(v13383, v258, v13392);
        float v13433 = mad(v13383, v261, v13401);
        float _t2834 = v13393;
        float _t2835 = v13270;
        uint _t2836 = v13414;
        float _t2837 = v13267;
        uint _t2838 = v13416;
        uint _t2839 = v13419;
        uint _t2840 = v13426;
        float _t2841 = v13431;
        float _t2842 = v13417;
        float _t2843 = v13432;
        float _t2844 = v13433;
        v13435 = _t2834;
        v13436 = _t2835;
        v13437 = _t2836;
        v13438 = _t2837;
        v13439 = _t2838;
        v13440 = _t2839;
        v13441 = _t2840;
        v13442 = _t2841;
        v13443 = _t2842;
        v13444 = _t2843;
        v13445 = _t2844;
        _t332 = 13434u;
    }
    if (_t332 == 13434u)
    {
        uint v13446 = (v1445 + 212u);
        float v13449 = (100.0f * v278);
        float v13450 = saturate(v13449);
        uint v13451 = (v13446 + v1473);
        bool v13452 = (v13451 < v1473);
        uint v13453 = (v13452 ? v13446 : v13451);
        uint v13454 = min(v13453, 2147483584u);
        float3 _cl87 = asfloat(h_ByteAddressBuffer(v1463).Load3(v13454));
        float v13456 = _cl87.x;
        v13457 = WaveReadLaneFirst(v13456);
        float v13464 = _cl87.y;
        v13465 = WaveReadLaneFirst(v13464);
        float v13472 = _cl87.z;
        v13473 = WaveReadLaneFirst(v13472);
        float v13477 = (v13465 * v278);
        float v13478 = mad(v13457, v279, v13477);
        float v13479 = mad(v13473, v13450, v13478);
        bool v13480 = (0.0f < v13479);
        bool v13481 = (0.0f > v13479);
        bool v13482 = (v13480 || v13481);
        if (v13482) {
            _t332 = 13484u;
        } else {
            _t332 = 13483u;
        }
    }
    if (_t332 == 13483u)
    {
        v13601 = 0u;
        _t332 = 13600u;
    }
    if (_t332 == 13484u)
    {
        uint v13485 = (v1445 + 192u);
        uint v13486 = (v13485 + v1473);
        bool v13487 = (v13486 < v1473);
        uint v13488 = (v13487 ? v13485 : v13486);
        uint v13489 = min(v13488, 2147483584u);
        float4 v13490 = float4(asfloat(h_ByteAddressBuffer(v1463).Load(v13489)), 0.0f, 0.0f, 0.0f);
        float v13491 = v13490.x;
        float v13492 = WaveReadLaneFirst(v13491);
        uint v13493 = (v25 + 3872u);
        uint v13494 = (v13493 >> 5u);
        uint v13495 = (v13494 << 2u);
        uint v13496 = v13495;
        float4 v13497 = float4(asfloat(sr252.Load(v13496)), 0.0f, 0.0f, 0.0f);
        float v13498 = v13497.x;
        float v13499 = WaveReadLaneFirst(v13498);
        uint v13500 = asuint(v13499);
        uint v13501 = min(v13500, NULL_SLOT);
        float4 v13504 = h_Texture2D_float4(v13501).Sample(s0, float2(v624, v597));
        float v13505 = v13504.x;
        float v13506 = v13504.y;
        float v13507 = v13504.z;
        float v13508 = v13504.w;
        uint v13509 = uint(v13492);
        uint v13510 = WaveReadLaneFirst(v13509);
        bool v13511 = IsHelperLane();
        uint v13512 = (v13511 ? v13509 : v13510);
        bool v13513 = (v13512 == 1u);
        bool v13514 = (v13512 == 2u);
        float v13515 = (v13513 ? v13506 : v13505);
        bool v13516 = (v13512 == 3u);
        float v13517 = (v13514 ? v13507 : v13515);
        uint v13518 = (v1445 + 308u);
        uint v13519 = (v13518 + v1473);
        bool v13520 = (v13519 < v1473);
        uint v13521 = (v13520 ? v13518 : v13519);
        uint v13522 = min(v13521, 2147483584u);
        float4 _cl88 = asfloat(h_ByteAddressBuffer(v1463).Load4(v13522));
        float v13524 = _cl88.x;
        float v13525 = WaveReadLaneFirst(v13524);
        float v13532 = _cl88.y;
        float v13533 = WaveReadLaneFirst(v13532);
        float v13540 = _cl88.z;
        float v13541 = WaveReadLaneFirst(v13540);
        float v13548 = _cl88.w;
        float v13549 = WaveReadLaneFirst(v13548);
        float v13550 = (v13516 ? v13508 : v13517);
        float v13551 = (-0.125f + v13550);
        float v13554 = (1.13999999f * v13551);
        float v13555 = saturate(v13554);
        float v13556 = (asfloat(0x80000000u) - v13555);
        float v13557 = mad(v13556, v13457, 1.0f);
        float v13558 = mad(v13556, v13465, 1.0f);
        float v13563 = (v13473 * v13555);
        float v13564 = mad(v13556, v13473, 1.0f);
        float v13565 = (asfloat(0x80000000u) - v13557);
        float v13566 = mad(v13557, v13557, v13565);
        float v13567 = (asfloat(0x80000000u) - v13558);
        float v13568 = mad(v13558, v13558, v13567);
        float v13573 = (v13525 * v13566);
        float v13578 = (v13533 * v13568);
        float v13579 = (asfloat(0x80000000u) - v13573);
        float v13580 = mad(v13555, v13457, v13579);
        float v13581 = (asfloat(0x80000000u) - v13578);
        float v13582 = mad(v13555, v13465, v13581);
        float v13583 = (1.0f / v13541);
        float v13584 = mad(v13580, v279, v13563);
        float v13585 = (asfloat(0x80000000u) - v13564);
        float v13586 = mad(v13564, v13564, v13585);
        float v13587 = mad(v13582, v278, v13584);
        float v13588 = (asfloat(0x80000000u) - v13525);
        float v13589 = mad(v13588, v13586, v13587);
        float v13590 = saturate(v13589);
        float v13591 = (v13583 * v13590);
        bool v13592 = (v13583 == 0.0f);
        bool v13593 = (v13590 == 0.0f);
        bool v13594 = (v13592 || v13593);
        float v13595 = (v13594 ? 0.0f : v13591);
        float v13596 = saturate(v13595);
        uint v13597 = asuint(v13596);
        bool v13598 = (v13549 < v13596);
        uint v13599 = (v13598 ? v13597 : 0u);
        v13601 = v13599;
        _t332 = 13600u;
    }
    if (_t332 == 13600u)
    {
        v13602 = asfloat(v13601);
        bool v13603 = (0.0f < v13602);
        bool v13604 = (0.0f > v13602);
        bool v13605 = (v13603 || v13604);
        if (v13605) {
            _t332 = 13607u;
        } else {
            _t332 = 13606u;
        }
    }
    if (_t332 == 13606u)
    {
        float _t2845 = v13435;
        float _t2846 = v13436;
        uint _t2847 = v13437;
        float _t2848 = v13438;
        uint _t2849 = v13439;
        uint _t2850 = v13440;
        uint _t2851 = v13441;
        float _t2852 = v13442;
        float _t2853 = v13443;
        float _t2854 = v13444;
        float _t2855 = v13445;
        v13853 = _t2845;
        v13854 = _t2846;
        v13855 = _t2847;
        v13856 = _t2848;
        v13857 = _t2849;
        v13858 = _t2850;
        v13859 = _t2851;
        v13860 = _t2852;
        v13861 = _t2853;
        v13862 = _t2854;
        v13863 = _t2855;
        _t332 = 13852u;
    }
    if (_t332 == 13607u)
    {
        uint v13608 = (v1445 + 180u);
        float v13609 = asfloat(v13439);
        float v13612 = (0.715399981f * v13609);
        float v13613 = mad(v13250, 2.0f, -1.0f);
        uint v13614 = (v1445 + 244u);
        float v13617 = (0.5f * v13602);
        float v13618 = mad(v13249, 2.0f, -1.0f);
        float v13619 = asfloat(v13437);
        float v13620 = mad(0.212500006f, v13619, v13612);
        float v13621 = (1.0f - v13438);
        float v13622 = asfloat(v13440);
        float v13623 = mad(0.0720999986f, v13622, v13620);
        v13624 = mad(v13602, v13621, v13438);
        float v13625 = max(9.99999997e-07f, v13623);
        uint v13626 = (v13608 + v1473);
        bool v13627 = (v13626 < v1473);
        uint v13628 = (v13627 ? v13608 : v13626);
        uint v13629 = min(v13628, 2147483584u);
        float3 _cl89 = asfloat(h_ByteAddressBuffer(v1463).Load3(v13629));
        float v13631 = _cl89.x;
        float v13632 = WaveReadLaneFirst(v13631);
        float v13639 = _cl89.y;
        float v13640 = WaveReadLaneFirst(v13639);
        float v13647 = _cl89.z;
        float v13648 = WaveReadLaneFirst(v13647);
        uint v13649 = (v1445 + 276u);
        float v13650 = (1.0f / v13625);
        uint v13651 = (v13649 + v1473);
        bool v13652 = (v13651 < v1473);
        uint v13653 = (v13652 ? v13649 : v13651);
        uint v13654 = min(v13653, 2147483584u);
        float2 _cl91 = asfloat(h_ByteAddressBuffer(v1463).Load2(v13654));
        float v13656 = _cl91.x;
        float v13657 = WaveReadLaneFirst(v13656);
        float v13664 = _cl91.y;
        float v13665 = WaveReadLaneFirst(v13664);
        uint v13666 = (v1445 + 112u);
        uint v13667 = (v13614 + v1473);
        bool v13668 = (v13667 < v1473);
        uint v13669 = (v13668 ? v13614 : v13667);
        uint v13670 = min(v13669, 2147483584u);
        float3 _cl90 = asfloat(h_ByteAddressBuffer(v1463).Load3(v13670));
        float v13672 = _cl90.x;
        float v13673 = WaveReadLaneFirst(v13672);
        float v13680 = _cl90.y;
        float v13681 = WaveReadLaneFirst(v13680);
        float v13688 = _cl90.z;
        float v13689 = WaveReadLaneFirst(v13688);
        uint v13690 = (v13666 + v1473);
        bool v13691 = (v13690 < v1473);
        uint v13692 = (v13691 ? v13666 : v13690);
        uint v13693 = min(v13692, 2147483584u);
        float4 v13694 = float4(asfloat(h_ByteAddressBuffer(v1463).Load(v13693)), 0.0f, 0.0f, 0.0f);
        float v13695 = v13694.x;
        float v13696 = WaveReadLaneFirst(v13695);
        float v13699 = (0.715399981f * v13640);
        float v13704 = (v13657 * v13613);
        float v13708 = (v13657 * v13618);
        float v13709 = mad(0.212500006f, v13632, v13699);
        float v13710 = (asfloat(0x80000000u) - v13704);
        float v13711 = mad(v13710, v13704, 1.0f);
        float v13715 = (v13704 * v266);
        float v13716 = mad(0.0720999986f, v13648, v13709);
        float v13717 = (asfloat(0x80000000u) - v13708);
        float v13718 = mad(v13717, v13708, v13711);
        float v13719 = mad(v13708, v263, v13715);
        float v13720 = (asfloat(0x80000000u) - v13716);
        float v13721 = mad(v13602, v13720, v13623);
        float v13722 = saturate(v13623);
        float v13726 = (v13716 * v13602);
        float v13729 = (10.0f * v13721);
        float v13730 = saturate(v13729);
        float v13731 = mad(v13722, 2.0f, 1.0f);
        float v13736 = (v13726 * v13650);
        float v13737 = saturate(v13736);
        float v13742 = (v13617 * v13730);
        float v13743 = (1.0f - v13696);
        float v13744 = (-1.0f + v13737);
        float v13745 = (v13673 - v13435);
        float v13750 = (v13742 * v13731);
        float v13751 = saturate(v13750);
        float v13752 = max(9.99999975e-05f, v13718);
        float v13753 = (v13681 - v13673);
        float v13754 = mad(v13744, v13751, 1.0f);
        float v13757 = (v13704 * v264);
        float v13760 = (v13704 * v265);
        float v13761 = sqrt(v13752);
        float v13762 = mad(v13753, v13251, v13745);
        float v13767 = (v13754 * v13622);
        float v13770 = (v13754 * v13609);
        float v13774 = (v13754 * v13619);
        float v13775 = mad(v13708, v260, v13760);
        float v13779 = (v13689 * v13602);
        float v13780 = saturate(v13779);
        float v13781 = mad(v13708, v259, v13757);
        float v13782 = (asfloat(0x80000000u) - v13754);
        float v13783 = mad(v13782, v13622, v13648);
        float v13784 = mad(v13782, v13609, v13640);
        float v13785 = mad(v13782, v13619, v13632);
        float v13789 = (v13665 * v13602);
        v13790 = saturate(v13789);
        float v13791 = (asfloat(0x80000000u) - v13743);
        float v13792 = mad(v13791, v13602, 1.0f);
        v13793 = mad(v13780, v13762, v13435);
        float v13794 = (asfloat(0x80000000u) - v13780);
        v13795 = mad(v13794, v13436, v13436);
        v13796 = mad(v13761, v262, v13719);
        v13797 = (v13790 + v13442);
        float v13798 = asfloat(v13441);
        float v13803 = (v13792 * v13798);
        v13804 = asuint(v13803);
        v13805 = mad(v13761, v258, v13781);
        v13806 = mad(v13761, v261, v13775);
        float v13807 = mad(v13783, v13602, v13767);
        v13808 = asuint(v13807);
        float v13809 = mad(v13784, v13602, v13770);
        v13810 = asuint(v13809);
        float v13811 = mad(v13785, v13602, v13774);
        v13812 = asuint(v13811);
        bool v13813 = (0.0f < v13442);
        bool v13814 = (0.0f > v13442);
        bool v13815 = (v13813 || v13814);
        if (v13815) {
            _t332 = 13817u;
        } else {
            _t332 = 13816u;
        }
    }
    if (_t332 == 13816u)
    {
        float _t2856 = v13806;
        float _t2857 = v13796;
        float _t2858 = v13805;
        v13848 = _t2856;
        v13849 = _t2857;
        v13850 = _t2858;
        _t332 = 13847u;
    }
    if (_t332 == 13817u)
    {
        float v13818 = (1.0f / v13797);
        float v13819 = (v13805 - v13444);
        float v13820 = (v13806 - v13445);
        float v13821 = (v13790 * v13818);
        bool v13822 = (v13790 == 0.0f);
        bool v13823 = (v13818 == 0.0f);
        bool v13824 = (v13822 || v13823);
        float v13825 = (v13824 ? 0.0f : v13821);
        float v13826 = mad(v13825, v13819, v13444);
        float v13827 = (v13796 - v13443);
        float v13828 = mad(v13825, v13820, v13445);
        float v13829 = (v13826 * v13826);
        float v13830 = mad(v13825, v13827, v13443);
        float v13831 = mad(v13828, v13828, v13829);
        float v13832 = mad(v13830, v13830, v13831);
        float v13833 = rsqrt(v13832);
        float v13834 = (v13828 * v13833);
        bool v13835 = (v13828 == 0.0f);
        bool v13836 = (v13833 == 0.0f);
        bool v13837 = (v13835 || v13836);
        float v13838 = (v13837 ? 0.0f : v13834);
        float v13839 = (v13826 * v13833);
        bool v13840 = (v13826 == 0.0f);
        bool v13841 = (v13840 || v13836);
        float v13842 = (v13841 ? 0.0f : v13839);
        float v13843 = (v13830 * v13833);
        bool v13844 = (v13830 == 0.0f);
        bool v13845 = (v13844 || v13836);
        float v13846 = (v13845 ? 0.0f : v13843);
        float _t2859 = v13838;
        float _t2860 = v13846;
        float _t2861 = v13842;
        v13848 = _t2859;
        v13849 = _t2860;
        v13850 = _t2861;
        _t332 = 13847u;
    }
    if (_t332 == 13847u)
    {
        float v13851 = saturate(v13797);
        float _t2862 = v13793;
        float _t2863 = v13795;
        uint _t2864 = v13812;
        float _t2865 = v13624;
        uint _t2866 = v13810;
        uint _t2867 = v13808;
        uint _t2868 = v13804;
        float _t2869 = v13851;
        float _t2870 = v13849;
        float _t2871 = v13850;
        float _t2872 = v13848;
        v13853 = _t2862;
        v13854 = _t2863;
        v13855 = _t2864;
        v13856 = _t2865;
        v13857 = _t2866;
        v13858 = _t2867;
        v13859 = _t2868;
        v13860 = _t2869;
        v13861 = _t2870;
        v13862 = _t2871;
        v13863 = _t2872;
        _t332 = 13852u;
    }
    if (_t332 == 13852u)
    {
        float _t2873 = v13853;
        float _t2874 = v13854;
        uint _t2875 = v13855;
        float _t2876 = v13856;
        uint _t2877 = v13857;
        uint _t2878 = v13858;
        uint _t2879 = v13859;
        float _t2880 = v13860;
        float _t2881 = v13861;
        float _t2882 = v13862;
        float _t2883 = v13863;
        uint _t2884 = v13601;
        v13866 = _t2873;
        v13867 = _t2874;
        v13868 = _t2875;
        v13869 = _t2876;
        v13870 = _t2877;
        v13871 = _t2878;
        v13872 = _t2879;
        v13873 = _t2880;
        v13874 = _t2881;
        v13875 = _t2882;
        v13876 = _t2883;
        v13877 = _t2884;
        _t332 = 13865u;
    }
    if (_t332 == 13864u)
    {
        float _t2885 = v13213;
        float _t2886 = v393;
        uint _t2887 = v13092;
        float _t2888 = v13060;
        uint _t2889 = v13094;
        uint _t2890 = v13096;
        uint _t2891 = v13061;
        float _t2892 = 0.0f;
        float _t2893 = 0.0f;
        float _t2894 = 0.0f;
        float _t2895 = 0.0f;
        uint _t2896 = 0u;
        v13866 = _t2885;
        v13867 = _t2886;
        v13868 = _t2887;
        v13869 = _t2888;
        v13870 = _t2889;
        v13871 = _t2890;
        v13872 = _t2891;
        v13873 = _t2892;
        v13874 = _t2893;
        v13875 = _t2894;
        v13876 = _t2895;
        v13877 = _t2896;
        _t332 = 13865u;
    }
    if (_t332 == 13865u)
    {
        float v13878 = (v13875 - v13081);
        v13881 = (16.0f * v654);
        float v13882 = asfloat(v13877);
        v13889 = max(v276, v13882);
        float v13890 = mad(v13873, v13878, v13081);
        float v13891 = (v13876 - v13090);
        float v13892 = (v13890 * v13890);
        float v13893 = mad(v13873, v13891, v13090);
        float v13894 = (v13874 - v13085);
        v13897 = (16.0f * v664);
        float v13898 = mad(v13893, v13893, v13892);
        float v13899 = mad(v13873, v13894, v13085);
        uint v13900 = (v137 + 176u);
        uint v13901 = min(v13900, 2147483584u);
        float4 v13902 = asfloat(h_ByteAddressBuffer(v138).Load4(v13901));
        float v13903 = v13902.y;
        v13904 = WaveReadLaneFirst(v13903);
        uint v13905 = (v137 + 160u);
        uint v13906 = min(v13905, 2147483584u);
        float4 v13907 = asfloat(h_ByteAddressBuffer(v138).Load4(v13906));
        float v13908 = v13907.x;
        v13909 = WaveReadLaneFirst(v13908);
        float v13910 = v13907.y;
        v13911 = WaveReadLaneFirst(v13910);
        float v13912 = v13907.z;
        v13913 = WaveReadLaneFirst(v13912);
        float v13914 = v13907.w;
        v13915 = WaveReadLaneFirst(v13914);
        float v13916 = mad(v13899, v13899, v13898);
        float v13917 = rsqrt(v13916);
        float v13918 = (v13917 * v13899);
        bool v13919 = (v13917 == 0.0f);
        bool v13920 = (v13899 == 0.0f);
        bool v13921 = (v13919 || v13920);
        v13922 = (v13921 ? 0.0f : v13918);
        v13923 = asuint(v13922);
        float v13924 = (v13917 * v13890);
        bool v13925 = (v13890 == 0.0f);
        bool v13926 = (v13919 || v13925);
        v13927 = (v13926 ? 0.0f : v13924);
        v13928 = asuint(v13927);
        bool v13929 = (v13904 >= 0.0f);
        float v13930 = (v13917 * v13893);
        bool v13931 = (v13893 == 0.0f);
        bool v13932 = (v13919 || v13931);
        v13933 = (v13932 ? 0.0f : v13930);
        v13934 = asuint(v13933);
        v13935 = (v13904 < 0.0f);
        if (v13929) {
            _t332 = 13982u;
        } else {
            _t332 = 13936u;
        }
    }
    if (_t332 == 13936u)
    {
        float v13937 = (0.5f + v13897);
        v13938 = uint(v13937);
        uint v13939 = (v487 + 16u);
        uint v13940 = min(v13939, 2147483584u);
        float4 v13941 = asfloat(h_ByteAddressBuffer(v488).Load4(v13940));
        float v13942 = v13941.x;
        float v13943 = WaveReadLaneFirst(v13942);
        v13944 = asuint(v13943);
        float v13945 = v13941.y;
        float v13946 = WaveReadLaneFirst(v13945);
        v13947 = asuint(v13946);
        uint v13948 = (v13944 & v498);
        uint v13949 = (v13948 & v13947);
        bool v13950 = (v13949 != 4294967295u);
        if (v13950) {
            _t332 = 13964u;
        } else {
            _t332 = 13951u;
        }
    }
    if (_t332 == 13951u)
    {
        uint v13952 = (v137 + 192u);
        uint v13953 = min(v13952, 2147483584u);
        float4 v13954 = asfloat(h_ByteAddressBuffer(v138).Load4(v13953));
        float v13955 = v13954.x;
        float v13956 = WaveReadLaneFirst(v13955);
        uint v13957 = asuint(v13956);
        float v13958 = v13954.y;
        float v13959 = WaveReadLaneFirst(v13958);
        uint v13960 = asuint(v13959);
        float v13961 = v13954.z;
        float v13962 = WaveReadLaneFirst(v13961);
        uint v13963 = asuint(v13962);
        uint _t2897 = v13957;
        uint _t2898 = v13960;
        uint _t2899 = v13963;
        v13966 = _t2897;
        v13967 = _t2898;
        v13968 = _t2899;
        _t332 = 13965u;
    }
    if (_t332 == 13964u)
    {
        uint _t2900 = v498;
        uint _t2901 = v13944;
        uint _t2902 = v13947;
        v13966 = _t2900;
        v13967 = _t2901;
        v13968 = _t2902;
        _t332 = 13965u;
    }
    if (_t332 == 13965u)
    {
        uint v13969 = (v13938 << 1u);
        uint v13970 = (v13969 & 31u);
        uint v13971 = (32u - v13970);
        uint v13972 = min(2u, v13971);
        uint v13973 = (((v13972 & 31u) == 0u) ? 0u : ((v13967 << (32u - (v13972 & 31u) - (v13970 & 31u))) >> (32u - (v13972 & 31u))));
        uint v13974 = (((v13972 & 31u) == 0u) ? 0u : ((v13968 << (32u - (v13972 & 31u) - (v13970 & 31u))) >> (32u - (v13972 & 31u))));
        uint v13975 = (((v13972 & 31u) == 0u) ? 0u : ((v13966 << (32u - (v13972 & 31u) - (v13970 & 31u))) >> (32u - (v13972 & 31u))));
        uint v13976 = (v13973 << 2u);
        uint v13977 = (v13974 << 4u);
        uint v13978 = (v13976 | v13975);
        uint v13979 = (v13978 | v13977);
        uint v13980 = (v13979 & 255u);
        float v13981 = float(v13980);
        v13984 = v13981;
        _t332 = 13983u;
    }
    if (_t332 == 13982u)
    {
        v13984 = v13904;
        _t332 = 13983u;
    }
    if (_t332 == 13983u)
    {
        float v13985 = trunc(v13984);
        v13989 = (v13913 * v177);
        v13993 = (v13915 * v178);
        float v13994 = round(v13985);
        uint v13995 = (v250 >> 5u);
        v13996 = min(v13995, TITLE_LIMIT);
        float4 v13999 = h_Texture2DArray_float4(v13996).Sample(heap_samp(75u), float3(v13989, v13993, v13994));
        float v14000 = v13999.x;
        float v14001 = v13999.y;
        uint v14002 = (v251 >> 5u);
        v14003 = min(v14002, TITLE_LIMIT);
        float4 v14006 = h_Texture2DArray_float4(v14003).Sample(heap_samp(75u), float3(v13989, v13993, v13994));
        v14007 = v14006.x;
        v14008 = (v14000 + v14000);
        v14009 = (v14001 + v14001);
        v14010 = mad(v14000, 2.0f, -1.0f);
        v14011 = mad(v14001, 2.0f, -1.0f);
        if (v13935) {
            _t332 = 14013u;
        } else {
            _t332 = 14012u;
        }
    }
    if (_t332 == 14012u)
    {
        v14060 = v13904;
        _t332 = 14059u;
    }
    if (_t332 == 14013u)
    {
        float v14014 = (0.5f + v13897);
        v14015 = uint(v14014);
        uint v14016 = (v487 + 16u);
        uint v14017 = min(v14016, 2147483584u);
        float4 v14018 = asfloat(h_ByteAddressBuffer(v488).Load4(v14017));
        float v14019 = v14018.x;
        float v14020 = WaveReadLaneFirst(v14019);
        v14021 = asuint(v14020);
        float v14022 = v14018.y;
        float v14023 = WaveReadLaneFirst(v14022);
        v14024 = asuint(v14023);
        uint v14025 = (v14021 & v498);
        uint v14026 = (v14025 & v14024);
        bool v14027 = (v14026 != 4294967295u);
        if (v14027) {
            _t332 = 14041u;
        } else {
            _t332 = 14028u;
        }
    }
    if (_t332 == 14028u)
    {
        uint v14029 = (v137 + 192u);
        uint v14030 = min(v14029, 2147483584u);
        float4 v14031 = asfloat(h_ByteAddressBuffer(v138).Load4(v14030));
        float v14032 = v14031.x;
        float v14033 = WaveReadLaneFirst(v14032);
        uint v14034 = asuint(v14033);
        float v14035 = v14031.y;
        float v14036 = WaveReadLaneFirst(v14035);
        uint v14037 = asuint(v14036);
        float v14038 = v14031.z;
        float v14039 = WaveReadLaneFirst(v14038);
        uint v14040 = asuint(v14039);
        uint _t2903 = v14034;
        uint _t2904 = v14037;
        uint _t2905 = v14040;
        v14043 = _t2903;
        v14044 = _t2904;
        v14045 = _t2905;
        _t332 = 14042u;
    }
    if (_t332 == 14041u)
    {
        uint _t2906 = v498;
        uint _t2907 = v14021;
        uint _t2908 = v14024;
        v14043 = _t2906;
        v14044 = _t2907;
        v14045 = _t2908;
        _t332 = 14042u;
    }
    if (_t332 == 14042u)
    {
        uint v14046 = (v14015 << 1u);
        uint v14047 = (v14046 & 31u);
        uint v14048 = (32u - v14047);
        uint v14049 = min(2u, v14048);
        uint v14050 = (((v14049 & 31u) == 0u) ? 0u : ((v14044 << (32u - (v14049 & 31u) - (v14047 & 31u))) >> (32u - (v14049 & 31u))));
        uint v14051 = (((v14049 & 31u) == 0u) ? 0u : ((v14045 << (32u - (v14049 & 31u) - (v14047 & 31u))) >> (32u - (v14049 & 31u))));
        uint v14052 = (((v14049 & 31u) == 0u) ? 0u : ((v14043 << (32u - (v14049 & 31u) - (v14047 & 31u))) >> (32u - (v14049 & 31u))));
        uint v14053 = (v14050 << 2u);
        uint v14054 = (v14051 << 4u);
        uint v14055 = (v14053 | v14052);
        uint v14056 = (v14055 | v14054);
        uint v14057 = (v14056 & 255u);
        float v14058 = float(v14057);
        v14060 = v14058;
        _t332 = 14059u;
    }
    if (_t332 == 14059u)
    {
        uint v14061 = uint(v14060);
        uint v14062 = (v14061 << 2u);
        uint v14063 = (12u + v14062);
        uint v14064 = (v14063 + v2558);
        bool v14065 = (v14064 < v2558);
        uint v14066 = (v14065 ? v14063 : v14064);
        uint v14067 = min(v14066, 2147483584u);
        float4 v14068 = float4(asfloat(h_ByteAddressBuffer(v2548).Load(v14067)), 0.0f, 0.0f, 0.0f);
        v14069 = v14068.x;
        bool v14070 = (v13881 < v13897);
        bool v14071 = (v13881 > v13897);
        bool v14072 = (v14070 || v14071);
        if (v14072) {
            _t332 = 14074u;
        } else {
            _t332 = 14073u;
        }
    }
    if (_t332 == 14073u)
    {
        float _t2909 = v14007;
        float _t2910 = v14069;
        float _t2911 = v14010;
        float _t2912 = v14011;
        v14200 = _t2909;
        v14201 = _t2910;
        v14202 = _t2911;
        v14203 = _t2912;
        _t332 = 14199u;
    }
    if (_t332 == 14074u)
    {
        if (v13935) {
            _t332 = 14076u;
        } else {
            _t332 = 14075u;
        }
    }
    if (_t332 == 14075u)
    {
        v14123 = v13904;
        _t332 = 14122u;
    }
    if (_t332 == 14076u)
    {
        float v14077 = (0.5f + v13881);
        v14078 = uint(v14077);
        uint v14079 = (v487 + 16u);
        uint v14080 = min(v14079, 2147483584u);
        float4 v14081 = asfloat(h_ByteAddressBuffer(v488).Load4(v14080));
        float v14082 = v14081.x;
        float v14083 = WaveReadLaneFirst(v14082);
        v14084 = asuint(v14083);
        float v14085 = v14081.y;
        float v14086 = WaveReadLaneFirst(v14085);
        v14087 = asuint(v14086);
        uint v14088 = (v14084 & v498);
        uint v14089 = (v14088 & v14087);
        bool v14090 = (v14089 != 4294967295u);
        if (v14090) {
            _t332 = 14104u;
        } else {
            _t332 = 14091u;
        }
    }
    if (_t332 == 14091u)
    {
        uint v14092 = (v137 + 192u);
        uint v14093 = min(v14092, 2147483584u);
        float4 v14094 = asfloat(h_ByteAddressBuffer(v138).Load4(v14093));
        float v14095 = v14094.x;
        float v14096 = WaveReadLaneFirst(v14095);
        uint v14097 = asuint(v14096);
        float v14098 = v14094.y;
        float v14099 = WaveReadLaneFirst(v14098);
        uint v14100 = asuint(v14099);
        float v14101 = v14094.z;
        float v14102 = WaveReadLaneFirst(v14101);
        uint v14103 = asuint(v14102);
        uint _t2913 = v14097;
        uint _t2914 = v14100;
        uint _t2915 = v14103;
        v14106 = _t2913;
        v14107 = _t2914;
        v14108 = _t2915;
        _t332 = 14105u;
    }
    if (_t332 == 14104u)
    {
        uint _t2916 = v498;
        uint _t2917 = v14084;
        uint _t2918 = v14087;
        v14106 = _t2916;
        v14107 = _t2917;
        v14108 = _t2918;
        _t332 = 14105u;
    }
    if (_t332 == 14105u)
    {
        uint v14109 = (v14078 << 1u);
        uint v14110 = (v14109 & 31u);
        uint v14111 = (32u - v14110);
        uint v14112 = min(2u, v14111);
        uint v14113 = (((v14112 & 31u) == 0u) ? 0u : ((v14107 << (32u - (v14112 & 31u) - (v14110 & 31u))) >> (32u - (v14112 & 31u))));
        uint v14114 = (((v14112 & 31u) == 0u) ? 0u : ((v14108 << (32u - (v14112 & 31u) - (v14110 & 31u))) >> (32u - (v14112 & 31u))));
        uint v14115 = (((v14112 & 31u) == 0u) ? 0u : ((v14106 << (32u - (v14112 & 31u) - (v14110 & 31u))) >> (32u - (v14112 & 31u))));
        uint v14116 = (v14113 << 2u);
        uint v14117 = (v14114 << 4u);
        uint v14118 = (v14116 | v14115);
        uint v14119 = (v14118 | v14117);
        uint v14120 = (v14119 & 255u);
        float v14121 = float(v14120);
        v14123 = v14121;
        _t332 = 14122u;
    }
    if (_t332 == 14122u)
    {
        uint v14124 = uint(v14123);
        uint v14125 = (v14124 << 2u);
        uint v14126 = (12u + v14125);
        uint v14127 = (v14126 + v2558);
        bool v14128 = (v14127 < v2558);
        uint v14129 = (v14128 ? v14126 : v14127);
        uint v14130 = min(v14129, 2147483584u);
        float4 v14131 = float4(asfloat(h_ByteAddressBuffer(v2548).Load(v14130)), 0.0f, 0.0f, 0.0f);
        float v14132 = v14131.x;
        float v14133 = (v14132 + v14069);
        v14134 = (v14133 * 0.5f);
        if (v13935) {
            _t332 = 14136u;
        } else {
            _t332 = 14135u;
        }
    }
    if (_t332 == 14135u)
    {
        v14183 = v13904;
        _t332 = 14182u;
    }
    if (_t332 == 14136u)
    {
        float v14137 = (0.5f + v13881);
        v14138 = uint(v14137);
        uint v14139 = (v487 + 16u);
        uint v14140 = min(v14139, 2147483584u);
        float4 v14141 = asfloat(h_ByteAddressBuffer(v488).Load4(v14140));
        float v14142 = v14141.x;
        float v14143 = WaveReadLaneFirst(v14142);
        v14144 = asuint(v14143);
        float v14145 = v14141.y;
        float v14146 = WaveReadLaneFirst(v14145);
        v14147 = asuint(v14146);
        uint v14148 = (v14144 & v498);
        uint v14149 = (v14148 & v14147);
        bool v14150 = (v14149 != 4294967295u);
        if (v14150) {
            _t332 = 14164u;
        } else {
            _t332 = 14151u;
        }
    }
    if (_t332 == 14151u)
    {
        uint v14152 = (v137 + 192u);
        uint v14153 = min(v14152, 2147483584u);
        float4 v14154 = asfloat(h_ByteAddressBuffer(v138).Load4(v14153));
        float v14155 = v14154.x;
        float v14156 = WaveReadLaneFirst(v14155);
        uint v14157 = asuint(v14156);
        float v14158 = v14154.y;
        float v14159 = WaveReadLaneFirst(v14158);
        uint v14160 = asuint(v14159);
        float v14161 = v14154.z;
        float v14162 = WaveReadLaneFirst(v14161);
        uint v14163 = asuint(v14162);
        uint _t2919 = v14163;
        uint _t2920 = v14160;
        uint _t2921 = v14157;
        v14166 = _t2919;
        v14167 = _t2920;
        v14168 = _t2921;
        _t332 = 14165u;
    }
    if (_t332 == 14164u)
    {
        uint _t2922 = v14147;
        uint _t2923 = v14144;
        uint _t2924 = v498;
        v14166 = _t2922;
        v14167 = _t2923;
        v14168 = _t2924;
        _t332 = 14165u;
    }
    if (_t332 == 14165u)
    {
        uint v14169 = (v14138 << 1u);
        uint v14170 = (v14169 & 31u);
        uint v14171 = (32u - v14170);
        uint v14172 = min(2u, v14171);
        uint v14173 = (((v14172 & 31u) == 0u) ? 0u : ((v14167 << (32u - (v14172 & 31u) - (v14170 & 31u))) >> (32u - (v14172 & 31u))));
        uint v14174 = (((v14172 & 31u) == 0u) ? 0u : ((v14166 << (32u - (v14172 & 31u) - (v14170 & 31u))) >> (32u - (v14172 & 31u))));
        uint v14175 = (((v14172 & 31u) == 0u) ? 0u : ((v14168 << (32u - (v14172 & 31u) - (v14170 & 31u))) >> (32u - (v14172 & 31u))));
        uint v14176 = (v14173 << 2u);
        uint v14177 = (v14174 << 4u);
        uint v14178 = (v14176 | v14175);
        uint v14179 = (v14178 | v14177);
        uint v14180 = (v14179 & 255u);
        float v14181 = float(v14180);
        v14183 = v14181;
        _t332 = 14182u;
    }
    if (_t332 == 14182u)
    {
        float v14184 = trunc(v14183);
        float v14185 = (-2.0f + v14009);
        float v14186 = round(v14184);
        float4 v14187 = h_Texture2DArray_float4(v13996).Sample(heap_samp(75u), float3(v13989, v13993, v14186));
        float v14188 = v14187.x;
        float v14189 = v14187.y;
        float4 v14190 = h_Texture2DArray_float4(v14003).Sample(heap_samp(75u), float3(v13989, v13993, v14186));
        float v14191 = v14190.x;
        float v14192 = (-2.0f + v14008);
        float v14193 = mad(v14188, 2.0f, v14192);
        float v14194 = (v14193 * 0.5f);
        float v14195 = mad(v14189, 2.0f, v14185);
        float v14196 = (v14195 * 0.5f);
        float v14197 = (v14191 + v14007);
        float v14198 = (v14197 * 0.5f);
        float _t2925 = v14198;
        float _t2926 = v14134;
        float _t2927 = v14194;
        float _t2928 = v14196;
        v14200 = _t2925;
        v14201 = _t2926;
        v14202 = _t2927;
        v14203 = _t2928;
        _t332 = 14199u;
    }
    if (_t332 == 14199u)
    {
        uint v14204 = (v2697 + 56u);
        v14206 = (v13909 == 0.0f);
        float v14209 = (v13909 * v13867);
        float v14213 = (v13913 * v15);
        float v14217 = (v13915 * v17);
        float v14218 = (1.0f - v13070);
        float v14219 = saturate(v14218);
        uint v14220 = min(v1494, 2147483584u);
        float4 v14221 = asfloat(h_ByteAddressBuffer(v1495).Load4(v14220));
        float v14222 = v14221.x;
        v14223 = WaveReadLaneFirst(v14222);
        float v14224 = v14221.y;
        float v14225 = WaveReadLaneFirst(v14224);
        float v14226 = v14221.z;
        float v14227 = WaveReadLaneFirst(v14226);
        float v14228 = v14221.w;
        float v14229 = WaveReadLaneFirst(v14228);
        uint v14233 = (v2558 + 1460u);
        float4 _cl92 = asfloat(h_ByteAddressBuffer(v2548).Load4(v14233));
        float v14235 = _cl92.x;
        float v14236 = WaveReadLaneFirst(v14235);
        float v14242 = _cl92.y;
        float v14243 = WaveReadLaneFirst(v14242);
        float v14249 = _cl92.z;
        float v14250 = WaveReadLaneFirst(v14249);
        float v14256 = _cl92.w;
        float v14257 = WaveReadLaneFirst(v14256);
        uint v14258 = (v6 + 352u);
        uint v14259 = (v14258 >> 5u);
        uint v14260 = (v14259 << 2u);
        uint v14261 = v14260;
        float4 v14262 = float4(asfloat(sr252.Load(v14261)), 0.0f, 0.0f, 0.0f);
        float v14263 = v14262.x;
        float v14264 = WaveReadLaneFirst(v14263);
        uint v14265 = asuint(v14264);
        uint v14266 = (v14265 >> 31u);
        bool v14267 = (v14266 != 0u);
        uint v14268 = (v14267 ? HEAP_VIEW_SLOT : v14265);
        uint v14269 = (v14265 << 4u);
        v14270 = (v14267 ? v14269 : 0u);
        v14271 = min(v14268, NULL_SLOT);
        uint v14274 = min(v14270, 2147483584u);
        v14275 = asfloat(h_ByteAddressBuffer(v14271).Load4(v14274));
        float v14276 = v14275.w;
        float v14277 = WaveReadLaneFirst(v14276);
        uint v14281 = (v2558 + 1476u);
        float2 _cl93 = asfloat(h_ByteAddressBuffer(v2548).Load2(v14281));
        float v14283 = _cl93.x;
        float v14284 = WaveReadLaneFirst(v14283);
        float v14290 = _cl93.y;
        float v14291 = WaveReadLaneFirst(v14290);
        uint v14295 = (v2558 + 1728u);
        float2 _cl94 = asfloat(h_ByteAddressBuffer(v2548).Load2(v14295));
        float v14297 = _cl94.x;
        float v14298 = WaveReadLaneFirst(v14297);
        float v14304 = _cl94.y;
        float v14305 = WaveReadLaneFirst(v14304);
        uint v14306 = (v1494 + 112u);
        uint v14307 = min(v14306, 2147483584u);
        float4 v14308 = asfloat(h_ByteAddressBuffer(v1495).Load4(v14307));
        float v14309 = v14308.x;
        float v14310 = WaveReadLaneFirst(v14309);
        float v14311 = v14308.y;
        float v14312 = WaveReadLaneFirst(v14311);
        float v14316 = (v14225 * v177);
        float v14319 = (v14225 * v178);
        float v14324 = (v14236 * v14213);
        float v14328 = (v14236 * v14217);
        v14332 = (v13913 * v14316);
        v14336 = (v13915 * v14319);
        uint v14337 = (v25 + 4800u);
        uint v14338 = (v14337 >> 5u);
        uint v14339 = (v14338 << 2u);
        uint v14340 = v14339;
        float4 v14341 = float4(asfloat(sr252.Load(v14340)), 0.0f, 0.0f, 0.0f);
        float v14342 = v14341.x;
        float v14343 = WaveReadLaneFirst(v14342);
        uint v14344 = asuint(v14343);
        uint v14345 = min(v14344, NULL_SLOT);
        float4 v14348 = h_Texture2D_float4(v14345).Sample(s0, float2(v14324, v14328));
        float v14349 = v14348.x;
        uint v14350 = (v14204 + v2752);
        bool v14351 = (v14350 < v2752);
        uint v14352 = (v14351 ? v14204 : v14350);
        uint v14353 = min(v14352, 2147483584u);
        float4 v14354 = float4(asfloat(h_ByteAddressBuffer(v2742).Load(v14353)), 0.0f, 0.0f, 0.0f);
        float v14355 = v14354.x;
        float v14356 = WaveReadLaneFirst(v14355);
        float v14357 = (v14305 - v14298);
        uint v14358 = (v25 + 3648u);
        uint v14359 = (v14358 >> 5u);
        uint v14360 = (v14359 << 2u);
        uint v14361 = v14360;
        float4 v14362 = float4(asfloat(sr252.Load(v14361)), 0.0f, 0.0f, 0.0f);
        float v14363 = v14362.x;
        float v14364 = WaveReadLaneFirst(v14363);
        uint v14365 = asuint(v14364);
        uint v14366 = min(v14365, NULL_SLOT);
        float4 v14369 = h_Texture2D_float4(v14366).SampleBias(s0, float2(v14332, v14336), v14229);
        float v14370 = v14369.x;
        float v14371 = (v280 * v280);
        float v14372 = mad(v468, 0.0399999991f, 0.0399999991f);
        float v14373 = saturate(v14372);
        float v14374 = mad(v282, v282, v14371);
        float v14375 = mad(v281, v281, v14374);
        float v14376 = rsqrt(v14375);
        float v14377 = mad(v14200, v1508, v14310);
        float v14378 = saturate(v14377);
        float v14379 = log2(v14378);
        float v14380 = (asfloat(0x80000000u) - v14376);
        float v14381 = (v280 * v14380);
        bool v14382 = (v280 == 0.0f);
        bool v14383 = (v14380 == 0.0f);
        bool v14384 = (v14382 || v14383);
        v14385 = (v14384 ? 0.0f : v14381);
        float v14386 = (v282 * v14380);
        bool v14387 = (v282 == 0.0f);
        bool v14388 = (v14387 || v14383);
        v14389 = (v14388 ? 0.0f : v14386);
        float v14390 = (v281 * v14380);
        bool v14391 = (v281 == 0.0f);
        bool v14392 = (v14391 || v14383);
        v14393 = (v14392 ? 0.0f : v14390);
        v14394 = mad(v14200, 2.0f, -1.0f);
        float v14395 = (1.0f / v14357);
        uint v14396 = asuint(v14395);
        float v14397 = (asfloat(0x80000000u) - v14385);
        float v14398 = (v13927 * v14397);
        bool v14399 = (v13927 == 0.0f);
        bool v14400 = (v14397 == 0.0f);
        bool v14401 = (v14399 || v14400);
        float v14402 = (v14401 ? 0.0f : v14398);
        float v14403 = (v14312 * v14379);
        bool v14404 = (v14312 == 0.0f);
        bool v14405 = (v14379 == 0.0f);
        bool v14406 = (v14404 || v14405);
        float v14407 = (v14406 ? 0.0f : v14403);
        float v14408 = (v14223 * v14223);
        v14410 = (v14394 == 0.0f);
        float v14413 = (v14394 * v14201);
        float v14414 = (asfloat(0x80000000u) - v14402);
        float v14415 = mad(v13933, v14389, v14414);
        float v14416 = exp2(v14407);
        float v14417 = mad(v14413, v14209, v13866);
        v14418 = saturate(v14417);
        uint v14420 = (2147483647u & v14396);
        float v14421 = (asfloat(0x80000000u) - v13922);
        float v14422 = (asfloat(0x80000000u) - v14393);
        float v14423 = mad(v14421, v14422, v14415);
        uint v14424 = (v14396 >> 23u);
        uint v14425 = (v14424 & 255u);
        uint v14426 = (v14396 & 8388607u);
        uint v14427 = (v14396 >> 31u);
        bool v14428 = (v14425 == 0u);
        bool v14429 = (v14425 == 255u);
        bool v14430 = (v14426 == 0u);
        uint v14431 = (v14396 & 4194304u);
        bool v14432 = (v14431 != 0u);
        uint v14433 = (v14430 ? 6u : 7u);
        uint v14434 = (v14428 ? v14433 : 8u);
        uint v14435 = (v14429 ? 9u : v14434);
        uint v14436 = (11u - v14435);
        bool v14437 = (v14427 != 0u);
        uint v14438 = (v14437 ? v14436 : v14435);
        uint v14439 = (v14432 ? 1u : 0u);
        bool v14440 = (v14426 != 0u);
        bool v14441 = (v14440 && v14429);
        uint v14442 = (v14441 ? v14439 : v14438);
        uint v14443 = (516u >> v14442);
        uint v14444 = (v14443 & 1u);
        bool v14445 = (v14444 != 0u);
        float v14446 = (1.0f - v14423);
        float v14447 = saturate(v14446);
        float v14448 = (-1.0f + v14416);
        uint v14449 = (v14445 ? v14420 : v14396);
        float v14450 = (v14447 * v14447);
        float v14451 = mad(v14448, v14209, 1.0f);
        float v14452 = (v14450 * v14450);
        float v14453 = (v14451 * v13869);
        bool v14454 = (v14451 == 0.0f);
        bool v14455 = (v13869 == 0.0f);
        bool v14456 = (v14454 || v14455);
        float v14457 = (v14456 ? 0.0f : v14453);
        float v14458 = (v466 + 1.0f);
        float v14459 = (v14452 * v14452);
        float v14460 = (v14457 * v14373);
        bool v14461 = (v14457 == 0.0f);
        bool v14462 = (v14373 == 0.0f);
        bool v14463 = (v14461 || v14462);
        float v14464 = (v14463 ? 0.0f : v14460);
        float v14465 = (asfloat(0x80000000u) - v14418);
        float v14466 = mad(v14458, v14418, v14465);
        float v14467 = asfloat(v13868);
        v14472 = (v14219 * v14467);
        float v14477 = (v14459 * v14450);
        v14478 = mad(v14477, v14466, v14418);
        float v14479 = log2(v14349);
        float v14484 = (v14408 * v14370);
        float v14485 = asfloat(v13870);
        float v14486 = asfloat(v13871);
        float v14493 = max(v14467, v14485);
        float v14501 = max(v14493, v14486);
        float v14502 = (v14243 * v14479);
        bool v14503 = (v14243 == 0.0f);
        bool v14504 = (v14479 == 0.0f);
        bool v14505 = (v14503 || v14504);
        float v14506 = (v14505 ? 0.0f : v14502);
        float v14511 = (v14227 * v14484);
        float v14512 = (v14501 - v14298);
        float v14513 = exp2(v14506);
        float v14514 = mad(v14356, v14418, v14511);
        float v14516 = asfloat(v14449);
        float v14521 = (v14516 * v14512);
        float v14522 = saturate(v14521);
        float v14523 = mad(v283, v14284, v14291);
        float v14524 = saturate(v14523);
        v14529 = (v13069 * v275);
        float v14535 = min(v14514, v14418);
        float v14536 = (asfloat(0x80000000u) - v14464);
        float v14537 = mad(v14522, v14536, v14486);
        float v14538 = mad(v14522, v14536, v14467);
        float v14539 = mad(v14522, v14536, v14485);
        float v14540 = (v14464 * v14522);
        bool v14541 = (v14464 == 0.0f);
        bool v14542 = (v14522 == 0.0f);
        bool v14543 = (v14541 || v14542);
        float v14544 = (v14543 ? 0.0f : v14540);
        float v14545 = (v14535 - v14418);
        float v14546 = mad(v14250, v14513, v14257);
        v14551 = (v14277 * v14524);
        v14555 = (v14219 * v14485);
        v14556 = mad(v14538, v13070, v14544);
        v14557 = mad(v14539, v13070, v14544);
        v14561 = (v14219 * v14486);
        v14562 = mad(v14537, v13070, v14544);
        v14563 = mad(v14545, v14529, v14418);
        float v14564 = (v14546 * v578);
        bool v14565 = (v14546 == 0.0f);
        bool v14566 = (v578 == 0.0f);
        bool v14567 = (v14565 || v14566);
        v14568 = (v14567 ? 0.0f : v14564);
        bool v14570 = (0.0f < v14551);
        bool v14571 = (0.0f > v14551);
        bool v14572 = (v14570 || v14571);
        if (v14572) {
            _t332 = 14574u;
        } else {
            _t332 = 14573u;
        }
    }
    if (_t332 == 14573u)
    {
        v14681 = v14568;
        _t332 = 14680u;
    }
    if (_t332 == 14574u)
    {
        float v14575 = v14275.x;
        float v14576 = WaveReadLaneFirst(v14575);
        v14577 = asuint(v14576);
        float v14578 = v14275.z;
        float v14579 = WaveReadLaneFirst(v14578);
        v14580 = asuint(v14579);
        uint v14581 = (v14270 + 32u);
        uint v14582 = min(v14581, 2147483584u);
        float4 v14583 = asfloat(h_ByteAddressBuffer(v14271).Load4(v14582));
        float v14584 = v14583.x;
        v14585 = WaveReadLaneFirst(v14584);
        float v14586 = v14583.y;
        v14587 = WaveReadLaneFirst(v14586);
        float v14588 = v14583.z;
        v14589 = WaveReadLaneFirst(v14588);
        float v14590 = v14583.w;
        v14591 = WaveReadLaneFirst(v14590);
        bool v14592 = (v14580 == 0u);
        if (v14592) {
            _t332 = 14633u;
        } else {
            _t332 = 14593u;
        }
    }
    if (_t332 == 14593u)
    {
        uint v14594 = (v14580 << 5u);
        uint v14595 = (v14270 + 16u);
        uint v14596 = min(v14595, 2147483584u);
        float4 v14597 = asfloat(h_ByteAddressBuffer(v14271).Load4(v14596));
        float v14598 = v14597.x;
        float v14599 = WaveReadLaneFirst(v14598);
        float v14600 = v14597.y;
        float v14601 = WaveReadLaneFirst(v14600);
        float v14602 = v14597.z;
        float v14603 = WaveReadLaneFirst(v14602);
        float v14604 = v14597.w;
        float v14605 = WaveReadLaneFirst(v14604);
        float v14609 = (v14605 * v17);
        float v14613 = (v14603 * v17);
        float v14614 = mad(v14603, v15, v14609);
        float v14615 = (asfloat(0x80000000u) - v14613);
        float v14616 = mad(v14605, v15, v14615);
        float v14617 = mad(v14601, v14614, v14587);
        float v14618 = mad(v14599, v14616, v14585);
        float v14622 = (v14617 * v13915);
        float v14626 = (v14618 * v13913);
        uint v14627 = (v14594 >> 5u);
        uint v14628 = min(v14627, TITLE_LIMIT);
        float4 v14631 = h_Texture2D_float4(v14628).Sample(s0, float2(v14626, v14622));
        float v14632 = v14631.x;
        v14635 = v14632;
        _t332 = 14634u;
    }
    if (_t332 == 14633u)
    {
        v14635 = 1.0f;
        _t332 = 14634u;
    }
    if (_t332 == 14634u)
    {
        bool v14636 = (v14577 == 0u);
        if (v14636) {
            _t332 = 14647u;
        } else {
            _t332 = 14637u;
        }
    }
    if (_t332 == 14637u)
    {
        uint v14638 = (v14577 << 5u);
        uint v14639 = (v14638 >> 5u);
        uint v14640 = min(v14639, TITLE_LIMIT);
        float4 v14645 = h_Texture2D_float4(v14640).Sample(s2, float2(v15, v17));
        float v14646 = v14645.x;
        v14649 = v14646;
        _t332 = 14648u;
    }
    if (_t332 == 14647u)
    {
        v14649 = 1.0f;
        _t332 = 14648u;
    }
    if (_t332 == 14648u)
    {
        float v14654 = (v14649 * v14591);
        float v14655 = saturate(v14654);
        float v14660 = (v14635 * v14589);
        float v14661 = saturate(v14660);
        float v14666 = (v14655 * v14551);
        float v14671 = (v14666 * v14661);
        float v14679 = max(v14568, v14671);
        v14681 = v14679;
        _t332 = 14680u;
    }
    if (_t332 == 14680u)
    {
        uint v14682 = (v1445 + 116u);
        float v14683 = min(0.800000012f, v14681);
        float v14686 = (v13867 * v13069);
        float v14687 = (1.0f - v14683);
        float v14688 = (v14686 * v14687);
        bool v14689 = (v14686 == 0.0f);
        bool v14690 = (v14687 == 0.0f);
        bool v14691 = (v14689 || v14690);
        v14692 = (v14691 ? 0.0f : v14688);
        uint v14693 = (v14682 + v1473);
        bool v14694 = (v14693 < v1473);
        uint v14695 = (v14694 ? v14682 : v14693);
        uint v14696 = min(v14695, 2147483584u);
        float4 v14697 = float4(asfloat(h_ByteAddressBuffer(v1463).Load(v14696)), 0.0f, 0.0f, 0.0f);
        float v14698 = v14697.x;
        v14699 = WaveReadLaneFirst(v14698);
        bool v14700 = (v14699 == 0.0f);
        if (v14700) {
            _t332 = 14785u;
        } else {
            _t332 = 14701u;
        }
    }
    if (_t332 == 14701u)
    {
        uint v14702 = (v1445 + 48u);
        float v14703 = (1.0f - v13873);
        float v14704 = (-1.5f + v13911);
        float v14705 = (v14692 * v14703);
        bool v14706 = (v14692 == 0.0f);
        bool v14707 = (v14703 == 0.0f);
        bool v14708 = (v14706 || v14707);
        float v14709 = (v14708 ? 0.0f : v14705);
        float v14710 = (v14692 * v14394);
        bool v14711 = (v14706 || v14410);
        float v14712 = (v14711 ? 0.0f : v14710);
        float v14713 = (v13909 * v14712);
        bool v14714 = (v14712 == 0.0f);
        bool v14715 = (v14206 || v14714);
        float v14716 = (v14715 ? 0.0f : v14713);
        float v14717 = mad(v14716, v14699, 1.0f);
        uint v14718 = (v14702 + v1473);
        bool v14719 = (v14718 < v1473);
        uint v14720 = (v14719 ? v14702 : v14718);
        uint v14721 = min(v14720, 2147483584u);
        float4 v14722 = float4(asfloat(h_ByteAddressBuffer(v1463).Load(v14721)), 0.0f, 0.0f, 0.0f);
        float v14723 = v14722.x;
        float v14724 = WaveReadLaneFirst(v14723);
        float v14725 = (v14717 * v14472);
        bool v14726 = (v14717 == 0.0f);
        bool v14727 = (v14472 == 0.0f);
        bool v14728 = (v14726 || v14727);
        float v14729 = (v14728 ? 0.0f : v14725);
        float v14730 = saturate(v14729);
        float v14731 = (v14717 * v14555);
        bool v14732 = (v14555 == 0.0f);
        bool v14733 = (v14726 || v14732);
        float v14734 = (v14733 ? 0.0f : v14731);
        float v14735 = saturate(v14734);
        float v14736 = (v14717 * v14561);
        bool v14737 = (v14561 == 0.0f);
        bool v14738 = (v14726 || v14737);
        float v14739 = (v14738 ? 0.0f : v14736);
        float v14740 = saturate(v14739);
        float v14741 = mad(v14704, v14724, 1.5f);
        float v14742 = (v14709 * v14741);
        bool v14743 = (v14709 == 0.0f);
        bool v14744 = (v14741 == 0.0f);
        bool v14745 = (v14743 || v14744);
        float v14746 = (v14745 ? 0.0f : v14742);
        float v14747 = (v14699 * v14746);
        bool v14748 = (v14746 == 0.0f);
        float v14749 = (v14748 ? 0.0f : v14747);
        float v14750 = (v14749 * v14203);
        bool v14751 = (v14749 == 0.0f);
        bool v14752 = (v14203 == 0.0f);
        bool v14753 = (v14751 || v14752);
        float v14754 = (v14753 ? 0.0f : v14750);
        float v14755 = (v14749 * v14202);
        bool v14756 = (v14202 == 0.0f);
        bool v14757 = (v14751 || v14756);
        float v14758 = (v14757 ? 0.0f : v14755);
        float v14759 = mad(v14754, v635, v13927);
        float v14760 = mad(v14754, v639, v13933);
        float v14761 = mad(v14754, v631, v13922);
        float v14762 = mad(v14758, v515, v14759);
        float v14763 = mad(v14758, v519, v14760);
        float v14764 = mad(v14758, v523, v14761);
        float v14765 = (v14762 * v14762);
        float v14766 = mad(v14763, v14763, v14765);
        float v14767 = mad(v14764, v14764, v14766);
        float v14768 = rsqrt(v14767);
        float v14769 = (v14763 * v14768);
        bool v14770 = (v14763 == 0.0f);
        bool v14771 = (v14768 == 0.0f);
        bool v14772 = (v14770 || v14771);
        float v14773 = (v14772 ? 0.0f : v14769);
        uint v14774 = asuint(v14773);
        float v14775 = (v14762 * v14768);
        bool v14776 = (v14762 == 0.0f);
        bool v14777 = (v14776 || v14771);
        float v14778 = (v14777 ? 0.0f : v14775);
        uint v14779 = asuint(v14778);
        float v14780 = (v14764 * v14768);
        bool v14781 = (v14764 == 0.0f);
        bool v14782 = (v14781 || v14771);
        float v14783 = (v14782 ? 0.0f : v14780);
        uint v14784 = asuint(v14783);
        uint _t2929 = v14774;
        uint _t2930 = v14784;
        uint _t2931 = v14779;
        float _t2932 = v14740;
        float _t2933 = v14735;
        float _t2934 = v14730;
        v14787 = _t2929;
        v14788 = _t2930;
        v14789 = _t2931;
        v14790 = _t2932;
        v14791 = _t2933;
        v14792 = _t2934;
        _t332 = 14786u;
    }
    if (_t332 == 14785u)
    {
        uint _t2935 = v13934;
        uint _t2936 = v13923;
        uint _t2937 = v13928;
        float _t2938 = v14561;
        float _t2939 = v14555;
        float _t2940 = v14472;
        v14787 = _t2935;
        v14788 = _t2936;
        v14789 = _t2937;
        v14790 = _t2938;
        v14791 = _t2939;
        v14792 = _t2940;
        _t332 = 14786u;
    }
    if (_t332 == 14786u)
    {
        float v14793 = (1.0f - v13889);
        uint v14794 = (v1445 + 32u);
        float v14799 = (v14793 * v14529);
        uint v14800 = (v25 + 2976u);
        uint v14801 = (v14800 >> 5u);
        uint v14802 = (v14801 << 2u);
        uint v14803 = v14802;
        float4 v14804 = float4(asfloat(sr252.Load(v14803)), 0.0f, 0.0f, 0.0f);
        float v14805 = v14804.x;
        float v14806 = WaveReadLaneFirst(v14805);
        uint v14807 = asuint(v14806);
        uint v14808 = min(v14807, NULL_SLOT);
        float4 v14811 = h_Texture2D_float4(v14808).Sample(s0, float2(v14332, v14336));
        float v14812 = v14811.x;
        float v14813 = v14811.y;
        uint v14814 = (v14794 + v1473);
        bool v14815 = (v14814 < v1473);
        uint v14816 = (v14815 ? v14794 : v14814);
        uint v14817 = min(v14816, 2147483584u);
        float4 v14818 = float4(asfloat(h_ByteAddressBuffer(v1463).Load(v14817)), 0.0f, 0.0f, 0.0f);
        float v14819 = v14818.x;
        float v14820 = WaveReadLaneFirst(v14819);
        uint v14821 = (v25 + 1600u);
        uint v14822 = (v14821 >> 5u);
        uint v14823 = (v14822 << 2u);
        uint v14824 = v14823;
        float4 v14825 = float4(asfloat(sr252.Load(v14824)), 0.0f, 0.0f, 0.0f);
        float v14826 = v14825.x;
        float v14827 = WaveReadLaneFirst(v14826);
        uint v14828 = asuint(v14827);
        uint v14829 = (v14828 >> 31u);
        bool v14830 = (v14829 != 0u);
        uint v14831 = (v14830 ? HEAP_VIEW_SLOT : v14828);
        uint v14832 = (v14828 << 4u);
        v14833 = min(v14831, NULL_SLOT);
        uint v14836 = min(v14828, 2097151u);
        uint v14837 = (v14836 << 2u);
        uint v14838 = v14837;
        float4 v14839 = float4(asfloat(sr253.Load(v14838)), 0.0f, 0.0f, 0.0f);
        float v14840 = v14839.x;
        float v14841 = WaveReadLaneFirst(v14840);
        uint v14842 = asuint(v14841);
        v14843 = (v14830 ? v14832 : v14842);
        uint v14847 = (v14843 + 504u);
        float4 v14848 = float4(asfloat(h_ByteAddressBuffer(v14833).Load(v14847)), 0.0f, 0.0f, 0.0f);
        float v14849 = v14848.x;
        float v14850 = WaveReadLaneFirst(v14849);
        uint v14851 = asuint(v14850);
        float v14852 = mad(v14813, 2.0f, -1.0f);
        float v14853 = mad(v14812, 2.0f, -1.0f);
        float v14858 = (v14852 * v14799);
        float v14862 = (v14853 * v14799);
        float v14863 = (v14858 * v635);
        bool v14864 = (v14858 == 0.0f);
        bool v14865 = (v635 == 0.0f);
        bool v14866 = (v14864 || v14865);
        float v14867 = (v14866 ? 0.0f : v14863);
        float v14868 = (v14858 * v631);
        bool v14869 = (v631 == 0.0f);
        bool v14870 = (v14864 || v14869);
        float v14871 = (v14870 ? 0.0f : v14868);
        uint v14872 = (v14851 >> 16u);
        uint16_t v14873 = uint16_t(v14872);
        float16_t v14874 = asfloat16(v14873);
        float v14875 = float(v14874);
        float v14876 = (asfloat(0x80000000u) - v14875);
        v14877 = mad(0.503921568f, 1.0f, v14876);
        float v14878 = mad(v14862, v515, v14867);
        float v14879 = (v14858 * v639);
        bool v14880 = (v639 == 0.0f);
        bool v14881 = (v14864 || v14880);
        float v14882 = (v14881 ? 0.0f : v14879);
        float v14883 = mad(v14862, v523, v14871);
        float v14888 = (v14820 * v14791);
        v14889 = asuint(v14888);
        float v14890 = mad(v14862, v519, v14882);
        v14891 = asfloat(v14789);
        float v14892 = mad(v14223, v14878, v14891);
        v14893 = asfloat(v14788);
        float v14894 = mad(v14223, v14883, v14893);
        float v14898 = (v14820 * v14790);
        v14899 = asuint(v14898);
        v14900 = asfloat(v14787);
        float v14901 = mad(v14223, v14890, v14900);
        float v14902 = (v14892 * v14892);
        float v14906 = (v14820 * v14792);
        v14907 = asuint(v14906);
        float v14908 = mad(v14901, v14901, v14902);
        float v14909 = mad(v14894, v14894, v14908);
        float v14910 = rsqrt(v14909);
        float v14911 = (v14877 * v14681);
        bool v14912 = (v14877 == 0.0f);
        bool v14913 = (v14681 == 0.0f);
        bool v14914 = (v14912 || v14913);
        v14915 = (v14914 ? 0.0f : v14911);
        float v14916 = (v14894 * v14910);
        bool v14917 = (v14894 == 0.0f);
        bool v14918 = (v14910 == 0.0f);
        bool v14919 = (v14917 || v14918);
        v14920 = (v14919 ? 0.0f : v14916);
        v14921 = asuint(v14920);
        float v14922 = (v14892 * v14910);
        bool v14923 = (v14892 == 0.0f);
        bool v14924 = (v14923 || v14918);
        v14925 = (v14924 ? 0.0f : v14922);
        v14926 = asuint(v14925);
        float v14927 = (v14901 * v14910);
        bool v14928 = (v14901 == 0.0f);
        bool v14929 = (v14928 || v14918);
        v14930 = (v14929 ? 0.0f : v14927);
        v14931 = asuint(v14930);
        bool v14932 = (0.0f < v13068);
        bool v14933 = (0.0f > v13068);
        bool v14934 = (v14932 || v14933);
        if (v14934) {
            _t332 = 14936u;
        } else {
            _t332 = 14935u;
        }
    }
    if (_t332 == 14935u)
    {
        float _t2941 = v14557;
        float _t2942 = v14562;
        float _t2943 = v14556;
        float _t2944 = v14202;
        v15151 = _t2941;
        v15152 = _t2942;
        v15153 = _t2943;
        v15154 = _t2944;
        _t332 = 15150u;
    }
    if (_t332 == 14936u)
    {
        float v14937 = (v14891 * v14385);
        bool v14938 = (v14891 == 0.0f);
        bool v14939 = (v14385 == 0.0f);
        bool v14940 = (v14938 || v14939);
        float v14941 = (v14940 ? 0.0f : v14937);
        float v14942 = (1.0f / v13072);
        float v14943 = mad(v14900, v14389, v14941);
        float v14944 = mad(v14893, v14393, v14943);
        float v14945 = (v14942 * v14942);
        float v14946 = (1.0f + v13072);
        float v14947 = (16.5f * v14557);
        bool v14948 = (v14557 == 0.0f);
        float v14949 = (v14948 ? 0.0f : v14947);
        float v14950 = saturate(v14944);
        float v14951 = (1.0f - v14944);
        float v14952 = saturate(v14951);
        float v14953 = (-1.0f + v13072);
        float v14954 = (1.0f / v14946);
        float v14955 = mad(16.5f, v14556, v14949);
        float v14956 = (asfloat(0x80000000u) - v14950);
        float v14957 = mad(v14956, v14950, 1.0f);
        float v14958 = (v14952 * v14952);
        uint v14962 = (v14843 + 324u);
        float4 v14963 = float4(asfloat(h_ByteAddressBuffer(v14833).Load(v14962)), 0.0f, 0.0f, 0.0f);
        float v14964 = v14963.x;
        float v14965 = WaveReadLaneFirst(v14964);
        bool v14967 = (v13068 == 0.0f);
        float v14968 = (0.333333343f * v13068);
        float v14969 = mad(16.5f, v14562, v14955);
        float v14970 = saturate(v14969);
        float v14971 = (asfloat(0x80000000u) - v14945);
        float v14972 = mad(v14971, v14957, 1.0f);
        float v14974 = (v14958 * v14958);
        float v14975 = (v14953 * v14954);
        bool v14976 = (v14953 == 0.0f);
        bool v14977 = (v14954 == 0.0f);
        bool v14978 = (v14976 || v14977);
        float v14979 = (v14978 ? 0.0f : v14975);
        float v14980 = (v14970 - v14556);
        float v14984 = max(0.0f, v14972);
        float v14989 = (v14974 * v14952);
        float v14990 = (asfloat(0x80000000u) - v14974);
        float v14991 = mad(v14990, v14952, 1.0f);
        float v14992 = (v14979 * v14979);
        float v14993 = (v14970 - v14557);
        float v14994 = sqrt(v14984);
        float v14995 = (v14970 - v14562);
        float v14996 = mad(v14992, v14991, v14989);
        float v14997 = (asfloat(0x80000000u) - v14992);
        float v14998 = mad(v14997, v14991, v14991);
        float v14999 = (1.0f / v14965);
        float v15000 = (v14994 * v13068);
        bool v15001 = (v14994 == 0.0f);
        bool v15002 = (v15001 || v14967);
        float v15003 = (v15002 ? 0.0f : v15000);
        float v15004 = (1.0f - v14994);
        float v15005 = (0.333333343f * v15003);
        bool v15006 = (v15003 == 0.0f);
        float v15007 = (v15006 ? 0.0f : v15005);
        float v15008 = (v15004 * v15004);
        float v15009 = (v14968 * v14999);
        bool v15010 = (v14968 == 0.0f);
        bool v15011 = (v14999 == 0.0f);
        bool v15012 = (v15010 || v15011);
        float v15013 = (v15012 ? 0.0f : v15009);
        float v15014 = saturate(v15013);
        uint v15015 = (v25 + 4928u);
        uint v15016 = (v15015 >> 5u);
        uint v15017 = (v15016 << 2u);
        uint v15018 = v15017;
        float4 v15019 = float4(asfloat(sr252.Load(v15018)), 0.0f, 0.0f, 0.0f);
        float v15020 = v15019.x;
        float v15021 = WaveReadLaneFirst(v15020);
        uint v15022 = asuint(v15021);
        uint v15023 = min(v15022, NULL_SLOT);
        float4 v15028 = h_Texture2D_float4(v15023).SampleLevel(s2, float2(v15007, 0.0f), 0.0f);
        float v15029 = v15028.x;
        float v15030 = v15028.y;
        float v15031 = v15028.z;
        float4 v15032 = h_Texture2D_float4(v15023).SampleLevel(s2, float2(v15007, 1.0f), 0.0f);
        float v15033 = v15032.x;
        float v15034 = v15032.y;
        float v15035 = v15032.z;
        float v15036 = (v15008 * v15008);
        float v15037 = (v15036 * v15004);
        bool v15038 = (v15036 == 0.0f);
        bool v15039 = (v15004 == 0.0f);
        bool v15040 = (v15038 || v15039);
        float v15041 = (v15040 ? 0.0f : v15037);
        float v15042 = mad(v15041, v14980, v14556);
        float v15043 = mad(v15041, v14993, v14557);
        float v15044 = mad(v15041, v14995, v14562);
        float v15045 = (v14998 * v14998);
        float v15046 = (asfloat(0x80000000u) - v15042);
        float v15047 = mad(v15046, v14996, 1.0f);
        float v15048 = (asfloat(0x80000000u) - v15043);
        float v15049 = mad(v15048, v14996, 1.0f);
        float v15050 = (v15042 * v14996);
        bool v15051 = (v15042 == 0.0f);
        bool v15052 = (v14996 == 0.0f);
        bool v15053 = (v15051 || v15052);
        float v15054 = (v15053 ? 0.0f : v15050);
        float v15055 = (asfloat(0x80000000u) - v15044);
        float v15056 = mad(v15055, v14996, 1.0f);
        float v15057 = (v15043 * v14996);
        bool v15058 = (v15043 == 0.0f);
        bool v15059 = (v15058 || v15052);
        float v15060 = (v15059 ? 0.0f : v15057);
        float v15061 = (1.0f / v15047);
        float v15062 = (v15044 * v14996);
        bool v15063 = (v15044 == 0.0f);
        bool v15064 = (v15063 || v15052);
        float v15065 = (v15064 ? 0.0f : v15062);
        float v15066 = (v15045 * v15042);
        bool v15067 = (v15045 == 0.0f);
        bool v15068 = (v15067 || v15051);
        float v15069 = (v15068 ? 0.0f : v15066);
        float v15070 = (v15045 * v15043);
        bool v15071 = (v15067 || v15058);
        float v15072 = (v15071 ? 0.0f : v15070);
        float v15073 = (v15045 * v15044);
        bool v15074 = (v15067 || v15063);
        float v15075 = (v15074 ? 0.0f : v15073);
        float v15076 = (1.0f / v15049);
        float v15077 = sqrt(v15054);
        float v15078 = sqrt(v15060);
        float v15079 = (asfloat(0x80000000u) - v14998);
        float v15080 = mad(v15072, v15076, v15079);
        float v15081 = mad(v15072, v15076, v14996);
        float v15082 = sqrt(v15065);
        float v15083 = mad(v15069, v15061, v15079);
        float v15084 = mad(v15069, v15061, v14996);
        float v15085 = (1.0f / v15056);
        float v15086 = (v15083 * v15077);
        bool v15087 = (v15083 == 0.0f);
        bool v15088 = (v15077 == 0.0f);
        bool v15089 = (v15087 || v15088);
        float v15090 = (v15089 ? 0.0f : v15086);
        float v15091 = mad(v15075, v15085, v15079);
        float v15092 = mad(v15075, v15085, v14996);
        float v15093 = (v15091 * v15082);
        bool v15094 = (v15091 == 0.0f);
        bool v15095 = (v15082 == 0.0f);
        bool v15096 = (v15094 || v15095);
        float v15097 = (v15096 ? 0.0f : v15093);
        float v15098 = mad(v15029, 4.0f, -2.0f);
        float v15099 = mad(v15033, 4.0f, -2.0f);
        float v15100 = mad(v15030, 4.0f, -2.0f);
        float v15101 = mad(v15034, 4.0f, -2.0f);
        float v15102 = mad(v15031, 4.0f, -2.0f);
        float v15103 = mad(v15035, 4.0f, -2.0f);
        float v15104 = mad(v15099, v15077, v15098);
        float v15105 = (v15080 * v15078);
        bool v15106 = (v15080 == 0.0f);
        bool v15107 = (v15078 == 0.0f);
        bool v15108 = (v15106 || v15107);
        float v15109 = (v15108 ? 0.0f : v15105);
        float v15110 = mad(v15101, v15078, v15100);
        float v15111 = (v15014 * v15014);
        float v15112 = mad(v15103, v15082, v15102);
        float v15113 = mad(v15090, v15104, v15084);
        float v15114 = (-2.0f * v15014);
        float v15115 = (v15114 + 3.0f);
        float v15116 = mad(v15109, v15110, v15081);
        float v15117 = mad(v15097, v15112, v15092);
        float v15118 = (2.37067437f * v15113);
        bool v15119 = (v15113 == 0.0f);
        float v15120 = (v15119 ? 0.0f : v15118);
        float v15121 = (-0.513885021f * v15113);
        float v15122 = (v15119 ? 0.0f : v15121);
        float v15123 = (0.00529820006f * v15113);
        float v15124 = (v15119 ? 0.0f : v15123);
        float v15129 = (v15111 * v13071);
        float v15130 = mad(-0.900040507f, v15116, v15120);
        float v15131 = mad(1.42530358f, v15116, v15122);
        float v15132 = mad(-0.0146949003f, v15116, v15124);
        float v15137 = (v15129 * v15115);
        float v15138 = mad(-0.470633805f, v15117, v15130);
        float v15139 = saturate(v15138);
        float v15140 = mad(0.0885813981f, v15117, v15131);
        float v15141 = saturate(v15140);
        float v15142 = mad(1.00939679f, v15117, v15132);
        float v15143 = saturate(v15142);
        float v15144 = (v15139 - v14556);
        float v15145 = (v15141 - v14557);
        float v15146 = (v15143 - v14562);
        float v15147 = mad(v15144, v15137, v14556);
        float v15148 = mad(v15145, v15137, v14557);
        float v15149 = mad(v15146, v15137, v14562);
        float _t2945 = v15148;
        float _t2946 = v15149;
        float _t2947 = v15147;
        float _t2948 = v15145;
        v15151 = _t2945;
        v15152 = _t2946;
        v15153 = _t2947;
        v15154 = _t2948;
        _t332 = 15150u;
    }
    if (_t332 == 15150u)
    {
        uint v15155 = (v1445 + 372u);
        uint v15156 = (v137 + 80u);
        uint v15157 = min(v15156, 2147483584u);
        float4 v15158 = asfloat(h_ByteAddressBuffer(v138).Load4(v15157));
        float v15159 = v15158.w;
        v15160 = WaveReadLaneFirst(v15159);
        uint v15161 = (v15155 + v1473);
        bool v15162 = (v15161 < v1473);
        uint v15163 = (v15162 ? v15155 : v15161);
        uint v15164 = min(v15163, 2147483584u);
        float4 v15165 = float4(asfloat(h_ByteAddressBuffer(v1463).Load(v15164)), 0.0f, 0.0f, 0.0f);
        float v15166 = v15165.x;
        float v15167 = WaveReadLaneFirst(v15166);
        uint v15168 = asuint(v15167);
        bool v15169 = (v15160 <= 0.0f);
        v15170 = (v15168 != 0u);
        if (v15169) {
            _t332 = 15271u;
        } else {
            _t332 = 15171u;
        }
    }
    if (_t332 == 15171u)
    {
        uint v15172 = QuadReadLaneAt(v14926, 0u);
        uint v15173 = QuadReadLaneAt(v14926, 1u);
        uint v15174 = QuadReadLaneAt(v14931, 0u);
        uint v15175 = QuadReadLaneAt(v14931, 1u);
        uint v15176 = QuadReadLaneAt(v14931, 2u);
        uint v15177 = QuadReadLaneAt(v14926, 2u);
        uint v15178 = QuadReadLaneAt(v14789, 0u);
        uint v15179 = QuadReadLaneAt(v14789, 1u);
        uint v15180 = QuadReadLaneAt(v14789, 2u);
        uint v15181 = QuadReadLaneAt(v14921, 0u);
        uint v15182 = QuadReadLaneAt(v14921, 1u);
        uint v15183 = QuadReadLaneAt(v14921, 2u);
        uint v15184 = QuadReadLaneAt(v14787, 0u);
        uint v15185 = QuadReadLaneAt(v14787, 1u);
        uint v15186 = QuadReadLaneAt(v14787, 2u);
        uint v15187 = QuadReadLaneAt(v14788, 0u);
        uint v15188 = QuadReadLaneAt(v14788, 1u);
        uint v15189 = QuadReadLaneAt(v14788, 2u);
        float v15190 = asfloat(v15173);
        float v15191 = asfloat(v15172);
        float v15192 = (v15190 - v15191);
        float v15193 = asfloat(v15175);
        float v15194 = asfloat(v15174);
        float v15195 = (v15193 - v15194);
        float v15196 = asfloat(v15176);
        float v15197 = (v15196 - v15194);
        float v15198 = asfloat(v15177);
        float v15199 = (v15198 - v15191);
        float v15200 = (v15192 * v15192);
        float v15201 = asfloat(v15179);
        float v15202 = asfloat(v15178);
        float v15203 = (v15201 - v15202);
        float v15204 = asfloat(v15180);
        float v15205 = (v15204 - v15202);
        uint v15209 = (v2558 + 1568u);
        float4 v15210 = float4(asfloat(h_ByteAddressBuffer(v2548).Load(v15209)), 0.0f, 0.0f, 0.0f);
        float v15211 = v15210.x;
        float v15212 = WaveReadLaneFirst(v15211);
        float v15213 = (v15199 * v15199);
        float v15214 = asfloat(v15182);
        float v15215 = asfloat(v15181);
        float v15216 = (v15214 - v15215);
        float v15217 = mad(v15195, v15195, v15200);
        float v15218 = asfloat(v15183);
        float v15219 = (v15218 - v15215);
        float v15220 = asfloat(v15185);
        float v15221 = asfloat(v15184);
        float v15222 = (v15220 - v15221);
        float v15223 = (v15203 * v15203);
        float v15224 = asfloat(v15186);
        float v15225 = (v15224 - v15221);
        float v15226 = (v15205 * v15205);
        float v15227 = mad(v15197, v15197, v15213);
        float v15228 = asfloat(v15188);
        float v15229 = asfloat(v15187);
        float v15230 = (v15228 - v15229);
        float v15231 = mad(v15222, v15222, v15223);
        float v15232 = asfloat(v15189);
        float v15233 = (v15232 - v15229);
        float v15234 = mad(v15225, v15225, v15226);
        float v15235 = mad(v15216, v15216, v15217);
        float v15236 = mad(v15219, v15219, v15227);
        float v15237 = mad(v15230, v15230, v15231);
        float v15240 = (v15160 * 0.159154937f);
        float v15241 = mad(v15233, v15233, v15234);
        float v15242 = (v15236 + v15235);
        float v15243 = (v15212 + 1.0f);
        float v15244 = (v15241 + v15237);
        float v15249 = (v15240 * v15242);
        float v15253 = (v15240 * v15244);
        float v15258 = (v15249 * v15243);
        float v15262 = (v15253 * v15243);
        float v15263 = min(0.180000007f, v15258);
        float v15264 = min(0.180000007f, v15262);
        float v15265 = sqrt(v15263);
        float v15266 = sqrt(v15264);
        float v15267 = (v15265 + v14563);
        float v15268 = saturate(v15267);
        float v15269 = (v14478 + v15266);
        float v15270 = saturate(v15269);
        float _t2949 = v15268;
        float _t2950 = v15270;
        float _t2951 = v15244;
        v15273 = _t2949;
        v15274 = _t2950;
        v15275 = _t2951;
        _t332 = 15272u;
    }
    if (_t332 == 15271u)
    {
        float _t2952 = v14563;
        float _t2953 = v14478;
        float _t2954 = v15154;
        v15273 = _t2952;
        v15274 = _t2953;
        v15275 = _t2954;
        _t332 = 15272u;
    }
    if (_t332 == 15272u)
    {
        v15276 = (1.0f - v15274);
        v15277 = (1.0f / v284);
        float v15278 = (v285 * v15277);
        bool v15279 = (v285 == 0.0f);
        bool v15280 = (v15277 == 0.0f);
        bool v15281 = (v15279 || v15280);
        v15282 = (v15281 ? 0.0f : v15278);
        float v15283 = (v286 * v15277);
        bool v15284 = (v286 == 0.0f);
        bool v15285 = (v15284 || v15280);
        v15286 = (v15285 ? 0.0f : v15283);
        if (v2597) {
            _t332 = 15288u;
        } else {
            _t332 = 15287u;
        }
    }
    if (_t332 == 15287u)
    {
        float _t2955 = v15286;
        float _t2956 = v15282;
        float _t2957 = v1;
        float _t2958 = v13212;
        float _t2959 = v611;
        float _t2960 = v14418;
        float _t2961 = v578;
        float _t2962 = v14915;
        uint _t2963 = v14889;
        uint _t2964 = v14899;
        uint _t2965 = v14907;
        float _t2966 = v14930;
        float _t2967 = v14925;
        float _t2968 = v14920;
        float _t2969 = v15276;
        float _t2970 = v14877;
        float _t2971 = v15273;
        float _t2972 = v15151;
        float _t2973 = v15152;
        uint _t2974 = v14787;
        uint _t2975 = v14788;
        uint _t2976 = v14789;
        float _t2977 = v15277;
        float _t2978 = v15153;
        float _t2979 = v285;
        float _t2980 = v15275;
        v15535 = _t2955;
        v15536 = _t2956;
        v15537 = _t2957;
        v15538 = _t2958;
        v15539 = _t2959;
        v15540 = _t2960;
        v15541 = _t2961;
        v15542 = _t2962;
        v15543 = _t2963;
        v15544 = _t2964;
        v15545 = _t2965;
        v15546 = _t2966;
        v15547 = _t2967;
        v15548 = _t2968;
        v15549 = _t2969;
        v15550 = _t2970;
        v15551 = _t2971;
        v15552 = _t2972;
        v15553 = _t2973;
        v15554 = _t2974;
        v15555 = _t2975;
        v15556 = _t2976;
        v15557 = _t2977;
        v15558 = _t2978;
        v15559 = _t2979;
        v15560 = _t2980;
        _t332 = 15534u;
    }
    if (_t332 == 15288u)
    {
        float v15289 = abs(v13218);
        float v15290 = abs(v13219);
        float v15291 = (v15289 + v15290);
        bool v15292 = (0.0f <= v13222);
        float v15293 = (1.0f - v14418);
        float v15294 = mad(-0.0464609563f, v13224, 1.0f);
        float v15295 = abs(v13222);
        float v15296 = (v15291 + v15295);
        float v15297 = saturate(v15293);
        float v15298 = (1.0f - v15293);
        float v15299 = saturate(v15298);
        float v15300 = (v15170 ? 0.149019614f : 0.0235294122f);
        float v15301 = (1.0f / v15296);
        float v15302 = (v13223 * v13223);
        float v15303 = saturate(v578);
        float v15304 = sqrt(v15294);
        float v15305 = mad(v13221, v13221, v15302);
        float v15306 = (v15292 ? 1.0f : -1.0f);
        float v15307 = (v15306 * v13219);
        bool v15308 = (v15306 == 0.0f);
        bool v15309 = (v13219 == 0.0f);
        bool v15310 = (v15308 || v15309);
        float v15311 = (v15310 ? 0.0f : v15307);
        float v15314 = (0.99000001f * v15303);
        float v15315 = (v13219 * v15301);
        bool v15316 = (v15301 == 0.0f);
        bool v15317 = (v15309 || v15316);
        float v15318 = (v15317 ? 0.0f : v15315);
        float v15319 = (asfloat(0x80000000u) - v15301);
        float v15320 = (v13222 * v15319);
        bool v15321 = (v13222 == 0.0f);
        bool v15322 = (v15319 == 0.0f);
        bool v15323 = (v15321 || v15322);
        float v15324 = (v15323 ? 0.0f : v15320);
        float v15325 = saturate(v15324);
        float v15326 = (v13218 * v15301);
        bool v15327 = (v13218 == 0.0f);
        bool v15328 = (v15327 || v15316);
        float v15329 = (v15328 ? 0.0f : v15326);
        float v15330 = mad(v13220, v13220, v15305);
        float v15331 = (v15311 * v13219);
        bool v15332 = (v15311 == 0.0f);
        bool v15333 = (v15332 || v15309);
        float v15334 = (v15333 ? 0.0f : v15331);
        bool v15335 = (0.0f <= v15318);
        float v15336 = (v15282 - v1);
        float v15337 = (v15286 - v2);
        float v15338 = rsqrt(v15330);
        float v15339 = (asfloat(0x80000000u) - v15325);
        float v15340 = (v15335 ? v15325 : v15339);
        bool v15341 = (0.0f <= v15329);
        float v15342 = mad(v15297, 0.300000012f, 0.699999988f);
        float v15343 = mad(v13219, v15301, v15340);
        float v15344 = (v15341 ? v15325 : v15339);
        float v15345 = (v15306 + v13222);
        float v15346 = (v15342 - v15297);
        float v15347 = (v15338 * v13221);
        bool v15348 = (v15338 == 0.0f);
        bool v15349 = (v13221 == 0.0f);
        bool v15350 = (v15348 || v15349);
        float v15351 = (v15350 ? 0.0f : v15347);
        float v15352 = mad(2047.5f, v15343, 2047.5f);
        float v15353 = mad(v13218, v15301, v15344);
        float v15354 = (1.0f / v15345);
        float v15355 = (asfloat(0x80000000u) - v15346);
        float v15356 = mad(v15355, v15303, v15299);
        float v15360 = (v15314 * v14877);
        uint v15361 = uint(v15352);
        float v15362 = mad(2047.5f, v15353, 2047.5f);
        float v15363 = (1.0f - v15356);
        float v15364 = saturate(v15363);
        float v15365 = (v15338 * v13223);
        bool v15366 = (v13223 == 0.0f);
        bool v15367 = (v15348 || v15366);
        float v15368 = (v15367 ? 0.0f : v15365);
        uint v15369 = uint(v15362);
        float v15370 = (v15354 * v13218);
        bool v15371 = (v15354 == 0.0f);
        bool v15372 = (v15371 || v15327);
        float v15373 = (v15372 ? 0.0f : v15370);
        float v15374 = saturate(v13217);
        uint v15375 = (v15369 << 12u);
        uint v15376 = (v15375 | v15361);
        float v15377 = (v15373 * v13219);
        bool v15378 = (v15373 == 0.0f);
        bool v15379 = (v15378 || v15309);
        float v15380 = (v15379 ? 0.0f : v15377);
        float v15381 = (asfloat(0x80000000u) - v15306);
        float v15382 = mad(v15373, v13218, v15381);
        uint v15383 = (v15361 & 255u);
        float v15384 = float(v15383);
        float v15385 = mad(15.0f, v15374, 0.5f);
        uint v15386 = (v15376 >> 8u);
        uint v15387 = (v15386 & 255u);
        float v15388 = float(v15387);
        float v15389 = (v15380 * v15306);
        bool v15390 = (v15380 == 0.0f);
        bool v15391 = (v15390 || v15308);
        float v15392 = (v15391 ? 0.0f : v15389);
        float v15393 = (v15368 * v15382);
        bool v15394 = (v15368 == 0.0f);
        bool v15395 = (v15382 == 0.0f);
        bool v15396 = (v15394 || v15395);
        float v15397 = (v15396 ? 0.0f : v15393);
        float v15400 = (0.00392156886f * v15384);
        float v15401 = mad(v15334, v15354, -1.0f);
        uint v15402 = (v15376 >> 16u);
        uint v15403 = (v15402 & 255u);
        float v15404 = float(v15403);
        float v15405 = (v15368 * v15392);
        bool v15406 = (v15392 == 0.0f);
        bool v15407 = (v15394 || v15406);
        float v15408 = (v15407 ? 0.0f : v15405);
        float v15409 = (v15338 * v13220);
        bool v15410 = (v13220 == 0.0f);
        bool v15411 = (v15348 || v15410);
        float v15412 = (v15411 ? 0.0f : v15409);
        float v15413 = mad(v15351, v15380, v15397);
        float v15414 = abs(v13214);
        float v15415 = abs(v13215);
        float v15416 = (v15414 + v15415);
        float v15419 = (0.00392156886f * v15404);
        uint v15420 = asuint(v15419);
        float v15421 = mad(v15351, v15401, v15408);
        float v15422 = (1.0f - v15304);
        float v15423 = mad(v15412, v13218, v15413);
        float v15424 = abs(v13216);
        float v15425 = (v15416 + v15424);
        float v15432 = WaveReadLaneFirst(asfloat(h_t252_7));
        uint v15433 = asuint(v15432);
        uint v15434 = (v15433 >> 31u);
        bool v15435 = (v15434 != 0u);
        uint v15436 = (v15435 ? HEAP_VIEW_SLOT : v15433);
        uint v15437 = (v15433 << 4u);
        uint v15438 = min(v15436, NULL_SLOT);
        float v15446 = WaveReadLaneFirst(asfloat(h_t253_19));
        uint v15447 = asuint(v15446);
        uint v15448 = (v15435 ? v15437 : v15447);
        uint v15452 = (v15448 + 68u);
        float2 _cl95 = asfloat(h_ByteAddressBuffer(v15438).Load2(v15452));
        float v15454 = _cl95.x;
        float v15455 = WaveReadLaneFirst(v15454);
        float v15461 = _cl95.y;
        float v15462 = WaveReadLaneFirst(v15461);
        float v15463 = mad(v15412, v15311, v15421);
        uint v15464 = (v107 & 255u);
        float v15465 = float(v15464);
        float v15466 = sqrt(v15422);
        float v15469 = (0.00392156886f * v15388);
        bool v15470 = (0.0f > v15463);
        float v15471 = abs(v15423);
        float v15472 = abs(v15463);
        bool v15473 = (v15471 < v15472);
        float v15474 = (1.0f / v15425);
        float v15477 = (0.00392156886f * v15465);
        uint v15478 = asuint(v15477);
        float v15479 = min(v15471, v15472);
        uint v15480 = (v15470 ? 2u : 0u);
        bool v15481 = (0.0f > v15423);
        uint v15482 = (v15473 ? 1u : 0u);
        float v15483 = mad(0.0f, 0.5f, 0.5f);
        float v15484 = saturate(v15483);
        uint v15485 = (v107 >> 8u);
        uint v15486 = (v15485 & 255u);
        float v15487 = float(v15486);
        uint v15488 = asuint(v15487);
        float v15489 = (1.41421354f * v15479);
        bool v15490 = (v15479 == 0.0f);
        float v15491 = (v15490 ? 0.0f : v15489);
        uint v15492 = asuint(v15491);
        uint v15493 = (v15481 ? 4u : 0u);
        float v15494 = (v13214 * v15474);
        bool v15495 = (v13214 == 0.0f);
        bool v15496 = (v15474 == 0.0f);
        bool v15497 = (v15495 || v15496);
        float v15498 = (v15497 ? 0.0f : v15494);
        float v15501 = (0.00392156886f * v15487);
        float v15502 = mad(v15455, 0.5f, v15336);
        uint v15503 = (v15480 | v15493);
        uint v15504 = (v15503 | v15482);
        uint v15505 = uint(v15385);
        float v15506 = (v13215 * v15474);
        bool v15507 = (v13215 == 0.0f);
        bool v15508 = (v15507 || v15496);
        float v15509 = (v15508 ? 0.0f : v15506);
        float v15510 = (asfloat(0x80000000u) - v15474);
        float v15511 = (v13216 * v15510);
        bool v15512 = (v13216 == 0.0f);
        bool v15513 = (v15510 == 0.0f);
        bool v15514 = (v15512 || v15513);
        float v15515 = (v15514 ? 0.0f : v15511);
        float v15516 = saturate(v15515);
        float v15517 = mad(v15462, 0.5f, v15337);
        uint v15518 = (v15504 << 4u);
        uint v15519 = (v15518 | v15505);
        bool v15520 = (0.0f <= v15509);
        float v15521 = float(v15519);
        uint v15522 = asuint(v15521);
        float v15523 = (asfloat(0x80000000u) - v15516);
        float v15524 = (v15520 ? v15516 : v15523);
        bool v15525 = (0.0f <= v15498);
        float v15528 = (0.00392156886f * v15521);
        float v15529 = mad(v13215, v15474, v15524);
        float v15530 = (v15525 ? v15516 : v15523);
        float v15531 = mad(v15529, 0.5f, 0.5f);
        float v15532 = mad(v13214, v15474, v15530);
        float v15533 = mad(v15532, 0.5f, 0.5f);
        float _t2981 = v15517;
        float _t2982 = v15502;
        float _t2983 = v15533;
        float _t2984 = v15533;
        float _t2985 = v15360;
        float _t2986 = v15300;
        float _t2987 = v15466;
        float _t2988 = v13212;
        uint _t2989 = v15522;
        uint _t2990 = v15488;
        uint _t2991 = v15519;
        float _t2992 = v15529;
        float _t2993 = v15532;
        float _t2994 = v15516;
        float _t2995 = v15364;
        float _t2996 = v15531;
        float _t2997 = v15528;
        float _t2998 = v15400;
        float _t2999 = v15469;
        uint _t3000 = v15420;
        uint _t3001 = v15478;
        uint _t3002 = v15492;
        float _t3003 = v15466;
        float _t3004 = v15501;
        float _t3005 = v15466;
        float _t3006 = v15484;
        v15535 = _t2981;
        v15536 = _t2982;
        v15537 = _t2983;
        v15538 = _t2984;
        v15539 = _t2985;
        v15540 = _t2986;
        v15541 = _t2987;
        v15542 = _t2988;
        v15543 = _t2989;
        v15544 = _t2990;
        v15545 = _t2991;
        v15546 = _t2992;
        v15547 = _t2993;
        v15548 = _t2994;
        v15549 = _t2995;
        v15550 = _t2996;
        v15551 = _t2997;
        v15552 = _t2998;
        v15553 = _t2999;
        v15554 = _t3000;
        v15555 = _t3001;
        v15556 = _t3002;
        v15557 = _t3003;
        v15558 = _t3004;
        v15559 = _t3005;
        v15560 = _t3006;
        _t332 = 15534u;
    }
    if (_t332 == 15534u)
    {
        if (v2597) {
            _t332 = 15868u;
        } else {
            _t332 = 15561u;
        }
    }
    if (_t332 == 15561u)
    {
        float v15562 = asfloat(v15556);
        float v15563 = abs(v15562);
        float v15564 = asfloat(v15554);
        float v15565 = abs(v15564);
        float v15566 = (v15563 + v15565);
        float v15567 = (1.0f - v15558);
        float v15568 = asfloat(v15555);
        float v15569 = abs(v15568);
        float v15570 = (v15566 + v15569);
        float v15571 = (1.0f - v15552);
        float v15572 = (1.0f - v15553);
        bool v15573 = (1.0f < v15539);
        bool v15574 = (1.0f > v15539);
        bool v15575 = (v15573 || v15574);
        float v15576 = sqrt(v15567);
        uint v15577 = (v107 >> 8u);
        uint v15578 = (v15577 & 255u);
        float v15579 = float(v15578);
        uint v15580 = (v107 & 255u);
        float v15581 = float(v15580);
        uint v15582 = (v15575 ? 128u : 0u);
        float v15583 = (1.0f / v15570);
        v15586 = (0.00392156886f * v15579);
        float v15587 = sqrt(v15571);
        float v15588 = (1.0f - v15576);
        float v15595 = WaveReadLaneFirst(asfloat(h_t252_7));
        uint v15596 = asuint(v15595);
        uint v15597 = (v15596 >> 31u);
        bool v15598 = (v15597 != 0u);
        uint v15599 = (v15598 ? HEAP_VIEW_SLOT : v15596);
        uint v15600 = (v15596 << 4u);
        uint v15601 = min(v15599, NULL_SLOT);
        float v15609 = WaveReadLaneFirst(asfloat(h_t253_19));
        uint v15610 = asuint(v15609);
        uint v15611 = (v15598 ? v15600 : v15610);
        uint v15615 = (v15611 + 68u);
        float2 _cl96 = asfloat(h_ByteAddressBuffer(v15601).Load2(v15615));
        float v15617 = _cl96.x;
        float v15618 = WaveReadLaneFirst(v15617);
        float v15624 = _cl96.y;
        float v15625 = WaveReadLaneFirst(v15624);
        float v15631 = WaveReadLaneFirst(asfloat(h_t252_0));
        uint v15632 = asuint(v15631);
        uint v15633 = (v15632 >> 31u);
        bool v15634 = (v15633 != 0u);
        uint v15635 = (v15634 ? HEAP_VIEW_SLOT : v15632);
        uint v15636 = (v15632 << 4u);
        uint v15637 = min(v15635, NULL_SLOT);
        float v15645 = WaveReadLaneFirst(asfloat(h_t253_13));
        uint v15646 = asuint(v15645);
        uint v15647 = (v15634 ? v15636 : v15646);
        uint v15651 = (v15647 + 80u);
        float4 v15652 = float4(asfloat(h_ByteAddressBuffer(v15637).Load(v15651)), 0.0f, 0.0f, 0.0f);
        float v15653 = v15652.x;
        float v15654 = WaveReadLaneFirst(v15653);
        uint v15655 = asuint(v15654);
        float v15656 = (v15564 * v15583);
        bool v15657 = (v15564 == 0.0f);
        bool v15658 = (v15583 == 0.0f);
        bool v15659 = (v15657 || v15658);
        float v15660 = (v15659 ? 0.0f : v15656);
        float v15661 = (v15562 * v15583);
        bool v15662 = (v15562 == 0.0f);
        bool v15663 = (v15662 || v15658);
        float v15664 = (v15663 ? 0.0f : v15661);
        float v15665 = (asfloat(0x80000000u) - v15583);
        float v15666 = (v15568 * v15665);
        bool v15667 = (v15568 == 0.0f);
        bool v15668 = (v15665 == 0.0f);
        bool v15669 = (v15667 || v15668);
        float v15670 = (v15669 ? 0.0f : v15666);
        float v15671 = saturate(v15670);
        float v15672 = sqrt(v15572);
        bool v15673 = (0.0f <= v15660);
        bool v15674 = (0.0f <= v15664);
        float v15675 = (1.0f - v15587);
        float v15676 = asfloat(v13872);
        v15677 = sqrt(v15676);
        float v15678 = (asfloat(0x80000000u) - v15671);
        float v15679 = (v15674 ? v15671 : v15678);
        float v15680 = (v15673 ? v15671 : v15678);
        float v15681 = (1.0f - v15672);
        v15682 = sqrt(v15588);
        float v15683 = mad(v15562, v15583, v15679);
        float v15684 = mad(v15564, v15583, v15680);
        uint v15685 = (v15655 & 127u);
        v15686 = sqrt(v15681);
        float v15687 = mad(2047.5f, v15683, 2047.5f);
        float v15688 = mad(2047.5f, v15684, 2047.5f);
        uint v15689 = (v15685 | v15582);
        uint v15690 = uint(v15687);
        uint v15691 = uint(v15688);
        uint v15692 = (v15689 & 255u);
        float v15693 = float(v15692);
        uint v15694 = (v15690 << 12u);
        uint v15695 = (v15694 | v15691);
        uint v15696 = (v15691 & 255u);
        float v15697 = float(v15696);
        uint v15698 = (v15695 >> 8u);
        uint v15699 = (v15698 & 255u);
        float v15700 = float(v15699);
        uint v15701 = (v15695 >> 16u);
        uint v15702 = (v15701 & 255u);
        float v15703 = float(v15702);
        uint v15704 = uint(v15697);
        v15707 = (0.00392156886f * v15697);
        uint v15708 = uint(v15700);
        uint v15709 = uint(v15703);
        float v15712 = (0.00392156886f * v15703);
        v15713 = asuint(v15712);
        uint v15714 = (v15708 << 8u);
        uint v15715 = (v15714 | v15704);
        uint v15716 = (v15709 << 16u);
        uint v15717 = (v15716 | v15715);
        uint v15718 = (4095u & v15715);
        uint v15719 = ((v15717 >> 12u) & 4095u);
        float v15720 = float(v15718);
        float v15721 = float(v15719);
        float v15722 = mad(0.000488400517f, v15720, -1.0f);
        float v15723 = mad(0.000488400517f, v15721, -1.0f);
        float v15724 = abs(v15722);
        float v15725 = (1.0f - v15724);
        bool v15726 = (0.0f <= v15723);
        float v15727 = abs(v15723);
        float v15728 = (v15725 - v15727);
        float v15729 = (asfloat(0x80000000u) - v15728);
        float v15730 = saturate(v15729);
        float v15731 = (asfloat(0x80000000u) - v15730);
        float v15732 = (v15726 ? v15731 : v15730);
        bool v15733 = (0.0f <= v15722);
        float v15734 = (v15732 + v15723);
        float v15735 = (v15733 ? v15731 : v15730);
        v15736 = sqrt(v15675);
        float v15739 = (0.00392156886f * v15581);
        v15740 = asuint(v15739);
        v15743 = (v15625 * 0.5f);
        float v15744 = (v15735 + v15722);
        float v15745 = (v15734 * v15734);
        v15746 = (v15170 ? 0.239215687f : 0.113725491f);
        v15749 = (v15618 * 0.5f);
        float v15750 = mad(v15744, v15744, v15745);
        float v15751 = mad(v15728, v15728, v15750);
        float v15752 = rsqrt(v15751);
        float v15755 = (0.00392156886f * v15693);
        v15756 = asuint(v15755);
        v15759 = (0.00392156886f * v15700);
        float v15760 = (v15744 * v15752);
        bool v15761 = (v15744 == 0.0f);
        bool v15762 = (v15752 == 0.0f);
        bool v15763 = (v15761 || v15762);
        v15764 = (v15763 ? 0.0f : v15760);
        float v15765 = (v15734 * v15752);
        bool v15766 = (v15734 == 0.0f);
        bool v15767 = (v15766 || v15762);
        v15768 = (v15767 ? 0.0f : v15765);
        float v15769 = (v15752 * v15728);
        bool v15770 = (v15728 == 0.0f);
        bool v15771 = (v15762 || v15770);
        v15772 = (v15771 ? 0.0f : v15769);
        float v15775 = (63.0f * v15539);
        uint v15776 = uint(v15775);
        uint v15777 = (128u | v15776);
        float v15778 = float(v15777);
        float v15781 = (0.00392156886f * v15778);
        v15782 = (v15575 ? v15781 : v15700);
        v15783 = (v15575 ? 0.0f : v15539);
        if (v15575) {
            _t332 = 15860u;
        } else {
            _t332 = 15784u;
        }
    }
    if (_t332 == 15784u)
    {
        bool v15785 = (0.0f <= v15772);
        float v15786 = (v15785 ? 1.0f : -1.0f);
        float v15787 = (v15786 + v15772);
        float v15788 = (v15764 * v15786);
        bool v15789 = (v15764 == 0.0f);
        bool v15790 = (v15786 == 0.0f);
        bool v15791 = (v15789 || v15790);
        float v15792 = (v15791 ? 0.0f : v15788);
        float v15793 = (1.0f / v15787);
        float v15794 = (v15792 * v15764);
        bool v15795 = (v15792 == 0.0f);
        bool v15796 = (v15795 || v15789);
        float v15797 = (v15796 ? 0.0f : v15794);
        float v15798 = (v15793 * v15768);
        bool v15799 = (v15793 == 0.0f);
        v15800 = (v15768 == 0.0f);
        bool v15801 = (v15799 || v15800);
        float v15802 = (v15801 ? 0.0f : v15798);
        float v15803 = mad(v15797, v15793, -1.0f);
        float v15804 = (asfloat(0x80000000u) - v15786);
        float v15805 = mad(v15802, v15768, v15804);
        float v15806 = (v15802 * v15764);
        bool v15807 = (v15802 == 0.0f);
        bool v15808 = (v15807 || v15789);
        float v15809 = (v15808 ? 0.0f : v15806);
        float v15810 = (v15547 * v15805);
        v15811 = (v15547 == 0.0f);
        bool v15812 = (v15805 == 0.0f);
        bool v15813 = (v15811 || v15812);
        float v15814 = (v15813 ? 0.0f : v15810);
        float v15815 = (v15809 * v15786);
        bool v15816 = (v15809 == 0.0f);
        bool v15817 = (v15816 || v15790);
        float v15818 = (v15817 ? 0.0f : v15815);
        float v15819 = mad(v15546, v15809, v15814);
        float v15820 = (v15547 * v15818);
        bool v15821 = (v15818 == 0.0f);
        bool v15822 = (v15811 || v15821);
        float v15823 = (v15822 ? 0.0f : v15820);
        v15824 = mad(v15548, v15768, v15819);
        float v15825 = mad(v15546, v15803, v15823);
        v15826 = mad(v15548, v15792, v15825);
        float v15827 = (v15824 * v15824);
        float v15828 = mad(v15826, v15826, v15827);
        bool v15829 = (0.0f < v15828);
        if (v15829) {
            _t332 = 15831u;
        } else {
            _t332 = 15830u;
        }
    }
    if (_t332 == 15830u)
    {
        float _t3007 = 1.0f;
        float _t3008 = 1.0f;
        v15862 = _t3007;
        v15863 = _t3008;
        _t332 = 15861u;
    }
    if (_t332 == 15831u)
    {
        float v15832 = (v15547 * v15768);
        bool v15833 = (v15811 || v15800);
        float v15834 = (v15833 ? 0.0f : v15832);
        float v15835 = (v15826 - v15824);
        float v15836 = mad(v15546, v15764, v15834);
        float v15837 = (v15824 + v15826);
        float v15838 = mad(v15548, v15772, v15836);
        float v15839 = (63.5f * v15837);
        bool v15840 = (v15837 == 0.0f);
        float v15841 = (v15840 ? 0.0f : v15839);
        float v15842 = (63.5f * v15835);
        bool v15843 = (v15835 == 0.0f);
        float v15844 = (v15843 ? 0.0f : v15842);
        float v15845 = abs(v15826);
        float v15846 = (v15845 + v15838);
        float v15847 = abs(v15824);
        float v15848 = (v15846 + v15847);
        float v15849 = (1.0f / v15848);
        float v15850 = mad(v15841, v15849, 63.5f);
        float v15851 = mad(v15844, v15849, 63.5f);
        float v15852 = floor(v15850);
        float v15853 = floor(v15851);
        float v15854 = (0.00392156886f * v15852);
        bool v15855 = (v15852 == 0.0f);
        float v15856 = (v15855 ? 0.0f : v15854);
        float v15857 = (0.00392156886f * v15853);
        bool v15858 = (v15853 == 0.0f);
        float v15859 = (v15858 ? 0.0f : v15857);
        float _t3009 = v15859;
        float _t3010 = v15856;
        v15862 = _t3009;
        v15863 = _t3010;
        _t332 = 15861u;
    }
    if (_t332 == 15860u)
    {
        float _t3011 = v15783;
        float _t3012 = v15782;
        v15862 = _t3011;
        v15863 = _t3012;
        _t332 = 15861u;
    }
    if (_t332 == 15861u)
    {
        float v15864 = (v15536 - v15537);
        float v15865 = (v15535 - v2);
        float v15866 = (v15864 + v15749);
        float v15867 = (v15865 + v15743);
        float _t3013 = v15867;
        float _t3014 = v15866;
        float _t3015 = v15862;
        float _t3016 = v15746;
        float _t3017 = v15682;
        float _t3018 = v15677;
        float _t3019 = v15707;
        uint _t3020 = v15545;
        float _t3021 = v15759;
        uint _t3022 = v15543;
        uint _t3023 = v15544;
        uint _t3024 = v15713;
        uint _t3025 = v15740;
        uint _t3026 = v15756;
        float _t3027 = v15736;
        float _t3028 = v15586;
        float _t3029 = v15686;
        float _t3030 = v15863;
        v15870 = _t3013;
        v15871 = _t3014;
        v15872 = _t3015;
        v15873 = _t3016;
        v15874 = _t3017;
        v15875 = _t3018;
        v15876 = _t3019;
        v15877 = _t3020;
        v15878 = _t3021;
        v15879 = _t3022;
        v15880 = _t3023;
        v15881 = _t3024;
        v15882 = _t3025;
        v15883 = _t3026;
        v15884 = _t3027;
        v15885 = _t3028;
        v15886 = _t3029;
        v15887 = _t3030;
        _t332 = 15869u;
    }
    if (_t332 == 15868u)
    {
        float _t3031 = v15535;
        float _t3032 = v15536;
        float _t3033 = v15539;
        float _t3034 = v15540;
        float _t3035 = v15541;
        float _t3036 = v15550;
        float _t3037 = v15552;
        uint _t3038 = v13868;
        float _t3039 = v15553;
        uint _t3040 = v13870;
        uint _t3041 = v13871;
        uint _t3042 = v15554;
        uint _t3043 = v15555;
        uint _t3044 = v15556;
        float _t3045 = v15557;
        float _t3046 = v15558;
        float _t3047 = v15559;
        float _t3048 = v15560;
        v15870 = _t3031;
        v15871 = _t3032;
        v15872 = _t3033;
        v15873 = _t3034;
        v15874 = _t3035;
        v15875 = _t3036;
        v15876 = _t3037;
        v15877 = _t3038;
        v15878 = _t3039;
        v15879 = _t3040;
        v15880 = _t3041;
        v15881 = _t3042;
        v15882 = _t3043;
        v15883 = _t3044;
        v15884 = _t3045;
        v15885 = _t3046;
        v15886 = _t3047;
        v15887 = _t3048;
        _t332 = 15869u;
    }
    if (_t332 == 15869u)
    {
        float v15888 = asfloat(v15877);
        _out.f0.x = v15888;
        float v15889 = asfloat(v15879);
        _out.f0.y = v15889;
        float v15890 = asfloat(v15880);
        _out.f0.z = v15890;
        _out.f0.w = v15873;
        _out.f1.x = v15549;
        _out.f1.y = v15876;
        _out.f1.z = v15878;
        float v15891 = asfloat(v15881);
        _out.f1.w = v15891;
        _out.f2.x = v15874;
        _out.f2.y = v15884;
        _out.f2.z = v15886;
        _out.f2.w = v15542;
        _out.f3.x = v15887;
        _out.f3.y = v15872;
        float v15892 = asfloat(v15882);
        _out.f3.z = v15892;
        _out.f3.w = v15885;
        _out.f4.x = v15871;
        _out.f4.y = v15870;
        float v15893 = asfloat(v15883);
        _out.f5.x = v15893;
        _out.f5.y = v15551;
        _out.f5.z = v15875;
        _out.f5.w = v15538;
        return _out;
    }
    return _out;
}
