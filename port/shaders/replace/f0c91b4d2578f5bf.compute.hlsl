// larp-dxc: -Gis
// Lifted lossless optimization of f0c91b4d2578f5bf.compute (v1.2.3-rtx5060 sync: preserves 0a53b79/0d2f75b/214411c).
// // Verified CFG-safe & mathematically faithful on RTX 5060 (Blackwell, SM 6.6) against v1.2.3-rtx5060 larp-shader.
#include "view_heap_layout.hlsli"

cbuffer UserData : register(b0, space0) { uint4 ud[2]; };
ByteAddressBuffer sr252 : register(t252, space1);
ByteAddressBuffer sr253 : register(t253, space1);
SamplerState s0 : register(s0, space0);

ByteAddressBuffer h_ByteAddressBuffer(uint i) { ByteAddressBuffer r = ResourceDescriptorHeap[i]; return r; }
Texture2D<float4> h_Texture2D_float4(uint i) { Texture2D<float4> r = ResourceDescriptorHeap[i]; return r; }
Texture2D<uint4> h_Texture2D_uint4(uint i) { Texture2D<uint4> r = ResourceDescriptorHeap[i]; return r; }
RWTexture2D<float4> h_RWTexture2D_float4(uint i) { RWTexture2D<float4> r = ResourceDescriptorHeap[i]; return r; }
Buffer<float4> h_Buffer_float4(uint i) { Buffer<float4> r = ResourceDescriptorHeap[i]; return r; }
RWTexture2D<uint4> h_RWTexture2D_uint4(uint i) { RWTexture2D<uint4> r = ResourceDescriptorHeap[i]; return r; }

groupshared uint g_lds[3];

[WaveSize(32)]
[numthreads(64, 1, 1)]
void main(uint3 _gid : SV_GroupID, uint3 _gtid : SV_GroupThreadID, uint _gidx : SV_GroupIndex)
{
    // Hoisted invariant table/shift loads
    uint h_t252_0 = sr252.Load(min(((ud[1].y >> 5u) << 2u), 2147483584u));
    uint h_t252_1 = sr252.Load(min((((ud[1].x + 5568u) >> 5u) << 2u), 2147483584u));
    uint h_t252_2 = sr252.Load(min((((ud[1].y + 192u) >> 5u) << 2u), 2147483584u));
    uint h_t252_3 = sr252.Load(min((((ud[1].y + 64u) >> 5u) << 2u), 2147483584u));
    uint h_t253_4 = sr253.Load(min((min(h_t252_0, 2097151u) << 2u), 2147483584u));
    uint v98 = 0u;
    uint v423 = 0u;
    uint v509 = 0u;
    uint v549 = 0u;
    uint v552 = 0u;
    uint v741 = 0u;
    uint v1009 = 0u;
    uint v1136 = 0u;
    uint v1182 = 0u;
    uint v1199 = 0u;
    uint v1200 = 0u;
    float v1216 = 0.0f;
    uint v1217 = 0u;
    uint v1218 = 0u;
    float v1219 = 0.0f;
    float v1220 = 0.0f;
    uint v1221 = 0u;
    uint v1222 = 0u;
    uint v1363 = 0u;
    float v1364 = 0.0f;
    uint v1365 = 0u;
    uint v1366 = 0u;
    uint v1367 = 0u;
    uint v1368 = 0u;
    uint v1369 = 0u;
    float v1370 = 0.0f;
    uint v1371 = 0u;
    float v1372 = 0.0f;
    uint v1373 = 0u;
    uint v1374 = 0u;
    float v1375 = 0.0f;
    float v1376 = 0.0f;
    uint v1377 = 0u;
    float v1378 = 0.0f;
    uint v1379 = 0u;
    uint v1471 = 0u;
    float v1472 = 0.0f;
    uint v1473 = 0u;
    uint v1474 = 0u;
    float v1475 = 0.0f;
    float v1476 = 0.0f;
    uint v1477 = 0u;
    uint v1478 = 0u;
    float v1479 = 0.0f;
    float v1480 = 0.0f;
    uint v1554 = 0u;
    float v1555 = 0.0f;
    uint v1556 = 0u;
    uint v1557 = 0u;
    uint v1558 = 0u;
    float v1559 = 0.0f;
    uint v1560 = 0u;
    float v1561 = 0.0f;
    uint v1562 = 0u;
    uint v1566 = 0u;
    float v1567 = 0.0f;
    uint v1568 = 0u;
    uint v1569 = 0u;
    uint v1570 = 0u;
    uint v1571 = 0u;
    uint v1572 = 0u;
    uint v1573 = 0u;
    float v1574 = 0.0f;
    uint v1575 = 0u;
    float v1576 = 0.0f;
    uint v1577 = 0u;
    uint v1578 = 0u;
    float v1579 = 0.0f;
    float v1580 = 0.0f;
    uint v1581 = 0u;
    uint v1685 = 0u;
    float v1686 = 0.0f;
    uint v1687 = 0u;
    uint v1688 = 0u;
    uint v1689 = 0u;
    uint v1690 = 0u;
    uint v1691 = 0u;
    uint v1692 = 0u;
    float v1693 = 0.0f;
    uint v1694 = 0u;
    float v1695 = 0.0f;
    uint v1696 = 0u;
    uint v1697 = 0u;
    float v1698 = 0.0f;
    float v1699 = 0.0f;
    uint v1700 = 0u;
    uint v1794 = 0u;
    float v1795 = 0.0f;
    uint v1796 = 0u;
    uint v1797 = 0u;
    uint v1798 = 0u;
    uint v1799 = 0u;
    uint v1800 = 0u;
    float v1801 = 0.0f;
    uint v1802 = 0u;
    float v1803 = 0.0f;
    uint v1804 = 0u;
    uint v1805 = 0u;
    float v1806 = 0.0f;
    float v1807 = 0.0f;
    uint v1971 = 0u;
    uint v1972 = 0u;
    uint v1973 = 0u;
    uint v1978 = 0u;
    float v1979 = 0.0f;
    uint v1980 = 0u;
    uint v1981 = 0u;
    uint v1982 = 0u;
    uint v1983 = 0u;
    uint v1984 = 0u;
    uint v1985 = 0u;
    uint v1986 = 0u;
    float v1987 = 0.0f;
    uint v1988 = 0u;
    float v1989 = 0.0f;
    uint v1990 = 0u;
    uint v1991 = 0u;
    float v1992 = 0.0f;
    float v1993 = 0.0f;
    uint v1994 = 0u;
    float v1995 = 0.0f;
    float v1996 = 0.0f;
    uint v2023 = 0u;
    float v2024 = 0.0f;
    uint v2025 = 0u;
    uint v2026 = 0u;
    uint v2027 = 0u;
    uint v2028 = 0u;
    uint v2029 = 0u;
    uint v2030 = 0u;
    uint v2031 = 0u;
    float v2032 = 0.0f;
    float v2033 = 0.0f;
    uint v2034 = 0u;
    uint v2035 = 0u;
    float v2036 = 0.0f;
    float v2037 = 0.0f;
    float v2038 = 0.0f;
    float v2039 = 0.0f;
    uint v2121 = 0u;
    float v2122 = 0.0f;
    uint v2123 = 0u;
    uint v2124 = 0u;
    uint v2125 = 0u;
    float v2126 = 0.0f;
    uint v2127 = 0u;
    uint v2128 = 0u;
    uint v2129 = 0u;
    uint v2130 = 0u;
    float v2131 = 0.0f;
    float v2132 = 0.0f;
    uint v2133 = 0u;
    uint v2134 = 0u;
    float v2135 = 0.0f;
    float v2136 = 0.0f;
    float v2137 = 0.0f;
    float v2138 = 0.0f;
    uint v2158 = 0u;
    uint v2159 = 0u;
    float v2227 = 0.0f;
    uint v2228 = 0u;
    uint v2229 = 0u;
    float v2230 = 0.0f;
    float v2231 = 0.0f;
    uint v2232 = 0u;
    float v2233 = 0.0f;
    uint v2235 = 0u;
    float v2236 = 0.0f;
    uint v2237 = 0u;
    uint v2238 = 0u;
    float v2239 = 0.0f;
    float v2240 = 0.0f;
    uint v2241 = 0u;
    float v2242 = 0.0f;
    uint v2244 = 0u;
    float v2245 = 0.0f;
    uint v2246 = 0u;
    uint v2247 = 0u;
    float v2248 = 0.0f;
    float v2249 = 0.0f;
    uint v2250 = 0u;
    float v2251 = 0.0f;
    uint v2333 = 0u;
    float v2334 = 0.0f;
    uint v2335 = 0u;
    float v2336 = 0.0f;
    float v2337 = 0.0f;
    uint v2338 = 0u;
    uint v2419 = 0u;
    float v2420 = 0.0f;
    uint v2421 = 0u;
    float v2422 = 0.0f;
    float v2423 = 0.0f;
    uint v2424 = 0u;
    uint v2434 = 0u;
    float v2435 = 0.0f;
    uint v2436 = 0u;
    uint v2437 = 0u;
    uint v2438 = 0u;
    float v2439 = 0.0f;
    float v2440 = 0.0f;
    uint v2441 = 0u;
    uint v2442 = 0u;
    uint v2443 = 0u;
    float v2444 = 0.0f;
    uint v2445 = 0u;
    float v2446 = 0.0f;
    uint v2447 = 0u;
    uint v2448 = 0u;
    float v2449 = 0.0f;
    float v2450 = 0.0f;
    float v2451 = 0.0f;
    float v2452 = 0.0f;
    uint v2455 = 0u;
    float v2456 = 0.0f;
    uint v2457 = 0u;
    uint v2458 = 0u;
    uint v2459 = 0u;
    float v2460 = 0.0f;
    float v2461 = 0.0f;
    uint v2462 = 0u;
    uint v2463 = 0u;
    uint v2464 = 0u;
    uint v2465 = 0u;
    float v2466 = 0.0f;
    uint v2467 = 0u;
    float v2468 = 0.0f;
    uint v2469 = 0u;
    uint v2470 = 0u;
    float v2471 = 0.0f;
    float v2472 = 0.0f;
    float v2473 = 0.0f;
    float v2474 = 0.0f;
    uint v2477 = 0u;
    float v2478 = 0.0f;
    uint v2479 = 0u;
    uint v2480 = 0u;
    uint v2481 = 0u;
    float v2482 = 0.0f;
    uint v2483 = 0u;
    uint v2484 = 0u;
    float v2485 = 0.0f;
    uint v2486 = 0u;
    uint v2487 = 0u;
    uint v2488 = 0u;
    uint v2489 = 0u;
    float v2490 = 0.0f;
    uint v2491 = 0u;
    float v2492 = 0.0f;
    uint v2493 = 0u;
    uint v2494 = 0u;
    float v2495 = 0.0f;
    float v2496 = 0.0f;
    uint v2497 = 0u;
    float v2498 = 0.0f;
    float v2499 = 0.0f;
    uint v2502 = 0u;
    uint v2503 = 0u;
    uint v2504 = 0u;
    float v2505 = 0.0f;
    uint v2506 = 0u;
    uint v2507 = 0u;
    uint v2508 = 0u;
    float v2509 = 0.0f;
    uint v2510 = 0u;
    uint v2511 = 0u;
    float v2512 = 0.0f;
    uint v2513 = 0u;
    uint v2514 = 0u;
    uint v2515 = 0u;
    uint v2516 = 0u;
    float v2517 = 0.0f;
    uint v2518 = 0u;
    float v2519 = 0.0f;
    uint v2520 = 0u;
    uint v2521 = 0u;
    float v2522 = 0.0f;
    float v2523 = 0.0f;
    uint v2524 = 0u;
    float v2525 = 0.0f;
    float v2526 = 0.0f;
    uint v2530 = 0u;
    uint v2531 = 0u;
    uint v2532 = 0u;
    float v2533 = 0.0f;
    uint v2534 = 0u;
    uint v2535 = 0u;
    uint v2536 = 0u;
    float v2537 = 0.0f;
    uint v2538 = 0u;
    uint v2539 = 0u;
    float v2540 = 0.0f;
    uint v2541 = 0u;
    uint v2542 = 0u;
    uint v2543 = 0u;
    float v2544 = 0.0f;
    uint v2545 = 0u;
    float v2546 = 0.0f;
    uint v2547 = 0u;
    uint v2548 = 0u;
    float v2549 = 0.0f;
    float v2550 = 0.0f;
    uint v2551 = 0u;
    float v2552 = 0.0f;
    float v2553 = 0.0f;
    uint v2554 = 0u;
    uint v2557 = 0u;
    uint v2558 = 0u;
    uint v2559 = 0u;
    float v2560 = 0.0f;
    uint v2561 = 0u;
    uint v2562 = 0u;
    uint v2563 = 0u;
    float v2564 = 0.0f;
    uint v2565 = 0u;
    uint v2566 = 0u;
    float v2567 = 0.0f;
    uint v2568 = 0u;
    uint v2569 = 0u;
    uint v2570 = 0u;
    uint v2571 = 0u;
    float v2572 = 0.0f;
    uint v2573 = 0u;
    float v2574 = 0.0f;
    uint v2575 = 0u;
    uint v2576 = 0u;
    float v2577 = 0.0f;
    float v2578 = 0.0f;
    uint v2579 = 0u;
    float v2580 = 0.0f;
    float v2581 = 0.0f;
    uint v2582 = 0u;
    uint v2583 = 0u;
    uint v2585 = 0u;
    uint v2586 = 0u;
    uint v2587 = 0u;
    float v2588 = 0.0f;
    uint v2589 = 0u;
    uint v2590 = 0u;
    uint v2591 = 0u;
    float v2592 = 0.0f;
    uint v2593 = 0u;
    uint v2594 = 0u;
    float v2595 = 0.0f;
    uint v2596 = 0u;
    uint v2597 = 0u;
    uint v2598 = 0u;
    uint v2599 = 0u;
    float v2600 = 0.0f;
    uint v2601 = 0u;
    float v2602 = 0.0f;
    uint v2603 = 0u;
    uint v2604 = 0u;
    float v2605 = 0.0f;
    float v2606 = 0.0f;
    uint v2607 = 0u;
    float v2608 = 0.0f;
    uint v2609 = 0u;
    float v2610 = 0.0f;
    float v2611 = 0.0f;
    uint v2612 = 0u;
    uint v2613 = 0u;
    uint v2614 = 0u;
    float v2615 = 0.0f;
    uint v2616 = 0u;
    float v2890 = 0.0f;
    float v2891 = 0.0f;
    float v2892 = 0.0f;
    uint v2893 = 0u;
    uint v2894 = 0u;
    float v2895 = 0.0f;
    uint v2896 = 0u;
    float v2897 = 0.0f;
    float v2898 = 0.0f;
    float v2899 = 0.0f;
    float v2900 = 0.0f;
    float v2901 = 0.0f;
    uint v3145 = 0u;
    float v3146 = 0.0f;
    uint v3147 = 0u;
    float v3148 = 0.0f;
    uint v3149 = 0u;
    uint v3150 = 0u;
    uint v3151 = 0u;
    float v3152 = 0.0f;
    uint v3153 = 0u;
    uint v3154 = 0u;
    float v3155 = 0.0f;
    uint v3156 = 0u;
    uint v3157 = 0u;
    float v3158 = 0.0f;
    uint v3160 = 0u;
    uint v3161 = 0u;
    uint v3162 = 0u;
    float v3163 = 0.0f;
    uint v3164 = 0u;
    float v3165 = 0.0f;
    float v3166 = 0.0f;
    uint v3167 = 0u;
    uint v3168 = 0u;
    uint v3169 = 0u;
    uint v3170 = 0u;
    float v3171 = 0.0f;
    uint v3172 = 0u;
    float v3173 = 0.0f;
    uint v3174 = 0u;
    uint v3175 = 0u;
    float v3176 = 0.0f;
    float v3177 = 0.0f;
    uint v3178 = 0u;
    uint v3179 = 0u;
    uint v3180 = 0u;
    float v3181 = 0.0f;
    float v3182 = 0.0f;
    uint v3183 = 0u;
    uint v3184 = 0u;
    float v3185 = 0.0f;
    uint v3186 = 0u;
    uint v3187 = 0u;
    float v3188 = 0.0f;
    uint v3190 = 0u;
    uint v3191 = 0u;
    uint v3192 = 0u;
    float v3193 = 0.0f;
    uint v3194 = 0u;
    float v3195 = 0.0f;
    float v3196 = 0.0f;
    uint v3197 = 0u;
    uint v3198 = 0u;
    uint v3199 = 0u;
    uint v3200 = 0u;
    float v3201 = 0.0f;
    uint v3202 = 0u;
    float v3203 = 0.0f;
    uint v3204 = 0u;
    uint v3205 = 0u;
    float v3206 = 0.0f;
    float v3207 = 0.0f;
    uint v3208 = 0u;
    uint v3209 = 0u;
    uint v3210 = 0u;
    uint v3211 = 0u;
    float v3212 = 0.0f;
    float v3213 = 0.0f;
    uint v3214 = 0u;
    uint v3215 = 0u;
    float v3216 = 0.0f;
    uint v3217 = 0u;
    uint v3218 = 0u;
    float v3219 = 0.0f;
    float v3340 = 0.0f;
    uint v3399 = 0u;
    uint v3400 = 0u;
    float v3401 = 0.0f;
    uint v3402 = 0u;
    float v3403 = 0.0f;
    uint v3406 = 0u;
    float v3407 = 0.0f;
    uint v3408 = 0u;
    float v3409 = 0.0f;
    uint v3410 = 0u;
    uint v3411 = 0u;
    uint v3412 = 0u;
    uint v3413 = 0u;
    float v3414 = 0.0f;
    float v3415 = 0.0f;
    uint v3416 = 0u;
    uint v3417 = 0u;
    float v3418 = 0.0f;
    float v3419 = 0.0f;
    uint v3420 = 0u;
    uint v3421 = 0u;
    uint v3422 = 0u;
    uint v3423 = 0u;
    float v3424 = 0.0f;
    float v3425 = 0.0f;
    uint v3426 = 0u;
    uint v3427 = 0u;
    float v3428 = 0.0f;
    uint v3429 = 0u;
    uint v3430 = 0u;
    float v3431 = 0.0f;
    float v3500 = 0.0f;
    uint v3501 = 0u;
    uint v3502 = 0u;
    float v3503 = 0.0f;
    uint v3504 = 0u;
    uint v3505 = 0u;
    float v3506 = 0.0f;
    uint v3573 = 0u;
    uint v3574 = 0u;
    uint v3575 = 0u;
    uint v3578 = 0u;
    uint v3579 = 0u;
    uint v3580 = 0u;
    uint v3581 = 0u;
    uint v3582 = 0u;
    float v3583 = 0.0f;
    uint v3584 = 0u;
    uint v3585 = 0u;
    float v3586 = 0.0f;
    uint v3587 = 0u;
    uint v3588 = 0u;
    float v3589 = 0.0f;
    uint v3590 = 0u;
    float v3591 = 0.0f;
    float v3592 = 0.0f;
    uint v3593 = 0u;
    float v3594 = 0.0f;
    uint v3595 = 0u;
    uint v3596 = 0u;
    uint v3597 = 0u;
    uint v3598 = 0u;
    float v3599 = 0.0f;
    uint v3600 = 0u;
    float v3601 = 0.0f;
    uint v3602 = 0u;
    uint v3603 = 0u;
    float v3604 = 0.0f;
    uint v3605 = 0u;
    float v3606 = 0.0f;
    uint v3607 = 0u;
    float v3608 = 0.0f;
    float v3609 = 0.0f;
    uint v3610 = 0u;
    uint v3611 = 0u;
    float v3612 = 0.0f;
    uint v3613 = 0u;
    uint v3615 = 0u;
    uint v3616 = 0u;
    uint v3617 = 0u;
    uint v3618 = 0u;
    uint v3619 = 0u;
    float v3620 = 0.0f;
    uint v3621 = 0u;
    uint v3622 = 0u;
    float v3623 = 0.0f;
    uint v3624 = 0u;
    uint v3625 = 0u;
    float v3626 = 0.0f;
    uint v3627 = 0u;
    float v3628 = 0.0f;
    uint v3629 = 0u;
    float v3630 = 0.0f;
    uint v3631 = 0u;
    uint v3632 = 0u;
    float v3633 = 0.0f;
    uint v3634 = 0u;
    float v3635 = 0.0f;
    uint v3636 = 0u;
    uint v3637 = 0u;
    uint v3638 = 0u;
    float v3639 = 0.0f;
    uint v3640 = 0u;
    float v3641 = 0.0f;
    uint v3642 = 0u;
    float v3643 = 0.0f;
    uint v3644 = 0u;
    float v3645 = 0.0f;
    uint v3646 = 0u;
    float v3647 = 0.0f;
    float v3648 = 0.0f;
    float v3649 = 0.0f;
    uint v3650 = 0u;
    uint v3651 = 0u;
    float v3652 = 0.0f;
    uint v3653 = 0u;
    uint v3654 = 0u;
    uint v3773 = 0u;
    uint v3774 = 0u;
    uint v3775 = 0u;
    uint v3776 = 0u;
    float v3777 = 0.0f;
    uint v3778 = 0u;
    uint v3779 = 0u;
    float v3780 = 0.0f;
    uint v3781 = 0u;
    uint v3782 = 0u;
    uint v3783 = 0u;
    float v3784 = 0.0f;
    uint v3785 = 0u;
    float v3786 = 0.0f;
    uint v3787 = 0u;
    float v3788 = 0.0f;
    uint v3789 = 0u;
    float v3790 = 0.0f;
    float v3791 = 0.0f;
    float v3792 = 0.0f;
    float v3793 = 0.0f;
    uint v3794 = 0u;
    uint v3795 = 0u;
    float v3796 = 0.0f;
    uint v3797 = 0u;
    uint v3798 = 0u;
    uint v3799 = 0u;
    uint v3905 = 0u;
    float v3906 = 0.0f;
    uint v3907 = 0u;
    uint v3908 = 0u;
    float v3909 = 0.0f;
    uint v3910 = 0u;
    uint v3958 = 0u;
    float v3959 = 0.0f;
    uint v3960 = 0u;
    uint v4122 = 0u;
    uint v4124 = 0u;
    uint v4140 = 0u;
    uint v4141 = 0u;
    uint v4209 = 0u;
    uint v4217 = 0u;
    uint v4218 = 0u;
    uint v4220 = 0u;
    uint v4221 = 0u;
    uint v4297 = 0u;
    uint v4299 = 0u;
    uint v4306 = 0u;
    uint v4373 = 0u;
    uint v4374 = 0u;
    float v4447 = 0.0f;
    float v4448 = 0.0f;
    float v4449 = 0.0f;
    uint v4494 = 0u;
    uint v4495 = 0u;
    uint v4496 = 0u;
    uint v4552 = 0u;
    uint v4553 = 0u;
    uint v4554 = 0u;
    uint v4628 = 0u;
    uint v4629 = 0u;
    uint v4630 = 0u;
    uint v4690 = 0u;
    uint v4691 = 0u;
    uint v4692 = 0u;
    uint v4771 = 0u;
    uint v4772 = 0u;
    float v4773 = 0.0f;
    uint v4774 = 0u;
    uint v4776 = 0u;
    uint v4777 = 0u;
    float v4778 = 0.0f;
    uint v4779 = 0u;
    float v4822 = 0.0f;
    float v4823 = 0.0f;
    float v4824 = 0.0f;
    uint v4825 = 0u;
    float v4841 = 0.0f;
    float v4842 = 0.0f;
    float v4843 = 0.0f;
    uint v4844 = 0u;
    uint v5038 = 0u;
    uint v5076 = 0u;
    uint v5114 = 0u;
    float v5197 = 0.0f;
    uint v5198 = 0u;
    uint v5199 = 0u;
    uint v5200 = 0u;
    uint v5201 = 0u;
    float v5269 = 0.0f;
    uint v5270 = 0u;
    uint v5271 = 0u;
    uint v5272 = 0u;
    uint v5273 = 0u;
    float v5275 = 0.0f;
    uint v5276 = 0u;
    uint v5277 = 0u;
    uint v5278 = 0u;
    uint v5279 = 0u;
    float v5344 = 0.0f;
    float v5345 = 0.0f;
    float v5346 = 0.0f;
    float v5347 = 0.0f;
    uint v5348 = 0u;
    uint v5349 = 0u;
    float v5350 = 0.0f;
    float v5351 = 0.0f;
    uint v5352 = 0u;
    uint v5353 = 0u;
    float v5355 = 0.0f;
    float v5356 = 0.0f;
    float v5357 = 0.0f;
    float v5358 = 0.0f;
    uint v5359 = 0u;
    uint v5360 = 0u;
    float v5361 = 0.0f;
    float v5362 = 0.0f;
    uint v5363 = 0u;
    uint v5364 = 0u;
    uint v5514 = 0u;
    uint v5552 = 0u;
    uint v5590 = 0u;
    uint v5670 = 0u;
    float v5735 = 0.0f;
    float v5736 = 0.0f;
    float v5737 = 0.0f;
    float v5738 = 0.0f;
    float v5739 = 0.0f;
    uint v5740 = 0u;
    float v5742 = 0.0f;
    float v5743 = 0.0f;
    float v5744 = 0.0f;
    float v5745 = 0.0f;
    float v5746 = 0.0f;
    uint v5747 = 0u;
    uint v5908 = 0u;
    uint v5946 = 0u;
    uint v5984 = 0u;
    uint v6064 = 0u;
    float v6129 = 0.0f;
    float v6130 = 0.0f;
    float v6131 = 0.0f;
    float v6132 = 0.0f;
    float v6133 = 0.0f;
    uint v6134 = 0u;
    float v6136 = 0.0f;
    float v6137 = 0.0f;
    float v6138 = 0.0f;
    float v6139 = 0.0f;
    float v6140 = 0.0f;
    uint v6141 = 0u;
    float v6159 = 0.0f;
    float v6160 = 0.0f;
    float v6161 = 0.0f;
    float v6162 = 0.0f;
    float v6163 = 0.0f;
    float v6164 = 0.0f;
    float v6165 = 0.0f;
    float v6166 = 0.0f;
    float v6167 = 0.0f;
    float v6168 = 0.0f;
    uint v6216 = 0u;
    uint v6219 = 0u;
    uint v6313 = 0u;
    uint v6314 = 0u;
    float v6315 = 0.0f;
    uint v6577 = 0u;
    uint v58 = 0u;
    uint v60 = 0u;
    uint v25 = 0u;
    float v73 = 0.0f;
    uint v17 = 0u;
    bool v102 = false;
    uint v10 = 0u;
    uint v77 = 0u;
    uint v326 = 0u;
    float v333 = 0.0f;
    uint v450 = 0u;
    uint v440 = 0u;
    bool v496 = false;
    bool v479 = false;
    bool v427 = false;
    uint v536 = 0u;
    uint v426 = 0u;
    bool v100 = false;
    bool v99 = false;
    bool v334 = false;
    float v284 = 0.0f;
    float v285 = 0.0f;
    float v286 = 0.0f;
    float v754 = 0.0f;
    float v803 = 0.0f;
    uint v593 = 0u;
    uint v583 = 0u;
    float v663 = 0.0f;
    uint v40 = 0u;
    uint v41 = 0u;
    float v721 = 0.0f;
    float v1162 = 0.0f;
    float v1149 = 0.0f;
    bool v1165 = false;
    bool v1164 = false;
    bool v1169 = false;
    float v1077 = 0.0f;
    float v1109 = 0.0f;
    bool v1115 = false;
    uint v664 = 0u;
    float v1098 = 0.0f;
    float v1126 = 0.0f;
    float v920 = 0.0f;
    float v820 = 0.0f;
    float v911 = 0.0f;
    float v775 = 0.0f;
    float v915 = 0.0f;
    float v825 = 0.0f;
    float v824 = 0.0f;
    bool v1232 = false;
    float v822 = 0.0f;
    uint v1391 = 0u;
    float v1410 = 0.0f;
    float v1390 = 0.0f;
    bool v1395 = false;
    float v1398 = 0.0f;
    bool v1401 = false;
    float v1415 = 0.0f;
    float v1417 = 0.0f;
    bool v1418 = false;
    bool v1406 = false;
    bool v1396 = false;
    bool v1382 = false;
    bool v1584 = false;
    bool v1703 = false;
    uint v244 = 0u;
    uint v234 = 0u;
    bool v1810 = false;
    float v265 = 0.0f;
    float v267 = 0.0f;
    float v269 = 0.0f;
    bool v1999 = false;
    bool v2042 = false;
    bool v2149 = false;
    uint v2140 = 0u;
    uint v921 = 0u;
    uint v916 = 0u;
    uint v2255 = 0u;
    uint v826 = 0u;
    bool v1228 = false;
    uint v2673 = 0u;
    float v2780 = 0.0f;
    float v2776 = 0.0f;
    float v2784 = 0.0f;
    float v2749 = 0.0f;
    float v2740 = 0.0f;
    float v2757 = 0.0f;
    float v1061 = 0.0f;
    float v1057 = 0.0f;
    float v1066 = 0.0f;
    float v323 = 0.0f;
    float v2676 = 0.0f;
    uint v2919 = 0u;
    uint v2920 = 0u;
    bool v2648 = false;
    uint v2647 = 0u;
    uint v788 = 0u;
    float v1022 = 0.0f;
    bool v3224 = false;
    uint v3432 = 0u;
    float v898 = 0.0f;
    bool v1224 = false;
    float v720 = 0.0f;
    uint v700 = 0u;
    uint v701 = 0u;
    float v719 = 0.0f;
    bool v3839 = false;
    float v327 = 0.0f;
    uint v3806 = 0u;
    uint v4080 = 0u;
    float v3819 = 0.0f;
    bool v4088 = false;
    bool v4010 = false;
    float v4012 = 0.0f;
    float v3823 = 0.0f;
    uint v3824 = 0u;
    bool v4040 = false;
    float v4044 = 0.0f;
    uint v4238 = 0u;
    float v4253 = 0.0f;
    uint v4246 = 0u;
    float v683 = 0.0f;
    uint v210 = 0u;
    float v682 = 0.0f;
    uint v3807 = 0u;
    bool v4243 = false;
    float v4235 = 0.0f;
    float v4340 = 0.0f;
    uint v4353 = 0u;
    uint v4355 = 0u;
    bool v4347 = false;
    uint v4024 = 0u;
    uint v4031 = 0u;
    uint v4038 = 0u;
    float v4381 = 0.0f;
    float v4379 = 0.0f;
    float v4383 = 0.0f;
    uint v4066 = 0u;
    uint v4059 = 0u;
    uint v4073 = 0u;
    bool v4316 = false;
    float v4411 = 0.0f;
    float v4418 = 0.0f;
    float v4425 = 0.0f;
    bool v3979 = false;
    float v4412 = 0.0f;
    float v4405 = 0.0f;
    float v4419 = 0.0f;
    bool v4223 = false;
    float v4045 = 0.0f;
    uint v4222 = 0u;
    bool v4342 = false;
    uint v4555 = 0u;
    uint v4083 = 0u;
    uint v4242 = 0u;
    uint v4728 = 0u;
    uint v4730 = 0u;
    bool v553 = false;
    uint v4391 = 0u;
    uint v4699 = 0u;
    uint v4233 = 0u;
    float v3805 = 0.0f;
    float v3962 = 0.0f;
    bool v4345 = false;
    bool v4784 = false;
    uint v4241 = 0u;
    bool v4632 = false;
    float v4803 = 0.0f;
    uint v476 = 0u;
    uint v477 = 0u;
    uint v494 = 0u;
    bool v3836 = false;
    float v628 = 0.0f;
    float v714 = 0.0f;
    float v635 = 0.0f;
    float v649 = 0.0f;
    float v656 = 0.0f;
    float v621 = 0.0f;
    float v715 = 0.0f;
    float v642 = 0.0f;
    float v4992 = 0.0f;
    float v4988 = 0.0f;
    float v4952 = 0.0f;
    float v4996 = 0.0f;
    uint v709 = 0u;
    float v3834 = 0.0f;
    float v3838 = 0.0f;
    float v3830 = 0.0f;
    float v906 = 0.0f;
    bool v863 = false;
    float v4806 = 0.0f;
    bool v5115 = false;
    bool v4997 = false;
    bool v5117 = false;
    bool v4898 = false;
    float v678 = 0.0f;
    float v671 = 0.0f;
    float v607 = 0.0f;
    float v614 = 0.0f;
    float v600 = 0.0f;
    float v5468 = 0.0f;
    float v5464 = 0.0f;
    float v5428 = 0.0f;
    float v5472 = 0.0f;
    bool v5591 = false;
    bool v5473 = false;
    bool v5593 = false;
    bool v5366 = false;
    float v5862 = 0.0f;
    float v5858 = 0.0f;
    float v5822 = 0.0f;
    float v5866 = 0.0f;
    bool v5985 = false;
    bool v5867 = false;
    bool v5987 = false;
    bool v5768 = false;
    bool v4753 = false;
    bool v4754 = false;
    float v3981 = 0.0f;
    float v4782 = 0.0f;
    bool v4751 = false;
    bool v6220 = false;
    bool v4556 = false;
    float v3817 = 0.0f;
    float v4051 = 0.0f;
    uint v3815 = 0u;
    uint v4074 = 0u;
    uint v3816 = 0u;
    uint v4050 = 0u;
    bool v3811 = false;
    bool v4325 = false;
    float v4344 = 0.0f;
    bool v4350 = false;
    bool v4358 = false;
    uint v4376 = 0u;
    bool v4380 = false;
    bool v4382 = false;
    bool v4384 = false;
    uint v18 = 0u;
    uint v6531 = 0u;
    uint v6529 = 0u;
    uint v74 = 0u;
    uint v1104 = 0u;
    uint v1045 = 0u;
    uint v805 = 0u;
    uint v807 = 0u;
    uint v1110 = 0u;
    uint v1163 = 0u;
    uint v1231 = 0u;
    float v679 = 0.0f;
    uint v891 = 0u;
    uint v774 = 0u;
    uint v1227 = 0u;
    uint v802 = 0u;
    float v755 = 0.0f;
    uint v821 = 0u;
    float v757 = 0.0f;
    uint v1399 = 0u;
    uint v1411 = 0u;
    uint v1409 = 0u;
    uint v1389 = 0u;
    uint v1381 = 0u;
    uint v823 = 0u;
    uint v1583 = 0u;
    uint v1702 = 0u;
    uint v899 = 0u;
    uint v772 = 0u;
    uint v905 = 0u;
    uint v888 = 0u;
    uint v1809 = 0u;
    uint v1872 = 0u;
    float v1870 = 0.0f;
    uint v1883 = 0u;
    uint v1831 = 0u;
    uint v1916 = 0u;
    float v1923 = 0.0f;
    uint v1958 = 0u;
    float v1939 = 0.0f;
    float v1955 = 0.0f;
    uint v1998 = 0u;
    uint v266 = 0u;
    uint v268 = 0u;
    uint v2041 = 0u;
    uint v2258 = 0u;
    uint v2256 = 0u;
    uint v2257 = 0u;
    float v2259 = 0.0f;
    float v2253 = 0.0f;
    float v2254 = 0.0f;
    uint v681 = 0u;
    uint v2785 = 0u;
    float v2718 = 0.0f;
    float v2719 = 0.0f;
    float v2720 = 0.0f;
    float v2932 = 0.0f;
    uint v2934 = 0u;
    float v1047 = 0.0f;
    uint v324 = 0u;
    uint v1067 = 0u;
    uint v1062 = 0u;
    float v2669 = 0.0f;
    uint v1023 = 0u;
    uint v2671 = 0u;
    uint v2941 = 0u;
    uint v2956 = 0u;
    uint v2951 = 0u;
    float v2946 = 0.0f;
    uint v2631 = 0u;
    float v2645 = 0.0f;
    uint v2625 = 0u;
    float v3342 = 0.0f;
    uint v3225 = 0u;
    uint v3236 = 0u;
    uint v3344 = 0u;
    float v3439 = 0.0f;
    uint v270 = 0u;
    uint v1223 = 0u;
    uint v3820 = 0u;
    uint v4257 = 0u;
    float v4801 = 0.0f;
    float v4802 = 0.0f;
    uint v685 = 0u;
    uint v687 = 0u;
    uint v1 = _gid.x;
    uint v2 = _gid.y;
    uint v3 = WaveGetLaneIndex();
    g_lds[2u] = 0u;
    GroupMemoryBarrierWithGroupSync();
    bool v5 = (v3 == 0u);
    uint v6 = (v5 ? 32u : 0u);
    uint v7 = 0u;
    InterlockedAdd(g_lds[2u], v6, v7);
    uint v8 = WaveReadLaneFirst(v7);
    uint v9 = (v8 + v3);
    v10 = (v9 & 63u);
    uint v11 = (v9 >> 6u);
    uint v12 = (v9 & 21u);
    uint v13 = (v10 << 15u);
    v17 = ud[1].y;
    v18 = ud[1].z;
    uint v19 = (v13 & 1431633920u);
    uint v20 = (v19 | v12);
    uint v21 = (v20 >> 1u);
    uint v22 = (v21 | v20);
    uint v23 = (858993459u & v22);
    uint v24 = (v23 >> 2u);
    v25 = ud[1].x;
    uint v26 = (v25 + 5664u);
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
    v40 = (v37 ? v39 : 0u);
    v41 = min(v38, NULL_SLOT);
    uint v44 = (v40 + 2512u);
    uint v45 = min(v44, 2147483584u);
    float4 v46 = asfloat(h_ByteAddressBuffer(v41).Load4(v45));
    float v47 = v46.z;
    float v48 = WaveReadLaneFirst(v47);
    uint v49 = asuint(v48);
    uint v50 = (v24 | v23);
    uint v51 = (252645135u & v50);
    uint v52 = (v51 >> 4u);
    uint v53 = (v52 | v51);
    bool v54 = (v49 == 0u);
    uint v55 = (255u & v53);
    uint v56 = ((v53 >> 16u) & 255u);
    uint v57 = (v1 << 3u);
    v58 = (v57 + v55);
    uint v59 = (v2 << 3u);
    v60 = (v59 + v56);
    uint v61 = (v25 + 3520u);
    uint v62 = (v61 >> 5u);
    uint v63 = (v62 << 2u);
    uint v64 = v63;
    float4 v65 = float4(asfloat(sr252.Load(v64)), 0.0f, 0.0f, 0.0f);
    float v66 = v65.x;
    float v67 = WaveReadLaneFirst(v66);
    uint v68 = asuint(v67);
    uint v69 = min(v68, NULL_SLOT);
    float4 v72 = h_Texture2D_float4(v69).Load(int3(int(v58), int(v60), int(0u)));
    v73 = v72.x;
    v74 = asuint(v73);
    v77 = (v11 << 1u);
    if (v54)
    {
        v98 = 0u;
    }
    else
    {
        uint v79 = (v58 >> 4u);
        uint v80 = (v60 >> 4u);
        uint v81 = (v25 + 1664u);
        uint v82 = (v81 >> 5u);
        uint v83 = (v82 << 2u);
        uint v84 = v83;
        float4 v85 = float4(asfloat(sr252.Load(v84)), 0.0f, 0.0f, 0.0f);
        float v86 = v85.x;
        float v87 = WaveReadLaneFirst(v86);
        uint v88 = asuint(v87);
        uint v89 = min(v88, NULL_SLOT);
        uint4 v92 = h_Texture2D_uint4(v89).Load(int3(int(v79), int(v80), int(0u)));
        uint v93 = v92.x;
        bool v94 = (0u != v93);
        uint v95 = (v94 ? 1u : 0u);
        v98 = v95;
    }
    v99 = (0.0f == v73);
    v100 = (0u != v98);
    bool v101 = (0.0f != v73);
    v102 = (v100 ? false : v101);
    if (!(v102))
    {
        float v109 = WaveReadLaneFirst(asfloat(h_t252_0));
        uint v110 = asuint(v109);
        uint v111 = (v110 >> 31u);
        bool v112 = (v111 != 0u);
        uint v113 = (v112 ? HEAP_VIEW_SLOT : v110);
        uint v114 = (v110 << 4u);
        uint v115 = min(v113, NULL_SLOT);
        float v123 = WaveReadLaneFirst(asfloat(h_t253_4));
        uint v124 = asuint(v123);
        uint v125 = (v112 ? v114 : v124);
        uint v129 = (v125 + 68u);
        float2 _cl0 = asfloat(h_ByteAddressBuffer(v115).Load2(v129));
        float v131 = _cl0.x;
        float v132 = WaveReadLaneFirst(v131);
        float v138 = _cl0.y;
        float v139 = WaveReadLaneFirst(v138);
        float v146 = WaveReadLaneFirst(asfloat(h_t252_3));
        uint v147 = asuint(v146);
        uint v148 = min(v147, NULL_SLOT);
        h_RWTexture2D_float4(v148)[uint2(v58, v60)] = float4(1.0f, 1.0f, 1.0f, 1.0f);
        float v151 = float(v58);
        float v153 = (v132 + -1.0f);
        float v160 = min(v151, v153);
        float v161 = float(v60);
        uint v163 = uint(v160);
        float v164 = (v139 + -1.0f);
        float v171 = min(v161, v164);
        uint v172 = uint(v171);
        uint v173 = (v17 + 224u);
        uint v174 = (v173 >> 5u);
        uint v175 = (v174 << 2u);
        uint v176 = v175;
        float4 v177 = float4(asfloat(sr252.Load(v176)), 0.0f, 0.0f, 0.0f);
        float v178 = v177.x;
        float v179 = WaveReadLaneFirst(v178);
        uint v180 = asuint(v179);
        uint v181 = min(v180, NULL_SLOT);
        h_RWTexture2D_float4(v181)[uint2(v163, v172)] = float4(0.0f, 0.0f, 0.0f, 0.0f);
        uint v184 = (v17 + 128u);
        uint v185 = (v184 >> 5u);
        uint v186 = (v185 << 2u);
        uint v187 = v186;
        float4 v188 = float4(asfloat(sr252.Load(v187)), 0.0f, 0.0f, 0.0f);
        float v189 = v188.x;
        float v190 = WaveReadLaneFirst(v189);
        uint v191 = asuint(v190);
        uint v192 = min(v191, NULL_SLOT);
        h_RWTexture2D_float4(v192)[uint2(v163, v172)] = float4(0.0f, 0.0f, 0.0f, 0.0f);
        float v201 = WaveReadLaneFirst(asfloat(h_t252_2));
        uint v202 = asuint(v201);
        uint v203 = min(v202, NULL_SLOT);
        h_RWTexture2D_float4(v203)[uint2(v58, v60)] = float4(0.0f, 0.0f, 0.0f, 0.0f);
    }
    uint4 v207 = WaveActiveBallot(v102);
    uint v208 = v207.x;
    uint v209 = (v10 >> 5u);
    v210 = (v77 + v209);
    g_lds[v210] = v208;
    GroupMemoryBarrierWithGroupSync();
    uint v212 = (v77 + 1u);
    uint v215 = g_lds[v77];
    uint v216 = g_lds[v212];
    GroupMemoryBarrierWithGroupSync();
    uint v217 = countbits(v215);
    uint v218 = countbits(v216);
    uint v219 = (v217 + v218);
    bool v220 = (v219 != 0u);
    if (v220)
    {
        uint v222 = (v25 + 704u);
        uint v223 = (v222 >> 5u);
        uint v224 = (v223 << 2u);
        uint v225 = v224;
        float4 v226 = float4(asfloat(sr252.Load(v225)), 0.0f, 0.0f, 0.0f);
        float v227 = v226.x;
        float v228 = WaveReadLaneFirst(v227);
        uint v229 = asuint(v228);
        uint v230 = (v229 >> 31u);
        bool v231 = (v230 != 0u);
        uint v232 = (v231 ? HEAP_VIEW_SLOT : v229);
        uint v233 = (v229 << 4u);
        v234 = min(v232, NULL_SLOT);
        uint v237 = min(v229, 2097151u);
        uint v238 = (v237 << 2u);
        uint v239 = v238;
        float4 v240 = float4(asfloat(sr253.Load(v239)), 0.0f, 0.0f, 0.0f);
        float v241 = v240.x;
        float v242 = WaveReadLaneFirst(v241);
        uint v243 = asuint(v242);
        v244 = (v231 ? v233 : v243);
        uint v248 = (v244 + 504u);
        float4 v249 = float4(asfloat(h_ByteAddressBuffer(v234).Load(v248)), 0.0f, 0.0f, 0.0f);
        float v250 = v249.x;
        float v251 = WaveReadLaneFirst(v250);
        uint v252 = asuint(v251);
        uint v253 = (v25 + 2336u);
        uint v254 = (v253 >> 5u);
        uint v255 = (v254 << 2u);
        uint v256 = v255;
        float4 v257 = float4(asfloat(sr252.Load(v256)), 0.0f, 0.0f, 0.0f);
        float v258 = v257.x;
        float v259 = WaveReadLaneFirst(v258);
        uint v260 = asuint(v259);
        uint v261 = min(v260, NULL_SLOT);
        float4 v264 = h_Texture2D_float4(v261).Load(int3(int(v58), int(v60), int(0u)));
        v265 = v264.x;
        v266 = asuint(v265);
        v267 = v264.y;
        v268 = asuint(v267);
        v269 = v264.z;
        v270 = asuint(v269);
        float v271 = v264.w;
        uint v272 = (v25 + 3488u);
        uint v273 = (v272 >> 5u);
        uint v274 = (v273 << 2u);
        uint v275 = v274;
        float4 v276 = float4(asfloat(sr252.Load(v275)), 0.0f, 0.0f, 0.0f);
        float v277 = v276.x;
        float v278 = WaveReadLaneFirst(v277);
        uint v279 = asuint(v278);
        uint v280 = min(v279, NULL_SLOT);
        float4 v283 = h_Texture2D_float4(v280).Load(int3(int(v58), int(v60), int(0u)));
        v284 = v283.x;
        v285 = v283.y;
        v286 = v283.z;
        float v287 = v283.w;
        uint v288 = (v252 >> 16u);
        uint16_t v289 = uint16_t(v288);
        float16_t v290 = asfloat16(v289);
        float v291 = float(v290);
        float v292 = (asfloat(0x80000000u) - v291);
        float v293 = mad(0.503921568f, 1.0f, v292);
        float v294 = (1.0f / v293);
        uint v295 = asuint(v294);
        uint v296 = (2147483647u & v295);
        uint v297 = (v295 >> 23u);
        uint v298 = (v297 & 255u);
        uint v299 = (v295 & 8388607u);
        uint v300 = (v295 >> 31u);
        bool v301 = (v298 == 0u);
        bool v302 = (v298 == 255u);
        bool v303 = (v299 == 0u);
        uint v304 = (v295 & 4194304u);
        bool v305 = (v304 != 0u);
        uint v306 = (v303 ? 6u : 7u);
        uint v307 = (v301 ? v306 : 8u);
        uint v308 = (v302 ? 9u : v307);
        uint v309 = (11u - v308);
        bool v310 = (v300 != 0u);
        uint v311 = (v310 ? v309 : v308);
        uint v312 = (v305 ? 1u : 0u);
        bool v313 = (v299 != 0u);
        bool v314 = (v313 && v302);
        uint v315 = (v314 ? v312 : v311);
        uint v316 = (516u >> v315);
        uint v317 = (v316 & 1u);
        bool v318 = (v317 != 0u);
        uint v319 = (v318 ? v296 : v295);
        float v322 = (255.0f * v271);
        v323 = (1.0f - v287);
        v324 = asuint(v323);
        uint v325 = uint(v322);
        v326 = (31u & v325);
        v327 = asfloat(v319);
        float v332 = (v327 * v323);
        v333 = saturate(v332);
        v334 = (0u == v326);
        bool v335 = (0u != v326);
        if (v335)
        {
            bool v338 = (1u != v326);
            if (v338)
            {
                bool v341 = (2u != v326);
                if (v341)
                {
                    bool v344 = (3u != v326);
                    if (v344)
                    {
                        bool v347 = (4u != v326);
                        if (v347)
                        {
                            bool v350 = (5u != v326);
                            if (v350)
                            {
                                bool v353 = (6u != v326);
                                if (v353)
                                {
                                    bool v356 = (7u != v326);
                                    if (v356)
                                    {
                                        bool v359 = (8u != v326);
                                        if (v359)
                                        {
                                            bool v362 = (9u != v326);
                                            if (v362)
                                            {
                                                bool v365 = (10u != v326);
                                                if (v365)
                                                {
                                                    bool v368 = (11u != v326);
                                                    if (v368)
                                                    {
                                                        bool v371 = (12u != v326);
                                                        if (v371)
                                                        {
                                                            bool v374 = (28u != v326);
                                                            if (v374)
                                                            {
                                                                bool v377 = (29u != v326);
                                                                if (v377)
                                                                {
                                                                    bool v380 = (13u != v326);
                                                                    if (v380)
                                                                    {
                                                                        bool v383 = (14u != v326);
                                                                        if (v383)
                                                                        {
                                                                            bool v386 = (15u != v326);
                                                                            if (v386)
                                                                            {
                                                                                bool v389 = (16u != v326);
                                                                                if (v389)
                                                                                {
                                                                                    bool v392 = (17u != v326);
                                                                                    if (v392)
                                                                                    {
                                                                                        bool v395 = (18u != v326);
                                                                                        if (v395)
                                                                                        {
                                                                                            bool v398 = (19u != v326);
                                                                                            if (v398)
                                                                                            {
                                                                                                bool v401 = (20u != v326);
                                                                                                if (v401)
                                                                                                {
                                                                                                    bool v404 = (21u != v326);
                                                                                                    if (v404)
                                                                                                    {
                                                                                                        bool v407 = (22u != v326);
                                                                                                        if (v407)
                                                                                                        {
                                                                                                            bool v410 = (23u != v326);
                                                                                                            if (v410)
                                                                                                            {
                                                                                                                bool v413 = (24u != v326);
                                                                                                                uint v414 = (v413 ? 33280u : 32832u);
                                                                                                                bool v415 = (25u != v326);
                                                                                                                bool v416 = (27u == v326);
                                                                                                                bool v417 = (v415 && v413);
                                                                                                                uint v418 = (v416 ? 135184u : 0u);
                                                                                                                bool v419 = (26u != v326);
                                                                                                                uint v420 = (v419 ? v418 : 135168u);
                                                                                                                uint v421 = (v417 ? v420 : v414);
                                                                                                                v423 = v421;
                                                                                                            }
                                                                                                            else
                                                                                                            {
                                                                                                                v423 = 576u;
                                                                                                            }
                                                                                                        }
                                                                                                        else
                                                                                                        {
                                                                                                            v423 = 1570u;
                                                                                                        }
                                                                                                    }
                                                                                                    else
                                                                                                    {
                                                                                                        v423 = 1058u;
                                                                                                    }
                                                                                                }
                                                                                                else
                                                                                                {
                                                                                                    v423 = 10u;
                                                                                                }
                                                                                            }
                                                                                            else
                                                                                            {
                                                                                                v423 = 44u;
                                                                                            }
                                                                                        }
                                                                                        else
                                                                                        {
                                                                                            v423 = 12u;
                                                                                        }
                                                                                    }
                                                                                    else
                                                                                    {
                                                                                        v423 = 4097u;
                                                                                    }
                                                                                }
                                                                                else
                                                                                {
                                                                                    v423 = 3u;
                                                                                }
                                                                            }
                                                                            else
                                                                            {
                                                                                v423 = 98305u;
                                                                            }
                                                                        }
                                                                        else
                                                                        {
                                                                            v423 = 32769u;
                                                                        }
                                                                    }
                                                                    else
                                                                    {
                                                                        v423 = 5u;
                                                                    }
                                                                }
                                                                else
                                                                {
                                                                    v423 = 8224u;
                                                                }
                                                            }
                                                            else
                                                            {
                                                                v423 = 262144u;
                                                            }
                                                        }
                                                        else
                                                        {
                                                            v423 = 98304u;
                                                        }
                                                    }
                                                    else
                                                    {
                                                        v423 = 32768u;
                                                    }
                                                }
                                                else
                                                {
                                                    v423 = 16384u;
                                                }
                                            }
                                            else
                                            {
                                                v423 = 512u;
                                            }
                                        }
                                        else
                                        {
                                            v423 = 4096u;
                                        }
                                    }
                                    else
                                    {
                                        v423 = 8u;
                                    }
                                }
                                else
                                {
                                    v423 = 128u;
                                }
                            }
                            else
                            {
                                v423 = 16u;
                            }
                        }
                        else
                        {
                            v423 = 64u;
                        }
                    }
                    else
                    {
                        v423 = 2u;
                    }
                }
                else
                {
                    v423 = 4u;
                }
            }
            else
            {
                v423 = 1u;
            }
        }
        else
        {
            v423 = 0u;
        }
        uint v424 = (v60 >> 4u);
        uint v425 = (v423 >> 10u);
        v426 = (1u & v425);
        v427 = (1u == v426);
        uint v428 = (v25 + 768u);
        uint v429 = (v428 >> 5u);
        uint v430 = (v429 << 2u);
        uint v431 = v430;
        float4 v432 = float4(asfloat(sr252.Load(v431)), 0.0f, 0.0f, 0.0f);
        float v433 = v432.x;
        float v434 = WaveReadLaneFirst(v433);
        uint v435 = asuint(v434);
        uint v436 = (v435 >> 31u);
        bool v437 = (v436 != 0u);
        uint v438 = (v437 ? HEAP_VIEW_SLOT : v435);
        uint v439 = (v435 << 4u);
        v440 = min(v438, NULL_SLOT);
        uint v443 = min(v435, 2097151u);
        uint v444 = (v443 << 2u);
        uint v445 = v444;
        float4 v446 = float4(asfloat(sr253.Load(v445)), 0.0f, 0.0f, 0.0f);
        float v447 = v446.x;
        float v448 = WaveReadLaneFirst(v447);
        uint v449 = asuint(v448);
        v450 = (v437 ? v439 : v449);
        uint v454 = (v450 + 900u);
        float2 _cl1 = asfloat(h_ByteAddressBuffer(v440).Load2(v454));
        float v456 = _cl1.x;
        float v457 = WaveReadLaneFirst(v456);
        uint v458 = asuint(v457);
        float v464 = _cl1.y;
        float v465 = WaveReadLaneFirst(v464);
        uint v466 = asuint(v465);
        uint v470 = (v450 + 1608u);
        float4 v471 = float4(asfloat(h_ByteAddressBuffer(v440).Load(v470)), 0.0f, 0.0f, 0.0f);
        float v472 = v471.x;
        float v473 = WaveReadLaneFirst(v472);
        uint v474 = (v458 + 4294967295u);
        uint v475 = (v466 + 4294967295u);
        v476 = min(v474, v58);
        v477 = min(v475, v424);
        bool v478 = (0.999000013f > v473);
        v479 = (0.0f < v333);
        uint v480 = (v25 + 1952u);
        uint v481 = (v480 >> 5u);
        uint v482 = (v481 << 2u);
        uint v483 = v482;
        float4 v484 = float4(asfloat(sr252.Load(v483)), 0.0f, 0.0f, 0.0f);
        float v485 = v484.x;
        float v486 = WaveReadLaneFirst(v485);
        uint v487 = asuint(v486);
        uint v488 = min(v487, NULL_SLOT);
        uint4 v491 = h_Texture2D_uint4(v488).Load(int3(int(v476), int(v477), int(0u)));
        uint v492 = v491.x;
        uint v493 = (15u & v60);
        v494 = (1u << v493);
        uint v495 = (v492 & v494);
        v496 = (0u != v495);
        if (v478)
        {
            v509 = 4294967295u;
        }
        else
        {
            uint v501 = (v450 + 1612u);
            float4 v502 = float4(asfloat(h_ByteAddressBuffer(v440).Load(v501)), 0.0f, 0.0f, 0.0f);
            float v503 = v502.x;
            float v504 = WaveReadLaneFirst(v503);
            bool v505 = (0.00100000005f < v504);
            uint v506 = (v505 ? 4294967295u : 0u);
            v509 = v506;
        }
        uint v510 = (v25 + 5696u);
        uint v511 = (v510 >> 5u);
        uint v512 = (v511 << 2u);
        uint v513 = v512;
        float4 v514 = float4(asfloat(sr252.Load(v513)), 0.0f, 0.0f, 0.0f);
        float v515 = v514.x;
        float v516 = WaveReadLaneFirst(v515);
        uint v517 = asuint(v516);
        uint v518 = (v517 >> 31u);
        bool v519 = (v518 != 0u);
        uint v520 = (v519 ? HEAP_VIEW_SLOT : v517);
        uint v521 = (v517 << 4u);
        uint v522 = (v519 ? v521 : 0u);
        uint v523 = min(v520, NULL_SLOT);
        uint v526 = (v522 + 48u);
        uint v527 = min(v526, 2147483584u);
        float4 v528 = asfloat(h_ByteAddressBuffer(v523).Load4(v527));
        float v529 = v528.w;
        float v530 = WaveReadLaneFirst(v529);
        uint v531 = asuint(v530);
        uint v532 = (v531 & 2u);
        bool v533 = (v532 == 0u);
        if (v533)
        {
            v552 = v326;
        }
        else
        {
            uint v535 = (60u + v326);
            v536 = (v496 ? v535 : v326);
            if (v496)
            {
                v549 = v536;
            }
            else
            {
                bool v538 = (v479 || v427);
                uint v539 = (30u + v326);
                uint v540 = (v538 ? v539 : v536);
                bool v541 = (1u != v426);
                bool v542 = (v479 ? false : v541);
                uint v543 = (90u + v326);
                bool v544 = (4294967295u == v509);
                uint v545 = (v544 ? v543 : v326);
                uint v546 = (v542 ? v545 : v540);
                v549 = v546;
            }
            v552 = v549;
        }
        v553 = (v100 || v99);
        if (!(v553))
        {
            uint v555 = (v552 & 255u);
            float v556 = float(v555);
            float v559 = (1.52590219e-05f * v556);
            float v566 = WaveReadLaneFirst(asfloat(h_t252_3));
            uint v567 = asuint(v566);
            uint v568 = min(v567, NULL_SLOT);
            h_RWTexture2D_float4(v568)[uint2(v58, v60)] = float4(v559, v559, v559, v559);
        }
        float v577 = WaveReadLaneFirst(asfloat(h_t252_0));
        uint v578 = asuint(v577);
        uint v579 = (v578 >> 31u);
        bool v580 = (v579 != 0u);
        uint v581 = (v580 ? HEAP_VIEW_SLOT : v578);
        uint v582 = (v578 << 4u);
        v583 = min(v581, NULL_SLOT);
        float v591 = WaveReadLaneFirst(asfloat(h_t253_4));
        uint v592 = asuint(v591);
        v593 = (v580 ? v582 : v592);
        uint v597 = (v593 + 16u);
        float4 _cl2 = asfloat(h_ByteAddressBuffer(v583).Load4(v597));
        float v599 = _cl2.x;
        v600 = WaveReadLaneFirst(v599);
        float v606 = _cl2.y;
        v607 = WaveReadLaneFirst(v606);
        float v613 = _cl2.z;
        v614 = WaveReadLaneFirst(v613);
        float v620 = _cl2.w;
        v621 = WaveReadLaneFirst(v620);
        uint v625 = (v593 + 32u);
        float4 _cl3 = asfloat(h_ByteAddressBuffer(v583).Load4(v625));
        float v627 = _cl3.x;
        v628 = WaveReadLaneFirst(v627);
        float v634 = _cl3.y;
        v635 = WaveReadLaneFirst(v634);
        float v641 = _cl3.z;
        v642 = WaveReadLaneFirst(v641);
        float v648 = _cl3.w;
        v649 = WaveReadLaneFirst(v648);
        uint v653 = (v593 + 48u);
        float2 _cl4 = asfloat(h_ByteAddressBuffer(v583).Load2(v653));
        float v655 = _cl4.x;
        v656 = WaveReadLaneFirst(v655);
        float v662 = _cl4.y;
        v663 = WaveReadLaneFirst(v662);
        v664 = asuint(v663);
        uint v668 = (v593 + 76u);
        float2 _cl5 = asfloat(h_ByteAddressBuffer(v583).Load2(v668));
        float v670 = _cl5.x;
        v671 = WaveReadLaneFirst(v670);
        float v677 = _cl5.y;
        v678 = WaveReadLaneFirst(v677);
        v679 = float(v60);
        float v680 = float(v58);
        v681 = asuint(v680);
        v682 = (0.5f + v679);
        v683 = (0.5f + v680);
        float v684 = (v682 + v682);
        v685 = asuint(v684);
        float v686 = (v683 + v683);
        v687 = asuint(v686);
        uint v688 = (v25 + 5504u);
        uint v689 = (v688 >> 5u);
        uint v690 = (v689 << 2u);
        uint v691 = v690;
        float4 v692 = float4(asfloat(sr252.Load(v691)), 0.0f, 0.0f, 0.0f);
        float v693 = v692.x;
        float v694 = WaveReadLaneFirst(v693);
        uint v695 = asuint(v694);
        uint v696 = (v695 >> 31u);
        bool v697 = (v696 != 0u);
        uint v698 = (v697 ? HEAP_VIEW_SLOT : v695);
        uint v699 = (v695 << 4u);
        v700 = (v697 ? v699 : 0u);
        v701 = min(v698, NULL_SLOT);
        uint v704 = (v700 + 384u);
        uint v705 = min(v704, 2147483584u);
        float4 v706 = asfloat(h_ByteAddressBuffer(v701).Load4(v705));
        float v707 = v706.x;
        float v708 = WaveReadLaneFirst(v707);
        v709 = asuint(v708);
        float v710 = v706.z;
        float v711 = WaveReadLaneFirst(v710);
        uint v712 = asuint(v711);
        float v713 = (asfloat(0x80000000u) - v684);
        v714 = mad(v713, v678, 1.0f);
        v715 = mad(v686, v671, -1.0f);
        float v716 = mad(v714, v607, v614);
        float v717 = mad(v714, v628, v635);
        float v718 = mad(v714, v649, v656);
        v719 = mad(v600, v715, v716);
        v720 = mad(v621, v715, v717);
        v721 = mad(v642, v715, v718);
        bool v722 = (v712 == 0u);
        if (v722)
        {
            v741 = v74;
        }
        else
        {
            uint v724 = (v25 + 3968u);
            uint v725 = (v724 >> 5u);
            uint v726 = (v725 << 2u);
            uint v727 = v726;
            float4 v728 = float4(asfloat(sr252.Load(v727)), 0.0f, 0.0f, 0.0f);
            float v729 = v728.x;
            float v730 = WaveReadLaneFirst(v729);
            uint v731 = asuint(v730);
            uint v732 = min(v731, NULL_SLOT);
            float4 v735 = h_Texture2D_float4(v732).Load(int3(int(v58), int(v60), int(0u)));
            float v736 = v735.x;
            uint v737 = asuint(v736);
            uint v738 = (2147483647u & v737);
            v741 = v738;
        }
        uint v742 = (v25 + 4672u);
        uint v743 = (v742 >> 5u);
        uint v744 = (v743 << 2u);
        uint v745 = v744;
        float4 v746 = float4(asfloat(sr252.Load(v745)), 0.0f, 0.0f, 0.0f);
        float v747 = v746.x;
        float v748 = WaveReadLaneFirst(v747);
        uint v749 = asuint(v748);
        uint v750 = min(v749, NULL_SLOT);
        float4 v753 = h_Texture2D_float4(v750).Load(int3(int(v58), int(v60), int(0u)));
        v754 = v753.x;
        v755 = v753.y;
        float v756 = v753.z;
        v757 = v753.w;
        uint v758 = (v25 + 3008u);
        uint v759 = (v758 >> 5u);
        uint v760 = (v759 << 2u);
        uint v761 = v760;
        float4 v762 = float4(asfloat(sr252.Load(v761)), 0.0f, 0.0f, 0.0f);
        float v763 = v762.x;
        float v764 = WaveReadLaneFirst(v763);
        uint v765 = asuint(v764);
        uint v766 = min(v765, NULL_SLOT);
        float4 v769 = h_Texture2D_float4(v766).Load(int3(int(v58), int(v60), int(0u)));
        float v770 = v769.x;
        float v771 = v769.y;
        v772 = asuint(v771);
        float v773 = v769.z;
        v774 = asuint(v773);
        v775 = v769.w;
        uint v776 = (v25 + 1728u);
        uint v777 = (v776 >> 5u);
        uint v778 = (v777 << 2u);
        uint v779 = v778;
        float4 v780 = float4(asfloat(sr252.Load(v779)), 0.0f, 0.0f, 0.0f);
        float v781 = v780.x;
        float v782 = WaveReadLaneFirst(v781);
        uint v783 = asuint(v782);
        uint v784 = min(v783, NULL_SLOT);
        uint4 v787 = h_Texture2D_uint4(v784).Load(int3(int(v58), int(v60), int(0u)));
        v788 = v787.y;
        uint v789 = (v25 + 4000u);
        uint v790 = (v789 >> 5u);
        uint v791 = (v790 << 2u);
        uint v792 = v791;
        float4 v793 = float4(asfloat(sr252.Load(v792)), 0.0f, 0.0f, 0.0f);
        float v794 = v793.x;
        float v795 = WaveReadLaneFirst(v794);
        uint v796 = asuint(v795);
        uint v797 = min(v796, NULL_SLOT);
        float4 v800 = h_Texture2D_float4(v797).Load(int3(int(v58), int(v60), int(0u)));
        float v801 = v800.x;
        v802 = asuint(v801);
        v803 = v800.y;
        float v804 = v800.z;
        v805 = asuint(v804);
        float v806 = v800.w;
        v807 = asuint(v806);
        uint v808 = (v25 + 5056u);
        uint v809 = (v808 >> 5u);
        uint v810 = (v809 << 2u);
        uint v811 = v810;
        float4 v812 = float4(asfloat(sr252.Load(v811)), 0.0f, 0.0f, 0.0f);
        float v813 = v812.x;
        float v814 = WaveReadLaneFirst(v813);
        uint v815 = asuint(v814);
        uint v816 = min(v815, NULL_SLOT);
        float4 v819 = h_Texture2D_float4(v816).Load(int3(int(v58), int(v60), int(0u)));
        v820 = v819.x;
        v821 = asuint(v820);
        v822 = v819.y;
        v823 = asuint(v822);
        v824 = v819.z;
        v825 = v819.w;
        v826 = asuint(v825);
        float v829 = (255.0f * v755);
        float v832 = (255.0f * v756);
        float v835 = (255.0f * v757);
        uint v836 = uint(v829);
        uint v837 = uint(v832);
        uint v838 = uint(v835);
        uint v839 = (v837 << 8u);
        uint v840 = (v839 | v836);
        uint v841 = (v838 << 16u);
        uint v842 = (v841 | v840);
        uint v843 = (4095u & v840);
        uint v844 = ((v842 >> 12u) & 4095u);
        float v845 = float(v843);
        uint v846 = (v788 >> 3u);
        float v849 = (255.0f * v804);
        float v850 = (asfloat(0x80000000u) - v770);
        float v851 = mad(v850, v770, 2.0f);
        float v852 = float(v844);
        float v853 = mad(0.000488400517f, v845, -1.0f);
        uint v854 = (1u & v846);
        float v855 = (asfloat(0x80000000u) - v771);
        float v856 = mad(v855, v771, 2.0f);
        float v857 = (asfloat(0x80000000u) - v773);
        float v858 = mad(v857, v773, 2.0f);
        float v859 = mad(0.000488400517f, v852, -1.0f);
        float v860 = abs(v853);
        float v861 = (1.0f - v860);
        uint v862 = uint(v849);
        v863 = (1u == v854);
        bool v864 = (0.0f <= v859);
        float v865 = abs(v859);
        float v866 = (v861 - v865);
        float v867 = (asfloat(0x80000000u) - v866);
        float v868 = saturate(v867);
        float v869 = (asfloat(0x80000000u) - v868);
        float v870 = (v864 ? v869 : v868);
        bool v871 = (0.0f <= v853);
        float v872 = (v870 + v859);
        float v873 = (v871 ? v869 : v868);
        float v874 = (v770 * v770);
        float v877 = (255.0f * v806);
        float v878 = (v773 * v773);
        float v879 = (v873 + v853);
        float v880 = (v872 * v872);
        uint v881 = uint(v877);
        float v882 = (v771 * v771);
        float v887 = (v878 * v858);
        v888 = asuint(v887);
        float v889 = mad(v879, v879, v880);
        uint v890 = (v881 << 8u);
        v891 = (v890 | v862);
        float v892 = mad(v866, v866, v889);
        float v893 = rsqrt(v892);
        v898 = (v874 * v851);
        v899 = asuint(v898);
        float v904 = (v882 * v856);
        v905 = asuint(v904);
        v906 = (v863 ? 1.0f : 0.0f);
        float v907 = (v879 * v893);
        bool v908 = (v879 == 0.0f);
        bool v909 = (v893 == 0.0f);
        bool v910 = (v908 || v909);
        v911 = (v910 ? 0.0f : v907);
        float v912 = (v872 * v893);
        bool v913 = (v872 == 0.0f);
        bool v914 = (v913 || v909);
        v915 = (v914 ? 0.0f : v912);
        v916 = asuint(v915);
        float v917 = (v893 * v866);
        bool v918 = (v866 == 0.0f);
        bool v919 = (v909 || v918);
        v920 = (v919 ? 0.0f : v917);
        v921 = asuint(v920);
        if (v334)
        {
            v1009 = 0u;
        }
        else
        {
            bool v923 = (1u != v326);
            if (v923)
            {
                bool v926 = (2u != v326);
                if (v926)
                {
                    bool v929 = (3u != v326);
                    if (v929)
                    {
                        bool v932 = (4u != v326);
                        if (v932)
                        {
                            bool v935 = (5u != v326);
                            if (v935)
                            {
                                bool v938 = (6u != v326);
                                if (v938)
                                {
                                    bool v941 = (7u != v326);
                                    if (v941)
                                    {
                                        bool v944 = (8u != v326);
                                        if (v944)
                                        {
                                            bool v947 = (9u != v326);
                                            if (v947)
                                            {
                                                bool v950 = (10u != v326);
                                                if (v950)
                                                {
                                                    bool v953 = (11u != v326);
                                                    if (v953)
                                                    {
                                                        bool v956 = (12u != v326);
                                                        if (v956)
                                                        {
                                                            bool v959 = (28u != v326);
                                                            if (v959)
                                                            {
                                                                bool v962 = (29u != v326);
                                                                if (v962)
                                                                {
                                                                    bool v965 = (13u != v326);
                                                                    if (v965)
                                                                    {
                                                                        bool v968 = (14u != v326);
                                                                        if (v968)
                                                                        {
                                                                            bool v971 = (15u != v326);
                                                                            if (v971)
                                                                            {
                                                                                bool v974 = (16u != v326);
                                                                                if (v974)
                                                                                {
                                                                                    bool v977 = (17u != v326);
                                                                                    if (v977)
                                                                                    {
                                                                                        bool v980 = (18u != v326);
                                                                                        if (v980)
                                                                                        {
                                                                                            bool v983 = (19u != v326);
                                                                                            if (v983)
                                                                                            {
                                                                                                bool v986 = (20u != v326);
                                                                                                if (v986)
                                                                                                {
                                                                                                    bool v989 = (21u != v326);
                                                                                                    if (v989)
                                                                                                    {
                                                                                                        bool v992 = (22u != v326);
                                                                                                        if (v992)
                                                                                                        {
                                                                                                            bool v995 = (23u != v326);
                                                                                                            if (v995)
                                                                                                            {
                                                                                                                bool v998 = (24u != v326);
                                                                                                                uint v999 = (v998 ? 33280u : 32832u);
                                                                                                                bool v1000 = (25u != v326);
                                                                                                                bool v1001 = (27u == v326);
                                                                                                                bool v1002 = (v1000 && v998);
                                                                                                                uint v1003 = (v1001 ? 135184u : 0u);
                                                                                                                bool v1004 = (26u != v326);
                                                                                                                uint v1005 = (v1004 ? v1003 : 135168u);
                                                                                                                uint v1006 = (v1002 ? v1005 : v999);
                                                                                                                v1009 = v1006;
                                                                                                            }
                                                                                                            else
                                                                                                            {
                                                                                                                v1009 = 576u;
                                                                                                            }
                                                                                                        }
                                                                                                        else
                                                                                                        {
                                                                                                            v1009 = 1570u;
                                                                                                        }
                                                                                                    }
                                                                                                    else
                                                                                                    {
                                                                                                        v1009 = 1058u;
                                                                                                    }
                                                                                                }
                                                                                                else
                                                                                                {
                                                                                                    v1009 = 10u;
                                                                                                }
                                                                                            }
                                                                                            else
                                                                                            {
                                                                                                v1009 = 44u;
                                                                                            }
                                                                                        }
                                                                                        else
                                                                                        {
                                                                                            v1009 = 12u;
                                                                                        }
                                                                                    }
                                                                                    else
                                                                                    {
                                                                                        v1009 = 4097u;
                                                                                    }
                                                                                }
                                                                                else
                                                                                {
                                                                                    v1009 = 3u;
                                                                                }
                                                                            }
                                                                            else
                                                                            {
                                                                                v1009 = 98305u;
                                                                            }
                                                                        }
                                                                        else
                                                                        {
                                                                            v1009 = 32769u;
                                                                        }
                                                                    }
                                                                    else
                                                                    {
                                                                        v1009 = 5u;
                                                                    }
                                                                }
                                                                else
                                                                {
                                                                    v1009 = 8224u;
                                                                }
                                                            }
                                                            else
                                                            {
                                                                v1009 = 262144u;
                                                            }
                                                        }
                                                        else
                                                        {
                                                            v1009 = 98304u;
                                                        }
                                                    }
                                                    else
                                                    {
                                                        v1009 = 32768u;
                                                    }
                                                }
                                                else
                                                {
                                                    v1009 = 16384u;
                                                }
                                            }
                                            else
                                            {
                                                v1009 = 512u;
                                            }
                                        }
                                        else
                                        {
                                            v1009 = 4096u;
                                        }
                                    }
                                    else
                                    {
                                        v1009 = 8u;
                                    }
                                }
                                else
                                {
                                    v1009 = 128u;
                                }
                            }
                            else
                            {
                                v1009 = 16u;
                            }
                        }
                        else
                        {
                            v1009 = 64u;
                        }
                    }
                    else
                    {
                        v1009 = 2u;
                    }
                }
                else
                {
                    v1009 = 4u;
                }
            }
            else
            {
                v1009 = 1u;
            }
        }
        float v1012 = (255.0f * v284);
        float v1015 = (255.0f * v285);
        float v1018 = (255.0f * v286);
        uint v1019 = uint(v1012);
        uint v1020 = uint(v1015);
        uint v1021 = uint(v1018);
        v1022 = (1.0f - v754);
        v1023 = asuint(v1022);
        uint v1024 = (v1020 << 8u);
        uint v1025 = (v1024 | v1019);
        uint v1026 = (v1021 << 16u);
        uint v1027 = (v1026 | v1025);
        uint v1028 = (4095u & v1025);
        uint v1029 = ((v1027 >> 12u) & 4095u);
        float v1030 = float(v1028);
        float v1031 = float(v1029);
        float v1032 = mad(0.000488400517f, v1030, -1.0f);
        float v1033 = mad(0.000488400517f, v1031, -1.0f);
        float v1034 = abs(v1032);
        float v1035 = (1.0f - v1034);
        bool v1036 = (0.0f <= v1033);
        float v1037 = abs(v1033);
        float v1038 = (v1035 - v1037);
        float v1039 = (asfloat(0x80000000u) - v1038);
        float v1040 = saturate(v1039);
        float v1041 = (asfloat(0x80000000u) - v1040);
        float v1042 = (v1036 ? v1041 : v1040);
        bool v1043 = (0.0f <= v1032);
        float v1044 = (v1042 + v1033);
        v1045 = asuint(v1044);
        float v1046 = (v1043 ? v1041 : v1040);
        v1047 = (1.0f - v803);
        float v1048 = (v1044 * v1044);
        float v1049 = (v1046 + v1032);
        float v1050 = mad(v1049, v1049, v1048);
        float v1051 = mad(v1038, v1038, v1050);
        float v1052 = rsqrt(v1051);
        float v1053 = (v1049 * v1052);
        bool v1054 = (v1049 == 0.0f);
        bool v1055 = (v1052 == 0.0f);
        bool v1056 = (v1054 || v1055);
        v1057 = (v1056 ? 0.0f : v1053);
        float v1058 = (v1044 * v1052);
        bool v1059 = (v1044 == 0.0f);
        bool v1060 = (v1059 || v1055);
        v1061 = (v1060 ? 0.0f : v1058);
        v1062 = asuint(v1061);
        float v1063 = (v1052 * v1038);
        bool v1064 = (v1038 == 0.0f);
        bool v1065 = (v1055 || v1064);
        v1066 = (v1065 ? 0.0f : v1063);
        v1067 = asuint(v1066);
        if (v496)
        {
            uint v1073 = (v593 + 56u);
            float4 v1074 = float4(asfloat(h_ByteAddressBuffer(v583).Load(v1073)), 0.0f, 0.0f, 0.0f);
            float v1075 = v1074.x;
            float v1076 = WaveReadLaneFirst(v1075);
            v1077 = (v1076 - v663);
            uint v1078 = (v17 + 256u);
            uint v1079 = (v1078 >> 5u);
            uint v1080 = (v1079 << 2u);
            uint v1081 = v1080;
            float4 v1082 = float4(asfloat(sr252.Load(v1081)), 0.0f, 0.0f, 0.0f);
            float v1083 = v1082.x;
            float v1084 = WaveReadLaneFirst(v1083);
            uint v1085 = asuint(v1084);
            uint v1086 = (v1085 >> 31u);
            bool v1087 = (v1086 != 0u);
            uint v1088 = (v1087 ? HEAP_VIEW_SLOT : v1085);
            uint v1089 = (v1085 << 4u);
            uint v1090 = (v1087 ? v1089 : 0u);
            uint v1091 = min(v1088, NULL_SLOT);
            uint v1094 = (v1090 + 192u);
            uint v1095 = min(v1094, 2147483584u);
            float4 v1096 = asfloat(h_ByteAddressBuffer(v1091).Load4(v1095));
            float v1097 = v1096.z;
            v1098 = WaveReadLaneFirst(v1097);
            uint v1099 = (v40 + 2352u);
            uint v1100 = min(v1099, 2147483584u);
            float4 v1101 = asfloat(h_ByteAddressBuffer(v41).Load4(v1100));
            float v1102 = v1101.x;
            float v1103 = WaveReadLaneFirst(v1102);
            v1104 = asuint(v1103);
            v1109 = (v1076 * v663);
            v1110 = asuint(v1109);
            float v1111 = asfloat(v741);
            float v1112 = mad(v1077, v1111, v663);
            float v1113 = (1.0f / v1112);
            float v1114 = (v1109 * v1113);
            v1115 = (v1109 == 0.0f);
            bool v1116 = (v1113 == 0.0f);
            bool v1117 = (v1115 || v1116);
            float v1118 = (v1117 ? 0.0f : v1114);
            bool v1119 = (v1103 < -1.0f);
            bool v1120 = (v1103 > -1.0f);
            bool v1121 = (v1119 || v1120);
            float v1122 = (v1118 * v721);
            bool v1123 = (v1118 == 0.0f);
            bool v1124 = (v721 == 0.0f);
            bool v1125 = (v1123 || v1124);
            v1126 = (v1125 ? 0.0f : v1122);
            if (v1121)
            {
                v1136 = v1104;
            }
            else
            {
                uint v1128 = (v40 + 1856u);
                uint v1129 = min(v1128, 2147483584u);
                float4 v1130 = asfloat(h_ByteAddressBuffer(v41).Load4(v1129));
                float v1131 = v1130.w;
                float v1132 = WaveReadLaneFirst(v1131);
                uint v1133 = asuint(v1132);
                v1136 = v1133;
            }
            uint v1137 = (v25 + 5248u);
            uint v1138 = (v1137 >> 5u);
            uint v1139 = (v1138 << 2u);
            uint v1140 = v1139;
            float4 v1141 = float4(asfloat(sr252.Load(v1140)), 0.0f, 0.0f, 0.0f);
            float v1142 = v1141.x;
            float v1143 = WaveReadLaneFirst(v1142);
            uint v1144 = asuint(v1143);
            uint v1145 = min(v1144, NULL_SLOT);
            float4 v1148 = h_Texture2D_float4(v1145).Load(int3(int(v58), int(v60), int(0u)));
            v1149 = v1148.x;
            uint v1150 = (v25 + 2656u);
            uint v1151 = (v1150 >> 5u);
            uint v1152 = (v1151 << 2u);
            uint v1153 = v1152;
            float4 v1154 = float4(asfloat(sr252.Load(v1153)), 0.0f, 0.0f, 0.0f);
            float v1155 = v1154.x;
            float v1156 = WaveReadLaneFirst(v1155);
            uint v1157 = asuint(v1156);
            uint v1158 = min(v1157, NULL_SLOT);
            float4 v1161 = h_Texture2D_float4(v1158).Load(int3(int(v58), int(v60), int(0u)));
            v1162 = v1161.x;
            v1163 = asuint(v1162);
            v1164 = (0.0f < v1149);
            v1165 = (0.0f < v1162);
            bool v1166 = (!(0.0f < v1149));
            bool v1167 = (v1165 ? false : v1166);
            if (v1167)
            {
                uint _t1 = v664;
                uint _t2 = 3296329728u;
                v1199 = _t1;
                v1200 = _t2;
            }
            else
            {
                v1169 = (v1162 > v1149);
                bool v1170 = (!(v1162 > v1149));
                if (v1170)
                {
                    v1182 = 3296329728u;
                }
                else
                {
                    uint v1175 = (v450 + 880u);
                    float4 v1176 = float4(asfloat(h_ByteAddressBuffer(v440).Load(v1175)), 0.0f, 0.0f, 0.0f);
                    float v1177 = v1176.x;
                    float v1178 = WaveReadLaneFirst(v1177);
                    uint v1179 = asuint(v1178);
                    v1182 = v1179;
                }
                bool v1183 = (v1165 || v1164);
                bool v1184 = (v1169 ? false : v1183);
                float v1185 = mad(v1077, v1149, v663);
                float v1186 = (1.0f / v1185);
                float v1187 = (v1109 * v1186);
                bool v1188 = (v1186 == 0.0f);
                bool v1189 = (v1115 || v1188);
                float v1190 = (v1189 ? 0.0f : v1187);
                uint v1191 = asuint(v1190);
                uint v1192 = (v1184 ? v1191 : v664);
                float v1193 = (asfloat(0x80000000u) - v1098);
                float v1194 = mad(v1190, v721, v1193);
                uint v1195 = asuint(v1194);
                uint v1196 = (v1184 ? v1195 : v1182);
                uint _t3 = v1192;
                uint _t4 = v1196;
                v1199 = _t3;
                v1200 = _t4;
            }
            float v1201 = asfloat(v1200);
            bool v1202 = (-1000.0f < v1201);
            bool v1203 = (-1000.0f > v1201);
            bool v1204 = (v1202 || v1203);
            float v1205 = (v1098 - v1126);
            uint v1206 = (v1204 ? v1200 : v1136);
            float v1207 = asfloat(v1206);
            float v1208 = (v1205 + v1207);
            float v1213 = max(v1208, 0.0f);
            float v1214 = max(v1213, 9.99999975e-05f);
            float _t5 = v1214;
            uint _t6 = v1199;
            uint _t7 = v1110;
            float _t8 = v1077;
            float _t9 = v1149;
            uint _t10 = v1200;
            uint _t11 = v1163;
            v1216 = _t5;
            v1217 = _t6;
            v1218 = _t7;
            v1219 = _t8;
            v1220 = _t9;
            v1221 = _t10;
            v1222 = _t11;
        }
        else
        {
            float _t12 = 0.0f;
            uint _t13 = v1045;
            uint _t14 = 0u;
            float _t15 = 0.0f;
            float _t16 = v803;
            uint _t17 = v805;
            uint _t18 = v807;
            v1216 = _t12;
            v1217 = _t13;
            v1218 = _t14;
            v1219 = _t15;
            v1220 = _t16;
            v1221 = _t17;
            v1222 = _t18;
        }
        v1223 = (128u & v1009);
        v1224 = (0u == v1223);
        if (v1224)
        {
            v1227 = (9216u & v1009);
            v1228 = (0u == v1227);
            if (v1228)
            {
                v1231 = (5u & v1009);
                v1232 = (5u == v1231);
                if (v1232)
                {
                    bool v1235 = (0.0f <= v920);
                    float v1236 = mad(3.98437476f, v820, 0.00392156886f);
                    uint v1237 = uint(v1236);
                    float v1238 = (v1235 ? 1.0f : -1.0f);
                    float v1239 = (v1238 * v911);
                    bool v1240 = (v1238 == 0.0f);
                    bool v1241 = (v911 == 0.0f);
                    bool v1242 = (v1240 || v1241);
                    float v1243 = (v1242 ? 0.0f : v1239);
                    float v1244 = float(v1237);
                    uint v1245 = (1u & v1237);
                    uint v1246 = ((v1237 >> 1u) & 1u);
                    float v1247 = mad(1.99218738f, v775, 0.00392156886f);
                    float v1248 = (v1243 * v911);
                    bool v1249 = (v1243 == 0.0f);
                    bool v1250 = (v1249 || v1241);
                    float v1251 = (v1250 ? 0.0f : v1248);
                    float v1252 = mad(-0.250980407f, v1244, v820);
                    bool v1253 = (1u == v1245);
                    float v1254 = (v1238 + v920);
                    uint v1255 = uint(v1247);
                    float v1258 = (4.04761887f * v1252);
                    float v1259 = saturate(v1258);
                    float v1260 = (1.0f / v1254);
                    float v1263 = (0.707106769f * v1259);
                    float v1264 = (asfloat(0x80000000u) - v1263);
                    float v1265 = mad(v1264, v1263, 1.0f);
                    float v1266 = (v1260 * v915);
                    bool v1267 = (v1260 == 0.0f);
                    bool v1268 = (v915 == 0.0f);
                    bool v1269 = (v1267 || v1268);
                    float v1270 = (v1269 ? 0.0f : v1266);
                    float v1271 = mad(v1251, v1260, -1.0f);
                    float v1272 = sqrt(v1265);
                    float v1273 = (v1270 * v911);
                    bool v1274 = (v1270 == 0.0f);
                    bool v1275 = (v1274 || v1241);
                    float v1276 = (v1275 ? 0.0f : v1273);
                    float v1277 = (asfloat(0x80000000u) - v1238);
                    float v1278 = mad(v1270, v915, v1277);
                    float v1279 = mad(v825, 2.0f, -1.0f);
                    bool v1280 = (0u != v1255);
                    float v1281 = (v1253 ? v1272 : v1263);
                    float v1282 = (v1281 * v1238);
                    bool v1283 = (v1281 == 0.0f);
                    bool v1284 = (v1283 || v1240);
                    float v1285 = (v1284 ? 0.0f : v1282);
                    float v1286 = (v1271 * v1281);
                    bool v1287 = (v1271 == 0.0f);
                    bool v1288 = (v1287 || v1283);
                    float v1289 = (v1288 ? 0.0f : v1286);
                    float v1290 = (v1285 * v1276);
                    bool v1291 = (v1285 == 0.0f);
                    bool v1292 = (v1276 == 0.0f);
                    bool v1293 = (v1291 || v1292);
                    float v1294 = (v1293 ? 0.0f : v1290);
                    float v1295 = mad(v824, 2.0f, -1.0f);
                    float v1296 = (v1253 ? v1263 : v1272);
                    float v1297 = mad(v1276, v1296, v1289);
                    uint v1298 = asuint(v1297);
                    float v1299 = mad(v1278, v1296, v1294);
                    float v1300 = (v1295 + v1279);
                    float v1301 = (v1300 * 0.5f);
                    float v1302 = (v1295 - v1279);
                    float v1303 = (v1302 * 0.5f);
                    float v1304 = abs(v1301);
                    float v1305 = (1.0f - v1304);
                    float v1306 = (v1303 * v1303);
                    float v1307 = abs(v1303);
                    float v1308 = (v1305 - v1307);
                    float v1309 = mad(v1301, v1301, v1306);
                    float v1310 = mad(v1308, v1308, v1309);
                    float v1311 = rsqrt(v1310);
                    float v1312 = (v1311 * v1308);
                    bool v1313 = (v1311 == 0.0f);
                    bool v1314 = (v1308 == 0.0f);
                    bool v1315 = (v1313 || v1314);
                    float v1316 = (v1315 ? 0.0f : v1312);
                    uint v1317 = asuint(v1316);
                    float v1318 = (v1311 * v1303);
                    bool v1319 = (v1303 == 0.0f);
                    bool v1320 = (v1313 || v1319);
                    float v1321 = (v1320 ? 0.0f : v1318);
                    float v1322 = (v1281 * v1243);
                    bool v1323 = (v1283 || v1249);
                    float v1324 = (v1323 ? 0.0f : v1322);
                    float v1325 = (v1316 * v911);
                    bool v1326 = (v1316 == 0.0f);
                    bool v1327 = (v1326 || v1241);
                    float v1328 = (v1327 ? 0.0f : v1325);
                    float v1329 = (v1321 * v915);
                    bool v1330 = (v1321 == 0.0f);
                    bool v1331 = (v1330 || v1268);
                    float v1332 = (v1331 ? 0.0f : v1329);
                    float v1333 = mad(v1296, v915, v1324);
                    uint v1334 = asuint(v1333);
                    float v1335 = (v1311 * v1301);
                    bool v1336 = (v1301 == 0.0f);
                    bool v1337 = (v1313 || v1336);
                    float v1338 = (v1337 ? 0.0f : v1335);
                    float v1339 = mad(v1276, v1321, v1328);
                    float v1340 = (v1338 * v1238);
                    bool v1341 = (v1338 == 0.0f);
                    bool v1342 = (v1341 || v1240);
                    float v1343 = (v1342 ? 0.0f : v1340);
                    float v1344 = (v1316 * v915);
                    bool v1345 = (v1326 || v1268);
                    float v1346 = (v1345 ? 0.0f : v1344);
                    float v1347 = mad(v1338, v1243, v1332);
                    float v1348 = mad(v1271, v1338, v1339);
                    float v1349 = float(v1255);
                    float v1350 = mad(v1278, v1321, v1346);
                    float v1351 = mad(v1316, v920, v1347);
                    uint v1352 = asuint(v1351);
                    float v1353 = mad(v1343, v1276, v1350);
                    uint v1354 = asuint(v1353);
                    float v1355 = mad(-0.501960814f, v1349, v775);
                    uint v1356 = asuint(v1355);
                    float v1359 = (2.00787401f * v1355);
                    float v1360 = saturate(v1359);
                    float v1361 = (v1280 ? 0.0799999982f : 0.0399999991f);
                    uint _t19 = v1334;
                    float _t20 = v1299;
                    uint _t21 = v1298;
                    uint _t22 = v1255;
                    uint _t23 = 1061997773u;
                    uint _t24 = v1352;
                    uint _t25 = v1354;
                    float _t26 = v1348;
                    uint _t27 = v1356;
                    float _t28 = v1360;
                    uint _t29 = v1009;
                    uint _t30 = 0u;
                    float _t31 = v1301;
                    float _t32 = v1361;
                    uint _t33 = v1317;
                    float _t34 = 0.0f;
                    uint _t35 = v1246;
                    v1363 = _t19;
                    v1364 = _t20;
                    v1365 = _t21;
                    v1366 = _t22;
                    v1367 = _t23;
                    v1368 = _t24;
                    v1369 = _t25;
                    v1370 = _t26;
                    v1371 = _t27;
                    v1372 = _t28;
                    v1373 = _t29;
                    v1374 = _t30;
                    v1375 = _t31;
                    v1376 = _t32;
                    v1377 = _t33;
                    v1378 = _t34;
                    v1379 = _t35;
                }
                else
                {
                    uint _t36 = v1231;
                    float _t37 = v679;
                    uint _t38 = v891;
                    uint _t39 = v774;
                    uint _t40 = v1227;
                    uint _t41 = v1217;
                    uint _t42 = v1218;
                    float _t43 = v1219;
                    uint _t44 = v802;
                    float _t45 = v1220;
                    uint _t46 = v1221;
                    uint _t47 = v1222;
                    float _t48 = v754;
                    float _t49 = v755;
                    uint _t50 = v821;
                    float _t51 = v757;
                    uint _t52 = 0u;
                    v1363 = _t36;
                    v1364 = _t37;
                    v1365 = _t38;
                    v1366 = _t39;
                    v1367 = _t40;
                    v1368 = _t41;
                    v1369 = _t42;
                    v1370 = _t43;
                    v1371 = _t44;
                    v1372 = _t45;
                    v1373 = _t46;
                    v1374 = _t47;
                    v1375 = _t48;
                    v1376 = _t49;
                    v1377 = _t50;
                    v1378 = _t51;
                    v1379 = _t52;
                }
                if (v1232)
                {
                    uint _t53 = v905;
                    uint _t54 = v888;
                    uint _t55 = v1363;
                    float _t56 = v1364;
                    uint _t57 = v1365;
                    uint _t58 = v266;
                    uint _t59 = v268;
                    float _t60 = v269;
                    uint _t61 = v772;
                    uint _t62 = v1366;
                    float _t63 = v775;
                    uint _t64 = v823;
                    uint _t65 = v1367;
                    uint _t66 = v1368;
                    uint _t67 = v1369;
                    float _t68 = v1370;
                    uint _t69 = v1371;
                    float _t70 = v1372;
                    uint _t71 = v1373;
                    uint _t72 = v1374;
                    float _t73 = v1376;
                    float _t74 = v1378;
                    uint _t75 = 0u;
                    float _t76 = 0.0f;
                    float _t77 = 0.0f;
                    uint _t78 = v826;
                    uint _t79 = v1379;
                    v2557 = _t53;
                    v2558 = _t54;
                    v2559 = _t55;
                    v2560 = _t56;
                    v2561 = _t57;
                    v2562 = _t58;
                    v2563 = _t59;
                    v2564 = _t60;
                    v2565 = _t61;
                    v2566 = _t62;
                    v2567 = _t63;
                    v2568 = _t64;
                    v2569 = _t65;
                    v2570 = _t66;
                    v2571 = _t67;
                    v2572 = _t68;
                    v2573 = _t69;
                    v2574 = _t70;
                    v2575 = _t71;
                    v2576 = _t72;
                    v2577 = _t73;
                    v2578 = _t74;
                    v2579 = _t75;
                    v2580 = _t76;
                    v2581 = _t77;
                    v2582 = _t78;
                    v2583 = _t79;
                }
                else
                {
                    v1381 = (32769u & v1009);
                    v1382 = (32769u == v1381);
                    if (v1382)
                    {
                        bool v1385 = (0.0f <= v920);
                        float v1388 = (255.0f * v822);
                        v1389 = (65536u & v1009);
                        v1390 = (v1385 ? 1.0f : -1.0f);
                        v1391 = uint(v1388);
                        float v1392 = (v1390 + v920);
                        float v1393 = (1.0f / v1392);
                        float v1394 = (v1390 * v911);
                        v1395 = (v1390 == 0.0f);
                        v1396 = (v911 == 0.0f);
                        bool v1397 = (v1395 || v1396);
                        v1398 = (v1397 ? 0.0f : v1394);
                        v1399 = asuint(v1398);
                        float v1400 = (v1398 * v911);
                        v1401 = (v1398 == 0.0f);
                        bool v1402 = (v1401 || v1396);
                        float v1403 = (v1402 ? 0.0f : v1400);
                        float v1404 = (v1393 * v915);
                        bool v1405 = (v1393 == 0.0f);
                        v1406 = (v915 == 0.0f);
                        bool v1407 = (v1405 || v1406);
                        float v1408 = (v1407 ? 0.0f : v1404);
                        v1409 = asuint(v1408);
                        v1410 = mad(v1403, v1393, -1.0f);
                        v1411 = asuint(v1410);
                        float v1412 = (v1408 * v911);
                        bool v1413 = (v1408 == 0.0f);
                        bool v1414 = (v1413 || v1396);
                        v1415 = (v1414 ? 0.0f : v1412);
                        float v1416 = (asfloat(0x80000000u) - v1390);
                        v1417 = mad(v1408, v915, v1416);
                        v1418 = (0u == v1389);
                        if (v1418)
                        {
                            uint v1421 = (1u & v1391);
                            bool v1422 = (1u == v1421);
                            uint v1423 = (v1391 >> 1u);
                            uint v1424 = (v1391 >> 2u);
                            uint v1425 = (1u & v1423);
                            uint v1426 = (1u & v1424);
                            bool v1427 = (1u == v1425);
                            bool v1428 = (1u == v1426);
                            float v1431 = (0.707106769f * v824);
                            float v1432 = (asfloat(0x80000000u) - v1431);
                            float v1433 = mad(v1432, v1431, 1.0f);
                            float v1434 = sqrt(v1433);
                            float v1435 = (v1422 ? v1431 : v1434);
                            float v1436 = (asfloat(0x80000000u) - v1435);
                            float v1437 = (v1427 ? v1436 : v1435);
                            float v1438 = (v1422 ? v1434 : v1431);
                            float v1439 = (asfloat(0x80000000u) - v1438);
                            float v1440 = (v1428 ? v1439 : v1438);
                            float v1441 = (v1410 * v1440);
                            bool v1442 = (v1410 == 0.0f);
                            bool v1443 = (v1440 == 0.0f);
                            bool v1444 = (v1442 || v1443);
                            float v1445 = (v1444 ? 0.0f : v1441);
                            float v1446 = (v1440 * v1390);
                            bool v1447 = (v1443 || v1395);
                            float v1448 = (v1447 ? 0.0f : v1446);
                            float v1449 = (v1440 * v1398);
                            bool v1450 = (v1443 || v1401);
                            float v1451 = (v1450 ? 0.0f : v1449);
                            float v1452 = mad(v775, 1.99218738f, 0.00392156886f);
                            float v1453 = mad(v1415, v1437, v1445);
                            uint v1454 = asuint(v1453);
                            float v1455 = (v1448 * v1415);
                            bool v1456 = (v1448 == 0.0f);
                            bool v1457 = (v1415 == 0.0f);
                            bool v1458 = (v1456 || v1457);
                            float v1459 = (v1458 ? 0.0f : v1455);
                            uint v1460 = uint(v1452);
                            float v1461 = mad(v1437, v915, v1451);
                            uint v1462 = asuint(v1461);
                            float v1463 = mad(v1417, v1437, v1459);
                            float v1464 = float(v1460);
                            float v1465 = mad(-0.501960814f, v1464, v775);
                            float v1468 = (2.00787401f * v1465);
                            float v1469 = saturate(v1468);
                            uint _t80 = v1462;
                            float _t81 = v1463;
                            uint _t82 = v1454;
                            uint _t83 = v1460;
                            float _t84 = v1464;
                            float _t85 = v1465;
                            uint _t86 = v921;
                            uint _t87 = v916;
                            float _t88 = v911;
                            float _t89 = v1469;
                            v1471 = _t80;
                            v1472 = _t81;
                            v1473 = _t82;
                            v1474 = _t83;
                            v1475 = _t84;
                            v1476 = _t85;
                            v1477 = _t86;
                            v1478 = _t87;
                            v1479 = _t88;
                            v1480 = _t89;
                        }
                        else
                        {
                            uint _t90 = v1399;
                            float _t91 = v1390;
                            uint _t92 = v1411;
                            uint _t93 = v1391;
                            float _t94 = v1417;
                            float _t95 = v1415;
                            uint _t96 = v1409;
                            uint _t97 = v1389;
                            float _t98 = v1370;
                            float _t99 = v1372;
                            v1471 = _t90;
                            v1472 = _t91;
                            v1473 = _t92;
                            v1474 = _t93;
                            v1475 = _t94;
                            v1476 = _t95;
                            v1477 = _t96;
                            v1478 = _t97;
                            v1479 = _t98;
                            v1480 = _t99;
                        }
                        if (v1418)
                        {
                            uint _t100 = v1471;
                            float _t101 = v1472;
                            uint _t102 = v1473;
                            uint _t103 = v1477;
                            uint _t104 = v1478;
                            float _t105 = v1479;
                            uint _t106 = v1371;
                            float _t107 = v1480;
                            uint _t108 = v826;
                            v1554 = _t100;
                            v1555 = _t101;
                            v1556 = _t102;
                            v1557 = _t103;
                            v1558 = _t104;
                            v1559 = _t105;
                            v1560 = _t106;
                            v1561 = _t107;
                            v1562 = _t108;
                        }
                        else
                        {
                            float v1484 = (255.0f * v775);
                            uint v1485 = uint(v1484);
                            uint v1486 = (15u & v1485);
                            uint v1487 = ((v1485 >> 4u) & 15u);
                            float v1488 = float(v1486);
                            uint v1489 = (v1487 & 255u);
                            float v1490 = float(v1489);
                            float v1493 = (0.0666666701f * v1488);
                            float v1496 = (0.0666666701f * v1490);
                            uint v1497 = asuint(v1496);
                            float v1498 = mad(v824, 2.0f, -1.0f);
                            float v1499 = mad(v825, 2.0f, -1.0f);
                            float v1500 = (v1498 + v1499);
                            float v1501 = (v1500 * 0.5f);
                            float v1502 = (v1498 - v1499);
                            float v1503 = (v1502 * 0.5f);
                            float v1504 = abs(v1501);
                            float v1505 = (1.0f - v1504);
                            float v1506 = (v1503 * v1503);
                            float v1507 = abs(v1503);
                            float v1508 = (v1505 - v1507);
                            float v1509 = mad(v1501, v1501, v1506);
                            float v1510 = mad(v1508, v1508, v1509);
                            float v1511 = rsqrt(v1510);
                            float v1512 = (v1511 * v1503);
                            bool v1513 = (v1511 == 0.0f);
                            bool v1514 = (v1503 == 0.0f);
                            bool v1515 = (v1513 || v1514);
                            float v1516 = (v1515 ? 0.0f : v1512);
                            float v1517 = (v1511 * v1501);
                            bool v1518 = (v1501 == 0.0f);
                            bool v1519 = (v1513 || v1518);
                            float v1520 = (v1519 ? 0.0f : v1517);
                            float v1521 = (v1511 * v1508);
                            bool v1522 = (v1508 == 0.0f);
                            bool v1523 = (v1513 || v1522);
                            float v1524 = (v1523 ? 0.0f : v1521);
                            uint v1525 = asuint(v1524);
                            float v1526 = (v1516 * v915);
                            bool v1527 = (v1516 == 0.0f);
                            bool v1528 = (v1527 || v1406);
                            float v1529 = (v1528 ? 0.0f : v1526);
                            float v1530 = (v1520 * v1472);
                            bool v1531 = (v1520 == 0.0f);
                            bool v1532 = (v1472 == 0.0f);
                            bool v1533 = (v1531 || v1532);
                            float v1534 = (v1533 ? 0.0f : v1530);
                            float v1535 = (v1524 * v911);
                            bool v1536 = (v1524 == 0.0f);
                            bool v1537 = (v1536 || v1396);
                            float v1538 = (v1537 ? 0.0f : v1535);
                            float v1539 = (v1524 * v915);
                            bool v1540 = (v1536 || v1406);
                            float v1541 = (v1540 ? 0.0f : v1539);
                            float v1542 = asfloat(v1471);
                            float v1543 = mad(v1520, v1542, v1529);
                            float v1544 = mad(v1476, v1516, v1538);
                            float v1545 = mad(v1475, v1516, v1541);
                            float v1546 = mad(v1524, v920, v1543);
                            uint v1547 = asuint(v1546);
                            float v1548 = asfloat(v1473);
                            float v1549 = mad(v1548, v1520, v1544);
                            float v1550 = mad(v1534, v1476, v1545);
                            uint v1551 = asuint(v1550);
                            uint _t109 = 0u;
                            float _t110 = 0.0f;
                            uint _t111 = 0u;
                            uint _t112 = v1547;
                            uint _t113 = v1551;
                            float _t114 = v1549;
                            uint _t115 = v1525;
                            float _t116 = v1493;
                            uint _t117 = v1497;
                            v1554 = _t109;
                            v1555 = _t110;
                            v1556 = _t111;
                            v1557 = _t112;
                            v1558 = _t113;
                            v1559 = _t114;
                            v1560 = _t115;
                            v1561 = _t116;
                            v1562 = _t117;
                        }
                        bool v1563 = (0u != v1474);
                        float v1564 = (v1563 ? 0.0799999982f : 0.0399999991f);
                        uint _t118 = v1554;
                        float _t119 = v1555;
                        uint _t120 = v1556;
                        uint _t121 = v1474;
                        uint _t122 = 1034147594u;
                        uint _t123 = 0u;
                        uint _t124 = v1557;
                        uint _t125 = v1558;
                        float _t126 = v1559;
                        uint _t127 = v1560;
                        float _t128 = v1561;
                        uint _t129 = v1009;
                        uint _t130 = 0u;
                        float _t131 = v1564;
                        float _t132 = 0.0f;
                        uint _t133 = v1562;
                        v1566 = _t118;
                        v1567 = _t119;
                        v1568 = _t120;
                        v1569 = _t121;
                        v1570 = _t122;
                        v1571 = _t123;
                        v1572 = _t124;
                        v1573 = _t125;
                        v1574 = _t126;
                        v1575 = _t127;
                        v1576 = _t128;
                        v1577 = _t129;
                        v1578 = _t130;
                        v1579 = _t131;
                        v1580 = _t132;
                        v1581 = _t133;
                    }
                    else
                    {
                        uint _t134 = v1381;
                        float _t135 = v1364;
                        uint _t136 = v1365;
                        uint _t137 = v1366;
                        uint _t138 = v823;
                        uint _t139 = v1367;
                        uint _t140 = v1368;
                        uint _t141 = v1369;
                        float _t142 = v1370;
                        uint _t143 = v1371;
                        float _t144 = v1372;
                        uint _t145 = v1373;
                        uint _t146 = v1374;
                        float _t147 = v1376;
                        float _t148 = v1378;
                        uint _t149 = v826;
                        v1566 = _t134;
                        v1567 = _t135;
                        v1568 = _t136;
                        v1569 = _t137;
                        v1570 = _t138;
                        v1571 = _t139;
                        v1572 = _t140;
                        v1573 = _t141;
                        v1574 = _t142;
                        v1575 = _t143;
                        v1576 = _t144;
                        v1577 = _t145;
                        v1578 = _t146;
                        v1579 = _t147;
                        v1580 = _t148;
                        v1581 = _t149;
                    }
                    if (v1382)
                    {
                        uint _t150 = v905;
                        uint _t151 = v888;
                        uint _t152 = v1566;
                        float _t153 = v1567;
                        uint _t154 = v1568;
                        uint _t155 = v266;
                        uint _t156 = v268;
                        float _t157 = v269;
                        uint _t158 = v772;
                        uint _t159 = v1569;
                        float _t160 = v775;
                        uint _t161 = v1571;
                        uint _t162 = v1572;
                        uint _t163 = v1573;
                        float _t164 = v1574;
                        uint _t165 = v1575;
                        float _t166 = v1576;
                        uint _t167 = v1577;
                        uint _t168 = v1578;
                        float _t169 = v1579;
                        float _t170 = v1580;
                        uint _t171 = 0u;
                        float _t172 = 0.0f;
                        float _t173 = 0.0f;
                        uint _t174 = v1581;
                        v2530 = _t150;
                        v2531 = _t151;
                        v2532 = _t152;
                        v2533 = _t153;
                        v2534 = _t154;
                        v2535 = _t155;
                        v2536 = _t156;
                        v2537 = _t157;
                        v2538 = _t158;
                        v2539 = _t159;
                        v2540 = _t160;
                        v2541 = _t161;
                        v2542 = _t162;
                        v2543 = _t163;
                        v2544 = _t164;
                        v2545 = _t165;
                        v2546 = _t166;
                        v2547 = _t167;
                        v2548 = _t168;
                        v2549 = _t169;
                        v2550 = _t170;
                        v2551 = _t171;
                        v2552 = _t172;
                        v2553 = _t173;
                        v2554 = _t174;
                    }
                    else
                    {
                        v1583 = (3u & v1009);
                        v1584 = (3u == v1583);
                        if (v1584)
                        {
                            float v1587 = mad(v824, 2.0f, -1.0f);
                            float v1588 = mad(v825, 2.0f, -1.0f);
                            bool v1589 = (0.0f <= v920);
                            float v1590 = (v1587 + v1588);
                            float v1591 = (v1590 * 0.5f);
                            float v1592 = (v1587 - v1588);
                            float v1593 = (v1592 * 0.5f);
                            float v1594 = abs(v1591);
                            float v1595 = (1.0f - v1594);
                            float v1596 = (v1593 * v1593);
                            float v1597 = (v1589 ? 1.0f : -1.0f);
                            float v1598 = (v1597 + v920);
                            float v1599 = (v1597 * v911);
                            bool v1600 = (v1597 == 0.0f);
                            bool v1601 = (v911 == 0.0f);
                            bool v1602 = (v1600 || v1601);
                            float v1603 = (v1602 ? 0.0f : v1599);
                            uint v1604 = asuint(v1603);
                            float v1605 = abs(v1593);
                            float v1606 = (v1595 - v1605);
                            float v1607 = mad(v1591, v1591, v1596);
                            float v1608 = (1.0f / v1598);
                            float v1609 = (v1603 * v911);
                            bool v1610 = (v1603 == 0.0f);
                            bool v1611 = (v1610 || v1601);
                            float v1612 = (v1611 ? 0.0f : v1609);
                            float v1613 = mad(v1606, v1606, v1607);
                            float v1614 = rsqrt(v1613);
                            float v1615 = mad(v1612, v1608, -1.0f);
                            float v1616 = (v1608 * v915);
                            bool v1617 = (v1608 == 0.0f);
                            bool v1618 = (v915 == 0.0f);
                            bool v1619 = (v1617 || v1618);
                            float v1620 = (v1619 ? 0.0f : v1616);
                            float v1621 = (v1614 * v1606);
                            bool v1622 = (v1614 == 0.0f);
                            bool v1623 = (v1606 == 0.0f);
                            bool v1624 = (v1622 || v1623);
                            float v1625 = (v1624 ? 0.0f : v1621);
                            float v1626 = (v1614 * v1593);
                            bool v1627 = (v1593 == 0.0f);
                            bool v1628 = (v1622 || v1627);
                            float v1629 = (v1628 ? 0.0f : v1626);
                            float v1630 = (v1614 * v1591);
                            bool v1631 = (v1591 == 0.0f);
                            bool v1632 = (v1622 || v1631);
                            float v1633 = (v1632 ? 0.0f : v1630);
                            float v1634 = (asfloat(0x80000000u) - v1597);
                            float v1635 = mad(v1620, v915, v1634);
                            float v1636 = (v1625 * v915);
                            bool v1637 = (v1625 == 0.0f);
                            bool v1638 = (v1637 || v1618);
                            float v1639 = (v1638 ? 0.0f : v1636);
                            float v1640 = (v1625 * v911);
                            bool v1641 = (v1637 || v1601);
                            float v1642 = (v1641 ? 0.0f : v1640);
                            float v1643 = (v1629 * v915);
                            bool v1644 = (v1629 == 0.0f);
                            bool v1645 = (v1644 || v1618);
                            float v1646 = (v1645 ? 0.0f : v1643);
                            float v1647 = mad(v1635, v1629, v1639);
                            float v1648 = (v1620 * v911);
                            bool v1649 = (v1620 == 0.0f);
                            bool v1650 = (v1649 || v1601);
                            float v1651 = (v1650 ? 0.0f : v1648);
                            float v1652 = mad(v1633, v1603, v1646);
                            float v1653 = mad(v822, 1.99218738f, 0.00392156886f);
                            float v1654 = mad(v1651, v1629, v1642);
                            float v1657 = (255.0f * v775);
                            float v1658 = mad(v1625, v920, v1652);
                            uint v1659 = asuint(v1658);
                            float v1660 = mad(v1615, v1633, v1654);
                            float v1661 = (v1633 * v1597);
                            bool v1662 = (v1633 == 0.0f);
                            bool v1663 = (v1662 || v1600);
                            float v1664 = (v1663 ? 0.0f : v1661);
                            uint v1665 = uint(v1657);
                            float v1666 = mad(v1664, v1651, v1647);
                            uint v1667 = asuint(v1666);
                            uint v1668 = (15u & v1665);
                            uint v1669 = ((v1665 >> 4u) & 15u);
                            uint v1670 = uint(v1653);
                            float v1671 = float(v1668);
                            uint v1672 = (v1669 & 255u);
                            float v1673 = float(v1672);
                            uint v1674 = asuint(v1673);
                            bool v1675 = (0u != v1670);
                            float v1678 = (0.0666666701f * v1671);
                            float v1681 = (0.0666666701f * v1673);
                            uint v1682 = asuint(v1681);
                            float v1683 = (v1675 ? 0.0799999982f : 0.0399999991f);
                            uint _t175 = 1065353216u;
                            float _t176 = 0.0f;
                            uint _t177 = 0u;
                            uint _t178 = v1674;
                            uint _t179 = v1670;
                            uint _t180 = 0u;
                            uint _t181 = v1659;
                            uint _t182 = v1667;
                            float _t183 = v1660;
                            uint _t184 = v1604;
                            float _t185 = v1678;
                            uint _t186 = v1009;
                            uint _t187 = 0u;
                            float _t188 = v1683;
                            float _t189 = 0.0f;
                            uint _t190 = v1682;
                            v1685 = _t175;
                            v1686 = _t176;
                            v1687 = _t177;
                            v1688 = _t178;
                            v1689 = _t179;
                            v1690 = _t180;
                            v1691 = _t181;
                            v1692 = _t182;
                            v1693 = _t183;
                            v1694 = _t184;
                            v1695 = _t185;
                            v1696 = _t186;
                            v1697 = _t187;
                            v1698 = _t188;
                            v1699 = _t189;
                            v1700 = _t190;
                        }
                        else
                        {
                            uint _t191 = v1583;
                            float _t192 = v1567;
                            uint _t193 = v1568;
                            uint _t194 = v1569;
                            uint _t195 = v1570;
                            uint _t196 = v1571;
                            uint _t197 = v1572;
                            uint _t198 = v1573;
                            float _t199 = v1574;
                            uint _t200 = v1575;
                            float _t201 = v1576;
                            uint _t202 = v1577;
                            uint _t203 = v1578;
                            float _t204 = v1579;
                            float _t205 = v1580;
                            uint _t206 = v1581;
                            v1685 = _t191;
                            v1686 = _t192;
                            v1687 = _t193;
                            v1688 = _t194;
                            v1689 = _t195;
                            v1690 = _t196;
                            v1691 = _t197;
                            v1692 = _t198;
                            v1693 = _t199;
                            v1694 = _t200;
                            v1695 = _t201;
                            v1696 = _t202;
                            v1697 = _t203;
                            v1698 = _t204;
                            v1699 = _t205;
                            v1700 = _t206;
                        }
                        if (v1584)
                        {
                            uint _t207 = v905;
                            uint _t208 = v888;
                            uint _t209 = v1685;
                            float _t210 = v1686;
                            uint _t211 = v1687;
                            uint _t212 = v266;
                            uint _t213 = v268;
                            float _t214 = v269;
                            uint _t215 = v772;
                            uint _t216 = v1688;
                            float _t217 = v775;
                            uint _t218 = v1690;
                            uint _t219 = v1691;
                            uint _t220 = v1692;
                            float _t221 = v1693;
                            uint _t222 = v1694;
                            float _t223 = v1695;
                            uint _t224 = v1696;
                            uint _t225 = v1697;
                            float _t226 = v1698;
                            float _t227 = v1699;
                            uint _t228 = 0u;
                            float _t229 = 0.0f;
                            float _t230 = 0.0f;
                            uint _t231 = v1700;
                            v2530 = _t207;
                            v2531 = _t208;
                            v2532 = _t209;
                            v2533 = _t210;
                            v2534 = _t211;
                            v2535 = _t212;
                            v2536 = _t213;
                            v2537 = _t214;
                            v2538 = _t215;
                            v2539 = _t216;
                            v2540 = _t217;
                            v2541 = _t218;
                            v2542 = _t219;
                            v2543 = _t220;
                            v2544 = _t221;
                            v2545 = _t222;
                            v2546 = _t223;
                            v2547 = _t224;
                            v2548 = _t225;
                            v2549 = _t226;
                            v2550 = _t227;
                            v2551 = _t228;
                            v2552 = _t229;
                            v2553 = _t230;
                            v2554 = _t231;
                        }
                        else
                        {
                            v1702 = (4097u & v1009);
                            v1703 = (4097u == v1702);
                            if (v1703)
                            {
                                float v1706 = mad(v824, 2.0f, -1.0f);
                                float v1707 = mad(v825, 2.0f, -1.0f);
                                bool v1708 = (0.0f <= v920);
                                float v1709 = (v1706 + v1707);
                                float v1710 = (v1709 * 0.5f);
                                float v1711 = (v1706 - v1707);
                                float v1712 = (v1711 * 0.5f);
                                float v1713 = abs(v1710);
                                float v1714 = (1.0f - v1713);
                                float v1715 = (v1712 * v1712);
                                float v1716 = (v1708 ? 1.0f : -1.0f);
                                float v1717 = (v1716 + v920);
                                float v1718 = (v1716 * v911);
                                bool v1719 = (v1716 == 0.0f);
                                bool v1720 = (v911 == 0.0f);
                                bool v1721 = (v1719 || v1720);
                                float v1722 = (v1721 ? 0.0f : v1718);
                                float v1723 = abs(v1712);
                                float v1724 = (v1714 - v1723);
                                float v1725 = mad(v1710, v1710, v1715);
                                float v1726 = (1.0f / v1717);
                                float v1727 = (v1722 * v911);
                                bool v1728 = (v1722 == 0.0f);
                                bool v1729 = (v1728 || v1720);
                                float v1730 = (v1729 ? 0.0f : v1727);
                                float v1731 = mad(v1724, v1724, v1725);
                                float v1732 = rsqrt(v1731);
                                float v1733 = mad(v1730, v1726, -1.0f);
                                float v1734 = (v1726 * v915);
                                bool v1735 = (v1726 == 0.0f);
                                bool v1736 = (v915 == 0.0f);
                                bool v1737 = (v1735 || v1736);
                                float v1738 = (v1737 ? 0.0f : v1734);
                                float v1739 = (v1732 * v1724);
                                bool v1740 = (v1732 == 0.0f);
                                bool v1741 = (v1724 == 0.0f);
                                bool v1742 = (v1740 || v1741);
                                float v1743 = (v1742 ? 0.0f : v1739);
                                float v1744 = (v1732 * v1710);
                                bool v1745 = (v1710 == 0.0f);
                                bool v1746 = (v1740 || v1745);
                                float v1747 = (v1746 ? 0.0f : v1744);
                                float v1748 = (v1732 * v1712);
                                bool v1749 = (v1712 == 0.0f);
                                bool v1750 = (v1740 || v1749);
                                float v1751 = (v1750 ? 0.0f : v1748);
                                float v1752 = (asfloat(0x80000000u) - v1716);
                                float v1753 = mad(v1738, v915, v1752);
                                float v1754 = (v1743 * v915);
                                bool v1755 = (v1743 == 0.0f);
                                bool v1756 = (v1755 || v1736);
                                float v1757 = (v1756 ? 0.0f : v1754);
                                float v1758 = (v1743 * v911);
                                bool v1759 = (v1755 || v1720);
                                float v1760 = (v1759 ? 0.0f : v1758);
                                float v1761 = mad(v1753, v1751, v1757);
                                float v1762 = (v1738 * v911);
                                bool v1763 = (v1738 == 0.0f);
                                bool v1764 = (v1763 || v1720);
                                float v1765 = (v1764 ? 0.0f : v1762);
                                uint v1766 = asuint(v1765);
                                float v1767 = (v1751 * v915);
                                bool v1768 = (v1751 == 0.0f);
                                bool v1769 = (v1768 || v1736);
                                float v1770 = (v1769 ? 0.0f : v1767);
                                float v1771 = mad(v1765, v1751, v1760);
                                float v1772 = mad(v775, 1.99218738f, 0.00392156886f);
                                float v1773 = mad(v1747, v1722, v1770);
                                float v1774 = mad(v1733, v1747, v1771);
                                float v1775 = (v1747 * v1716);
                                bool v1776 = (v1747 == 0.0f);
                                bool v1777 = (v1776 || v1719);
                                float v1778 = (v1777 ? 0.0f : v1775);
                                uint v1779 = uint(v1772);
                                float v1780 = mad(v1743, v920, v1773);
                                uint v1781 = asuint(v1780);
                                float v1782 = mad(v1778, v1765, v1761);
                                uint v1783 = asuint(v1782);
                                float v1784 = float(v1779);
                                bool v1785 = (0u != v1779);
                                float v1786 = mad(-0.501960814f, v1784, v775);
                                uint v1787 = asuint(v1786);
                                float v1790 = (2.00787401f * v1786);
                                float v1791 = saturate(v1790);
                                float v1792 = (v1785 ? 0.0799999982f : 0.0399999991f);
                                uint _t232 = 1065353216u;
                                float _t233 = 0.0f;
                                uint _t234 = 0u;
                                uint _t235 = v1766;
                                uint _t236 = 0u;
                                uint _t237 = v1781;
                                uint _t238 = v1783;
                                float _t239 = v1774;
                                uint _t240 = v1787;
                                float _t241 = v1791;
                                uint _t242 = v1009;
                                uint _t243 = 0u;
                                float _t244 = v1792;
                                float _t245 = 0.0f;
                                v1794 = _t232;
                                v1795 = _t233;
                                v1796 = _t234;
                                v1797 = _t235;
                                v1798 = _t236;
                                v1799 = _t237;
                                v1800 = _t238;
                                v1801 = _t239;
                                v1802 = _t240;
                                v1803 = _t241;
                                v1804 = _t242;
                                v1805 = _t243;
                                v1806 = _t244;
                                v1807 = _t245;
                            }
                            else
                            {
                                uint _t246 = v1702;
                                float _t247 = v1686;
                                uint _t248 = v1687;
                                uint _t249 = v1688;
                                uint _t250 = v1690;
                                uint _t251 = v1691;
                                uint _t252 = v1692;
                                float _t253 = v1693;
                                uint _t254 = v1694;
                                float _t255 = v1695;
                                uint _t256 = v1696;
                                uint _t257 = v1697;
                                float _t258 = v1698;
                                float _t259 = v1699;
                                v1794 = _t246;
                                v1795 = _t247;
                                v1796 = _t248;
                                v1797 = _t249;
                                v1798 = _t250;
                                v1799 = _t251;
                                v1800 = _t252;
                                v1801 = _t253;
                                v1802 = _t254;
                                v1803 = _t255;
                                v1804 = _t256;
                                v1805 = _t257;
                                v1806 = _t258;
                                v1807 = _t259;
                            }
                            if (v1703)
                            {
                                uint _t260 = v905;
                                uint _t261 = v888;
                                uint _t262 = v1794;
                                float _t263 = v1795;
                                uint _t264 = v1796;
                                uint _t265 = v266;
                                uint _t266 = v268;
                                float _t267 = v269;
                                uint _t268 = v772;
                                uint _t269 = v1797;
                                float _t270 = v775;
                                uint _t271 = v1689;
                                uint _t272 = v1798;
                                uint _t273 = v1799;
                                uint _t274 = v1800;
                                float _t275 = v1801;
                                uint _t276 = v1802;
                                float _t277 = v1803;
                                uint _t278 = v1804;
                                uint _t279 = v1805;
                                float _t280 = v1806;
                                float _t281 = v1807;
                                uint _t282 = 0u;
                                float _t283 = 0.0f;
                                float _t284 = 0.0f;
                                v2502 = _t260;
                                v2503 = _t261;
                                v2504 = _t262;
                                v2505 = _t263;
                                v2506 = _t264;
                                v2507 = _t265;
                                v2508 = _t266;
                                v2509 = _t267;
                                v2510 = _t268;
                                v2511 = _t269;
                                v2512 = _t270;
                                v2513 = _t271;
                                v2514 = _t272;
                                v2515 = _t273;
                                v2516 = _t274;
                                v2517 = _t275;
                                v2518 = _t276;
                                v2519 = _t277;
                                v2520 = _t278;
                                v2521 = _t279;
                                v2522 = _t280;
                                v2523 = _t281;
                                v2524 = _t282;
                                v2525 = _t283;
                                v2526 = _t284;
                            }
                            else
                            {
                                v1809 = (12u & v1009);
                                v1810 = (12u == v1809);
                                if (v1810)
                                {
                                    bool v1813 = (0.0f <= v920);
                                    float v1814 = mad(v822, 1.99218738f, 0.00392156886f);
                                    uint v1815 = uint(v1814);
                                    float v1816 = float(v1815);
                                    uint v1817 = (1u & v1815);
                                    float v1818 = asfloat(v1689);
                                    float v1819 = mad(-0.501960814f, v1816, v1818);
                                    bool v1820 = (1u == v1817);
                                    float v1823 = (0.707106769f * v820);
                                    float v1826 = (2.00787401f * v1819);
                                    float v1827 = saturate(v1826);
                                    float v1828 = (v1813 ? 1.0f : -1.0f);
                                    float v1829 = (v1828 + v920);
                                    float v1830 = mad(v1827, 2.0f, -1.0f);
                                    v1831 = asuint(v1830);
                                    float v1832 = (asfloat(0x80000000u) - v1823);
                                    float v1833 = mad(v1832, v1823, 1.0f);
                                    float v1834 = (1.0f / v1829);
                                    float v1835 = sqrt(v1833);
                                    float v1836 = (v1834 * v915);
                                    bool v1837 = (v1834 == 0.0f);
                                    bool v1838 = (v915 == 0.0f);
                                    bool v1839 = (v1837 || v1838);
                                    float v1840 = (v1839 ? 0.0f : v1836);
                                    float v1841 = (asfloat(0x80000000u) - v1828);
                                    float v1842 = mad(v1840, v915, v1841);
                                    float v1843 = (v1840 * v911);
                                    bool v1844 = (v1840 == 0.0f);
                                    bool v1845 = (v911 == 0.0f);
                                    bool v1846 = (v1844 || v1845);
                                    float v1847 = (v1846 ? 0.0f : v1843);
                                    float v1848 = (v1820 ? v1835 : v1823);
                                    float v1849 = (v1848 * v1828);
                                    bool v1850 = (v1848 == 0.0f);
                                    bool v1851 = (v1828 == 0.0f);
                                    bool v1852 = (v1850 || v1851);
                                    float v1853 = (v1852 ? 0.0f : v1849);
                                    float v1854 = (v1828 * v911);
                                    bool v1855 = (v1851 || v1845);
                                    float v1856 = (v1855 ? 0.0f : v1854);
                                    float v1857 = (v1853 * v1847);
                                    bool v1858 = (v1853 == 0.0f);
                                    bool v1859 = (v1847 == 0.0f);
                                    bool v1860 = (v1858 || v1859);
                                    float v1861 = (v1860 ? 0.0f : v1857);
                                    float v1862 = (v1848 * v1856);
                                    bool v1863 = (v1856 == 0.0f);
                                    bool v1864 = (v1850 || v1863);
                                    float v1865 = (v1864 ? 0.0f : v1862);
                                    float v1866 = (v1856 * v911);
                                    bool v1867 = (v1863 || v1845);
                                    float v1868 = (v1867 ? 0.0f : v1866);
                                    float v1869 = (v1820 ? v1823 : v1835);
                                    v1870 = mad(v1842, v1869, v1861);
                                    float v1871 = mad(v1869, v915, v1865);
                                    v1872 = asuint(v1871);
                                    float v1873 = mad(v1868, v1834, -1.0f);
                                    float v1876 = (255.0f * v825);
                                    float v1877 = (v1873 * v1848);
                                    bool v1878 = (v1873 == 0.0f);
                                    bool v1879 = (v1878 || v1850);
                                    float v1880 = (v1879 ? 0.0f : v1877);
                                    uint v1881 = uint(v1876);
                                    float v1882 = mad(v1847, v1869, v1880);
                                    v1883 = asuint(v1882);
                                    float v1886 = (255.0f * v824);
                                    uint v1887 = uint(v1886);
                                    uint v1888 = (v1881 << 8u);
                                    uint v1889 = (v1888 + v1887);
                                    uint v1890 = (31u & v1889);
                                    float v1891 = float(v1890);
                                    uint v1892 = ((v1889 >> 5u) & 31u);
                                    float v1895 = (0.0322580636f * v1891);
                                    uint v1896 = (v1892 & 255u);
                                    float v1897 = float(v1896);
                                    uint v1898 = ((v1889 >> 10u) & 31u);
                                    float v1901 = (0.0322580636f * v1897);
                                    uint v1902 = (v1898 & 255u);
                                    float v1903 = float(v1902);
                                    float v1906 = (0.0322580636f * v1903);
                                    bool v1907 = (0.0404499993f < v1895);
                                    float v1908 = mad(v1891, 0.0305763651f, 0.0521327034f);
                                    float v1909 = (v1907 ? v1908 : v1891);
                                    float v1910 = log2(v1909);
                                    float v1911 = (v1907 ? v1910 : v1891);
                                    float v1912 = (2.4000001f * v1911);
                                    bool v1913 = (v1911 == 0.0f);
                                    float v1914 = (v1913 ? 0.0f : v1912);
                                    float v1915 = (v1907 ? v1914 : v1891);
                                    v1916 = asuint(v1915);
                                    float v1917 = exp2(v1915);
                                    float v1918 = (v1907 ? v1917 : v1807);
                                    bool v1919 = (!(0.0404499993f < v1895));
                                    float v1920 = (0.00249675405f * v1915);
                                    bool v1921 = (v1915 == 0.0f);
                                    float v1922 = (v1921 ? 0.0f : v1920);
                                    v1923 = (v1919 ? v1922 : v1918);
                                    bool v1924 = (0.0404499993f < v1901);
                                    float v1925 = mad(v1897, 0.0305763651f, 0.0521327034f);
                                    float v1926 = (v1924 ? v1925 : v1897);
                                    float v1927 = log2(v1926);
                                    float v1928 = (v1924 ? v1927 : v1897);
                                    float v1929 = (2.4000001f * v1928);
                                    bool v1930 = (v1928 == 0.0f);
                                    float v1931 = (v1930 ? 0.0f : v1929);
                                    float v1932 = (v1924 ? v1931 : v1897);
                                    float v1933 = exp2(v1932);
                                    float v1934 = (v1924 ? v1933 : 0.0f);
                                    bool v1935 = (!(0.0404499993f < v1901));
                                    float v1936 = (0.00249675405f * v1932);
                                    bool v1937 = (v1932 == 0.0f);
                                    float v1938 = (v1937 ? 0.0f : v1936);
                                    v1939 = (v1935 ? v1938 : v1934);
                                    bool v1940 = (0.0404499993f < v1906);
                                    float v1941 = mad(v1903, 0.0305763651f, 0.0521327034f);
                                    float v1942 = (v1940 ? v1941 : v1903);
                                    float v1943 = log2(v1942);
                                    float v1944 = (v1940 ? v1943 : v1903);
                                    float v1945 = (2.4000001f * v1944);
                                    bool v1946 = (v1944 == 0.0f);
                                    float v1947 = (v1946 ? 0.0f : v1945);
                                    float v1948 = (v1940 ? v1947 : v1903);
                                    float v1949 = exp2(v1948);
                                    float v1950 = (v1940 ? v1949 : 0.0f);
                                    bool v1951 = (!(0.0404499993f < v1906));
                                    float v1952 = (0.00249675405f * v1948);
                                    bool v1953 = (v1948 == 0.0f);
                                    float v1954 = (v1953 ? 0.0f : v1952);
                                    v1955 = (v1951 ? v1954 : v1950);
                                    bool v1956 = (32767u < v1889);
                                    uint v1957 = (32u & v1009);
                                    v1958 = (v1956 ? 1u : 0u);
                                    bool v1959 = (0u == v1957);
                                    if (v1959)
                                    {
                                        uint v1965 = (v244 + 316u);
                                        float4 v1966 = float4(asfloat(h_ByteAddressBuffer(v234).Load(v1965)), 0.0f, 0.0f, 0.0f);
                                        float v1967 = v1966.x;
                                        float v1968 = WaveReadLaneFirst(v1967);
                                        uint v1969 = asuint(v1968);
                                        uint _t285 = v905;
                                        uint _t286 = v888;
                                        uint _t287 = v1969;
                                        v1971 = _t285;
                                        v1972 = _t286;
                                        v1973 = _t287;
                                    }
                                    else
                                    {
                                        uint _t288 = v899;
                                        uint _t289 = v899;
                                        uint _t290 = v772;
                                        v1971 = _t288;
                                        v1972 = _t289;
                                        v1973 = _t290;
                                    }
                                    uint v1974 = (16u | v1009);
                                    bool v1975 = (0.0f < v775);
                                    uint v1976 = (v1975 ? v1974 : v1009);
                                    uint _t291 = v1872;
                                    float _t292 = v1870;
                                    uint _t293 = v1883;
                                    uint _t294 = v1971;
                                    uint _t295 = v1972;
                                    uint _t296 = 0u;
                                    uint _t297 = v1831;
                                    uint _t298 = v921;
                                    uint _t299 = v916;
                                    float _t300 = v911;
                                    uint _t301 = v1916;
                                    float _t302 = 0.0f;
                                    uint _t303 = v1976;
                                    uint _t304 = v1973;
                                    float _t305 = 0.0399999991f;
                                    float _t306 = v1923;
                                    uint _t307 = v1958;
                                    float _t308 = v1939;
                                    float _t309 = v1955;
                                    v1978 = _t291;
                                    v1979 = _t292;
                                    v1980 = _t293;
                                    v1981 = _t294;
                                    v1982 = _t295;
                                    v1983 = _t296;
                                    v1984 = _t297;
                                    v1985 = _t298;
                                    v1986 = _t299;
                                    v1987 = _t300;
                                    v1988 = _t301;
                                    v1989 = _t302;
                                    v1990 = _t303;
                                    v1991 = _t304;
                                    v1992 = _t305;
                                    v1993 = _t306;
                                    v1994 = _t307;
                                    v1995 = _t308;
                                    v1996 = _t309;
                                }
                                else
                                {
                                    uint _t310 = v1809;
                                    float _t311 = v1795;
                                    uint _t312 = v1796;
                                    uint _t313 = v772;
                                    uint _t314 = v1797;
                                    uint _t315 = v1689;
                                    uint _t316 = v1798;
                                    uint _t317 = v1799;
                                    uint _t318 = v1800;
                                    float _t319 = v1801;
                                    uint _t320 = v1802;
                                    float _t321 = v1803;
                                    uint _t322 = v1804;
                                    uint _t323 = v1805;
                                    float _t324 = v1806;
                                    float _t325 = v1807;
                                    uint _t326 = 0u;
                                    float _t327 = 0.0f;
                                    float _t328 = 0.0f;
                                    v1978 = _t310;
                                    v1979 = _t311;
                                    v1980 = _t312;
                                    v1981 = _t313;
                                    v1982 = _t314;
                                    v1983 = _t315;
                                    v1984 = _t316;
                                    v1985 = _t317;
                                    v1986 = _t318;
                                    v1987 = _t319;
                                    v1988 = _t320;
                                    v1989 = _t321;
                                    v1990 = _t322;
                                    v1991 = _t323;
                                    v1992 = _t324;
                                    v1993 = _t325;
                                    v1994 = _t326;
                                    v1995 = _t327;
                                    v1996 = _t328;
                                }
                                if (v1810)
                                {
                                    uint _t329 = v1978;
                                    float _t330 = v1979;
                                    uint _t331 = v1980;
                                    uint _t332 = v266;
                                    uint _t333 = v268;
                                    float _t334 = v269;
                                    uint _t335 = v1981;
                                    uint _t336 = v1982;
                                    float _t337 = v775;
                                    uint _t338 = v1983;
                                    uint _t339 = v1984;
                                    uint _t340 = v1985;
                                    uint _t341 = v1986;
                                    float _t342 = v1987;
                                    uint _t343 = v1988;
                                    float _t344 = v1989;
                                    uint _t345 = v1990;
                                    uint _t346 = v1991;
                                    float _t347 = v1992;
                                    float _t348 = v1993;
                                    uint _t349 = v1994;
                                    float _t350 = v1995;
                                    float _t351 = v1996;
                                    v2477 = _t329;
                                    v2478 = _t330;
                                    v2479 = _t331;
                                    v2480 = _t332;
                                    v2481 = _t333;
                                    v2482 = _t334;
                                    v2483 = _t335;
                                    v2484 = _t336;
                                    v2485 = _t337;
                                    v2486 = _t338;
                                    v2487 = _t339;
                                    v2488 = _t340;
                                    v2489 = _t341;
                                    v2490 = _t342;
                                    v2491 = _t343;
                                    v2492 = _t344;
                                    v2493 = _t345;
                                    v2494 = _t346;
                                    v2495 = _t347;
                                    v2496 = _t348;
                                    v2497 = _t349;
                                    v2498 = _t350;
                                    v2499 = _t351;
                                }
                                else
                                {
                                    v1998 = (10u & v1009);
                                    v1999 = (10u == v1998);
                                    if (v1999)
                                    {
                                        float v2002 = sqrt(v265);
                                        bool v2003 = (0.0f < v775);
                                        float v2004 = sqrt(v267);
                                        uint v2005 = (16u | v1009);
                                        float v2006 = sqrt(v269);
                                        uint v2007 = asuint(v2006);
                                        float v2008 = (v2002 * v825);
                                        bool v2009 = (v2002 == 0.0f);
                                        bool v2010 = (v825 == 0.0f);
                                        bool v2011 = (v2009 || v2010);
                                        float v2012 = (v2011 ? 0.0f : v2008);
                                        uint v2013 = (v2003 ? v2005 : v1009);
                                        float v2014 = (v2004 * v825);
                                        bool v2015 = (v2004 == 0.0f);
                                        bool v2016 = (v2015 || v2010);
                                        float v2017 = (v2016 ? 0.0f : v2014);
                                        float v2018 = (v2006 * v825);
                                        bool v2019 = (v2006 == 0.0f);
                                        bool v2020 = (v2019 || v2010);
                                        float v2021 = (v2020 ? 0.0f : v2018);
                                        uint _t352 = 1065353216u;
                                        float _t353 = 0.0f;
                                        uint _t354 = 0u;
                                        uint _t355 = v2007;
                                        uint _t356 = v2005;
                                        uint _t357 = 0u;
                                        uint _t358 = 0u;
                                        uint _t359 = v921;
                                        uint _t360 = v916;
                                        float _t361 = v911;
                                        float _t362 = 0.0f;
                                        uint _t363 = v2013;
                                        uint _t364 = 0u;
                                        float _t365 = 0.0399999991f;
                                        float _t366 = v2012;
                                        float _t367 = v2017;
                                        float _t368 = v2021;
                                        v2023 = _t352;
                                        v2024 = _t353;
                                        v2025 = _t354;
                                        v2026 = _t355;
                                        v2027 = _t356;
                                        v2028 = _t357;
                                        v2029 = _t358;
                                        v2030 = _t359;
                                        v2031 = _t360;
                                        v2032 = _t361;
                                        v2033 = _t362;
                                        v2034 = _t363;
                                        v2035 = _t364;
                                        v2036 = _t365;
                                        v2037 = _t366;
                                        v2038 = _t367;
                                        v2039 = _t368;
                                    }
                                    else
                                    {
                                        uint _t369 = v1998;
                                        float _t370 = v1979;
                                        uint _t371 = v1980;
                                        uint _t372 = v266;
                                        uint _t373 = v268;
                                        uint _t374 = v1983;
                                        uint _t375 = v1984;
                                        uint _t376 = v1985;
                                        uint _t377 = v1986;
                                        float _t378 = v1987;
                                        float _t379 = v1989;
                                        uint _t380 = v1990;
                                        uint _t381 = v1991;
                                        float _t382 = v1992;
                                        float _t383 = v1993;
                                        float _t384 = v1995;
                                        float _t385 = v1996;
                                        v2023 = _t369;
                                        v2024 = _t370;
                                        v2025 = _t371;
                                        v2026 = _t372;
                                        v2027 = _t373;
                                        v2028 = _t374;
                                        v2029 = _t375;
                                        v2030 = _t376;
                                        v2031 = _t377;
                                        v2032 = _t378;
                                        v2033 = _t379;
                                        v2034 = _t380;
                                        v2035 = _t381;
                                        v2036 = _t382;
                                        v2037 = _t383;
                                        v2038 = _t384;
                                        v2039 = _t385;
                                    }
                                    if (v1999)
                                    {
                                        uint _t386 = v2023;
                                        float _t387 = v2024;
                                        uint _t388 = v2025;
                                        uint _t389 = v2026;
                                        uint _t390 = v2027;
                                        float _t391 = v269;
                                        float _t392 = v775;
                                        uint _t393 = v2028;
                                        uint _t394 = v2029;
                                        uint _t395 = v2030;
                                        uint _t396 = v2031;
                                        float _t397 = v2032;
                                        uint _t398 = v1988;
                                        float _t399 = v2033;
                                        uint _t400 = v2034;
                                        uint _t401 = v2035;
                                        float _t402 = v2036;
                                        float _t403 = v2037;
                                        float _t404 = v2038;
                                        float _t405 = v2039;
                                        v2455 = _t386;
                                        v2456 = _t387;
                                        v2457 = _t388;
                                        v2458 = _t389;
                                        v2459 = _t390;
                                        v2460 = _t391;
                                        v2461 = _t392;
                                        v2462 = _t393;
                                        v2463 = _t394;
                                        v2464 = _t395;
                                        v2465 = _t396;
                                        v2466 = _t397;
                                        v2467 = _t398;
                                        v2468 = _t399;
                                        v2469 = _t400;
                                        v2470 = _t401;
                                        v2471 = _t402;
                                        v2472 = _t403;
                                        v2473 = _t404;
                                        v2474 = _t405;
                                    }
                                    else
                                    {
                                        v2041 = (32832u & v1009);
                                        v2042 = (32832u == v2041);
                                        if (v2042)
                                        {
                                            bool v2045 = (0.0f <= v920);
                                            float v2046 = mad(v775, 7.96874952f, 0.00392156886f);
                                            uint v2047 = uint(v2046);
                                            float v2048 = (v2045 ? 1.0f : -1.0f);
                                            float v2049 = (v2048 + v920);
                                            uint v2050 = (1u & v2047);
                                            uint v2051 = (v2047 >> 1u);
                                            float v2052 = (1.0f / v2049);
                                            bool v2053 = (1u == v2050);
                                            float v2054 = float(v2047);
                                            uint v2055 = (v2047 >> 2u);
                                            uint v2056 = (1u & v2051);
                                            float v2057 = mad(-0.125490203f, v2054, v775);
                                            uint v2058 = (1u & v2055);
                                            bool v2059 = (1u == v2056);
                                            float v2060 = (v2052 * v915);
                                            bool v2061 = (v2052 == 0.0f);
                                            bool v2062 = (v915 == 0.0f);
                                            bool v2063 = (v2061 || v2062);
                                            float v2064 = (v2063 ? 0.0f : v2060);
                                            float v2067 = (8.22580624f * v2057);
                                            float v2068 = saturate(v2067);
                                            float v2069 = (asfloat(0x80000000u) - v2048);
                                            float v2070 = mad(v2064, v915, v2069);
                                            float v2073 = (0.707106769f * v2068);
                                            float v2074 = (asfloat(0x80000000u) - v2073);
                                            float v2075 = mad(v2074, v2073, 1.0f);
                                            float v2076 = sqrt(v2075);
                                            bool v2077 = (1u == v2058);
                                            float v2078 = (v2064 * v911);
                                            bool v2079 = (v2064 == 0.0f);
                                            bool v2080 = (v911 == 0.0f);
                                            bool v2081 = (v2079 || v2080);
                                            float v2082 = (v2081 ? 0.0f : v2078);
                                            float v2083 = (v2053 ? v2073 : v2076);
                                            float v2084 = (asfloat(0x80000000u) - v2083);
                                            float v2085 = (v2059 ? v2084 : v2083);
                                            float v2086 = (v2053 ? v2076 : v2073);
                                            float v2087 = (asfloat(0x80000000u) - v2086);
                                            float v2088 = (v2077 ? v2087 : v2086);
                                            uint v2089 = asuint(v2088);
                                            float v2090 = (v2088 * v2048);
                                            bool v2091 = (v2088 == 0.0f);
                                            bool v2092 = (v2048 == 0.0f);
                                            bool v2093 = (v2091 || v2092);
                                            float v2094 = (v2093 ? 0.0f : v2090);
                                            float v2095 = (v2094 * v2082);
                                            bool v2096 = (v2094 == 0.0f);
                                            bool v2097 = (v2082 == 0.0f);
                                            bool v2098 = (v2096 || v2097);
                                            float v2099 = (v2098 ? 0.0f : v2095);
                                            float v2100 = mad(v2070, v2085, v2099);
                                            float v2101 = (v2048 * v911);
                                            bool v2102 = (v2092 || v2080);
                                            float v2103 = (v2102 ? 0.0f : v2101);
                                            float v2104 = (v2088 * v2103);
                                            bool v2105 = (v2103 == 0.0f);
                                            bool v2106 = (v2091 || v2105);
                                            float v2107 = (v2106 ? 0.0f : v2104);
                                            float v2108 = (v2103 * v911);
                                            bool v2109 = (v2105 || v2080);
                                            float v2110 = (v2109 ? 0.0f : v2108);
                                            float v2111 = mad(v2085, v915, v2107);
                                            uint v2112 = asuint(v2111);
                                            float v2113 = mad(v2110, v2052, -1.0f);
                                            float v2114 = (v2113 * v2088);
                                            bool v2115 = (v2113 == 0.0f);
                                            bool v2116 = (v2115 || v2091);
                                            float v2117 = (v2116 ? 0.0f : v2114);
                                            float v2118 = mad(v2082, v2085, v2117);
                                            uint v2119 = asuint(v2118);
                                            uint _t406 = v2112;
                                            float _t407 = v2100;
                                            uint _t408 = v2119;
                                            uint _t409 = 0u;
                                            uint _t410 = v2089;
                                            float _t411 = v2094;
                                            uint _t412 = v2056;
                                            uint _t413 = 0u;
                                            uint _t414 = v921;
                                            uint _t415 = v916;
                                            float _t416 = v911;
                                            float _t417 = 0.0f;
                                            uint _t418 = v1009;
                                            uint _t419 = 0u;
                                            float _t420 = 0.0399999991f;
                                            float _t421 = 0.0f;
                                            float _t422 = 0.0f;
                                            float _t423 = 0.0f;
                                            v2121 = _t406;
                                            v2122 = _t407;
                                            v2123 = _t408;
                                            v2124 = _t409;
                                            v2125 = _t410;
                                            v2126 = _t411;
                                            v2127 = _t412;
                                            v2128 = _t413;
                                            v2129 = _t414;
                                            v2130 = _t415;
                                            v2131 = _t416;
                                            v2132 = _t417;
                                            v2133 = _t418;
                                            v2134 = _t419;
                                            v2135 = _t420;
                                            v2136 = _t421;
                                            v2137 = _t422;
                                            v2138 = _t423;
                                        }
                                        else
                                        {
                                            uint _t424 = v2041;
                                            float _t425 = v2024;
                                            uint _t426 = v2025;
                                            uint _t427 = v2026;
                                            uint _t428 = v2027;
                                            float _t429 = v269;
                                            uint _t430 = v2028;
                                            uint _t431 = v2029;
                                            uint _t432 = v2030;
                                            uint _t433 = v2031;
                                            float _t434 = v2032;
                                            float _t435 = v2033;
                                            uint _t436 = v2034;
                                            uint _t437 = v2035;
                                            float _t438 = v2036;
                                            float _t439 = v2037;
                                            float _t440 = v2038;
                                            float _t441 = v2039;
                                            v2121 = _t424;
                                            v2122 = _t425;
                                            v2123 = _t426;
                                            v2124 = _t427;
                                            v2125 = _t428;
                                            v2126 = _t429;
                                            v2127 = _t430;
                                            v2128 = _t431;
                                            v2129 = _t432;
                                            v2130 = _t433;
                                            v2131 = _t434;
                                            v2132 = _t435;
                                            v2133 = _t436;
                                            v2134 = _t437;
                                            v2135 = _t438;
                                            v2136 = _t439;
                                            v2137 = _t440;
                                            v2138 = _t441;
                                        }
                                        if (v2042)
                                        {
                                            uint _t442 = v2121;
                                            float _t443 = v2122;
                                            uint _t444 = v2123;
                                            uint _t445 = v2124;
                                            uint _t446 = v2125;
                                            float _t447 = v2126;
                                            float _t448 = v775;
                                            uint _t449 = v2128;
                                            uint _t450 = v2129;
                                            uint _t451 = v2130;
                                            float _t452 = v2131;
                                            uint _t453 = v1988;
                                            float _t454 = v2132;
                                            uint _t455 = v2133;
                                            uint _t456 = v2134;
                                            float _t457 = v2135;
                                            float _t458 = v2136;
                                            float _t459 = v2137;
                                            float _t460 = v2138;
                                            v2434 = _t442;
                                            v2435 = _t443;
                                            v2436 = _t444;
                                            v2437 = _t445;
                                            v2438 = _t446;
                                            v2439 = _t447;
                                            v2440 = _t448;
                                            v2441 = _t449;
                                            v2442 = _t450;
                                            v2443 = _t451;
                                            v2444 = _t452;
                                            v2445 = _t453;
                                            v2446 = _t454;
                                            v2447 = _t455;
                                            v2448 = _t456;
                                            v2449 = _t457;
                                            v2450 = _t458;
                                            v2451 = _t459;
                                            v2452 = _t460;
                                        }
                                        else
                                        {
                                            v2140 = (4096u & v1009);
                                            bool v2141 = (0u == v2140);
                                            if (v2141)
                                            {
                                                uint v2144 = (16912u & v1009);
                                                bool v2145 = (0u == v2144);
                                                if (v2145)
                                                {
                                                    uint v2148 = (1u & v1009);
                                                    v2149 = (0u == v2148);
                                                    if (v2149)
                                                    {
                                                        bool v2152 = (0u != v1009);
                                                        bool v2153 = (0.0f < v775);
                                                        uint v2154 = (16u | v1009);
                                                        bool v2155 = (v2153 && v2152);
                                                        uint v2156 = (v2155 ? v2154 : v1009);
                                                        uint _t461 = v2156;
                                                        uint _t462 = 0u;
                                                        v2158 = _t461;
                                                        v2159 = _t462;
                                                    }
                                                    else
                                                    {
                                                        uint _t463 = v1009;
                                                        uint _t464 = v1377;
                                                        v2158 = _t463;
                                                        v2159 = _t464;
                                                    }
                                                    if (v2149)
                                                    {
                                                        float _t465 = v2126;
                                                        uint _t466 = v921;
                                                        uint _t467 = v916;
                                                        float _t468 = v911;
                                                        float _t469 = 0.0f;
                                                        uint _t470 = v2158;
                                                        float _t471 = 0.0399999991f;
                                                        v2227 = _t465;
                                                        v2228 = _t466;
                                                        v2229 = _t467;
                                                        v2230 = _t468;
                                                        v2231 = _t469;
                                                        v2232 = _t470;
                                                        v2233 = _t471;
                                                    }
                                                    else
                                                    {
                                                        float v2163 = (255.0f * v822);
                                                        float v2166 = (255.0f * v824);
                                                        float v2169 = (255.0f * v825);
                                                        uint v2170 = uint(v2163);
                                                        uint v2171 = uint(v2166);
                                                        uint v2172 = uint(v2169);
                                                        uint v2173 = (v2171 << 8u);
                                                        uint v2174 = (v2173 | v2170);
                                                        uint v2175 = (v2172 << 16u);
                                                        uint v2176 = (v2175 | v2174);
                                                        uint v2177 = (4095u & v2174);
                                                        uint v2178 = ((v2176 >> 12u) & 4095u);
                                                        float v2179 = float(v2177);
                                                        float v2180 = float(v2178);
                                                        float v2181 = mad(0.000488400517f, v2179, -1.0f);
                                                        float v2182 = mad(0.000488400517f, v2180, -1.0f);
                                                        float v2183 = abs(v2181);
                                                        float v2184 = (1.0f - v2183);
                                                        bool v2185 = (0.0f <= v2182);
                                                        float v2186 = abs(v2182);
                                                        float v2187 = (v2184 - v2186);
                                                        float v2188 = (asfloat(0x80000000u) - v2187);
                                                        float v2189 = saturate(v2188);
                                                        float v2190 = (asfloat(0x80000000u) - v2189);
                                                        float v2191 = (v2185 ? v2190 : v2189);
                                                        bool v2192 = (0.0f <= v2181);
                                                        float v2193 = (v2191 + v2182);
                                                        float v2194 = (v2192 ? v2190 : v2189);
                                                        float v2195 = mad(v775, 1.99218738f, 0.00392156886f);
                                                        float v2196 = (v2194 + v2181);
                                                        float v2197 = (v2193 * v2193);
                                                        uint v2198 = uint(v2195);
                                                        float v2199 = mad(v2196, v2196, v2197);
                                                        float v2200 = float(v2198);
                                                        bool v2201 = (0u != v2198);
                                                        float v2202 = mad(v2187, v2187, v2199);
                                                        float v2203 = mad(-0.501960814f, v2200, v775);
                                                        float v2204 = (v2201 ? 0.0799999982f : 0.0399999991f);
                                                        float v2205 = rsqrt(v2202);
                                                        float v2208 = (2.00787401f * v2203);
                                                        float v2209 = saturate(v2208);
                                                        float v2210 = (v2196 * v2205);
                                                        bool v2211 = (v2196 == 0.0f);
                                                        bool v2212 = (v2205 == 0.0f);
                                                        bool v2213 = (v2211 || v2212);
                                                        float v2214 = (v2213 ? 0.0f : v2210);
                                                        float v2215 = (v2193 * v2205);
                                                        bool v2216 = (v2193 == 0.0f);
                                                        bool v2217 = (v2216 || v2212);
                                                        float v2218 = (v2217 ? 0.0f : v2215);
                                                        uint v2219 = asuint(v2218);
                                                        float v2220 = (v2205 * v2187);
                                                        bool v2221 = (v2187 == 0.0f);
                                                        bool v2222 = (v2212 || v2221);
                                                        float v2223 = (v2222 ? 0.0f : v2220);
                                                        uint v2224 = asuint(v2223);
                                                        float _t472 = v2203;
                                                        uint _t473 = v2224;
                                                        uint _t474 = v2219;
                                                        float _t475 = v2214;
                                                        float _t476 = v2209;
                                                        uint _t477 = v1009;
                                                        float _t478 = v2204;
                                                        v2227 = _t472;
                                                        v2228 = _t473;
                                                        v2229 = _t474;
                                                        v2230 = _t475;
                                                        v2231 = _t476;
                                                        v2232 = _t477;
                                                        v2233 = _t478;
                                                    }
                                                    uint _t479 = v2159;
                                                    float _t480 = v2227;
                                                    uint _t481 = v2228;
                                                    uint _t482 = v2229;
                                                    float _t483 = v2230;
                                                    float _t484 = v2231;
                                                    uint _t485 = v2232;
                                                    float _t486 = v2233;
                                                    v2235 = _t479;
                                                    v2236 = _t480;
                                                    v2237 = _t481;
                                                    v2238 = _t482;
                                                    v2239 = _t483;
                                                    v2240 = _t484;
                                                    v2241 = _t485;
                                                    v2242 = _t486;
                                                }
                                                else
                                                {
                                                    uint _t487 = 0u;
                                                    float _t488 = v2126;
                                                    uint _t489 = v921;
                                                    uint _t490 = v916;
                                                    float _t491 = v911;
                                                    float _t492 = 0.0f;
                                                    uint _t493 = v1009;
                                                    float _t494 = 0.0399999991f;
                                                    v2235 = _t487;
                                                    v2236 = _t488;
                                                    v2237 = _t489;
                                                    v2238 = _t490;
                                                    v2239 = _t491;
                                                    v2240 = _t492;
                                                    v2241 = _t493;
                                                    v2242 = _t494;
                                                }
                                                uint _t495 = v2235;
                                                float _t496 = v2236;
                                                uint _t497 = v2237;
                                                uint _t498 = v2238;
                                                float _t499 = v2239;
                                                float _t500 = v2240;
                                                uint _t501 = v2241;
                                                float _t502 = v2242;
                                                v2244 = _t495;
                                                v2245 = _t496;
                                                v2246 = _t497;
                                                v2247 = _t498;
                                                v2248 = _t499;
                                                v2249 = _t500;
                                                v2250 = _t501;
                                                v2251 = _t502;
                                            }
                                            else
                                            {
                                                uint _t503 = v2124;
                                                float _t504 = v2126;
                                                uint _t505 = v2129;
                                                uint _t506 = v2130;
                                                float _t507 = v2131;
                                                float _t508 = v2132;
                                                uint _t509 = v2133;
                                                float _t510 = v2135;
                                                v2244 = _t503;
                                                v2245 = _t504;
                                                v2246 = _t505;
                                                v2247 = _t506;
                                                v2248 = _t507;
                                                v2249 = _t508;
                                                v2250 = _t509;
                                                v2251 = _t510;
                                            }
                                            bool v2252 = (0u != v2140);
                                            v2253 = (v2252 ? 0.0f : v2249);
                                            v2254 = (v2252 ? 0.0399999991f : v2251);
                                            v2255 = (v2252 ? v1009 : v2250);
                                            v2256 = (v2252 ? v921 : v2246);
                                            v2257 = (v2252 ? v916 : v2247);
                                            v2258 = (v2252 ? 0u : v2244);
                                            v2259 = (v2252 ? v911 : v2248);
                                            uint v2260 = (v2255 >> 2u);
                                            uint v2261 = (1u & v2260);
                                            bool v2262 = (1u == v2261);
                                            if (v2262)
                                            {
                                                bool v2265 = (0.0f <= v920);
                                                float v2266 = mad(v822, 1.99218738f, 0.00392156886f);
                                                uint v2267 = uint(v2266);
                                                float v2268 = (v2265 ? 1.0f : -1.0f);
                                                float v2269 = (v2268 + v920);
                                                float v2270 = float(v2267);
                                                uint v2271 = (1u & v2267);
                                                float v2272 = (1.0f / v2269);
                                                float v2273 = asfloat(v2127);
                                                float v2274 = mad(-0.501960814f, v2270, v2273);
                                                bool v2275 = (1u == v2271);
                                                float v2278 = (0.707106769f * v820);
                                                float v2281 = (2.00787401f * v2274);
                                                float v2282 = saturate(v2281);
                                                float v2283 = (v2272 * v915);
                                                bool v2284 = (v2272 == 0.0f);
                                                bool v2285 = (v915 == 0.0f);
                                                bool v2286 = (v2284 || v2285);
                                                float v2287 = (v2286 ? 0.0f : v2283);
                                                float v2288 = mad(v2282, 2.0f, -1.0f);
                                                uint v2289 = asuint(v2288);
                                                float v2290 = (asfloat(0x80000000u) - v2278);
                                                float v2291 = mad(v2290, v2278, 1.0f);
                                                float v2292 = (asfloat(0x80000000u) - v2268);
                                                float v2293 = mad(v2287, v915, v2292);
                                                float v2294 = (v2287 * v911);
                                                bool v2295 = (v2287 == 0.0f);
                                                bool v2296 = (v911 == 0.0f);
                                                bool v2297 = (v2295 || v2296);
                                                float v2298 = (v2297 ? 0.0f : v2294);
                                                float v2299 = sqrt(v2291);
                                                float v2300 = (v2275 ? v2299 : v2278);
                                                float v2301 = (v2300 * v2268);
                                                bool v2302 = (v2300 == 0.0f);
                                                bool v2303 = (v2268 == 0.0f);
                                                bool v2304 = (v2302 || v2303);
                                                float v2305 = (v2304 ? 0.0f : v2301);
                                                float v2306 = (v2268 * v911);
                                                bool v2307 = (v2303 || v2296);
                                                float v2308 = (v2307 ? 0.0f : v2306);
                                                float v2309 = (v2305 * v2298);
                                                bool v2310 = (v2305 == 0.0f);
                                                bool v2311 = (v2298 == 0.0f);
                                                bool v2312 = (v2310 || v2311);
                                                float v2313 = (v2312 ? 0.0f : v2309);
                                                float v2314 = (v2300 * v2308);
                                                bool v2315 = (v2308 == 0.0f);
                                                bool v2316 = (v2302 || v2315);
                                                float v2317 = (v2316 ? 0.0f : v2314);
                                                float v2318 = (v2308 * v911);
                                                bool v2319 = (v2315 || v2296);
                                                float v2320 = (v2319 ? 0.0f : v2318);
                                                float v2321 = (v2275 ? v2278 : v2299);
                                                float v2322 = mad(v2293, v2321, v2313);
                                                float v2323 = mad(v2321, v915, v2317);
                                                uint v2324 = asuint(v2323);
                                                float v2325 = mad(v2320, v2272, -1.0f);
                                                float v2326 = (v2325 * v2300);
                                                bool v2327 = (v2325 == 0.0f);
                                                bool v2328 = (v2327 || v2302);
                                                float v2329 = (v2328 ? 0.0f : v2326);
                                                float v2330 = mad(v2298, v2321, v2329);
                                                uint v2331 = asuint(v2330);
                                                uint _t511 = v2324;
                                                float _t512 = v2322;
                                                uint _t513 = v2331;
                                                float _t514 = v2272;
                                                float _t515 = v2300;
                                                uint _t516 = v2289;
                                                v2333 = _t511;
                                                v2334 = _t512;
                                                v2335 = _t513;
                                                v2336 = _t514;
                                                v2337 = _t515;
                                                v2338 = _t516;
                                            }
                                            else
                                            {
                                                uint _t517 = 1065353216u;
                                                float _t518 = 0.0f;
                                                uint _t519 = 0u;
                                                float _t520 = v2245;
                                                float _t521 = v775;
                                                uint _t522 = 0u;
                                                v2333 = _t517;
                                                v2334 = _t518;
                                                v2335 = _t519;
                                                v2336 = _t520;
                                                v2337 = _t521;
                                                v2338 = _t522;
                                            }
                                            uint v2339 = (33280u & v2255);
                                            bool v2340 = (32768u == v2339);
                                            if (v2340)
                                            {
                                                uint v2343 = (65536u & v2255);
                                                bool v2344 = (0u == v2343);
                                                if (v2344)
                                                {
                                                    float v2349 = (255.0f * v822);
                                                    float v2352 = (0.707106769f * v824);
                                                    bool v2353 = (0.0f <= v920);
                                                    uint v2354 = uint(v2349);
                                                    float v2355 = (asfloat(0x80000000u) - v2352);
                                                    float v2356 = mad(v2355, v2352, 1.0f);
                                                    uint v2357 = (v2354 >> 2u);
                                                    uint v2358 = (1u & v2354);
                                                    float v2359 = (v2353 ? 1.0f : -1.0f);
                                                    float v2360 = (v2359 + v920);
                                                    float v2361 = sqrt(v2356);
                                                    uint v2362 = (v2354 >> 1u);
                                                    uint v2363 = (1u & v2357);
                                                    bool v2364 = (1u == v2358);
                                                    float v2365 = (v2359 * v911);
                                                    bool v2366 = (v2359 == 0.0f);
                                                    bool v2367 = (v911 == 0.0f);
                                                    bool v2368 = (v2366 || v2367);
                                                    float v2369 = (v2368 ? 0.0f : v2365);
                                                    float v2370 = (1.0f / v2360);
                                                    uint v2371 = (1u & v2362);
                                                    bool v2372 = (1u == v2363);
                                                    float v2373 = (v2369 * v911);
                                                    bool v2374 = (v2369 == 0.0f);
                                                    bool v2375 = (v2374 || v2367);
                                                    float v2376 = (v2375 ? 0.0f : v2373);
                                                    bool v2377 = (1u == v2371);
                                                    float v2378 = (v2364 ? v2361 : v2352);
                                                    float v2379 = (asfloat(0x80000000u) - v2378);
                                                    float v2380 = (v2372 ? v2379 : v2378);
                                                    float v2381 = (v2370 * v915);
                                                    bool v2382 = (v2370 == 0.0f);
                                                    bool v2383 = (v915 == 0.0f);
                                                    bool v2384 = (v2382 || v2383);
                                                    float v2385 = (v2384 ? 0.0f : v2381);
                                                    float v2386 = mad(v2376, v2370, -1.0f);
                                                    float v2387 = (v2364 ? v2352 : v2361);
                                                    float v2388 = (asfloat(0x80000000u) - v2387);
                                                    float v2389 = (v2377 ? v2388 : v2387);
                                                    float v2390 = (v2380 * v2359);
                                                    bool v2391 = (v2380 == 0.0f);
                                                    bool v2392 = (v2391 || v2366);
                                                    float v2393 = (v2392 ? 0.0f : v2390);
                                                    float v2394 = (v2385 * v911);
                                                    bool v2395 = (v2385 == 0.0f);
                                                    bool v2396 = (v2395 || v2367);
                                                    float v2397 = (v2396 ? 0.0f : v2394);
                                                    float v2398 = (v2380 * v2369);
                                                    bool v2399 = (v2391 || v2374);
                                                    float v2400 = (v2399 ? 0.0f : v2398);
                                                    float v2401 = (asfloat(0x80000000u) - v2359);
                                                    float v2402 = mad(v2385, v915, v2401);
                                                    uint v2403 = asuint(v2402);
                                                    float v2404 = (v2386 * v2380);
                                                    bool v2405 = (v2386 == 0.0f);
                                                    bool v2406 = (v2405 || v2391);
                                                    float v2407 = (v2406 ? 0.0f : v2404);
                                                    float v2408 = (v2393 * v2397);
                                                    bool v2409 = (v2393 == 0.0f);
                                                    bool v2410 = (v2397 == 0.0f);
                                                    bool v2411 = (v2409 || v2410);
                                                    float v2412 = (v2411 ? 0.0f : v2408);
                                                    float v2413 = mad(v2389, v915, v2400);
                                                    uint v2414 = asuint(v2413);
                                                    float v2415 = mad(v2397, v2389, v2407);
                                                    uint v2416 = asuint(v2415);
                                                    float v2417 = mad(v2402, v2389, v2412);
                                                    uint _t523 = v2414;
                                                    float _t524 = v2417;
                                                    uint _t525 = v2416;
                                                    float _t526 = v2397;
                                                    float _t527 = v2393;
                                                    uint _t528 = v2403;
                                                    v2419 = _t523;
                                                    v2420 = _t524;
                                                    v2421 = _t525;
                                                    v2422 = _t526;
                                                    v2423 = _t527;
                                                    v2424 = _t528;
                                                }
                                                else
                                                {
                                                    uint _t529 = 0u;
                                                    float _t530 = 0.0f;
                                                    uint _t531 = 0u;
                                                    float _t532 = v2336;
                                                    float _t533 = v2337;
                                                    uint _t534 = v1988;
                                                    v2419 = _t529;
                                                    v2420 = _t530;
                                                    v2421 = _t531;
                                                    v2422 = _t532;
                                                    v2423 = _t533;
                                                    v2424 = _t534;
                                                }
                                            }
                                            else
                                            {
                                                uint _t535 = v2333;
                                                float _t536 = v2334;
                                                uint _t537 = v2335;
                                                float _t538 = v2336;
                                                float _t539 = v2337;
                                                uint _t540 = v1988;
                                                v2419 = _t535;
                                                v2420 = _t536;
                                                v2421 = _t537;
                                                v2422 = _t538;
                                                v2423 = _t539;
                                                v2424 = _t540;
                                            }
                                            uint v2425 = (v2255 >> 3u);
                                            uint v2426 = (1u & v2425);
                                            bool v2427 = (1u == v2426);
                                            float v2428 = (v2427 ? v820 : 0.0f);
                                            float v2429 = (v2427 ? v822 : 0.0f);
                                            float v2430 = (v2427 ? v824 : 0.0f);
                                            uint v2431 = (v2427 ? v826 : 0u);
                                            uint _t541 = v2419;
                                            float _t542 = v2420;
                                            uint _t543 = v2421;
                                            uint _t544 = v2258;
                                            uint _t545 = v2426;
                                            float _t546 = v2422;
                                            float _t547 = v2423;
                                            uint _t548 = v2338;
                                            uint _t549 = v2256;
                                            uint _t550 = v2257;
                                            float _t551 = v2259;
                                            uint _t552 = v2424;
                                            float _t553 = v2253;
                                            uint _t554 = v2255;
                                            uint _t555 = v2431;
                                            float _t556 = v2254;
                                            float _t557 = v2428;
                                            float _t558 = v2429;
                                            float _t559 = v2430;
                                            v2434 = _t541;
                                            v2435 = _t542;
                                            v2436 = _t543;
                                            v2437 = _t544;
                                            v2438 = _t545;
                                            v2439 = _t546;
                                            v2440 = _t547;
                                            v2441 = _t548;
                                            v2442 = _t549;
                                            v2443 = _t550;
                                            v2444 = _t551;
                                            v2445 = _t552;
                                            v2446 = _t553;
                                            v2447 = _t554;
                                            v2448 = _t555;
                                            v2449 = _t556;
                                            v2450 = _t557;
                                            v2451 = _t558;
                                            v2452 = _t559;
                                        }
                                        uint _t560 = v2434;
                                        float _t561 = v2435;
                                        uint _t562 = v2436;
                                        uint _t563 = v2437;
                                        uint _t564 = v2438;
                                        float _t565 = v2439;
                                        float _t566 = v2440;
                                        uint _t567 = v2437;
                                        uint _t568 = v2441;
                                        uint _t569 = v2442;
                                        uint _t570 = v2443;
                                        float _t571 = v2444;
                                        uint _t572 = v2445;
                                        float _t573 = v2446;
                                        uint _t574 = v2447;
                                        uint _t575 = v2448;
                                        float _t576 = v2449;
                                        float _t577 = v2450;
                                        float _t578 = v2451;
                                        float _t579 = v2452;
                                        v2455 = _t560;
                                        v2456 = _t561;
                                        v2457 = _t562;
                                        v2458 = _t563;
                                        v2459 = _t564;
                                        v2460 = _t565;
                                        v2461 = _t566;
                                        v2462 = _t567;
                                        v2463 = _t568;
                                        v2464 = _t569;
                                        v2465 = _t570;
                                        v2466 = _t571;
                                        v2467 = _t572;
                                        v2468 = _t573;
                                        v2469 = _t574;
                                        v2470 = _t575;
                                        v2471 = _t576;
                                        v2472 = _t577;
                                        v2473 = _t578;
                                        v2474 = _t579;
                                    }
                                    uint _t580 = v2455;
                                    float _t581 = v2456;
                                    uint _t582 = v2457;
                                    uint _t583 = v2458;
                                    uint _t584 = v2459;
                                    float _t585 = v2460;
                                    uint _t586 = v905;
                                    uint _t587 = v888;
                                    float _t588 = v2461;
                                    uint _t589 = v2462;
                                    uint _t590 = v2463;
                                    uint _t591 = v2464;
                                    uint _t592 = v2465;
                                    float _t593 = v2466;
                                    uint _t594 = v2467;
                                    float _t595 = v2468;
                                    uint _t596 = v2469;
                                    uint _t597 = v2470;
                                    float _t598 = v2471;
                                    float _t599 = v2472;
                                    uint _t600 = 0u;
                                    float _t601 = v2473;
                                    float _t602 = v2474;
                                    v2477 = _t580;
                                    v2478 = _t581;
                                    v2479 = _t582;
                                    v2480 = _t583;
                                    v2481 = _t584;
                                    v2482 = _t585;
                                    v2483 = _t586;
                                    v2484 = _t587;
                                    v2485 = _t588;
                                    v2486 = _t589;
                                    v2487 = _t590;
                                    v2488 = _t591;
                                    v2489 = _t592;
                                    v2490 = _t593;
                                    v2491 = _t594;
                                    v2492 = _t595;
                                    v2493 = _t596;
                                    v2494 = _t597;
                                    v2495 = _t598;
                                    v2496 = _t599;
                                    v2497 = _t600;
                                    v2498 = _t601;
                                    v2499 = _t602;
                                }
                                uint _t603 = v2483;
                                uint _t604 = v2484;
                                uint _t605 = v2477;
                                float _t606 = v2478;
                                uint _t607 = v2479;
                                uint _t608 = v2480;
                                uint _t609 = v2481;
                                float _t610 = v2482;
                                uint _t611 = v2483;
                                uint _t612 = v2484;
                                float _t613 = v2485;
                                uint _t614 = v2486;
                                uint _t615 = v2487;
                                uint _t616 = v2488;
                                uint _t617 = v2489;
                                float _t618 = v2490;
                                uint _t619 = v2491;
                                float _t620 = v2492;
                                uint _t621 = v2493;
                                uint _t622 = v2494;
                                float _t623 = v2495;
                                float _t624 = v2496;
                                uint _t625 = v2497;
                                float _t626 = v2498;
                                float _t627 = v2499;
                                v2502 = _t603;
                                v2503 = _t604;
                                v2504 = _t605;
                                v2505 = _t606;
                                v2506 = _t607;
                                v2507 = _t608;
                                v2508 = _t609;
                                v2509 = _t610;
                                v2510 = _t611;
                                v2511 = _t612;
                                v2512 = _t613;
                                v2513 = _t614;
                                v2514 = _t615;
                                v2515 = _t616;
                                v2516 = _t617;
                                v2517 = _t618;
                                v2518 = _t619;
                                v2519 = _t620;
                                v2520 = _t621;
                                v2521 = _t622;
                                v2522 = _t623;
                                v2523 = _t624;
                                v2524 = _t625;
                                v2525 = _t626;
                                v2526 = _t627;
                            }
                            uint _t628 = v2502;
                            uint _t629 = v2503;
                            uint _t630 = v2504;
                            float _t631 = v2505;
                            uint _t632 = v2506;
                            uint _t633 = v2507;
                            uint _t634 = v2508;
                            float _t635 = v2509;
                            uint _t636 = v2510;
                            uint _t637 = v2511;
                            float _t638 = v2512;
                            uint _t639 = v2514;
                            uint _t640 = v2515;
                            uint _t641 = v2516;
                            float _t642 = v2517;
                            uint _t643 = v2518;
                            float _t644 = v2519;
                            uint _t645 = v2520;
                            uint _t646 = v2521;
                            float _t647 = v2522;
                            float _t648 = v2523;
                            uint _t649 = v2524;
                            float _t650 = v2525;
                            float _t651 = v2526;
                            uint _t652 = v2513;
                            v2530 = _t628;
                            v2531 = _t629;
                            v2532 = _t630;
                            v2533 = _t631;
                            v2534 = _t632;
                            v2535 = _t633;
                            v2536 = _t634;
                            v2537 = _t635;
                            v2538 = _t636;
                            v2539 = _t637;
                            v2540 = _t638;
                            v2541 = _t639;
                            v2542 = _t640;
                            v2543 = _t641;
                            v2544 = _t642;
                            v2545 = _t643;
                            v2546 = _t644;
                            v2547 = _t645;
                            v2548 = _t646;
                            v2549 = _t647;
                            v2550 = _t648;
                            v2551 = _t649;
                            v2552 = _t650;
                            v2553 = _t651;
                            v2554 = _t652;
                        }
                    }
                    uint _t653 = v2530;
                    uint _t654 = v2531;
                    uint _t655 = v2532;
                    float _t656 = v2533;
                    uint _t657 = v2534;
                    uint _t658 = v2535;
                    uint _t659 = v2536;
                    float _t660 = v2537;
                    uint _t661 = v2538;
                    uint _t662 = v2539;
                    float _t663 = v2540;
                    uint _t664 = v2554;
                    uint _t665 = v2541;
                    uint _t666 = v2542;
                    uint _t667 = v2543;
                    float _t668 = v2544;
                    uint _t669 = v2545;
                    float _t670 = v2546;
                    uint _t671 = v2547;
                    uint _t672 = v2548;
                    float _t673 = v2549;
                    float _t674 = v2550;
                    uint _t675 = v2551;
                    float _t676 = v2552;
                    float _t677 = v2553;
                    uint _t678 = v2554;
                    uint _t679 = 0u;
                    v2557 = _t653;
                    v2558 = _t654;
                    v2559 = _t655;
                    v2560 = _t656;
                    v2561 = _t657;
                    v2562 = _t658;
                    v2563 = _t659;
                    v2564 = _t660;
                    v2565 = _t661;
                    v2566 = _t662;
                    v2567 = _t663;
                    v2568 = _t664;
                    v2569 = _t665;
                    v2570 = _t666;
                    v2571 = _t667;
                    v2572 = _t668;
                    v2573 = _t669;
                    v2574 = _t670;
                    v2575 = _t671;
                    v2576 = _t672;
                    v2577 = _t673;
                    v2578 = _t674;
                    v2579 = _t675;
                    v2580 = _t676;
                    v2581 = _t677;
                    v2582 = _t678;
                    v2583 = _t679;
                }
                uint _t680 = v2557;
                uint _t681 = v2558;
                uint _t682 = v2559;
                float _t683 = v2560;
                uint _t684 = v2561;
                uint _t685 = v2562;
                uint _t686 = v2563;
                float _t687 = v2564;
                uint _t688 = v2565;
                uint _t689 = v2566;
                float _t690 = v2567;
                uint _t691 = v2568;
                uint _t692 = v2569;
                uint _t693 = v2570;
                uint _t694 = v2571;
                float _t695 = v2572;
                uint _t696 = v2573;
                float _t697 = v2574;
                uint _t698 = v2575;
                uint _t699 = v2576;
                float _t700 = v1375;
                float _t701 = v2577;
                uint _t702 = 0u;
                float _t703 = v2578;
                uint _t704 = v2579;
                float _t705 = v2580;
                float _t706 = v2581;
                uint _t707 = v2582;
                uint _t708 = v921;
                uint _t709 = v916;
                float _t710 = v911;
                uint _t711 = v2583;
                v2585 = _t680;
                v2586 = _t681;
                v2587 = _t682;
                v2588 = _t683;
                v2589 = _t684;
                v2590 = _t685;
                v2591 = _t686;
                v2592 = _t687;
                v2593 = _t688;
                v2594 = _t689;
                v2595 = _t690;
                v2596 = _t691;
                v2597 = _t692;
                v2598 = _t693;
                v2599 = _t694;
                v2600 = _t695;
                v2601 = _t696;
                v2602 = _t697;
                v2603 = _t698;
                v2604 = _t699;
                v2605 = _t700;
                v2606 = _t701;
                v2607 = _t702;
                v2608 = _t703;
                v2609 = _t704;
                v2610 = _t705;
                v2611 = _t706;
                v2612 = _t707;
                v2613 = _t708;
                v2614 = _t709;
                v2615 = _t710;
                v2616 = _t711;
            }
            else
            {
                uint _t712 = v905;
                uint _t713 = v888;
                uint _t714 = v681;
                float _t715 = v679;
                uint _t716 = v891;
                uint _t717 = v266;
                uint _t718 = v268;
                float _t719 = v269;
                uint _t720 = v772;
                uint _t721 = v774;
                float _t722 = v775;
                uint _t723 = v823;
                uint _t724 = v1227;
                uint _t725 = v1217;
                uint _t726 = v1218;
                float _t727 = v1219;
                uint _t728 = v802;
                float _t729 = v1220;
                uint _t730 = v1221;
                uint _t731 = v1222;
                float _t732 = v754;
                float _t733 = v755;
                uint _t734 = v821;
                float _t735 = v757;
                uint _t736 = 0u;
                float _t737 = 0.0f;
                float _t738 = 0.0f;
                uint _t739 = v826;
                uint _t740 = 0u;
                uint _t741 = 0u;
                float _t742 = 0.0f;
                uint _t743 = 0u;
                v2585 = _t712;
                v2586 = _t713;
                v2587 = _t714;
                v2588 = _t715;
                v2589 = _t716;
                v2590 = _t717;
                v2591 = _t718;
                v2592 = _t719;
                v2593 = _t720;
                v2594 = _t721;
                v2595 = _t722;
                v2596 = _t723;
                v2597 = _t724;
                v2598 = _t725;
                v2599 = _t726;
                v2600 = _t727;
                v2601 = _t728;
                v2602 = _t729;
                v2603 = _t730;
                v2604 = _t731;
                v2605 = _t732;
                v2606 = _t733;
                v2607 = _t734;
                v2608 = _t735;
                v2609 = _t736;
                v2610 = _t737;
                v2611 = _t738;
                v2612 = _t739;
                v2613 = _t740;
                v2614 = _t741;
                v2615 = _t742;
                v2616 = _t743;
            }
            if (v1228)
            {
                uint _t744 = v899;
                uint _t745 = v2585;
                uint _t746 = v2586;
                uint _t747 = v324;
                uint _t748 = v916;
                float _t749 = v911;
                uint _t750 = v921;
                uint _t751 = v1062;
                float _t752 = v1057;
                uint _t753 = v1067;
                uint _t754 = v2587;
                float _t755 = v2588;
                uint _t756 = v2589;
                float _t757 = v1047;
                float _t758 = v824;
                uint _t759 = v826;
                float _t760 = v1022;
                uint _t761 = v2596;
                uint _t762 = v2597;
                uint _t763 = v2598;
                uint _t764 = v2599;
                float _t765 = v2600;
                uint _t766 = v2601;
                float _t767 = v2602;
                uint _t768 = v2603;
                uint _t769 = v2604;
                float _t770 = v2606;
                uint _t771 = v2607;
                float _t772 = v2608;
                uint _t773 = v2609;
                float _t774 = v2610;
                float _t775 = v2611;
                uint _t776 = v2613;
                uint _t777 = v2614;
                float _t778 = v2615;
                uint _t779 = v2616;
                v3578 = _t744;
                v3579 = _t745;
                v3580 = _t746;
                v3581 = _t747;
                v3582 = _t748;
                v3583 = _t749;
                v3584 = _t750;
                v3585 = _t751;
                v3586 = _t752;
                v3587 = _t753;
                v3588 = _t754;
                v3589 = _t755;
                v3590 = _t756;
                v3591 = _t757;
                v3592 = _t758;
                v3593 = _t759;
                v3594 = _t760;
                v3595 = _t761;
                v3596 = _t762;
                v3597 = _t763;
                v3598 = _t764;
                v3599 = _t765;
                v3600 = _t766;
                v3601 = _t767;
                v3602 = _t768;
                v3603 = _t769;
                v3604 = _t770;
                v3605 = _t771;
                v3606 = _t772;
                v3607 = _t773;
                v3608 = _t774;
                v3609 = _t775;
                v3610 = _t776;
                v3611 = _t777;
                v3612 = _t778;
                v3613 = _t779;
            }
            else
            {
                uint v2621 = (v593 + 68u);
                float4 v2622 = float4(asfloat(h_ByteAddressBuffer(v583).Load(v2621)), 0.0f, 0.0f, 0.0f);
                float v2623 = v2622.x;
                float v2624 = WaveReadLaneFirst(v2623);
                v2625 = (8192u & v1009);
                float v2626 = asfloat(v2587);
                float v2627 = mad(v2624, v2588, v2626);
                uint v2628 = uint(v2627);
                uint v2629 = (v2628 >> 5u);
                uint v2630 = (v2628 & 31u);
                v2631 = (1u << v2630);
                uint v2632 = (v25 + 416u);
                uint v2633 = (v2632 >> 5u);
                uint v2634 = (v2633 << 2u);
                uint v2635 = v2634;
                float4 v2636 = float4(asfloat(sr252.Load(v2635)), 0.0f, 0.0f, 0.0f);
                float v2637 = v2636.x;
                float v2638 = WaveReadLaneFirst(v2637);
                uint v2639 = asuint(v2638);
                uint v2640 = min(v2639, NULL_SLOT);
                uint v2643 = min(v2629, 134217727u);
                float4 v2644 = h_Buffer_float4(v2640).Load(int(v2643));
                v2645 = v2644.x;
                uint v2646 = asuint(v2645);
                v2647 = (v2631 & v2646);
                v2648 = (0u == v2625);
                if (v2648)
                {
                    uint v2651 = (v1009 >> 10u);
                    uint v2652 = (1u & v2651);
                    bool v2653 = (1u == v2652);
                    if (v2653)
                    {
                        float v2658 = (255.0f * v822);
                        float v2661 = (255.0f * v820);
                        float v2662 = asfloat(v2601);
                        float v2665 = (255.0f * v2662);
                        uint v2666 = uint(v2658);
                        uint v2667 = uint(v2661);
                        uint v2668 = uint(v2665);
                        v2669 = (1.0f - v2595);
                        uint v2670 = (v2666 << 8u);
                        v2671 = ((v2668 >> 6u) & 1u);
                        uint v2672 = (v2670 & 1792u);
                        v2673 = (v2672 | v2667);
                        uint v2674 = (8u & v2666);
                        bool v2675 = (0u == v2674);
                        v2676 = (v2675 ? v824 : 0.0f);
                        bool v2677 = (2047u != v2673);
                        if (v2677)
                        {
                            uint v2680 = (v2673 << 5u);
                            uint v2681 = (v25 + 992u);
                            uint v2682 = (v2681 >> 5u);
                            uint v2683 = (v2682 << 2u);
                            uint v2684 = v2683;
                            float4 v2685 = float4(asfloat(sr252.Load(v2684)), 0.0f, 0.0f, 0.0f);
                            float v2686 = v2685.x;
                            float v2687 = WaveReadLaneFirst(v2686);
                            uint v2688 = asuint(v2687);
                            uint v2689 = (v2688 >> 31u);
                            bool v2690 = (v2689 != 0u);
                            uint v2691 = (v2690 ? HEAP_VIEW_SLOT : v2688);
                            uint v2692 = (v2688 << 4u);
                            uint v2693 = min(v2688, 2097151u);
                            uint v2694 = (v2693 << 2u);
                            uint v2695 = v2694;
                            float4 v2696 = float4(asfloat(sr253.Load(v2695)), 0.0f, 0.0f, 0.0f);
                            float v2697 = v2696.x;
                            float v2698 = WaveReadLaneFirst(v2697);
                            uint v2699 = asuint(v2698);
                            uint v2700 = (v2690 ? v2692 : v2699);
                            uint v2701 = (v2680 + v2700);
                            bool v2702 = (v2701 < v2700);
                            uint v2703 = (v2702 ? v2680 : v2701);
                            uint v2704 = min(v2691, NULL_SLOT);
                            uint v2707 = min(v2703, 2147483584u);
                            float4 v2708 = float4(asfloat(h_ByteAddressBuffer(v2704).Load3(v2707)), 0.0f);
                            float v2709 = v2708.x;
                            float v2710 = v2708.y;
                            float v2711 = v2708.z;
                            uint v2712 = (v2680 + 12u);
                            uint v2713 = (v2712 + v2700);
                            bool v2714 = (v2713 < v2700);
                            uint v2715 = (v2714 ? v2712 : v2713);
                            uint v2716 = min(v2715, 2147483584u);
                            float4 v2717 = float4(asfloat(h_ByteAddressBuffer(v2704).Load3(v2716)), 0.0f);
                            v2718 = v2717.x;
                            v2719 = v2717.y;
                            v2720 = v2717.z;
                            float v2725 = (v2710 * v2719);
                            float v2726 = mad(v2709, v2718, v2725);
                            float v2727 = mad(v2711, v2720, v2726);
                            float v2728 = (asfloat(0x80000000u) - v2727);
                            float v2729 = mad(v2719, v2728, v2710);
                            float v2730 = mad(v2718, v2728, v2709);
                            float v2731 = mad(v2720, v2728, v2711);
                            float v2732 = (v2729 * v2729);
                            float v2733 = mad(v2730, v2730, v2732);
                            float v2734 = mad(v2731, v2731, v2733);
                            float v2735 = rsqrt(v2734);
                            float v2736 = (v2730 * v2735);
                            bool v2737 = (v2730 == 0.0f);
                            bool v2738 = (v2735 == 0.0f);
                            bool v2739 = (v2737 || v2738);
                            v2740 = (v2739 ? 0.0f : v2736);
                            float v2745 = (v2720 * v2709);
                            float v2746 = (v2729 * v2735);
                            bool v2747 = (v2729 == 0.0f);
                            bool v2748 = (v2747 || v2738);
                            v2749 = (v2748 ? 0.0f : v2746);
                            float v2753 = (v2719 * v2711);
                            float v2754 = (v2731 * v2735);
                            bool v2755 = (v2731 == 0.0f);
                            bool v2756 = (v2755 || v2738);
                            v2757 = (v2756 ? 0.0f : v2754);
                            float v2758 = (asfloat(0x80000000u) - v2745);
                            float v2759 = mad(v2718, v2711, v2758);
                            float v2760 = (asfloat(0x80000000u) - v2753);
                            float v2761 = mad(v2720, v2710, v2760);
                            float v2765 = (v2718 * v2710);
                            float v2766 = (v2759 * v2759);
                            float v2767 = (asfloat(0x80000000u) - v2765);
                            float v2768 = mad(v2719, v2709, v2767);
                            float v2769 = mad(v2761, v2761, v2766);
                            float v2770 = mad(v2768, v2768, v2769);
                            float v2771 = rsqrt(v2770);
                            float v2772 = (v2761 * v2771);
                            bool v2773 = (v2761 == 0.0f);
                            bool v2774 = (v2771 == 0.0f);
                            bool v2775 = (v2773 || v2774);
                            v2776 = (v2775 ? 0.0f : v2772);
                            float v2777 = (v2759 * v2771);
                            bool v2778 = (v2759 == 0.0f);
                            bool v2779 = (v2778 || v2774);
                            v2780 = (v2779 ? 0.0f : v2777);
                            float v2781 = (v2768 * v2771);
                            bool v2782 = (v2768 == 0.0f);
                            bool v2783 = (v2782 || v2774);
                            v2784 = (v2783 ? 0.0f : v2781);
                            v2785 = asuint(v2784);
                            bool v2786 = (1.0f > v824);
                            if (v2786)
                            {
                                float v2795 = WaveReadLaneFirst(asfloat(h_t252_1));
                                uint v2796 = asuint(v2795);
                                uint v2797 = (v2796 >> 31u);
                                bool v2798 = (v2797 != 0u);
                                uint v2799 = (v2798 ? HEAP_VIEW_SLOT : v2796);
                                uint v2800 = (v2796 << 4u);
                                uint v2801 = (v2798 ? v2800 : 0u);
                                uint v2802 = min(v2799, NULL_SLOT);
                                uint v2805 = (v2801 + 48u);
                                uint v2806 = min(v2805, 2147483584u);
                                float4 v2807 = asfloat(h_ByteAddressBuffer(v2802).Load4(v2806));
                                float v2808 = v2807.z;
                                float v2809 = WaveReadLaneFirst(v2808);
                                float v2810 = v2807.w;
                                float v2811 = WaveReadLaneFirst(v2810);
                                float v2812 = (1.0f - v824);
                                float v2813 = asfloat(v2593);
                                float v2818 = (v2811 * v2813);
                                float v2819 = asfloat(v2594);
                                float v2823 = (v2811 * v2819);
                                uint v2824 = (v25 + 1472u);
                                uint v2825 = (v2824 >> 5u);
                                uint v2826 = (v2825 << 2u);
                                uint v2827 = v2826;
                                float4 v2828 = float4(asfloat(sr252.Load(v2827)), 0.0f, 0.0f, 0.0f);
                                float v2829 = v2828.x;
                                float v2830 = WaveReadLaneFirst(v2829);
                                uint v2831 = asuint(v2830);
                                uint v2832 = min(v2831, NULL_SLOT);
                                float4 v2837 = h_Texture2D_float4(v2832).SampleLevel(s0, float2(v2818, v2823), 0.0f);
                                float v2838 = v2837.x;
                                float v2839 = v2837.y;
                                float v2840 = mad(v2839, 2.0f, -1.0f);
                                float v2841 = mad(v2838, 2.0f, -1.0f);
                                float v2846 = (v2809 * v2840);
                                float v2850 = (v2809 * v2841);
                                float v2851 = (v2846 * v2780);
                                bool v2852 = (v2846 == 0.0f);
                                bool v2853 = (v2780 == 0.0f);
                                bool v2854 = (v2852 || v2853);
                                float v2855 = (v2854 ? 0.0f : v2851);
                                float v2856 = (v2846 * v2776);
                                bool v2857 = (v2776 == 0.0f);
                                bool v2858 = (v2852 || v2857);
                                float v2859 = (v2858 ? 0.0f : v2856);
                                float v2860 = (v2846 * v2784);
                                bool v2861 = (v2784 == 0.0f);
                                bool v2862 = (v2852 || v2861);
                                float v2863 = (v2862 ? 0.0f : v2860);
                                float v2864 = mad(v2850, v2749, v2855);
                                float v2865 = mad(v2850, v2740, v2859);
                                float v2866 = mad(v2850, v2757, v2863);
                                float v2867 = mad(v2864, v2812, v915);
                                float v2868 = mad(v2865, v2812, v911);
                                float v2869 = mad(v2866, v2812, v920);
                                float v2870 = (v2867 * v2867);
                                float v2871 = mad(v2868, v2868, v2870);
                                float v2872 = mad(v2869, v2869, v2871);
                                float v2873 = rsqrt(v2872);
                                float v2874 = (v2868 * v2873);
                                bool v2875 = (v2868 == 0.0f);
                                bool v2876 = (v2873 == 0.0f);
                                bool v2877 = (v2875 || v2876);
                                float v2878 = (v2877 ? 0.0f : v2874);
                                float v2879 = (v2867 * v2873);
                                bool v2880 = (v2867 == 0.0f);
                                bool v2881 = (v2880 || v2876);
                                float v2882 = (v2881 ? 0.0f : v2879);
                                uint v2883 = asuint(v2882);
                                float v2884 = (v2869 * v2873);
                                bool v2885 = (v2869 == 0.0f);
                                bool v2886 = (v2885 || v2876);
                                float v2887 = (v2886 ? 0.0f : v2884);
                                uint v2888 = asuint(v2887);
                                float _t780 = v2757;
                                float _t781 = v2740;
                                float _t782 = v2749;
                                uint _t783 = v2888;
                                uint _t784 = v2883;
                                float _t785 = v2878;
                                uint _t786 = v2785;
                                float _t787 = v2776;
                                float _t788 = v2718;
                                float _t789 = v2719;
                                float _t790 = v2720;
                                float _t791 = v2780;
                                v2890 = _t780;
                                v2891 = _t781;
                                v2892 = _t782;
                                v2893 = _t783;
                                v2894 = _t784;
                                v2895 = _t785;
                                v2896 = _t786;
                                v2897 = _t787;
                                v2898 = _t788;
                                v2899 = _t789;
                                v2900 = _t790;
                                v2901 = _t791;
                            }
                            else
                            {
                                float _t792 = v2757;
                                float _t793 = v2740;
                                float _t794 = v2749;
                                uint _t795 = v921;
                                uint _t796 = v916;
                                float _t797 = v911;
                                uint _t798 = v2785;
                                float _t799 = v2776;
                                float _t800 = v2718;
                                float _t801 = v2719;
                                float _t802 = v2720;
                                float _t803 = v2780;
                                v2890 = _t792;
                                v2891 = _t793;
                                v2892 = _t794;
                                v2893 = _t795;
                                v2894 = _t796;
                                v2895 = _t797;
                                v2896 = _t798;
                                v2897 = _t799;
                                v2898 = _t800;
                                v2899 = _t801;
                                v2900 = _t802;
                                v2901 = _t803;
                            }
                        }
                        else
                        {
                            float _t804 = 0.0f;
                            float _t805 = 1.0f;
                            float _t806 = 0.0f;
                            uint _t807 = v921;
                            uint _t808 = v916;
                            float _t809 = v911;
                            uint _t810 = 0u;
                            float _t811 = 0.0f;
                            float _t812 = 0.0f;
                            float _t813 = 0.0f;
                            float _t814 = 1.0f;
                            float _t815 = 1.0f;
                            v2890 = _t804;
                            v2891 = _t805;
                            v2892 = _t806;
                            v2893 = _t807;
                            v2894 = _t808;
                            v2895 = _t809;
                            v2896 = _t810;
                            v2897 = _t811;
                            v2898 = _t812;
                            v2899 = _t813;
                            v2900 = _t814;
                            v2901 = _t815;
                        }
                        float v2902 = asfloat(v2894);
                        float v2903 = (v1061 - v2902);
                        float v2904 = (v1057 - v2895);
                        float v2905 = asfloat(v2893);
                        float v2906 = (v1066 - v2905);
                        float v2913 = WaveReadLaneFirst(asfloat(h_t252_1));
                        uint v2914 = asuint(v2913);
                        uint v2915 = (v2914 >> 31u);
                        bool v2916 = (v2915 != 0u);
                        uint v2917 = (v2916 ? HEAP_VIEW_SLOT : v2914);
                        uint v2918 = (v2914 << 4u);
                        v2919 = (v2916 ? v2918 : 0u);
                        v2920 = min(v2917, NULL_SLOT);
                        uint v2923 = (v2919 + 48u);
                        uint v2924 = min(v2923, 2147483584u);
                        float4 v2925 = asfloat(h_ByteAddressBuffer(v2920).Load4(v2924));
                        float v2926 = v2925.x;
                        float v2927 = WaveReadLaneFirst(v2926);
                        float v2928 = v2925.y;
                        float v2929 = WaveReadLaneFirst(v2928);
                        float v2930 = mad(v2903, v323, v2902);
                        float v2931 = mad(v2904, v323, v2895);
                        v2932 = mad(v2906, v323, v2905);
                        bool v2933 = (0.0196078438f < v2676);
                        v2934 = (1u | v1009);
                        float v2935 = (v2930 * v2930);
                        float v2936 = mad(v2931, v2931, v2935);
                        float v2937 = mad(v2932, v2932, v2936);
                        float v2938 = (v2929 - v2927);
                        float v2939 = rsqrt(v2937);
                        float v2940 = mad(v2938, v323, v2927);
                        v2941 = asuint(v2940);
                        float v2942 = (v2939 * v2931);
                        bool v2943 = (v2939 == 0.0f);
                        bool v2944 = (v2931 == 0.0f);
                        bool v2945 = (v2943 || v2944);
                        v2946 = (v2945 ? 0.0f : v2942);
                        float v2947 = (v2939 * v2930);
                        bool v2948 = (v2930 == 0.0f);
                        bool v2949 = (v2943 || v2948);
                        float v2950 = (v2949 ? 0.0f : v2947);
                        v2951 = asuint(v2950);
                        float v2952 = (v2939 * v2932);
                        bool v2953 = (v2932 == 0.0f);
                        bool v2954 = (v2943 || v2953);
                        float v2955 = (v2954 ? 0.0f : v2952);
                        v2956 = asuint(v2955);
                        bool v2957 = (2047u == v2673);
                        bool v2958 = (v2933 ? v2957 : true);
                        if (v2958)
                        {
                            uint _t816 = 1065353216u;
                            float _t817 = 0.0f;
                            uint _t818 = 0u;
                            float _t819 = v2932;
                            uint _t820 = 0u;
                            uint _t821 = v2896;
                            uint _t822 = v2934;
                            float _t823 = v1022;
                            uint _t824 = v921;
                            uint _t825 = v916;
                            float _t826 = v911;
                            uint _t827 = v2893;
                            uint _t828 = v2894;
                            float _t829 = v2895;
                            v3145 = _t816;
                            v3146 = _t817;
                            v3147 = _t818;
                            v3148 = _t819;
                            v3149 = _t820;
                            v3150 = _t821;
                            v3151 = _t822;
                            v3152 = _t823;
                            v3153 = _t824;
                            v3154 = _t825;
                            v3155 = _t826;
                            v3156 = _t827;
                            v3157 = _t828;
                            v3158 = _t829;
                        }
                        else
                        {
                            float v2960 = asfloat(v2594);
                            float v2961 = mad(v2960, 2.0f, -1.0f);
                            float v2962 = asfloat(v2593);
                            float v2963 = mad(v2962, 2.0f, -1.0f);
                            uint v2964 = (v2919 + 64u);
                            uint v2965 = min(v2964, 2147483584u);
                            float4 v2966 = asfloat(h_ByteAddressBuffer(v2920).Load4(v2965));
                            float v2967 = v2966.x;
                            float v2968 = WaveReadLaneFirst(v2967);
                            float v2969 = v2966.y;
                            float v2970 = WaveReadLaneFirst(v2969);
                            uint v2971 = asuint(v2970);
                            uint v2972 = (v2919 + 80u);
                            uint v2973 = min(v2972, 2147483584u);
                            float4 v2974 = asfloat(h_ByteAddressBuffer(v2920).Load4(v2973));
                            float v2975 = v2974.x;
                            float v2976 = WaveReadLaneFirst(v2975);
                            float v2977 = v2974.y;
                            float v2978 = WaveReadLaneFirst(v2977);
                            float v2979 = v2974.z;
                            float v2980 = WaveReadLaneFirst(v2979);
                            float v2981 = (v2961 * v2961);
                            float v2982 = (v2892 * v2963);
                            bool v2983 = (v2892 == 0.0f);
                            bool v2984 = (v2963 == 0.0f);
                            bool v2985 = (v2983 || v2984);
                            float v2986 = (v2985 ? 0.0f : v2982);
                            float v2987 = (v2891 * v2963);
                            bool v2988 = (v2891 == 0.0f);
                            bool v2989 = (v2988 || v2984);
                            float v2990 = (v2989 ? 0.0f : v2987);
                            float v2991 = (v2890 * v2963);
                            bool v2992 = (v2890 == 0.0f);
                            bool v2993 = (v2992 || v2984);
                            float v2994 = (v2993 ? 0.0f : v2991);
                            float v2995 = mad(v2963, v2963, v2981);
                            float v2996 = mad(v2901, v2961, v2986);
                            float v2997 = mad(v2897, v2961, v2990);
                            float v2998 = asfloat(v2896);
                            float v2999 = mad(v2998, v2961, v2994);
                            float v3000 = sqrt(v2995);
                            float v3001 = (v2996 * v2996);
                            uint v3002 = (2053u | v1009);
                            float v3003 = mad(v2997, v2997, v3001);
                            float v3008 = (v2976 * v3000);
                            float v3009 = saturate(v3008);
                            float v3010 = mad(v2999, v2999, v3003);
                            float v3011 = log2(v3009);
                            float v3012 = rsqrt(v3010);
                            float v3013 = (v2980 * v3011);
                            bool v3014 = (v2980 == 0.0f);
                            bool v3015 = (v3011 == 0.0f);
                            bool v3016 = (v3014 || v3015);
                            float v3017 = (v3016 ? 0.0f : v3013);
                            float v3018 = (asfloat(0x80000000u) - v2996);
                            float v3019 = (asfloat(0x80000000u) - v2899);
                            float v3020 = mad(v3018, v3012, v3019);
                            float v3021 = exp2(v3017);
                            float v3022 = (asfloat(0x80000000u) - v2997);
                            float v3023 = (asfloat(0x80000000u) - v2898);
                            float v3024 = mad(v3022, v3012, v3023);
                            float v3025 = (asfloat(0x80000000u) - v2999);
                            float v3026 = (asfloat(0x80000000u) - v2900);
                            float v3027 = mad(v3025, v3012, v3026);
                            float v3028 = (v2996 * v3012);
                            bool v3029 = (v2996 == 0.0f);
                            bool v3030 = (v3012 == 0.0f);
                            bool v3031 = (v3029 || v3030);
                            float v3032 = (v3031 ? 0.0f : v3028);
                            float v3033 = (v2978 * v3020);
                            bool v3034 = (v2978 == 0.0f);
                            bool v3035 = (v3020 == 0.0f);
                            bool v3036 = (v3034 || v3035);
                            float v3037 = (v3036 ? 0.0f : v3033);
                            float v3038 = mad(v2978, v3020, v2899);
                            float v3039 = (v2978 * v3024);
                            bool v3040 = (v3024 == 0.0f);
                            bool v3041 = (v3034 || v3040);
                            float v3042 = (v3041 ? 0.0f : v3039);
                            float v3043 = mad(v2978, v3024, v2898);
                            float v3044 = (v2978 * v3027);
                            bool v3045 = (v3027 == 0.0f);
                            bool v3046 = (v3034 || v3045);
                            float v3047 = (v3046 ? 0.0f : v3044);
                            float v3048 = mad(v2978, v3027, v2900);
                            float v3049 = (asfloat(0x80000000u) - v3021);
                            float v3050 = mad(v3049, v3037, v3038);
                            float v3051 = (v2997 * v3012);
                            bool v3052 = (v2997 == 0.0f);
                            bool v3053 = (v3052 || v3030);
                            float v3054 = (v3053 ? 0.0f : v3051);
                            float v3055 = (v2999 * v3012);
                            bool v3056 = (v2999 == 0.0f);
                            bool v3057 = (v3056 || v3030);
                            float v3058 = (v3057 ? 0.0f : v3055);
                            float v3059 = mad(v3049, v3042, v3043);
                            float v3060 = mad(v3049, v3047, v3048);
                            float v3061 = (v3050 * v3050);
                            float v3062 = mad(v3059, v3059, v3061);
                            float v3063 = mad(v3060, v3060, v3062);
                            float v3064 = rsqrt(v3063);
                            float v3065 = (v3050 * v3064);
                            bool v3066 = (v3050 == 0.0f);
                            bool v3067 = (v3064 == 0.0f);
                            bool v3068 = (v3066 || v3067);
                            float v3069 = (v3068 ? 0.0f : v3065);
                            float v3070 = (asfloat(0x80000000u) - v915);
                            float v3071 = mad(v3050, v3064, v3070);
                            float v3072 = (v3059 * v3064);
                            bool v3073 = (v3059 == 0.0f);
                            bool v3074 = (v3073 || v3067);
                            float v3075 = (v3074 ? 0.0f : v3072);
                            float v3076 = (v3060 * v3064);
                            bool v3077 = (v3060 == 0.0f);
                            bool v3078 = (v3077 || v3067);
                            float v3079 = (v3078 ? 0.0f : v3076);
                            uint v3080 = asuint(v3079);
                            float v3081 = (asfloat(0x80000000u) - v911);
                            float v3082 = mad(v3059, v3064, v3081);
                            float v3083 = (v3032 * v3069);
                            bool v3084 = (v3032 == 0.0f);
                            bool v3085 = (v3069 == 0.0f);
                            bool v3086 = (v3084 || v3085);
                            float v3087 = (v3086 ? 0.0f : v3083);
                            float v3088 = mad(v3071, v2676, v915);
                            float v3089 = (asfloat(0x80000000u) - v920);
                            float v3090 = mad(v3060, v3064, v3089);
                            float v3091 = mad(v3082, v2676, v911);
                            float v3092 = (asfloat(0x80000000u) - v3054);
                            float v3093 = (asfloat(0x80000000u) - v3087);
                            float v3094 = mad(v3092, v3075, v3093);
                            float v3095 = mad(v3090, v2676, v920);
                            float v3096 = (v3088 * v3088);
                            float v3097 = (asfloat(0x80000000u) - v3058);
                            float v3098 = mad(v3097, v3079, v3094);
                            float v3099 = mad(v3091, v3091, v3096);
                            float v3100 = (asfloat(0x80000000u) - v3069);
                            float v3101 = (asfloat(0x80000000u) - v3032);
                            float v3102 = mad(v3100, v3098, v3101);
                            float v3103 = (asfloat(0x80000000u) - v3075);
                            float v3104 = mad(v3103, v3098, v3092);
                            float v3105 = (asfloat(0x80000000u) - v3079);
                            float v3106 = mad(v3105, v3098, v3097);
                            float v3107 = mad(v3095, v3095, v3099);
                            float v3108 = (v3102 * v3102);
                            float v3109 = rsqrt(v3107);
                            float v3110 = mad(v3104, v3104, v3108);
                            float v3111 = mad(v3106, v3106, v3110);
                            float v3112 = (v3109 * v3091);
                            bool v3113 = (v3109 == 0.0f);
                            bool v3114 = (v3091 == 0.0f);
                            bool v3115 = (v3113 || v3114);
                            float v3116 = (v3115 ? 0.0f : v3112);
                            float v3117 = (v3109 * v3088);
                            bool v3118 = (v3088 == 0.0f);
                            bool v3119 = (v3113 || v3118);
                            float v3120 = (v3119 ? 0.0f : v3117);
                            uint v3121 = asuint(v3120);
                            float v3122 = rsqrt(v3111);
                            float v3123 = (v3109 * v3095);
                            bool v3124 = (v3095 == 0.0f);
                            bool v3125 = (v3113 || v3124);
                            float v3126 = (v3125 ? 0.0f : v3123);
                            uint v3127 = asuint(v3126);
                            float v3128 = (v3104 * v3122);
                            bool v3129 = (v3104 == 0.0f);
                            bool v3130 = (v3122 == 0.0f);
                            bool v3131 = (v3129 || v3130);
                            float v3132 = (v3131 ? 0.0f : v3128);
                            uint v3133 = asuint(v3132);
                            float v3134 = (v3102 * v3122);
                            bool v3135 = (v3102 == 0.0f);
                            bool v3136 = (v3135 || v3130);
                            float v3137 = (v3136 ? 0.0f : v3134);
                            float v3138 = (v3106 * v3122);
                            bool v3139 = (v3106 == 0.0f);
                            bool v3140 = (v3139 || v3130);
                            float v3141 = (v3140 ? 0.0f : v3138);
                            uint v3142 = asuint(v3141);
                            uint _t830 = v3142;
                            float _t831 = v3137;
                            uint _t832 = v3133;
                            float _t833 = v3102;
                            uint _t834 = v2971;
                            uint _t835 = v3080;
                            uint _t836 = v3002;
                            float _t837 = v2968;
                            uint _t838 = v3127;
                            uint _t839 = v3121;
                            float _t840 = v3116;
                            uint _t841 = v3127;
                            uint _t842 = v3121;
                            float _t843 = v3116;
                            v3145 = _t830;
                            v3146 = _t831;
                            v3147 = _t832;
                            v3148 = _t833;
                            v3149 = _t834;
                            v3150 = _t835;
                            v3151 = _t836;
                            v3152 = _t837;
                            v3153 = _t838;
                            v3154 = _t839;
                            v3155 = _t840;
                            v3156 = _t841;
                            v3157 = _t842;
                            v3158 = _t843;
                        }
                        uint _t844 = v899;
                        uint _t845 = v899;
                        uint _t846 = v3145;
                        float _t847 = v3146;
                        uint _t848 = v3147;
                        float _t849 = v2669;
                        float _t850 = v3148;
                        uint _t851 = v1023;
                        uint _t852 = v3149;
                        uint _t853 = v2893;
                        uint _t854 = v2894;
                        float _t855 = v2895;
                        uint _t856 = v3150;
                        float _t857 = 1.0f;
                        uint _t858 = v3151;
                        uint _t859 = v2671;
                        float _t860 = v2676;
                        float _t861 = v323;
                        uint _t862 = v2941;
                        uint _t863 = v2956;
                        uint _t864 = v2951;
                        float _t865 = v2946;
                        float _t866 = v3152;
                        uint _t867 = v3153;
                        uint _t868 = v3154;
                        float _t869 = v3155;
                        uint _t870 = v3156;
                        uint _t871 = v3157;
                        float _t872 = v3158;
                        v3160 = _t844;
                        v3161 = _t845;
                        v3162 = _t846;
                        v3163 = _t847;
                        v3164 = _t848;
                        v3165 = _t849;
                        v3166 = _t850;
                        v3167 = _t851;
                        v3168 = _t852;
                        v3169 = _t853;
                        v3170 = _t854;
                        v3171 = _t855;
                        v3172 = _t856;
                        v3173 = _t857;
                        v3174 = _t858;
                        v3175 = _t859;
                        v3176 = _t860;
                        v3177 = _t861;
                        v3178 = _t862;
                        v3179 = _t863;
                        v3180 = _t864;
                        v3181 = _t865;
                        v3182 = _t866;
                        v3183 = _t867;
                        v3184 = _t868;
                        v3185 = _t869;
                        v3186 = _t870;
                        v3187 = _t871;
                        v3188 = _t872;
                    }
                    else
                    {
                        uint _t873 = v2585;
                        uint _t874 = v2586;
                        uint _t875 = 1065353216u;
                        float _t876 = 0.0f;
                        uint _t877 = 0u;
                        float _t878 = v1047;
                        float _t879 = v824;
                        uint _t880 = 0u;
                        uint _t881 = 0u;
                        uint _t882 = v921;
                        uint _t883 = v916;
                        float _t884 = v911;
                        uint _t885 = v2601;
                        float _t886 = 0.0f;
                        uint _t887 = v1009;
                        uint _t888 = 0u;
                        float _t889 = 0.0f;
                        float _t890 = 0.0f;
                        uint _t891 = v324;
                        uint _t892 = v1067;
                        uint _t893 = v1062;
                        float _t894 = v1057;
                        float _t895 = v1022;
                        uint _t896 = v921;
                        uint _t897 = v916;
                        float _t898 = v911;
                        uint _t899 = v921;
                        uint _t900 = v916;
                        float _t901 = v911;
                        v3160 = _t873;
                        v3161 = _t874;
                        v3162 = _t875;
                        v3163 = _t876;
                        v3164 = _t877;
                        v3165 = _t878;
                        v3166 = _t879;
                        v3167 = _t880;
                        v3168 = _t881;
                        v3169 = _t882;
                        v3170 = _t883;
                        v3171 = _t884;
                        v3172 = _t885;
                        v3173 = _t886;
                        v3174 = _t887;
                        v3175 = _t888;
                        v3176 = _t889;
                        v3177 = _t890;
                        v3178 = _t891;
                        v3179 = _t892;
                        v3180 = _t893;
                        v3181 = _t894;
                        v3182 = _t895;
                        v3183 = _t896;
                        v3184 = _t897;
                        v3185 = _t898;
                        v3186 = _t899;
                        v3187 = _t900;
                        v3188 = _t901;
                    }
                    uint _t902 = v3160;
                    uint _t903 = v3161;
                    uint _t904 = v3162;
                    float _t905 = v3163;
                    uint _t906 = v3164;
                    float _t907 = v3165;
                    float _t908 = v3166;
                    uint _t909 = v3167;
                    uint _t910 = v3168;
                    uint _t911 = v3169;
                    uint _t912 = v3170;
                    float _t913 = v3171;
                    uint _t914 = v3172;
                    float _t915 = v3173;
                    uint _t916 = v3174;
                    uint _t917 = v3175;
                    float _t918 = v3176;
                    float _t919 = v3177;
                    uint _t920 = 0u;
                    uint _t921 = v3178;
                    uint _t922 = v3179;
                    uint _t923 = v3180;
                    float _t924 = v3181;
                    float _t925 = v3182;
                    uint _t926 = v3183;
                    uint _t927 = v3184;
                    float _t928 = v3185;
                    uint _t929 = v3186;
                    uint _t930 = v3187;
                    float _t931 = v3188;
                    v3190 = _t902;
                    v3191 = _t903;
                    v3192 = _t904;
                    v3193 = _t905;
                    v3194 = _t906;
                    v3195 = _t907;
                    v3196 = _t908;
                    v3197 = _t909;
                    v3198 = _t910;
                    v3199 = _t911;
                    v3200 = _t912;
                    v3201 = _t913;
                    v3202 = _t914;
                    v3203 = _t915;
                    v3204 = _t916;
                    v3205 = _t917;
                    v3206 = _t918;
                    v3207 = _t919;
                    v3208 = _t920;
                    v3209 = _t921;
                    v3210 = _t922;
                    v3211 = _t923;
                    v3212 = _t924;
                    v3213 = _t925;
                    v3214 = _t926;
                    v3215 = _t927;
                    v3216 = _t928;
                    v3217 = _t929;
                    v3218 = _t930;
                    v3219 = _t931;
                }
                else
                {
                    uint _t932 = v2585;
                    uint _t933 = v2586;
                    uint _t934 = v2631;
                    float _t935 = v2645;
                    uint _t936 = v2589;
                    float _t937 = v1047;
                    float _t938 = v824;
                    uint _t939 = v2625;
                    uint _t940 = v2597;
                    uint _t941 = v2598;
                    uint _t942 = v2599;
                    float _t943 = v2600;
                    uint _t944 = v2601;
                    float _t945 = v2602;
                    uint _t946 = v2603;
                    uint _t947 = v2604;
                    float _t948 = v2605;
                    float _t949 = v2606;
                    uint _t950 = v2607;
                    uint _t951 = v2612;
                    uint _t952 = 0u;
                    uint _t953 = 0u;
                    float _t954 = 0.0f;
                    float _t955 = 0.0f;
                    uint _t956 = v2613;
                    uint _t957 = v2614;
                    float _t958 = v2615;
                    uint _t959 = 0u;
                    uint _t960 = 0u;
                    float _t961 = 0.0f;
                    v3190 = _t932;
                    v3191 = _t933;
                    v3192 = _t934;
                    v3193 = _t935;
                    v3194 = _t936;
                    v3195 = _t937;
                    v3196 = _t938;
                    v3197 = _t939;
                    v3198 = _t940;
                    v3199 = _t941;
                    v3200 = _t942;
                    v3201 = _t943;
                    v3202 = _t944;
                    v3203 = _t945;
                    v3204 = _t946;
                    v3205 = _t947;
                    v3206 = _t948;
                    v3207 = _t949;
                    v3208 = _t950;
                    v3209 = _t951;
                    v3210 = _t952;
                    v3211 = _t953;
                    v3212 = _t954;
                    v3213 = _t955;
                    v3214 = _t956;
                    v3215 = _t957;
                    v3216 = _t958;
                    v3217 = _t959;
                    v3218 = _t960;
                    v3219 = _t961;
                }
                if (v2648)
                {
                    uint _t962 = v3192;
                    float _t963 = v3193;
                    uint _t964 = v3194;
                    float _t965 = v3195;
                    uint _t966 = v3197;
                    uint _t967 = v3198;
                    uint _t968 = v3199;
                    uint _t969 = v3200;
                    float _t970 = v3201;
                    float _t971 = v3203;
                    uint _t972 = v3204;
                    uint _t973 = v3205;
                    float _t974 = v3206;
                    float _t975 = v3207;
                    uint _t976 = v3208;
                    uint _t977 = v3209;
                    uint _t978 = v3210;
                    uint _t979 = v3211;
                    float _t980 = v3212;
                    float _t981 = v3213;
                    uint _t982 = v3214;
                    uint _t983 = v3215;
                    float _t984 = v3216;
                    uint _t985 = v3217;
                    uint _t986 = v3218;
                    float _t987 = v3219;
                    v3406 = _t962;
                    v3407 = _t963;
                    v3408 = _t964;
                    v3409 = _t965;
                    v3410 = _t966;
                    v3411 = _t967;
                    v3412 = _t968;
                    v3413 = _t969;
                    v3414 = _t970;
                    v3415 = _t971;
                    v3416 = _t972;
                    v3417 = _t973;
                    v3418 = _t974;
                    v3419 = _t975;
                    v3420 = _t976;
                    v3421 = _t977;
                    v3422 = _t978;
                    v3423 = _t979;
                    v3424 = _t980;
                    v3425 = _t981;
                    v3426 = _t982;
                    v3427 = _t983;
                    v3428 = _t984;
                    v3429 = _t985;
                    v3430 = _t986;
                    v3431 = _t987;
                }
                else
                {
                    float v3223 = (255.0f * v820);
                    v3224 = (0u != v2647);
                    v3225 = (16u | v1009);
                    uint v3226 = uint(v3223);
                    uint v3227 = (v3226 & 128u);
                    uint v3228 = (v3227 | v2647);
                    bool v3229 = (0u != v3228);
                    float v3230 = asfloat(v3202);
                    float v3233 = (255.0f * v3230);
                    uint v3234 = uint(v3233);
                    uint v3235 = ((v3234 >> 6u) & 1u);
                    v3236 = (v3229 ? v3235 : 0u);
                    uint v3237 = (3u & v788);
                    bool v3238 = (1u == v3237);
                    bool v3239 = (65535u == v3194);
                    bool v3240 = (v3238 ? v3239 : true);
                    if (v3240)
                    {
                        v3340 = 0.0f;
                    }
                    else
                    {
                        uint v3242 = (v3194 * 48u);
                        uint v3243 = (v3242 + 28u);
                        uint v3244 = (v25 + 1344u);
                        uint v3245 = (v3244 >> 5u);
                        uint v3246 = (v3245 << 2u);
                        uint v3247 = v3246;
                        float4 v3248 = float4(asfloat(sr252.Load(v3247)), 0.0f, 0.0f, 0.0f);
                        float v3249 = v3248.x;
                        float v3250 = WaveReadLaneFirst(v3249);
                        uint v3251 = asuint(v3250);
                        uint v3252 = (v3251 >> 31u);
                        bool v3253 = (v3252 != 0u);
                        uint v3254 = (v3253 ? HEAP_VIEW_SLOT : v3251);
                        uint v3255 = (v3251 << 4u);
                        uint v3256 = min(v3251, 2097151u);
                        uint v3257 = (v3256 << 2u);
                        uint v3258 = v3257;
                        float4 v3259 = float4(asfloat(sr253.Load(v3258)), 0.0f, 0.0f, 0.0f);
                        float v3260 = v3259.x;
                        float v3261 = WaveReadLaneFirst(v3260);
                        uint v3262 = asuint(v3261);
                        uint v3263 = (v3253 ? v3255 : v3262);
                        uint v3264 = (v3243 + v3263);
                        bool v3265 = (v3264 < v3263);
                        uint v3266 = (v3265 ? v3243 : v3264);
                        uint v3267 = min(v3254, NULL_SLOT);
                        uint v3270 = min(v3266, 2147483584u);
                        float4 v3271 = float4(asfloat(h_ByteAddressBuffer(v3267).Load(v3270)), 0.0f, 0.0f, 0.0f);
                        float v3272 = v3271.x;
                        uint v3273 = asuint(v3272);
                        uint v3274 = (v3273 >> 16u);
                        uint v3275 = (v3274 * 416u);
                        uint v3276 = (v3275 + 356u);
                        uint v3277 = (v25 + 64u);
                        uint v3278 = (v3277 >> 5u);
                        uint v3279 = (v3278 << 2u);
                        uint v3280 = v3279;
                        float4 v3281 = float4(asfloat(sr252.Load(v3280)), 0.0f, 0.0f, 0.0f);
                        float v3282 = v3281.x;
                        float v3283 = WaveReadLaneFirst(v3282);
                        uint v3284 = asuint(v3283);
                        uint v3285 = (v3284 >> 31u);
                        bool v3286 = (v3285 != 0u);
                        uint v3287 = (v3286 ? HEAP_VIEW_SLOT : v3284);
                        uint v3288 = (v3284 << 4u);
                        uint v3289 = min(v3284, 2097151u);
                        uint v3290 = (v3289 << 2u);
                        uint v3291 = v3290;
                        float4 v3292 = float4(asfloat(sr253.Load(v3291)), 0.0f, 0.0f, 0.0f);
                        float v3293 = v3292.x;
                        float v3294 = WaveReadLaneFirst(v3293);
                        uint v3295 = asuint(v3294);
                        uint v3296 = (v3286 ? v3288 : v3295);
                        uint v3297 = (v3276 + v3296);
                        bool v3298 = (v3297 < v3296);
                        uint v3299 = (v3298 ? v3276 : v3297);
                        uint v3300 = min(v3287, NULL_SLOT);
                        uint v3303 = min(v3299, 2147483584u);
                        float4 v3304 = float4(asfloat(h_ByteAddressBuffer(v3300).Load(v3303)), 0.0f, 0.0f, 0.0f);
                        float v3305 = v3304.x;
                        uint v3306 = asuint(v3305);
                        uint v3307 = (v3306 * 60u);
                        uint v3308 = (v3307 + 52u);
                        uint v3309 = (v25 + 480u);
                        uint v3310 = (v3309 >> 5u);
                        uint v3311 = (v3310 << 2u);
                        uint v3312 = v3311;
                        float4 v3313 = float4(asfloat(sr252.Load(v3312)), 0.0f, 0.0f, 0.0f);
                        float v3314 = v3313.x;
                        float v3315 = WaveReadLaneFirst(v3314);
                        uint v3316 = asuint(v3315);
                        uint v3317 = (v3316 >> 31u);
                        bool v3318 = (v3317 != 0u);
                        uint v3319 = (v3318 ? HEAP_VIEW_SLOT : v3316);
                        uint v3320 = (v3316 << 4u);
                        uint v3321 = min(v3316, 2097151u);
                        uint v3322 = (v3321 << 2u);
                        uint v3323 = v3322;
                        float4 v3324 = float4(asfloat(sr253.Load(v3323)), 0.0f, 0.0f, 0.0f);
                        float v3325 = v3324.x;
                        float v3326 = WaveReadLaneFirst(v3325);
                        uint v3327 = asuint(v3326);
                        uint v3328 = (v3318 ? v3320 : v3327);
                        uint v3329 = (v3308 + v3328);
                        bool v3330 = (v3329 < v3328);
                        uint v3331 = (v3330 ? v3308 : v3329);
                        uint v3332 = min(v3319, NULL_SLOT);
                        uint v3335 = min(v3331, 2147483584u);
                        float4 v3336 = float4(asfloat(h_ByteAddressBuffer(v3332).Load(v3335)), 0.0f, 0.0f, 0.0f);
                        float v3337 = v3336.x;
                        v3340 = v3337;
                    }
                    float v3341 = (v822 - v1022);
                    v3342 = (1.0f - v2595);
                    float v3343 = mad(v3340, v3341, v1022);
                    v3344 = asuint(v3343);
                    if (v3224)
                    {
                        float v3347 = (v1061 - v915);
                        float v3348 = (v1057 - v911);
                        float v3349 = (v1066 - v920);
                        float v3356 = WaveReadLaneFirst(asfloat(h_t252_1));
                        uint v3357 = asuint(v3356);
                        uint v3358 = (v3357 >> 31u);
                        bool v3359 = (v3358 != 0u);
                        uint v3360 = (v3359 ? HEAP_VIEW_SLOT : v3357);
                        uint v3361 = (v3357 << 4u);
                        uint v3362 = (v3359 ? v3361 : 0u);
                        uint v3363 = min(v3360, NULL_SLOT);
                        uint v3366 = (v3362 + 48u);
                        uint v3367 = min(v3366, 2147483584u);
                        float4 v3368 = asfloat(h_ByteAddressBuffer(v3363).Load4(v3367));
                        float v3369 = v3368.y;
                        float v3370 = WaveReadLaneFirst(v3369);
                        float v3371 = mad(v323, v3347, v915);
                        float v3372 = mad(v323, v3348, v911);
                        float v3373 = mad(v323, v3349, v920);
                        float v3374 = (v3371 * v3371);
                        float v3375 = mad(v3372, v3372, v3374);
                        float v3376 = mad(v3373, v3373, v3375);
                        float v3380 = (v3370 * v323);
                        uint v3381 = asuint(v3380);
                        float v3382 = rsqrt(v3376);
                        float v3383 = (v3382 * v3372);
                        bool v3384 = (v3382 == 0.0f);
                        bool v3385 = (v3372 == 0.0f);
                        bool v3386 = (v3384 || v3385);
                        float v3387 = (v3386 ? 0.0f : v3383);
                        float v3388 = (v3382 * v3371);
                        bool v3389 = (v3371 == 0.0f);
                        bool v3390 = (v3384 || v3389);
                        float v3391 = (v3390 ? 0.0f : v3388);
                        uint v3392 = asuint(v3391);
                        float v3393 = (v3382 * v3373);
                        bool v3394 = (v3373 == 0.0f);
                        bool v3395 = (v3384 || v3394);
                        float v3396 = (v3395 ? 0.0f : v3393);
                        uint v3397 = asuint(v3396);
                        uint _t988 = v3381;
                        uint _t989 = v3392;
                        float _t990 = v3387;
                        uint _t991 = v3397;
                        float _t992 = v323;
                        v3399 = _t988;
                        v3400 = _t989;
                        v3401 = _t990;
                        v3402 = _t991;
                        v3403 = _t992;
                    }
                    else
                    {
                        uint _t993 = v324;
                        uint _t994 = v1062;
                        float _t995 = v1057;
                        uint _t996 = v1067;
                        float _t997 = 0.0f;
                        v3399 = _t993;
                        v3400 = _t994;
                        v3401 = _t995;
                        v3402 = _t996;
                        v3403 = _t997;
                    }
                    uint _t998 = 1065353216u;
                    float _t999 = 0.0f;
                    uint _t1000 = 0u;
                    float _t1001 = v3342;
                    uint _t1002 = 0u;
                    uint _t1003 = 0u;
                    uint _t1004 = v921;
                    uint _t1005 = v916;
                    float _t1006 = v911;
                    float _t1007 = 0.0f;
                    uint _t1008 = v3225;
                    uint _t1009 = v3236;
                    float _t1010 = 0.0f;
                    float _t1011 = v3403;
                    uint _t1012 = v3344;
                    uint _t1013 = v3399;
                    uint _t1014 = v3402;
                    uint _t1015 = v3400;
                    float _t1016 = v3401;
                    float _t1017 = v1022;
                    uint _t1018 = v921;
                    uint _t1019 = v916;
                    float _t1020 = v911;
                    uint _t1021 = v921;
                    uint _t1022 = v916;
                    float _t1023 = v911;
                    v3406 = _t998;
                    v3407 = _t999;
                    v3408 = _t1000;
                    v3409 = _t1001;
                    v3410 = _t1002;
                    v3411 = _t1003;
                    v3412 = _t1004;
                    v3413 = _t1005;
                    v3414 = _t1006;
                    v3415 = _t1007;
                    v3416 = _t1008;
                    v3417 = _t1009;
                    v3418 = _t1010;
                    v3419 = _t1011;
                    v3420 = _t1012;
                    v3421 = _t1013;
                    v3422 = _t1014;
                    v3423 = _t1015;
                    v3424 = _t1016;
                    v3425 = _t1017;
                    v3426 = _t1018;
                    v3427 = _t1019;
                    v3428 = _t1020;
                    v3429 = _t1021;
                    v3430 = _t1022;
                    v3431 = _t1023;
                }
                v3432 = (1024u & v3416);
                uint v3433 = (v3432 | v2647);
                bool v3434 = (0u != v3433);
                if (v3434)
                {
                    float v3437 = (1.0f - v2595);
                    bool v3438 = (0u != v3432);
                    v3439 = (v3438 ? v3437 : v3409);
                    bool v3440 = (0u != v3417);
                    if (v3440)
                    {
                        float v3443 = asfloat(v3423);
                        float v3444 = asfloat(v3427);
                        float v3445 = (v3443 - v3444);
                        float v3446 = asfloat(v3430);
                        float v3447 = (v3443 - v3446);
                        float v3448 = (v3424 - v3428);
                        float v3449 = (v3424 - v3431);
                        float v3450 = mad(v3419, v3445, v3444);
                        float v3451 = mad(v3419, v3447, v3446);
                        float v3452 = asfloat(v3422);
                        float v3453 = asfloat(v3426);
                        float v3454 = (v3452 - v3453);
                        float v3455 = asfloat(v3429);
                        float v3456 = (v3452 - v3455);
                        float v3457 = mad(v3419, v3448, v3428);
                        float v3458 = (v3450 * v3450);
                        float v3459 = mad(v3419, v3449, v3431);
                        float v3460 = (v3451 * v3451);
                        float v3461 = mad(v3419, v3454, v3453);
                        float v3462 = mad(v3419, v3456, v3455);
                        float v3463 = mad(v3457, v3457, v3458);
                        float v3464 = mad(v3459, v3459, v3460);
                        float v3465 = mad(v3461, v3461, v3463);
                        float v3466 = mad(v3462, v3462, v3464);
                        float v3467 = rsqrt(v3465);
                        float v3468 = rsqrt(v3466);
                        float v3469 = (v3467 * v3457);
                        bool v3470 = (v3467 == 0.0f);
                        bool v3471 = (v3457 == 0.0f);
                        bool v3472 = (v3470 || v3471);
                        float v3473 = (v3472 ? 0.0f : v3469);
                        float v3474 = (v3467 * v3450);
                        bool v3475 = (v3450 == 0.0f);
                        bool v3476 = (v3470 || v3475);
                        float v3477 = (v3476 ? 0.0f : v3474);
                        uint v3478 = asuint(v3477);
                        float v3479 = (v3467 * v3461);
                        bool v3480 = (v3461 == 0.0f);
                        bool v3481 = (v3470 || v3480);
                        float v3482 = (v3481 ? 0.0f : v3479);
                        uint v3483 = asuint(v3482);
                        float v3484 = (v3468 * v3459);
                        bool v3485 = (v3468 == 0.0f);
                        bool v3486 = (v3459 == 0.0f);
                        bool v3487 = (v3485 || v3486);
                        float v3488 = (v3487 ? 0.0f : v3484);
                        float v3489 = (v3468 * v3451);
                        bool v3490 = (v3451 == 0.0f);
                        bool v3491 = (v3485 || v3490);
                        float v3492 = (v3491 ? 0.0f : v3489);
                        uint v3493 = asuint(v3492);
                        float v3494 = (v3468 * v3462);
                        bool v3495 = (v3462 == 0.0f);
                        bool v3496 = (v3485 || v3495);
                        float v3497 = (v3496 ? 0.0f : v3494);
                        uint v3498 = asuint(v3497);
                        float _t1024 = v3439;
                        uint _t1025 = v3483;
                        uint _t1026 = v3478;
                        float _t1027 = v3473;
                        uint _t1028 = v3498;
                        uint _t1029 = v3493;
                        float _t1030 = v3488;
                        v3500 = _t1024;
                        v3501 = _t1025;
                        v3502 = _t1026;
                        v3503 = _t1027;
                        v3504 = _t1028;
                        v3505 = _t1029;
                        v3506 = _t1030;
                    }
                    else
                    {
                        float _t1031 = v3439;
                        uint _t1032 = v3426;
                        uint _t1033 = v3427;
                        float _t1034 = v3428;
                        uint _t1035 = v3429;
                        uint _t1036 = v3430;
                        float _t1037 = v3431;
                        v3500 = _t1031;
                        v3501 = _t1032;
                        v3502 = _t1033;
                        v3503 = _t1034;
                        v3504 = _t1035;
                        v3505 = _t1036;
                        v3506 = _t1037;
                    }
                }
                else
                {
                    float _t1038 = v3409;
                    uint _t1039 = v3426;
                    uint _t1040 = v3427;
                    float _t1041 = v3428;
                    uint _t1042 = v3429;
                    uint _t1043 = v3430;
                    float _t1044 = v3431;
                    v3500 = _t1038;
                    v3501 = _t1039;
                    v3502 = _t1040;
                    v3503 = _t1041;
                    v3504 = _t1042;
                    v3505 = _t1043;
                    v3506 = _t1044;
                }
                uint v3507 = (v3416 >> 11u);
                uint v3508 = (1u & v3507);
                bool v3509 = (1u == v3508);
                if (v3509)
                {
                    float v3518 = WaveReadLaneFirst(asfloat(h_t252_1));
                    uint v3519 = asuint(v3518);
                    uint v3520 = (v3519 >> 31u);
                    bool v3521 = (v3520 != 0u);
                    uint v3522 = (v3521 ? HEAP_VIEW_SLOT : v3519);
                    uint v3523 = (v3519 << 4u);
                    uint v3524 = (v3521 ? v3523 : 0u);
                    uint v3525 = min(v3522, NULL_SLOT);
                    uint v3528 = (v3524 + 64u);
                    uint v3529 = min(v3528, 2147483584u);
                    float4 v3530 = asfloat(h_ByteAddressBuffer(v3525).Load4(v3529));
                    float v3531 = v3530.z;
                    float v3532 = WaveReadLaneFirst(v3531);
                    float v3533 = asfloat(v2591);
                    float v3536 = (0.715399981f * v3533);
                    float v3537 = (v3533 - v898);
                    float v3538 = (v2592 - v898);
                    float v3539 = asfloat(v2590);
                    float v3540 = mad(0.212500006f, v3539, v3536);
                    float v3541 = mad(0.0720999986f, v2592, v3540);
                    float v3542 = (-0.00200000009f + v3541);
                    float v3543 = (v3539 - v898);
                    float v3548 = (v3532 * v3418);
                    float v3549 = (333.333344f * v3542);
                    bool v3550 = (v3542 == 0.0f);
                    float v3551 = (v3550 ? 0.0f : v3549);
                    float v3552 = saturate(v3551);
                    float v3553 = mad(v3548, v3543, v898);
                    float v3554 = mad(v3548, v3537, v898);
                    float v3555 = mad(v3548, v3538, v898);
                    bool v3558 = (v3552 == 0.0f);
                    float v3560 = (v3553 * v3552);
                    uint v3561 = asuint(v3560);
                    float v3565 = (v3554 * v3552);
                    uint v3566 = asuint(v3565);
                    float v3567 = (v3555 * v3552);
                    bool v3568 = (v3555 == 0.0f);
                    bool v3569 = (v3568 || v3558);
                    float v3570 = (v3569 ? 0.0f : v3567);
                    uint v3571 = asuint(v3570);
                    uint _t1045 = v3561;
                    uint _t1046 = v3566;
                    uint _t1047 = v3571;
                    v3573 = _t1045;
                    v3574 = _t1046;
                    v3575 = _t1047;
                }
                else
                {
                    uint _t1048 = v899;
                    uint _t1049 = v3190;
                    uint _t1050 = v3191;
                    v3573 = _t1048;
                    v3574 = _t1049;
                    v3575 = _t1050;
                }
                uint _t1051 = v3573;
                uint _t1052 = v3574;
                uint _t1053 = v3575;
                uint _t1054 = v3421;
                uint _t1055 = v3505;
                float _t1056 = v3506;
                uint _t1057 = v3504;
                uint _t1058 = v3423;
                float _t1059 = v3424;
                uint _t1060 = v3422;
                uint _t1061 = v3406;
                float _t1062 = v3407;
                uint _t1063 = v3408;
                float _t1064 = v3500;
                float _t1065 = v3196;
                uint _t1066 = v2647;
                float _t1067 = v3425;
                uint _t1068 = v3410;
                uint _t1069 = v3411;
                uint _t1070 = v3412;
                uint _t1071 = v3413;
                float _t1072 = v3414;
                uint _t1073 = v3202;
                float _t1074 = v3415;
                uint _t1075 = v3416;
                uint _t1076 = 0u;
                float _t1077 = 0.0399999991f;
                uint _t1078 = v3420;
                float _t1079 = 0.0f;
                uint _t1080 = 0u;
                float _t1081 = 0.0f;
                float _t1082 = 0.0f;
                uint _t1083 = v3501;
                uint _t1084 = v3502;
                float _t1085 = v3503;
                uint _t1086 = 0u;
                v3578 = _t1051;
                v3579 = _t1052;
                v3580 = _t1053;
                v3581 = _t1054;
                v3582 = _t1055;
                v3583 = _t1056;
                v3584 = _t1057;
                v3585 = _t1058;
                v3586 = _t1059;
                v3587 = _t1060;
                v3588 = _t1061;
                v3589 = _t1062;
                v3590 = _t1063;
                v3591 = _t1064;
                v3592 = _t1065;
                v3593 = _t1066;
                v3594 = _t1067;
                v3595 = _t1068;
                v3596 = _t1069;
                v3597 = _t1070;
                v3598 = _t1071;
                v3599 = _t1072;
                v3600 = _t1073;
                v3601 = _t1074;
                v3602 = _t1075;
                v3603 = _t1076;
                v3604 = _t1077;
                v3605 = _t1078;
                v3606 = _t1079;
                v3607 = _t1080;
                v3608 = _t1081;
                v3609 = _t1082;
                v3610 = _t1083;
                v3611 = _t1084;
                v3612 = _t1085;
                v3613 = _t1086;
            }
            uint _t1087 = v3578;
            uint _t1088 = v3579;
            uint _t1089 = v3580;
            uint _t1090 = v3581;
            uint _t1091 = v3598;
            float _t1092 = v3599;
            uint _t1093 = v3597;
            uint _t1094 = v3585;
            float _t1095 = v3586;
            uint _t1096 = v3587;
            uint _t1097 = v3588;
            float _t1098 = v3589;
            uint _t1099 = v3590;
            float _t1100 = v3591;
            uint _t1101 = v3584;
            float _t1102 = v3583;
            uint _t1103 = v3582;
            uint _t1104 = v3602;
            float _t1105 = v3592;
            uint _t1106 = v3593;
            float _t1107 = v3594;
            uint _t1108 = v3595;
            uint _t1109 = v3596;
            uint _t1110 = v3597;
            float _t1111 = v3599;
            uint _t1112 = v3600;
            float _t1113 = v3601;
            uint _t1114 = v3603;
            float _t1115 = v3604;
            uint _t1116 = v3605;
            float _t1117 = v3606;
            uint _t1118 = v3607;
            float _t1119 = v3608;
            float _t1120 = v3609;
            float _t1121 = 0.0f;
            uint _t1122 = v3610;
            uint _t1123 = v3611;
            float _t1124 = v3612;
            uint _t1125 = 1065353216u;
            uint _t1126 = v3613;
            v3615 = _t1087;
            v3616 = _t1088;
            v3617 = _t1089;
            v3618 = _t1090;
            v3619 = _t1091;
            v3620 = _t1092;
            v3621 = _t1093;
            v3622 = _t1094;
            v3623 = _t1095;
            v3624 = _t1096;
            v3625 = _t1097;
            v3626 = _t1098;
            v3627 = _t1099;
            v3628 = _t1100;
            v3629 = _t1101;
            v3630 = _t1102;
            v3631 = _t1103;
            v3632 = _t1104;
            v3633 = _t1105;
            v3634 = _t1106;
            v3635 = _t1107;
            v3636 = _t1108;
            v3637 = _t1109;
            v3638 = _t1110;
            v3639 = _t1111;
            v3640 = _t1112;
            v3641 = _t1113;
            v3642 = _t1114;
            v3643 = _t1115;
            v3644 = _t1116;
            v3645 = _t1117;
            v3646 = _t1118;
            v3647 = _t1119;
            v3648 = _t1120;
            v3649 = _t1121;
            v3650 = _t1122;
            v3651 = _t1123;
            v3652 = _t1124;
            v3653 = _t1125;
            v3654 = _t1126;
        }
        else
        {
            uint _t1127 = v899;
            uint _t1128 = v905;
            uint _t1129 = v888;
            uint _t1130 = v324;
            uint _t1131 = v916;
            float _t1132 = v911;
            uint _t1133 = v921;
            uint _t1134 = v1062;
            float _t1135 = v1057;
            uint _t1136 = v1067;
            uint _t1137 = v681;
            float _t1138 = v679;
            uint _t1139 = v891;
            float _t1140 = v1047;
            uint _t1141 = v266;
            float _t1142 = v267;
            uint _t1143 = v270;
            uint _t1144 = v1009;
            float _t1145 = v824;
            uint _t1146 = v826;
            float _t1147 = v1022;
            uint _t1148 = v823;
            uint _t1149 = v1223;
            uint _t1150 = v1217;
            float _t1151 = v1219;
            uint _t1152 = v802;
            float _t1153 = v1220;
            uint _t1154 = v1222;
            float _t1155 = v755;
            uint _t1156 = v821;
            float _t1157 = v757;
            uint _t1158 = 0u;
            float _t1159 = 0.0f;
            float _t1160 = 0.0f;
            float _t1161 = v825;
            uint _t1162 = 0u;
            uint _t1163 = 0u;
            float _t1164 = 0.0f;
            uint _t1165 = 0u;
            uint _t1166 = 0u;
            v3615 = _t1127;
            v3616 = _t1128;
            v3617 = _t1129;
            v3618 = _t1130;
            v3619 = _t1131;
            v3620 = _t1132;
            v3621 = _t1133;
            v3622 = _t1134;
            v3623 = _t1135;
            v3624 = _t1136;
            v3625 = _t1137;
            v3626 = _t1138;
            v3627 = _t1139;
            v3628 = _t1140;
            v3629 = _t1141;
            v3630 = _t1142;
            v3631 = _t1143;
            v3632 = _t1144;
            v3633 = _t1145;
            v3634 = _t1146;
            v3635 = _t1147;
            v3636 = _t1148;
            v3637 = _t1149;
            v3638 = _t1150;
            v3639 = _t1151;
            v3640 = _t1152;
            v3641 = _t1153;
            v3642 = _t1154;
            v3643 = _t1155;
            v3644 = _t1156;
            v3645 = _t1157;
            v3646 = _t1158;
            v3647 = _t1159;
            v3648 = _t1160;
            v3649 = _t1161;
            v3650 = _t1162;
            v3651 = _t1163;
            v3652 = _t1164;
            v3653 = _t1165;
            v3654 = _t1166;
        }
        if (v1224)
        {
            uint _t1167 = v3615;
            uint _t1168 = v3616;
            uint _t1169 = v3617;
            uint _t1170 = v3625;
            float _t1171 = v3626;
            uint _t1172 = v3627;
            uint _t1173 = v3629;
            float _t1174 = v3630;
            uint _t1175 = v3631;
            uint _t1176 = v3636;
            uint _t1177 = v3637;
            float _t1178 = v3641;
            uint _t1179 = v3642;
            float _t1180 = v3643;
            uint _t1181 = v3644;
            float _t1182 = v3645;
            uint _t1183 = v3646;
            float _t1184 = v3647;
            float _t1185 = v3648;
            float _t1186 = v3649;
            float _t1187 = 0.0f;
            uint _t1188 = v3650;
            uint _t1189 = v3651;
            float _t1190 = v3652;
            uint _t1191 = v3653;
            uint _t1192 = 0u;
            uint _t1193 = v3654;
            v3773 = _t1167;
            v3774 = _t1168;
            v3775 = _t1169;
            v3776 = _t1170;
            v3777 = _t1171;
            v3778 = _t1172;
            v3779 = _t1173;
            v3780 = _t1174;
            v3781 = _t1175;
            v3782 = _t1176;
            v3783 = _t1177;
            v3784 = _t1178;
            v3785 = _t1179;
            v3786 = _t1180;
            v3787 = _t1181;
            v3788 = _t1182;
            v3789 = _t1183;
            v3790 = _t1184;
            v3791 = _t1185;
            v3792 = _t1186;
            v3793 = _t1187;
            v3794 = _t1188;
            v3795 = _t1189;
            v3796 = _t1190;
            v3797 = _t1191;
            v3798 = _t1192;
            v3799 = _t1193;
        }
        else
        {
            float v3656 = mad(v3633, 2.0f, -1.0f);
            float v3657 = asfloat(v3634);
            float v3658 = mad(v3657, 2.0f, -1.0f);
            float v3659 = asfloat(v3621);
            bool v3660 = (0.0f <= v3659);
            float v3663 = (255.0f * v822);
            float v3664 = asfloat(v3615);
            float v3667 = (21.5234489f * v3664);
            float v3668 = saturate(v3667);
            float v3669 = abs(v3656);
            float v3670 = (1.0f - v3669);
            float v3673 = (0.707106769f * v820);
            uint v3674 = uint(v3663);
            bool v3675 = (0.0f <= v3658);
            float v3676 = abs(v3658);
            float v3677 = (v3670 - v3676);
            float v3678 = (asfloat(0x80000000u) - v3673);
            float v3679 = mad(v3678, v3673, 1.0f);
            float v3680 = saturate(v3679);
            float v3681 = (v3660 ? 1.0f : -1.0f);
            float v3682 = (v3681 + v3659);
            uint v3683 = (v3674 >> 4u);
            uint v3684 = (v3674 >> 5u);
            float v3685 = (asfloat(0x80000000u) - v3677);
            float v3686 = saturate(v3685);
            float v3687 = sqrt(v3680);
            float v3688 = (v3681 * v3620);
            bool v3689 = (v3681 == 0.0f);
            bool v3690 = (v3620 == 0.0f);
            bool v3691 = (v3689 || v3690);
            float v3692 = (v3691 ? 0.0f : v3688);
            uint v3693 = (1u & v3683);
            uint v3694 = (v3674 >> 6u);
            float v3695 = (asfloat(0x80000000u) - v3686);
            float v3696 = (v3675 ? v3695 : v3686);
            bool v3697 = (0.0f <= v3656);
            float v3698 = (1.0f / v3682);
            uint v3699 = (1u & v3694);
            float v3700 = (v3696 + v3658);
            float v3701 = (v3697 ? v3695 : v3686);
            bool v3702 = (1u == v3693);
            uint v3703 = (1u & v3684);
            float v3704 = (v3692 * v3620);
            bool v3705 = (v3692 == 0.0f);
            bool v3706 = (v3705 || v3690);
            float v3707 = (v3706 ? 0.0f : v3704);
            float v3708 = (v3701 + v3656);
            float v3709 = (v3700 * v3700);
            bool v3710 = (1u == v3703);
            float v3711 = asfloat(v3619);
            float v3712 = (v3698 * v3711);
            bool v3713 = (v3698 == 0.0f);
            bool v3714 = (v3711 == 0.0f);
            bool v3715 = (v3713 || v3714);
            float v3716 = (v3715 ? 0.0f : v3712);
            float v3717 = mad(v3707, v3698, -1.0f);
            float v3718 = mad(v3708, v3708, v3709);
            float v3719 = (v3702 ? v3687 : v3673);
            float v3720 = (asfloat(0x80000000u) - v3719);
            float v3721 = (v3710 ? v3720 : v3719);
            float v3722 = (asfloat(0x80000000u) - v3681);
            float v3723 = mad(v3716, v3711, v3722);
            float v3724 = (v3716 * v3620);
            bool v3725 = (v3716 == 0.0f);
            bool v3726 = (v3725 || v3690);
            float v3727 = (v3726 ? 0.0f : v3724);
            float v3728 = mad(v3677, v3677, v3718);
            bool v3729 = (1u == v3699);
            bool v3731 = (v3721 == 0.0f);
            float v3733 = (v3721 * v3681);
            float v3734 = (v3717 * v3721);
            bool v3735 = (v3717 == 0.0f);
            bool v3736 = (v3735 || v3731);
            float v3737 = (v3736 ? 0.0f : v3734);
            float v3738 = rsqrt(v3728);
            float v3739 = (v3702 ? v3673 : v3687);
            float v3740 = (asfloat(0x80000000u) - v3739);
            float v3741 = (v3729 ? v3740 : v3739);
            float v3742 = (v3733 * v3727);
            bool v3743 = (v3733 == 0.0f);
            bool v3744 = (v3727 == 0.0f);
            bool v3745 = (v3743 || v3744);
            float v3746 = (v3745 ? 0.0f : v3742);
            float v3747 = (v3721 * v3692);
            bool v3748 = (v3731 || v3705);
            float v3749 = (v3748 ? 0.0f : v3747);
            float v3750 = mad(v3727, v3741, v3737);
            uint v3751 = asuint(v3750);
            float v3752 = mad(v3723, v3741, v3746);
            float v3753 = mad(v3741, v3711, v3749);
            uint v3754 = asuint(v3753);
            float v3755 = (v3700 * v3738);
            bool v3756 = (v3700 == 0.0f);
            bool v3757 = (v3738 == 0.0f);
            bool v3758 = (v3756 || v3757);
            float v3759 = (v3758 ? 0.0f : v3755);
            uint v3760 = asuint(v3759);
            uint v3761 = (v496 ? 1002386874u : 1027493336u);
            float v3762 = (v3708 * v3738);
            bool v3763 = (v3708 == 0.0f);
            bool v3764 = (v3763 || v3757);
            float v3765 = (v3764 ? 0.0f : v3762);
            float v3766 = (v3738 * v3677);
            bool v3767 = (v3677 == 0.0f);
            bool v3768 = (v3757 || v3767);
            float v3769 = (v3768 ? 0.0f : v3766);
            uint v3770 = asuint(v3769);
            uint _t1194 = v3761;
            uint _t1195 = v3761;
            uint _t1196 = v3761;
            uint _t1197 = v3754;
            float _t1198 = v3752;
            uint _t1199 = v3751;
            uint _t1200 = v3621;
            float _t1201 = v3620;
            uint _t1202 = v3619;
            uint _t1203 = 0u;
            uint _t1204 = 0u;
            float _t1205 = 0.0f;
            uint _t1206 = 0u;
            float _t1207 = 0.0399999991f;
            uint _t1208 = 0u;
            float _t1209 = 0.0f;
            uint _t1210 = 0u;
            float _t1211 = 0.0f;
            float _t1212 = 0.0f;
            float _t1213 = v3668;
            float _t1214 = v3765;
            uint _t1215 = v3621;
            uint _t1216 = v3619;
            float _t1217 = v3620;
            uint _t1218 = v3770;
            uint _t1219 = v3760;
            uint _t1220 = 0u;
            v3773 = _t1194;
            v3774 = _t1195;
            v3775 = _t1196;
            v3776 = _t1197;
            v3777 = _t1198;
            v3778 = _t1199;
            v3779 = _t1200;
            v3780 = _t1201;
            v3781 = _t1202;
            v3782 = _t1203;
            v3783 = _t1204;
            v3784 = _t1205;
            v3785 = _t1206;
            v3786 = _t1207;
            v3787 = _t1208;
            v3788 = _t1209;
            v3789 = _t1210;
            v3790 = _t1211;
            v3791 = _t1212;
            v3792 = _t1213;
            v3793 = _t1214;
            v3794 = _t1215;
            v3795 = _t1216;
            v3796 = _t1217;
            v3797 = _t1218;
            v3798 = _t1219;
            v3799 = _t1220;
        }
        float v3800 = (v720 * v720);
        uint v3801 = (v700 + 416u);
        uint v3802 = min(v3801, 2147483584u);
        float4 v3803 = asfloat(h_ByteAddressBuffer(v701).Load4(v3802));
        float v3804 = v3803.x;
        v3805 = WaveReadLaneFirst(v3804);
        v3806 = (128u & v3632);
        v3807 = (7u & v788);
        uint v3808 = (33280u & v3632);
        float v3809 = mad(v719, v719, v3800);
        bool v3810 = (0u == v3806);
        v3811 = (5u == v3807);
        float v3812 = mad(v721, v721, v3809);
        float v3813 = rsqrt(v3812);
        bool v3814 = (v3811 || v3810);
        v3815 = (v3814 ? v3794 : v3797);
        v3816 = (v3814 ? v3795 : v3798);
        v3817 = (v3814 ? v3796 : v3793);
        float v3818 = (v3805 + v3635);
        v3819 = saturate(v3818);
        v3820 = asuint(v3819);
        float v3821 = asfloat(v3782);
        float v3822 = (v3805 + v3821);
        v3823 = saturate(v3822);
        v3824 = asuint(v3823);
        float v3825 = (asfloat(0x80000000u) - v3813);
        float v3826 = (v721 * v3825);
        bool v3827 = (v721 == 0.0f);
        bool v3828 = (v3825 == 0.0f);
        bool v3829 = (v3827 || v3828);
        v3830 = (v3829 ? 0.0f : v3826);
        float v3831 = (v720 * v3825);
        bool v3832 = (v720 == 0.0f);
        bool v3833 = (v3832 || v3828);
        v3834 = (v3833 ? 0.0f : v3831);
        float v3835 = (v719 * v3825);
        v3836 = (v719 == 0.0f);
        bool v3837 = (v3836 || v3828);
        v3838 = (v3837 ? 0.0f : v3835);
        v3839 = (33280u == v3808);
        if (v3839)
        {
            float v3842 = asfloat(v3779);
            float v3843 = abs(v3842);
            bool v3844 = (0.99000001f > v3843);
            float v3845 = (v3844 ? 0.0f : 1.0f);
            bool v3848 = (v3842 == 0.0f);
            float v3850 = (v3845 * v3842);
            float v3851 = asfloat(v3781);
            float v3852 = (v3844 ? 1.0f : 0.0f);
            bool v3854 = (v3851 == 0.0f);
            float v3857 = (v3851 * v3852);
            float v3860 = (v3845 * v3851);
            float v3861 = (asfloat(0x80000000u) - v3850);
            float v3862 = mad(v3852, v3780, v3861);
            float v3863 = (v3857 * v3857);
            float v3864 = mad(v3862, v3862, v3863);
            float v3865 = mad(v3860, v3860, v3864);
            float v3866 = rsqrt(v3865);
            float v3867 = (v3860 * v3866);
            bool v3868 = (v3860 == 0.0f);
            bool v3869 = (v3866 == 0.0f);
            bool v3870 = (v3868 || v3869);
            float v3871 = (v3870 ? 0.0f : v3867);
            uint v3872 = asuint(v3871);
            float v3873 = (v3862 * v3866);
            bool v3874 = (v3862 == 0.0f);
            bool v3875 = (v3874 || v3869);
            float v3876 = (v3875 ? 0.0f : v3873);
            float v3877 = (asfloat(0x80000000u) - v3857);
            float v3878 = (v3866 * v3877);
            bool v3879 = (v3877 == 0.0f);
            bool v3880 = (v3869 || v3879);
            float v3881 = (v3880 ? 0.0f : v3878);
            uint v3882 = asuint(v3881);
            float v3883 = (v3871 * v3780);
            bool v3884 = (v3871 == 0.0f);
            bool v3885 = (v3780 == 0.0f);
            bool v3886 = (v3884 || v3885);
            float v3887 = (v3886 ? 0.0f : v3883);
            float v3888 = (v3876 * v3842);
            bool v3889 = (v3876 == 0.0f);
            bool v3890 = (v3889 || v3848);
            float v3891 = (v3890 ? 0.0f : v3888);
            float v3892 = (v3881 * v3851);
            bool v3893 = (v3881 == 0.0f);
            bool v3894 = (v3893 || v3854);
            float v3895 = (v3894 ? 0.0f : v3892);
            float v3896 = (asfloat(0x80000000u) - v3887);
            float v3897 = mad(v3881, v3842, v3896);
            float v3898 = (asfloat(0x80000000u) - v3891);
            float v3899 = mad(v3871, v3851, v3898);
            uint v3900 = asuint(v3899);
            float v3901 = (asfloat(0x80000000u) - v3895);
            float v3902 = mad(v3876, v3780, v3901);
            uint v3903 = asuint(v3902);
            uint _t1221 = v3872;
            float _t1222 = v3876;
            uint _t1223 = v3882;
            uint _t1224 = v3900;
            float _t1225 = v3897;
            uint _t1226 = v3903;
            v3905 = _t1221;
            v3906 = _t1222;
            v3907 = _t1223;
            v3908 = _t1224;
            v3909 = _t1225;
            v3910 = _t1226;
        }
        else
        {
            uint _t1227 = v3776;
            float _t1228 = v3777;
            uint _t1229 = v3778;
            uint _t1230 = v3638;
            float _t1231 = v3639;
            uint _t1232 = v3640;
            v3905 = _t1227;
            v3906 = _t1228;
            v3907 = _t1229;
            v3908 = _t1230;
            v3909 = _t1231;
            v3910 = _t1232;
        }
        if (v3839)
        {
            uint _t1233 = v3908;
            float _t1234 = v3909;
            uint _t1235 = v3910;
            v3958 = _t1233;
            v3959 = _t1234;
            v3960 = _t1235;
        }
        else
        {
            float v3912 = asfloat(v3907);
            float v3913 = asfloat(v3779);
            float v3918 = (v3912 * v3913);
            float v3919 = asfloat(v3905);
            float v3920 = asfloat(v3781);
            float v3925 = (v3919 * v3920);
            float v3926 = (v3906 * v3780);
            bool v3927 = (v3906 == 0.0f);
            bool v3928 = (v3780 == 0.0f);
            bool v3929 = (v3927 || v3928);
            float v3930 = (v3929 ? 0.0f : v3926);
            float v3931 = (asfloat(0x80000000u) - v3918);
            float v3932 = mad(v3919, v3780, v3931);
            float v3933 = (asfloat(0x80000000u) - v3925);
            float v3934 = mad(v3906, v3913, v3933);
            float v3935 = (asfloat(0x80000000u) - v3930);
            float v3936 = mad(v3912, v3920, v3935);
            float v3937 = (v3932 * v3932);
            float v3938 = mad(v3934, v3934, v3937);
            float v3939 = mad(v3936, v3936, v3938);
            float v3940 = rsqrt(v3939);
            float v3941 = (v3940 * v3934);
            bool v3942 = (v3940 == 0.0f);
            bool v3943 = (v3934 == 0.0f);
            bool v3944 = (v3942 || v3943);
            float v3945 = (v3944 ? 0.0f : v3941);
            uint v3946 = asuint(v3945);
            float v3947 = (v3940 * v3932);
            bool v3948 = (v3932 == 0.0f);
            bool v3949 = (v3942 || v3948);
            float v3950 = (v3949 ? 0.0f : v3947);
            float v3951 = (v3940 * v3936);
            bool v3952 = (v3936 == 0.0f);
            bool v3953 = (v3942 || v3952);
            float v3954 = (v3953 ? 0.0f : v3951);
            uint v3955 = asuint(v3954);
            uint _t1236 = v3946;
            float _t1237 = v3950;
            uint _t1238 = v3955;
            v3958 = _t1236;
            v3959 = _t1237;
            v3960 = _t1238;
        }
        bool v3961 = (0u != v3799);
        v3962 = asfloat(v3618);
        float v3966 = (v327 * v3962);
        float v3967 = saturate(v3966);
        float v3968 = (v3961 ? -1.0f : 1.0f);
        float v3969 = asfloat(v3783);
        float v3974 = (v3968 * v3969);
        float v3975 = max(v3974, -0.949999988f);
        float v3976 = min(v3975, 0.949999988f);
        float v3977 = (v3976 * v3628);
        bool v3978 = (v3976 == 0.0f);
        v3979 = (v3628 == 0.0f);
        bool v3980 = (v3978 || v3979);
        v3981 = (v3980 ? 0.0f : v3977);
        uint v3982 = (v3632 >> 10u);
        uint v3983 = (1u & v3982);
        bool v3984 = (1u == v3983);
        float v3985 = (v3967 * v3628);
        bool v3986 = (v3967 == 0.0f);
        bool v3987 = (v3986 || v3979);
        float v3988 = (v3987 ? 0.0f : v3985);
        uint v3989 = (v3632 >> 3u);
        uint v3990 = (1u & v3989);
        bool v3991 = (1u == v3990);
        float v3992 = (v3788 * v3628);
        bool v3993 = (v3788 == 0.0f);
        bool v3994 = (v3993 || v3979);
        float v3995 = (v3994 ? 0.0f : v3992);
        uint v3996 = asuint(v3995);
        uint v3997 = (v3991 ? v3996 : 1065353216u);
        float v3998 = (v3790 * v3628);
        bool v3999 = (v3790 == 0.0f);
        bool v4000 = (v3999 || v3979);
        float v4001 = (v4000 ? 0.0f : v3998);
        uint v4002 = asuint(v4001);
        uint v4003 = (v3991 ? v4002 : 1065353216u);
        float v4004 = (v3791 * v3628);
        bool v4005 = (v3791 == 0.0f);
        bool v4006 = (v4005 || v3979);
        float v4007 = (v4006 ? 0.0f : v4004);
        uint v4008 = asuint(v4007);
        uint v4009 = (v3991 ? v4008 : 1065353216u);
        v4010 = (0.0f >= v1216);
        bool v4011 = (v4010 && v3991);
        v4012 = (v3984 ? v3988 : v3967);
        float v4013 = (1.0f - v4012);
        uint v4014 = asuint(v4013);
        uint v4015 = (v4011 ? v4014 : v3990);
        float v4016 = asfloat(v4015);
        float v4017 = (v3991 ? v3995 : 1.0f);
        float v4018 = (v4016 * v4017);
        bool v4019 = (v4016 == 0.0f);
        bool v4020 = (v4017 == 0.0f);
        bool v4021 = (v4019 || v4020);
        float v4022 = (v4021 ? 0.0f : v4018);
        uint v4023 = asuint(v4022);
        v4024 = (v4011 ? v4023 : v3997);
        float v4025 = (v3991 ? v4001 : 1.0f);
        float v4026 = (v4016 * v4025);
        bool v4027 = (v4025 == 0.0f);
        bool v4028 = (v4019 || v4027);
        float v4029 = (v4028 ? 0.0f : v4026);
        uint v4030 = asuint(v4029);
        v4031 = (v4011 ? v4030 : v4003);
        float v4032 = (v3991 ? v4007 : 1.0f);
        float v4033 = (v4016 * v4032);
        bool v4034 = (v4032 == 0.0f);
        bool v4035 = (v4019 || v4034);
        float v4036 = (v4035 ? 0.0f : v4033);
        uint v4037 = asuint(v4036);
        v4038 = (v4011 ? v4037 : v4009);
        uint v4039 = (1u & v3632);
        v4040 = (1u == v4039);
        float v4041 = (v3784 * v3628);
        bool v4042 = (v3784 == 0.0f);
        bool v4043 = (v4042 || v3979);
        v4044 = (v4043 ? 0.0f : v4041);
        v4045 = (v4040 ? v3786 : 0.0399999991f);
        bool v4046 = (0u != v3806);
        float v4047 = max(0.5f, v3792);
        float v4048 = (v4046 ? v4047 : 0.0f);
        uint v4049 = asuint(v4048);
        v4050 = (v4046 ? v3798 : 0u);
        v4051 = (v4046 ? v3793 : 0.0f);
        float v4052 = asfloat(v3773);
        bool v4054 = (v4048 == 0.0f);
        float v4057 = (v4048 * v4052);
        uint v4058 = asuint(v4057);
        v4059 = (v4046 ? v4058 : v3773);
        float v4060 = asfloat(v3774);
        float v4064 = (v4048 * v4060);
        uint v4065 = asuint(v4064);
        v4066 = (v4046 ? v4065 : v3774);
        float v4067 = asfloat(v3775);
        float v4068 = (v4047 * v4067);
        bool v4069 = (v4067 == 0.0f);
        bool v4070 = (v4054 || v4069);
        float v4071 = (v4070 ? 0.0f : v4068);
        uint v4072 = asuint(v4071);
        v4073 = (v4046 ? v4072 : v3775);
        v4074 = (v4046 ? v3797 : v4049);
        uint v4075 = (v3632 >> 13u);
        bool v4076 = (1.0f > v3628);
        uint v4077 = (522239u & v3632);
        uint v4078 = (1u & v4075);
        bool v4079 = (v4076 && v3984);
        v4080 = (v4079 ? v4077 : v3632);
        bool v4081 = (1u == v4078);
        uint v4082 = (16384u & v4080);
        v4083 = (v4081 ? v3787 : 0u);
        bool v4084 = (0u == v4082);
        if (v4084)
        {
            uint v4087 = (8u & v4080);
            v4088 = (0u == v4087);
            if (v4088)
            {
                uint v4091 = (9344u & v4080);
                bool v4092 = (0u == v4091);
                if (v4092)
                {
                    uint v4098 = (v450 + 1588u);
                    float3 _cl6 = asfloat(h_ByteAddressBuffer(v440).Load3(v4098));
                    float v4100 = _cl6.x;
                    float v4101 = WaveReadLaneFirst(v4100);
                    float v4107 = _cl6.y;
                    float v4108 = WaveReadLaneFirst(v4107);
                    float v4114 = _cl6.z;
                    float v4115 = WaveReadLaneFirst(v4114);
                    float v4116 = (v4101 + v3819);
                    float v4117 = saturate(v4116);
                    float v4118 = (v4108 - v4117);
                    float v4119 = mad(v4115, v4118, v4117);
                    uint v4120 = asuint(v4119);
                    v4122 = v4120;
                }
                else
                {
                    v4122 = v3820;
                }
                v4124 = v4122;
            }
            else
            {
                v4124 = v3820;
            }
            if (v4088)
            {
                uint _t1239 = 0u;
                uint _t1240 = v4124;
                v4217 = _t1239;
                v4218 = _t1240;
            }
            else
            {
                uint v4126 = (v4080 >> 1u);
                uint v4127 = (1u & v4126);
                bool v4128 = (1u == v4127);
                if (v4128)
                {
                    uint v4134 = (v244 + 312u);
                    float4 v4135 = float4(asfloat(h_ByteAddressBuffer(v234).Load(v4134)), 0.0f, 0.0f, 0.0f);
                    float v4136 = v4135.x;
                    float v4137 = WaveReadLaneFirst(v4136);
                    uint v4138 = asuint(v4137);
                    uint _t1241 = v4124;
                    uint _t1242 = v4138;
                    v4140 = _t1241;
                    v4141 = _t1242;
                }
                else
                {
                    uint _t1243 = v3785;
                    uint _t1244 = v4124;
                    v4140 = _t1243;
                    v4141 = _t1244;
                }
                if (v4010)
                {
                    uint v4147 = (v244 + 448u);
                    float4 v4148 = float4(asfloat(h_ByteAddressBuffer(v234).Load(v4147)), 0.0f, 0.0f, 0.0f);
                    float v4149 = v4148.x;
                    float v4150 = WaveReadLaneFirst(v4149);
                    uint v4151 = asuint(v4150);
                    uint v4155 = (v244 + 428u);
                    float4 v4156 = float4(asfloat(h_ByteAddressBuffer(v234).Load(v4155)), 0.0f, 0.0f, 0.0f);
                    float v4157 = v4156.x;
                    float v4158 = WaveReadLaneFirst(v4157);
                    uint v4159 = (v4151 >> 16u);
                    uint16_t v4160 = uint16_t(v4159);
                    float16_t v4161 = asfloat16(v4160);
                    float v4162 = float(v4161);
                    uint16_t v4163 = uint16_t(v4151);
                    float16_t v4164 = asfloat16(v4163);
                    float v4165 = float(v4164);
                    float v4166 = (asfloat(0x80000000u) - v4165);
                    float v4167 = mad(v4162, 1.0f, v4166);
                    float v4168 = mad(v4012, 1.0f, v4166);
                    float v4169 = (1.0f / v4167);
                    uint v4170 = asuint(v4169);
                    uint v4171 = (2147483647u & v4170);
                    uint v4172 = (v4170 >> 23u);
                    uint v4173 = (v4172 & 255u);
                    uint v4174 = (v4170 & 8388607u);
                    uint v4175 = (v4170 >> 31u);
                    bool v4176 = (v4173 == 0u);
                    bool v4177 = (v4173 == 255u);
                    bool v4178 = (v4174 == 0u);
                    uint v4179 = (v4170 & 4194304u);
                    bool v4180 = (v4179 != 0u);
                    uint v4181 = (v4178 ? 6u : 7u);
                    uint v4182 = (v4176 ? v4181 : 8u);
                    uint v4183 = (v4177 ? 9u : v4182);
                    uint v4184 = (11u - v4183);
                    bool v4185 = (v4175 != 0u);
                    uint v4186 = (v4185 ? v4184 : v4183);
                    uint v4187 = (v4180 ? 1u : 0u);
                    bool v4188 = (v4174 != 0u);
                    bool v4189 = (v4188 && v4177);
                    uint v4190 = (v4189 ? v4187 : v4186);
                    uint v4191 = (516u >> v4190);
                    uint v4192 = (v4191 & 1u);
                    bool v4193 = (v4192 != 0u);
                    uint v4194 = (v4193 ? v4171 : v4170);
                    float v4195 = asfloat(v4140);
                    float v4196 = (1.0f - v4195);
                    float v4197 = asfloat(v4194);
                    float v4198 = (v4197 * v4168);
                    bool v4199 = (v4197 == 0.0f);
                    bool v4200 = (v4168 == 0.0f);
                    bool v4201 = (v4199 || v4200);
                    float v4202 = (v4201 ? 0.0f : v4198);
                    float v4203 = saturate(v4202);
                    float v4204 = mad(v4158, v4203, v4196);
                    float v4205 = min(0.899999976f, v4204);
                    float v4206 = (1.0f - v4205);
                    uint v4207 = asuint(v4206);
                    v4209 = v4207;
                }
                else
                {
                    v4209 = v4140;
                }
                float v4210 = asfloat(v4209);
                float v4211 = asfloat(v4141);
                float v4212 = (v4210 - v4211);
                float v4213 = mad(v4212, v3628, v4211);
                uint v4214 = asuint(v4213);
                uint _t1245 = v4141;
                uint _t1246 = v4214;
                v4217 = _t1245;
                v4218 = _t1246;
            }
            uint _t1247 = v4217;
            uint _t1248 = v4218;
            v4220 = _t1247;
            v4221 = _t1248;
        }
        else
        {
            uint _t1249 = 0u;
            uint _t1250 = 0u;
            v4220 = _t1249;
            v4221 = _t1250;
        }
        v4222 = (1u & v4080);
        v4223 = (0u == v4222);
        bool v4224 = (1u == v4222);
        float v4225 = asfloat(v4221);
        float v4232 = max(v4225, v3823);
        v4233 = (v4224 ? v3824 : 0u);
        float v4234 = (v4232 - v4225);
        v4235 = (v4040 ? v4044 : 0.0f);
        float v4236 = mad(v4234, v4235, v4225);
        uint v4237 = asuint(v4236);
        v4238 = (v4224 ? v4237 : v4221);
        uint v4239 = (v4080 >> 10u);
        bool v4240 = (0.0f >= v4012);
        v4241 = (1024u & v4080);
        v4242 = (1u & v4239);
        v4243 = (1u == v4242);
        bool v4244 = (v4243 || v4240);
        if (v4244)
        {
            v4306 = 0u;
        }
        else
        {
            v4246 = (128u & v4080);
            bool v4247 = (0u == v4246);
            if (v4247)
            {
                uint v4250 = (8192u & v4080);
                bool v4251 = (0u == v4250);
                float v4252 = (v4012 * v4012);
                v4253 = asfloat(v4238);
                float v4254 = (asfloat(0x80000000u) - v4252);
                float v4255 = mad(v4253, v4254, v4253);
                float v4256 = (v4251 ? v4255 : 0.0f);
                v4257 = asuint(v4256);
                if (v4251)
                {
                    v4297 = v4257;
                }
                else
                {
                    float v4265 = WaveReadLaneFirst(asfloat(h_t252_1));
                    uint v4266 = asuint(v4265);
                    uint v4267 = (v4266 >> 31u);
                    bool v4268 = (v4267 != 0u);
                    uint v4269 = (v4268 ? HEAP_VIEW_SLOT : v4266);
                    uint v4270 = (v4266 << 4u);
                    uint v4271 = (v4268 ? v4270 : 0u);
                    uint v4272 = min(v4269, NULL_SLOT);
                    uint v4275 = (v4271 + 16u);
                    uint v4276 = min(v4275, 2147483584u);
                    float4 v4277 = asfloat(h_ByteAddressBuffer(v4272).Load4(v4276));
                    float v4278 = v4277.w;
                    float v4279 = WaveReadLaneFirst(v4278);
                    uint v4280 = (v4271 + 32u);
                    uint v4281 = min(v4280, 2147483584u);
                    float4 v4282 = asfloat(h_ByteAddressBuffer(v4272).Load4(v4281));
                    float v4283 = v4282.x;
                    float v4284 = WaveReadLaneFirst(v4283);
                    float v4285 = (v4284 * v4012);
                    bool v4286 = (v4284 == 0.0f);
                    bool v4287 = (v4012 == 0.0f);
                    bool v4288 = (v4286 || v4287);
                    float v4289 = (v4288 ? 0.0f : v4285);
                    float v4290 = (v4279 - v4253);
                    float v4291 = (v4289 * v4289);
                    float v4292 = saturate(v4291);
                    float v4293 = mad(v4290, v4292, v4253);
                    uint v4294 = asuint(v4293);
                    v4297 = v4294;
                }
                v4299 = v4297;
            }
            else
            {
                v4299 = 0u;
            }
            bool v4300 = (0u != v4246);
            float v4301 = mad(-0.399999976f, v4012, 1.0f);
            uint v4302 = asuint(v4301);
            uint v4303 = (v4300 ? v4302 : v4299);
            v4306 = v4303;
        }
        uint v4310 = (v450 + 1520u);
        float4 v4311 = float4(asfloat(h_ByteAddressBuffer(v440).Load(v4310)), 0.0f, 0.0f, 0.0f);
        float v4312 = v4311.x;
        float v4313 = WaveReadLaneFirst(v4312);
        uint v4314 = asuint(v4313);
        uint v4315 = uint(int(v683));
        v4316 = (0u != v3789);
        float v4317 = float(int(v4315));
        uint v4318 = WaveReadLaneFirst(v4314);
        g_lds[v210] = v4318;
        GroupMemoryBarrierWithGroupSync();
        uint v4319 = g_lds[v77];
        GroupMemoryBarrierWithGroupSync();
        uint v4320 = uint(int(v682));
        uint v4321 = (v4319 + 18u);
        float v4322 = float(int(v4320));
        uint v4323 = (v4321 & 63u);
        float v4324 = float(v4323);
        v4325 = (0.0f < v4012);
        float v4326 = mad(5.58823776f, v4324, v4322);
        float v4327 = mad(5.58823776f, v4324, v4317);
        float v4330 = (0.00583714992f * v4326);
        float v4331 = mad(0.0671105608f, v4327, v4330);
        float v4332 = frac(v4331);
        bool v4333 = (v4332 >= 1.0f);
        float v4334 = (v4333 ? 0.99999994f : v4332);
        float v4337 = (52.9829178f * v4334);
        float v4338 = frac(v4337);
        bool v4339 = (v4338 >= 1.0f);
        v4340 = (v4339 ? 0.99999994f : v4338);
        float v4341 = (5.0f * v4012);
        v4342 = (v4012 == 0.0f);
        float v4343 = (v4342 ? 0.0f : v4341);
        v4344 = saturate(v4343);
        v4345 = (2u == v3807);
        bool v4346 = (v4340 < v4344);
        v4347 = (v4345 && v4325);
        uint v4348 = (v4347 ? 3u : 0u);
        uint v4349 = (v4347 ? 0u : 3u);
        v4350 = (v4325 || v4243);
        bool v4351 = (v4346 || v4243);
        uint v4352 = (v4351 ? v4348 : 4294967295u);
        v4353 = (v4325 ? v4352 : 4294967295u);
        uint v4354 = (v4351 ? v4349 : 0u);
        v4355 = (v4325 ? v4354 : 0u);
        uint v4356 = (1025u & v4080);
        bool v4357 = (!(0.0f < v4235));
        v4358 = (1u != v4356);
        bool v4359 = (v4358 || v4357);
        if (v4359)
        {
            uint _t1251 = v4355;
            uint _t1252 = v4353;
            v4373 = _t1251;
            v4374 = _t1252;
        }
        else
        {
            float v4361 = (v4235 + v4235);
            float v4362 = saturate(v4361);
            bool v4363 = (v4340 < v4362);
            bool v4364 = (4294967295u == v4353);
            uint v4365 = (v4364 ? 0u : 2u);
            uint v4366 = (v4364 ? 2u : v4355);
            uint v4367 = (v4347 ? 2u : v4365);
            uint v4368 = (v4363 ? v4367 : v4353);
            uint v4369 = (v4347 ? 3u : v4366);
            uint v4370 = (v4363 ? v4369 : v4355);
            uint _t1253 = v4370;
            uint _t1254 = v4368;
            v4373 = _t1253;
            v4374 = _t1254;
        }
        uint v4375 = (v4080 >> 3u);
        v4376 = (8u & v4080);
        uint v4377 = (1u & v4375);
        bool v4378 = (1u == v4377);
        v4379 = asfloat(v4024);
        v4380 = (0.0f < v4379);
        v4381 = asfloat(v4031);
        v4382 = (0.0f < v4381);
        v4383 = asfloat(v4038);
        v4384 = (0.0f < v4383);
        bool v4385 = (4294967295u == v4374);
        bool v4386 = (v4380 && v4378);
        bool v4387 = (v4382 ? v4378 : v4386);
        bool v4388 = (v4384 ? v4378 : v4387);
        bool v4389 = (v4385 && v4388);
        uint v4390 = (v4389 ? 1u : v4373);
        v4391 = (v4378 ? v4390 : v4373);
        uint v4392 = (12u & v4080);
        bool v4393 = (12u == v4392);
        if (v4393)
        {
            float v4398 = (25.0f * v4381);
            float v4401 = (25.0f * v4379);
            float v4404 = (25.0f * v4383);
            v4405 = asfloat(v4066);
            float v4410 = (v4398 * v4405);
            v4411 = saturate(v4410);
            v4412 = asfloat(v4059);
            float v4417 = (v4401 * v4412);
            v4418 = saturate(v4417);
            v4419 = asfloat(v4073);
            float v4424 = (v4404 * v4419);
            v4425 = saturate(v4424);
            if (v4316)
            {
                float v4430 = (0.715399981f * v4411);
                float v4431 = mad(0.212500006f, v4418, v4430);
                float v4432 = mad(0.0720999986f, v4425, v4431);
                float v4433 = (v4432 - v4418);
                float v4434 = (v4432 - v4411);
                float v4435 = (v4432 - v4425);
                uint v4439 = (v244 + 320u);
                float4 v4440 = float4(asfloat(h_ByteAddressBuffer(v234).Load(v4439)), 0.0f, 0.0f, 0.0f);
                float v4441 = v4440.x;
                float v4442 = WaveReadLaneFirst(v4441);
                float v4443 = mad(v4442, v4433, v4418);
                float v4444 = mad(v4442, v4434, v4411);
                float v4445 = mad(v4442, v4435, v4425);
                float _t1255 = v4445;
                float _t1256 = v4444;
                float _t1257 = v4443;
                v4447 = _t1255;
                v4448 = _t1256;
                v4449 = _t1257;
            }
            else
            {
                float _t1258 = v4425;
                float _t1259 = v4411;
                float _t1260 = v4418;
                v4447 = _t1258;
                v4448 = _t1259;
                v4449 = _t1260;
            }
            uint v4450 = (9248u & v4080);
            bool v4451 = (32u == v4450);
            float v4458 = max(v4379, v4381);
            float v4466 = max(v4458, v4383);
            float v4469 = (33.3333359f * v4466);
            float v4470 = saturate(v4469);
            float v4471 = (v4470 * v4470);
            float v4472 = (-2.0f * v4470);
            float v4473 = (v4472 + 3.0f);
            float v4474 = (v4471 * v3628);
            bool v4475 = (v4471 == 0.0f);
            bool v4476 = (v4475 || v3979);
            float v4477 = (v4476 ? 0.0f : v4474);
            float v4478 = (v4477 * v4473);
            bool v4479 = (v4477 == 0.0f);
            bool v4480 = (v4473 == 0.0f);
            bool v4481 = (v4479 || v4480);
            float v4482 = (v4481 ? 0.0f : v4478);
            float v4483 = (v4451 ? v4482 : v3628);
            float v4484 = (v4449 - v4412);
            float v4485 = (v4448 - v4405);
            float v4486 = (v4447 - v4419);
            float v4487 = mad(v4483, v4484, v4412);
            uint v4488 = asuint(v4487);
            float v4489 = mad(v4483, v4485, v4405);
            uint v4490 = asuint(v4489);
            float v4491 = mad(v4483, v4486, v4419);
            uint v4492 = asuint(v4491);
            uint _t1261 = v4488;
            uint _t1262 = v4490;
            uint _t1263 = v4492;
            v4494 = _t1261;
            v4495 = _t1262;
            v4496 = _t1263;
        }
        else
        {
            uint _t1264 = v4059;
            uint _t1265 = v4066;
            uint _t1266 = v4073;
            v4494 = _t1264;
            v4495 = _t1265;
            v4496 = _t1266;
        }
        if (v4223)
        {
            uint _t1267 = v4494;
            uint _t1268 = v4495;
            uint _t1269 = v4496;
            v4552 = _t1267;
            v4553 = _t1268;
            v4554 = _t1269;
        }
        else
        {
            float v4498 = sqrt(v4045);
            float v4499 = asfloat(v4494);
            float v4500 = sqrt(v4499);
            float v4501 = (1.0f - v4498);
            float v4502 = (1.0f + v4498);
            float v4503 = asfloat(v4495);
            float v4504 = sqrt(v4503);
            float v4505 = (1.0f / v4501);
            float v4506 = asfloat(v4496);
            float v4507 = sqrt(v4506);
            float v4508 = (asfloat(0x80000000u) - v4502);
            float v4509 = mad(v4508, v4505, 1.0f);
            float v4510 = mad(v4502, v4505, 1.0f);
            float v4511 = mad(v4510, v4500, v4509);
            float v4512 = mad(v4509, v4500, v4510);
            float v4513 = mad(v4504, v4510, v4509);
            float v4514 = mad(v4504, v4509, v4510);
            float v4515 = mad(v4507, v4510, v4509);
            float v4516 = mad(v4507, v4509, v4510);
            float v4517 = (1.0f / v4512);
            float v4518 = (1.0f / v4516);
            float v4519 = (1.0f / v4514);
            float v4520 = (v4511 * v4517);
            bool v4521 = (v4511 == 0.0f);
            bool v4522 = (v4517 == 0.0f);
            bool v4523 = (v4521 || v4522);
            float v4524 = (v4523 ? 0.0f : v4520);
            float v4525 = saturate(v4524);
            float v4526 = (v4515 * v4518);
            bool v4527 = (v4515 == 0.0f);
            bool v4528 = (v4518 == 0.0f);
            bool v4529 = (v4527 || v4528);
            float v4530 = (v4529 ? 0.0f : v4526);
            float v4531 = saturate(v4530);
            float v4532 = (asfloat(0x80000000u) - v4499);
            float v4533 = mad(v4525, v4525, v4532);
            float v4534 = (v4513 * v4519);
            bool v4535 = (v4513 == 0.0f);
            bool v4536 = (v4519 == 0.0f);
            bool v4537 = (v4535 || v4536);
            float v4538 = (v4537 ? 0.0f : v4534);
            float v4539 = saturate(v4538);
            float v4540 = (asfloat(0x80000000u) - v4506);
            float v4541 = mad(v4531, v4531, v4540);
            float v4542 = mad(v4533, v4235, v4499);
            uint v4543 = asuint(v4542);
            float v4544 = (asfloat(0x80000000u) - v4503);
            float v4545 = mad(v4539, v4539, v4544);
            float v4546 = mad(v4541, v4235, v4506);
            uint v4547 = asuint(v4546);
            float v4548 = mad(v4545, v4235, v4503);
            uint v4549 = asuint(v4548);
            uint _t1270 = v4543;
            uint _t1271 = v4549;
            uint _t1272 = v4547;
            v4552 = _t1270;
            v4553 = _t1271;
            v4554 = _t1272;
        }
        v4555 = (128u & v4080);
        v4556 = (0u == v4555);
        bool v4557 = (!(0.0f < v4012));
        bool v4558 = (v4556 ? v4557 : true);
        if (v4558)
        {
            uint _t1273 = v4552;
            uint _t1274 = v4553;
            uint _t1275 = v4554;
            v4628 = _t1273;
            v4629 = _t1274;
            v4630 = _t1275;
        }
        else
        {
            float v4560 = asfloat(v4552);
            float v4561 = sqrt(v4560);
            float v4562 = asfloat(v4553);
            float v4563 = sqrt(v4562);
            float v4564 = asfloat(v4554);
            float v4565 = sqrt(v4564);
            float v4566 = mad(-0.330000043f, v4561, 2.32999992f);
            float v4567 = mad(-0.330000043f, v4563, 2.32999992f);
            float v4568 = (1.0f / v4566);
            float v4569 = mad(-0.330000043f, v4565, 2.32999992f);
            float v4570 = (1.0f / v4567);
            float v4571 = mad(2.32999992f, v4561, -0.330000043f);
            float v4572 = mad(2.32999992f, v4563, -0.330000043f);
            float v4573 = (1.0f / v4569);
            float v4574 = mad(2.32999992f, v4565, -0.330000043f);
            float v4575 = (v4571 * v4568);
            bool v4576 = (v4571 == 0.0f);
            bool v4577 = (v4568 == 0.0f);
            bool v4578 = (v4576 || v4577);
            float v4579 = (v4578 ? 0.0f : v4575);
            float v4580 = saturate(v4579);
            float v4581 = (v4572 * v4570);
            bool v4582 = (v4572 == 0.0f);
            bool v4583 = (v4570 == 0.0f);
            bool v4584 = (v4582 || v4583);
            float v4585 = (v4584 ? 0.0f : v4581);
            float v4586 = saturate(v4585);
            float v4587 = (asfloat(0x80000000u) - v4560);
            float v4588 = mad(v4580, v4580, v4587);
            float v4589 = (v4574 * v4573);
            bool v4590 = (v4574 == 0.0f);
            bool v4591 = (v4573 == 0.0f);
            bool v4592 = (v4590 || v4591);
            float v4593 = (v4592 ? 0.0f : v4589);
            float v4594 = saturate(v4593);
            float v4595 = (asfloat(0x80000000u) - v4562);
            float v4596 = mad(v4586, v4586, v4595);
            float v4597 = (asfloat(0x80000000u) - v4564);
            float v4598 = mad(v4594, v4594, v4597);
            float v4599 = mad(v4588, v4012, v4560);
            uint v4600 = asuint(v4599);
            uint v4601 = (v4223 ? v4600 : v4552);
            float v4602 = mad(v4596, v4012, v4562);
            uint v4603 = asuint(v4602);
            uint v4604 = (v4223 ? v4603 : v4553);
            float v4605 = mad(v4598, v4012, v4564);
            uint v4606 = asuint(v4605);
            uint v4607 = (v4223 ? v4606 : v4554);
            bool v4608 = (0u != v4222);
            float v4609 = (1.0f - v4235);
            float v4610 = (v4012 * v4609);
            bool v4611 = (v4609 == 0.0f);
            bool v4612 = (v4342 || v4611);
            float v4613 = (v4612 ? 0.0f : v4610);
            float v4614 = asfloat(v4601);
            float v4615 = mad(v4588, v4613, v4614);
            uint v4616 = asuint(v4615);
            uint v4617 = (v4608 ? v4616 : v4601);
            float v4618 = asfloat(v4604);
            float v4619 = mad(v4596, v4613, v4618);
            uint v4620 = asuint(v4619);
            uint v4621 = (v4608 ? v4620 : v4604);
            float v4622 = asfloat(v4607);
            float v4623 = mad(v4598, v4613, v4622);
            uint v4624 = asuint(v4623);
            uint v4625 = (v4608 ? v4624 : v4607);
            uint _t1276 = v4617;
            uint _t1277 = v4621;
            uint _t1278 = v4625;
            v4628 = _t1276;
            v4629 = _t1277;
            v4630 = _t1278;
        }
        bool v4631 = (0.0f < v1216);
        v4632 = (0u != v4555);
        bool v4633 = (v4631 ? v4632 : true);
        if (v4633)
        {
            uint _t1279 = v4628;
            uint _t1280 = v4629;
            uint _t1281 = v4630;
            v4690 = _t1279;
            v4691 = _t1280;
            v4692 = _t1281;
        }
        else
        {
            float v4635 = asfloat(v4628);
            float v4636 = sqrt(v4635);
            float v4637 = asfloat(v4629);
            float v4638 = sqrt(v4637);
            float v4639 = asfloat(v4630);
            float v4640 = sqrt(v4639);
            float v4641 = mad(-0.330000043f, v4636, 2.32999992f);
            float v4642 = mad(-0.330000043f, v4638, 2.32999992f);
            float v4643 = (1.0f / v4641);
            float v4644 = mad(-0.330000043f, v4640, 2.32999992f);
            float v4645 = (1.0f / v4642);
            float v4646 = mad(2.32999992f, v4636, -0.330000043f);
            float v4647 = mad(2.32999992f, v4638, -0.330000043f);
            float v4648 = (1.0f / v4644);
            float v4649 = mad(2.32999992f, v4640, -0.330000043f);
            float v4650 = (v4646 * v4643);
            bool v4651 = (v4646 == 0.0f);
            bool v4652 = (v4643 == 0.0f);
            bool v4653 = (v4651 || v4652);
            float v4654 = (v4653 ? 0.0f : v4650);
            float v4655 = saturate(v4654);
            float v4656 = (v4647 * v4645);
            bool v4657 = (v4647 == 0.0f);
            bool v4658 = (v4645 == 0.0f);
            bool v4659 = (v4657 || v4658);
            float v4660 = (v4659 ? 0.0f : v4656);
            float v4661 = saturate(v4660);
            float v4662 = (v4655 * v4655);
            float v4663 = (v4649 * v4648);
            bool v4664 = (v4649 == 0.0f);
            bool v4665 = (v4648 == 0.0f);
            bool v4666 = (v4664 || v4665);
            float v4667 = (v4666 ? 0.0f : v4663);
            float v4668 = saturate(v4667);
            float v4669 = (v4661 * v4661);
            float v4670 = (v4668 * v4668);
            bool v4671 = (0u != v4222);
            float v4672 = (1.0f - v4235);
            float v4673 = (v4670 - v4639);
            uint v4674 = asuint(v4670);
            float v4675 = (v4669 - v4637);
            uint v4676 = asuint(v4669);
            float v4677 = (v4662 - v4635);
            uint v4678 = asuint(v4662);
            float v4679 = mad(v4673, v4672, v4639);
            uint v4680 = asuint(v4679);
            float v4681 = mad(v4675, v4672, v4637);
            uint v4682 = asuint(v4681);
            float v4683 = mad(v4677, v4672, v4635);
            uint v4684 = asuint(v4683);
            uint v4685 = (v4671 ? v4680 : v4674);
            uint v4686 = (v4671 ? v4682 : v4676);
            uint v4687 = (v4671 ? v4684 : v4678);
            uint _t1282 = v4687;
            uint _t1283 = v4686;
            uint _t1284 = v4685;
            v4690 = _t1282;
            v4691 = _t1283;
            v4692 = _t1284;
        }
        uint v4693 = (v4080 >> 13u);
        uint v4694 = (v58 << 1u);
        uint v4695 = (v60 << 2u);
        uint v4696 = (1u & v4693);
        uint v4697 = (2u & v4694);
        bool v4698 = (1u == v4696);
        v4699 = (v4698 ? v4083 : v4238);
        uint v4700 = (v4695 & 4u);
        uint v4701 = (v4700 | v4697);
        uint v4702 = (v4080 >> 6u);
        uint v4703 = (3u & v788);
        uint v4704 = (2u & v4702);
        bool v4705 = (1u == v4703);
        uint v4706 = (v4242 | v4704);
        uint v4707 = (v4705 ? 1u : 0u);
        uint v4708 = (v102 ? v4707 : 0u);
        uint v4709 = (1u ^ v4706);
        uint v4710 = (v4701 & 31u);
        uint v4711 = (v4709 << v4710);
        uint v4712 = (v102 ? v4711 : 0u);
        uint v4713 = WaveGetLaneIndex();
        uint v4714 = (v4713 & 3u);
        uint v4715 = (v4714 << 1u);
        uint v4716 = (177u >> v4715);
        uint v4717 = (v4716 & 3u);
        uint v4718 = (v4713 & 4294967292u);
        uint v4719 = (v4718 | v4717);
        uint v4720 = WaveReadLaneAt(v4708, v4719);
        uint v4721 = WaveReadLaneAt(v4712, v4719);
        uint v4722 = (v4720 | v4708);
        uint v4723 = (78u >> v4715);
        uint v4724 = (v4723 & 3u);
        uint v4725 = (v4718 | v4724);
        uint v4726 = WaveReadLaneAt(v4722, v4725);
        uint v4727 = (v4722 | v4726);
        v4728 = (v4721 | v4712);
        bool v4729 = (0u != v4727);
        v4730 = WaveReadLaneAt(v4728, v4725);
        bool v4731 = (0u != v4701);
        bool v4732 = (v4729 ? v4731 : true);
        if (!(v4732))
        {
            uint v4734 = (v4728 | v4730);
            uint v4735 = (v60 >> 1u);
            uint v4736 = (v58 >> 1u);
            uint v4737 = (v17 + 32u);
            uint v4738 = (v4737 >> 5u);
            uint v4739 = (v4738 << 2u);
            uint v4740 = v4739;
            float4 v4741 = float4(asfloat(sr252.Load(v4740)), 0.0f, 0.0f, 0.0f);
            float v4742 = v4741.x;
            float v4743 = WaveReadLaneFirst(v4742);
            uint v4744 = asuint(v4743);
            uint v4745 = min(v4744, NULL_SLOT);
            h_RWTexture2D_uint4(v4745)[uint2(v4736, v4735)] = uint4(v4734, v4734, v4734, v4734);
        }
        if (!(v553))
        {
            uint v4750 = (v4080 >> 2u);
            v4751 = (0u == v4391);
            uint v4752 = (1u & v4750);
            v4753 = (1u == v4752);
            v4754 = (0u != v4391);
            if (v4754)
            {
                bool v4757 = (1u != v4391);
                if (v4757)
                {
                    bool v4760 = (2u != v4391);
                    bool v4761 = (3u == v4391);
                    uint v4762 = (v4761 ? v4306 : v4699);
                    uint v4763 = (v4760 ? v4762 : v4233);
                    float v4764 = (v4761 ? v3623 : v3780);
                    float v4765 = (v4760 ? v4764 : v3620);
                    uint v4766 = (v4761 ? v3622 : v3781);
                    uint v4767 = (v4760 ? v4766 : v3619);
                    uint v4768 = (v4761 ? v3624 : v3779);
                    uint v4769 = (v4760 ? v4768 : v3621);
                    uint _t1285 = v4767;
                    uint _t1286 = v4769;
                    float _t1287 = v4765;
                    uint _t1288 = v4763;
                    v4771 = _t1285;
                    v4772 = _t1286;
                    v4773 = _t1287;
                    v4774 = _t1288;
                }
                else
                {
                    uint _t1289 = v3781;
                    uint _t1290 = v3779;
                    float _t1291 = v3780;
                    uint _t1292 = v4220;
                    v4771 = _t1289;
                    v4772 = _t1290;
                    v4773 = _t1291;
                    v4774 = _t1292;
                }
                uint _t1293 = v4771;
                uint _t1294 = v4772;
                float _t1295 = v4773;
                uint _t1296 = v4774;
                v4776 = _t1293;
                v4777 = _t1294;
                v4778 = _t1295;
                v4779 = _t1296;
            }
            else
            {
                uint _t1297 = v3781;
                uint _t1298 = v3779;
                float _t1299 = v3780;
                uint _t1300 = v4699;
                v4776 = _t1297;
                v4777 = _t1298;
                v4778 = _t1299;
                v4779 = _t1300;
            }
            float v4780 = asfloat(v4779);
            float v4781 = (v3805 + v4780);
            v4782 = saturate(v4781);
            bool v4783 = (0.5f > v3962);
            v4784 = (3u == v4391);
            bool v4785 = (v4784 && v4783);
            float v4786 = (0.100000001f + v4782);
            float v4789 = (0.909090877f * v4786);
            float v4790 = saturate(v4789);
            uint v4791 = (v700 + 736u);
            uint v4792 = min(v4791, 2147483584u);
            float4 v4793 = asfloat(h_ByteAddressBuffer(v701).Load4(v4792));
            float v4794 = v4793.x;
            float v4795 = WaveReadLaneFirst(v4794);
            float v4796 = v4793.y;
            float v4797 = WaveReadLaneFirst(v4796);
            float v4798 = v4793.z;
            float v4799 = WaveReadLaneFirst(v4798);
            float v4800 = v4793.w;
            v4801 = WaveReadLaneFirst(v4800);
            v4802 = (v4345 ? v4799 : v4795);
            v4803 = (v4785 ? v4790 : v4782);
            float v4804 = (v4345 ? v4801 : v4797);
            float v4805 = mad(v4802, v4803, v4804);
            v4806 = saturate(v4805);
            if (v4784)
            {
                uint v4809 = (v700 + 192u);
                uint v4810 = min(v4809, 2147483584u);
                float4 v4811 = asfloat(h_ByteAddressBuffer(v701).Load4(v4810));
                float v4812 = v4811.x;
                float v4813 = WaveReadLaneFirst(v4812);
                uint v4814 = asuint(v4813);
                float v4815 = v4811.y;
                float v4816 = WaveReadLaneFirst(v4815);
                float v4817 = v4811.z;
                float v4818 = WaveReadLaneFirst(v4817);
                float v4819 = v4811.w;
                float v4820 = WaveReadLaneFirst(v4819);
                float _t1301 = v4820;
                float _t1302 = v4818;
                float _t1303 = v4816;
                uint _t1304 = v4814;
                v4822 = _t1301;
                v4823 = _t1302;
                v4824 = _t1303;
                v4825 = _t1304;
            }
            else
            {
                float _t1305 = v4801;
                float _t1306 = v4802;
                float _t1307 = v3623;
                uint _t1308 = v3624;
                v4822 = _t1305;
                v4823 = _t1306;
                v4824 = _t1307;
                v4825 = _t1308;
            }
            if (v4784)
            {
                float _t1309 = v4822;
                float _t1310 = v4823;
                float _t1311 = v4824;
                uint _t1312 = v4825;
                v4841 = _t1309;
                v4842 = _t1310;
                v4843 = _t1311;
                v4844 = _t1312;
            }
            else
            {
                uint v4827 = (v700 + 304u);
                uint v4828 = min(v4827, 2147483584u);
                float4 v4829 = asfloat(h_ByteAddressBuffer(v701).Load4(v4828));
                float v4830 = v4829.x;
                float v4831 = WaveReadLaneFirst(v4830);
                uint v4832 = asuint(v4831);
                float v4833 = v4829.y;
                float v4834 = WaveReadLaneFirst(v4833);
                float v4835 = v4829.z;
                float v4836 = WaveReadLaneFirst(v4835);
                float v4837 = v4829.w;
                float v4838 = WaveReadLaneFirst(v4837);
                float _t1313 = v4838;
                float _t1314 = v4836;
                float _t1315 = v4834;
                uint _t1316 = v4832;
                v4841 = _t1313;
                v4842 = _t1314;
                v4843 = _t1315;
                v4844 = _t1316;
            }
            uint v4845 = (v700 + 496u);
            uint v4846 = min(v4845, 2147483584u);
            float4 v4847 = asfloat(h_ByteAddressBuffer(v701).Load4(v4846));
            float v4848 = v4847.w;
            float v4849 = WaveReadLaneFirst(v4848);
            uint v4850 = asuint(v4849);
            bool v4851 = (v4850 == 0u);
            if (v4851)
            {
                v6219 = 4294967295u;
            }
            else
            {
                bool v4853 = (0u == v4241);
                if (v4853)
                {
                    bool v4856 = (1u == v4391);
                    bool v4857 = (v4856 || v4632);
                    if (v4857)
                    {
                        v6216 = 4294967295u;
                    }
                    else
                    {
                        uint v4859 = (v700 + 688u);
                        uint v4860 = min(v4859, 2147483584u);
                        float4 v4861 = asfloat(h_ByteAddressBuffer(v701).Load4(v4860));
                        float v4862 = v4861.z;
                        float v4863 = WaveReadLaneFirst(v4862);
                        uint v4864 = asuint(v4863);
                        bool v4865 = (v4864 == 0u);
                        uint _t1317;
                        if (v4865) {
                            _t1317 = 5767u;
                        } else {
                            _t1317 = 4866u;
                        }
                        if (_t1317 == 4866u)
                        {
                            bool v4867 = (3u != v3807);
                            uint v4868 = (v4080 >> 4u);
                            bool v4869 = (4u == v3807);
                            uint v4870 = (1u & v4868);
                            bool v4871 = (1u == v4870);
                            bool v4872 = (0.0f < v4803);
                            bool v4873 = (v4871 && v4869);
                            bool v4874 = (v4872 && v4873);
                            uint v4875 = (v4874 ? 4294967295u : 0u);
                            uint v4876 = (v4867 ? v4875 : 4294967295u);
                            bool v4877 = (4294967295u == v4876);
                            if (v4877) {
                                _t1317 = 5766u;
                            } else {
                                _t1317 = 4878u;
                            }
                        }
                        if (_t1317 == 4878u)
                        {
                            if (v496) {
                                _t1317 = 4880u;
                            } else {
                                _t1317 = 4879u;
                            }
                        }
                        if (_t1317 == 4879u)
                        {
                            float _t1318 = v683;
                            float _t1319 = v682;
                            float _t1320 = v73;
                            float _t1321 = v906;
                            uint _t1322 = v685;
                            uint _t1323 = v687;
                            float _t1324 = v4841;
                            float _t1325 = v4842;
                            uint _t1326 = v3807;
                            uint _t1327 = 4294967295u;
                            v5355 = _t1318;
                            v5356 = _t1319;
                            v5357 = _t1320;
                            v5358 = _t1321;
                            v5359 = _t1322;
                            v5360 = _t1323;
                            v5361 = _t1324;
                            v5362 = _t1325;
                            v5363 = _t1326;
                            v5364 = _t1327;
                            _t1317 = 5354u;
                        }
                        if (_t1317 == 4880u)
                        {
                            uint v4881 = (v25 + 4064u);
                            uint v4882 = (v4881 >> 5u);
                            uint v4883 = (v4882 << 2u);
                            uint v4884 = v4883;
                            float4 v4885 = float4(asfloat(sr252.Load(v4884)), 0.0f, 0.0f, 0.0f);
                            float v4886 = v4885.x;
                            float v4887 = WaveReadLaneFirst(v4886);
                            uint v4888 = asuint(v4887);
                            uint v4889 = min(v4888, NULL_SLOT);
                            uint4 v4892 = h_Texture2D_uint4(v4889).Load(int3(int(v476), int(v477), int(0u)));
                            uint v4893 = v4892.x;
                            uint v4894 = (v4893 & v494);
                            bool v4895 = (0u != v4894);
                            if (v4895) {
                                _t1317 = 4897u;
                            } else {
                                _t1317 = 4896u;
                            }
                        }
                        if (_t1317 == 4896u)
                        {
                            float _t1328 = v683;
                            float _t1329 = v682;
                            float _t1330 = v73;
                            float _t1331 = v906;
                            uint _t1332 = v685;
                            uint _t1333 = v687;
                            float _t1334 = v4841;
                            float _t1335 = v4842;
                            uint _t1336 = v3807;
                            uint _t1337 = 4294967295u;
                            v5344 = _t1328;
                            v5345 = _t1329;
                            v5346 = _t1330;
                            v5347 = _t1331;
                            v5348 = _t1332;
                            v5349 = _t1333;
                            v5350 = _t1334;
                            v5351 = _t1335;
                            v5352 = _t1336;
                            v5353 = _t1337;
                            _t1317 = 5343u;
                        }
                        if (_t1317 == 4897u)
                        {
                            v4898 = (6u == v3807);
                            if (v4898) {
                                _t1317 = 4900u;
                            } else {
                                _t1317 = 4899u;
                            }
                        }
                        if (_t1317 == 4899u)
                        {
                            float _t1338 = v73;
                            uint _t1339 = v685;
                            uint _t1340 = v687;
                            uint _t1341 = v3807;
                            uint _t1342 = 4294967295u;
                            v5275 = _t1338;
                            v5276 = _t1339;
                            v5277 = _t1340;
                            v5278 = _t1341;
                            v5279 = _t1342;
                            _t1317 = 5274u;
                        }
                        if (_t1317 == 4900u)
                        {
                            uint v4904 = (v450 + 524u);
                            float3 _cl7 = asfloat(h_ByteAddressBuffer(v440).Load3(v4904));
                            float v4906 = _cl7.x;
                            float v4907 = WaveReadLaneFirst(v4906);
                            float v4913 = _cl7.y;
                            float v4914 = WaveReadLaneFirst(v4913);
                            float v4920 = _cl7.z;
                            float v4921 = WaveReadLaneFirst(v4920);
                            uint v4925 = (v450 + 540u);
                            float4 v4926 = float4(asfloat(h_ByteAddressBuffer(v440).Load(v4925)), 0.0f, 0.0f, 0.0f);
                            float v4927 = v4926.x;
                            float v4928 = WaveReadLaneFirst(v4927);
                            uint v4932 = (v593 + 56u);
                            float4 v4933 = float4(asfloat(h_ByteAddressBuffer(v583).Load(v4932)), 0.0f, 0.0f, 0.0f);
                            float v4934 = v4933.x;
                            float v4935 = WaveReadLaneFirst(v4934);
                            float v4936 = (v4935 - v663);
                            float v4937 = mad(v4936, v73, v663);
                            float v4942 = (v4935 * v663);
                            float v4943 = (1.0f / v4937);
                            float v4944 = (v4942 * v4943);
                            bool v4945 = (v4942 == 0.0f);
                            bool v4946 = (v4943 == 0.0f);
                            bool v4947 = (v4945 || v4946);
                            float v4948 = (v4947 ? 0.0f : v4944);
                            float v4949 = (v719 * v4948);
                            bool v4950 = (v4948 == 0.0f);
                            bool v4951 = (v3836 || v4950);
                            v4952 = (v4951 ? 0.0f : v4949);
                            float v4953 = mad(v628, v714, v635);
                            float v4954 = mad(v649, v714, v656);
                            float v4955 = mad(v621, v715, v4953);
                            float v4956 = mad(v642, v715, v4954);
                            uint v4960 = (v450 + 756u);
                            float4 _cl8 = asfloat(h_ByteAddressBuffer(v440).Load4(v4960));
                            float v4962 = _cl8.x;
                            float v4963 = WaveReadLaneFirst(v4962);
                            float v4969 = _cl8.y;
                            float v4970 = WaveReadLaneFirst(v4969);
                            float v4976 = _cl8.z;
                            float v4977 = WaveReadLaneFirst(v4976);
                            float v4983 = _cl8.w;
                            float v4984 = WaveReadLaneFirst(v4983);
                            float v4985 = (v4955 * v4948);
                            bool v4986 = (v4955 == 0.0f);
                            bool v4987 = (v4986 || v4950);
                            v4988 = (v4987 ? 0.0f : v4985);
                            float v4989 = (v4956 * v4948);
                            bool v4990 = (v4956 == 0.0f);
                            bool v4991 = (v4990 || v4950);
                            v4992 = (v4991 ? 0.0f : v4989);
                            float v4993 = mad(v4992, v4921, v4928);
                            float v4994 = mad(v4914, v4988, v4993);
                            float v4995 = mad(v4907, v4952, v4994);
                            v4996 = abs(v4995);
                            v4997 = (0.100000001f >= v4996);
                            float v4998 = mad(v4977, v4992, v4984);
                            float v4999 = mad(v4970, v4988, v4998);
                            float v5000 = mad(v4963, v4952, v4999);
                            bool v5001 = (0.0f < v5000);
                            if (v5001) {
                                _t1317 = 5003u;
                            } else {
                                _t1317 = 5002u;
                            }
                        }
                        if (_t1317 == 5002u)
                        {
                            v5038 = 0u;
                            _t1317 = 5037u;
                        }
                        if (_t1317 == 5003u)
                        {
                            uint v5007 = (v450 + 772u);
                            float4 _cl9 = asfloat(h_ByteAddressBuffer(v440).Load4(v5007));
                            float v5009 = _cl9.x;
                            float v5010 = WaveReadLaneFirst(v5009);
                            float v5016 = _cl9.y;
                            float v5017 = WaveReadLaneFirst(v5016);
                            float v5023 = _cl9.z;
                            float v5024 = WaveReadLaneFirst(v5023);
                            float v5030 = _cl9.w;
                            float v5031 = WaveReadLaneFirst(v5030);
                            float v5032 = mad(v5024, v4992, v5031);
                            float v5033 = mad(v5017, v4988, v5032);
                            float v5034 = mad(v5010, v4952, v5033);
                            bool v5035 = (0.0f < v5034);
                            uint v5036 = (v5035 ? 4294967295u : 0u);
                            v5038 = v5036;
                            _t1317 = 5037u;
                        }
                        if (_t1317 == 5037u)
                        {
                            bool v5039 = (4294967295u == v5038);
                            if (v5039) {
                                _t1317 = 5041u;
                            } else {
                                _t1317 = 5040u;
                            }
                        }
                        if (_t1317 == 5040u)
                        {
                            v5076 = 0u;
                            _t1317 = 5075u;
                        }
                        if (_t1317 == 5041u)
                        {
                            uint v5045 = (v450 + 788u);
                            float4 _cl10 = asfloat(h_ByteAddressBuffer(v440).Load4(v5045));
                            float v5047 = _cl10.x;
                            float v5048 = WaveReadLaneFirst(v5047);
                            float v5054 = _cl10.y;
                            float v5055 = WaveReadLaneFirst(v5054);
                            float v5061 = _cl10.z;
                            float v5062 = WaveReadLaneFirst(v5061);
                            float v5068 = _cl10.w;
                            float v5069 = WaveReadLaneFirst(v5068);
                            float v5070 = mad(v5062, v4992, v5069);
                            float v5071 = mad(v5055, v4988, v5070);
                            float v5072 = mad(v5048, v4952, v5071);
                            bool v5073 = (0.0f < v5072);
                            uint v5074 = (v5073 ? 4294967295u : 0u);
                            v5076 = v5074;
                            _t1317 = 5075u;
                        }
                        if (_t1317 == 5075u)
                        {
                            bool v5077 = (4294967295u == v5076);
                            if (v5077) {
                                _t1317 = 5079u;
                            } else {
                                _t1317 = 5078u;
                            }
                        }
                        if (_t1317 == 5078u)
                        {
                            v5114 = 0u;
                            _t1317 = 5113u;
                        }
                        if (_t1317 == 5079u)
                        {
                            uint v5083 = (v450 + 804u);
                            float4 _cl11 = asfloat(h_ByteAddressBuffer(v440).Load4(v5083));
                            float v5085 = _cl11.x;
                            float v5086 = WaveReadLaneFirst(v5085);
                            float v5092 = _cl11.y;
                            float v5093 = WaveReadLaneFirst(v5092);
                            float v5099 = _cl11.z;
                            float v5100 = WaveReadLaneFirst(v5099);
                            float v5106 = _cl11.w;
                            float v5107 = WaveReadLaneFirst(v5106);
                            float v5108 = mad(v5100, v4992, v5107);
                            float v5109 = mad(v5093, v4988, v5108);
                            float v5110 = mad(v5086, v4952, v5109);
                            bool v5111 = (0.0f < v5110);
                            uint v5112 = (v5111 ? 4294967295u : 0u);
                            v5114 = v5112;
                            _t1317 = 5113u;
                        }
                        if (_t1317 == 5113u)
                        {
                            v5115 = (4294967295u == v5114);
                            bool v5116 = (!(0.100000001f >= v4996));
                            v5117 = (v5115 ? v5116 : true);
                            if (v5117) {
                                _t1317 = 5195u;
                            } else {
                                _t1317 = 5118u;
                            }
                        }
                        if (_t1317 == 5118u)
                        {
                            uint v5122 = (v450 + 352u);
                            float4 v5123 = float4(asfloat(h_ByteAddressBuffer(v440).Load(v5122)), 0.0f, 0.0f, 0.0f);
                            float v5124 = v5123.x;
                            float v5125 = WaveReadLaneFirst(v5124);
                            bool v5126 = (v5125 < 1.0f);
                            bool v5127 = (v5125 > 1.0f);
                            bool v5128 = (v5126 || v5127);
                            if (v5128) {
                                _t1317 = 5130u;
                            } else {
                                _t1317 = 5129u;
                            }
                        }
                        if (_t1317 == 5129u)
                        {
                            float _t1343 = v4952;
                            uint _t1344 = v5076;
                            uint _t1345 = v5114;
                            uint _t1346 = v5038;
                            uint _t1347 = 4294967295u;
                            v5197 = _t1343;
                            v5198 = _t1344;
                            v5199 = _t1345;
                            v5200 = _t1346;
                            v5201 = _t1347;
                            _t1317 = 5196u;
                        }
                        if (_t1317 == 5130u)
                        {
                            uint v5131 = (v700 + 256u);
                            uint v5132 = min(v5131, 2147483584u);
                            float4 v5133 = asfloat(h_ByteAddressBuffer(v701).Load4(v5132));
                            float v5134 = v5133.x;
                            float v5135 = WaveReadLaneFirst(v5134);
                            float v5136 = v5133.y;
                            float v5137 = WaveReadLaneFirst(v5136);
                            float v5138 = v5133.z;
                            float v5139 = WaveReadLaneFirst(v5138);
                            float v5140 = v5133.w;
                            float v5141 = WaveReadLaneFirst(v5140);
                            uint v5142 = asuint(v5141);
                            uint v5143 = (v709 & 7u);
                            float v5144 = asfloat(v4776);
                            float v5145 = (v3834 * v5144);
                            bool v5146 = (v3834 == 0.0f);
                            bool v5147 = (v5144 == 0.0f);
                            bool v5148 = (v5146 || v5147);
                            float v5149 = (v5148 ? 0.0f : v5145);
                            uint v5150 = (v5143 + 4u);
                            uint v5151 = (v5150 & 255u);
                            float v5152 = float(v5151);
                            float v5153 = mad(v3838, v4778, v5149);
                            float v5154 = asfloat(v4844);
                            float v5155 = (v5154 - v4842);
                            uint v5156 = asuint(v5155);
                            float v5157 = mad(5.58823776f, v5152, v682);
                            float v5158 = mad(5.58823776f, v5152, v683);
                            float v5159 = asfloat(v4777);
                            float v5160 = mad(v3830, v5159, v5153);
                            float v5161 = (v4843 - v4841);
                            float v5164 = (0.00583714992f * v5157);
                            float v5165 = mad(v5155, v906, v4842);
                            uint v5166 = asuint(v5165);
                            float v5167 = (v5160 + v4803);
                            float v5168 = mad(v5161, v906, v4841);
                            float v5169 = mad(0.0671105608f, v5158, v5164);
                            float v5170 = mad(v5167, v5165, v5168);
                            float v5171 = saturate(v5170);
                            float v5172 = frac(v5169);
                            bool v5173 = (v5172 >= 1.0f);
                            float v5174 = (v5173 ? 0.99999994f : v5172);
                            float v5177 = (52.9829178f * v5174);
                            float v5178 = (v863 ? v5135 : v5139);
                            float v5179 = (v863 ? v5137 : v5141);
                            float v5180 = mad(v5178, v4803, v5179);
                            float v5181 = saturate(v5180);
                            float v5186 = (v5171 * v4806);
                            float v5187 = frac(v5177);
                            bool v5188 = (v5187 >= 1.0f);
                            float v5189 = (v5188 ? 0.99999994f : v5187);
                            float v5190 = max(v5181, v5186);
                            bool v5191 = (v5190 > v5189);
                            bool v5192 = (v5115 && v4997);
                            bool v5193 = (v5191 && v5192);
                            uint v5194 = (v5193 ? 4294967295u : 0u);
                            float _t1348 = v5189;
                            uint _t1349 = v5142;
                            uint _t1350 = v5166;
                            uint _t1351 = v5156;
                            uint _t1352 = v5194;
                            v5197 = _t1348;
                            v5198 = _t1349;
                            v5199 = _t1350;
                            v5200 = _t1351;
                            v5201 = _t1352;
                            _t1317 = 5196u;
                        }
                        if (_t1317 == 5195u)
                        {
                            float _t1353 = v4952;
                            uint _t1354 = v5076;
                            uint _t1355 = v5114;
                            uint _t1356 = v5038;
                            uint _t1357 = 4294967295u;
                            v5197 = _t1353;
                            v5198 = _t1354;
                            v5199 = _t1355;
                            v5200 = _t1356;
                            v5201 = _t1357;
                            _t1317 = 5196u;
                        }
                        if (_t1317 == 5196u)
                        {
                            bool v5202 = (v5115 && v4997);
                            if (v5202) {
                                _t1317 = 5267u;
                            } else {
                                _t1317 = 5203u;
                            }
                        }
                        if (_t1317 == 5203u)
                        {
                            uint v5204 = (v700 + 256u);
                            uint v5205 = min(v5204, 2147483584u);
                            float4 v5206 = asfloat(h_ByteAddressBuffer(v701).Load4(v5205));
                            float v5207 = v5206.x;
                            float v5208 = WaveReadLaneFirst(v5207);
                            float v5209 = v5206.y;
                            float v5210 = WaveReadLaneFirst(v5209);
                            float v5211 = v5206.z;
                            float v5212 = WaveReadLaneFirst(v5211);
                            float v5213 = v5206.w;
                            float v5214 = WaveReadLaneFirst(v5213);
                            uint v5215 = asuint(v5214);
                            uint v5216 = (v709 & 7u);
                            float v5217 = asfloat(v4776);
                            float v5218 = (v3834 * v5217);
                            bool v5219 = (v3834 == 0.0f);
                            bool v5220 = (v5217 == 0.0f);
                            bool v5221 = (v5219 || v5220);
                            float v5222 = (v5221 ? 0.0f : v5218);
                            uint v5223 = (v5216 + 4u);
                            uint v5224 = (v5223 & 255u);
                            float v5225 = float(v5224);
                            float v5226 = mad(v3838, v4778, v5222);
                            float v5227 = asfloat(v4844);
                            float v5228 = (v5227 - v4842);
                            uint v5229 = asuint(v5228);
                            float v5230 = mad(5.58823776f, v5225, v682);
                            float v5231 = mad(5.58823776f, v5225, v683);
                            float v5232 = asfloat(v4777);
                            float v5233 = mad(v3830, v5232, v5226);
                            float v5234 = (v4843 - v4841);
                            float v5237 = (0.00583714992f * v5230);
                            float v5238 = mad(v5228, v906, v4842);
                            uint v5239 = asuint(v5238);
                            float v5240 = (v5233 + v4803);
                            float v5241 = mad(v5234, v906, v4841);
                            float v5242 = mad(0.0671105608f, v5231, v5237);
                            float v5243 = mad(v5240, v5238, v5241);
                            float v5244 = saturate(v5243);
                            float v5245 = frac(v5242);
                            bool v5246 = (v5245 >= 1.0f);
                            float v5247 = (v5246 ? 0.99999994f : v5245);
                            float v5250 = (52.9829178f * v5247);
                            float v5251 = (v863 ? v5208 : v5212);
                            float v5252 = (v863 ? v5210 : v5214);
                            float v5253 = mad(v5251, v4803, v5252);
                            float v5254 = saturate(v5253);
                            float v5259 = (v5244 * v4806);
                            float v5260 = frac(v5250);
                            bool v5261 = (v5260 >= 1.0f);
                            float v5262 = (v5261 ? 0.99999994f : v5260);
                            float v5263 = max(v5254, v5259);
                            bool v5264 = (v5263 > v5262);
                            bool v5265 = (v5264 && v5117);
                            uint v5266 = (v5265 ? 4294967295u : 0u);
                            float _t1358 = v5262;
                            uint _t1359 = v5215;
                            uint _t1360 = v5239;
                            uint _t1361 = v5229;
                            uint _t1362 = v5266;
                            v5269 = _t1358;
                            v5270 = _t1359;
                            v5271 = _t1360;
                            v5272 = _t1361;
                            v5273 = _t1362;
                            _t1317 = 5268u;
                        }
                        if (_t1317 == 5267u)
                        {
                            float _t1363 = v5197;
                            uint _t1364 = v5198;
                            uint _t1365 = v5199;
                            uint _t1366 = v5200;
                            uint _t1367 = v5201;
                            v5269 = _t1363;
                            v5270 = _t1364;
                            v5271 = _t1365;
                            v5272 = _t1366;
                            v5273 = _t1367;
                            _t1317 = 5268u;
                        }
                        if (_t1317 == 5268u)
                        {
                            float _t1368 = v5269;
                            uint _t1369 = v5270;
                            uint _t1370 = v5271;
                            uint _t1371 = v5272;
                            uint _t1372 = v5273;
                            v5275 = _t1368;
                            v5276 = _t1369;
                            v5277 = _t1370;
                            v5278 = _t1371;
                            v5279 = _t1372;
                            _t1317 = 5274u;
                        }
                        if (_t1317 == 5274u)
                        {
                            if (v4898) {
                                _t1317 = 5342u;
                            } else {
                                _t1317 = 5280u;
                            }
                        }
                        if (_t1317 == 5280u)
                        {
                            uint v5281 = (v700 + 256u);
                            uint v5282 = min(v5281, 2147483584u);
                            float4 v5283 = asfloat(h_ByteAddressBuffer(v701).Load4(v5282));
                            float v5284 = v5283.x;
                            float v5285 = WaveReadLaneFirst(v5284);
                            float v5286 = v5283.y;
                            float v5287 = WaveReadLaneFirst(v5286);
                            float v5288 = v5283.z;
                            float v5289 = WaveReadLaneFirst(v5288);
                            float v5290 = v5283.w;
                            float v5291 = WaveReadLaneFirst(v5290);
                            uint v5292 = (v709 & 7u);
                            float v5293 = asfloat(v4776);
                            float v5294 = (v3834 * v5293);
                            bool v5295 = (v3834 == 0.0f);
                            bool v5296 = (v5293 == 0.0f);
                            bool v5297 = (v5295 || v5296);
                            float v5298 = (v5297 ? 0.0f : v5294);
                            uint v5299 = (v5292 + 4u);
                            float v5300 = asfloat(v4844);
                            float v5301 = (v5300 - v4842);
                            uint v5302 = asuint(v5301);
                            uint v5303 = (v5299 & 255u);
                            float v5304 = float(v5303);
                            float v5305 = (v4843 - v4841);
                            uint v5306 = asuint(v5305);
                            float v5307 = mad(v3838, v4778, v5298);
                            float v5308 = mad(v5301, v906, v4842);
                            float v5309 = mad(5.58823776f, v5304, v682);
                            float v5310 = mad(5.58823776f, v5304, v683);
                            float v5311 = asfloat(v4777);
                            float v5312 = mad(v3830, v5311, v5307);
                            float v5313 = mad(v5305, v906, v4841);
                            float v5316 = (0.00583714992f * v5309);
                            float v5317 = (v5312 + v4803);
                            float v5318 = mad(0.0671105608f, v5310, v5316);
                            float v5319 = mad(v5317, v5308, v5313);
                            float v5320 = saturate(v5319);
                            float v5321 = frac(v5318);
                            bool v5322 = (v5321 >= 1.0f);
                            float v5323 = (v5322 ? 0.99999994f : v5321);
                            float v5328 = (v5320 * v4806);
                            float v5331 = (52.9829178f * v5323);
                            float v5332 = (v863 ? v5285 : v5289);
                            float v5333 = (v863 ? v5287 : v5291);
                            float v5334 = mad(v5332, v4803, v5333);
                            float v5335 = saturate(v5334);
                            float v5336 = frac(v5331);
                            bool v5337 = (v5336 >= 1.0f);
                            float v5338 = (v5337 ? 0.99999994f : v5336);
                            float v5339 = max(v5335, v5328);
                            bool v5340 = (v5339 > v5338);
                            uint v5341 = (v5340 ? 4294967295u : 0u);
                            float _t1373 = v5339;
                            float _t1374 = v5338;
                            float _t1375 = v5328;
                            float _t1376 = v5291;
                            uint _t1377 = v5306;
                            uint _t1378 = v5302;
                            float _t1379 = v5320;
                            float _t1380 = v5308;
                            uint _t1381 = v5278;
                            uint _t1382 = v5341;
                            v5344 = _t1373;
                            v5345 = _t1374;
                            v5346 = _t1375;
                            v5347 = _t1376;
                            v5348 = _t1377;
                            v5349 = _t1378;
                            v5350 = _t1379;
                            v5351 = _t1380;
                            v5352 = _t1381;
                            v5353 = _t1382;
                            _t1317 = 5343u;
                        }
                        if (_t1317 == 5342u)
                        {
                            float _t1383 = v683;
                            float _t1384 = v682;
                            float _t1385 = v5275;
                            float _t1386 = v906;
                            uint _t1387 = v5276;
                            uint _t1388 = v5277;
                            float _t1389 = v4841;
                            float _t1390 = v4842;
                            uint _t1391 = v5278;
                            uint _t1392 = v5279;
                            v5344 = _t1383;
                            v5345 = _t1384;
                            v5346 = _t1385;
                            v5347 = _t1386;
                            v5348 = _t1387;
                            v5349 = _t1388;
                            v5350 = _t1389;
                            v5351 = _t1390;
                            v5352 = _t1391;
                            v5353 = _t1392;
                            _t1317 = 5343u;
                        }
                        if (_t1317 == 5343u)
                        {
                            float _t1393 = v5344;
                            float _t1394 = v5345;
                            float _t1395 = v5346;
                            float _t1396 = v5347;
                            uint _t1397 = v5348;
                            uint _t1398 = v5349;
                            float _t1399 = v5350;
                            float _t1400 = v5351;
                            uint _t1401 = v5352;
                            uint _t1402 = v5353;
                            v5355 = _t1393;
                            v5356 = _t1394;
                            v5357 = _t1395;
                            v5358 = _t1396;
                            v5359 = _t1397;
                            v5360 = _t1398;
                            v5361 = _t1399;
                            v5362 = _t1400;
                            v5363 = _t1401;
                            v5364 = _t1402;
                            _t1317 = 5354u;
                        }
                        if (_t1317 == 5354u)
                        {
                            if (v496) {
                                _t1317 = 5765u;
                            } else {
                                _t1317 = 5365u;
                            }
                        }
                        if (_t1317 == 5365u)
                        {
                            v5366 = (6u == v5363);
                            if (v5366) {
                                _t1317 = 5368u;
                            } else {
                                _t1317 = 5367u;
                            }
                        }
                        if (_t1317 == 5367u)
                        {
                            float _t1403 = v5355;
                            float _t1404 = v5356;
                            float _t1405 = v5358;
                            float _t1406 = v5361;
                            float _t1407 = v5362;
                            uint _t1408 = v5364;
                            v5742 = _t1403;
                            v5743 = _t1404;
                            v5744 = _t1405;
                            v5745 = _t1406;
                            v5746 = _t1407;
                            v5747 = _t1408;
                            _t1317 = 5741u;
                        }
                        if (_t1317 == 5368u)
                        {
                            uint v5372 = (v450 + 524u);
                            float3 _cl12 = asfloat(h_ByteAddressBuffer(v440).Load3(v5372));
                            float v5374 = _cl12.x;
                            float v5375 = WaveReadLaneFirst(v5374);
                            float v5381 = _cl12.y;
                            float v5382 = WaveReadLaneFirst(v5381);
                            float v5388 = _cl12.z;
                            float v5389 = WaveReadLaneFirst(v5388);
                            uint v5393 = (v450 + 540u);
                            float4 v5394 = float4(asfloat(h_ByteAddressBuffer(v440).Load(v5393)), 0.0f, 0.0f, 0.0f);
                            float v5395 = v5394.x;
                            float v5396 = WaveReadLaneFirst(v5395);
                            float v5397 = asfloat(v5359);
                            float v5398 = (asfloat(0x80000000u) - v5397);
                            float v5399 = mad(v5398, v678, 1.0f);
                            float v5400 = asfloat(v5360);
                            float v5401 = mad(v5400, v671, -1.0f);
                            uint v5405 = (v593 + 56u);
                            float4 v5406 = float4(asfloat(h_ByteAddressBuffer(v583).Load(v5405)), 0.0f, 0.0f, 0.0f);
                            float v5407 = v5406.x;
                            float v5408 = WaveReadLaneFirst(v5407);
                            float v5409 = mad(v5399, v607, v614);
                            float v5410 = mad(v600, v5401, v5409);
                            float v5411 = (v5408 - v663);
                            float v5412 = mad(v5411, v5357, v663);
                            float v5417 = (v5408 * v663);
                            float v5418 = (1.0f / v5412);
                            float v5419 = (v5417 * v5418);
                            bool v5420 = (v5417 == 0.0f);
                            bool v5421 = (v5418 == 0.0f);
                            bool v5422 = (v5420 || v5421);
                            float v5423 = (v5422 ? 0.0f : v5419);
                            float v5424 = (v5410 * v5423);
                            bool v5425 = (v5410 == 0.0f);
                            bool v5426 = (v5423 == 0.0f);
                            bool v5427 = (v5425 || v5426);
                            v5428 = (v5427 ? 0.0f : v5424);
                            float v5429 = mad(v628, v5399, v635);
                            float v5430 = mad(v649, v5399, v656);
                            float v5431 = mad(v621, v5401, v5429);
                            float v5432 = mad(v642, v5401, v5430);
                            uint v5436 = (v450 + 756u);
                            float4 _cl13 = asfloat(h_ByteAddressBuffer(v440).Load4(v5436));
                            float v5438 = _cl13.x;
                            float v5439 = WaveReadLaneFirst(v5438);
                            float v5445 = _cl13.y;
                            float v5446 = WaveReadLaneFirst(v5445);
                            float v5452 = _cl13.z;
                            float v5453 = WaveReadLaneFirst(v5452);
                            float v5459 = _cl13.w;
                            float v5460 = WaveReadLaneFirst(v5459);
                            float v5461 = (v5431 * v5423);
                            bool v5462 = (v5431 == 0.0f);
                            bool v5463 = (v5462 || v5426);
                            v5464 = (v5463 ? 0.0f : v5461);
                            float v5465 = (v5432 * v5423);
                            bool v5466 = (v5432 == 0.0f);
                            bool v5467 = (v5466 || v5426);
                            v5468 = (v5467 ? 0.0f : v5465);
                            float v5469 = mad(v5468, v5389, v5396);
                            float v5470 = mad(v5382, v5464, v5469);
                            float v5471 = mad(v5375, v5428, v5470);
                            v5472 = abs(v5471);
                            v5473 = (0.100000001f >= v5472);
                            float v5474 = mad(v5453, v5468, v5460);
                            float v5475 = mad(v5446, v5464, v5474);
                            float v5476 = mad(v5439, v5428, v5475);
                            bool v5477 = (0.0f < v5476);
                            if (v5477) {
                                _t1317 = 5479u;
                            } else {
                                _t1317 = 5478u;
                            }
                        }
                        if (_t1317 == 5478u)
                        {
                            v5514 = 0u;
                            _t1317 = 5513u;
                        }
                        if (_t1317 == 5479u)
                        {
                            uint v5483 = (v450 + 772u);
                            float4 _cl14 = asfloat(h_ByteAddressBuffer(v440).Load4(v5483));
                            float v5485 = _cl14.x;
                            float v5486 = WaveReadLaneFirst(v5485);
                            float v5492 = _cl14.y;
                            float v5493 = WaveReadLaneFirst(v5492);
                            float v5499 = _cl14.z;
                            float v5500 = WaveReadLaneFirst(v5499);
                            float v5506 = _cl14.w;
                            float v5507 = WaveReadLaneFirst(v5506);
                            float v5508 = mad(v5500, v5468, v5507);
                            float v5509 = mad(v5493, v5464, v5508);
                            float v5510 = mad(v5486, v5428, v5509);
                            bool v5511 = (0.0f < v5510);
                            uint v5512 = (v5511 ? 4294967295u : 0u);
                            v5514 = v5512;
                            _t1317 = 5513u;
                        }
                        if (_t1317 == 5513u)
                        {
                            bool v5515 = (4294967295u == v5514);
                            if (v5515) {
                                _t1317 = 5517u;
                            } else {
                                _t1317 = 5516u;
                            }
                        }
                        if (_t1317 == 5516u)
                        {
                            v5552 = 0u;
                            _t1317 = 5551u;
                        }
                        if (_t1317 == 5517u)
                        {
                            uint v5521 = (v450 + 788u);
                            float4 _cl15 = asfloat(h_ByteAddressBuffer(v440).Load4(v5521));
                            float v5523 = _cl15.x;
                            float v5524 = WaveReadLaneFirst(v5523);
                            float v5530 = _cl15.y;
                            float v5531 = WaveReadLaneFirst(v5530);
                            float v5537 = _cl15.z;
                            float v5538 = WaveReadLaneFirst(v5537);
                            float v5544 = _cl15.w;
                            float v5545 = WaveReadLaneFirst(v5544);
                            float v5546 = mad(v5538, v5468, v5545);
                            float v5547 = mad(v5531, v5464, v5546);
                            float v5548 = mad(v5524, v5428, v5547);
                            bool v5549 = (0.0f < v5548);
                            uint v5550 = (v5549 ? 4294967295u : 0u);
                            v5552 = v5550;
                            _t1317 = 5551u;
                        }
                        if (_t1317 == 5551u)
                        {
                            bool v5553 = (4294967295u == v5552);
                            if (v5553) {
                                _t1317 = 5555u;
                            } else {
                                _t1317 = 5554u;
                            }
                        }
                        if (_t1317 == 5554u)
                        {
                            v5590 = 0u;
                            _t1317 = 5589u;
                        }
                        if (_t1317 == 5555u)
                        {
                            uint v5559 = (v450 + 804u);
                            float4 _cl16 = asfloat(h_ByteAddressBuffer(v440).Load4(v5559));
                            float v5561 = _cl16.x;
                            float v5562 = WaveReadLaneFirst(v5561);
                            float v5568 = _cl16.y;
                            float v5569 = WaveReadLaneFirst(v5568);
                            float v5575 = _cl16.z;
                            float v5576 = WaveReadLaneFirst(v5575);
                            float v5582 = _cl16.w;
                            float v5583 = WaveReadLaneFirst(v5582);
                            float v5584 = mad(v5576, v5468, v5583);
                            float v5585 = mad(v5569, v5464, v5584);
                            float v5586 = mad(v5562, v5428, v5585);
                            bool v5587 = (0.0f < v5586);
                            uint v5588 = (v5587 ? 4294967295u : 0u);
                            v5590 = v5588;
                            _t1317 = 5589u;
                        }
                        if (_t1317 == 5589u)
                        {
                            v5591 = (4294967295u == v5590);
                            bool v5592 = (!(0.100000001f >= v5472));
                            v5593 = (v5591 ? v5592 : true);
                            if (v5593) {
                                _t1317 = 5668u;
                            } else {
                                _t1317 = 5594u;
                            }
                        }
                        if (_t1317 == 5594u)
                        {
                            uint v5598 = (v450 + 352u);
                            float4 v5599 = float4(asfloat(h_ByteAddressBuffer(v440).Load(v5598)), 0.0f, 0.0f, 0.0f);
                            float v5600 = v5599.x;
                            float v5601 = WaveReadLaneFirst(v5600);
                            bool v5602 = (v5601 < 1.0f);
                            bool v5603 = (v5601 > 1.0f);
                            bool v5604 = (v5602 || v5603);
                            if (v5604) {
                                _t1317 = 5606u;
                            } else {
                                _t1317 = 5605u;
                            }
                        }
                        if (_t1317 == 5605u)
                        {
                            v5670 = 4294967295u;
                            _t1317 = 5669u;
                        }
                        if (_t1317 == 5606u)
                        {
                            uint v5607 = (v700 + 256u);
                            uint v5608 = min(v5607, 2147483584u);
                            float4 v5609 = asfloat(h_ByteAddressBuffer(v701).Load4(v5608));
                            float v5610 = v5609.x;
                            float v5611 = WaveReadLaneFirst(v5610);
                            float v5612 = v5609.y;
                            float v5613 = WaveReadLaneFirst(v5612);
                            float v5614 = v5609.z;
                            float v5615 = WaveReadLaneFirst(v5614);
                            float v5616 = v5609.w;
                            float v5617 = WaveReadLaneFirst(v5616);
                            uint v5618 = (v709 & 7u);
                            float v5619 = asfloat(v4776);
                            float v5620 = (v3834 * v5619);
                            bool v5621 = (v3834 == 0.0f);
                            bool v5622 = (v5619 == 0.0f);
                            bool v5623 = (v5621 || v5622);
                            float v5624 = (v5623 ? 0.0f : v5620);
                            uint v5625 = (v5618 + 4u);
                            uint v5626 = (v5625 & 255u);
                            float v5627 = float(v5626);
                            float v5628 = mad(v3838, v4778, v5624);
                            float v5629 = asfloat(v4844);
                            float v5630 = (v5629 - v5362);
                            float v5631 = mad(5.58823776f, v5627, v5356);
                            float v5632 = mad(5.58823776f, v5627, v5355);
                            float v5633 = asfloat(v4777);
                            float v5634 = mad(v3830, v5633, v5628);
                            float v5635 = (v4843 - v5361);
                            float v5638 = (0.00583714992f * v5631);
                            float v5639 = mad(v5630, v5358, v5362);
                            float v5640 = (v5634 + v4803);
                            float v5641 = mad(v5635, v5358, v5361);
                            float v5642 = mad(0.0671105608f, v5632, v5638);
                            float v5643 = mad(v5640, v5639, v5641);
                            float v5644 = saturate(v5643);
                            float v5645 = frac(v5642);
                            bool v5646 = (v5645 >= 1.0f);
                            float v5647 = (v5646 ? 0.99999994f : v5645);
                            float v5650 = (52.9829178f * v5647);
                            float v5651 = (v863 ? v5611 : v5615);
                            float v5652 = (v863 ? v5613 : v5617);
                            float v5653 = mad(v5651, v4803, v5652);
                            float v5654 = saturate(v5653);
                            float v5659 = (v5644 * v4806);
                            float v5660 = frac(v5650);
                            bool v5661 = (v5660 >= 1.0f);
                            float v5662 = (v5661 ? 0.99999994f : v5660);
                            float v5663 = max(v5654, v5659);
                            bool v5664 = (v5663 > v5662);
                            bool v5665 = (v5591 && v5473);
                            bool v5666 = (v5664 && v5665);
                            uint v5667 = (v5666 ? 4294967295u : 0u);
                            v5670 = v5667;
                            _t1317 = 5669u;
                        }
                        if (_t1317 == 5668u)
                        {
                            v5670 = v5364;
                            _t1317 = 5669u;
                        }
                        if (_t1317 == 5669u)
                        {
                            bool v5671 = (v5591 && v5473);
                            if (v5671) {
                                _t1317 = 5733u;
                            } else {
                                _t1317 = 5672u;
                            }
                        }
                        if (_t1317 == 5672u)
                        {
                            uint v5673 = (v700 + 256u);
                            uint v5674 = min(v5673, 2147483584u);
                            float4 v5675 = asfloat(h_ByteAddressBuffer(v701).Load4(v5674));
                            float v5676 = v5675.x;
                            float v5677 = WaveReadLaneFirst(v5676);
                            float v5678 = v5675.y;
                            float v5679 = WaveReadLaneFirst(v5678);
                            float v5680 = v5675.z;
                            float v5681 = WaveReadLaneFirst(v5680);
                            float v5682 = v5675.w;
                            float v5683 = WaveReadLaneFirst(v5682);
                            uint v5684 = (v709 & 7u);
                            float v5685 = asfloat(v4776);
                            float v5686 = (v3834 * v5685);
                            bool v5687 = (v3834 == 0.0f);
                            bool v5688 = (v5685 == 0.0f);
                            bool v5689 = (v5687 || v5688);
                            float v5690 = (v5689 ? 0.0f : v5686);
                            uint v5691 = (v5684 + 4u);
                            float v5692 = asfloat(v4844);
                            float v5693 = (v5692 - v5362);
                            uint v5694 = (v5691 & 255u);
                            float v5695 = float(v5694);
                            float v5696 = (v4843 - v5361);
                            float v5697 = mad(v3838, v4778, v5690);
                            float v5698 = mad(v5693, v5358, v5362);
                            float v5699 = mad(5.58823776f, v5695, v5356);
                            float v5700 = mad(5.58823776f, v5695, v5355);
                            float v5701 = asfloat(v4777);
                            float v5702 = mad(v3830, v5701, v5697);
                            float v5703 = mad(v5696, v5358, v5361);
                            float v5706 = (0.00583714992f * v5699);
                            float v5707 = (v5702 + v4803);
                            float v5708 = mad(0.0671105608f, v5700, v5706);
                            float v5709 = mad(v5707, v5698, v5703);
                            float v5710 = saturate(v5709);
                            float v5711 = frac(v5708);
                            bool v5712 = (v5711 >= 1.0f);
                            float v5713 = (v5712 ? 0.99999994f : v5711);
                            float v5718 = (v5710 * v4806);
                            float v5721 = (52.9829178f * v5713);
                            float v5722 = (v863 ? v5677 : v5681);
                            float v5723 = (v863 ? v5679 : v5683);
                            float v5724 = mad(v5722, v4803, v5723);
                            float v5725 = saturate(v5724);
                            float v5726 = frac(v5721);
                            bool v5727 = (v5726 >= 1.0f);
                            float v5728 = (v5727 ? 0.99999994f : v5726);
                            float v5729 = max(v5725, v5718);
                            bool v5730 = (v5729 > v5728);
                            bool v5731 = (v5730 && v5593);
                            uint v5732 = (v5731 ? 4294967295u : 0u);
                            float _t1409 = v5729;
                            float _t1410 = v5728;
                            float _t1411 = v5683;
                            float _t1412 = v5710;
                            float _t1413 = v5698;
                            uint _t1414 = v5732;
                            v5735 = _t1409;
                            v5736 = _t1410;
                            v5737 = _t1411;
                            v5738 = _t1412;
                            v5739 = _t1413;
                            v5740 = _t1414;
                            _t1317 = 5734u;
                        }
                        if (_t1317 == 5733u)
                        {
                            float _t1415 = v5355;
                            float _t1416 = v5356;
                            float _t1417 = v5358;
                            float _t1418 = v5361;
                            float _t1419 = v5362;
                            uint _t1420 = v5670;
                            v5735 = _t1415;
                            v5736 = _t1416;
                            v5737 = _t1417;
                            v5738 = _t1418;
                            v5739 = _t1419;
                            v5740 = _t1420;
                            _t1317 = 5734u;
                        }
                        if (_t1317 == 5734u)
                        {
                            float _t1421 = v5735;
                            float _t1422 = v5736;
                            float _t1423 = v5737;
                            float _t1424 = v5738;
                            float _t1425 = v5739;
                            uint _t1426 = v5740;
                            v5742 = _t1421;
                            v5743 = _t1422;
                            v5744 = _t1423;
                            v5745 = _t1424;
                            v5746 = _t1425;
                            v5747 = _t1426;
                            _t1317 = 5741u;
                        }
                        if (_t1317 == 5741u)
                        {
                            if (v5366) {
                                _t1317 = 5764u;
                            } else {
                                _t1317 = 5748u;
                            }
                        }
                        if (_t1317 == 5748u)
                        {
                            uint v5749 = (v700 + 256u);
                            uint v5750 = min(v5749, 2147483584u);
                            float4 v5751 = asfloat(h_ByteAddressBuffer(v701).Load4(v5750));
                            float v5752 = v5751.x;
                            float v5753 = WaveReadLaneFirst(v5752);
                            float v5754 = v5751.y;
                            float v5755 = WaveReadLaneFirst(v5754);
                            float v5756 = v5751.z;
                            float v5757 = WaveReadLaneFirst(v5756);
                            float v5758 = v5751.w;
                            float v5759 = WaveReadLaneFirst(v5758);
                            uint v5760 = (v709 & 7u);
                            uint v5761 = (v5760 + 4u);
                            uint v5762 = (v5761 & 255u);
                            float v5763 = float(v5762);
                            float _t1427 = v5753;
                            float _t1428 = v5755;
                            float _t1429 = v5757;
                            float _t1430 = v5759;
                            float _t1431 = v5742;
                            float _t1432 = v5743;
                            float _t1433 = v5763;
                            float _t1434 = v5744;
                            float _t1435 = v5745;
                            float _t1436 = v5746;
                            v6159 = _t1427;
                            v6160 = _t1428;
                            v6161 = _t1429;
                            v6162 = _t1430;
                            v6163 = _t1431;
                            v6164 = _t1432;
                            v6165 = _t1433;
                            v6166 = _t1434;
                            v6167 = _t1435;
                            v6168 = _t1436;
                            _t1317 = 6158u;
                        }
                        if (_t1317 == 5764u)
                        {
                            v6216 = v5747;
                            _t1317 = 4294967295u;
                        }
                        if (_t1317 == 5765u)
                        {
                            v6216 = v5364;
                            _t1317 = 4294967295u;
                        }
                        if (_t1317 == 5766u)
                        {
                            v6216 = 4294967295u;
                            _t1317 = 4294967295u;
                        }
                        if (_t1317 == 5767u)
                        {
                            v5768 = (6u == v3807);
                            if (v5768) {
                                _t1317 = 5770u;
                            } else {
                                _t1317 = 5769u;
                            }
                        }
                        if (_t1317 == 5769u)
                        {
                            float _t1437 = v683;
                            float _t1438 = v682;
                            float _t1439 = v906;
                            float _t1440 = v4841;
                            float _t1441 = v4842;
                            uint _t1442 = 4294967295u;
                            v6136 = _t1437;
                            v6137 = _t1438;
                            v6138 = _t1439;
                            v6139 = _t1440;
                            v6140 = _t1441;
                            v6141 = _t1442;
                            _t1317 = 6135u;
                        }
                        if (_t1317 == 5770u)
                        {
                            uint v5774 = (v593 + 56u);
                            float4 v5775 = float4(asfloat(h_ByteAddressBuffer(v583).Load(v5774)), 0.0f, 0.0f, 0.0f);
                            float v5776 = v5775.x;
                            float v5777 = WaveReadLaneFirst(v5776);
                            uint v5781 = (v450 + 524u);
                            float3 _cl17 = asfloat(h_ByteAddressBuffer(v440).Load3(v5781));
                            float v5783 = _cl17.x;
                            float v5784 = WaveReadLaneFirst(v5783);
                            float v5790 = _cl17.y;
                            float v5791 = WaveReadLaneFirst(v5790);
                            float v5797 = _cl17.z;
                            float v5798 = WaveReadLaneFirst(v5797);
                            uint v5802 = (v450 + 540u);
                            float4 v5803 = float4(asfloat(h_ByteAddressBuffer(v440).Load(v5802)), 0.0f, 0.0f, 0.0f);
                            float v5804 = v5803.x;
                            float v5805 = WaveReadLaneFirst(v5804);
                            float v5806 = (v5777 - v663);
                            float v5807 = mad(v5806, v73, v663);
                            float v5812 = (v5777 * v663);
                            float v5813 = (1.0f / v5807);
                            float v5814 = (v5812 * v5813);
                            bool v5815 = (v5812 == 0.0f);
                            bool v5816 = (v5813 == 0.0f);
                            bool v5817 = (v5815 || v5816);
                            float v5818 = (v5817 ? 0.0f : v5814);
                            float v5819 = (v719 * v5818);
                            bool v5820 = (v5818 == 0.0f);
                            bool v5821 = (v3836 || v5820);
                            v5822 = (v5821 ? 0.0f : v5819);
                            float v5823 = mad(v628, v714, v635);
                            float v5824 = mad(v649, v714, v656);
                            float v5825 = mad(v621, v715, v5823);
                            float v5826 = mad(v642, v715, v5824);
                            uint v5830 = (v450 + 756u);
                            float4 _cl18 = asfloat(h_ByteAddressBuffer(v440).Load4(v5830));
                            float v5832 = _cl18.x;
                            float v5833 = WaveReadLaneFirst(v5832);
                            float v5839 = _cl18.y;
                            float v5840 = WaveReadLaneFirst(v5839);
                            float v5846 = _cl18.z;
                            float v5847 = WaveReadLaneFirst(v5846);
                            float v5853 = _cl18.w;
                            float v5854 = WaveReadLaneFirst(v5853);
                            float v5855 = (v5825 * v5818);
                            bool v5856 = (v5825 == 0.0f);
                            bool v5857 = (v5856 || v5820);
                            v5858 = (v5857 ? 0.0f : v5855);
                            float v5859 = (v5826 * v5818);
                            bool v5860 = (v5826 == 0.0f);
                            bool v5861 = (v5860 || v5820);
                            v5862 = (v5861 ? 0.0f : v5859);
                            float v5863 = mad(v5862, v5798, v5805);
                            float v5864 = mad(v5791, v5858, v5863);
                            float v5865 = mad(v5784, v5822, v5864);
                            v5866 = abs(v5865);
                            v5867 = (0.100000001f >= v5866);
                            float v5868 = mad(v5847, v5862, v5854);
                            float v5869 = mad(v5840, v5858, v5868);
                            float v5870 = mad(v5833, v5822, v5869);
                            bool v5871 = (0.0f < v5870);
                            if (v5871) {
                                _t1317 = 5873u;
                            } else {
                                _t1317 = 5872u;
                            }
                        }
                        if (_t1317 == 5872u)
                        {
                            v5908 = 0u;
                            _t1317 = 5907u;
                        }
                        if (_t1317 == 5873u)
                        {
                            uint v5877 = (v450 + 772u);
                            float4 _cl19 = asfloat(h_ByteAddressBuffer(v440).Load4(v5877));
                            float v5879 = _cl19.x;
                            float v5880 = WaveReadLaneFirst(v5879);
                            float v5886 = _cl19.y;
                            float v5887 = WaveReadLaneFirst(v5886);
                            float v5893 = _cl19.z;
                            float v5894 = WaveReadLaneFirst(v5893);
                            float v5900 = _cl19.w;
                            float v5901 = WaveReadLaneFirst(v5900);
                            float v5902 = mad(v5894, v5862, v5901);
                            float v5903 = mad(v5887, v5858, v5902);
                            float v5904 = mad(v5880, v5822, v5903);
                            bool v5905 = (0.0f < v5904);
                            uint v5906 = (v5905 ? 4294967295u : 0u);
                            v5908 = v5906;
                            _t1317 = 5907u;
                        }
                        if (_t1317 == 5907u)
                        {
                            bool v5909 = (4294967295u == v5908);
                            if (v5909) {
                                _t1317 = 5911u;
                            } else {
                                _t1317 = 5910u;
                            }
                        }
                        if (_t1317 == 5910u)
                        {
                            v5946 = 0u;
                            _t1317 = 5945u;
                        }
                        if (_t1317 == 5911u)
                        {
                            uint v5915 = (v450 + 788u);
                            float4 _cl20 = asfloat(h_ByteAddressBuffer(v440).Load4(v5915));
                            float v5917 = _cl20.x;
                            float v5918 = WaveReadLaneFirst(v5917);
                            float v5924 = _cl20.y;
                            float v5925 = WaveReadLaneFirst(v5924);
                            float v5931 = _cl20.z;
                            float v5932 = WaveReadLaneFirst(v5931);
                            float v5938 = _cl20.w;
                            float v5939 = WaveReadLaneFirst(v5938);
                            float v5940 = mad(v5932, v5862, v5939);
                            float v5941 = mad(v5925, v5858, v5940);
                            float v5942 = mad(v5918, v5822, v5941);
                            bool v5943 = (0.0f < v5942);
                            uint v5944 = (v5943 ? 4294967295u : 0u);
                            v5946 = v5944;
                            _t1317 = 5945u;
                        }
                        if (_t1317 == 5945u)
                        {
                            bool v5947 = (4294967295u == v5946);
                            if (v5947) {
                                _t1317 = 5949u;
                            } else {
                                _t1317 = 5948u;
                            }
                        }
                        if (_t1317 == 5948u)
                        {
                            v5984 = 0u;
                            _t1317 = 5983u;
                        }
                        if (_t1317 == 5949u)
                        {
                            uint v5953 = (v450 + 804u);
                            float4 _cl21 = asfloat(h_ByteAddressBuffer(v440).Load4(v5953));
                            float v5955 = _cl21.x;
                            float v5956 = WaveReadLaneFirst(v5955);
                            float v5962 = _cl21.y;
                            float v5963 = WaveReadLaneFirst(v5962);
                            float v5969 = _cl21.z;
                            float v5970 = WaveReadLaneFirst(v5969);
                            float v5976 = _cl21.w;
                            float v5977 = WaveReadLaneFirst(v5976);
                            float v5978 = mad(v5970, v5862, v5977);
                            float v5979 = mad(v5963, v5858, v5978);
                            float v5980 = mad(v5956, v5822, v5979);
                            bool v5981 = (0.0f < v5980);
                            uint v5982 = (v5981 ? 4294967295u : 0u);
                            v5984 = v5982;
                            _t1317 = 5983u;
                        }
                        if (_t1317 == 5983u)
                        {
                            v5985 = (4294967295u == v5984);
                            bool v5986 = (!(0.100000001f >= v5866));
                            v5987 = (v5985 ? v5986 : true);
                            if (v5987) {
                                _t1317 = 6062u;
                            } else {
                                _t1317 = 5988u;
                            }
                        }
                        if (_t1317 == 5988u)
                        {
                            uint v5992 = (v450 + 352u);
                            float4 v5993 = float4(asfloat(h_ByteAddressBuffer(v440).Load(v5992)), 0.0f, 0.0f, 0.0f);
                            float v5994 = v5993.x;
                            float v5995 = WaveReadLaneFirst(v5994);
                            bool v5996 = (v5995 < 1.0f);
                            bool v5997 = (v5995 > 1.0f);
                            bool v5998 = (v5996 || v5997);
                            if (v5998) {
                                _t1317 = 6000u;
                            } else {
                                _t1317 = 5999u;
                            }
                        }
                        if (_t1317 == 5999u)
                        {
                            v6064 = 4294967295u;
                            _t1317 = 6063u;
                        }
                        if (_t1317 == 6000u)
                        {
                            uint v6001 = (v700 + 256u);
                            uint v6002 = min(v6001, 2147483584u);
                            float4 v6003 = asfloat(h_ByteAddressBuffer(v701).Load4(v6002));
                            float v6004 = v6003.x;
                            float v6005 = WaveReadLaneFirst(v6004);
                            float v6006 = v6003.y;
                            float v6007 = WaveReadLaneFirst(v6006);
                            float v6008 = v6003.z;
                            float v6009 = WaveReadLaneFirst(v6008);
                            float v6010 = v6003.w;
                            float v6011 = WaveReadLaneFirst(v6010);
                            uint v6012 = (v709 & 7u);
                            float v6013 = asfloat(v4776);
                            float v6014 = (v3834 * v6013);
                            bool v6015 = (v3834 == 0.0f);
                            bool v6016 = (v6013 == 0.0f);
                            bool v6017 = (v6015 || v6016);
                            float v6018 = (v6017 ? 0.0f : v6014);
                            uint v6019 = (v6012 + 4u);
                            uint v6020 = (v6019 & 255u);
                            float v6021 = float(v6020);
                            float v6022 = mad(v3838, v4778, v6018);
                            float v6023 = asfloat(v4844);
                            float v6024 = (v6023 - v4842);
                            float v6025 = mad(5.58823776f, v6021, v682);
                            float v6026 = mad(5.58823776f, v6021, v683);
                            float v6027 = asfloat(v4777);
                            float v6028 = mad(v3830, v6027, v6022);
                            float v6029 = (v4843 - v4841);
                            float v6032 = (0.00583714992f * v6025);
                            float v6033 = mad(v6024, v906, v4842);
                            float v6034 = (v6028 + v4803);
                            float v6035 = mad(v6029, v906, v4841);
                            float v6036 = mad(0.0671105608f, v6026, v6032);
                            float v6037 = mad(v6034, v6033, v6035);
                            float v6038 = saturate(v6037);
                            float v6039 = frac(v6036);
                            bool v6040 = (v6039 >= 1.0f);
                            float v6041 = (v6040 ? 0.99999994f : v6039);
                            float v6044 = (52.9829178f * v6041);
                            float v6045 = (v863 ? v6005 : v6009);
                            float v6046 = (v863 ? v6007 : v6011);
                            float v6047 = mad(v6045, v4803, v6046);
                            float v6048 = saturate(v6047);
                            float v6053 = (v6038 * v4806);
                            float v6054 = frac(v6044);
                            bool v6055 = (v6054 >= 1.0f);
                            float v6056 = (v6055 ? 0.99999994f : v6054);
                            float v6057 = max(v6048, v6053);
                            bool v6058 = (v6057 > v6056);
                            bool v6059 = (v5985 && v5867);
                            bool v6060 = (v6058 && v6059);
                            uint v6061 = (v6060 ? 4294967295u : 0u);
                            v6064 = v6061;
                            _t1317 = 6063u;
                        }
                        if (_t1317 == 6062u)
                        {
                            v6064 = 4294967295u;
                            _t1317 = 6063u;
                        }
                        if (_t1317 == 6063u)
                        {
                            bool v6065 = (v5985 && v5867);
                            if (v6065) {
                                _t1317 = 6127u;
                            } else {
                                _t1317 = 6066u;
                            }
                        }
                        if (_t1317 == 6066u)
                        {
                            uint v6067 = (v700 + 256u);
                            uint v6068 = min(v6067, 2147483584u);
                            float4 v6069 = asfloat(h_ByteAddressBuffer(v701).Load4(v6068));
                            float v6070 = v6069.x;
                            float v6071 = WaveReadLaneFirst(v6070);
                            float v6072 = v6069.y;
                            float v6073 = WaveReadLaneFirst(v6072);
                            float v6074 = v6069.z;
                            float v6075 = WaveReadLaneFirst(v6074);
                            float v6076 = v6069.w;
                            float v6077 = WaveReadLaneFirst(v6076);
                            uint v6078 = (v709 & 7u);
                            float v6079 = asfloat(v4776);
                            float v6080 = (v3834 * v6079);
                            bool v6081 = (v3834 == 0.0f);
                            bool v6082 = (v6079 == 0.0f);
                            bool v6083 = (v6081 || v6082);
                            float v6084 = (v6083 ? 0.0f : v6080);
                            uint v6085 = (v6078 + 4u);
                            float v6086 = asfloat(v4844);
                            float v6087 = (v6086 - v4842);
                            uint v6088 = (v6085 & 255u);
                            float v6089 = float(v6088);
                            float v6090 = (v4843 - v4841);
                            float v6091 = mad(v3838, v4778, v6084);
                            float v6092 = mad(v6087, v906, v4842);
                            float v6093 = mad(5.58823776f, v6089, v682);
                            float v6094 = mad(5.58823776f, v6089, v683);
                            float v6095 = asfloat(v4777);
                            float v6096 = mad(v3830, v6095, v6091);
                            float v6097 = mad(v6090, v906, v4841);
                            float v6100 = (0.00583714992f * v6093);
                            float v6101 = (v6096 + v4803);
                            float v6102 = mad(0.0671105608f, v6094, v6100);
                            float v6103 = mad(v6101, v6092, v6097);
                            float v6104 = saturate(v6103);
                            float v6105 = frac(v6102);
                            bool v6106 = (v6105 >= 1.0f);
                            float v6107 = (v6106 ? 0.99999994f : v6105);
                            float v6112 = (v6104 * v4806);
                            float v6115 = (52.9829178f * v6107);
                            float v6116 = (v863 ? v6071 : v6075);
                            float v6117 = (v863 ? v6073 : v6077);
                            float v6118 = mad(v6116, v4803, v6117);
                            float v6119 = saturate(v6118);
                            float v6120 = frac(v6115);
                            bool v6121 = (v6120 >= 1.0f);
                            float v6122 = (v6121 ? 0.99999994f : v6120);
                            float v6123 = max(v6119, v6112);
                            bool v6124 = (v6123 > v6122);
                            bool v6125 = (v6124 && v5987);
                            uint v6126 = (v6125 ? 4294967295u : 0u);
                            float _t1443 = v6123;
                            float _t1444 = v6122;
                            float _t1445 = v6077;
                            float _t1446 = v6104;
                            float _t1447 = v6092;
                            uint _t1448 = v6126;
                            v6129 = _t1443;
                            v6130 = _t1444;
                            v6131 = _t1445;
                            v6132 = _t1446;
                            v6133 = _t1447;
                            v6134 = _t1448;
                            _t1317 = 6128u;
                        }
                        if (_t1317 == 6127u)
                        {
                            float _t1449 = v683;
                            float _t1450 = v682;
                            float _t1451 = v906;
                            float _t1452 = v4841;
                            float _t1453 = v4842;
                            uint _t1454 = v6064;
                            v6129 = _t1449;
                            v6130 = _t1450;
                            v6131 = _t1451;
                            v6132 = _t1452;
                            v6133 = _t1453;
                            v6134 = _t1454;
                            _t1317 = 6128u;
                        }
                        if (_t1317 == 6128u)
                        {
                            float _t1455 = v6129;
                            float _t1456 = v6130;
                            float _t1457 = v6131;
                            float _t1458 = v6132;
                            float _t1459 = v6133;
                            uint _t1460 = v6134;
                            v6136 = _t1455;
                            v6137 = _t1456;
                            v6138 = _t1457;
                            v6139 = _t1458;
                            v6140 = _t1459;
                            v6141 = _t1460;
                            _t1317 = 6135u;
                        }
                        if (_t1317 == 6135u)
                        {
                            if (v5768) {
                                _t1317 = 6213u;
                            } else {
                                _t1317 = 6142u;
                            }
                        }
                        if (_t1317 == 6142u)
                        {
                            uint v6143 = (v700 + 256u);
                            uint v6144 = min(v6143, 2147483584u);
                            float4 v6145 = asfloat(h_ByteAddressBuffer(v701).Load4(v6144));
                            float v6146 = v6145.x;
                            float v6147 = WaveReadLaneFirst(v6146);
                            float v6148 = v6145.y;
                            float v6149 = WaveReadLaneFirst(v6148);
                            float v6150 = v6145.z;
                            float v6151 = WaveReadLaneFirst(v6150);
                            float v6152 = v6145.w;
                            float v6153 = WaveReadLaneFirst(v6152);
                            uint v6154 = (v709 & 7u);
                            uint v6155 = (v6154 + 4u);
                            uint v6156 = (v6155 & 255u);
                            float v6157 = float(v6156);
                            float _t1461 = v6147;
                            float _t1462 = v6149;
                            float _t1463 = v6151;
                            float _t1464 = v6153;
                            float _t1465 = v6136;
                            float _t1466 = v6137;
                            float _t1467 = v6157;
                            float _t1468 = v6138;
                            float _t1469 = v6139;
                            float _t1470 = v6140;
                            v6159 = _t1461;
                            v6160 = _t1462;
                            v6161 = _t1463;
                            v6162 = _t1464;
                            v6163 = _t1465;
                            v6164 = _t1466;
                            v6165 = _t1467;
                            v6166 = _t1468;
                            v6167 = _t1469;
                            v6168 = _t1470;
                            _t1317 = 6158u;
                        }
                        if (_t1317 == 6158u)
                        {
                            float v6169 = asfloat(v4776);
                            float v6170 = (v3834 * v6169);
                            bool v6171 = (v3834 == 0.0f);
                            bool v6172 = (v6169 == 0.0f);
                            bool v6173 = (v6171 || v6172);
                            float v6174 = (v6173 ? 0.0f : v6170);
                            float v6175 = mad(5.58823776f, v6165, v6164);
                            float v6176 = asfloat(v4844);
                            float v6177 = (v6176 - v6168);
                            float v6178 = (v4843 - v6167);
                            float v6179 = mad(5.58823776f, v6165, v6163);
                            float v6180 = mad(v3838, v4778, v6174);
                            float v6183 = (0.00583714992f * v6175);
                            float v6184 = mad(v6177, v6166, v6168);
                            float v6185 = mad(v6178, v6166, v6167);
                            float v6186 = asfloat(v4777);
                            float v6187 = mad(v3830, v6186, v6180);
                            float v6188 = mad(0.0671105608f, v6179, v6183);
                            float v6189 = (v6187 + v4803);
                            float v6190 = frac(v6188);
                            bool v6191 = (v6190 >= 1.0f);
                            float v6192 = (v6191 ? 0.99999994f : v6190);
                            float v6193 = (v863 ? v6160 : v6162);
                            float v6194 = mad(v6189, v6184, v6185);
                            float v6195 = saturate(v6194);
                            float v6196 = (v863 ? v6159 : v6161);
                            float v6199 = (52.9829178f * v6192);
                            float v6204 = (v6195 * v4806);
                            float v6205 = mad(v6196, v4803, v6193);
                            float v6206 = saturate(v6205);
                            float v6207 = frac(v6199);
                            bool v6208 = (v6207 >= 1.0f);
                            float v6209 = (v6208 ? 0.99999994f : v6207);
                            float v6210 = max(v6206, v6204);
                            bool v6211 = (v6210 > v6209);
                            uint v6212 = (v6211 ? 4294967295u : 0u);
                            v6216 = v6212;
                            _t1317 = 4294967295u;
                        }
                        if (_t1317 == 6213u)
                        {
                            v6216 = v6141;
                            _t1317 = 4294967295u;
                        }
                    }
                }
                else
                {
                    v6216 = 0u;
                }
                v6219 = v6216;
            }
            v6220 = (4294967295u == v6219);
            bool v6221 = (v4753 ? v4754 : true);
            bool v6222 = (v6220 ? v6221 : true);
            if (v6222)
            {
                uint _t1471 = v4776;
                uint _t1472 = v4777;
                float _t1473 = v4778;
                v6313 = _t1471;
                v6314 = _t1472;
                v6315 = _t1473;
            }
            else
            {
                bool v6224 = (0.0f > v3981);
                float v6225 = (v4782 * v4782);
                bool v6226 = (v4753 && v4751);
                bool v6227 = (v6220 && v6226);
                bool v6228 = (v6224 && v6227);
                uint v6229 = (v6228 ? v3905 : v3960);
                float v6230 = (v6228 ? v3906 : v3959);
                uint v6231 = (v6228 ? v3907 : v3958);
                float v6232 = (v6225 * v6225);
                float v6233 = asfloat(v6229);
                float v6234 = (v6233 * v3834);
                bool v6235 = (v6233 == 0.0f);
                bool v6236 = (v3834 == 0.0f);
                bool v6237 = (v6235 || v6236);
                float v6238 = (v6237 ? 0.0f : v6234);
                float v6239 = (v6230 * v3838);
                bool v6240 = (v6230 == 0.0f);
                bool v6241 = (v3838 == 0.0f);
                bool v6242 = (v6240 || v6241);
                float v6243 = (v6242 ? 0.0f : v6239);
                float v6244 = asfloat(v6231);
                float v6245 = (v6244 * v3830);
                bool v6246 = (v6244 == 0.0f);
                bool v6247 = (v3830 == 0.0f);
                bool v6248 = (v6246 || v6247);
                float v6249 = (v6248 ? 0.0f : v6245);
                float v6252 = (5.0f * v6232);
                float v6253 = saturate(v6252);
                float v6254 = (asfloat(0x80000000u) - v6238);
                float v6255 = mad(v6230, v3830, v6254);
                float v6256 = (asfloat(0x80000000u) - v6243);
                float v6257 = mad(v6244, v3834, v6256);
                float v6258 = (asfloat(0x80000000u) - v6249);
                float v6259 = mad(v6233, v3838, v6258);
                float v6260 = (v6255 * v6233);
                bool v6261 = (v6255 == 0.0f);
                bool v6262 = (v6261 || v6235);
                float v6263 = (v6262 ? 0.0f : v6260);
                float v6264 = (v6257 * v6230);
                bool v6265 = (v6257 == 0.0f);
                bool v6266 = (v6265 || v6240);
                float v6267 = (v6266 ? 0.0f : v6264);
                float v6268 = (asfloat(0x80000000u) - v6263);
                float v6269 = mad(v6257, v6244, v6268);
                float v6270 = (asfloat(0x80000000u) - v6267);
                float v6271 = mad(v6259, v6233, v6270);
                float v6272 = (v6259 * v6244);
                bool v6273 = (v6259 == 0.0f);
                bool v6274 = (v6273 || v6246);
                float v6275 = (v6274 ? 0.0f : v6272);
                float v6276 = abs(v3981);
                float v6277 = (v6253 * v6276);
                bool v6278 = (v6253 == 0.0f);
                bool v6279 = (v6276 == 0.0f);
                bool v6280 = (v6278 || v6279);
                float v6281 = (v6280 ? 0.0f : v6277);
                float v6282 = asfloat(v4776);
                float v6283 = (v6269 - v6282);
                float v6284 = (v6271 - v4778);
                float v6285 = (asfloat(0x80000000u) - v6275);
                float v6286 = mad(v6255, v6230, v6285);
                float v6287 = mad(v6281, v6283, v6282);
                float v6288 = mad(v6281, v6284, v4778);
                float v6289 = asfloat(v4777);
                float v6290 = (v6286 - v6289);
                float v6291 = (v6287 * v6287);
                float v6292 = mad(v6281, v6290, v6289);
                float v6293 = mad(v6288, v6288, v6291);
                float v6294 = mad(v6292, v6292, v6293);
                float v6295 = rsqrt(v6294);
                float v6296 = (v6288 * v6295);
                bool v6297 = (v6288 == 0.0f);
                bool v6298 = (v6295 == 0.0f);
                bool v6299 = (v6297 || v6298);
                float v6300 = (v6299 ? 0.0f : v6296);
                float v6301 = (v6287 * v6295);
                bool v6302 = (v6287 == 0.0f);
                bool v6303 = (v6302 || v6298);
                float v6304 = (v6303 ? 0.0f : v6301);
                uint v6305 = asuint(v6304);
                float v6306 = (v6292 * v6295);
                bool v6307 = (v6292 == 0.0f);
                bool v6308 = (v6307 || v6298);
                float v6309 = (v6308 ? 0.0f : v6306);
                uint v6310 = asuint(v6309);
                uint _t1474 = v6305;
                uint _t1475 = v6310;
                float _t1476 = v6300;
                v6313 = _t1474;
                v6314 = _t1475;
                v6315 = _t1476;
            }
            float v6316 = asfloat(v6313);
            float v6317 = abs(v6316);
            float v6318 = abs(v6315);
            float v6319 = (v6317 + v6318);
            float v6320 = asfloat(v6314);
            float v6321 = abs(v6320);
            float v6322 = (v6319 + v6321);
            float v6323 = (1.0f / v6322);
            float v6324 = (v6315 * v6323);
            bool v6325 = (v6315 == 0.0f);
            bool v6326 = (v6323 == 0.0f);
            bool v6327 = (v6325 || v6326);
            float v6328 = (v6327 ? 0.0f : v6324);
            float v6329 = (asfloat(0x80000000u) - v6323);
            float v6330 = (v6320 * v6329);
            bool v6331 = (v6320 == 0.0f);
            bool v6332 = (v6329 == 0.0f);
            bool v6333 = (v6331 || v6332);
            float v6334 = (v6333 ? 0.0f : v6330);
            float v6335 = saturate(v6334);
            float v6336 = (v6316 * v6323);
            bool v6337 = (v6316 == 0.0f);
            bool v6338 = (v6337 || v6326);
            float v6339 = (v6338 ? 0.0f : v6336);
            bool v6340 = (0.0f <= v6328);
            float v6341 = (asfloat(0x80000000u) - v6335);
            float v6342 = (v6340 ? v6335 : v6341);
            bool v6343 = (0.0f <= v6339);
            float v6344 = mad(v6315, v6323, v6342);
            float v6345 = (v6343 ? v6335 : v6341);
            float v6346 = mad(v6316, v6323, v6345);
            float v6347 = mad(2047.5f, v6344, 2047.5f);
            float v6348 = mad(2047.5f, v6346, 2047.5f);
            uint v6349 = uint(v6347);
            uint v6350 = uint(v6348);
            uint v6351 = (v6349 & 255u);
            float v6352 = float(v6351);
            uint v6353 = (v6350 << 12u);
            uint v6354 = (v6353 | v6349);
            float v6357 = (0.00392156886f * v6352);
            float v6358 = (v4556 ? v3817 : v4051);
            uint v6359 = (v4556 ? v3815 : v4074);
            uint v6360 = (v6354 >> 8u);
            uint v6361 = (v6360 & 255u);
            float v6362 = float(v6361);
            uint v6363 = (v6354 >> 16u);
            uint v6364 = (v6363 & 255u);
            float v6365 = float(v6364);
            float v6368 = (0.00392156886f * v6362);
            float v6371 = (0.00392156886f * v6365);
            uint v6372 = (v4556 ? v3816 : v4050);
            uint v6373 = (v17 + 96u);
            uint v6374 = (v6373 >> 5u);
            uint v6375 = (v6374 << 2u);
            uint v6376 = v6375;
            float4 v6377 = float4(asfloat(sr252.Load(v6376)), 0.0f, 0.0f, 0.0f);
            float v6378 = v6377.x;
            float v6379 = WaveReadLaneFirst(v6378);
            uint v6380 = asuint(v6379);
            uint v6381 = min(v6380, NULL_SLOT);
            h_RWTexture2D_float4(v6381)[uint2(v58, v60)] = float4(v6357, v6368, v6371, v4782);
            bool v6384 = (v4556 ? false : v3811);
            float v6385 = asfloat(v3781);
            float v6386 = asfloat(v4050);
            float v6387 = mad(0.99000001f, v6385, v6386);
            float v6388 = mad(0.99000001f, v3780, v4051);
            float v6389 = asfloat(v3779);
            float v6390 = asfloat(v4074);
            float v6391 = mad(0.99000001f, v6389, v6390);
            uint v6392 = asuint(v6391);
            uint v6393 = (v6384 ? v6392 : v4074);
            float v6394 = (v6387 * v6387);
            float v6395 = mad(v6388, v6388, v6394);
            float v6396 = asfloat(v6393);
            float v6397 = mad(v6396, v6396, v6395);
            float v6398 = rsqrt(v6397);
            float v6399 = (v6384 ? v6398 : v6357);
            float v6400 = (v6399 * v6388);
            bool v6401 = (v6399 == 0.0f);
            bool v6402 = (v6388 == 0.0f);
            bool v6403 = (v6401 || v6402);
            float v6404 = (v6403 ? 0.0f : v6400);
            float v6405 = (v6384 ? v6404 : v6358);
            float v6406 = (v6399 * v6387);
            bool v6407 = (v6387 == 0.0f);
            bool v6408 = (v6401 || v6407);
            float v6409 = (v6408 ? 0.0f : v6406);
            uint v6410 = asuint(v6409);
            uint v6411 = (v6384 ? v6410 : v6372);
            float v6412 = (v6399 * v6396);
            bool v6413 = (v6396 == 0.0f);
            bool v6414 = (v6401 || v6413);
            float v6415 = (v6414 ? 0.0f : v6412);
            uint v6416 = asuint(v6415);
            uint v6417 = (v6384 ? v6416 : v6359);
            float v6418 = asfloat(v6411);
            float v6419 = abs(v6418);
            float v6420 = abs(v6405);
            float v6421 = (v6419 + v6420);
            float v6422 = asfloat(v6417);
            float v6423 = abs(v6422);
            float v6424 = (v6421 + v6423);
            float v6425 = (1.0f / v6424);
            float v6426 = (v6405 * v6425);
            bool v6427 = (v6405 == 0.0f);
            bool v6428 = (v6425 == 0.0f);
            bool v6429 = (v6427 || v6428);
            float v6430 = (v6429 ? 0.0f : v6426);
            float v6431 = (v6418 * v6425);
            bool v6432 = (v6418 == 0.0f);
            bool v6433 = (v6432 || v6428);
            float v6434 = (v6433 ? 0.0f : v6431);
            float v6435 = (asfloat(0x80000000u) - v6425);
            float v6436 = (v6422 * v6435);
            bool v6437 = (v6422 == 0.0f);
            bool v6438 = (v6435 == 0.0f);
            bool v6439 = (v6437 || v6438);
            float v6440 = (v6439 ? 0.0f : v6436);
            float v6441 = saturate(v6440);
            bool v6442 = (0.0f <= v6430);
            bool v6443 = (0.0f <= v6434);
            float v6444 = (asfloat(0x80000000u) - v6441);
            float v6445 = (v6442 ? v6441 : v6444);
            float v6446 = (v6443 ? v6441 : v6444);
            float v6447 = mad(v6405, v6425, v6445);
            float v6448 = mad(v6418, v6425, v6446);
            float v6449 = mad(2047.5f, v6447, 2047.5f);
            float v6450 = mad(2047.5f, v6448, 2047.5f);
            uint v6451 = uint(v6449);
            uint v6452 = uint(v6450);
            uint v6453 = (v6452 << 12u);
            uint v6454 = (v6453 | v6451);
            uint v6455 = (v6451 & 255u);
            float v6456 = float(v6455);
            uint v6457 = (v6454 >> 8u);
            uint v6458 = (v6457 & 255u);
            float v6459 = float(v6458);
            uint v6460 = asuint(v6459);
            float v6463 = (0.00392156886f * v6456);
            float v6464 = asfloat(v4699);
            float v6467 = (127.0f * v6464);
            uint v6468 = (v6454 >> 16u);
            uint v6469 = (v6468 & 255u);
            float v6470 = float(v6469);
            float v6473 = (0.00392156886f * v6459);
            uint v6474 = uint(v6467);
            float v6477 = (0.00392156886f * v6470);
            uint v6478 = (v6474 | v4555);
            float v6479 = float(v6478);
            float v6482 = (0.00392156886f * v6479);
            uint v6483 = (v4391 << 4u);
            uint v6484 = (v17 + 160u);
            uint v6485 = (v6484 >> 5u);
            uint v6486 = (v6485 << 2u);
            uint v6487 = v6486;
            float4 v6488 = float4(asfloat(sr252.Load(v6487)), 0.0f, 0.0f, 0.0f);
            float v6489 = v6488.x;
            float v6490 = WaveReadLaneFirst(v6489);
            uint v6491 = asuint(v6490);
            uint v6492 = min(v6491, NULL_SLOT);
            h_RWTexture2D_float4(v6492)[uint2(v58, v60)] = float4(v6463, v6473, v6477, v6482);
            uint v6495 = (v4345 ? 3u : 0u);
            uint v6496 = (v4325 ? v6495 : 4294967295u);
            float v6497 = (v4325 ? v4344 : v6463);
            bool v6498 = (v4340 < v6497);
            bool v6499 = (v6498 ? v4350 : v4243);
            uint v6500 = (v6499 ? v6496 : 4294967295u);
            uint v6501 = (v4325 ? v6500 : 4294967295u);
            bool v6502 = (0.0f < v4235);
            bool v6503 = (v4358 ? false : v6502);
            float v6504 = (v4235 + v4235);
            float v6505 = saturate(v6504);
            uint v6506 = asuint(v6505);
            uint v6507 = (v6503 ? v6506 : v6460);
            float v6508 = (v6503 ? v6505 : v6459);
            bool v6509 = (v4340 < v6508);
            bool v6510 = (4294967295u == v6501);
            bool v6511 = (v6509 && v6503);
            bool v6512 = (v6510 && v6511);
            uint v6513 = (v6512 ? 0u : 2u);
            uint v6514 = (v6511 ? v6513 : v6501);
            uint v6515 = (v4347 ? 2u : v6514);
            uint v6516 = (v6511 ? v6515 : v6501);
            bool v6517 = (4294967295u != v6516);
            bool v6518 = (0u != v4376);
            bool v6519 = (v6517 && v6518);
            uint v6520 = (v6519 ? 1u : 0u);
            uint v6521 = (v6518 ? v6520 : v6507);
            bool v6522 = (v4380 && v6518);
            bool v6523 = (v4382 ? v6518 : v6522);
            bool v6524 = (v4384 ? v6518 : v6523);
            uint v6525 = (v6524 ? v6521 : v6516);
            uint v6526 = (v6518 ? v6525 : v6516);
            uint v6527 = (8u | v6483);
            bool v6528 = (4294967295u != v6526);
            v6529 = (v6528 ? v6527 : v6483);
            uint v6530 = (4u | v6529);
            v6531 = (v6220 ? v6530 : v326);
            if (v6220)
            {
                v6577 = v6531;
            }
            else
            {
                bool v6533 = (v18 != 1u);
                float v6534 = asfloat(v4690);
                float v6535 = asfloat(v4691);
                float v6536 = asfloat(v4692);
                float v6543 = max(v6534, v6535);
                float v6551 = max(v6543, v6536);
                uint v6552 = (v6533 ? v6531 : 30u);
                float v6553 = (-0.0799999982f + v6551);
                bool v6554 = (v4753 && v4751);
                uint v6555 = (v6554 ? v6552 : 0u);
                float v6558 = (2.70270276f * v6553);
                float v6559 = saturate(v6558);
                bool v6560 = (30u == v6555);
                bool v6561 = (2u == v6555);
                bool v6562 = (13u == v6555);
                uint v6563 = (v6562 ? 3u : 1u);
                bool v6564 = (1.0f == v6559);
                uint v6565 = (4294967295u + v4391);
                bool v6566 = (v6561 || v6560);
                uint v6567 = (v6566 ? 2u : v6563);
                bool v6568 = (0.0500000007f > v4803);
                uint v6569 = (v6529 | v6567);
                bool v6570 = (1u < v6565);
                uint v6571 = (128u | v6569);
                bool v6572 = (v6568 && v6564);
                bool v6573 = (v6570 && v6572);
                uint v6574 = (v6573 ? v6571 : v6569);
                v6577 = v6574;
            }
            float v6584 = WaveReadLaneFirst(asfloat(h_t252_2));
            uint v6585 = asuint(v6584);
            uint v6586 = min(v6585, NULL_SLOT);
            h_RWTexture2D_uint4(v6586)[uint2(v58, v60)] = uint4(v6577, v6577, v6577, v6577);
        }
    }
    return;
}
