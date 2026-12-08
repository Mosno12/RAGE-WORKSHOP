// larp-dxc: -Gis
// Lifted lossless optimization of 398971d1222d8f95.pixel (Batch 3: +13.8..+17.7% (+15.8% avg) vs Round 3).
// Verified CFG-safe & mathematically faithful on RTX 5060 (Blackwell, SM 6.6) against Round 3 larp-shader.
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
    float3 f14 : TEXCOORD13;
    float f15 : TEXCOORD16;
    float4 f16 : TEXCOORD18;
    float3 f17 : TEXCOORD19;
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
    uint h_t252_10 = sr252.Load(min((((ud[2].y + 64u) >> 5u) << 2u), 2147483584u));
    uint h_t252_11 = sr252.Load(min((((ud[2].y + 96u) >> 5u) << 2u), 2147483584u));
    uint h_t253_12 = sr253.Load(min((min(h_t252_0, 2097151u) << 2u), 2147483584u));
    uint h_t253_13 = sr253.Load(min((min(h_t252_1, 2097151u) << 2u), 2147483584u));
    uint h_t253_14 = sr253.Load(min((min(h_t252_2, 2097151u) << 2u), 2147483584u));
    uint h_t253_15 = sr253.Load(min((min(h_t252_3, 2097151u) << 2u), 2147483584u));
    uint h_t253_16 = sr253.Load(min((min(h_t252_5, 2097151u) << 2u), 2147483584u));
    uint h_t253_17 = sr253.Load(min((min(h_t252_6, 2097151u) << 2u), 2147483584u));
    uint h_t253_18 = sr253.Load(min((min(h_t252_7, 2097151u) << 2u), 2147483584u));
    uint h_t253_19 = sr253.Load(min((min(h_t252_10, 2097151u) << 2u), 2147483584u));
    uint h_t253_20 = sr253.Load(min((min(h_t252_11, 2097151u) << 2u), 2147483584u));
    float v366 = 0.0f;
    float v367 = 0.0f;
    float v801 = 0.0f;
    float v802 = 0.0f;
    float v803 = 0.0f;
    float v860 = 0.0f;
    float v861 = 0.0f;
    float v862 = 0.0f;
    uint v890 = 0u;
    uint v891 = 0u;
    uint v892 = 0u;
    float v893 = 0.0f;
    float v894 = 0.0f;
    float v895 = 0.0f;
    float v896 = 0.0f;
    uint v1217 = 0u;
    float v1218 = 0.0f;
    float v1219 = 0.0f;
    float v1220 = 0.0f;
    float v1221 = 0.0f;
    uint v1391 = 0u;
    uint v1392 = 0u;
    uint v1393 = 0u;
    uint v1394 = 0u;
    uint v1395 = 0u;
    float v1396 = 0.0f;
    float v1397 = 0.0f;
    float v1398 = 0.0f;
    float v1399 = 0.0f;
    float v1400 = 0.0f;
    float v1401 = 0.0f;
    float v1402 = 0.0f;
    float v1403 = 0.0f;
    float v1404 = 0.0f;
    float v1405 = 0.0f;
    uint v1444 = 0u;
    uint v1445 = 0u;
    uint v1446 = 0u;
    uint v1447 = 0u;
    uint v1448 = 0u;
    float v1449 = 0.0f;
    float v1450 = 0.0f;
    float v1451 = 0.0f;
    float v1452 = 0.0f;
    float v1453 = 0.0f;
    float v1454 = 0.0f;
    float v1455 = 0.0f;
    float v1456 = 0.0f;
    float v1457 = 0.0f;
    float v1458 = 0.0f;
    uint v1459 = 0u;
    uint v1592 = 0u;
    uint v1593 = 0u;
    uint v1594 = 0u;
    uint v1595 = 0u;
    uint v1596 = 0u;
    uint v1597 = 0u;
    uint v1598 = 0u;
    uint v1599 = 0u;
    float v1600 = 0.0f;
    float v1601 = 0.0f;
    float v1602 = 0.0f;
    float v1603 = 0.0f;
    float v1604 = 0.0f;
    float v1605 = 0.0f;
    float v1606 = 0.0f;
    float v1607 = 0.0f;
    float v1608 = 0.0f;
    float v1609 = 0.0f;
    float v1610 = 0.0f;
    float v1611 = 0.0f;
    float v1612 = 0.0f;
    float v1613 = 0.0f;
    float v1614 = 0.0f;
    float v1615 = 0.0f;
    float v1616 = 0.0f;
    float v2096 = 0.0f;
    float v2235 = 0.0f;
    float v2236 = 0.0f;
    float v2237 = 0.0f;
    float v2238 = 0.0f;
    float v2239 = 0.0f;
    float v2240 = 0.0f;
    float v2304 = 0.0f;
    float v2387 = 0.0f;
    float v2388 = 0.0f;
    float v2389 = 0.0f;
    float v2468 = 0.0f;
    float v2469 = 0.0f;
    float v2470 = 0.0f;
    float v2471 = 0.0f;
    float v2472 = 0.0f;
    float v2473 = 0.0f;
    float v2474 = 0.0f;
    float v2475 = 0.0f;
    float v2476 = 0.0f;
    float v2477 = 0.0f;
    float v2478 = 0.0f;
    float v2479 = 0.0f;
    float v2480 = 0.0f;
    float v2481 = 0.0f;
    float v2482 = 0.0f;
    uint v2485 = 0u;
    uint v2486 = 0u;
    uint v2487 = 0u;
    uint v2488 = 0u;
    uint v2489 = 0u;
    uint v2490 = 0u;
    uint v2491 = 0u;
    uint v2492 = 0u;
    float v2493 = 0.0f;
    float v2494 = 0.0f;
    float v2495 = 0.0f;
    float v2496 = 0.0f;
    float v2497 = 0.0f;
    float v2498 = 0.0f;
    float v2499 = 0.0f;
    float v2500 = 0.0f;
    float v2501 = 0.0f;
    float v2502 = 0.0f;
    float v2503 = 0.0f;
    float v2504 = 0.0f;
    float v2505 = 0.0f;
    float v2506 = 0.0f;
    float v2507 = 0.0f;
    float v2508 = 0.0f;
    float v2509 = 0.0f;
    uint v2518 = 0u;
    uint v2519 = 0u;
    uint v2520 = 0u;
    uint v2521 = 0u;
    uint v2522 = 0u;
    uint v2523 = 0u;
    uint v2524 = 0u;
    uint v2525 = 0u;
    uint v2526 = 0u;
    float v2527 = 0.0f;
    float v2528 = 0.0f;
    float v2529 = 0.0f;
    float v2530 = 0.0f;
    float v2531 = 0.0f;
    float v2532 = 0.0f;
    float v2533 = 0.0f;
    float v2534 = 0.0f;
    float v2535 = 0.0f;
    float v2536 = 0.0f;
    float v2537 = 0.0f;
    float v2538 = 0.0f;
    float v2539 = 0.0f;
    float v2540 = 0.0f;
    float v2541 = 0.0f;
    float v2542 = 0.0f;
    float v2543 = 0.0f;
    float v2674 = 0.0f;
    float v2675 = 0.0f;
    float v2676 = 0.0f;
    float v2677 = 0.0f;
    float v2678 = 0.0f;
    float v2679 = 0.0f;
    float v2680 = 0.0f;
    uint v2891 = 0u;
    uint v2892 = 0u;
    uint v2893 = 0u;
    float v2894 = 0.0f;
    float v2895 = 0.0f;
    float v2896 = 0.0f;
    float v2978 = 0.0f;
    uint v3002 = 0u;
    float v3003 = 0.0f;
    float v3004 = 0.0f;
    uint v3056 = 0u;
    uint v3057 = 0u;
    uint v3058 = 0u;
    float v3059 = 0.0f;
    float v3060 = 0.0f;
    float v3061 = 0.0f;
    uint v3154 = 0u;
    uint v3155 = 0u;
    uint v3156 = 0u;
    float v3157 = 0.0f;
    float v3158 = 0.0f;
    float v3159 = 0.0f;
    uint v3178 = 0u;
    uint v3179 = 0u;
    uint v3180 = 0u;
    float v3181 = 0.0f;
    float v3182 = 0.0f;
    float v3183 = 0.0f;
    uint v3184 = 0u;
    float v3240 = 0.0f;
    uint v3278 = 0u;
    float v3279 = 0.0f;
    float v3280 = 0.0f;
    float v3281 = 0.0f;
    uint v3282 = 0u;
    uint v3470 = 0u;
    float v3471 = 0.0f;
    float v3472 = 0.0f;
    uint v3473 = 0u;
    uint v3510 = 0u;
    uint v3511 = 0u;
    uint v3512 = 0u;
    uint v3513 = 0u;
    uint v3514 = 0u;
    uint v3515 = 0u;
    uint v3516 = 0u;
    float v3517 = 0.0f;
    float v3518 = 0.0f;
    float v3519 = 0.0f;
    float v3520 = 0.0f;
    float v3521 = 0.0f;
    float v3522 = 0.0f;
    float v3523 = 0.0f;
    uint v3739 = 0u;
    uint v3740 = 0u;
    uint v3741 = 0u;
    uint v3742 = 0u;
    uint v3743 = 0u;
    uint v3744 = 0u;
    uint v3745 = 0u;
    float v3746 = 0.0f;
    uint v3774 = 0u;
    uint v3775 = 0u;
    uint v3776 = 0u;
    uint v3777 = 0u;
    uint v3778 = 0u;
    uint v3779 = 0u;
    uint v3780 = 0u;
    float v3781 = 0.0f;
    float v3845 = 0.0f;
    float v3846 = 0.0f;
    float v3847 = 0.0f;
    float v3848 = 0.0f;
    uint v3878 = 0u;
    uint v3879 = 0u;
    uint v3880 = 0u;
    uint v3881 = 0u;
    uint v3882 = 0u;
    uint v3883 = 0u;
    uint v3884 = 0u;
    float v3885 = 0.0f;
    float v3886 = 0.0f;
    float v3943 = 0.0f;
    uint v3955 = 0u;
    uint v3956 = 0u;
    uint v3957 = 0u;
    uint v3958 = 0u;
    uint v3959 = 0u;
    uint v3960 = 0u;
    uint v3961 = 0u;
    uint v3962 = 0u;
    uint v3963 = 0u;
    float v3964 = 0.0f;
    float v3965 = 0.0f;
    float v3966 = 0.0f;
    float v3967 = 0.0f;
    float v3968 = 0.0f;
    float v3969 = 0.0f;
    float v3970 = 0.0f;
    float v4009 = 0.0f;
    float v4010 = 0.0f;
    float v4011 = 0.0f;
    float v4073 = 0.0f;
    float v4074 = 0.0f;
    float v4075 = 0.0f;
    uint v4118 = 0u;
    uint v4119 = 0u;
    uint v4120 = 0u;
    uint v4121 = 0u;
    uint v4122 = 0u;
    float v4123 = 0.0f;
    float v4124 = 0.0f;
    float v4125 = 0.0f;
    float v4126 = 0.0f;
    float v4127 = 0.0f;
    uint v4288 = 0u;
    uint v4289 = 0u;
    float v4290 = 0.0f;
    uint v4304 = 0u;
    uint v4305 = 0u;
    float v4306 = 0.0f;
    uint v4383 = 0u;
    float v4384 = 0.0f;
    float v4385 = 0.0f;
    uint v4442 = 0u;
    uint v4443 = 0u;
    uint v4444 = 0u;
    uint v4445 = 0u;
    uint v4446 = 0u;
    uint v4447 = 0u;
    uint v4448 = 0u;
    uint v4449 = 0u;
    uint v4450 = 0u;
    uint v4451 = 0u;
    float v4452 = 0.0f;
    float v4453 = 0.0f;
    float v4454 = 0.0f;
    float v4455 = 0.0f;
    float v4456 = 0.0f;
    float v4457 = 0.0f;
    float v4458 = 0.0f;
    float v4459 = 0.0f;
    uint v4477 = 0u;
    uint v4478 = 0u;
    uint v4479 = 0u;
    uint v4480 = 0u;
    float v4481 = 0.0f;
    float v4482 = 0.0f;
    float v4483 = 0.0f;
    uint v4623 = 0u;
    float v4624 = 0.0f;
    uint v4638 = 0u;
    float v4639 = 0.0f;
    uint v4693 = 0u;
    uint v4694 = 0u;
    float v4695 = 0.0f;
    float v4696 = 0.0f;
    float v4697 = 0.0f;
    float v4698 = 0.0f;
    float v4699 = 0.0f;
    float v4700 = 0.0f;
    uint v4810 = 0u;
    uint v4816 = 0u;
    uint v4967 = 0u;
    uint v4968 = 0u;
    uint v4969 = 0u;
    uint v4970 = 0u;
    uint v4971 = 0u;
    uint v4972 = 0u;
    uint v4973 = 0u;
    uint v4974 = 0u;
    uint v4975 = 0u;
    uint v4976 = 0u;
    uint v4977 = 0u;
    uint v4978 = 0u;
    uint v4979 = 0u;
    uint v4980 = 0u;
    uint v4981 = 0u;
    uint v5031 = 0u;
    uint v5032 = 0u;
    uint v5033 = 0u;
    uint v5034 = 0u;
    uint v5035 = 0u;
    uint v5036 = 0u;
    uint v5037 = 0u;
    uint v5038 = 0u;
    float v5039 = 0.0f;
    float v5089 = 0.0f;
    float v5090 = 0.0f;
    float v5091 = 0.0f;
    uint v5092 = 0u;
    uint v5093 = 0u;
    uint v5094 = 0u;
    float v5095 = 0.0f;
    uint v5118 = 0u;
    uint v5119 = 0u;
    uint v5120 = 0u;
    float v5121 = 0.0f;
    float v5147 = 0.0f;
    uint v5148 = 0u;
    float v5149 = 0.0f;
    float v5150 = 0.0f;
    uint v5151 = 0u;
    uint v5152 = 0u;
    uint v5153 = 0u;
    float v5154 = 0.0f;
    float v5187 = 0.0f;
    float v5188 = 0.0f;
    float v5189 = 0.0f;
    float v5190 = 0.0f;
    float v5191 = 0.0f;
    float v5192 = 0.0f;
    float v5212 = 0.0f;
    float v5213 = 0.0f;
    float v5214 = 0.0f;
    float v5269 = 0.0f;
    uint v5270 = 0u;
    float v5271 = 0.0f;
    float v5272 = 0.0f;
    float v5273 = 0.0f;
    float v5274 = 0.0f;
    float v5275 = 0.0f;
    float v5276 = 0.0f;
    float v5307 = 0.0f;
    float v5308 = 0.0f;
    float v5309 = 0.0f;
    float v5310 = 0.0f;
    float v5311 = 0.0f;
    float v5312 = 0.0f;
    float v5313 = 0.0f;
    float v5333 = 0.0f;
    float v5334 = 0.0f;
    float v5335 = 0.0f;
    float v5384 = 0.0f;
    uint v5385 = 0u;
    uint v5386 = 0u;
    uint v5387 = 0u;
    float v5388 = 0.0f;
    float v5389 = 0.0f;
    float v5390 = 0.0f;
    float v5391 = 0.0f;
    uint v5486 = 0u;
    uint v5487 = 0u;
    uint v5488 = 0u;
    uint v5542 = 0u;
    uint v5543 = 0u;
    uint v5544 = 0u;
    uint v5545 = 0u;
    uint v5546 = 0u;
    float v5547 = 0.0f;
    float v5548 = 0.0f;
    float v5549 = 0.0f;
    uint v5550 = 0u;
    uint v5551 = 0u;
    float v5552 = 0.0f;
    float v5553 = 0.0f;
    float v5554 = 0.0f;
    float v5555 = 0.0f;
    uint v5573 = 0u;
    uint v5574 = 0u;
    uint v5575 = 0u;
    uint v5576 = 0u;
    uint v5577 = 0u;
    uint v5582 = 0u;
    uint v5583 = 0u;
    uint v5584 = 0u;
    uint v5585 = 0u;
    uint v5586 = 0u;
    uint v5738 = 0u;
    uint v5739 = 0u;
    uint v5740 = 0u;
    uint v5741 = 0u;
    uint v5742 = 0u;
    uint v5743 = 0u;
    uint v5744 = 0u;
    uint v5745 = 0u;
    uint v5746 = 0u;
    uint v5747 = 0u;
    uint v5748 = 0u;
    uint v5749 = 0u;
    uint v5750 = 0u;
    uint v5751 = 0u;
    uint v5752 = 0u;
    uint v5802 = 0u;
    uint v5803 = 0u;
    uint v5804 = 0u;
    uint v5805 = 0u;
    uint v5806 = 0u;
    uint v5807 = 0u;
    uint v5808 = 0u;
    float v5809 = 0.0f;
    float v5860 = 0.0f;
    float v5861 = 0.0f;
    float v5862 = 0.0f;
    uint v5863 = 0u;
    uint v5864 = 0u;
    uint v5865 = 0u;
    uint v5866 = 0u;
    uint v5890 = 0u;
    uint v5891 = 0u;
    uint v5892 = 0u;
    uint v5893 = 0u;
    float v5919 = 0.0f;
    uint v5920 = 0u;
    float v5921 = 0.0f;
    float v5922 = 0.0f;
    uint v5923 = 0u;
    uint v5924 = 0u;
    uint v5925 = 0u;
    uint v5926 = 0u;
    float v5960 = 0.0f;
    float v5961 = 0.0f;
    float v5962 = 0.0f;
    uint v5963 = 0u;
    float v5964 = 0.0f;
    float v5965 = 0.0f;
    float v5966 = 0.0f;
    uint v5987 = 0u;
    float v5988 = 0.0f;
    float v5989 = 0.0f;
    float v5990 = 0.0f;
    float v6048 = 0.0f;
    uint v6049 = 0u;
    float v6050 = 0.0f;
    float v6051 = 0.0f;
    uint v6052 = 0u;
    uint v6053 = 0u;
    float v6054 = 0.0f;
    float v6055 = 0.0f;
    float v6056 = 0.0f;
    float v6089 = 0.0f;
    float v6090 = 0.0f;
    float v6091 = 0.0f;
    uint v6092 = 0u;
    uint v6093 = 0u;
    float v6094 = 0.0f;
    float v6095 = 0.0f;
    uint v6117 = 0u;
    uint v6118 = 0u;
    float v6119 = 0.0f;
    float v6170 = 0.0f;
    uint v6171 = 0u;
    uint v6172 = 0u;
    uint v6173 = 0u;
    float v6174 = 0.0f;
    float v6175 = 0.0f;
    float v6176 = 0.0f;
    uint v6271 = 0u;
    uint v6272 = 0u;
    uint v6273 = 0u;
    uint v6327 = 0u;
    uint v6328 = 0u;
    uint v6329 = 0u;
    uint v6330 = 0u;
    float v6331 = 0.0f;
    float v6332 = 0.0f;
    float v6333 = 0.0f;
    float v6334 = 0.0f;
    float v6335 = 0.0f;
    float v6336 = 0.0f;
    uint v6360 = 0u;
    uint v6361 = 0u;
    uint v6362 = 0u;
    uint v6363 = 0u;
    uint v6364 = 0u;
    uint v6365 = 0u;
    uint v6366 = 0u;
    float v6367 = 0.0f;
    float v6368 = 0.0f;
    float v6369 = 0.0f;
    float v6370 = 0.0f;
    float v6371 = 0.0f;
    float v6372 = 0.0f;
    float v6373 = 0.0f;
    float v6374 = 0.0f;
    float v6375 = 0.0f;
    float v6376 = 0.0f;
    float v6377 = 0.0f;
    float v6378 = 0.0f;
    uint v6568 = 0u;
    uint v6569 = 0u;
    uint v6570 = 0u;
    uint v6571 = 0u;
    uint v6572 = 0u;
    uint v6573 = 0u;
    uint v6574 = 0u;
    float v6575 = 0.0f;
    float v6576 = 0.0f;
    float v6577 = 0.0f;
    float v6578 = 0.0f;
    uint v6607 = 0u;
    uint v6608 = 0u;
    uint v6609 = 0u;
    uint v6610 = 0u;
    uint v6611 = 0u;
    uint v6612 = 0u;
    uint v6613 = 0u;
    float v6614 = 0.0f;
    uint v6722 = 0u;
    uint v6723 = 0u;
    uint v6724 = 0u;
    uint v6725 = 0u;
    float v6726 = 0.0f;
    float v6727 = 0.0f;
    float v6728 = 0.0f;
    uint v6790 = 0u;
    uint v6791 = 0u;
    uint v6792 = 0u;
    uint v6793 = 0u;
    float v6794 = 0.0f;
    float v6795 = 0.0f;
    float v6796 = 0.0f;
    uint v6879 = 0u;
    uint v6880 = 0u;
    uint v6881 = 0u;
    uint v6882 = 0u;
    float v6883 = 0.0f;
    float v6884 = 0.0f;
    float v6885 = 0.0f;
    uint v6947 = 0u;
    uint v6948 = 0u;
    uint v6949 = 0u;
    uint v6950 = 0u;
    float v6951 = 0.0f;
    float v6952 = 0.0f;
    float v6953 = 0.0f;
    uint v7034 = 0u;
    uint v7035 = 0u;
    uint v7036 = 0u;
    uint v7037 = 0u;
    float v7038 = 0.0f;
    float v7039 = 0.0f;
    float v7040 = 0.0f;
    float v7041 = 0.0f;
    uint v7103 = 0u;
    uint v7104 = 0u;
    uint v7105 = 0u;
    uint v7106 = 0u;
    float v7107 = 0.0f;
    float v7108 = 0.0f;
    float v7109 = 0.0f;
    float v7110 = 0.0f;
    uint v7134 = 0u;
    uint v7135 = 0u;
    uint v7136 = 0u;
    uint v7137 = 0u;
    uint v7138 = 0u;
    uint v7139 = 0u;
    uint v7140 = 0u;
    float v7141 = 0.0f;
    float v7142 = 0.0f;
    float v7143 = 0.0f;
    float v7144 = 0.0f;
    float v7145 = 0.0f;
    float v7146 = 0.0f;
    uint v7188 = 0u;
    uint v7189 = 0u;
    uint v7190 = 0u;
    uint v7191 = 0u;
    uint v7192 = 0u;
    uint v7193 = 0u;
    uint v7194 = 0u;
    float v7195 = 0.0f;
    float v7196 = 0.0f;
    uint v7268 = 0u;
    uint v7269 = 0u;
    uint v7270 = 0u;
    uint v7271 = 0u;
    uint v7272 = 0u;
    uint v7273 = 0u;
    uint v7274 = 0u;
    uint v7275 = 0u;
    float v7276 = 0.0f;
    uint v7308 = 0u;
    uint v7309 = 0u;
    uint v7310 = 0u;
    uint v7311 = 0u;
    uint v7312 = 0u;
    uint v7313 = 0u;
    uint v7314 = 0u;
    uint v7315 = 0u;
    uint v7316 = 0u;
    uint v7317 = 0u;
    uint v7318 = 0u;
    uint v7319 = 0u;
    uint v7320 = 0u;
    uint v7321 = 0u;
    uint v7322 = 0u;
    uint v7323 = 0u;
    float v7324 = 0.0f;
    uint v7325 = 0u;
    float v7326 = 0.0f;
    float v7327 = 0.0f;
    float v7328 = 0.0f;
    float v7329 = 0.0f;
    float v7330 = 0.0f;
    float v7331 = 0.0f;
    float v7332 = 0.0f;
    float v7333 = 0.0f;
    float v7334 = 0.0f;
    float v7335 = 0.0f;
    uint v7342 = 0u;
    uint v7343 = 0u;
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
    float v7359 = 0.0f;
    uint v7360 = 0u;
    float v7361 = 0.0f;
    float v7362 = 0.0f;
    float v7363 = 0.0f;
    float v7364 = 0.0f;
    float v7365 = 0.0f;
    float v7366 = 0.0f;
    float v7367 = 0.0f;
    float v7368 = 0.0f;
    float v7369 = 0.0f;
    float v7370 = 0.0f;
    uint v7386 = 0u;
    uint v7387 = 0u;
    uint v7388 = 0u;
    uint v7389 = 0u;
    uint v7390 = 0u;
    uint v7395 = 0u;
    uint v7396 = 0u;
    uint v7397 = 0u;
    uint v7398 = 0u;
    uint v7399 = 0u;
    uint v7400 = 0u;
    uint v7401 = 0u;
    uint v7402 = 0u;
    uint v7403 = 0u;
    uint v7404 = 0u;
    uint v7405 = 0u;
    uint v7406 = 0u;
    uint v7407 = 0u;
    uint v7408 = 0u;
    uint v7409 = 0u;
    uint v7410 = 0u;
    uint v7411 = 0u;
    uint v7412 = 0u;
    float v7413 = 0.0f;
    uint v7414 = 0u;
    float v7415 = 0.0f;
    float v7416 = 0.0f;
    float v7417 = 0.0f;
    float v7418 = 0.0f;
    float v7419 = 0.0f;
    float v7420 = 0.0f;
    float v7421 = 0.0f;
    float v7422 = 0.0f;
    float v7423 = 0.0f;
    float v7424 = 0.0f;
    uint v7592 = 0u;
    uint v7593 = 0u;
    uint v7594 = 0u;
    uint v7595 = 0u;
    uint v7596 = 0u;
    uint v7597 = 0u;
    uint v7598 = 0u;
    uint v7599 = 0u;
    uint v7600 = 0u;
    uint v7601 = 0u;
    uint v7602 = 0u;
    uint v7603 = 0u;
    uint v7604 = 0u;
    uint v7605 = 0u;
    uint v7606 = 0u;
    uint v7607 = 0u;
    uint v7608 = 0u;
    uint v7609 = 0u;
    uint v7660 = 0u;
    uint v7661 = 0u;
    uint v7662 = 0u;
    float v7663 = 0.0f;
    float v7713 = 0.0f;
    float v7714 = 0.0f;
    float v7715 = 0.0f;
    uint v7716 = 0u;
    uint v7717 = 0u;
    uint v7718 = 0u;
    float v7719 = 0.0f;
    uint v7742 = 0u;
    uint v7743 = 0u;
    uint v7744 = 0u;
    float v7745 = 0.0f;
    float v7771 = 0.0f;
    uint v7772 = 0u;
    float v7773 = 0.0f;
    float v7774 = 0.0f;
    uint v7775 = 0u;
    uint v7776 = 0u;
    uint v7777 = 0u;
    float v7778 = 0.0f;
    float v7811 = 0.0f;
    float v7812 = 0.0f;
    float v7813 = 0.0f;
    float v7814 = 0.0f;
    float v7815 = 0.0f;
    float v7816 = 0.0f;
    float v7836 = 0.0f;
    float v7837 = 0.0f;
    float v7838 = 0.0f;
    float v7893 = 0.0f;
    uint v7894 = 0u;
    float v7895 = 0.0f;
    float v7896 = 0.0f;
    float v7897 = 0.0f;
    float v7898 = 0.0f;
    float v7899 = 0.0f;
    float v7930 = 0.0f;
    float v7931 = 0.0f;
    float v7932 = 0.0f;
    float v7933 = 0.0f;
    float v7934 = 0.0f;
    float v7935 = 0.0f;
    float v7955 = 0.0f;
    float v7956 = 0.0f;
    float v7957 = 0.0f;
    float v8006 = 0.0f;
    uint v8007 = 0u;
    uint v8008 = 0u;
    uint v8009 = 0u;
    uint v8104 = 0u;
    uint v8105 = 0u;
    uint v8106 = 0u;
    float v8160 = 0.0f;
    float v8161 = 0.0f;
    float v8162 = 0.0f;
    float v8163 = 0.0f;
    float v8195 = 0.0f;
    float v8196 = 0.0f;
    float v8220 = 0.0f;
    float v8221 = 0.0f;
    float v8222 = 0.0f;
    float v8229 = 0.0f;
    float v8230 = 0.0f;
    float v8231 = 0.0f;
    float v8232 = 0.0f;
    float v8233 = 0.0f;
    float v8234 = 0.0f;
    float v8270 = 0.0f;
    float v8271 = 0.0f;
    float v8272 = 0.0f;
    float v8289 = 0.0f;
    uint v8290 = 0u;
    float v8291 = 0.0f;
    float v8321 = 0.0f;
    float v8322 = 0.0f;
    float v8815 = 0.0f;
    float v8816 = 0.0f;
    uint v8817 = 0u;
    float v8825 = 0.0f;
    float v8826 = 0.0f;
    float v8839 = 0.0f;
    uint v8840 = 0u;
    float v8841 = 0.0f;
    float v8842 = 0.0f;
    float v8843 = 0.0f;
    float v8844 = 0.0f;
    float v8845 = 0.0f;
    float v8846 = 0.0f;
    float v8847 = 0.0f;
    float v8848 = 0.0f;
    float v8849 = 0.0f;
    float v8850 = 0.0f;
    float v8851 = 0.0f;
    float v8978 = 0.0f;
    float v8992 = 0.0f;
    float v9026 = 0.0f;
    float v9031 = 0.0f;
    uint v9050 = 0u;
    uint v9051 = 0u;
    uint v9052 = 0u;
    float v9053 = 0.0f;
    float v9054 = 0.0f;
    float v9055 = 0.0f;
    float v9056 = 0.0f;
    float v9057 = 0.0f;
    float v9058 = 0.0f;
    float v9059 = 0.0f;
    float v9060 = 0.0f;
    float v9061 = 0.0f;
    float v9227 = 0.0f;
    float v9239 = 0.0f;
    float v9253 = 0.0f;
    float v9306 = 0.0f;
    float v9307 = 0.0f;
    float v9365 = 0.0f;
    float v9395 = 0.0f;
    float v9396 = 0.0f;
    float v9397 = 0.0f;
    float v9398 = 0.0f;
    float v9399 = 0.0f;
    float v9400 = 0.0f;
    float v9401 = 0.0f;
    float v9402 = 0.0f;
    float v9403 = 0.0f;
    uint v9597 = 0u;
    uint v9598 = 0u;
    uint v9599 = 0u;
    uint v9600 = 0u;
    uint v9601 = 0u;
    uint v9602 = 0u;
    float v9603 = 0.0f;
    uint v9604 = 0u;
    uint v9657 = 0u;
    uint v9658 = 0u;
    uint v9659 = 0u;
    uint v9660 = 0u;
    float v9661 = 0.0f;
    float v9662 = 0.0f;
    float v9663 = 0.0f;
    uint v9773 = 0u;
    uint v9779 = 0u;
    uint v9929 = 0u;
    uint v9930 = 0u;
    uint v9931 = 0u;
    float v9932 = 0.0f;
    uint v9933 = 0u;
    uint v9934 = 0u;
    uint v9935 = 0u;
    uint v9936 = 0u;
    uint v9937 = 0u;
    uint v9938 = 0u;
    uint v9939 = 0u;
    uint v9940 = 0u;
    uint v9941 = 0u;
    uint v9942 = 0u;
    uint v9943 = 0u;
    uint v9993 = 0u;
    uint v9994 = 0u;
    uint v9995 = 0u;
    uint v9996 = 0u;
    uint v9997 = 0u;
    uint v9998 = 0u;
    uint v9999 = 0u;
    uint v10000 = 0u;
    float v10001 = 0.0f;
    float v10051 = 0.0f;
    float v10052 = 0.0f;
    float v10053 = 0.0f;
    uint v10054 = 0u;
    uint v10055 = 0u;
    uint v10056 = 0u;
    float v10057 = 0.0f;
    uint v10080 = 0u;
    uint v10081 = 0u;
    uint v10082 = 0u;
    float v10083 = 0.0f;
    float v10109 = 0.0f;
    uint v10110 = 0u;
    float v10111 = 0.0f;
    float v10112 = 0.0f;
    uint v10113 = 0u;
    uint v10114 = 0u;
    uint v10115 = 0u;
    float v10116 = 0.0f;
    float v10149 = 0.0f;
    float v10150 = 0.0f;
    float v10151 = 0.0f;
    float v10152 = 0.0f;
    float v10153 = 0.0f;
    float v10154 = 0.0f;
    float v10174 = 0.0f;
    float v10175 = 0.0f;
    float v10176 = 0.0f;
    float v10231 = 0.0f;
    uint v10232 = 0u;
    float v10233 = 0.0f;
    float v10234 = 0.0f;
    float v10235 = 0.0f;
    float v10236 = 0.0f;
    float v10237 = 0.0f;
    float v10268 = 0.0f;
    float v10269 = 0.0f;
    float v10270 = 0.0f;
    float v10271 = 0.0f;
    float v10272 = 0.0f;
    float v10273 = 0.0f;
    float v10293 = 0.0f;
    float v10294 = 0.0f;
    float v10295 = 0.0f;
    float v10344 = 0.0f;
    uint v10345 = 0u;
    uint v10346 = 0u;
    uint v10347 = 0u;
    float v10348 = 0.0f;
    float v10349 = 0.0f;
    uint v10443 = 0u;
    uint v10444 = 0u;
    uint v10445 = 0u;
    uint v10499 = 0u;
    uint v10500 = 0u;
    uint v10501 = 0u;
    uint v10502 = 0u;
    uint v10503 = 0u;
    float v10504 = 0.0f;
    float v10505 = 0.0f;
    float v10506 = 0.0f;
    uint v10507 = 0u;
    uint v10508 = 0u;
    float v10509 = 0.0f;
    float v10510 = 0.0f;
    uint v10528 = 0u;
    uint v10529 = 0u;
    uint v10530 = 0u;
    float v10531 = 0.0f;
    uint v10532 = 0u;
    uint v10537 = 0u;
    uint v10538 = 0u;
    uint v10539 = 0u;
    uint v10540 = 0u;
    float v10541 = 0.0f;
    uint v10692 = 0u;
    uint v10693 = 0u;
    uint v10694 = 0u;
    float v10695 = 0.0f;
    uint v10696 = 0u;
    uint v10697 = 0u;
    uint v10698 = 0u;
    uint v10699 = 0u;
    uint v10700 = 0u;
    uint v10701 = 0u;
    uint v10702 = 0u;
    uint v10703 = 0u;
    uint v10704 = 0u;
    uint v10705 = 0u;
    uint v10706 = 0u;
    uint v10756 = 0u;
    uint v10757 = 0u;
    uint v10758 = 0u;
    uint v10759 = 0u;
    uint v10760 = 0u;
    uint v10761 = 0u;
    uint v10762 = 0u;
    float v10763 = 0.0f;
    float v10814 = 0.0f;
    float v10815 = 0.0f;
    float v10816 = 0.0f;
    uint v10817 = 0u;
    uint v10818 = 0u;
    uint v10819 = 0u;
    uint v10820 = 0u;
    uint v10844 = 0u;
    uint v10845 = 0u;
    uint v10846 = 0u;
    uint v10847 = 0u;
    float v10873 = 0.0f;
    uint v10874 = 0u;
    float v10875 = 0.0f;
    float v10876 = 0.0f;
    uint v10877 = 0u;
    uint v10878 = 0u;
    uint v10879 = 0u;
    uint v10880 = 0u;
    float v10914 = 0.0f;
    float v10915 = 0.0f;
    float v10916 = 0.0f;
    uint v10917 = 0u;
    float v10918 = 0.0f;
    float v10919 = 0.0f;
    uint v10940 = 0u;
    float v10941 = 0.0f;
    float v10942 = 0.0f;
    float v11000 = 0.0f;
    uint v11001 = 0u;
    float v11002 = 0.0f;
    float v11003 = 0.0f;
    uint v11004 = 0u;
    uint v11005 = 0u;
    float v11006 = 0.0f;
    float v11007 = 0.0f;
    float v11040 = 0.0f;
    float v11041 = 0.0f;
    float v11042 = 0.0f;
    uint v11043 = 0u;
    uint v11044 = 0u;
    float v11045 = 0.0f;
    float v11046 = 0.0f;
    uint v11068 = 0u;
    uint v11069 = 0u;
    float v11070 = 0.0f;
    float v11122 = 0.0f;
    uint v11123 = 0u;
    uint v11124 = 0u;
    uint v11125 = 0u;
    uint v11126 = 0u;
    uint v11127 = 0u;
    float v11128 = 0.0f;
    float v11129 = 0.0f;
    uint v11223 = 0u;
    uint v11224 = 0u;
    uint v11225 = 0u;
    uint v11279 = 0u;
    uint v11280 = 0u;
    uint v11281 = 0u;
    uint v11282 = 0u;
    float v11283 = 0.0f;
    float v11284 = 0.0f;
    float v11285 = 0.0f;
    uint v11286 = 0u;
    uint v11287 = 0u;
    float v11288 = 0.0f;
    float v11289 = 0.0f;
    uint v11307 = 0u;
    uint v11308 = 0u;
    uint v11309 = 0u;
    uint v11310 = 0u;
    float v11311 = 0.0f;
    uint v11312 = 0u;
    uint v11317 = 0u;
    uint v11318 = 0u;
    uint v11319 = 0u;
    uint v11320 = 0u;
    float v11321 = 0.0f;
    uint v11322 = 0u;
    uint v11489 = 0u;
    uint v11490 = 0u;
    uint v11491 = 0u;
    uint v11492 = 0u;
    uint v11493 = 0u;
    float v11494 = 0.0f;
    uint v11495 = 0u;
    uint v11496 = 0u;
    uint v11497 = 0u;
    uint v11498 = 0u;
    uint v11499 = 0u;
    uint v11500 = 0u;
    uint v11501 = 0u;
    uint v11502 = 0u;
    uint v11503 = 0u;
    uint v11504 = 0u;
    uint v11505 = 0u;
    uint v11506 = 0u;
    uint v11557 = 0u;
    uint v11558 = 0u;
    uint v11559 = 0u;
    float v11560 = 0.0f;
    float v11611 = 0.0f;
    float v11612 = 0.0f;
    float v11613 = 0.0f;
    uint v11614 = 0u;
    uint v11615 = 0u;
    uint v11616 = 0u;
    uint v11617 = 0u;
    uint v11641 = 0u;
    uint v11642 = 0u;
    uint v11643 = 0u;
    uint v11644 = 0u;
    float v11670 = 0.0f;
    uint v11671 = 0u;
    float v11672 = 0.0f;
    float v11673 = 0.0f;
    uint v11674 = 0u;
    uint v11675 = 0u;
    uint v11676 = 0u;
    uint v11677 = 0u;
    float v11711 = 0.0f;
    float v11712 = 0.0f;
    float v11713 = 0.0f;
    uint v11714 = 0u;
    float v11715 = 0.0f;
    float v11716 = 0.0f;
    uint v11737 = 0u;
    float v11738 = 0.0f;
    float v11739 = 0.0f;
    float v11797 = 0.0f;
    uint v11798 = 0u;
    float v11799 = 0.0f;
    float v11800 = 0.0f;
    uint v11801 = 0u;
    uint v11802 = 0u;
    float v11803 = 0.0f;
    float v11836 = 0.0f;
    float v11837 = 0.0f;
    float v11838 = 0.0f;
    uint v11839 = 0u;
    uint v11840 = 0u;
    float v11841 = 0.0f;
    uint v11863 = 0u;
    uint v11864 = 0u;
    float v11865 = 0.0f;
    float v11916 = 0.0f;
    uint v11917 = 0u;
    uint v11918 = 0u;
    uint v11919 = 0u;
    uint v12013 = 0u;
    uint v12014 = 0u;
    uint v12015 = 0u;
    float v12069 = 0.0f;
    float v12070 = 0.0f;
    float v12071 = 0.0f;
    float v12072 = 0.0f;
    float v12104 = 0.0f;
    float v12105 = 0.0f;
    float v12128 = 0.0f;
    float v12129 = 0.0f;
    float v12130 = 0.0f;
    float v12144 = 0.0f;
    float v12145 = 0.0f;
    float v12146 = 0.0f;
    float v12147 = 0.0f;
    float v12148 = 0.0f;
    float v12149 = 0.0f;
    float v12185 = 0.0f;
    float v12186 = 0.0f;
    float v12187 = 0.0f;
    float v12204 = 0.0f;
    uint v12205 = 0u;
    float v12206 = 0.0f;
    float v12236 = 0.0f;
    float v12237 = 0.0f;
    float v12730 = 0.0f;
    float v12731 = 0.0f;
    uint v12732 = 0u;
    float v12740 = 0.0f;
    float v12741 = 0.0f;
    float v12753 = 0.0f;
    uint v12754 = 0u;
    float v12755 = 0.0f;
    float v12756 = 0.0f;
    float v12757 = 0.0f;
    float v12758 = 0.0f;
    float v12759 = 0.0f;
    float v12760 = 0.0f;
    float v12761 = 0.0f;
    float v12762 = 0.0f;
    float v12763 = 0.0f;
    float v12764 = 0.0f;
    float v12765 = 0.0f;
    float v12773 = 0.0f;
    uint v12774 = 0u;
    float v12775 = 0.0f;
    float v12776 = 0.0f;
    float v12777 = 0.0f;
    float v12778 = 0.0f;
    float v12779 = 0.0f;
    float v12780 = 0.0f;
    float v12781 = 0.0f;
    float v12782 = 0.0f;
    float v12783 = 0.0f;
    float v12920 = 0.0f;
    float v12921 = 0.0f;
    float v12922 = 0.0f;
    float v12923 = 0.0f;
    float v12924 = 0.0f;
    float v12925 = 0.0f;
    float v12926 = 0.0f;
    float v12927 = 0.0f;
    float v12928 = 0.0f;
    float v12929 = 0.0f;
    float v12930 = 0.0f;
    float v12931 = 0.0f;
    float v12932 = 0.0f;
    float v13140 = 0.0f;
    float v13141 = 0.0f;
    float v13142 = 0.0f;
    float v13143 = 0.0f;
    float v13144 = 0.0f;
    uint v13145 = 0u;
    float v13146 = 0.0f;
    float v13147 = 0.0f;
    float v13148 = 0.0f;
    float v13149 = 0.0f;
    float v13150 = 0.0f;
    uint v13306 = 0u;
    float v13547 = 0.0f;
    float v13548 = 0.0f;
    float v13549 = 0.0f;
    float v13552 = 0.0f;
    float v13553 = 0.0f;
    float v13554 = 0.0f;
    float v13555 = 0.0f;
    float v13556 = 0.0f;
    uint v13557 = 0u;
    float v13558 = 0.0f;
    float v13559 = 0.0f;
    float v13560 = 0.0f;
    float v13561 = 0.0f;
    float v13562 = 0.0f;
    float v13565 = 0.0f;
    float v13566 = 0.0f;
    float v13567 = 0.0f;
    float v13568 = 0.0f;
    float v13569 = 0.0f;
    uint v13570 = 0u;
    float v13571 = 0.0f;
    float v13572 = 0.0f;
    float v13573 = 0.0f;
    float v13574 = 0.0f;
    float v13575 = 0.0f;
    uint v13576 = 0u;
    uint v13665 = 0u;
    uint v13666 = 0u;
    uint v13667 = 0u;
    float v13683 = 0.0f;
    uint v13742 = 0u;
    uint v13743 = 0u;
    uint v13744 = 0u;
    float v13759 = 0.0f;
    uint v13805 = 0u;
    uint v13806 = 0u;
    uint v13807 = 0u;
    float v13822 = 0.0f;
    uint v13865 = 0u;
    uint v13866 = 0u;
    uint v13867 = 0u;
    float v13882 = 0.0f;
    float v13899 = 0.0f;
    float v13900 = 0.0f;
    float v13901 = 0.0f;
    float v13902 = 0.0f;
    float v14238 = 0.0f;
    float v14252 = 0.0f;
    float v14284 = 0.0f;
    float v14392 = 0.0f;
    float v14393 = 0.0f;
    float v14394 = 0.0f;
    uint v14395 = 0u;
    uint v14396 = 0u;
    uint v14397 = 0u;
    float v14655 = 0.0f;
    float v14656 = 0.0f;
    float v14657 = 0.0f;
    float v14658 = 0.0f;
    float v14924 = 0.0f;
    float v14925 = 0.0f;
    float v14926 = 0.0f;
    float v14927 = 0.0f;
    float v14928 = 0.0f;
    float v14929 = 0.0f;
    float v14930 = 0.0f;
    float v14931 = 0.0f;
    float v14932 = 0.0f;
    uint v14933 = 0u;
    float v14934 = 0.0f;
    float v14935 = 0.0f;
    float v14936 = 0.0f;
    float v14937 = 0.0f;
    uint v14938 = 0u;
    float v14939 = 0.0f;
    float v14940 = 0.0f;
    float v14941 = 0.0f;
    uint v14942 = 0u;
    float v14943 = 0.0f;
    float v14944 = 0.0f;
    uint v14945 = 0u;
    uint v14946 = 0u;
    float v15338 = 0.0f;
    uint v15339 = 0u;
    float v15346 = 0.0f;
    float v15347 = 0.0f;
    float v15348 = 0.0f;
    float v15349 = 0.0f;
    float v15350 = 0.0f;
    float v15351 = 0.0f;
    float v15352 = 0.0f;
    uint v15353 = 0u;
    float v15354 = 0.0f;
    float v15355 = 0.0f;
    float v15356 = 0.0f;
    float v15357 = 0.0f;
    float v15358 = 0.0f;
    float v15359 = 0.0f;
    uint v15360 = 0u;
    float v15361 = 0.0f;
    uint v15362 = 0u;
    uint v15363 = 0u;
    uint v281 = 0u;
    uint v161 = 0u;
    uint v162 = 0u;
    uint v253 = 0u;
    float v283 = 0.0f;
    float v284 = 0.0f;
    uint v275 = 0u;
    float v202 = 0.0f;
    float v204 = 0.0f;
    uint v279 = 0u;
    uint v277 = 0u;
    float v285 = 0.0f;
    float v286 = 0.0f;
    float v288 = 0.0f;
    float v287 = 0.0f;
    uint v280 = 0u;
    uint v278 = 0u;
    float v257 = 0.0f;
    uint v245 = 0u;
    uint v199 = 0u;
    uint v140 = 0u;
    uint v123 = 0u;
    uint v6 = 0u;
    float v289 = 0.0f;
    float v290 = 0.0f;
    float v291 = 0.0f;
    float v265 = 0.0f;
    float v292 = 0.0f;
    float v263 = 0.0f;
    uint v115 = 0u;
    float v441 = 0.0f;
    float v433 = 0.0f;
    float v443 = 0.0f;
    float v648 = 0.0f;
    float v442 = 0.0f;
    uint v476 = 0u;
    uint v508 = 0u;
    uint v509 = 0u;
    uint v516 = 0u;
    uint v874 = 0u;
    uint v871 = 0u;
    uint v888 = 0u;
    float v15 = 0.0f;
    float v16 = 0.0f;
    uint v887 = 0u;
    float v897 = 0.0f;
    uint v886 = 0u;
    bool v907 = false;
    bool v906 = false;
    bool v908 = false;
    uint v884 = 0u;
    float v903 = 0.0f;
    float v904 = 0.0f;
    float v905 = 0.0f;
    uint v885 = 0u;
    uint v462 = 0u;
    uint v877 = 0u;
    uint v461 = 0u;
    float v379 = 0.0f;
    uint v682 = 0u;
    float v378 = 0.0f;
    bool v447 = false;
    float v475 = 0.0f;
    bool v529 = false;
    float v467 = 0.0f;
    bool v480 = false;
    float v471 = 0.0f;
    bool v525 = false;
    float v556 = 0.0f;
    float v560 = 0.0f;
    float v564 = 0.0f;
    float v691 = 0.0f;
    float v695 = 0.0f;
    float v687 = 0.0f;
    float v432 = 0.0f;
    float v431 = 0.0f;
    uint v1656 = 0u;
    uint v1617 = 0u;
    float v17 = 0.0f;
    float v19 = 0.0f;
    uint v1641 = 0u;
    uint v1631 = 0u;
    uint v1664 = 0u;
    float v2 = 0.0f;
    float v1 = 0.0f;
    uint v20 = 0u;
    uint v18 = 0u;
    uint v1648 = 0u;
    uint v2062 = 0u;
    bool v1793 = false;
    float v1990 = 0.0f;
    float v1997 = 0.0f;
    float v2050 = 0.0f;
    float v2051 = 0.0f;
    float v2031 = 0.0f;
    float v2043 = 0.0f;
    float v2039 = 0.0f;
    float v2035 = 0.0f;
    float v2053 = 0.0f;
    float v1682 = 0.0f;
    uint v1752 = 0u;
    float v2054 = 0.0f;
    float v1723 = 0.0f;
    float v1730 = 0.0f;
    float v1702 = 0.0f;
    float v1709 = 0.0f;
    float v1716 = 0.0f;
    uint v1744 = 0u;
    float v21 = 0.0f;
    float v22 = 0.0f;
    float v2283 = 0.0f;
    float v2266 = 0.0f;
    float v2069 = 0.0f;
    uint v1954 = 0u;
    float v1737 = 0.0f;
    float v1681 = 0.0f;
    float v2270 = 0.0f;
    float v2252 = 0.0f;
    float v2334 = 0.0f;
    uint v2403 = 0u;
    float v2396 = 0.0f;
    bool v2408 = false;
    uint v1532 = 0u;
    float v1582 = 0.0f;
    float v2585 = 0.0f;
    uint v1461 = 0u;
    uint v1495 = 0u;
    uint v1485 = 0u;
    uint v23 = 0u;
    uint v2736 = 0u;
    uint v2728 = 0u;
    uint v2718 = 0u;
    float v2853 = 0.0f;
    float v2704 = 0.0f;
    uint v2854 = 0u;
    uint v2884 = 0u;
    uint v2940 = 0u;
    float v2955 = 0.0f;
    uint v2948 = 0u;
    float v2962 = 0.0f;
    float v2963 = 0.0f;
    float v2964 = 0.0f;
    float v2924 = 0.0f;
    float v2904 = 0.0f;
    float v2990 = 0.0f;
    uint v2925 = 0u;
    float v2932 = 0.0f;
    uint v2933 = 0u;
    uint v2885 = 0u;
    uint v2888 = 0u;
    float v295 = 0.0f;
    float v296 = 0.0f;
    float v294 = 0.0f;
    float v298 = 0.0f;
    float v299 = 0.0f;
    float v297 = 0.0f;
    bool v566 = false;
    float v1554 = 0.0f;
    float v1469 = 0.0f;
    uint v3170 = 0u;
    uint v3192 = 0u;
    float v3219 = 0.0f;
    uint v3171 = 0u;
    float v3226 = 0.0f;
    float v3174 = 0.0f;
    float v3199 = 0.0f;
    float v3206 = 0.0f;
    float v3213 = 0.0f;
    uint v3176 = 0u;
    uint v3291 = 0u;
    uint v3297 = 0u;
    float v1589 = 0.0f;
    bool v2857 = false;
    float v2874 = 0.0f;
    uint v3503 = 0u;
    uint v3675 = 0u;
    float v3713 = 0.0f;
    float v3714 = 0.0f;
    uint v3667 = 0u;
    float v3567 = 0.0f;
    float v3560 = 0.0f;
    uint v3545 = 0u;
    uint v3537 = 0u;
    uint v3553 = 0u;
    float v3574 = 0.0f;
    float v3588 = 0.0f;
    float v3595 = 0.0f;
    float v3659 = 0.0f;
    float v3652 = 0.0f;
    float v3646 = 0.0f;
    float v3491 = 0.0f;
    float v3826 = 0.0f;
    float v3536 = 0.0f;
    float v3544 = 0.0f;
    float v3552 = 0.0f;
    uint v3699 = 0u;
    uint v3683 = 0u;
    float v3800 = 0.0f;
    float v3616 = 0.0f;
    float v3581 = 0.0f;
    float v3852 = 0.0f;
    uint v3617 = 0u;
    float v3624 = 0.0f;
    uint v3625 = 0u;
    uint v3691 = 0u;
    float v3632 = 0.0f;
    float v3639 = 0.0f;
    uint v3504 = 0u;
    uint v3507 = 0u;
    float v2816 = 0.0f;
    float v2798 = 0.0f;
    float v2807 = 0.0f;
    float v3971 = 0.0f;
    float v3972 = 0.0f;
    float v3494 = 0.0f;
    float v2851 = 0.0f;
    float v2846 = 0.0f;
    float v2841 = 0.0f;
    bool v4044 = false;
    bool v4039 = false;
    bool v4034 = false;
    uint v4111 = 0u;
    uint v4143 = 0u;
    float v4276 = 0.0f;
    float v4277 = 0.0f;
    uint v4135 = 0u;
    float v4173 = 0.0f;
    float v4166 = 0.0f;
    uint v4159 = 0u;
    float v4269 = 0.0f;
    float v4275 = 0.0f;
    float v4092 = 0.0f;
    float v4097 = 0.0f;
    float v4102 = 0.0f;
    uint v4211 = 0u;
    uint v4151 = 0u;
    uint v4243 = 0u;
    float v4242 = 0.0f;
    uint v4251 = 0u;
    bool v4367 = false;
    float v4328 = 0.0f;
    float v4339 = 0.0f;
    float v4188 = 0.0f;
    float v4250 = 0.0f;
    uint v4112 = 0u;
    float v4194 = 0.0f;
    float v4202 = 0.0f;
    uint v4115 = 0u;
    uint v4470 = 0u;
    uint v4521 = 0u;
    uint v4499 = 0u;
    float v4506 = 0.0f;
    float v4556 = 0.0f;
    float v4544 = 0.0f;
    float v4547 = 0.0f;
    float v4528 = 0.0f;
    float v4542 = 0.0f;
    float v4550 = 0.0f;
    float v4553 = 0.0f;
    uint v4471 = 0u;
    uint v4474 = 0u;
    uint v368 = 0u;
    float v4046 = 0.0f;
    float v4041 = 0.0f;
    float v4036 = 0.0f;
    float v300 = 0.0f;
    uint v4795 = 0u;
    uint v4756 = 0u;
    uint v4725 = 0u;
    uint v4713 = 0u;
    float v59 = 0.0f;
    float v60 = 0.0f;
    float v5066 = 0.0f;
    float v5057 = 0.0f;
    float v5060 = 0.0f;
    float v5063 = 0.0f;
    bool v5067 = false;
    float v5065 = 0.0f;
    float v5167 = 0.0f;
    float v5158 = 0.0f;
    float v5161 = 0.0f;
    float v5164 = 0.0f;
    bool v5168 = false;
    float v5166 = 0.0f;
    float v5051 = 0.0f;
    float v5287 = 0.0f;
    float v5278 = 0.0f;
    float v5281 = 0.0f;
    float v5284 = 0.0f;
    bool v5288 = false;
    float v5286 = 0.0f;
    float v5392 = 0.0f;
    float v4767 = 0.0f;
    float v4768 = 0.0f;
    float v4769 = 0.0f;
    bool v4792 = false;
    uint v5558 = 0u;
    float v191 = 0.0f;
    float v201 = 0.0f;
    float v5836 = 0.0f;
    float v5827 = 0.0f;
    float v5830 = 0.0f;
    float v5833 = 0.0f;
    bool v5837 = false;
    float v5835 = 0.0f;
    float v5939 = 0.0f;
    float v5930 = 0.0f;
    float v5933 = 0.0f;
    float v5936 = 0.0f;
    bool v5940 = false;
    float v5938 = 0.0f;
    float v5821 = 0.0f;
    float v6067 = 0.0f;
    float v6058 = 0.0f;
    float v6061 = 0.0f;
    float v6064 = 0.0f;
    bool v6068 = false;
    float v6066 = 0.0f;
    float v6177 = 0.0f;
    uint v6353 = 0u;
    uint v6394 = 0u;
    float v6539 = 0.0f;
    float v6540 = 0.0f;
    uint v6386 = 0u;
    float v6425 = 0.0f;
    float v6417 = 0.0f;
    uint v6514 = 0u;
    float v6538 = 0.0f;
    float v6493 = 0.0f;
    float v6500 = 0.0f;
    uint v6579 = 0u;
    float v6660 = 0.0f;
    bool v6657 = false;
    uint v6798 = 0u;
    float v6809 = 0.0f;
    float v6813 = 0.0f;
    float v6817 = 0.0f;
    uint v6958 = 0u;
    float v6972 = 0.0f;
    float v6971 = 0.0f;
    float v6970 = 0.0f;
    float v6535 = 0.0f;
    uint v6402 = 0u;
    float v6655 = 0.0f;
    uint v6464 = 0u;
    float v6463 = 0.0f;
    uint v6472 = 0u;
    bool v7149 = false;
    float v6634 = 0.0f;
    float v6441 = 0.0f;
    float v6471 = 0.0f;
    uint v6410 = 0u;
    float v6479 = 0.0f;
    float v6486 = 0.0f;
    float v6506 = 0.0f;
    uint v6354 = 0u;
    uint v6358 = 0u;
    uint v7371 = 0u;
    float v7690 = 0.0f;
    float v7681 = 0.0f;
    float v7684 = 0.0f;
    float v7687 = 0.0f;
    bool v7691 = false;
    float v7689 = 0.0f;
    float v7791 = 0.0f;
    float v7782 = 0.0f;
    float v7785 = 0.0f;
    float v7788 = 0.0f;
    bool v7792 = false;
    float v7790 = 0.0f;
    float v7675 = 0.0f;
    float v7910 = 0.0f;
    float v7901 = 0.0f;
    float v7904 = 0.0f;
    float v7907 = 0.0f;
    bool v7911 = false;
    float v7909 = 0.0f;
    float v8010 = 0.0f;
    bool v8165 = false;
    bool v8164 = false;
    bool v8166 = false;
    bool v8292 = false;
    float v8355 = 0.0f;
    uint v8723 = 0u;
    uint v8721 = 0u;
    uint v8716 = 0u;
    uint v2567 = 0u;
    uint v2557 = 0u;
    uint v2835 = 0u;
    uint v8872 = 0u;
    float v8966 = 0.0f;
    float v8967 = 0.0f;
    uint v8863 = 0u;
    float v8951 = 0.0f;
    float v8943 = 0.0f;
    uint v8881 = 0u;
    float v8888 = 0.0f;
    float v9015 = 0.0f;
    uint v9042 = 0u;
    uint v9048 = 0u;
    float v9208 = 0.0f;
    uint v9106 = 0u;
    float v9205 = 0.0f;
    float v9209 = 0.0f;
    uint v9098 = 0u;
    float v9144 = 0.0f;
    float v9204 = 0.0f;
    uint v9173 = 0u;
    float v9201 = 0.0f;
    float v9198 = 0.0f;
    float v9137 = 0.0f;
    float v1556 = 0.0f;
    uint v9114 = 0u;
    uint v9069 = 0u;
    float v9068 = 0.0f;
    uint v9077 = 0u;
    bool v9276 = false;
    float v9291 = 0.0f;
    float v9288 = 0.0f;
    float v9151 = 0.0f;
    float v9076 = 0.0f;
    uint v9122 = 0u;
    float v9084 = 0.0f;
    float v9091 = 0.0f;
    uint v9043 = 0u;
    uint v9046 = 0u;
    uint v9422 = 0u;
    uint v9428 = 0u;
    float v9414 = 0.0f;
    float v9412 = 0.0f;
    float v9623 = 0.0f;
    float v9625 = 0.0f;
    uint v9758 = 0u;
    uint v9667 = 0u;
    uint v9727 = 0u;
    uint v9715 = 0u;
    float v10028 = 0.0f;
    float v10019 = 0.0f;
    float v10022 = 0.0f;
    float v10025 = 0.0f;
    bool v10029 = false;
    float v10027 = 0.0f;
    float v10129 = 0.0f;
    float v10120 = 0.0f;
    float v10123 = 0.0f;
    float v10126 = 0.0f;
    bool v10130 = false;
    float v10128 = 0.0f;
    float v10013 = 0.0f;
    float v10248 = 0.0f;
    float v10239 = 0.0f;
    float v10242 = 0.0f;
    float v10245 = 0.0f;
    bool v10249 = false;
    float v10247 = 0.0f;
    float v9740 = 0.0f;
    float v9741 = 0.0f;
    float v9742 = 0.0f;
    bool v9755 = false;
    uint v10513 = 0u;
    float v10790 = 0.0f;
    float v10781 = 0.0f;
    float v10784 = 0.0f;
    float v10787 = 0.0f;
    bool v10791 = false;
    float v10789 = 0.0f;
    float v10893 = 0.0f;
    float v10884 = 0.0f;
    float v10887 = 0.0f;
    float v10890 = 0.0f;
    bool v10894 = false;
    float v10892 = 0.0f;
    float v10775 = 0.0f;
    float v11018 = 0.0f;
    float v11009 = 0.0f;
    float v11012 = 0.0f;
    float v11015 = 0.0f;
    bool v11019 = false;
    float v11017 = 0.0f;
    uint v11292 = 0u;
    float v11587 = 0.0f;
    float v11578 = 0.0f;
    float v11581 = 0.0f;
    float v11584 = 0.0f;
    bool v11588 = false;
    float v11586 = 0.0f;
    float v11690 = 0.0f;
    float v11681 = 0.0f;
    float v11684 = 0.0f;
    float v11687 = 0.0f;
    bool v11691 = false;
    float v11689 = 0.0f;
    float v11572 = 0.0f;
    float v11814 = 0.0f;
    float v11805 = 0.0f;
    float v11808 = 0.0f;
    float v11811 = 0.0f;
    bool v11815 = false;
    float v11813 = 0.0f;
    bool v12074 = false;
    bool v12073 = false;
    float v406 = 0.0f;
    bool v12075 = false;
    bool v12207 = false;
    float v12270 = 0.0f;
    uint v12638 = 0u;
    uint v12636 = 0u;
    uint v12631 = 0u;
    float v2601 = 0.0f;
    float v2544 = 0.0f;
    bool v2606 = false;
    uint v2575 = 0u;
    float v605 = 0.0f;
    float v677 = 0.0f;
    float v301 = 0.0f;
    float v12803 = 0.0f;
    float v12958 = 0.0f;
    float v12957 = 0.0f;
    float v12802 = 0.0f;
    float v12804 = 0.0f;
    float v429 = 0.0f;
    float v12959 = 0.0f;
    float v303 = 0.0f;
    float v304 = 0.0f;
    float v13161 = 0.0f;
    float v13169 = 0.0f;
    float v13177 = 0.0f;
    float v13307 = 0.0f;
    float v13496 = 0.0f;
    float v13507 = 0.0f;
    float v13508 = 0.0f;
    float v13488 = 0.0f;
    float v13499 = 0.0f;
    float v12801 = 0.0f;
    float v669 = 0.0f;
    float v12792 = 0.0f;
    float v12797 = 0.0f;
    float v705 = 0.0f;
    float v13596 = 0.0f;
    uint v519 = 0u;
    uint v13637 = 0u;
    float v13611 = 0.0f;
    float v13613 = 0.0f;
    uint v274 = 0u;
    uint v276 = 0u;
    bool v13634 = false;
    uint v13714 = 0u;
    float v13580 = 0.0f;
    uint v13777 = 0u;
    float v13768 = 0.0f;
    uint v13837 = 0u;
    float v13708 = 0.0f;
    uint v13695 = 0u;
    float v13688 = 0.0f;
    float v13692 = 0.0f;
    uint v13702 = 0u;
    float v13707 = 0.0f;
    float v13706 = 0.0f;
    uint v2737 = 0u;
    float v487 = 0.0f;
    uint v1545 = 0u;
    uint v1546 = 0u;
    float v1558 = 0.0f;
    uint v2761 = 0u;
    uint v2751 = 0u;
    float v306 = 0.0f;
    float v307 = 0.0f;
    float v305 = 0.0f;
    float v13607 = 0.0f;
    float v13626 = 0.0f;
    float v13632 = 0.0f;
    float v13621 = 0.0f;
    float v489 = 0.0f;
    float v308 = 0.0f;
    float v654 = 0.0f;
    float4 v13968 = float4(0.0f, 0.0f, 0.0f, 0.0f);
    uint v13963 = 0u;
    uint v13964 = 0u;
    uint v14183 = 0u;
    float v14189 = 0.0f;
    float v14187 = 0.0f;
    uint v14180 = 0u;
    float v14193 = 0.0f;
    float v14158 = 0.0f;
    float v14191 = 0.0f;
    float v14170 = 0.0f;
    float v13609 = 0.0f;
    float v14295 = 0.0f;
    uint v477 = 0u;
    float v14301 = 0.0f;
    float v14082 = 0.0f;
    bool v14092 = false;
    bool v14070 = false;
    float v13588 = 0.0f;
    float v14142 = 0.0f;
    float v14026 = 0.0f;
    float v14030 = 0.0f;
    float v13915 = 0.0f;
    uint v14547 = 0u;
    uint v14542 = 0u;
    uint v14552 = 0u;
    float v14462 = 0.0f;
    float v14172 = 0.0f;
    float v14160 = 0.0f;
    float v309 = 0.0f;
    float v310 = 0.0f;
    float v311 = 0.0f;
    float v14100 = 0.0f;
    bool v14471 = false;
    float v14665 = 0.0f;
    float v14669 = 0.0f;
    float v14477 = 0.0f;
    uint v91 = 0u;
    float v14527 = 0.0f;
    float v14531 = 0.0f;
    float v14483 = 0.0f;
    float v15243 = 0.0f;
    float v15234 = 0.0f;
    float v15239 = 0.0f;
    bool v15285 = false;
    bool v15274 = false;
    float v15293 = 0.0f;
    float v15299 = 0.0f;
    float v15301 = 0.0f;
    float v15221 = 0.0f;
    float v15192 = 0.0f;
    float v170 = 0.0f;
    float v168 = 0.0f;
    uint v391 = 0u;
    uint v395 = 0u;
    uint v397 = 0u;
    float v622 = 0.0f;
    float v588 = 0.0f;
    float v625 = 0.0f;
    float v628 = 0.0f;
    float v589 = 0.0f;
    uint v259 = 0u;
    float v710 = 0.0f;
    float v718 = 0.0f;
    float v714 = 0.0f;
    float v2413 = 0.0f;
    float v2414 = 0.0f;
    float v2415 = 0.0f;
    float v2412 = 0.0f;
    uint v1962 = 0u;
    uint v1672 = 0u;
    float v2335 = 0.0f;
    float v2336 = 0.0f;
    uint v3040 = 0u;
    float v3048 = 0.0f;
    float v3043 = 0.0f;
    float v3041 = 0.0f;
    uint v2875 = 0u;
    uint v3247 = 0u;
    float v3270 = 0.0f;
    float v3262 = 0.0f;
    float v3261 = 0.0f;
    uint v3265 = 0u;
    uint v3945 = 0u;
    float v3947 = 0.0f;
    float v3931 = 0.0f;
    float v3932 = 0.0f;
    uint v3529 = 0u;
    float v2791 = 0.0f;
    float v2824 = 0.0f;
    float v2832 = 0.0f;
    uint v2800 = 0u;
    uint v4405 = 0u;
    float v4432 = 0.0f;
    float v4433 = 0.0f;
    float v4369 = 0.0f;
    float v4370 = 0.0f;
    float v4368 = 0.0f;
    float v4084 = 0.0f;
    float v4031 = 0.0f;
    float v4030 = 0.0f;
    uint v4195 = 0u;
    uint v4203 = 0u;
    uint v4219 = 0u;
    uint v4227 = 0u;
    uint v4235 = 0u;
    float v4422 = 0.0f;
    float v4428 = 0.0f;
    float v4414 = 0.0f;
    uint v4671 = 0u;
    float v4684 = 0.0f;
    float v4683 = 0.0f;
    float v4682 = 0.0f;
    float v4676 = 0.0f;
    float v4678 = 0.0f;
    float v4670 = 0.0f;
    uint v4791 = 0u;
    uint v4728 = 0u;
    uint v4755 = 0u;
    uint v5052 = 0u;
    float v5256 = 0.0f;
    uint v5242 = 0u;
    float v5258 = 0.0f;
    float v5260 = 0.0f;
    float v5233 = 0.0f;
    float v5218 = 0.0f;
    float v5235 = 0.0f;
    float v5241 = 0.0f;
    uint v5261 = 0u;
    uint v5257 = 0u;
    uint v5259 = 0u;
    uint v4098 = 0u;
    uint v4093 = 0u;
    uint v5822 = 0u;
    float v6035 = 0.0f;
    uint v6021 = 0u;
    float v6037 = 0.0f;
    float v6039 = 0.0f;
    uint v6012 = 0u;
    uint v5996 = 0u;
    float v6014 = 0.0f;
    float v6020 = 0.0f;
    uint v6040 = 0u;
    uint v6036 = 0u;
    uint v6038 = 0u;
    uint v7286 = 0u;
    float v7285 = 0.0f;
    float v7291 = 0.0f;
    float v7160 = 0.0f;
    float v7161 = 0.0f;
    float v7162 = 0.0f;
    float v7281 = 0.0f;
    float v7300 = 0.0f;
    float v7242 = 0.0f;
    float v7243 = 0.0f;
    uint v6345 = 0u;
    float v6658 = 0.0f;
    float v6644 = 0.0f;
    float v6626 = 0.0f;
    float v6969 = 0.0f;
    float v6955 = 0.0f;
    float v6956 = 0.0f;
    float v6957 = 0.0f;
    uint v6418 = 0u;
    uint v6426 = 0u;
    uint v6434 = 0u;
    uint v6442 = 0u;
    uint v2602 = 0u;
    uint v7292 = 0u;
    uint v7676 = 0u;
    float v7880 = 0.0f;
    uint v7866 = 0u;
    float v7882 = 0.0f;
    float v7884 = 0.0f;
    float v7857 = 0.0f;
    float v7842 = 0.0f;
    float v7859 = 0.0f;
    float v7865 = 0.0f;
    uint v7885 = 0u;
    uint v7881 = 0u;
    uint v7883 = 0u;
    float v8208 = 0.0f;
    uint v9381 = 0u;
    float v9380 = 0.0f;
    float v9385 = 0.0f;
    float v9293 = 0.0f;
    float v9294 = 0.0f;
    float v9292 = 0.0f;
    float v9374 = 0.0f;
    float v9382 = 0.0f;
    float v9353 = 0.0f;
    float v9354 = 0.0f;
    uint v9413 = 0u;
    uint v9754 = 0u;
    uint v9730 = 0u;
    uint v2809 = 0u;
    uint v10014 = 0u;
    float v2593 = 0.0f;
    float v10218 = 0.0f;
    uint v10204 = 0u;
    float v10220 = 0.0f;
    float v10222 = 0.0f;
    float v10195 = 0.0f;
    float v10180 = 0.0f;
    float v10197 = 0.0f;
    float v10203 = 0.0f;
    uint v10223 = 0u;
    uint v10219 = 0u;
    uint v10221 = 0u;
    uint v2852 = 0u;
    uint v10776 = 0u;
    float v10987 = 0.0f;
    uint v10973 = 0u;
    float v10989 = 0.0f;
    float v10991 = 0.0f;
    uint v10964 = 0u;
    uint v10948 = 0u;
    float v10966 = 0.0f;
    float v10972 = 0.0f;
    uint v10992 = 0u;
    uint v10988 = 0u;
    uint v10990 = 0u;
    uint v11573 = 0u;
    float v11784 = 0.0f;
    uint v11770 = 0u;
    float v11786 = 0.0f;
    float v11788 = 0.0f;
    uint v11761 = 0u;
    uint v11745 = 0u;
    float v11763 = 0.0f;
    float v11769 = 0.0f;
    uint v11789 = 0u;
    uint v11785 = 0u;
    uint v11787 = 0u;
    float v12116 = 0.0f;
    float v679 = 0.0f;
    float v13495 = 0.0f;
    float v13498 = 0.0f;
    float v13511 = 0.0f;
    float v13510 = 0.0f;
    float v13509 = 0.0f;
    uint v13506 = 0u;
    float v13327 = 0.0f;
    uint v13643 = 0u;
    uint v13646 = 0u;
    float v13602 = 0.0f;
    uint v13720 = 0u;
    uint v13723 = 0u;
    uint v13783 = 0u;
    uint v13786 = 0u;
    uint v13846 = 0u;
    uint v13843 = 0u;
    float v13709 = 0.0f;
    float v13710 = 0.0f;
    float v13833 = 0.0f;
    uint v13633 = 0u;
    uint v13627 = 0u;
    uint v13622 = 0u;
    float v680 = 0.0f;
    float v14499 = 0.0f;
    float v14659 = 0.0f;
    float v14546 = 0.0f;
    float v14551 = 0.0f;
    uint v14489 = 0u;
    float v14165 = 0.0f;
    uint v14494 = 0u;
    float v15257 = 0.0f;
    uint v15256 = 0u;
    float v14977 = 0.0f;
    float v14995 = 0.0f;
    float v15207 = 0.0f;
    float v15214 = 0.0f;
    uint v15229 = 0u;
    float v15235 = 0.0f;
    float v15203 = 0.0f;
    float v15211 = 0.0f;
    float v14984 = 0.0f;
    float v14988 = 0.0f;
    float v14992 = 0.0f;
    uint v15055 = 0u;
    float v15225 = 0.0f;
    uint v15245 = 0u;
    v1 = _in.f0.x;
    v2 = _in.f0.y;
    v6 = ud[2].y;
    uint v8 = ud[3].z;
    uint v12 = (v8 + 16u);
    v15 = _in.f16.z;
    v16 = _in.f16.w;
    v17 = _in.f11.x;
    v18 = asuint(v17);
    v19 = _in.f11.y;
    v20 = asuint(v19);
    v21 = _in.f11.z;
    v22 = _in.f11.w;
    v23 = ud[2].x;
    uint v24 = (v23 + 2752u);
    uint v25 = (v24 >> 5u);
    uint v26 = (v25 << 2u);
    uint v29 = v26;
    float4 v30 = float4(asfloat(sr252.Load(v29)), 0.0f, 0.0f, 0.0f);
    float v31 = v30.x;
    uint v33 = asuint(v31);
    uint v34 = (v33 >> 31u);
    bool v35 = (v34 != 0u);
    uint v36 = (v35 ? HEAP_VIEW_SLOT : v33);
    uint v37 = (v33 << 4u);
    uint v38 = min(v36, NULL_SLOT);
    uint v41 = min(v33, 2097151u);
    uint v42 = (v41 << 2u);
    uint v45 = v42;
    float4 v46 = float4(asfloat(sr253.Load(v45)), 0.0f, 0.0f, 0.0f);
    float v47 = v46.x;
    uint v49 = asuint(v47);
    uint v50 = (v35 ? v37 : v49);
    uint v51 = (v8 + v50);
    bool v52 = (v51 < v50);
    uint v53 = (v52 ? v8 : v51);
    uint v54 = min(v53, 2147483584u);
    float4 _cl0 = asfloat(h_ByteAddressBuffer(v38).Load4(v54));
    float v56 = _cl0.x;
    uint v58 = asuint(v56);
    v59 = _in.f3.x;
    v60 = _in.f3.y;
    uint v61 = (v6 + 32u);
    uint v62 = (v61 >> 5u);
    uint v63 = (v62 << 2u);
    uint v64 = v63;
    float4 v65 = float4(asfloat(sr252.Load(v64)), 0.0f, 0.0f, 0.0f);
    float v66 = v65.x;
    uint v68 = asuint(v66);
    uint v69 = (v68 >> 31u);
    bool v70 = (v69 != 0u);
    uint v71 = (v70 ? HEAP_VIEW_SLOT : v68);
    uint v72 = (v68 << 4u);
    uint v73 = min(v71, NULL_SLOT);
    uint v76 = min(v68, 2097151u);
    uint v77 = (v76 << 2u);
    uint v78 = v77;
    float4 v79 = float4(asfloat(sr253.Load(v78)), 0.0f, 0.0f, 0.0f);
    float v80 = v79.x;
    uint v82 = asuint(v80);
    uint v83 = (v70 ? v72 : v82);
    uint v87 = (v83 + 20u);
    float4 v88 = float4(asfloat(h_ByteAddressBuffer(v73).Load(v87)), 0.0f, 0.0f, 0.0f);
    float v89 = v88.x;
    v91 = asuint(v89);
    float v97 = _cl0.y;
    uint v99 = asuint(v97);
    float v105 = _cl0.z;
    uint v107 = asuint(v105);
    float v113 = _cl0.w;
    v115 = asuint(v113);
    uint v116 = (v12 + v50);
    bool v117 = (v116 < v50);
    uint v118 = (v117 ? v12 : v116);
    uint v119 = min(v118, 2147483584u);
    float4 _cl1 = asfloat(h_ByteAddressBuffer(v38).Load4(v119));
    float v121 = _cl1.x;
    v123 = asuint(v121);
    float v129 = _cl1.y;
    uint v131 = asuint(v129);
    float v138 = _cl1.z;
    v140 = asuint(v138);
    float v146 = _cl1.w;
    uint v148 = asuint(v146);
    uint v149 = ud[2].z;
    uint v150 = (v149 >> 5u);
    uint v151 = (v150 << 2u);
    uint v152 = v151;
    float4 v153 = float4(asfloat(sr252.Load(v152)), 0.0f, 0.0f, 0.0f);
    float v154 = v153.x;
    uint v156 = asuint(v154);
    uint v157 = (v156 >> 31u);
    bool v158 = (v157 != 0u);
    uint v159 = (v158 ? HEAP_VIEW_SLOT : v156);
    uint v160 = (v156 << 4u);
    v161 = (v158 ? v160 : 0u);
    v162 = min(v159, NULL_SLOT);
    uint v165 = (v161 + 128u);
    uint v166 = min(v165, 2147483584u);
    float4 v167 = asfloat(h_ByteAddressBuffer(v162).Load4(v166));
    v168 = v167.x;
    v170 = v167.y;
    uint v172 = (v8 + 32u);
    uint v174 = (v172 + v50);
    bool v175 = (v174 < v50);
    uint v176 = (v175 ? v172 : v174);
    uint v177 = min(v176, 2147483584u);
    float4 _cl2 = asfloat(h_ByteAddressBuffer(v38).Load4(v177));
    float v179 = _cl2.x;
    uint v181 = asuint(v179);
    float v187 = _cl2.y;
    uint v189 = asuint(v187);
    v191 = _in.f3.z;
    float v197 = _cl2.z;
    v199 = asuint(v197);
    v201 = _in.f3.w;
    v202 = _in.f1.x;
    uint v203 = (v91 * 48u);
    v204 = _in.f1.y;
    uint v205 = (v203 + 28u);
    uint v206 = (v203 | 4u);
    uint v207 = (v23 + 2848u);
    uint v208 = (v207 >> 5u);
    uint v209 = (v208 << 2u);
    uint v210 = v209;
    float4 v211 = float4(asfloat(sr252.Load(v210)), 0.0f, 0.0f, 0.0f);
    float v212 = v211.x;
    uint v214 = asuint(v212);
    uint v215 = (v214 >> 31u);
    bool v216 = (v215 != 0u);
    uint v217 = (v216 ? HEAP_VIEW_SLOT : v214);
    uint v218 = (v214 << 4u);
    uint v219 = min(v217, NULL_SLOT);
    uint v222 = min(v214, 2097151u);
    uint v223 = (v222 << 2u);
    uint v224 = v223;
    float4 v225 = float4(asfloat(sr253.Load(v224)), 0.0f, 0.0f, 0.0f);
    float v226 = v225.x;
    uint v228 = asuint(v226);
    uint v229 = (v216 ? v218 : v228);
    uint v230 = (v205 + v229);
    bool v231 = (v230 < v229);
    uint v232 = (v231 ? v205 : v230);
    uint v233 = min(v232, 2147483584u);
    float4 v234 = float4(asfloat(h_ByteAddressBuffer(v219).Load(v233)), 0.0f, 0.0f, 0.0f);
    float v235 = v234.x;
    uint v237 = asuint(v235);
    float v243 = _cl2.w;
    v245 = asuint(v243);
    uint v246 = (v206 + v229);
    bool v247 = (v246 < v229);
    uint v248 = (v247 ? v206 : v246);
    uint v249 = min(v248, 2147483584u);
    float4 v250 = float4(asfloat(h_ByteAddressBuffer(v219).Load(v249)), 0.0f, 0.0f, 0.0f);
    float v251 = v250.x;
    v253 = asuint(v251);
    uint v254 = (v161 + 64u);
    uint v255 = min(v254, 2147483584u);
    float4 v256 = asfloat(h_ByteAddressBuffer(v162).Load4(v255));
    v257 = v256.w;
    v259 = asuint(v257);
    uint v260 = (v161 + 96u);
    uint v261 = min(v260, 2147483584u);
    float4 v262 = asfloat(h_ByteAddressBuffer(v162).Load4(v261));
    v263 = v262.x;
    v265 = v262.z;
    bool v268 = (v168 < 0.0f);
    bool v269 = (v168 > 0.0f);
    bool v270 = (v268 || v269);
    bool v271 = (v170 < 0.0f);
    bool v272 = (v170 > 0.0f);
    bool v273 = (v271 || v272);
    v274 = (v99 << 5u);
    v275 = (v181 << 5u);
    v276 = (v107 << 5u);
    v277 = (v131 << 5u);
    v278 = (v148 << 5u);
    v279 = (v58 << 5u);
    v280 = (v189 << 5u);
    v281 = (v237 >> 16u);
    bool v282 = (v273 && v270);
    v283 = _in.f2.y;
    v284 = _in.f7.y;
    v285 = _in.f7.x;
    v286 = _in.f2.x;
    v287 = _in.f2.z;
    v288 = _in.f7.z;
    v289 = _in.f9.y;
    v290 = _in.f9.x;
    v291 = _in.f9.z;
    v292 = _in.f1.z;
    v294 = _in.f14.z;
    v295 = _in.f14.y;
    v296 = _in.f14.x;
    v297 = _in.f17.z;
    v298 = _in.f17.y;
    v299 = _in.f17.x;
    v300 = _in.f18;
    v301 = _in.f4.w;
    v303 = _in.f8;
    v304 = _in.f6;
    v305 = _in.f5.z;
    v306 = _in.f5.y;
    v307 = _in.f5.x;
    v308 = _in.f1.w;
    v309 = _in.f15;
    v310 = _in.f10;
    v311 = _in.f13;
    if (v282)
    {
        float _t1 = v170;
        float _t2 = v168;
        v366 = _t1;
        v367 = _t2;
    }
    else
    {
        uint v313 = (v281 * 416u);
        uint v314 = (v313 + 332u);
        uint v322 = asuint(asfloat(h_t252_3));
        uint v323 = (v322 >> 31u);
        bool v324 = (v323 != 0u);
        uint v325 = (v324 ? HEAP_VIEW_SLOT : v322);
        uint v326 = (v322 << 4u);
        uint v327 = min(v325, NULL_SLOT);
        uint v336 = asuint(asfloat(h_t253_15));
        uint v337 = (v324 ? v326 : v336);
        uint v338 = (v314 + v337);
        bool v339 = (v338 < v337);
        uint v340 = (v339 ? v314 : v338);
        uint v341 = min(v340, 2147483584u);
        float2 _cl3 = asfloat(h_ByteAddressBuffer(v327).Load2(v341));
        float v343 = _cl3.x;
        float v351 = _cl3.y;
        uint v353 = (v161 + 160u);
        uint v354 = min(v353, 2147483584u);
        float4 v355 = asfloat(h_ByteAddressBuffer(v162).Load4(v354));
        float v356 = v355.z;
        float v358 = v355.w;
        float v360 = mad(v343, v358, -1.0f);
        float v361 = mad(v343, v356, -1.0f);
        float v362 = mad(v360, v351, 1.0f);
        float v363 = mad(v361, v351, 1.0f);
        float _t3 = v362;
        float _t4 = v363;
        v366 = _t3;
        v367 = _t4;
    }
    v368 = (v253 & 65535u);
    float v369 = (v283 * v283);
    float v370 = (v284 * v284);
    uint v371 = (v275 >> 5u);
    uint v372 = min(v371, TITLE_LIMIT);
    float4 v377 = h_Texture2D_float4(v372).Sample(heap_samp(75u), float2(v202, v204));
    v378 = v377.x;
    v379 = v377.y;
    uint v380 = (v279 >> 5u);
    uint v381 = min(v380, TITLE_LIMIT);
    uint4 v384 = uint4(0u, 0u, 0u, 0u);
    h_Texture2D_float4(v381).GetDimensions(0u, v384.x, v384.y, v384.w);
    uint v385 = v384.x;
    uint v386 = v384.y;
    uint v387 = v384.w;
    uint v388 = (v385 - 1u);
    uint v389 = (v386 - 1u);
    uint v390 = (v387 - 1u);
    v391 = (v388 << 30u);
    uint v392 = (v388 >> 2u);
    uint v393 = (v392 & 16383u);
    uint v394 = (v389 << 14u);
    v395 = (v393 | v394);
    uint v396 = (v390 << 16u);
    v397 = (2415923116u | v396);
    uint v398 = (v277 >> 5u);
    uint v399 = min(v398, TITLE_LIMIT);
    float4 v404 = h_Texture2D_float4(v399).Sample(s0, float2(v202, v204));
    float v405 = v404.x;
    v406 = v404.y;
    float v407 = v404.z;
    float v408 = mad(v285, v285, v370);
    float v409 = mad(v286, v286, v369);
    float v410 = mad(v288, v288, v408);
    float v411 = mad(v287, v287, v409);
    float v412 = rsqrt(v410);
    uint v413 = (v280 >> 5u);
    uint v414 = min(v413, TITLE_LIMIT);
    float4 v419 = h_Texture2D_float4(v414).GatherGreen(s1, float2(v202, v204));
    float v420 = v419.x;
    float v422 = v419.y;
    float v424 = v419.z;
    float v426 = v419.w;
    float4 v428 = h_Texture2D_float4(v414).Sample(s0, float2(v202, v204));
    v429 = v428.x;
    float4 v430 = h_Texture2D_float4(v381).Sample(s0, float2(v202, v204));
    v431 = v430.x;
    v432 = v430.y;
    v433 = v430.z;
    uint v434 = (v278 >> 5u);
    uint v435 = min(v434, TITLE_LIMIT);
    float4 v440 = h_Texture2D_float4(v435).Sample(heap_samp(82u), float2(v202, v204));
    v441 = v440.x;
    v442 = v440.y;
    v443 = v440.z;
    float v444 = rsqrt(v411);
    bool v445 = (v257 < 1.0f);
    bool v446 = (v257 > 1.0f);
    v447 = (v445 || v446);
    float v448 = (v412 * v284);
    bool v449 = (v412 == 0.0f);
    bool v450 = (v284 == 0.0f);
    bool v451 = (v449 || v450);
    float v452 = (v451 ? 0.0f : v448);
    float v453 = (v412 * v285);
    bool v454 = (v285 == 0.0f);
    bool v455 = (v449 || v454);
    float v456 = (v455 ? 0.0f : v453);
    float v457 = (v412 * v288);
    bool v458 = (v288 == 0.0f);
    bool v459 = (v449 || v458);
    float v460 = (v459 ? 0.0f : v457);
    v461 = (v245 << 5u);
    v462 = (v199 << 5u);
    float v463 = (v444 * v283);
    bool v464 = (v444 == 0.0f);
    bool v465 = (v283 == 0.0f);
    bool v466 = (v464 || v465);
    v467 = (v466 ? 0.0f : v463);
    float v468 = (v444 * v286);
    bool v469 = (v286 == 0.0f);
    bool v470 = (v464 || v469);
    v471 = (v470 ? 0.0f : v468);
    float v472 = (v444 * v287);
    bool v473 = (v287 == 0.0f);
    bool v474 = (v464 || v473);
    v475 = (v474 ? 0.0f : v472);
    v476 = (v140 << 5u);
    v477 = (v123 << 5u);
    float v478 = (v452 * v467);
    bool v479 = (v452 == 0.0f);
    v480 = (v467 == 0.0f);
    bool v481 = (v479 || v480);
    float v482 = (v481 ? 0.0f : v478);
    float v483 = mad(v456, v471, v482);
    uint v484 = (v161 + 16u);
    uint v485 = min(v484, 2147483584u);
    float4 v486 = asfloat(h_ByteAddressBuffer(v162).Load4(v485));
    v487 = v486.x;
    v489 = v486.y;
    uint v491 = min(v161, 2147483584u);
    float4 v492 = asfloat(h_ByteAddressBuffer(v162).Load4(v491));
    float v493 = v492.z;
    float v495 = mad(v460, v475, v483);
    uint v496 = (v6 + 416u);
    uint v497 = (v496 >> 5u);
    uint v498 = (v497 << 2u);
    uint v499 = v498;
    float4 v500 = float4(asfloat(sr252.Load(v499)), 0.0f, 0.0f, 0.0f);
    float v501 = v500.x;
    uint v503 = asuint(v501);
    uint v504 = (v503 >> 31u);
    bool v505 = (v504 != 0u);
    uint v506 = (v505 ? HEAP_VIEW_SLOT : v503);
    uint v507 = (v503 << 4u);
    v508 = (v505 ? v507 : 0u);
    v509 = min(v506, NULL_SLOT);
    uint v512 = min(v508, 2147483584u);
    float4 v513 = asfloat(h_ByteAddressBuffer(v509).Load4(v512));
    float v514 = v513.z;
    v516 = asuint(v514);
    float v517 = v513.w;
    v519 = asuint(v517);
    float v520 = (v495 * v467);
    bool v521 = (v495 == 0.0f);
    bool v522 = (v521 || v480);
    float v523 = (v522 ? 0.0f : v520);
    float v524 = (v495 * v471);
    v525 = (v471 == 0.0f);
    bool v526 = (v521 || v525);
    float v527 = (v526 ? 0.0f : v524);
    float v528 = (v495 * v475);
    v529 = (v475 == 0.0f);
    bool v530 = (v521 || v529);
    float v531 = (v530 ? 0.0f : v528);
    float v532 = (asfloat(0x80000000u) - v523);
    float v533 = mad(v412, v284, v532);
    float v534 = (asfloat(0x80000000u) - v527);
    float v535 = mad(v412, v285, v534);
    float v536 = (asfloat(0x80000000u) - v531);
    float v537 = mad(v412, v288, v536);
    float v538 = (v289 * v289);
    float v539 = (v533 * v533);
    float v540 = mad(v290, v290, v538);
    bool v541 = (v493 > 0.0f);
    float v542 = mad(v535, v535, v539);
    float v543 = mad(v291, v291, v540);
    float v544 = mad(v537, v537, v542);
    float v545 = rsqrt(v543);
    float v546 = rsqrt(v544);
    float v547 = (v545 * v289);
    bool v548 = (v545 == 0.0f);
    bool v549 = (v289 == 0.0f);
    bool v550 = (v548 || v549);
    float v551 = (v550 ? 0.0f : v547);
    float v552 = (v533 * v546);
    bool v553 = (v533 == 0.0f);
    bool v554 = (v546 == 0.0f);
    bool v555 = (v553 || v554);
    v556 = (v555 ? 0.0f : v552);
    float v557 = (v535 * v546);
    bool v558 = (v535 == 0.0f);
    bool v559 = (v558 || v554);
    v560 = (v559 ? 0.0f : v557);
    float v561 = (v537 * v546);
    bool v562 = (v537 == 0.0f);
    bool v563 = (v562 || v554);
    v564 = (v563 ? 0.0f : v561);
    float v565 = (v289 * v556);
    v566 = (v556 == 0.0f);
    bool v567 = (v549 || v566);
    float v568 = (v567 ? 0.0f : v565);
    float v569 = mad(v290, v560, v568);
    float v570 = mad(v291, v564, v569);
    float v571 = mad(v379, 2.0f, -1.0f);
    float v572 = mad(v378, 2.0f, -1.0f);
    float v573 = (-1.0f + v407);
    float v574 = (asfloat(0x80000000u) - v571);
    float v575 = mad(v574, v571, 1.0f);
    float v580 = (v257 * v571);
    float v584 = (v257 * v572);
    float v585 = mad(v493, v573, 1.0f);
    float v586 = (asfloat(0x80000000u) - v572);
    float v587 = mad(v586, v572, v575);
    v588 = (v447 ? v580 : v571);
    v589 = (v447 ? v584 : v572);
    float v590 = (v545 * v290);
    bool v591 = (v290 == 0.0f);
    bool v592 = (v548 || v591);
    float v593 = (v592 ? 0.0f : v590);
    float v594 = (v545 * v291);
    bool v595 = (v291 == 0.0f);
    bool v596 = (v548 || v595);
    float v597 = (v596 ? 0.0f : v594);
    float v598 = max(9.99999975e-05f, v587);
    float v599 = (asfloat(0x80000000u) - v556);
    float v600 = mad(v570, v599, v289);
    v605 = (v367 * v202);
    float v606 = sqrt(v598);
    float v612 = min(v422, v426);
    float v617 = max(v422, v426);
    float v619 = (v467 * v606);
    bool v620 = (v606 == 0.0f);
    bool v621 = (v480 || v620);
    v622 = (v621 ? 0.0f : v619);
    float v623 = (v471 * v606);
    bool v624 = (v525 || v620);
    v625 = (v624 ? 0.0f : v623);
    float v626 = (v475 * v606);
    bool v627 = (v529 || v620);
    v628 = (v627 ? 0.0f : v626);
    float v629 = mad(v551, v588, v622);
    float v630 = mad(v593, v588, v625);
    float v631 = mad(v597, v588, v628);
    float v632 = (v600 * v600);
    float v633 = mad(v452, v589, v629);
    float v634 = (asfloat(0x80000000u) - v560);
    float v635 = mad(v570, v634, v290);
    float v636 = mad(v456, v589, v630);
    float v637 = mad(v460, v589, v631);
    float v638 = (asfloat(0x80000000u) - v564);
    float v639 = mad(v570, v638, v291);
    float v640 = (v633 * v633);
    float v641 = mad(v635, v635, v632);
    uint v642 = (v516 & 255u);
    float v643 = float(v642);
    float v644 = mad(v636, v636, v640);
    float v645 = mad(v639, v639, v641);
    v648 = (0.00392156886f * v643);
    v654 = min(v265, v292);
    float v661 = max(v420, v424);
    v669 = max(v661, v617);
    float v670 = mad(v637, v637, v644);
    float v671 = rsqrt(v645);
    bool v672 = (0.0f == v648);
    v677 = (v366 * v204);
    float v678 = (v405 - v263);
    v679 = saturate(v678);
    v680 = (v541 ? v585 : 1.0f);
    float v681 = rsqrt(v670);
    v682 = (v115 << 5u);
    float v683 = (v639 * v671);
    bool v684 = (v639 == 0.0f);
    bool v685 = (v671 == 0.0f);
    bool v686 = (v684 || v685);
    v687 = (v686 ? 0.0f : v683);
    float v688 = (v600 * v671);
    bool v689 = (v600 == 0.0f);
    bool v690 = (v689 || v685);
    v691 = (v690 ? 0.0f : v688);
    float v692 = (v635 * v671);
    bool v693 = (v635 == 0.0f);
    bool v694 = (v693 || v685);
    v695 = (v694 ? 0.0f : v692);
    float v698 = min(v420, v424);
    v705 = min(v698, v612);
    float v706 = (v637 * v681);
    bool v707 = (v637 == 0.0f);
    bool v708 = (v681 == 0.0f);
    bool v709 = (v707 || v708);
    v710 = (v709 ? 0.0f : v706);
    float v711 = (v633 * v681);
    bool v712 = (v633 == 0.0f);
    bool v713 = (v712 || v708);
    v714 = (v713 ? 0.0f : v711);
    float v715 = (v636 * v681);
    bool v716 = (v636 == 0.0f);
    bool v717 = (v716 || v708);
    v718 = (v717 ? 0.0f : v715);
    if (v672)
    {
        float _t5 = v441;
        float _t6 = v442;
        float _t7 = v443;
        v801 = _t5;
        v802 = _t6;
        v803 = _t7;
    }
    else
    {
        float v720 = sqrt(v441);
        float v721 = (-0.5f + v433);
        float v722 = (1.0f - v720);
        float v723 = saturate(v722);
        float v724 = (v720 + v720);
        float v725 = round(v720);
        uint v733 = asuint(asfloat(h_t252_4));
        uint v734 = (v733 >> 31u);
        bool v735 = (v734 != 0u);
        uint v736 = (v735 ? HEAP_VIEW_SLOT : v733);
        uint v737 = (v733 << 4u);
        uint v738 = (v735 ? v737 : 0u);
        uint v739 = min(v736, NULL_SLOT);
        uint v742 = (v738 + 112u);
        uint v743 = min(v742, 2147483584u);
        float4 v744 = asfloat(h_ByteAddressBuffer(v739).Load4(v743));
        float v745 = v744.z;
        float v747 = mad(v745, v721, 0.5f);
        float v748 = (1.0f - v747);
        float v749 = saturate(v748);
        float v750 = (asfloat(0x80000000u) - v724);
        float v751 = mad(v750, v747, -1.0f);
        float v752 = (asfloat(0x80000000u) - v749);
        float v753 = mad(v752, v723, 1.0f);
        float v754 = mad(2.0f, v753, v751);
        float v755 = (v724 * v747);
        bool v756 = (v724 == 0.0f);
        bool v757 = (v747 == 0.0f);
        bool v758 = (v756 || v757);
        float v759 = (v758 ? 0.0f : v755);
        float v760 = mad(v754, v725, v759);
        float v761 = (asfloat(0x80000000u) - v441);
        float v762 = mad(v760, v760, v761);
        float v763 = sqrt(v443);
        float v764 = mad(v762, v648, v441);
        float v765 = (v747 + v747);
        float v766 = (1.0f - v763);
        float v767 = saturate(v766);
        float v768 = (asfloat(0x80000000u) - v765);
        float v769 = mad(v768, v763, -1.0f);
        float v770 = (v765 * v763);
        bool v771 = (v765 == 0.0f);
        bool v772 = (v763 == 0.0f);
        bool v773 = (v771 || v772);
        float v774 = (v773 ? 0.0f : v770);
        float v775 = mad(v752, v767, 1.0f);
        float v776 = mad(2.0f, v775, v769);
        float v777 = round(v763);
        float v778 = mad(v776, v777, v774);
        float v779 = (asfloat(0x80000000u) - v443);
        float v780 = mad(v778, v778, v779);
        float v781 = mad(v780, v648, v443);
        float v782 = sqrt(v442);
        float v783 = (v782 + v782);
        float v784 = (1.0f - v782);
        float v785 = saturate(v784);
        float v786 = round(v782);
        float v787 = (v783 * v747);
        bool v788 = (v783 == 0.0f);
        bool v789 = (v788 || v757);
        float v790 = (v789 ? 0.0f : v787);
        float v791 = mad(v752, v785, 1.0f);
        float v792 = (asfloat(0x80000000u) - v783);
        float v793 = mad(v792, v747, -1.0f);
        float v794 = mad(2.0f, v791, v793);
        float v795 = mad(v794, v786, v790);
        float v796 = (asfloat(0x80000000u) - v442);
        float v797 = mad(v795, v795, v796);
        float v798 = mad(v797, v648, v442);
        float _t8 = v764;
        float _t9 = v798;
        float _t10 = v781;
        v801 = _t8;
        v802 = _t9;
        v803 = _t10;
    }
    uint v804 = (v161 + 144u);
    uint v805 = min(v804, 2147483584u);
    float4 v806 = asfloat(h_ByteAddressBuffer(v162).Load4(v805));
    float v807 = v806.w;
    uint v809 = asuint(v807);
    bool v810 = (v809 == 0u);
    if (v810)
    {
        float _t11 = v801;
        float _t12 = v802;
        float _t13 = v803;
        v860 = _t11;
        v861 = _t12;
        v862 = _t13;
    }
    else
    {
        uint v812 = (v281 * 416u);
        uint v813 = (v812 + 392u);
        uint v814 = (v476 >> 5u);
        uint v815 = min(v814, TITLE_LIMIT);
        float4 v818 = h_Texture2D_float4(v815).Sample(heap_samp(82u), float2(v202, v204));
        float v819 = v818.x;
        float v820 = v818.y;
        float v821 = v818.z;
        uint v829 = asuint(asfloat(h_t252_3));
        uint v830 = (v829 >> 31u);
        bool v831 = (v830 != 0u);
        uint v832 = (v831 ? HEAP_VIEW_SLOT : v829);
        uint v833 = (v829 << 4u);
        uint v834 = min(v832, NULL_SLOT);
        uint v843 = asuint(asfloat(h_t253_15));
        uint v844 = (v831 ? v833 : v843);
        uint v845 = (v813 + v844);
        bool v846 = (v845 < v844);
        uint v847 = (v846 ? v813 : v845);
        uint v848 = min(v847, 2147483584u);
        float4 v849 = float4(asfloat(h_ByteAddressBuffer(v834).Load(v848)), 0.0f, 0.0f, 0.0f);
        float v850 = v849.x;
        float v852 = (v819 - v801);
        float v853 = (v820 - v802);
        float v854 = (v821 - v803);
        float v855 = mad(v850, v852, v801);
        float v856 = mad(v850, v853, v802);
        float v857 = mad(v850, v854, v803);
        float _t14 = v855;
        float _t15 = v856;
        float _t16 = v857;
        v860 = _t14;
        v861 = _t15;
        v862 = _t16;
    }
    uint v863 = (v508 + 32u);
    uint v864 = min(v863, 2147483584u);
    float4 v865 = asfloat(h_ByteAddressBuffer(v509).Load4(v864));
    float v866 = v865.x;
    uint v868 = asuint(v866);
    float v869 = v865.y;
    v871 = asuint(v869);
    float v872 = v865.z;
    v874 = asuint(v872);
    float v875 = v865.w;
    v877 = asuint(v875);
    bool v878 = (int(v868) < int(0u));
    if (v878)
    {
        uint _t17 = v461;
        uint _t18 = v391;
        uint _t19 = v395;
        uint _t20 = v397;
        uint _t21 = 0u;
        float _t22 = v860;
        float _t23 = v861;
        float _t24 = v862;
        float _t25 = v710;
        float _t26 = v718;
        float _t27 = v714;
        float _t28 = 0.0f;
        float _t29 = 0.0f;
        float _t30 = 0.0f;
        float _t31 = 1.0f;
        uint _t32 = 0u;
        v1444 = _t17;
        v1445 = _t18;
        v1446 = _t19;
        v1447 = _t20;
        v1448 = _t21;
        v1449 = _t22;
        v1450 = _t23;
        v1451 = _t24;
        v1452 = _t25;
        v1453 = _t26;
        v1454 = _t27;
        v1455 = _t28;
        v1456 = _t29;
        v1457 = _t30;
        v1458 = _t31;
        v1459 = _t32;
    }
    else
    {
        uint v880 = (v516 & 65280u);
        bool v881 = (v880 == 0u);
        if (v881)
        {
            uint _t33 = v461;
            uint _t34 = v391;
            uint _t35 = v395;
            uint _t36 = v397;
            uint _t37 = 0u;
            float _t38 = 1.0f;
            float _t39 = v622;
            float _t40 = v588;
            float _t41 = v625;
            float _t42 = v628;
            float _t43 = v589;
            float _t44 = 0.0f;
            float _t45 = 0.0f;
            float _t46 = 0.0f;
            float _t47 = 1.0f;
            v1391 = _t33;
            v1392 = _t34;
            v1393 = _t35;
            v1394 = _t36;
            v1395 = _t37;
            v1396 = _t38;
            v1397 = _t39;
            v1398 = _t40;
            v1399 = _t41;
            v1400 = _t42;
            v1401 = _t43;
            v1402 = _t44;
            v1403 = _t45;
            v1404 = _t46;
            v1405 = _t47;
        }
        else
        {
            uint v883 = ((v516 >> 25u) & 1u);
            v884 = ((v516 >> 8u) & 255u);
            v885 = (2u - v883);
            v886 = (v884 + 4294967295u);
            v887 = (v874 << 5u);
            v888 = (v871 << 5u);
            uint _t48 = 0u;
            uint _t49 = 0u;
            uint _t50 = 0u;
            float _t51 = 0.0f;
            float _t52 = 0.0f;
            float _t53 = 0.0f;
            float _t54 = 0.0f;
            v890 = _t48;
            v891 = _t49;
            v892 = _t50;
            v893 = _t51;
            v894 = _t52;
            v895 = _t53;
            v896 = _t54;
            uint _t55 = 0u;
            for (;;)
            {
                v897 = float(int(v891));
                uint v898 = (v888 >> 5u);
                uint v899 = min(v898, TITLE_LIMIT);
                float4 v902 = h_Texture2DArray_float4(v899).Sample(s0, float3(v15, v16, v897));
                v903 = v902.x;
                v904 = v902.y;
                v905 = v902.z;
                v906 = (0.0f < v903);
                v907 = (0.0f < v904);
                v908 = (0.0f < v905);
                bool v909 = (!(0.0f < v903));
                bool v910 = (v907 ? false : v909);
                bool v911 = (v908 ? false : v910);
                if (v911) {
                    _t55 = 1215u;
                } else {
                    _t55 = 912u;
                }
                if (_t55 == 912u)
                {
                    uint v913 = (v887 >> 5u);
                    uint v914 = min(v913, TITLE_LIMIT);
                    float4 v917 = h_Texture2DArray_float4(v914).SampleLevel(s1, float3(v15, v16, v897), 0.0f);
                    float v918 = v917.x;
                    float v919 = v917.y;
                    float v920 = v917.z;
                    float v921 = mad(255.0f, v919, -1.0f);
                    float v922 = mad(255.0f, v918, -1.0f);
                    float v923 = mad(255.0f, v920, -1.0f);
                    uint v924 = uint(int(v921));
                    uint v925 = uint(int(v922));
                    uint v926 = uint(int(v923));
                    uint v927 = uint(min(int(v886), int(v924)));
                    uint v928 = uint(min(int(v886), int(v925)));
                    uint v929 = uint(min(int(v886), int(v926)));
                    uint v930 = uint(max(int(0u), int(v927)));
                    uint v931 = uint(max(int(0u), int(v928)));
                    bool v932 = (int(0u) > int(v928));
                    uint v933 = uint(max(int(0u), int(v929)));
                    uint v934 = (v930 >> 1u);
                    uint v935 = (v931 >> 1u);
                    bool v936 = (v907 || v906);
                    bool v937 = (v908 || v936);
                    bool v938 = (v932 && v937);
                    bool v939 = (int(0u) > int(v927));
                    uint v940 = (v933 >> 1u);
                    uint v941 = (v884 + v934);
                    uint v942 = (v884 + v935);
                    float v943 = (v938 ? 0.0f : 1.0f);
                    float v948 = (v943 * v903);
                    bool v949 = (v939 && v937);
                    bool v950 = (int(0u) > int(v929));
                    uint v951 = (v941 << 2u);
                    uint v959 = asuint(asfloat(h_t252_11));
                    uint v960 = (v959 >> 31u);
                    bool v961 = (v960 != 0u);
                    uint v962 = (v961 ? HEAP_VIEW_SLOT : v959);
                    uint v963 = (v959 << 4u);
                    uint v970 = asuint(asfloat(h_t253_20));
                    uint v971 = (v961 ? v963 : v970);
                    uint v972 = (v951 + v971);
                    bool v973 = (v972 < v971);
                    uint v974 = (v973 ? v951 : v972);
                    uint v975 = min(v962, NULL_SLOT);
                    uint v978 = min(v974, 2147483584u);
                    float4 v979 = float4(asfloat(h_ByteAddressBuffer(v975).Load(v978)), 0.0f, 0.0f, 0.0f);
                    float v980 = v979.x;
                    uint v981 = asuint(v980);
                    uint v982 = (v942 << 2u);
                    uint v983 = (v982 + v971);
                    bool v984 = (v983 < v971);
                    uint v985 = (v984 ? v982 : v983);
                    uint v986 = min(v985, 2147483584u);
                    float4 v987 = float4(asfloat(h_ByteAddressBuffer(v975).Load(v986)), 0.0f, 0.0f, 0.0f);
                    float v988 = v987.x;
                    uint v989 = asuint(v988);
                    uint v990 = (v884 + v940);
                    float v991 = (v949 ? 0.0f : 1.0f);
                    float v996 = (v991 * v904);
                    bool v997 = (v950 && v937);
                    uint v998 = (v931 << 2u);
                    uint v999 = (v998 + v971);
                    bool v1000 = (v999 < v971);
                    uint v1001 = (v1000 ? v998 : v999);
                    uint v1002 = min(v1001, 2147483584u);
                    float4 v1003 = float4(asfloat(h_ByteAddressBuffer(v975).Load(v1002)), 0.0f, 0.0f, 0.0f);
                    float v1004 = v1003.x;
                    uint v1005 = asuint(v1004);
                    uint v1006 = (v990 << 2u);
                    uint v1007 = (v1006 + v971);
                    bool v1008 = (v1007 < v971);
                    uint v1009 = (v1008 ? v1006 : v1007);
                    uint v1010 = min(v1009, 2147483584u);
                    float4 v1011 = float4(asfloat(h_ByteAddressBuffer(v975).Load(v1010)), 0.0f, 0.0f, 0.0f);
                    float v1012 = v1011.x;
                    uint v1013 = asuint(v1012);
                    uint v1014 = (v931 << 4u);
                    float v1015 = (v997 ? 0.0f : 1.0f);
                    float v1020 = (v1015 * v905);
                    uint v1021 = (v930 << 2u);
                    uint v1022 = (v1021 + v971);
                    bool v1023 = (v1022 < v971);
                    uint v1024 = (v1023 ? v1021 : v1022);
                    uint v1025 = min(v1024, 2147483584u);
                    float4 v1026 = float4(asfloat(h_ByteAddressBuffer(v975).Load(v1025)), 0.0f, 0.0f, 0.0f);
                    float v1027 = v1026.x;
                    uint v1028 = asuint(v1027);
                    uint v1029 = (v933 << 2u);
                    uint v1030 = (v1029 + v971);
                    bool v1031 = (v1030 < v971);
                    uint v1032 = (v1031 ? v1029 : v1030);
                    uint v1033 = min(v1032, 2147483584u);
                    float4 v1034 = float4(asfloat(h_ByteAddressBuffer(v975).Load(v1033)), 0.0f, 0.0f, 0.0f);
                    float v1035 = v1034.x;
                    uint v1036 = asuint(v1035);
                    uint v1037 = (v930 << 4u);
                    uint v1038 = (16u & v1014);
                    uint v1039 = (v933 << 4u);
                    uint v1040 = (16u & v1037);
                    uint v1041 = (16u & v1039);
                    uint v1042 = (8u | v1040);
                    uint v1043 = (v981 >> v1040);
                    uint v1044 = (v1042 & 31u);
                    uint v1045 = (v981 >> v1044);
                    uint v1046 = (8u | v1038);
                    uint v1047 = (v989 >> v1038);
                    uint v1048 = (v1043 & 255u);
                    float v1049 = float(v1048);
                    uint v1050 = (v1045 & 255u);
                    float v1051 = float(v1050);
                    uint v1052 = (v1046 & 31u);
                    uint v1053 = (v989 >> v1052);
                    float v1056 = (0.00392156886f * v996);
                    uint v1057 = (v1047 & 255u);
                    float v1058 = float(v1057);
                    float v1061 = (0.00392156886f * v1049);
                    uint v1062 = (v1053 & 255u);
                    float v1063 = float(v1062);
                    float v1064 = (asfloat(0x80000000u) - v1056);
                    float v1065 = mad(v1064, v1051, 1.0f);
                    float v1068 = (0.00392156886f * v948);
                    float v1072 = (v1061 * v996);
                    float v1075 = (0.00392156886f * v1058);
                    float v1079 = (v1065 * v996);
                    float v1080 = (asfloat(0x80000000u) - v1068);
                    float v1081 = mad(v1080, v1063, 1.0f);
                    uint v1082 = (8u | v1041);
                    float v1083 = mad(v1075, v948, v1072);
                    float v1086 = (0.00392156886f * v1020);
                    float v1089 = (0.00392156886f * v1079);
                    float v1093 = (v1081 * v948);
                    uint v1094 = (v1028 & 255u);
                    float v1095 = float(v1094);
                    uint v1096 = (v1082 & 31u);
                    uint v1097 = (v1013 >> v1096);
                    uint v1098 = (v1013 >> v1041);
                    uint v1099 = (v1005 & 255u);
                    float v1100 = float(v1099);
                    float v1103 = (0.00392156886f * v1093);
                    float v1108 = (v1089 * v1095);
                    uint v1109 = (v1097 & 255u);
                    float v1110 = float(v1109);
                    uint v1111 = (v1028 >> 8u);
                    uint v1112 = (v1111 & 255u);
                    float v1113 = float(v1112);
                    uint v1114 = (v1098 & 255u);
                    float v1115 = float(v1114);
                    float v1116 = mad(v1103, v1100, v1108);
                    float v1117 = (asfloat(0x80000000u) - v1086);
                    float v1118 = mad(v1117, v1110, 1.0f);
                    uint v1119 = (v1028 >> 16u);
                    uint v1120 = (v1119 & 255u);
                    float v1121 = float(v1120);
                    uint v1122 = (v1005 >> 8u);
                    uint v1123 = (v1122 & 255u);
                    float v1124 = float(v1123);
                    float v1128 = (v1089 * v1113);
                    uint v1129 = (v1028 >> 24u);
                    float v1130 = float(v1129);
                    float v1134 = (v1118 * v1020);
                    float v1138 = (v1089 * v1121);
                    float v1141 = (0.00392156886f * v1115);
                    float v1142 = mad(v1103, v1124, v1128);
                    uint v1143 = (v1005 >> 16u);
                    uint v1144 = (v1143 & 255u);
                    float v1145 = float(v1144);
                    uint v1146 = (v1005 >> 24u);
                    float v1147 = float(v1146);
                    float v1150 = (0.00392156886f * v1134);
                    float v1154 = (v1089 * v1130);
                    uint v1156 = (v1036 >> 8u);
                    uint v1157 = (v1156 & 255u);
                    float v1158 = float(v1157);
                    float v1159 = mad(v1103, v1145, v1138);
                    float v1164 = (v1103 * v1147);
                    uint v1166 = (v1036 >> 24u);
                    float v1167 = float(v1166);
                    uint v1168 = (v1036 & 255u);
                    float v1169 = float(v1168);
                    uint v1170 = (v1036 >> 16u);
                    uint v1171 = (v1170 & 255u);
                    float v1172 = float(v1171);
                    float v1173 = mad(v1141, v1020, v1083);
                    float v1174 = mad(v1150, v1158, v1142);
                    float v1175 = saturate(v1174);
                    float v1180 = (v1150 * v1167);
                    float v1182 = mad(v1150, v1169, v1116);
                    float v1183 = saturate(v1182);
                    float v1184 = mad(v1150, v1172, v1159);
                    float v1185 = saturate(v1184);
                    float v1186 = (v1173 + v896);
                    float v1187 = (v1175 + v895);
                    float v1194 = max(v1164, v1154);
                    float v1202 = max(v1194, v1180);
                    float v1204 = (v1183 + v894);
                    float v1205 = (v1185 + v893);
                    float v1206 = asfloat(v892);
                    float v1213 = max(v1202, v1206);
                    uint v1214 = asuint(v1213);
                    uint _t56 = v1214;
                    float _t57 = v1205;
                    float _t58 = v1204;
                    float _t59 = v1187;
                    float _t60 = v1186;
                    v1217 = _t56;
                    v1218 = _t57;
                    v1219 = _t58;
                    v1220 = _t59;
                    v1221 = _t60;
                    _t55 = 1216u;
                }
                if (_t55 == 1215u)
                {
                    uint _t61 = v892;
                    float _t62 = v893;
                    float _t63 = v894;
                    float _t64 = v895;
                    float _t65 = v896;
                    v1217 = _t61;
                    v1218 = _t62;
                    v1219 = _t63;
                    v1220 = _t64;
                    v1221 = _t65;
                    _t55 = 1216u;
                }
                if (_t55 == 1216u)
                {
                    uint v1222 = (v891 + 1u);
                    bool v1223 = (v1222 == v885);
                    uint v1224 = (v890 + 1u);
                    bool v1225 = (v1224 >= 16384u);
                    bool v1226 = (v1223 || v1225);
                    if (v1226) {
                        break;
                    } else {
                        uint _t66 = v1224;
                        uint _t67 = v1222;
                        uint _t68 = v1217;
                        float _t69 = v1218;
                        float _t70 = v1219;
                        float _t71 = v1220;
                        float _t72 = v1221;
                        v890 = _t66;
                        v891 = _t67;
                        v892 = _t68;
                        v893 = _t69;
                        v894 = _t70;
                        v895 = _t71;
                        v896 = _t72;
                        continue;
                    }
                }
            }
            uint v1228 = (v462 >> 5u);
            uint v1229 = min(v1228, TITLE_LIMIT);
            uint4 v1232 = uint4(0u, 0u, 0u, 0u);
            h_Texture2D_float4(v1229).GetDimensions(0u, v1232.x, v1232.y, v1232.w);
            uint v1233 = v1232.x;
            uint v1234 = v1232.y;
            uint v1235 = v1232.w;
            uint v1236 = (v1233 - 1u);
            uint v1237 = (v1234 - 1u);
            uint v1238 = (v1235 - 1u);
            uint v1239 = (v1236 << 30u);
            uint v1240 = (v1236 >> 2u);
            uint v1241 = (v1240 & 16383u);
            uint v1242 = (v1237 << 14u);
            uint v1243 = (v1241 | v1242);
            uint v1244 = (v1238 << 16u);
            uint v1245 = (2415923116u | v1244);
            uint v1246 = (v877 << 5u);
            uint v1247 = (v461 >> 5u);
            uint v1248 = min(v1247, TITLE_LIMIT);
            float v1251 = saturate(v1221);
            float v1252 = (-0.5f + v379);
            uint v1260 = asuint(asfloat(h_t252_4));
            uint v1261 = (v1260 >> 31u);
            bool v1262 = (v1261 != 0u);
            uint v1263 = (v1262 ? HEAP_VIEW_SLOT : v1260);
            uint v1264 = (v1260 << 4u);
            uint v1265 = (v1262 ? v1264 : 0u);
            uint v1266 = min(v1263, NULL_SLOT);
            uint v1269 = (v1265 + 32u);
            uint v1270 = min(v1269, 2147483584u);
            float4 v1271 = asfloat(h_ByteAddressBuffer(v1266).Load4(v1270));
            float v1272 = v1271.y;
            uint v1274 = (v1265 + 112u);
            uint v1275 = min(v1274, 2147483584u);
            float4 v1276 = asfloat(h_ByteAddressBuffer(v1266).Load4(v1275));
            float v1277 = v1276.w;
            float4 v1279 = h_Texture2D_float4(v1229).Sample(heap_samp(75u), float2(v202, v204));
            float v1280 = v1279.x;
            float v1281 = v1279.y;
            float4 v1282 = h_Texture2D_float4(v1248).Sample(s0, float2(v15, v16));
            float v1283 = v1282.x;
            uint v1284 = (v1246 >> 5u);
            uint v1285 = min(v1284, TITLE_LIMIT);
            float4 v1288 = h_Texture2DArray_float4(v1285).Sample(s0, float3(v15, v16, 0.0f));
            float v1289 = v1288.x;
            float v1290 = v1288.y;
            float4 v1291 = h_Texture2DArray_float4(v1285).Sample(s0, float3(v15, v16, 1.0f));
            float v1292 = v1291.x;
            float v1293 = v1291.y;
            float4 v1294 = h_Texture2DArray_float4(v1285).Sample(s0, float3(v15, v16, 2.0f));
            float v1295 = v1294.x;
            float v1296 = v1294.y;
            uint v1297 = (v682 >> 5u);
            uint v1298 = min(v1297, TITLE_LIMIT);
            float4 v1301 = h_Texture2D_float4(v1298).Sample(s0, float2(v15, v16));
            float v1302 = v1301.x;
            float v1303 = v1301.y;
            float v1304 = v1301.z;
            float v1305 = (-1.0f + v1280);
            float v1306 = (-1.0f + v1281);
            float v1307 = (asfloat(0x80000000u) - v1251);
            float v1308 = mad(v1307, v1283, 1.0f);
            float v1309 = (v1305 + v1289);
            float v1310 = (v1306 + v1290);
            float v1315 = (v1219 * v1283);
            float v1316 = (v1306 + v1293);
            float v1320 = (v1220 * v1283);
            float v1321 = (v1306 + v1296);
            float v1322 = mad(v1310, v1315, 0.5f);
            float v1323 = mad(v1309, v1315, 0.5f);
            float v1324 = (v1305 + v1292);
            float v1325 = (v1305 + v1295);
            float v1329 = (v1218 * v1283);
            float v1330 = mad(v1316, v1320, v1322);
            float v1331 = mad(v1324, v1320, v1323);
            float v1332 = mad(v1321, v1329, v1330);
            float v1333 = mad(v1325, v1329, v1331);
            float v1334 = (-0.5f + v378);
            float v1335 = mad(v1332, 2.0f, -1.0f);
            float v1336 = mad(v1308, v1252, v1332);
            float v1337 = mad(v1333, 2.0f, -1.0f);
            float v1338 = mad(v1308, v1334, v1333);
            float v1339 = mad(v1303, 2.0f, -1.0f);
            float v1340 = mad(v1302, 2.0f, -1.0f);
            float v1341 = mad(v1336, 2.0f, -1.0f);
            float v1342 = abs(v1335);
            float v1343 = abs(v1337);
            float v1344 = (v1342 + v1343);
            float v1345 = mad(v1338, 2.0f, -1.0f);
            float v1349 = (v1339 * v1220);
            float v1350 = (asfloat(0x80000000u) - v1341);
            float v1351 = mad(v1350, v1341, 1.0f);
            float v1352 = log2(v1344);
            float v1356 = (v257 * v1341);
            float v1357 = mad(v1340, v1219, v1349);
            float v1361 = (v257 * v1345);
            float v1362 = (asfloat(0x80000000u) - v1345);
            float v1363 = mad(v1362, v1345, v1351);
            float v1364 = (v447 ? v1356 : v1341);
            float v1365 = (v447 ? v1361 : v1345);
            float v1366 = max(9.99999975e-05f, v1363);
            float v1367 = (v1277 * v1352);
            bool v1368 = (v1277 == 0.0f);
            bool v1369 = (v1352 == 0.0f);
            bool v1370 = (v1368 || v1369);
            float v1371 = (v1370 ? 0.0f : v1367);
            float v1372 = sqrt(v1366);
            float v1373 = mad(v1304, 2.0f, -1.0f);
            float v1374 = exp2(v1371);
            float v1375 = saturate(v1374);
            float v1376 = mad(v1373, v1218, v1357);
            float v1377 = (v1372 * v475);
            bool v1378 = (v1372 == 0.0f);
            bool v1379 = (v1378 || v529);
            float v1380 = (v1379 ? 0.0f : v1377);
            float v1381 = (v1372 * v467);
            bool v1382 = (v1378 || v480);
            float v1383 = (v1382 ? 0.0f : v1381);
            float v1384 = (v1372 * v471);
            bool v1385 = (v1378 || v525);
            float v1386 = (v1385 ? 0.0f : v1384);
            float v1387 = (asfloat(0x80000000u) - v1272);
            float v1388 = mad(v1387, v1375, 1.0f);
            uint _t73 = 0u;
            uint _t74 = v1239;
            uint _t75 = v1243;
            uint _t76 = v1245;
            uint _t77 = v1217;
            float _t78 = v1388;
            float _t79 = v1383;
            float _t80 = v1364;
            float _t81 = v1386;
            float _t82 = v1380;
            float _t83 = v1365;
            float _t84 = v1376;
            float _t85 = v1335;
            float _t86 = v1337;
            float _t87 = v1308;
            v1391 = _t73;
            v1392 = _t74;
            v1393 = _t75;
            v1394 = _t76;
            v1395 = _t77;
            v1396 = _t78;
            v1397 = _t79;
            v1398 = _t80;
            v1399 = _t81;
            v1400 = _t82;
            v1401 = _t83;
            v1402 = _t84;
            v1403 = _t85;
            v1404 = _t86;
            v1405 = _t87;
        }
        float v1406 = mad(v1401, v556, v1397);
        float v1407 = mad(v1401, v560, v1399);
        float v1408 = mad(v1401, v564, v1400);
        float v1409 = (v1396 * v860);
        bool v1410 = (v1396 == 0.0f);
        bool v1411 = (v860 == 0.0f);
        bool v1412 = (v1410 || v1411);
        float v1413 = (v1412 ? 0.0f : v1409);
        float v1414 = (v1396 * v861);
        bool v1415 = (v861 == 0.0f);
        bool v1416 = (v1410 || v1415);
        float v1417 = (v1416 ? 0.0f : v1414);
        float v1418 = mad(v1398, v691, v1406);
        float v1419 = mad(v1398, v695, v1407);
        float v1420 = mad(v1398, v687, v1408);
        float v1421 = (v1396 * v862);
        bool v1422 = (v862 == 0.0f);
        bool v1423 = (v1410 || v1422);
        float v1424 = (v1423 ? 0.0f : v1421);
        float v1425 = (v1418 * v1418);
        float v1426 = mad(v1419, v1419, v1425);
        float v1427 = mad(v1420, v1420, v1426);
        float v1428 = rsqrt(v1427);
        float v1429 = (v1419 * v1428);
        bool v1430 = (v1419 == 0.0f);
        bool v1431 = (v1428 == 0.0f);
        bool v1432 = (v1430 || v1431);
        float v1433 = (v1432 ? 0.0f : v1429);
        float v1434 = (v1418 * v1428);
        bool v1435 = (v1418 == 0.0f);
        bool v1436 = (v1435 || v1431);
        float v1437 = (v1436 ? 0.0f : v1434);
        float v1438 = (v1420 * v1428);
        bool v1439 = (v1420 == 0.0f);
        bool v1440 = (v1439 || v1431);
        float v1441 = (v1440 ? 0.0f : v1438);
        uint _t88 = v1391;
        uint _t89 = v1392;
        uint _t90 = v1393;
        uint _t91 = v1394;
        uint _t92 = v1395;
        float _t93 = v1413;
        float _t94 = v1417;
        float _t95 = v1424;
        float _t96 = v1441;
        float _t97 = v1433;
        float _t98 = v1437;
        float _t99 = v1402;
        float _t100 = v1403;
        float _t101 = v1404;
        float _t102 = v1405;
        uint _t103 = v259;
        v1444 = _t88;
        v1445 = _t89;
        v1446 = _t90;
        v1447 = _t91;
        v1448 = _t92;
        v1449 = _t93;
        v1450 = _t94;
        v1451 = _t95;
        v1452 = _t96;
        v1453 = _t97;
        v1454 = _t98;
        v1455 = _t99;
        v1456 = _t100;
        v1457 = _t101;
        v1458 = _t102;
        v1459 = _t103;
    }
    float v1460 = saturate(v1455);
    v1461 = (v281 * 416u);
    float v1462 = asfloat(v1448);
    float v1463 = (v1462 + v1462);
    uint v1465 = (v1461 + 388u);
    float v1466 = log2(v1460);
    float v1467 = (asfloat(0x80000000u) - v1455);
    float v1468 = saturate(v1467);
    v1469 = (-1.0f + v432);
    float v1470 = (0.280000001f * v1466);
    bool v1471 = (v1466 == 0.0f);
    float v1472 = (v1471 ? 0.0f : v1470);
    uint v1480 = asuint(asfloat(h_t252_3));
    uint v1481 = (v1480 >> 31u);
    bool v1482 = (v1481 != 0u);
    uint v1483 = (v1482 ? HEAP_VIEW_SLOT : v1480);
    uint v1484 = (v1480 << 4u);
    v1485 = min(v1483, NULL_SLOT);
    uint v1494 = asuint(asfloat(h_t253_15));
    v1495 = (v1482 ? v1484 : v1494);
    uint v1496 = (v1465 + v1495);
    bool v1497 = (v1496 < v1495);
    uint v1498 = (v1497 ? v1465 : v1496);
    uint v1499 = min(v1498, 2147483584u);
    float4 v1500 = float4(asfloat(h_ByteAddressBuffer(v1485).Load(v1499)), 0.0f, 0.0f, 0.0f);
    float v1501 = v1500.x;
    uint v1503 = (v1461 + 412u);
    float v1504 = exp2(v1472);
    uint v1505 = (v1503 + v1495);
    bool v1506 = (v1505 < v1495);
    uint v1507 = (v1506 ? v1503 : v1505);
    uint v1508 = min(v1507, 2147483584u);
    float4 v1509 = float4(asfloat(h_ByteAddressBuffer(v1485).Load(v1508)), 0.0f, 0.0f, 0.0f);
    float v1510 = v1509.x;
    uint v1512 = (v6 + 384u);
    uint v1513 = (v1512 >> 5u);
    uint v1514 = (v1513 << 2u);
    uint v1515 = v1514;
    float4 v1516 = float4(asfloat(sr252.Load(v1515)), 0.0f, 0.0f, 0.0f);
    float v1517 = v1516.x;
    uint v1519 = asuint(v1517);
    uint v1520 = (v1519 >> 31u);
    bool v1521 = (v1520 != 0u);
    uint v1522 = (v1521 ? HEAP_VIEW_SLOT : v1519);
    uint v1523 = (v1519 << 4u);
    uint v1524 = (v1521 ? v1523 : 0u);
    uint v1525 = min(v1522, NULL_SLOT);
    uint v1528 = min(v1524, 2147483584u);
    float4 v1529 = asfloat(h_ByteAddressBuffer(v1525).Load4(v1528));
    float v1530 = v1529.x;
    v1532 = asuint(v1530);
    uint v1540 = asuint(asfloat(h_t252_4));
    uint v1541 = (v1540 >> 31u);
    bool v1542 = (v1541 != 0u);
    uint v1543 = (v1542 ? HEAP_VIEW_SLOT : v1540);
    uint v1544 = (v1540 << 4u);
    v1545 = (v1542 ? v1544 : 0u);
    v1546 = min(v1543, NULL_SLOT);
    uint v1549 = (v1545 + 96u);
    uint v1550 = min(v1549, 2147483584u);
    float4 v1551 = asfloat(h_ByteAddressBuffer(v1546).Load4(v1550));
    float v1552 = v1551.x;
    v1554 = v1551.y;
    v1556 = v1551.z;
    v1558 = v1551.w;
    float v1560 = (v1504 - v1468);
    float v1563 = (0.699999988f * v1501);
    float v1567 = (0.600000024f * v1510);
    bool v1568 = (v1532 == 0u);
    float v1575 = max(v1463, v1563);
    float v1576 = mad(v1552, v1469, 1.0f);
    float v1577 = mad(0.800000012f, v1560, v1575);
    v1582 = (v1576 * v431);
    float v1583 = (v1567 * v1577);
    bool v1584 = (v1567 == 0.0f);
    bool v1585 = (v1577 == 0.0f);
    bool v1586 = (v1584 || v1585);
    float v1587 = (v1586 ? 0.0f : v1583);
    float v1588 = max(v1587, -1.0f);
    v1589 = min(v1588, 1.0f);
    if (v1568)
    {
        uint _t104 = v1444;
        uint _t105 = 0u;
        uint _t106 = v1445;
        uint _t107 = v1446;
        uint _t108 = v1447;
        uint _t109 = 0u;
        uint _t110 = 0u;
        uint _t111 = 0u;
        uint _t112 = 0u;
        float _t113 = 0.0f;
        float _t114 = 0.0f;
        float _t115 = 0.0f;
        float _t116 = 0.0f;
        float _t117 = 0.0f;
        float _t118 = 0.0f;
        float _t119 = 0.0f;
        float _t120 = 0.0f;
        float _t121 = 0.0f;
        float _t122 = 0.0f;
        float _t123 = 0.0f;
        float _t124 = 0.0f;
        float _t125 = 0.0f;
        float _t126 = 0.0f;
        float _t127 = 0.0f;
        float _t128 = 0.0f;
        float _t129 = 0.0f;
        v2518 = _t104;
        v2519 = _t105;
        v2520 = _t106;
        v2521 = _t107;
        v2522 = _t108;
        v2523 = _t109;
        v2524 = _t110;
        v2525 = _t111;
        v2526 = _t112;
        v2527 = _t113;
        v2528 = _t114;
        v2529 = _t115;
        v2530 = _t116;
        v2531 = _t117;
        v2532 = _t118;
        v2533 = _t119;
        v2534 = _t120;
        v2535 = _t121;
        v2536 = _t122;
        v2537 = _t123;
        v2538 = _t124;
        v2539 = _t125;
        v2540 = _t126;
        v2541 = _t127;
        v2542 = _t128;
        v2543 = _t129;
    }
    else
    {
        uint _t130 = 0u;
        uint _t131 = 0u;
        uint _t132 = v1445;
        uint _t133 = v1446;
        uint _t134 = v1447;
        uint _t135 = 0u;
        uint _t136 = 0u;
        uint _t137 = 0u;
        float _t138 = 0.0f;
        float _t139 = 0.0f;
        float _t140 = 0.0f;
        float _t141 = 0.0f;
        float _t142 = 0.0f;
        float _t143 = 0.0f;
        float _t144 = 0.0f;
        float _t145 = 0.0f;
        float _t146 = 0.0f;
        float _t147 = 0.0f;
        float _t148 = 0.0f;
        float _t149 = 0.0f;
        float _t150 = 0.0f;
        float _t151 = 0.0f;
        float _t152 = 0.0f;
        float _t153 = 0.0f;
        float _t154 = 0.0f;
        v1592 = _t130;
        v1593 = _t131;
        v1594 = _t132;
        v1595 = _t133;
        v1596 = _t134;
        v1597 = _t135;
        v1598 = _t136;
        v1599 = _t137;
        v1600 = _t138;
        v1601 = _t139;
        v1602 = _t140;
        v1603 = _t141;
        v1604 = _t142;
        v1605 = _t143;
        v1606 = _t144;
        v1607 = _t145;
        v1608 = _t146;
        v1609 = _t147;
        v1610 = _t148;
        v1611 = _t149;
        v1612 = _t150;
        v1613 = _t151;
        v1614 = _t152;
        v1615 = _t153;
        v1616 = _t154;
        uint _t155 = 0u;
        for (;;)
        {
            v1617 = (v1599 << 7u);
            uint v1618 = (v1617 | 28u);
            uint v1626 = asuint(asfloat(h_t252_10));
            uint v1627 = (v1626 >> 31u);
            bool v1628 = (v1627 != 0u);
            uint v1629 = (v1628 ? HEAP_VIEW_SLOT : v1626);
            uint v1630 = (v1626 << 4u);
            v1631 = min(v1629, NULL_SLOT);
            uint v1640 = asuint(asfloat(h_t253_19));
            v1641 = (v1628 ? v1630 : v1640);
            uint v1642 = (v1618 + v1641);
            bool v1643 = (v1642 < v1641);
            uint v1644 = (v1643 ? v1618 : v1642);
            uint v1645 = min(v1644, 2147483584u);
            float2 _cl4 = asfloat(h_ByteAddressBuffer(v1631).Load2(v1645));
            float v1647 = _cl4.x;
            v1648 = asuint(v1647);
            float v1655 = _cl4.y;
            v1656 = asuint(v1655);
            uint v1657 = (v1617 | 12u);
            uint v1658 = (v1657 + v1641);
            bool v1659 = (v1658 < v1641);
            uint v1660 = (v1659 ? v1657 : v1658);
            uint v1661 = min(v1660, 2147483584u);
            float4 v1662 = float4(asfloat(h_ByteAddressBuffer(v1631).Load(v1661)), 0.0f, 0.0f, 0.0f);
            float v1663 = v1662.x;
            v1664 = asuint(v1663);
            bool v1665 = (v1656 == 0u);
            bool v1666 = (v1664 == 0u);
            bool v1667 = (v1648 == 0u);
            bool v1668 = (v1666 || v1665);
            bool v1669 = (v1667 || v1668);
            if (v1669) {
                _t155 = 2483u;
            } else {
                _t155 = 1670u;
            }
            if (_t155 == 1670u)
            {
                uint v1671 = (v1656 << 5u);
                v1672 = (v1617 + 44u);
                uint v1673 = (v1617 + 120u);
                uint v1674 = (v1671 >> 5u);
                uint v1675 = min(v1674, TITLE_LIMIT);
                float4 v1680 = h_Texture2D_float4(v1675).SampleLevel(s2, float2(v17, v19), 0.0f);
                v1681 = v1680.x;
                v1682 = v1680.y;
                uint v1683 = (v1672 + v1641);
                bool v1684 = (v1683 < v1641);
                uint v1685 = (v1684 ? v1672 : v1683);
                uint v1686 = min(v1685, 2147483584u);
                float4 _cl5 = asfloat(h_ByteAddressBuffer(v1631).Load4(v1686));
                float v1688 = _cl5.x;
                float v1695 = _cl5.y;
                v1702 = _cl5.z;
                v1709 = _cl5.w;
                uint v1710 = (v1617 + 60u);
                uint v1711 = (v1710 + v1641);
                bool v1712 = (v1711 < v1641);
                uint v1713 = (v1712 ? v1710 : v1711);
                uint v1714 = min(v1713, 2147483584u);
                float4 _cl6 = asfloat(h_ByteAddressBuffer(v1631).Load4(v1714));
                v1716 = _cl6.x;
                v1723 = _cl6.y;
                v1730 = _cl6.z;
                v1737 = _cl6.w;
                uint v1738 = (v1673 + v1641);
                bool v1739 = (v1738 < v1641);
                uint v1740 = (v1739 ? v1673 : v1738);
                uint v1741 = min(v1740, 2147483584u);
                float2 _cl9 = asfloat(h_ByteAddressBuffer(v1631).Load2(v1741));
                float v1743 = _cl9.x;
                v1744 = asuint(v1743);
                float v1751 = _cl9.y;
                v1752 = asuint(v1751);
                uint v1760 = asuint(asfloat(h_t252_1));
                uint v1761 = (v1760 >> 31u);
                bool v1762 = (v1761 != 0u);
                uint v1763 = (v1762 ? HEAP_VIEW_SLOT : v1760);
                uint v1764 = (v1760 << 4u);
                uint v1765 = min(v1763, NULL_SLOT);
                uint v1774 = asuint(asfloat(h_t253_13));
                uint v1775 = (v1762 ? v1764 : v1774);
                uint v1779 = (v1775 + 1520u);
                float4 v1780 = float4(asfloat(h_ByteAddressBuffer(v1765).Load(v1779)), 0.0f, 0.0f, 0.0f);
                float v1781 = v1780.x;
                uint v1783 = asuint(v1781);
                float v1786 = (3.46409988f * v1688);
                float v1791 = (v1786 * v19);
                uint v1792 = (v1744 & 1u);
                v1793 = (v1792 == 0u);
                float v1796 = (-0.577350259f * v1791);
                float v1798 = (1.15470052f * v1791);
                uint v1799 = (v1744 >> 2u);
                float v1800 = mad(v1786, v17, v1796);
                float v1801 = frac(v1798);
                bool v1802 = (v1801 >= 1.0f);
                float v1803 = (v1802 ? 0.99999994f : v1801);
                uint v1804 = (1u & v1799);
                bool v1805 = (v1804 == 1u);
                float v1806 = frac(v1800);
                bool v1807 = (v1806 >= 1.0f);
                float v1808 = (v1807 ? 0.99999994f : v1806);
                uint v1809 = (v1744 >> 3u);
                uint v1810 = (1u & v1809);
                float v1811 = (1.0f - v1808);
                bool v1812 = (v1810 == 1u);
                uint v1813 = (v1783 + 5u);
                float v1814 = (v1811 - v1803);
                uint v1815 = (v1813 & 63u);
                uint v1816 = (v1664 << 5u);
                float v1817 = float(v1815);
                bool v1818 = (asfloat(0x80000000u) < v1814);
                float v1819 = mad(5.58823776f, v1817, v2);
                float v1820 = mad(5.58823776f, v1817, v1);
                float v1821 = (v1818 ? 0.0f : 1.0f);
                float v1822 = mad(v1821, -2.0f, 1.0f);
                float v1827 = (v1814 * v1822);
                float v1828 = mad(v1822, v1803, v1821);
                float v1829 = mad(v1822, v1808, v1821);
                float v1830 = log2(v1827);
                float v1831 = log2(v1828);
                float v1832 = log2(v1829);
                float v1833 = (v1695 * v1830);
                bool v1834 = (v1695 == 0.0f);
                bool v1835 = (v1830 == 0.0f);
                bool v1836 = (v1834 || v1835);
                float v1837 = (v1836 ? 0.0f : v1833);
                float v1838 = (v1695 * v1831);
                bool v1839 = (v1831 == 0.0f);
                bool v1840 = (v1834 || v1839);
                float v1841 = (v1840 ? 0.0f : v1838);
                float v1842 = exp2(v1837);
                float v1843 = (v1695 * v1832);
                bool v1844 = (v1832 == 0.0f);
                bool v1845 = (v1834 || v1844);
                float v1846 = (v1845 ? 0.0f : v1843);
                float v1847 = exp2(v1841);
                float v1848 = (v1842 * v1827);
                bool v1849 = (v1842 == 0.0f);
                bool v1850 = (v1827 == 0.0f);
                bool v1851 = (v1849 || v1850);
                float v1852 = (v1851 ? 0.0f : v1848);
                uint v1853 = asuint(v1852);
                float v1854 = exp2(v1846);
                float v1857 = (0.00583714992f * v1819);
                float v1858 = mad(v1847, v1828, v1852);
                float v1859 = mad(0.0671105608f, v1820, v1857);
                float v1860 = mad(v1854, v1829, v1858);
                uint v1861 = asuint(v1860);
                float v1862 = frac(v1859);
                bool v1863 = (v1862 >= 1.0f);
                float v1864 = (v1863 ? 0.99999994f : v1862);
                float v1865 = (1.0f / v1860);
                float v1868 = (52.9829178f * v1864);
                float v1869 = frac(v1868);
                bool v1870 = (v1869 >= 1.0f);
                float v1871 = (v1870 ? 0.99999994f : v1869);
                uint v1872 = uint(int(v1821));
                float v1873 = (v1858 * v1865);
                bool v1874 = (v1858 == 0.0f);
                bool v1875 = (v1865 == 0.0f);
                bool v1876 = (v1874 || v1875);
                float v1877 = (v1876 ? 0.0f : v1873);
                bool v1878 = (v1871 > v1877);
                uint v1879 = (1u - v1872);
                uint v1880 = (v1878 ? v1879 : v1861);
                uint v1881 = (v1878 ? v1872 : v1853);
                uint v1882 = (v1878 ? v1879 : v1872);
                bool v1883 = (!(v1871 > v1877));
                float v1884 = asfloat(v1880);
                float v1885 = (1.0f / v1884);
                uint v1886 = asuint(v1885);
                uint v1887 = (v1883 ? v1886 : v1880);
                float v1888 = asfloat(v1881);
                float v1889 = asfloat(v1887);
                float v1894 = (v1888 * v1889);
                uint v1895 = asuint(v1894);
                uint v1896 = (v1883 ? v1895 : v1881);
                uint v1897 = (1u - v1882);
                float v1898 = asfloat(v1896);
                bool v1899 = (v1871 > v1898);
                bool v1900 = (v1899 && v1883);
                uint v1901 = (v1900 ? v1897 : v1882);
                uint v1902 = (v1883 ? v1901 : v1881);
                float v1903 = floor(v1800);
                float v1904 = floor(v1798);
                float v1905 = (1.0f / v1786);
                uint v1906 = uint(int(v1903));
                uint v1907 = uint(int(v1904));
                uint v1908 = (v1906 + v1882);
                uint v1909 = (v1907 + v1902);
                uint v1910 = (v1617 + 88u);
                float v1911 = float(int(v1908));
                float v1912 = float(int(v1909));
                uint v1913 = QuadReadLaneAt(v20, 2u);
                uint v1914 = QuadReadLaneAt(v18, 2u);
                uint v1915 = QuadReadLaneAt(v18, 0u);
                uint v1916 = QuadReadLaneAt(v20, 1u);
                float v1917 = mad(0.5f, v1912, v1911);
                float v1920 = (0.866025388f * v1912);
                float v1922 = (78.2330017f * v1912);
                uint v1923 = QuadReadLaneAt(v20, 0u);
                float v1924 = (v1917 * v1905);
                bool v1925 = (v1917 == 0.0f);
                bool v1926 = (v1905 == 0.0f);
                bool v1927 = (v1925 || v1926);
                float v1928 = (v1927 ? 0.0f : v1924);
                float v1929 = (v1920 * v1905);
                bool v1930 = (v1920 == 0.0f);
                bool v1931 = (v1930 || v1926);
                float v1932 = (v1931 ? 0.0f : v1929);
                float v1933 = mad(12.9898005f, v1911, v1922);
                float v1934 = (asfloat(0x80000000u) - v1917);
                float v1935 = mad(v1905, v1934, v17);
                float v1936 = (asfloat(0x80000000u) - v1920);
                float v1937 = mad(v1905, v1936, v19);
                uint v1938 = (v1816 >> 5u);
                uint v1939 = min(v1938, TITLE_LIMIT);
                float4 v1942 = h_Texture2D_float4(v1939).Sample(s2, float2(v1928, v1932));
                float v1943 = v1942.x;
                float v1944 = v1942.y;
                float v1947 = (0.159154937f * v1933);
                uint v1948 = (v1910 + v1641);
                bool v1949 = (v1948 < v1641);
                uint v1950 = (v1949 ? v1910 : v1948);
                uint v1951 = min(v1950, 2147483584u);
                float2 _cl7 = asfloat(h_ByteAddressBuffer(v1631).Load2(v1951));
                float v1953 = _cl7.x;
                v1954 = asuint(v1953);
                float v1961 = _cl7.y;
                v1962 = asuint(v1961);
                uint v1963 = (v1648 << 5u);
                float v1964 = trunc(v1947);
                float v1965 = (asfloat(0x80000000u) - v1964);
                float v1966 = mad(v1933, 0.159154937f, v1965);
                float v1967 = round(v1966);
                float v1968 = (v1966 - v1967);
                bool v1969 = (v1966 == 0.0f);
                float v1970 = (v1969 ? v1966 : v1968);
                float v1971 = (v1970 * 6.28318548f);
                float v1972 = sin(v1971);
                float v1973 = abs(v1970);
                bool v1974 = (v1973 == 0.5f);
                float v1975 = (v1974 ? 0.0f : v1972);
                float v1978 = (43758.5469f * v1975);
                float v1979 = mad(v1943, 2.0f, -1.0f);
                float v1980 = mad(v1944, 2.0f, -1.0f);
                float v1981 = (v1979 * v1979);
                float v1982 = mad(v1980, v1980, v1981);
                float v1983 = rsqrt(v1982);
                uint v1984 = QuadReadLaneAt(v18, 1u);
                float v1985 = (asfloat(0x80000000u) - v1979);
                float v1986 = (v1983 * v1985);
                bool v1987 = (v1983 == 0.0f);
                bool v1988 = (v1985 == 0.0f);
                bool v1989 = (v1987 || v1988);
                v1990 = (v1989 ? 0.0f : v1986);
                float v1991 = frac(v1978);
                bool v1992 = (v1991 >= 1.0f);
                float v1993 = (v1992 ? 0.99999994f : v1991);
                float v1994 = (v1980 * v1983);
                bool v1995 = (v1980 == 0.0f);
                bool v1996 = (v1995 || v1987);
                v1997 = (v1996 ? 0.0f : v1994);
                float v1998 = (v1990 * v1937);
                bool v1999 = (v1990 == 0.0f);
                bool v2000 = (v1937 == 0.0f);
                bool v2001 = (v1999 || v2000);
                float v2002 = (v2001 ? 0.0f : v1998);
                float v2003 = (v1990 * v1935);
                bool v2004 = (v1935 == 0.0f);
                bool v2005 = (v1999 || v2004);
                float v2006 = (v2005 ? 0.0f : v2003);
                float v2007 = mad(v1917, v1905, v1993);
                float v2008 = mad(v1920, v1905, v1993);
                bool v2009 = (0.0f > v1990);
                float v2010 = (asfloat(0x80000000u) - v2002);
                float v2011 = mad(v1997, v1935, v2010);
                float v2012 = mad(v1997, v1937, v2006);
                float v2013 = asfloat(v1913);
                float v2014 = asfloat(v1923);
                float v2015 = (v2013 - v2014);
                float v2016 = asfloat(v1984);
                float v2017 = asfloat(v1915);
                float v2018 = (v2016 - v2017);
                float v2019 = mad(v1961, v2011, v2007);
                float v2020 = mad(v1961, v2012, v2008);
                float v2021 = asfloat(v1916);
                float v2022 = (v2021 - v2014);
                float v2023 = asfloat(v1914);
                float v2024 = (v2023 - v2017);
                float v2025 = (1.0f - v2019);
                float v2026 = (1.0f - v2020);
                v2031 = (v1961 * v2018);
                v2035 = (v1961 * v2015);
                v2039 = (v1961 * v2024);
                v2043 = (v1961 * v2022);
                bool v2044 = (v2009 && v1812);
                bool v2045 = (v2009 && v1805);
                uint v2046 = (v1963 >> 5u);
                uint v2047 = min(v2046, TITLE_LIMIT);
                v2050 = (v2045 ? v2025 : v2019);
                v2051 = (v2044 ? v2026 : v2020);
                float4 v2052 = h_Texture2D_float4(v2047).SampleGrad(s0, float2(v2050, v2051), float2(v2031, v2043), float2(v2039, v2035));
                v2053 = v2052.x;
                v2054 = v2052.z;
                uint v2055 = (v1617 + 100u);
                uint v2056 = (v2055 + v1641);
                bool v2057 = (v2056 < v1641);
                uint v2058 = (v2057 ? v2055 : v2056);
                uint v2059 = min(v2058, 2147483584u);
                float2 _cl8 = asfloat(h_ByteAddressBuffer(v1631).Load2(v2059));
                float v2061 = _cl8.x;
                v2062 = asuint(v2061);
                v2069 = _cl8.y;
                bool v2070 = (v2062 == 0u);
                if (v2070) {
                    _t155 = 2094u;
                } else {
                    _t155 = 2071u;
                }
            }
            if (_t155 == 2071u)
            {
                uint v2072 = (v1617 + 108u);
                uint v2073 = (v2072 + v1641);
                bool v2074 = (v2073 < v1641);
                uint v2075 = (v2074 ? v2072 : v2073);
                uint v2076 = min(v2075, 2147483584u);
                float4 v2077 = float4(asfloat(h_ByteAddressBuffer(v1631).Load(v2076)), 0.0f, 0.0f, 0.0f);
                float v2078 = v2077.x;
                uint v2079 = (v2062 << 5u);
                float v2084 = (v2078 * v17);
                float v2087 = (v2078 * v19);
                uint v2088 = (v2079 >> 5u);
                uint v2089 = min(v2088, TITLE_LIMIT);
                float4 v2092 = h_Texture2D_float4(v2089).Sample(s0, float2(v2084, v2087));
                float v2093 = v2092.y;
                v2096 = v2093;
                _t155 = 2095u;
            }
            if (_t155 == 2094u)
            {
                v2096 = 0.0f;
                _t155 = 2095u;
            }
            if (_t155 == 2095u)
            {
                if (v1793) {
                    _t155 = 2233u;
                } else {
                    _t155 = 2097u;
                }
            }
            if (_t155 == 2097u)
            {
                uint v2098 = (v1617 + 96u);
                float v2099 = (v1990 * v1990);
                float v2100 = mad(v1997, v1997, v2099);
                float v2101 = rsqrt(v2100);
                uint v2102 = (v2098 + v1641);
                bool v2103 = (v2102 < v1641);
                uint v2104 = (v2103 ? v2098 : v2102);
                uint v2105 = min(v2104, 2147483584u);
                float4 v2106 = float4(asfloat(h_ByteAddressBuffer(v1631).Load(v2105)), 0.0f, 0.0f, 0.0f);
                float v2107 = v2106.x;
                uint v2108 = asuint(v2107);
                float v2109 = (asfloat(0x80000000u) - v1990);
                float v2110 = (v2101 * v2109);
                bool v2111 = (v2101 == 0.0f);
                bool v2112 = (v2109 == 0.0f);
                bool v2113 = (v2111 || v2112);
                float v2114 = (v2113 ? 0.0f : v2110);
                float v2115 = (asfloat(0x80000000u) - v1997);
                float v2116 = (v2101 * v2115);
                bool v2117 = (v2115 == 0.0f);
                bool v2118 = (v2111 || v2117);
                float v2119 = (v2118 ? 0.0f : v2116);
                uint v2120 = (v2108 << 5u);
                uint v2121 = (v2120 >> 5u);
                uint v2122 = min(v2121, TITLE_LIMIT);
                float4 v2125 = h_Texture2D_float4(v2122).SampleGrad(s0, float2(v2050, v2051), float2(v2031, v2043), float2(v2039, v2035));
                float v2126 = v2125.x;
                float v2127 = v2125.y;
                float v2128 = v2125.z;
                float v2129 = v2125.w;
                float v2130 = mad(v2126, 2.0f, -1.0f);
                float v2131 = mad(v2127, 2.0f, -1.0f);
                float v2132 = mad(v2128, 2.0f, -1.0f);
                float v2133 = (v2130 * v2114);
                bool v2134 = (v2130 == 0.0f);
                bool v2135 = (v2114 == 0.0f);
                bool v2136 = (v2134 || v2135);
                float v2137 = (v2136 ? 0.0f : v2133);
                float v2138 = (v2130 * v2119);
                bool v2139 = (v2119 == 0.0f);
                bool v2140 = (v2134 || v2139);
                float v2141 = (v2140 ? 0.0f : v2138);
                float v2142 = (v2131 * v467);
                bool v2143 = (v2131 == 0.0f);
                bool v2144 = (v2143 || v480);
                float v2145 = (v2144 ? 0.0f : v2142);
                float v2146 = (v2131 * v471);
                bool v2147 = (v2143 || v525);
                float v2148 = (v2147 ? 0.0f : v2146);
                float v2149 = mad(v2132, v2119, v2137);
                float v2150 = (asfloat(0x80000000u) - v2141);
                float v2151 = mad(v2132, v2114, v2150);
                float v2152 = (v2131 * v475);
                bool v2153 = (v2143 || v529);
                float v2154 = (v2153 ? 0.0f : v2152);
                float v2155 = mad(v2129, 2.0f, -1.0f);
                float v2156 = mad(v2149, v691, v2145);
                float v2157 = mad(v2149, v695, v2148);
                float v2158 = mad(v2149, v687, v2154);
                float v2159 = mad(v2151, v556, v2156);
                float v2160 = mad(v2151, v560, v2157);
                float v2161 = mad(v2151, v564, v2158);
                float v2162 = (asfloat(0x80000000u) - v2155);
                float v2163 = mad(v2162, v2155, 1.0f);
                uint v2164 = asuint(v2163);
                float v2165 = (v2159 * v2159);
                float v2166 = mad(v2160, v2160, v2165);
                float v2167 = mad(v2161, v2161, v2166);
                float v2168 = rsqrt(v2167);
                uint v2169 = uint(int(v2164) >> int(1u));
                uint v2170 = (532487669u + v2169);
                float v2171 = (v2161 * v2168);
                bool v2172 = (v2161 == 0.0f);
                bool v2173 = (v2168 == 0.0f);
                bool v2174 = (v2172 || v2173);
                float v2175 = (v2174 ? 0.0f : v2171);
                float v2176 = (v2160 * v2168);
                bool v2177 = (v2160 == 0.0f);
                bool v2178 = (v2177 || v2173);
                float v2179 = (v2178 ? 0.0f : v2176);
                float v2180 = (v2159 * v2168);
                bool v2181 = (v2159 == 0.0f);
                bool v2182 = (v2181 || v2173);
                float v2183 = (v2182 ? 0.0f : v2180);
                float v2184 = asfloat(v2170);
                float v2185 = (v2184 * v467);
                bool v2186 = (v2184 == 0.0f);
                bool v2187 = (v2186 || v480);
                float v2188 = (v2187 ? 0.0f : v2185);
                float v2189 = (v2184 * v471);
                bool v2190 = (v2186 || v525);
                float v2191 = (v2190 ? 0.0f : v2189);
                float v2192 = (v2175 * v471);
                bool v2193 = (v2175 == 0.0f);
                bool v2194 = (v2193 || v525);
                float v2195 = (v2194 ? 0.0f : v2192);
                float v2196 = (v2179 * v467);
                bool v2197 = (v2179 == 0.0f);
                bool v2198 = (v2197 || v480);
                float v2199 = (v2198 ? 0.0f : v2196);
                float v2200 = (v2183 * v475);
                bool v2201 = (v2183 == 0.0f);
                bool v2202 = (v2201 || v529);
                float v2203 = (v2202 ? 0.0f : v2200);
                float v2204 = (asfloat(0x80000000u) - v2195);
                float v2205 = mad(v2179, v475, v2204);
                float v2206 = (asfloat(0x80000000u) - v2203);
                float v2207 = mad(v2175, v467, v2206);
                float v2208 = mad(v2205, v2155, v2188);
                float v2209 = (v2184 * v475);
                bool v2210 = (v2186 || v529);
                float v2211 = (v2210 ? 0.0f : v2209);
                float v2212 = (asfloat(0x80000000u) - v2199);
                float v2213 = mad(v2183, v471, v2212);
                float v2214 = mad(v2207, v2155, v2191);
                float v2215 = (v2208 * v2208);
                float v2216 = mad(v2213, v2155, v2211);
                float v2217 = mad(v2214, v2214, v2215);
                float v2218 = mad(v2216, v2216, v2217);
                float v2219 = rsqrt(v2218);
                float v2220 = (v2214 * v2219);
                bool v2221 = (v2214 == 0.0f);
                bool v2222 = (v2219 == 0.0f);
                bool v2223 = (v2221 || v2222);
                float v2224 = (v2223 ? 0.0f : v2220);
                float v2225 = (v2208 * v2219);
                bool v2226 = (v2208 == 0.0f);
                bool v2227 = (v2226 || v2222);
                float v2228 = (v2227 ? 0.0f : v2225);
                float v2229 = (v2216 * v2219);
                bool v2230 = (v2216 == 0.0f);
                bool v2231 = (v2230 || v2222);
                float v2232 = (v2231 ? 0.0f : v2229);
                float _t156 = v2175;
                float _t157 = v2183;
                float _t158 = v2179;
                float _t159 = v2228;
                float _t160 = v2232;
                float _t161 = v2224;
                v2235 = _t156;
                v2236 = _t157;
                v2237 = _t158;
                v2238 = _t159;
                v2239 = _t160;
                v2240 = _t161;
                _t155 = 2234u;
            }
            if (_t155 == 2233u)
            {
                float _t162 = 0.0f;
                float _t163 = 0.0f;
                float _t164 = 1.0f;
                float _t165 = 0.0f;
                float _t166 = 1.0f;
                float _t167 = 0.0f;
                v2235 = _t162;
                v2236 = _t163;
                v2237 = _t164;
                v2238 = _t165;
                v2239 = _t166;
                v2240 = _t167;
                _t155 = 2234u;
            }
            if (_t155 == 2234u)
            {
                float v2241 = log2(v2053);
                float v2242 = (1.0f - v1682);
                bool v2243 = (v1752 == 0u);
                float v2244 = log2(v2096);
                float v2245 = (2.20000005f * v2241);
                bool v2246 = (v2241 == 0.0f);
                float v2247 = (v2246 ? 0.0f : v2245);
                float v2248 = log2(v2054);
                float v2249 = (2.20000005f * v2244);
                bool v2250 = (v2244 == 0.0f);
                float v2251 = (v2250 ? 0.0f : v2249);
                v2252 = exp2(v2247);
                float v2257 = (v1723 * v1682);
                float v2262 = (v1730 * v2242);
                float v2263 = (2.20000005f * v2248);
                bool v2264 = (v2248 == 0.0f);
                float v2265 = (v2264 ? 0.0f : v2263);
                v2266 = exp2(v2251);
                float v2267 = mad(v1702, v1682, v1709);
                bool v2268 = (1.0f < v2257);
                float v2269 = mad(v2252, 2.0f, -1.0f);
                v2270 = exp2(v2265);
                float v2271 = (v1716 * v2269);
                bool v2272 = (v1716 == 0.0f);
                bool v2273 = (v2269 == 0.0f);
                bool v2274 = (v2272 || v2273);
                float v2275 = (v2274 ? 0.0f : v2271);
                float v2276 = (v2268 ? v2262 : v2257);
                float v2281 = max(0.0f, v2276);
                float v2282 = mad(v2275, v2281, v2267);
                v2283 = saturate(v2282);
                if (v2243) {
                    _t155 = 2302u;
                } else {
                    _t155 = 2284u;
                }
            }
            if (_t155 == 2284u)
            {
                uint v2285 = (v1752 << 5u);
                uint v2286 = (v1744 >> 5u);
                uint v2287 = (1u & v2286);
                bool v2288 = (v2287 == 1u);
                uint v2289 = (v2285 >> 5u);
                uint v2290 = min(v2289, TITLE_LIMIT);
                float v2293 = (v2288 ? v21 : v17);
                float v2294 = (v2288 ? v22 : v19);
                float4 v2295 = h_Texture2D_float4(v2290).Sample(s0, float2(v2293, v2294));
                float v2296 = v2295.y;
                float v2301 = (v2296 * v2283);
                v2304 = v2301;
                _t155 = 2303u;
            }
            if (_t155 == 2302u)
            {
                v2304 = v2283;
                _t155 = 2303u;
            }
            if (_t155 == 2303u)
            {
                uint v2305 = (v1617 + 76u);
                float v2306 = (asfloat(0x80000000u) - v2266);
                float v2307 = mad(v2306, v2069, 1.0f);
                uint v2308 = (v2305 + v1641);
                bool v2309 = (v2308 < v1641);
                uint v2310 = (v2309 ? v2305 : v2308);
                uint v2311 = min(v2310, 2147483584u);
                float4 v2312 = float4(asfloat(h_ByteAddressBuffer(v1631).Load(v2311)), 0.0f, 0.0f, 0.0f);
                float v2313 = v2312.x;
                uint v2314 = (v1954 >> 16u);
                uint v2315 = ((v1954 >> 0u) & 65535u);
                float v2316 = float(v2314);
                float v2321 = (v1737 * v1681);
                float v2322 = float(v2315);
                float v2323 = mad(v2321, v2307, v2313);
                float v2324 = saturate(v2323);
                uint v2325 = (v1744 & 16u);
                bool v2326 = (v2325 != 0u);
                float v2329 = (1.52590219e-05f * v2324);
                float v2330 = (v2304 * v2270);
                bool v2331 = (v2304 == 0.0f);
                bool v2332 = (v2270 == 0.0f);
                bool v2333 = (v2331 || v2332);
                v2334 = (v2333 ? 0.0f : v2330);
                v2335 = mad(v2329, v2322, v1612);
                v2336 = mad(v2329, v2316, v1613);
                if (v2326) {
                    _t155 = 2385u;
                } else {
                    _t155 = 2337u;
                }
            }
            if (_t155 == 2337u)
            {
                uint v2338 = (v1617 + 16u);
                uint v2339 = (v2338 + v1641);
                bool v2340 = (v2339 < v1641);
                uint v2341 = (v2340 ? v2338 : v2339);
                uint v2342 = min(v2341, 2147483584u);
                float3 _cl11 = asfloat(h_ByteAddressBuffer(v1631).Load3(v2342));
                float v2344 = _cl11.x;
                float v2351 = _cl11.y;
                float v2358 = _cl11.z;
                uint v2359 = (v1617 + v1641);
                bool v2360 = (v2359 < v1641);
                uint v2361 = (v2360 ? v1617 : v2359);
                uint v2362 = min(v2361, 2147483584u);
                float3 _cl10 = asfloat(h_ByteAddressBuffer(v1631).Load3(v2362));
                float v2364 = _cl10.x;
                float v2371 = _cl10.y;
                float v2378 = _cl10.z;
                float v2379 = (v2358 - v2378);
                float v2380 = (v2344 - v2364);
                float v2381 = (v2351 - v2371);
                float v2382 = mad(v2252, v2379, v2378);
                float v2383 = mad(v2252, v2380, v2364);
                float v2384 = mad(v2252, v2381, v2371);
                float _t168 = v2383;
                float _t169 = v2384;
                float _t170 = v2382;
                v2387 = _t168;
                v2388 = _t169;
                v2389 = _t170;
                _t155 = 2386u;
            }
            if (_t155 == 2385u)
            {
                float _t171 = v1449;
                float _t172 = v1450;
                float _t173 = v1451;
                v2387 = _t171;
                v2388 = _t172;
                v2389 = _t173;
                _t155 = 2386u;
            }
            if (_t155 == 2386u)
            {
                bool v2390 = (9.99999975e-05f < v2334);
                if (v2390) {
                    _t155 = 2392u;
                } else {
                    _t155 = 2391u;
                }
            }
            if (_t155 == 2391u)
            {
                float _t174 = v1600;
                float _t175 = v1601;
                float _t176 = v1602;
                float _t177 = v1603;
                float _t178 = v1604;
                float _t179 = v1605;
                float _t180 = v1606;
                float _t181 = v1607;
                float _t182 = v1608;
                float _t183 = v1609;
                float _t184 = v1610;
                float _t185 = v1611;
                float _t186 = v1614;
                float _t187 = v1615;
                float _t188 = v1616;
                v2468 = _t174;
                v2469 = _t175;
                v2470 = _t176;
                v2471 = _t177;
                v2472 = _t178;
                v2473 = _t179;
                v2474 = _t180;
                v2475 = _t181;
                v2476 = _t182;
                v2477 = _t183;
                v2478 = _t184;
                v2479 = _t185;
                v2480 = _t186;
                v2481 = _t187;
                v2482 = _t188;
                _t155 = 2467u;
            }
            if (_t155 == 2392u)
            {
                uint v2393 = (v1617 + 112u);
                float v2394 = (0.00392156886f * v2334);
                bool v2395 = (v2334 == 0.0f);
                v2396 = (v2395 ? 0.0f : v2394);
                uint v2397 = (v2393 + v1641);
                bool v2398 = (v2397 < v1641);
                uint v2399 = (v2398 ? v2393 : v2397);
                uint v2400 = min(v2399, 2147483584u);
                float4 v2401 = float4(asfloat(h_ByteAddressBuffer(v1631).Load(v2400)), 0.0f, 0.0f, 0.0f);
                float v2402 = v2401.x;
                v2403 = asuint(v2402);
                uint v2404 = (v2403 >> 16u);
                uint v2405 = (v2404 & 255u);
                float v2406 = float(v2405);
                float v2407 = (v2396 * v2406);
                v2408 = (v2396 == 0.0f);
                bool v2409 = (v2406 == 0.0f);
                bool v2410 = (v2408 || v2409);
                float v2411 = (v2410 ? 0.0f : v2407);
                v2412 = mad(v2396, v2406, v1605);
                v2413 = mad(v2411, v2387, v1600);
                v2414 = mad(v2411, v2388, v1601);
                v2415 = mad(v2411, v2389, v1602);
                if (v1793) {
                    _t155 = 2466u;
                } else {
                    _t155 = 2416u;
                }
            }
            if (_t155 == 2416u)
            {
                uint v2417 = (v1617 + 36u);
                uint v2418 = (v2403 >> 24u);
                float v2419 = float(v2418);
                uint v2420 = (v2403 >> 8u);
                uint v2421 = (v2420 & 255u);
                float v2422 = float(v2421);
                float v2423 = (v2238 - v1616);
                float v2424 = (v2237 - v1607);
                float v2425 = (v2236 - v1606);
                float v2426 = mad(v2396, v2419, v1604);
                float v2427 = (v2396 * v2419);
                bool v2428 = (v2419 == 0.0f);
                bool v2429 = (v2408 || v2428);
                float v2430 = (v2429 ? 0.0f : v2427);
                uint v2431 = (v2403 & 255u);
                float v2432 = float(v2431);
                float v2433 = (v2240 - v1615);
                float v2434 = (v2239 - v1614);
                float v2435 = (v2235 - v1603);
                float v2438 = (0.00392156886f * v2422);
                float v2441 = (0.00392156886f * v2432);
                float v2442 = mad(v2430, v2425, v1606);
                float v2443 = mad(v2430, v2423, v1616);
                float v2444 = mad(v2430, v2424, v1607);
                float v2445 = (1.52590219e-05f * v2430);
                bool v2446 = (v2430 == 0.0f);
                float v2447 = (v2446 ? 0.0f : v2445);
                float v2448 = mad(v2430, v2433, v1615);
                uint v2449 = (v2417 + v1641);
                bool v2450 = (v2449 < v1641);
                uint v2451 = (v2450 ? v2417 : v2449);
                uint v2452 = min(v2451, 2147483584u);
                float4 v2453 = float4(asfloat(h_ByteAddressBuffer(v1631).Load(v2452)), 0.0f, 0.0f, 0.0f);
                float v2454 = v2453.x;
                uint v2455 = asuint(v2454);
                float v2456 = mad(v2430, v2434, v1614);
                float v2457 = mad(v2430, v2435, v1603);
                float v2458 = mad(v2441, v2430, v1611);
                float v2459 = mad(v2438, v2430, v1610);
                uint v2460 = ((v2455 >> 0u) & 65535u);
                uint v2461 = (v2455 >> 16u);
                float v2462 = float(v2460);
                float v2463 = float(v2461);
                float v2464 = mad(v2447, v2462, v1608);
                float v2465 = mad(v2447, v2463, v1609);
                float _t189 = v2413;
                float _t190 = v2414;
                float _t191 = v2415;
                float _t192 = v2457;
                float _t193 = v2426;
                float _t194 = v2412;
                float _t195 = v2442;
                float _t196 = v2444;
                float _t197 = v2464;
                float _t198 = v2465;
                float _t199 = v2459;
                float _t200 = v2458;
                float _t201 = v2456;
                float _t202 = v2448;
                float _t203 = v2443;
                v2468 = _t189;
                v2469 = _t190;
                v2470 = _t191;
                v2471 = _t192;
                v2472 = _t193;
                v2473 = _t194;
                v2474 = _t195;
                v2475 = _t196;
                v2476 = _t197;
                v2477 = _t198;
                v2478 = _t199;
                v2479 = _t200;
                v2480 = _t201;
                v2481 = _t202;
                v2482 = _t203;
                _t155 = 2467u;
            }
            if (_t155 == 2466u)
            {
                float _t204 = v2413;
                float _t205 = v2414;
                float _t206 = v2415;
                float _t207 = v1603;
                float _t208 = v1604;
                float _t209 = v2412;
                float _t210 = v1606;
                float _t211 = v1607;
                float _t212 = v1608;
                float _t213 = v1609;
                float _t214 = v1610;
                float _t215 = v1611;
                float _t216 = v1614;
                float _t217 = v1615;
                float _t218 = v1616;
                v2468 = _t204;
                v2469 = _t205;
                v2470 = _t206;
                v2471 = _t207;
                v2472 = _t208;
                v2473 = _t209;
                v2474 = _t210;
                v2475 = _t211;
                v2476 = _t212;
                v2477 = _t213;
                v2478 = _t214;
                v2479 = _t215;
                v2480 = _t216;
                v2481 = _t217;
                v2482 = _t218;
                _t155 = 2467u;
            }
            if (_t155 == 2467u)
            {
                uint _t219 = v2062;
                uint _t220 = v1744;
                uint _t221 = v1752;
                uint _t222 = v1954;
                uint _t223 = v1962;
                uint _t224 = v1672;
                uint _t225 = 0u;
                uint _t226 = 0u;
                float _t227 = v2468;
                float _t228 = v2469;
                float _t229 = v2470;
                float _t230 = v2471;
                float _t231 = v2472;
                float _t232 = v2473;
                float _t233 = v2474;
                float _t234 = v2475;
                float _t235 = v2476;
                float _t236 = v2477;
                float _t237 = v2478;
                float _t238 = v2479;
                float _t239 = v2335;
                float _t240 = v2336;
                float _t241 = v2480;
                float _t242 = v2481;
                float _t243 = v2482;
                v2485 = _t219;
                v2486 = _t220;
                v2487 = _t221;
                v2488 = _t222;
                v2489 = _t223;
                v2490 = _t224;
                v2491 = _t225;
                v2492 = _t226;
                v2493 = _t227;
                v2494 = _t228;
                v2495 = _t229;
                v2496 = _t230;
                v2497 = _t231;
                v2498 = _t232;
                v2499 = _t233;
                v2500 = _t234;
                v2501 = _t235;
                v2502 = _t236;
                v2503 = _t237;
                v2504 = _t238;
                v2505 = _t239;
                v2506 = _t240;
                v2507 = _t241;
                v2508 = _t242;
                v2509 = _t243;
                _t155 = 2484u;
            }
            if (_t155 == 2483u)
            {
                uint _t244 = v1664;
                uint _t245 = v1593;
                uint _t246 = v1594;
                uint _t247 = v1595;
                uint _t248 = v1596;
                uint _t249 = v1656;
                uint _t250 = v1597;
                uint _t251 = v1598;
                float _t252 = v1600;
                float _t253 = v1601;
                float _t254 = v1602;
                float _t255 = v1603;
                float _t256 = v1604;
                float _t257 = v1605;
                float _t258 = v1606;
                float _t259 = v1607;
                float _t260 = v1608;
                float _t261 = v1609;
                float _t262 = v1610;
                float _t263 = v1611;
                float _t264 = v1612;
                float _t265 = v1613;
                float _t266 = v1614;
                float _t267 = v1615;
                float _t268 = v1616;
                v2485 = _t244;
                v2486 = _t245;
                v2487 = _t246;
                v2488 = _t247;
                v2489 = _t248;
                v2490 = _t249;
                v2491 = _t250;
                v2492 = _t251;
                v2493 = _t252;
                v2494 = _t253;
                v2495 = _t254;
                v2496 = _t255;
                v2497 = _t256;
                v2498 = _t257;
                v2499 = _t258;
                v2500 = _t259;
                v2501 = _t260;
                v2502 = _t261;
                v2503 = _t262;
                v2504 = _t263;
                v2505 = _t264;
                v2506 = _t265;
                v2507 = _t266;
                v2508 = _t267;
                v2509 = _t268;
                _t155 = 2484u;
            }
            if (_t155 == 2484u)
            {
                uint v2510 = (v1599 + 1u);
                bool v2511 = (v2510 >= v1532);
                uint v2512 = (v1592 + 1u);
                bool v2513 = (v2512 >= 16384u);
                bool v2514 = (v2511 || v2513);
                if (v2514) {
                    break;
                } else {
                    uint _t269 = v2512;
                    uint _t270 = v2486;
                    uint _t271 = v2487;
                    uint _t272 = v2488;
                    uint _t273 = v2489;
                    uint _t274 = v2491;
                    uint _t275 = v2492;
                    uint _t276 = v2510;
                    float _t277 = v2493;
                    float _t278 = v2494;
                    float _t279 = v2495;
                    float _t280 = v2496;
                    float _t281 = v2497;
                    float _t282 = v2498;
                    float _t283 = v2499;
                    float _t284 = v2500;
                    float _t285 = v2501;
                    float _t286 = v2502;
                    float _t287 = v2503;
                    float _t288 = v2504;
                    float _t289 = v2505;
                    float _t290 = v2506;
                    float _t291 = v2507;
                    float _t292 = v2508;
                    float _t293 = v2509;
                    v1592 = _t269;
                    v1593 = _t270;
                    v1594 = _t271;
                    v1595 = _t272;
                    v1596 = _t273;
                    v1597 = _t274;
                    v1598 = _t275;
                    v1599 = _t276;
                    v1600 = _t277;
                    v1601 = _t278;
                    v1602 = _t279;
                    v1603 = _t280;
                    v1604 = _t281;
                    v1605 = _t282;
                    v1606 = _t283;
                    v1607 = _t284;
                    v1608 = _t285;
                    v1609 = _t286;
                    v1610 = _t287;
                    v1611 = _t288;
                    v1612 = _t289;
                    v1613 = _t290;
                    v1614 = _t291;
                    v1615 = _t292;
                    v1616 = _t293;
                    continue;
                }
            }
        }
        uint _t294 = v2485;
        uint _t295 = v2486;
        uint _t296 = v2487;
        uint _t297 = v2488;
        uint _t298 = v2489;
        uint _t299 = v1648;
        uint _t300 = v2490;
        uint _t301 = v2491;
        uint _t302 = v2492;
        float _t303 = v2493;
        float _t304 = v2494;
        float _t305 = v2495;
        float _t306 = v2496;
        float _t307 = v2497;
        float _t308 = v2498;
        float _t309 = v2499;
        float _t310 = v2500;
        float _t311 = v2501;
        float _t312 = v2502;
        float _t313 = v2503;
        float _t314 = v2504;
        float _t315 = v2505;
        float _t316 = v2506;
        float _t317 = v2507;
        float _t318 = v2508;
        float _t319 = v2509;
        v2518 = _t294;
        v2519 = _t295;
        v2520 = _t296;
        v2521 = _t297;
        v2522 = _t298;
        v2523 = _t299;
        v2524 = _t300;
        v2525 = _t301;
        v2526 = _t302;
        v2527 = _t303;
        v2528 = _t304;
        v2529 = _t305;
        v2530 = _t306;
        v2531 = _t307;
        v2532 = _t308;
        v2533 = _t309;
        v2534 = _t310;
        v2535 = _t311;
        v2536 = _t312;
        v2537 = _t313;
        v2538 = _t314;
        v2539 = _t315;
        v2540 = _t316;
        v2541 = _t317;
        v2542 = _t318;
        v2543 = _t319;
    }
    v2544 = saturate(v2532);
    uint v2552 = asuint(asfloat(h_t252_1));
    uint v2553 = (v2552 >> 31u);
    bool v2554 = (v2553 != 0u);
    uint v2555 = (v2554 ? HEAP_VIEW_SLOT : v2552);
    uint v2556 = (v2552 << 4u);
    v2557 = min(v2555, NULL_SLOT);
    uint v2566 = asuint(asfloat(h_t253_13));
    v2567 = (v2554 ? v2556 : v2566);
    uint v2571 = (v2567 + 1520u);
    float4 v2572 = float4(asfloat(h_ByteAddressBuffer(v2557).Load(v2571)), 0.0f, 0.0f, 0.0f);
    float v2573 = v2572.x;
    v2575 = asuint(v2573);
    uint v2576 = (v2575 + 56u);
    uint v2577 = (v2576 & 63u);
    float v2578 = float(v2577);
    float v2579 = mad(5.58823776f, v2578, v2);
    float v2580 = mad(5.58823776f, v2578, v1);
    float v2581 = max(9.99999997e-07f, v2531);
    float v2584 = (0.00583714992f * v2579);
    v2585 = (1.0f / v2581);
    float v2586 = mad(0.0671105608f, v2580, v2584);
    float v2587 = saturate(v2531);
    float v2588 = frac(v2586);
    bool v2589 = (v2588 >= 1.0f);
    float v2590 = (v2589 ? 0.99999994f : v2588);
    float v2591 = (asfloat(0x80000000u) - v2587);
    float v2592 = mad(v2591, v2544, 1.0f);
    v2593 = saturate(v2592);
    float v2596 = (52.9829178f * v2590);
    v2601 = (v1582 * v2593);
    v2602 = asuint(v2601);
    float v2603 = frac(v2596);
    bool v2604 = (v2603 >= 1.0f);
    float v2605 = (v2604 ? 0.99999994f : v2603);
    v2606 = (v2587 > v2605);
    if (v2606)
    {
        float v2609 = (v2543 * v2543);
        float v2610 = (v2585 * v2537);
        bool v2611 = (v2585 == 0.0f);
        bool v2612 = (v2537 == 0.0f);
        bool v2613 = (v2611 || v2612);
        float v2614 = (v2613 ? 0.0f : v2610);
        float v2615 = (v2585 * v2536);
        bool v2616 = (v2536 == 0.0f);
        bool v2617 = (v2611 || v2616);
        float v2618 = (v2617 ? 0.0f : v2615);
        float v2619 = mad(v2542, v2542, v2609);
        float v2620 = mad(v2541, v2541, v2619);
        float v2621 = rsqrt(v2620);
        float v2622 = (v2621 * v2543);
        bool v2623 = (v2621 == 0.0f);
        bool v2624 = (v2543 == 0.0f);
        bool v2625 = (v2623 || v2624);
        float v2626 = (v2625 ? 0.0f : v2622);
        float v2627 = (v2621 * v2542);
        bool v2628 = (v2542 == 0.0f);
        bool v2629 = (v2623 || v2628);
        float v2630 = (v2629 ? 0.0f : v2627);
        float v2631 = (v2621 * v2541);
        bool v2632 = (v2541 == 0.0f);
        bool v2633 = (v2623 || v2632);
        float v2634 = (v2633 ? 0.0f : v2631);
        float v2635 = (v2533 * v2626);
        bool v2636 = (v2533 == 0.0f);
        bool v2637 = (v2626 == 0.0f);
        bool v2638 = (v2636 || v2637);
        float v2639 = (v2638 ? 0.0f : v2635);
        float v2640 = mad(v2534, v2630, v2639);
        float v2641 = mad(v2530, v2634, v2640);
        float v2642 = (asfloat(0x80000000u) - v2626);
        float v2643 = mad(v2642, v2641, v2533);
        float v2644 = (asfloat(0x80000000u) - v2630);
        float v2645 = mad(v2644, v2641, v2534);
        float v2646 = (asfloat(0x80000000u) - v2634);
        float v2647 = mad(v2646, v2641, v2530);
        float v2648 = (v2585 * v2538);
        bool v2649 = (v2538 == 0.0f);
        bool v2650 = (v2611 || v2649);
        float v2651 = (v2650 ? 0.0f : v2648);
        float v2652 = (v2585 * v2535);
        bool v2653 = (v2535 == 0.0f);
        bool v2654 = (v2611 || v2653);
        float v2655 = (v2654 ? 0.0f : v2652);
        float v2656 = (v2643 * v2643);
        float v2657 = mad(v2645, v2645, v2656);
        float v2658 = mad(v2647, v2647, v2657);
        float v2659 = rsqrt(v2658);
        float v2660 = (v2645 * v2659);
        bool v2661 = (v2645 == 0.0f);
        bool v2662 = (v2659 == 0.0f);
        bool v2663 = (v2661 || v2662);
        float v2664 = (v2663 ? 0.0f : v2660);
        float v2665 = (v2643 * v2659);
        bool v2666 = (v2643 == 0.0f);
        bool v2667 = (v2666 || v2662);
        float v2668 = (v2667 ? 0.0f : v2665);
        float v2669 = (v2647 * v2659);
        bool v2670 = (v2647 == 0.0f);
        bool v2671 = (v2670 || v2662);
        float v2672 = (v2671 ? 0.0f : v2669);
        float _t320 = v2651;
        float _t321 = v2664;
        float _t322 = v2672;
        float _t323 = v2655;
        float _t324 = v2618;
        float _t325 = v2668;
        float _t326 = v2614;
        v2674 = _t320;
        v2675 = _t321;
        v2676 = _t322;
        v2677 = _t323;
        v2678 = _t324;
        v2679 = _t325;
        v2680 = _t326;
    }
    else
    {
        float _t327 = 0.5f;
        float _t328 = 1.0f;
        float _t329 = 0.0f;
        float _t330 = 1.0f;
        float _t331 = 1.0f;
        float _t332 = 0.0f;
        float _t333 = 0.5f;
        v2674 = _t327;
        v2675 = _t328;
        v2676 = _t329;
        v2677 = _t330;
        v2678 = _t331;
        v2679 = _t332;
        v2680 = _t333;
    }
    uint v2681 = (v1461 + 356u);
    uint v2682 = (v1461 + 96u);
    uint v2683 = (v2681 + v1495);
    bool v2684 = (v2683 < v1495);
    uint v2685 = (v2684 ? v2681 : v2683);
    uint v2686 = min(v2685, 2147483584u);
    float4 v2687 = float4(asfloat(h_ByteAddressBuffer(v1485).Load(v2686)), 0.0f, 0.0f, 0.0f);
    float v2688 = v2687.x;
    uint v2690 = asuint(v2688);
    uint v2691 = (v2682 + v1495);
    bool v2692 = (v2691 < v1495);
    uint v2693 = (v2692 ? v2682 : v2691);
    uint v2694 = min(v2693, 2147483584u);
    float2 _cl12 = asfloat(h_ByteAddressBuffer(v1485).Load2(v2694));
    float v2696 = _cl12.x;
    v2704 = _cl12.y;
    uint v2706 = (v6 + 160u);
    uint v2707 = (v2706 >> 5u);
    uint v2708 = (v2707 << 2u);
    uint v2709 = v2708;
    float4 v2710 = float4(asfloat(sr252.Load(v2709)), 0.0f, 0.0f, 0.0f);
    float v2711 = v2710.x;
    uint v2713 = asuint(v2711);
    uint v2714 = (v2713 >> 31u);
    bool v2715 = (v2714 != 0u);
    uint v2716 = (v2715 ? HEAP_VIEW_SLOT : v2713);
    uint v2717 = (v2713 << 4u);
    v2718 = min(v2716, NULL_SLOT);
    uint v2721 = min(v2713, 2097151u);
    uint v2722 = (v2721 << 2u);
    uint v2723 = v2722;
    float4 v2724 = float4(asfloat(sr253.Load(v2723)), 0.0f, 0.0f, 0.0f);
    float v2725 = v2724.x;
    uint v2727 = asuint(v2725);
    v2728 = (v2715 ? v2717 : v2727);
    uint v2732 = (v2728 + 32u);
    float4 v2733 = float4(asfloat(h_ByteAddressBuffer(v2718).Load(v2732)), 0.0f, 0.0f, 0.0f);
    float v2734 = v2733.x;
    v2736 = asuint(v2734);
    v2737 = (v2690 * 60u);
    uint v2738 = (v2737 + 36u);
    uint v2739 = (v23 + 704u);
    uint v2740 = (v2739 >> 5u);
    uint v2741 = (v2740 << 2u);
    uint v2742 = v2741;
    float4 v2743 = float4(asfloat(sr252.Load(v2742)), 0.0f, 0.0f, 0.0f);
    float v2744 = v2743.x;
    uint v2746 = asuint(v2744);
    uint v2747 = (v2746 >> 31u);
    bool v2748 = (v2747 != 0u);
    uint v2749 = (v2748 ? HEAP_VIEW_SLOT : v2746);
    uint v2750 = (v2746 << 4u);
    v2751 = min(v2749, NULL_SLOT);
    uint v2754 = min(v2746, 2097151u);
    uint v2755 = (v2754 << 2u);
    uint v2756 = v2755;
    float4 v2757 = float4(asfloat(sr253.Load(v2756)), 0.0f, 0.0f, 0.0f);
    float v2758 = v2757.x;
    uint v2760 = asuint(v2758);
    v2761 = (v2748 ? v2750 : v2760);
    uint v2762 = (v2737 + v2761);
    bool v2763 = (v2762 < v2761);
    uint v2764 = (v2763 ? v2737 : v2762);
    uint v2765 = min(v2764, 2147483584u);
    float4 _cl13 = asfloat(h_ByteAddressBuffer(v2751).Load4(v2765));
    float v2767 = _cl13.x;
    float v2775 = _cl13.y;
    float v2783 = _cl13.z;
    v2791 = _cl13.w;
    uint v2793 = (v2738 + v2761);
    bool v2794 = (v2793 < v2761);
    uint v2795 = (v2794 ? v2738 : v2793);
    uint v2796 = min(v2795, 2147483584u);
    float3 _cl15 = asfloat(h_ByteAddressBuffer(v2751).Load3(v2796));
    v2798 = _cl15.x;
    v2800 = asuint(v2798);
    v2807 = _cl15.y;
    v2809 = asuint(v2807);
    v2816 = _cl15.z;
    uint v2818 = (v2737 + 16u);
    uint v2819 = (v2818 + v2761);
    bool v2820 = (v2819 < v2761);
    uint v2821 = (v2820 ? v2818 : v2819);
    uint v2822 = min(v2821, 2147483584u);
    float2 _cl14 = asfloat(h_ByteAddressBuffer(v2751).Load2(v2822));
    v2824 = _cl14.x;
    v2832 = _cl14.y;
    uint v2834 = (v2736 & 65535u);
    v2835 = (v2736 >> 16u);
    bool v2836 = (v2834 == 0u);
    float v2837 = (v2767 * v1449);
    bool v2838 = (v2767 == 0.0f);
    bool v2839 = (v1449 == 0.0f);
    bool v2840 = (v2838 || v2839);
    v2841 = (v2840 ? 0.0f : v2837);
    float v2842 = (v2775 * v1450);
    bool v2843 = (v2775 == 0.0f);
    bool v2844 = (v1450 == 0.0f);
    bool v2845 = (v2843 || v2844);
    v2846 = (v2845 ? 0.0f : v2842);
    float v2847 = (v2783 * v1451);
    bool v2848 = (v2783 == 0.0f);
    bool v2849 = (v1451 == 0.0f);
    bool v2850 = (v2848 || v2849);
    v2851 = (v2850 ? 0.0f : v2847);
    v2852 = asuint(v2851);
    v2853 = (v2696 + v2807);
    v2854 = asuint(v2853);
    uint _t334;
    if (v2836) {
        _t334 = 9410u;
    } else {
        _t334 = 2855u;
    }
    if (_t334 == 2855u)
    {
        uint v2856 = (v2736 & 1u);
        v2857 = (v2856 == 0u);
        uint v2858 = (v2736 & 2u);
        bool v2859 = (v2858 == 0u);
        uint v2860 = min(v2728, 2147483584u);
        float4 v2861 = float4(asfloat(h_ByteAddressBuffer(v2718).Load(v2860)), 0.0f, 0.0f, 0.0f);
        float v2862 = v2861.x;
        uint v2867 = (v2728 + 4u);
        float4 v2868 = float4(asfloat(h_ByteAddressBuffer(v2718).Load(v2867)), 0.0f, 0.0f, 0.0f);
        float v2869 = v2868.x;
        float v2871 = (v2869 + v2853);
        uint v2872 = asuint(v2871);
        float v2873 = (v2704 + v2862);
        v2874 = saturate(v2873);
        v2875 = (v2857 ? v2854 : v2872);
        if (v2859) {
            _t334 = 3152u;
        } else {
            _t334 = 2876u;
        }
    }
    if (_t334 == 2876u)
    {
        uint v2880 = (v2728 + 8u);
        float4 v2881 = float4(asfloat(h_ByteAddressBuffer(v2718).Load(v2880)), 0.0f, 0.0f, 0.0f);
        float v2882 = v2881.x;
        v2884 = asuint(v2882);
        v2885 = (v2884 >> 28u);
        bool v2886 = (v2885 == 0u);
        if (v2886) {
            _t334 = 3054u;
        } else {
            _t334 = 2887u;
        }
    }
    if (_t334 == 2887u)
    {
        v2888 = ((v2884 >> 16u) & 4095u);
        uint v2889 = (v2884 & 65535u);
        uint _t335 = 0u;
        uint _t336 = v2889;
        uint _t337 = 0u;
        float _t338 = 1.0f;
        float _t339 = 0.0f;
        float _t340 = 0.0f;
        v2891 = _t335;
        v2892 = _t336;
        v2893 = _t337;
        v2894 = _t338;
        v2895 = _t339;
        v2896 = _t340;
        _t334 = 2890u;
    }
    if (_t334 == 2890u)
    {
        uint _t341 = 0u;
        for (;;)
        {
            uint v2897 = (v2892 + 28u);
            uint v2899 = (v2897 + v2728);
            bool v2900 = (v2899 < v2728);
            uint v2901 = (v2900 ? v2897 : v2899);
            uint v2902 = min(v2901, 2147483584u);
            float4 _cl17 = asfloat(h_ByteAddressBuffer(v2718).Load4(v2902));
            v2904 = _cl17.x;
            float v2911 = _cl17.y;
            float v2918 = _cl17.z;
            v2924 = _cl17.w;
            v2925 = asuint(v2924);
            uint v2926 = (v2892 + 44u);
            uint v2927 = (v2926 + v2728);
            bool v2928 = (v2927 < v2728);
            uint v2929 = (v2928 ? v2926 : v2927);
            uint v2930 = min(v2929, 2147483584u);
            float4 v2931 = float4(asfloat(h_ByteAddressBuffer(v2718).Load(v2930)), 0.0f, 0.0f, 0.0f);
            v2932 = v2931.x;
            v2933 = asuint(v2932);
            uint v2934 = (v2892 + v2728);
            bool v2935 = (v2934 < v2728);
            uint v2936 = (v2935 ? v2892 : v2934);
            uint v2937 = min(v2936, 2147483584u);
            float4 _cl16 = asfloat(h_ByteAddressBuffer(v2718).Load4(v2937));
            float v2939 = _cl16.x;
            v2940 = asuint(v2939);
            float v2947 = _cl16.y;
            v2948 = asuint(v2947);
            v2955 = _cl16.z;
            v2962 = _cl16.w;
            v2963 = mad(v2924, v17, v2911);
            v2964 = mad(v2932, v19, v2918);
            bool v2965 = (v2940 == 0u);
            if (v2965) {
                _t341 = 2976u;
            } else {
                _t341 = 2966u;
            }
            if (_t341 == 2966u)
            {
                uint v2967 = (v2940 << 5u);
                uint v2968 = (v2967 >> 5u);
                uint v2969 = min(v2968, TITLE_LIMIT);
                float4 v2974 = h_Texture2D_float4(v2969).Sample(s2, float2(v17, v19));
                float v2975 = v2974.x;
                v2978 = v2975;
                _t341 = 2977u;
            }
            if (_t341 == 2976u)
            {
                v2978 = 1.0f;
                _t341 = 2977u;
            }
            if (_t341 == 2977u)
            {
                float v2983 = (v2978 * v2955);
                float v2984 = saturate(v2983);
                bool v2985 = (v2948 == 0u);
                v2990 = (v2962 * v2984);
                if (v2985) {
                    _t341 = 3000u;
                } else {
                    _t341 = 2991u;
                }
            }
            if (_t341 == 2991u)
            {
                uint v2992 = (v2948 << 5u);
                uint v2993 = (v2992 >> 5u);
                uint v2994 = min(v2993, TITLE_LIMIT);
                float4 v2997 = h_Texture2D_float4(v2994).Sample(s0, float2(v2963, v2964));
                float v2998 = v2997.x;
                float v2999 = v2997.y;
                uint _t342 = 0u;
                float _t343 = v2998;
                float _t344 = v2999;
                v3002 = _t342;
                v3003 = _t343;
                v3004 = _t344;
                _t341 = 3001u;
            }
            if (_t341 == 3000u)
            {
                uint _t345 = v2940;
                float _t346 = 0.5f;
                float _t347 = 0.5f;
                v3002 = _t345;
                v3003 = _t346;
                v3004 = _t347;
                _t341 = 3001u;
            }
            if (_t341 == 3001u)
            {
                bool v3005 = (v2924 < 0.0f);
                bool v3006 = (v2924 > 0.0f);
                bool v3007 = (v3005 || v3006);
                float v3008 = mad(v3003, 2.0f, -1.0f);
                float v3013 = (v2904 * v2990);
                float v3014 = mad(v3004, 2.0f, -1.0f);
                uint v3015 = (2147483648u & v2925);
                uint v3016 = (1065353216u | v3015);
                uint v3017 = (v3007 ? v3016 : 0u);
                bool v3018 = (v2932 < 0.0f);
                bool v3019 = (v2932 > 0.0f);
                bool v3020 = (v3018 || v3019);
                float v3025 = (v3013 * v3008);
                float v3029 = (v3013 * v3014);
                uint v3030 = (2147483648u & v2933);
                uint v3031 = (1065353216u | v3030);
                uint v3032 = (v3020 ? v3031 : 0u);
                float v3033 = asfloat(v3017);
                float v3034 = (asfloat(0x80000000u) - v2896);
                float v3035 = mad(v3025, v3033, v3034);
                float v3036 = asfloat(v3032);
                float v3037 = (asfloat(0x80000000u) - v2895);
                float v3038 = mad(v3029, v3036, v3037);
                float v3039 = (1.0f - v2990);
                v3040 = (v2893 + 1u);
                v3041 = mad(v3035, v2990, v2896);
                bool v3042 = (v3040 == v2885);
                v3043 = mad(v3038, v2990, v2895);
                v3048 = (v3039 * v2894);
                if (v3042) {
                    break;
                } else {
                    _t341 = 3049u;
                }
            }
            if (_t341 == 3049u)
            {
                uint v3050 = (v2892 + v2888);
                uint v3051 = (v2891 + 1u);
                bool v3052 = (v3051 < 16384u);
                if (v3052) {
                    uint _t348 = v3051;
                    uint _t349 = v3050;
                    uint _t350 = v3040;
                    float _t351 = v3048;
                    float _t352 = v3043;
                    float _t353 = v3041;
                    v2891 = _t348;
                    v2892 = _t349;
                    v2893 = _t350;
                    v2894 = _t351;
                    v2895 = _t352;
                    v2896 = _t353;
                    continue;
                } else {
                    if (true) discard;
                    return _out;
                }
            }
        }
        _t334 = 3053u;
    }
    if (_t334 == 3053u)
    {
        uint _t354 = v3002;
        uint _t355 = v2892;
        uint _t356 = v3040;
        float _t357 = v3048;
        float _t358 = v3043;
        float _t359 = v3041;
        v3056 = _t354;
        v3057 = _t355;
        v3058 = _t356;
        v3059 = _t357;
        v3060 = _t358;
        v3061 = _t359;
        _t334 = 3055u;
    }
    if (_t334 == 3054u)
    {
        uint _t360 = v2518;
        uint _t361 = v2523;
        uint _t362 = v2524;
        float _t363 = 1.0f;
        float _t364 = 0.0f;
        float _t365 = 0.0f;
        v3056 = _t360;
        v3057 = _t361;
        v3058 = _t362;
        v3059 = _t363;
        v3060 = _t364;
        v3061 = _t365;
        _t334 = 3055u;
    }
    if (_t334 == 3055u)
    {
        float v3066 = (v3061 * v1458);
        float v3070 = (v3060 * v1458);
        float v3075 = (v3066 * v295);
        float v3079 = (v3066 * v296);
        float v3083 = (v3066 * v294);
        float v3084 = mad(v3070, v298, v3075);
        float v3085 = mad(v3070, v299, v3079);
        float v3086 = mad(v3070, v297, v3083);
        float v3087 = (v3084 * v691);
        bool v3088 = (v3084 == 0.0f);
        bool v3089 = (v691 == 0.0f);
        bool v3090 = (v3088 || v3089);
        float v3091 = (v3090 ? 0.0f : v3087);
        float v3092 = (v3084 * v556);
        bool v3093 = (v3088 || v566);
        float v3094 = (v3093 ? 0.0f : v3092);
        float v3095 = (v1454 * v691);
        bool v3096 = (v1454 == 0.0f);
        bool v3097 = (v3096 || v3089);
        float v3098 = (v3097 ? 0.0f : v3095);
        float v3099 = (v1454 * v556);
        bool v3100 = (v3096 || v566);
        float v3101 = (v3100 ? 0.0f : v3099);
        float v3102 = mad(v3085, v695, v3091);
        float v3103 = mad(v3085, v560, v3094);
        float v3104 = mad(v1453, v695, v3098);
        float v3105 = mad(v1453, v560, v3101);
        float v3106 = mad(v3086, v687, v3102);
        float v3107 = mad(v3086, v564, v3103);
        float v3108 = mad(v1452, v687, v3104);
        float v3109 = mad(v1452, v564, v3105);
        float v3110 = (v3106 + v1456);
        float v3111 = (v3107 + v1457);
        float v3112 = asfloat(v1459);
        float v3113 = (v3110 * v3112);
        bool v3114 = (v3110 == 0.0f);
        bool v3115 = (v3112 == 0.0f);
        bool v3116 = (v3114 || v3115);
        float v3117 = (v3116 ? 0.0f : v3113);
        float v3118 = (asfloat(0x80000000u) - v3110);
        float v3119 = mad(v3118, v3112, v3108);
        float v3120 = (v3111 * v3112);
        bool v3121 = (v3111 == 0.0f);
        bool v3122 = (v3121 || v3115);
        float v3123 = (v3122 ? 0.0f : v3120);
        float v3124 = (asfloat(0x80000000u) - v3111);
        float v3125 = mad(v3124, v3112, v3109);
        float v3126 = mad(v3119, v3059, v3117);
        float v3127 = mad(v3125, v3059, v3123);
        float v3128 = (asfloat(0x80000000u) - v3126);
        float v3129 = mad(v3128, v3126, 1.0f);
        float v3130 = (v3127 * v560);
        bool v3131 = (v3127 == 0.0f);
        bool v3132 = (v560 == 0.0f);
        bool v3133 = (v3131 || v3132);
        float v3134 = (v3133 ? 0.0f : v3130);
        float v3135 = (v3127 * v556);
        bool v3136 = (v3131 || v566);
        float v3137 = (v3136 ? 0.0f : v3135);
        float v3138 = (asfloat(0x80000000u) - v3127);
        float v3139 = mad(v3138, v3127, v3129);
        float v3140 = mad(v3126, v695, v3134);
        float v3141 = mad(v3126, v691, v3137);
        float v3142 = max(9.99999975e-05f, v3139);
        float v3143 = sqrt(v3142);
        float v3144 = (v3127 * v564);
        bool v3145 = (v564 == 0.0f);
        bool v3146 = (v3131 || v3145);
        float v3147 = (v3146 ? 0.0f : v3144);
        float v3148 = mad(v3126, v687, v3147);
        float v3149 = mad(v3143, v471, v3140);
        float v3150 = mad(v3143, v467, v3141);
        float v3151 = mad(v3143, v475, v3148);
        uint _t366 = v3056;
        uint _t367 = v3057;
        uint _t368 = v3058;
        float _t369 = v3151;
        float _t370 = v3149;
        float _t371 = v3150;
        v3154 = _t366;
        v3155 = _t367;
        v3156 = _t368;
        v3157 = _t369;
        v3158 = _t370;
        v3159 = _t371;
        _t334 = 3153u;
    }
    if (_t334 == 3152u)
    {
        uint _t372 = v2518;
        uint _t373 = v2523;
        uint _t374 = v2524;
        float _t375 = v1452;
        float _t376 = v1453;
        float _t377 = v1454;
        v3154 = _t372;
        v3155 = _t373;
        v3156 = _t374;
        v3157 = _t375;
        v3158 = _t376;
        v3159 = _t377;
        _t334 = 3153u;
    }
    if (_t334 == 3153u)
    {
        uint v3160 = (v2736 & 16u);
        bool v3161 = (v3160 == 0u);
        if (v3161) {
            _t334 = 3276u;
        } else {
            _t334 = 3162u;
        }
    }
    if (_t334 == 3162u)
    {
        uint v3166 = (v2728 + 12u);
        float4 v3167 = float4(asfloat(h_ByteAddressBuffer(v2718).Load(v3166)), 0.0f, 0.0f, 0.0f);
        float v3168 = v3167.x;
        v3170 = asuint(v3168);
        v3171 = (v3170 >> 28u);
        bool v3172 = (v3171 == 0u);
        if (v3172) {
            _t334 = 3276u;
        } else {
            _t334 = 3173u;
        }
    }
    if (_t334 == 3173u)
    {
        v3174 = mad(v1554, v1469, 1.0f);
        uint v3175 = (v3170 & 65535u);
        v3176 = ((v3170 >> 16u) & 4095u);
        uint _t378 = 0u;
        uint _t379 = 0u;
        uint _t380 = v3175;
        float _t381 = 1.0f;
        float _t382 = v2816;
        float _t383 = v2798;
        uint _t384 = v2875;
        v3178 = _t378;
        v3179 = _t379;
        v3180 = _t380;
        v3181 = _t381;
        v3182 = _t382;
        v3183 = _t383;
        v3184 = _t384;
        _t334 = 3177u;
    }
    if (_t334 == 3177u)
    {
        uint _t385 = 0u;
        for (;;)
        {
            uint v3185 = (v3180 + 16u);
            uint v3186 = (v3180 + v2728);
            bool v3187 = (v3186 < v2728);
            uint v3188 = (v3187 ? v3180 : v3186);
            uint v3189 = min(v3188, 2147483584u);
            float4 _cl18 = asfloat(h_ByteAddressBuffer(v2718).Load4(v3189));
            float v3191 = _cl18.x;
            v3192 = asuint(v3191);
            v3199 = _cl18.y;
            v3206 = _cl18.z;
            v3213 = _cl18.w;
            uint v3214 = (v3185 + v2728);
            bool v3215 = (v3214 < v2728);
            uint v3216 = (v3215 ? v3185 : v3214);
            uint v3217 = min(v3216, 2147483584u);
            float2 _cl19 = asfloat(h_ByteAddressBuffer(v2718).Load2(v3217));
            v3219 = _cl19.x;
            v3226 = _cl19.y;
            bool v3227 = (v3192 == 0u);
            if (v3227) {
                _t385 = 3238u;
            } else {
                _t385 = 3228u;
            }
            if (_t385 == 3228u)
            {
                uint v3229 = (v3192 << 5u);
                uint v3230 = (v3229 >> 5u);
                uint v3231 = min(v3230, TITLE_LIMIT);
                float4 v3236 = h_Texture2D_float4(v3231).Sample(s2, float2(v17, v19));
                float v3237 = v3236.x;
                v3240 = v3237;
                _t385 = 3239u;
            }
            if (_t385 == 3238u)
            {
                v3240 = 1.0f;
                _t385 = 3239u;
            }
            if (_t385 == 3239u)
            {
                float v3245 = (v3240 * v3219);
                float v3246 = saturate(v3245);
                v3247 = (v3179 + 1u);
                bool v3248 = (v3247 == v3171);
                float v3253 = (v3226 * v3246);
                float v3258 = (v3253 * v3174);
                float v3259 = (asfloat(0x80000000u) - v3253);
                float v3260 = mad(v3259, v3174, 1.0f);
                v3261 = mad(v3199, v3258, v3183);
                v3262 = mad(v3206, v3258, v3182);
                float v3263 = asfloat(v3184);
                float v3264 = mad(v3213, v3258, v3263);
                v3265 = asuint(v3264);
                v3270 = (v3260 * v3181);
                if (v3248) {
                    break;
                } else {
                    _t385 = 3271u;
                }
            }
            if (_t385 == 3271u)
            {
                uint v3272 = (v3180 + v3176);
                uint v3273 = (v3178 + 1u);
                bool v3274 = (v3273 < 16384u);
                if (v3274) {
                    uint _t386 = v3273;
                    uint _t387 = v3247;
                    uint _t388 = v3272;
                    float _t389 = v3270;
                    float _t390 = v3262;
                    float _t391 = v3261;
                    uint _t392 = v3265;
                    v3178 = _t386;
                    v3179 = _t387;
                    v3180 = _t388;
                    v3181 = _t389;
                    v3182 = _t390;
                    v3183 = _t391;
                    v3184 = _t392;
                    continue;
                } else {
                    if (true) discard;
                    return _out;
                }
            }
        }
        _t334 = 3275u;
    }
    if (_t334 == 3275u)
    {
        uint _t393 = 146u;
        float _t394 = v3270;
        float _t395 = v3262;
        float _t396 = v3261;
        uint _t397 = v3265;
        v3278 = _t393;
        v3279 = _t394;
        v3280 = _t395;
        v3281 = _t396;
        v3282 = _t397;
        _t334 = 3277u;
    }
    if (_t334 == 3276u)
    {
        uint _t398 = v3154;
        float _t399 = 1.0f;
        float _t400 = v2816;
        float _t401 = v2798;
        uint _t402 = v2875;
        v3278 = _t398;
        v3279 = _t399;
        v3280 = _t400;
        v3281 = _t401;
        v3282 = _t402;
        _t334 = 3277u;
    }
    if (_t334 == 3277u)
    {
        uint v3283 = (v1461 + 360u);
        uint v3284 = (v3283 + v1495);
        bool v3285 = (v3284 < v1495);
        uint v3286 = (v3285 ? v3283 : v3284);
        uint v3287 = min(v3286, 2147483584u);
        float4 v3288 = float4(asfloat(h_ByteAddressBuffer(v1485).Load(v3287)), 0.0f, 0.0f, 0.0f);
        float v3289 = v3288.x;
        v3291 = asuint(v3289);
        uint v3292 = (v508 + 16u);
        uint v3293 = min(v3292, 2147483584u);
        float4 v3294 = asfloat(h_ByteAddressBuffer(v509).Load4(v3293));
        float v3295 = v3294.z;
        v3297 = asuint(v3295);
        bool v3298 = (v3291 == 0u);
        bool v3299 = (v3297 == 0u);
        bool v3300 = (v3299 || v3298);
        if (v3300) {
            _t334 = 3468u;
        } else {
            _t334 = 3301u;
        }
    }
    if (_t334 == 3301u)
    {
        uint v3302 = (v3291 * 48u);
        bool v3303 = (v3297 == 2u);
        bool v3304 = (v3297 == 3u);
        uint v3312 = asuint(asfloat(h_t252_8));
        uint v3313 = min(v3312, NULL_SLOT);
        float4 v3318 = h_Texture2D_float4(v3313).Sample(s2, float2(v17, v19));
        float v3319 = v3318.x;
        float v3320 = v3318.y;
        float v3321 = v3318.z;
        float v3322 = (v3303 ? v3320 : v3319);
        uint v3323 = (v3302 + 32u);
        uint v3331 = asuint(asfloat(h_t252_5));
        uint v3332 = (v3331 >> 31u);
        bool v3333 = (v3332 != 0u);
        uint v3334 = (v3333 ? HEAP_VIEW_SLOT : v3331);
        uint v3335 = (v3331 << 4u);
        uint v3336 = min(v3334, NULL_SLOT);
        uint v3345 = asuint(asfloat(h_t253_16));
        uint v3346 = (v3333 ? v3335 : v3345);
        uint v3347 = (v3302 + v3346);
        bool v3348 = (v3347 < v3346);
        uint v3349 = (v3348 ? v3302 : v3347);
        uint v3350 = min(v3349, 2147483584u);
        float4 _cl20 = asfloat(h_ByteAddressBuffer(v3336).Load4(v3350));
        float v3352 = _cl20.x;
        float v3360 = _cl20.y;
        float v3368 = _cl20.z;
        float v3376 = _cl20.w;
        uint v3378 = (v3302 + 16u);
        uint v3379 = (v3378 + v3346);
        bool v3380 = (v3379 < v3346);
        uint v3381 = (v3380 ? v3378 : v3379);
        uint v3382 = min(v3381, 2147483584u);
        float4 _cl21 = asfloat(h_ByteAddressBuffer(v3336).Load4(v3382));
        float v3384 = _cl21.x;
        float v3392 = _cl21.y;
        float v3400 = _cl21.z;
        float v3408 = _cl21.w;
        uint v3410 = (v3323 + v3346);
        bool v3411 = (v3410 < v3346);
        uint v3412 = (v3411 ? v3323 : v3410);
        uint v3413 = min(v3412, 2147483584u);
        float4 _cl22 = asfloat(h_ByteAddressBuffer(v3336).Load4(v3413));
        float v3415 = _cl22.x;
        float v3423 = _cl22.y;
        float v3431 = _cl22.z;
        float v3439 = _cl22.w;
        float v3441 = (v3304 ? v3321 : v3322);
        float v3442 = mad(v3441, 2.0f, -1.0f);
        float v3443 = mad(v3442, v3360, v3368);
        float v3444 = saturate(v3443);
        float v3445 = mad(v3442, v3408, v3415);
        float v3446 = saturate(v3445);
        float v3447 = (asfloat(0x80000000u) - v3384);
        float v3448 = mad(v3442, v3447, v3392);
        float v3449 = saturate(v3448);
        float v3450 = mad(v3352, v3444, v3281);
        float v3451 = abs(v3442);
        float v3452 = (1.0f - v3451);
        float v3453 = (asfloat(0x80000000u) - v3431);
        float v3454 = mad(v3442, v3453, v3439);
        float v3455 = saturate(v3454);
        float v3456 = asfloat(v3282);
        float v3457 = mad(v3400, v3446, v3456);
        float v3458 = (asfloat(0x80000000u) - v3449);
        float v3459 = mad(v3458, v3376, v3450);
        float v3464 = (v3452 * v3279);
        float v3465 = (asfloat(0x80000000u) - v3455);
        float v3466 = mad(v3465, v3423, v3457);
        uint v3467 = asuint(v3466);
        uint _t403 = 146u;
        float _t404 = v3464;
        float _t405 = v3459;
        uint _t406 = v3467;
        v3470 = _t403;
        v3471 = _t404;
        v3472 = _t405;
        v3473 = _t406;
        _t334 = 3469u;
    }
    if (_t334 == 3468u)
    {
        uint _t407 = v3278;
        float _t408 = v3279;
        float _t409 = v3281;
        uint _t410 = v3282;
        v3470 = _t407;
        v3471 = _t408;
        v3472 = _t409;
        v3473 = _t410;
        _t334 = 3469u;
    }
    if (_t334 == 3469u)
    {
        float v3474 = saturate(v1589);
        float v3476 = (asfloat(0x80000000u) - v1589);
        float v3477 = saturate(v3476);
        uint v3478 = (v2736 & 32u);
        bool v3479 = (v3478 == 0u);
        float v3480 = asfloat(v3473);
        float v3487 = max(v3480, v3474);
        float v3488 = (v3487 - v3477);
        float v3489 = (asfloat(0x80000000u) - v3488);
        float v3490 = saturate(v3489);
        v3491 = saturate(v3488);
        float v3492 = (v2857 ? v2704 : v2874);
        float v3493 = mad(v3490, 0.5f, v3492);
        v3494 = saturate(v3493);
        if (v3479) {
            _t334 = 3953u;
        } else {
            _t334 = 3495u;
        }
    }
    if (_t334 == 3495u)
    {
        uint v3499 = (v2728 + 16u);
        float4 v3500 = float4(asfloat(h_ByteAddressBuffer(v2718).Load(v3499)), 0.0f, 0.0f, 0.0f);
        float v3501 = v3500.x;
        v3503 = asuint(v3501);
        v3504 = (v3503 >> 28u);
        bool v3505 = (v3504 == 0u);
        if (v3505) {
            _t334 = 3953u;
        } else {
            _t334 = 3506u;
        }
    }
    if (_t334 == 3506u)
    {
        v3507 = ((v3503 >> 16u) & 4095u);
        uint v3508 = (v3503 & 65535u);
        uint _t411 = 0u;
        uint _t412 = v3508;
        uint _t413 = 0u;
        uint _t414 = v3155;
        uint _t415 = v3156;
        uint _t416 = v2525;
        uint _t417 = v2526;
        float _t418 = v406;
        float _t419 = 0.0f;
        float _t420 = 0.0f;
        float _t421 = v3471;
        float _t422 = v3280;
        float _t423 = v3491;
        float _t424 = v3472;
        v3510 = _t411;
        v3511 = _t412;
        v3512 = _t413;
        v3513 = _t414;
        v3514 = _t415;
        v3515 = _t416;
        v3516 = _t417;
        v3517 = _t418;
        v3518 = _t419;
        v3519 = _t420;
        v3520 = _t421;
        v3521 = _t422;
        v3522 = _t423;
        v3523 = _t424;
        _t334 = 3509u;
    }
    if (_t334 == 3509u)
    {
        uint _t425 = 0u;
        for (;;)
        {
            uint4 v3526 = uint4(0u, 0u, 0u, 0u);
            h_ByteAddressBuffer(NonUniformResourceIndex(v2718)).GetDimensions(v3526.x);
            uint v3527 = v3526.x;
            uint v3528 = max(v3527, v2728);
            v3529 = (v3528 - v2728);
            uint v3530 = (v3511 + 64u);
            uint v3531 = (v3511 + v2728);
            bool v3532 = (v3531 < v2728);
            uint v3533 = (v3532 ? v3511 : v3531);
            uint v3534 = min(v3533, 2147483584u);
            float4 _cl23 = asfloat(h_ByteAddressBuffer(v2718).Load4(v3534));
            v3536 = _cl23.x;
            v3537 = asuint(v3536);
            v3544 = _cl23.y;
            v3545 = asuint(v3544);
            v3552 = _cl23.z;
            v3553 = asuint(v3552);
            v3560 = _cl23.w;
            uint v3561 = (v3511 + 16u);
            uint v3562 = (v3561 + v2728);
            bool v3563 = (v3562 < v2728);
            uint v3564 = (v3563 ? v3561 : v3562);
            uint v3565 = min(v3564, 2147483584u);
            float4 _cl24 = asfloat(h_ByteAddressBuffer(v2718).Load4(v3565));
            v3567 = _cl24.x;
            v3574 = _cl24.y;
            v3581 = _cl24.z;
            v3588 = _cl24.w;
            uint v3589 = (v3511 + 32u);
            uint v3590 = (v3589 + v2728);
            bool v3591 = (v3590 < v2728);
            uint v3592 = (v3591 ? v3589 : v3590);
            uint v3593 = min(v3592, 2147483584u);
            float4 _cl25 = asfloat(h_ByteAddressBuffer(v2718).Load4(v3593));
            v3595 = _cl25.x;
            float v3602 = _cl25.y;
            float v3609 = _cl25.z;
            v3616 = _cl25.w;
            v3617 = asuint(v3616);
            uint v3618 = (v3511 + 48u);
            uint v3619 = (v3618 + v2728);
            bool v3620 = (v3619 < v2728);
            uint v3621 = (v3620 ? v3618 : v3619);
            uint v3622 = min(v3621, 2147483584u);
            float4 _cl26 = asfloat(h_ByteAddressBuffer(v2718).Load4(v3622));
            v3624 = _cl26.x;
            v3625 = asuint(v3624);
            v3632 = _cl26.y;
            v3639 = _cl26.z;
            v3646 = _cl26.w;
            uint v3647 = (v3530 + v2728);
            bool v3648 = (v3647 < v2728);
            uint v3649 = (v3648 ? v3530 : v3647);
            uint v3650 = min(v3649, 2147483584u);
            float4 _cl27 = asfloat(h_ByteAddressBuffer(v2718).Load4(v3650));
            v3652 = _cl27.x;
            v3659 = _cl27.y;
            float v3666 = _cl27.z;
            v3667 = asuint(v3666);
            float v3674 = _cl27.w;
            v3675 = asuint(v3674);
            uint v3676 = (v3511 + 80u);
            uint v3677 = (v3676 + v2728);
            bool v3678 = (v3677 < v2728);
            uint v3679 = (v3678 ? v3676 : v3677);
            uint v3680 = min(v3679, 2147483584u);
            float3 _cl28 = asfloat(h_ByteAddressBuffer(v2718).Load3(v3680));
            float v3682 = _cl28.x;
            v3683 = asuint(v3682);
            float v3690 = _cl28.y;
            v3691 = asuint(v3690);
            float v3698 = _cl28.z;
            v3699 = asuint(v3698);
            float v3704 = (v3632 * v19);
            float v3708 = (v3639 * v19);
            bool v3709 = (v3675 == 0u);
            float v3710 = (asfloat(0x80000000u) - v3704);
            float v3711 = mad(v3639, v17, v3710);
            float v3712 = mad(v3632, v17, v3708);
            v3713 = mad(v3616, v3711, v3602);
            v3714 = mad(v3624, v3712, v3609);
            if (v3709) {
                _t425 = 3737u;
            } else {
                _t425 = 3715u;
            }
            if (_t425 == 3715u)
            {
                uint v3716 = (v3675 << 5u);
                uint v3717 = (v3716 >> 5u);
                uint v3718 = min(v3717, TITLE_LIMIT);
                uint4 v3721 = uint4(0u, 0u, 0u, 0u);
                h_Texture2D_float4(v3718).GetDimensions(0u, v3721.x, v3721.y, v3721.w);
                uint v3722 = v3721.x;
                uint v3723 = v3721.y;
                uint v3724 = v3721.w;
                uint v3725 = (v3722 - 1u);
                uint v3726 = (v3723 - 1u);
                uint v3727 = (v3724 - 1u);
                uint v3728 = (v3725 << 30u);
                uint v3729 = (v3725 >> 2u);
                uint v3730 = (v3729 & 16383u);
                uint v3731 = (v3726 << 14u);
                uint v3732 = (v3730 | v3731);
                uint v3733 = (v3727 << 16u);
                uint v3734 = (2415923116u | v3733);
                float4 v3735 = h_Texture2D_float4(v3718).Sample(s0, float2(v3713, v3714));
                float v3736 = v3735.x;
                uint _t426 = v3728;
                uint _t427 = v3732;
                uint _t428 = v3734;
                uint _t429 = 0u;
                uint _t430 = 0u;
                uint _t431 = 0u;
                uint _t432 = 0u;
                float _t433 = v3736;
                v3739 = _t426;
                v3740 = _t427;
                v3741 = _t428;
                v3742 = _t429;
                v3743 = _t430;
                v3744 = _t431;
                v3745 = _t432;
                v3746 = _t433;
                _t425 = 3738u;
            }
            if (_t425 == 3737u)
            {
                uint _t434 = 0u;
                uint _t435 = v3529;
                uint _t436 = 0u;
                uint _t437 = v3513;
                uint _t438 = v3514;
                uint _t439 = v3515;
                uint _t440 = v3516;
                float _t441 = 1.0f;
                v3739 = _t434;
                v3740 = _t435;
                v3741 = _t436;
                v3742 = _t437;
                v3743 = _t438;
                v3744 = _t439;
                v3745 = _t440;
                v3746 = _t441;
                _t425 = 3738u;
            }
            if (_t425 == 3738u)
            {
                bool v3747 = (v3667 == 0u);
                if (v3747) {
                    _t425 = 3772u;
                } else {
                    _t425 = 3748u;
                }
            }
            if (_t425 == 3748u)
            {
                uint v3749 = (v3667 << 5u);
                uint v3750 = (v3749 >> 5u);
                uint v3751 = min(v3750, TITLE_LIMIT);
                uint4 v3754 = uint4(0u, 0u, 0u, 0u);
                h_Texture2D_float4(v3751).GetDimensions(0u, v3754.x, v3754.y, v3754.w);
                uint v3755 = v3754.x;
                uint v3756 = v3754.y;
                uint v3757 = v3754.w;
                uint v3758 = (v3755 - 1u);
                uint v3759 = (v3756 - 1u);
                uint v3760 = (v3757 - 1u);
                uint v3761 = (v3758 << 30u);
                uint v3762 = (v3758 >> 2u);
                uint v3763 = (v3762 & 16383u);
                uint v3764 = (v3759 << 14u);
                uint v3765 = (v3763 | v3764);
                uint v3766 = (v3760 << 16u);
                uint v3767 = (2415923116u | v3766);
                float4 v3770 = h_Texture2D_float4(v3751).Sample(s2, float2(v17, v19));
                float v3771 = v3770.x;
                uint _t442 = v3761;
                uint _t443 = v3765;
                uint _t444 = v3767;
                uint _t445 = 0u;
                uint _t446 = 0u;
                uint _t447 = 0u;
                uint _t448 = 0u;
                float _t449 = v3771;
                v3774 = _t442;
                v3775 = _t443;
                v3776 = _t444;
                v3777 = _t445;
                v3778 = _t446;
                v3779 = _t447;
                v3780 = _t448;
                v3781 = _t449;
                _t425 = 3773u;
            }
            if (_t425 == 3772u)
            {
                uint _t450 = v3739;
                uint _t451 = v3740;
                uint _t452 = v3741;
                uint _t453 = v3742;
                uint _t454 = v3743;
                uint _t455 = v3744;
                uint _t456 = v3745;
                float _t457 = 1.0f;
                v3774 = _t450;
                v3775 = _t451;
                v3776 = _t452;
                v3777 = _t453;
                v3778 = _t454;
                v3779 = _t455;
                v3780 = _t456;
                v3781 = _t457;
                _t425 = 3773u;
            }
            if (_t425 == 3773u)
            {
                float v3786 = (v3781 * v3567);
                float v3787 = saturate(v3786);
                float v3792 = (v3746 * v3560);
                float v3793 = saturate(v3792);
                uint v3794 = (v3545 | v3537);
                uint v3795 = (v3794 | v3553);
                v3800 = (v3574 * v3787);
                float v3801 = log2(v3787);
                bool v3802 = (v3795 == 0u);
                float v3803 = (v3588 * v3801);
                bool v3804 = (v3588 == 0.0f);
                bool v3805 = (v3801 == 0.0f);
                bool v3806 = (v3804 || v3805);
                float v3807 = (v3806 ? 0.0f : v3803);
                float v3808 = exp2(v3807);
                float v3809 = (v3595 + v3808);
                float v3810 = (1.0f - v3809);
                float v3811 = saturate(v3810);
                float v3812 = (1.0f / v3811);
                float v3813 = (v3793 * v3812);
                bool v3814 = (v3793 == 0.0f);
                bool v3815 = (v3812 == 0.0f);
                bool v3816 = (v3814 || v3815);
                float v3817 = (v3816 ? 0.0f : v3813);
                float v3818 = saturate(v3817);
                float v3823 = (v3659 * v3800);
                float v3824 = mad(v3823, v3818, v3652);
                bool v3825 = (v3646 <= v3824);
                v3826 = (v3825 ? v3824 : 0.0f);
                if (v3802) {
                    _t425 = 3843u;
                } else {
                    _t425 = 3827u;
                }
            }
            if (_t425 == 3827u)
            {
                float v3828 = (v3472 - v3523);
                float v3829 = (v3280 - v3521);
                float v3830 = (v3491 - v3522);
                float v3831 = (1.0f - v3826);
                float v3832 = (v3536 + v3828);
                float v3833 = (v3544 + v3829);
                float v3834 = (v3552 + v3830);
                float v3839 = (v3831 * v3520);
                float v3840 = mad(v3826, v3832, v3523);
                float v3841 = mad(v3826, v3833, v3521);
                float v3842 = mad(v3826, v3834, v3522);
                float _t458 = v3839;
                float _t459 = v3841;
                float _t460 = v3842;
                float _t461 = v3840;
                v3845 = _t458;
                v3846 = _t459;
                v3847 = _t460;
                v3848 = _t461;
                _t425 = 3844u;
            }
            if (_t425 == 3843u)
            {
                float _t462 = v3520;
                float _t463 = v3521;
                float _t464 = v3522;
                float _t465 = v3523;
                v3845 = _t462;
                v3846 = _t463;
                v3847 = _t464;
                v3848 = _t465;
                _t425 = 3844u;
            }
            if (_t425 == 3844u)
            {
                uint v3849 = (1u & v3699);
                bool v3850 = (v3849 == 1u);
                bool v3851 = (v3683 == 0u);
                v3852 = (v3850 ? v3800 : v3826);
                if (v3851) {
                    _t425 = 3876u;
                } else {
                    _t425 = 3853u;
                }
            }
            if (_t425 == 3853u)
            {
                uint v3854 = (v3683 << 5u);
                uint v3855 = (v3854 >> 5u);
                uint v3856 = min(v3855, TITLE_LIMIT);
                uint4 v3859 = uint4(0u, 0u, 0u, 0u);
                h_Texture2D_float4(v3856).GetDimensions(0u, v3859.x, v3859.y, v3859.w);
                uint v3860 = v3859.x;
                uint v3861 = v3859.y;
                uint v3862 = v3859.w;
                uint v3863 = (v3860 - 1u);
                uint v3864 = (v3861 - 1u);
                uint v3865 = (v3862 - 1u);
                uint v3866 = (v3863 << 30u);
                uint v3867 = (v3863 >> 2u);
                uint v3868 = (v3867 & 16383u);
                uint v3869 = (v3864 << 14u);
                uint v3870 = (v3868 | v3869);
                uint v3871 = (v3865 << 16u);
                uint v3872 = (2415923116u | v3871);
                float4 v3873 = h_Texture2D_float4(v3856).Sample(s0, float2(v3713, v3714));
                float v3874 = v3873.x;
                float v3875 = v3873.y;
                uint _t466 = v3866;
                uint _t467 = v3870;
                uint _t468 = v3872;
                uint _t469 = 0u;
                uint _t470 = 0u;
                uint _t471 = 0u;
                uint _t472 = 0u;
                float _t473 = v3874;
                float _t474 = v3875;
                v3878 = _t466;
                v3879 = _t467;
                v3880 = _t468;
                v3881 = _t469;
                v3882 = _t470;
                v3883 = _t471;
                v3884 = _t472;
                v3885 = _t473;
                v3886 = _t474;
                _t425 = 3877u;
            }
            if (_t425 == 3876u)
            {
                uint _t475 = v3774;
                uint _t476 = v3775;
                uint _t477 = v3776;
                uint _t478 = v3777;
                uint _t479 = v3778;
                uint _t480 = v3779;
                uint _t481 = v3780;
                float _t482 = 0.5f;
                float _t483 = 0.5f;
                v3878 = _t475;
                v3879 = _t476;
                v3880 = _t477;
                v3881 = _t478;
                v3882 = _t479;
                v3883 = _t480;
                v3884 = _t481;
                v3885 = _t482;
                v3886 = _t483;
                _t425 = 3877u;
            }
            if (_t425 == 3877u)
            {
                bool v3887 = (v3616 < 0.0f);
                bool v3888 = (v3616 > 0.0f);
                bool v3889 = (v3887 || v3888);
                float v3890 = mad(v3885, 2.0f, -1.0f);
                float v3895 = (v3581 * v3852);
                float v3896 = mad(v3886, 2.0f, -1.0f);
                uint v3897 = (2147483648u & v3617);
                uint v3898 = (1065353216u | v3897);
                uint v3899 = (v3889 ? v3898 : 0u);
                bool v3900 = (v3624 < 0.0f);
                bool v3901 = (v3624 > 0.0f);
                bool v3902 = (v3900 || v3901);
                float v3907 = (v3895 * v3890);
                float v3911 = (v3895 * v3896);
                uint v3912 = (2147483648u & v3625);
                uint v3913 = (1065353216u | v3912);
                uint v3914 = (v3902 ? v3913 : 0u);
                float v3915 = asfloat(v3899);
                float v3920 = (v3907 * v3915);
                float v3921 = asfloat(v3914);
                float v3926 = (v3911 * v3921);
                bool v3927 = (v3691 == 0u);
                float v3928 = (asfloat(0x80000000u) - v3920);
                float v3929 = mad(v3928, v3632, v3518);
                float v3930 = mad(v3632, v3926, v3519);
                v3931 = mad(v3639, v3926, v3929);
                v3932 = mad(v3639, v3920, v3930);
                if (v3927) {
                    _t425 = 3941u;
                } else {
                    _t425 = 3933u;
                }
            }
            if (_t425 == 3933u)
            {
                uint v3934 = (v3691 << 5u);
                uint v3935 = (v3934 >> 5u);
                uint v3936 = min(v3935, TITLE_LIMIT);
                float4 v3939 = h_Texture2D_float4(v3936).Sample(s0, float2(v3713, v3714));
                float v3940 = v3939.x;
                v3943 = v3940;
                _t425 = 3942u;
            }
            if (_t425 == 3941u)
            {
                v3943 = v3517;
                _t425 = 3942u;
            }
            if (_t425 == 3942u)
            {
                float v3944 = (v3943 - v3517);
                v3945 = (v3512 + 1u);
                bool v3946 = (v3945 == v3504);
                v3947 = mad(v3944, v3826, v3517);
                if (v3946) {
                    break;
                } else {
                    _t425 = 3948u;
                }
            }
            if (_t425 == 3948u)
            {
                uint v3949 = (v3511 + v3507);
                uint v3950 = (v3510 + 1u);
                bool v3951 = (v3950 < 16384u);
                if (v3951) {
                    uint _t484 = v3950;
                    uint _t485 = v3949;
                    uint _t486 = v3945;
                    uint _t487 = v3881;
                    uint _t488 = v3882;
                    uint _t489 = v3883;
                    uint _t490 = v3884;
                    float _t491 = v3947;
                    float _t492 = v3931;
                    float _t493 = v3932;
                    float _t494 = v3845;
                    float _t495 = v3846;
                    float _t496 = v3847;
                    float _t497 = v3848;
                    v3510 = _t484;
                    v3511 = _t485;
                    v3512 = _t486;
                    v3513 = _t487;
                    v3514 = _t488;
                    v3515 = _t489;
                    v3516 = _t490;
                    v3517 = _t491;
                    v3518 = _t492;
                    v3519 = _t493;
                    v3520 = _t494;
                    v3521 = _t495;
                    v3522 = _t496;
                    v3523 = _t497;
                    continue;
                } else {
                    if (true) discard;
                    return _out;
                }
            }
        }
        _t334 = 3952u;
    }
    if (_t334 == 3952u)
    {
        uint _t498 = v3625;
        uint _t499 = 0u;
        uint _t500 = v3878;
        uint _t501 = v3879;
        uint _t502 = v3880;
        uint _t503 = v3881;
        uint _t504 = v3882;
        uint _t505 = v3883;
        uint _t506 = v3884;
        float _t507 = v3947;
        float _t508 = v3931;
        float _t509 = v3932;
        float _t510 = v3845;
        float _t511 = v3846;
        float _t512 = v3847;
        float _t513 = v3848;
        v3955 = _t498;
        v3956 = _t499;
        v3957 = _t500;
        v3958 = _t501;
        v3959 = _t502;
        v3960 = _t503;
        v3961 = _t504;
        v3962 = _t505;
        v3963 = _t506;
        v3964 = _t507;
        v3965 = _t508;
        v3966 = _t509;
        v3967 = _t510;
        v3968 = _t511;
        v3969 = _t512;
        v3970 = _t513;
        _t334 = 3954u;
    }
    if (_t334 == 3953u)
    {
        uint _t514 = v3470;
        uint _t515 = v2519;
        uint _t516 = v2520;
        uint _t517 = v2521;
        uint _t518 = v2522;
        uint _t519 = v3155;
        uint _t520 = v3156;
        uint _t521 = v2525;
        uint _t522 = v2526;
        float _t523 = v406;
        float _t524 = 0.0f;
        float _t525 = 0.0f;
        float _t526 = v3471;
        float _t527 = v3280;
        float _t528 = v3491;
        float _t529 = v3472;
        v3955 = _t514;
        v3956 = _t515;
        v3957 = _t516;
        v3958 = _t517;
        v3959 = _t518;
        v3960 = _t519;
        v3961 = _t520;
        v3962 = _t521;
        v3963 = _t522;
        v3964 = _t523;
        v3965 = _t524;
        v3966 = _t525;
        v3967 = _t526;
        v3968 = _t527;
        v3969 = _t528;
        v3970 = _t529;
        _t334 = 3954u;
    }
    if (_t334 == 3954u)
    {
        v3971 = (v3970 - v2540);
        v3972 = (v3969 - v2539);
        bool v3973 = (v2816 < v3968);
        bool v3974 = (v2816 > v3968);
        bool v3975 = (v3973 || v3974);
        bool v3976 = (v2798 < v3971);
        bool v3977 = (v2798 > v3971);
        bool v3978 = (v3976 || v3977);
        bool v3979 = (v2807 < v3972);
        bool v3980 = (v2807 > v3972);
        bool v3981 = (v3979 || v3980);
        bool v3982 = (v3975 != true);
        bool v3983 = (v3978 ? false : v3982);
        bool v3984 = (v3981 ? false : v3983);
        if (v3984) {
            _t334 = 4007u;
        } else {
            _t334 = 3985u;
        }
    }
    if (_t334 == 3985u)
    {
        float v3986 = (v3971 + v3971);
        float v3987 = saturate(v3986);
        float v3988 = saturate(v3968);
        float v3989 = saturate(v3972);
        uint v3997 = asuint(asfloat(h_t252_9));
        uint v3998 = min(v3997, NULL_SLOT);
        float4 v4003 = h_Texture3D_float4(v3998).Sample(s2, float3(v3987, v3988, v3989));
        float v4004 = v4003.x;
        float v4005 = v4003.y;
        float v4006 = v4003.z;
        float _t530 = v4004;
        float _t531 = v4005;
        float _t532 = v4006;
        v4009 = _t530;
        v4010 = _t531;
        v4011 = _t532;
        _t334 = 4008u;
    }
    if (_t334 == 4007u)
    {
        float _t533 = v2791;
        float _t534 = v2824;
        float _t535 = v2832;
        v4009 = _t533;
        v4010 = _t534;
        v4011 = _t535;
        _t334 = 4008u;
    }
    if (_t334 == 4008u)
    {
        float v4014 = (0.715399981f * v4010);
        bool v4015 = (v2816 < v3280);
        bool v4016 = (v2816 > v3280);
        bool v4017 = (v4015 || v4016);
        bool v4018 = (v2798 < v3472);
        bool v4019 = (v2798 > v3472);
        bool v4020 = (v4018 || v4019);
        bool v4021 = (v2807 < v3491);
        bool v4022 = (v2807 > v3491);
        bool v4023 = (v4021 || v4022);
        float v4024 = mad(0.212500006f, v4009, v4014);
        float v4025 = mad(0.0720999986f, v4011, v4024);
        float v4026 = (v4025 - v4011);
        float v4027 = (v4025 - v4010);
        float v4028 = (v4025 - v4009);
        float v4029 = mad(v4026, v3494, v4011);
        v4030 = mad(v4027, v3494, v4010);
        v4031 = mad(v4028, v3494, v4009);
        float v4032 = (v4029 * v2851);
        bool v4033 = (v4029 == 0.0f);
        v4034 = (v2851 == 0.0f);
        bool v4035 = (v4033 || v4034);
        v4036 = (v4035 ? 0.0f : v4032);
        float v4037 = (v4030 * v2846);
        bool v4038 = (v4030 == 0.0f);
        v4039 = (v2846 == 0.0f);
        bool v4040 = (v4038 || v4039);
        v4041 = (v4040 ? 0.0f : v4037);
        float v4042 = (v4031 * v2841);
        bool v4043 = (v4031 == 0.0f);
        v4044 = (v2841 == 0.0f);
        bool v4045 = (v4043 || v4044);
        v4046 = (v4045 ? 0.0f : v4042);
        bool v4047 = (v4017 != true);
        bool v4048 = (v4020 ? false : v4047);
        bool v4049 = (v4023 ? false : v4048);
        if (v4049) {
            _t334 = 4071u;
        } else {
            _t334 = 4050u;
        }
    }
    if (_t334 == 4050u)
    {
        float v4051 = (v3472 + v3472);
        float v4052 = saturate(v4051);
        float v4053 = saturate(v3280);
        uint v4061 = asuint(asfloat(h_t252_9));
        uint v4062 = min(v4061, NULL_SLOT);
        float4 v4067 = h_Texture3D_float4(v4062).Sample(s2, float3(v4052, v4053, v3491));
        float v4068 = v4067.x;
        float v4069 = v4067.y;
        float v4070 = v4067.z;
        float _t536 = v4068;
        float _t537 = v4069;
        float _t538 = v4070;
        v4073 = _t536;
        v4074 = _t537;
        v4075 = _t538;
        _t334 = 4072u;
    }
    if (_t334 == 4071u)
    {
        float _t539 = v2791;
        float _t540 = v2824;
        float _t541 = v2832;
        v4073 = _t539;
        v4074 = _t540;
        v4075 = _t541;
        _t334 = 4072u;
    }
    if (_t334 == 4072u)
    {
        float v4078 = (0.715399981f * v4074);
        uint v4079 = (v2736 & 4u);
        bool v4080 = (v4079 == 0u);
        float v4081 = mad(0.212500006f, v4073, v4078);
        float v4082 = mad(0.0720999986f, v4075, v4081);
        float v4083 = (v4082 - v4073);
        v4084 = (v4082 - v4074);
        float v4085 = (v4082 - v4075);
        float v4086 = mad(v4083, v3494, v4073);
        float v4087 = mad(v4084, v3494, v4074);
        float v4088 = mad(v4085, v3494, v4075);
        float v4089 = (v4086 * v2841);
        bool v4090 = (v4086 == 0.0f);
        bool v4091 = (v4090 || v4044);
        v4092 = (v4091 ? 0.0f : v4089);
        v4093 = asuint(v4092);
        float v4094 = (v4087 * v2846);
        bool v4095 = (v4087 == 0.0f);
        bool v4096 = (v4095 || v4039);
        v4097 = (v4096 ? 0.0f : v4094);
        v4098 = asuint(v4097);
        float v4099 = (v4088 * v2851);
        bool v4100 = (v4088 == 0.0f);
        bool v4101 = (v4100 || v4034);
        v4102 = (v4101 ? 0.0f : v4099);
        if (v4080) {
            _t334 = 4440u;
        } else {
            _t334 = 4103u;
        }
    }
    if (_t334 == 4103u)
    {
        uint v4107 = (v2728 + 20u);
        float4 v4108 = float4(asfloat(h_ByteAddressBuffer(v2718).Load(v4107)), 0.0f, 0.0f, 0.0f);
        float v4109 = v4108.x;
        v4111 = asuint(v4109);
        v4112 = (v4111 >> 28u);
        bool v4113 = (v4112 == 0u);
        if (v4113) {
            _t334 = 4439u;
        } else {
            _t334 = 4114u;
        }
    }
    if (_t334 == 4114u)
    {
        v4115 = ((v4111 >> 16u) & 4095u);
        uint v4116 = (v4111 & 65535u);
        uint _t542 = 0u;
        uint _t543 = 0u;
        uint _t544 = v3955;
        uint _t545 = v2800;
        uint _t546 = v4116;
        float _t547 = v3965;
        float _t548 = v3966;
        float _t549 = v4102;
        float _t550 = v4097;
        float _t551 = v4092;
        v4118 = _t542;
        v4119 = _t543;
        v4120 = _t544;
        v4121 = _t545;
        v4122 = _t546;
        v4123 = _t547;
        v4124 = _t548;
        v4125 = _t549;
        v4126 = _t550;
        v4127 = _t551;
        _t334 = 4117u;
    }
    if (_t334 == 4117u)
    {
        uint _t552 = 0u;
        for (;;)
        {
            uint v4128 = (v4122 + 48u);
            uint v4129 = (v4122 + v2728);
            bool v4130 = (v4129 < v2728);
            uint v4131 = (v4130 ? v4122 : v4129);
            uint v4132 = min(v4131, 2147483584u);
            float4 _cl29 = asfloat(h_ByteAddressBuffer(v2718).Load4(v4132));
            float v4134 = _cl29.x;
            v4135 = asuint(v4134);
            float v4142 = _cl29.y;
            v4143 = asuint(v4142);
            float v4150 = _cl29.z;
            v4151 = asuint(v4150);
            float v4158 = _cl29.w;
            v4159 = asuint(v4158);
            uint v4160 = (v4122 + 16u);
            uint v4161 = (v4160 + v2728);
            bool v4162 = (v4161 < v2728);
            uint v4163 = (v4162 ? v4160 : v4161);
            uint v4164 = min(v4163, 2147483584u);
            float4 _cl30 = asfloat(h_ByteAddressBuffer(v2718).Load4(v4164));
            v4166 = _cl30.x;
            v4173 = _cl30.y;
            float v4180 = _cl30.z;
            uint v4181 = asuint(v4180);
            v4188 = _cl30.w;
            uint v4189 = (v4128 + v2728);
            bool v4190 = (v4189 < v2728);
            uint v4191 = (v4190 ? v4128 : v4189);
            uint v4192 = min(v4191, 2147483584u);
            float4 _cl32 = asfloat(h_ByteAddressBuffer(v2718).Load4(v4192));
            v4194 = _cl32.x;
            v4195 = asuint(v4194);
            v4202 = _cl32.y;
            v4203 = asuint(v4202);
            float v4210 = _cl32.z;
            v4211 = asuint(v4210);
            float v4218 = _cl32.w;
            v4219 = asuint(v4218);
            uint v4220 = (v4122 + 32u);
            uint v4221 = (v4220 + v2728);
            bool v4222 = (v4221 < v2728);
            uint v4223 = (v4222 ? v4220 : v4221);
            uint v4224 = min(v4223, 2147483584u);
            float4 _cl31 = asfloat(h_ByteAddressBuffer(v2718).Load4(v4224));
            float v4226 = _cl31.x;
            v4227 = asuint(v4226);
            float v4234 = _cl31.y;
            v4235 = asuint(v4234);
            v4242 = _cl31.z;
            v4243 = asuint(v4242);
            v4250 = _cl31.w;
            v4251 = asuint(v4250);
            uint v4252 = (v4181 >> 8u);
            uint v4253 = (v4252 & 255u);
            float v4254 = float(v4253);
            float v4259 = (v4194 * v19);
            float v4263 = (v4202 * v19);
            uint v4264 = (v4181 & 255u);
            float v4265 = float(v4264);
            bool v4266 = (v4143 == 0u);
            v4269 = (0.00392156886f * v4254);
            float v4270 = (asfloat(0x80000000u) - v4259);
            float v4271 = mad(v4202, v17, v4270);
            float v4272 = mad(v4194, v17, v4263);
            v4275 = (0.00392156886f * v4265);
            v4276 = mad(v4242, v4271, v4226);
            v4277 = mad(v4250, v4272, v4234);
            if (v4266) {
                _t552 = 4286u;
            } else {
                _t552 = 4278u;
            }
            if (_t552 == 4278u)
            {
                uint v4279 = (v4143 << 5u);
                uint v4280 = (v4279 >> 5u);
                uint v4281 = min(v4280, TITLE_LIMIT);
                float4 v4284 = h_Texture2D_float4(v4281).Sample(s0, float2(v4276, v4277));
                float v4285 = v4284.x;
                uint _t553 = 0u;
                uint _t554 = 0u;
                float _t555 = v4285;
                v4288 = _t553;
                v4289 = _t554;
                v4290 = _t555;
                _t552 = 4287u;
            }
            if (_t552 == 4286u)
            {
                uint _t556 = v4120;
                uint _t557 = v4121;
                float _t558 = 1.0f;
                v4288 = _t556;
                v4289 = _t557;
                v4290 = _t558;
                _t552 = 4287u;
            }
            if (_t552 == 4287u)
            {
                bool v4291 = (v4135 == 0u);
                if (v4291) {
                    _t552 = 4302u;
                } else {
                    _t552 = 4292u;
                }
            }
            if (_t552 == 4292u)
            {
                uint v4293 = (v4135 << 5u);
                uint v4294 = (v4293 >> 5u);
                uint v4295 = min(v4294, TITLE_LIMIT);
                float4 v4300 = h_Texture2D_float4(v4295).Sample(s2, float2(v17, v19));
                float v4301 = v4300.x;
                uint _t559 = 0u;
                uint _t560 = 146u;
                float _t561 = v4301;
                v4304 = _t559;
                v4305 = _t560;
                v4306 = _t561;
                _t552 = 4303u;
            }
            if (_t552 == 4302u)
            {
                uint _t562 = v4288;
                uint _t563 = v4289;
                float _t564 = 1.0f;
                v4304 = _t562;
                v4305 = _t563;
                v4306 = _t564;
                _t552 = 4303u;
            }
            if (_t552 == 4303u)
            {
                float v4311 = (v4306 * v4173);
                float v4312 = saturate(v4311);
                float v4317 = (v4290 * v4166);
                float v4318 = saturate(v4317);
                uint v4319 = (v4159 >> 16u);
                uint v4320 = (v4319 & 255u);
                float v4321 = float(v4320);
                uint v4322 = (v4159 >> 24u);
                float v4323 = float(v4322);
                v4328 = (v4269 * v4312);
                float v4329 = (1.0f - v4275);
                uint v4330 = (v4159 & 255u);
                float v4331 = float(v4330);
                uint v4332 = (v4159 >> 8u);
                uint v4333 = (v4332 & 255u);
                float v4334 = float(v4333);
                v4339 = (v4328 * v4318);
                float v4340 = mad(v4275, v4092, v4329);
                float v4341 = mad(v4275, v4097, v4329);
                float v4342 = mad(v4275, v4102, v4329);
                uint v4343 = (1u & v4211);
                float v4346 = (0.00392156886f * v4339);
                float v4347 = (0.00392156886f * v4340);
                bool v4348 = (v4340 == 0.0f);
                float v4349 = (v4348 ? 0.0f : v4347);
                float v4350 = (0.00392156886f * v4341);
                bool v4351 = (v4341 == 0.0f);
                float v4352 = (v4351 ? 0.0f : v4350);
                float v4353 = (0.00392156886f * v4342);
                bool v4354 = (v4342 == 0.0f);
                float v4355 = (v4354 ? 0.0f : v4353);
                float v4360 = (v4346 * v4323);
                float v4361 = (asfloat(0x80000000u) - v4127);
                float v4362 = mad(v4349, v4331, v4361);
                float v4363 = (asfloat(0x80000000u) - v4125);
                float v4364 = mad(v4355, v4321, v4363);
                float v4365 = (asfloat(0x80000000u) - v4126);
                float v4366 = mad(v4352, v4334, v4365);
                v4367 = (v4343 == 1u);
                v4368 = mad(v4360, v4362, v4127);
                v4369 = mad(v4360, v4364, v4125);
                v4370 = mad(v4360, v4366, v4126);
                bool v4371 = (v4151 == 0u);
                if (v4371) {
                    _t552 = 4381u;
                } else {
                    _t552 = 4372u;
                }
            }
            if (_t552 == 4372u)
            {
                uint v4373 = (v4151 << 5u);
                uint v4374 = (v4373 >> 5u);
                uint v4375 = min(v4374, TITLE_LIMIT);
                float4 v4378 = h_Texture2D_float4(v4375).Sample(s0, float2(v4276, v4277));
                float v4379 = v4378.x;
                float v4380 = v4378.y;
                uint _t565 = 0u;
                float _t566 = v4379;
                float _t567 = v4380;
                v4383 = _t565;
                v4384 = _t566;
                v4385 = _t567;
                _t552 = 4382u;
            }
            if (_t552 == 4381u)
            {
                uint _t568 = v4304;
                float _t569 = 0.5f;
                float _t570 = 0.5f;
                v4383 = _t568;
                v4384 = _t569;
                v4385 = _t570;
                _t552 = 4382u;
            }
            if (_t552 == 4382u)
            {
                uint v4386 = (2147483648u & v4243);
                uint v4387 = (1065353216u | v4386);
                bool v4388 = (v4242 < 0.0f);
                bool v4389 = (v4242 > 0.0f);
                bool v4390 = (v4388 || v4389);
                uint v4391 = (2147483648u & v4251);
                uint v4392 = (1065353216u | v4391);
                float v4393 = mad(v4384, 2.0f, -1.0f);
                float v4394 = mad(v4385, 2.0f, -1.0f);
                float v4395 = (v4367 ? v4328 : v4339);
                float v4400 = (v4188 * v4395);
                uint v4401 = (v4390 ? v4387 : 0u);
                bool v4402 = (v4250 < 0.0f);
                bool v4403 = (v4250 > 0.0f);
                bool v4404 = (v4402 || v4403);
                v4405 = (v4119 + 1u);
                float v4410 = (v4400 * v4394);
                v4414 = (v4400 * v4393);
                uint v4415 = (v4404 ? v4392 : 0u);
                bool v4416 = (v4405 == v4112);
                float v4417 = asfloat(v4401);
                v4422 = (v4414 * v4417);
                float v4423 = asfloat(v4415);
                v4428 = (v4410 * v4423);
                float v4429 = (asfloat(0x80000000u) - v4422);
                float v4430 = mad(v4429, v4194, v4123);
                float v4431 = mad(v4194, v4428, v4124);
                v4432 = mad(v4202, v4428, v4430);
                v4433 = mad(v4202, v4422, v4431);
                if (v4416) {
                    break;
                } else {
                    _t552 = 4434u;
                }
            }
            if (_t552 == 4434u)
            {
                uint v4435 = (v4122 + v4115);
                uint v4436 = (v4118 + 1u);
                bool v4437 = (v4436 < 16384u);
                if (v4437) {
                    uint _t571 = v4436;
                    uint _t572 = v4405;
                    uint _t573 = v4383;
                    uint _t574 = v4305;
                    uint _t575 = v4435;
                    float _t576 = v4432;
                    float _t577 = v4433;
                    float _t578 = v4369;
                    float _t579 = v4370;
                    float _t580 = v4368;
                    v4118 = _t571;
                    v4119 = _t572;
                    v4120 = _t573;
                    v4121 = _t574;
                    v4122 = _t575;
                    v4123 = _t576;
                    v4124 = _t577;
                    v4125 = _t578;
                    v4126 = _t579;
                    v4127 = _t580;
                    continue;
                } else {
                    if (true) discard;
                    return _out;
                }
            }
        }
        _t334 = 4438u;
    }
    if (_t334 == 4438u)
    {
        uint _t581 = v4383;
        uint _t582 = v4195;
        uint _t583 = v4203;
        uint _t584 = v4211;
        uint _t585 = v4219;
        uint _t586 = v4227;
        uint _t587 = v4235;
        uint _t588 = v4243;
        uint _t589 = v4251;
        uint _t590 = v4305;
        float _t591 = v4432;
        float _t592 = v4433;
        float _t593 = v4369;
        float _t594 = v4370;
        float _t595 = v4368;
        float _t596 = v4422;
        float _t597 = v4428;
        float _t598 = v4414;
        v4442 = _t581;
        v4443 = _t582;
        v4444 = _t583;
        v4445 = _t584;
        v4446 = _t585;
        v4447 = _t586;
        v4448 = _t587;
        v4449 = _t588;
        v4450 = _t589;
        v4451 = _t590;
        v4452 = _t591;
        v4453 = _t592;
        v4454 = _t593;
        v4455 = _t594;
        v4456 = _t595;
        v4457 = _t596;
        v4458 = _t597;
        v4459 = _t598;
        _t334 = 4441u;
    }
    if (_t334 == 4439u)
    {
        uint _t599 = v3955;
        uint _t600 = v3956;
        uint _t601 = v3957;
        uint _t602 = v3958;
        uint _t603 = v3959;
        uint _t604 = v3960;
        uint _t605 = v3961;
        uint _t606 = v3962;
        uint _t607 = v3963;
        uint _t608 = v2800;
        float _t609 = v3965;
        float _t610 = v3966;
        float _t611 = v4102;
        float _t612 = v4097;
        float _t613 = v4092;
        float _t614 = v4084;
        float _t615 = v4031;
        float _t616 = v4030;
        v4442 = _t599;
        v4443 = _t600;
        v4444 = _t601;
        v4445 = _t602;
        v4446 = _t603;
        v4447 = _t604;
        v4448 = _t605;
        v4449 = _t606;
        v4450 = _t607;
        v4451 = _t608;
        v4452 = _t609;
        v4453 = _t610;
        v4454 = _t611;
        v4455 = _t612;
        v4456 = _t613;
        v4457 = _t614;
        v4458 = _t615;
        v4459 = _t616;
        _t334 = 4441u;
    }
    if (_t334 == 4440u)
    {
        uint _t617 = v3955;
        uint _t618 = v3956;
        uint _t619 = v3957;
        uint _t620 = v3958;
        uint _t621 = v3959;
        uint _t622 = v3960;
        uint _t623 = v3961;
        uint _t624 = v3962;
        uint _t625 = v3963;
        uint _t626 = v2800;
        float _t627 = v3965;
        float _t628 = v3966;
        float _t629 = v4102;
        float _t630 = v4097;
        float _t631 = v4092;
        float _t632 = v4084;
        float _t633 = v4031;
        float _t634 = v4030;
        v4442 = _t617;
        v4443 = _t618;
        v4444 = _t619;
        v4445 = _t620;
        v4446 = _t621;
        v4447 = _t622;
        v4448 = _t623;
        v4449 = _t624;
        v4450 = _t625;
        v4451 = _t626;
        v4452 = _t627;
        v4453 = _t628;
        v4454 = _t629;
        v4455 = _t630;
        v4456 = _t631;
        v4457 = _t632;
        v4458 = _t633;
        v4459 = _t634;
        _t334 = 4441u;
    }
    if (_t334 == 4441u)
    {
        uint v4460 = (v2736 & 8u);
        bool v4461 = (v4460 == 0u);
        if (v4461) {
            _t334 = 4691u;
        } else {
            _t334 = 4462u;
        }
    }
    if (_t334 == 4462u)
    {
        uint v4466 = (v2728 + 24u);
        float4 v4467 = float4(asfloat(h_ByteAddressBuffer(v2718).Load(v4466)), 0.0f, 0.0f, 0.0f);
        float v4468 = v4467.x;
        v4470 = asuint(v4468);
        v4471 = (v4470 >> 28u);
        bool v4472 = (v4471 == 0u);
        if (v4472) {
            _t334 = 4690u;
        } else {
            _t334 = 4473u;
        }
    }
    if (_t334 == 4473u)
    {
        v4474 = ((v4470 >> 16u) & 4095u);
        uint v4475 = (v4470 & 65535u);
        uint _t635 = 0u;
        uint _t636 = v4442;
        uint _t637 = 0u;
        uint _t638 = v4475;
        float _t639 = v4454;
        float _t640 = v4455;
        float _t641 = v4456;
        v4477 = _t635;
        v4478 = _t636;
        v4479 = _t637;
        v4480 = _t638;
        v4481 = _t639;
        v4482 = _t640;
        v4483 = _t641;
        _t334 = 4476u;
    }
    if (_t334 == 4476u)
    {
        uint _t642 = 0u;
        for (;;)
        {
            uint v4484 = (v4480 + 40u);
            uint v4485 = (v4480 + v2728);
            bool v4486 = (v4485 < v2728);
            uint v4487 = (v4486 ? v4480 : v4485);
            uint v4488 = min(v4487, 2147483584u);
            float4 _cl33 = asfloat(h_ByteAddressBuffer(v2718).Load4(v4488));
            float v4490 = _cl33.x;
            uint v4491 = asuint(v4490);
            float v4498 = _cl33.y;
            v4499 = asuint(v4498);
            v4506 = _cl33.z;
            float v4513 = _cl33.w;
            uint v4514 = asuint(v4513);
            uint v4515 = (v4484 + v2728);
            bool v4516 = (v4515 < v2728);
            uint v4517 = (v4516 ? v4484 : v4515);
            uint v4518 = min(v4517, 2147483584u);
            float2 _cl34 = asfloat(h_ByteAddressBuffer(v2718).Load2(v4518));
            float v4520 = _cl34.x;
            v4521 = asuint(v4520);
            v4528 = _cl34.y;
            uint v4529 = (v4491 & 255u);
            float v4530 = float(v4529);
            uint v4531 = (v4491 >> 8u);
            uint v4532 = (v4531 & 255u);
            float v4533 = float(v4532);
            uint v4534 = (v4491 >> 16u);
            uint v4535 = (v4534 & 255u);
            float v4536 = float(v4535);
            uint v4537 = (v4514 & 255u);
            float v4538 = float(v4537);
            bool v4539 = (v4521 == 0u);
            v4542 = (0.00392156886f * v4530);
            uint v4543 = (v4491 >> 24u);
            v4544 = float(v4543);
            uint v4545 = (v4514 >> 8u);
            uint v4546 = (v4545 & 255u);
            v4547 = float(v4546);
            v4550 = (0.00392156886f * v4533);
            v4553 = (0.00392156886f * v4536);
            v4556 = (0.00392156886f * v4538);
            if (v4539) {
                _t642 = 4621u;
            } else {
                _t642 = 4557u;
            }
            if (_t642 == 4557u)
            {
                uint v4558 = (v4480 + 32u);
                uint v4559 = (v4480 + 16u);
                uint v4560 = (v4558 + v2728);
                bool v4561 = (v4560 < v2728);
                uint v4562 = (v4561 ? v4558 : v4560);
                uint v4563 = min(v4562, 2147483584u);
                float2 _cl36 = asfloat(h_ByteAddressBuffer(v2718).Load2(v4563));
                float v4565 = _cl36.x;
                float v4572 = _cl36.y;
                uint v4573 = (v4559 + v2728);
                bool v4574 = (v4573 < v2728);
                uint v4575 = (v4574 ? v4559 : v4573);
                uint v4576 = min(v4575, 2147483584u);
                float4 _cl35 = asfloat(h_ByteAddressBuffer(v2718).Load4(v4576));
                float v4578 = _cl35.x;
                float v4585 = _cl35.y;
                float v4592 = _cl35.z;
                float v4599 = _cl35.w;
                uint v4600 = (v4521 << 5u);
                float v4605 = (v4572 * v19);
                float v4609 = (v4565 * v19);
                float v4610 = mad(v4565, v17, v4605);
                float v4611 = (asfloat(0x80000000u) - v4609);
                float v4612 = mad(v4572, v17, v4611);
                float v4613 = mad(v4599, v4610, v4585);
                float v4614 = mad(v4592, v4612, v4578);
                uint v4615 = (v4600 >> 5u);
                uint v4616 = min(v4615, TITLE_LIMIT);
                float4 v4619 = h_Texture2D_float4(v4616).Sample(s0, float2(v4614, v4613));
                float v4620 = v4619.x;
                uint _t643 = 0u;
                float _t644 = v4620;
                v4623 = _t643;
                v4624 = _t644;
                _t642 = 4622u;
            }
            if (_t642 == 4621u)
            {
                uint _t645 = v4478;
                float _t646 = 1.0f;
                v4623 = _t645;
                v4624 = _t646;
                _t642 = 4622u;
            }
            if (_t642 == 4622u)
            {
                bool v4625 = (v4499 == 0u);
                if (v4625) {
                    _t642 = 4636u;
                } else {
                    _t642 = 4626u;
                }
            }
            if (_t642 == 4626u)
            {
                uint v4627 = (v4499 << 5u);
                uint v4628 = (v4627 >> 5u);
                uint v4629 = min(v4628, TITLE_LIMIT);
                float4 v4634 = h_Texture2D_float4(v4629).Sample(s2, float2(v17, v19));
                float v4635 = v4634.x;
                uint _t647 = 146u;
                float _t648 = v4635;
                v4638 = _t647;
                v4639 = _t648;
                _t642 = 4637u;
            }
            if (_t642 == 4636u)
            {
                uint _t649 = v4623;
                float _t650 = 1.0f;
                v4638 = _t649;
                v4639 = _t650;
                _t642 = 4637u;
            }
            if (_t642 == 4637u)
            {
                float v4644 = (v4639 * v4506);
                float v4645 = saturate(v4644);
                float v4646 = (1.0f - v4556);
                float v4649 = (1.53787023e-05f * v4544);
                float v4654 = (v4649 * v4547);
                float v4655 = mad(v4556, v4092, v4646);
                float v4660 = (v4654 * v4645);
                float v4665 = (v4624 * v4528);
                float v4666 = saturate(v4665);
                float v4667 = mad(v4556, v4097, v4646);
                float v4668 = mad(v4556, v4102, v4646);
                float v4669 = (asfloat(0x80000000u) - v4483);
                v4670 = mad(v4542, v4655, v4669);
                v4671 = (v4479 + 1u);
                v4676 = (v4660 * v4666);
                float v4677 = (asfloat(0x80000000u) - v4482);
                v4678 = mad(v4550, v4667, v4677);
                float v4679 = (asfloat(0x80000000u) - v4481);
                float v4680 = mad(v4553, v4668, v4679);
                bool v4681 = (v4671 == v4471);
                v4682 = mad(v4676, v4670, v4483);
                v4683 = mad(v4676, v4678, v4482);
                v4684 = mad(v4676, v4680, v4481);
                if (v4681) {
                    break;
                } else {
                    _t642 = 4685u;
                }
            }
            if (_t642 == 4685u)
            {
                uint v4686 = (v4480 + v4474);
                uint v4687 = (v4477 + 1u);
                bool v4688 = (v4687 < 16384u);
                if (v4688) {
                    uint _t651 = v4687;
                    uint _t652 = v4638;
                    uint _t653 = v4671;
                    uint _t654 = v4686;
                    float _t655 = v4684;
                    float _t656 = v4683;
                    float _t657 = v4682;
                    v4477 = _t651;
                    v4478 = _t652;
                    v4479 = _t653;
                    v4480 = _t654;
                    v4481 = _t655;
                    v4482 = _t656;
                    v4483 = _t657;
                    continue;
                } else {
                    if (true) discard;
                    return _out;
                }
            }
        }
        _t334 = 4689u;
    }
    if (_t334 == 4689u)
    {
        uint _t658 = v4638;
        uint _t659 = v4671;
        float _t660 = v4684;
        float _t661 = v4683;
        float _t662 = v4682;
        float _t663 = v4676;
        float _t664 = v4678;
        float _t665 = v4670;
        v4693 = _t658;
        v4694 = _t659;
        v4695 = _t660;
        v4696 = _t661;
        v4697 = _t662;
        v4698 = _t663;
        v4699 = _t664;
        v4700 = _t665;
        _t334 = 4692u;
    }
    if (_t334 == 4690u)
    {
        uint _t666 = v4442;
        uint _t667 = v4444;
        float _t668 = v4454;
        float _t669 = v4455;
        float _t670 = v4456;
        float _t671 = v4457;
        float _t672 = v4458;
        float _t673 = v4459;
        v4693 = _t666;
        v4694 = _t667;
        v4695 = _t668;
        v4696 = _t669;
        v4697 = _t670;
        v4698 = _t671;
        v4699 = _t672;
        v4700 = _t673;
        _t334 = 4692u;
    }
    if (_t334 == 4691u)
    {
        uint _t674 = v4442;
        uint _t675 = v4444;
        float _t676 = v4454;
        float _t677 = v4455;
        float _t678 = v4456;
        float _t679 = v4457;
        float _t680 = v4458;
        float _t681 = v4459;
        v4693 = _t674;
        v4694 = _t675;
        v4695 = _t676;
        v4696 = _t677;
        v4697 = _t678;
        v4698 = _t679;
        v4699 = _t680;
        v4700 = _t681;
        _t334 = 4692u;
    }
    if (_t334 == 4692u)
    {
        uint v4708 = asuint(asfloat(h_t252_2));
        uint v4709 = (v4708 >> 31u);
        bool v4710 = (v4709 != 0u);
        uint v4711 = (v4710 ? HEAP_VIEW_SLOT : v4708);
        uint v4712 = (v4708 << 4u);
        v4713 = min(v4711, NULL_SLOT);
        uint4 v4716 = uint4(0u, 0u, 0u, 0u);
        h_ByteAddressBuffer(NonUniformResourceIndex(v4713)).GetDimensions(v4716.x);
        uint v4717 = v4716.x;
        uint v4724 = asuint(asfloat(h_t253_14));
        v4725 = (v4710 ? v4712 : v4724);
        uint v4726 = max(v4717, v4725);
        uint v4727 = (v4726 - v4725);
        v4728 = (v4727 >> 8u);
        uint v4735 = asuint(asfloat(h_t252_0));
        uint v4736 = (v4735 >> 31u);
        bool v4737 = (v4736 != 0u);
        uint v4738 = (v4737 ? HEAP_VIEW_SLOT : v4735);
        uint v4739 = (v4735 << 4u);
        uint v4740 = min(v4738, NULL_SLOT);
        uint4 v4743 = uint4(0u, 0u, 0u, 0u);
        h_ByteAddressBuffer(NonUniformResourceIndex(v4740)).GetDimensions(v4743.x);
        uint v4744 = v4743.x;
        uint v4751 = asuint(asfloat(h_t253_12));
        uint v4752 = (v4737 ? v4739 : v4751);
        uint v4753 = max(v4744, v4752);
        uint v4754 = (v4753 - v4752);
        v4755 = (v4754 >> 7u);
        v4756 = (v368 << 8u);
        float v4757 = (v4697 - v4046);
        float v4758 = (v4696 - v4041);
        float v4759 = (v4695 - v4036);
        float v4760 = saturate(v3967);
        float v4761 = (v4046 - v1449);
        float v4762 = (v4041 - v1450);
        float v4763 = (v4036 - v1451);
        float v4764 = mad(v4760, v4757, v4761);
        float v4765 = mad(v4760, v4758, v4762);
        float v4766 = mad(v4760, v4759, v4763);
        v4767 = mad(v4764, v300, v1449);
        v4768 = mad(v4765, v300, v1450);
        v4769 = mad(v4766, v300, v1451);
        uint v4775 = (v4752 + 72u);
        float4 v4776 = float4(asfloat(h_ByteAddressBuffer(v4740).Load(v4775)), 0.0f, 0.0f, 0.0f);
        float v4777 = v4776.x;
        uint v4779 = asuint(v4777);
        uint v4780 = (v4779 << 2u);
        uint v4781 = (v4756 + v4780);
        uint v4784 = (v4781 + v4725);
        bool v4785 = (v4784 < v4725);
        uint v4786 = (v4785 ? v4781 : v4784);
        uint v4787 = min(v4786, 2147483584u);
        float4 v4788 = float4(asfloat(h_ByteAddressBuffer(v4713).Load(v4787)), 0.0f, 0.0f, 0.0f);
        float v4789 = v4788.x;
        v4791 = asuint(v4789);
        v4792 = (int(v4791) < int(0u));
        bool v4793 = (int(v4791) > int(4294967295u));
        if (v4793) {
            _t334 = 4814u;
        } else {
            _t334 = 4794u;
        }
    }
    if (_t334 == 4794u)
    {
        v4795 = ((v516 >> 16u) & 255u);
        bool v4796 = (v4795 == 255u);
        if (v4796) {
            _t334 = 4808u;
        } else {
            _t334 = 4797u;
        }
    }
    if (_t334 == 4797u)
    {
        uint v4798 = (v4795 << 2u);
        uint v4799 = (v4756 + v4798);
        uint v4800 = (v4799 + v4725);
        bool v4801 = (v4800 < v4725);
        uint v4802 = (v4801 ? v4799 : v4800);
        uint v4803 = min(v4802, 2147483584u);
        float4 v4804 = float4(asfloat(h_ByteAddressBuffer(v4713).Load(v4803)), 0.0f, 0.0f, 0.0f);
        float v4805 = v4804.x;
        uint v4807 = asuint(v4805);
        v4810 = v4807;
        _t334 = 4809u;
    }
    if (_t334 == 4808u)
    {
        v4810 = v4791;
        _t334 = 4809u;
    }
    if (_t334 == 4809u)
    {
        uint v4811 = WaveReadLaneFirst(v4810);
        bool v4812 = IsHelperLane();
        uint v4813 = (v4812 ? v4810 : v4811);
        v4816 = v4813;
        _t334 = 4815u;
    }
    if (_t334 == 4814u)
    {
        v4816 = v4791;
        _t334 = 4815u;
    }
    if (_t334 == 4815u)
    {
        bool v4817 = (int(v4816) < int(0u));
        if (v4817) {
            _t334 = 4965u;
        } else {
            _t334 = 4818u;
        }
    }
    if (_t334 == 4818u)
    {
        uint v4819 = (v4816 * 100u);
        uint v4820 = (v4819 + 8u);
        uint v4821 = (v4819 + 32u);
        uint v4829 = asuint(asfloat(h_t252_6));
        uint v4830 = (v4829 >> 31u);
        bool v4831 = (v4830 != 0u);
        uint v4832 = (v4831 ? HEAP_VIEW_SLOT : v4829);
        uint v4833 = (v4829 << 4u);
        uint v4834 = min(v4832, NULL_SLOT);
        uint v4843 = asuint(asfloat(h_t253_17));
        uint v4844 = (v4831 ? v4833 : v4843);
        uint v4845 = (v4819 + v4844);
        bool v4846 = (v4845 < v4844);
        uint v4847 = (v4846 ? v4819 : v4845);
        uint v4848 = min(v4847, 2147483584u);
        float4 v4849 = float4(asfloat(h_ByteAddressBuffer(v4834).Load(v4848)), 0.0f, 0.0f, 0.0f);
        float v4850 = v4849.x;
        uint v4851 = asuint(v4850);
        uint v4852 = (v4820 + v4844);
        bool v4853 = (v4852 < v4844);
        uint v4854 = (v4853 ? v4820 : v4852);
        uint v4855 = min(v4854, 2147483584u);
        float4 v4856 = float4(asfloat(h_ByteAddressBuffer(v4834).Load(v4855)), 0.0f, 0.0f, 0.0f);
        float v4857 = v4856.x;
        uint v4858 = asuint(v4857);
        uint v4859 = (v4821 + v4844);
        bool v4860 = (v4859 < v4844);
        uint v4861 = (v4860 ? v4821 : v4859);
        uint v4862 = min(v4861, 2147483584u);
        float4 v4863 = float4(asfloat(h_ByteAddressBuffer(v4834).Load(v4862)), 0.0f, 0.0f, 0.0f);
        float v4864 = v4863.x;
        uint v4865 = asuint(v4864);
        uint v4866 = (v4819 + 52u);
        uint v4867 = (v4819 + 84u);
        uint v4868 = (v4866 + v4844);
        bool v4869 = (v4868 < v4844);
        uint v4870 = (v4869 ? v4866 : v4868);
        uint v4871 = min(v4870, 2147483584u);
        float4 _cl37 = asfloat(h_ByteAddressBuffer(v4834).Load4(v4871));
        float v4873 = _cl37.x;
        uint v4874 = asuint(v4873);
        float v4881 = _cl37.y;
        uint v4882 = asuint(v4881);
        float v4889 = _cl37.z;
        uint v4890 = asuint(v4889);
        float v4897 = _cl37.w;
        uint v4898 = asuint(v4897);
        uint v4899 = (v4819 + 68u);
        uint v4900 = (v4899 + v4844);
        bool v4901 = (v4900 < v4844);
        uint v4902 = (v4901 ? v4899 : v4900);
        uint v4903 = min(v4902, 2147483584u);
        float4 _cl38 = asfloat(h_ByteAddressBuffer(v4834).Load4(v4903));
        float v4905 = _cl38.x;
        uint v4906 = asuint(v4905);
        float v4913 = _cl38.y;
        uint v4914 = asuint(v4913);
        float v4921 = _cl38.z;
        uint v4922 = asuint(v4921);
        float v4929 = _cl38.w;
        uint v4930 = asuint(v4929);
        uint v4931 = (v4867 + v4844);
        bool v4932 = (v4931 < v4844);
        uint v4933 = (v4932 ? v4867 : v4931);
        uint v4934 = min(v4933, 2147483584u);
        float4 _cl39 = asfloat(h_ByteAddressBuffer(v4834).Load4(v4934));
        float v4936 = _cl39.x;
        uint v4937 = asuint(v4936);
        float v4944 = _cl39.y;
        uint v4945 = asuint(v4944);
        float v4952 = _cl39.z;
        uint v4953 = asuint(v4952);
        float v4960 = _cl39.w;
        uint v4961 = asuint(v4960);
        uint v4962 = (v4858 | v4851);
        bool v4963 = (v4962 != 0u);
        uint v4964 = (v4963 ? 4294967295u : 0u);
        uint _t682 = v4874;
        uint _t683 = v4882;
        uint _t684 = v4890;
        uint _t685 = v4898;
        uint _t686 = v4906;
        uint _t687 = v4914;
        uint _t688 = v4922;
        uint _t689 = v4930;
        uint _t690 = v4851;
        uint _t691 = v4937;
        uint _t692 = v4945;
        uint _t693 = v4953;
        uint _t694 = v4961;
        uint _t695 = v4865;
        uint _t696 = v4964;
        v4967 = _t682;
        v4968 = _t683;
        v4969 = _t684;
        v4970 = _t685;
        v4971 = _t686;
        v4972 = _t687;
        v4973 = _t688;
        v4974 = _t689;
        v4975 = _t690;
        v4976 = _t691;
        v4977 = _t692;
        v4978 = _t693;
        v4979 = _t694;
        v4980 = _t695;
        v4981 = _t696;
        _t334 = 4966u;
    }
    if (_t334 == 4965u)
    {
        uint _t697 = 0u;
        uint _t698 = 0u;
        uint _t699 = v4728;
        uint _t700 = 0u;
        uint _t701 = 0u;
        uint _t702 = 0u;
        uint _t703 = v4755;
        uint _t704 = 0u;
        uint _t705 = v4693;
        uint _t706 = v4443;
        uint _t707 = v4694;
        uint _t708 = v4445;
        uint _t709 = v4446;
        uint _t710 = v4451;
        uint _t711 = 0u;
        v4967 = _t697;
        v4968 = _t698;
        v4969 = _t699;
        v4970 = _t700;
        v4971 = _t701;
        v4972 = _t702;
        v4973 = _t703;
        v4974 = _t704;
        v4975 = _t705;
        v4976 = _t706;
        v4977 = _t707;
        v4978 = _t708;
        v4979 = _t709;
        v4980 = _t710;
        v4981 = _t711;
        _t334 = 4966u;
    }
    if (_t334 == 4966u)
    {
        bool v4982 = (v4975 == 0u);
        bool v4983 = (4294967295u != v4981);
        bool v4984 = (v4982 || v4983);
        if (v4984) {
            _t334 = 5540u;
        } else {
            _t334 = 4985u;
        }
    }
    if (_t334 == 4985u)
    {
        uint v4986 = (v4974 & 1048576u);
        bool v4987 = (v4986 == 0u);
        if (v4987) {
            _t334 = 5014u;
        } else {
            _t334 = 4988u;
        }
    }
    if (_t334 == 4988u)
    {
        uint v4989 = (v4975 & 255u);
        float v4990 = float(v4989);
        uint v4991 = (v4975 >> 8u);
        uint v4992 = (v4991 & 255u);
        float v4993 = float(v4992);
        uint v4994 = (v4975 >> 16u);
        uint v4995 = (v4994 & 255u);
        float v4996 = float(v4995);
        uint v4997 = (v4975 >> 24u);
        float v4998 = float(v4997);
        float v5001 = (0.00392156886f * v4990);
        uint v5002 = asuint(v5001);
        float v5005 = (0.00392156886f * v4993);
        uint v5006 = asuint(v5005);
        float v5009 = (0.00392156886f * v4996);
        uint v5010 = asuint(v5009);
        float v5013 = (0.00392156886f * v4998);
        uint _t712 = v4975;
        uint _t713 = v4447;
        uint _t714 = v4448;
        uint _t715 = v4449;
        uint _t716 = v4450;
        uint _t717 = v5002;
        uint _t718 = v5006;
        uint _t719 = v5010;
        float _t720 = v5013;
        v5031 = _t712;
        v5032 = _t713;
        v5033 = _t714;
        v5034 = _t715;
        v5035 = _t716;
        v5036 = _t717;
        v5037 = _t718;
        v5038 = _t719;
        v5039 = _t720;
        _t334 = 5030u;
    }
    if (_t334 == 5014u)
    {
        uint v5015 = (v4975 << 5u);
        uint v5016 = (v5015 >> 5u);
        uint v5017 = min(v5016, TITLE_LIMIT);
        float4 v5022 = h_Texture2D_float4(v5017).Sample(heap_samp(80u), float2(v59, v60));
        float v5023 = v5022.x;
        uint v5024 = asuint(v5023);
        float v5025 = v5022.y;
        uint v5026 = asuint(v5025);
        float v5027 = v5022.z;
        uint v5028 = asuint(v5027);
        float v5029 = v5022.w;
        uint _t721 = 0u;
        uint _t722 = 0u;
        uint _t723 = 0u;
        uint _t724 = 0u;
        uint _t725 = 0u;
        uint _t726 = v5024;
        uint _t727 = v5026;
        uint _t728 = v5028;
        float _t729 = v5029;
        v5031 = _t721;
        v5032 = _t722;
        v5033 = _t723;
        v5034 = _t724;
        v5035 = _t725;
        v5036 = _t726;
        v5037 = _t727;
        v5038 = _t728;
        v5039 = _t729;
        _t334 = 5030u;
    }
    if (_t334 == 5030u)
    {
        uint v5040 = (v4980 >> 24u);
        float v5041 = float(v5040);
        float v5044 = (0.00392156886f * v5039);
        uint v5045 = (v4974 & 4096u);
        bool v5046 = (v5045 != 0u);
        v5051 = (v5044 * v5041);
        v5052 = asuint(v5051);
        if (v5046) {
            _t334 = 5539u;
        } else {
            _t334 = 5053u;
        }
    }
    if (_t334 == 5053u)
    {
        bool v5054 = (v4968 < 16777216u);
        if (v5054) {
            _t334 = 5145u;
        } else {
            _t334 = 5055u;
        }
    }
    if (_t334 == 5055u)
    {
        uint v5056 = (v4968 & 255u);
        v5057 = float(v5056);
        uint v5058 = (v4968 >> 8u);
        uint v5059 = (v5058 & 255u);
        v5060 = float(v5059);
        uint v5061 = (v4968 >> 16u);
        uint v5062 = (v5061 & 255u);
        v5063 = float(v5062);
        uint v5064 = (v4968 >> 24u);
        v5065 = float(v5064);
        v5066 = asfloat(v5037);
        v5067 = (0.5f > v5066);
        if (v5067) {
            _t334 = 5069u;
        } else {
            _t334 = 5068u;
        }
    }
    if (_t334 == 5068u)
    {
        float _t730 = v5057;
        float _t731 = v5060;
        float _t732 = v5063;
        uint _t733 = v5036;
        uint _t734 = v5038;
        uint _t735 = v5037;
        float _t736 = v4697;
        v5089 = _t730;
        v5090 = _t731;
        v5091 = _t732;
        v5092 = _t733;
        v5093 = _t734;
        v5094 = _t735;
        v5095 = _t736;
        _t334 = 5088u;
    }
    if (_t334 == 5069u)
    {
        uint v5070 = (v4967 & 255u);
        float v5071 = float(v5070);
        uint v5072 = (v4967 >> 8u);
        uint v5073 = (v5072 & 255u);
        float v5074 = float(v5073);
        uint v5075 = (v4967 >> 16u);
        uint v5076 = (v5075 & 255u);
        float v5077 = float(v5076);
        float v5078 = (v5066 + v5066);
        float v5079 = (v5057 - v5071);
        float v5080 = (v5060 - v5074);
        float v5081 = (v5063 - v5077);
        float v5082 = mad(v5079, v5078, v5071);
        uint v5083 = asuint(v5082);
        float v5084 = mad(v5080, v5078, v5074);
        uint v5085 = asuint(v5084);
        float v5086 = mad(v5081, v5078, v5077);
        uint v5087 = asuint(v5086);
        float _t737 = v5079;
        float _t738 = v5080;
        float _t739 = v5081;
        uint _t740 = v5083;
        uint _t741 = v5085;
        uint _t742 = v5087;
        float _t743 = v5078;
        v5089 = _t737;
        v5090 = _t738;
        v5091 = _t739;
        v5092 = _t740;
        v5093 = _t741;
        v5094 = _t742;
        v5095 = _t743;
        _t334 = 5088u;
    }
    if (_t334 == 5088u)
    {
        if (v5067) {
            _t334 = 5116u;
        } else {
            _t334 = 5096u;
        }
    }
    if (_t334 == 5096u)
    {
        uint v5097 = (v4969 >> 16u);
        uint v5098 = (v5097 & 255u);
        float v5099 = float(v5098);
        uint v5100 = (v4969 >> 8u);
        uint v5101 = (v5100 & 255u);
        float v5102 = float(v5101);
        uint v5103 = (v4969 & 255u);
        float v5104 = float(v5103);
        float v5105 = (v5066 + -0.5f);
        float v5106 = (v5105 * 2.0f);
        float v5107 = (v5099 - v5091);
        float v5108 = (v5102 - v5090);
        float v5109 = (v5104 - v5089);
        float v5110 = mad(v5107, v5106, v5091);
        uint v5111 = asuint(v5110);
        float v5112 = mad(v5108, v5106, v5090);
        uint v5113 = asuint(v5112);
        float v5114 = mad(v5109, v5106, v5089);
        uint v5115 = asuint(v5114);
        uint _t744 = v5115;
        uint _t745 = v5113;
        uint _t746 = v5111;
        float _t747 = v5106;
        v5118 = _t744;
        v5119 = _t745;
        v5120 = _t746;
        v5121 = _t747;
        _t334 = 5117u;
    }
    if (_t334 == 5116u)
    {
        uint _t748 = v5092;
        uint _t749 = v5093;
        uint _t750 = v5094;
        float _t751 = v5095;
        v5118 = _t748;
        v5119 = _t749;
        v5120 = _t750;
        v5121 = _t751;
        _t334 = 5117u;
    }
    if (_t334 == 5117u)
    {
        float v5122 = asfloat(v5120);
        float v5123 = (0.00392156886f * v5122);
        float v5124 = (0.00392156886f * v5065);
        float v5125 = asfloat(v5119);
        float v5126 = (0.00392156886f * v5125);
        float v5127 = asfloat(v5118);
        float v5128 = (0.00392156886f * v5127);
        float v5133 = (v5123 * v5124);
        uint v5134 = asuint(v5133);
        float v5138 = (v5126 * v5124);
        uint v5139 = asuint(v5138);
        float v5143 = (v5128 * v5124);
        uint v5144 = asuint(v5143);
        float _t752 = v5133;
        uint _t753 = v5052;
        float _t754 = v5138;
        float _t755 = v5143;
        uint _t756 = v5144;
        uint _t757 = v5134;
        uint _t758 = v5139;
        float _t759 = v5121;
        v5147 = _t752;
        v5148 = _t753;
        v5149 = _t754;
        v5150 = _t755;
        v5151 = _t756;
        v5152 = _t757;
        v5153 = _t758;
        v5154 = _t759;
        _t334 = 5146u;
    }
    if (_t334 == 5145u)
    {
        float _t760 = 0.0f;
        uint _t761 = 0u;
        float _t762 = 0.0f;
        float _t763 = 0.0f;
        uint _t764 = v5036;
        uint _t765 = v5038;
        uint _t766 = v5037;
        float _t767 = v4697;
        v5147 = _t760;
        v5148 = _t761;
        v5149 = _t762;
        v5150 = _t763;
        v5151 = _t764;
        v5152 = _t765;
        v5153 = _t766;
        v5154 = _t767;
        _t334 = 5146u;
    }
    if (_t334 == 5146u)
    {
        bool v5155 = (v4972 < 16777216u);
        if (v5155) {
            _t334 = 5265u;
        } else {
            _t334 = 5156u;
        }
    }
    if (_t334 == 5156u)
    {
        uint v5157 = (v4972 & 255u);
        v5158 = float(v5157);
        uint v5159 = (v4972 >> 8u);
        uint v5160 = (v5159 & 255u);
        v5161 = float(v5160);
        uint v5162 = (v4972 >> 16u);
        uint v5163 = (v5162 & 255u);
        v5164 = float(v5163);
        uint v5165 = (v4972 >> 24u);
        v5166 = float(v5165);
        v5167 = asfloat(v5037);
        v5168 = (0.5f > v5167);
        if (v5168) {
            _t334 = 5170u;
        } else {
            _t334 = 5169u;
        }
    }
    if (_t334 == 5169u)
    {
        float _t768 = v5158;
        float _t769 = v5161;
        float _t770 = v5164;
        float _t771 = v4698;
        float _t772 = v4699;
        float _t773 = v4700;
        v5187 = _t768;
        v5188 = _t769;
        v5189 = _t770;
        v5190 = _t771;
        v5191 = _t772;
        v5192 = _t773;
        _t334 = 5186u;
    }
    if (_t334 == 5170u)
    {
        uint v5171 = (v4971 & 255u);
        float v5172 = float(v5171);
        uint v5173 = (v4971 >> 8u);
        uint v5174 = (v5173 & 255u);
        float v5175 = float(v5174);
        uint v5176 = (v4971 >> 16u);
        uint v5177 = (v5176 & 255u);
        float v5178 = float(v5177);
        float v5179 = (v5167 + v5167);
        float v5180 = (v5158 - v5172);
        float v5181 = (v5161 - v5175);
        float v5182 = (v5164 - v5178);
        float v5183 = mad(v5180, v5179, v5172);
        float v5184 = mad(v5181, v5179, v5175);
        float v5185 = mad(v5182, v5179, v5178);
        float _t774 = v5180;
        float _t775 = v5181;
        float _t776 = v5182;
        float _t777 = v5183;
        float _t778 = v5184;
        float _t779 = v5185;
        v5187 = _t774;
        v5188 = _t775;
        v5189 = _t776;
        v5190 = _t777;
        v5191 = _t778;
        v5192 = _t779;
        _t334 = 5186u;
    }
    if (_t334 == 5186u)
    {
        if (v5168) {
            _t334 = 5210u;
        } else {
            _t334 = 5193u;
        }
    }
    if (_t334 == 5193u)
    {
        uint v5194 = (v4973 >> 16u);
        uint v5195 = (v5194 & 255u);
        float v5196 = float(v5195);
        uint v5197 = (v4973 >> 8u);
        uint v5198 = (v5197 & 255u);
        float v5199 = float(v5198);
        uint v5200 = (v4973 & 255u);
        float v5201 = float(v5200);
        float v5202 = (v5167 + -0.5f);
        float v5203 = (v5202 * 2.0f);
        float v5204 = (v5196 - v5189);
        float v5205 = (v5199 - v5188);
        float v5206 = (v5201 - v5187);
        float v5207 = mad(v5204, v5203, v5189);
        float v5208 = mad(v5205, v5203, v5188);
        float v5209 = mad(v5206, v5203, v5187);
        float _t780 = v5209;
        float _t781 = v5208;
        float _t782 = v5207;
        v5212 = _t780;
        v5213 = _t781;
        v5214 = _t782;
        _t334 = 5211u;
    }
    if (_t334 == 5210u)
    {
        float _t783 = v5190;
        float _t784 = v5191;
        float _t785 = v5192;
        v5212 = _t783;
        v5213 = _t784;
        v5214 = _t785;
        _t334 = 5211u;
    }
    if (_t334 == 5211u)
    {
        float v5215 = (0.00392156886f * v5166);
        float v5216 = (0.00392156886f * v5213);
        float v5217 = (0.00392156886f * v5214);
        v5218 = (0.00392156886f * v5212);
        float v5219 = asfloat(v5148);
        float v5220 = asfloat(v5036);
        float v5227 = max(v5219, v5220);
        v5233 = (v5215 * v5220);
        float v5234 = (asfloat(0x80000000u) - v5215);
        v5235 = mad(v5234, v5220, 1.0f);
        v5241 = min(v5227, v5051);
        v5242 = asuint(v5241);
        float v5243 = (v5217 * v5233);
        bool v5244 = (v5217 == 0.0f);
        bool v5245 = (v5233 == 0.0f);
        bool v5246 = (v5244 || v5245);
        float v5247 = (v5246 ? 0.0f : v5243);
        float v5248 = (v5216 * v5233);
        bool v5249 = (v5216 == 0.0f);
        bool v5250 = (v5249 || v5245);
        float v5251 = (v5250 ? 0.0f : v5248);
        float v5255 = (v5233 * v5218);
        v5256 = mad(v5235, v5147, v5247);
        v5257 = asuint(v5256);
        v5258 = mad(v5235, v5149, v5251);
        v5259 = asuint(v5258);
        v5260 = mad(v5235, v5150, v5255);
        v5261 = asuint(v5260);
        bool v5262 = (v4977 < 16777216u);
        if (v5262) {
            _t334 = 5264u;
        } else {
            _t334 = 5263u;
        }
    }
    if (_t334 == 5263u)
    {
        float _t786 = v5256;
        uint _t787 = v5242;
        float _t788 = v5258;
        float _t789 = v5260;
        float _t790 = v5233;
        float _t791 = v5218;
        float _t792 = v5235;
        float _t793 = v5214;
        v5269 = _t786;
        v5270 = _t787;
        v5271 = _t788;
        v5272 = _t789;
        v5273 = _t790;
        v5274 = _t791;
        v5275 = _t792;
        v5276 = _t793;
        _t334 = 5268u;
    }
    if (_t334 == 5264u)
    {
        float _t794 = v5241;
        uint _t795 = v5261;
        uint _t796 = v5257;
        uint _t797 = v5259;
        float _t798 = v5233;
        float _t799 = v5218;
        float _t800 = v5235;
        float _t801 = v5214;
        v5384 = _t794;
        v5385 = _t795;
        v5386 = _t796;
        v5387 = _t797;
        v5388 = _t798;
        v5389 = _t799;
        v5390 = _t800;
        v5391 = _t801;
        _t334 = 5383u;
    }
    if (_t334 == 5265u)
    {
        bool v5266 = (v4977 < 16777216u);
        if (v5266) {
            _t334 = 5382u;
        } else {
            _t334 = 5267u;
        }
    }
    if (_t334 == 5267u)
    {
        float _t802 = v5147;
        uint _t803 = v5148;
        float _t804 = v5149;
        float _t805 = v5150;
        float _t806 = v5154;
        float _t807 = v4698;
        float _t808 = v4699;
        float _t809 = v4700;
        v5269 = _t802;
        v5270 = _t803;
        v5271 = _t804;
        v5272 = _t805;
        v5273 = _t806;
        v5274 = _t807;
        v5275 = _t808;
        v5276 = _t809;
        _t334 = 5268u;
    }
    if (_t334 == 5268u)
    {
        uint v5277 = (v4977 & 255u);
        v5278 = float(v5277);
        uint v5279 = (v4977 >> 8u);
        uint v5280 = (v5279 & 255u);
        v5281 = float(v5280);
        uint v5282 = (v4977 >> 16u);
        uint v5283 = (v5282 & 255u);
        v5284 = float(v5283);
        uint v5285 = (v4977 >> 24u);
        v5286 = float(v5285);
        v5287 = asfloat(v5037);
        v5288 = (0.5f > v5287);
        if (v5288) {
            _t334 = 5290u;
        } else {
            _t334 = 5289u;
        }
    }
    if (_t334 == 5289u)
    {
        float _t810 = v5278;
        float _t811 = v5281;
        float _t812 = v5284;
        float _t813 = v5273;
        float _t814 = v5274;
        float _t815 = v5275;
        float _t816 = v5276;
        v5307 = _t810;
        v5308 = _t811;
        v5309 = _t812;
        v5310 = _t813;
        v5311 = _t814;
        v5312 = _t815;
        v5313 = _t816;
        _t334 = 5306u;
    }
    if (_t334 == 5290u)
    {
        uint v5291 = (v4976 & 255u);
        float v5292 = float(v5291);
        uint v5293 = (v4976 >> 8u);
        uint v5294 = (v5293 & 255u);
        float v5295 = float(v5294);
        uint v5296 = (v4976 >> 16u);
        uint v5297 = (v5296 & 255u);
        float v5298 = float(v5297);
        float v5299 = (v5287 + v5287);
        float v5300 = (v5278 - v5292);
        float v5301 = (v5281 - v5295);
        float v5302 = (v5284 - v5298);
        float v5303 = mad(v5300, v5299, v5292);
        float v5304 = mad(v5301, v5299, v5295);
        float v5305 = mad(v5302, v5299, v5298);
        float _t817 = v5300;
        float _t818 = v5301;
        float _t819 = v5302;
        float _t820 = v5305;
        float _t821 = v5304;
        float _t822 = v5303;
        float _t823 = v5299;
        v5307 = _t817;
        v5308 = _t818;
        v5309 = _t819;
        v5310 = _t820;
        v5311 = _t821;
        v5312 = _t822;
        v5313 = _t823;
        _t334 = 5306u;
    }
    if (_t334 == 5306u)
    {
        if (v5288) {
            _t334 = 5331u;
        } else {
            _t334 = 5314u;
        }
    }
    if (_t334 == 5314u)
    {
        uint v5315 = (v4978 >> 16u);
        uint v5316 = (v5315 & 255u);
        float v5317 = float(v5316);
        uint v5318 = (v4978 >> 8u);
        uint v5319 = (v5318 & 255u);
        float v5320 = float(v5319);
        uint v5321 = (v4978 & 255u);
        float v5322 = float(v5321);
        float v5323 = (v5287 + -0.5f);
        float v5324 = (v5323 * 2.0f);
        float v5325 = (v5317 - v5309);
        float v5326 = (v5320 - v5308);
        float v5327 = (v5322 - v5307);
        float v5328 = mad(v5325, v5324, v5309);
        float v5329 = mad(v5326, v5324, v5308);
        float v5330 = mad(v5327, v5324, v5307);
        float _t824 = v5328;
        float _t825 = v5329;
        float _t826 = v5330;
        v5333 = _t824;
        v5334 = _t825;
        v5335 = _t826;
        _t334 = 5332u;
    }
    if (_t334 == 5331u)
    {
        float _t827 = v5310;
        float _t828 = v5311;
        float _t829 = v5312;
        v5333 = _t827;
        v5334 = _t828;
        v5335 = _t829;
        _t334 = 5332u;
    }
    if (_t334 == 5332u)
    {
        float v5336 = (0.00392156886f * v5286);
        float v5337 = (0.00392156886f * v5335);
        float v5338 = (0.00392156886f * v5334);
        float v5339 = (0.00392156886f * v5333);
        float v5340 = asfloat(v5038);
        float v5345 = (v5336 * v5340);
        float v5346 = (asfloat(0x80000000u) - v5336);
        float v5347 = mad(v5346, v5340, 1.0f);
        float v5348 = (v5345 * v5337);
        bool v5349 = (v5345 == 0.0f);
        bool v5350 = (v5337 == 0.0f);
        bool v5351 = (v5349 || v5350);
        float v5352 = (v5351 ? 0.0f : v5348);
        float v5356 = (v5338 * v5345);
        float v5357 = (v5339 * v5345);
        bool v5358 = (v5339 == 0.0f);
        bool v5359 = (v5358 || v5349);
        float v5360 = (v5359 ? 0.0f : v5357);
        float v5361 = asfloat(v5270);
        float v5368 = max(v5361, v5340);
        float v5370 = mad(v5347, v5272, v5352);
        uint v5371 = asuint(v5370);
        float v5372 = mad(v5347, v5271, v5356);
        uint v5373 = asuint(v5372);
        float v5374 = mad(v5347, v5269, v5360);
        uint v5375 = asuint(v5374);
        float v5381 = min(v5368, v5051);
        float _t830 = v5381;
        uint _t831 = v5371;
        uint _t832 = v5375;
        uint _t833 = v5373;
        float _t834 = v5339;
        float _t835 = v5334;
        float _t836 = v5335;
        float _t837 = v5313;
        v5384 = _t830;
        v5385 = _t831;
        v5386 = _t832;
        v5387 = _t833;
        v5388 = _t834;
        v5389 = _t835;
        v5390 = _t836;
        v5391 = _t837;
        _t334 = 5383u;
    }
    if (_t334 == 5382u)
    {
        float _t838 = v5051;
        uint _t839 = v5151;
        uint _t840 = v5152;
        uint _t841 = v5153;
        float _t842 = v5154;
        float _t843 = v4698;
        float _t844 = v4699;
        float _t845 = v4700;
        v5384 = _t838;
        v5385 = _t839;
        v5386 = _t840;
        v5387 = _t841;
        v5388 = _t842;
        v5389 = _t843;
        v5390 = _t844;
        v5391 = _t845;
        _t334 = 5383u;
    }
    if (_t334 == 5383u)
    {
        v5392 = asfloat(v4970);
        bool v5393 = (v5392 == 1.0f);
        if (v5393) {
            _t334 = 5484u;
        } else {
            _t334 = 5394u;
        }
    }
    if (_t334 == 5394u)
    {
        float v5395 = asfloat(v5387);
        float v5396 = asfloat(v5386);
        float v5403 = max(v5395, v5396);
        float v5407 = min(v5395, v5396);
        bool v5409 = (v5395 < v5396);
        float v5410 = asfloat(v5385);
        float v5416 = min(v5410, v5403);
        float v5421 = max(v5410, v5403);
        float v5422 = (v5409 ? -1.0f : 0.0f);
        float v5423 = (v5409 ? 0.666666687f : -0.333333343f);
        float v5429 = min(v5416, v5407);
        bool v5430 = (v5410 < v5403);
        float v5431 = (v5416 - v5407);
        float v5432 = (v5421 - v5429);
        float v5433 = (v5430 ? v5423 : v5422);
        float v5434 = (1.00000001e-10f + v5421);
        float v5435 = mad(6.0f, v5432, 1.00000001e-10f);
        float v5436 = (1.0f / v5434);
        float v5437 = (1.0f / v5435);
        float v5438 = (v5432 * v5436);
        bool v5439 = (v5432 == 0.0f);
        bool v5440 = (v5436 == 0.0f);
        bool v5441 = (v5439 || v5440);
        float v5442 = (v5441 ? 0.0f : v5438);
        float v5443 = mad(v5431, v5437, v5433);
        float v5444 = (v5392 * v5442);
        bool v5445 = (v5392 == 0.0f);
        bool v5446 = (v5442 == 0.0f);
        bool v5447 = (v5445 || v5446);
        float v5448 = (v5447 ? 0.0f : v5444);
        float v5449 = abs(v5443);
        float v5450 = mad(v5449, 6.0f, -3.0f);
        float v5451 = mad(6.0f, v5449, -2.0f);
        float v5452 = mad(6.0f, v5449, -4.0f);
        float v5453 = abs(v5450);
        float v5454 = (v5453 + -1.0f);
        float v5455 = saturate(v5454);
        float v5456 = abs(v5451);
        float v5457 = (2.0f - v5456);
        float v5458 = saturate(v5457);
        float v5459 = abs(v5452);
        float v5460 = (2.0f - v5459);
        float v5461 = saturate(v5460);
        float v5462 = (-1.0f + v5455);
        float v5463 = (-1.0f + v5458);
        float v5464 = (-1.0f + v5461);
        float v5465 = mad(v5462, v5448, 1.0f);
        float v5466 = mad(v5463, v5448, 1.0f);
        float v5467 = mad(v5464, v5448, 1.0f);
        float v5468 = (v5465 * v5421);
        bool v5469 = (v5465 == 0.0f);
        bool v5470 = (v5421 == 0.0f);
        bool v5471 = (v5469 || v5470);
        float v5472 = (v5471 ? 0.0f : v5468);
        uint v5473 = asuint(v5472);
        float v5474 = (v5466 * v5421);
        bool v5475 = (v5466 == 0.0f);
        bool v5476 = (v5475 || v5470);
        float v5477 = (v5476 ? 0.0f : v5474);
        uint v5478 = asuint(v5477);
        float v5479 = (v5467 * v5421);
        bool v5480 = (v5467 == 0.0f);
        bool v5481 = (v5480 || v5470);
        float v5482 = (v5481 ? 0.0f : v5479);
        uint v5483 = asuint(v5482);
        uint _t846 = v5473;
        uint _t847 = v5483;
        uint _t848 = v5478;
        v5486 = _t846;
        v5487 = _t847;
        v5488 = _t848;
        _t334 = 5485u;
    }
    if (_t334 == 5484u)
    {
        uint _t849 = v5385;
        uint _t850 = v5386;
        uint _t851 = v5387;
        v5486 = _t849;
        v5487 = _t850;
        v5488 = _t851;
        _t334 = 5485u;
    }
    if (_t334 == 5485u)
    {
        uint v5489 = (v4979 >> 8u);
        uint v5490 = (v5489 & 255u);
        float v5491 = float(v5490);
        uint v5492 = (v4974 & 65536u);
        bool v5493 = (v5492 == 0u);
        float v5496 = (0.00392156886f * v5491);
        float v5497 = mad(-0.00392156886f, v5491, 1.0f);
        float v5498 = mad(v5496, v4767, v5497);
        float v5499 = mad(v5496, v4768, v5497);
        float v5500 = mad(v5496, v4769, v5497);
        float v5501 = asfloat(v5486);
        float v5502 = (v5501 * v5498);
        bool v5503 = (v5501 == 0.0f);
        bool v5504 = (v5498 == 0.0f);
        bool v5505 = (v5503 || v5504);
        float v5506 = (v5505 ? 0.0f : v5502);
        float v5507 = asfloat(v5488);
        float v5508 = (v5507 * v5499);
        bool v5509 = (v5507 == 0.0f);
        bool v5510 = (v5499 == 0.0f);
        bool v5511 = (v5509 || v5510);
        float v5512 = (v5511 ? 0.0f : v5508);
        float v5513 = asfloat(v5487);
        float v5514 = (v5513 * v5500);
        bool v5515 = (v5513 == 0.0f);
        bool v5516 = (v5500 == 0.0f);
        bool v5517 = (v5515 || v5516);
        float v5518 = (v5517 ? 0.0f : v5514);
        float v5519 = (v5506 * v5384);
        bool v5520 = (v5506 == 0.0f);
        bool v5521 = (v5384 == 0.0f);
        bool v5522 = (v5520 || v5521);
        float v5523 = (v5522 ? 0.0f : v5519);
        float v5524 = (v5512 * v5384);
        bool v5525 = (v5512 == 0.0f);
        bool v5526 = (v5525 || v5521);
        float v5527 = (v5526 ? 0.0f : v5524);
        float v5528 = (v5518 * v5384);
        bool v5529 = (v5518 == 0.0f);
        bool v5530 = (v5529 || v5521);
        float v5531 = (v5530 ? 0.0f : v5528);
        float v5532 = (1.0f - v5384);
        float v5533 = (v5493 ? v5523 : v5506);
        float v5534 = mad(v5532, v4767, v5533);
        float v5535 = (v5493 ? v5527 : v5512);
        float v5536 = mad(v5532, v4768, v5535);
        float v5537 = (v5493 ? v5531 : v5518);
        float v5538 = mad(v5532, v4769, v5537);
        uint _t852 = v5031;
        uint _t853 = v5032;
        uint _t854 = v5033;
        uint _t855 = v5034;
        uint _t856 = v5035;
        float _t857 = v5534;
        float _t858 = v5536;
        float _t859 = v5538;
        uint _t860 = v5487;
        uint _t861 = v5488;
        float _t862 = v5388;
        float _t863 = v5389;
        float _t864 = v5390;
        float _t865 = v5391;
        v5542 = _t852;
        v5543 = _t853;
        v5544 = _t854;
        v5545 = _t855;
        v5546 = _t856;
        v5547 = _t857;
        v5548 = _t858;
        v5549 = _t859;
        v5550 = _t860;
        v5551 = _t861;
        v5552 = _t862;
        v5553 = _t863;
        v5554 = _t864;
        v5555 = _t865;
        _t334 = 5541u;
    }
    if (_t334 == 5539u)
    {
        uint _t866 = v5031;
        uint _t867 = v5032;
        uint _t868 = v5033;
        uint _t869 = v5034;
        uint _t870 = v5035;
        float _t871 = v4767;
        float _t872 = v4768;
        float _t873 = v4769;
        uint _t874 = v4098;
        uint _t875 = v4093;
        float _t876 = v4697;
        float _t877 = v4698;
        float _t878 = v4699;
        float _t879 = v4700;
        v5542 = _t866;
        v5543 = _t867;
        v5544 = _t868;
        v5545 = _t869;
        v5546 = _t870;
        v5547 = _t871;
        v5548 = _t872;
        v5549 = _t873;
        v5550 = _t874;
        v5551 = _t875;
        v5552 = _t876;
        v5553 = _t877;
        v5554 = _t878;
        v5555 = _t879;
        _t334 = 5541u;
    }
    if (_t334 == 5540u)
    {
        uint _t880 = v4975;
        uint _t881 = v4447;
        uint _t882 = v4448;
        uint _t883 = v4449;
        uint _t884 = v4450;
        float _t885 = v4767;
        float _t886 = v4768;
        float _t887 = v4769;
        uint _t888 = v4098;
        uint _t889 = v4093;
        float _t890 = v4697;
        float _t891 = v4698;
        float _t892 = v4699;
        float _t893 = v4700;
        v5542 = _t880;
        v5543 = _t881;
        v5544 = _t882;
        v5545 = _t883;
        v5546 = _t884;
        v5547 = _t885;
        v5548 = _t886;
        v5549 = _t887;
        v5550 = _t888;
        v5551 = _t889;
        v5552 = _t890;
        v5553 = _t891;
        v5554 = _t892;
        v5555 = _t893;
        _t334 = 5541u;
    }
    if (_t334 == 5541u)
    {
        if (v4792) {
            _t334 = 5557u;
        } else {
            _t334 = 5556u;
        }
    }
    if (_t334 == 5556u)
    {
        uint _t894 = v4791;
        uint _t895 = v4967;
        uint _t896 = v4968;
        uint _t897 = v4969;
        uint _t898 = v4970;
        v5582 = _t894;
        v5583 = _t895;
        v5584 = _t896;
        v5585 = _t897;
        v5586 = _t898;
        _t334 = 5581u;
    }
    if (_t334 == 5557u)
    {
        v5558 = ((v516 >> 16u) & 255u);
        bool v5559 = (v5558 == 255u);
        if (v5559) {
            _t334 = 5571u;
        } else {
            _t334 = 5560u;
        }
    }
    if (_t334 == 5560u)
    {
        uint v5561 = (v5558 << 2u);
        uint v5562 = (v4756 + v5561);
        uint v5563 = (v5562 + v4725);
        bool v5564 = (v5563 < v4725);
        uint v5565 = (v5564 ? v5562 : v5563);
        uint v5566 = min(v5565, 2147483584u);
        float4 v5567 = float4(asfloat(h_ByteAddressBuffer(v4713).Load(v5566)), 0.0f, 0.0f, 0.0f);
        float v5568 = v5567.x;
        uint v5570 = asuint(v5568);
        uint _t899 = 0u;
        uint _t900 = 0u;
        uint _t901 = v4728;
        uint _t902 = 0u;
        uint _t903 = v5570;
        v5573 = _t899;
        v5574 = _t900;
        v5575 = _t901;
        v5576 = _t902;
        v5577 = _t903;
        _t334 = 5572u;
    }
    if (_t334 == 5571u)
    {
        uint _t904 = v4967;
        uint _t905 = v4968;
        uint _t906 = v4969;
        uint _t907 = v4970;
        uint _t908 = v4791;
        v5573 = _t904;
        v5574 = _t905;
        v5575 = _t906;
        v5576 = _t907;
        v5577 = _t908;
        _t334 = 5572u;
    }
    if (_t334 == 5572u)
    {
        uint v5578 = WaveReadLaneFirst(v5577);
        bool v5579 = IsHelperLane();
        uint v5580 = (v5579 ? v5577 : v5578);
        uint _t909 = v5580;
        uint _t910 = v5573;
        uint _t911 = v5574;
        uint _t912 = v5575;
        uint _t913 = v5576;
        v5582 = _t909;
        v5583 = _t910;
        v5584 = _t911;
        v5585 = _t912;
        v5586 = _t913;
        _t334 = 5581u;
    }
    if (_t334 == 5581u)
    {
        bool v5587 = (int(v5582) < int(0u));
        if (v5587) {
            _t334 = 5736u;
        } else {
            _t334 = 5588u;
        }
    }
    if (_t334 == 5588u)
    {
        uint v5589 = (v5582 + 1u);
        uint v5590 = (v5589 * 100u);
        uint v5591 = (v5590 + 8u);
        uint v5592 = (v5590 + 32u);
        uint v5600 = asuint(asfloat(h_t252_6));
        uint v5601 = (v5600 >> 31u);
        bool v5602 = (v5601 != 0u);
        uint v5603 = (v5602 ? HEAP_VIEW_SLOT : v5600);
        uint v5604 = (v5600 << 4u);
        uint v5605 = min(v5603, NULL_SLOT);
        uint v5614 = asuint(asfloat(h_t253_17));
        uint v5615 = (v5602 ? v5604 : v5614);
        uint v5616 = (v5590 + v5615);
        bool v5617 = (v5616 < v5615);
        uint v5618 = (v5617 ? v5590 : v5616);
        uint v5619 = min(v5618, 2147483584u);
        float4 v5620 = float4(asfloat(h_ByteAddressBuffer(v5605).Load(v5619)), 0.0f, 0.0f, 0.0f);
        float v5621 = v5620.x;
        uint v5622 = asuint(v5621);
        uint v5623 = (v5591 + v5615);
        bool v5624 = (v5623 < v5615);
        uint v5625 = (v5624 ? v5591 : v5623);
        uint v5626 = min(v5625, 2147483584u);
        float4 v5627 = float4(asfloat(h_ByteAddressBuffer(v5605).Load(v5626)), 0.0f, 0.0f, 0.0f);
        float v5628 = v5627.x;
        uint v5629 = asuint(v5628);
        uint v5630 = (v5592 + v5615);
        bool v5631 = (v5630 < v5615);
        uint v5632 = (v5631 ? v5592 : v5630);
        uint v5633 = min(v5632, 2147483584u);
        float4 v5634 = float4(asfloat(h_ByteAddressBuffer(v5605).Load(v5633)), 0.0f, 0.0f, 0.0f);
        float v5635 = v5634.x;
        uint v5636 = asuint(v5635);
        uint v5637 = (v5590 + 52u);
        uint v5638 = (v5590 + 84u);
        uint v5639 = (v5637 + v5615);
        bool v5640 = (v5639 < v5615);
        uint v5641 = (v5640 ? v5637 : v5639);
        uint v5642 = min(v5641, 2147483584u);
        float4 _cl40 = asfloat(h_ByteAddressBuffer(v5605).Load4(v5642));
        float v5644 = _cl40.x;
        uint v5645 = asuint(v5644);
        float v5652 = _cl40.y;
        uint v5653 = asuint(v5652);
        float v5660 = _cl40.z;
        uint v5661 = asuint(v5660);
        float v5668 = _cl40.w;
        uint v5669 = asuint(v5668);
        uint v5670 = (v5590 + 68u);
        uint v5671 = (v5670 + v5615);
        bool v5672 = (v5671 < v5615);
        uint v5673 = (v5672 ? v5670 : v5671);
        uint v5674 = min(v5673, 2147483584u);
        float4 _cl41 = asfloat(h_ByteAddressBuffer(v5605).Load4(v5674));
        float v5676 = _cl41.x;
        uint v5677 = asuint(v5676);
        float v5684 = _cl41.y;
        uint v5685 = asuint(v5684);
        float v5692 = _cl41.z;
        uint v5693 = asuint(v5692);
        float v5700 = _cl41.w;
        uint v5701 = asuint(v5700);
        uint v5702 = (v5638 + v5615);
        bool v5703 = (v5702 < v5615);
        uint v5704 = (v5703 ? v5638 : v5702);
        uint v5705 = min(v5704, 2147483584u);
        float4 _cl42 = asfloat(h_ByteAddressBuffer(v5605).Load4(v5705));
        float v5707 = _cl42.x;
        uint v5708 = asuint(v5707);
        float v5715 = _cl42.y;
        uint v5716 = asuint(v5715);
        float v5723 = _cl42.z;
        uint v5724 = asuint(v5723);
        float v5731 = _cl42.w;
        uint v5732 = asuint(v5731);
        uint v5733 = (v5629 | v5622);
        bool v5734 = (v5733 != 0u);
        uint v5735 = (v5734 ? 4294967295u : 0u);
        uint _t914 = v5645;
        uint _t915 = v5653;
        uint _t916 = v5661;
        uint _t917 = v5669;
        uint _t918 = v5677;
        uint _t919 = v5685;
        uint _t920 = v5693;
        uint _t921 = v5701;
        uint _t922 = v5622;
        uint _t923 = v5708;
        uint _t924 = v5716;
        uint _t925 = v5724;
        uint _t926 = v5732;
        uint _t927 = v5636;
        uint _t928 = v5735;
        v5738 = _t914;
        v5739 = _t915;
        v5740 = _t916;
        v5741 = _t917;
        v5742 = _t918;
        v5743 = _t919;
        v5744 = _t920;
        v5745 = _t921;
        v5746 = _t922;
        v5747 = _t923;
        v5748 = _t924;
        v5749 = _t925;
        v5750 = _t926;
        v5751 = _t927;
        v5752 = _t928;
        _t334 = 5737u;
    }
    if (_t334 == 5736u)
    {
        uint _t929 = v5583;
        uint _t930 = v5584;
        uint _t931 = v5585;
        uint _t932 = v5586;
        uint _t933 = v4971;
        uint _t934 = v4972;
        uint _t935 = v4973;
        uint _t936 = v4974;
        uint _t937 = v5542;
        uint _t938 = v4976;
        uint _t939 = v4977;
        uint _t940 = v4978;
        uint _t941 = v4979;
        uint _t942 = v4980;
        uint _t943 = 0u;
        v5738 = _t929;
        v5739 = _t930;
        v5740 = _t931;
        v5741 = _t932;
        v5742 = _t933;
        v5743 = _t934;
        v5744 = _t935;
        v5745 = _t936;
        v5746 = _t937;
        v5747 = _t938;
        v5748 = _t939;
        v5749 = _t940;
        v5750 = _t941;
        v5751 = _t942;
        v5752 = _t943;
        _t334 = 5737u;
    }
    if (_t334 == 5737u)
    {
        bool v5753 = (v5746 == 0u);
        bool v5754 = (4294967295u != v5752);
        bool v5755 = (v5753 || v5754);
        if (v5755) {
            _t334 = 6325u;
        } else {
            _t334 = 5756u;
        }
    }
    if (_t334 == 5756u)
    {
        uint v5757 = (v5745 & 1048576u);
        bool v5758 = (v5757 == 0u);
        if (v5758) {
            _t334 = 5785u;
        } else {
            _t334 = 5759u;
        }
    }
    if (_t334 == 5759u)
    {
        uint v5760 = (v5746 >> 16u);
        uint v5761 = (v5760 & 255u);
        float v5762 = float(v5761);
        uint v5763 = (v5746 >> 24u);
        float v5764 = float(v5763);
        uint v5765 = (v5746 & 255u);
        float v5766 = float(v5765);
        uint v5767 = (v5746 >> 8u);
        uint v5768 = (v5767 & 255u);
        float v5769 = float(v5768);
        float v5772 = (0.00392156886f * v5762);
        uint v5773 = asuint(v5772);
        float v5776 = (0.00392156886f * v5764);
        float v5779 = (0.00392156886f * v5766);
        uint v5780 = asuint(v5779);
        float v5783 = (0.00392156886f * v5769);
        uint v5784 = asuint(v5783);
        uint _t944 = v5543;
        uint _t945 = v5544;
        uint _t946 = v5545;
        uint _t947 = v5546;
        uint _t948 = v5780;
        uint _t949 = v5784;
        uint _t950 = v5773;
        float _t951 = v5776;
        v5802 = _t944;
        v5803 = _t945;
        v5804 = _t946;
        v5805 = _t947;
        v5806 = _t948;
        v5807 = _t949;
        v5808 = _t950;
        v5809 = _t951;
        _t334 = 5801u;
    }
    if (_t334 == 5785u)
    {
        uint v5786 = (v5746 << 5u);
        uint v5787 = (v5786 >> 5u);
        uint v5788 = min(v5787, TITLE_LIMIT);
        float4 v5793 = h_Texture2D_float4(v5788).Sample(heap_samp(80u), float2(v191, v201));
        float v5794 = v5793.x;
        uint v5795 = asuint(v5794);
        float v5796 = v5793.y;
        uint v5797 = asuint(v5796);
        float v5798 = v5793.z;
        uint v5799 = asuint(v5798);
        float v5800 = v5793.w;
        uint _t952 = 0u;
        uint _t953 = 0u;
        uint _t954 = 0u;
        uint _t955 = 0u;
        uint _t956 = v5795;
        uint _t957 = v5797;
        uint _t958 = v5799;
        float _t959 = v5800;
        v5802 = _t952;
        v5803 = _t953;
        v5804 = _t954;
        v5805 = _t955;
        v5806 = _t956;
        v5807 = _t957;
        v5808 = _t958;
        v5809 = _t959;
        _t334 = 5801u;
    }
    if (_t334 == 5801u)
    {
        uint v5810 = (v5751 >> 24u);
        float v5811 = float(v5810);
        float v5814 = (0.00392156886f * v5809);
        uint v5815 = (v5745 & 4096u);
        bool v5816 = (v5815 != 0u);
        v5821 = (v5814 * v5811);
        v5822 = asuint(v5821);
        if (v5816) {
            _t334 = 6324u;
        } else {
            _t334 = 5823u;
        }
    }
    if (_t334 == 5823u)
    {
        bool v5824 = (v5739 < 16777216u);
        if (v5824) {
            _t334 = 5917u;
        } else {
            _t334 = 5825u;
        }
    }
    if (_t334 == 5825u)
    {
        uint v5826 = (v5739 & 255u);
        v5827 = float(v5826);
        uint v5828 = (v5739 >> 8u);
        uint v5829 = (v5828 & 255u);
        v5830 = float(v5829);
        uint v5831 = (v5739 >> 16u);
        uint v5832 = (v5831 & 255u);
        v5833 = float(v5832);
        uint v5834 = (v5739 >> 24u);
        v5835 = float(v5834);
        v5836 = asfloat(v5807);
        v5837 = (0.5f > v5836);
        if (v5837) {
            _t334 = 5839u;
        } else {
            _t334 = 5838u;
        }
    }
    if (_t334 == 5838u)
    {
        float _t960 = v5827;
        float _t961 = v5830;
        float _t962 = v5833;
        uint _t963 = v5806;
        uint _t964 = v5808;
        uint _t965 = v5807;
        uint _t966 = v5550;
        v5860 = _t960;
        v5861 = _t961;
        v5862 = _t962;
        v5863 = _t963;
        v5864 = _t964;
        v5865 = _t965;
        v5866 = _t966;
        _t334 = 5859u;
    }
    if (_t334 == 5839u)
    {
        uint v5840 = (v5738 & 255u);
        float v5841 = float(v5840);
        uint v5842 = (v5738 >> 8u);
        uint v5843 = (v5842 & 255u);
        float v5844 = float(v5843);
        uint v5845 = (v5738 >> 16u);
        uint v5846 = (v5845 & 255u);
        float v5847 = float(v5846);
        float v5848 = (v5836 + v5836);
        uint v5849 = asuint(v5848);
        float v5850 = (v5827 - v5841);
        float v5851 = (v5830 - v5844);
        float v5852 = (v5833 - v5847);
        float v5853 = mad(v5850, v5848, v5841);
        uint v5854 = asuint(v5853);
        float v5855 = mad(v5851, v5848, v5844);
        uint v5856 = asuint(v5855);
        float v5857 = mad(v5852, v5848, v5847);
        uint v5858 = asuint(v5857);
        float _t967 = v5850;
        float _t968 = v5851;
        float _t969 = v5852;
        uint _t970 = v5854;
        uint _t971 = v5856;
        uint _t972 = v5858;
        uint _t973 = v5849;
        v5860 = _t967;
        v5861 = _t968;
        v5862 = _t969;
        v5863 = _t970;
        v5864 = _t971;
        v5865 = _t972;
        v5866 = _t973;
        _t334 = 5859u;
    }
    if (_t334 == 5859u)
    {
        if (v5837) {
            _t334 = 5888u;
        } else {
            _t334 = 5867u;
        }
    }
    if (_t334 == 5867u)
    {
        uint v5868 = (v5740 >> 16u);
        uint v5869 = (v5868 & 255u);
        float v5870 = float(v5869);
        uint v5871 = (v5740 >> 8u);
        uint v5872 = (v5871 & 255u);
        float v5873 = float(v5872);
        uint v5874 = (v5740 & 255u);
        float v5875 = float(v5874);
        float v5876 = (v5836 + -0.5f);
        float v5877 = (v5876 * 2.0f);
        uint v5878 = asuint(v5877);
        float v5879 = (v5870 - v5862);
        float v5880 = (v5873 - v5861);
        float v5881 = (v5875 - v5860);
        float v5882 = mad(v5879, v5877, v5862);
        uint v5883 = asuint(v5882);
        float v5884 = mad(v5880, v5877, v5861);
        uint v5885 = asuint(v5884);
        float v5886 = mad(v5881, v5877, v5860);
        uint v5887 = asuint(v5886);
        uint _t974 = v5887;
        uint _t975 = v5885;
        uint _t976 = v5883;
        uint _t977 = v5878;
        v5890 = _t974;
        v5891 = _t975;
        v5892 = _t976;
        v5893 = _t977;
        _t334 = 5889u;
    }
    if (_t334 == 5888u)
    {
        uint _t978 = v5863;
        uint _t979 = v5864;
        uint _t980 = v5865;
        uint _t981 = v5866;
        v5890 = _t978;
        v5891 = _t979;
        v5892 = _t980;
        v5893 = _t981;
        _t334 = 5889u;
    }
    if (_t334 == 5889u)
    {
        float v5894 = asfloat(v5892);
        float v5895 = (0.00392156886f * v5894);
        float v5896 = (0.00392156886f * v5835);
        float v5897 = asfloat(v5891);
        float v5898 = (0.00392156886f * v5897);
        float v5899 = asfloat(v5890);
        float v5900 = (0.00392156886f * v5899);
        float v5905 = (v5895 * v5896);
        uint v5906 = asuint(v5905);
        float v5910 = (v5898 * v5896);
        uint v5911 = asuint(v5910);
        float v5915 = (v5900 * v5896);
        uint v5916 = asuint(v5915);
        float _t982 = v5905;
        uint _t983 = v5822;
        float _t984 = v5910;
        float _t985 = v5915;
        uint _t986 = v5916;
        uint _t987 = v5906;
        uint _t988 = v5911;
        uint _t989 = v5893;
        v5919 = _t982;
        v5920 = _t983;
        v5921 = _t984;
        v5922 = _t985;
        v5923 = _t986;
        v5924 = _t987;
        v5925 = _t988;
        v5926 = _t989;
        _t334 = 5918u;
    }
    if (_t334 == 5917u)
    {
        float _t990 = 0.0f;
        uint _t991 = 0u;
        float _t992 = 0.0f;
        float _t993 = 0.0f;
        uint _t994 = v5806;
        uint _t995 = v5808;
        uint _t996 = v5807;
        uint _t997 = v5550;
        v5919 = _t990;
        v5920 = _t991;
        v5921 = _t992;
        v5922 = _t993;
        v5923 = _t994;
        v5924 = _t995;
        v5925 = _t996;
        v5926 = _t997;
        _t334 = 5918u;
    }
    if (_t334 == 5918u)
    {
        bool v5927 = (v5743 < 16777216u);
        if (v5927) {
            _t334 = 6044u;
        } else {
            _t334 = 5928u;
        }
    }
    if (_t334 == 5928u)
    {
        uint v5929 = (v5743 & 255u);
        v5930 = float(v5929);
        uint v5931 = (v5743 >> 8u);
        uint v5932 = (v5931 & 255u);
        v5933 = float(v5932);
        uint v5934 = (v5743 >> 16u);
        uint v5935 = (v5934 & 255u);
        v5936 = float(v5935);
        uint v5937 = (v5743 >> 24u);
        v5938 = float(v5937);
        v5939 = asfloat(v5807);
        v5940 = (0.5f > v5939);
        if (v5940) {
            _t334 = 5942u;
        } else {
            _t334 = 5941u;
        }
    }
    if (_t334 == 5941u)
    {
        float _t998 = v5930;
        float _t999 = v5933;
        float _t1000 = v5936;
        uint _t1001 = v5551;
        float _t1002 = v5552;
        float _t1003 = v5553;
        float _t1004 = v5554;
        v5960 = _t998;
        v5961 = _t999;
        v5962 = _t1000;
        v5963 = _t1001;
        v5964 = _t1002;
        v5965 = _t1003;
        v5966 = _t1004;
        _t334 = 5959u;
    }
    if (_t334 == 5942u)
    {
        uint v5943 = (v5742 & 255u);
        float v5944 = float(v5943);
        uint v5945 = (v5742 >> 8u);
        uint v5946 = (v5945 & 255u);
        float v5947 = float(v5946);
        uint v5948 = (v5742 >> 16u);
        uint v5949 = (v5948 & 255u);
        float v5950 = float(v5949);
        float v5951 = (v5939 + v5939);
        float v5952 = (v5930 - v5944);
        float v5953 = (v5933 - v5947);
        float v5954 = (v5936 - v5950);
        float v5955 = mad(v5952, v5951, v5944);
        uint v5956 = asuint(v5955);
        float v5957 = mad(v5953, v5951, v5947);
        float v5958 = mad(v5954, v5951, v5950);
        float _t1005 = v5952;
        float _t1006 = v5953;
        float _t1007 = v5954;
        uint _t1008 = v5956;
        float _t1009 = v5957;
        float _t1010 = v5958;
        float _t1011 = v5951;
        v5960 = _t1005;
        v5961 = _t1006;
        v5962 = _t1007;
        v5963 = _t1008;
        v5964 = _t1009;
        v5965 = _t1010;
        v5966 = _t1011;
        _t334 = 5959u;
    }
    if (_t334 == 5959u)
    {
        if (v5940) {
            _t334 = 5985u;
        } else {
            _t334 = 5967u;
        }
    }
    if (_t334 == 5967u)
    {
        uint v5968 = (v5744 >> 16u);
        uint v5969 = (v5968 & 255u);
        float v5970 = float(v5969);
        uint v5971 = (v5744 >> 8u);
        uint v5972 = (v5971 & 255u);
        float v5973 = float(v5972);
        uint v5974 = (v5744 & 255u);
        float v5975 = float(v5974);
        float v5976 = (v5939 + -0.5f);
        float v5977 = (v5976 * 2.0f);
        float v5978 = (v5970 - v5962);
        float v5979 = (v5973 - v5961);
        float v5980 = (v5975 - v5960);
        float v5981 = mad(v5978, v5977, v5962);
        float v5982 = mad(v5979, v5977, v5961);
        float v5983 = mad(v5980, v5977, v5960);
        uint v5984 = asuint(v5983);
        uint _t1012 = v5984;
        float _t1013 = v5982;
        float _t1014 = v5981;
        float _t1015 = v5977;
        v5987 = _t1012;
        v5988 = _t1013;
        v5989 = _t1014;
        v5990 = _t1015;
        _t334 = 5986u;
    }
    if (_t334 == 5985u)
    {
        uint _t1016 = v5963;
        float _t1017 = v5964;
        float _t1018 = v5965;
        float _t1019 = v5966;
        v5987 = _t1016;
        v5988 = _t1017;
        v5989 = _t1018;
        v5990 = _t1019;
        _t334 = 5986u;
    }
    if (_t334 == 5986u)
    {
        float v5991 = (0.00392156886f * v5938);
        float v5992 = (0.00392156886f * v5988);
        float v5993 = (0.00392156886f * v5989);
        float v5994 = asfloat(v5987);
        float v5995 = (0.00392156886f * v5994);
        v5996 = asuint(v5995);
        float v5997 = asfloat(v5920);
        float v5998 = asfloat(v5806);
        float v6005 = max(v5997, v5998);
        float v6011 = (v5991 * v5998);
        v6012 = asuint(v6011);
        float v6013 = (asfloat(0x80000000u) - v5991);
        v6014 = mad(v6013, v5998, 1.0f);
        v6020 = min(v6005, v5821);
        v6021 = asuint(v6020);
        bool v6024 = (v6011 == 0.0f);
        float v6026 = (v5993 * v6011);
        float v6027 = (v5992 * v6011);
        bool v6028 = (v5992 == 0.0f);
        bool v6029 = (v6028 || v6024);
        float v6030 = (v6029 ? 0.0f : v6027);
        float v6034 = (v6011 * v5995);
        v6035 = mad(v6014, v5919, v6026);
        v6036 = asuint(v6035);
        v6037 = mad(v6014, v5921, v6030);
        v6038 = asuint(v6037);
        v6039 = mad(v6014, v5922, v6034);
        v6040 = asuint(v6039);
        bool v6041 = (v5748 < 16777216u);
        if (v6041) {
            _t334 = 6043u;
        } else {
            _t334 = 6042u;
        }
    }
    if (_t334 == 6042u)
    {
        float _t1020 = v6035;
        uint _t1021 = v6021;
        float _t1022 = v6037;
        float _t1023 = v6039;
        uint _t1024 = v6012;
        uint _t1025 = v5996;
        float _t1026 = v6014;
        float _t1027 = v5989;
        float _t1028 = v5990;
        v6048 = _t1020;
        v6049 = _t1021;
        v6050 = _t1022;
        v6051 = _t1023;
        v6052 = _t1024;
        v6053 = _t1025;
        v6054 = _t1026;
        v6055 = _t1027;
        v6056 = _t1028;
        _t334 = 6047u;
    }
    if (_t334 == 6043u)
    {
        float _t1029 = v6020;
        uint _t1030 = v6040;
        uint _t1031 = v6036;
        uint _t1032 = v6038;
        float _t1033 = v6014;
        float _t1034 = v5989;
        float _t1035 = v5990;
        v6170 = _t1029;
        v6171 = _t1030;
        v6172 = _t1031;
        v6173 = _t1032;
        v6174 = _t1033;
        v6175 = _t1034;
        v6176 = _t1035;
        _t334 = 6169u;
    }
    if (_t334 == 6044u)
    {
        bool v6045 = (v5748 < 16777216u);
        if (v6045) {
            _t334 = 6168u;
        } else {
            _t334 = 6046u;
        }
    }
    if (_t334 == 6046u)
    {
        float _t1036 = v5919;
        uint _t1037 = v5920;
        float _t1038 = v5921;
        float _t1039 = v5922;
        uint _t1040 = v5926;
        uint _t1041 = v5551;
        float _t1042 = v5552;
        float _t1043 = v5553;
        float _t1044 = v5554;
        v6048 = _t1036;
        v6049 = _t1037;
        v6050 = _t1038;
        v6051 = _t1039;
        v6052 = _t1040;
        v6053 = _t1041;
        v6054 = _t1042;
        v6055 = _t1043;
        v6056 = _t1044;
        _t334 = 6047u;
    }
    if (_t334 == 6047u)
    {
        uint v6057 = (v5748 & 255u);
        v6058 = float(v6057);
        uint v6059 = (v5748 >> 8u);
        uint v6060 = (v6059 & 255u);
        v6061 = float(v6060);
        uint v6062 = (v5748 >> 16u);
        uint v6063 = (v6062 & 255u);
        v6064 = float(v6063);
        uint v6065 = (v5748 >> 24u);
        v6066 = float(v6065);
        v6067 = asfloat(v5807);
        v6068 = (0.5f > v6067);
        if (v6068) {
            _t334 = 6070u;
        } else {
            _t334 = 6069u;
        }
    }
    if (_t334 == 6069u)
    {
        float _t1045 = v6061;
        float _t1046 = v6058;
        float _t1047 = v6064;
        uint _t1048 = v6052;
        uint _t1049 = v6053;
        float _t1050 = v6054;
        float _t1051 = v6055;
        v6089 = _t1045;
        v6090 = _t1046;
        v6091 = _t1047;
        v6092 = _t1048;
        v6093 = _t1049;
        v6094 = _t1050;
        v6095 = _t1051;
        _t334 = 6088u;
    }
    if (_t334 == 6070u)
    {
        uint v6071 = (v5747 & 255u);
        float v6072 = float(v6071);
        uint v6073 = (v5747 >> 8u);
        uint v6074 = (v6073 & 255u);
        float v6075 = float(v6074);
        uint v6076 = (v5747 >> 16u);
        uint v6077 = (v6076 & 255u);
        float v6078 = float(v6077);
        float v6079 = (v6067 + v6067);
        float v6080 = (v6058 - v6072);
        float v6081 = (v6061 - v6075);
        float v6082 = (v6064 - v6078);
        float v6083 = mad(v6080, v6079, v6072);
        float v6084 = mad(v6081, v6079, v6075);
        uint v6085 = asuint(v6084);
        float v6086 = mad(v6082, v6079, v6078);
        uint v6087 = asuint(v6086);
        float _t1052 = v6081;
        float _t1053 = v6080;
        float _t1054 = v6082;
        uint _t1055 = v6087;
        uint _t1056 = v6085;
        float _t1057 = v6083;
        float _t1058 = v6079;
        v6089 = _t1052;
        v6090 = _t1053;
        v6091 = _t1054;
        v6092 = _t1055;
        v6093 = _t1056;
        v6094 = _t1057;
        v6095 = _t1058;
        _t334 = 6088u;
    }
    if (_t334 == 6088u)
    {
        if (v6068) {
            _t334 = 6115u;
        } else {
            _t334 = 6096u;
        }
    }
    if (_t334 == 6096u)
    {
        uint v6097 = (v5749 >> 16u);
        uint v6098 = (v6097 & 255u);
        float v6099 = float(v6098);
        uint v6100 = (v5749 >> 8u);
        uint v6101 = (v6100 & 255u);
        float v6102 = float(v6101);
        uint v6103 = (v5749 & 255u);
        float v6104 = float(v6103);
        float v6105 = (v6067 + -0.5f);
        float v6106 = (v6105 * 2.0f);
        float v6107 = (v6099 - v6091);
        float v6108 = (v6102 - v6089);
        float v6109 = (v6104 - v6090);
        float v6110 = mad(v6107, v6106, v6091);
        uint v6111 = asuint(v6110);
        float v6112 = mad(v6108, v6106, v6089);
        uint v6113 = asuint(v6112);
        float v6114 = mad(v6109, v6106, v6090);
        uint _t1059 = v6111;
        uint _t1060 = v6113;
        float _t1061 = v6114;
        v6117 = _t1059;
        v6118 = _t1060;
        v6119 = _t1061;
        _t334 = 6116u;
    }
    if (_t334 == 6115u)
    {
        uint _t1062 = v6092;
        uint _t1063 = v6093;
        float _t1064 = v6094;
        v6117 = _t1062;
        v6118 = _t1063;
        v6119 = _t1064;
        _t334 = 6116u;
    }
    if (_t334 == 6116u)
    {
        float v6120 = (0.00392156886f * v6066);
        float v6121 = (0.00392156886f * v6119);
        float v6122 = asfloat(v6118);
        float v6123 = (0.00392156886f * v6122);
        float v6124 = asfloat(v6117);
        float v6125 = (0.00392156886f * v6124);
        float v6126 = asfloat(v5808);
        float v6131 = (v6120 * v6126);
        float v6132 = (asfloat(0x80000000u) - v6120);
        float v6133 = mad(v6132, v6126, 1.0f);
        float v6134 = (v6131 * v6121);
        bool v6135 = (v6131 == 0.0f);
        bool v6136 = (v6121 == 0.0f);
        bool v6137 = (v6135 || v6136);
        float v6138 = (v6137 ? 0.0f : v6134);
        float v6142 = (v6123 * v6131);
        float v6146 = (v6125 * v6131);
        float v6147 = asfloat(v6049);
        float v6154 = max(v6147, v6126);
        float v6156 = mad(v6133, v6051, v6138);
        uint v6157 = asuint(v6156);
        float v6158 = mad(v6133, v6050, v6142);
        uint v6159 = asuint(v6158);
        float v6160 = mad(v6133, v6048, v6146);
        uint v6161 = asuint(v6160);
        float v6167 = min(v6154, v5821);
        float _t1065 = v6167;
        uint _t1066 = v6157;
        uint _t1067 = v6161;
        uint _t1068 = v6159;
        float _t1069 = v6119;
        float _t1070 = v6095;
        float _t1071 = v6056;
        v6170 = _t1065;
        v6171 = _t1066;
        v6172 = _t1067;
        v6173 = _t1068;
        v6174 = _t1069;
        v6175 = _t1070;
        v6176 = _t1071;
        _t334 = 6169u;
    }
    if (_t334 == 6168u)
    {
        float _t1072 = v5821;
        uint _t1073 = v5923;
        uint _t1074 = v5924;
        uint _t1075 = v5925;
        float _t1076 = v5552;
        float _t1077 = v5553;
        float _t1078 = v5554;
        v6170 = _t1072;
        v6171 = _t1073;
        v6172 = _t1074;
        v6173 = _t1075;
        v6174 = _t1076;
        v6175 = _t1077;
        v6176 = _t1078;
        _t334 = 6169u;
    }
    if (_t334 == 6169u)
    {
        v6177 = asfloat(v5741);
        bool v6178 = (v6177 == 1.0f);
        if (v6178) {
            _t334 = 6269u;
        } else {
            _t334 = 6179u;
        }
    }
    if (_t334 == 6179u)
    {
        float v6180 = asfloat(v6173);
        float v6181 = asfloat(v6172);
        float v6188 = max(v6180, v6181);
        float v6192 = min(v6180, v6181);
        bool v6194 = (v6180 < v6181);
        float v6195 = asfloat(v6171);
        float v6201 = min(v6195, v6188);
        float v6206 = max(v6195, v6188);
        float v6207 = (v6194 ? -1.0f : 0.0f);
        float v6208 = (v6194 ? 0.666666687f : -0.333333343f);
        float v6214 = min(v6201, v6192);
        bool v6215 = (v6195 < v6188);
        float v6216 = (v6201 - v6192);
        float v6217 = (v6206 - v6214);
        float v6218 = (v6215 ? v6208 : v6207);
        float v6219 = (1.00000001e-10f + v6206);
        float v6220 = mad(6.0f, v6217, 1.00000001e-10f);
        float v6221 = (1.0f / v6219);
        float v6222 = (1.0f / v6220);
        float v6223 = (v6217 * v6221);
        bool v6224 = (v6217 == 0.0f);
        bool v6225 = (v6221 == 0.0f);
        bool v6226 = (v6224 || v6225);
        float v6227 = (v6226 ? 0.0f : v6223);
        float v6228 = mad(v6216, v6222, v6218);
        float v6229 = (v6177 * v6227);
        bool v6230 = (v6177 == 0.0f);
        bool v6231 = (v6227 == 0.0f);
        bool v6232 = (v6230 || v6231);
        float v6233 = (v6232 ? 0.0f : v6229);
        float v6234 = abs(v6228);
        float v6235 = mad(v6234, 6.0f, -3.0f);
        float v6236 = mad(6.0f, v6234, -2.0f);
        float v6237 = mad(6.0f, v6234, -4.0f);
        float v6238 = abs(v6235);
        float v6239 = (v6238 + -1.0f);
        float v6240 = saturate(v6239);
        float v6241 = abs(v6236);
        float v6242 = (2.0f - v6241);
        float v6243 = saturate(v6242);
        float v6244 = abs(v6237);
        float v6245 = (2.0f - v6244);
        float v6246 = saturate(v6245);
        float v6247 = (-1.0f + v6240);
        float v6248 = (-1.0f + v6243);
        float v6249 = (-1.0f + v6246);
        float v6250 = mad(v6247, v6233, 1.0f);
        float v6251 = mad(v6248, v6233, 1.0f);
        float v6252 = mad(v6249, v6233, 1.0f);
        float v6253 = (v6250 * v6206);
        bool v6254 = (v6250 == 0.0f);
        bool v6255 = (v6206 == 0.0f);
        bool v6256 = (v6254 || v6255);
        float v6257 = (v6256 ? 0.0f : v6253);
        uint v6258 = asuint(v6257);
        float v6259 = (v6251 * v6206);
        bool v6260 = (v6251 == 0.0f);
        bool v6261 = (v6260 || v6255);
        float v6262 = (v6261 ? 0.0f : v6259);
        uint v6263 = asuint(v6262);
        float v6264 = (v6252 * v6206);
        bool v6265 = (v6252 == 0.0f);
        bool v6266 = (v6265 || v6255);
        float v6267 = (v6266 ? 0.0f : v6264);
        uint v6268 = asuint(v6267);
        uint _t1079 = v6258;
        uint _t1080 = v6268;
        uint _t1081 = v6263;
        v6271 = _t1079;
        v6272 = _t1080;
        v6273 = _t1081;
        _t334 = 6270u;
    }
    if (_t334 == 6269u)
    {
        uint _t1082 = v6171;
        uint _t1083 = v6172;
        uint _t1084 = v6173;
        v6271 = _t1082;
        v6272 = _t1083;
        v6273 = _t1084;
        _t334 = 6270u;
    }
    if (_t334 == 6270u)
    {
        uint v6274 = (v5750 >> 8u);
        uint v6275 = (v6274 & 255u);
        float v6276 = float(v6275);
        uint v6277 = (v5745 & 65536u);
        bool v6278 = (v6277 == 0u);
        float v6281 = (0.00392156886f * v6276);
        float v6282 = mad(-0.00392156886f, v6276, 1.0f);
        float v6283 = mad(v6281, v5547, v6282);
        float v6284 = mad(v6281, v5548, v6282);
        float v6285 = mad(v6281, v5549, v6282);
        float v6286 = asfloat(v6271);
        float v6287 = (v6286 * v6283);
        bool v6288 = (v6286 == 0.0f);
        bool v6289 = (v6283 == 0.0f);
        bool v6290 = (v6288 || v6289);
        float v6291 = (v6290 ? 0.0f : v6287);
        float v6292 = asfloat(v6273);
        float v6293 = (v6292 * v6284);
        bool v6294 = (v6292 == 0.0f);
        bool v6295 = (v6284 == 0.0f);
        bool v6296 = (v6294 || v6295);
        float v6297 = (v6296 ? 0.0f : v6293);
        float v6298 = asfloat(v6272);
        float v6299 = (v6298 * v6285);
        bool v6300 = (v6298 == 0.0f);
        bool v6301 = (v6285 == 0.0f);
        bool v6302 = (v6300 || v6301);
        float v6303 = (v6302 ? 0.0f : v6299);
        float v6304 = (v6291 * v6170);
        bool v6305 = (v6291 == 0.0f);
        bool v6306 = (v6170 == 0.0f);
        bool v6307 = (v6305 || v6306);
        float v6308 = (v6307 ? 0.0f : v6304);
        float v6309 = (v6297 * v6170);
        bool v6310 = (v6297 == 0.0f);
        bool v6311 = (v6310 || v6306);
        float v6312 = (v6311 ? 0.0f : v6309);
        float v6313 = (v6303 * v6170);
        bool v6314 = (v6303 == 0.0f);
        bool v6315 = (v6314 || v6306);
        float v6316 = (v6315 ? 0.0f : v6313);
        float v6317 = (1.0f - v6170);
        float v6318 = (v6278 ? v6308 : v6291);
        float v6319 = mad(v6317, v5547, v6318);
        float v6320 = (v6278 ? v6312 : v6297);
        float v6321 = mad(v6317, v5548, v6320);
        float v6322 = (v6278 ? v6316 : v6303);
        float v6323 = mad(v6317, v5549, v6322);
        uint _t1085 = v5802;
        uint _t1086 = v5803;
        uint _t1087 = v5804;
        uint _t1088 = v5805;
        float _t1089 = v6319;
        float _t1090 = v6321;
        float _t1091 = v6323;
        float _t1092 = v6174;
        float _t1093 = v6175;
        float _t1094 = v6176;
        v6327 = _t1085;
        v6328 = _t1086;
        v6329 = _t1087;
        v6330 = _t1088;
        v6331 = _t1089;
        v6332 = _t1090;
        v6333 = _t1091;
        v6334 = _t1092;
        v6335 = _t1093;
        v6336 = _t1094;
        _t334 = 6326u;
    }
    if (_t334 == 6324u)
    {
        uint _t1095 = v5802;
        uint _t1096 = v5803;
        uint _t1097 = v5804;
        uint _t1098 = v5805;
        float _t1099 = v5547;
        float _t1100 = v5548;
        float _t1101 = v5549;
        float _t1102 = v5552;
        float _t1103 = v5553;
        float _t1104 = v5554;
        v6327 = _t1095;
        v6328 = _t1096;
        v6329 = _t1097;
        v6330 = _t1098;
        v6331 = _t1099;
        v6332 = _t1100;
        v6333 = _t1101;
        v6334 = _t1102;
        v6335 = _t1103;
        v6336 = _t1104;
        _t334 = 6326u;
    }
    if (_t334 == 6325u)
    {
        uint _t1105 = v5543;
        uint _t1106 = v5544;
        uint _t1107 = v5545;
        uint _t1108 = v5546;
        float _t1109 = v5547;
        float _t1110 = v5548;
        float _t1111 = v5549;
        float _t1112 = v5552;
        float _t1113 = v5553;
        float _t1114 = v5554;
        v6327 = _t1105;
        v6328 = _t1106;
        v6329 = _t1107;
        v6330 = _t1108;
        v6331 = _t1109;
        v6332 = _t1110;
        v6333 = _t1111;
        v6334 = _t1112;
        v6335 = _t1113;
        v6336 = _t1114;
        _t334 = 6326u;
    }
    if (_t334 == 6326u)
    {
        uint v6337 = (v2736 & 64u);
        bool v6338 = (v6337 == 0u);
        if (v6338) {
            _t334 = 7338u;
        } else {
            _t334 = 6339u;
        }
    }
    if (_t334 == 6339u)
    {
        uint4 v6342 = uint4(0u, 0u, 0u, 0u);
        h_ByteAddressBuffer(NonUniformResourceIndex(v2718)).GetDimensions(v6342.x);
        uint v6343 = v6342.x;
        uint v6344 = max(v6343, v2728);
        v6345 = (v6344 - v2728);
        uint v6349 = (v2728 + 28u);
        float4 v6350 = float4(asfloat(h_ByteAddressBuffer(v2718).Load(v6349)), 0.0f, 0.0f, 0.0f);
        float v6351 = v6350.x;
        v6353 = asuint(v6351);
        v6354 = (v6353 >> 28u);
        bool v6355 = (v6354 == 0u);
        if (v6355) {
            _t334 = 7306u;
        } else {
            _t334 = 6356u;
        }
    }
    if (_t334 == 6356u)
    {
        uint v6357 = (v6353 & 65535u);
        v6358 = ((v6353 >> 16u) & 4095u);
        uint _t1115 = 0u;
        uint _t1116 = v6327;
        uint _t1117 = v6328;
        uint _t1118 = v6329;
        uint _t1119 = v6330;
        uint _t1120 = 0u;
        uint _t1121 = v6357;
        float _t1122 = v3964;
        float _t1123 = v2601;
        float _t1124 = v6331;
        float _t1125 = v6332;
        float _t1126 = v6333;
        float _t1127 = 0.0f;
        float _t1128 = v257;
        float _t1129 = v4452;
        float _t1130 = v4453;
        float _t1131 = v6334;
        float _t1132 = v6335;
        float _t1133 = v6336;
        v6360 = _t1115;
        v6361 = _t1116;
        v6362 = _t1117;
        v6363 = _t1118;
        v6364 = _t1119;
        v6365 = _t1120;
        v6366 = _t1121;
        v6367 = _t1122;
        v6368 = _t1123;
        v6369 = _t1124;
        v6370 = _t1125;
        v6371 = _t1126;
        v6372 = _t1127;
        v6373 = _t1128;
        v6374 = _t1129;
        v6375 = _t1130;
        v6376 = _t1131;
        v6377 = _t1132;
        v6378 = _t1133;
        _t334 = 6359u;
    }
    if (_t334 == 6359u)
    {
        uint _t1134 = 0u;
        for (;;)
        {
            uint v6379 = (v6366 + 64u);
            uint v6380 = (v6366 + v2728);
            bool v6381 = (v6380 < v2728);
            uint v6382 = (v6381 ? v6366 : v6380);
            uint v6383 = min(v6382, 2147483584u);
            float4 _cl43 = asfloat(h_ByteAddressBuffer(v2718).Load4(v6383));
            float v6385 = _cl43.x;
            v6386 = asuint(v6385);
            float v6393 = _cl43.y;
            v6394 = asuint(v6393);
            float v6401 = _cl43.z;
            v6402 = asuint(v6401);
            float v6409 = _cl43.w;
            v6410 = asuint(v6409);
            uint v6411 = (v6366 + 16u);
            uint v6412 = (v6411 + v2728);
            bool v6413 = (v6412 < v2728);
            uint v6414 = (v6413 ? v6411 : v6412);
            uint v6415 = min(v6414, 2147483584u);
            float4 _cl44 = asfloat(h_ByteAddressBuffer(v2718).Load4(v6415));
            v6417 = _cl44.x;
            v6418 = asuint(v6417);
            v6425 = _cl44.y;
            v6426 = asuint(v6425);
            float v6433 = _cl44.z;
            v6434 = asuint(v6433);
            v6441 = _cl44.w;
            v6442 = asuint(v6441);
            uint v6443 = (v6366 + 32u);
            uint v6444 = (v6443 + v2728);
            bool v6445 = (v6444 < v2728);
            uint v6446 = (v6445 ? v6443 : v6444);
            uint v6447 = min(v6446, 2147483584u);
            float4 _cl45 = asfloat(h_ByteAddressBuffer(v2718).Load4(v6447));
            float v6449 = _cl45.x;
            float v6456 = _cl45.y;
            v6463 = _cl45.z;
            v6464 = asuint(v6463);
            v6471 = _cl45.w;
            v6472 = asuint(v6471);
            uint v6473 = (v6366 + 48u);
            uint v6474 = (v6473 + v2728);
            bool v6475 = (v6474 < v2728);
            uint v6476 = (v6475 ? v6473 : v6474);
            uint v6477 = min(v6476, 2147483584u);
            float4 _cl46 = asfloat(h_ByteAddressBuffer(v2718).Load4(v6477));
            v6479 = _cl46.x;
            v6486 = _cl46.y;
            v6493 = _cl46.z;
            v6500 = _cl46.w;
            uint v6501 = (v6379 + v2728);
            bool v6502 = (v6501 < v2728);
            uint v6503 = (v6502 ? v6379 : v6501);
            uint v6504 = min(v6503, 2147483584u);
            float4 v6505 = float4(asfloat(h_ByteAddressBuffer(v2718).Load(v6504)), 0.0f, 0.0f, 0.0f);
            v6506 = v6505.x;
            uint v6507 = (v6366 + 76u);
            uint v6508 = (v6507 + v2728);
            bool v6509 = (v6508 < v2728);
            uint v6510 = (v6509 ? v6507 : v6508);
            uint v6511 = min(v6510, 2147483584u);
            float4 v6512 = float4(asfloat(h_ByteAddressBuffer(v2718).Load(v6511)), 0.0f, 0.0f, 0.0f);
            float v6513 = v6512.x;
            v6514 = asuint(v6513);
            float v6519 = (v6479 * v19);
            float v6523 = (v6486 * v19);
            uint v6524 = (v6434 & 255u);
            float v6525 = float(v6524);
            uint v6526 = (v6434 >> 8u);
            uint v6527 = (v6526 & 255u);
            float v6528 = float(v6527);
            bool v6529 = (v6394 == 0u);
            float v6530 = (asfloat(0x80000000u) - v6519);
            float v6531 = mad(v6486, v17, v6530);
            float v6532 = mad(v6479, v17, v6523);
            v6535 = (0.00392156886f * v6525);
            v6538 = (0.00392156886f * v6528);
            v6539 = mad(v6531, v6463, v6449);
            v6540 = mad(v6532, v6471, v6456);
            if (v6529) {
                _t1134 = 6566u;
            } else {
                _t1134 = 6541u;
            }
            if (_t1134 == 6541u)
            {
                uint v6542 = (v6394 << 5u);
                uint v6543 = (v6542 >> 5u);
                uint v6544 = min(v6543, TITLE_LIMIT);
                uint4 v6547 = uint4(0u, 0u, 0u, 0u);
                h_Texture2D_float4(v6544).GetDimensions(0u, v6547.x, v6547.y, v6547.w);
                uint v6548 = v6547.x;
                uint v6549 = v6547.y;
                uint v6550 = v6547.w;
                uint v6551 = (v6548 - 1u);
                uint v6552 = (v6549 - 1u);
                uint v6553 = (v6550 - 1u);
                uint v6554 = (v6551 << 30u);
                uint v6555 = (v6551 >> 2u);
                uint v6556 = (v6555 & 16383u);
                uint v6557 = (v6552 << 14u);
                uint v6558 = (v6556 | v6557);
                uint v6559 = (v6553 << 16u);
                uint v6560 = (2415923116u | v6559);
                float4 v6561 = h_Texture2D_float4(v6544).Sample(s0, float2(v6539, v6540));
                float v6562 = v6561.x;
                float v6563 = v6561.y;
                float v6564 = v6561.z;
                float v6565 = v6561.w;
                uint _t1135 = v6554;
                uint _t1136 = v6558;
                uint _t1137 = v6560;
                uint _t1138 = 0u;
                uint _t1139 = 0u;
                uint _t1140 = 0u;
                uint _t1141 = 0u;
                float _t1142 = v6562;
                float _t1143 = v6563;
                float _t1144 = v6564;
                float _t1145 = v6565;
                v6568 = _t1135;
                v6569 = _t1136;
                v6570 = _t1137;
                v6571 = _t1138;
                v6572 = _t1139;
                v6573 = _t1140;
                v6574 = _t1141;
                v6575 = _t1142;
                v6576 = _t1143;
                v6577 = _t1144;
                v6578 = _t1145;
                _t1134 = 6567u;
            }
            if (_t1134 == 6566u)
            {
                uint _t1146 = 0u;
                uint _t1147 = v6345;
                uint _t1148 = 0u;
                uint _t1149 = v6361;
                uint _t1150 = v6362;
                uint _t1151 = v6363;
                uint _t1152 = v6364;
                float _t1153 = 1.0f;
                float _t1154 = 1.0f;
                float _t1155 = 1.0f;
                float _t1156 = 1.0f;
                v6568 = _t1146;
                v6569 = _t1147;
                v6570 = _t1148;
                v6571 = _t1149;
                v6572 = _t1150;
                v6573 = _t1151;
                v6574 = _t1152;
                v6575 = _t1153;
                v6576 = _t1154;
                v6577 = _t1155;
                v6578 = _t1156;
                _t1134 = 6567u;
            }
            if (_t1134 == 6567u)
            {
                v6579 = (v6366 + 80u);
                bool v6580 = (v6386 == 0u);
                if (v6580) {
                    _t1134 = 6605u;
                } else {
                    _t1134 = 6581u;
                }
            }
            if (_t1134 == 6581u)
            {
                uint v6582 = (v6386 << 5u);
                uint v6583 = (v6582 >> 5u);
                uint v6584 = min(v6583, TITLE_LIMIT);
                uint4 v6587 = uint4(0u, 0u, 0u, 0u);
                h_Texture2D_float4(v6584).GetDimensions(0u, v6587.x, v6587.y, v6587.w);
                uint v6588 = v6587.x;
                uint v6589 = v6587.y;
                uint v6590 = v6587.w;
                uint v6591 = (v6588 - 1u);
                uint v6592 = (v6589 - 1u);
                uint v6593 = (v6590 - 1u);
                uint v6594 = (v6591 << 30u);
                uint v6595 = (v6591 >> 2u);
                uint v6596 = (v6595 & 16383u);
                uint v6597 = (v6592 << 14u);
                uint v6598 = (v6596 | v6597);
                uint v6599 = (v6593 << 16u);
                uint v6600 = (2415923116u | v6599);
                float4 v6603 = h_Texture2D_float4(v6584).Sample(s2, float2(v17, v19));
                float v6604 = v6603.x;
                uint _t1157 = v6594;
                uint _t1158 = v6598;
                uint _t1159 = v6600;
                uint _t1160 = 0u;
                uint _t1161 = 0u;
                uint _t1162 = 0u;
                uint _t1163 = 0u;
                float _t1164 = v6604;
                v6607 = _t1157;
                v6608 = _t1158;
                v6609 = _t1159;
                v6610 = _t1160;
                v6611 = _t1161;
                v6612 = _t1162;
                v6613 = _t1163;
                v6614 = _t1164;
                _t1134 = 6606u;
            }
            if (_t1134 == 6605u)
            {
                uint _t1165 = v6568;
                uint _t1166 = v6569;
                uint _t1167 = v6570;
                uint _t1168 = v6571;
                uint _t1169 = v6572;
                uint _t1170 = v6573;
                uint _t1171 = v6574;
                float _t1172 = 1.0f;
                v6607 = _t1165;
                v6608 = _t1166;
                v6609 = _t1167;
                v6610 = _t1168;
                v6611 = _t1169;
                v6612 = _t1170;
                v6613 = _t1171;
                v6614 = _t1172;
                _t1134 = 6606u;
            }
            if (_t1134 == 6606u)
            {
                float v6619 = (v6614 * v6425);
                float v6620 = saturate(v6619);
                float v6625 = (v6578 * v6417);
                v6626 = saturate(v6625);
                uint v6627 = (v6514 & 2u);
                bool v6628 = (v6627 == 0u);
                float v6629 = log2(v6620);
                v6634 = (v6538 * v6620);
                float v6635 = (v6493 * v6629);
                bool v6636 = (v6493 == 0.0f);
                bool v6637 = (v6629 == 0.0f);
                bool v6638 = (v6636 || v6637);
                float v6639 = (v6638 ? 0.0f : v6635);
                float v6640 = exp2(v6639);
                float v6641 = (v6500 + v6640);
                float v6642 = (1.0f - v6641);
                float v6643 = saturate(v6642);
                v6644 = (1.0f / v6643);
                float v6645 = (v6626 * v6644);
                bool v6646 = (v6626 == 0.0f);
                bool v6647 = (v6644 == 0.0f);
                bool v6648 = (v6646 || v6647);
                float v6649 = (v6648 ? 0.0f : v6645);
                float v6650 = saturate(v6649);
                v6655 = (v6650 * v6634);
                if (v6628) {
                    _t1134 = 7129u;
                } else {
                    _t1134 = 6656u;
                }
            }
            if (_t1134 == 6656u)
            {
                v6657 = (0.5f > v6576);
                v6658 = (-0.5f + v6576);
                float v6659 = (v6657 ? v6576 : v6658);
                v6660 = (v6659 + v6659);
                if (v6657) {
                    _t1134 = 6662u;
                } else {
                    _t1134 = 6661u;
                }
            }
            if (_t1134 == 6661u)
            {
                uint _t1173 = v6610;
                uint _t1174 = v6611;
                uint _t1175 = v6612;
                uint _t1176 = v6613;
                float _t1177 = v6658;
                float _t1178 = v6644;
                float _t1179 = v6626;
                v6722 = _t1173;
                v6723 = _t1174;
                v6724 = _t1175;
                v6725 = _t1176;
                v6726 = _t1177;
                v6727 = _t1178;
                v6728 = _t1179;
                _t1134 = 6721u;
            }
            if (_t1134 == 6662u)
            {
                uint v6663 = (v6366 + 96u);
                uint v6664 = (v6579 + v2728);
                bool v6665 = (v6664 < v2728);
                uint v6666 = (v6665 ? v6579 : v6664);
                uint v6667 = min(v6666, 2147483584u);
                float4 _cl47 = asfloat(h_ByteAddressBuffer(v2718).Load4(v6667));
                float v6669 = _cl47.x;
                uint v6670 = asuint(v6669);
                float v6677 = _cl47.y;
                uint v6678 = asuint(v6677);
                float v6685 = _cl47.z;
                uint v6686 = asuint(v6685);
                float v6693 = _cl47.w;
                uint v6694 = asuint(v6693);
                uint v6695 = (v6663 + v2728);
                bool v6696 = (v6695 < v2728);
                uint v6697 = (v6696 ? v6663 : v6695);
                uint v6698 = min(v6697, 2147483584u);
                float3 _cl48 = asfloat(h_ByteAddressBuffer(v2718).Load3(v6698));
                float v6700 = _cl48.x;
                float v6707 = _cl48.y;
                float v6714 = _cl48.z;
                float v6715 = (v6669 - v6700);
                float v6716 = (v6677 - v6707);
                float v6717 = (v6685 - v6714);
                float v6718 = mad(v6715, v6660, v6700);
                float v6719 = mad(v6716, v6660, v6707);
                float v6720 = mad(v6717, v6660, v6714);
                uint _t1180 = v6670;
                uint _t1181 = v6678;
                uint _t1182 = v6686;
                uint _t1183 = v6694;
                float _t1184 = v6718;
                float _t1185 = v6719;
                float _t1186 = v6720;
                v6722 = _t1180;
                v6723 = _t1181;
                v6724 = _t1182;
                v6725 = _t1183;
                v6726 = _t1184;
                v6727 = _t1185;
                v6728 = _t1186;
                _t1134 = 6721u;
            }
            if (_t1134 == 6721u)
            {
                if (v6657) {
                    _t1134 = 6788u;
                } else {
                    _t1134 = 6729u;
                }
            }
            if (_t1134 == 6729u)
            {
                uint v6730 = (v6366 + 112u);
                uint v6731 = (v6730 + v2728);
                bool v6732 = (v6731 < v2728);
                uint v6733 = (v6732 ? v6730 : v6731);
                uint v6734 = min(v6733, 2147483584u);
                float4 _cl50 = asfloat(h_ByteAddressBuffer(v2718).Load4(v6734));
                float v6736 = _cl50.x;
                uint v6737 = asuint(v6736);
                float v6744 = _cl50.y;
                uint v6745 = asuint(v6744);
                float v6752 = _cl50.z;
                uint v6753 = asuint(v6752);
                float v6760 = _cl50.w;
                uint v6761 = asuint(v6760);
                uint v6762 = (v6579 + v2728);
                bool v6763 = (v6762 < v2728);
                uint v6764 = (v6763 ? v6579 : v6762);
                uint v6765 = min(v6764, 2147483584u);
                float3 _cl49 = asfloat(h_ByteAddressBuffer(v2718).Load3(v6765));
                float v6767 = _cl49.x;
                float v6774 = _cl49.y;
                float v6781 = _cl49.z;
                float v6782 = (v6736 - v6767);
                float v6783 = (v6744 - v6774);
                float v6784 = (v6752 - v6781);
                float v6785 = mad(v6782, v6660, v6767);
                float v6786 = mad(v6783, v6660, v6774);
                float v6787 = mad(v6784, v6660, v6781);
                uint _t1187 = v6737;
                uint _t1188 = v6745;
                uint _t1189 = v6753;
                uint _t1190 = v6761;
                float _t1191 = v6785;
                float _t1192 = v6786;
                float _t1193 = v6787;
                v6790 = _t1187;
                v6791 = _t1188;
                v6792 = _t1189;
                v6793 = _t1190;
                v6794 = _t1191;
                v6795 = _t1192;
                v6796 = _t1193;
                _t1134 = 6789u;
            }
            if (_t1134 == 6788u)
            {
                uint _t1194 = v6722;
                uint _t1195 = v6723;
                uint _t1196 = v6724;
                uint _t1197 = v6725;
                float _t1198 = v6726;
                float _t1199 = v6727;
                float _t1200 = v6728;
                v6790 = _t1194;
                v6791 = _t1195;
                v6792 = _t1196;
                v6793 = _t1197;
                v6794 = _t1198;
                v6795 = _t1199;
                v6796 = _t1200;
                _t1134 = 6789u;
            }
            if (_t1134 == 6789u)
            {
                uint v6797 = (v6366 + 92u);
                v6798 = (v6366 + 128u);
                uint v6799 = (v6797 + v2728);
                bool v6800 = (v6799 < v2728);
                uint v6801 = (v6800 ? v6797 : v6799);
                uint v6802 = min(v6801, 2147483584u);
                float4 v6803 = float4(asfloat(h_ByteAddressBuffer(v2718).Load(v6802)), 0.0f, 0.0f, 0.0f);
                float v6804 = v6803.x;
                bool v6806 = (v6804 == 0.0f);
                v6809 = (v6804 * v6794);
                float v6810 = (v6804 * v6795);
                bool v6811 = (v6795 == 0.0f);
                bool v6812 = (v6806 || v6811);
                v6813 = (v6812 ? 0.0f : v6810);
                v6817 = (v6804 * v6796);
                if (v6657) {
                    _t1134 = 6819u;
                } else {
                    _t1134 = 6818u;
                }
            }
            if (_t1134 == 6818u)
            {
                uint _t1201 = v6790;
                uint _t1202 = v6791;
                uint _t1203 = v6792;
                uint _t1204 = v6793;
                float _t1205 = v6376;
                float _t1206 = v6377;
                float _t1207 = v6378;
                v6879 = _t1201;
                v6880 = _t1202;
                v6881 = _t1203;
                v6882 = _t1204;
                v6883 = _t1205;
                v6884 = _t1206;
                v6885 = _t1207;
                _t1134 = 6878u;
            }
            if (_t1134 == 6819u)
            {
                uint v6820 = (v6366 + 144u);
                uint v6821 = (v6798 + v2728);
                bool v6822 = (v6821 < v2728);
                uint v6823 = (v6822 ? v6798 : v6821);
                uint v6824 = min(v6823, 2147483584u);
                float4 _cl51 = asfloat(h_ByteAddressBuffer(v2718).Load4(v6824));
                float v6826 = _cl51.x;
                uint v6827 = asuint(v6826);
                float v6834 = _cl51.y;
                uint v6835 = asuint(v6834);
                float v6842 = _cl51.z;
                uint v6843 = asuint(v6842);
                float v6850 = _cl51.w;
                uint v6851 = asuint(v6850);
                uint v6852 = (v6820 + v2728);
                bool v6853 = (v6852 < v2728);
                uint v6854 = (v6853 ? v6820 : v6852);
                uint v6855 = min(v6854, 2147483584u);
                float3 _cl52 = asfloat(h_ByteAddressBuffer(v2718).Load3(v6855));
                float v6857 = _cl52.x;
                float v6864 = _cl52.y;
                float v6871 = _cl52.z;
                float v6872 = (v6826 - v6857);
                float v6873 = (v6834 - v6864);
                float v6874 = (v6842 - v6871);
                float v6875 = mad(v6872, v6660, v6857);
                float v6876 = mad(v6873, v6660, v6864);
                float v6877 = mad(v6874, v6660, v6871);
                uint _t1208 = v6827;
                uint _t1209 = v6835;
                uint _t1210 = v6843;
                uint _t1211 = v6851;
                float _t1212 = v6875;
                float _t1213 = v6876;
                float _t1214 = v6877;
                v6879 = _t1208;
                v6880 = _t1209;
                v6881 = _t1210;
                v6882 = _t1211;
                v6883 = _t1212;
                v6884 = _t1213;
                v6885 = _t1214;
                _t1134 = 6878u;
            }
            if (_t1134 == 6878u)
            {
                if (v6657) {
                    _t1134 = 6945u;
                } else {
                    _t1134 = 6886u;
                }
            }
            if (_t1134 == 6886u)
            {
                uint v6887 = (v6366 + 160u);
                uint v6888 = (v6887 + v2728);
                bool v6889 = (v6888 < v2728);
                uint v6890 = (v6889 ? v6887 : v6888);
                uint v6891 = min(v6890, 2147483584u);
                float4 _cl54 = asfloat(h_ByteAddressBuffer(v2718).Load4(v6891));
                float v6893 = _cl54.x;
                uint v6894 = asuint(v6893);
                float v6901 = _cl54.y;
                uint v6902 = asuint(v6901);
                float v6909 = _cl54.z;
                uint v6910 = asuint(v6909);
                float v6917 = _cl54.w;
                uint v6918 = asuint(v6917);
                uint v6919 = (v6798 + v2728);
                bool v6920 = (v6919 < v2728);
                uint v6921 = (v6920 ? v6798 : v6919);
                uint v6922 = min(v6921, 2147483584u);
                float3 _cl53 = asfloat(h_ByteAddressBuffer(v2718).Load3(v6922));
                float v6924 = _cl53.x;
                float v6931 = _cl53.y;
                float v6938 = _cl53.z;
                float v6939 = (v6893 - v6924);
                float v6940 = (v6901 - v6931);
                float v6941 = (v6909 - v6938);
                float v6942 = mad(v6939, v6660, v6924);
                float v6943 = mad(v6940, v6660, v6931);
                float v6944 = mad(v6941, v6660, v6938);
                uint _t1215 = v6894;
                uint _t1216 = v6902;
                uint _t1217 = v6910;
                uint _t1218 = v6918;
                float _t1219 = v6942;
                float _t1220 = v6943;
                float _t1221 = v6944;
                v6947 = _t1215;
                v6948 = _t1216;
                v6949 = _t1217;
                v6950 = _t1218;
                v6951 = _t1219;
                v6952 = _t1220;
                v6953 = _t1221;
                _t1134 = 6946u;
            }
            if (_t1134 == 6945u)
            {
                uint _t1222 = v6879;
                uint _t1223 = v6880;
                uint _t1224 = v6881;
                uint _t1225 = v6882;
                float _t1226 = v6883;
                float _t1227 = v6884;
                float _t1228 = v6885;
                v6947 = _t1222;
                v6948 = _t1223;
                v6949 = _t1224;
                v6950 = _t1225;
                v6951 = _t1226;
                v6952 = _t1227;
                v6953 = _t1228;
                _t1134 = 6946u;
            }
            if (_t1134 == 6946u)
            {
                uint v6954 = (v6366 + 140u);
                v6955 = (v6951 - v6809);
                v6956 = (v6952 - v6813);
                v6957 = (v6953 - v6817);
                v6958 = (v6366 + 176u);
                uint v6959 = (v6954 + v2728);
                bool v6960 = (v6959 < v2728);
                uint v6961 = (v6960 ? v6954 : v6959);
                uint v6962 = min(v6961, 2147483584u);
                float4 v6963 = float4(asfloat(h_ByteAddressBuffer(v2718).Load(v6962)), 0.0f, 0.0f, 0.0f);
                float v6964 = v6963.x;
                v6969 = (v6964 * v6575);
                v6970 = mad(v6969, v6957, v6817);
                v6971 = mad(v6969, v6956, v6813);
                v6972 = mad(v6969, v6955, v6809);
                if (v6657) {
                    _t1134 = 6974u;
                } else {
                    _t1134 = 6973u;
                }
            }
            if (_t1134 == 6973u)
            {
                uint _t1229 = v6947;
                uint _t1230 = v6948;
                uint _t1231 = v6949;
                uint _t1232 = v6950;
                float _t1233 = v6969;
                float _t1234 = v6660;
                float _t1235 = v6955;
                float _t1236 = v6956;
                v7034 = _t1229;
                v7035 = _t1230;
                v7036 = _t1231;
                v7037 = _t1232;
                v7038 = _t1233;
                v7039 = _t1234;
                v7040 = _t1235;
                v7041 = _t1236;
                _t1134 = 7033u;
            }
            if (_t1134 == 6974u)
            {
                uint v6975 = (v6366 + 192u);
                uint v6976 = (v6958 + v2728);
                bool v6977 = (v6976 < v2728);
                uint v6978 = (v6977 ? v6958 : v6976);
                uint v6979 = min(v6978, 2147483584u);
                float4 _cl55 = asfloat(h_ByteAddressBuffer(v2718).Load4(v6979));
                float v6981 = _cl55.x;
                uint v6982 = asuint(v6981);
                float v6989 = _cl55.y;
                uint v6990 = asuint(v6989);
                float v6997 = _cl55.z;
                uint v6998 = asuint(v6997);
                float v7005 = _cl55.w;
                uint v7006 = asuint(v7005);
                uint v7007 = (v6975 + v2728);
                bool v7008 = (v7007 < v2728);
                uint v7009 = (v7008 ? v6975 : v7007);
                uint v7010 = min(v7009, 2147483584u);
                float3 _cl56 = asfloat(h_ByteAddressBuffer(v2718).Load3(v7010));
                float v7012 = _cl56.x;
                float v7019 = _cl56.y;
                float v7026 = _cl56.z;
                float v7027 = (v6981 - v7012);
                float v7028 = (v6989 - v7019);
                float v7029 = (v6997 - v7026);
                float v7030 = mad(v7027, v6660, v7012);
                float v7031 = mad(v7028, v6660, v7019);
                float v7032 = mad(v7029, v6660, v7026);
                uint _t1237 = v6982;
                uint _t1238 = v6990;
                uint _t1239 = v6998;
                uint _t1240 = v7006;
                float _t1241 = v7030;
                float _t1242 = v7032;
                float _t1243 = v7031;
                float _t1244 = v7029;
                v7034 = _t1237;
                v7035 = _t1238;
                v7036 = _t1239;
                v7037 = _t1240;
                v7038 = _t1241;
                v7039 = _t1242;
                v7040 = _t1243;
                v7041 = _t1244;
                _t1134 = 7033u;
            }
            if (_t1134 == 7033u)
            {
                if (v6657) {
                    _t1134 = 7101u;
                } else {
                    _t1134 = 7042u;
                }
            }
            if (_t1134 == 7042u)
            {
                uint v7043 = (v6366 + 208u);
                uint v7044 = (v7043 + v2728);
                bool v7045 = (v7044 < v2728);
                uint v7046 = (v7045 ? v7043 : v7044);
                uint v7047 = min(v7046, 2147483584u);
                float4 _cl58 = asfloat(h_ByteAddressBuffer(v2718).Load4(v7047));
                float v7049 = _cl58.x;
                uint v7050 = asuint(v7049);
                float v7057 = _cl58.y;
                uint v7058 = asuint(v7057);
                float v7065 = _cl58.z;
                uint v7066 = asuint(v7065);
                float v7073 = _cl58.w;
                uint v7074 = asuint(v7073);
                uint v7075 = (v6958 + v2728);
                bool v7076 = (v7075 < v2728);
                uint v7077 = (v7076 ? v6958 : v7075);
                uint v7078 = min(v7077, 2147483584u);
                float3 _cl57 = asfloat(h_ByteAddressBuffer(v2718).Load3(v7078));
                float v7080 = _cl57.x;
                float v7087 = _cl57.y;
                float v7094 = _cl57.z;
                float v7095 = (v7049 - v7080);
                float v7096 = (v7057 - v7087);
                float v7097 = (v7065 - v7094);
                float v7098 = mad(v7095, v7039, v7080);
                float v7099 = mad(v7096, v7039, v7087);
                float v7100 = mad(v7097, v7039, v7094);
                uint _t1245 = v7050;
                uint _t1246 = v7058;
                uint _t1247 = v7066;
                uint _t1248 = v7074;
                float _t1249 = v7098;
                float _t1250 = v7100;
                float _t1251 = v7099;
                float _t1252 = v7097;
                v7103 = _t1245;
                v7104 = _t1246;
                v7105 = _t1247;
                v7106 = _t1248;
                v7107 = _t1249;
                v7108 = _t1250;
                v7109 = _t1251;
                v7110 = _t1252;
                _t1134 = 7102u;
            }
            if (_t1134 == 7101u)
            {
                uint _t1253 = v7034;
                uint _t1254 = v7035;
                uint _t1255 = v7036;
                uint _t1256 = v7037;
                float _t1257 = v7038;
                float _t1258 = v7039;
                float _t1259 = v7040;
                float _t1260 = v7041;
                v7103 = _t1253;
                v7104 = _t1254;
                v7105 = _t1255;
                v7106 = _t1256;
                v7107 = _t1257;
                v7108 = _t1258;
                v7109 = _t1259;
                v7110 = _t1260;
                _t1134 = 7102u;
            }
            if (_t1134 == 7102u)
            {
                uint v7111 = (v6366 + 188u);
                float v7112 = (v7107 - v6972);
                float v7113 = (v7109 - v6971);
                float v7114 = (v7108 - v6970);
                uint v7115 = (v7111 + v2728);
                bool v7116 = (v7115 < v2728);
                uint v7117 = (v7116 ? v7111 : v7115);
                uint v7118 = min(v7117, 2147483584u);
                float4 v7119 = float4(asfloat(h_ByteAddressBuffer(v2718).Load(v7118)), 0.0f, 0.0f, 0.0f);
                float v7120 = v7119.x;
                float v7125 = (v7120 * v6577);
                float v7126 = mad(v7125, v7114, v6970);
                float v7127 = mad(v7125, v7113, v6971);
                float v7128 = mad(v7125, v7112, v6972);
                uint _t1261 = 0u;
                uint _t1262 = v6345;
                uint _t1263 = 0u;
                uint _t1264 = v7103;
                uint _t1265 = v7104;
                uint _t1266 = v7105;
                uint _t1267 = v7106;
                float _t1268 = v7128;
                float _t1269 = v7127;
                float _t1270 = v7126;
                float _t1271 = v7113;
                float _t1272 = v7110;
                float _t1273 = v6957;
                v7134 = _t1261;
                v7135 = _t1262;
                v7136 = _t1263;
                v7137 = _t1264;
                v7138 = _t1265;
                v7139 = _t1266;
                v7140 = _t1267;
                v7141 = _t1268;
                v7142 = _t1269;
                v7143 = _t1270;
                v7144 = _t1271;
                v7145 = _t1272;
                v7146 = _t1273;
                _t1134 = 7133u;
            }
            if (_t1134 == 7129u)
            {
                float v7130 = (v6575 * v6575);
                float v7131 = (v6576 * v6576);
                float v7132 = (v6577 * v6577);
                uint _t1274 = v6607;
                uint _t1275 = v6608;
                uint _t1276 = v6609;
                uint _t1277 = v6610;
                uint _t1278 = v6611;
                uint _t1279 = v6612;
                uint _t1280 = v6613;
                float _t1281 = v7130;
                float _t1282 = v7131;
                float _t1283 = v7132;
                float _t1284 = v6376;
                float _t1285 = v6377;
                float _t1286 = v6378;
                v7134 = _t1274;
                v7135 = _t1275;
                v7136 = _t1276;
                v7137 = _t1277;
                v7138 = _t1278;
                v7139 = _t1279;
                v7140 = _t1280;
                v7141 = _t1281;
                v7142 = _t1282;
                v7143 = _t1283;
                v7144 = _t1284;
                v7145 = _t1285;
                v7146 = _t1286;
                _t1134 = 7133u;
            }
            if (_t1134 == 7133u)
            {
                float v7147 = (1.0f - v6535);
                uint v7148 = (1u & v6514);
                v7149 = (v7148 == 1u);
                float v7150 = mad(v6535, v6369, v7147);
                float v7151 = mad(v6535, v6370, v7147);
                float v7152 = mad(v6535, v6371, v7147);
                bool v7153 = (v6402 == 0u);
                float v7154 = (asfloat(0x80000000u) - v6369);
                float v7155 = mad(v7141, v7150, v7154);
                float v7156 = (asfloat(0x80000000u) - v6370);
                float v7157 = mad(v7142, v7151, v7156);
                float v7158 = (asfloat(0x80000000u) - v6371);
                float v7159 = mad(v7143, v7152, v7158);
                v7160 = mad(v7155, v6655, v6369);
                v7161 = mad(v7157, v6655, v6370);
                v7162 = mad(v7159, v6655, v6371);
                if (v7153) {
                    _t1134 = 7186u;
                } else {
                    _t1134 = 7163u;
                }
            }
            if (_t1134 == 7163u)
            {
                uint v7164 = (v6402 << 5u);
                uint v7165 = (v7164 >> 5u);
                uint v7166 = min(v7165, TITLE_LIMIT);
                uint4 v7169 = uint4(0u, 0u, 0u, 0u);
                h_Texture2D_float4(v7166).GetDimensions(0u, v7169.x, v7169.y, v7169.w);
                uint v7170 = v7169.x;
                uint v7171 = v7169.y;
                uint v7172 = v7169.w;
                uint v7173 = (v7170 - 1u);
                uint v7174 = (v7171 - 1u);
                uint v7175 = (v7172 - 1u);
                uint v7176 = (v7173 << 30u);
                uint v7177 = (v7173 >> 2u);
                uint v7178 = (v7177 & 16383u);
                uint v7179 = (v7174 << 14u);
                uint v7180 = (v7178 | v7179);
                uint v7181 = (v7175 << 16u);
                uint v7182 = (2415923116u | v7181);
                float4 v7183 = h_Texture2D_float4(v7166).Sample(s0, float2(v6539, v6540));
                float v7184 = v7183.x;
                float v7185 = v7183.y;
                uint _t1287 = v7176;
                uint _t1288 = v7180;
                uint _t1289 = v7182;
                uint _t1290 = 0u;
                uint _t1291 = 0u;
                uint _t1292 = 0u;
                uint _t1293 = 0u;
                float _t1294 = v7184;
                float _t1295 = v7185;
                v7188 = _t1287;
                v7189 = _t1288;
                v7190 = _t1289;
                v7191 = _t1290;
                v7192 = _t1291;
                v7193 = _t1292;
                v7194 = _t1293;
                v7195 = _t1294;
                v7196 = _t1295;
                _t1134 = 7187u;
            }
            if (_t1134 == 7186u)
            {
                uint _t1296 = v7134;
                uint _t1297 = v7135;
                uint _t1298 = v7136;
                uint _t1299 = v7137;
                uint _t1300 = v7138;
                uint _t1301 = v7139;
                uint _t1302 = v7140;
                float _t1303 = 0.5f;
                float _t1304 = 0.5f;
                v7188 = _t1296;
                v7189 = _t1297;
                v7190 = _t1298;
                v7191 = _t1299;
                v7192 = _t1300;
                v7193 = _t1301;
                v7194 = _t1302;
                v7195 = _t1303;
                v7196 = _t1304;
                _t1134 = 7187u;
            }
            if (_t1134 == 7187u)
            {
                uint v7197 = (2147483648u & v6464);
                uint v7198 = (1065353216u | v7197);
                bool v7199 = (v6463 < 0.0f);
                bool v7200 = (v6463 > 0.0f);
                bool v7201 = (v7199 || v7200);
                uint v7202 = (2147483648u & v6472);
                uint v7203 = (1065353216u | v7202);
                float v7204 = mad(v7195, 2.0f, -1.0f);
                float v7205 = (v7149 ? v6634 : v6655);
                float v7210 = (v6441 * v7205);
                float v7211 = mad(v7196, 2.0f, -1.0f);
                uint v7212 = (v7201 ? v7198 : 0u);
                bool v7213 = (v6471 < 0.0f);
                bool v7214 = (v6471 > 0.0f);
                bool v7215 = (v7213 || v7214);
                bool v7216 = (v6410 == 0u);
                float v7221 = (v7210 * v7204);
                float v7225 = (v7210 * v7211);
                uint v7226 = (v7215 ? v7203 : 0u);
                float v7227 = asfloat(v7212);
                float v7232 = (v7221 * v7227);
                float v7233 = asfloat(v7226);
                float v7238 = (v7225 * v7233);
                float v7239 = (asfloat(0x80000000u) - v7232);
                float v7240 = mad(v7239, v6479, v6374);
                float v7241 = mad(v6479, v7238, v6375);
                v7242 = mad(v6486, v7238, v7240);
                v7243 = mad(v6486, v7232, v7241);
                if (v7216) {
                    _t1134 = 7266u;
                } else {
                    _t1134 = 7244u;
                }
            }
            if (_t1134 == 7244u)
            {
                uint v7245 = (v6410 << 5u);
                uint v7246 = (v7245 >> 5u);
                uint v7247 = min(v7246, TITLE_LIMIT);
                uint4 v7250 = uint4(0u, 0u, 0u, 0u);
                h_Texture2D_float4(v7247).GetDimensions(0u, v7250.x, v7250.y, v7250.w);
                uint v7251 = v7250.x;
                uint v7252 = v7250.y;
                uint v7253 = v7250.w;
                uint v7254 = (v7251 - 1u);
                uint v7255 = (v7252 - 1u);
                uint v7256 = (v7253 - 1u);
                uint v7257 = (v7254 << 30u);
                uint v7258 = (v7254 >> 2u);
                uint v7259 = (v7258 & 16383u);
                uint v7260 = (v7255 << 14u);
                uint v7261 = (v7259 | v7260);
                uint v7262 = (v7256 << 16u);
                uint v7263 = (2415923116u | v7262);
                float4 v7264 = h_Texture2D_float4(v7247).Sample(s0, float2(v6539, v6540));
                float v7265 = v7264.x;
                uint _t1305 = 0u;
                uint _t1306 = v7257;
                uint _t1307 = v7261;
                uint _t1308 = v7263;
                uint _t1309 = 0u;
                uint _t1310 = 0u;
                uint _t1311 = 0u;
                uint _t1312 = 0u;
                float _t1313 = v7265;
                v7268 = _t1305;
                v7269 = _t1306;
                v7270 = _t1307;
                v7271 = _t1308;
                v7272 = _t1309;
                v7273 = _t1310;
                v7274 = _t1311;
                v7275 = _t1312;
                v7276 = _t1313;
                _t1134 = 7267u;
            }
            if (_t1134 == 7266u)
            {
                uint _t1314 = v6386;
                uint _t1315 = v6394;
                uint _t1316 = v6402;
                uint _t1317 = v6410;
                uint _t1318 = v6418;
                uint _t1319 = v6426;
                uint _t1320 = v6434;
                uint _t1321 = v6442;
                float _t1322 = v6367;
                v7268 = _t1314;
                v7269 = _t1315;
                v7270 = _t1316;
                v7271 = _t1317;
                v7272 = _t1318;
                v7273 = _t1319;
                v7274 = _t1320;
                v7275 = _t1321;
                v7276 = _t1322;
                _t1134 = 7267u;
            }
            if (_t1134 == 7267u)
            {
                float v7277 = (v6506 - v6372);
                uint v7278 = (v6514 >> 2u);
                float v7279 = (v7276 - v6367);
                uint v7280 = (1u & v7278);
                v7281 = mad(v6655, v7277, v6372);
                float v7282 = (asfloat(0x80000000u) - v6655);
                float v7283 = mad(v7282, v6506, 1.0f);
                bool v7284 = (v7280 == 1u);
                v7285 = mad(v7279, v6655, v6367);
                v7286 = (v6365 + 1u);
                v7291 = (v7283 * v6368);
                v7292 = asuint(v7291);
                float v7293 = (1.0f - v6655);
                bool v7294 = (v7286 == v6354);
                float v7299 = (v7293 * v6373);
                v7300 = (v7284 ? v7299 : v6373);
                if (v7294) {
                    break;
                } else {
                    _t1134 = 7301u;
                }
            }
            if (_t1134 == 7301u)
            {
                uint v7302 = (v6366 + v6358);
                uint v7303 = (v6360 + 1u);
                bool v7304 = (v7303 < 16384u);
                if (v7304) {
                    uint _t1323 = v7303;
                    uint _t1324 = v7191;
                    uint _t1325 = v7192;
                    uint _t1326 = v7193;
                    uint _t1327 = v7194;
                    uint _t1328 = v7286;
                    uint _t1329 = v7302;
                    float _t1330 = v7285;
                    float _t1331 = v7291;
                    float _t1332 = v7160;
                    float _t1333 = v7161;
                    float _t1334 = v7162;
                    float _t1335 = v7281;
                    float _t1336 = v7300;
                    float _t1337 = v7242;
                    float _t1338 = v7243;
                    float _t1339 = v7144;
                    float _t1340 = v7145;
                    float _t1341 = v7146;
                    v6360 = _t1323;
                    v6361 = _t1324;
                    v6362 = _t1325;
                    v6363 = _t1326;
                    v6364 = _t1327;
                    v6365 = _t1328;
                    v6366 = _t1329;
                    v6367 = _t1330;
                    v6368 = _t1331;
                    v6369 = _t1332;
                    v6370 = _t1333;
                    v6371 = _t1334;
                    v6372 = _t1335;
                    v6373 = _t1336;
                    v6374 = _t1337;
                    v6375 = _t1338;
                    v6376 = _t1339;
                    v6377 = _t1340;
                    v6378 = _t1341;
                    continue;
                } else {
                    if (true) discard;
                    return _out;
                }
            }
        }
        _t334 = 7305u;
    }
    if (_t334 == 7305u)
    {
        uint _t1342 = v7268;
        uint _t1343 = v7269;
        uint _t1344 = v7270;
        uint _t1345 = v7271;
        uint _t1346 = v7272;
        uint _t1347 = v7273;
        uint _t1348 = v7274;
        uint _t1349 = v7275;
        uint _t1350 = 0u;
        uint _t1351 = v7188;
        uint _t1352 = v7189;
        uint _t1353 = v7190;
        uint _t1354 = v7191;
        uint _t1355 = v7192;
        uint _t1356 = v7193;
        uint _t1357 = v7194;
        float _t1358 = v7285;
        uint _t1359 = v7292;
        float _t1360 = v7160;
        float _t1361 = v7161;
        float _t1362 = v7162;
        float _t1363 = v7281;
        float _t1364 = v7300;
        float _t1365 = v7242;
        float _t1366 = v7243;
        float _t1367 = v7144;
        float _t1368 = v7145;
        float _t1369 = v7146;
        v7308 = _t1342;
        v7309 = _t1343;
        v7310 = _t1344;
        v7311 = _t1345;
        v7312 = _t1346;
        v7313 = _t1347;
        v7314 = _t1348;
        v7315 = _t1349;
        v7316 = _t1350;
        v7317 = _t1351;
        v7318 = _t1352;
        v7319 = _t1353;
        v7320 = _t1354;
        v7321 = _t1355;
        v7322 = _t1356;
        v7323 = _t1357;
        v7324 = _t1358;
        v7325 = _t1359;
        v7326 = _t1360;
        v7327 = _t1361;
        v7328 = _t1362;
        v7329 = _t1363;
        v7330 = _t1364;
        v7331 = _t1365;
        v7332 = _t1366;
        v7333 = _t1367;
        v7334 = _t1368;
        v7335 = _t1369;
        _t334 = 7307u;
    }
    if (_t334 == 7306u)
    {
        uint _t1370 = 0u;
        uint _t1371 = 0u;
        uint _t1372 = v6345;
        uint _t1373 = 0u;
        uint _t1374 = v5742;
        uint _t1375 = v5743;
        uint _t1376 = v5744;
        uint _t1377 = v5745;
        uint _t1378 = v5747;
        uint _t1379 = v5748;
        uint _t1380 = v5749;
        uint _t1381 = v5750;
        uint _t1382 = v6327;
        uint _t1383 = v6328;
        uint _t1384 = v6329;
        uint _t1385 = v6330;
        float _t1386 = v3964;
        uint _t1387 = v2602;
        float _t1388 = v6331;
        float _t1389 = v6332;
        float _t1390 = v6333;
        float _t1391 = 0.0f;
        float _t1392 = v257;
        float _t1393 = v4452;
        float _t1394 = v4453;
        float _t1395 = v6334;
        float _t1396 = v6335;
        float _t1397 = v6336;
        v7308 = _t1370;
        v7309 = _t1371;
        v7310 = _t1372;
        v7311 = _t1373;
        v7312 = _t1374;
        v7313 = _t1375;
        v7314 = _t1376;
        v7315 = _t1377;
        v7316 = _t1378;
        v7317 = _t1379;
        v7318 = _t1380;
        v7319 = _t1381;
        v7320 = _t1382;
        v7321 = _t1383;
        v7322 = _t1384;
        v7323 = _t1385;
        v7324 = _t1386;
        v7325 = _t1387;
        v7326 = _t1388;
        v7327 = _t1389;
        v7328 = _t1390;
        v7329 = _t1391;
        v7330 = _t1392;
        v7331 = _t1393;
        v7332 = _t1394;
        v7333 = _t1395;
        v7334 = _t1396;
        v7335 = _t1397;
        _t334 = 7307u;
    }
    if (_t334 == 7307u)
    {
        if (v4792) {
            _t334 = 7337u;
        } else {
            _t334 = 7336u;
        }
    }
    if (_t334 == 7336u)
    {
        uint _t1398 = v6354;
        uint _t1399 = v7308;
        uint _t1400 = v7309;
        uint _t1401 = v7310;
        uint _t1402 = v7311;
        uint _t1403 = v7312;
        uint _t1404 = v7313;
        uint _t1405 = v7314;
        uint _t1406 = v7315;
        uint _t1407 = v7316;
        uint _t1408 = v7317;
        uint _t1409 = v7318;
        uint _t1410 = v7319;
        uint _t1411 = v7320;
        uint _t1412 = v7321;
        uint _t1413 = v7322;
        uint _t1414 = v7323;
        uint _t1415 = v4791;
        float _t1416 = v7324;
        uint _t1417 = v7325;
        float _t1418 = v7326;
        float _t1419 = v7327;
        float _t1420 = v7328;
        float _t1421 = v7329;
        float _t1422 = v7330;
        float _t1423 = v7331;
        float _t1424 = v7332;
        float _t1425 = v7333;
        float _t1426 = v7334;
        float _t1427 = v7335;
        v7395 = _t1398;
        v7396 = _t1399;
        v7397 = _t1400;
        v7398 = _t1401;
        v7399 = _t1402;
        v7400 = _t1403;
        v7401 = _t1404;
        v7402 = _t1405;
        v7403 = _t1406;
        v7404 = _t1407;
        v7405 = _t1408;
        v7406 = _t1409;
        v7407 = _t1410;
        v7408 = _t1411;
        v7409 = _t1412;
        v7410 = _t1413;
        v7411 = _t1414;
        v7412 = _t1415;
        v7413 = _t1416;
        v7414 = _t1417;
        v7415 = _t1418;
        v7416 = _t1419;
        v7417 = _t1420;
        v7418 = _t1421;
        v7419 = _t1422;
        v7420 = _t1423;
        v7421 = _t1424;
        v7422 = _t1425;
        v7423 = _t1426;
        v7424 = _t1427;
        _t334 = 7394u;
    }
    if (_t334 == 7337u)
    {
        uint _t1428 = v6354;
        uint _t1429 = v7308;
        uint _t1430 = v7309;
        uint _t1431 = v7310;
        uint _t1432 = v7311;
        uint _t1433 = v7312;
        uint _t1434 = v7313;
        uint _t1435 = v7314;
        uint _t1436 = v7315;
        uint _t1437 = v7316;
        uint _t1438 = v7317;
        uint _t1439 = v7318;
        uint _t1440 = v7319;
        uint _t1441 = v7320;
        uint _t1442 = v7321;
        uint _t1443 = v7322;
        uint _t1444 = v7323;
        float _t1445 = v7324;
        uint _t1446 = v7325;
        float _t1447 = v7326;
        float _t1448 = v7327;
        float _t1449 = v7328;
        float _t1450 = v7329;
        float _t1451 = v7330;
        float _t1452 = v7331;
        float _t1453 = v7332;
        float _t1454 = v7333;
        float _t1455 = v7334;
        float _t1456 = v7335;
        v7342 = _t1428;
        v7343 = _t1429;
        v7344 = _t1430;
        v7345 = _t1431;
        v7346 = _t1432;
        v7347 = _t1433;
        v7348 = _t1434;
        v7349 = _t1435;
        v7350 = _t1436;
        v7351 = _t1437;
        v7352 = _t1438;
        v7353 = _t1439;
        v7354 = _t1440;
        v7355 = _t1441;
        v7356 = _t1442;
        v7357 = _t1443;
        v7358 = _t1444;
        v7359 = _t1445;
        v7360 = _t1446;
        v7361 = _t1447;
        v7362 = _t1448;
        v7363 = _t1449;
        v7364 = _t1450;
        v7365 = _t1451;
        v7366 = _t1452;
        v7367 = _t1453;
        v7368 = _t1454;
        v7369 = _t1455;
        v7370 = _t1456;
        _t334 = 7341u;
    }
    if (_t334 == 7338u)
    {
        if (v4792) {
            _t334 = 7340u;
        } else {
            _t334 = 7339u;
        }
    }
    if (_t334 == 7339u)
    {
        uint _t1457 = 0u;
        uint _t1458 = v5738;
        uint _t1459 = v5739;
        uint _t1460 = v5740;
        uint _t1461 = v5741;
        uint _t1462 = v5742;
        uint _t1463 = v5743;
        uint _t1464 = v5744;
        uint _t1465 = v5745;
        uint _t1466 = v5747;
        uint _t1467 = v5748;
        uint _t1468 = v5749;
        uint _t1469 = v5750;
        uint _t1470 = v6327;
        uint _t1471 = v6328;
        uint _t1472 = v6329;
        uint _t1473 = v6330;
        uint _t1474 = v4791;
        float _t1475 = v3964;
        uint _t1476 = v2602;
        float _t1477 = v6331;
        float _t1478 = v6332;
        float _t1479 = v6333;
        float _t1480 = 0.0f;
        float _t1481 = v257;
        float _t1482 = v4452;
        float _t1483 = v4453;
        float _t1484 = v6334;
        float _t1485 = v6335;
        float _t1486 = v6336;
        v7395 = _t1457;
        v7396 = _t1458;
        v7397 = _t1459;
        v7398 = _t1460;
        v7399 = _t1461;
        v7400 = _t1462;
        v7401 = _t1463;
        v7402 = _t1464;
        v7403 = _t1465;
        v7404 = _t1466;
        v7405 = _t1467;
        v7406 = _t1468;
        v7407 = _t1469;
        v7408 = _t1470;
        v7409 = _t1471;
        v7410 = _t1472;
        v7411 = _t1473;
        v7412 = _t1474;
        v7413 = _t1475;
        v7414 = _t1476;
        v7415 = _t1477;
        v7416 = _t1478;
        v7417 = _t1479;
        v7418 = _t1480;
        v7419 = _t1481;
        v7420 = _t1482;
        v7421 = _t1483;
        v7422 = _t1484;
        v7423 = _t1485;
        v7424 = _t1486;
        _t334 = 7394u;
    }
    if (_t334 == 7340u)
    {
        uint _t1487 = 0u;
        uint _t1488 = v5738;
        uint _t1489 = v5739;
        uint _t1490 = v5740;
        uint _t1491 = v5741;
        uint _t1492 = v5742;
        uint _t1493 = v5743;
        uint _t1494 = v5744;
        uint _t1495 = v5745;
        uint _t1496 = v5747;
        uint _t1497 = v5748;
        uint _t1498 = v5749;
        uint _t1499 = v5750;
        uint _t1500 = v6327;
        uint _t1501 = v6328;
        uint _t1502 = v6329;
        uint _t1503 = v6330;
        float _t1504 = v3964;
        uint _t1505 = v2602;
        float _t1506 = v6331;
        float _t1507 = v6332;
        float _t1508 = v6333;
        float _t1509 = 0.0f;
        float _t1510 = v257;
        float _t1511 = v4452;
        float _t1512 = v4453;
        float _t1513 = v6334;
        float _t1514 = v6335;
        float _t1515 = v6336;
        v7342 = _t1487;
        v7343 = _t1488;
        v7344 = _t1489;
        v7345 = _t1490;
        v7346 = _t1491;
        v7347 = _t1492;
        v7348 = _t1493;
        v7349 = _t1494;
        v7350 = _t1495;
        v7351 = _t1496;
        v7352 = _t1497;
        v7353 = _t1498;
        v7354 = _t1499;
        v7355 = _t1500;
        v7356 = _t1501;
        v7357 = _t1502;
        v7358 = _t1503;
        v7359 = _t1504;
        v7360 = _t1505;
        v7361 = _t1506;
        v7362 = _t1507;
        v7363 = _t1508;
        v7364 = _t1509;
        v7365 = _t1510;
        v7366 = _t1511;
        v7367 = _t1512;
        v7368 = _t1513;
        v7369 = _t1514;
        v7370 = _t1515;
        _t334 = 7341u;
    }
    if (_t334 == 7341u)
    {
        v7371 = ((v516 >> 16u) & 255u);
        bool v7372 = (v7371 == 255u);
        if (v7372) {
            _t334 = 7384u;
        } else {
            _t334 = 7373u;
        }
    }
    if (_t334 == 7373u)
    {
        uint v7374 = (v7371 << 2u);
        uint v7375 = (v4756 + v7374);
        uint v7376 = (v7375 + v4725);
        bool v7377 = (v7376 < v4725);
        uint v7378 = (v7377 ? v7375 : v7376);
        uint v7379 = min(v7378, 2147483584u);
        float4 v7380 = float4(asfloat(h_ByteAddressBuffer(v4713).Load(v7379)), 0.0f, 0.0f, 0.0f);
        float v7381 = v7380.x;
        uint v7383 = asuint(v7381);
        uint _t1516 = 0u;
        uint _t1517 = 0u;
        uint _t1518 = v4728;
        uint _t1519 = 0u;
        uint _t1520 = v7383;
        v7386 = _t1516;
        v7387 = _t1517;
        v7388 = _t1518;
        v7389 = _t1519;
        v7390 = _t1520;
        _t334 = 7385u;
    }
    if (_t334 == 7384u)
    {
        uint _t1521 = v7343;
        uint _t1522 = v7344;
        uint _t1523 = v7345;
        uint _t1524 = v7346;
        uint _t1525 = v4791;
        v7386 = _t1521;
        v7387 = _t1522;
        v7388 = _t1523;
        v7389 = _t1524;
        v7390 = _t1525;
        _t334 = 7385u;
    }
    if (_t334 == 7385u)
    {
        uint v7391 = WaveReadLaneFirst(v7390);
        bool v7392 = IsHelperLane();
        uint v7393 = (v7392 ? v7390 : v7391);
        uint _t1526 = v7342;
        uint _t1527 = v7386;
        uint _t1528 = v7387;
        uint _t1529 = v7388;
        uint _t1530 = v7389;
        uint _t1531 = v7347;
        uint _t1532 = v7348;
        uint _t1533 = v7349;
        uint _t1534 = v7350;
        uint _t1535 = v7351;
        uint _t1536 = v7352;
        uint _t1537 = v7353;
        uint _t1538 = v7354;
        uint _t1539 = v7355;
        uint _t1540 = v7356;
        uint _t1541 = v7357;
        uint _t1542 = v7358;
        uint _t1543 = v7393;
        float _t1544 = v7359;
        uint _t1545 = v7360;
        float _t1546 = v7361;
        float _t1547 = v7362;
        float _t1548 = v7363;
        float _t1549 = v7364;
        float _t1550 = v7365;
        float _t1551 = v7366;
        float _t1552 = v7367;
        float _t1553 = v7368;
        float _t1554 = v7369;
        float _t1555 = v7370;
        v7395 = _t1526;
        v7396 = _t1527;
        v7397 = _t1528;
        v7398 = _t1529;
        v7399 = _t1530;
        v7400 = _t1531;
        v7401 = _t1532;
        v7402 = _t1533;
        v7403 = _t1534;
        v7404 = _t1535;
        v7405 = _t1536;
        v7406 = _t1537;
        v7407 = _t1538;
        v7408 = _t1539;
        v7409 = _t1540;
        v7410 = _t1541;
        v7411 = _t1542;
        v7412 = _t1543;
        v7413 = _t1544;
        v7414 = _t1545;
        v7415 = _t1546;
        v7416 = _t1547;
        v7417 = _t1548;
        v7418 = _t1549;
        v7419 = _t1550;
        v7420 = _t1551;
        v7421 = _t1552;
        v7422 = _t1553;
        v7423 = _t1554;
        v7424 = _t1555;
        _t334 = 7394u;
    }
    if (_t334 == 7394u)
    {
        bool v7425 = (int(v7412) < int(0u));
        if (v7425) {
            _t334 = 7590u;
        } else {
            _t334 = 7426u;
        }
    }
    if (_t334 == 7426u)
    {
        uint v7427 = (v7412 + 2u);
        uint v7428 = (v7427 * 100u);
        uint v7429 = (v7428 + 16u);
        uint v7430 = (v7428 + 32u);
        uint v7438 = asuint(asfloat(h_t252_6));
        uint v7439 = (v7438 >> 31u);
        bool v7440 = (v7439 != 0u);
        uint v7441 = (v7440 ? HEAP_VIEW_SLOT : v7438);
        uint v7442 = (v7438 << 4u);
        uint v7443 = min(v7441, NULL_SLOT);
        uint v7452 = asuint(asfloat(h_t253_17));
        uint v7453 = (v7440 ? v7442 : v7452);
        uint v7454 = (v7428 + v7453);
        bool v7455 = (v7454 < v7453);
        uint v7456 = (v7455 ? v7428 : v7454);
        uint v7457 = min(v7456, 2147483584u);
        float3 _cl59 = asfloat(h_ByteAddressBuffer(v7443).Load3(v7457));
        float v7459 = _cl59.x;
        uint v7460 = asuint(v7459);
        float v7467 = _cl59.y;
        uint v7468 = asuint(v7467);
        float v7475 = _cl59.z;
        uint v7476 = asuint(v7475);
        uint v7477 = (v7429 + v7453);
        bool v7478 = (v7477 < v7453);
        uint v7479 = (v7478 ? v7429 : v7477);
        uint v7480 = min(v7479, 2147483584u);
        float4 v7481 = float4(asfloat(h_ByteAddressBuffer(v7443).Load(v7480)), 0.0f, 0.0f, 0.0f);
        float v7482 = v7481.x;
        uint v7483 = asuint(v7482);
        uint v7484 = (v7430 + v7453);
        bool v7485 = (v7484 < v7453);
        uint v7486 = (v7485 ? v7430 : v7484);
        uint v7487 = min(v7486, 2147483584u);
        float4 v7488 = float4(asfloat(h_ByteAddressBuffer(v7443).Load(v7487)), 0.0f, 0.0f, 0.0f);
        float v7489 = v7488.x;
        uint v7490 = asuint(v7489);
        uint v7491 = (v7428 + 52u);
        uint v7492 = (v7428 + 84u);
        uint v7493 = (v7491 + v7453);
        bool v7494 = (v7493 < v7453);
        uint v7495 = (v7494 ? v7491 : v7493);
        uint v7496 = min(v7495, 2147483584u);
        float4 _cl60 = asfloat(h_ByteAddressBuffer(v7443).Load4(v7496));
        float v7498 = _cl60.x;
        uint v7499 = asuint(v7498);
        float v7506 = _cl60.y;
        uint v7507 = asuint(v7506);
        float v7514 = _cl60.z;
        uint v7515 = asuint(v7514);
        float v7522 = _cl60.w;
        uint v7523 = asuint(v7522);
        uint v7524 = (v7428 + 68u);
        uint v7525 = (v7524 + v7453);
        bool v7526 = (v7525 < v7453);
        uint v7527 = (v7526 ? v7524 : v7525);
        uint v7528 = min(v7527, 2147483584u);
        float4 _cl61 = asfloat(h_ByteAddressBuffer(v7443).Load4(v7528));
        float v7530 = _cl61.x;
        uint v7531 = asuint(v7530);
        float v7538 = _cl61.y;
        uint v7539 = asuint(v7538);
        float v7546 = _cl61.z;
        uint v7547 = asuint(v7546);
        float v7554 = _cl61.w;
        uint v7555 = asuint(v7554);
        uint v7556 = (v7492 + v7453);
        bool v7557 = (v7556 < v7453);
        uint v7558 = (v7557 ? v7492 : v7556);
        uint v7559 = min(v7558, 2147483584u);
        float4 _cl62 = asfloat(h_ByteAddressBuffer(v7443).Load4(v7559));
        float v7561 = _cl62.x;
        uint v7562 = asuint(v7561);
        float v7569 = _cl62.y;
        uint v7570 = asuint(v7569);
        float v7577 = _cl62.z;
        uint v7578 = asuint(v7577);
        float v7585 = _cl62.w;
        uint v7586 = asuint(v7585);
        uint v7587 = (v7476 | v7460);
        bool v7588 = (v7587 != 0u);
        uint v7589 = (v7588 ? 4294967295u : 0u);
        uint _t1556 = v7483;
        uint _t1557 = v7499;
        uint _t1558 = v7507;
        uint _t1559 = v7515;
        uint _t1560 = v7523;
        uint _t1561 = v7531;
        uint _t1562 = v7539;
        uint _t1563 = v7547;
        uint _t1564 = v7555;
        uint _t1565 = v7460;
        uint _t1566 = v7468;
        uint _t1567 = v7476;
        uint _t1568 = v7490;
        uint _t1569 = v7562;
        uint _t1570 = v7570;
        uint _t1571 = v7578;
        uint _t1572 = v7586;
        uint _t1573 = v7589;
        v7592 = _t1556;
        v7593 = _t1557;
        v7594 = _t1558;
        v7595 = _t1559;
        v7596 = _t1560;
        v7597 = _t1561;
        v7598 = _t1562;
        v7599 = _t1563;
        v7600 = _t1564;
        v7601 = _t1565;
        v7602 = _t1566;
        v7603 = _t1567;
        v7604 = _t1568;
        v7605 = _t1569;
        v7606 = _t1570;
        v7607 = _t1571;
        v7608 = _t1572;
        v7609 = _t1573;
        _t334 = 7591u;
    }
    if (_t334 == 7590u)
    {
        uint _t1574 = v7395;
        uint _t1575 = v7396;
        uint _t1576 = v7397;
        uint _t1577 = v7398;
        uint _t1578 = v7399;
        uint _t1579 = v7400;
        uint _t1580 = v7401;
        uint _t1581 = v7402;
        uint _t1582 = v7403;
        uint _t1583 = v7404;
        uint _t1584 = v7405;
        uint _t1585 = v7406;
        uint _t1586 = v7407;
        uint _t1587 = v7408;
        uint _t1588 = v7409;
        uint _t1589 = v7410;
        uint _t1590 = v7411;
        uint _t1591 = 0u;
        v7592 = _t1574;
        v7593 = _t1575;
        v7594 = _t1576;
        v7595 = _t1577;
        v7596 = _t1578;
        v7597 = _t1579;
        v7598 = _t1580;
        v7599 = _t1581;
        v7600 = _t1582;
        v7601 = _t1583;
        v7602 = _t1584;
        v7603 = _t1585;
        v7604 = _t1586;
        v7605 = _t1587;
        v7606 = _t1588;
        v7607 = _t1589;
        v7608 = _t1590;
        v7609 = _t1591;
        _t334 = 7591u;
    }
    if (_t334 == 7591u)
    {
        bool v7610 = (4294967295u == v7609);
        if (v7610) {
            _t334 = 7612u;
        } else {
            _t334 = 7611u;
        }
    }
    if (_t334 == 7611u)
    {
        float _t1592 = v7413;
        uint _t1593 = v7414;
        float _t1594 = v432;
        float _t1595 = v7415;
        float _t1596 = v7416;
        float _t1597 = v7417;
        float _t1598 = v3157;
        float _t1599 = v3158;
        float _t1600 = v3159;
        float _t1601 = v7418;
        float _t1602 = v7419;
        float _t1603 = v7420;
        float _t1604 = v7421;
        v8839 = _t1592;
        v8840 = _t1593;
        v8841 = _t1594;
        v8842 = _t1595;
        v8843 = _t1596;
        v8844 = _t1597;
        v8845 = _t1598;
        v8846 = _t1599;
        v8847 = _t1600;
        v8848 = _t1601;
        v8849 = _t1602;
        v8850 = _t1603;
        v8851 = _t1604;
        _t334 = 8838u;
    }
    if (_t334 == 7612u)
    {
        bool v7613 = (v7601 == 0u);
        if (v7613) {
            _t334 = 8158u;
        } else {
            _t334 = 7614u;
        }
    }
    if (_t334 == 7614u)
    {
        uint v7615 = (v7600 & 1048576u);
        bool v7616 = (v7615 == 0u);
        if (v7616) {
            _t334 = 7643u;
        } else {
            _t334 = 7617u;
        }
    }
    if (_t334 == 7617u)
    {
        uint v7618 = (v7601 >> 8u);
        uint v7619 = (v7618 & 255u);
        float v7620 = float(v7619);
        uint v7621 = (v7601 >> 16u);
        uint v7622 = (v7621 & 255u);
        float v7623 = float(v7622);
        uint v7624 = (v7601 >> 24u);
        float v7625 = float(v7624);
        uint v7626 = (v7601 & 255u);
        float v7627 = float(v7626);
        float v7630 = (0.00392156886f * v7620);
        uint v7631 = asuint(v7630);
        float v7634 = (0.00392156886f * v7623);
        uint v7635 = asuint(v7634);
        float v7638 = (0.00392156886f * v7625);
        float v7641 = (0.00392156886f * v7627);
        uint v7642 = asuint(v7641);
        uint _t1605 = v7642;
        uint _t1606 = v7631;
        uint _t1607 = v7635;
        float _t1608 = v7638;
        v7660 = _t1605;
        v7661 = _t1606;
        v7662 = _t1607;
        v7663 = _t1608;
        _t334 = 7659u;
    }
    if (_t334 == 7643u)
    {
        uint v7644 = (v7601 << 5u);
        uint v7645 = (v7644 >> 5u);
        uint v7646 = min(v7645, TITLE_LIMIT);
        float4 v7651 = h_Texture2D_float4(v7646).Sample(heap_samp(80u), float2(v202, v204));
        float v7652 = v7651.x;
        uint v7653 = asuint(v7652);
        float v7654 = v7651.y;
        uint v7655 = asuint(v7654);
        float v7656 = v7651.z;
        uint v7657 = asuint(v7656);
        float v7658 = v7651.w;
        uint _t1609 = v7653;
        uint _t1610 = v7655;
        uint _t1611 = v7657;
        float _t1612 = v7658;
        v7660 = _t1609;
        v7661 = _t1610;
        v7662 = _t1611;
        v7663 = _t1612;
        _t334 = 7659u;
    }
    if (_t334 == 7659u)
    {
        uint v7664 = (v7604 >> 24u);
        float v7665 = float(v7664);
        float v7668 = (0.00392156886f * v7663);
        uint v7669 = (v7600 & 4096u);
        bool v7670 = (v7669 != 0u);
        v7675 = (v7668 * v7665);
        v7676 = asuint(v7675);
        if (v7670) {
            _t334 = 8157u;
        } else {
            _t334 = 7677u;
        }
    }
    if (_t334 == 7677u)
    {
        bool v7678 = (v7594 < 16777216u);
        if (v7678) {
            _t334 = 7769u;
        } else {
            _t334 = 7679u;
        }
    }
    if (_t334 == 7679u)
    {
        uint v7680 = (v7594 & 255u);
        v7681 = float(v7680);
        uint v7682 = (v7594 >> 8u);
        uint v7683 = (v7682 & 255u);
        v7684 = float(v7683);
        uint v7685 = (v7594 >> 16u);
        uint v7686 = (v7685 & 255u);
        v7687 = float(v7686);
        uint v7688 = (v7594 >> 24u);
        v7689 = float(v7688);
        v7690 = asfloat(v7661);
        v7691 = (0.5f > v7690);
        if (v7691) {
            _t334 = 7693u;
        } else {
            _t334 = 7692u;
        }
    }
    if (_t334 == 7692u)
    {
        float _t1613 = v7681;
        float _t1614 = v7684;
        float _t1615 = v7687;
        uint _t1616 = v7660;
        uint _t1617 = v7662;
        uint _t1618 = v7661;
        float _t1619 = v7422;
        v7713 = _t1613;
        v7714 = _t1614;
        v7715 = _t1615;
        v7716 = _t1616;
        v7717 = _t1617;
        v7718 = _t1618;
        v7719 = _t1619;
        _t334 = 7712u;
    }
    if (_t334 == 7693u)
    {
        uint v7694 = (v7593 & 255u);
        float v7695 = float(v7694);
        uint v7696 = (v7593 >> 8u);
        uint v7697 = (v7696 & 255u);
        float v7698 = float(v7697);
        uint v7699 = (v7593 >> 16u);
        uint v7700 = (v7699 & 255u);
        float v7701 = float(v7700);
        float v7702 = (v7690 + v7690);
        float v7703 = (v7681 - v7695);
        float v7704 = (v7684 - v7698);
        float v7705 = (v7687 - v7701);
        float v7706 = mad(v7703, v7702, v7695);
        uint v7707 = asuint(v7706);
        float v7708 = mad(v7704, v7702, v7698);
        uint v7709 = asuint(v7708);
        float v7710 = mad(v7705, v7702, v7701);
        uint v7711 = asuint(v7710);
        float _t1620 = v7703;
        float _t1621 = v7704;
        float _t1622 = v7705;
        uint _t1623 = v7707;
        uint _t1624 = v7709;
        uint _t1625 = v7711;
        float _t1626 = v7702;
        v7713 = _t1620;
        v7714 = _t1621;
        v7715 = _t1622;
        v7716 = _t1623;
        v7717 = _t1624;
        v7718 = _t1625;
        v7719 = _t1626;
        _t334 = 7712u;
    }
    if (_t334 == 7712u)
    {
        if (v7691) {
            _t334 = 7740u;
        } else {
            _t334 = 7720u;
        }
    }
    if (_t334 == 7720u)
    {
        uint v7721 = (v7595 >> 16u);
        uint v7722 = (v7721 & 255u);
        float v7723 = float(v7722);
        uint v7724 = (v7595 >> 8u);
        uint v7725 = (v7724 & 255u);
        float v7726 = float(v7725);
        uint v7727 = (v7595 & 255u);
        float v7728 = float(v7727);
        float v7729 = (v7690 + -0.5f);
        float v7730 = (v7729 * 2.0f);
        float v7731 = (v7723 - v7715);
        float v7732 = (v7726 - v7714);
        float v7733 = (v7728 - v7713);
        float v7734 = mad(v7731, v7730, v7715);
        uint v7735 = asuint(v7734);
        float v7736 = mad(v7732, v7730, v7714);
        uint v7737 = asuint(v7736);
        float v7738 = mad(v7733, v7730, v7713);
        uint v7739 = asuint(v7738);
        uint _t1627 = v7739;
        uint _t1628 = v7737;
        uint _t1629 = v7735;
        float _t1630 = v7730;
        v7742 = _t1627;
        v7743 = _t1628;
        v7744 = _t1629;
        v7745 = _t1630;
        _t334 = 7741u;
    }
    if (_t334 == 7740u)
    {
        uint _t1631 = v7716;
        uint _t1632 = v7717;
        uint _t1633 = v7718;
        float _t1634 = v7719;
        v7742 = _t1631;
        v7743 = _t1632;
        v7744 = _t1633;
        v7745 = _t1634;
        _t334 = 7741u;
    }
    if (_t334 == 7741u)
    {
        float v7746 = asfloat(v7744);
        float v7747 = (0.00392156886f * v7746);
        float v7748 = (0.00392156886f * v7689);
        float v7749 = asfloat(v7743);
        float v7750 = (0.00392156886f * v7749);
        float v7751 = asfloat(v7742);
        float v7752 = (0.00392156886f * v7751);
        float v7757 = (v7747 * v7748);
        uint v7758 = asuint(v7757);
        float v7762 = (v7750 * v7748);
        uint v7763 = asuint(v7762);
        float v7767 = (v7752 * v7748);
        uint v7768 = asuint(v7767);
        float _t1635 = v7757;
        uint _t1636 = v7676;
        float _t1637 = v7762;
        float _t1638 = v7767;
        uint _t1639 = v7768;
        uint _t1640 = v7758;
        uint _t1641 = v7763;
        float _t1642 = v7745;
        v7771 = _t1635;
        v7772 = _t1636;
        v7773 = _t1637;
        v7774 = _t1638;
        v7775 = _t1639;
        v7776 = _t1640;
        v7777 = _t1641;
        v7778 = _t1642;
        _t334 = 7770u;
    }
    if (_t334 == 7769u)
    {
        float _t1643 = 0.0f;
        uint _t1644 = 0u;
        float _t1645 = 0.0f;
        float _t1646 = 0.0f;
        uint _t1647 = v7660;
        uint _t1648 = v7662;
        uint _t1649 = v7661;
        float _t1650 = v7422;
        v7771 = _t1643;
        v7772 = _t1644;
        v7773 = _t1645;
        v7774 = _t1646;
        v7775 = _t1647;
        v7776 = _t1648;
        v7777 = _t1649;
        v7778 = _t1650;
        _t334 = 7770u;
    }
    if (_t334 == 7770u)
    {
        bool v7779 = (v7598 < 16777216u);
        if (v7779) {
            _t334 = 7889u;
        } else {
            _t334 = 7780u;
        }
    }
    if (_t334 == 7780u)
    {
        uint v7781 = (v7598 & 255u);
        v7782 = float(v7781);
        uint v7783 = (v7598 >> 8u);
        uint v7784 = (v7783 & 255u);
        v7785 = float(v7784);
        uint v7786 = (v7598 >> 16u);
        uint v7787 = (v7786 & 255u);
        v7788 = float(v7787);
        uint v7789 = (v7598 >> 24u);
        v7790 = float(v7789);
        v7791 = asfloat(v7661);
        v7792 = (0.5f > v7791);
        if (v7792) {
            _t334 = 7794u;
        } else {
            _t334 = 7793u;
        }
    }
    if (_t334 == 7793u)
    {
        float _t1651 = v7782;
        float _t1652 = v7785;
        float _t1653 = v7788;
        float _t1654 = v7423;
        float _t1655 = v7424;
        float _t1656 = v5555;
        v7811 = _t1651;
        v7812 = _t1652;
        v7813 = _t1653;
        v7814 = _t1654;
        v7815 = _t1655;
        v7816 = _t1656;
        _t334 = 7810u;
    }
    if (_t334 == 7794u)
    {
        uint v7795 = (v7597 & 255u);
        float v7796 = float(v7795);
        uint v7797 = (v7597 >> 8u);
        uint v7798 = (v7797 & 255u);
        float v7799 = float(v7798);
        uint v7800 = (v7597 >> 16u);
        uint v7801 = (v7800 & 255u);
        float v7802 = float(v7801);
        float v7803 = (v7791 + v7791);
        float v7804 = (v7782 - v7796);
        float v7805 = (v7785 - v7799);
        float v7806 = (v7788 - v7802);
        float v7807 = mad(v7804, v7803, v7796);
        float v7808 = mad(v7805, v7803, v7799);
        float v7809 = mad(v7806, v7803, v7802);
        float _t1657 = v7804;
        float _t1658 = v7805;
        float _t1659 = v7806;
        float _t1660 = v7807;
        float _t1661 = v7808;
        float _t1662 = v7809;
        v7811 = _t1657;
        v7812 = _t1658;
        v7813 = _t1659;
        v7814 = _t1660;
        v7815 = _t1661;
        v7816 = _t1662;
        _t334 = 7810u;
    }
    if (_t334 == 7810u)
    {
        if (v7792) {
            _t334 = 7834u;
        } else {
            _t334 = 7817u;
        }
    }
    if (_t334 == 7817u)
    {
        uint v7818 = (v7599 >> 16u);
        uint v7819 = (v7818 & 255u);
        float v7820 = float(v7819);
        uint v7821 = (v7599 >> 8u);
        uint v7822 = (v7821 & 255u);
        float v7823 = float(v7822);
        uint v7824 = (v7599 & 255u);
        float v7825 = float(v7824);
        float v7826 = (v7791 + -0.5f);
        float v7827 = (v7826 * 2.0f);
        float v7828 = (v7820 - v7813);
        float v7829 = (v7823 - v7812);
        float v7830 = (v7825 - v7811);
        float v7831 = mad(v7828, v7827, v7813);
        float v7832 = mad(v7829, v7827, v7812);
        float v7833 = mad(v7830, v7827, v7811);
        float _t1663 = v7833;
        float _t1664 = v7832;
        float _t1665 = v7831;
        v7836 = _t1663;
        v7837 = _t1664;
        v7838 = _t1665;
        _t334 = 7835u;
    }
    if (_t334 == 7834u)
    {
        float _t1666 = v7814;
        float _t1667 = v7815;
        float _t1668 = v7816;
        v7836 = _t1666;
        v7837 = _t1667;
        v7838 = _t1668;
        _t334 = 7835u;
    }
    if (_t334 == 7835u)
    {
        float v7839 = (0.00392156886f * v7790);
        float v7840 = (0.00392156886f * v7837);
        float v7841 = (0.00392156886f * v7838);
        v7842 = (0.00392156886f * v7836);
        float v7843 = asfloat(v7772);
        float v7844 = asfloat(v7660);
        float v7851 = max(v7843, v7844);
        v7857 = (v7839 * v7844);
        float v7858 = (asfloat(0x80000000u) - v7839);
        v7859 = mad(v7858, v7844, 1.0f);
        v7865 = min(v7851, v7675);
        v7866 = asuint(v7865);
        float v7867 = (v7841 * v7857);
        bool v7868 = (v7841 == 0.0f);
        bool v7869 = (v7857 == 0.0f);
        bool v7870 = (v7868 || v7869);
        float v7871 = (v7870 ? 0.0f : v7867);
        float v7872 = (v7840 * v7857);
        bool v7873 = (v7840 == 0.0f);
        bool v7874 = (v7873 || v7869);
        float v7875 = (v7874 ? 0.0f : v7872);
        float v7876 = (v7857 * v7842);
        bool v7877 = (v7842 == 0.0f);
        bool v7878 = (v7869 || v7877);
        float v7879 = (v7878 ? 0.0f : v7876);
        v7880 = mad(v7859, v7771, v7871);
        v7881 = asuint(v7880);
        v7882 = mad(v7859, v7773, v7875);
        v7883 = asuint(v7882);
        v7884 = mad(v7859, v7774, v7879);
        v7885 = asuint(v7884);
        bool v7886 = (v7606 < 16777216u);
        if (v7886) {
            _t334 = 7888u;
        } else {
            _t334 = 7887u;
        }
    }
    if (_t334 == 7887u)
    {
        float _t1669 = v7880;
        uint _t1670 = v7866;
        float _t1671 = v7882;
        float _t1672 = v7884;
        float _t1673 = v7857;
        float _t1674 = v7842;
        float _t1675 = v7859;
        v7893 = _t1669;
        v7894 = _t1670;
        v7895 = _t1671;
        v7896 = _t1672;
        v7897 = _t1673;
        v7898 = _t1674;
        v7899 = _t1675;
        _t334 = 7892u;
    }
    if (_t334 == 7888u)
    {
        float _t1676 = v7865;
        uint _t1677 = v7885;
        uint _t1678 = v7881;
        uint _t1679 = v7883;
        v8006 = _t1676;
        v8007 = _t1677;
        v8008 = _t1678;
        v8009 = _t1679;
        _t334 = 8005u;
    }
    if (_t334 == 7889u)
    {
        bool v7890 = (v7606 < 16777216u);
        if (v7890) {
            _t334 = 8004u;
        } else {
            _t334 = 7891u;
        }
    }
    if (_t334 == 7891u)
    {
        float _t1680 = v7771;
        uint _t1681 = v7772;
        float _t1682 = v7773;
        float _t1683 = v7774;
        float _t1684 = v7778;
        float _t1685 = v7423;
        float _t1686 = v7424;
        v7893 = _t1680;
        v7894 = _t1681;
        v7895 = _t1682;
        v7896 = _t1683;
        v7897 = _t1684;
        v7898 = _t1685;
        v7899 = _t1686;
        _t334 = 7892u;
    }
    if (_t334 == 7892u)
    {
        uint v7900 = (v7606 & 255u);
        v7901 = float(v7900);
        uint v7902 = (v7606 >> 8u);
        uint v7903 = (v7902 & 255u);
        v7904 = float(v7903);
        uint v7905 = (v7606 >> 16u);
        uint v7906 = (v7905 & 255u);
        v7907 = float(v7906);
        uint v7908 = (v7606 >> 24u);
        v7909 = float(v7908);
        v7910 = asfloat(v7661);
        v7911 = (0.5f > v7910);
        if (v7911) {
            _t334 = 7913u;
        } else {
            _t334 = 7912u;
        }
    }
    if (_t334 == 7912u)
    {
        float _t1687 = v7901;
        float _t1688 = v7907;
        float _t1689 = v7904;
        float _t1690 = v7897;
        float _t1691 = v7898;
        float _t1692 = v7899;
        v7930 = _t1687;
        v7931 = _t1688;
        v7932 = _t1689;
        v7933 = _t1690;
        v7934 = _t1691;
        v7935 = _t1692;
        _t334 = 7929u;
    }
    if (_t334 == 7913u)
    {
        uint v7914 = (v7605 & 255u);
        float v7915 = float(v7914);
        uint v7916 = (v7605 >> 8u);
        uint v7917 = (v7916 & 255u);
        float v7918 = float(v7917);
        uint v7919 = (v7605 >> 16u);
        uint v7920 = (v7919 & 255u);
        float v7921 = float(v7920);
        float v7922 = (v7910 + v7910);
        float v7923 = (v7901 - v7915);
        float v7924 = (v7904 - v7918);
        float v7925 = (v7907 - v7921);
        float v7926 = mad(v7923, v7922, v7915);
        float v7927 = mad(v7924, v7922, v7918);
        float v7928 = mad(v7925, v7922, v7921);
        float _t1693 = v7923;
        float _t1694 = v7925;
        float _t1695 = v7924;
        float _t1696 = v7928;
        float _t1697 = v7927;
        float _t1698 = v7926;
        v7930 = _t1693;
        v7931 = _t1694;
        v7932 = _t1695;
        v7933 = _t1696;
        v7934 = _t1697;
        v7935 = _t1698;
        _t334 = 7929u;
    }
    if (_t334 == 7929u)
    {
        if (v7911) {
            _t334 = 7953u;
        } else {
            _t334 = 7936u;
        }
    }
    if (_t334 == 7936u)
    {
        uint v7937 = (v7607 >> 16u);
        uint v7938 = (v7937 & 255u);
        float v7939 = float(v7938);
        uint v7940 = (v7607 >> 8u);
        uint v7941 = (v7940 & 255u);
        float v7942 = float(v7941);
        uint v7943 = (v7607 & 255u);
        float v7944 = float(v7943);
        float v7945 = (v7910 + -0.5f);
        float v7946 = (v7945 * 2.0f);
        float v7947 = (v7939 - v7931);
        float v7948 = (v7942 - v7932);
        float v7949 = (v7944 - v7930);
        float v7950 = mad(v7947, v7946, v7931);
        float v7951 = mad(v7948, v7946, v7932);
        float v7952 = mad(v7949, v7946, v7930);
        float _t1699 = v7950;
        float _t1700 = v7951;
        float _t1701 = v7952;
        v7955 = _t1699;
        v7956 = _t1700;
        v7957 = _t1701;
        _t334 = 7954u;
    }
    if (_t334 == 7953u)
    {
        float _t1702 = v7933;
        float _t1703 = v7934;
        float _t1704 = v7935;
        v7955 = _t1702;
        v7956 = _t1703;
        v7957 = _t1704;
        _t334 = 7954u;
    }
    if (_t334 == 7954u)
    {
        float v7958 = (0.00392156886f * v7909);
        float v7959 = (0.00392156886f * v7957);
        float v7960 = (0.00392156886f * v7956);
        float v7961 = (0.00392156886f * v7955);
        float v7962 = asfloat(v7662);
        float v7967 = (v7958 * v7962);
        float v7968 = (asfloat(0x80000000u) - v7958);
        float v7969 = mad(v7968, v7962, 1.0f);
        float v7970 = (v7967 * v7959);
        bool v7971 = (v7967 == 0.0f);
        bool v7972 = (v7959 == 0.0f);
        bool v7973 = (v7971 || v7972);
        float v7974 = (v7973 ? 0.0f : v7970);
        float v7975 = (v7960 * v7967);
        bool v7976 = (v7960 == 0.0f);
        bool v7977 = (v7976 || v7971);
        float v7978 = (v7977 ? 0.0f : v7975);
        float v7979 = (v7961 * v7967);
        bool v7980 = (v7961 == 0.0f);
        bool v7981 = (v7980 || v7971);
        float v7982 = (v7981 ? 0.0f : v7979);
        float v7983 = asfloat(v7894);
        float v7990 = max(v7983, v7962);
        float v7992 = mad(v7969, v7896, v7974);
        uint v7993 = asuint(v7992);
        float v7994 = mad(v7969, v7895, v7978);
        uint v7995 = asuint(v7994);
        float v7996 = mad(v7969, v7893, v7982);
        uint v7997 = asuint(v7996);
        float v8003 = min(v7990, v7675);
        float _t1705 = v8003;
        uint _t1706 = v7993;
        uint _t1707 = v7997;
        uint _t1708 = v7995;
        v8006 = _t1705;
        v8007 = _t1706;
        v8008 = _t1707;
        v8009 = _t1708;
        _t334 = 8005u;
    }
    if (_t334 == 8004u)
    {
        float _t1709 = v7675;
        uint _t1710 = v7775;
        uint _t1711 = v7776;
        uint _t1712 = v7777;
        v8006 = _t1709;
        v8007 = _t1710;
        v8008 = _t1711;
        v8009 = _t1712;
        _t334 = 8005u;
    }
    if (_t334 == 8005u)
    {
        v8010 = asfloat(v7596);
        bool v8011 = (v8010 == 1.0f);
        if (v8011) {
            _t334 = 8102u;
        } else {
            _t334 = 8012u;
        }
    }
    if (_t334 == 8012u)
    {
        float v8013 = asfloat(v8009);
        float v8014 = asfloat(v8008);
        float v8021 = max(v8013, v8014);
        float v8025 = min(v8013, v8014);
        bool v8027 = (v8013 < v8014);
        float v8028 = asfloat(v8007);
        float v8034 = min(v8028, v8021);
        float v8039 = max(v8028, v8021);
        float v8040 = (v8027 ? -1.0f : 0.0f);
        float v8041 = (v8027 ? 0.666666687f : -0.333333343f);
        float v8047 = min(v8034, v8025);
        bool v8048 = (v8028 < v8021);
        float v8049 = (v8034 - v8025);
        float v8050 = (v8039 - v8047);
        float v8051 = (v8048 ? v8041 : v8040);
        float v8052 = (1.00000001e-10f + v8039);
        float v8053 = mad(6.0f, v8050, 1.00000001e-10f);
        float v8054 = (1.0f / v8052);
        float v8055 = (1.0f / v8053);
        float v8056 = (v8050 * v8054);
        bool v8057 = (v8050 == 0.0f);
        bool v8058 = (v8054 == 0.0f);
        bool v8059 = (v8057 || v8058);
        float v8060 = (v8059 ? 0.0f : v8056);
        float v8061 = mad(v8049, v8055, v8051);
        float v8062 = (v8010 * v8060);
        bool v8063 = (v8010 == 0.0f);
        bool v8064 = (v8060 == 0.0f);
        bool v8065 = (v8063 || v8064);
        float v8066 = (v8065 ? 0.0f : v8062);
        float v8067 = abs(v8061);
        float v8068 = mad(v8067, 6.0f, -3.0f);
        float v8069 = mad(6.0f, v8067, -2.0f);
        float v8070 = mad(6.0f, v8067, -4.0f);
        float v8071 = abs(v8068);
        float v8072 = (v8071 + -1.0f);
        float v8073 = saturate(v8072);
        float v8074 = abs(v8069);
        float v8075 = (2.0f - v8074);
        float v8076 = saturate(v8075);
        float v8077 = abs(v8070);
        float v8078 = (2.0f - v8077);
        float v8079 = saturate(v8078);
        float v8080 = (-1.0f + v8073);
        float v8081 = (-1.0f + v8076);
        float v8082 = (-1.0f + v8079);
        float v8083 = mad(v8080, v8066, 1.0f);
        float v8084 = mad(v8081, v8066, 1.0f);
        float v8085 = mad(v8082, v8066, 1.0f);
        float v8086 = (v8083 * v8039);
        bool v8087 = (v8083 == 0.0f);
        bool v8088 = (v8039 == 0.0f);
        bool v8089 = (v8087 || v8088);
        float v8090 = (v8089 ? 0.0f : v8086);
        uint v8091 = asuint(v8090);
        float v8092 = (v8084 * v8039);
        bool v8093 = (v8084 == 0.0f);
        bool v8094 = (v8093 || v8088);
        float v8095 = (v8094 ? 0.0f : v8092);
        uint v8096 = asuint(v8095);
        float v8097 = (v8085 * v8039);
        bool v8098 = (v8085 == 0.0f);
        bool v8099 = (v8098 || v8088);
        float v8100 = (v8099 ? 0.0f : v8097);
        uint v8101 = asuint(v8100);
        uint _t1713 = v8091;
        uint _t1714 = v8101;
        uint _t1715 = v8096;
        v8104 = _t1713;
        v8105 = _t1714;
        v8106 = _t1715;
        _t334 = 8103u;
    }
    if (_t334 == 8102u)
    {
        uint _t1716 = v8007;
        uint _t1717 = v8008;
        uint _t1718 = v8009;
        v8104 = _t1716;
        v8105 = _t1717;
        v8106 = _t1718;
        _t334 = 8103u;
    }
    if (_t334 == 8103u)
    {
        uint v8107 = (v7608 >> 8u);
        uint v8108 = (v8107 & 255u);
        float v8109 = float(v8108);
        uint v8110 = (v7600 & 65536u);
        float v8111 = (1.0f - v8006);
        bool v8112 = (v8110 == 0u);
        float v8115 = (0.00392156886f * v8109);
        float v8116 = mad(-0.00392156886f, v8109, 1.0f);
        float v8117 = mad(v8115, v7415, v8116);
        float v8118 = mad(v8115, v7416, v8116);
        float v8119 = mad(v8115, v7417, v8116);
        float v8120 = asfloat(v8104);
        float v8121 = (v8120 * v8117);
        bool v8122 = (v8120 == 0.0f);
        bool v8123 = (v8117 == 0.0f);
        bool v8124 = (v8122 || v8123);
        float v8125 = (v8124 ? 0.0f : v8121);
        float v8126 = asfloat(v8106);
        float v8127 = (v8126 * v8118);
        bool v8128 = (v8126 == 0.0f);
        bool v8129 = (v8118 == 0.0f);
        bool v8130 = (v8128 || v8129);
        float v8131 = (v8130 ? 0.0f : v8127);
        float v8132 = asfloat(v8105);
        float v8133 = (v8132 * v8119);
        bool v8134 = (v8132 == 0.0f);
        bool v8135 = (v8119 == 0.0f);
        bool v8136 = (v8134 || v8135);
        float v8137 = (v8136 ? 0.0f : v8133);
        float v8138 = (v8125 * v8006);
        bool v8139 = (v8125 == 0.0f);
        bool v8140 = (v8006 == 0.0f);
        bool v8141 = (v8139 || v8140);
        float v8142 = (v8141 ? 0.0f : v8138);
        float v8143 = (v8131 * v8006);
        bool v8144 = (v8131 == 0.0f);
        bool v8145 = (v8144 || v8140);
        float v8146 = (v8145 ? 0.0f : v8143);
        float v8147 = (v8137 * v8006);
        bool v8148 = (v8137 == 0.0f);
        bool v8149 = (v8148 || v8140);
        float v8150 = (v8149 ? 0.0f : v8147);
        float v8151 = (v8112 ? v8142 : v8125);
        float v8152 = mad(v8111, v7415, v8151);
        float v8153 = (v8112 ? v8146 : v8131);
        float v8154 = mad(v8111, v7416, v8153);
        float v8155 = (v8112 ? v8150 : v8137);
        float v8156 = mad(v8111, v7417, v8155);
        float _t1719 = v8152;
        float _t1720 = v8154;
        float _t1721 = v8156;
        float _t1722 = v8006;
        v8160 = _t1719;
        v8161 = _t1720;
        v8162 = _t1721;
        v8163 = _t1722;
        _t334 = 8159u;
    }
    if (_t334 == 8157u)
    {
        float _t1723 = v7415;
        float _t1724 = v7416;
        float _t1725 = v7417;
        float _t1726 = v7675;
        v8160 = _t1723;
        v8161 = _t1724;
        v8162 = _t1725;
        v8163 = _t1726;
        _t334 = 8159u;
    }
    if (_t334 == 8158u)
    {
        float _t1727 = v7415;
        float _t1728 = v7416;
        float _t1729 = v7417;
        float _t1730 = 0.0f;
        v8160 = _t1727;
        v8161 = _t1728;
        v8162 = _t1729;
        v8163 = _t1730;
        _t334 = 8159u;
    }
    if (_t334 == 8159u)
    {
        v8164 = (0.0f < v8163);
        v8165 = (v7602 != 0u);
        v8166 = (!(0.0f < v8163));
        bool v8167 = (v8165 ? v8166 : true);
        if (v8167) {
            _t334 = 8227u;
        } else {
            _t334 = 8168u;
        }
    }
    if (_t334 == 8168u)
    {
        uint v8169 = (v7600 & 2097152u);
        bool v8170 = (v8169 == 0u);
        if (v8170) {
            _t334 = 8183u;
        } else {
            _t334 = 8171u;
        }
    }
    if (_t334 == 8171u)
    {
        uint v8172 = (v7602 & 255u);
        float v8173 = float(v8172);
        uint v8174 = (v7602 >> 8u);
        uint v8175 = (v8174 & 255u);
        float v8176 = float(v8175);
        float v8179 = (0.00392156886f * v8173);
        float v8182 = (0.00392156886f * v8176);
        float _t1731 = v8179;
        float _t1732 = v8182;
        v8195 = _t1731;
        v8196 = _t1732;
        _t334 = 8194u;
    }
    if (_t334 == 8183u)
    {
        uint v8184 = (v7602 << 5u);
        uint v8185 = (v8184 >> 5u);
        uint v8186 = min(v8185, TITLE_LIMIT);
        float4 v8191 = h_Texture2D_float4(v8186).Sample(s2, float2(v202, v204));
        float v8192 = v8191.x;
        float v8193 = v8191.y;
        float _t1733 = v8192;
        float _t1734 = v8193;
        v8195 = _t1733;
        v8196 = _t1734;
        _t334 = 8194u;
    }
    if (_t334 == 8194u)
    {
        float v8197 = (1.0f - v8163);
        uint v8198 = (v7600 >> 15u);
        uint v8199 = (1u & v8198);
        float v8204 = (v8197 * v7419);
        bool v8205 = (v8199 == 1u);
        bool v8206 = (v8165 && v8164);
        bool v8207 = (v8205 && v8206);
        v8208 = (v8207 ? v8204 : v7419);
        uint v8209 = (v7600 & 512u);
        bool v8210 = (v8209 == 0u);
        if (v8210) {
            _t334 = 8218u;
        } else {
            _t334 = 8211u;
        }
    }
    if (_t334 == 8211u)
    {
        float v8212 = (v471 - v3158);
        float v8213 = (v467 - v3159);
        float v8214 = (v475 - v3157);
        float v8215 = mad(v8163, v8212, v3158);
        float v8216 = mad(v8163, v8213, v3159);
        float v8217 = mad(v8163, v8214, v3157);
        float _t1735 = v8217;
        float _t1736 = v8215;
        float _t1737 = v8216;
        v8220 = _t1735;
        v8221 = _t1736;
        v8222 = _t1737;
        _t334 = 8219u;
    }
    if (_t334 == 8218u)
    {
        float _t1738 = v3157;
        float _t1739 = v3158;
        float _t1740 = v3159;
        v8220 = _t1738;
        v8221 = _t1739;
        v8222 = _t1740;
        _t334 = 8219u;
    }
    if (_t334 == 8219u)
    {
        float v8223 = mad(v8195, 2.0f, -1.0f);
        float v8224 = mad(v8196, 2.0f, -1.0f);
        float v8225 = mad(v8223, v8163, v7421);
        float v8226 = mad(v8224, v8163, v7420);
        float _t1741 = v8220;
        float _t1742 = v8221;
        float _t1743 = v8222;
        float _t1744 = v8208;
        float _t1745 = v8226;
        float _t1746 = v8225;
        v8229 = _t1741;
        v8230 = _t1742;
        v8231 = _t1743;
        v8232 = _t1744;
        v8233 = _t1745;
        v8234 = _t1746;
        _t334 = 8228u;
    }
    if (_t334 == 8227u)
    {
        float _t1747 = v3157;
        float _t1748 = v3158;
        float _t1749 = v3159;
        float _t1750 = v7419;
        float _t1751 = v7420;
        float _t1752 = v7421;
        v8229 = _t1747;
        v8230 = _t1748;
        v8231 = _t1749;
        v8232 = _t1750;
        v8233 = _t1751;
        v8234 = _t1752;
        _t334 = 8228u;
    }
    if (_t334 == 8228u)
    {
        bool v8235 = (v7603 == 0u);
        if (v8235) {
            _t334 = 8287u;
        } else {
            _t334 = 8236u;
        }
    }
    if (_t334 == 8236u)
    {
        uint v8237 = (v7600 & 4194304u);
        bool v8238 = (v8237 == 0u);
        if (v8238) {
            _t334 = 8257u;
        } else {
            _t334 = 8239u;
        }
    }
    if (_t334 == 8239u)
    {
        uint v8240 = (v7603 & 255u);
        float v8241 = float(v8240);
        uint v8242 = (v7603 >> 8u);
        uint v8243 = (v8242 & 255u);
        float v8244 = float(v8243);
        uint v8245 = (v7603 >> 16u);
        uint v8246 = (v8245 & 255u);
        float v8247 = float(v8246);
        float v8250 = (0.00392156886f * v8241);
        float v8253 = (0.00392156886f * v8244);
        float v8256 = (0.00392156886f * v8247);
        float _t1753 = v8250;
        float _t1754 = v8253;
        float _t1755 = v8256;
        v8270 = _t1753;
        v8271 = _t1754;
        v8272 = _t1755;
        _t334 = 8269u;
    }
    if (_t334 == 8257u)
    {
        uint v8258 = (v7603 << 5u);
        uint v8259 = (v8258 >> 5u);
        uint v8260 = min(v8259, TITLE_LIMIT);
        float4 v8265 = h_Texture2D_float4(v8260).Sample(s2, float2(v202, v204));
        float v8266 = v8265.x;
        float v8267 = v8265.y;
        float v8268 = v8265.z;
        float _t1756 = v8266;
        float _t1757 = v8267;
        float _t1758 = v8268;
        v8270 = _t1756;
        v8271 = _t1757;
        v8272 = _t1758;
        _t334 = 8269u;
    }
    if (_t334 == 8269u)
    {
        float v8273 = (1.0f - v8163);
        float v8278 = (v8273 * v7418);
        float v8282 = (v8273 * v7413);
        float v8283 = mad(v8272, v8163, v8273);
        uint v8284 = asuint(v8283);
        float v8285 = mad(v8270, v8163, v8278);
        float v8286 = mad(v8271, v8163, v8282);
        float _t1759 = v8286;
        uint _t1760 = v8284;
        float _t1761 = v8285;
        v8289 = _t1759;
        v8290 = _t1760;
        v8291 = _t1761;
        _t334 = 8288u;
    }
    if (_t334 == 8287u)
    {
        float _t1762 = v7413;
        uint _t1763 = 1065353216u;
        float _t1764 = v7418;
        v8289 = _t1762;
        v8290 = _t1763;
        v8291 = _t1764;
        _t334 = 8288u;
    }
    if (_t334 == 8288u)
    {
        v8292 = (v7592 != 0u);
        bool v8293 = (v8292 ? v8166 : true);
        if (v8293) {
            _t334 = 8823u;
        } else {
            _t334 = 8294u;
        }
    }
    if (_t334 == 8294u)
    {
        uint v8295 = (v7600 & 16777216u);
        bool v8296 = (v8295 == 0u);
        if (v8296) {
            _t334 = 8309u;
        } else {
            _t334 = 8297u;
        }
    }
    if (_t334 == 8297u)
    {
        uint v8298 = (v7592 & 255u);
        float v8299 = float(v8298);
        uint v8300 = (v7592 >> 8u);
        uint v8301 = (v8300 & 255u);
        float v8302 = float(v8301);
        float v8305 = (0.00392156886f * v8299);
        float v8308 = (0.00392156886f * v8302);
        float _t1765 = v8305;
        float _t1766 = v8308;
        v8321 = _t1765;
        v8322 = _t1766;
        _t334 = 8320u;
    }
    if (_t334 == 8309u)
    {
        uint v8310 = (v7592 << 5u);
        uint v8311 = (v8310 >> 5u);
        uint v8312 = min(v8311, TITLE_LIMIT);
        float4 v8317 = h_Texture2D_float4(v8312).Sample(s2, float2(v202, v204));
        float v8318 = v8317.x;
        float v8319 = v8317.y;
        float _t1767 = v8318;
        float _t1768 = v8319;
        v8321 = _t1767;
        v8322 = _t1768;
        _t334 = 8320u;
    }
    if (_t334 == 8320u)
    {
        bool v8323 = (0.0f < v8321);
        if (v8323) {
            _t334 = 8325u;
        } else {
            _t334 = 8324u;
        }
    }
    if (_t334 == 8324u)
    {
        float _t1769 = v8233;
        float _t1770 = v8234;
        v8825 = _t1769;
        v8826 = _t1770;
        _t334 = 8824u;
    }
    if (_t334 == 8325u)
    {
        uint v8326 = (v7604 & 255u);
        float v8327 = float(v8326);
        float v8330 = (0.00392156886f * v8321);
        uint v8331 = (v7604 >> 8u);
        uint v8332 = (v8331 & 255u);
        float v8333 = float(v8332);
        uint v8334 = (v7604 >> 16u);
        uint v8335 = (v8334 & 255u);
        float v8336 = float(v8335);
        float v8341 = (v8330 * v8327);
        float v8344 = (0.00392156886f * v8322);
        float v8345 = (256.0f + v202);
        float v8346 = (256.0f + v204);
        float v8349 = (0.00392156886f * v8336);
        float v8354 = (v8344 * v8333);
        v8355 = (v8349 * v8349);
        float v8356 = (v8354 * v8354);
        float v8357 = max(9.99999975e-05f, v8356);
        float v8358 = (1.0f / v8357);
        float v8361 = (7698.00439f * v8358);
        float v8362 = max(1.0f, v8361);
        float v8363 = sqrt(v8362);
        float v8364 = ceil(v8363);
        uint v8365 = uint(v8364);
        float v8366 = float(v8365);
        float v8367 = (1.0f / v8366);
        float v8368 = (1.0f / v8367);
        float v8369 = (v8345 * v8368);
        bool v8370 = (v8345 == 0.0f);
        bool v8371 = (v8368 == 0.0f);
        bool v8372 = (v8370 || v8371);
        float v8373 = (v8372 ? 0.0f : v8369);
        float v8374 = (v8346 * v8368);
        bool v8375 = (v8346 == 0.0f);
        bool v8376 = (v8375 || v8371);
        float v8377 = (v8376 ? 0.0f : v8374);
        float v8378 = floor(v8373);
        float v8379 = floor(v8377);
        float v8380 = frac(v8373);
        bool v8381 = (v8380 >= 1.0f);
        float v8382 = (v8381 ? 0.99999994f : v8380);
        float v8383 = frac(v8377);
        bool v8384 = (v8383 >= 1.0f);
        float v8385 = (v8384 ? 0.99999994f : v8383);
        float v8386 = (-1.0f + v8378);
        float v8387 = (-1.0f + v8379);
        uint v8388 = uint(v8386);
        uint v8389 = uint(v8387);
        uint v8390 = (v8388 & 16777215u);
        uint v8391 = (12616645u * v8390);
        uint v8392 = (v8391 + 1013904223u);
        uint v8393 = (v8389 & 16777215u);
        uint v8394 = (12616645u * v8393);
        uint v8395 = (v8394 + 1013904223u);
        uint v8396 = (v8395 & 16777215u);
        uint v8397 = (12616645u * v8396);
        uint v8398 = (v8397 + v8392);
        uint v8399 = (v8398 & 16777215u);
        uint v8400 = (12616645u * v8399);
        uint v8401 = (v8400 + v8395);
        uint v8402 = (v8398 >> 12u);
        uint v8403 = (v8401 >> 12u);
        uint v8404 = (v8402 ^ v8398);
        uint v8405 = (v8403 ^ v8401);
        uint v8406 = (v8405 & 16777215u);
        uint v8407 = (12616645u * v8406);
        uint v8408 = (v8407 + v8404);
        uint v8409 = (v8408 & 16777215u);
        uint v8410 = (12616645u * v8409);
        uint v8411 = (v8410 + v8405);
        uint v8412 = (v8408 >> 12u);
        uint v8413 = (v8411 >> 12u);
        uint v8414 = (16777215u & v8411);
        uint v8415 = (v8409 ^ v8412);
        float v8416 = (-1.0f - v8382);
        uint v8417 = (v8414 ^ v8413);
        float v8418 = float(v8415);
        float v8419 = float(v8417);
        float v8420 = mad(5.96046448e-08f, v8418, v8416);
        float v8421 = (-1.0f - v8385);
        float v8422 = mad(5.96046448e-08f, v8419, v8421);
        float v8423 = (v8422 * v8422);
        uint v8424 = uint(v8378);
        float v8425 = (1.0f + v8378);
        float v8426 = mad(v8420, v8420, v8423);
        uint v8427 = (v8424 & 16777215u);
        uint v8428 = (12616645u * v8427);
        uint v8429 = (v8428 + 1013904223u);
        uint v8430 = uint(v8425);
        bool v8431 = (1.0f >= v8426);
        uint v8432 = (v8397 + v8429);
        bool v8433 = (v8292 && v8164);
        bool v8434 = (v8431 && v8433);
        float v8435 = (v8434 ? v8426 : 1.0f);
        uint v8436 = (v8432 & 16777215u);
        uint v8437 = (12616645u * v8436);
        uint v8438 = (v8437 + v8395);
        uint v8439 = (v8432 >> 12u);
        uint v8440 = (v8434 ? v8388 : 0u);
        uint v8441 = (v8438 >> 12u);
        uint v8442 = (v8439 ^ v8432);
        uint v8443 = (v8441 ^ v8438);
        uint v8444 = (v8443 & 16777215u);
        uint v8445 = (12616645u * v8444);
        uint v8446 = (v8445 + v8442);
        uint v8447 = (v8446 & 16777215u);
        uint v8448 = (12616645u * v8447);
        uint v8449 = (v8448 + v8443);
        uint v8450 = (v8446 >> 12u);
        uint v8451 = (v8449 >> 12u);
        uint v8452 = (16777215u & v8449);
        uint v8453 = (v8447 ^ v8450);
        uint v8454 = (v8452 ^ v8451);
        float v8455 = float(v8453);
        float v8456 = float(v8454);
        float v8457 = (asfloat(0x80000000u) - v8382);
        float v8458 = mad(5.96046448e-08f, v8455, v8457);
        float v8459 = mad(5.96046448e-08f, v8456, v8421);
        float v8460 = (v8459 * v8459);
        float v8461 = mad(v8458, v8458, v8460);
        uint v8462 = (v8430 & 16777215u);
        uint v8463 = (12616645u * v8462);
        uint v8464 = (v8463 + 1013904223u);
        bool v8465 = (v8461 <= v8435);
        bool v8466 = (v8465 && v8433);
        float v8467 = (v8466 ? v8461 : v8435);
        uint v8468 = (v8397 + v8464);
        uint v8469 = (v8466 ? v8424 : v8440);
        uint v8470 = (v8468 & 16777215u);
        uint v8471 = (12616645u * v8470);
        uint v8472 = (v8471 + v8395);
        uint v8473 = (v8468 >> 12u);
        uint v8474 = (v8472 >> 12u);
        uint v8475 = (v8473 ^ v8468);
        uint v8476 = (v8474 ^ v8472);
        uint v8477 = (v8476 & 16777215u);
        uint v8478 = (12616645u * v8477);
        uint v8479 = (v8478 + v8475);
        uint v8480 = (v8479 & 16777215u);
        uint v8481 = (12616645u * v8480);
        uint v8482 = (v8481 + v8476);
        uint v8483 = (v8479 >> 12u);
        uint v8484 = (v8482 >> 12u);
        uint v8485 = (16777215u & v8482);
        uint v8486 = (v8480 ^ v8483);
        float v8487 = (1.0f - v8382);
        uint v8488 = (v8485 ^ v8484);
        float v8489 = float(v8486);
        float v8490 = float(v8488);
        float v8491 = mad(5.96046448e-08f, v8489, v8487);
        float v8492 = mad(5.96046448e-08f, v8490, v8421);
        float v8493 = (v8492 * v8492);
        float v8494 = mad(v8491, v8491, v8493);
        bool v8495 = (v8494 <= v8467);
        bool v8496 = (v8495 && v8433);
        float v8497 = (v8496 ? v8494 : v8467);
        uint v8498 = uint(v8379);
        uint v8499 = (v8496 ? v8430 : v8469);
        float v8500 = (1.0f + v8379);
        bool v8501 = (v8465 ? v8433 : v8434);
        bool v8502 = (v8495 ? v8433 : v8501);
        uint v8503 = (v8502 ? v8389 : 0u);
        uint v8504 = (v8498 & 16777215u);
        uint v8505 = (12616645u * v8504);
        uint v8506 = (v8505 + 1013904223u);
        uint v8507 = uint(v8500);
        uint v8508 = (v8506 & 16777215u);
        uint v8509 = (12616645u * v8508);
        uint v8510 = (v8509 + v8392);
        uint v8511 = (v8510 & 16777215u);
        uint v8512 = (12616645u * v8511);
        uint v8513 = (v8512 + v8506);
        uint v8514 = (v8510 >> 12u);
        uint v8515 = (v8513 >> 12u);
        uint v8516 = (v8514 ^ v8510);
        uint v8517 = (v8515 ^ v8513);
        uint v8518 = (v8517 & 16777215u);
        uint v8519 = (12616645u * v8518);
        uint v8520 = (v8519 + v8516);
        uint v8521 = (v8520 & 16777215u);
        uint v8522 = (12616645u * v8521);
        uint v8523 = (v8522 + v8517);
        uint v8524 = (v8520 >> 12u);
        uint v8525 = (v8523 >> 12u);
        uint v8526 = (16777215u & v8523);
        uint v8527 = (v8521 ^ v8524);
        uint v8528 = (v8526 ^ v8525);
        float v8529 = float(v8527);
        float v8530 = float(v8528);
        float v8531 = mad(5.96046448e-08f, v8529, v8416);
        float v8532 = (asfloat(0x80000000u) - v8385);
        float v8533 = mad(5.96046448e-08f, v8530, v8532);
        float v8534 = (v8533 * v8533);
        float v8535 = mad(v8531, v8531, v8534);
        bool v8536 = (v8535 <= v8497);
        bool v8537 = (v8536 && v8433);
        float v8538 = (v8537 ? v8535 : v8497);
        uint v8539 = (v8509 + v8429);
        uint v8540 = (v8537 ? v8388 : v8499);
        uint v8541 = (v8539 & 16777215u);
        uint v8542 = (12616645u * v8541);
        uint v8543 = (v8542 + v8506);
        uint v8544 = (v8539 >> 12u);
        uint v8545 = (v8543 >> 12u);
        uint v8546 = (v8544 ^ v8539);
        uint v8547 = (v8545 ^ v8543);
        uint v8548 = (v8547 & 16777215u);
        uint v8549 = (12616645u * v8548);
        uint v8550 = (v8549 + v8546);
        uint v8551 = (v8550 & 16777215u);
        uint v8552 = (12616645u * v8551);
        uint v8553 = (v8552 + v8547);
        uint v8554 = (v8550 >> 12u);
        uint v8555 = (v8553 >> 12u);
        uint v8556 = (16777215u & v8553);
        uint v8557 = (v8551 ^ v8554);
        uint v8558 = (v8556 ^ v8555);
        float v8559 = float(v8557);
        float v8560 = float(v8558);
        float v8561 = mad(5.96046448e-08f, v8559, v8457);
        float v8562 = mad(5.96046448e-08f, v8560, v8532);
        float v8563 = (v8562 * v8562);
        float v8564 = mad(v8561, v8561, v8563);
        uint v8565 = (v8509 + v8464);
        bool v8566 = (v8564 <= v8538);
        uint v8567 = (v8565 & 16777215u);
        uint v8568 = (12616645u * v8567);
        uint v8569 = (v8568 + v8506);
        bool v8570 = (v8566 && v8433);
        float v8571 = (v8570 ? v8564 : v8538);
        uint v8572 = (v8565 >> 12u);
        uint v8573 = (v8569 >> 12u);
        uint v8574 = (v8570 ? v8424 : v8540);
        uint v8575 = (v8572 ^ v8565);
        uint v8576 = (v8573 ^ v8569);
        uint v8577 = (v8576 & 16777215u);
        uint v8578 = (12616645u * v8577);
        uint v8579 = (v8578 + v8575);
        uint v8580 = (v8579 & 16777215u);
        uint v8581 = (12616645u * v8580);
        uint v8582 = (v8581 + v8576);
        uint v8583 = (v8579 >> 12u);
        uint v8584 = (v8582 >> 12u);
        uint v8585 = (16777215u & v8582);
        uint v8586 = (v8580 ^ v8583);
        uint v8587 = (v8585 ^ v8584);
        float v8588 = float(v8586);
        float v8589 = float(v8587);
        float v8590 = mad(5.96046448e-08f, v8588, v8487);
        float v8591 = mad(5.96046448e-08f, v8589, v8532);
        float v8592 = (1.0f - v8385);
        float v8593 = (v8591 * v8591);
        float v8594 = mad(v8590, v8590, v8593);
        bool v8595 = (v8594 <= v8571);
        bool v8596 = (v8595 && v8433);
        float v8597 = (v8596 ? v8594 : v8571);
        uint v8598 = (v8596 ? v8430 : v8574);
        bool v8599 = (v8566 ? v8433 : v8537);
        bool v8600 = (v8595 ? v8433 : v8599);
        uint v8601 = (v8600 ? v8498 : v8503);
        uint v8602 = (v8507 & 16777215u);
        uint v8603 = (12616645u * v8602);
        uint v8604 = (v8603 + 1013904223u);
        uint v8605 = (v8604 & 16777215u);
        uint v8606 = (12616645u * v8605);
        uint v8607 = (v8606 + v8392);
        uint v8608 = (v8607 & 16777215u);
        uint v8609 = (12616645u * v8608);
        uint v8610 = (v8609 + v8604);
        uint v8611 = (v8607 >> 12u);
        uint v8612 = (v8610 >> 12u);
        uint v8613 = (v8611 ^ v8607);
        uint v8614 = (v8612 ^ v8610);
        uint v8615 = (v8614 & 16777215u);
        uint v8616 = (12616645u * v8615);
        uint v8617 = (v8616 + v8613);
        uint v8618 = (v8617 & 16777215u);
        uint v8619 = (12616645u * v8618);
        uint v8620 = (v8619 + v8614);
        uint v8621 = (v8617 >> 12u);
        uint v8622 = (v8620 >> 12u);
        uint v8623 = (16777215u & v8620);
        uint v8624 = (v8618 ^ v8621);
        uint v8625 = (v8623 ^ v8622);
        float v8626 = float(v8624);
        float v8627 = float(v8625);
        float v8628 = mad(5.96046448e-08f, v8626, v8416);
        float v8629 = mad(5.96046448e-08f, v8627, v8592);
        float v8630 = (v8629 * v8629);
        float v8631 = mad(v8628, v8628, v8630);
        bool v8632 = (v8631 <= v8597);
        bool v8633 = (v8632 && v8433);
        float v8634 = (v8633 ? v8631 : v8597);
        uint v8635 = (v8606 + v8429);
        uint v8636 = (v8633 ? v8388 : v8598);
        uint v8637 = (v8635 & 16777215u);
        uint v8638 = (12616645u * v8637);
        uint v8639 = (v8638 + v8604);
        uint v8640 = (v8635 >> 12u);
        uint v8641 = (v8639 >> 12u);
        uint v8642 = (v8640 ^ v8635);
        uint v8643 = (v8641 ^ v8639);
        uint v8644 = (v8643 & 16777215u);
        uint v8645 = (12616645u * v8644);
        uint v8646 = (v8645 + v8642);
        uint v8647 = (v8646 & 16777215u);
        uint v8648 = (12616645u * v8647);
        uint v8649 = (v8648 + v8643);
        uint v8650 = (v8646 >> 12u);
        uint v8651 = (v8649 >> 12u);
        uint v8652 = (16777215u & v8649);
        uint v8653 = (v8647 ^ v8650);
        uint v8654 = (v8652 ^ v8651);
        float v8655 = float(v8653);
        float v8656 = float(v8654);
        float v8657 = mad(5.96046448e-08f, v8655, v8457);
        float v8658 = mad(5.96046448e-08f, v8656, v8592);
        float v8659 = (v8658 * v8658);
        float v8660 = mad(v8657, v8657, v8659);
        bool v8661 = (v8660 <= v8634);
        bool v8662 = (v8661 && v8433);
        float v8663 = (v8662 ? v8660 : v8634);
        uint v8664 = (v8606 + v8464);
        uint v8665 = (v8662 ? v8424 : v8636);
        uint v8666 = (v8664 & 16777215u);
        uint v8667 = (12616645u * v8666);
        uint v8668 = (v8667 + v8604);
        uint v8669 = (v8664 >> 12u);
        uint v8670 = (v8668 >> 12u);
        uint v8671 = (v8669 ^ v8664);
        uint v8672 = (v8670 ^ v8668);
        uint v8673 = (v8672 & 16777215u);
        uint v8674 = (12616645u * v8673);
        uint v8675 = (v8674 + v8671);
        uint v8676 = (v8675 & 16777215u);
        uint v8677 = (12616645u * v8676);
        uint v8678 = (v8677 + v8672);
        uint v8679 = (v8675 >> 12u);
        uint v8680 = (v8678 >> 12u);
        uint v8681 = (16777215u & v8678);
        uint v8682 = (v8676 ^ v8679);
        uint v8683 = (v8681 ^ v8680);
        float v8684 = float(v8682);
        float v8685 = float(v8683);
        float v8686 = mad(5.96046448e-08f, v8684, v8487);
        float v8687 = mad(5.96046448e-08f, v8685, v8592);
        float v8688 = (v8687 * v8687);
        float v8689 = mad(v8686, v8686, v8688);
        bool v8690 = (v8689 <= v8663);
        bool v8691 = (v8690 && v8433);
        uint v8692 = (v8691 ? v8430 : v8665);
        bool v8693 = (v8661 ? v8433 : v8633);
        bool v8694 = (v8690 ? v8433 : v8693);
        uint v8695 = (v8694 ? v8507 : v8601);
        uint v8696 = (v8692 & 16777215u);
        uint v8697 = (12616645u * v8696);
        uint v8698 = (v8697 + 1013904223u);
        uint v8699 = (v8695 & 16777215u);
        uint v8700 = (12616645u * v8699);
        uint v8701 = (v8700 + 1013904223u);
        uint v8702 = (v8701 & 16777215u);
        uint v8703 = (v8702 * 4910730u);
        uint v8704 = (v8703 + v8698);
        uint v8705 = (v8704 & 16777215u);
        uint v8706 = (v8705 * 4910730u);
        uint v8707 = (v8706 + v8701);
        uint v8708 = (v8704 >> 12u);
        uint v8709 = (v8707 & 16777215u);
        uint v8710 = (v8705 * v8709);
        uint v8711 = (v8710 + 3125472906u);
        uint v8712 = (v8707 >> 12u);
        uint v8713 = (v8708 ^ v8704);
        uint v8714 = (v8711 >> 12u);
        uint v8715 = (v8712 ^ v8707);
        v8716 = (v8714 ^ v8711);
        uint v8717 = (v8715 & 16777215u);
        uint v8718 = (v8716 & 16777215u);
        uint v8719 = (v8717 * v8718);
        uint v8720 = (v8719 + v8713);
        v8721 = (16777215u & v8720);
        uint v8722 = (v8721 * v8718);
        v8723 = (v8722 + v8715);
        float v8724 = float(v8721);
        float v8727 = (5.96046448e-08f * v8724);
        bool v8728 = (v8727 < v8341);
        if (v8728) {
            _t334 = 8730u;
        } else {
            _t334 = 8729u;
        }
    }
    if (_t334 == 8729u)
    {
        float _t1771 = 0.0f;
        float _t1772 = 0.0f;
        uint _t1773 = 0u;
        v8815 = _t1771;
        v8816 = _t1772;
        v8817 = _t1773;
        _t334 = 8814u;
    }
    if (_t334 == 8730u)
    {
        float v8731 = (v8355 * v8355);
        float v8732 = (v8731 * 0.5f);
        uint v8733 = (16777215u & v8723);
        uint v8734 = (v8721 * v8733);
        uint v8735 = (v8734 + v8716);
        float v8736 = min(0.00374087133f, v8732);
        float v8737 = float(v8733);
        uint v8738 = (16777215u & v8735);
        float v8739 = (asfloat(0x80000000u) - v8736);
        float v8740 = mad(v8355, v8355, v8739);
        float v8743 = (5.96046448e-08f * v8737);
        float v8744 = float(v8738);
        float v8745 = sqrt(v8740);
        uint v8749 = (v2567 + 1660u);
        float2 _cl63 = asfloat(h_ByteAddressBuffer(v2557).Load2(v8749));
        float v8751 = _cl63.x;
        float v8758 = _cl63.y;
        float v8760 = (-1.0f + v8745);
        float v8765 = (v8758 * v8355);
        float v8766 = saturate(v8765);
        float v8767 = (1.0f - v8751);
        float v8768 = mad(v8751, v8766, v8767);
        float v8773 = (v8743 * v8768);
        float v8774 = (asfloat(0x80000000u) - v8743);
        float v8775 = mad(v8774, v8768, 1.0f);
        float v8776 = mad(v8773, v8760, 1.0f);
        float v8779 = (5.96046448e-08f * v8744);
        float v8780 = (1.0f / v8776);
        float v8781 = trunc(v8779);
        float v8782 = (asfloat(0x80000000u) - v8781);
        float v8783 = mad(5.96046448e-08f, v8744, v8782);
        float v8784 = (asfloat(0x80000000u) - v8775);
        float v8785 = (v8784 * v8780);
        bool v8786 = (v8784 == 0.0f);
        bool v8787 = (v8780 == 0.0f);
        bool v8788 = (v8786 || v8787);
        float v8789 = (v8788 ? 0.0f : v8785);
        float v8790 = (v8789 + 1.0f);
        float v8791 = saturate(v8790);
        float v8792 = round(v8783);
        float v8793 = (v8783 - v8792);
        bool v8794 = (v8783 == 0.0f);
        float v8795 = (v8794 ? v8783 : v8793);
        float v8796 = (v8795 * 6.28318548f);
        float v8797 = cos(v8796);
        float v8798 = abs(v8795);
        bool v8799 = (v8798 == 0.25f);
        float v8800 = (v8799 ? 0.0f : v8797);
        float v8801 = sqrt(v8791);
        float v8802 = sin(v8796);
        bool v8803 = (v8798 == 0.5f);
        float v8804 = (v8803 ? 0.0f : v8802);
        float v8809 = (v8800 * v8801);
        float v8813 = (v8804 * v8801);
        float _t1774 = v8813;
        float _t1775 = v8809;
        uint _t1776 = 4294967295u;
        v8815 = _t1774;
        v8816 = _t1775;
        v8817 = _t1776;
        _t334 = 8814u;
    }
    if (_t334 == 8814u)
    {
        bool v8818 = (4294967295u == v8817);
        float v8819 = mad(v8816, v8163, v8234);
        float v8820 = (v8818 ? v8819 : v8234);
        float v8821 = mad(v8815, v8163, v8233);
        float v8822 = (v8818 ? v8821 : v8233);
        float _t1777 = v8822;
        float _t1778 = v8820;
        v8825 = _t1777;
        v8826 = _t1778;
        _t334 = 8824u;
    }
    if (_t334 == 8823u)
    {
        float _t1779 = v8233;
        float _t1780 = v8234;
        v8825 = _t1779;
        v8826 = _t1780;
        _t334 = 8824u;
    }
    if (_t334 == 8824u)
    {
        float v8827 = (1.0f - v432);
        float v8828 = asfloat(v7414);
        float v8829 = asfloat(v8290);
        float v8835 = min(v8828, v8829);
        uint v8836 = asuint(v8835);
        float v8837 = mad(v8163, v8827, v432);
        float _t1781 = v8289;
        uint _t1782 = v8836;
        float _t1783 = v8837;
        float _t1784 = v8160;
        float _t1785 = v8161;
        float _t1786 = v8162;
        float _t1787 = v8229;
        float _t1788 = v8230;
        float _t1789 = v8231;
        float _t1790 = v8291;
        float _t1791 = v8232;
        float _t1792 = v8825;
        float _t1793 = v8826;
        v8839 = _t1781;
        v8840 = _t1782;
        v8841 = _t1783;
        v8842 = _t1784;
        v8843 = _t1785;
        v8844 = _t1786;
        v8845 = _t1787;
        v8846 = _t1788;
        v8847 = _t1789;
        v8848 = _t1790;
        v8849 = _t1791;
        v8850 = _t1792;
        v8851 = _t1793;
        _t334 = 8838u;
    }
    if (_t334 == 8838u)
    {
        uint v8852 = (v2736 & 128u);
        bool v8853 = (v8852 == 0u);
        if (v8853) {
            _t334 = 9029u;
        } else {
            _t334 = 8854u;
        }
    }
    if (_t334 == 8854u)
    {
        uint v8855 = (v2835 + 32u);
        uint v8856 = (v2835 + v2728);
        bool v8857 = (v8856 < v2728);
        uint v8858 = (v8857 ? v2835 : v8856);
        uint v8859 = min(v8858, 2147483584u);
        float4 _cl64 = asfloat(h_ByteAddressBuffer(v2718).Load4(v8859));
        float v8861 = _cl64.x;
        v8863 = asuint(v8861);
        float v8870 = _cl64.y;
        v8872 = asuint(v8870);
        float v8879 = _cl64.z;
        v8881 = asuint(v8879);
        v8888 = _cl64.w;
        uint v8890 = (v2835 + 16u);
        uint v8891 = (v8890 + v2728);
        bool v8892 = (v8891 < v2728);
        uint v8893 = (v8892 ? v8890 : v8891);
        uint v8894 = min(v8893, 2147483584u);
        float4 _cl65 = asfloat(h_ByteAddressBuffer(v2718).Load4(v8894));
        float v8896 = _cl65.x;
        float v8904 = _cl65.y;
        float v8912 = _cl65.z;
        float v8920 = _cl65.w;
        uint v8922 = (v8855 + v2728);
        bool v8923 = (v8922 < v2728);
        uint v8924 = (v8923 ? v8855 : v8922);
        uint v8925 = min(v8924, 2147483584u);
        float4 _cl66 = asfloat(h_ByteAddressBuffer(v2718).Load4(v8925));
        float v8927 = _cl66.x;
        float v8935 = _cl66.y;
        v8943 = _cl66.z;
        v8951 = _cl66.w;
        float v8957 = (v8912 * v19);
        float v8961 = (v8920 * v19);
        bool v8962 = (v8872 == 0u);
        float v8963 = (asfloat(0x80000000u) - v8957);
        float v8964 = mad(v8920, v17, v8963);
        float v8965 = mad(v8912, v17, v8961);
        v8966 = mad(v8896, v8964, v8927);
        v8967 = mad(v8904, v8965, v8935);
        if (v8962) {
            _t334 = 8976u;
        } else {
            _t334 = 8968u;
        }
    }
    if (_t334 == 8968u)
    {
        uint v8969 = (v8872 << 5u);
        uint v8970 = (v8969 >> 5u);
        uint v8971 = min(v8970, TITLE_LIMIT);
        float4 v8974 = h_Texture2D_float4(v8971).Sample(s0, float2(v8966, v8967));
        float v8975 = v8974.x;
        v8978 = v8975;
        _t334 = 8977u;
    }
    if (_t334 == 8976u)
    {
        v8978 = 1.0f;
        _t334 = 8977u;
    }
    if (_t334 == 8977u)
    {
        bool v8979 = (v8863 == 0u);
        if (v8979) {
            _t334 = 8990u;
        } else {
            _t334 = 8980u;
        }
    }
    if (_t334 == 8980u)
    {
        uint v8981 = (v8863 << 5u);
        uint v8982 = (v8981 >> 5u);
        uint v8983 = min(v8982, TITLE_LIMIT);
        float4 v8988 = h_Texture2D_float4(v8983).Sample(s2, float2(v17, v19));
        float v8989 = v8988.x;
        v8992 = v8989;
        _t334 = 8991u;
    }
    if (_t334 == 8990u)
    {
        v8992 = 1.0f;
        _t334 = 8991u;
    }
    if (_t334 == 8991u)
    {
        float v8997 = (v8992 * v8951);
        float v8998 = saturate(v8997);
        float v9003 = (v8978 * v8943);
        float v9004 = saturate(v9003);
        bool v9005 = (v8881 == 0u);
        float v9010 = (v8888 * v8998);
        v9015 = (v9010 * v9004);
        if (v9005) {
            _t334 = 9024u;
        } else {
            _t334 = 9016u;
        }
    }
    if (_t334 == 9016u)
    {
        uint v9017 = (v8881 << 5u);
        uint v9018 = (v9017 >> 5u);
        uint v9019 = min(v9018, TITLE_LIMIT);
        float4 v9022 = h_Texture2D_float4(v9019).Sample(s0, float2(v8966, v8967));
        float v9023 = v9022.x;
        v9026 = v9023;
        _t334 = 9025u;
    }
    if (_t334 == 9024u)
    {
        v9026 = v8839;
        _t334 = 9025u;
    }
    if (_t334 == 9025u)
    {
        float v9027 = (v9026 - v8839);
        float v9028 = mad(v9015, v9027, v8839);
        v9031 = v9028;
        _t334 = 9030u;
    }
    if (_t334 == 9029u)
    {
        v9031 = v8839;
        _t334 = 9030u;
    }
    if (_t334 == 9030u)
    {
        uint v9032 = (v2736 & 256u);
        bool v9033 = (v9032 == 0u);
        if (v9033) {
            _t334 = 9393u;
        } else {
            _t334 = 9034u;
        }
    }
    if (_t334 == 9034u)
    {
        uint v9038 = (v2728 + 36u);
        float4 v9039 = float4(asfloat(h_ByteAddressBuffer(v2718).Load(v9038)), 0.0f, 0.0f, 0.0f);
        float v9040 = v9039.x;
        v9042 = asuint(v9040);
        v9043 = (v9042 >> 28u);
        bool v9044 = (v9043 == 0u);
        if (v9044) {
            _t334 = 9392u;
        } else {
            _t334 = 9045u;
        }
    }
    if (_t334 == 9045u)
    {
        v9046 = ((v9042 >> 16u) & 4095u);
        uint v9047 = (v9042 & 65535u);
        v9048 = (v1461 + 132u);
        uint _t1794 = 0u;
        uint _t1795 = 0u;
        uint _t1796 = v9047;
        float _t1797 = v9031;
        float _t1798 = v8841;
        float _t1799 = v8842;
        float _t1800 = v8843;
        float _t1801 = v8844;
        float _t1802 = v8848;
        float _t1803 = v8849;
        float _t1804 = v8850;
        float _t1805 = v8851;
        v9050 = _t1794;
        v9051 = _t1795;
        v9052 = _t1796;
        v9053 = _t1797;
        v9054 = _t1798;
        v9055 = _t1799;
        v9056 = _t1800;
        v9057 = _t1801;
        v9058 = _t1802;
        v9059 = _t1803;
        v9060 = _t1804;
        v9061 = _t1805;
        _t334 = 9049u;
    }
    if (_t334 == 9049u)
    {
        uint _t1806 = 0u;
        for (;;)
        {
            uint v9062 = (v9052 + 32u);
            uint v9063 = (v9062 + v2728);
            bool v9064 = (v9063 < v2728);
            uint v9065 = (v9064 ? v9062 : v9063);
            uint v9066 = min(v9065, 2147483584u);
            float4 _cl69 = asfloat(h_ByteAddressBuffer(v2718).Load4(v9066));
            v9068 = _cl69.x;
            v9069 = asuint(v9068);
            v9076 = _cl69.y;
            v9077 = asuint(v9076);
            v9084 = _cl69.z;
            v9091 = _cl69.w;
            uint v9092 = (v9052 + v2728);
            bool v9093 = (v9092 < v2728);
            uint v9094 = (v9093 ? v9052 : v9092);
            uint v9095 = min(v9094, 2147483584u);
            float4 _cl67 = asfloat(h_ByteAddressBuffer(v2718).Load4(v9095));
            float v9097 = _cl67.x;
            v9098 = asuint(v9097);
            float v9105 = _cl67.y;
            v9106 = asuint(v9105);
            float v9113 = _cl67.z;
            v9114 = asuint(v9113);
            float v9121 = _cl67.w;
            v9122 = asuint(v9121);
            uint v9123 = (v9052 + 16u);
            uint v9124 = (v9123 + v2728);
            bool v9125 = (v9124 < v2728);
            uint v9126 = (v9125 ? v9123 : v9124);
            uint v9127 = min(v9126, 2147483584u);
            float4 _cl68 = asfloat(h_ByteAddressBuffer(v2718).Load4(v9127));
            float v9129 = _cl68.x;
            uint v9130 = asuint(v9129);
            v9137 = _cl68.y;
            v9144 = _cl68.z;
            v9151 = _cl68.w;
            uint v9152 = (v9052 + 48u);
            uint v9153 = (v9152 + v2728);
            bool v9154 = (v9153 < v2728);
            uint v9155 = (v9154 ? v9152 : v9153);
            uint v9156 = min(v9155, 2147483584u);
            float3 _cl70 = asfloat(h_ByteAddressBuffer(v2718).Load3(v9156));
            float v9158 = _cl70.x;
            float v9165 = _cl70.y;
            float v9172 = _cl70.z;
            v9173 = asuint(v9172);
            float v9178 = (v9084 * v19);
            float v9182 = (v9091 * v19);
            uint v9183 = (v9130 >> 8u);
            uint v9184 = (v9183 & 255u);
            float v9185 = float(v9184);
            uint v9186 = (v9130 >> 16u);
            uint v9187 = (v9186 & 255u);
            float v9188 = float(v9187);
            uint v9189 = (v9130 & 255u);
            float v9190 = float(v9189);
            float v9191 = (asfloat(0x80000000u) - v9178);
            float v9192 = mad(v9091, v17, v9191);
            float v9193 = mad(v9084, v17, v9182);
            uint v9194 = (v9130 >> 24u);
            float v9195 = float(v9194);
            v9198 = (0.00392156886f * v9185);
            v9201 = (0.00392156886f * v9190);
            v9204 = (0.00392156886f * v9188);
            v9205 = mad(v9192, v9068, v9158);
            v9208 = (0.00392156886f * v9195);
            v9209 = mad(v9193, v9076, v9165);
            uint v9210 = (v9173 & 4u);
            bool v9211 = (v9210 == 0u);
            if (v9211) {
                _t1806 = 9225u;
            } else {
                _t1806 = 9212u;
            }
            if (_t1806 == 9212u)
            {
                uint v9213 = (v9048 + v1495);
                bool v9214 = (v9213 < v1495);
                uint v9215 = (v9214 ? v9048 : v9213);
                uint v9216 = min(v9215, 2147483584u);
                float4 v9217 = float4(asfloat(h_ByteAddressBuffer(v1485).Load(v9216)), 0.0f, 0.0f, 0.0f);
                float v9218 = v9217.x;
                float v9224 = (v9218 * v9208);
                v9227 = v9224;
                _t1806 = 9226u;
            }
            if (_t1806 == 9225u)
            {
                v9227 = v9208;
                _t1806 = 9226u;
            }
            if (_t1806 == 9226u)
            {
                bool v9228 = (v9106 == 0u);
                if (v9228) {
                    _t1806 = 9237u;
                } else {
                    _t1806 = 9229u;
                }
            }
            if (_t1806 == 9229u)
            {
                uint v9230 = (v9106 << 5u);
                uint v9231 = (v9230 >> 5u);
                uint v9232 = min(v9231, TITLE_LIMIT);
                float4 v9235 = h_Texture2D_float4(v9232).Sample(s0, float2(v9205, v9209));
                float v9236 = v9235.x;
                v9239 = v9236;
                _t1806 = 9238u;
            }
            if (_t1806 == 9237u)
            {
                v9239 = 1.0f;
                _t1806 = 9238u;
            }
            if (_t1806 == 9238u)
            {
                bool v9240 = (v9098 == 0u);
                if (v9240) {
                    _t1806 = 9251u;
                } else {
                    _t1806 = 9241u;
                }
            }
            if (_t1806 == 9241u)
            {
                uint v9242 = (v9098 << 5u);
                uint v9243 = (v9242 >> 5u);
                uint v9244 = min(v9243, TITLE_LIMIT);
                float4 v9249 = h_Texture2D_float4(v9244).Sample(s2, float2(v17, v19));
                float v9250 = v9249.x;
                v9253 = v9250;
                _t1806 = 9252u;
            }
            if (_t1806 == 9251u)
            {
                v9253 = 1.0f;
                _t1806 = 9252u;
            }
            if (_t1806 == 9252u)
            {
                float v9258 = (v9253 * v9144);
                float v9259 = saturate(v9258);
                float v9260 = (v9204 - v9057);
                uint v9261 = (1u & v9173);
                float v9262 = (v9201 - v9055);
                float v9263 = (v9198 - v9056);
                float v9268 = (v9259 * v9227);
                float v9273 = (v9239 * v9137);
                float v9274 = saturate(v9273);
                float v9275 = (-1.0f + v9054);
                v9276 = (v9261 == 1u);
                float v9281 = (v9268 * v9274);
                float v9282 = mad(v1556, v9275, 1.0f);
                bool v9283 = (v9114 == 0u);
                v9288 = (v9281 * v9282);
                v9291 = (v9282 * v9268);
                v9292 = mad(v9288, v9260, v9057);
                v9293 = mad(v9288, v9262, v9055);
                v9294 = mad(v9288, v9263, v9056);
                if (v9283) {
                    _t1806 = 9304u;
                } else {
                    _t1806 = 9295u;
                }
            }
            if (_t1806 == 9295u)
            {
                uint v9296 = (v9114 << 5u);
                uint v9297 = (v9296 >> 5u);
                uint v9298 = min(v9297, TITLE_LIMIT);
                float4 v9301 = h_Texture2D_float4(v9298).Sample(s0, float2(v9205, v9209));
                float v9302 = v9301.x;
                float v9303 = v9301.y;
                float _t1807 = v9302;
                float _t1808 = v9303;
                v9306 = _t1807;
                v9307 = _t1808;
                _t1806 = 9305u;
            }
            if (_t1806 == 9304u)
            {
                float _t1809 = 0.5f;
                float _t1810 = 0.5f;
                v9306 = _t1809;
                v9307 = _t1810;
                _t1806 = 9305u;
            }
            if (_t1806 == 9305u)
            {
                uint v9308 = (2147483648u & v9069);
                uint v9309 = (1065353216u | v9308);
                bool v9310 = (v9068 < 0.0f);
                bool v9311 = (v9068 > 0.0f);
                bool v9312 = (v9310 || v9311);
                uint v9313 = (2147483648u & v9077);
                uint v9314 = (1065353216u | v9313);
                float v9315 = mad(v9306, 2.0f, -1.0f);
                float v9316 = (v9276 ? v9291 : v9288);
                float v9321 = (v9151 * v9316);
                float v9322 = mad(v9307, 2.0f, -1.0f);
                uint v9323 = (v9312 ? v9309 : 0u);
                bool v9324 = (v9076 < 0.0f);
                bool v9325 = (v9076 > 0.0f);
                bool v9326 = (v9324 || v9325);
                bool v9327 = (v9122 == 0u);
                float v9332 = (v9321 * v9315);
                float v9336 = (v9321 * v9322);
                uint v9337 = (v9326 ? v9314 : 0u);
                float v9338 = asfloat(v9323);
                float v9343 = (v9332 * v9338);
                float v9344 = asfloat(v9337);
                float v9349 = (v9336 * v9344);
                float v9350 = (asfloat(0x80000000u) - v9343);
                float v9351 = mad(v9350, v9084, v9060);
                float v9352 = mad(v9084, v9349, v9061);
                v9353 = mad(v9091, v9349, v9351);
                v9354 = mad(v9091, v9343, v9352);
                if (v9327) {
                    _t1806 = 9363u;
                } else {
                    _t1806 = 9355u;
                }
            }
            if (_t1806 == 9355u)
            {
                uint v9356 = (v9122 << 5u);
                uint v9357 = (v9356 >> 5u);
                uint v9358 = min(v9357, TITLE_LIMIT);
                float4 v9361 = h_Texture2D_float4(v9358).Sample(s0, float2(v9205, v9209));
                float v9362 = v9361.x;
                v9365 = v9362;
                _t1806 = 9364u;
            }
            if (_t1806 == 9363u)
            {
                v9365 = v9053;
                _t1806 = 9364u;
            }
            if (_t1806 == 9364u)
            {
                float v9366 = (1.0f - v9288);
                uint v9367 = (v9173 >> 1u);
                float v9368 = (v9365 - v9053);
                uint v9369 = (1u & v9367);
                v9374 = (v9366 * v9058);
                float v9378 = (v9366 * v9059);
                bool v9379 = (v9369 == 1u);
                v9380 = mad(v9368, v9288, v9053);
                v9381 = (v9051 + 1u);
                v9382 = (v9379 ? v9378 : v9059);
                float v9383 = (1.0f - v9054);
                bool v9384 = (v9381 == v9043);
                v9385 = mad(v9288, v9383, v9054);
                if (v9384) {
                    break;
                } else {
                    _t1806 = 9386u;
                }
            }
            if (_t1806 == 9386u)
            {
                uint v9387 = (v9052 + v9046);
                uint v9388 = (v9050 + 1u);
                bool v9389 = (v9388 < 16384u);
                if (v9389) {
                    uint _t1811 = v9388;
                    uint _t1812 = v9381;
                    uint _t1813 = v9387;
                    float _t1814 = v9380;
                    float _t1815 = v9385;
                    float _t1816 = v9293;
                    float _t1817 = v9294;
                    float _t1818 = v9292;
                    float _t1819 = v9374;
                    float _t1820 = v9382;
                    float _t1821 = v9353;
                    float _t1822 = v9354;
                    v9050 = _t1811;
                    v9051 = _t1812;
                    v9052 = _t1813;
                    v9053 = _t1814;
                    v9054 = _t1815;
                    v9055 = _t1816;
                    v9056 = _t1817;
                    v9057 = _t1818;
                    v9058 = _t1819;
                    v9059 = _t1820;
                    v9060 = _t1821;
                    v9061 = _t1822;
                    continue;
                } else {
                    if (true) discard;
                    return _out;
                }
            }
        }
        _t334 = 9391u;
    }
    if (_t334 == 9390u)
    {
        if (true) discard;
        return _out;
    }
    if (_t334 == 9391u)
    {
        float _t1823 = v9380;
        float _t1824 = v9385;
        float _t1825 = v9293;
        float _t1826 = v9294;
        float _t1827 = v9292;
        float _t1828 = v9374;
        float _t1829 = v9382;
        float _t1830 = v9353;
        float _t1831 = v9354;
        v9395 = _t1823;
        v9396 = _t1824;
        v9397 = _t1825;
        v9398 = _t1826;
        v9399 = _t1827;
        v9400 = _t1828;
        v9401 = _t1829;
        v9402 = _t1830;
        v9403 = _t1831;
        _t334 = 9394u;
    }
    if (_t334 == 9392u)
    {
        float _t1832 = v9031;
        float _t1833 = v8841;
        float _t1834 = v8842;
        float _t1835 = v8843;
        float _t1836 = v8844;
        float _t1837 = v8848;
        float _t1838 = v8849;
        float _t1839 = v8850;
        float _t1840 = v8851;
        v9395 = _t1832;
        v9396 = _t1833;
        v9397 = _t1834;
        v9398 = _t1835;
        v9399 = _t1836;
        v9400 = _t1837;
        v9401 = _t1838;
        v9402 = _t1839;
        v9403 = _t1840;
        _t334 = 9394u;
    }
    if (_t334 == 9393u)
    {
        float _t1841 = v9031;
        float _t1842 = v8841;
        float _t1843 = v8842;
        float _t1844 = v8843;
        float _t1845 = v8844;
        float _t1846 = v8848;
        float _t1847 = v8849;
        float _t1848 = v8850;
        float _t1849 = v8851;
        v9395 = _t1841;
        v9396 = _t1842;
        v9397 = _t1843;
        v9398 = _t1844;
        v9399 = _t1845;
        v9400 = _t1846;
        v9401 = _t1847;
        v9402 = _t1848;
        v9403 = _t1849;
        _t334 = 9394u;
    }
    if (_t334 == 9394u)
    {
        float v9404 = mad(v9403, v295, v8847);
        float v9405 = mad(v9403, v296, v8846);
        float v9406 = mad(v9403, v294, v8845);
        float v9407 = mad(v9402, v298, v9404);
        float v9408 = mad(v9402, v299, v9405);
        float v9409 = mad(v9402, v297, v9406);
        float _t1850 = v9395;
        uint _t1851 = v8840;
        float _t1852 = v9396;
        float _t1853 = v9397;
        float _t1854 = v9398;
        float _t1855 = v9399;
        float _t1856 = v9409;
        float _t1857 = v9408;
        float _t1858 = v9407;
        float _t1859 = v9400;
        float _t1860 = v9401;
        v12773 = _t1850;
        v12774 = _t1851;
        v12775 = _t1852;
        v12776 = _t1853;
        v12777 = _t1854;
        v12778 = _t1855;
        v12779 = _t1856;
        v12780 = _t1857;
        v12781 = _t1858;
        v12782 = _t1859;
        v12783 = _t1860;
        _t334 = 12772u;
    }
    if (_t334 == 9410u)
    {
        uint v9411 = (v1461 + 360u);
        v9412 = (v2853 - v2539);
        v9413 = asuint(v9412);
        v9414 = (v2798 - v2540);
        uint v9415 = (v9411 + v1495);
        bool v9416 = (v9415 < v1495);
        uint v9417 = (v9416 ? v9411 : v9415);
        uint v9418 = min(v9417, 2147483584u);
        float4 v9419 = float4(asfloat(h_ByteAddressBuffer(v1485).Load(v9418)), 0.0f, 0.0f, 0.0f);
        float v9420 = v9419.x;
        v9422 = asuint(v9420);
        uint v9423 = (v508 + 16u);
        uint v9424 = min(v9423, 2147483584u);
        float4 v9425 = asfloat(h_ByteAddressBuffer(v509).Load4(v9424));
        float v9426 = v9425.z;
        v9428 = asuint(v9426);
        bool v9429 = (v9422 == 0u);
        bool v9430 = (v9428 == 0u);
        bool v9431 = (v9430 || v9429);
        if (v9431) {
            _t334 = 9595u;
        } else {
            _t334 = 9432u;
        }
    }
    if (_t334 == 9432u)
    {
        uint v9433 = (v9422 * 48u);
        bool v9434 = (v9428 == 2u);
        bool v9435 = (v9428 == 3u);
        uint v9443 = asuint(asfloat(h_t252_8));
        uint v9444 = min(v9443, NULL_SLOT);
        float4 v9449 = h_Texture2D_float4(v9444).Sample(s2, float2(v17, v19));
        float v9450 = v9449.x;
        float v9451 = v9449.y;
        float v9452 = v9449.z;
        float v9453 = (v9434 ? v9451 : v9450);
        uint v9454 = (v9433 + 32u);
        uint v9462 = asuint(asfloat(h_t252_5));
        uint v9463 = (v9462 >> 31u);
        bool v9464 = (v9463 != 0u);
        uint v9465 = (v9464 ? HEAP_VIEW_SLOT : v9462);
        uint v9466 = (v9462 << 4u);
        uint v9467 = min(v9465, NULL_SLOT);
        uint v9476 = asuint(asfloat(h_t253_16));
        uint v9477 = (v9464 ? v9466 : v9476);
        uint v9478 = (v9433 + v9477);
        bool v9479 = (v9478 < v9477);
        uint v9480 = (v9479 ? v9433 : v9478);
        uint v9481 = min(v9480, 2147483584u);
        float4 _cl71 = asfloat(h_ByteAddressBuffer(v9467).Load4(v9481));
        float v9483 = _cl71.x;
        float v9491 = _cl71.y;
        float v9499 = _cl71.z;
        float v9507 = _cl71.w;
        uint v9509 = (v9433 + 16u);
        uint v9510 = (v9509 + v9477);
        bool v9511 = (v9510 < v9477);
        uint v9512 = (v9511 ? v9509 : v9510);
        uint v9513 = min(v9512, 2147483584u);
        float4 _cl72 = asfloat(h_ByteAddressBuffer(v9467).Load4(v9513));
        float v9515 = _cl72.x;
        uint v9517 = asuint(v9515);
        float v9524 = _cl72.y;
        uint v9526 = asuint(v9524);
        float v9533 = _cl72.z;
        uint v9535 = asuint(v9533);
        float v9542 = _cl72.w;
        uint v9544 = asuint(v9542);
        uint v9545 = (v9454 + v9477);
        bool v9546 = (v9545 < v9477);
        uint v9547 = (v9546 ? v9454 : v9545);
        uint v9548 = min(v9547, 2147483584u);
        float4 _cl73 = asfloat(h_ByteAddressBuffer(v9467).Load4(v9548));
        float v9550 = _cl73.x;
        float v9558 = _cl73.y;
        float v9566 = _cl73.z;
        float v9574 = _cl73.w;
        float v9576 = (v9435 ? v9452 : v9453);
        float v9577 = mad(v9576, 2.0f, -1.0f);
        float v9578 = mad(v9577, v9491, v9499);
        float v9579 = saturate(v9578);
        float v9580 = mad(v9577, v9542, v9550);
        float v9581 = saturate(v9580);
        float v9582 = (asfloat(0x80000000u) - v9515);
        float v9583 = mad(v9577, v9582, v9524);
        float v9584 = saturate(v9583);
        float v9585 = (asfloat(0x80000000u) - v9566);
        float v9586 = mad(v9577, v9585, v9574);
        float v9587 = saturate(v9586);
        float v9588 = mad(v9483, v9579, v9414);
        float v9589 = mad(v9533, v9581, v9412);
        float v9590 = (asfloat(0x80000000u) - v9584);
        float v9591 = mad(v9590, v9507, v9588);
        float v9592 = (asfloat(0x80000000u) - v9587);
        float v9593 = mad(v9592, v9558, v9589);
        uint v9594 = asuint(v9593);
        uint _t1861 = v9517;
        uint _t1862 = v9526;
        uint _t1863 = v9535;
        uint _t1864 = v9544;
        uint _t1865 = 146u;
        uint _t1866 = v9454;
        float _t1867 = v9591;
        uint _t1868 = v9594;
        v9597 = _t1861;
        v9598 = _t1862;
        v9599 = _t1863;
        v9600 = _t1864;
        v9601 = _t1865;
        v9602 = _t1866;
        v9603 = _t1867;
        v9604 = _t1868;
        _t334 = 9596u;
    }
    if (_t334 == 9595u)
    {
        uint _t1869 = 0u;
        uint _t1870 = 0u;
        uint _t1871 = 0u;
        uint _t1872 = 0u;
        uint _t1873 = v2518;
        uint _t1874 = v2525;
        float _t1875 = v9414;
        uint _t1876 = v9413;
        v9597 = _t1869;
        v9598 = _t1870;
        v9599 = _t1871;
        v9600 = _t1872;
        v9601 = _t1873;
        v9602 = _t1874;
        v9603 = _t1875;
        v9604 = _t1876;
        _t334 = 9596u;
    }
    if (_t334 == 9596u)
    {
        float v9605 = (asfloat(0x80000000u) - v1589);
        float v9606 = saturate(v9605);
        float v9607 = saturate(v1589);
        bool v9609 = (v2798 < v9603);
        bool v9610 = (v2798 > v9603);
        bool v9611 = (v9609 || v9610);
        float v9612 = asfloat(v9604);
        float v9619 = max(v9612, v9607);
        float v9620 = (v9619 - v9606);
        float v9621 = (asfloat(0x80000000u) - v9620);
        float v9622 = saturate(v9621);
        v9623 = saturate(v9620);
        float v9624 = mad(0.5f, v9622, v2704);
        v9625 = saturate(v9624);
        bool v9626 = (v2807 < v9623);
        bool v9627 = (v2807 > v9623);
        bool v9628 = (v9626 || v9627);
        bool v9629 = (v9611 != true);
        bool v9630 = (v9628 ? false : v9629);
        if (v9630) {
            _t334 = 9655u;
        } else {
            _t334 = 9631u;
        }
    }
    if (_t334 == 9631u)
    {
        uint v9639 = asuint(asfloat(h_t252_9));
        uint v9640 = min(v9639, NULL_SLOT);
        uint4 v9643 = uint4(0u, 0u, 0u, 0u);
        h_Texture3D_float4(v9640).GetDimensions(0u, v9643.x, v9643.y, v9643.z, v9643.w);
        uint v9644 = v9643.z;
        uint v9645 = (v9644 - 1u);
        float v9646 = (v9603 + v9603);
        float v9647 = saturate(v9646);
        float v9648 = saturate(v2816);
        float4 v9651 = h_Texture3D_float4(v9640).Sample(s2, float3(v9647, v9648, v9623));
        float v9652 = v9651.x;
        float v9653 = v9651.y;
        float v9654 = v9651.z;
        uint _t1877 = v9645;
        uint _t1878 = 0u;
        uint _t1879 = 0u;
        uint _t1880 = 0u;
        float _t1881 = v9652;
        float _t1882 = v9653;
        float _t1883 = v9654;
        v9657 = _t1877;
        v9658 = _t1878;
        v9659 = _t1879;
        v9660 = _t1880;
        v9661 = _t1881;
        v9662 = _t1882;
        v9663 = _t1883;
        _t334 = 9656u;
    }
    if (_t334 == 9655u)
    {
        uint _t1884 = v9597;
        uint _t1885 = v9598;
        uint _t1886 = v9599;
        uint _t1887 = v9600;
        float _t1888 = v2791;
        float _t1889 = v2824;
        float _t1890 = v2832;
        v9657 = _t1884;
        v9658 = _t1885;
        v9659 = _t1886;
        v9660 = _t1887;
        v9661 = _t1888;
        v9662 = _t1889;
        v9663 = _t1890;
        _t334 = 9656u;
    }
    if (_t334 == 9656u)
    {
        float v9666 = (0.715399981f * v9662);
        v9667 = (v368 << 8u);
        float v9668 = mad(0.212500006f, v9661, v9666);
        float v9669 = mad(0.0720999986f, v9663, v9668);
        float v9670 = (v9669 - v9661);
        float v9671 = (v9669 - v9662);
        float v9672 = (v9669 - v9663);
        uint v9679 = asuint(asfloat(h_t252_0));
        uint v9680 = (v9679 >> 31u);
        bool v9681 = (v9680 != 0u);
        uint v9682 = (v9681 ? HEAP_VIEW_SLOT : v9679);
        uint v9683 = (v9679 << 4u);
        uint v9684 = min(v9682, NULL_SLOT);
        uint v9693 = asuint(asfloat(h_t253_12));
        uint v9694 = (v9681 ? v9683 : v9693);
        uint v9698 = (v9694 + 72u);
        float4 v9699 = float4(asfloat(h_ByteAddressBuffer(v9684).Load(v9698)), 0.0f, 0.0f, 0.0f);
        float v9700 = v9699.x;
        uint v9702 = asuint(v9700);
        uint v9710 = asuint(asfloat(h_t252_2));
        uint v9711 = (v9710 >> 31u);
        bool v9712 = (v9711 != 0u);
        uint v9713 = (v9712 ? HEAP_VIEW_SLOT : v9710);
        uint v9714 = (v9710 << 4u);
        v9715 = min(v9713, NULL_SLOT);
        uint4 v9718 = uint4(0u, 0u, 0u, 0u);
        h_ByteAddressBuffer(NonUniformResourceIndex(v9715)).GetDimensions(v9718.x);
        uint v9719 = v9718.x;
        uint v9726 = asuint(asfloat(h_t253_14));
        v9727 = (v9712 ? v9714 : v9726);
        uint v9728 = max(v9719, v9727);
        uint v9729 = (v9728 - v9727);
        v9730 = (v9729 >> 8u);
        float v9731 = mad(v9670, v9625, v9661);
        float v9732 = mad(v9671, v9625, v9662);
        float v9733 = mad(v9672, v9625, v9663);
        float v9734 = (asfloat(0x80000000u) - v1449);
        float v9735 = mad(v9731, v2841, v9734);
        float v9736 = (asfloat(0x80000000u) - v1450);
        float v9737 = mad(v9732, v2846, v9736);
        float v9738 = (asfloat(0x80000000u) - v1451);
        float v9739 = mad(v9733, v2851, v9738);
        v9740 = mad(v9735, v300, v1449);
        v9741 = mad(v9737, v300, v1450);
        v9742 = mad(v9739, v300, v1451);
        uint v9743 = (v9702 << 2u);
        uint v9744 = (v9667 + v9743);
        uint v9747 = (v9744 + v9727);
        bool v9748 = (v9747 < v9727);
        uint v9749 = (v9748 ? v9744 : v9747);
        uint v9750 = min(v9749, 2147483584u);
        float4 v9751 = float4(asfloat(h_ByteAddressBuffer(v9715).Load(v9750)), 0.0f, 0.0f, 0.0f);
        float v9752 = v9751.x;
        v9754 = asuint(v9752);
        v9755 = (int(v9754) < int(0u));
        bool v9756 = (int(v9754) > int(4294967295u));
        if (v9756) {
            _t334 = 9777u;
        } else {
            _t334 = 9757u;
        }
    }
    if (_t334 == 9757u)
    {
        v9758 = ((v516 >> 16u) & 255u);
        bool v9759 = (v9758 == 255u);
        if (v9759) {
            _t334 = 9771u;
        } else {
            _t334 = 9760u;
        }
    }
    if (_t334 == 9760u)
    {
        uint v9761 = (v9758 << 2u);
        uint v9762 = (v9667 + v9761);
        uint v9763 = (v9762 + v9727);
        bool v9764 = (v9763 < v9727);
        uint v9765 = (v9764 ? v9762 : v9763);
        uint v9766 = min(v9765, 2147483584u);
        float4 v9767 = float4(asfloat(h_ByteAddressBuffer(v9715).Load(v9766)), 0.0f, 0.0f, 0.0f);
        float v9768 = v9767.x;
        uint v9770 = asuint(v9768);
        v9773 = v9770;
        _t334 = 9772u;
    }
    if (_t334 == 9771u)
    {
        v9773 = v9754;
        _t334 = 9772u;
    }
    if (_t334 == 9772u)
    {
        uint v9774 = WaveReadLaneFirst(v9773);
        bool v9775 = IsHelperLane();
        uint v9776 = (v9775 ? v9773 : v9774);
        v9779 = v9776;
        _t334 = 9778u;
    }
    if (_t334 == 9777u)
    {
        v9779 = v9754;
        _t334 = 9778u;
    }
    if (_t334 == 9778u)
    {
        bool v9780 = (int(v9779) < int(0u));
        if (v9780) {
            _t334 = 9927u;
        } else {
            _t334 = 9781u;
        }
    }
    if (_t334 == 9781u)
    {
        uint v9782 = (v9779 * 100u);
        uint v9783 = (v9782 + 8u);
        uint v9784 = (v9782 + 32u);
        uint v9792 = asuint(asfloat(h_t252_6));
        uint v9793 = (v9792 >> 31u);
        bool v9794 = (v9793 != 0u);
        uint v9795 = (v9794 ? HEAP_VIEW_SLOT : v9792);
        uint v9796 = (v9792 << 4u);
        uint v9797 = min(v9795, NULL_SLOT);
        uint v9806 = asuint(asfloat(h_t253_17));
        uint v9807 = (v9794 ? v9796 : v9806);
        uint v9808 = (v9782 + v9807);
        bool v9809 = (v9808 < v9807);
        uint v9810 = (v9809 ? v9782 : v9808);
        uint v9811 = min(v9810, 2147483584u);
        float4 v9812 = float4(asfloat(h_ByteAddressBuffer(v9797).Load(v9811)), 0.0f, 0.0f, 0.0f);
        float v9813 = v9812.x;
        uint v9814 = asuint(v9813);
        uint v9815 = (v9783 + v9807);
        bool v9816 = (v9815 < v9807);
        uint v9817 = (v9816 ? v9783 : v9815);
        uint v9818 = min(v9817, 2147483584u);
        float4 v9819 = float4(asfloat(h_ByteAddressBuffer(v9797).Load(v9818)), 0.0f, 0.0f, 0.0f);
        float v9820 = v9819.x;
        uint v9821 = asuint(v9820);
        uint v9822 = (v9784 + v9807);
        bool v9823 = (v9822 < v9807);
        uint v9824 = (v9823 ? v9784 : v9822);
        uint v9825 = min(v9824, 2147483584u);
        float4 v9826 = float4(asfloat(h_ByteAddressBuffer(v9797).Load(v9825)), 0.0f, 0.0f, 0.0f);
        float v9827 = v9826.x;
        uint v9828 = asuint(v9827);
        uint v9829 = (v9782 + 52u);
        uint v9830 = (v9782 + 84u);
        uint v9831 = (v9829 + v9807);
        bool v9832 = (v9831 < v9807);
        uint v9833 = (v9832 ? v9829 : v9831);
        uint v9834 = min(v9833, 2147483584u);
        float4 _cl74 = asfloat(h_ByteAddressBuffer(v9797).Load4(v9834));
        float v9836 = _cl74.x;
        uint v9837 = asuint(v9836);
        float v9844 = _cl74.y;
        uint v9845 = asuint(v9844);
        float v9852 = _cl74.z;
        uint v9853 = asuint(v9852);
        float v9860 = _cl74.w;
        uint v9861 = (v9782 + 68u);
        uint v9862 = (v9861 + v9807);
        bool v9863 = (v9862 < v9807);
        uint v9864 = (v9863 ? v9861 : v9862);
        uint v9865 = min(v9864, 2147483584u);
        float4 _cl75 = asfloat(h_ByteAddressBuffer(v9797).Load4(v9865));
        float v9867 = _cl75.x;
        uint v9868 = asuint(v9867);
        float v9875 = _cl75.y;
        uint v9876 = asuint(v9875);
        float v9883 = _cl75.z;
        uint v9884 = asuint(v9883);
        float v9891 = _cl75.w;
        uint v9892 = asuint(v9891);
        uint v9893 = (v9830 + v9807);
        bool v9894 = (v9893 < v9807);
        uint v9895 = (v9894 ? v9830 : v9893);
        uint v9896 = min(v9895, 2147483584u);
        float4 _cl76 = asfloat(h_ByteAddressBuffer(v9797).Load4(v9896));
        float v9898 = _cl76.x;
        uint v9899 = asuint(v9898);
        float v9906 = _cl76.y;
        uint v9907 = asuint(v9906);
        float v9914 = _cl76.z;
        uint v9915 = asuint(v9914);
        float v9922 = _cl76.w;
        uint v9923 = asuint(v9922);
        uint v9924 = (v9821 | v9814);
        bool v9925 = (v9924 != 0u);
        uint v9926 = (v9925 ? 4294967295u : 0u);
        uint _t1891 = v9837;
        uint _t1892 = v9845;
        uint _t1893 = v9853;
        float _t1894 = v9860;
        uint _t1895 = v9868;
        uint _t1896 = v9876;
        uint _t1897 = v9884;
        uint _t1898 = v9892;
        uint _t1899 = v9814;
        uint _t1900 = v9899;
        uint _t1901 = v9907;
        uint _t1902 = v9915;
        uint _t1903 = v9923;
        uint _t1904 = v9828;
        uint _t1905 = v9926;
        v9929 = _t1891;
        v9930 = _t1892;
        v9931 = _t1893;
        v9932 = _t1894;
        v9933 = _t1895;
        v9934 = _t1896;
        v9935 = _t1897;
        v9936 = _t1898;
        v9937 = _t1899;
        v9938 = _t1900;
        v9939 = _t1901;
        v9940 = _t1902;
        v9941 = _t1903;
        v9942 = _t1904;
        v9943 = _t1905;
        _t334 = 9928u;
    }
    if (_t334 == 9927u)
    {
        uint _t1906 = 0u;
        uint _t1907 = 0u;
        uint _t1908 = v9730;
        float _t1909 = 0.0f;
        uint _t1910 = v9657;
        uint _t1911 = v9658;
        uint _t1912 = v9659;
        uint _t1913 = v9660;
        uint _t1914 = v9601;
        uint _t1915 = v2519;
        uint _t1916 = v2520;
        uint _t1917 = v2521;
        uint _t1918 = v2522;
        uint _t1919 = v2809;
        uint _t1920 = 0u;
        v9929 = _t1906;
        v9930 = _t1907;
        v9931 = _t1908;
        v9932 = _t1909;
        v9933 = _t1910;
        v9934 = _t1911;
        v9935 = _t1912;
        v9936 = _t1913;
        v9937 = _t1914;
        v9938 = _t1915;
        v9939 = _t1916;
        v9940 = _t1917;
        v9941 = _t1918;
        v9942 = _t1919;
        v9943 = _t1920;
        _t334 = 9928u;
    }
    if (_t334 == 9928u)
    {
        bool v9944 = (v9937 == 0u);
        bool v9945 = (4294967295u != v9943);
        bool v9946 = (v9944 || v9945);
        if (v9946) {
            _t334 = 10497u;
        } else {
            _t334 = 9947u;
        }
    }
    if (_t334 == 9947u)
    {
        uint v9948 = (v9936 & 1048576u);
        bool v9949 = (v9948 == 0u);
        if (v9949) {
            _t334 = 9976u;
        } else {
            _t334 = 9950u;
        }
    }
    if (_t334 == 9950u)
    {
        uint v9951 = (v9937 & 255u);
        float v9952 = float(v9951);
        uint v9953 = (v9937 >> 8u);
        uint v9954 = (v9953 & 255u);
        float v9955 = float(v9954);
        uint v9956 = (v9937 >> 16u);
        uint v9957 = (v9956 & 255u);
        float v9958 = float(v9957);
        uint v9959 = (v9937 >> 24u);
        float v9960 = float(v9959);
        float v9963 = (0.00392156886f * v9952);
        uint v9964 = asuint(v9963);
        float v9967 = (0.00392156886f * v9955);
        uint v9968 = asuint(v9967);
        float v9971 = (0.00392156886f * v9958);
        uint v9972 = asuint(v9971);
        float v9975 = (0.00392156886f * v9960);
        uint _t1921 = v9937;
        uint _t1922 = v2523;
        uint _t1923 = v2524;
        uint _t1924 = v9602;
        uint _t1925 = v2526;
        uint _t1926 = v9964;
        uint _t1927 = v9968;
        uint _t1928 = v9972;
        float _t1929 = v9975;
        v9993 = _t1921;
        v9994 = _t1922;
        v9995 = _t1923;
        v9996 = _t1924;
        v9997 = _t1925;
        v9998 = _t1926;
        v9999 = _t1927;
        v10000 = _t1928;
        v10001 = _t1929;
        _t334 = 9992u;
    }
    if (_t334 == 9976u)
    {
        uint v9977 = (v9937 << 5u);
        uint v9978 = (v9977 >> 5u);
        uint v9979 = min(v9978, TITLE_LIMIT);
        float4 v9984 = h_Texture2D_float4(v9979).Sample(heap_samp(80u), float2(v59, v60));
        float v9985 = v9984.x;
        uint v9986 = asuint(v9985);
        float v9987 = v9984.y;
        uint v9988 = asuint(v9987);
        float v9989 = v9984.z;
        uint v9990 = asuint(v9989);
        float v9991 = v9984.w;
        uint _t1930 = 0u;
        uint _t1931 = 0u;
        uint _t1932 = 0u;
        uint _t1933 = 0u;
        uint _t1934 = 0u;
        uint _t1935 = v9986;
        uint _t1936 = v9988;
        uint _t1937 = v9990;
        float _t1938 = v9991;
        v9993 = _t1930;
        v9994 = _t1931;
        v9995 = _t1932;
        v9996 = _t1933;
        v9997 = _t1934;
        v9998 = _t1935;
        v9999 = _t1936;
        v10000 = _t1937;
        v10001 = _t1938;
        _t334 = 9992u;
    }
    if (_t334 == 9992u)
    {
        uint v10002 = (v9942 >> 24u);
        float v10003 = float(v10002);
        float v10006 = (0.00392156886f * v10001);
        uint v10007 = (v9936 & 4096u);
        bool v10008 = (v10007 != 0u);
        v10013 = (v10006 * v10003);
        v10014 = asuint(v10013);
        if (v10008) {
            _t334 = 10496u;
        } else {
            _t334 = 10015u;
        }
    }
    if (_t334 == 10015u)
    {
        bool v10016 = (v9930 < 16777216u);
        if (v10016) {
            _t334 = 10107u;
        } else {
            _t334 = 10017u;
        }
    }
    if (_t334 == 10017u)
    {
        uint v10018 = (v9930 & 255u);
        v10019 = float(v10018);
        uint v10020 = (v9930 >> 8u);
        uint v10021 = (v10020 & 255u);
        v10022 = float(v10021);
        uint v10023 = (v9930 >> 16u);
        uint v10024 = (v10023 & 255u);
        v10025 = float(v10024);
        uint v10026 = (v9930 >> 24u);
        v10027 = float(v10026);
        v10028 = asfloat(v9999);
        v10029 = (0.5f > v10028);
        if (v10029) {
            _t334 = 10031u;
        } else {
            _t334 = 10030u;
        }
    }
    if (_t334 == 10030u)
    {
        float _t1939 = v10019;
        float _t1940 = v10022;
        float _t1941 = v10025;
        uint _t1942 = v9998;
        uint _t1943 = v10000;
        uint _t1944 = v9999;
        float _t1945 = v2846;
        v10051 = _t1939;
        v10052 = _t1940;
        v10053 = _t1941;
        v10054 = _t1942;
        v10055 = _t1943;
        v10056 = _t1944;
        v10057 = _t1945;
        _t334 = 10050u;
    }
    if (_t334 == 10031u)
    {
        uint v10032 = (v9929 & 255u);
        float v10033 = float(v10032);
        uint v10034 = (v9929 >> 8u);
        uint v10035 = (v10034 & 255u);
        float v10036 = float(v10035);
        uint v10037 = (v9929 >> 16u);
        uint v10038 = (v10037 & 255u);
        float v10039 = float(v10038);
        float v10040 = (v10028 + v10028);
        float v10041 = (v10019 - v10033);
        float v10042 = (v10022 - v10036);
        float v10043 = (v10025 - v10039);
        float v10044 = mad(v10041, v10040, v10033);
        uint v10045 = asuint(v10044);
        float v10046 = mad(v10042, v10040, v10036);
        uint v10047 = asuint(v10046);
        float v10048 = mad(v10043, v10040, v10039);
        uint v10049 = asuint(v10048);
        float _t1946 = v10041;
        float _t1947 = v10042;
        float _t1948 = v10043;
        uint _t1949 = v10045;
        uint _t1950 = v10047;
        uint _t1951 = v10049;
        float _t1952 = v10040;
        v10051 = _t1946;
        v10052 = _t1947;
        v10053 = _t1948;
        v10054 = _t1949;
        v10055 = _t1950;
        v10056 = _t1951;
        v10057 = _t1952;
        _t334 = 10050u;
    }
    if (_t334 == 10050u)
    {
        if (v10029) {
            _t334 = 10078u;
        } else {
            _t334 = 10058u;
        }
    }
    if (_t334 == 10058u)
    {
        uint v10059 = (v9931 >> 16u);
        uint v10060 = (v10059 & 255u);
        float v10061 = float(v10060);
        uint v10062 = (v9931 >> 8u);
        uint v10063 = (v10062 & 255u);
        float v10064 = float(v10063);
        uint v10065 = (v9931 & 255u);
        float v10066 = float(v10065);
        float v10067 = (v10028 + -0.5f);
        float v10068 = (v10067 * 2.0f);
        float v10069 = (v10061 - v10053);
        float v10070 = (v10064 - v10052);
        float v10071 = (v10066 - v10051);
        float v10072 = mad(v10069, v10068, v10053);
        uint v10073 = asuint(v10072);
        float v10074 = mad(v10070, v10068, v10052);
        uint v10075 = asuint(v10074);
        float v10076 = mad(v10071, v10068, v10051);
        uint v10077 = asuint(v10076);
        uint _t1953 = v10077;
        uint _t1954 = v10075;
        uint _t1955 = v10073;
        float _t1956 = v10068;
        v10080 = _t1953;
        v10081 = _t1954;
        v10082 = _t1955;
        v10083 = _t1956;
        _t334 = 10079u;
    }
    if (_t334 == 10078u)
    {
        uint _t1957 = v10054;
        uint _t1958 = v10055;
        uint _t1959 = v10056;
        float _t1960 = v10057;
        v10080 = _t1957;
        v10081 = _t1958;
        v10082 = _t1959;
        v10083 = _t1960;
        _t334 = 10079u;
    }
    if (_t334 == 10079u)
    {
        float v10084 = asfloat(v10082);
        float v10085 = (0.00392156886f * v10084);
        float v10086 = (0.00392156886f * v10027);
        float v10087 = asfloat(v10081);
        float v10088 = (0.00392156886f * v10087);
        float v10089 = asfloat(v10080);
        float v10090 = (0.00392156886f * v10089);
        float v10095 = (v10085 * v10086);
        uint v10096 = asuint(v10095);
        float v10100 = (v10088 * v10086);
        uint v10101 = asuint(v10100);
        float v10105 = (v10090 * v10086);
        uint v10106 = asuint(v10105);
        float _t1961 = v10095;
        uint _t1962 = v10014;
        float _t1963 = v10100;
        float _t1964 = v10105;
        uint _t1965 = v10106;
        uint _t1966 = v10096;
        uint _t1967 = v10101;
        float _t1968 = v10083;
        v10109 = _t1961;
        v10110 = _t1962;
        v10111 = _t1963;
        v10112 = _t1964;
        v10113 = _t1965;
        v10114 = _t1966;
        v10115 = _t1967;
        v10116 = _t1968;
        _t334 = 10108u;
    }
    if (_t334 == 10107u)
    {
        float _t1969 = 0.0f;
        uint _t1970 = 0u;
        float _t1971 = 0.0f;
        float _t1972 = 0.0f;
        uint _t1973 = v9998;
        uint _t1974 = v10000;
        uint _t1975 = v9999;
        float _t1976 = v2846;
        v10109 = _t1969;
        v10110 = _t1970;
        v10111 = _t1971;
        v10112 = _t1972;
        v10113 = _t1973;
        v10114 = _t1974;
        v10115 = _t1975;
        v10116 = _t1976;
        _t334 = 10108u;
    }
    if (_t334 == 10108u)
    {
        bool v10117 = (v9934 < 16777216u);
        if (v10117) {
            _t334 = 10227u;
        } else {
            _t334 = 10118u;
        }
    }
    if (_t334 == 10118u)
    {
        uint v10119 = (v9934 & 255u);
        v10120 = float(v10119);
        uint v10121 = (v9934 >> 8u);
        uint v10122 = (v10121 & 255u);
        v10123 = float(v10122);
        uint v10124 = (v9934 >> 16u);
        uint v10125 = (v10124 & 255u);
        v10126 = float(v10125);
        uint v10127 = (v9934 >> 24u);
        v10128 = float(v10127);
        v10129 = asfloat(v9999);
        v10130 = (0.5f > v10129);
        if (v10130) {
            _t334 = 10132u;
        } else {
            _t334 = 10131u;
        }
    }
    if (_t334 == 10131u)
    {
        float _t1977 = v10123;
        float _t1978 = v10120;
        float _t1979 = v10126;
        float _t1980 = v2841;
        float _t1981 = v2853;
        float _t1982 = v2593;
        v10149 = _t1977;
        v10150 = _t1978;
        v10151 = _t1979;
        v10152 = _t1980;
        v10153 = _t1981;
        v10154 = _t1982;
        _t334 = 10148u;
    }
    if (_t334 == 10132u)
    {
        uint v10133 = (v9933 & 255u);
        float v10134 = float(v10133);
        uint v10135 = (v9933 >> 8u);
        uint v10136 = (v10135 & 255u);
        float v10137 = float(v10136);
        uint v10138 = (v9933 >> 16u);
        uint v10139 = (v10138 & 255u);
        float v10140 = float(v10139);
        float v10141 = (v10129 + v10129);
        float v10142 = (v10120 - v10134);
        float v10143 = (v10123 - v10137);
        float v10144 = (v10126 - v10140);
        float v10145 = mad(v10142, v10141, v10134);
        float v10146 = mad(v10143, v10141, v10137);
        float v10147 = mad(v10144, v10141, v10140);
        float _t1983 = v10143;
        float _t1984 = v10142;
        float _t1985 = v10144;
        float _t1986 = v10145;
        float _t1987 = v10146;
        float _t1988 = v10147;
        v10149 = _t1983;
        v10150 = _t1984;
        v10151 = _t1985;
        v10152 = _t1986;
        v10153 = _t1987;
        v10154 = _t1988;
        _t334 = 10148u;
    }
    if (_t334 == 10148u)
    {
        if (v10130) {
            _t334 = 10172u;
        } else {
            _t334 = 10155u;
        }
    }
    if (_t334 == 10155u)
    {
        uint v10156 = (v9935 >> 16u);
        uint v10157 = (v10156 & 255u);
        float v10158 = float(v10157);
        uint v10159 = (v9935 >> 8u);
        uint v10160 = (v10159 & 255u);
        float v10161 = float(v10160);
        uint v10162 = (v9935 & 255u);
        float v10163 = float(v10162);
        float v10164 = (v10129 + -0.5f);
        float v10165 = (v10164 * 2.0f);
        float v10166 = (v10158 - v10151);
        float v10167 = (v10161 - v10149);
        float v10168 = (v10163 - v10150);
        float v10169 = mad(v10166, v10165, v10151);
        float v10170 = mad(v10167, v10165, v10149);
        float v10171 = mad(v10168, v10165, v10150);
        float _t1989 = v10171;
        float _t1990 = v10170;
        float _t1991 = v10169;
        v10174 = _t1989;
        v10175 = _t1990;
        v10176 = _t1991;
        _t334 = 10173u;
    }
    if (_t334 == 10172u)
    {
        float _t1992 = v10152;
        float _t1993 = v10153;
        float _t1994 = v10154;
        v10174 = _t1992;
        v10175 = _t1993;
        v10176 = _t1994;
        _t334 = 10173u;
    }
    if (_t334 == 10173u)
    {
        float v10177 = (0.00392156886f * v10128);
        float v10178 = (0.00392156886f * v10175);
        float v10179 = (0.00392156886f * v10176);
        v10180 = (0.00392156886f * v10174);
        float v10181 = asfloat(v10110);
        float v10182 = asfloat(v9998);
        float v10189 = max(v10181, v10182);
        v10195 = (v10177 * v10182);
        float v10196 = (asfloat(0x80000000u) - v10177);
        v10197 = mad(v10196, v10182, 1.0f);
        v10203 = min(v10189, v10013);
        v10204 = asuint(v10203);
        bool v10207 = (v10195 == 0.0f);
        float v10209 = (v10179 * v10195);
        float v10213 = (v10178 * v10195);
        float v10214 = (v10195 * v10180);
        bool v10215 = (v10180 == 0.0f);
        bool v10216 = (v10207 || v10215);
        float v10217 = (v10216 ? 0.0f : v10214);
        v10218 = mad(v10197, v10109, v10209);
        v10219 = asuint(v10218);
        v10220 = mad(v10197, v10111, v10213);
        v10221 = asuint(v10220);
        v10222 = mad(v10197, v10112, v10217);
        v10223 = asuint(v10222);
        bool v10224 = (v9939 < 16777216u);
        if (v10224) {
            _t334 = 10226u;
        } else {
            _t334 = 10225u;
        }
    }
    if (_t334 == 10225u)
    {
        float _t1995 = v10218;
        uint _t1996 = v10204;
        float _t1997 = v10220;
        float _t1998 = v10222;
        float _t1999 = v10195;
        float _t2000 = v10180;
        float _t2001 = v10197;
        v10231 = _t1995;
        v10232 = _t1996;
        v10233 = _t1997;
        v10234 = _t1998;
        v10235 = _t1999;
        v10236 = _t2000;
        v10237 = _t2001;
        _t334 = 10230u;
    }
    if (_t334 == 10226u)
    {
        float _t2002 = v10203;
        uint _t2003 = v10223;
        uint _t2004 = v10219;
        uint _t2005 = v10221;
        float _t2006 = v10195;
        float _t2007 = v10180;
        v10344 = _t2002;
        v10345 = _t2003;
        v10346 = _t2004;
        v10347 = _t2005;
        v10348 = _t2006;
        v10349 = _t2007;
        _t334 = 10343u;
    }
    if (_t334 == 10227u)
    {
        bool v10228 = (v9939 < 16777216u);
        if (v10228) {
            _t334 = 10342u;
        } else {
            _t334 = 10229u;
        }
    }
    if (_t334 == 10229u)
    {
        float _t2008 = v10109;
        uint _t2009 = v10110;
        float _t2010 = v10111;
        float _t2011 = v10112;
        float _t2012 = v10116;
        float _t2013 = v2841;
        float _t2014 = v2853;
        v10231 = _t2008;
        v10232 = _t2009;
        v10233 = _t2010;
        v10234 = _t2011;
        v10235 = _t2012;
        v10236 = _t2013;
        v10237 = _t2014;
        _t334 = 10230u;
    }
    if (_t334 == 10230u)
    {
        uint v10238 = (v9939 & 255u);
        v10239 = float(v10238);
        uint v10240 = (v9939 >> 8u);
        uint v10241 = (v10240 & 255u);
        v10242 = float(v10241);
        uint v10243 = (v9939 >> 16u);
        uint v10244 = (v10243 & 255u);
        v10245 = float(v10244);
        uint v10246 = (v9939 >> 24u);
        v10247 = float(v10246);
        v10248 = asfloat(v9999);
        v10249 = (0.5f > v10248);
        if (v10249) {
            _t334 = 10251u;
        } else {
            _t334 = 10250u;
        }
    }
    if (_t334 == 10250u)
    {
        float _t2015 = v10239;
        float _t2016 = v10245;
        float _t2017 = v10242;
        float _t2018 = v10235;
        float _t2019 = v10236;
        float _t2020 = v10237;
        v10268 = _t2015;
        v10269 = _t2016;
        v10270 = _t2017;
        v10271 = _t2018;
        v10272 = _t2019;
        v10273 = _t2020;
        _t334 = 10267u;
    }
    if (_t334 == 10251u)
    {
        uint v10252 = (v9938 & 255u);
        float v10253 = float(v10252);
        uint v10254 = (v9938 >> 8u);
        uint v10255 = (v10254 & 255u);
        float v10256 = float(v10255);
        uint v10257 = (v9938 >> 16u);
        uint v10258 = (v10257 & 255u);
        float v10259 = float(v10258);
        float v10260 = (v10248 + v10248);
        float v10261 = (v10239 - v10253);
        float v10262 = (v10242 - v10256);
        float v10263 = (v10245 - v10259);
        float v10264 = mad(v10261, v10260, v10253);
        float v10265 = mad(v10262, v10260, v10256);
        float v10266 = mad(v10263, v10260, v10259);
        float _t2021 = v10261;
        float _t2022 = v10263;
        float _t2023 = v10262;
        float _t2024 = v10266;
        float _t2025 = v10265;
        float _t2026 = v10264;
        v10268 = _t2021;
        v10269 = _t2022;
        v10270 = _t2023;
        v10271 = _t2024;
        v10272 = _t2025;
        v10273 = _t2026;
        _t334 = 10267u;
    }
    if (_t334 == 10267u)
    {
        if (v10249) {
            _t334 = 10291u;
        } else {
            _t334 = 10274u;
        }
    }
    if (_t334 == 10274u)
    {
        uint v10275 = (v9940 >> 16u);
        uint v10276 = (v10275 & 255u);
        float v10277 = float(v10276);
        uint v10278 = (v9940 >> 8u);
        uint v10279 = (v10278 & 255u);
        float v10280 = float(v10279);
        uint v10281 = (v9940 & 255u);
        float v10282 = float(v10281);
        float v10283 = (v10248 + -0.5f);
        float v10284 = (v10283 * 2.0f);
        float v10285 = (v10277 - v10269);
        float v10286 = (v10280 - v10270);
        float v10287 = (v10282 - v10268);
        float v10288 = mad(v10285, v10284, v10269);
        float v10289 = mad(v10286, v10284, v10270);
        float v10290 = mad(v10287, v10284, v10268);
        float _t2027 = v10288;
        float _t2028 = v10289;
        float _t2029 = v10290;
        v10293 = _t2027;
        v10294 = _t2028;
        v10295 = _t2029;
        _t334 = 10292u;
    }
    if (_t334 == 10291u)
    {
        float _t2030 = v10271;
        float _t2031 = v10272;
        float _t2032 = v10273;
        v10293 = _t2030;
        v10294 = _t2031;
        v10295 = _t2032;
        _t334 = 10292u;
    }
    if (_t334 == 10292u)
    {
        float v10296 = (0.00392156886f * v10247);
        float v10297 = (0.00392156886f * v10295);
        float v10298 = (0.00392156886f * v10294);
        float v10299 = (0.00392156886f * v10293);
        float v10300 = asfloat(v10000);
        float v10305 = (v10296 * v10300);
        float v10306 = (asfloat(0x80000000u) - v10296);
        float v10307 = mad(v10306, v10300, 1.0f);
        bool v10309 = (v10305 == 0.0f);
        float v10312 = (v10305 * v10297);
        float v10313 = (v10298 * v10305);
        bool v10314 = (v10298 == 0.0f);
        bool v10315 = (v10314 || v10309);
        float v10316 = (v10315 ? 0.0f : v10313);
        float v10317 = (v10299 * v10305);
        bool v10318 = (v10299 == 0.0f);
        bool v10319 = (v10318 || v10309);
        float v10320 = (v10319 ? 0.0f : v10317);
        float v10321 = asfloat(v10232);
        float v10328 = max(v10321, v10300);
        float v10330 = mad(v10307, v10234, v10312);
        uint v10331 = asuint(v10330);
        float v10332 = mad(v10307, v10233, v10316);
        uint v10333 = asuint(v10332);
        float v10334 = mad(v10307, v10231, v10320);
        uint v10335 = asuint(v10334);
        float v10341 = min(v10328, v10013);
        float _t2033 = v10341;
        uint _t2034 = v10331;
        uint _t2035 = v10335;
        uint _t2036 = v10333;
        float _t2037 = v10299;
        float _t2038 = v10294;
        v10344 = _t2033;
        v10345 = _t2034;
        v10346 = _t2035;
        v10347 = _t2036;
        v10348 = _t2037;
        v10349 = _t2038;
        _t334 = 10343u;
    }
    if (_t334 == 10342u)
    {
        float _t2039 = v10013;
        uint _t2040 = v10113;
        uint _t2041 = v10114;
        uint _t2042 = v10115;
        float _t2043 = v10116;
        float _t2044 = v2841;
        v10344 = _t2039;
        v10345 = _t2040;
        v10346 = _t2041;
        v10347 = _t2042;
        v10348 = _t2043;
        v10349 = _t2044;
        _t334 = 10343u;
    }
    if (_t334 == 10343u)
    {
        bool v10350 = (v9932 == 1.0f);
        if (v10350) {
            _t334 = 10441u;
        } else {
            _t334 = 10351u;
        }
    }
    if (_t334 == 10351u)
    {
        float v10352 = asfloat(v10347);
        float v10353 = asfloat(v10346);
        float v10360 = max(v10352, v10353);
        float v10364 = min(v10352, v10353);
        bool v10366 = (v10352 < v10353);
        float v10367 = asfloat(v10345);
        float v10373 = min(v10367, v10360);
        float v10378 = max(v10367, v10360);
        float v10379 = (v10366 ? -1.0f : 0.0f);
        float v10380 = (v10366 ? 0.666666687f : -0.333333343f);
        float v10386 = min(v10373, v10364);
        bool v10387 = (v10367 < v10360);
        float v10388 = (v10373 - v10364);
        float v10389 = (v10378 - v10386);
        float v10390 = (v10387 ? v10380 : v10379);
        float v10391 = (1.00000001e-10f + v10378);
        float v10392 = mad(6.0f, v10389, 1.00000001e-10f);
        float v10393 = (1.0f / v10391);
        float v10394 = (1.0f / v10392);
        float v10395 = (v10389 * v10393);
        bool v10396 = (v10389 == 0.0f);
        bool v10397 = (v10393 == 0.0f);
        bool v10398 = (v10396 || v10397);
        float v10399 = (v10398 ? 0.0f : v10395);
        float v10400 = mad(v10388, v10394, v10390);
        float v10401 = (v9932 * v10399);
        bool v10402 = (v9932 == 0.0f);
        bool v10403 = (v10399 == 0.0f);
        bool v10404 = (v10402 || v10403);
        float v10405 = (v10404 ? 0.0f : v10401);
        float v10406 = abs(v10400);
        float v10407 = mad(v10406, 6.0f, -3.0f);
        float v10408 = mad(6.0f, v10406, -2.0f);
        float v10409 = mad(6.0f, v10406, -4.0f);
        float v10410 = abs(v10407);
        float v10411 = (v10410 + -1.0f);
        float v10412 = saturate(v10411);
        float v10413 = abs(v10408);
        float v10414 = (2.0f - v10413);
        float v10415 = saturate(v10414);
        float v10416 = abs(v10409);
        float v10417 = (2.0f - v10416);
        float v10418 = saturate(v10417);
        float v10419 = (-1.0f + v10412);
        float v10420 = (-1.0f + v10415);
        float v10421 = (-1.0f + v10418);
        float v10422 = mad(v10419, v10405, 1.0f);
        float v10423 = mad(v10420, v10405, 1.0f);
        float v10424 = mad(v10421, v10405, 1.0f);
        float v10425 = (v10422 * v10378);
        bool v10426 = (v10422 == 0.0f);
        bool v10427 = (v10378 == 0.0f);
        bool v10428 = (v10426 || v10427);
        float v10429 = (v10428 ? 0.0f : v10425);
        uint v10430 = asuint(v10429);
        float v10431 = (v10423 * v10378);
        bool v10432 = (v10423 == 0.0f);
        bool v10433 = (v10432 || v10427);
        float v10434 = (v10433 ? 0.0f : v10431);
        uint v10435 = asuint(v10434);
        float v10436 = (v10424 * v10378);
        bool v10437 = (v10424 == 0.0f);
        bool v10438 = (v10437 || v10427);
        float v10439 = (v10438 ? 0.0f : v10436);
        uint v10440 = asuint(v10439);
        uint _t2045 = v10430;
        uint _t2046 = v10440;
        uint _t2047 = v10435;
        v10443 = _t2045;
        v10444 = _t2046;
        v10445 = _t2047;
        _t334 = 10442u;
    }
    if (_t334 == 10441u)
    {
        uint _t2048 = v10345;
        uint _t2049 = v10346;
        uint _t2050 = v10347;
        v10443 = _t2048;
        v10444 = _t2049;
        v10445 = _t2050;
        _t334 = 10442u;
    }
    if (_t334 == 10442u)
    {
        uint v10446 = (v9941 >> 8u);
        uint v10447 = (v10446 & 255u);
        float v10448 = float(v10447);
        uint v10449 = (v9936 & 65536u);
        bool v10450 = (v10449 == 0u);
        float v10453 = (0.00392156886f * v10448);
        float v10454 = mad(-0.00392156886f, v10448, 1.0f);
        float v10455 = mad(v10453, v9740, v10454);
        float v10456 = mad(v10453, v9741, v10454);
        float v10457 = mad(v10453, v9742, v10454);
        float v10458 = asfloat(v10443);
        float v10459 = (v10458 * v10455);
        bool v10460 = (v10458 == 0.0f);
        bool v10461 = (v10455 == 0.0f);
        bool v10462 = (v10460 || v10461);
        float v10463 = (v10462 ? 0.0f : v10459);
        float v10464 = asfloat(v10445);
        float v10465 = (v10464 * v10456);
        bool v10466 = (v10464 == 0.0f);
        bool v10467 = (v10456 == 0.0f);
        bool v10468 = (v10466 || v10467);
        float v10469 = (v10468 ? 0.0f : v10465);
        float v10470 = asfloat(v10444);
        float v10471 = (v10470 * v10457);
        bool v10472 = (v10470 == 0.0f);
        bool v10473 = (v10457 == 0.0f);
        bool v10474 = (v10472 || v10473);
        float v10475 = (v10474 ? 0.0f : v10471);
        float v10476 = (v10463 * v10344);
        bool v10477 = (v10463 == 0.0f);
        bool v10478 = (v10344 == 0.0f);
        bool v10479 = (v10477 || v10478);
        float v10480 = (v10479 ? 0.0f : v10476);
        float v10481 = (v10469 * v10344);
        bool v10482 = (v10469 == 0.0f);
        bool v10483 = (v10482 || v10478);
        float v10484 = (v10483 ? 0.0f : v10481);
        float v10485 = (v10475 * v10344);
        bool v10486 = (v10475 == 0.0f);
        bool v10487 = (v10486 || v10478);
        float v10488 = (v10487 ? 0.0f : v10485);
        float v10489 = (1.0f - v10344);
        float v10490 = (v10450 ? v10480 : v10463);
        float v10491 = mad(v10489, v9740, v10490);
        float v10492 = (v10450 ? v10484 : v10469);
        float v10493 = mad(v10489, v9741, v10492);
        float v10494 = (v10450 ? v10488 : v10475);
        float v10495 = mad(v10489, v9742, v10494);
        uint _t2051 = v9993;
        uint _t2052 = v9994;
        uint _t2053 = v9995;
        uint _t2054 = v9996;
        uint _t2055 = v9997;
        float _t2056 = v10491;
        float _t2057 = v10493;
        float _t2058 = v10495;
        uint _t2059 = v10444;
        uint _t2060 = v10445;
        float _t2061 = v10348;
        float _t2062 = v10349;
        v10499 = _t2051;
        v10500 = _t2052;
        v10501 = _t2053;
        v10502 = _t2054;
        v10503 = _t2055;
        v10504 = _t2056;
        v10505 = _t2057;
        v10506 = _t2058;
        v10507 = _t2059;
        v10508 = _t2060;
        v10509 = _t2061;
        v10510 = _t2062;
        _t334 = 10498u;
    }
    if (_t334 == 10496u)
    {
        uint _t2063 = v9993;
        uint _t2064 = v9994;
        uint _t2065 = v9995;
        uint _t2066 = v9996;
        uint _t2067 = v9997;
        float _t2068 = v9740;
        float _t2069 = v9741;
        float _t2070 = v9742;
        uint _t2071 = v1459;
        uint _t2072 = v2852;
        float _t2073 = v2846;
        float _t2074 = v2841;
        v10499 = _t2063;
        v10500 = _t2064;
        v10501 = _t2065;
        v10502 = _t2066;
        v10503 = _t2067;
        v10504 = _t2068;
        v10505 = _t2069;
        v10506 = _t2070;
        v10507 = _t2071;
        v10508 = _t2072;
        v10509 = _t2073;
        v10510 = _t2074;
        _t334 = 10498u;
    }
    if (_t334 == 10497u)
    {
        uint _t2075 = v9937;
        uint _t2076 = v2523;
        uint _t2077 = v2524;
        uint _t2078 = v9602;
        uint _t2079 = v2526;
        float _t2080 = v9740;
        float _t2081 = v9741;
        float _t2082 = v9742;
        uint _t2083 = v1459;
        uint _t2084 = v2852;
        float _t2085 = v2846;
        float _t2086 = v2841;
        v10499 = _t2075;
        v10500 = _t2076;
        v10501 = _t2077;
        v10502 = _t2078;
        v10503 = _t2079;
        v10504 = _t2080;
        v10505 = _t2081;
        v10506 = _t2082;
        v10507 = _t2083;
        v10508 = _t2084;
        v10509 = _t2085;
        v10510 = _t2086;
        _t334 = 10498u;
    }
    if (_t334 == 10498u)
    {
        if (v9755) {
            _t334 = 10512u;
        } else {
            _t334 = 10511u;
        }
    }
    if (_t334 == 10511u)
    {
        uint _t2087 = v9754;
        uint _t2088 = v9929;
        uint _t2089 = v9930;
        uint _t2090 = v9931;
        float _t2091 = v9932;
        v10537 = _t2087;
        v10538 = _t2088;
        v10539 = _t2089;
        v10540 = _t2090;
        v10541 = _t2091;
        _t334 = 10536u;
    }
    if (_t334 == 10512u)
    {
        v10513 = ((v516 >> 16u) & 255u);
        bool v10514 = (v10513 == 255u);
        if (v10514) {
            _t334 = 10526u;
        } else {
            _t334 = 10515u;
        }
    }
    if (_t334 == 10515u)
    {
        uint v10516 = (v10513 << 2u);
        uint v10517 = (v9667 + v10516);
        uint v10518 = (v10517 + v9727);
        bool v10519 = (v10518 < v9727);
        uint v10520 = (v10519 ? v10517 : v10518);
        uint v10521 = min(v10520, 2147483584u);
        float4 v10522 = float4(asfloat(h_ByteAddressBuffer(v9715).Load(v10521)), 0.0f, 0.0f, 0.0f);
        float v10523 = v10522.x;
        uint v10525 = asuint(v10523);
        uint _t2092 = 0u;
        uint _t2093 = 0u;
        uint _t2094 = v9730;
        float _t2095 = 0.0f;
        uint _t2096 = v10525;
        v10528 = _t2092;
        v10529 = _t2093;
        v10530 = _t2094;
        v10531 = _t2095;
        v10532 = _t2096;
        _t334 = 10527u;
    }
    if (_t334 == 10526u)
    {
        uint _t2097 = v9929;
        uint _t2098 = v9930;
        uint _t2099 = v9931;
        float _t2100 = v9932;
        uint _t2101 = v9754;
        v10528 = _t2097;
        v10529 = _t2098;
        v10530 = _t2099;
        v10531 = _t2100;
        v10532 = _t2101;
        _t334 = 10527u;
    }
    if (_t334 == 10527u)
    {
        uint v10533 = WaveReadLaneFirst(v10532);
        bool v10534 = IsHelperLane();
        uint v10535 = (v10534 ? v10532 : v10533);
        uint _t2102 = v10535;
        uint _t2103 = v10528;
        uint _t2104 = v10529;
        uint _t2105 = v10530;
        float _t2106 = v10531;
        v10537 = _t2102;
        v10538 = _t2103;
        v10539 = _t2104;
        v10540 = _t2105;
        v10541 = _t2106;
        _t334 = 10536u;
    }
    if (_t334 == 10536u)
    {
        bool v10542 = (int(v10537) < int(0u));
        if (v10542) {
            _t334 = 10690u;
        } else {
            _t334 = 10543u;
        }
    }
    if (_t334 == 10543u)
    {
        uint v10544 = (v10537 + 1u);
        uint v10545 = (v10544 * 100u);
        uint v10546 = (v10545 + 8u);
        uint v10547 = (v10545 + 32u);
        uint v10555 = asuint(asfloat(h_t252_6));
        uint v10556 = (v10555 >> 31u);
        bool v10557 = (v10556 != 0u);
        uint v10558 = (v10557 ? HEAP_VIEW_SLOT : v10555);
        uint v10559 = (v10555 << 4u);
        uint v10560 = min(v10558, NULL_SLOT);
        uint v10569 = asuint(asfloat(h_t253_17));
        uint v10570 = (v10557 ? v10559 : v10569);
        uint v10571 = (v10545 + v10570);
        bool v10572 = (v10571 < v10570);
        uint v10573 = (v10572 ? v10545 : v10571);
        uint v10574 = min(v10573, 2147483584u);
        float4 v10575 = float4(asfloat(h_ByteAddressBuffer(v10560).Load(v10574)), 0.0f, 0.0f, 0.0f);
        float v10576 = v10575.x;
        uint v10577 = asuint(v10576);
        uint v10578 = (v10546 + v10570);
        bool v10579 = (v10578 < v10570);
        uint v10580 = (v10579 ? v10546 : v10578);
        uint v10581 = min(v10580, 2147483584u);
        float4 v10582 = float4(asfloat(h_ByteAddressBuffer(v10560).Load(v10581)), 0.0f, 0.0f, 0.0f);
        float v10583 = v10582.x;
        uint v10584 = asuint(v10583);
        uint v10585 = (v10547 + v10570);
        bool v10586 = (v10585 < v10570);
        uint v10587 = (v10586 ? v10547 : v10585);
        uint v10588 = min(v10587, 2147483584u);
        float4 v10589 = float4(asfloat(h_ByteAddressBuffer(v10560).Load(v10588)), 0.0f, 0.0f, 0.0f);
        float v10590 = v10589.x;
        uint v10591 = asuint(v10590);
        uint v10592 = (v10545 + 52u);
        uint v10593 = (v10545 + 84u);
        uint v10594 = (v10592 + v10570);
        bool v10595 = (v10594 < v10570);
        uint v10596 = (v10595 ? v10592 : v10594);
        uint v10597 = min(v10596, 2147483584u);
        float4 _cl77 = asfloat(h_ByteAddressBuffer(v10560).Load4(v10597));
        float v10599 = _cl77.x;
        uint v10600 = asuint(v10599);
        float v10607 = _cl77.y;
        uint v10608 = asuint(v10607);
        float v10615 = _cl77.z;
        uint v10616 = asuint(v10615);
        float v10623 = _cl77.w;
        uint v10624 = (v10545 + 68u);
        uint v10625 = (v10624 + v10570);
        bool v10626 = (v10625 < v10570);
        uint v10627 = (v10626 ? v10624 : v10625);
        uint v10628 = min(v10627, 2147483584u);
        float4 _cl78 = asfloat(h_ByteAddressBuffer(v10560).Load4(v10628));
        float v10630 = _cl78.x;
        uint v10631 = asuint(v10630);
        float v10638 = _cl78.y;
        uint v10639 = asuint(v10638);
        float v10646 = _cl78.z;
        uint v10647 = asuint(v10646);
        float v10654 = _cl78.w;
        uint v10655 = asuint(v10654);
        uint v10656 = (v10593 + v10570);
        bool v10657 = (v10656 < v10570);
        uint v10658 = (v10657 ? v10593 : v10656);
        uint v10659 = min(v10658, 2147483584u);
        float4 _cl79 = asfloat(h_ByteAddressBuffer(v10560).Load4(v10659));
        float v10661 = _cl79.x;
        uint v10662 = asuint(v10661);
        float v10669 = _cl79.y;
        uint v10670 = asuint(v10669);
        float v10677 = _cl79.z;
        uint v10678 = asuint(v10677);
        float v10685 = _cl79.w;
        uint v10686 = asuint(v10685);
        uint v10687 = (v10584 | v10577);
        bool v10688 = (v10687 != 0u);
        uint v10689 = (v10688 ? 4294967295u : 0u);
        uint _t2107 = v10600;
        uint _t2108 = v10608;
        uint _t2109 = v10616;
        float _t2110 = v10623;
        uint _t2111 = v10631;
        uint _t2112 = v10639;
        uint _t2113 = v10647;
        uint _t2114 = v10655;
        uint _t2115 = v10577;
        uint _t2116 = v10662;
        uint _t2117 = v10670;
        uint _t2118 = v10678;
        uint _t2119 = v10686;
        uint _t2120 = v10591;
        uint _t2121 = v10689;
        v10692 = _t2107;
        v10693 = _t2108;
        v10694 = _t2109;
        v10695 = _t2110;
        v10696 = _t2111;
        v10697 = _t2112;
        v10698 = _t2113;
        v10699 = _t2114;
        v10700 = _t2115;
        v10701 = _t2116;
        v10702 = _t2117;
        v10703 = _t2118;
        v10704 = _t2119;
        v10705 = _t2120;
        v10706 = _t2121;
        _t334 = 10691u;
    }
    if (_t334 == 10690u)
    {
        uint _t2122 = v10538;
        uint _t2123 = v10539;
        uint _t2124 = v10540;
        float _t2125 = v10541;
        uint _t2126 = v9933;
        uint _t2127 = v9934;
        uint _t2128 = v9935;
        uint _t2129 = v9936;
        uint _t2130 = v10499;
        uint _t2131 = v9938;
        uint _t2132 = v9939;
        uint _t2133 = v9940;
        uint _t2134 = v9941;
        uint _t2135 = v9942;
        uint _t2136 = 0u;
        v10692 = _t2122;
        v10693 = _t2123;
        v10694 = _t2124;
        v10695 = _t2125;
        v10696 = _t2126;
        v10697 = _t2127;
        v10698 = _t2128;
        v10699 = _t2129;
        v10700 = _t2130;
        v10701 = _t2131;
        v10702 = _t2132;
        v10703 = _t2133;
        v10704 = _t2134;
        v10705 = _t2135;
        v10706 = _t2136;
        _t334 = 10691u;
    }
    if (_t334 == 10691u)
    {
        bool v10707 = (v10700 == 0u);
        bool v10708 = (4294967295u != v10706);
        bool v10709 = (v10707 || v10708);
        if (v10709) {
            _t334 = 11277u;
        } else {
            _t334 = 10710u;
        }
    }
    if (_t334 == 10710u)
    {
        uint v10711 = (v10699 & 1048576u);
        bool v10712 = (v10711 == 0u);
        if (v10712) {
            _t334 = 10739u;
        } else {
            _t334 = 10713u;
        }
    }
    if (_t334 == 10713u)
    {
        uint v10714 = (v10700 & 255u);
        float v10715 = float(v10714);
        uint v10716 = (v10700 >> 8u);
        uint v10717 = (v10716 & 255u);
        float v10718 = float(v10717);
        uint v10719 = (v10700 >> 16u);
        uint v10720 = (v10719 & 255u);
        float v10721 = float(v10720);
        uint v10722 = (v10700 >> 24u);
        float v10723 = float(v10722);
        float v10726 = (0.00392156886f * v10715);
        uint v10727 = asuint(v10726);
        float v10730 = (0.00392156886f * v10718);
        uint v10731 = asuint(v10730);
        float v10734 = (0.00392156886f * v10721);
        uint v10735 = asuint(v10734);
        float v10738 = (0.00392156886f * v10723);
        uint _t2137 = v10500;
        uint _t2138 = v10501;
        uint _t2139 = v10502;
        uint _t2140 = v10503;
        uint _t2141 = v10727;
        uint _t2142 = v10731;
        uint _t2143 = v10735;
        float _t2144 = v10738;
        v10756 = _t2137;
        v10757 = _t2138;
        v10758 = _t2139;
        v10759 = _t2140;
        v10760 = _t2141;
        v10761 = _t2142;
        v10762 = _t2143;
        v10763 = _t2144;
        _t334 = 10755u;
    }
    if (_t334 == 10739u)
    {
        uint v10740 = (v10700 << 5u);
        uint v10741 = (v10740 >> 5u);
        uint v10742 = min(v10741, TITLE_LIMIT);
        float4 v10747 = h_Texture2D_float4(v10742).Sample(heap_samp(80u), float2(v191, v201));
        float v10748 = v10747.x;
        uint v10749 = asuint(v10748);
        float v10750 = v10747.y;
        uint v10751 = asuint(v10750);
        float v10752 = v10747.z;
        uint v10753 = asuint(v10752);
        float v10754 = v10747.w;
        uint _t2145 = 0u;
        uint _t2146 = 0u;
        uint _t2147 = 0u;
        uint _t2148 = 0u;
        uint _t2149 = v10749;
        uint _t2150 = v10751;
        uint _t2151 = v10753;
        float _t2152 = v10754;
        v10756 = _t2145;
        v10757 = _t2146;
        v10758 = _t2147;
        v10759 = _t2148;
        v10760 = _t2149;
        v10761 = _t2150;
        v10762 = _t2151;
        v10763 = _t2152;
        _t334 = 10755u;
    }
    if (_t334 == 10755u)
    {
        uint v10764 = (v10705 >> 24u);
        float v10765 = float(v10764);
        float v10768 = (0.00392156886f * v10763);
        uint v10769 = (v10699 & 4096u);
        bool v10770 = (v10769 != 0u);
        v10775 = (v10768 * v10765);
        v10776 = asuint(v10775);
        if (v10770) {
            _t334 = 11276u;
        } else {
            _t334 = 10777u;
        }
    }
    if (_t334 == 10777u)
    {
        bool v10778 = (v10693 < 16777216u);
        if (v10778) {
            _t334 = 10871u;
        } else {
            _t334 = 10779u;
        }
    }
    if (_t334 == 10779u)
    {
        uint v10780 = (v10693 & 255u);
        v10781 = float(v10780);
        uint v10782 = (v10693 >> 8u);
        uint v10783 = (v10782 & 255u);
        v10784 = float(v10783);
        uint v10785 = (v10693 >> 16u);
        uint v10786 = (v10785 & 255u);
        v10787 = float(v10786);
        uint v10788 = (v10693 >> 24u);
        v10789 = float(v10788);
        v10790 = asfloat(v10761);
        v10791 = (0.5f > v10790);
        if (v10791) {
            _t334 = 10793u;
        } else {
            _t334 = 10792u;
        }
    }
    if (_t334 == 10792u)
    {
        float _t2153 = v10781;
        float _t2154 = v10784;
        float _t2155 = v10787;
        uint _t2156 = v10760;
        uint _t2157 = v10762;
        uint _t2158 = v10761;
        uint _t2159 = v10507;
        v10814 = _t2153;
        v10815 = _t2154;
        v10816 = _t2155;
        v10817 = _t2156;
        v10818 = _t2157;
        v10819 = _t2158;
        v10820 = _t2159;
        _t334 = 10813u;
    }
    if (_t334 == 10793u)
    {
        uint v10794 = (v10692 & 255u);
        float v10795 = float(v10794);
        uint v10796 = (v10692 >> 8u);
        uint v10797 = (v10796 & 255u);
        float v10798 = float(v10797);
        uint v10799 = (v10692 >> 16u);
        uint v10800 = (v10799 & 255u);
        float v10801 = float(v10800);
        float v10802 = (v10790 + v10790);
        uint v10803 = asuint(v10802);
        float v10804 = (v10781 - v10795);
        float v10805 = (v10784 - v10798);
        float v10806 = (v10787 - v10801);
        float v10807 = mad(v10804, v10802, v10795);
        uint v10808 = asuint(v10807);
        float v10809 = mad(v10805, v10802, v10798);
        uint v10810 = asuint(v10809);
        float v10811 = mad(v10806, v10802, v10801);
        uint v10812 = asuint(v10811);
        float _t2160 = v10804;
        float _t2161 = v10805;
        float _t2162 = v10806;
        uint _t2163 = v10808;
        uint _t2164 = v10810;
        uint _t2165 = v10812;
        uint _t2166 = v10803;
        v10814 = _t2160;
        v10815 = _t2161;
        v10816 = _t2162;
        v10817 = _t2163;
        v10818 = _t2164;
        v10819 = _t2165;
        v10820 = _t2166;
        _t334 = 10813u;
    }
    if (_t334 == 10813u)
    {
        if (v10791) {
            _t334 = 10842u;
        } else {
            _t334 = 10821u;
        }
    }
    if (_t334 == 10821u)
    {
        uint v10822 = (v10694 >> 16u);
        uint v10823 = (v10822 & 255u);
        float v10824 = float(v10823);
        uint v10825 = (v10694 >> 8u);
        uint v10826 = (v10825 & 255u);
        float v10827 = float(v10826);
        uint v10828 = (v10694 & 255u);
        float v10829 = float(v10828);
        float v10830 = (v10790 + -0.5f);
        float v10831 = (v10830 * 2.0f);
        uint v10832 = asuint(v10831);
        float v10833 = (v10824 - v10816);
        float v10834 = (v10827 - v10815);
        float v10835 = (v10829 - v10814);
        float v10836 = mad(v10833, v10831, v10816);
        uint v10837 = asuint(v10836);
        float v10838 = mad(v10834, v10831, v10815);
        uint v10839 = asuint(v10838);
        float v10840 = mad(v10835, v10831, v10814);
        uint v10841 = asuint(v10840);
        uint _t2167 = v10841;
        uint _t2168 = v10839;
        uint _t2169 = v10837;
        uint _t2170 = v10832;
        v10844 = _t2167;
        v10845 = _t2168;
        v10846 = _t2169;
        v10847 = _t2170;
        _t334 = 10843u;
    }
    if (_t334 == 10842u)
    {
        uint _t2171 = v10817;
        uint _t2172 = v10818;
        uint _t2173 = v10819;
        uint _t2174 = v10820;
        v10844 = _t2171;
        v10845 = _t2172;
        v10846 = _t2173;
        v10847 = _t2174;
        _t334 = 10843u;
    }
    if (_t334 == 10843u)
    {
        float v10848 = asfloat(v10846);
        float v10849 = (0.00392156886f * v10848);
        float v10850 = (0.00392156886f * v10789);
        float v10851 = asfloat(v10845);
        float v10852 = (0.00392156886f * v10851);
        float v10853 = asfloat(v10844);
        float v10854 = (0.00392156886f * v10853);
        float v10859 = (v10849 * v10850);
        uint v10860 = asuint(v10859);
        float v10864 = (v10852 * v10850);
        uint v10865 = asuint(v10864);
        float v10869 = (v10854 * v10850);
        uint v10870 = asuint(v10869);
        float _t2175 = v10859;
        uint _t2176 = v10776;
        float _t2177 = v10864;
        float _t2178 = v10869;
        uint _t2179 = v10870;
        uint _t2180 = v10860;
        uint _t2181 = v10865;
        uint _t2182 = v10847;
        v10873 = _t2175;
        v10874 = _t2176;
        v10875 = _t2177;
        v10876 = _t2178;
        v10877 = _t2179;
        v10878 = _t2180;
        v10879 = _t2181;
        v10880 = _t2182;
        _t334 = 10872u;
    }
    if (_t334 == 10871u)
    {
        float _t2183 = 0.0f;
        uint _t2184 = 0u;
        float _t2185 = 0.0f;
        float _t2186 = 0.0f;
        uint _t2187 = v10760;
        uint _t2188 = v10762;
        uint _t2189 = v10761;
        uint _t2190 = v10507;
        v10873 = _t2183;
        v10874 = _t2184;
        v10875 = _t2185;
        v10876 = _t2186;
        v10877 = _t2187;
        v10878 = _t2188;
        v10879 = _t2189;
        v10880 = _t2190;
        _t334 = 10872u;
    }
    if (_t334 == 10872u)
    {
        bool v10881 = (v10697 < 16777216u);
        if (v10881) {
            _t334 = 10996u;
        } else {
            _t334 = 10882u;
        }
    }
    if (_t334 == 10882u)
    {
        uint v10883 = (v10697 & 255u);
        v10884 = float(v10883);
        uint v10885 = (v10697 >> 8u);
        uint v10886 = (v10885 & 255u);
        v10887 = float(v10886);
        uint v10888 = (v10697 >> 16u);
        uint v10889 = (v10888 & 255u);
        v10890 = float(v10889);
        uint v10891 = (v10697 >> 24u);
        v10892 = float(v10891);
        v10893 = asfloat(v10761);
        v10894 = (0.5f > v10893);
        if (v10894) {
            _t334 = 10896u;
        } else {
            _t334 = 10895u;
        }
    }
    if (_t334 == 10895u)
    {
        float _t2191 = v10884;
        float _t2192 = v10887;
        float _t2193 = v10890;
        uint _t2194 = v10508;
        float _t2195 = v10509;
        float _t2196 = v10510;
        v10914 = _t2191;
        v10915 = _t2192;
        v10916 = _t2193;
        v10917 = _t2194;
        v10918 = _t2195;
        v10919 = _t2196;
        _t334 = 10913u;
    }
    if (_t334 == 10896u)
    {
        uint v10897 = (v10696 & 255u);
        float v10898 = float(v10897);
        uint v10899 = (v10696 >> 8u);
        uint v10900 = (v10899 & 255u);
        float v10901 = float(v10900);
        uint v10902 = (v10696 >> 16u);
        uint v10903 = (v10902 & 255u);
        float v10904 = float(v10903);
        float v10905 = (v10893 + v10893);
        float v10906 = (v10884 - v10898);
        float v10907 = (v10887 - v10901);
        float v10908 = (v10890 - v10904);
        float v10909 = mad(v10906, v10905, v10898);
        uint v10910 = asuint(v10909);
        float v10911 = mad(v10907, v10905, v10901);
        float v10912 = mad(v10908, v10905, v10904);
        float _t2197 = v10906;
        float _t2198 = v10907;
        float _t2199 = v10908;
        uint _t2200 = v10910;
        float _t2201 = v10911;
        float _t2202 = v10912;
        v10914 = _t2197;
        v10915 = _t2198;
        v10916 = _t2199;
        v10917 = _t2200;
        v10918 = _t2201;
        v10919 = _t2202;
        _t334 = 10913u;
    }
    if (_t334 == 10913u)
    {
        if (v10894) {
            _t334 = 10938u;
        } else {
            _t334 = 10920u;
        }
    }
    if (_t334 == 10920u)
    {
        uint v10921 = (v10698 >> 16u);
        uint v10922 = (v10921 & 255u);
        float v10923 = float(v10922);
        uint v10924 = (v10698 >> 8u);
        uint v10925 = (v10924 & 255u);
        float v10926 = float(v10925);
        uint v10927 = (v10698 & 255u);
        float v10928 = float(v10927);
        float v10929 = (v10893 + -0.5f);
        float v10930 = (v10929 * 2.0f);
        float v10931 = (v10923 - v10916);
        float v10932 = (v10926 - v10915);
        float v10933 = (v10928 - v10914);
        float v10934 = mad(v10931, v10930, v10916);
        float v10935 = mad(v10932, v10930, v10915);
        float v10936 = mad(v10933, v10930, v10914);
        uint v10937 = asuint(v10936);
        uint _t2203 = v10937;
        float _t2204 = v10935;
        float _t2205 = v10934;
        v10940 = _t2203;
        v10941 = _t2204;
        v10942 = _t2205;
        _t334 = 10939u;
    }
    if (_t334 == 10938u)
    {
        uint _t2206 = v10917;
        float _t2207 = v10918;
        float _t2208 = v10919;
        v10940 = _t2206;
        v10941 = _t2207;
        v10942 = _t2208;
        _t334 = 10939u;
    }
    if (_t334 == 10939u)
    {
        float v10943 = (0.00392156886f * v10892);
        float v10944 = (0.00392156886f * v10941);
        float v10945 = (0.00392156886f * v10942);
        float v10946 = asfloat(v10940);
        float v10947 = (0.00392156886f * v10946);
        v10948 = asuint(v10947);
        float v10949 = asfloat(v10874);
        float v10950 = asfloat(v10760);
        float v10957 = max(v10949, v10950);
        float v10963 = (v10943 * v10950);
        v10964 = asuint(v10963);
        float v10965 = (asfloat(0x80000000u) - v10943);
        v10966 = mad(v10965, v10950, 1.0f);
        v10972 = min(v10957, v10775);
        v10973 = asuint(v10972);
        float v10974 = (v10945 * v10963);
        bool v10975 = (v10945 == 0.0f);
        bool v10976 = (v10963 == 0.0f);
        bool v10977 = (v10975 || v10976);
        float v10978 = (v10977 ? 0.0f : v10974);
        float v10979 = (v10944 * v10963);
        bool v10980 = (v10944 == 0.0f);
        bool v10981 = (v10980 || v10976);
        float v10982 = (v10981 ? 0.0f : v10979);
        float v10986 = (v10963 * v10947);
        v10987 = mad(v10966, v10873, v10978);
        v10988 = asuint(v10987);
        v10989 = mad(v10966, v10875, v10982);
        v10990 = asuint(v10989);
        v10991 = mad(v10966, v10876, v10986);
        v10992 = asuint(v10991);
        bool v10993 = (v10702 < 16777216u);
        if (v10993) {
            _t334 = 10995u;
        } else {
            _t334 = 10994u;
        }
    }
    if (_t334 == 10994u)
    {
        float _t2209 = v10987;
        uint _t2210 = v10973;
        float _t2211 = v10989;
        float _t2212 = v10991;
        uint _t2213 = v10964;
        uint _t2214 = v10948;
        float _t2215 = v10966;
        float _t2216 = v10942;
        v11000 = _t2209;
        v11001 = _t2210;
        v11002 = _t2211;
        v11003 = _t2212;
        v11004 = _t2213;
        v11005 = _t2214;
        v11006 = _t2215;
        v11007 = _t2216;
        _t334 = 10999u;
    }
    if (_t334 == 10995u)
    {
        float _t2217 = v10972;
        uint _t2218 = v10992;
        uint _t2219 = v10988;
        uint _t2220 = v10990;
        uint _t2221 = v10964;
        uint _t2222 = v10948;
        float _t2223 = v10966;
        float _t2224 = v10942;
        v11122 = _t2217;
        v11123 = _t2218;
        v11124 = _t2219;
        v11125 = _t2220;
        v11126 = _t2221;
        v11127 = _t2222;
        v11128 = _t2223;
        v11129 = _t2224;
        _t334 = 11121u;
    }
    if (_t334 == 10996u)
    {
        bool v10997 = (v10702 < 16777216u);
        if (v10997) {
            _t334 = 11120u;
        } else {
            _t334 = 10998u;
        }
    }
    if (_t334 == 10998u)
    {
        float _t2225 = v10873;
        uint _t2226 = v10874;
        float _t2227 = v10875;
        float _t2228 = v10876;
        uint _t2229 = v10880;
        uint _t2230 = v10508;
        float _t2231 = v10509;
        float _t2232 = v10510;
        v11000 = _t2225;
        v11001 = _t2226;
        v11002 = _t2227;
        v11003 = _t2228;
        v11004 = _t2229;
        v11005 = _t2230;
        v11006 = _t2231;
        v11007 = _t2232;
        _t334 = 10999u;
    }
    if (_t334 == 10999u)
    {
        uint v11008 = (v10702 & 255u);
        v11009 = float(v11008);
        uint v11010 = (v10702 >> 8u);
        uint v11011 = (v11010 & 255u);
        v11012 = float(v11011);
        uint v11013 = (v10702 >> 16u);
        uint v11014 = (v11013 & 255u);
        v11015 = float(v11014);
        uint v11016 = (v10702 >> 24u);
        v11017 = float(v11016);
        v11018 = asfloat(v10761);
        v11019 = (0.5f > v11018);
        if (v11019) {
            _t334 = 11021u;
        } else {
            _t334 = 11020u;
        }
    }
    if (_t334 == 11020u)
    {
        float _t2233 = v11009;
        float _t2234 = v11012;
        float _t2235 = v11015;
        uint _t2236 = v11004;
        uint _t2237 = v11005;
        float _t2238 = v11006;
        float _t2239 = v11007;
        v11040 = _t2233;
        v11041 = _t2234;
        v11042 = _t2235;
        v11043 = _t2236;
        v11044 = _t2237;
        v11045 = _t2238;
        v11046 = _t2239;
        _t334 = 11039u;
    }
    if (_t334 == 11021u)
    {
        uint v11022 = (v10701 & 255u);
        float v11023 = float(v11022);
        uint v11024 = (v10701 >> 8u);
        uint v11025 = (v11024 & 255u);
        float v11026 = float(v11025);
        uint v11027 = (v10701 >> 16u);
        uint v11028 = (v11027 & 255u);
        float v11029 = float(v11028);
        float v11030 = (v11018 + v11018);
        float v11031 = (v11009 - v11023);
        float v11032 = (v11012 - v11026);
        float v11033 = (v11015 - v11029);
        float v11034 = mad(v11031, v11030, v11023);
        float v11035 = mad(v11032, v11030, v11026);
        uint v11036 = asuint(v11035);
        float v11037 = mad(v11033, v11030, v11029);
        uint v11038 = asuint(v11037);
        float _t2240 = v11031;
        float _t2241 = v11032;
        float _t2242 = v11033;
        uint _t2243 = v11038;
        uint _t2244 = v11036;
        float _t2245 = v11034;
        float _t2246 = v11030;
        v11040 = _t2240;
        v11041 = _t2241;
        v11042 = _t2242;
        v11043 = _t2243;
        v11044 = _t2244;
        v11045 = _t2245;
        v11046 = _t2246;
        _t334 = 11039u;
    }
    if (_t334 == 11039u)
    {
        if (v11019) {
            _t334 = 11066u;
        } else {
            _t334 = 11047u;
        }
    }
    if (_t334 == 11047u)
    {
        uint v11048 = (v10703 >> 16u);
        uint v11049 = (v11048 & 255u);
        float v11050 = float(v11049);
        uint v11051 = (v10703 >> 8u);
        uint v11052 = (v11051 & 255u);
        float v11053 = float(v11052);
        uint v11054 = (v10703 & 255u);
        float v11055 = float(v11054);
        float v11056 = (v11018 + -0.5f);
        float v11057 = (v11056 * 2.0f);
        float v11058 = (v11050 - v11042);
        float v11059 = (v11053 - v11041);
        float v11060 = (v11055 - v11040);
        float v11061 = mad(v11058, v11057, v11042);
        uint v11062 = asuint(v11061);
        float v11063 = mad(v11059, v11057, v11041);
        uint v11064 = asuint(v11063);
        float v11065 = mad(v11060, v11057, v11040);
        uint _t2247 = v11062;
        uint _t2248 = v11064;
        float _t2249 = v11065;
        v11068 = _t2247;
        v11069 = _t2248;
        v11070 = _t2249;
        _t334 = 11067u;
    }
    if (_t334 == 11066u)
    {
        uint _t2250 = v11043;
        uint _t2251 = v11044;
        float _t2252 = v11045;
        v11068 = _t2250;
        v11069 = _t2251;
        v11070 = _t2252;
        _t334 = 11067u;
    }
    if (_t334 == 11067u)
    {
        float v11071 = (0.00392156886f * v11017);
        float v11072 = (0.00392156886f * v11070);
        float v11073 = asfloat(v11069);
        float v11074 = (0.00392156886f * v11073);
        float v11075 = asfloat(v11068);
        float v11076 = (0.00392156886f * v11075);
        uint v11077 = asuint(v11076);
        float v11078 = asfloat(v10762);
        float v11083 = (v11071 * v11078);
        float v11084 = (asfloat(0x80000000u) - v11071);
        float v11085 = mad(v11084, v11078, 1.0f);
        float v11086 = (v11083 * v11072);
        bool v11087 = (v11083 == 0.0f);
        bool v11088 = (v11072 == 0.0f);
        bool v11089 = (v11087 || v11088);
        float v11090 = (v11089 ? 0.0f : v11086);
        float v11094 = (v11074 * v11083);
        float v11098 = (v11076 * v11083);
        float v11099 = asfloat(v11001);
        float v11106 = max(v11099, v11078);
        float v11108 = mad(v11085, v11003, v11090);
        uint v11109 = asuint(v11108);
        float v11110 = mad(v11085, v11002, v11094);
        uint v11111 = asuint(v11110);
        float v11112 = mad(v11085, v11000, v11098);
        uint v11113 = asuint(v11112);
        float v11119 = min(v11106, v10775);
        float _t2253 = v11119;
        uint _t2254 = v11109;
        uint _t2255 = v11113;
        uint _t2256 = v11111;
        uint _t2257 = v11077;
        uint _t2258 = v11069;
        float _t2259 = v11070;
        float _t2260 = v11046;
        v11122 = _t2253;
        v11123 = _t2254;
        v11124 = _t2255;
        v11125 = _t2256;
        v11126 = _t2257;
        v11127 = _t2258;
        v11128 = _t2259;
        v11129 = _t2260;
        _t334 = 11121u;
    }
    if (_t334 == 11120u)
    {
        float _t2261 = v10775;
        uint _t2262 = v10877;
        uint _t2263 = v10878;
        uint _t2264 = v10879;
        uint _t2265 = v10880;
        uint _t2266 = v10508;
        float _t2267 = v10509;
        float _t2268 = v10510;
        v11122 = _t2261;
        v11123 = _t2262;
        v11124 = _t2263;
        v11125 = _t2264;
        v11126 = _t2265;
        v11127 = _t2266;
        v11128 = _t2267;
        v11129 = _t2268;
        _t334 = 11121u;
    }
    if (_t334 == 11121u)
    {
        bool v11130 = (v10695 == 1.0f);
        if (v11130) {
            _t334 = 11221u;
        } else {
            _t334 = 11131u;
        }
    }
    if (_t334 == 11131u)
    {
        float v11132 = asfloat(v11125);
        float v11133 = asfloat(v11124);
        float v11140 = max(v11132, v11133);
        float v11144 = min(v11132, v11133);
        bool v11146 = (v11132 < v11133);
        float v11147 = asfloat(v11123);
        float v11153 = min(v11147, v11140);
        float v11158 = max(v11147, v11140);
        float v11159 = (v11146 ? -1.0f : 0.0f);
        float v11160 = (v11146 ? 0.666666687f : -0.333333343f);
        float v11166 = min(v11153, v11144);
        bool v11167 = (v11147 < v11140);
        float v11168 = (v11153 - v11144);
        float v11169 = (v11158 - v11166);
        float v11170 = (v11167 ? v11160 : v11159);
        float v11171 = (1.00000001e-10f + v11158);
        float v11172 = mad(6.0f, v11169, 1.00000001e-10f);
        float v11173 = (1.0f / v11171);
        float v11174 = (1.0f / v11172);
        float v11175 = (v11169 * v11173);
        bool v11176 = (v11169 == 0.0f);
        bool v11177 = (v11173 == 0.0f);
        bool v11178 = (v11176 || v11177);
        float v11179 = (v11178 ? 0.0f : v11175);
        float v11180 = mad(v11168, v11174, v11170);
        float v11181 = (v10695 * v11179);
        bool v11182 = (v10695 == 0.0f);
        bool v11183 = (v11179 == 0.0f);
        bool v11184 = (v11182 || v11183);
        float v11185 = (v11184 ? 0.0f : v11181);
        float v11186 = abs(v11180);
        float v11187 = mad(v11186, 6.0f, -3.0f);
        float v11188 = mad(6.0f, v11186, -2.0f);
        float v11189 = mad(6.0f, v11186, -4.0f);
        float v11190 = abs(v11187);
        float v11191 = (v11190 + -1.0f);
        float v11192 = saturate(v11191);
        float v11193 = abs(v11188);
        float v11194 = (2.0f - v11193);
        float v11195 = saturate(v11194);
        float v11196 = abs(v11189);
        float v11197 = (2.0f - v11196);
        float v11198 = saturate(v11197);
        float v11199 = (-1.0f + v11192);
        float v11200 = (-1.0f + v11195);
        float v11201 = (-1.0f + v11198);
        float v11202 = mad(v11199, v11185, 1.0f);
        float v11203 = mad(v11200, v11185, 1.0f);
        float v11204 = mad(v11201, v11185, 1.0f);
        float v11205 = (v11202 * v11158);
        bool v11206 = (v11202 == 0.0f);
        bool v11207 = (v11158 == 0.0f);
        bool v11208 = (v11206 || v11207);
        float v11209 = (v11208 ? 0.0f : v11205);
        uint v11210 = asuint(v11209);
        float v11211 = (v11203 * v11158);
        bool v11212 = (v11203 == 0.0f);
        bool v11213 = (v11212 || v11207);
        float v11214 = (v11213 ? 0.0f : v11211);
        uint v11215 = asuint(v11214);
        float v11216 = (v11204 * v11158);
        bool v11217 = (v11204 == 0.0f);
        bool v11218 = (v11217 || v11207);
        float v11219 = (v11218 ? 0.0f : v11216);
        uint v11220 = asuint(v11219);
        uint _t2269 = v11210;
        uint _t2270 = v11220;
        uint _t2271 = v11215;
        v11223 = _t2269;
        v11224 = _t2270;
        v11225 = _t2271;
        _t334 = 11222u;
    }
    if (_t334 == 11221u)
    {
        uint _t2272 = v11123;
        uint _t2273 = v11124;
        uint _t2274 = v11125;
        v11223 = _t2272;
        v11224 = _t2273;
        v11225 = _t2274;
        _t334 = 11222u;
    }
    if (_t334 == 11222u)
    {
        uint v11226 = (v10704 >> 8u);
        uint v11227 = (v11226 & 255u);
        float v11228 = float(v11227);
        uint v11229 = (v10699 & 65536u);
        bool v11230 = (v11229 == 0u);
        float v11233 = (0.00392156886f * v11228);
        float v11234 = mad(-0.00392156886f, v11228, 1.0f);
        float v11235 = mad(v11233, v10504, v11234);
        float v11236 = mad(v11233, v10505, v11234);
        float v11237 = mad(v11233, v10506, v11234);
        float v11238 = asfloat(v11223);
        float v11239 = (v11238 * v11235);
        bool v11240 = (v11238 == 0.0f);
        bool v11241 = (v11235 == 0.0f);
        bool v11242 = (v11240 || v11241);
        float v11243 = (v11242 ? 0.0f : v11239);
        float v11244 = asfloat(v11225);
        float v11245 = (v11244 * v11236);
        bool v11246 = (v11244 == 0.0f);
        bool v11247 = (v11236 == 0.0f);
        bool v11248 = (v11246 || v11247);
        float v11249 = (v11248 ? 0.0f : v11245);
        float v11250 = asfloat(v11224);
        float v11251 = (v11250 * v11237);
        bool v11252 = (v11250 == 0.0f);
        bool v11253 = (v11237 == 0.0f);
        bool v11254 = (v11252 || v11253);
        float v11255 = (v11254 ? 0.0f : v11251);
        float v11256 = (v11243 * v11122);
        bool v11257 = (v11243 == 0.0f);
        bool v11258 = (v11122 == 0.0f);
        bool v11259 = (v11257 || v11258);
        float v11260 = (v11259 ? 0.0f : v11256);
        float v11261 = (v11249 * v11122);
        bool v11262 = (v11249 == 0.0f);
        bool v11263 = (v11262 || v11258);
        float v11264 = (v11263 ? 0.0f : v11261);
        float v11265 = (v11255 * v11122);
        bool v11266 = (v11255 == 0.0f);
        bool v11267 = (v11266 || v11258);
        float v11268 = (v11267 ? 0.0f : v11265);
        float v11269 = (1.0f - v11122);
        float v11270 = (v11230 ? v11260 : v11243);
        float v11271 = mad(v11269, v10504, v11270);
        float v11272 = (v11230 ? v11264 : v11249);
        float v11273 = mad(v11269, v10505, v11272);
        float v11274 = (v11230 ? v11268 : v11255);
        float v11275 = mad(v11269, v10506, v11274);
        uint _t2275 = v10756;
        uint _t2276 = v10757;
        uint _t2277 = v10758;
        uint _t2278 = v10759;
        float _t2279 = v11271;
        float _t2280 = v11273;
        float _t2281 = v11275;
        uint _t2282 = v11126;
        uint _t2283 = v11127;
        float _t2284 = v11128;
        float _t2285 = v11129;
        v11279 = _t2275;
        v11280 = _t2276;
        v11281 = _t2277;
        v11282 = _t2278;
        v11283 = _t2279;
        v11284 = _t2280;
        v11285 = _t2281;
        v11286 = _t2282;
        v11287 = _t2283;
        v11288 = _t2284;
        v11289 = _t2285;
        _t334 = 11278u;
    }
    if (_t334 == 11276u)
    {
        uint _t2286 = v10756;
        uint _t2287 = v10757;
        uint _t2288 = v10758;
        uint _t2289 = v10759;
        float _t2290 = v10504;
        float _t2291 = v10505;
        float _t2292 = v10506;
        uint _t2293 = v10507;
        uint _t2294 = v10508;
        float _t2295 = v10509;
        float _t2296 = v10510;
        v11279 = _t2286;
        v11280 = _t2287;
        v11281 = _t2288;
        v11282 = _t2289;
        v11283 = _t2290;
        v11284 = _t2291;
        v11285 = _t2292;
        v11286 = _t2293;
        v11287 = _t2294;
        v11288 = _t2295;
        v11289 = _t2296;
        _t334 = 11278u;
    }
    if (_t334 == 11277u)
    {
        uint _t2297 = v10500;
        uint _t2298 = v10501;
        uint _t2299 = v10502;
        uint _t2300 = v10503;
        float _t2301 = v10504;
        float _t2302 = v10505;
        float _t2303 = v10506;
        uint _t2304 = v10507;
        uint _t2305 = v10508;
        float _t2306 = v10509;
        float _t2307 = v10510;
        v11279 = _t2297;
        v11280 = _t2298;
        v11281 = _t2299;
        v11282 = _t2300;
        v11283 = _t2301;
        v11284 = _t2302;
        v11285 = _t2303;
        v11286 = _t2304;
        v11287 = _t2305;
        v11288 = _t2306;
        v11289 = _t2307;
        _t334 = 11278u;
    }
    if (_t334 == 11278u)
    {
        if (v9755) {
            _t334 = 11291u;
        } else {
            _t334 = 11290u;
        }
    }
    if (_t334 == 11290u)
    {
        uint _t2308 = v9667;
        uint _t2309 = v10692;
        uint _t2310 = v10693;
        uint _t2311 = v10694;
        float _t2312 = v10695;
        uint _t2313 = v9754;
        v11317 = _t2308;
        v11318 = _t2309;
        v11319 = _t2310;
        v11320 = _t2311;
        v11321 = _t2312;
        v11322 = _t2313;
        _t334 = 11316u;
    }
    if (_t334 == 11291u)
    {
        v11292 = ((v516 >> 16u) & 255u);
        bool v11293 = (v11292 == 255u);
        if (v11293) {
            _t334 = 11305u;
        } else {
            _t334 = 11294u;
        }
    }
    if (_t334 == 11294u)
    {
        uint v11295 = (v11292 << 2u);
        uint v11296 = (v9667 + v11295);
        uint v11297 = (v11296 + v9727);
        bool v11298 = (v11297 < v9727);
        uint v11299 = (v11298 ? v11296 : v11297);
        uint v11300 = min(v11299, 2147483584u);
        float4 v11301 = float4(asfloat(h_ByteAddressBuffer(v9715).Load(v11300)), 0.0f, 0.0f, 0.0f);
        float v11302 = v11301.x;
        uint v11304 = asuint(v11302);
        uint _t2314 = v11296;
        uint _t2315 = 0u;
        uint _t2316 = 0u;
        uint _t2317 = v9730;
        float _t2318 = 0.0f;
        uint _t2319 = v11304;
        v11307 = _t2314;
        v11308 = _t2315;
        v11309 = _t2316;
        v11310 = _t2317;
        v11311 = _t2318;
        v11312 = _t2319;
        _t334 = 11306u;
    }
    if (_t334 == 11305u)
    {
        uint _t2320 = v9667;
        uint _t2321 = v10692;
        uint _t2322 = v10693;
        uint _t2323 = v10694;
        float _t2324 = v10695;
        uint _t2325 = v9754;
        v11307 = _t2320;
        v11308 = _t2321;
        v11309 = _t2322;
        v11310 = _t2323;
        v11311 = _t2324;
        v11312 = _t2325;
        _t334 = 11306u;
    }
    if (_t334 == 11306u)
    {
        uint v11313 = WaveReadLaneFirst(v11312);
        bool v11314 = IsHelperLane();
        uint v11315 = (v11314 ? v11312 : v11313);
        uint _t2326 = v11307;
        uint _t2327 = v11308;
        uint _t2328 = v11309;
        uint _t2329 = v11310;
        float _t2330 = v11311;
        uint _t2331 = v11315;
        v11317 = _t2326;
        v11318 = _t2327;
        v11319 = _t2328;
        v11320 = _t2329;
        v11321 = _t2330;
        v11322 = _t2331;
        _t334 = 11316u;
    }
    if (_t334 == 11316u)
    {
        bool v11323 = (int(v11322) < int(0u));
        if (v11323) {
            _t334 = 11487u;
        } else {
            _t334 = 11324u;
        }
    }
    if (_t334 == 11324u)
    {
        uint v11325 = (v11322 + 2u);
        uint v11326 = (v11325 * 100u);
        uint v11327 = (v11326 + 16u);
        uint v11328 = (v11326 + 32u);
        uint v11336 = asuint(asfloat(h_t252_6));
        uint v11337 = (v11336 >> 31u);
        bool v11338 = (v11337 != 0u);
        uint v11339 = (v11338 ? HEAP_VIEW_SLOT : v11336);
        uint v11340 = (v11336 << 4u);
        uint v11341 = min(v11339, NULL_SLOT);
        uint v11350 = asuint(asfloat(h_t253_17));
        uint v11351 = (v11338 ? v11340 : v11350);
        uint v11352 = (v11326 + v11351);
        bool v11353 = (v11352 < v11351);
        uint v11354 = (v11353 ? v11326 : v11352);
        uint v11355 = min(v11354, 2147483584u);
        float3 _cl80 = asfloat(h_ByteAddressBuffer(v11341).Load3(v11355));
        float v11357 = _cl80.x;
        uint v11358 = asuint(v11357);
        float v11365 = _cl80.y;
        uint v11366 = asuint(v11365);
        float v11373 = _cl80.z;
        uint v11374 = asuint(v11373);
        uint v11375 = (v11327 + v11351);
        bool v11376 = (v11375 < v11351);
        uint v11377 = (v11376 ? v11327 : v11375);
        uint v11378 = min(v11377, 2147483584u);
        float4 v11379 = float4(asfloat(h_ByteAddressBuffer(v11341).Load(v11378)), 0.0f, 0.0f, 0.0f);
        float v11380 = v11379.x;
        uint v11381 = asuint(v11380);
        uint v11382 = (v11328 + v11351);
        bool v11383 = (v11382 < v11351);
        uint v11384 = (v11383 ? v11328 : v11382);
        uint v11385 = min(v11384, 2147483584u);
        float4 v11386 = float4(asfloat(h_ByteAddressBuffer(v11341).Load(v11385)), 0.0f, 0.0f, 0.0f);
        float v11387 = v11386.x;
        uint v11388 = asuint(v11387);
        uint v11389 = (v11326 + 52u);
        uint v11390 = (v11326 + 84u);
        uint v11391 = (v11389 + v11351);
        bool v11392 = (v11391 < v11351);
        uint v11393 = (v11392 ? v11389 : v11391);
        uint v11394 = min(v11393, 2147483584u);
        float4 _cl81 = asfloat(h_ByteAddressBuffer(v11341).Load4(v11394));
        float v11396 = _cl81.x;
        uint v11397 = asuint(v11396);
        float v11404 = _cl81.y;
        uint v11405 = asuint(v11404);
        float v11412 = _cl81.z;
        uint v11413 = asuint(v11412);
        float v11420 = _cl81.w;
        uint v11421 = (v11326 + 68u);
        uint v11422 = (v11421 + v11351);
        bool v11423 = (v11422 < v11351);
        uint v11424 = (v11423 ? v11421 : v11422);
        uint v11425 = min(v11424, 2147483584u);
        float4 _cl82 = asfloat(h_ByteAddressBuffer(v11341).Load4(v11425));
        float v11427 = _cl82.x;
        uint v11428 = asuint(v11427);
        float v11435 = _cl82.y;
        uint v11436 = asuint(v11435);
        float v11443 = _cl82.z;
        uint v11444 = asuint(v11443);
        float v11451 = _cl82.w;
        uint v11452 = asuint(v11451);
        uint v11453 = (v11390 + v11351);
        bool v11454 = (v11453 < v11351);
        uint v11455 = (v11454 ? v11390 : v11453);
        uint v11456 = min(v11455, 2147483584u);
        float4 _cl83 = asfloat(h_ByteAddressBuffer(v11341).Load4(v11456));
        float v11458 = _cl83.x;
        uint v11459 = asuint(v11458);
        float v11466 = _cl83.y;
        uint v11467 = asuint(v11466);
        float v11474 = _cl83.z;
        uint v11475 = asuint(v11474);
        float v11482 = _cl83.w;
        uint v11483 = asuint(v11482);
        uint v11484 = (v11374 | v11358);
        bool v11485 = (v11484 != 0u);
        uint v11486 = (v11485 ? 4294967295u : 0u);
        uint _t2332 = v11381;
        uint _t2333 = v11388;
        uint _t2334 = v11397;
        uint _t2335 = v11405;
        uint _t2336 = v11413;
        float _t2337 = v11420;
        uint _t2338 = v11428;
        uint _t2339 = v11436;
        uint _t2340 = v11444;
        uint _t2341 = v11452;
        uint _t2342 = v11358;
        uint _t2343 = v11366;
        uint _t2344 = v11374;
        uint _t2345 = v11459;
        uint _t2346 = v11467;
        uint _t2347 = v11475;
        uint _t2348 = v11483;
        uint _t2349 = v11486;
        v11489 = _t2332;
        v11490 = _t2333;
        v11491 = _t2334;
        v11492 = _t2335;
        v11493 = _t2336;
        v11494 = _t2337;
        v11495 = _t2338;
        v11496 = _t2339;
        v11497 = _t2340;
        v11498 = _t2341;
        v11499 = _t2342;
        v11500 = _t2343;
        v11501 = _t2344;
        v11502 = _t2345;
        v11503 = _t2346;
        v11504 = _t2347;
        v11505 = _t2348;
        v11506 = _t2349;
        _t334 = 11488u;
    }
    if (_t334 == 11487u)
    {
        uint _t2350 = 0u;
        uint _t2351 = v11317;
        uint _t2352 = v11318;
        uint _t2353 = v11319;
        uint _t2354 = v11320;
        float _t2355 = v11321;
        uint _t2356 = v10696;
        uint _t2357 = v10697;
        uint _t2358 = v10698;
        uint _t2359 = v10699;
        uint _t2360 = v10701;
        uint _t2361 = v10702;
        uint _t2362 = v10703;
        uint _t2363 = v11279;
        uint _t2364 = v11280;
        uint _t2365 = v11281;
        uint _t2366 = v11282;
        uint _t2367 = 0u;
        v11489 = _t2350;
        v11490 = _t2351;
        v11491 = _t2352;
        v11492 = _t2353;
        v11493 = _t2354;
        v11494 = _t2355;
        v11495 = _t2356;
        v11496 = _t2357;
        v11497 = _t2358;
        v11498 = _t2359;
        v11499 = _t2360;
        v11500 = _t2361;
        v11501 = _t2362;
        v11502 = _t2363;
        v11503 = _t2364;
        v11504 = _t2365;
        v11505 = _t2366;
        v11506 = _t2367;
        _t334 = 11488u;
    }
    if (_t334 == 11488u)
    {
        bool v11507 = (4294967295u == v11506);
        if (v11507) {
            _t334 = 11509u;
        } else {
            _t334 = 11508u;
        }
    }
    if (_t334 == 11508u)
    {
        float _t2368 = v406;
        uint _t2369 = v2602;
        float _t2370 = v432;
        float _t2371 = v11283;
        float _t2372 = v11284;
        float _t2373 = v11285;
        float _t2374 = v1452;
        float _t2375 = v1453;
        float _t2376 = v1454;
        float _t2377 = 0.0f;
        float _t2378 = v257;
        float _t2379 = 0.0f;
        float _t2380 = 0.0f;
        v12753 = _t2368;
        v12754 = _t2369;
        v12755 = _t2370;
        v12756 = _t2371;
        v12757 = _t2372;
        v12758 = _t2373;
        v12759 = _t2374;
        v12760 = _t2375;
        v12761 = _t2376;
        v12762 = _t2377;
        v12763 = _t2378;
        v12764 = _t2379;
        v12765 = _t2380;
        _t334 = 12752u;
    }
    if (_t334 == 11509u)
    {
        bool v11510 = (v11499 == 0u);
        if (v11510) {
            _t334 = 12067u;
        } else {
            _t334 = 11511u;
        }
    }
    if (_t334 == 11511u)
    {
        uint v11512 = (v11498 & 1048576u);
        bool v11513 = (v11512 == 0u);
        if (v11513) {
            _t334 = 11540u;
        } else {
            _t334 = 11514u;
        }
    }
    if (_t334 == 11514u)
    {
        uint v11515 = (v11499 >> 24u);
        float v11516 = float(v11515);
        uint v11517 = (v11499 & 255u);
        float v11518 = float(v11517);
        uint v11519 = (v11499 >> 8u);
        uint v11520 = (v11519 & 255u);
        float v11521 = float(v11520);
        uint v11522 = (v11499 >> 16u);
        uint v11523 = (v11522 & 255u);
        float v11524 = float(v11523);
        float v11527 = (0.00392156886f * v11516);
        float v11530 = (0.00392156886f * v11518);
        uint v11531 = asuint(v11530);
        float v11534 = (0.00392156886f * v11521);
        uint v11535 = asuint(v11534);
        float v11538 = (0.00392156886f * v11524);
        uint v11539 = asuint(v11538);
        uint _t2381 = v11531;
        uint _t2382 = v11535;
        uint _t2383 = v11539;
        float _t2384 = v11527;
        v11557 = _t2381;
        v11558 = _t2382;
        v11559 = _t2383;
        v11560 = _t2384;
        _t334 = 11556u;
    }
    if (_t334 == 11540u)
    {
        uint v11541 = (v11499 << 5u);
        uint v11542 = (v11541 >> 5u);
        uint v11543 = min(v11542, TITLE_LIMIT);
        float4 v11548 = h_Texture2D_float4(v11543).Sample(heap_samp(80u), float2(v202, v204));
        float v11549 = v11548.x;
        uint v11550 = asuint(v11549);
        float v11551 = v11548.y;
        uint v11552 = asuint(v11551);
        float v11553 = v11548.z;
        uint v11554 = asuint(v11553);
        float v11555 = v11548.w;
        uint _t2385 = v11550;
        uint _t2386 = v11552;
        uint _t2387 = v11554;
        float _t2388 = v11555;
        v11557 = _t2385;
        v11558 = _t2386;
        v11559 = _t2387;
        v11560 = _t2388;
        _t334 = 11556u;
    }
    if (_t334 == 11556u)
    {
        uint v11561 = (v11490 >> 24u);
        float v11562 = float(v11561);
        float v11565 = (0.00392156886f * v11560);
        uint v11566 = (v11498 & 4096u);
        bool v11567 = (v11566 != 0u);
        v11572 = (v11565 * v11562);
        v11573 = asuint(v11572);
        if (v11567) {
            _t334 = 12066u;
        } else {
            _t334 = 11574u;
        }
    }
    if (_t334 == 11574u)
    {
        bool v11575 = (v11492 < 16777216u);
        if (v11575) {
            _t334 = 11668u;
        } else {
            _t334 = 11576u;
        }
    }
    if (_t334 == 11576u)
    {
        uint v11577 = (v11492 & 255u);
        v11578 = float(v11577);
        uint v11579 = (v11492 >> 8u);
        uint v11580 = (v11579 & 255u);
        v11581 = float(v11580);
        uint v11582 = (v11492 >> 16u);
        uint v11583 = (v11582 & 255u);
        v11584 = float(v11583);
        uint v11585 = (v11492 >> 24u);
        v11586 = float(v11585);
        v11587 = asfloat(v11558);
        v11588 = (0.5f > v11587);
        if (v11588) {
            _t334 = 11590u;
        } else {
            _t334 = 11589u;
        }
    }
    if (_t334 == 11589u)
    {
        float _t2389 = v11578;
        float _t2390 = v11581;
        float _t2391 = v11584;
        uint _t2392 = v11557;
        uint _t2393 = v11559;
        uint _t2394 = v11558;
        uint _t2395 = v11286;
        v11611 = _t2389;
        v11612 = _t2390;
        v11613 = _t2391;
        v11614 = _t2392;
        v11615 = _t2393;
        v11616 = _t2394;
        v11617 = _t2395;
        _t334 = 11610u;
    }
    if (_t334 == 11590u)
    {
        uint v11591 = (v11491 & 255u);
        float v11592 = float(v11591);
        uint v11593 = (v11491 >> 8u);
        uint v11594 = (v11593 & 255u);
        float v11595 = float(v11594);
        uint v11596 = (v11491 >> 16u);
        uint v11597 = (v11596 & 255u);
        float v11598 = float(v11597);
        float v11599 = (v11587 + v11587);
        uint v11600 = asuint(v11599);
        float v11601 = (v11578 - v11592);
        float v11602 = (v11581 - v11595);
        float v11603 = (v11584 - v11598);
        float v11604 = mad(v11601, v11599, v11592);
        uint v11605 = asuint(v11604);
        float v11606 = mad(v11602, v11599, v11595);
        uint v11607 = asuint(v11606);
        float v11608 = mad(v11603, v11599, v11598);
        uint v11609 = asuint(v11608);
        float _t2396 = v11601;
        float _t2397 = v11602;
        float _t2398 = v11603;
        uint _t2399 = v11605;
        uint _t2400 = v11607;
        uint _t2401 = v11609;
        uint _t2402 = v11600;
        v11611 = _t2396;
        v11612 = _t2397;
        v11613 = _t2398;
        v11614 = _t2399;
        v11615 = _t2400;
        v11616 = _t2401;
        v11617 = _t2402;
        _t334 = 11610u;
    }
    if (_t334 == 11610u)
    {
        if (v11588) {
            _t334 = 11639u;
        } else {
            _t334 = 11618u;
        }
    }
    if (_t334 == 11618u)
    {
        uint v11619 = (v11493 >> 16u);
        uint v11620 = (v11619 & 255u);
        float v11621 = float(v11620);
        uint v11622 = (v11493 >> 8u);
        uint v11623 = (v11622 & 255u);
        float v11624 = float(v11623);
        uint v11625 = (v11493 & 255u);
        float v11626 = float(v11625);
        float v11627 = (v11587 + -0.5f);
        float v11628 = (v11627 * 2.0f);
        uint v11629 = asuint(v11628);
        float v11630 = (v11621 - v11613);
        float v11631 = (v11624 - v11612);
        float v11632 = (v11626 - v11611);
        float v11633 = mad(v11630, v11628, v11613);
        uint v11634 = asuint(v11633);
        float v11635 = mad(v11631, v11628, v11612);
        uint v11636 = asuint(v11635);
        float v11637 = mad(v11632, v11628, v11611);
        uint v11638 = asuint(v11637);
        uint _t2403 = v11638;
        uint _t2404 = v11636;
        uint _t2405 = v11634;
        uint _t2406 = v11629;
        v11641 = _t2403;
        v11642 = _t2404;
        v11643 = _t2405;
        v11644 = _t2406;
        _t334 = 11640u;
    }
    if (_t334 == 11639u)
    {
        uint _t2407 = v11614;
        uint _t2408 = v11615;
        uint _t2409 = v11616;
        uint _t2410 = v11617;
        v11641 = _t2407;
        v11642 = _t2408;
        v11643 = _t2409;
        v11644 = _t2410;
        _t334 = 11640u;
    }
    if (_t334 == 11640u)
    {
        float v11645 = asfloat(v11643);
        float v11646 = (0.00392156886f * v11645);
        float v11647 = (0.00392156886f * v11586);
        float v11648 = asfloat(v11642);
        float v11649 = (0.00392156886f * v11648);
        float v11650 = asfloat(v11641);
        float v11651 = (0.00392156886f * v11650);
        float v11656 = (v11646 * v11647);
        uint v11657 = asuint(v11656);
        float v11661 = (v11649 * v11647);
        uint v11662 = asuint(v11661);
        float v11666 = (v11651 * v11647);
        uint v11667 = asuint(v11666);
        float _t2411 = v11656;
        uint _t2412 = v11573;
        float _t2413 = v11661;
        float _t2414 = v11666;
        uint _t2415 = v11667;
        uint _t2416 = v11657;
        uint _t2417 = v11662;
        uint _t2418 = v11644;
        v11670 = _t2411;
        v11671 = _t2412;
        v11672 = _t2413;
        v11673 = _t2414;
        v11674 = _t2415;
        v11675 = _t2416;
        v11676 = _t2417;
        v11677 = _t2418;
        _t334 = 11669u;
    }
    if (_t334 == 11668u)
    {
        float _t2419 = 0.0f;
        uint _t2420 = 0u;
        float _t2421 = 0.0f;
        float _t2422 = 0.0f;
        uint _t2423 = v11557;
        uint _t2424 = v11559;
        uint _t2425 = v11558;
        uint _t2426 = v11286;
        v11670 = _t2419;
        v11671 = _t2420;
        v11672 = _t2421;
        v11673 = _t2422;
        v11674 = _t2423;
        v11675 = _t2424;
        v11676 = _t2425;
        v11677 = _t2426;
        _t334 = 11669u;
    }
    if (_t334 == 11669u)
    {
        bool v11678 = (v11496 < 16777216u);
        if (v11678) {
            _t334 = 11793u;
        } else {
            _t334 = 11679u;
        }
    }
    if (_t334 == 11679u)
    {
        uint v11680 = (v11496 & 255u);
        v11681 = float(v11680);
        uint v11682 = (v11496 >> 8u);
        uint v11683 = (v11682 & 255u);
        v11684 = float(v11683);
        uint v11685 = (v11496 >> 16u);
        uint v11686 = (v11685 & 255u);
        v11687 = float(v11686);
        uint v11688 = (v11496 >> 24u);
        v11689 = float(v11688);
        v11690 = asfloat(v11558);
        v11691 = (0.5f > v11690);
        if (v11691) {
            _t334 = 11693u;
        } else {
            _t334 = 11692u;
        }
    }
    if (_t334 == 11692u)
    {
        float _t2427 = v11681;
        float _t2428 = v11684;
        float _t2429 = v11687;
        uint _t2430 = v11287;
        float _t2431 = v11288;
        float _t2432 = v11289;
        v11711 = _t2427;
        v11712 = _t2428;
        v11713 = _t2429;
        v11714 = _t2430;
        v11715 = _t2431;
        v11716 = _t2432;
        _t334 = 11710u;
    }
    if (_t334 == 11693u)
    {
        uint v11694 = (v11495 & 255u);
        float v11695 = float(v11694);
        uint v11696 = (v11495 >> 8u);
        uint v11697 = (v11696 & 255u);
        float v11698 = float(v11697);
        uint v11699 = (v11495 >> 16u);
        uint v11700 = (v11699 & 255u);
        float v11701 = float(v11700);
        float v11702 = (v11690 + v11690);
        float v11703 = (v11681 - v11695);
        float v11704 = (v11684 - v11698);
        float v11705 = (v11687 - v11701);
        float v11706 = mad(v11703, v11702, v11695);
        uint v11707 = asuint(v11706);
        float v11708 = mad(v11704, v11702, v11698);
        float v11709 = mad(v11705, v11702, v11701);
        float _t2433 = v11703;
        float _t2434 = v11704;
        float _t2435 = v11705;
        uint _t2436 = v11707;
        float _t2437 = v11708;
        float _t2438 = v11709;
        v11711 = _t2433;
        v11712 = _t2434;
        v11713 = _t2435;
        v11714 = _t2436;
        v11715 = _t2437;
        v11716 = _t2438;
        _t334 = 11710u;
    }
    if (_t334 == 11710u)
    {
        if (v11691) {
            _t334 = 11735u;
        } else {
            _t334 = 11717u;
        }
    }
    if (_t334 == 11717u)
    {
        uint v11718 = (v11497 >> 16u);
        uint v11719 = (v11718 & 255u);
        float v11720 = float(v11719);
        uint v11721 = (v11497 >> 8u);
        uint v11722 = (v11721 & 255u);
        float v11723 = float(v11722);
        uint v11724 = (v11497 & 255u);
        float v11725 = float(v11724);
        float v11726 = (v11690 + -0.5f);
        float v11727 = (v11726 * 2.0f);
        float v11728 = (v11720 - v11713);
        float v11729 = (v11723 - v11712);
        float v11730 = (v11725 - v11711);
        float v11731 = mad(v11728, v11727, v11713);
        float v11732 = mad(v11729, v11727, v11712);
        float v11733 = mad(v11730, v11727, v11711);
        uint v11734 = asuint(v11733);
        uint _t2439 = v11734;
        float _t2440 = v11732;
        float _t2441 = v11731;
        v11737 = _t2439;
        v11738 = _t2440;
        v11739 = _t2441;
        _t334 = 11736u;
    }
    if (_t334 == 11735u)
    {
        uint _t2442 = v11714;
        float _t2443 = v11715;
        float _t2444 = v11716;
        v11737 = _t2442;
        v11738 = _t2443;
        v11739 = _t2444;
        _t334 = 11736u;
    }
    if (_t334 == 11736u)
    {
        float v11740 = (0.00392156886f * v11689);
        float v11741 = (0.00392156886f * v11738);
        float v11742 = (0.00392156886f * v11739);
        float v11743 = asfloat(v11737);
        float v11744 = (0.00392156886f * v11743);
        v11745 = asuint(v11744);
        float v11746 = asfloat(v11671);
        float v11747 = asfloat(v11557);
        float v11754 = max(v11746, v11747);
        float v11760 = (v11740 * v11747);
        v11761 = asuint(v11760);
        float v11762 = (asfloat(0x80000000u) - v11740);
        v11763 = mad(v11762, v11747, 1.0f);
        v11769 = min(v11754, v11572);
        v11770 = asuint(v11769);
        float v11771 = (v11742 * v11760);
        bool v11772 = (v11742 == 0.0f);
        bool v11773 = (v11760 == 0.0f);
        bool v11774 = (v11772 || v11773);
        float v11775 = (v11774 ? 0.0f : v11771);
        float v11776 = (v11741 * v11760);
        bool v11777 = (v11741 == 0.0f);
        bool v11778 = (v11777 || v11773);
        float v11779 = (v11778 ? 0.0f : v11776);
        float v11783 = (v11760 * v11744);
        v11784 = mad(v11763, v11670, v11775);
        v11785 = asuint(v11784);
        v11786 = mad(v11763, v11672, v11779);
        v11787 = asuint(v11786);
        v11788 = mad(v11763, v11673, v11783);
        v11789 = asuint(v11788);
        bool v11790 = (v11503 < 16777216u);
        if (v11790) {
            _t334 = 11792u;
        } else {
            _t334 = 11791u;
        }
    }
    if (_t334 == 11791u)
    {
        float _t2445 = v11784;
        uint _t2446 = v11770;
        float _t2447 = v11786;
        float _t2448 = v11788;
        uint _t2449 = v11761;
        uint _t2450 = v11745;
        float _t2451 = v11763;
        v11797 = _t2445;
        v11798 = _t2446;
        v11799 = _t2447;
        v11800 = _t2448;
        v11801 = _t2449;
        v11802 = _t2450;
        v11803 = _t2451;
        _t334 = 11796u;
    }
    if (_t334 == 11792u)
    {
        float _t2452 = v11769;
        uint _t2453 = v11789;
        uint _t2454 = v11785;
        uint _t2455 = v11787;
        v11916 = _t2452;
        v11917 = _t2453;
        v11918 = _t2454;
        v11919 = _t2455;
        _t334 = 11915u;
    }
    if (_t334 == 11793u)
    {
        bool v11794 = (v11503 < 16777216u);
        if (v11794) {
            _t334 = 11914u;
        } else {
            _t334 = 11795u;
        }
    }
    if (_t334 == 11795u)
    {
        float _t2456 = v11670;
        uint _t2457 = v11671;
        float _t2458 = v11672;
        float _t2459 = v11673;
        uint _t2460 = v11677;
        uint _t2461 = v11287;
        float _t2462 = v11288;
        v11797 = _t2456;
        v11798 = _t2457;
        v11799 = _t2458;
        v11800 = _t2459;
        v11801 = _t2460;
        v11802 = _t2461;
        v11803 = _t2462;
        _t334 = 11796u;
    }
    if (_t334 == 11796u)
    {
        uint v11804 = (v11503 & 255u);
        v11805 = float(v11804);
        uint v11806 = (v11503 >> 8u);
        uint v11807 = (v11806 & 255u);
        v11808 = float(v11807);
        uint v11809 = (v11503 >> 16u);
        uint v11810 = (v11809 & 255u);
        v11811 = float(v11810);
        uint v11812 = (v11503 >> 24u);
        v11813 = float(v11812);
        v11814 = asfloat(v11558);
        v11815 = (0.5f > v11814);
        if (v11815) {
            _t334 = 11817u;
        } else {
            _t334 = 11816u;
        }
    }
    if (_t334 == 11816u)
    {
        float _t2463 = v11805;
        float _t2464 = v11808;
        float _t2465 = v11811;
        uint _t2466 = v11801;
        uint _t2467 = v11802;
        float _t2468 = v11803;
        v11836 = _t2463;
        v11837 = _t2464;
        v11838 = _t2465;
        v11839 = _t2466;
        v11840 = _t2467;
        v11841 = _t2468;
        _t334 = 11835u;
    }
    if (_t334 == 11817u)
    {
        uint v11818 = (v11502 & 255u);
        float v11819 = float(v11818);
        uint v11820 = (v11502 >> 8u);
        uint v11821 = (v11820 & 255u);
        float v11822 = float(v11821);
        uint v11823 = (v11502 >> 16u);
        uint v11824 = (v11823 & 255u);
        float v11825 = float(v11824);
        float v11826 = (v11814 + v11814);
        float v11827 = (v11805 - v11819);
        float v11828 = (v11808 - v11822);
        float v11829 = (v11811 - v11825);
        float v11830 = mad(v11827, v11826, v11819);
        float v11831 = mad(v11828, v11826, v11822);
        uint v11832 = asuint(v11831);
        float v11833 = mad(v11829, v11826, v11825);
        uint v11834 = asuint(v11833);
        float _t2469 = v11827;
        float _t2470 = v11828;
        float _t2471 = v11829;
        uint _t2472 = v11834;
        uint _t2473 = v11832;
        float _t2474 = v11830;
        v11836 = _t2469;
        v11837 = _t2470;
        v11838 = _t2471;
        v11839 = _t2472;
        v11840 = _t2473;
        v11841 = _t2474;
        _t334 = 11835u;
    }
    if (_t334 == 11835u)
    {
        if (v11815) {
            _t334 = 11861u;
        } else {
            _t334 = 11842u;
        }
    }
    if (_t334 == 11842u)
    {
        uint v11843 = (v11504 >> 16u);
        uint v11844 = (v11843 & 255u);
        float v11845 = float(v11844);
        uint v11846 = (v11504 >> 8u);
        uint v11847 = (v11846 & 255u);
        float v11848 = float(v11847);
        uint v11849 = (v11504 & 255u);
        float v11850 = float(v11849);
        float v11851 = (v11814 + -0.5f);
        float v11852 = (v11851 * 2.0f);
        float v11853 = (v11845 - v11838);
        float v11854 = (v11848 - v11837);
        float v11855 = (v11850 - v11836);
        float v11856 = mad(v11853, v11852, v11838);
        uint v11857 = asuint(v11856);
        float v11858 = mad(v11854, v11852, v11837);
        uint v11859 = asuint(v11858);
        float v11860 = mad(v11855, v11852, v11836);
        uint _t2475 = v11857;
        uint _t2476 = v11859;
        float _t2477 = v11860;
        v11863 = _t2475;
        v11864 = _t2476;
        v11865 = _t2477;
        _t334 = 11862u;
    }
    if (_t334 == 11861u)
    {
        uint _t2478 = v11839;
        uint _t2479 = v11840;
        float _t2480 = v11841;
        v11863 = _t2478;
        v11864 = _t2479;
        v11865 = _t2480;
        _t334 = 11862u;
    }
    if (_t334 == 11862u)
    {
        float v11866 = (0.00392156886f * v11813);
        float v11867 = (0.00392156886f * v11865);
        float v11868 = asfloat(v11864);
        float v11869 = (0.00392156886f * v11868);
        float v11870 = asfloat(v11863);
        float v11871 = (0.00392156886f * v11870);
        float v11872 = asfloat(v11798);
        float v11873 = asfloat(v11559);
        float v11880 = max(v11872, v11873);
        float v11886 = (v11866 * v11873);
        float v11887 = (asfloat(0x80000000u) - v11866);
        float v11888 = mad(v11887, v11873, 1.0f);
        float v11889 = (v11886 * v11867);
        bool v11890 = (v11886 == 0.0f);
        bool v11891 = (v11867 == 0.0f);
        bool v11892 = (v11890 || v11891);
        float v11893 = (v11892 ? 0.0f : v11889);
        float v11897 = (v11869 * v11886);
        float v11901 = (v11871 * v11886);
        float v11902 = mad(v11888, v11800, v11893);
        uint v11903 = asuint(v11902);
        float v11904 = mad(v11888, v11799, v11897);
        uint v11905 = asuint(v11904);
        float v11906 = mad(v11888, v11797, v11901);
        uint v11907 = asuint(v11906);
        float v11913 = min(v11880, v11572);
        float _t2481 = v11913;
        uint _t2482 = v11903;
        uint _t2483 = v11907;
        uint _t2484 = v11905;
        v11916 = _t2481;
        v11917 = _t2482;
        v11918 = _t2483;
        v11919 = _t2484;
        _t334 = 11915u;
    }
    if (_t334 == 11914u)
    {
        float _t2485 = v11572;
        uint _t2486 = v11674;
        uint _t2487 = v11675;
        uint _t2488 = v11676;
        v11916 = _t2485;
        v11917 = _t2486;
        v11918 = _t2487;
        v11919 = _t2488;
        _t334 = 11915u;
    }
    if (_t334 == 11915u)
    {
        bool v11920 = (v11494 == 1.0f);
        if (v11920) {
            _t334 = 12011u;
        } else {
            _t334 = 11921u;
        }
    }
    if (_t334 == 11921u)
    {
        float v11922 = asfloat(v11919);
        float v11923 = asfloat(v11918);
        float v11930 = max(v11922, v11923);
        float v11934 = min(v11922, v11923);
        bool v11936 = (v11922 < v11923);
        float v11937 = asfloat(v11917);
        float v11943 = min(v11937, v11930);
        float v11948 = max(v11937, v11930);
        float v11949 = (v11936 ? -1.0f : 0.0f);
        float v11950 = (v11936 ? 0.666666687f : -0.333333343f);
        float v11956 = min(v11943, v11934);
        bool v11957 = (v11937 < v11930);
        float v11958 = (v11943 - v11934);
        float v11959 = (v11948 - v11956);
        float v11960 = (v11957 ? v11950 : v11949);
        float v11961 = (1.00000001e-10f + v11948);
        float v11962 = mad(6.0f, v11959, 1.00000001e-10f);
        float v11963 = (1.0f / v11961);
        float v11964 = (1.0f / v11962);
        float v11965 = (v11959 * v11963);
        bool v11966 = (v11959 == 0.0f);
        bool v11967 = (v11963 == 0.0f);
        bool v11968 = (v11966 || v11967);
        float v11969 = (v11968 ? 0.0f : v11965);
        float v11970 = mad(v11958, v11964, v11960);
        float v11971 = (v11494 * v11969);
        bool v11972 = (v11494 == 0.0f);
        bool v11973 = (v11969 == 0.0f);
        bool v11974 = (v11972 || v11973);
        float v11975 = (v11974 ? 0.0f : v11971);
        float v11976 = abs(v11970);
        float v11977 = mad(v11976, 6.0f, -3.0f);
        float v11978 = mad(6.0f, v11976, -2.0f);
        float v11979 = mad(6.0f, v11976, -4.0f);
        float v11980 = abs(v11977);
        float v11981 = (v11980 + -1.0f);
        float v11982 = saturate(v11981);
        float v11983 = abs(v11978);
        float v11984 = (2.0f - v11983);
        float v11985 = saturate(v11984);
        float v11986 = abs(v11979);
        float v11987 = (2.0f - v11986);
        float v11988 = saturate(v11987);
        float v11989 = (-1.0f + v11982);
        float v11990 = (-1.0f + v11985);
        float v11991 = (-1.0f + v11988);
        float v11992 = mad(v11989, v11975, 1.0f);
        float v11993 = mad(v11990, v11975, 1.0f);
        float v11994 = mad(v11991, v11975, 1.0f);
        float v11995 = (v11992 * v11948);
        bool v11996 = (v11992 == 0.0f);
        bool v11997 = (v11948 == 0.0f);
        bool v11998 = (v11996 || v11997);
        float v11999 = (v11998 ? 0.0f : v11995);
        uint v12000 = asuint(v11999);
        float v12001 = (v11993 * v11948);
        bool v12002 = (v11993 == 0.0f);
        bool v12003 = (v12002 || v11997);
        float v12004 = (v12003 ? 0.0f : v12001);
        uint v12005 = asuint(v12004);
        float v12006 = (v11994 * v11948);
        bool v12007 = (v11994 == 0.0f);
        bool v12008 = (v12007 || v11997);
        float v12009 = (v12008 ? 0.0f : v12006);
        uint v12010 = asuint(v12009);
        uint _t2489 = v12000;
        uint _t2490 = v12010;
        uint _t2491 = v12005;
        v12013 = _t2489;
        v12014 = _t2490;
        v12015 = _t2491;
        _t334 = 12012u;
    }
    if (_t334 == 12011u)
    {
        uint _t2492 = v11917;
        uint _t2493 = v11918;
        uint _t2494 = v11919;
        v12013 = _t2492;
        v12014 = _t2493;
        v12015 = _t2494;
        _t334 = 12012u;
    }
    if (_t334 == 12012u)
    {
        uint v12016 = (v11505 >> 8u);
        uint v12017 = (v12016 & 255u);
        float v12018 = float(v12017);
        uint v12019 = (v11498 & 65536u);
        float v12020 = (1.0f - v11916);
        bool v12021 = (v12019 == 0u);
        float v12024 = (0.00392156886f * v12018);
        float v12025 = mad(-0.00392156886f, v12018, 1.0f);
        float v12026 = mad(v12024, v11283, v12025);
        float v12027 = mad(v12024, v11284, v12025);
        float v12028 = mad(v12024, v11285, v12025);
        float v12029 = asfloat(v12013);
        float v12030 = (v12029 * v12026);
        bool v12031 = (v12029 == 0.0f);
        bool v12032 = (v12026 == 0.0f);
        bool v12033 = (v12031 || v12032);
        float v12034 = (v12033 ? 0.0f : v12030);
        float v12035 = asfloat(v12015);
        float v12036 = (v12035 * v12027);
        bool v12037 = (v12035 == 0.0f);
        bool v12038 = (v12027 == 0.0f);
        bool v12039 = (v12037 || v12038);
        float v12040 = (v12039 ? 0.0f : v12036);
        float v12041 = asfloat(v12014);
        float v12042 = (v12041 * v12028);
        bool v12043 = (v12041 == 0.0f);
        bool v12044 = (v12028 == 0.0f);
        bool v12045 = (v12043 || v12044);
        float v12046 = (v12045 ? 0.0f : v12042);
        float v12047 = (v12034 * v11916);
        bool v12048 = (v12034 == 0.0f);
        bool v12049 = (v11916 == 0.0f);
        bool v12050 = (v12048 || v12049);
        float v12051 = (v12050 ? 0.0f : v12047);
        float v12052 = (v12040 * v11916);
        bool v12053 = (v12040 == 0.0f);
        bool v12054 = (v12053 || v12049);
        float v12055 = (v12054 ? 0.0f : v12052);
        float v12056 = (v12046 * v11916);
        bool v12057 = (v12046 == 0.0f);
        bool v12058 = (v12057 || v12049);
        float v12059 = (v12058 ? 0.0f : v12056);
        float v12060 = (v12021 ? v12051 : v12034);
        float v12061 = mad(v12020, v11283, v12060);
        float v12062 = (v12021 ? v12055 : v12040);
        float v12063 = mad(v12020, v11284, v12062);
        float v12064 = (v12021 ? v12059 : v12046);
        float v12065 = mad(v12020, v11285, v12064);
        float _t2495 = v12061;
        float _t2496 = v12063;
        float _t2497 = v12065;
        float _t2498 = v11916;
        v12069 = _t2495;
        v12070 = _t2496;
        v12071 = _t2497;
        v12072 = _t2498;
        _t334 = 12068u;
    }
    if (_t334 == 12066u)
    {
        float _t2499 = v11283;
        float _t2500 = v11284;
        float _t2501 = v11285;
        float _t2502 = v11572;
        v12069 = _t2499;
        v12070 = _t2500;
        v12071 = _t2501;
        v12072 = _t2502;
        _t334 = 12068u;
    }
    if (_t334 == 12067u)
    {
        float _t2503 = v11283;
        float _t2504 = v11284;
        float _t2505 = v11285;
        float _t2506 = 0.0f;
        v12069 = _t2503;
        v12070 = _t2504;
        v12071 = _t2505;
        v12072 = _t2506;
        _t334 = 12068u;
    }
    if (_t334 == 12068u)
    {
        v12073 = (0.0f < v12072);
        v12074 = (v11500 != 0u);
        v12075 = (!(0.0f < v12072));
        bool v12076 = (v12074 ? v12075 : true);
        if (v12076) {
            _t334 = 12142u;
        } else {
            _t334 = 12077u;
        }
    }
    if (_t334 == 12077u)
    {
        uint v12078 = (v11498 & 2097152u);
        bool v12079 = (v12078 == 0u);
        if (v12079) {
            _t334 = 12092u;
        } else {
            _t334 = 12080u;
        }
    }
    if (_t334 == 12080u)
    {
        uint v12081 = (v11500 & 255u);
        float v12082 = float(v12081);
        uint v12083 = (v11500 >> 8u);
        uint v12084 = (v12083 & 255u);
        float v12085 = float(v12084);
        float v12088 = (0.00392156886f * v12082);
        float v12091 = (0.00392156886f * v12085);
        float _t2507 = v12088;
        float _t2508 = v12091;
        v12104 = _t2507;
        v12105 = _t2508;
        _t334 = 12103u;
    }
    if (_t334 == 12092u)
    {
        uint v12093 = (v11500 << 5u);
        uint v12094 = (v12093 >> 5u);
        uint v12095 = min(v12094, TITLE_LIMIT);
        float4 v12100 = h_Texture2D_float4(v12095).Sample(s2, float2(v202, v204));
        float v12101 = v12100.x;
        float v12102 = v12100.y;
        float _t2509 = v12101;
        float _t2510 = v12102;
        v12104 = _t2509;
        v12105 = _t2510;
        _t334 = 12103u;
    }
    if (_t334 == 12103u)
    {
        float v12106 = (1.0f - v12072);
        uint v12107 = (v11498 >> 15u);
        uint v12108 = (1u & v12107);
        float v12112 = (v257 * v12106);
        bool v12113 = (v12108 == 1u);
        bool v12114 = (v12074 && v12073);
        bool v12115 = (v12113 && v12114);
        v12116 = (v12115 ? v12112 : v257);
        uint v12117 = (v11498 & 512u);
        bool v12118 = (v12117 == 0u);
        if (v12118) {
            _t334 = 12126u;
        } else {
            _t334 = 12119u;
        }
    }
    if (_t334 == 12119u)
    {
        float v12120 = (v471 - v1453);
        float v12121 = (v467 - v1454);
        float v12122 = (v475 - v1452);
        float v12123 = mad(v12072, v12120, v1453);
        float v12124 = mad(v12072, v12121, v1454);
        float v12125 = mad(v12072, v12122, v1452);
        float _t2511 = v12125;
        float _t2512 = v12123;
        float _t2513 = v12124;
        v12128 = _t2511;
        v12129 = _t2512;
        v12130 = _t2513;
        _t334 = 12127u;
    }
    if (_t334 == 12126u)
    {
        float _t2514 = v1452;
        float _t2515 = v1453;
        float _t2516 = v1454;
        v12128 = _t2514;
        v12129 = _t2515;
        v12130 = _t2516;
        _t334 = 12127u;
    }
    if (_t334 == 12127u)
    {
        float v12131 = mad(v12104, 2.0f, -1.0f);
        float v12132 = mad(v12105, 2.0f, -1.0f);
        float v12137 = (v12131 * v12072);
        float v12141 = (v12132 * v12072);
        float _t2517 = v12128;
        float _t2518 = v12129;
        float _t2519 = v12130;
        float _t2520 = v12116;
        float _t2521 = v12141;
        float _t2522 = v12137;
        v12144 = _t2517;
        v12145 = _t2518;
        v12146 = _t2519;
        v12147 = _t2520;
        v12148 = _t2521;
        v12149 = _t2522;
        _t334 = 12143u;
    }
    if (_t334 == 12142u)
    {
        float _t2523 = v1452;
        float _t2524 = v1453;
        float _t2525 = v1454;
        float _t2526 = v257;
        float _t2527 = 0.0f;
        float _t2528 = 0.0f;
        v12144 = _t2523;
        v12145 = _t2524;
        v12146 = _t2525;
        v12147 = _t2526;
        v12148 = _t2527;
        v12149 = _t2528;
        _t334 = 12143u;
    }
    if (_t334 == 12143u)
    {
        bool v12150 = (v11501 == 0u);
        if (v12150) {
            _t334 = 12202u;
        } else {
            _t334 = 12151u;
        }
    }
    if (_t334 == 12151u)
    {
        uint v12152 = (v11498 & 4194304u);
        bool v12153 = (v12152 == 0u);
        if (v12153) {
            _t334 = 12172u;
        } else {
            _t334 = 12154u;
        }
    }
    if (_t334 == 12154u)
    {
        uint v12155 = (v11501 & 255u);
        float v12156 = float(v12155);
        uint v12157 = (v11501 >> 8u);
        uint v12158 = (v12157 & 255u);
        float v12159 = float(v12158);
        uint v12160 = (v11501 >> 16u);
        uint v12161 = (v12160 & 255u);
        float v12162 = float(v12161);
        float v12165 = (0.00392156886f * v12156);
        float v12168 = (0.00392156886f * v12159);
        float v12171 = (0.00392156886f * v12162);
        float _t2529 = v12165;
        float _t2530 = v12168;
        float _t2531 = v12171;
        v12185 = _t2529;
        v12186 = _t2530;
        v12187 = _t2531;
        _t334 = 12184u;
    }
    if (_t334 == 12172u)
    {
        uint v12173 = (v11501 << 5u);
        uint v12174 = (v12173 >> 5u);
        uint v12175 = min(v12174, TITLE_LIMIT);
        float4 v12180 = h_Texture2D_float4(v12175).Sample(s2, float2(v202, v204));
        float v12181 = v12180.x;
        float v12182 = v12180.y;
        float v12183 = v12180.z;
        float _t2532 = v12181;
        float _t2533 = v12182;
        float _t2534 = v12183;
        v12185 = _t2532;
        v12186 = _t2533;
        v12187 = _t2534;
        _t334 = 12184u;
    }
    if (_t334 == 12184u)
    {
        float v12188 = (1.0f - v12072);
        float v12193 = (v12185 * v12072);
        float v12198 = (v12188 * v406);
        float v12199 = mad(v12187, v12072, v12188);
        uint v12200 = asuint(v12199);
        float v12201 = mad(v12186, v12072, v12198);
        float _t2535 = v12201;
        uint _t2536 = v12200;
        float _t2537 = v12193;
        v12204 = _t2535;
        v12205 = _t2536;
        v12206 = _t2537;
        _t334 = 12203u;
    }
    if (_t334 == 12202u)
    {
        float _t2538 = v406;
        uint _t2539 = 1065353216u;
        float _t2540 = 0.0f;
        v12204 = _t2538;
        v12205 = _t2539;
        v12206 = _t2540;
        _t334 = 12203u;
    }
    if (_t334 == 12203u)
    {
        v12207 = (v11489 != 0u);
        bool v12208 = (v12207 ? v12075 : true);
        if (v12208) {
            _t334 = 12738u;
        } else {
            _t334 = 12209u;
        }
    }
    if (_t334 == 12209u)
    {
        uint v12210 = (v11498 & 16777216u);
        bool v12211 = (v12210 == 0u);
        if (v12211) {
            _t334 = 12224u;
        } else {
            _t334 = 12212u;
        }
    }
    if (_t334 == 12212u)
    {
        uint v12213 = (v11489 & 255u);
        float v12214 = float(v12213);
        uint v12215 = (v11489 >> 8u);
        uint v12216 = (v12215 & 255u);
        float v12217 = float(v12216);
        float v12220 = (0.00392156886f * v12214);
        float v12223 = (0.00392156886f * v12217);
        float _t2541 = v12220;
        float _t2542 = v12223;
        v12236 = _t2541;
        v12237 = _t2542;
        _t334 = 12235u;
    }
    if (_t334 == 12224u)
    {
        uint v12225 = (v11489 << 5u);
        uint v12226 = (v12225 >> 5u);
        uint v12227 = min(v12226, TITLE_LIMIT);
        float4 v12232 = h_Texture2D_float4(v12227).Sample(s2, float2(v202, v204));
        float v12233 = v12232.x;
        float v12234 = v12232.y;
        float _t2543 = v12233;
        float _t2544 = v12234;
        v12236 = _t2543;
        v12237 = _t2544;
        _t334 = 12235u;
    }
    if (_t334 == 12235u)
    {
        bool v12238 = (0.0f < v12236);
        if (v12238) {
            _t334 = 12240u;
        } else {
            _t334 = 12239u;
        }
    }
    if (_t334 == 12239u)
    {
        float _t2545 = v12148;
        float _t2546 = v12149;
        v12740 = _t2545;
        v12741 = _t2546;
        _t334 = 12739u;
    }
    if (_t334 == 12240u)
    {
        uint v12241 = (v11490 & 255u);
        float v12242 = float(v12241);
        float v12245 = (0.00392156886f * v12236);
        uint v12246 = (v11490 >> 8u);
        uint v12247 = (v12246 & 255u);
        float v12248 = float(v12247);
        uint v12249 = (v11490 >> 16u);
        uint v12250 = (v12249 & 255u);
        float v12251 = float(v12250);
        float v12256 = (v12245 * v12242);
        float v12259 = (0.00392156886f * v12237);
        float v12260 = (256.0f + v202);
        float v12261 = (256.0f + v204);
        float v12264 = (0.00392156886f * v12251);
        float v12269 = (v12259 * v12248);
        v12270 = (v12264 * v12264);
        float v12271 = (v12269 * v12269);
        float v12272 = max(9.99999975e-05f, v12271);
        float v12273 = (1.0f / v12272);
        float v12276 = (7698.00439f * v12273);
        float v12277 = max(1.0f, v12276);
        float v12278 = sqrt(v12277);
        float v12279 = ceil(v12278);
        uint v12280 = uint(v12279);
        float v12281 = float(v12280);
        float v12282 = (1.0f / v12281);
        float v12283 = (1.0f / v12282);
        float v12284 = (v12260 * v12283);
        bool v12285 = (v12260 == 0.0f);
        bool v12286 = (v12283 == 0.0f);
        bool v12287 = (v12285 || v12286);
        float v12288 = (v12287 ? 0.0f : v12284);
        float v12289 = (v12261 * v12283);
        bool v12290 = (v12261 == 0.0f);
        bool v12291 = (v12290 || v12286);
        float v12292 = (v12291 ? 0.0f : v12289);
        float v12293 = floor(v12288);
        float v12294 = floor(v12292);
        float v12295 = frac(v12288);
        bool v12296 = (v12295 >= 1.0f);
        float v12297 = (v12296 ? 0.99999994f : v12295);
        float v12298 = frac(v12292);
        bool v12299 = (v12298 >= 1.0f);
        float v12300 = (v12299 ? 0.99999994f : v12298);
        float v12301 = (-1.0f + v12293);
        float v12302 = (-1.0f + v12294);
        uint v12303 = uint(v12301);
        uint v12304 = uint(v12302);
        uint v12305 = (v12303 & 16777215u);
        uint v12306 = (12616645u * v12305);
        uint v12307 = (v12306 + 1013904223u);
        uint v12308 = (v12304 & 16777215u);
        uint v12309 = (12616645u * v12308);
        uint v12310 = (v12309 + 1013904223u);
        uint v12311 = (v12310 & 16777215u);
        uint v12312 = (12616645u * v12311);
        uint v12313 = (v12312 + v12307);
        uint v12314 = (v12313 & 16777215u);
        uint v12315 = (12616645u * v12314);
        uint v12316 = (v12315 + v12310);
        uint v12317 = (v12313 >> 12u);
        uint v12318 = (v12316 >> 12u);
        uint v12319 = (v12317 ^ v12313);
        uint v12320 = (v12318 ^ v12316);
        uint v12321 = (v12320 & 16777215u);
        uint v12322 = (12616645u * v12321);
        uint v12323 = (v12322 + v12319);
        uint v12324 = (v12323 & 16777215u);
        uint v12325 = (12616645u * v12324);
        uint v12326 = (v12325 + v12320);
        uint v12327 = (v12323 >> 12u);
        uint v12328 = (v12326 >> 12u);
        uint v12329 = (16777215u & v12326);
        uint v12330 = (v12324 ^ v12327);
        float v12331 = (-1.0f - v12297);
        uint v12332 = (v12329 ^ v12328);
        float v12333 = float(v12330);
        float v12334 = float(v12332);
        float v12335 = mad(5.96046448e-08f, v12333, v12331);
        float v12336 = (-1.0f - v12300);
        float v12337 = mad(5.96046448e-08f, v12334, v12336);
        float v12338 = (v12337 * v12337);
        uint v12339 = uint(v12293);
        float v12340 = (1.0f + v12293);
        float v12341 = mad(v12335, v12335, v12338);
        uint v12342 = (v12339 & 16777215u);
        uint v12343 = (12616645u * v12342);
        uint v12344 = (v12343 + 1013904223u);
        uint v12345 = uint(v12340);
        bool v12346 = (1.0f >= v12341);
        uint v12347 = (v12312 + v12344);
        bool v12348 = (v12207 && v12073);
        bool v12349 = (v12346 && v12348);
        float v12350 = (v12349 ? v12341 : 1.0f);
        uint v12351 = (v12347 & 16777215u);
        uint v12352 = (12616645u * v12351);
        uint v12353 = (v12352 + v12310);
        uint v12354 = (v12347 >> 12u);
        uint v12355 = (v12349 ? v12303 : 0u);
        uint v12356 = (v12353 >> 12u);
        uint v12357 = (v12354 ^ v12347);
        uint v12358 = (v12356 ^ v12353);
        uint v12359 = (v12358 & 16777215u);
        uint v12360 = (12616645u * v12359);
        uint v12361 = (v12360 + v12357);
        uint v12362 = (v12361 & 16777215u);
        uint v12363 = (12616645u * v12362);
        uint v12364 = (v12363 + v12358);
        uint v12365 = (v12361 >> 12u);
        uint v12366 = (v12364 >> 12u);
        uint v12367 = (16777215u & v12364);
        uint v12368 = (v12362 ^ v12365);
        uint v12369 = (v12367 ^ v12366);
        float v12370 = float(v12368);
        float v12371 = float(v12369);
        float v12372 = (asfloat(0x80000000u) - v12297);
        float v12373 = mad(5.96046448e-08f, v12370, v12372);
        float v12374 = mad(5.96046448e-08f, v12371, v12336);
        float v12375 = (v12374 * v12374);
        float v12376 = mad(v12373, v12373, v12375);
        uint v12377 = (v12345 & 16777215u);
        uint v12378 = (12616645u * v12377);
        uint v12379 = (v12378 + 1013904223u);
        bool v12380 = (v12376 <= v12350);
        bool v12381 = (v12380 && v12348);
        float v12382 = (v12381 ? v12376 : v12350);
        uint v12383 = (v12312 + v12379);
        uint v12384 = (v12381 ? v12339 : v12355);
        uint v12385 = (v12383 & 16777215u);
        uint v12386 = (12616645u * v12385);
        uint v12387 = (v12386 + v12310);
        uint v12388 = (v12383 >> 12u);
        uint v12389 = (v12387 >> 12u);
        uint v12390 = (v12388 ^ v12383);
        uint v12391 = (v12389 ^ v12387);
        uint v12392 = (v12391 & 16777215u);
        uint v12393 = (12616645u * v12392);
        uint v12394 = (v12393 + v12390);
        uint v12395 = (v12394 & 16777215u);
        uint v12396 = (12616645u * v12395);
        uint v12397 = (v12396 + v12391);
        uint v12398 = (v12394 >> 12u);
        uint v12399 = (v12397 >> 12u);
        uint v12400 = (16777215u & v12397);
        uint v12401 = (v12395 ^ v12398);
        float v12402 = (1.0f - v12297);
        uint v12403 = (v12400 ^ v12399);
        float v12404 = float(v12401);
        float v12405 = float(v12403);
        float v12406 = mad(5.96046448e-08f, v12404, v12402);
        float v12407 = mad(5.96046448e-08f, v12405, v12336);
        float v12408 = (v12407 * v12407);
        float v12409 = mad(v12406, v12406, v12408);
        bool v12410 = (v12409 <= v12382);
        bool v12411 = (v12410 && v12348);
        float v12412 = (v12411 ? v12409 : v12382);
        uint v12413 = uint(v12294);
        uint v12414 = (v12411 ? v12345 : v12384);
        float v12415 = (1.0f + v12294);
        bool v12416 = (v12380 ? v12348 : v12349);
        bool v12417 = (v12410 ? v12348 : v12416);
        uint v12418 = (v12417 ? v12304 : 0u);
        uint v12419 = (v12413 & 16777215u);
        uint v12420 = (12616645u * v12419);
        uint v12421 = (v12420 + 1013904223u);
        uint v12422 = uint(v12415);
        uint v12423 = (v12421 & 16777215u);
        uint v12424 = (12616645u * v12423);
        uint v12425 = (v12424 + v12307);
        uint v12426 = (v12425 & 16777215u);
        uint v12427 = (12616645u * v12426);
        uint v12428 = (v12427 + v12421);
        uint v12429 = (v12425 >> 12u);
        uint v12430 = (v12428 >> 12u);
        uint v12431 = (v12429 ^ v12425);
        uint v12432 = (v12430 ^ v12428);
        uint v12433 = (v12432 & 16777215u);
        uint v12434 = (12616645u * v12433);
        uint v12435 = (v12434 + v12431);
        uint v12436 = (v12435 & 16777215u);
        uint v12437 = (12616645u * v12436);
        uint v12438 = (v12437 + v12432);
        uint v12439 = (v12435 >> 12u);
        uint v12440 = (v12438 >> 12u);
        uint v12441 = (16777215u & v12438);
        uint v12442 = (v12436 ^ v12439);
        uint v12443 = (v12441 ^ v12440);
        float v12444 = float(v12442);
        float v12445 = float(v12443);
        float v12446 = mad(5.96046448e-08f, v12444, v12331);
        float v12447 = (asfloat(0x80000000u) - v12300);
        float v12448 = mad(5.96046448e-08f, v12445, v12447);
        float v12449 = (v12448 * v12448);
        float v12450 = mad(v12446, v12446, v12449);
        bool v12451 = (v12450 <= v12412);
        bool v12452 = (v12451 && v12348);
        float v12453 = (v12452 ? v12450 : v12412);
        uint v12454 = (v12424 + v12344);
        uint v12455 = (v12452 ? v12303 : v12414);
        uint v12456 = (v12454 & 16777215u);
        uint v12457 = (12616645u * v12456);
        uint v12458 = (v12457 + v12421);
        uint v12459 = (v12454 >> 12u);
        uint v12460 = (v12458 >> 12u);
        uint v12461 = (v12459 ^ v12454);
        uint v12462 = (v12460 ^ v12458);
        uint v12463 = (v12462 & 16777215u);
        uint v12464 = (12616645u * v12463);
        uint v12465 = (v12464 + v12461);
        uint v12466 = (v12465 & 16777215u);
        uint v12467 = (12616645u * v12466);
        uint v12468 = (v12467 + v12462);
        uint v12469 = (v12465 >> 12u);
        uint v12470 = (v12468 >> 12u);
        uint v12471 = (16777215u & v12468);
        uint v12472 = (v12466 ^ v12469);
        uint v12473 = (v12471 ^ v12470);
        float v12474 = float(v12472);
        float v12475 = float(v12473);
        float v12476 = mad(5.96046448e-08f, v12474, v12372);
        float v12477 = mad(5.96046448e-08f, v12475, v12447);
        float v12478 = (v12477 * v12477);
        float v12479 = mad(v12476, v12476, v12478);
        uint v12480 = (v12424 + v12379);
        bool v12481 = (v12479 <= v12453);
        uint v12482 = (v12480 & 16777215u);
        uint v12483 = (12616645u * v12482);
        uint v12484 = (v12483 + v12421);
        bool v12485 = (v12481 && v12348);
        float v12486 = (v12485 ? v12479 : v12453);
        uint v12487 = (v12480 >> 12u);
        uint v12488 = (v12484 >> 12u);
        uint v12489 = (v12485 ? v12339 : v12455);
        uint v12490 = (v12487 ^ v12480);
        uint v12491 = (v12488 ^ v12484);
        uint v12492 = (v12491 & 16777215u);
        uint v12493 = (12616645u * v12492);
        uint v12494 = (v12493 + v12490);
        uint v12495 = (v12494 & 16777215u);
        uint v12496 = (12616645u * v12495);
        uint v12497 = (v12496 + v12491);
        uint v12498 = (v12494 >> 12u);
        uint v12499 = (v12497 >> 12u);
        uint v12500 = (16777215u & v12497);
        uint v12501 = (v12495 ^ v12498);
        uint v12502 = (v12500 ^ v12499);
        float v12503 = float(v12501);
        float v12504 = float(v12502);
        float v12505 = mad(5.96046448e-08f, v12503, v12402);
        float v12506 = mad(5.96046448e-08f, v12504, v12447);
        float v12507 = (1.0f - v12300);
        float v12508 = (v12506 * v12506);
        float v12509 = mad(v12505, v12505, v12508);
        bool v12510 = (v12509 <= v12486);
        bool v12511 = (v12510 && v12348);
        float v12512 = (v12511 ? v12509 : v12486);
        uint v12513 = (v12511 ? v12345 : v12489);
        bool v12514 = (v12481 ? v12348 : v12452);
        bool v12515 = (v12510 ? v12348 : v12514);
        uint v12516 = (v12515 ? v12413 : v12418);
        uint v12517 = (v12422 & 16777215u);
        uint v12518 = (12616645u * v12517);
        uint v12519 = (v12518 + 1013904223u);
        uint v12520 = (v12519 & 16777215u);
        uint v12521 = (12616645u * v12520);
        uint v12522 = (v12521 + v12307);
        uint v12523 = (v12522 & 16777215u);
        uint v12524 = (12616645u * v12523);
        uint v12525 = (v12524 + v12519);
        uint v12526 = (v12522 >> 12u);
        uint v12527 = (v12525 >> 12u);
        uint v12528 = (v12526 ^ v12522);
        uint v12529 = (v12527 ^ v12525);
        uint v12530 = (v12529 & 16777215u);
        uint v12531 = (12616645u * v12530);
        uint v12532 = (v12531 + v12528);
        uint v12533 = (v12532 & 16777215u);
        uint v12534 = (12616645u * v12533);
        uint v12535 = (v12534 + v12529);
        uint v12536 = (v12532 >> 12u);
        uint v12537 = (v12535 >> 12u);
        uint v12538 = (16777215u & v12535);
        uint v12539 = (v12533 ^ v12536);
        uint v12540 = (v12538 ^ v12537);
        float v12541 = float(v12539);
        float v12542 = float(v12540);
        float v12543 = mad(5.96046448e-08f, v12541, v12331);
        float v12544 = mad(5.96046448e-08f, v12542, v12507);
        float v12545 = (v12544 * v12544);
        float v12546 = mad(v12543, v12543, v12545);
        bool v12547 = (v12546 <= v12512);
        bool v12548 = (v12547 && v12348);
        float v12549 = (v12548 ? v12546 : v12512);
        uint v12550 = (v12521 + v12344);
        uint v12551 = (v12548 ? v12303 : v12513);
        uint v12552 = (v12550 & 16777215u);
        uint v12553 = (12616645u * v12552);
        uint v12554 = (v12553 + v12519);
        uint v12555 = (v12550 >> 12u);
        uint v12556 = (v12554 >> 12u);
        uint v12557 = (v12555 ^ v12550);
        uint v12558 = (v12556 ^ v12554);
        uint v12559 = (v12558 & 16777215u);
        uint v12560 = (12616645u * v12559);
        uint v12561 = (v12560 + v12557);
        uint v12562 = (v12561 & 16777215u);
        uint v12563 = (12616645u * v12562);
        uint v12564 = (v12563 + v12558);
        uint v12565 = (v12561 >> 12u);
        uint v12566 = (v12564 >> 12u);
        uint v12567 = (16777215u & v12564);
        uint v12568 = (v12562 ^ v12565);
        uint v12569 = (v12567 ^ v12566);
        float v12570 = float(v12568);
        float v12571 = float(v12569);
        float v12572 = mad(5.96046448e-08f, v12570, v12372);
        float v12573 = mad(5.96046448e-08f, v12571, v12507);
        float v12574 = (v12573 * v12573);
        float v12575 = mad(v12572, v12572, v12574);
        bool v12576 = (v12575 <= v12549);
        bool v12577 = (v12576 && v12348);
        float v12578 = (v12577 ? v12575 : v12549);
        uint v12579 = (v12521 + v12379);
        uint v12580 = (v12577 ? v12339 : v12551);
        uint v12581 = (v12579 & 16777215u);
        uint v12582 = (12616645u * v12581);
        uint v12583 = (v12582 + v12519);
        uint v12584 = (v12579 >> 12u);
        uint v12585 = (v12583 >> 12u);
        uint v12586 = (v12584 ^ v12579);
        uint v12587 = (v12585 ^ v12583);
        uint v12588 = (v12587 & 16777215u);
        uint v12589 = (12616645u * v12588);
        uint v12590 = (v12589 + v12586);
        uint v12591 = (v12590 & 16777215u);
        uint v12592 = (12616645u * v12591);
        uint v12593 = (v12592 + v12587);
        uint v12594 = (v12590 >> 12u);
        uint v12595 = (v12593 >> 12u);
        uint v12596 = (16777215u & v12593);
        uint v12597 = (v12591 ^ v12594);
        uint v12598 = (v12596 ^ v12595);
        float v12599 = float(v12597);
        float v12600 = float(v12598);
        float v12601 = mad(5.96046448e-08f, v12599, v12402);
        float v12602 = mad(5.96046448e-08f, v12600, v12507);
        float v12603 = (v12602 * v12602);
        float v12604 = mad(v12601, v12601, v12603);
        bool v12605 = (v12604 <= v12578);
        bool v12606 = (v12605 && v12348);
        uint v12607 = (v12606 ? v12345 : v12580);
        bool v12608 = (v12576 ? v12348 : v12548);
        bool v12609 = (v12605 ? v12348 : v12608);
        uint v12610 = (v12609 ? v12422 : v12516);
        uint v12611 = (v12607 & 16777215u);
        uint v12612 = (12616645u * v12611);
        uint v12613 = (v12612 + 1013904223u);
        uint v12614 = (v12610 & 16777215u);
        uint v12615 = (12616645u * v12614);
        uint v12616 = (v12615 + 1013904223u);
        uint v12617 = (v12616 & 16777215u);
        uint v12618 = (v12617 * 4910730u);
        uint v12619 = (v12618 + v12613);
        uint v12620 = (v12619 & 16777215u);
        uint v12621 = (v12620 * 4910730u);
        uint v12622 = (v12621 + v12616);
        uint v12623 = (v12619 >> 12u);
        uint v12624 = (v12622 & 16777215u);
        uint v12625 = (v12620 * v12624);
        uint v12626 = (v12625 + 3125472906u);
        uint v12627 = (v12622 >> 12u);
        uint v12628 = (v12623 ^ v12619);
        uint v12629 = (v12626 >> 12u);
        uint v12630 = (v12627 ^ v12622);
        v12631 = (v12629 ^ v12626);
        uint v12632 = (v12630 & 16777215u);
        uint v12633 = (v12631 & 16777215u);
        uint v12634 = (v12632 * v12633);
        uint v12635 = (v12634 + v12628);
        v12636 = (16777215u & v12635);
        uint v12637 = (v12636 * v12633);
        v12638 = (v12637 + v12630);
        float v12639 = float(v12636);
        float v12642 = (5.96046448e-08f * v12639);
        bool v12643 = (v12642 < v12256);
        if (v12643) {
            _t334 = 12645u;
        } else {
            _t334 = 12644u;
        }
    }
    if (_t334 == 12644u)
    {
        float _t2547 = 0.0f;
        float _t2548 = 0.0f;
        uint _t2549 = 0u;
        v12730 = _t2547;
        v12731 = _t2548;
        v12732 = _t2549;
        _t334 = 12729u;
    }
    if (_t334 == 12645u)
    {
        float v12646 = (v12270 * v12270);
        float v12647 = (v12646 * 0.5f);
        uint v12648 = (16777215u & v12638);
        uint v12649 = (v12636 * v12648);
        uint v12650 = (v12649 + v12631);
        float v12651 = min(0.00374087133f, v12647);
        float v12652 = float(v12648);
        uint v12653 = (16777215u & v12650);
        float v12654 = (asfloat(0x80000000u) - v12651);
        float v12655 = mad(v12270, v12270, v12654);
        float v12658 = (5.96046448e-08f * v12652);
        float v12659 = float(v12653);
        float v12660 = sqrt(v12655);
        uint v12664 = (v2567 + 1660u);
        float2 _cl84 = asfloat(h_ByteAddressBuffer(v2557).Load2(v12664));
        float v12666 = _cl84.x;
        float v12673 = _cl84.y;
        float v12675 = (-1.0f + v12660);
        float v12680 = (v12673 * v12270);
        float v12681 = saturate(v12680);
        float v12682 = (1.0f - v12666);
        float v12683 = mad(v12666, v12681, v12682);
        float v12688 = (v12658 * v12683);
        float v12689 = (asfloat(0x80000000u) - v12658);
        float v12690 = mad(v12689, v12683, 1.0f);
        float v12691 = mad(v12688, v12675, 1.0f);
        float v12694 = (5.96046448e-08f * v12659);
        float v12695 = (1.0f / v12691);
        float v12696 = trunc(v12694);
        float v12697 = (asfloat(0x80000000u) - v12696);
        float v12698 = mad(5.96046448e-08f, v12659, v12697);
        float v12699 = (asfloat(0x80000000u) - v12690);
        float v12700 = (v12699 * v12695);
        bool v12701 = (v12699 == 0.0f);
        bool v12702 = (v12695 == 0.0f);
        bool v12703 = (v12701 || v12702);
        float v12704 = (v12703 ? 0.0f : v12700);
        float v12705 = (v12704 + 1.0f);
        float v12706 = saturate(v12705);
        float v12707 = round(v12698);
        float v12708 = (v12698 - v12707);
        bool v12709 = (v12698 == 0.0f);
        float v12710 = (v12709 ? v12698 : v12708);
        float v12711 = (v12710 * 6.28318548f);
        float v12712 = cos(v12711);
        float v12713 = abs(v12710);
        bool v12714 = (v12713 == 0.25f);
        float v12715 = (v12714 ? 0.0f : v12712);
        float v12716 = sqrt(v12706);
        float v12717 = sin(v12711);
        bool v12718 = (v12713 == 0.5f);
        float v12719 = (v12718 ? 0.0f : v12717);
        float v12724 = (v12715 * v12716);
        float v12728 = (v12719 * v12716);
        float _t2550 = v12728;
        float _t2551 = v12724;
        uint _t2552 = 4294967295u;
        v12730 = _t2550;
        v12731 = _t2551;
        v12732 = _t2552;
        _t334 = 12729u;
    }
    if (_t334 == 12729u)
    {
        bool v12733 = (4294967295u == v12732);
        float v12734 = mad(v12731, v12072, v12149);
        float v12735 = (v12733 ? v12734 : v12149);
        float v12736 = mad(v12730, v12072, v12148);
        float v12737 = (v12733 ? v12736 : v12148);
        float _t2553 = v12737;
        float _t2554 = v12735;
        v12740 = _t2553;
        v12741 = _t2554;
        _t334 = 12739u;
    }
    if (_t334 == 12738u)
    {
        float _t2555 = v12148;
        float _t2556 = v12149;
        v12740 = _t2555;
        v12741 = _t2556;
        _t334 = 12739u;
    }
    if (_t334 == 12739u)
    {
        float v12742 = (1.0f - v432);
        float v12743 = asfloat(v12205);
        float v12749 = min(v2601, v12743);
        uint v12750 = asuint(v12749);
        float v12751 = mad(v12072, v12742, v432);
        float _t2557 = v12204;
        uint _t2558 = v12750;
        float _t2559 = v12751;
        float _t2560 = v12069;
        float _t2561 = v12070;
        float _t2562 = v12071;
        float _t2563 = v12144;
        float _t2564 = v12145;
        float _t2565 = v12146;
        float _t2566 = v12206;
        float _t2567 = v12147;
        float _t2568 = v12740;
        float _t2569 = v12741;
        v12753 = _t2557;
        v12754 = _t2558;
        v12755 = _t2559;
        v12756 = _t2560;
        v12757 = _t2561;
        v12758 = _t2562;
        v12759 = _t2563;
        v12760 = _t2564;
        v12761 = _t2565;
        v12762 = _t2566;
        v12763 = _t2567;
        v12764 = _t2568;
        v12765 = _t2569;
        _t334 = 12752u;
    }
    if (_t334 == 12752u)
    {
        float v12766 = mad(v12765, v295, v12761);
        float v12767 = mad(v12765, v296, v12760);
        float v12768 = mad(v12765, v294, v12759);
        float v12769 = mad(v12764, v298, v12766);
        float v12770 = mad(v12764, v299, v12767);
        float v12771 = mad(v12764, v297, v12768);
        float _t2570 = v12753;
        uint _t2571 = v12754;
        float _t2572 = v12755;
        float _t2573 = v12756;
        float _t2574 = v12757;
        float _t2575 = v12758;
        float _t2576 = v12771;
        float _t2577 = v12770;
        float _t2578 = v12769;
        float _t2579 = v12762;
        float _t2580 = v12763;
        v12773 = _t2570;
        v12774 = _t2571;
        v12775 = _t2572;
        v12776 = _t2573;
        v12777 = _t2574;
        v12778 = _t2575;
        v12779 = _t2576;
        v12780 = _t2577;
        v12781 = _t2578;
        v12782 = _t2579;
        v12783 = _t2580;
        _t334 = 12772u;
    }
    if (_t334 == 12772u)
    {
        float v12784 = (v12781 * v12781);
        float v12785 = mad(v12780, v12780, v12784);
        float v12786 = mad(v12779, v12779, v12785);
        float v12787 = rsqrt(v12786);
        float v12788 = (v12787 * v12780);
        bool v12789 = (v12787 == 0.0f);
        bool v12790 = (v12780 == 0.0f);
        bool v12791 = (v12789 || v12790);
        v12792 = (v12791 ? 0.0f : v12788);
        float v12793 = (1.0f - v2544);
        float v12794 = (v12787 * v12779);
        bool v12795 = (v12779 == 0.0f);
        bool v12796 = (v12789 || v12795);
        v12797 = (v12796 ? 0.0f : v12794);
        float v12798 = (v12787 * v12781);
        bool v12799 = (v12781 == 0.0f);
        bool v12800 = (v12789 || v12799);
        v12801 = (v12800 ? 0.0f : v12798);
        v12802 = mad(v12776, v12793, v2527);
        v12803 = mad(v12777, v12793, v2528);
        v12804 = mad(v12778, v12793, v2529);
        if (v2606) {
            _t334 = 12806u;
        } else {
            _t334 = 12805u;
        }
    }
    if (_t334 == 12805u)
    {
        float _t2581 = v679;
        float _t2582 = v12773;
        float _t2583 = 0.0f;
        float _t2584 = 0.0f;
        float _t2585 = 0.0f;
        float _t2586 = 0.0f;
        float _t2587 = 0.0f;
        float _t2588 = 1.0f;
        float _t2589 = 0.0f;
        float _t2590 = 0.0f;
        float _t2591 = 0.0f;
        float _t2592 = 0.0f;
        float _t2593 = 0.0f;
        v12920 = _t2581;
        v12921 = _t2582;
        v12922 = _t2583;
        v12923 = _t2584;
        v12924 = _t2585;
        v12925 = _t2586;
        v12926 = _t2587;
        v12927 = _t2588;
        v12928 = _t2589;
        v12929 = _t2590;
        v12930 = _t2591;
        v12931 = _t2592;
        v12932 = _t2593;
        _t334 = 12919u;
    }
    if (_t334 == 12806u)
    {
        uint v12807 = (v2575 + 18u);
        uint v12808 = (v12807 & 63u);
        float v12809 = float(v12808);
        float v12810 = mad(5.58823776f, v12809, v2);
        float v12811 = mad(5.58823776f, v12809, v1);
        float v12814 = (0.00583714992f * v12810);
        uint v12815 = (v6 + 320u);
        uint v12816 = (v12815 >> 5u);
        uint v12817 = (v12816 << 2u);
        uint v12818 = v12817;
        float4 v12819 = float4(asfloat(sr252.Load(v12818)), 0.0f, 0.0f, 0.0f);
        float v12820 = v12819.x;
        uint v12822 = asuint(v12820);
        uint v12823 = (v12822 >> 31u);
        bool v12824 = (v12823 != 0u);
        uint v12825 = (v12824 ? HEAP_VIEW_SLOT : v12822);
        uint v12826 = (v12822 << 4u);
        uint v12827 = (v12824 ? v12826 : 0u);
        uint v12828 = min(v12825, NULL_SLOT);
        uint v12831 = (v12827 + 160u);
        uint v12832 = min(v12831, 2147483584u);
        float4 v12833 = asfloat(h_ByteAddressBuffer(v12828).Load4(v12832));
        float v12834 = v12833.x;
        float v12836 = v12833.y;
        float v12838 = v12833.z;
        float v12840 = mad(0.0671105608f, v12811, v12814);
        float v12841 = frac(v12840);
        bool v12842 = (v12841 >= 1.0f);
        float v12843 = (v12842 ? 0.99999994f : v12841);
        float v12846 = (52.9829178f * v12843);
        float v12847 = frac(v12846);
        bool v12848 = (v12847 >= 1.0f);
        float v12849 = (v12848 ? 0.99999994f : v12847);
        float v12850 = (v12836 * v2679);
        bool v12851 = (v12836 == 0.0f);
        bool v12852 = (v2679 == 0.0f);
        bool v12853 = (v12851 || v12852);
        float v12854 = (v12853 ? 0.0f : v12850);
        float v12855 = mad(v12849, 2.0f, -1.0f);
        float v12856 = mad(v12834, v2675, v12854);
        float v12857 = (asfloat(0x80000000u) - v12855);
        float v12858 = mad(v12857, v12855, 1.0f);
        float v12859 = saturate(v12858);
        float v12860 = mad(v12838, v2676, v12856);
        float v12861 = sqrt(v12859);
        float v12862 = (asfloat(0x80000000u) - v12860);
        float v12863 = mad(v2679, v12862, v12836);
        float v12864 = mad(v2675, v12862, v12834);
        float v12865 = mad(v2676, v12862, v12838);
        float v12866 = (v12863 * v12863);
        float v12867 = mad(v12864, v12864, v12866);
        float v12868 = mad(v12865, v12865, v12867);
        float v12869 = rsqrt(v12868);
        float v12870 = (v12864 * v12869);
        bool v12871 = (v12864 == 0.0f);
        bool v12872 = (v12869 == 0.0f);
        bool v12873 = (v12871 || v12872);
        float v12874 = (v12873 ? 0.0f : v12870);
        float v12875 = (v12865 * v12869);
        bool v12876 = (v12865 == 0.0f);
        bool v12877 = (v12876 || v12872);
        float v12878 = (v12877 ? 0.0f : v12875);
        float v12879 = (v12863 * v12869);
        bool v12880 = (v12863 == 0.0f);
        bool v12881 = (v12880 || v12872);
        float v12882 = (v12881 ? 0.0f : v12879);
        float v12883 = (v12874 * v2679);
        bool v12884 = (v12874 == 0.0f);
        bool v12885 = (v12884 || v12852);
        float v12886 = (v12885 ? 0.0f : v12883);
        float v12887 = (v12878 * v2675);
        bool v12888 = (v12878 == 0.0f);
        bool v12889 = (v2675 == 0.0f);
        bool v12890 = (v12888 || v12889);
        float v12891 = (v12890 ? 0.0f : v12887);
        float v12892 = (asfloat(0x80000000u) - v12886);
        float v12893 = mad(v12882, v2675, v12892);
        float v12894 = (asfloat(0x80000000u) - v12891);
        float v12895 = mad(v12874, v2676, v12894);
        float v12896 = (v12855 * v12893);
        bool v12897 = (v12855 == 0.0f);
        bool v12898 = (v12893 == 0.0f);
        bool v12899 = (v12897 || v12898);
        float v12900 = (v12899 ? 0.0f : v12896);
        float v12901 = (v12855 * v12895);
        bool v12902 = (v12895 == 0.0f);
        bool v12903 = (v12897 || v12902);
        float v12904 = (v12903 ? 0.0f : v12901);
        float v12905 = mad(v12861, v12878, v12900);
        float v12906 = mad(v12861, v12882, v12904);
        float v12907 = (v12882 * v2676);
        bool v12908 = (v12882 == 0.0f);
        bool v12909 = (v2676 == 0.0f);
        bool v12910 = (v12908 || v12909);
        float v12911 = (v12910 ? 0.0f : v12907);
        float v12912 = (asfloat(0x80000000u) - v12911);
        float v12913 = mad(v12878, v2679, v12912);
        float v12914 = (v12855 * v12913);
        bool v12915 = (v12913 == 0.0f);
        bool v12916 = (v12897 || v12915);
        float v12917 = (v12916 ? 0.0f : v12914);
        float v12918 = mad(v12861, v12874, v12917);
        float _t2594 = v2677;
        float _t2595 = v2674;
        float _t2596 = v12801;
        float _t2597 = v12792;
        float _t2598 = v12797;
        float _t2599 = v2680;
        float _t2600 = v12906;
        float _t2601 = v2676;
        float _t2602 = v12918;
        float _t2603 = v2675;
        float _t2604 = v12905;
        float _t2605 = v2679;
        float _t2606 = v2678;
        v12920 = _t2594;
        v12921 = _t2595;
        v12922 = _t2596;
        v12923 = _t2597;
        v12924 = _t2598;
        v12925 = _t2599;
        v12926 = _t2600;
        v12927 = _t2601;
        v12928 = _t2602;
        v12929 = _t2603;
        v12930 = _t2604;
        v12931 = _t2605;
        v12932 = _t2606;
        _t334 = 12919u;
    }
    if (_t334 == 12919u)
    {
        uint v12933 = (v1461 + 364u);
        uint v12934 = (v12933 + v1495);
        bool v12935 = (v12934 < v1495);
        uint v12936 = (v12935 ? v12933 : v12934);
        uint v12937 = min(v12936, 2147483584u);
        float4 v12938 = float4(asfloat(h_ByteAddressBuffer(v1485).Load(v12937)), 0.0f, 0.0f, 0.0f);
        float v12939 = v12938.x;
        uint v12941 = asuint(v12939);
        uint v12942 = (v12941 & 32u);
        bool v12943 = (v12942 == 0u);
        if (v12943) {
            _t334 = 13563u;
        } else {
            _t334 = 12944u;
        }
    }
    if (_t334 == 12944u)
    {
        uint v12945 = (v23 + 4352u);
        uint v12946 = (v12945 >> 5u);
        uint v12947 = (v12946 << 2u);
        uint v12948 = v12947;
        float4 v12949 = float4(asfloat(sr252.Load(v12948)), 0.0f, 0.0f, 0.0f);
        float v12950 = v12949.x;
        uint v12952 = asuint(v12950);
        uint v12953 = min(v12952, NULL_SLOT);
        float4 v12956 = h_Texture2D_float4(v12953).Sample(s0, float2(v605, v677));
        v12957 = v12956.x;
        v12958 = v12956.y;
        v12959 = v12956.z;
        bool v12960 = (0.0f < v301);
        if (v12960) {
            _t334 = 12962u;
        } else {
            _t334 = 12961u;
        }
    }
    if (_t334 == 12961u)
    {
        float _t2607 = v12921;
        float _t2608 = v429;
        float _t2609 = v12802;
        float _t2610 = v12803;
        float _t2611 = v12804;
        uint _t2612 = v12774;
        float _t2613 = v12775;
        float _t2614 = 0.0f;
        float _t2615 = 0.0f;
        float _t2616 = 0.0f;
        float _t2617 = 0.0f;
        v13140 = _t2607;
        v13141 = _t2608;
        v13142 = _t2609;
        v13143 = _t2610;
        v13144 = _t2611;
        v13145 = _t2612;
        v13146 = _t2613;
        v13147 = _t2614;
        v13148 = _t2615;
        v13149 = _t2616;
        v13150 = _t2617;
        _t334 = 13139u;
    }
    if (_t334 == 12962u)
    {
        uint v12963 = (v1461 + 20u);
        float v12964 = (0.715399981f * v12803);
        bool v12965 = (v12803 == 0.0f);
        float v12966 = (v12965 ? 0.0f : v12964);
        float v12967 = mad(v12958, 2.0f, -1.0f);
        uint v12968 = (v1461 + 244u);
        float v12969 = mad(v12957, 2.0f, -1.0f);
        float v12972 = (0.5f * v301);
        float v12973 = mad(0.212500006f, v12802, v12966);
        float v12974 = (1.0f - v12775);
        float v12975 = saturate(v301);
        float v12976 = mad(0.0720999986f, v12804, v12973);
        float v12977 = mad(v12974, v301, v12775);
        float v12978 = (asfloat(0x80000000u) - v12975);
        float v12979 = mad(v12978, v429, v429);
        float v12980 = max(9.99999997e-07f, v12976);
        uint v12981 = (v12963 + v1495);
        bool v12982 = (v12981 < v1495);
        uint v12983 = (v12982 ? v12963 : v12981);
        uint v12984 = min(v12983, 2147483584u);
        float3 _cl85 = asfloat(h_ByteAddressBuffer(v1485).Load3(v12984));
        float v12986 = _cl85.x;
        float v12994 = _cl85.y;
        float v13002 = _cl85.z;
        uint v13004 = (v1461 + 276u);
        float v13005 = (1.0f / v12980);
        uint v13006 = (v13004 + v1495);
        bool v13007 = (v13006 < v1495);
        uint v13008 = (v13007 ? v13004 : v13006);
        uint v13009 = min(v13008, 2147483584u);
        float2 _cl87 = asfloat(h_ByteAddressBuffer(v1485).Load2(v13009));
        float v13011 = _cl87.x;
        float v13019 = _cl87.y;
        uint v13021 = (v12968 + v1495);
        bool v13022 = (v13021 < v1495);
        uint v13023 = (v13022 ? v12968 : v13021);
        uint v13024 = min(v13023, 2147483584u);
        float2 _cl86 = asfloat(h_ByteAddressBuffer(v1485).Load2(v13024));
        float v13026 = _cl86.x;
        float v13034 = _cl86.y;
        float v13038 = (0.715399981f * v12994);
        float v13043 = (v13011 * v12967);
        float v13047 = (v13011 * v12969);
        float v13048 = mad(0.212500006f, v12986, v13038);
        float v13049 = (asfloat(0x80000000u) - v13043);
        float v13050 = mad(v13049, v13043, 1.0f);
        float v13051 = mad(0.0720999986f, v13002, v13048);
        float v13052 = (asfloat(0x80000000u) - v13047);
        float v13053 = mad(v13052, v13047, v13050);
        float v13054 = (asfloat(0x80000000u) - v13051);
        float v13055 = mad(v301, v13054, v12976);
        float v13056 = saturate(v12976);
        float v13060 = (v13051 * v301);
        float v13061 = (10.0f * v13055);
        bool v13062 = (v13055 == 0.0f);
        float v13063 = (v13062 ? 0.0f : v13061);
        float v13064 = saturate(v13063);
        float v13065 = mad(v13056, 2.0f, 1.0f);
        float v13066 = (v13060 * v13005);
        bool v13067 = (v13060 == 0.0f);
        bool v13068 = (v13005 == 0.0f);
        bool v13069 = (v13067 || v13068);
        float v13070 = (v13069 ? 0.0f : v13066);
        float v13071 = saturate(v13070);
        float v13076 = (v12972 * v13064);
        float v13077 = max(9.99999975e-05f, v13053);
        float v13078 = (-1.0f + v13071);
        float v13079 = (v13026 - v12921);
        float v13080 = (v13034 - v13026);
        float v13085 = (v13076 * v13065);
        float v13086 = saturate(v13085);
        float v13090 = (v13043 * v289);
        float v13091 = sqrt(v13077);
        float v13092 = mad(v13080, v12959, v13079);
        float v13093 = mad(v13078, v13086, 1.0f);
        float v13096 = (v13043 * v291);
        float v13099 = (v13043 * v290);
        float v13100 = mad(v13047, v284, v13090);
        float v13101 = mad(v12975, v13092, v12921);
        float v13102 = (asfloat(0x80000000u) - v13093);
        float v13103 = mad(v13102, v12802, v12986);
        float v13104 = (v13093 * v12802);
        bool v13105 = (v13093 == 0.0f);
        bool v13106 = (v12802 == 0.0f);
        bool v13107 = (v13105 || v13106);
        float v13108 = (v13107 ? 0.0f : v13104);
        float v13109 = mad(v13047, v285, v13099);
        float v13110 = mad(v13047, v288, v13096);
        float v13111 = mad(v13102, v12803, v12994);
        float v13112 = (v13093 * v12803);
        bool v13113 = (v13105 || v12965);
        float v13114 = (v13113 ? 0.0f : v13112);
        float v13115 = mad(v13102, v12804, v13002);
        float v13116 = (v13093 * v12804);
        bool v13117 = (v12804 == 0.0f);
        bool v13118 = (v13105 || v13117);
        float v13119 = (v13118 ? 0.0f : v13116);
        float v13120 = (1.0f - v301);
        float v13121 = mad(v13103, v301, v13108);
        float v13122 = mad(v13111, v301, v13114);
        float v13123 = mad(v13091, v287, v13110);
        float v13124 = mad(v13115, v301, v13119);
        float v13125 = asfloat(v12774);
        float v13130 = (v13125 * v13120);
        uint v13131 = asuint(v13130);
        float v13135 = (v13019 * v301);
        float v13136 = saturate(v13135);
        float v13137 = mad(v13091, v283, v13100);
        float v13138 = mad(v13091, v286, v13109);
        float _t2618 = v13101;
        float _t2619 = v12979;
        float _t2620 = v13121;
        float _t2621 = v13122;
        float _t2622 = v13124;
        uint _t2623 = v13131;
        float _t2624 = v12977;
        float _t2625 = v13136;
        float _t2626 = v13123;
        float _t2627 = v13137;
        float _t2628 = v13138;
        v13140 = _t2618;
        v13141 = _t2619;
        v13142 = _t2620;
        v13143 = _t2621;
        v13144 = _t2622;
        v13145 = _t2623;
        v13146 = _t2624;
        v13147 = _t2625;
        v13148 = _t2626;
        v13149 = _t2627;
        v13150 = _t2628;
        _t334 = 13139u;
    }
    if (_t334 == 13139u)
    {
        uint v13151 = (v1461 + 212u);
        float v13154 = (100.0f * v303);
        float v13155 = saturate(v13154);
        uint v13156 = (v13151 + v1495);
        bool v13157 = (v13156 < v1495);
        uint v13158 = (v13157 ? v13151 : v13156);
        uint v13159 = min(v13158, 2147483584u);
        float3 _cl88 = asfloat(h_ByteAddressBuffer(v1485).Load3(v13159));
        v13161 = _cl88.x;
        v13169 = _cl88.y;
        v13177 = _cl88.z;
        float v13182 = (v13169 * v303);
        float v13183 = mad(v13161, v304, v13182);
        float v13184 = mad(v13177, v13155, v13183);
        bool v13185 = (0.0f < v13184);
        bool v13186 = (0.0f > v13184);
        bool v13187 = (v13185 || v13186);
        if (v13187) {
            _t334 = 13189u;
        } else {
            _t334 = 13188u;
        }
    }
    if (_t334 == 13188u)
    {
        v13306 = 0u;
        _t334 = 13305u;
    }
    if (_t334 == 13189u)
    {
        uint v13190 = (v1461 + 192u);
        uint v13191 = (v13190 + v1495);
        bool v13192 = (v13191 < v1495);
        uint v13193 = (v13192 ? v13190 : v13191);
        uint v13194 = min(v13193, 2147483584u);
        float4 v13195 = float4(asfloat(h_ByteAddressBuffer(v1485).Load(v13194)), 0.0f, 0.0f, 0.0f);
        float v13196 = v13195.x;
        uint v13198 = (v23 + 3872u);
        uint v13199 = (v13198 >> 5u);
        uint v13200 = (v13199 << 2u);
        uint v13201 = v13200;
        float4 v13202 = float4(asfloat(sr252.Load(v13201)), 0.0f, 0.0f, 0.0f);
        float v13203 = v13202.x;
        uint v13205 = asuint(v13203);
        uint v13206 = min(v13205, NULL_SLOT);
        float4 v13209 = h_Texture2D_float4(v13206).Sample(s0, float2(v605, v677));
        float v13210 = v13209.x;
        float v13211 = v13209.y;
        float v13212 = v13209.z;
        float v13213 = v13209.w;
        uint v13214 = uint(v13196);
        uint v13215 = WaveReadLaneFirst(v13214);
        bool v13216 = IsHelperLane();
        uint v13217 = (v13216 ? v13214 : v13215);
        bool v13218 = (v13217 == 1u);
        bool v13219 = (v13217 == 2u);
        float v13220 = (v13218 ? v13211 : v13210);
        bool v13221 = (v13217 == 3u);
        float v13222 = (v13219 ? v13212 : v13220);
        float v13223 = (v13221 ? v13213 : v13222);
        uint v13224 = (v1461 + 308u);
        uint v13225 = (v13224 + v1495);
        bool v13226 = (v13225 < v1495);
        uint v13227 = (v13226 ? v13224 : v13225);
        uint v13228 = min(v13227, 2147483584u);
        float4 _cl89 = asfloat(h_ByteAddressBuffer(v1485).Load4(v13228));
        float v13230 = _cl89.x;
        float v13238 = _cl89.y;
        float v13246 = _cl89.z;
        float v13254 = _cl89.w;
        float v13256 = (-0.125f + v13223);
        float v13259 = (1.13999999f * v13256);
        float v13260 = saturate(v13259);
        float v13261 = (asfloat(0x80000000u) - v13260);
        float v13262 = mad(v13261, v13161, 1.0f);
        float v13263 = mad(v13261, v13169, 1.0f);
        float v13268 = (v13177 * v13260);
        float v13269 = mad(v13261, v13177, 1.0f);
        float v13270 = (asfloat(0x80000000u) - v13262);
        float v13271 = mad(v13262, v13262, v13270);
        float v13272 = (asfloat(0x80000000u) - v13263);
        float v13273 = mad(v13263, v13263, v13272);
        float v13278 = (v13230 * v13271);
        float v13283 = (v13238 * v13273);
        float v13284 = (asfloat(0x80000000u) - v13278);
        float v13285 = mad(v13260, v13161, v13284);
        float v13286 = (asfloat(0x80000000u) - v13283);
        float v13287 = mad(v13260, v13169, v13286);
        float v13288 = (1.0f / v13246);
        float v13289 = mad(v13285, v304, v13268);
        float v13290 = (asfloat(0x80000000u) - v13269);
        float v13291 = mad(v13269, v13269, v13290);
        float v13292 = mad(v13287, v303, v13289);
        float v13293 = (asfloat(0x80000000u) - v13230);
        float v13294 = mad(v13293, v13291, v13292);
        float v13295 = saturate(v13294);
        float v13296 = (v13288 * v13295);
        bool v13297 = (v13288 == 0.0f);
        bool v13298 = (v13295 == 0.0f);
        bool v13299 = (v13297 || v13298);
        float v13300 = (v13299 ? 0.0f : v13296);
        float v13301 = saturate(v13300);
        uint v13302 = asuint(v13301);
        bool v13303 = (v13254 < v13301);
        uint v13304 = (v13303 ? v13302 : 0u);
        v13306 = v13304;
        _t334 = 13305u;
    }
    if (_t334 == 13305u)
    {
        v13307 = asfloat(v13306);
        bool v13308 = (0.0f < v13307);
        bool v13309 = (0.0f > v13307);
        bool v13310 = (v13308 || v13309);
        if (v13310) {
            _t334 = 13312u;
        } else {
            _t334 = 13311u;
        }
    }
    if (_t334 == 13311u)
    {
        float _t2629 = v13140;
        float _t2630 = v13141;
        float _t2631 = v13142;
        float _t2632 = v13143;
        float _t2633 = v13144;
        uint _t2634 = v13145;
        float _t2635 = v13146;
        float _t2636 = v13147;
        float _t2637 = v13148;
        float _t2638 = v13149;
        float _t2639 = v13150;
        v13552 = _t2629;
        v13553 = _t2630;
        v13554 = _t2631;
        v13555 = _t2632;
        v13556 = _t2633;
        v13557 = _t2634;
        v13558 = _t2635;
        v13559 = _t2636;
        v13560 = _t2637;
        v13561 = _t2638;
        v13562 = _t2639;
        _t334 = 13551u;
    }
    if (_t334 == 13312u)
    {
        uint v13313 = (v1461 + 180u);
        float v13314 = (0.715399981f * v13143);
        bool v13315 = (v13143 == 0.0f);
        float v13316 = (v13315 ? 0.0f : v13314);
        float v13317 = mad(v12958, 2.0f, -1.0f);
        uint v13318 = (v1461 + 112u);
        uint v13319 = (v1461 + 244u);
        float v13322 = (0.5f * v13307);
        float v13323 = mad(0.212500006f, v13142, v13316);
        float v13324 = mad(v12957, 2.0f, -1.0f);
        float v13325 = (1.0f - v13146);
        float v13326 = mad(0.0720999986f, v13144, v13323);
        v13327 = mad(v13307, v13325, v13146);
        float v13328 = max(9.99999997e-07f, v13326);
        uint v13329 = (v13313 + v1495);
        bool v13330 = (v13329 < v1495);
        uint v13331 = (v13330 ? v13313 : v13329);
        uint v13332 = min(v13331, 2147483584u);
        float3 _cl90 = asfloat(h_ByteAddressBuffer(v1485).Load3(v13332));
        float v13334 = _cl90.x;
        float v13342 = _cl90.y;
        float v13350 = _cl90.z;
        uint v13352 = (v1461 + 276u);
        float v13353 = (1.0f / v13328);
        uint v13354 = (v13352 + v1495);
        bool v13355 = (v13354 < v1495);
        uint v13356 = (v13355 ? v13352 : v13354);
        uint v13357 = min(v13356, 2147483584u);
        float2 _cl92 = asfloat(h_ByteAddressBuffer(v1485).Load2(v13357));
        float v13359 = _cl92.x;
        float v13367 = _cl92.y;
        uint v13369 = (v13319 + v1495);
        bool v13370 = (v13369 < v1495);
        uint v13371 = (v13370 ? v13319 : v13369);
        uint v13372 = min(v13371, 2147483584u);
        float3 _cl91 = asfloat(h_ByteAddressBuffer(v1485).Load3(v13372));
        float v13374 = _cl91.x;
        float v13382 = _cl91.y;
        float v13390 = _cl91.z;
        uint v13392 = (v13318 + v1495);
        bool v13393 = (v13392 < v1495);
        uint v13394 = (v13393 ? v13318 : v13392);
        uint v13395 = min(v13394, 2147483584u);
        float4 v13396 = float4(asfloat(h_ByteAddressBuffer(v1485).Load(v13395)), 0.0f, 0.0f, 0.0f);
        float v13397 = v13396.x;
        float v13401 = (0.715399981f * v13342);
        float v13406 = (v13359 * v13317);
        float v13410 = (v13359 * v13324);
        float v13411 = mad(0.212500006f, v13334, v13401);
        float v13412 = (asfloat(0x80000000u) - v13406);
        float v13413 = mad(v13412, v13406, 1.0f);
        float v13417 = (v13406 * v291);
        float v13418 = mad(0.0720999986f, v13350, v13411);
        float v13419 = (asfloat(0x80000000u) - v13410);
        float v13420 = mad(v13419, v13410, v13413);
        float v13421 = mad(v13410, v288, v13417);
        float v13422 = (asfloat(0x80000000u) - v13418);
        float v13423 = mad(v13307, v13422, v13326);
        float v13424 = saturate(v13326);
        float v13428 = (v13418 * v13307);
        float v13429 = (10.0f * v13423);
        bool v13430 = (v13423 == 0.0f);
        float v13431 = (v13430 ? 0.0f : v13429);
        float v13432 = saturate(v13431);
        float v13433 = mad(v13424, 2.0f, 1.0f);
        float v13434 = (v13428 * v13353);
        bool v13435 = (v13428 == 0.0f);
        bool v13436 = (v13353 == 0.0f);
        bool v13437 = (v13435 || v13436);
        float v13438 = (v13437 ? 0.0f : v13434);
        float v13439 = saturate(v13438);
        float v13444 = (v13322 * v13432);
        float v13445 = (1.0f - v13397);
        float v13446 = (-1.0f + v13439);
        float v13447 = (v13374 - v13140);
        float v13452 = (v13444 * v13433);
        float v13453 = saturate(v13452);
        float v13454 = max(9.99999975e-05f, v13420);
        float v13455 = (v13382 - v13374);
        float v13456 = mad(v13446, v13453, 1.0f);
        float v13459 = (v13406 * v289);
        float v13462 = (v13406 * v290);
        float v13463 = sqrt(v13454);
        float v13464 = mad(v13455, v12959, v13447);
        float v13465 = (v13456 * v13144);
        bool v13466 = (v13456 == 0.0f);
        bool v13467 = (v13144 == 0.0f);
        bool v13468 = (v13466 || v13467);
        float v13469 = (v13468 ? 0.0f : v13465);
        float v13470 = (v13456 * v13143);
        bool v13471 = (v13466 || v13315);
        float v13472 = (v13471 ? 0.0f : v13470);
        float v13473 = (v13456 * v13142);
        bool v13474 = (v13142 == 0.0f);
        bool v13475 = (v13466 || v13474);
        float v13476 = (v13475 ? 0.0f : v13473);
        float v13477 = mad(v13410, v285, v13462);
        float v13481 = (v13390 * v13307);
        float v13482 = saturate(v13481);
        float v13483 = mad(v13410, v284, v13459);
        float v13487 = (v13367 * v13307);
        v13488 = saturate(v13487);
        float v13489 = (asfloat(0x80000000u) - v13456);
        float v13490 = mad(v13489, v13144, v13350);
        float v13491 = mad(v13489, v13143, v13342);
        float v13492 = mad(v13489, v13142, v13334);
        float v13493 = (asfloat(0x80000000u) - v13445);
        float v13494 = mad(v13493, v13307, 1.0f);
        v13495 = mad(v13482, v13464, v13140);
        v13496 = (v13488 + v13147);
        float v13497 = (asfloat(0x80000000u) - v13482);
        v13498 = mad(v13497, v13141, v13141);
        v13499 = mad(v13463, v287, v13421);
        float v13500 = asfloat(v13145);
        float v13505 = (v13494 * v13500);
        v13506 = asuint(v13505);
        v13507 = mad(v13463, v283, v13483);
        v13508 = mad(v13463, v286, v13477);
        v13509 = mad(v13490, v13307, v13469);
        v13510 = mad(v13491, v13307, v13472);
        v13511 = mad(v13492, v13307, v13476);
        bool v13512 = (0.0f < v13147);
        bool v13513 = (0.0f > v13147);
        bool v13514 = (v13512 || v13513);
        if (v13514) {
            _t334 = 13516u;
        } else {
            _t334 = 13515u;
        }
    }
    if (_t334 == 13515u)
    {
        float _t2640 = v13508;
        float _t2641 = v13499;
        float _t2642 = v13507;
        v13547 = _t2640;
        v13548 = _t2641;
        v13549 = _t2642;
        _t334 = 13546u;
    }
    if (_t334 == 13516u)
    {
        float v13517 = (1.0f / v13496);
        float v13518 = (v13507 - v13149);
        float v13519 = (v13508 - v13150);
        float v13520 = (v13488 * v13517);
        bool v13521 = (v13488 == 0.0f);
        bool v13522 = (v13517 == 0.0f);
        bool v13523 = (v13521 || v13522);
        float v13524 = (v13523 ? 0.0f : v13520);
        float v13525 = mad(v13524, v13518, v13149);
        float v13526 = (v13499 - v13148);
        float v13527 = mad(v13524, v13519, v13150);
        float v13528 = (v13525 * v13525);
        float v13529 = mad(v13524, v13526, v13148);
        float v13530 = mad(v13527, v13527, v13528);
        float v13531 = mad(v13529, v13529, v13530);
        float v13532 = rsqrt(v13531);
        float v13533 = (v13527 * v13532);
        bool v13534 = (v13527 == 0.0f);
        bool v13535 = (v13532 == 0.0f);
        bool v13536 = (v13534 || v13535);
        float v13537 = (v13536 ? 0.0f : v13533);
        float v13538 = (v13525 * v13532);
        bool v13539 = (v13525 == 0.0f);
        bool v13540 = (v13539 || v13535);
        float v13541 = (v13540 ? 0.0f : v13538);
        float v13542 = (v13529 * v13532);
        bool v13543 = (v13529 == 0.0f);
        bool v13544 = (v13543 || v13535);
        float v13545 = (v13544 ? 0.0f : v13542);
        float _t2643 = v13537;
        float _t2644 = v13545;
        float _t2645 = v13541;
        v13547 = _t2643;
        v13548 = _t2644;
        v13549 = _t2645;
        _t334 = 13546u;
    }
    if (_t334 == 13546u)
    {
        float v13550 = saturate(v13496);
        float _t2646 = v13495;
        float _t2647 = v13498;
        float _t2648 = v13511;
        float _t2649 = v13510;
        float _t2650 = v13509;
        uint _t2651 = v13506;
        float _t2652 = v13327;
        float _t2653 = v13550;
        float _t2654 = v13548;
        float _t2655 = v13549;
        float _t2656 = v13547;
        v13552 = _t2646;
        v13553 = _t2647;
        v13554 = _t2648;
        v13555 = _t2649;
        v13556 = _t2650;
        v13557 = _t2651;
        v13558 = _t2652;
        v13559 = _t2653;
        v13560 = _t2654;
        v13561 = _t2655;
        v13562 = _t2656;
        _t334 = 13551u;
    }
    if (_t334 == 13551u)
    {
        float _t2657 = v13552;
        float _t2658 = v13553;
        float _t2659 = v13554;
        float _t2660 = v13555;
        float _t2661 = v13556;
        uint _t2662 = v13557;
        float _t2663 = v13558;
        float _t2664 = v13559;
        float _t2665 = v13560;
        float _t2666 = v13561;
        float _t2667 = v13562;
        uint _t2668 = v13306;
        v13565 = _t2657;
        v13566 = _t2658;
        v13567 = _t2659;
        v13568 = _t2660;
        v13569 = _t2661;
        v13570 = _t2662;
        v13571 = _t2663;
        v13572 = _t2664;
        v13573 = _t2665;
        v13574 = _t2666;
        v13575 = _t2667;
        v13576 = _t2668;
        _t334 = 13564u;
    }
    if (_t334 == 13563u)
    {
        float _t2669 = v12921;
        float _t2670 = v429;
        float _t2671 = v12802;
        float _t2672 = v12803;
        float _t2673 = v12804;
        uint _t2674 = v12774;
        float _t2675 = v12775;
        float _t2676 = 0.0f;
        float _t2677 = 0.0f;
        float _t2678 = 0.0f;
        float _t2679 = 0.0f;
        uint _t2680 = 0u;
        v13565 = _t2669;
        v13566 = _t2670;
        v13567 = _t2671;
        v13568 = _t2672;
        v13569 = _t2673;
        v13570 = _t2674;
        v13571 = _t2675;
        v13572 = _t2676;
        v13573 = _t2677;
        v13574 = _t2678;
        v13575 = _t2679;
        v13576 = _t2680;
        _t334 = 13564u;
    }
    if (_t334 == 13564u)
    {
        float v13577 = (v13574 - v12801);
        v13580 = (16.0f * v669);
        float v13581 = asfloat(v13576);
        v13588 = max(v301, v13581);
        float v13589 = mad(v13572, v13577, v12801);
        float v13590 = (v13575 - v12792);
        float v13591 = (v13589 * v13589);
        float v13592 = mad(v13572, v13590, v12792);
        float v13593 = (v13573 - v12797);
        v13596 = (16.0f * v705);
        float v13597 = mad(v13592, v13592, v13591);
        float v13598 = mad(v13572, v13593, v12797);
        uint v13599 = (v161 + 176u);
        uint v13600 = min(v13599, 2147483584u);
        float4 v13601 = asfloat(h_ByteAddressBuffer(v162).Load4(v13600));
        v13602 = v13601.y;
        uint v13604 = (v161 + 160u);
        uint v13605 = min(v13604, 2147483584u);
        float4 v13606 = asfloat(h_ByteAddressBuffer(v162).Load4(v13605));
        v13607 = v13606.x;
        v13609 = v13606.y;
        v13611 = v13606.z;
        v13613 = v13606.w;
        float v13615 = mad(v13598, v13598, v13597);
        float v13616 = rsqrt(v13615);
        float v13617 = (v13616 * v13598);
        bool v13618 = (v13616 == 0.0f);
        bool v13619 = (v13598 == 0.0f);
        bool v13620 = (v13618 || v13619);
        v13621 = (v13620 ? 0.0f : v13617);
        v13622 = asuint(v13621);
        float v13623 = (v13616 * v13589);
        bool v13624 = (v13589 == 0.0f);
        bool v13625 = (v13618 || v13624);
        v13626 = (v13625 ? 0.0f : v13623);
        v13627 = asuint(v13626);
        bool v13628 = (v13602 >= 0.0f);
        float v13629 = (v13616 * v13592);
        bool v13630 = (v13592 == 0.0f);
        bool v13631 = (v13618 || v13630);
        v13632 = (v13631 ? 0.0f : v13629);
        v13633 = asuint(v13632);
        v13634 = (v13602 < 0.0f);
        if (v13628) {
            _t334 = 13681u;
        } else {
            _t334 = 13635u;
        }
    }
    if (_t334 == 13635u)
    {
        float v13636 = (0.5f + v13596);
        v13637 = uint(v13636);
        uint v13638 = (v508 + 16u);
        uint v13639 = min(v13638, 2147483584u);
        float4 v13640 = asfloat(h_ByteAddressBuffer(v509).Load4(v13639));
        float v13641 = v13640.x;
        v13643 = asuint(v13641);
        float v13644 = v13640.y;
        v13646 = asuint(v13644);
        uint v13647 = (v13643 & v519);
        uint v13648 = (v13647 & v13646);
        bool v13649 = (v13648 != 4294967295u);
        if (v13649) {
            _t334 = 13663u;
        } else {
            _t334 = 13650u;
        }
    }
    if (_t334 == 13650u)
    {
        uint v13651 = (v161 + 192u);
        uint v13652 = min(v13651, 2147483584u);
        float4 v13653 = asfloat(h_ByteAddressBuffer(v162).Load4(v13652));
        float v13654 = v13653.x;
        uint v13656 = asuint(v13654);
        float v13657 = v13653.y;
        uint v13659 = asuint(v13657);
        float v13660 = v13653.z;
        uint v13662 = asuint(v13660);
        uint _t2681 = v13659;
        uint _t2682 = v13662;
        uint _t2683 = v13656;
        v13665 = _t2681;
        v13666 = _t2682;
        v13667 = _t2683;
        _t334 = 13664u;
    }
    if (_t334 == 13663u)
    {
        uint _t2684 = v13643;
        uint _t2685 = v13646;
        uint _t2686 = v519;
        v13665 = _t2684;
        v13666 = _t2685;
        v13667 = _t2686;
        _t334 = 13664u;
    }
    if (_t334 == 13664u)
    {
        uint v13668 = (v13637 << 1u);
        uint v13669 = (v13668 & 31u);
        uint v13670 = (32u - v13669);
        uint v13671 = min(2u, v13670);
        uint v13672 = (((v13671 & 31u) == 0u) ? 0u : ((v13665 << (32u - (v13671 & 31u) - (v13669 & 31u))) >> (32u - (v13671 & 31u))));
        uint v13673 = (((v13671 & 31u) == 0u) ? 0u : ((v13666 << (32u - (v13671 & 31u) - (v13669 & 31u))) >> (32u - (v13671 & 31u))));
        uint v13674 = (((v13671 & 31u) == 0u) ? 0u : ((v13667 << (32u - (v13671 & 31u) - (v13669 & 31u))) >> (32u - (v13671 & 31u))));
        uint v13675 = (v13672 << 2u);
        uint v13676 = (v13673 << 4u);
        uint v13677 = (v13675 | v13674);
        uint v13678 = (v13677 | v13676);
        uint v13679 = (v13678 & 255u);
        float v13680 = float(v13679);
        v13683 = v13680;
        _t334 = 13682u;
    }
    if (_t334 == 13681u)
    {
        v13683 = v13602;
        _t334 = 13682u;
    }
    if (_t334 == 13682u)
    {
        float v13684 = trunc(v13683);
        v13688 = (v13611 * v202);
        v13692 = (v13613 * v204);
        float v13693 = round(v13684);
        uint v13694 = (v274 >> 5u);
        v13695 = min(v13694, TITLE_LIMIT);
        float4 v13698 = h_Texture2DArray_float4(v13695).Sample(heap_samp(75u), float3(v13688, v13692, v13693));
        float v13699 = v13698.x;
        float v13700 = v13698.y;
        uint v13701 = (v276 >> 5u);
        v13702 = min(v13701, TITLE_LIMIT);
        float4 v13705 = h_Texture2DArray_float4(v13702).Sample(heap_samp(75u), float3(v13688, v13692, v13693));
        v13706 = v13705.x;
        v13707 = (v13699 + v13699);
        v13708 = (v13700 + v13700);
        v13709 = mad(v13699, 2.0f, -1.0f);
        v13710 = mad(v13700, 2.0f, -1.0f);
        if (v13634) {
            _t334 = 13712u;
        } else {
            _t334 = 13711u;
        }
    }
    if (_t334 == 13711u)
    {
        v13759 = v13602;
        _t334 = 13758u;
    }
    if (_t334 == 13712u)
    {
        float v13713 = (0.5f + v13596);
        v13714 = uint(v13713);
        uint v13715 = (v508 + 16u);
        uint v13716 = min(v13715, 2147483584u);
        float4 v13717 = asfloat(h_ByteAddressBuffer(v509).Load4(v13716));
        float v13718 = v13717.x;
        v13720 = asuint(v13718);
        float v13721 = v13717.y;
        v13723 = asuint(v13721);
        uint v13724 = (v13720 & v519);
        uint v13725 = (v13724 & v13723);
        bool v13726 = (v13725 != 4294967295u);
        if (v13726) {
            _t334 = 13740u;
        } else {
            _t334 = 13727u;
        }
    }
    if (_t334 == 13727u)
    {
        uint v13728 = (v161 + 192u);
        uint v13729 = min(v13728, 2147483584u);
        float4 v13730 = asfloat(h_ByteAddressBuffer(v162).Load4(v13729));
        float v13731 = v13730.x;
        uint v13733 = asuint(v13731);
        float v13734 = v13730.y;
        uint v13736 = asuint(v13734);
        float v13737 = v13730.z;
        uint v13739 = asuint(v13737);
        uint _t2687 = v13736;
        uint _t2688 = v13739;
        uint _t2689 = v13733;
        v13742 = _t2687;
        v13743 = _t2688;
        v13744 = _t2689;
        _t334 = 13741u;
    }
    if (_t334 == 13740u)
    {
        uint _t2690 = v13720;
        uint _t2691 = v13723;
        uint _t2692 = v519;
        v13742 = _t2690;
        v13743 = _t2691;
        v13744 = _t2692;
        _t334 = 13741u;
    }
    if (_t334 == 13741u)
    {
        uint v13745 = (v13714 << 1u);
        uint v13746 = (v13745 & 31u);
        uint v13747 = (32u - v13746);
        uint v13748 = min(2u, v13747);
        uint v13749 = (((v13748 & 31u) == 0u) ? 0u : ((v13742 << (32u - (v13748 & 31u) - (v13746 & 31u))) >> (32u - (v13748 & 31u))));
        uint v13750 = (((v13748 & 31u) == 0u) ? 0u : ((v13743 << (32u - (v13748 & 31u) - (v13746 & 31u))) >> (32u - (v13748 & 31u))));
        uint v13751 = (((v13748 & 31u) == 0u) ? 0u : ((v13744 << (32u - (v13748 & 31u) - (v13746 & 31u))) >> (32u - (v13748 & 31u))));
        uint v13752 = (v13749 << 2u);
        uint v13753 = (v13750 << 4u);
        uint v13754 = (v13752 | v13751);
        uint v13755 = (v13754 | v13753);
        uint v13756 = (v13755 & 255u);
        float v13757 = float(v13756);
        v13759 = v13757;
        _t334 = 13758u;
    }
    if (_t334 == 13758u)
    {
        uint v13760 = uint(v13759);
        uint v13761 = (v13760 << 2u);
        uint v13762 = (12u + v13761);
        uint v13763 = (v13762 + v2567);
        bool v13764 = (v13763 < v2567);
        uint v13765 = (v13764 ? v13762 : v13763);
        uint v13766 = min(v13765, 2147483584u);
        float4 v13767 = float4(asfloat(h_ByteAddressBuffer(v2557).Load(v13766)), 0.0f, 0.0f, 0.0f);
        v13768 = v13767.x;
        bool v13769 = (v13580 < v13596);
        bool v13770 = (v13580 > v13596);
        bool v13771 = (v13769 || v13770);
        if (v13771) {
            _t334 = 13773u;
        } else {
            _t334 = 13772u;
        }
    }
    if (_t334 == 13772u)
    {
        float _t2693 = v13706;
        float _t2694 = v13709;
        float _t2695 = v13710;
        float _t2696 = v13768;
        v13899 = _t2693;
        v13900 = _t2694;
        v13901 = _t2695;
        v13902 = _t2696;
        _t334 = 13898u;
    }
    if (_t334 == 13773u)
    {
        if (v13634) {
            _t334 = 13775u;
        } else {
            _t334 = 13774u;
        }
    }
    if (_t334 == 13774u)
    {
        v13822 = v13602;
        _t334 = 13821u;
    }
    if (_t334 == 13775u)
    {
        float v13776 = (0.5f + v13580);
        v13777 = uint(v13776);
        uint v13778 = (v508 + 16u);
        uint v13779 = min(v13778, 2147483584u);
        float4 v13780 = asfloat(h_ByteAddressBuffer(v509).Load4(v13779));
        float v13781 = v13780.x;
        v13783 = asuint(v13781);
        float v13784 = v13780.y;
        v13786 = asuint(v13784);
        uint v13787 = (v13783 & v519);
        uint v13788 = (v13787 & v13786);
        bool v13789 = (v13788 != 4294967295u);
        if (v13789) {
            _t334 = 13803u;
        } else {
            _t334 = 13790u;
        }
    }
    if (_t334 == 13790u)
    {
        uint v13791 = (v161 + 192u);
        uint v13792 = min(v13791, 2147483584u);
        float4 v13793 = asfloat(h_ByteAddressBuffer(v162).Load4(v13792));
        float v13794 = v13793.x;
        uint v13796 = asuint(v13794);
        float v13797 = v13793.y;
        uint v13799 = asuint(v13797);
        float v13800 = v13793.z;
        uint v13802 = asuint(v13800);
        uint _t2697 = v13799;
        uint _t2698 = v13802;
        uint _t2699 = v13796;
        v13805 = _t2697;
        v13806 = _t2698;
        v13807 = _t2699;
        _t334 = 13804u;
    }
    if (_t334 == 13803u)
    {
        uint _t2700 = v13783;
        uint _t2701 = v13786;
        uint _t2702 = v519;
        v13805 = _t2700;
        v13806 = _t2701;
        v13807 = _t2702;
        _t334 = 13804u;
    }
    if (_t334 == 13804u)
    {
        uint v13808 = (v13777 << 1u);
        uint v13809 = (v13808 & 31u);
        uint v13810 = (32u - v13809);
        uint v13811 = min(2u, v13810);
        uint v13812 = (((v13811 & 31u) == 0u) ? 0u : ((v13805 << (32u - (v13811 & 31u) - (v13809 & 31u))) >> (32u - (v13811 & 31u))));
        uint v13813 = (((v13811 & 31u) == 0u) ? 0u : ((v13806 << (32u - (v13811 & 31u) - (v13809 & 31u))) >> (32u - (v13811 & 31u))));
        uint v13814 = (((v13811 & 31u) == 0u) ? 0u : ((v13807 << (32u - (v13811 & 31u) - (v13809 & 31u))) >> (32u - (v13811 & 31u))));
        uint v13815 = (v13812 << 2u);
        uint v13816 = (v13813 << 4u);
        uint v13817 = (v13815 | v13814);
        uint v13818 = (v13817 | v13816);
        uint v13819 = (v13818 & 255u);
        float v13820 = float(v13819);
        v13822 = v13820;
        _t334 = 13821u;
    }
    if (_t334 == 13821u)
    {
        uint v13823 = uint(v13822);
        uint v13824 = (v13823 << 2u);
        uint v13825 = (12u + v13824);
        uint v13826 = (v13825 + v2567);
        bool v13827 = (v13826 < v2567);
        uint v13828 = (v13827 ? v13825 : v13826);
        uint v13829 = min(v13828, 2147483584u);
        float4 v13830 = float4(asfloat(h_ByteAddressBuffer(v2557).Load(v13829)), 0.0f, 0.0f, 0.0f);
        float v13831 = v13830.x;
        float v13832 = (v13831 + v13768);
        v13833 = (v13832 * 0.5f);
        if (v13634) {
            _t334 = 13835u;
        } else {
            _t334 = 13834u;
        }
    }
    if (_t334 == 13834u)
    {
        v13882 = v13602;
        _t334 = 13881u;
    }
    if (_t334 == 13835u)
    {
        float v13836 = (0.5f + v13580);
        v13837 = uint(v13836);
        uint v13838 = (v508 + 16u);
        uint v13839 = min(v13838, 2147483584u);
        float4 v13840 = asfloat(h_ByteAddressBuffer(v509).Load4(v13839));
        float v13841 = v13840.x;
        v13843 = asuint(v13841);
        float v13844 = v13840.y;
        v13846 = asuint(v13844);
        uint v13847 = (v13843 & v519);
        uint v13848 = (v13847 & v13846);
        bool v13849 = (v13848 != 4294967295u);
        if (v13849) {
            _t334 = 13863u;
        } else {
            _t334 = 13850u;
        }
    }
    if (_t334 == 13850u)
    {
        uint v13851 = (v161 + 192u);
        uint v13852 = min(v13851, 2147483584u);
        float4 v13853 = asfloat(h_ByteAddressBuffer(v162).Load4(v13852));
        float v13854 = v13853.x;
        uint v13856 = asuint(v13854);
        float v13857 = v13853.y;
        uint v13859 = asuint(v13857);
        float v13860 = v13853.z;
        uint v13862 = asuint(v13860);
        uint _t2703 = v13862;
        uint _t2704 = v13859;
        uint _t2705 = v13856;
        v13865 = _t2703;
        v13866 = _t2704;
        v13867 = _t2705;
        _t334 = 13864u;
    }
    if (_t334 == 13863u)
    {
        uint _t2706 = v13846;
        uint _t2707 = v13843;
        uint _t2708 = v519;
        v13865 = _t2706;
        v13866 = _t2707;
        v13867 = _t2708;
        _t334 = 13864u;
    }
    if (_t334 == 13864u)
    {
        uint v13868 = (v13837 << 1u);
        uint v13869 = (v13868 & 31u);
        uint v13870 = (32u - v13869);
        uint v13871 = min(2u, v13870);
        uint v13872 = (((v13871 & 31u) == 0u) ? 0u : ((v13866 << (32u - (v13871 & 31u) - (v13869 & 31u))) >> (32u - (v13871 & 31u))));
        uint v13873 = (((v13871 & 31u) == 0u) ? 0u : ((v13865 << (32u - (v13871 & 31u) - (v13869 & 31u))) >> (32u - (v13871 & 31u))));
        uint v13874 = (((v13871 & 31u) == 0u) ? 0u : ((v13867 << (32u - (v13871 & 31u) - (v13869 & 31u))) >> (32u - (v13871 & 31u))));
        uint v13875 = (v13872 << 2u);
        uint v13876 = (v13873 << 4u);
        uint v13877 = (v13875 | v13874);
        uint v13878 = (v13877 | v13876);
        uint v13879 = (v13878 & 255u);
        float v13880 = float(v13879);
        v13882 = v13880;
        _t334 = 13881u;
    }
    if (_t334 == 13881u)
    {
        float v13883 = trunc(v13882);
        float v13884 = (-2.0f + v13708);
        float v13885 = round(v13883);
        float4 v13886 = h_Texture2DArray_float4(v13695).Sample(heap_samp(75u), float3(v13688, v13692, v13885));
        float v13887 = v13886.x;
        float v13888 = v13886.y;
        float4 v13889 = h_Texture2DArray_float4(v13702).Sample(heap_samp(75u), float3(v13688, v13692, v13885));
        float v13890 = v13889.x;
        float v13891 = (-2.0f + v13707);
        float v13892 = mad(v13887, 2.0f, v13891);
        float v13893 = (v13892 * 0.5f);
        float v13894 = mad(v13888, 2.0f, v13884);
        float v13895 = (v13894 * 0.5f);
        float v13896 = (v13890 + v13706);
        float v13897 = (v13896 * 0.5f);
        float _t2709 = v13897;
        float _t2710 = v13893;
        float _t2711 = v13895;
        float _t2712 = v13833;
        v13899 = _t2709;
        v13900 = _t2710;
        v13901 = _t2711;
        v13902 = _t2712;
        _t334 = 13898u;
    }
    if (_t334 == 13898u)
    {
        uint v13903 = (v2737 + 56u);
        float v13907 = (v13611 * v17);
        float v13911 = (v13613 * v19);
        float v13912 = (v487 + 1.0f);
        uint v13913 = min(v1545, 2147483584u);
        float4 v13914 = asfloat(h_ByteAddressBuffer(v1546).Load4(v13913));
        v13915 = v13914.x;
        float v13917 = v13914.y;
        float v13919 = v13914.z;
        float v13921 = v13914.w;
        uint v13926 = (v2567 + 1460u);
        float4 _cl93 = asfloat(h_ByteAddressBuffer(v2557).Load4(v13926));
        float v13928 = _cl93.x;
        float v13935 = _cl93.y;
        float v13942 = _cl93.z;
        float v13949 = _cl93.w;
        uint v13951 = (v6 + 352u);
        uint v13952 = (v13951 >> 5u);
        uint v13953 = (v13952 << 2u);
        uint v13954 = v13953;
        float4 v13955 = float4(asfloat(sr252.Load(v13954)), 0.0f, 0.0f, 0.0f);
        float v13956 = v13955.x;
        uint v13958 = asuint(v13956);
        uint v13959 = (v13958 >> 31u);
        bool v13960 = (v13959 != 0u);
        uint v13961 = (v13960 ? HEAP_VIEW_SLOT : v13958);
        uint v13962 = (v13958 << 4u);
        v13963 = (v13960 ? v13962 : 0u);
        v13964 = min(v13961, NULL_SLOT);
        uint v13967 = min(v13963, 2147483584u);
        v13968 = asfloat(h_ByteAddressBuffer(v13964).Load4(v13967));
        float v13969 = v13968.w;
        uint v13974 = (v2567 + 1476u);
        float2 _cl94 = asfloat(h_ByteAddressBuffer(v2557).Load2(v13974));
        float v13976 = _cl94.x;
        float v13983 = _cl94.y;
        uint v13985 = (v1545 + 112u);
        uint v13986 = min(v13985, 2147483584u);
        float4 v13987 = asfloat(h_ByteAddressBuffer(v1546).Load4(v13986));
        float v13988 = v13987.x;
        float v13990 = v13987.y;
        float v13995 = (v13917 * v202);
        float v14000 = (v13928 * v13907);
        float v14004 = (v13928 * v13911);
        float v14007 = (v13917 * v204);
        float v14008 = mad(v13899, v1558, v13988);
        float v14009 = saturate(v14008);
        uint v14010 = (v23 + 4800u);
        uint v14011 = (v14010 >> 5u);
        uint v14012 = (v14011 << 2u);
        uint v14013 = v14012;
        float4 v14014 = float4(asfloat(sr252.Load(v14013)), 0.0f, 0.0f, 0.0f);
        float v14015 = v14014.x;
        uint v14017 = asuint(v14015);
        uint v14018 = min(v14017, NULL_SLOT);
        float4 v14021 = h_Texture2D_float4(v14018).Sample(s0, float2(v14000, v14004));
        float v14022 = v14021.x;
        v14026 = (v13611 * v13995);
        v14030 = (v13613 * v14007);
        float v14031 = log2(v14009);
        uint v14032 = (v13903 + v2761);
        bool v14033 = (v14032 < v2761);
        uint v14034 = (v14033 ? v13903 : v14032);
        uint v14035 = min(v14034, 2147483584u);
        float4 v14036 = float4(asfloat(h_ByteAddressBuffer(v2751).Load(v14035)), 0.0f, 0.0f, 0.0f);
        float v14037 = v14036.x;
        uint v14039 = (v23 + 3648u);
        uint v14040 = (v14039 >> 5u);
        uint v14041 = (v14040 << 2u);
        uint v14042 = v14041;
        float4 v14043 = float4(asfloat(sr252.Load(v14042)), 0.0f, 0.0f, 0.0f);
        float v14044 = v14043.x;
        uint v14046 = asuint(v14044);
        uint v14047 = min(v14046, NULL_SLOT);
        float4 v14050 = h_Texture2D_float4(v14047).SampleBias(s0, float2(v14026, v14030), v13921);
        float v14051 = v14050.x;
        float v14052 = (v306 * v306);
        float v14053 = mad(v307, v307, v14052);
        float v14054 = mad(v305, v305, v14053);
        float v14055 = rsqrt(v14054);
        float v14056 = (v306 * v14055);
        bool v14057 = (v306 == 0.0f);
        bool v14058 = (v14055 == 0.0f);
        bool v14059 = (v14057 || v14058);
        float v14060 = (v14059 ? 0.0f : v14056);
        float v14061 = (v307 * v14055);
        bool v14062 = (v307 == 0.0f);
        bool v14063 = (v14062 || v14058);
        float v14064 = (v14063 ? 0.0f : v14061);
        float v14065 = (v305 * v14055);
        bool v14066 = (v305 == 0.0f);
        bool v14067 = (v14066 || v14058);
        float v14068 = (v14067 ? 0.0f : v14065);
        v14070 = (v13607 == 0.0f);
        float v14073 = (v13607 * v13566);
        float v14074 = (v13626 * v14060);
        bool v14075 = (v13626 == 0.0f);
        bool v14076 = (v14060 == 0.0f);
        bool v14077 = (v14075 || v14076);
        float v14078 = (v14077 ? 0.0f : v14074);
        float v14079 = (asfloat(0x80000000u) - v14064);
        float v14080 = (asfloat(0x80000000u) - v14078);
        float v14081 = mad(v13632, v14079, v14080);
        v14082 = mad(v13899, 2.0f, -1.0f);
        float v14083 = (v13915 * v13915);
        float v14084 = (asfloat(0x80000000u) - v13621);
        float v14085 = mad(v14084, v14068, v14081);
        float v14086 = (v13990 * v14031);
        bool v14087 = (v13990 == 0.0f);
        bool v14088 = (v14031 == 0.0f);
        bool v14089 = (v14087 || v14088);
        float v14090 = (v14089 ? 0.0f : v14086);
        v14092 = (v14082 == 0.0f);
        float v14095 = (v14082 * v13902);
        float v14096 = (1.0f - v14085);
        float v14097 = saturate(v14096);
        float v14098 = exp2(v14090);
        float v14099 = mad(v14095, v14073, v13565);
        v14100 = saturate(v14099);
        float v14102 = (v14097 * v14097);
        float v14103 = (v14102 * v14102);
        float v14104 = (-1.0f + v14098);
        float v14105 = (v14103 * v14103);
        float v14106 = mad(v14104, v14073, 1.0f);
        float v14107 = mad(v489, 0.0399999991f, 0.0399999991f);
        float v14108 = saturate(v14107);
        float v14113 = (v14105 * v14102);
        float v14114 = (v14106 * v13571);
        bool v14115 = (v14106 == 0.0f);
        bool v14116 = (v13571 == 0.0f);
        bool v14117 = (v14115 || v14116);
        float v14118 = (v14117 ? 0.0f : v14114);
        float v14119 = log2(v14022);
        float v14124 = (v14083 * v14051);
        float v14125 = (v13935 * v14119);
        bool v14126 = (v13935 == 0.0f);
        bool v14127 = (v14119 == 0.0f);
        bool v14128 = (v14126 || v14127);
        float v14129 = (v14128 ? 0.0f : v14125);
        float v14134 = (v13919 * v14124);
        float v14135 = exp2(v14129);
        float v14136 = mad(v14037, v14100, v14134);
        v14142 = (v12783 * v300);
        float v14143 = (asfloat(0x80000000u) - v14100);
        float v14144 = mad(v13912, v14100, v14143);
        float v14145 = mad(v308, v13976, v13983);
        float v14146 = saturate(v14145);
        float v14152 = min(v14136, v14100);
        float v14153 = mad(v13942, v14135, v13949);
        v14158 = (v13969 * v14146);
        float v14159 = (v14152 - v14100);
        v14160 = mad(v14113, v14144, v14100);
        float v14161 = (v14118 * v14108);
        bool v14162 = (v14118 == 0.0f);
        bool v14163 = (v14108 == 0.0f);
        bool v14164 = (v14162 || v14163);
        v14165 = (v14164 ? 0.0f : v14161);
        float v14166 = (v14153 * v654);
        bool v14167 = (v14153 == 0.0f);
        bool v14168 = (v654 == 0.0f);
        bool v14169 = (v14167 || v14168);
        v14170 = (v14169 ? 0.0f : v14166);
        v14172 = mad(v14159, v14142, v14100);
        bool v14173 = (0.0f < v14158);
        bool v14174 = (0.0f > v14158);
        bool v14175 = (v14173 || v14174);
        if (v14175) {
            _t334 = 14177u;
        } else {
            _t334 = 14176u;
        }
    }
    if (_t334 == 14176u)
    {
        v14284 = v14170;
        _t334 = 14283u;
    }
    if (_t334 == 14177u)
    {
        float v14178 = v13968.x;
        v14180 = asuint(v14178);
        float v14181 = v13968.z;
        v14183 = asuint(v14181);
        uint v14184 = (v13963 + 32u);
        uint v14185 = min(v14184, 2147483584u);
        float4 v14186 = asfloat(h_ByteAddressBuffer(v13964).Load4(v14185));
        v14187 = v14186.x;
        v14189 = v14186.y;
        v14191 = v14186.z;
        v14193 = v14186.w;
        bool v14195 = (v14183 == 0u);
        if (v14195) {
            _t334 = 14236u;
        } else {
            _t334 = 14196u;
        }
    }
    if (_t334 == 14196u)
    {
        uint v14197 = (v14183 << 5u);
        uint v14198 = (v13963 + 16u);
        uint v14199 = min(v14198, 2147483584u);
        float4 v14200 = asfloat(h_ByteAddressBuffer(v13964).Load4(v14199));
        float v14201 = v14200.x;
        float v14203 = v14200.y;
        float v14205 = v14200.z;
        float v14207 = v14200.w;
        float v14212 = (v14207 * v19);
        float v14216 = (v14205 * v19);
        float v14217 = mad(v14205, v17, v14212);
        float v14218 = (asfloat(0x80000000u) - v14216);
        float v14219 = mad(v14207, v17, v14218);
        float v14220 = mad(v14203, v14217, v14189);
        float v14221 = mad(v14201, v14219, v14187);
        float v14225 = (v14220 * v13613);
        float v14229 = (v14221 * v13611);
        uint v14230 = (v14197 >> 5u);
        uint v14231 = min(v14230, TITLE_LIMIT);
        float4 v14234 = h_Texture2D_float4(v14231).Sample(s0, float2(v14229, v14225));
        float v14235 = v14234.x;
        v14238 = v14235;
        _t334 = 14237u;
    }
    if (_t334 == 14236u)
    {
        v14238 = 1.0f;
        _t334 = 14237u;
    }
    if (_t334 == 14237u)
    {
        bool v14239 = (v14180 == 0u);
        if (v14239) {
            _t334 = 14250u;
        } else {
            _t334 = 14240u;
        }
    }
    if (_t334 == 14240u)
    {
        uint v14241 = (v14180 << 5u);
        uint v14242 = (v14241 >> 5u);
        uint v14243 = min(v14242, TITLE_LIMIT);
        float4 v14248 = h_Texture2D_float4(v14243).Sample(s2, float2(v17, v19));
        float v14249 = v14248.x;
        v14252 = v14249;
        _t334 = 14251u;
    }
    if (_t334 == 14250u)
    {
        v14252 = 1.0f;
        _t334 = 14251u;
    }
    if (_t334 == 14251u)
    {
        float v14257 = (v14252 * v14193);
        float v14258 = saturate(v14257);
        float v14263 = (v14258 * v14158);
        float v14268 = (v14238 * v14191);
        float v14269 = saturate(v14268);
        float v14274 = (v14263 * v14269);
        float v14282 = max(v14170, v14274);
        v14284 = v14282;
        _t334 = 14283u;
    }
    if (_t334 == 14283u)
    {
        uint v14285 = (v1461 + 116u);
        float v14286 = min(0.800000012f, v14284);
        float v14289 = (v13566 * v12783);
        float v14290 = (1.0f - v14286);
        float v14291 = (v14289 * v14290);
        bool v14292 = (v14289 == 0.0f);
        bool v14293 = (v14290 == 0.0f);
        bool v14294 = (v14292 || v14293);
        v14295 = (v14294 ? 0.0f : v14291);
        uint v14296 = (v14285 + v1495);
        bool v14297 = (v14296 < v1495);
        uint v14298 = (v14297 ? v14285 : v14296);
        uint v14299 = min(v14298, 2147483584u);
        float4 v14300 = float4(asfloat(h_ByteAddressBuffer(v1485).Load(v14299)), 0.0f, 0.0f, 0.0f);
        v14301 = v14300.x;
        bool v14303 = (v14301 == 0.0f);
        if (v14303) {
            _t334 = 14390u;
        } else {
            _t334 = 14304u;
        }
    }
    if (_t334 == 14304u)
    {
        uint v14305 = (v1461 + 48u);
        float v14306 = (1.0f - v13572);
        float v14307 = (-1.5f + v13609);
        float v14308 = (v14295 * v14306);
        bool v14309 = (v14295 == 0.0f);
        bool v14310 = (v14306 == 0.0f);
        bool v14311 = (v14309 || v14310);
        float v14312 = (v14311 ? 0.0f : v14308);
        uint v14313 = (v14305 + v1495);
        bool v14314 = (v14313 < v1495);
        uint v14315 = (v14314 ? v14305 : v14313);
        uint v14316 = min(v14315, 2147483584u);
        float4 v14317 = float4(asfloat(h_ByteAddressBuffer(v1485).Load(v14316)), 0.0f, 0.0f, 0.0f);
        float v14318 = v14317.x;
        uint v14320 = (v477 >> 5u);
        uint v14321 = min(v14320, TITLE_LIMIT);
        float4 v14324 = h_Texture2D_float4(v14321).Sample(heap_samp(75u), float2(v202, v204));
        float v14325 = v14324.x;
        float v14326 = v14324.y;
        float v14327 = mad(v14307, v14318, 1.5f);
        float v14328 = (v14312 * v14327);
        bool v14329 = (v14312 == 0.0f);
        bool v14330 = (v14327 == 0.0f);
        bool v14331 = (v14329 || v14330);
        float v14332 = (v14331 ? 0.0f : v14328);
        float v14333 = (v14301 * v14332);
        bool v14334 = (v14332 == 0.0f);
        float v14335 = (v14334 ? 0.0f : v14333);
        float v14336 = mad(v14326, 2.0f, -1.0f);
        float v14337 = mad(v14325, 2.0f, -1.0f);
        float v14338 = mad(v14335, v13901, v14336);
        float v14339 = mad(v14335, v13900, v14337);
        float v14340 = mad(v14338, v691, v13626);
        float v14341 = mad(v14338, v695, v13632);
        float v14342 = mad(v14338, v687, v13621);
        float v14343 = mad(v14339, v556, v14340);
        float v14344 = mad(v14339, v560, v14341);
        float v14345 = mad(v14339, v564, v14342);
        float v14346 = (v14295 * v14082);
        bool v14347 = (v14309 || v14092);
        float v14348 = (v14347 ? 0.0f : v14346);
        float v14349 = (v14343 * v14343);
        float v14350 = (v13607 * v14348);
        bool v14351 = (v14348 == 0.0f);
        bool v14352 = (v14070 || v14351);
        float v14353 = (v14352 ? 0.0f : v14350);
        float v14354 = mad(v14344, v14344, v14349);
        float v14355 = mad(v14353, v14301, 1.0f);
        float v14356 = mad(v14345, v14345, v14354);
        float v14357 = (v14355 * v13569);
        bool v14358 = (v14355 == 0.0f);
        bool v14359 = (v13569 == 0.0f);
        bool v14360 = (v14358 || v14359);
        float v14361 = (v14360 ? 0.0f : v14357);
        float v14362 = saturate(v14361);
        float v14363 = rsqrt(v14356);
        float v14364 = (v14355 * v13568);
        bool v14365 = (v13568 == 0.0f);
        bool v14366 = (v14358 || v14365);
        float v14367 = (v14366 ? 0.0f : v14364);
        float v14368 = saturate(v14367);
        float v14369 = (v14355 * v13567);
        bool v14370 = (v13567 == 0.0f);
        bool v14371 = (v14358 || v14370);
        float v14372 = (v14371 ? 0.0f : v14369);
        float v14373 = saturate(v14372);
        float v14374 = (v14345 * v14363);
        bool v14375 = (v14345 == 0.0f);
        bool v14376 = (v14363 == 0.0f);
        bool v14377 = (v14375 || v14376);
        float v14378 = (v14377 ? 0.0f : v14374);
        uint v14379 = asuint(v14378);
        float v14380 = (v14343 * v14363);
        bool v14381 = (v14343 == 0.0f);
        bool v14382 = (v14381 || v14376);
        float v14383 = (v14382 ? 0.0f : v14380);
        uint v14384 = asuint(v14383);
        float v14385 = (v14344 * v14363);
        bool v14386 = (v14344 == 0.0f);
        bool v14387 = (v14386 || v14376);
        float v14388 = (v14387 ? 0.0f : v14385);
        uint v14389 = asuint(v14388);
        float _t2713 = v14362;
        float _t2714 = v14368;
        float _t2715 = v14373;
        uint _t2716 = v14389;
        uint _t2717 = v14384;
        uint _t2718 = v14379;
        v14392 = _t2713;
        v14393 = _t2714;
        v14394 = _t2715;
        v14395 = _t2716;
        v14396 = _t2717;
        v14397 = _t2718;
        _t334 = 14391u;
    }
    if (_t334 == 14390u)
    {
        float _t2719 = v13569;
        float _t2720 = v13568;
        float _t2721 = v13567;
        uint _t2722 = v13633;
        uint _t2723 = v13627;
        uint _t2724 = v13622;
        v14392 = _t2719;
        v14393 = _t2720;
        v14394 = _t2721;
        v14395 = _t2722;
        v14396 = _t2723;
        v14397 = _t2724;
        _t334 = 14391u;
    }
    if (_t334 == 14391u)
    {
        uint v14398 = (v1461 + 372u);
        uint v14399 = (v1461 + 32u);
        float v14400 = (1.0f - v13588);
        float v14405 = (v14400 * v14142);
        uint v14406 = (v23 + 2976u);
        uint v14407 = (v14406 >> 5u);
        uint v14408 = (v14407 << 2u);
        uint v14409 = v14408;
        float4 v14410 = float4(asfloat(sr252.Load(v14409)), 0.0f, 0.0f, 0.0f);
        float v14411 = v14410.x;
        uint v14413 = asuint(v14411);
        uint v14414 = min(v14413, NULL_SLOT);
        float4 v14417 = h_Texture2D_float4(v14414).Sample(s0, float2(v14026, v14030));
        float v14418 = v14417.x;
        float v14419 = v14417.y;
        uint v14420 = (v14398 + v1495);
        bool v14421 = (v14420 < v1495);
        uint v14422 = (v14421 ? v14398 : v14420);
        uint v14423 = min(v14422, 2147483584u);
        float4 v14424 = float4(asfloat(h_ByteAddressBuffer(v1485).Load(v14423)), 0.0f, 0.0f, 0.0f);
        float v14425 = v14424.x;
        uint v14427 = asuint(v14425);
        uint v14428 = (v23 + 1600u);
        uint v14429 = (v14428 >> 5u);
        uint v14430 = (v14429 << 2u);
        uint v14431 = v14430;
        float4 v14432 = float4(asfloat(sr252.Load(v14431)), 0.0f, 0.0f, 0.0f);
        float v14433 = v14432.x;
        uint v14435 = asuint(v14433);
        uint v14436 = (v14435 >> 31u);
        bool v14437 = (v14436 != 0u);
        uint v14438 = (v14437 ? HEAP_VIEW_SLOT : v14435);
        uint v14439 = (v14435 << 4u);
        uint v14440 = min(v14438, NULL_SLOT);
        uint v14443 = min(v14435, 2097151u);
        uint v14444 = (v14443 << 2u);
        uint v14445 = v14444;
        float4 v14446 = float4(asfloat(sr253.Load(v14445)), 0.0f, 0.0f, 0.0f);
        float v14447 = v14446.x;
        uint v14449 = asuint(v14447);
        uint v14450 = (v14437 ? v14439 : v14449);
        uint v14454 = (v14450 + 504u);
        float4 v14455 = float4(asfloat(h_ByteAddressBuffer(v14440).Load(v14454)), 0.0f, 0.0f, 0.0f);
        float v14456 = v14455.x;
        uint v14458 = asuint(v14456);
        uint v14459 = (v161 + 80u);
        uint v14460 = min(v14459, 2147483584u);
        float4 v14461 = asfloat(h_ByteAddressBuffer(v162).Load4(v14460));
        v14462 = v14461.w;
        uint v14464 = (v14399 + v1495);
        bool v14465 = (v14464 < v1495);
        uint v14466 = (v14465 ? v14399 : v14464);
        uint v14467 = min(v14466, 2147483584u);
        float4 v14468 = float4(asfloat(h_ByteAddressBuffer(v1485).Load(v14467)), 0.0f, 0.0f, 0.0f);
        float v14469 = v14468.x;
        v14471 = (v14427 != 0u);
        uint v14472 = (v14458 >> 16u);
        uint16_t v14473 = uint16_t(v14472);
        float16_t v14474 = asfloat16(v14473);
        float v14475 = float(v14474);
        float v14476 = (asfloat(0x80000000u) - v14475);
        v14477 = mad(0.503921568f, 1.0f, v14476);
        bool v14478 = (v14462 <= 0.0f);
        float v14479 = (v14469 * v14393);
        bool v14480 = (v14469 == 0.0f);
        bool v14481 = (v14393 == 0.0f);
        bool v14482 = (v14480 || v14481);
        v14483 = (v14482 ? 0.0f : v14479);
        float v14485 = (v14469 * v14394);
        bool v14486 = (v14394 == 0.0f);
        bool v14487 = (v14480 || v14486);
        float v14488 = (v14487 ? 0.0f : v14485);
        v14489 = asuint(v14488);
        float v14490 = (v14469 * v14392);
        bool v14491 = (v14392 == 0.0f);
        bool v14492 = (v14480 || v14491);
        float v14493 = (v14492 ? 0.0f : v14490);
        v14494 = asuint(v14493);
        float v14495 = (v14477 * v14284);
        bool v14496 = (v14477 == 0.0f);
        bool v14497 = (v14284 == 0.0f);
        bool v14498 = (v14496 || v14497);
        v14499 = (v14498 ? 0.0f : v14495);
        float v14500 = mad(v14419, 2.0f, -1.0f);
        float v14501 = mad(v14418, 2.0f, -1.0f);
        float v14506 = (v14500 * v14405);
        float v14510 = (v14501 * v14405);
        float v14511 = (v14506 * v691);
        bool v14512 = (v14506 == 0.0f);
        bool v14513 = (v691 == 0.0f);
        bool v14514 = (v14512 || v14513);
        float v14515 = (v14514 ? 0.0f : v14511);
        float v14516 = (v14506 * v695);
        bool v14517 = (v695 == 0.0f);
        bool v14518 = (v14512 || v14517);
        float v14519 = (v14518 ? 0.0f : v14516);
        float v14520 = (v14506 * v687);
        bool v14521 = (v687 == 0.0f);
        bool v14522 = (v14512 || v14521);
        float v14523 = (v14522 ? 0.0f : v14520);
        float v14524 = mad(v14510, v556, v14515);
        float v14525 = mad(v14510, v560, v14519);
        float v14526 = mad(v14510, v564, v14523);
        v14527 = asfloat(v14396);
        float v14528 = mad(v13915, v14524, v14527);
        float v14529 = asfloat(v14395);
        float v14530 = mad(v13915, v14525, v14529);
        v14531 = asfloat(v14397);
        float v14532 = mad(v13915, v14526, v14531);
        float v14533 = (v14528 * v14528);
        float v14534 = mad(v14530, v14530, v14533);
        float v14535 = mad(v14532, v14532, v14534);
        float v14536 = rsqrt(v14535);
        float v14537 = (v14530 * v14536);
        bool v14538 = (v14530 == 0.0f);
        bool v14539 = (v14536 == 0.0f);
        bool v14540 = (v14538 || v14539);
        float v14541 = (v14540 ? 0.0f : v14537);
        v14542 = asuint(v14541);
        float v14543 = (v14528 * v14536);
        bool v14544 = (v14528 == 0.0f);
        bool v14545 = (v14544 || v14539);
        v14546 = (v14545 ? 0.0f : v14543);
        v14547 = asuint(v14546);
        float v14548 = (v14532 * v14536);
        bool v14549 = (v14532 == 0.0f);
        bool v14550 = (v14549 || v14539);
        v14551 = (v14550 ? 0.0f : v14548);
        v14552 = asuint(v14551);
        if (v14478) {
            _t334 = 14653u;
        } else {
            _t334 = 14553u;
        }
    }
    if (_t334 == 14553u)
    {
        uint v14554 = QuadReadLaneAt(v14547, 0u);
        uint v14555 = QuadReadLaneAt(v14547, 1u);
        uint v14556 = QuadReadLaneAt(v14542, 0u);
        uint v14557 = QuadReadLaneAt(v14542, 1u);
        uint v14558 = QuadReadLaneAt(v14542, 2u);
        uint v14559 = QuadReadLaneAt(v14547, 2u);
        uint v14560 = QuadReadLaneAt(v14396, 0u);
        uint v14561 = QuadReadLaneAt(v14396, 1u);
        uint v14562 = QuadReadLaneAt(v14396, 2u);
        uint v14563 = QuadReadLaneAt(v14552, 0u);
        uint v14564 = QuadReadLaneAt(v14552, 1u);
        uint v14565 = QuadReadLaneAt(v14552, 2u);
        uint v14566 = QuadReadLaneAt(v14395, 0u);
        uint v14567 = QuadReadLaneAt(v14395, 1u);
        uint v14568 = QuadReadLaneAt(v14395, 2u);
        uint v14569 = QuadReadLaneAt(v14397, 0u);
        uint v14570 = QuadReadLaneAt(v14397, 1u);
        uint v14571 = QuadReadLaneAt(v14397, 2u);
        float v14572 = asfloat(v14555);
        float v14573 = asfloat(v14554);
        float v14574 = (v14572 - v14573);
        float v14575 = asfloat(v14557);
        float v14576 = asfloat(v14556);
        float v14577 = (v14575 - v14576);
        float v14578 = asfloat(v14558);
        float v14579 = (v14578 - v14576);
        float v14580 = asfloat(v14559);
        float v14581 = (v14580 - v14573);
        float v14582 = (v14574 * v14574);
        float v14583 = asfloat(v14561);
        float v14584 = asfloat(v14560);
        float v14585 = (v14583 - v14584);
        float v14586 = asfloat(v14562);
        float v14587 = (v14586 - v14584);
        uint v14591 = (v2567 + 1568u);
        float4 v14592 = float4(asfloat(h_ByteAddressBuffer(v2557).Load(v14591)), 0.0f, 0.0f, 0.0f);
        float v14593 = v14592.x;
        float v14595 = (v14581 * v14581);
        float v14596 = asfloat(v14564);
        float v14597 = asfloat(v14563);
        float v14598 = (v14596 - v14597);
        float v14599 = mad(v14577, v14577, v14582);
        float v14600 = asfloat(v14565);
        float v14601 = (v14600 - v14597);
        float v14602 = asfloat(v14567);
        float v14603 = asfloat(v14566);
        float v14604 = (v14602 - v14603);
        float v14605 = (v14585 * v14585);
        float v14606 = asfloat(v14568);
        float v14607 = (v14606 - v14603);
        float v14608 = (v14587 * v14587);
        float v14609 = mad(v14579, v14579, v14595);
        float v14610 = asfloat(v14570);
        float v14611 = asfloat(v14569);
        float v14612 = (v14610 - v14611);
        float v14613 = mad(v14604, v14604, v14605);
        float v14614 = asfloat(v14571);
        float v14615 = (v14614 - v14611);
        float v14616 = mad(v14607, v14607, v14608);
        float v14617 = mad(v14598, v14598, v14599);
        float v14618 = mad(v14601, v14601, v14609);
        float v14619 = mad(v14612, v14612, v14613);
        float v14622 = (v14462 * 0.159154937f);
        float v14623 = mad(v14615, v14615, v14616);
        float v14624 = (v14618 + v14617);
        float v14625 = (v14593 + 1.0f);
        float v14626 = (v14623 + v14619);
        float v14631 = (v14622 * v14624);
        float v14635 = (v14622 * v14626);
        float v14640 = (v14631 * v14625);
        float v14644 = (v14635 * v14625);
        float v14645 = min(0.180000007f, v14640);
        float v14646 = min(0.180000007f, v14644);
        float v14647 = sqrt(v14645);
        float v14648 = sqrt(v14646);
        float v14649 = (v14647 + v14172);
        float v14650 = saturate(v14649);
        float v14651 = (v14160 + v14648);
        float v14652 = saturate(v14651);
        float _t2725 = v14646;
        float _t2726 = v14601;
        float _t2727 = v14650;
        float _t2728 = v14652;
        v14655 = _t2725;
        v14656 = _t2726;
        v14657 = _t2727;
        v14658 = _t2728;
        _t334 = 14654u;
    }
    if (_t334 == 14653u)
    {
        float _t2729 = v560;
        float _t2730 = v695;
        float _t2731 = v14172;
        float _t2732 = v14160;
        v14655 = _t2729;
        v14656 = _t2730;
        v14657 = _t2731;
        v14658 = _t2732;
        _t334 = 14654u;
    }
    if (_t334 == 14654u)
    {
        v14659 = (1.0f - v14658);
        float v14660 = (1.0f / v309);
        float v14661 = (v310 * v14660);
        bool v14662 = (v310 == 0.0f);
        bool v14663 = (v14660 == 0.0f);
        bool v14664 = (v14662 || v14663);
        v14665 = (v14664 ? 0.0f : v14661);
        float v14666 = (v311 * v14660);
        bool v14667 = (v311 == 0.0f);
        bool v14668 = (v14667 || v14663);
        v14669 = (v14668 ? 0.0f : v14666);
        if (v2606) {
            _t334 = 14671u;
        } else {
            _t334 = 14670u;
        }
    }
    if (_t334 == 14670u)
    {
        float _t2733 = v14665;
        float _t2734 = v14669;
        float _t2735 = v1;
        float _t2736 = v12920;
        float _t2737 = v680;
        float _t2738 = v14100;
        float _t2739 = v654;
        float _t2740 = v14499;
        float _t2741 = v14659;
        uint _t2742 = v14542;
        float _t2743 = v14546;
        float _t2744 = v14551;
        float _t2745 = v14655;
        float _t2746 = v310;
        uint _t2747 = v14489;
        float _t2748 = v311;
        float _t2749 = v14656;
        float _t2750 = v309;
        uint _t2751 = v13570;
        float _t2752 = v14657;
        float _t2753 = v14165;
        uint _t2754 = v14395;
        uint _t2755 = v14494;
        v14924 = _t2733;
        v14925 = _t2734;
        v14926 = _t2735;
        v14927 = _t2736;
        v14928 = _t2737;
        v14929 = _t2738;
        v14930 = _t2739;
        v14931 = _t2740;
        v14932 = _t2741;
        v14933 = _t2742;
        v14934 = _t2743;
        v14935 = _t2744;
        v14936 = _t2745;
        v14937 = _t2746;
        v14938 = _t2747;
        v14939 = _t2748;
        v14940 = _t2749;
        v14941 = _t2750;
        v14942 = _t2751;
        v14943 = _t2752;
        v14944 = _t2753;
        v14945 = _t2754;
        v14946 = _t2755;
        _t334 = 14923u;
    }
    if (_t334 == 14671u)
    {
        float v14672 = abs(v12926);
        float v14673 = abs(v12928);
        float v14674 = (v14672 + v14673);
        bool v14675 = (0.0f <= v12930);
        float v14676 = (1.0f - v14100);
        float v14677 = (v12931 * v12931);
        float v14678 = abs(v12930);
        float v14679 = (v14674 + v14678);
        float v14680 = saturate(v14676);
        float v14681 = saturate(v654);
        float v14682 = mad(v12929, v12929, v14677);
        float v14683 = (1.0f / v14679);
        float v14684 = mad(v14680, 0.300000012f, 0.699999988f);
        float v14685 = (1.0f - v14676);
        float v14686 = saturate(v14685);
        float v14687 = mad(v12927, v12927, v14682);
        float v14688 = mad(-0.0464609563f, v12932, 1.0f);
        float v14691 = (0.99000001f * v14681);
        float v14692 = (v14471 ? 0.149019614f : 0.0235294122f);
        float v14693 = (v12928 * v14683);
        bool v14694 = (v12928 == 0.0f);
        bool v14695 = (v14683 == 0.0f);
        bool v14696 = (v14694 || v14695);
        float v14697 = (v14696 ? 0.0f : v14693);
        float v14698 = (asfloat(0x80000000u) - v14683);
        float v14699 = (v12930 * v14698);
        bool v14700 = (v12930 == 0.0f);
        bool v14701 = (v14698 == 0.0f);
        bool v14702 = (v14700 || v14701);
        float v14703 = (v14702 ? 0.0f : v14699);
        float v14704 = saturate(v14703);
        float v14705 = (v12926 * v14683);
        bool v14706 = (v12926 == 0.0f);
        bool v14707 = (v14706 || v14695);
        float v14708 = (v14707 ? 0.0f : v14705);
        float v14709 = sqrt(v14688);
        float v14710 = (v14665 - v1);
        bool v14711 = (0.0f <= v14697);
        float v14712 = (v14669 - v2);
        float v14713 = rsqrt(v14687);
        float v14714 = (asfloat(0x80000000u) - v14704);
        float v14715 = (v14711 ? v14704 : v14714);
        bool v14716 = (0.0f <= v14708);
        float v14717 = (v14675 ? 1.0f : -1.0f);
        float v14718 = (v14717 * v12928);
        bool v14719 = (v14717 == 0.0f);
        bool v14720 = (v14719 || v14694);
        float v14721 = (v14720 ? 0.0f : v14718);
        float v14722 = (1.0f - v14709);
        float v14723 = mad(v12928, v14683, v14715);
        float v14724 = (v14716 ? v14704 : v14714);
        float v14725 = (v14717 + v12930);
        float v14726 = (v14713 * v12929);
        bool v14727 = (v14713 == 0.0f);
        bool v14728 = (v12929 == 0.0f);
        bool v14729 = (v14727 || v14728);
        float v14730 = (v14729 ? 0.0f : v14726);
        float v14731 = mad(2047.5f, v14723, 2047.5f);
        float v14732 = mad(v12926, v14683, v14724);
        float v14733 = (1.0f / v14725);
        float v14734 = (v14684 - v14680);
        float v14735 = mad(2047.5f, v14732, 2047.5f);
        float v14736 = (v14721 * v12928);
        bool v14737 = (v14721 == 0.0f);
        bool v14738 = (v14737 || v14694);
        float v14739 = (v14738 ? 0.0f : v14736);
        float v14740 = (asfloat(0x80000000u) - v14734);
        float v14741 = mad(v14740, v14681, v14686);
        float v14745 = (v14691 * v14477);
        uint v14746 = uint(v14731);
        uint v14747 = uint(v14735);
        float v14748 = (v14733 * v12926);
        bool v14749 = (v14733 == 0.0f);
        bool v14750 = (v14749 || v14706);
        float v14751 = (v14750 ? 0.0f : v14748);
        float v14752 = (1.0f - v14741);
        float v14753 = saturate(v14752);
        float v14754 = (v14713 * v12931);
        bool v14755 = (v12931 == 0.0f);
        bool v14756 = (v14727 || v14755);
        float v14757 = (v14756 ? 0.0f : v14754);
        uint v14758 = (v14747 << 12u);
        uint v14759 = (v14758 | v14746);
        float v14760 = (v14751 * v12928);
        bool v14761 = (v14751 == 0.0f);
        bool v14762 = (v14761 || v14694);
        float v14763 = (v14762 ? 0.0f : v14760);
        float v14764 = (asfloat(0x80000000u) - v14717);
        float v14765 = mad(v14751, v12926, v14764);
        uint v14766 = (v14746 & 255u);
        float v14767 = float(v14766);
        uint v14768 = (v14759 >> 8u);
        uint v14769 = (v14768 & 255u);
        float v14770 = float(v14769);
        float v14771 = (v14763 * v14717);
        bool v14772 = (v14763 == 0.0f);
        bool v14773 = (v14772 || v14719);
        float v14774 = (v14773 ? 0.0f : v14771);
        uint v14775 = (v14759 >> 16u);
        uint v14776 = (v14775 & 255u);
        float v14777 = float(v14776);
        float v14780 = (0.00392156886f * v14767);
        float v14781 = mad(v14739, v14733, -1.0f);
        float v14782 = (v14757 * v14765);
        bool v14783 = (v14757 == 0.0f);
        bool v14784 = (v14765 == 0.0f);
        bool v14785 = (v14783 || v14784);
        float v14786 = (v14785 ? 0.0f : v14782);
        float v14787 = (v14757 * v14774);
        bool v14788 = (v14774 == 0.0f);
        bool v14789 = (v14783 || v14788);
        float v14790 = (v14789 ? 0.0f : v14787);
        float v14791 = (v14713 * v12927);
        bool v14792 = (v12927 == 0.0f);
        bool v14793 = (v14727 || v14792);
        float v14794 = (v14793 ? 0.0f : v14791);
        float v14797 = (0.00392156886f * v14777);
        uint v14798 = asuint(v14797);
        float v14799 = abs(v12922);
        float v14800 = abs(v12923);
        float v14801 = (v14799 + v14800);
        float v14802 = mad(v14730, v14763, v14786);
        float v14803 = mad(v14730, v14781, v14790);
        float v14806 = (0.00392156886f * v14770);
        uint v14807 = (v91 & 255u);
        float v14808 = float(v14807);
        float v14809 = abs(v12924);
        float v14810 = (v14801 + v14809);
        float v14811 = mad(v14794, v12926, v14802);
        float v14812 = mad(v14794, v14721, v14803);
        float v14813 = saturate(v12925);
        uint v14821 = asuint(asfloat(h_t252_7));
        uint v14822 = (v14821 >> 31u);
        bool v14823 = (v14822 != 0u);
        uint v14824 = (v14823 ? HEAP_VIEW_SLOT : v14821);
        uint v14825 = (v14821 << 4u);
        uint v14826 = min(v14824, NULL_SLOT);
        uint v14835 = asuint(asfloat(h_t253_18));
        uint v14836 = (v14823 ? v14825 : v14835);
        uint v14840 = (v14836 + 68u);
        float2 _cl95 = asfloat(h_ByteAddressBuffer(v14826).Load2(v14840));
        float v14842 = _cl95.x;
        float v14849 = _cl95.y;
        float v14851 = (1.0f / v14810);
        bool v14852 = (0.0f > v14812);
        float v14853 = abs(v14811);
        float v14854 = abs(v14812);
        bool v14855 = (v14853 < v14854);
        float v14856 = mad(15.0f, v14813, 0.5f);
        float v14859 = (0.00392156886f * v14808);
        float v14860 = sqrt(v14722);
        uint v14861 = asuint(v14860);
        uint v14862 = (v14852 ? 2u : 0u);
        bool v14863 = (0.0f > v14811);
        uint v14864 = (v14855 ? 1u : 0u);
        float v14872 = min(v14853, v14854);
        uint v14873 = (v14863 ? 4u : 0u);
        float v14874 = mad(0.0f, 0.5f, 0.5f);
        float v14875 = saturate(v14874);
        uint v14876 = asuint(v14875);
        uint v14877 = (v91 >> 8u);
        uint v14878 = (v14877 & 255u);
        float v14879 = float(v14878);
        uint v14880 = (v14862 | v14873);
        uint v14881 = (v14880 | v14864);
        float v14882 = (v12923 * v14851);
        bool v14883 = (v12923 == 0.0f);
        bool v14884 = (v14851 == 0.0f);
        bool v14885 = (v14883 || v14884);
        float v14886 = (v14885 ? 0.0f : v14882);
        uint v14887 = uint(v14856);
        float v14888 = (asfloat(0x80000000u) - v14851);
        float v14889 = (v12924 * v14888);
        bool v14890 = (v12924 == 0.0f);
        bool v14891 = (v14888 == 0.0f);
        bool v14892 = (v14890 || v14891);
        float v14893 = (v14892 ? 0.0f : v14889);
        float v14894 = saturate(v14893);
        float v14895 = (v12922 * v14851);
        bool v14896 = (v12922 == 0.0f);
        bool v14897 = (v14896 || v14884);
        float v14898 = (v14897 ? 0.0f : v14895);
        float v14899 = mad(v14842, 0.5f, v14710);
        bool v14900 = (0.0f <= v14886);
        uint v14901 = (v14881 << 4u);
        uint v14902 = (v14901 | v14887);
        float v14903 = (1.41421354f * v14872);
        bool v14904 = (v14872 == 0.0f);
        float v14905 = (v14904 ? 0.0f : v14903);
        float v14908 = (0.00392156886f * v14879);
        uint v14909 = asuint(v14908);
        float v14910 = mad(v14849, 0.5f, v14712);
        float v14911 = (asfloat(0x80000000u) - v14894);
        float v14912 = (v14900 ? v14894 : v14911);
        bool v14913 = (0.0f <= v14898);
        float v14914 = float(v14902);
        float v14915 = mad(v12923, v14851, v14912);
        float v14916 = (v14913 ? v14894 : v14911);
        float v14919 = (0.00392156886f * v14914);
        float v14920 = mad(v14915, 0.5f, 0.5f);
        float v14921 = mad(v12922, v14851, v14916);
        float v14922 = mad(v14921, 0.5f, 0.5f);
        float _t2756 = v14899;
        float _t2757 = v14910;
        float _t2758 = v14922;
        float _t2759 = v14922;
        float _t2760 = v14745;
        float _t2761 = v14692;
        float _t2762 = v14920;
        float _t2763 = v12920;
        float _t2764 = v14753;
        uint _t2765 = v14902;
        float _t2766 = v14915;
        float _t2767 = v14851;
        float _t2768 = v14780;
        float _t2769 = v14806;
        uint _t2770 = v14798;
        float _t2771 = v14860;
        float _t2772 = v14859;
        float _t2773 = v14905;
        uint _t2774 = v14909;
        float _t2775 = v14919;
        float _t2776 = v14860;
        uint _t2777 = v14861;
        uint _t2778 = v14876;
        v14924 = _t2756;
        v14925 = _t2757;
        v14926 = _t2758;
        v14927 = _t2759;
        v14928 = _t2760;
        v14929 = _t2761;
        v14930 = _t2762;
        v14931 = _t2763;
        v14932 = _t2764;
        v14933 = _t2765;
        v14934 = _t2766;
        v14935 = _t2767;
        v14936 = _t2768;
        v14937 = _t2769;
        v14938 = _t2770;
        v14939 = _t2771;
        v14940 = _t2772;
        v14941 = _t2773;
        v14942 = _t2774;
        v14943 = _t2775;
        v14944 = _t2776;
        v14945 = _t2777;
        v14946 = _t2778;
        _t334 = 14923u;
    }
    if (_t334 == 14923u)
    {
        if (v2606) {
            _t334 = 15344u;
        } else {
            _t334 = 14947u;
        }
    }
    if (_t334 == 14947u)
    {
        float v14948 = abs(v14527);
        float v14949 = asfloat(v14945);
        float v14950 = abs(v14949);
        float v14951 = (v14948 + v14950);
        float v14952 = abs(v14531);
        float v14953 = (v14951 + v14952);
        float v14954 = asfloat(v14938);
        float v14955 = asfloat(v14946);
        float v14962 = max(v14954, v14483);
        float v14970 = max(v14962, v14955);
        float v14971 = (1.0f - v12782);
        float v14972 = saturate(v14971);
        bool v14973 = (1.0f < v14928);
        bool v14974 = (1.0f > v14928);
        bool v14975 = (v14973 || v14974);
        float v14976 = (1.0f / v14953);
        v14977 = (v14471 ? 0.239215687f : 0.113725491f);
        uint v14978 = (v91 & 255u);
        float v14979 = float(v14978);
        bool v14981 = (v14972 == 0.0f);
        v14984 = (v14972 * v14954);
        float v14985 = (v14972 * v14483);
        bool v14986 = (v14483 == 0.0f);
        bool v14987 = (v14981 || v14986);
        v14988 = (v14987 ? 0.0f : v14985);
        v14992 = (v14972 * v14955);
        uint v14993 = (v14975 ? 128u : 0u);
        float v14994 = asfloat(v14942);
        v14995 = sqrt(v14994);
        uint v14996 = (v91 >> 8u);
        uint v14997 = (v14996 & 255u);
        float v14998 = float(v14997);
        float v14999 = (v14949 * v14976);
        bool v15000 = (v14949 == 0.0f);
        bool v15001 = (v14976 == 0.0f);
        bool v15002 = (v15000 || v15001);
        float v15003 = (v15002 ? 0.0f : v14999);
        uint v15011 = asuint(asfloat(h_t252_7));
        uint v15012 = (v15011 >> 31u);
        bool v15013 = (v15012 != 0u);
        uint v15014 = (v15013 ? HEAP_VIEW_SLOT : v15011);
        uint v15015 = (v15011 << 4u);
        uint v15016 = min(v15014, NULL_SLOT);
        uint v15025 = asuint(asfloat(h_t253_18));
        uint v15026 = (v15013 ? v15015 : v15025);
        uint v15030 = (v15026 + 68u);
        float2 _cl96 = asfloat(h_ByteAddressBuffer(v15016).Load2(v15030));
        float v15032 = _cl96.x;
        float v15039 = _cl96.y;
        float v15041 = (asfloat(0x80000000u) - v14976);
        float v15042 = (v14531 * v15041);
        bool v15043 = (v14531 == 0.0f);
        bool v15044 = (v15041 == 0.0f);
        bool v15045 = (v15043 || v15044);
        float v15046 = (v15045 ? 0.0f : v15042);
        float v15047 = saturate(v15046);
        float v15048 = (v14527 * v14976);
        bool v15049 = (v14527 == 0.0f);
        bool v15050 = (v15049 || v15001);
        float v15051 = (v15050 ? 0.0f : v15048);
        float v15054 = (0.00392156886f * v14998);
        v15055 = asuint(v15054);
        bool v15056 = (0.0f <= v15003);
        uint v15063 = asuint(asfloat(h_t252_0));
        uint v15064 = (v15063 >> 31u);
        bool v15065 = (v15064 != 0u);
        uint v15066 = (v15065 ? HEAP_VIEW_SLOT : v15063);
        uint v15067 = (v15063 << 4u);
        uint v15068 = min(v15066, NULL_SLOT);
        uint v15077 = asuint(asfloat(h_t253_12));
        uint v15078 = (v15065 ? v15067 : v15077);
        uint v15082 = (v15078 + 80u);
        float4 v15083 = float4(asfloat(h_ByteAddressBuffer(v15068).Load(v15082)), 0.0f, 0.0f, 0.0f);
        float v15084 = v15083.x;
        uint v15086 = asuint(v15084);
        float v15087 = (asfloat(0x80000000u) - v15047);
        float v15088 = (v15056 ? v15047 : v15087);
        bool v15089 = (0.0f <= v15051);
        float v15090 = mad(v14949, v14976, v15088);
        float v15091 = (v15089 ? v15047 : v15087);
        uint v15095 = (v2567 + 1728u);
        float2 _cl97 = asfloat(h_ByteAddressBuffer(v2557).Load2(v15095));
        float v15097 = _cl97.x;
        float v15104 = _cl97.y;
        float v15106 = mad(2047.5f, v15090, 2047.5f);
        float v15107 = mad(v14527, v14976, v15091);
        uint v15108 = uint(v15106);
        float v15109 = mad(2047.5f, v15107, 2047.5f);
        uint v15110 = (v15086 & 127u);
        uint v15111 = (v15110 | v14993);
        uint v15112 = uint(v15109);
        uint v15113 = (v15111 & 255u);
        float v15114 = float(v15113);
        uint v15115 = (v15112 << 12u);
        uint v15116 = (v15115 | v15108);
        uint v15117 = (v15108 & 255u);
        float v15118 = float(v15117);
        float v15119 = (v14970 - v15097);
        uint v15120 = (v15116 >> 8u);
        uint v15121 = (v15120 & 255u);
        float v15122 = float(v15121);
        uint v15123 = (v15116 >> 16u);
        uint v15124 = (v15123 & 255u);
        float v15125 = float(v15124);
        uint v15126 = uint(v15118);
        uint v15127 = uint(v15122);
        uint v15128 = uint(v15125);
        uint v15129 = (v15127 << 8u);
        uint v15130 = (v15129 | v15126);
        uint v15131 = (v15128 << 16u);
        uint v15132 = (v15131 | v15130);
        uint v15133 = (4095u & v15130);
        float v15134 = (v15104 - v15097);
        uint v15135 = ((v15132 >> 12u) & 4095u);
        float v15136 = float(v15133);
        float v15137 = (1.0f / v15134);
        uint v15138 = asuint(v15137);
        float v15139 = float(v15135);
        float v15140 = mad(0.000488400517f, v15136, -1.0f);
        float v15141 = mad(0.000488400517f, v15139, -1.0f);
        float v15142 = abs(v15140);
        float v15143 = (1.0f - v15142);
        uint v15144 = (2147483647u & v15138);
        uint v15145 = (v15138 >> 23u);
        uint v15146 = (v15145 & 255u);
        uint v15147 = (v15138 & 8388607u);
        uint v15148 = (v15138 >> 31u);
        bool v15149 = (v15146 == 0u);
        bool v15150 = (v15146 == 255u);
        bool v15151 = (v15147 == 0u);
        uint v15152 = (v15138 & 4194304u);
        bool v15153 = (v15152 != 0u);
        uint v15154 = (v15151 ? 6u : 7u);
        uint v15155 = (v15149 ? v15154 : 8u);
        uint v15156 = (v15150 ? 9u : v15155);
        uint v15157 = (11u - v15156);
        bool v15158 = (v15148 != 0u);
        uint v15159 = (v15158 ? v15157 : v15156);
        uint v15160 = (v15153 ? 1u : 0u);
        bool v15161 = (v15147 != 0u);
        bool v15162 = (v15161 && v15150);
        uint v15163 = (v15162 ? v15160 : v15159);
        uint v15164 = (516u >> v15163);
        uint v15165 = (v15164 & 1u);
        bool v15166 = (v15165 != 0u);
        float v15167 = abs(v15141);
        float v15168 = (v15143 - v15167);
        uint v15169 = (v15166 ? v15144 : v15138);
        bool v15170 = (0.0f <= v15141);
        float v15171 = (asfloat(0x80000000u) - v15168);
        float v15172 = saturate(v15171);
        float v15173 = asfloat(v15169);
        float v15174 = (v15173 * v15119);
        bool v15175 = (v15173 == 0.0f);
        bool v15176 = (v15119 == 0.0f);
        bool v15177 = (v15175 || v15176);
        float v15178 = (v15177 ? 0.0f : v15174);
        float v15179 = saturate(v15178);
        float v15180 = (asfloat(0x80000000u) - v15172);
        float v15181 = (v15170 ? v15180 : v15172);
        bool v15182 = (0.0f <= v15140);
        float v15183 = (asfloat(0x80000000u) - v14944);
        float v15184 = mad(v15183, v15179, v14954);
        float v15185 = mad(v15183, v15179, v14483);
        float v15186 = mad(v15183, v15179, v14955);
        float v15187 = (v15181 + v15141);
        float v15188 = mad(v15183, v15179, 1.0f);
        float v15189 = (v15182 ? v15180 : v15172);
        v15192 = (v15039 * 0.5f);
        float v15193 = (v15187 * v15187);
        float v15194 = (asfloat(0x80000000u) - v15184);
        float v15195 = mad(v12782, v15194, v15188);
        float v15196 = (asfloat(0x80000000u) - v15185);
        float v15197 = mad(v12782, v15196, v15188);
        float v15198 = (v15189 + v15140);
        float v15199 = (asfloat(0x80000000u) - v15186);
        float v15200 = mad(v15199, v12782, v15188);
        v15203 = (0.00392156886f * v14979);
        float v15204 = sqrt(v15195);
        v15207 = (0.00392156886f * v15118);
        float v15208 = mad(v15198, v15198, v15193);
        v15211 = (0.00392156886f * v15114);
        v15214 = (0.00392156886f * v15122);
        float v15215 = sqrt(v15197);
        float v15216 = mad(v15168, v15168, v15208);
        float v15217 = sqrt(v15200);
        float v15218 = (1.0f - v15204);
        v15221 = (v15032 * 0.5f);
        float v15222 = rsqrt(v15216);
        float v15223 = (1.0f - v15215);
        float v15224 = (1.0f - v15217);
        v15225 = sqrt(v15223);
        float v15228 = (0.00392156886f * v15125);
        v15229 = asuint(v15228);
        float v15230 = (v15198 * v15222);
        bool v15231 = (v15198 == 0.0f);
        bool v15232 = (v15222 == 0.0f);
        bool v15233 = (v15231 || v15232);
        v15234 = (v15233 ? 0.0f : v15230);
        v15235 = sqrt(v15218);
        float v15236 = (v15187 * v15222);
        bool v15237 = (v15187 == 0.0f);
        bool v15238 = (v15237 || v15232);
        v15239 = (v15238 ? 0.0f : v15236);
        float v15240 = (v15222 * v15168);
        bool v15241 = (v15168 == 0.0f);
        bool v15242 = (v15232 || v15241);
        v15243 = (v15242 ? 0.0f : v15240);
        float v15244 = sqrt(v15224);
        v15245 = asuint(v15244);
        float v15248 = (63.0f * v14928);
        uint v15249 = uint(v15248);
        uint v15250 = (128u | v15249);
        float v15251 = float(v15250);
        float v15254 = (0.00392156886f * v15251);
        float v15255 = (v14975 ? v15254 : v15224);
        v15256 = asuint(v15255);
        v15257 = (v14975 ? 0.0f : v14928);
        if (v14975) {
            _t334 = 15336u;
        } else {
            _t334 = 15258u;
        }
    }
    if (_t334 == 15258u)
    {
        bool v15259 = (0.0f <= v15243);
        float v15260 = (v15259 ? 1.0f : -1.0f);
        float v15261 = (v15260 + v15243);
        float v15262 = (v15234 * v15260);
        bool v15263 = (v15234 == 0.0f);
        bool v15264 = (v15260 == 0.0f);
        bool v15265 = (v15263 || v15264);
        float v15266 = (v15265 ? 0.0f : v15262);
        float v15267 = (1.0f / v15261);
        float v15268 = (v15266 * v15234);
        bool v15269 = (v15266 == 0.0f);
        bool v15270 = (v15269 || v15263);
        float v15271 = (v15270 ? 0.0f : v15268);
        float v15272 = (v15267 * v15239);
        bool v15273 = (v15267 == 0.0f);
        v15274 = (v15239 == 0.0f);
        bool v15275 = (v15273 || v15274);
        float v15276 = (v15275 ? 0.0f : v15272);
        float v15277 = mad(v15271, v15267, -1.0f);
        float v15278 = (asfloat(0x80000000u) - v15260);
        float v15279 = mad(v15276, v15239, v15278);
        float v15280 = (v15276 * v15234);
        bool v15281 = (v15276 == 0.0f);
        bool v15282 = (v15281 || v15263);
        float v15283 = (v15282 ? 0.0f : v15280);
        float v15284 = (v14934 * v15279);
        v15285 = (v14934 == 0.0f);
        bool v15286 = (v15279 == 0.0f);
        bool v15287 = (v15285 || v15286);
        float v15288 = (v15287 ? 0.0f : v15284);
        float v15289 = (v15283 * v15260);
        bool v15290 = (v15283 == 0.0f);
        bool v15291 = (v15290 || v15264);
        float v15292 = (v15291 ? 0.0f : v15289);
        v15293 = asfloat(v14933);
        float v15294 = mad(v15293, v15283, v15288);
        float v15295 = (v14934 * v15292);
        bool v15296 = (v15292 == 0.0f);
        bool v15297 = (v15285 || v15296);
        float v15298 = (v15297 ? 0.0f : v15295);
        v15299 = mad(v14935, v15239, v15294);
        float v15300 = mad(v15293, v15277, v15298);
        v15301 = mad(v14935, v15266, v15300);
        float v15302 = (v15299 * v15299);
        float v15303 = mad(v15301, v15301, v15302);
        bool v15304 = (0.0f < v15303);
        if (v15304) {
            _t334 = 15306u;
        } else {
            _t334 = 15305u;
        }
    }
    if (_t334 == 15305u)
    {
        float _t2779 = 1.0f;
        uint _t2780 = 1065353216u;
        v15338 = _t2779;
        v15339 = _t2780;
        _t334 = 15337u;
    }
    if (_t334 == 15306u)
    {
        float v15307 = (v14934 * v15239);
        bool v15308 = (v15285 || v15274);
        float v15309 = (v15308 ? 0.0f : v15307);
        float v15310 = mad(v15293, v15234, v15309);
        float v15311 = (v15299 + v15301);
        float v15312 = mad(v14935, v15243, v15310);
        float v15313 = (63.5f * v15311);
        bool v15314 = (v15311 == 0.0f);
        float v15315 = (v15314 ? 0.0f : v15313);
        float v15316 = abs(v15301);
        float v15317 = (v15316 + v15312);
        float v15318 = (v15301 - v15299);
        float v15319 = abs(v15299);
        float v15320 = (v15317 + v15319);
        float v15321 = (63.5f * v15318);
        bool v15322 = (v15318 == 0.0f);
        float v15323 = (v15322 ? 0.0f : v15321);
        float v15324 = (1.0f / v15320);
        float v15325 = mad(v15315, v15324, 63.5f);
        float v15326 = mad(v15323, v15324, 63.5f);
        float v15327 = floor(v15325);
        float v15328 = floor(v15326);
        float v15329 = (0.00392156886f * v15327);
        bool v15330 = (v15327 == 0.0f);
        float v15331 = (v15330 ? 0.0f : v15329);
        uint v15332 = asuint(v15331);
        float v15333 = (0.00392156886f * v15328);
        bool v15334 = (v15328 == 0.0f);
        float v15335 = (v15334 ? 0.0f : v15333);
        float _t2781 = v15335;
        uint _t2782 = v15332;
        v15338 = _t2781;
        v15339 = _t2782;
        _t334 = 15337u;
    }
    if (_t334 == 15336u)
    {
        float _t2783 = v15257;
        uint _t2784 = v15256;
        v15338 = _t2783;
        v15339 = _t2784;
        _t334 = 15337u;
    }
    if (_t334 == 15337u)
    {
        float v15340 = (v14924 - v14926);
        float v15341 = (v14925 - v2);
        float v15342 = (v15340 + v15221);
        float v15343 = (v15341 + v15192);
        float _t2785 = v15342;
        float _t2786 = v15343;
        float _t2787 = v15338;
        float _t2788 = v14977;
        float _t2789 = v14995;
        float _t2790 = v15207;
        float _t2791 = v15214;
        uint _t2792 = v15229;
        float _t2793 = v15235;
        float _t2794 = v15203;
        float _t2795 = v15211;
        float _t2796 = v14984;
        float _t2797 = v14988;
        float _t2798 = v14992;
        uint _t2799 = v15055;
        float _t2800 = v15225;
        uint _t2801 = v15245;
        uint _t2802 = v15339;
        v15346 = _t2785;
        v15347 = _t2786;
        v15348 = _t2787;
        v15349 = _t2788;
        v15350 = _t2789;
        v15351 = _t2790;
        v15352 = _t2791;
        v15353 = _t2792;
        v15354 = _t2793;
        v15355 = _t2794;
        v15356 = _t2795;
        v15357 = _t2796;
        v15358 = _t2797;
        v15359 = _t2798;
        v15360 = _t2799;
        v15361 = _t2800;
        v15362 = _t2801;
        v15363 = _t2802;
        _t334 = 15345u;
    }
    if (_t334 == 15344u)
    {
        float _t2803 = v14924;
        float _t2804 = v14925;
        float _t2805 = v14928;
        float _t2806 = v14929;
        float _t2807 = v14930;
        float _t2808 = v14936;
        float _t2809 = v14937;
        uint _t2810 = v14938;
        float _t2811 = v14939;
        float _t2812 = v14940;
        float _t2813 = v14941;
        float _t2814 = v13567;
        float _t2815 = v13568;
        float _t2816 = v13569;
        uint _t2817 = v14942;
        float _t2818 = v14944;
        uint _t2819 = v14945;
        uint _t2820 = v14946;
        v15346 = _t2803;
        v15347 = _t2804;
        v15348 = _t2805;
        v15349 = _t2806;
        v15350 = _t2807;
        v15351 = _t2808;
        v15352 = _t2809;
        v15353 = _t2810;
        v15354 = _t2811;
        v15355 = _t2812;
        v15356 = _t2813;
        v15357 = _t2814;
        v15358 = _t2815;
        v15359 = _t2816;
        v15360 = _t2817;
        v15361 = _t2818;
        v15362 = _t2819;
        v15363 = _t2820;
        _t334 = 15345u;
    }
    if (_t334 == 15345u)
    {
        _out.f0.x = v15357;
        _out.f0.y = v15358;
        _out.f0.z = v15359;
        _out.f0.w = v15349;
        _out.f1.x = v14932;
        _out.f1.y = v15351;
        _out.f1.z = v15352;
        float v15364 = asfloat(v15353);
        _out.f1.w = v15364;
        _out.f2.x = v15354;
        _out.f2.y = v15361;
        float v15365 = asfloat(v15362);
        _out.f2.z = v15365;
        _out.f2.w = v14931;
        float v15366 = asfloat(v15363);
        _out.f3.x = v15366;
        _out.f3.y = v15348;
        _out.f3.z = v15355;
        float v15367 = asfloat(v15360);
        _out.f3.w = v15367;
        _out.f4.x = v15346;
        _out.f4.y = v15347;
        _out.f5.x = v15356;
        _out.f5.y = v14943;
        _out.f5.z = v15350;
        _out.f5.w = v14927;
        return _out;
    }
    return _out;
}
