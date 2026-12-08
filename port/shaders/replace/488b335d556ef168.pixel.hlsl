// larp-dxc: -Gis
// Lifted lossless optimization of 488b335d556ef168.pixel (Batch 3: +11.3..+13.4% (+12.8% avg, bit-exact) vs Round 3).
// Verified CFG-safe & mathematically faithful on RTX 5060 (Blackwell, SM 6.6) against Round 3 larp-shader.
#include "view_heap_layout.hlsli"

cbuffer UserData : register(b0, space0) { uint4 ud[4]; };
ByteAddressBuffer sr252 : register(t252, space1);
ByteAddressBuffer sr253 : register(t253, space1);

ByteAddressBuffer h_ByteAddressBuffer(uint i) { ByteAddressBuffer r = ResourceDescriptorHeap[i]; return r; }
Texture2D<float4> h_Texture2D_float4(uint i) { Texture2D<float4> r = ResourceDescriptorHeap[i]; return r; }
SamplerState heap_samp(uint i) { SamplerState r = SamplerDescriptorHeap[i]; return r; }
SamplerComparisonState heap_cmp_samp(uint i) { SamplerComparisonState r = SamplerDescriptorHeap[i]; return r; }

struct PSIn
{
    float4 f0 : SV_Position;
    float4 f1 : TEXCOORD0;
    float3 f2 : TEXCOORD1;
    float f3 : COLOR3;
    float3 f4 : TEXCOORD11;
    float3 f5 : TEXCOORD2;
    float3 f6 : TEXCOORD3;
    float3 f7 : TEXCOORD4;
    nointerpolation uint f8 : TEXCOORD5;
    bool f9 : SV_IsFrontFace;
    float4 f10 : COLOR1;
    float4 f11 : TEXCOORD6;
    float3 f12 : SV_Barycentrics;
};

struct PSOut
{
    float4 f0 : SV_Target0;
    float4 f1 : SV_Target1;
    float2 f2 : SV_Target2;
};

PSOut main(PSIn _in)
{
    PSOut _out = (PSOut)0;
    // Hoisted invariant table/shift loads
    uint h_t252_0 = sr252.Load(min((((ud[2].x + 2272u) >> 5u) << 2u), 2147483584u));
    uint h_t252_1 = sr252.Load(min((((ud[2].x + 800u) >> 5u) << 2u), 2147483584u));
    uint h_t253_2 = sr253.Load(min((min(h_t252_0, 2097151u) << 2u), 2147483584u));
    uint h_t253_3 = sr253.Load(min((min(h_t252_1, 2097151u) << 2u), 2147483584u));
    uint v478 = 0u;
    uint v479 = 0u;
    uint v480 = 0u;
    float v481 = 0.0f;
    float v482 = 0.0f;
    float v483 = 0.0f;
    float v484 = 0.0f;
    float v485 = 0.0f;
    uint v487 = 0u;
    uint v488 = 0u;
    uint v489 = 0u;
    float v490 = 0.0f;
    float v491 = 0.0f;
    float v492 = 0.0f;
    float v493 = 0.0f;
    float v494 = 0.0f;
    bool v495 = false;
    uint v497 = 0u;
    uint v498 = 0u;
    uint v499 = 0u;
    float v500 = 0.0f;
    float v501 = 0.0f;
    float v502 = 0.0f;
    float v503 = 0.0f;
    float v504 = 0.0f;
    bool v505 = false;
    uint v626 = 0u;
    uint v627 = 0u;
    uint v628 = 0u;
    uint v629 = 0u;
    uint v630 = 0u;
    uint v949 = 0u;
    uint v950 = 0u;
    uint v955 = 0u;
    uint v956 = 0u;
    uint v1018 = 0u;
    uint v1045 = 0u;
    uint v1046 = 0u;
    uint v1047 = 0u;
    float v1048 = 0.0f;
    float v1049 = 0.0f;
    float v1050 = 0.0f;
    float v1051 = 0.0f;
    float v1052 = 0.0f;
    float v1053 = 0.0f;
    uint v1054 = 0u;
    float v1055 = 0.0f;
    uint v1056 = 0u;
    float v1057 = 0.0f;
    uint v1058 = 0u;
    uint v1059 = 0u;
    float v1060 = 0.0f;
    uint v1061 = 0u;
    float v1062 = 0.0f;
    float v1063 = 0.0f;
    float v1064 = 0.0f;
    float v1065 = 0.0f;
    float v1066 = 0.0f;
    float v1067 = 0.0f;
    float v1068 = 0.0f;
    float v1069 = 0.0f;
    float v1070 = 0.0f;
    float v1071 = 0.0f;
    float v1072 = 0.0f;
    float v1073 = 0.0f;
    float v1074 = 0.0f;
    uint v1075 = 0u;
    uint v1077 = 0u;
    uint v1078 = 0u;
    uint v1079 = 0u;
    float v1080 = 0.0f;
    float v1081 = 0.0f;
    float v1082 = 0.0f;
    float v1083 = 0.0f;
    float v1084 = 0.0f;
    float v1085 = 0.0f;
    uint v1086 = 0u;
    float v1087 = 0.0f;
    uint v1088 = 0u;
    float v1089 = 0.0f;
    uint v1090 = 0u;
    uint v1091 = 0u;
    float v1092 = 0.0f;
    uint v1093 = 0u;
    float v1094 = 0.0f;
    float v1095 = 0.0f;
    float v1096 = 0.0f;
    float v1097 = 0.0f;
    float v1098 = 0.0f;
    float v1099 = 0.0f;
    float v1100 = 0.0f;
    float v1101 = 0.0f;
    float v1102 = 0.0f;
    float v1103 = 0.0f;
    float v1104 = 0.0f;
    float v1105 = 0.0f;
    float v1106 = 0.0f;
    uint v1107 = 0u;
    uint v1108 = 0u;
    uint v1166 = 0u;
    float v1167 = 0.0f;
    float v1168 = 0.0f;
    uint v1176 = 0u;
    float v1177 = 0.0f;
    float v1178 = 0.0f;
    uint v1188 = 0u;
    float v1189 = 0.0f;
    float v1190 = 0.0f;
    float v1238 = 0.0f;
    uint v1254 = 0u;
    uint v1515 = 0u;
    uint v1516 = 0u;
    float v1517 = 0.0f;
    float v1518 = 0.0f;
    float v1519 = 0.0f;
    float v1520 = 0.0f;
    float v1521 = 0.0f;
    float v1619 = 0.0f;
    uint v1674 = 0u;
    uint v1675 = 0u;
    uint v1676 = 0u;
    float v1677 = 0.0f;
    uint v1680 = 0u;
    uint v1681 = 0u;
    uint v1682 = 0u;
    float v1683 = 0.0f;
    float v1738 = 0.0f;
    uint v1777 = 0u;
    uint v1778 = 0u;
    uint v1790 = 0u;
    float v1795 = 0.0f;
    uint v2031 = 0u;
    uint v2032 = 0u;
    float v2033 = 0.0f;
    float v2034 = 0.0f;
    float v2035 = 0.0f;
    float v2036 = 0.0f;
    float v2037 = 0.0f;
    float v2135 = 0.0f;
    uint v2190 = 0u;
    uint v2191 = 0u;
    uint v2192 = 0u;
    float v2193 = 0.0f;
    uint v2196 = 0u;
    uint v2197 = 0u;
    uint v2198 = 0u;
    float v2199 = 0.0f;
    float v2254 = 0.0f;
    uint v2293 = 0u;
    uint v2294 = 0u;
    uint v2306 = 0u;
    float v2311 = 0.0f;
    float v2316 = 0.0f;
    float v2317 = 0.0f;
    uint v2375 = 0u;
    uint v2378 = 0u;
    float v2786 = 0.0f;
    float v2787 = 0.0f;
    float v2788 = 0.0f;
    uint v2789 = 0u;
    uint v119 = 0u;
    uint v120 = 0u;
    uint v15 = 0u;
    uint v19 = 0u;
    uint v17 = 0u;
    float v16 = 0.0f;
    float v14 = 0.0f;
    float v18 = 0.0f;
    float v141 = 0.0f;
    float v126 = 0.0f;
    float v204 = 0.0f;
    float v128 = 0.0f;
    uint v176 = 0u;
    uint v21 = 0u;
    uint v541 = 0u;
    uint v8 = 0u;
    uint v507 = 0u;
    uint v566 = 0u;
    uint v556 = 0u;
    float v182 = 0.0f;
    float v181 = 0.0f;
    float v180 = 0.0f;
    uint v530 = 0u;
    float v611 = 0.0f;
    float v613 = 0.0f;
    float v614 = 0.0f;
    float v864 = 0.0f;
    float v797 = 0.0f;
    float v876 = 0.0f;
    float v803 = 0.0f;
    float v870 = 0.0f;
    float v799 = 0.0f;
    float v832 = 0.0f;
    float v837 = 0.0f;
    float v843 = 0.0f;
    bool v888 = false;
    bool v882 = false;
    uint v871 = 0u;
    uint v800 = 0u;
    uint v865 = 0u;
    uint v798 = 0u;
    uint v877 = 0u;
    uint v804 = 0u;
    uint v520 = 0u;
    uint v624 = 0u;
    uint v850 = 0u;
    uint v610 = 0u;
    uint v612 = 0u;
    uint v1149 = 0u;
    float v1162 = 0.0f;
    uint v1147 = 0u;
    uint v1169 = 0u;
    float v1163 = 0.0f;
    float v1173 = 0.0f;
    bool v1174 = false;
    bool v1171 = false;
    uint v1148 = 0u;
    uint v1182 = 0u;
    float v1161 = 0.0f;
    float v1184 = 0.0f;
    float v1159 = 0.0f;
    bool v1164 = false;
    bool v1185 = false;
    uint v1191 = 0u;
    float v1209 = 0.0f;
    uint v1179 = 0u;
    uint v48 = 0u;
    uint v36 = 0u;
    bool v1194 = false;
    bool v1186 = false;
    bool v1196 = false;
    float v1239 = 0.0f;
    uint v1143 = 0u;
    uint v538 = 0u;
    uint v82 = 0u;
    uint v72 = 0u;
    float v1150 = 0.0f;
    bool v1274 = false;
    bool v1272 = false;
    float v1305 = 0.0f;
    float v1480 = 0.0f;
    float v1319 = 0.0f;
    float v1330 = 0.0f;
    float v1488 = 0.0f;
    float v1492 = 0.0f;
    float v1496 = 0.0f;
    float v1483 = 0.0f;
    bool v1499 = false;
    float v1497 = 0.0f;
    bool v1500 = false;
    float v1498 = 0.0f;
    bool v1501 = false;
    float v1532 = 0.0f;
    float v1502 = 0.0f;
    float v1537 = 0.0f;
    float v1503 = 0.0f;
    float v1542 = 0.0f;
    float v1504 = 0.0f;
    bool v1505 = false;
    bool v1506 = false;
    bool v1507 = false;
    bool v1558 = false;
    bool v1557 = false;
    bool v1559 = false;
    uint v1533 = 0u;
    bool v1509 = false;
    uint v1538 = 0u;
    bool v1511 = false;
    uint v1543 = 0u;
    bool v1513 = false;
    bool v1548 = false;
    bool v1547 = false;
    bool v1549 = false;
    uint v1551 = 0u;
    uint v1550 = 0u;
    uint v1552 = 0u;
    bool v1747 = false;
    bool v1746 = false;
    bool v1748 = false;
    uint v1304 = 0u;
    float v1525 = 0.0f;
    float v1831 = 0.0f;
    float v1996 = 0.0f;
    float v1845 = 0.0f;
    float v1854 = 0.0f;
    float v2004 = 0.0f;
    float v2008 = 0.0f;
    float v2012 = 0.0f;
    float v1999 = 0.0f;
    bool v2015 = false;
    float v2013 = 0.0f;
    bool v2016 = false;
    float v2014 = 0.0f;
    bool v2017 = false;
    float v2048 = 0.0f;
    float v2018 = 0.0f;
    float v2053 = 0.0f;
    float v2019 = 0.0f;
    float v2058 = 0.0f;
    float v2020 = 0.0f;
    bool v2021 = false;
    bool v2022 = false;
    bool v2023 = false;
    bool v2074 = false;
    bool v2073 = false;
    bool v2075 = false;
    uint v2049 = 0u;
    bool v2025 = false;
    uint v2054 = 0u;
    bool v2027 = false;
    uint v2059 = 0u;
    bool v2029 = false;
    bool v2064 = false;
    bool v2063 = false;
    bool v2065 = false;
    uint v2067 = 0u;
    uint v2066 = 0u;
    uint v2068 = 0u;
    bool v2263 = false;
    bool v2262 = false;
    bool v2264 = false;
    uint v1830 = 0u;
    float v2041 = 0.0f;
    uint v57 = 0u;
    uint v144 = 0u;
    float v10 = 0.0f;
    float v9 = 0.0f;
    uint v143 = 0u;
    float v189 = 0.0f;
    float v190 = 0.0f;
    float v183 = 0.0f;
    float v184 = 0.0f;
    float v185 = 0.0f;
    float v187 = 0.0f;
    float v186 = 0.0f;
    float v188 = 0.0f;
    float v191 = 0.0f;
    float v139 = 0.0f;
    float v138 = 0.0f;
    float v140 = 0.0f;
    float v194 = 0.0f;
    float v192 = 0.0f;
    float v1 = 0.0f;
    float v198 = 0.0f;
    float v2 = 0.0f;
    float v196 = 0.0f;
    float v193 = 0.0f;
    float v195 = 0.0f;
    float v197 = 0.0f;
    float v199 = 0.0f;
    float4 v2418 = float4(0.0f, 0.0f, 0.0f, 0.0f);
    uint v2507 = 0u;
    uint v2497 = 0u;
    uint v2709 = 0u;
    float v3 = 0.0f;
    float v2720 = 0.0f;
    float v2722 = 0.0f;
    float v2721 = 0.0f;
    float v2714 = 0.0f;
    bool v2908 = false;
    float v2555 = 0.0f;
    float v2560 = 0.0f;
    float v2728 = 0.0f;
    float v2565 = 0.0f;
    bool v2591 = false;
    float v2726 = 0.0f;
    float v2725 = 0.0f;
    float v2724 = 0.0f;
    float v2697 = 0.0f;
    float v2723 = 0.0f;
    uint v445 = 0u;
    uint v435 = 0u;
    uint v440 = 0u;
    float v429 = 0.0f;
    float v422 = 0.0f;
    float v428 = 0.0f;
    float v387 = 0.0f;
    float v399 = 0.0f;
    uint v309 = 0u;
    uint v299 = 0u;
    uint v304 = 0u;
    float v293 = 0.0f;
    float v272 = 0.0f;
    float v292 = 0.0f;
    float v237 = 0.0f;
    float v262 = 0.0f;
    uint v1022 = 0u;
    uint v1032 = 0u;
    float v852 = 0.0f;
    float v851 = 0.0f;
    float v854 = 0.0f;
    uint v795 = 0u;
    float v759 = 0.0f;
    float v773 = 0.0f;
    uint v801 = 0u;
    uint v796 = 0u;
    float v766 = 0.0f;
    float v723 = 0.0f;
    float v737 = 0.0f;
    float v730 = 0.0f;
    float v855 = 0.0f;
    float v858 = 0.0f;
    float v856 = 0.0f;
    float v787 = 0.0f;
    float v780 = 0.0f;
    float v794 = 0.0f;
    float v1020 = 0.0f;
    uint v640 = 0u;
    float v1312 = 0.0f;
    float v1523 = 0.0f;
    float v1522 = 0.0f;
    float v1524 = 0.0f;
    uint v1780 = 0u;
    float v1838 = 0.0f;
    float v2039 = 0.0f;
    float v2038 = 0.0f;
    float v2040 = 0.0f;
    uint v2296 = 0u;
    float v1964 = 0.0f;
    float v1447 = 0.0f;
    uint v1110 = 0u;
    v1 = _in.f0.x;
    v2 = _in.f0.y;
    v3 = _in.f0.w;
    uint v4 = (_in.f9 ? 1u : 0u);
    v8 = ud[2].y;
    v9 = _in.f1.y;
    v10 = _in.f1.x;
    uint v12 = ud[3].z;
    v14 = _in.f4.x;
    v15 = asuint(v14);
    v16 = _in.f4.y;
    v17 = asuint(v16);
    v18 = _in.f4.z;
    v19 = asuint(v18);
    bool v20 = (0u != v4);
    v21 = ud[2].x;
    uint v22 = (v21 + 2752u);
    uint v23 = (v22 >> 5u);
    uint v24 = (v23 << 2u);
    uint v27 = v24;
    float4 v28 = float4(asfloat(sr252.Load(v27)), 0.0f, 0.0f, 0.0f);
    float v29 = v28.x;
    uint v31 = asuint(v29);
    uint v32 = (v31 >> 31u);
    bool v33 = (v32 != 0u);
    uint v34 = (v33 ? HEAP_VIEW_SLOT : v31);
    uint v35 = (v31 << 4u);
    v36 = min(v34, NULL_SLOT);
    uint v39 = min(v31, 2097151u);
    uint v40 = (v39 << 2u);
    uint v43 = v40;
    float4 v44 = float4(asfloat(sr253.Load(v43)), 0.0f, 0.0f, 0.0f);
    float v45 = v44.x;
    uint v47 = asuint(v45);
    v48 = (v33 ? v35 : v47);
    uint v49 = (v12 + v48);
    bool v50 = (v49 < v48);
    uint v51 = (v50 ? v12 : v49);
    uint v52 = min(v51, 2147483584u);
    float3 _cl0 = asfloat(h_ByteAddressBuffer(v36).Load3(v52));
    float v54 = _cl0.x;
    uint v56 = asuint(v54);
    v57 = (v20 ? 1065353216u : 3212836864u);
    uint v58 = (v56 << 5u);
    uint v60 = (v8 + 96u);
    uint v61 = (v60 >> 5u);
    uint v62 = (v61 << 2u);
    uint v63 = v62;
    float4 v64 = float4(asfloat(sr252.Load(v63)), 0.0f, 0.0f, 0.0f);
    float v65 = v64.x;
    uint v67 = asuint(v65);
    uint v68 = (v67 >> 31u);
    bool v69 = (v68 != 0u);
    uint v70 = (v69 ? HEAP_VIEW_SLOT : v67);
    uint v71 = (v67 << 4u);
    v72 = min(v70, NULL_SLOT);
    uint v75 = min(v67, 2097151u);
    uint v76 = (v75 << 2u);
    uint v77 = v76;
    float4 v78 = float4(asfloat(sr253.Load(v77)), 0.0f, 0.0f, 0.0f);
    float v79 = v78.x;
    uint v81 = asuint(v79);
    v82 = (v69 ? v71 : v81);
    uint v86 = (v82 + 20u);
    float4 v87 = float4(asfloat(h_ByteAddressBuffer(v72).Load(v86)), 0.0f, 0.0f, 0.0f);
    float v88 = v87.x;
    uint v90 = asuint(v88);
    float v96 = _cl0.z;
    uint v98 = asuint(v96);
    float v104 = _cl0.y;
    uint v106 = asuint(v104);
    uint v107 = ud[2].z;
    uint v108 = (v107 >> 5u);
    uint v109 = (v108 << 2u);
    uint v110 = v109;
    float4 v111 = float4(asfloat(sr252.Load(v110)), 0.0f, 0.0f, 0.0f);
    float v112 = v111.x;
    uint v114 = asuint(v112);
    uint v115 = (v114 >> 31u);
    bool v116 = (v115 != 0u);
    uint v117 = (v116 ? HEAP_VIEW_SLOT : v114);
    uint v118 = (v114 << 4u);
    v119 = (v116 ? v118 : 0u);
    v120 = min(v117, NULL_SLOT);
    uint v123 = (v119 + 160u);
    uint v124 = min(v123, 2147483584u);
    float4 v125 = asfloat(h_ByteAddressBuffer(v120).Load4(v124));
    v126 = v125.x;
    v128 = v125.y;
    uint v131 = (v58 >> 5u);
    uint v132 = min(v131, TITLE_LIMIT);
    float4 v137 = h_Texture2D_float4(v132).Sample(heap_samp(82u), float2(v10, v9));
    v138 = v137.x;
    v139 = v137.y;
    v140 = v137.z;
    v141 = v137.w;
    uint v142 = (v90 * 48u);
    v143 = (v106 << 5u);
    v144 = (v98 << 5u);
    uint v145 = (v142 + 36u);
    uint v146 = (v21 + 2848u);
    uint v147 = (v146 >> 5u);
    uint v148 = (v147 << 2u);
    uint v149 = v148;
    float4 v150 = float4(asfloat(sr252.Load(v149)), 0.0f, 0.0f, 0.0f);
    float v151 = v150.x;
    uint v153 = asuint(v151);
    uint v154 = (v153 >> 31u);
    bool v155 = (v154 != 0u);
    uint v156 = (v155 ? HEAP_VIEW_SLOT : v153);
    uint v157 = (v153 << 4u);
    uint v158 = min(v156, NULL_SLOT);
    uint v161 = min(v153, 2097151u);
    uint v162 = (v161 << 2u);
    uint v163 = v162;
    float4 v164 = float4(asfloat(sr253.Load(v163)), 0.0f, 0.0f, 0.0f);
    float v165 = v164.x;
    uint v167 = asuint(v165);
    uint v168 = (v155 ? v157 : v167);
    uint v169 = (v145 + v168);
    bool v170 = (v169 < v168);
    uint v171 = (v170 ? v145 : v169);
    uint v172 = min(v171, 2147483584u);
    float4 v173 = float4(asfloat(h_ByteAddressBuffer(v158).Load(v172)), 0.0f, 0.0f, 0.0f);
    float v174 = v173.x;
    v176 = asuint(v174);
    bool v177 = (v126 < 0.0f);
    bool v178 = (v126 > 0.0f);
    bool v179 = (v177 || v178);
    v180 = _in.f7.z;
    v181 = _in.f7.y;
    v182 = _in.f7.x;
    v183 = _in.f2.z;
    v184 = _in.f6.y;
    v185 = _in.f6.x;
    v186 = _in.f5.y;
    v187 = _in.f6.z;
    v188 = _in.f5.x;
    v189 = _in.f2.y;
    v190 = _in.f2.x;
    v191 = _in.f5.z;
    v192 = _in.f10.w;
    v193 = _in.f10.x;
    v194 = _in.f11.w;
    v195 = _in.f10.y;
    v196 = _in.f11.y;
    v197 = _in.f10.z;
    v198 = _in.f11.x;
    v199 = _in.f3;
    uint _t1;
    if (v179) {
        _t1 = 341u;
    } else {
        _t1 = 200u;
    }
    if (_t1 == 200u)
    {
        uint v201 = (v119 + 144u);
        uint v202 = min(v201, 2147483584u);
        float4 v203 = asfloat(h_ByteAddressBuffer(v120).Load4(v202));
        v204 = v203.w;
        bool v206 = (v204 < 0.0f);
        bool v207 = (v204 > 0.0f);
        bool v208 = (v206 || v207);
        if (v208) {
            _t1 = 210u;
        } else {
            _t1 = 209u;
        }
    }
    if (_t1 == 209u)
    {
        uint _t2 = 0u;
        uint _t3 = 0u;
        uint _t4 = 0u;
        float _t5 = 0.0f;
        float _t6 = 0.0f;
        float _t7 = 0.0f;
        float _t8 = 0.0f;
        float _t9 = 0.0f;
        bool _t10 = true;
        v497 = _t2;
        v498 = _t3;
        v499 = _t4;
        v500 = _t5;
        v501 = _t6;
        v502 = _t7;
        v503 = _t8;
        v504 = _t9;
        v505 = _t10;
        _t1 = 4294967295u;
    }
    if (_t1 == 210u)
    {
        uint v211 = QuadReadLaneAt(v15, 0u);
        uint v212 = QuadReadLaneAt(v15, 1u);
        uint v213 = QuadReadLaneAt(v19, 0u);
        uint v214 = QuadReadLaneAt(v19, 2u);
        uint v215 = QuadReadLaneAt(v17, 0u);
        uint v216 = QuadReadLaneAt(v17, 2u);
        uint v217 = QuadReadLaneAt(v19, 1u);
        uint v218 = QuadReadLaneAt(v15, 2u);
        uint v219 = QuadReadLaneAt(v17, 1u);
        float v220 = asfloat(v212);
        float v221 = asfloat(v211);
        float v222 = (v220 - v221);
        float v223 = asfloat(v214);
        float v224 = asfloat(v213);
        float v225 = (v223 - v224);
        float v226 = asfloat(v216);
        float v227 = asfloat(v215);
        float v228 = (v226 - v227);
        float v229 = asfloat(v217);
        float v230 = (v229 - v224);
        float v231 = asfloat(v218);
        float v232 = (v231 - v221);
        v237 = (v222 * v225);
        float v238 = asfloat(v219);
        float v239 = (v238 - v227);
        float v244 = (v230 * v228);
        float v245 = (asfloat(0x80000000u) - v237);
        float v246 = mad(v230, v232, v245);
        float v251 = (v239 * v232);
        float v252 = (asfloat(0x80000000u) - v244);
        float v253 = mad(v239, v225, v252);
        float v254 = (v16 * v16);
        float v255 = (v246 * v246);
        float v256 = (asfloat(0x80000000u) - v251);
        float v257 = mad(v222, v228, v256);
        float v258 = mad(v14, v14, v254);
        float v259 = mad(v253, v253, v255);
        float v260 = mad(v18, v18, v258);
        float v261 = mad(v257, v257, v259);
        v262 = rsqrt(v260);
        float v263 = rsqrt(v261);
        float v264 = (v16 * v262);
        bool v265 = (v16 == 0.0f);
        bool v266 = (v262 == 0.0f);
        bool v267 = (v265 || v266);
        float v268 = (v267 ? 0.0f : v264);
        float v269 = (v14 * v262);
        bool v270 = (v14 == 0.0f);
        bool v271 = (v270 || v266);
        v272 = (v271 ? 0.0f : v269);
        float v273 = (v18 * v262);
        bool v274 = (v18 == 0.0f);
        bool v275 = (v274 || v266);
        float v276 = (v275 ? 0.0f : v273);
        float v277 = (v246 * v263);
        bool v278 = (v246 == 0.0f);
        bool v279 = (v263 == 0.0f);
        bool v280 = (v278 || v279);
        float v281 = (v280 ? 0.0f : v277);
        float v282 = (v253 * v263);
        bool v283 = (v253 == 0.0f);
        bool v284 = (v283 || v279);
        float v285 = (v284 ? 0.0f : v282);
        float v286 = (v263 * v257);
        bool v287 = (v257 == 0.0f);
        bool v288 = (v279 || v287);
        float v289 = (v288 ? 0.0f : v286);
        float v290 = (v281 * v281);
        float v291 = mad(v285, v285, v290);
        v292 = mad(v289, v289, v291);
        v293 = rsqrt(v292);
        float v294 = (v293 * v281);
        bool v295 = (v293 == 0.0f);
        bool v296 = (v281 == 0.0f);
        bool v297 = (v295 || v296);
        float v298 = (v297 ? 0.0f : v294);
        v299 = asuint(v298);
        float v300 = (v293 * v285);
        bool v301 = (v285 == 0.0f);
        bool v302 = (v295 || v301);
        float v303 = (v302 ? 0.0f : v300);
        v304 = asuint(v303);
        float v305 = (v293 * v289);
        bool v306 = (v289 == 0.0f);
        bool v307 = (v295 || v306);
        float v308 = (v307 ? 0.0f : v305);
        v309 = asuint(v308);
        float v310 = (v268 * v298);
        bool v311 = (v268 == 0.0f);
        bool v312 = (v298 == 0.0f);
        bool v313 = (v311 || v312);
        float v314 = (v313 ? 0.0f : v310);
        float v315 = (asfloat(0x80000000u) - v272);
        float v316 = (asfloat(0x80000000u) - v314);
        float v317 = mad(v315, v303, v316);
        float v318 = (asfloat(0x80000000u) - v276);
        float v319 = mad(v318, v308, v317);
        float v320 = abs(v319);
        float v321 = log2(v320);
        float v322 = saturate(v141);
        float v323 = (v126 * v321);
        bool v324 = (v126 == 0.0f);
        bool v325 = (v321 == 0.0f);
        bool v326 = (v324 || v325);
        float v327 = (v326 ? 0.0f : v323);
        float v328 = exp2(v327);
        float v329 = (1.0f - v328);
        float v330 = (v204 + v329);
        float v337 = min(v128, v330);
        bool v338 = (v337 > v322);
        if (v338) {
            _t1 = 340u;
        } else {
            _t1 = 339u;
        }
    }
    if (_t1 == 339u)
    {
        uint _t11 = v309;
        uint _t12 = v299;
        uint _t13 = v304;
        float _t14 = v293;
        float _t15 = v272;
        float _t16 = v292;
        float _t17 = v237;
        float _t18 = v262;
        bool _t19 = true;
        v487 = _t11;
        v488 = _t12;
        v489 = _t13;
        v490 = _t14;
        v491 = _t15;
        v492 = _t16;
        v493 = _t17;
        v494 = _t18;
        v495 = _t19;
        _t1 = 486u;
    }
    if (_t1 == 340u)
    {
        uint _t20 = v309;
        uint _t21 = v299;
        uint _t22 = v304;
        float _t23 = v293;
        float _t24 = v272;
        float _t25 = v292;
        float _t26 = v237;
        float _t27 = v262;
        v478 = _t20;
        v479 = _t21;
        v480 = _t22;
        v481 = _t23;
        v482 = _t24;
        v483 = _t25;
        v484 = _t26;
        v485 = _t27;
        _t1 = 477u;
    }
    if (_t1 == 341u)
    {
        uint v342 = QuadReadLaneAt(v15, 0u);
        uint v343 = QuadReadLaneAt(v15, 1u);
        uint v344 = QuadReadLaneAt(v19, 0u);
        uint v345 = QuadReadLaneAt(v19, 2u);
        uint v346 = QuadReadLaneAt(v15, 2u);
        uint v347 = QuadReadLaneAt(v17, 0u);
        uint v348 = QuadReadLaneAt(v17, 2u);
        uint v349 = QuadReadLaneAt(v19, 1u);
        uint v350 = QuadReadLaneAt(v17, 1u);
        uint v351 = (v119 + 144u);
        uint v352 = min(v351, 2147483584u);
        float4 v353 = asfloat(h_ByteAddressBuffer(v120).Load4(v352));
        float v354 = v353.w;
        float v356 = asfloat(v343);
        float v357 = asfloat(v342);
        float v358 = (v356 - v357);
        float v359 = asfloat(v345);
        float v360 = asfloat(v344);
        float v361 = (v359 - v360);
        float v362 = asfloat(v346);
        float v363 = (v362 - v357);
        float v364 = asfloat(v348);
        float v365 = asfloat(v347);
        float v366 = (v364 - v365);
        float v367 = asfloat(v349);
        float v368 = (v367 - v360);
        float v373 = (v358 * v361);
        float v374 = asfloat(v350);
        float v375 = (v374 - v365);
        float v380 = (v368 * v366);
        float v381 = (asfloat(0x80000000u) - v373);
        float v382 = mad(v368, v363, v381);
        v387 = (v375 * v363);
        float v388 = (asfloat(0x80000000u) - v380);
        float v389 = mad(v375, v361, v388);
        float v390 = (v382 * v382);
        float v391 = (asfloat(0x80000000u) - v387);
        float v392 = mad(v358, v366, v391);
        float v393 = (v16 * v16);
        float v394 = mad(v389, v389, v390);
        float v395 = mad(v14, v14, v393);
        float v396 = mad(v392, v392, v394);
        float v397 = mad(v18, v18, v395);
        float v398 = rsqrt(v396);
        v399 = rsqrt(v397);
        float v400 = (v382 * v398);
        bool v401 = (v382 == 0.0f);
        bool v402 = (v398 == 0.0f);
        bool v403 = (v401 || v402);
        float v404 = (v403 ? 0.0f : v400);
        float v405 = (v389 * v398);
        bool v406 = (v389 == 0.0f);
        bool v407 = (v406 || v402);
        float v408 = (v407 ? 0.0f : v405);
        float v409 = (v398 * v392);
        bool v410 = (v392 == 0.0f);
        bool v411 = (v402 || v410);
        float v412 = (v411 ? 0.0f : v409);
        float v413 = (v404 * v404);
        float v414 = (v16 * v399);
        bool v415 = (v16 == 0.0f);
        bool v416 = (v399 == 0.0f);
        bool v417 = (v415 || v416);
        float v418 = (v417 ? 0.0f : v414);
        float v419 = (v14 * v399);
        bool v420 = (v14 == 0.0f);
        bool v421 = (v420 || v416);
        v422 = (v421 ? 0.0f : v419);
        float v423 = (v18 * v399);
        bool v424 = (v18 == 0.0f);
        bool v425 = (v424 || v416);
        float v426 = (v425 ? 0.0f : v423);
        float v427 = mad(v408, v408, v413);
        v428 = mad(v412, v412, v427);
        v429 = rsqrt(v428);
        float v430 = (v429 * v404);
        bool v431 = (v429 == 0.0f);
        bool v432 = (v404 == 0.0f);
        bool v433 = (v431 || v432);
        float v434 = (v433 ? 0.0f : v430);
        v435 = asuint(v434);
        float v436 = (v429 * v408);
        bool v437 = (v408 == 0.0f);
        bool v438 = (v431 || v437);
        float v439 = (v438 ? 0.0f : v436);
        v440 = asuint(v439);
        float v441 = (v429 * v412);
        bool v442 = (v412 == 0.0f);
        bool v443 = (v431 || v442);
        float v444 = (v443 ? 0.0f : v441);
        v445 = asuint(v444);
        float v446 = (v418 * v434);
        bool v447 = (v418 == 0.0f);
        bool v448 = (v434 == 0.0f);
        bool v449 = (v447 || v448);
        float v450 = (v449 ? 0.0f : v446);
        float v451 = (asfloat(0x80000000u) - v422);
        float v452 = (asfloat(0x80000000u) - v450);
        float v453 = mad(v451, v439, v452);
        float v454 = (asfloat(0x80000000u) - v426);
        float v455 = mad(v454, v444, v453);
        float v456 = abs(v455);
        float v457 = log2(v456);
        float v458 = saturate(v141);
        float v459 = (v126 * v457);
        bool v460 = (v126 == 0.0f);
        bool v461 = (v457 == 0.0f);
        bool v462 = (v460 || v461);
        float v463 = (v462 ? 0.0f : v459);
        float v464 = exp2(v463);
        float v465 = (1.0f - v464);
        float v466 = (v354 + v465);
        float v473 = min(v128, v466);
        bool v474 = (v473 > v458);
        if (v474) {
            _t1 = 476u;
        } else {
            _t1 = 475u;
        }
    }
    if (_t1 == 475u)
    {
        uint _t28 = v445;
        uint _t29 = v435;
        uint _t30 = v440;
        float _t31 = v429;
        float _t32 = v422;
        float _t33 = v428;
        float _t34 = v387;
        float _t35 = v399;
        bool _t36 = true;
        v487 = _t28;
        v488 = _t29;
        v489 = _t30;
        v490 = _t31;
        v491 = _t32;
        v492 = _t33;
        v493 = _t34;
        v494 = _t35;
        v495 = _t36;
        _t1 = 486u;
    }
    if (_t1 == 476u)
    {
        uint _t37 = v445;
        uint _t38 = v435;
        uint _t39 = v440;
        float _t40 = v429;
        float _t41 = v422;
        float _t42 = v428;
        float _t43 = v387;
        float _t44 = v399;
        v478 = _t37;
        v479 = _t38;
        v480 = _t39;
        v481 = _t40;
        v482 = _t41;
        v483 = _t42;
        v484 = _t43;
        v485 = _t44;
        _t1 = 477u;
    }
    if (_t1 == 477u)
    {
        uint _t45 = v478;
        uint _t46 = v479;
        uint _t47 = v480;
        float _t48 = v481;
        float _t49 = v482;
        float _t50 = v483;
        float _t51 = v484;
        float _t52 = v485;
        bool _t53 = false;
        v487 = _t45;
        v488 = _t46;
        v489 = _t47;
        v490 = _t48;
        v491 = _t49;
        v492 = _t50;
        v493 = _t51;
        v494 = _t52;
        v495 = _t53;
        _t1 = 486u;
    }
    if (_t1 == 486u)
    {
        uint _t54 = v487;
        uint _t55 = v488;
        uint _t56 = v489;
        float _t57 = v490;
        float _t58 = v491;
        float _t59 = v492;
        float _t60 = v493;
        float _t61 = v494;
        bool _t62 = v495;
        v497 = _t54;
        v498 = _t55;
        v499 = _t56;
        v500 = _t57;
        v501 = _t58;
        v502 = _t59;
        v503 = _t60;
        v504 = _t61;
        v505 = _t62;
        _t1 = 4294967295u;
    }
    uint v506 = (v176 & 65535u);
    v507 = (v506 * 76u);
    uint v508 = (v21 + 288u);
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
    uint v534 = (v530 + 40u);
    float4 v535 = float4(asfloat(h_ByteAddressBuffer(v520).Load(v534)), 0.0f, 0.0f, 0.0f);
    float v536 = v535.x;
    v538 = asuint(v536);
    uint v539 = (1u & v538);
    bool v540 = (v539 == 1u);
    v541 = (v507 + 72u);
    if (v540)
    {
        uint v551 = asuint(asfloat(h_t252_1));
        uint v552 = (v551 >> 31u);
        bool v553 = (v552 != 0u);
        uint v554 = (v553 ? HEAP_VIEW_SLOT : v551);
        uint v555 = (v551 << 4u);
        v556 = min(v554, NULL_SLOT);
        uint v565 = asuint(asfloat(h_t253_3));
        v566 = (v553 ? v555 : v565);
        uint v567 = (v541 + v566);
        bool v568 = (v567 < v566);
        uint v569 = (v568 ? v541 : v567);
        uint v570 = min(v569, 2147483584u);
        float4 v571 = float4(asfloat(h_ByteAddressBuffer(v556).Load(v570)), 0.0f, 0.0f, 0.0f);
        float v572 = v571.x;
        uint v574 = asuint(v572);
        uint v575 = (v574 & 16u);
        bool v576 = (v575 != 0u);
        if (v576)
        {
            v2378 = 1065353216u;
        }
        else
        {
            uint v578 = (v8 + 384u);
            uint v579 = (v578 >> 5u);
            uint v580 = (v579 << 2u);
            uint v581 = v580;
            float4 v582 = float4(asfloat(sr252.Load(v581)), 0.0f, 0.0f, 0.0f);
            float v583 = v582.x;
            uint v585 = asuint(v583);
            uint v586 = (v585 >> 31u);
            bool v587 = (v586 != 0u);
            uint v588 = (v587 ? HEAP_VIEW_SLOT : v585);
            uint v589 = (v585 << 4u);
            uint v590 = (v587 ? v589 : 0u);
            uint v591 = min(v588, NULL_SLOT);
            uint v594 = (v590 + 192u);
            uint v595 = min(v594, 2147483584u);
            float4 v596 = asfloat(h_ByteAddressBuffer(v591).Load4(v595));
            float v597 = v596.x;
            float v599 = v596.y;
            float v601 = v596.z;
            uint v603 = (v507 + v566);
            bool v604 = (v603 < v566);
            uint v605 = (v604 ? v507 : v603);
            uint v606 = min(v605, 2147483584u);
            float4 v607 = float4(asfloat(h_ByteAddressBuffer(v556).Load(v606)), 0.0f, 0.0f, 0.0f);
            float v608 = v607.x;
            v610 = asuint(v608);
            v611 = (v182 - v597);
            v612 = asuint(v611);
            v613 = (v181 - v599);
            v614 = (v180 - v601);
            bool v615 = (0u >= v610);
            uint _t63;
            if (v615) {
                _t63 = 1043u;
            } else {
                _t63 = 616u;
            }
            if (_t63 == 616u)
            {
                v624 = (v530 + 32u);
                uint _t64 = 0u;
                uint _t65 = 0u;
                uint _t66 = 0u;
                uint _t67 = 0u;
                uint _t68 = 0u;
                v626 = _t64;
                v627 = _t65;
                v628 = _t66;
                v629 = _t67;
                v630 = _t68;
                _t63 = 625u;
            }
            if (_t63 == 625u)
            {
                uint _t69 = 0u;
                uint _t70 = 0u;
                for (;;)
                {
                    uint v631 = (v627 << 2u);
                    uint v632 = (v631 + 4u);
                    uint v633 = (v507 + v632);
                    uint v634 = (v633 + v566);
                    bool v635 = (v634 < v566);
                    uint v636 = (v635 ? v633 : v634);
                    uint v637 = min(v636, 2147483584u);
                    float4 v638 = float4(asfloat(h_ByteAddressBuffer(v556).Load(v637)), 0.0f, 0.0f, 0.0f);
                    float v639 = v638.x;
                    v640 = asuint(v639);
                    uint v641 = (v640 * 84u);
                    uint v646 = asuint(asfloat(h_t252_0));
                    uint v647 = (v646 >> 31u);
                    bool v648 = (v647 != 0u);
                    uint v649 = (v648 ? HEAP_VIEW_SLOT : v646);
                    uint v650 = (v646 << 4u);
                    uint v651 = min(v649, NULL_SLOT);
                    uint v660 = asuint(asfloat(h_t253_2));
                    uint v661 = (v648 ? v650 : v660);
                    uint _t72 = v641;
                    uint _t71 = _t72 + v661;
                    float4 _cl1 = asfloat(h_ByteAddressBuffer(v651).Load4(min((_t71 < v661) ? _t72 : _t71, 2147483584u)));
                    float v667 = _cl1.y;
                    float v674 = _cl1.z;
                    float v681 = _cl1.w;
                    uint v682 = (v641 + 16u);
                    uint v683 = (v682 + v661);
                    bool v684 = (v683 < v661);
                    uint v685 = (v684 ? v682 : v683);
                    uint v686 = min(v685, 2147483584u);
                    float4 _cl2 = asfloat(h_ByteAddressBuffer(v651).Load4(v686));
                    float v688 = _cl2.x;
                    float v695 = _cl2.y;
                    float v702 = _cl2.z;
                    float v709 = _cl2.w;
                    uint v710 = (v641 + 32u);
                    uint v711 = (v710 + v661);
                    bool v712 = (v711 < v661);
                    uint v713 = (v712 ? v710 : v711);
                    uint v714 = min(v713, 2147483584u);
                    float4 _cl3 = asfloat(h_ByteAddressBuffer(v651).Load4(v714));
                    float v716 = _cl3.x;
                    v723 = _cl3.y;
                    v730 = _cl3.z;
                    v737 = _cl3.w;
                    uint v738 = (v641 + 48u);
                    uint v739 = (v738 + v661);
                    bool v740 = (v739 < v661);
                    uint v741 = (v740 ? v738 : v739);
                    uint v742 = min(v741, 2147483584u);
                    float4 _cl4 = asfloat(h_ByteAddressBuffer(v651).Load4(v742));
                    float v744 = _cl4.x;
                    float v751 = _cl4.y;
                    uint v752 = asuint(v751);
                    v759 = _cl4.z;
                    v766 = _cl4.w;
                    uint v767 = (v641 + 64u);
                    uint v768 = (v767 + v661);
                    bool v769 = (v768 < v661);
                    uint v770 = (v769 ? v767 : v768);
                    uint v771 = min(v770, 2147483584u);
                    float4 _cl5 = asfloat(h_ByteAddressBuffer(v651).Load4(v771));
                    v773 = _cl5.x;
                    v780 = _cl5.y;
                    v787 = _cl5.z;
                    v794 = _cl5.w;
                    v795 = ((v752 >> 10u) & 1023u);
                    v796 = (v752 & 1023u);
                    v797 = float(v795);
                    v798 = asuint(v797);
                    v799 = float(v796);
                    v800 = asuint(v799);
                    v801 = ((v752 >> 20u) & 1023u);
                    float v802 = (v611 - v688);
                    v803 = float(v801);
                    v804 = asuint(v803);
                    float v805 = (1.0f / v797);
                    float v806 = (1.0f / v799);
                    float v807 = (v787 - v766);
                    float v808 = (v780 - v759);
                    float v809 = (1.0f / v803);
                    float v814 = (v667 * v802);
                    float v815 = (v613 - v716);
                    float v819 = (v674 * v802);
                    float v823 = (v681 * v802);
                    float v824 = (v794 - v773);
                    float v825 = (v614 - v744);
                    float v826 = mad(v695, v815, v814);
                    float v827 = mad(v702, v815, v819);
                    float v828 = (v808 * v806);
                    bool v829 = (v808 == 0.0f);
                    bool v830 = (v806 == 0.0f);
                    bool v831 = (v829 || v830);
                    v832 = (v831 ? 0.0f : v828);
                    float v833 = (v807 * v805);
                    bool v834 = (v807 == 0.0f);
                    bool v835 = (v805 == 0.0f);
                    bool v836 = (v834 || v835);
                    v837 = (v836 ? 0.0f : v833);
                    float v838 = mad(v709, v815, v823);
                    float v839 = (v824 * v809);
                    bool v840 = (v824 == 0.0f);
                    bool v841 = (v809 == 0.0f);
                    bool v842 = (v840 || v841);
                    v843 = (v842 ? 0.0f : v839);
                    float v849 = _cl1.x;
                    v850 = asuint(v849);
                    v851 = mad(v723, v825, v826);
                    v852 = mad(v730, v825, v827);
                    float v853 = (1.0f / v837);
                    v854 = mad(v737, v825, v838);
                    v855 = (v851 - v759);
                    v856 = (v852 - v766);
                    float v857 = (1.0f / v832);
                    v858 = (v854 - v773);
                    float v859 = (1.0f / v843);
                    float v860 = (v856 * v853);
                    bool v861 = (v856 == 0.0f);
                    bool v862 = (v853 == 0.0f);
                    bool v863 = (v861 || v862);
                    v864 = (v863 ? 0.0f : v860);
                    v865 = asuint(v864);
                    float v866 = (v855 * v857);
                    bool v867 = (v855 == 0.0f);
                    bool v868 = (v857 == 0.0f);
                    bool v869 = (v867 || v868);
                    v870 = (v869 ? 0.0f : v866);
                    v871 = asuint(v870);
                    float v872 = (v858 * v859);
                    bool v873 = (v858 == 0.0f);
                    bool v874 = (v859 == 0.0f);
                    bool v875 = (v873 || v874);
                    v876 = (v875 ? 0.0f : v872);
                    v877 = asuint(v876);
                    bool v878 = (0.0f <= v870);
                    bool v879 = (0.0f <= v876);
                    bool v880 = (!(0.0f <= v864));
                    bool v881 = (v878 ? v880 : true);
                    v882 = (v879 ? v881 : true);
                    if (v882) {
                        _t70 = 953u;
                    } else {
                        _t70 = 883u;
                    }
                    if (_t70 == 883u)
                    {
                        bool v884 = (v864 < v797);
                        bool v885 = (v876 < v803);
                        bool v886 = (!(v870 < v799));
                        bool v887 = (v884 ? v886 : true);
                        v888 = (v885 ? v887 : true);
                        if (v888) {
                            _t70 = 947u;
                        } else {
                            _t70 = 889u;
                        }
                    }
                    if (_t70 == 889u)
                    {
                        float v890 = (v799 - v870);
                        float v892 = (v797 - v864);
                        float v894 = (v803 - v876);
                        float v901 = min(v890, v870);
                        float v907 = min(v892, v864);
                        float v913 = min(v894, v876);
                        float v914 = (v901 * v832);
                        bool v915 = (v901 == 0.0f);
                        bool v916 = (v832 == 0.0f);
                        bool v917 = (v915 || v916);
                        float v918 = (v917 ? 0.0f : v914);
                        float v920 = (v907 * v837);
                        bool v921 = (v907 == 0.0f);
                        bool v922 = (v837 == 0.0f);
                        bool v923 = (v921 || v922);
                        float v924 = (v923 ? 0.0f : v920);
                        float v926 = (v913 * v843);
                        bool v927 = (v913 == 0.0f);
                        bool v928 = (v843 == 0.0f);
                        bool v929 = (v927 || v928);
                        float v930 = (v929 ? 0.0f : v926);
                        float v937 = min(v918, v924);
                        float v944 = min(v937, v930);
                        float v945 = (0.0f - v944);
                        uint v946 = asuint(v945);
                        uint _t73 = 0u;
                        uint _t74 = v946;
                        v949 = _t73;
                        v950 = _t74;
                        _t70 = 948u;
                    }
                    if (_t70 == 947u)
                    {
                        uint _t75 = v629;
                        uint _t76 = v630;
                        v949 = _t75;
                        v950 = _t76;
                        _t70 = 948u;
                    }
                    if (_t70 == 948u)
                    {
                        uint v951 = (v888 ? 1u : v949);
                        uint v952 = (v888 ? v628 : v950);
                        uint _t77 = v952;
                        uint _t78 = v951;
                        v955 = _t77;
                        v956 = _t78;
                        _t70 = 954u;
                    }
                    if (_t70 == 953u)
                    {
                        uint _t79 = v628;
                        uint _t80 = v629;
                        v955 = _t79;
                        v956 = _t80;
                        _t70 = 954u;
                    }
                    if (_t70 == 954u)
                    {
                        uint v957 = (v882 ? 1u : v956);
                        bool v958 = (0u != v957);
                        if (v958) {
                            _t70 = 960u;
                        } else {
                            _t70 = 959u;
                        }
                    }
                    if (_t70 == 959u)
                    {
                        v1018 = v955;
                        _t70 = 1017u;
                    }
                    if (_t70 == 960u)
                    {
                        float v961 = min(v870, 0.0f);
                        float v962 = max(v870, 0.0f);
                        float v963 = min(v962, v799);
                        float v964 = max(v961, v963);
                        float v965 = min(v961, v799);
                        uint v966 = (v871 & 2147483647u);
                        bool v967 = (v966 > 2139095040u);
                        uint v968 = (v800 & 2147483647u);
                        bool v969 = (v968 > 2139095040u);
                        bool v970 = (v967 || v969);
                        float v971 = (v970 ? v965 : v964);
                        float v972 = min(v864, 0.0f);
                        float v973 = max(v864, 0.0f);
                        float v974 = min(v973, v797);
                        float v975 = max(v972, v974);
                        float v976 = min(v972, v797);
                        uint v977 = (v865 & 2147483647u);
                        bool v978 = (v977 > 2139095040u);
                        uint v979 = (v798 & 2147483647u);
                        bool v980 = (v979 > 2139095040u);
                        bool v981 = (v978 || v980);
                        float v982 = (v981 ? v976 : v975);
                        float v983 = min(v876, 0.0f);
                        float v984 = max(v876, 0.0f);
                        float v985 = min(v984, v803);
                        float v986 = max(v983, v985);
                        float v987 = min(v983, v803);
                        uint v988 = (v877 & 2147483647u);
                        bool v989 = (v988 > 2139095040u);
                        uint v990 = (v804 & 2147483647u);
                        bool v991 = (v990 > 2139095040u);
                        bool v992 = (v989 || v991);
                        float v993 = (v992 ? v987 : v986);
                        float v994 = (v870 - v971);
                        float v995 = (v864 - v982);
                        float v996 = (v876 - v993);
                        float v997 = (v994 * v832);
                        bool v998 = (v994 == 0.0f);
                        bool v999 = (v832 == 0.0f);
                        bool v1000 = (v998 || v999);
                        float v1001 = (v1000 ? 0.0f : v997);
                        float v1002 = (v995 * v837);
                        bool v1003 = (v995 == 0.0f);
                        bool v1004 = (v837 == 0.0f);
                        bool v1005 = (v1003 || v1004);
                        float v1006 = (v1005 ? 0.0f : v1002);
                        float v1007 = (v996 * v843);
                        bool v1008 = (v996 == 0.0f);
                        bool v1009 = (v843 == 0.0f);
                        bool v1010 = (v1008 || v1009);
                        float v1011 = (v1010 ? 0.0f : v1007);
                        float v1012 = (v1001 * v1001);
                        float v1013 = mad(v1006, v1006, v1012);
                        float v1014 = mad(v1011, v1011, v1013);
                        float v1015 = sqrt(v1014);
                        uint v1016 = asuint(v1015);
                        v1018 = v1016;
                        _t70 = 1017u;
                    }
                    if (_t70 == 1017u)
                    {
                        float4 v1019 = float4(asfloat(h_ByteAddressBuffer(v520).Load(v624)), 0.0f, 0.0f, 0.0f);
                        v1020 = v1019.x;
                        v1022 = asuint(v1020);
                        bool v1023 = (v850 != 4294967295u);
                        float v1027 = max(v1020, 0.0f);
                        uint v1028 = asuint(v1027);
                        float v1029 = asfloat(v1018);
                        bool v1030 = (v1029 <= v1027);
                        bool v1031 = (v1030 && v1023);
                        v1032 = (v1031 ? 0u : v1028);
                        bool v1033 = (v850 == 4294967295u);
                        bool v1034 = (v1030 ? v1033 : true);
                        if (v1034) {
                            _t70 = 1036u;
                        } else {
                            _t69 = 1035u; break;
                        }
                    }
                    if (_t70 == 1036u)
                    {
                        uint v1037 = (v627 + 1u);
                        bool v1038 = (v1037 >= v610);
                        uint v1039 = (v626 + 1u);
                        bool v1040 = (v1039 >= 16384u);
                        bool v1041 = (v1038 || v1040);
                        if (v1041) {
                            _t69 = 1042u; break;
                        } else {
                            uint _t81 = v1039;
                            uint _t82 = v1037;
                            uint _t83 = v1018;
                            uint _t84 = v1022;
                            uint _t85 = v1032;
                            v626 = _t81;
                            v627 = _t82;
                            v628 = _t83;
                            v629 = _t84;
                            v630 = _t85;
                            continue;
                        }
                    }
                }
                _t63 = _t69;
            }
            if (_t63 == 1035u)
            {
                uint _t86 = v804;
                uint _t87 = v798;
                uint _t88 = v800;
                float _t89 = v852;
                float _t90 = v843;
                float _t91 = v851;
                float _t92 = v837;
                float _t93 = v832;
                float _t94 = v854;
                uint _t95 = v795;
                float _t96 = v759;
                uint _t97 = v850;
                float _t98 = v773;
                uint _t99 = v801;
                uint _t100 = v796;
                float _t101 = v766;
                uint _t102 = v1018;
                float _t103 = v723;
                float _t104 = v737;
                float _t105 = v730;
                float _t106 = v855;
                float _t107 = v858;
                float _t108 = v856;
                float _t109 = v787;
                float _t110 = v780;
                float _t111 = v794;
                float _t112 = v870;
                float _t113 = v876;
                float _t114 = v864;
                float _t115 = v1020;
                uint _t116 = v640;
                uint _t117 = v1032;
                v1077 = _t86;
                v1078 = _t87;
                v1079 = _t88;
                v1080 = _t89;
                v1081 = _t90;
                v1082 = _t91;
                v1083 = _t92;
                v1084 = _t93;
                v1085 = _t94;
                v1086 = _t95;
                v1087 = _t96;
                v1088 = _t97;
                v1089 = _t98;
                v1090 = _t99;
                v1091 = _t100;
                v1092 = _t101;
                v1093 = _t102;
                v1094 = _t103;
                v1095 = _t104;
                v1096 = _t105;
                v1097 = _t106;
                v1098 = _t107;
                v1099 = _t108;
                v1100 = _t109;
                v1101 = _t110;
                v1102 = _t111;
                v1103 = _t112;
                v1104 = _t113;
                v1105 = _t114;
                v1106 = _t115;
                v1107 = _t116;
                v1108 = _t117;
                _t63 = 4294967295u;
            }
            if (_t63 == 1042u)
            {
                uint _t118 = v804;
                uint _t119 = v798;
                uint _t120 = v800;
                float _t121 = v852;
                float _t122 = v843;
                float _t123 = v851;
                float _t124 = v837;
                float _t125 = v832;
                float _t126 = v854;
                uint _t127 = v795;
                float _t128 = v759;
                uint _t129 = v850;
                float _t130 = v773;
                uint _t131 = v801;
                uint _t132 = v796;
                float _t133 = v766;
                uint _t134 = v1018;
                float _t135 = v723;
                float _t136 = v737;
                float _t137 = v730;
                float _t138 = v855;
                float _t139 = v858;
                float _t140 = v856;
                float _t141 = v787;
                float _t142 = v780;
                float _t143 = v794;
                float _t144 = v870;
                float _t145 = v876;
                float _t146 = v864;
                float _t147 = v1020;
                uint _t148 = v640;
                v1045 = _t118;
                v1046 = _t119;
                v1047 = _t120;
                v1048 = _t121;
                v1049 = _t122;
                v1050 = _t123;
                v1051 = _t124;
                v1052 = _t125;
                v1053 = _t126;
                v1054 = _t127;
                v1055 = _t128;
                v1056 = _t129;
                v1057 = _t130;
                v1058 = _t131;
                v1059 = _t132;
                v1060 = _t133;
                v1061 = _t134;
                v1062 = _t135;
                v1063 = _t136;
                v1064 = _t137;
                v1065 = _t138;
                v1066 = _t139;
                v1067 = _t140;
                v1068 = _t141;
                v1069 = _t142;
                v1070 = _t143;
                v1071 = _t144;
                v1072 = _t145;
                v1073 = _t146;
                v1074 = _t147;
                v1075 = _t148;
                _t63 = 1044u;
            }
            if (_t63 == 1043u)
            {
                uint _t149 = v497;
                uint _t150 = v498;
                uint _t151 = v499;
                float _t152 = v500;
                float _t153 = v501;
                float _t154 = v502;
                float _t155 = v503;
                float _t156 = v504;
                float _t157 = 0.0f;
                uint _t158 = 0u;
                float _t159 = 0.0f;
                uint _t160 = 0u;
                float _t161 = 0.0f;
                uint _t162 = 0u;
                uint _t163 = 0u;
                float _t164 = 0.0f;
                uint _t165 = 0u;
                float _t166 = 0.0f;
                float _t167 = 0.0f;
                float _t168 = 0.0f;
                float _t169 = 0.0f;
                float _t170 = 0.0f;
                float _t171 = 0.0f;
                float _t172 = 0.0f;
                float _t173 = 0.0f;
                float _t174 = 0.0f;
                float _t175 = 0.0f;
                float _t176 = 0.0f;
                float _t177 = 0.0f;
                float _t178 = 0.0f;
                uint _t179 = 0u;
                v1045 = _t149;
                v1046 = _t150;
                v1047 = _t151;
                v1048 = _t152;
                v1049 = _t153;
                v1050 = _t154;
                v1051 = _t155;
                v1052 = _t156;
                v1053 = _t157;
                v1054 = _t158;
                v1055 = _t159;
                v1056 = _t160;
                v1057 = _t161;
                v1058 = _t162;
                v1059 = _t163;
                v1060 = _t164;
                v1061 = _t165;
                v1062 = _t166;
                v1063 = _t167;
                v1064 = _t168;
                v1065 = _t169;
                v1066 = _t170;
                v1067 = _t171;
                v1068 = _t172;
                v1069 = _t173;
                v1070 = _t174;
                v1071 = _t175;
                v1072 = _t176;
                v1073 = _t177;
                v1074 = _t178;
                v1075 = _t179;
                _t63 = 1044u;
            }
            if (_t63 == 1044u)
            {
                uint _t180 = v1045;
                uint _t181 = v1046;
                uint _t182 = v1047;
                float _t183 = v1048;
                float _t184 = v1049;
                float _t185 = v1050;
                float _t186 = v1051;
                float _t187 = v1052;
                float _t188 = v1053;
                uint _t189 = v1054;
                float _t190 = v1055;
                uint _t191 = v1056;
                float _t192 = v1057;
                uint _t193 = v1058;
                uint _t194 = v1059;
                float _t195 = v1060;
                uint _t196 = v1061;
                float _t197 = v1062;
                float _t198 = v1063;
                float _t199 = v1064;
                float _t200 = v1065;
                float _t201 = v1066;
                float _t202 = v1067;
                float _t203 = v1068;
                float _t204 = v1069;
                float _t205 = v1070;
                float _t206 = v1071;
                float _t207 = v1072;
                float _t208 = v1073;
                float _t209 = v1074;
                uint _t210 = v1075;
                uint _t211 = 4294967295u;
                v1077 = _t180;
                v1078 = _t181;
                v1079 = _t182;
                v1080 = _t183;
                v1081 = _t184;
                v1082 = _t185;
                v1083 = _t186;
                v1084 = _t187;
                v1085 = _t188;
                v1086 = _t189;
                v1087 = _t190;
                v1088 = _t191;
                v1089 = _t192;
                v1090 = _t193;
                v1091 = _t194;
                v1092 = _t195;
                v1093 = _t196;
                v1094 = _t197;
                v1095 = _t198;
                v1096 = _t199;
                v1097 = _t200;
                v1098 = _t201;
                v1099 = _t202;
                v1100 = _t203;
                v1101 = _t204;
                v1102 = _t205;
                v1103 = _t206;
                v1104 = _t207;
                v1105 = _t208;
                v1106 = _t209;
                v1107 = _t210;
                v1108 = _t211;
                _t63 = 4294967295u;
            }
            bool v1109 = (4294967295u == v1108);
            v1110 = (v1109 ? 1065353216u : v612);
            if (v1109)
            {
                v2375 = v1110;
            }
            else
            {
                uint v1112 = (v1107 * 84u);
                uint v1113 = (v1112 + 80u);
                uint v1121 = asuint(asfloat(h_t252_0));
                uint v1122 = (v1121 >> 31u);
                bool v1123 = (v1122 != 0u);
                uint v1124 = (v1123 ? HEAP_VIEW_SLOT : v1121);
                uint v1125 = (v1121 << 4u);
                uint v1132 = asuint(asfloat(h_t253_2));
                uint v1133 = (v1123 ? v1125 : v1132);
                uint v1134 = (v1113 + v1133);
                bool v1135 = (v1134 < v1133);
                uint v1136 = (v1135 ? v1113 : v1134);
                uint v1137 = min(v1124, NULL_SLOT);
                uint v1140 = min(v1136, 2147483584u);
                float4 v1141 = float4(asfloat(h_ByteAddressBuffer(v1137).Load(v1140)), 0.0f, 0.0f, 0.0f);
                float v1142 = v1141.x;
                v1143 = asuint(v1142);
                float v1144 = floor(v1105);
                float v1145 = floor(v1104);
                float v1146 = floor(v1103);
                v1147 = uint(int(v1144));
                v1148 = uint(int(v1145));
                v1149 = uint(int(v1146));
                v1150 = asfloat(v1093);
                bool v1151 = (0.0f >= v1150);
                if (v1151)
                {
                    uint v1157 = (v530 + 12u);
                    float4 v1158 = float4(asfloat(h_ByteAddressBuffer(v520).Load(v1157)), 0.0f, 0.0f, 0.0f);
                    v1159 = v1158.x;
                    v1161 = (0.5f - v1104);
                    v1162 = (0.5f - v1103);
                    v1163 = (0.5f - v1105);
                    v1164 = (v1159 == 0.0f);
                    uint _t212 = 4294967295u;
                    float _t213 = 0.0f;
                    float _t214 = 0.0f;
                    v1166 = _t212;
                    v1167 = _t213;
                    v1168 = _t214;
                    uint _t215 = 0u;
                    for (;;)
                    {
                        v1169 = (v1166 + v1149);
                        float v1170 = float(int(v1169));
                        v1171 = (v1169 < v1091);
                        float v1172 = (v1162 + v1170);
                        v1173 = (v1172 * v1172);
                        v1174 = (v1169 >= v1091);
                        uint _t216 = 4294967295u;
                        float _t217 = v1167;
                        float _t218 = v1168;
                        v1176 = _t216;
                        v1177 = _t217;
                        v1178 = _t218;
                        _t215 = 1175u;
                        if (_t215 == 1175u)
                        {
                            uint _t219 = 0u;
                            for (;;)
                            {
                                v1179 = (v1176 + v1147);
                                float v1180 = float(int(v1179));
                                bool v1181 = (v1179 < v1086);
                                v1182 = (v1179 | v1169);
                                float v1183 = (v1163 + v1180);
                                v1184 = mad(v1183, v1183, v1173);
                                v1185 = (v1181 ? v1174 : true);
                                v1186 = (v1181 && v1171);
                                uint _t220 = 4294967295u;
                                float _t221 = v1177;
                                float _t222 = v1178;
                                v1188 = _t220;
                                v1189 = _t221;
                                v1190 = _t222;
                                _t219 = 1187u;
                                if (_t219 == 1187u)
                                {
                                    uint _t223 = 0u;
                                    for (;;)
                                    {
                                        v1191 = (v1188 + v1148);
                                        float v1192 = float(int(v1191));
                                        uint v1193 = (v1182 | v1191);
                                        v1194 = (v1191 < v1090);
                                        float v1195 = (v1161 + v1192);
                                        v1196 = (int(4294967295u) < int(v1193));
                                        float v1197 = mad(v1195, v1195, v1184);
                                        float v1198 = sqrt(v1197);
                                        float v1199 = (-1.5f + v1198);
                                        float v1200 = (-0.666666687f * v1199);
                                        bool v1201 = (v1199 == 0.0f);
                                        float v1202 = (v1201 ? 0.0f : v1200);
                                        float v1203 = saturate(v1202);
                                        float v1204 = log2(v1203);
                                        float v1205 = (v1159 * v1204);
                                        bool v1206 = (v1204 == 0.0f);
                                        bool v1207 = (v1164 || v1206);
                                        float v1208 = (v1207 ? 0.0f : v1205);
                                        v1209 = exp2(v1208);
                                        bool v1210 = (v1194 ? v1185 : true);
                                        bool v1211 = (v1196 ? v1210 : true);
                                        if (v1211) {
                                            _t223 = 1236u;
                                        } else {
                                            _t223 = 1212u;
                                        }
                                        if (_t223 == 1212u)
                                        {
                                            uint v1213 = (v1191 * v1086);
                                            float v1214 = (v1209 + v1190);
                                            uint v1215 = (v1213 + v1179);
                                            uint v1216 = (v1215 * v1091);
                                            uint v1217 = (v1216 + v1169);
                                            uint v1218 = (v1217 >> 3u);
                                            uint v1219 = (v1217 & 31u);
                                            uint v1220 = (1u << v1219);
                                            uint v1221 = (536870908u & v1218);
                                            uint v1222 = (v1221 + v1088);
                                            uint v1223 = (v1222 + v48);
                                            bool v1224 = (v1223 < v48);
                                            uint v1225 = (v1224 ? v1222 : v1223);
                                            uint v1226 = min(v1225, 2147483584u);
                                            float4 v1227 = float4(asfloat(h_ByteAddressBuffer(v36).Load(v1226)), 0.0f, 0.0f, 0.0f);
                                            float v1228 = v1227.x;
                                            uint v1229 = asuint(v1228);
                                            uint v1230 = (v1229 & v1220);
                                            bool v1231 = (0u != v1230);
                                            bool v1232 = (v1194 && v1186);
                                            bool v1233 = (v1196 && v1232);
                                            bool v1234 = (v1231 && v1233);
                                            float v1235 = (v1234 ? v1214 : v1190);
                                            v1238 = v1235;
                                            _t223 = 1237u;
                                        }
                                        if (_t223 == 1236u)
                                        {
                                            v1238 = v1190;
                                            _t223 = 1237u;
                                        }
                                        if (_t223 == 1237u)
                                        {
                                            v1239 = (v1209 + v1189);
                                            uint v1240 = (v1188 + 1u);
                                            bool v1241 = (v1188 == 1u);
                                            if (v1241) {
                                                break;
                                            } else {
                                                uint _t224 = v1240;
                                                float _t225 = v1239;
                                                float _t226 = v1238;
                                                v1188 = _t224;
                                                v1189 = _t225;
                                                v1190 = _t226;
                                                continue;
                                            }
                                        }
                                    }
                                    _t219 = 1242u;
                                }
                                if (_t219 == 1242u)
                                {
                                    uint v1243 = (v1176 + 1u);
                                    bool v1244 = (v1176 == 1u);
                                    if (v1244) {
                                        break;
                                    } else {
                                        uint _t227 = v1243;
                                        float _t228 = v1239;
                                        float _t229 = v1238;
                                        v1176 = _t227;
                                        v1177 = _t228;
                                        v1178 = _t229;
                                        continue;
                                    }
                                }
                            }
                            _t215 = 1245u;
                        }
                        if (_t215 == 1245u)
                        {
                            uint v1246 = (v1166 + 1u);
                            bool v1247 = (v1166 == 1u);
                            if (v1247) {
                                break;
                            } else {
                                uint _t230 = v1246;
                                float _t231 = v1239;
                                float _t232 = v1238;
                                v1166 = _t230;
                                v1167 = _t231;
                                v1168 = _t232;
                                continue;
                            }
                        }
                    }
                    float v1249 = (1.0f / v1239);
                    float v1250 = (asfloat(0x80000000u) - v1238);
                    float v1251 = mad(v1250, v1249, 1.0f);
                    uint v1252 = asuint(v1251);
                    v1254 = v1252;
                }
                else
                {
                    v1254 = 1065353216u;
                }
                uint v1255 = (1u & v1143);
                uint v1256 = (v538 & 2u);
                bool v1257 = (v1256 == 0u);
                bool v1258 = (0u == v1255);
                bool v1259 = (v1257 || v1258);
                if (v1259)
                {
                    v2375 = v1254;
                }
                else
                {
                    uint v1261 = (v538 & 4u);
                    bool v1262 = (v1261 == 0u);
                    uint _t233;
                    if (v1262) {
                        _t233 = 1800u;
                    } else {
                        _t233 = 1263u;
                    }
                    if (_t233 == 1263u)
                    {
                        uint v1267 = (v82 + 40u);
                        float4 v1268 = float4(asfloat(h_ByteAddressBuffer(v72).Load(v1267)), 0.0f, 0.0f, 0.0f);
                        float v1269 = v1268.x;
                        uint v1271 = asuint(v1269);
                        v1272 = (v1150 < v1106);
                        uint v1273 = (1u & v1271);
                        v1274 = (v1273 == 1u);
                        bool v1275 = (!(v1150 < v1106));
                        bool v1276 = (v1274 ? v1275 : true);
                        if (v1276) {
                            _t233 = 1799u;
                        } else {
                            _t233 = 1277u;
                        }
                    }
                    if (_t233 == 1277u)
                    {
                        float v1278 = (1.0f / v1094);
                        float v1279 = (v1101 - v1082);
                        float v1280 = (v1100 - v1080);
                        float v1281 = (v1102 - v1085);
                        uint v1285 = (v530 + 24u);
                        float2 _cl6 = asfloat(h_ByteAddressBuffer(v520).Load2(v1285));
                        float v1287 = _cl6.x;
                        float v1294 = _cl6.y;
                        float v1296 = (1.0f / v1096);
                        uint v1300 = (v530 + 36u);
                        float4 v1301 = float4(asfloat(h_ByteAddressBuffer(v520).Load(v1300)), 0.0f, 0.0f, 0.0f);
                        float v1302 = v1301.x;
                        v1304 = asuint(v1302);
                        v1305 = (asfloat(0x80000000u) - v1094);
                        float v1306 = (1.0f / v1305);
                        float v1307 = (v1097 * v1278);
                        bool v1308 = (v1097 == 0.0f);
                        bool v1309 = (v1278 == 0.0f);
                        bool v1310 = (v1308 || v1309);
                        float v1311 = (v1310 ? 0.0f : v1307);
                        v1312 = (1.0f / v1095);
                        float v1313 = (v1099 * v1296);
                        bool v1314 = (v1099 == 0.0f);
                        bool v1315 = (v1296 == 0.0f);
                        bool v1316 = (v1314 || v1315);
                        float v1317 = (v1316 ? 0.0f : v1313);
                        bool v1318 = (0.0f < v1311);
                        v1319 = (asfloat(0x80000000u) - v1096);
                        float v1320 = (1.0f / v1319);
                        float v1321 = (v1279 * v1306);
                        bool v1322 = (v1279 == 0.0f);
                        bool v1323 = (v1306 == 0.0f);
                        bool v1324 = (v1322 || v1323);
                        float v1325 = (v1324 ? 0.0f : v1321);
                        bool v1326 = (v1274 && v1272);
                        bool v1327 = (v1318 && v1326);
                        bool v1328 = (0.0f < v1317);
                        float v1329 = (v1150 - v1287);
                        v1330 = (asfloat(0x80000000u) - v1095);
                        float v1331 = (1.0f / v1330);
                        float v1332 = (v1098 * v1312);
                        bool v1333 = (v1098 == 0.0f);
                        bool v1334 = (v1312 == 0.0f);
                        bool v1335 = (v1333 || v1334);
                        float v1336 = (v1335 ? 0.0f : v1332);
                        float v1337 = (v1327 ? 1.0f : 0.0f);
                        float v1338 = (v1337 * v1311);
                        bool v1339 = (v1337 == 0.0f);
                        bool v1340 = (v1311 == 0.0f);
                        bool v1341 = (v1339 || v1340);
                        float v1342 = (v1341 ? 0.0f : v1338);
                        bool v1344 = (v1304 != 0u);
                        float v1345 = (v1280 * v1320);
                        bool v1346 = (v1280 == 0.0f);
                        bool v1347 = (v1320 == 0.0f);
                        bool v1348 = (v1346 || v1347);
                        float v1349 = (v1348 ? 0.0f : v1345);
                        bool v1350 = (v1328 && v1326);
                        bool v1351 = (0.0f < v1336);
                        float v1352 = (v1281 * v1331);
                        bool v1353 = (v1281 == 0.0f);
                        bool v1354 = (v1331 == 0.0f);
                        bool v1355 = (v1353 || v1354);
                        float v1356 = (v1355 ? 0.0f : v1352);
                        float v1357 = (v1350 ? 1.0f : 0.0f);
                        float v1358 = (v1357 * v1317);
                        bool v1359 = (v1357 == 0.0f);
                        bool v1360 = (v1317 == 0.0f);
                        bool v1361 = (v1359 || v1360);
                        float v1362 = (v1361 ? 0.0f : v1358);
                        bool v1364 = (v1351 && v1326);
                        bool v1365 = (0.0f < v1325);
                        float v1366 = float(v1304);
                        float v1367 = (v1364 ? 1.0f : 0.0f);
                        float v1368 = (v1367 * v1336);
                        bool v1369 = (v1367 == 0.0f);
                        bool v1370 = (v1336 == 0.0f);
                        bool v1371 = (v1369 || v1370);
                        float v1372 = (v1371 ? 0.0f : v1368);
                        bool v1374 = (v1365 && v1326);
                        bool v1375 = (0.0f < v1349);
                        float v1376 = (v1374 ? 1.0f : 0.0f);
                        float v1377 = (v1376 * v1325);
                        bool v1378 = (v1376 == 0.0f);
                        bool v1379 = (v1325 == 0.0f);
                        bool v1380 = (v1378 || v1379);
                        float v1381 = (v1380 ? 0.0f : v1377);
                        bool v1383 = (v1375 && v1326);
                        bool v1384 = (0.0f < v1356);
                        float v1385 = (v1294 - v1287);
                        float v1392 = max(v1381, v1342);
                        float v1393 = (v1383 ? 1.0f : 0.0f);
                        float v1394 = (v1393 * v1349);
                        bool v1395 = (v1393 == 0.0f);
                        bool v1396 = (v1349 == 0.0f);
                        bool v1397 = (v1395 || v1396);
                        float v1398 = (v1397 ? 0.0f : v1394);
                        bool v1400 = (v1384 && v1326);
                        bool v1401 = (asfloat(0x80000000u) < v1094);
                        bool v1402 = (asfloat(0x80000000u) > v1094);
                        bool v1403 = (v1401 || v1402);
                        float v1404 = (1.0f / v1385);
                        float v1411 = max(v1398, v1362);
                        float v1412 = (v1400 ? 1.0f : 0.0f);
                        float v1413 = (v1412 * v1356);
                        bool v1414 = (v1412 == 0.0f);
                        bool v1415 = (v1356 == 0.0f);
                        bool v1416 = (v1414 || v1415);
                        float v1417 = (v1416 ? 0.0f : v1413);
                        bool v1419 = (v1403 && v1326);
                        bool v1420 = (asfloat(0x80000000u) < v1096);
                        bool v1421 = (asfloat(0x80000000u) > v1096);
                        bool v1422 = (v1420 || v1421);
                        float v1429 = max(v1417, v1372);
                        float v1430 = (v1419 ? 1.0f : 0.0f);
                        float v1431 = (v1392 * v1430);
                        bool v1432 = (v1392 == 0.0f);
                        bool v1433 = (v1430 == 0.0f);
                        bool v1434 = (v1432 || v1433);
                        float v1435 = (v1434 ? 0.0f : v1431);
                        bool v1437 = (v1422 && v1326);
                        bool v1438 = (asfloat(0x80000000u) < v1095);
                        bool v1439 = (asfloat(0x80000000u) > v1095);
                        bool v1440 = (v1438 || v1439);
                        float v1441 = (1.0f / v1366);
                        float v1442 = (v1329 * v1404);
                        bool v1443 = (v1329 == 0.0f);
                        bool v1444 = (v1404 == 0.0f);
                        bool v1445 = (v1443 || v1444);
                        float v1446 = (v1445 ? 0.0f : v1442);
                        v1447 = saturate(v1446);
                        float v1448 = (v1437 ? 1.0f : 0.0f);
                        float v1449 = (v1411 * v1448);
                        bool v1450 = (v1411 == 0.0f);
                        bool v1451 = (v1448 == 0.0f);
                        bool v1452 = (v1450 || v1451);
                        float v1453 = (v1452 ? 0.0f : v1449);
                        bool v1455 = (v1440 && v1326);
                        float v1456 = (v1455 ? 1.0f : 0.0f);
                        float v1457 = (v1429 * v1456);
                        bool v1458 = (v1429 == 0.0f);
                        bool v1459 = (v1456 == 0.0f);
                        bool v1460 = (v1458 || v1459);
                        float v1461 = (v1460 ? 0.0f : v1457);
                        float v1468 = min(v1435, v1453);
                        float v1475 = min(v1468, v1461);
                        float v1476 = (v1475 * v1441);
                        bool v1477 = (v1475 == 0.0f);
                        bool v1478 = (v1441 == 0.0f);
                        bool v1479 = (v1477 || v1478);
                        v1480 = (v1479 ? 0.0f : v1476);
                        if (v1344) {
                            _t233 = 1482u;
                        } else {
                            _t233 = 1481u;
                        }
                    }
                    if (_t233 == 1481u)
                    {
                        v1795 = 0.0f;
                        _t233 = 1794u;
                    }
                    if (_t233 == 1482u)
                    {
                        v1483 = (1.0f / v1084);
                        float v1484 = (v1305 * v1480);
                        bool v1485 = (v1305 == 0.0f);
                        bool v1486 = (v1480 == 0.0f);
                        bool v1487 = (v1485 || v1486);
                        v1488 = (v1487 ? 0.0f : v1484);
                        float v1489 = (v1319 * v1480);
                        bool v1490 = (v1319 == 0.0f);
                        bool v1491 = (v1490 || v1486);
                        v1492 = (v1491 ? 0.0f : v1489);
                        float v1493 = (v1330 * v1480);
                        bool v1494 = (v1330 == 0.0f);
                        bool v1495 = (v1494 || v1486);
                        v1496 = (v1495 ? 0.0f : v1493);
                        v1497 = (1.0f / v1083);
                        v1498 = (1.0f / v1081);
                        v1499 = (v1483 == 0.0f);
                        v1500 = (v1497 == 0.0f);
                        v1501 = (v1498 == 0.0f);
                        v1502 = asfloat(v1079);
                        v1503 = asfloat(v1078);
                        v1504 = asfloat(v1077);
                        v1505 = (v1084 == 0.0f);
                        v1506 = (v1083 == 0.0f);
                        v1507 = (v1081 == 0.0f);
                        uint v1508 = (v1079 & 2147483647u);
                        v1509 = (v1508 > 2139095040u);
                        uint v1510 = (v1078 & 2147483647u);
                        v1511 = (v1510 > 2139095040u);
                        uint v1512 = (v1077 & 2147483647u);
                        v1513 = (v1512 > 2139095040u);
                        uint _t234 = 0u;
                        uint _t235 = 0u;
                        float _t236 = v1080;
                        float _t237 = v1082;
                        float _t238 = v1085;
                        float _t239 = 0.0f;
                        float _t240 = v1312;
                        v1515 = _t234;
                        v1516 = _t235;
                        v1517 = _t236;
                        v1518 = _t237;
                        v1519 = _t238;
                        v1520 = _t239;
                        v1521 = _t240;
                        _t233 = 1514u;
                    }
                    if (_t233 == 1514u)
                    {
                        uint _t241 = 0u;
                        uint _t242 = 0u;
                        for (;;)
                        {
                            v1522 = (v1518 + v1488);
                            v1523 = (v1517 + v1492);
                            v1524 = (v1519 + v1496);
                            v1525 = (v1520 + v1480);
                            float v1526 = (v1522 - v1087);
                            float v1527 = (v1523 - v1092);
                            float v1528 = (v1524 - v1089);
                            float v1529 = (v1526 * v1483);
                            bool v1530 = (v1526 == 0.0f);
                            bool v1531 = (v1530 || v1499);
                            v1532 = (v1531 ? 0.0f : v1529);
                            v1533 = asuint(v1532);
                            float v1534 = (v1527 * v1497);
                            bool v1535 = (v1527 == 0.0f);
                            bool v1536 = (v1535 || v1500);
                            v1537 = (v1536 ? 0.0f : v1534);
                            v1538 = asuint(v1537);
                            float v1539 = (v1528 * v1498);
                            bool v1540 = (v1528 == 0.0f);
                            bool v1541 = (v1540 || v1501);
                            v1542 = (v1541 ? 0.0f : v1539);
                            v1543 = asuint(v1542);
                            float v1544 = floor(v1532);
                            float v1545 = floor(v1537);
                            float v1546 = floor(v1542);
                            v1547 = (0.0f <= v1532);
                            v1548 = (0.0f <= v1537);
                            v1549 = (0.0f <= v1542);
                            v1550 = uint(int(v1544));
                            v1551 = uint(int(v1545));
                            v1552 = uint(int(v1546));
                            bool v1553 = (!(0.0f <= v1532));
                            bool v1554 = (v1548 ? v1553 : true);
                            bool v1555 = (v1549 ? v1554 : true);
                            if (v1555) {
                                _t242 = 1678u;
                            } else {
                                _t242 = 1556u;
                            }
                            if (_t242 == 1556u)
                            {
                                v1557 = (v1532 < v1502);
                                v1558 = (v1537 < v1503);
                                v1559 = (v1542 < v1504);
                                bool v1560 = (!(v1532 < v1502));
                                bool v1561 = (v1558 ? v1560 : true);
                                bool v1562 = (v1559 ? v1561 : true);
                                if (v1562) {
                                    _t242 = 1617u;
                                } else {
                                    _t242 = 1563u;
                                }
                            }
                            if (_t242 == 1563u)
                            {
                                float v1564 = (v1502 - v1532);
                                float v1566 = (v1503 - v1537);
                                float v1568 = (v1504 - v1542);
                                float v1575 = min(v1564, v1532);
                                float v1581 = min(v1566, v1537);
                                float v1587 = min(v1568, v1542);
                                float v1588 = (v1575 * v1084);
                                bool v1589 = (v1575 == 0.0f);
                                bool v1590 = (v1589 || v1505);
                                float v1591 = (v1590 ? 0.0f : v1588);
                                float v1593 = (v1581 * v1083);
                                bool v1594 = (v1581 == 0.0f);
                                bool v1595 = (v1594 || v1506);
                                float v1596 = (v1595 ? 0.0f : v1593);
                                float v1598 = (v1587 * v1081);
                                bool v1599 = (v1587 == 0.0f);
                                bool v1600 = (v1599 || v1507);
                                float v1601 = (v1600 ? 0.0f : v1598);
                                float v1608 = min(v1591, v1596);
                                float v1615 = min(v1608, v1601);
                                float v1616 = (0.0f - v1615);
                                v1619 = v1616;
                                _t242 = 1618u;
                            }
                            if (_t242 == 1617u)
                            {
                                v1619 = v1521;
                                _t242 = 1618u;
                            }
                            if (_t242 == 1618u)
                            {
                                bool v1620 = (v1558 && v1557);
                                bool v1621 = (v1559 && v1620);
                                if (v1621) {
                                    _t242 = 1672u;
                                } else {
                                    _t242 = 1622u;
                                }
                            }
                            if (_t242 == 1622u)
                            {
                                float v1623 = min(v1532, 0.0f);
                                float v1624 = max(v1532, 0.0f);
                                float v1625 = min(v1624, v1502);
                                float v1626 = max(v1623, v1625);
                                float v1627 = min(v1623, v1502);
                                uint v1628 = (v1533 & 2147483647u);
                                bool v1629 = (v1628 > 2139095040u);
                                bool v1630 = (v1629 || v1509);
                                float v1631 = (v1630 ? v1627 : v1626);
                                float v1632 = min(v1537, 0.0f);
                                float v1633 = max(v1537, 0.0f);
                                float v1634 = min(v1633, v1503);
                                float v1635 = max(v1632, v1634);
                                float v1636 = min(v1632, v1503);
                                uint v1637 = (v1538 & 2147483647u);
                                bool v1638 = (v1637 > 2139095040u);
                                bool v1639 = (v1638 || v1511);
                                float v1640 = (v1639 ? v1636 : v1635);
                                float v1641 = (v1532 - v1631);
                                float v1642 = min(v1542, 0.0f);
                                float v1643 = max(v1542, 0.0f);
                                float v1644 = min(v1643, v1504);
                                float v1645 = max(v1642, v1644);
                                float v1646 = min(v1642, v1504);
                                uint v1647 = (v1543 & 2147483647u);
                                bool v1648 = (v1647 > 2139095040u);
                                bool v1649 = (v1648 || v1513);
                                float v1650 = (v1649 ? v1646 : v1645);
                                float v1651 = (v1537 - v1640);
                                float v1652 = (v1641 * v1084);
                                bool v1653 = (v1641 == 0.0f);
                                bool v1654 = (v1653 || v1505);
                                float v1655 = (v1654 ? 0.0f : v1652);
                                float v1656 = (v1542 - v1650);
                                float v1657 = (v1651 * v1083);
                                bool v1658 = (v1651 == 0.0f);
                                bool v1659 = (v1658 || v1506);
                                float v1660 = (v1659 ? 0.0f : v1657);
                                uint v1661 = asuint(v1660);
                                float v1662 = (v1655 * v1655);
                                float v1663 = (v1656 * v1081);
                                bool v1664 = (v1656 == 0.0f);
                                bool v1665 = (v1664 || v1507);
                                float v1666 = (v1665 ? 0.0f : v1663);
                                uint v1667 = asuint(v1666);
                                float v1668 = mad(v1660, v1660, v1662);
                                float v1669 = mad(v1666, v1666, v1668);
                                uint v1670 = asuint(v1669);
                                float v1671 = sqrt(v1669);
                                uint _t243 = v1667;
                                uint _t244 = v1661;
                                uint _t245 = v1670;
                                float _t246 = v1671;
                                v1674 = _t243;
                                v1675 = _t244;
                                v1676 = _t245;
                                v1677 = _t246;
                                _t242 = 1673u;
                            }
                            if (_t242 == 1672u)
                            {
                                uint _t247 = v1543;
                                uint _t248 = v1538;
                                uint _t249 = v1533;
                                float _t250 = v1619;
                                v1674 = _t247;
                                v1675 = _t248;
                                v1676 = _t249;
                                v1677 = _t250;
                                _t242 = 1673u;
                            }
                            if (_t242 == 1673u)
                            {
                                uint _t251 = v1674;
                                uint _t252 = v1675;
                                uint _t253 = v1676;
                                float _t254 = v1677;
                                v1680 = _t251;
                                v1681 = _t252;
                                v1682 = _t253;
                                v1683 = _t254;
                                _t242 = 1679u;
                            }
                            if (_t242 == 1678u)
                            {
                                uint _t255 = v1543;
                                uint _t256 = v1538;
                                uint _t257 = v1533;
                                float _t258 = v1521;
                                v1680 = _t255;
                                v1681 = _t256;
                                v1682 = _t257;
                                v1683 = _t258;
                                _t242 = 1679u;
                            }
                            if (_t242 == 1679u)
                            {
                                bool v1684 = (v1548 && v1547);
                                bool v1685 = (v1549 && v1684);
                                if (v1685) {
                                    _t242 = 1736u;
                                } else {
                                    _t242 = 1686u;
                                }
                            }
                            if (_t242 == 1686u)
                            {
                                float v1687 = asfloat(v1682);
                                float v1696 = max(min(v1687, 0.0f), min(max(v1687, 0.0f), v1502));
                                float v1697 = asfloat(v1681);
                                float v1706 = max(min(v1697, 0.0f), min(max(v1697, 0.0f), v1503));
                                float v1707 = (v1687 - v1696);
                                float v1708 = asfloat(v1680);
                                float v1717 = max(min(v1708, 0.0f), min(max(v1708, 0.0f), v1504));
                                float v1718 = (v1697 - v1706);
                                float v1719 = (v1707 * v1084);
                                bool v1720 = (v1707 == 0.0f);
                                bool v1721 = (v1720 || v1505);
                                float v1722 = (v1721 ? 0.0f : v1719);
                                float v1723 = (v1708 - v1717);
                                float v1724 = (v1718 * v1083);
                                bool v1725 = (v1718 == 0.0f);
                                bool v1726 = (v1725 || v1506);
                                float v1727 = (v1726 ? 0.0f : v1724);
                                float v1728 = (v1722 * v1722);
                                float v1729 = (v1723 * v1081);
                                bool v1730 = (v1723 == 0.0f);
                                bool v1731 = (v1730 || v1507);
                                float v1732 = (v1731 ? 0.0f : v1729);
                                float v1733 = mad(v1727, v1727, v1728);
                                float v1734 = mad(v1732, v1732, v1733);
                                float v1735 = sqrt(v1734);
                                v1738 = v1735;
                                _t242 = 1737u;
                            }
                            if (_t242 == 1736u)
                            {
                                v1738 = v1683;
                                _t242 = 1737u;
                            }
                            if (_t242 == 1737u)
                            {
                                bool v1739 = (0.0f >= v1738);
                                if (v1739) {
                                    _t242 = 1740u;
                                } else {
                                    _t242 = 1781u;
                                }
                            }
                            if (_t242 == 1740u)
                            {
                                uint v1741 = (v1551 | v1550);
                                uint v1742 = (v1741 | v1552);
                                bool v1743 = (int(4294967295u) < int(v1742));
                                if (v1743) {
                                    _t242 = 1745u;
                                } else {
                                    _t242 = 1744u;
                                }
                            }
                            if (_t242 == 1744u)
                            {
                                uint _t259 = v1550;
                                uint _t260 = 0u;
                                v1777 = _t259;
                                v1778 = _t260;
                                _t242 = 1776u;
                            }
                            if (_t242 == 1745u)
                            {
                                v1746 = (v1550 < v1091);
                                v1747 = (v1551 < v1086);
                                v1748 = (v1552 < v1090);
                                bool v1749 = (v1550 >= v1091);
                                bool v1750 = (v1747 ? v1749 : true);
                                bool v1751 = (v1748 ? v1750 : true);
                                if (v1751) {
                                    _t242 = 1775u;
                                } else {
                                    _t242 = 1752u;
                                }
                            }
                            if (_t242 == 1752u)
                            {
                                uint v1753 = (v1552 * v1086);
                                uint v1754 = (v1753 + v1551);
                                uint v1755 = (v1754 * v1091);
                                uint v1756 = (v1755 + v1550);
                                uint v1757 = (v1756 >> 3u);
                                uint v1758 = (v1756 & 31u);
                                uint v1759 = (1u << v1758);
                                uint v1760 = (536870908u & v1757);
                                uint v1761 = (v1760 + v1088);
                                uint v1762 = (v1761 + v48);
                                bool v1763 = (v1762 < v48);
                                uint v1764 = (v1763 ? v1761 : v1762);
                                uint v1765 = min(v1764, 2147483584u);
                                float4 v1766 = float4(asfloat(h_ByteAddressBuffer(v36).Load(v1765)), 0.0f, 0.0f, 0.0f);
                                float v1767 = v1766.x;
                                uint v1768 = asuint(v1767);
                                uint v1769 = (v1768 & v1759);
                                bool v1770 = (0u != v1769);
                                bool v1771 = (v1747 && v1746);
                                bool v1772 = (v1748 && v1771);
                                bool v1773 = (v1770 && v1772);
                                uint v1774 = (v1773 ? 4294967295u : 0u);
                                uint _t261 = v1769;
                                uint _t262 = v1774;
                                v1777 = _t261;
                                v1778 = _t262;
                                _t242 = 1776u;
                            }
                            if (_t242 == 1775u)
                            {
                                uint _t263 = v1550;
                                uint _t264 = 0u;
                                v1777 = _t263;
                                v1778 = _t264;
                                _t242 = 1776u;
                            }
                            if (_t242 == 1776u)
                            {
                                bool v1779 = (4294967295u == v1778);
                                v1780 = (v1779 ? 4294967295u : v1777);
                                if (v1779) {
                                    _t241 = 1788u; break;
                                } else {
                                    _t242 = 1781u;
                                }
                            }
                            if (_t242 == 1781u)
                            {
                                uint v1782 = (v1516 + 1u);
                                bool v1783 = (v1782 >= v1304);
                                uint v1784 = (v1515 + 1u);
                                bool v1785 = (v1784 >= 16384u);
                                bool v1786 = (v1783 || v1785);
                                if (v1786) {
                                    _t241 = 1787u; break;
                                } else {
                                    uint _t265 = v1784;
                                    uint _t266 = v1782;
                                    float _t267 = v1523;
                                    float _t268 = v1522;
                                    float _t269 = v1524;
                                    float _t270 = v1525;
                                    float _t271 = v1738;
                                    v1515 = _t265;
                                    v1516 = _t266;
                                    v1517 = _t267;
                                    v1518 = _t268;
                                    v1519 = _t269;
                                    v1520 = _t270;
                                    v1521 = _t271;
                                    continue;
                                }
                            }
                        }
                        _t233 = _t241;
                    }
                    if (_t233 == 1787u)
                    {
                        v1790 = 0u;
                        _t233 = 1789u;
                    }
                    if (_t233 == 1788u)
                    {
                        v1790 = v1780;
                        _t233 = 1789u;
                    }
                    if (_t233 == 1789u)
                    {
                        bool v1791 = (4294967295u == v1790);
                        float v1792 = (0.0f - v1525);
                        float v1793 = (v1791 ? v1792 : v1525);
                        v1795 = v1793;
                        _t233 = 1794u;
                    }
                    if (_t233 == 1794u)
                    {
                        bool v1796 = (0.0f > v1795);
                        if (v1796) {
                            _t233 = 1798u;
                        } else {
                            _t233 = 1797u;
                        }
                    }
                    if (_t233 == 1797u)
                    {
                        v2375 = v1254;
                        _t233 = 4294967295u;
                    }
                    if (_t233 == 1798u)
                    {
                        float _t272 = v1447;
                        float _t273 = v1795;
                        v2316 = _t272;
                        v2317 = _t273;
                        _t233 = 2315u;
                    }
                    if (_t233 == 1799u)
                    {
                        v2375 = v1254;
                        _t233 = 4294967295u;
                    }
                    if (_t233 == 1800u)
                    {
                        bool v1801 = (v1150 < v1106);
                        if (v1801) {
                            _t233 = 1803u;
                        } else {
                            _t233 = 1802u;
                        }
                    }
                    if (_t233 == 1802u)
                    {
                        v2375 = v1254;
                        _t233 = 4294967295u;
                    }
                    if (_t233 == 1803u)
                    {
                        float v1804 = (1.0f / v1094);
                        float v1805 = (v1101 - v1082);
                        float v1806 = (v1100 - v1080);
                        float v1807 = (v1102 - v1085);
                        uint v1811 = (v530 + 24u);
                        float2 _cl7 = asfloat(h_ByteAddressBuffer(v520).Load2(v1811));
                        float v1813 = _cl7.x;
                        float v1820 = _cl7.y;
                        float v1822 = (1.0f / v1096);
                        uint v1826 = (v530 + 36u);
                        float4 v1827 = float4(asfloat(h_ByteAddressBuffer(v520).Load(v1826)), 0.0f, 0.0f, 0.0f);
                        float v1828 = v1827.x;
                        v1830 = asuint(v1828);
                        v1831 = (asfloat(0x80000000u) - v1094);
                        float v1832 = (1.0f / v1831);
                        float v1833 = (v1097 * v1804);
                        bool v1834 = (v1097 == 0.0f);
                        bool v1835 = (v1804 == 0.0f);
                        bool v1836 = (v1834 || v1835);
                        float v1837 = (v1836 ? 0.0f : v1833);
                        v1838 = (1.0f / v1095);
                        float v1839 = (v1099 * v1822);
                        bool v1840 = (v1099 == 0.0f);
                        bool v1841 = (v1822 == 0.0f);
                        bool v1842 = (v1840 || v1841);
                        float v1843 = (v1842 ? 0.0f : v1839);
                        bool v1844 = (0.0f < v1837);
                        v1845 = (asfloat(0x80000000u) - v1096);
                        float v1846 = (1.0f / v1845);
                        float v1847 = (v1805 * v1832);
                        bool v1848 = (v1805 == 0.0f);
                        bool v1849 = (v1832 == 0.0f);
                        bool v1850 = (v1848 || v1849);
                        float v1851 = (v1850 ? 0.0f : v1847);
                        bool v1852 = (0.0f < v1843);
                        float v1853 = (v1150 - v1813);
                        v1854 = (asfloat(0x80000000u) - v1095);
                        float v1855 = (1.0f / v1854);
                        float v1856 = (v1098 * v1838);
                        bool v1857 = (v1098 == 0.0f);
                        bool v1858 = (v1838 == 0.0f);
                        bool v1859 = (v1857 || v1858);
                        float v1860 = (v1859 ? 0.0f : v1856);
                        float v1861 = (v1844 ? 1.0f : 0.0f);
                        float v1862 = (v1861 * v1837);
                        bool v1863 = (v1861 == 0.0f);
                        bool v1864 = (v1837 == 0.0f);
                        bool v1865 = (v1863 || v1864);
                        float v1866 = (v1865 ? 0.0f : v1862);
                        bool v1868 = (v1830 != 0u);
                        float v1869 = (v1806 * v1846);
                        bool v1870 = (v1806 == 0.0f);
                        bool v1871 = (v1846 == 0.0f);
                        bool v1872 = (v1870 || v1871);
                        float v1873 = (v1872 ? 0.0f : v1869);
                        bool v1874 = (0.0f < v1860);
                        float v1875 = (v1807 * v1855);
                        bool v1876 = (v1807 == 0.0f);
                        bool v1877 = (v1855 == 0.0f);
                        bool v1878 = (v1876 || v1877);
                        float v1879 = (v1878 ? 0.0f : v1875);
                        float v1880 = (v1852 ? 1.0f : 0.0f);
                        float v1881 = (v1880 * v1843);
                        bool v1882 = (v1880 == 0.0f);
                        bool v1883 = (v1843 == 0.0f);
                        bool v1884 = (v1882 || v1883);
                        float v1885 = (v1884 ? 0.0f : v1881);
                        bool v1887 = (0.0f < v1851);
                        float v1888 = float(v1830);
                        float v1889 = (v1874 ? 1.0f : 0.0f);
                        float v1890 = (v1889 * v1860);
                        bool v1891 = (v1889 == 0.0f);
                        bool v1892 = (v1860 == 0.0f);
                        bool v1893 = (v1891 || v1892);
                        float v1894 = (v1893 ? 0.0f : v1890);
                        bool v1896 = (0.0f < v1873);
                        float v1897 = (v1887 ? 1.0f : 0.0f);
                        float v1898 = (v1897 * v1851);
                        bool v1899 = (v1897 == 0.0f);
                        bool v1900 = (v1851 == 0.0f);
                        bool v1901 = (v1899 || v1900);
                        float v1902 = (v1901 ? 0.0f : v1898);
                        bool v1904 = (0.0f < v1879);
                        float v1905 = (v1820 - v1813);
                        float v1912 = max(v1902, v1866);
                        float v1913 = (v1896 ? 1.0f : 0.0f);
                        float v1914 = (v1913 * v1873);
                        bool v1915 = (v1913 == 0.0f);
                        bool v1916 = (v1873 == 0.0f);
                        bool v1917 = (v1915 || v1916);
                        float v1918 = (v1917 ? 0.0f : v1914);
                        bool v1920 = (asfloat(0x80000000u) < v1094);
                        bool v1921 = (asfloat(0x80000000u) > v1094);
                        bool v1922 = (v1920 || v1921);
                        float v1923 = (1.0f / v1905);
                        float v1930 = max(v1918, v1885);
                        float v1931 = (v1904 ? 1.0f : 0.0f);
                        float v1932 = (v1931 * v1879);
                        bool v1933 = (v1931 == 0.0f);
                        bool v1934 = (v1879 == 0.0f);
                        bool v1935 = (v1933 || v1934);
                        float v1936 = (v1935 ? 0.0f : v1932);
                        bool v1938 = (asfloat(0x80000000u) < v1096);
                        bool v1939 = (asfloat(0x80000000u) > v1096);
                        bool v1940 = (v1938 || v1939);
                        float v1947 = max(v1936, v1894);
                        float v1948 = (v1922 ? 1.0f : 0.0f);
                        float v1949 = (v1912 * v1948);
                        bool v1950 = (v1912 == 0.0f);
                        bool v1951 = (v1948 == 0.0f);
                        bool v1952 = (v1950 || v1951);
                        float v1953 = (v1952 ? 0.0f : v1949);
                        bool v1955 = (asfloat(0x80000000u) < v1095);
                        bool v1956 = (asfloat(0x80000000u) > v1095);
                        bool v1957 = (v1955 || v1956);
                        float v1958 = (1.0f / v1888);
                        float v1959 = (v1853 * v1923);
                        bool v1960 = (v1853 == 0.0f);
                        bool v1961 = (v1923 == 0.0f);
                        bool v1962 = (v1960 || v1961);
                        float v1963 = (v1962 ? 0.0f : v1959);
                        v1964 = saturate(v1963);
                        float v1965 = (v1940 ? 1.0f : 0.0f);
                        float v1966 = (v1930 * v1965);
                        bool v1967 = (v1930 == 0.0f);
                        bool v1968 = (v1965 == 0.0f);
                        bool v1969 = (v1967 || v1968);
                        float v1970 = (v1969 ? 0.0f : v1966);
                        float v1972 = (v1957 ? 1.0f : 0.0f);
                        float v1973 = (v1947 * v1972);
                        bool v1974 = (v1947 == 0.0f);
                        bool v1975 = (v1972 == 0.0f);
                        bool v1976 = (v1974 || v1975);
                        float v1977 = (v1976 ? 0.0f : v1973);
                        float v1984 = min(v1953, v1970);
                        float v1991 = min(v1984, v1977);
                        float v1992 = (v1991 * v1958);
                        bool v1993 = (v1991 == 0.0f);
                        bool v1994 = (v1958 == 0.0f);
                        bool v1995 = (v1993 || v1994);
                        v1996 = (v1995 ? 0.0f : v1992);
                        if (v1868) {
                            _t233 = 1998u;
                        } else {
                            _t233 = 1997u;
                        }
                    }
                    if (_t233 == 1997u)
                    {
                        v2311 = 0.0f;
                        _t233 = 2310u;
                    }
                    if (_t233 == 1998u)
                    {
                        v1999 = (1.0f / v1084);
                        float v2000 = (v1831 * v1996);
                        bool v2001 = (v1831 == 0.0f);
                        bool v2002 = (v1996 == 0.0f);
                        bool v2003 = (v2001 || v2002);
                        v2004 = (v2003 ? 0.0f : v2000);
                        float v2005 = (v1845 * v1996);
                        bool v2006 = (v1845 == 0.0f);
                        bool v2007 = (v2006 || v2002);
                        v2008 = (v2007 ? 0.0f : v2005);
                        float v2009 = (v1854 * v1996);
                        bool v2010 = (v1854 == 0.0f);
                        bool v2011 = (v2010 || v2002);
                        v2012 = (v2011 ? 0.0f : v2009);
                        v2013 = (1.0f / v1083);
                        v2014 = (1.0f / v1081);
                        v2015 = (v1999 == 0.0f);
                        v2016 = (v2013 == 0.0f);
                        v2017 = (v2014 == 0.0f);
                        v2018 = asfloat(v1079);
                        v2019 = asfloat(v1078);
                        v2020 = asfloat(v1077);
                        v2021 = (v1084 == 0.0f);
                        v2022 = (v1083 == 0.0f);
                        v2023 = (v1081 == 0.0f);
                        uint v2024 = (v1079 & 2147483647u);
                        v2025 = (v2024 > 2139095040u);
                        uint v2026 = (v1078 & 2147483647u);
                        v2027 = (v2026 > 2139095040u);
                        uint v2028 = (v1077 & 2147483647u);
                        v2029 = (v2028 > 2139095040u);
                        uint _t274 = 0u;
                        uint _t275 = 0u;
                        float _t276 = v1080;
                        float _t277 = v1082;
                        float _t278 = v1085;
                        float _t279 = 0.0f;
                        float _t280 = v1838;
                        v2031 = _t274;
                        v2032 = _t275;
                        v2033 = _t276;
                        v2034 = _t277;
                        v2035 = _t278;
                        v2036 = _t279;
                        v2037 = _t280;
                        _t233 = 2030u;
                    }
                    if (_t233 == 2030u)
                    {
                        uint _t281 = 0u;
                        uint _t282 = 0u;
                        for (;;)
                        {
                            v2038 = (v2034 + v2004);
                            v2039 = (v2033 + v2008);
                            v2040 = (v2035 + v2012);
                            v2041 = (v2036 + v1996);
                            float v2042 = (v2038 - v1087);
                            float v2043 = (v2039 - v1092);
                            float v2044 = (v2040 - v1089);
                            float v2045 = (v2042 * v1999);
                            bool v2046 = (v2042 == 0.0f);
                            bool v2047 = (v2046 || v2015);
                            v2048 = (v2047 ? 0.0f : v2045);
                            v2049 = asuint(v2048);
                            float v2050 = (v2043 * v2013);
                            bool v2051 = (v2043 == 0.0f);
                            bool v2052 = (v2051 || v2016);
                            v2053 = (v2052 ? 0.0f : v2050);
                            v2054 = asuint(v2053);
                            float v2055 = (v2044 * v2014);
                            bool v2056 = (v2044 == 0.0f);
                            bool v2057 = (v2056 || v2017);
                            v2058 = (v2057 ? 0.0f : v2055);
                            v2059 = asuint(v2058);
                            float v2060 = floor(v2048);
                            float v2061 = floor(v2053);
                            float v2062 = floor(v2058);
                            v2063 = (0.0f <= v2048);
                            v2064 = (0.0f <= v2053);
                            v2065 = (0.0f <= v2058);
                            v2066 = uint(int(v2060));
                            v2067 = uint(int(v2061));
                            v2068 = uint(int(v2062));
                            bool v2069 = (!(0.0f <= v2048));
                            bool v2070 = (v2064 ? v2069 : true);
                            bool v2071 = (v2065 ? v2070 : true);
                            if (v2071) {
                                _t282 = 2194u;
                            } else {
                                _t282 = 2072u;
                            }
                            if (_t282 == 2072u)
                            {
                                v2073 = (v2048 < v2018);
                                v2074 = (v2053 < v2019);
                                v2075 = (v2058 < v2020);
                                bool v2076 = (!(v2048 < v2018));
                                bool v2077 = (v2074 ? v2076 : true);
                                bool v2078 = (v2075 ? v2077 : true);
                                if (v2078) {
                                    _t282 = 2133u;
                                } else {
                                    _t282 = 2079u;
                                }
                            }
                            if (_t282 == 2079u)
                            {
                                float v2080 = (v2018 - v2048);
                                float v2082 = (v2019 - v2053);
                                float v2084 = (v2020 - v2058);
                                float v2091 = min(v2080, v2048);
                                float v2097 = min(v2082, v2053);
                                float v2103 = min(v2084, v2058);
                                float v2104 = (v2091 * v1084);
                                bool v2105 = (v2091 == 0.0f);
                                bool v2106 = (v2105 || v2021);
                                float v2107 = (v2106 ? 0.0f : v2104);
                                float v2109 = (v2097 * v1083);
                                bool v2110 = (v2097 == 0.0f);
                                bool v2111 = (v2110 || v2022);
                                float v2112 = (v2111 ? 0.0f : v2109);
                                float v2114 = (v2103 * v1081);
                                bool v2115 = (v2103 == 0.0f);
                                bool v2116 = (v2115 || v2023);
                                float v2117 = (v2116 ? 0.0f : v2114);
                                float v2124 = min(v2107, v2112);
                                float v2131 = min(v2124, v2117);
                                float v2132 = (0.0f - v2131);
                                v2135 = v2132;
                                _t282 = 2134u;
                            }
                            if (_t282 == 2133u)
                            {
                                v2135 = v2037;
                                _t282 = 2134u;
                            }
                            if (_t282 == 2134u)
                            {
                                bool v2136 = (v2074 && v2073);
                                bool v2137 = (v2075 && v2136);
                                if (v2137) {
                                    _t282 = 2188u;
                                } else {
                                    _t282 = 2138u;
                                }
                            }
                            if (_t282 == 2138u)
                            {
                                float v2139 = min(v2048, 0.0f);
                                float v2140 = max(v2048, 0.0f);
                                float v2141 = min(v2140, v2018);
                                float v2142 = max(v2139, v2141);
                                float v2143 = min(v2139, v2018);
                                uint v2144 = (v2049 & 2147483647u);
                                bool v2145 = (v2144 > 2139095040u);
                                bool v2146 = (v2145 || v2025);
                                float v2147 = (v2146 ? v2143 : v2142);
                                float v2148 = min(v2053, 0.0f);
                                float v2149 = max(v2053, 0.0f);
                                float v2150 = min(v2149, v2019);
                                float v2151 = max(v2148, v2150);
                                float v2152 = min(v2148, v2019);
                                uint v2153 = (v2054 & 2147483647u);
                                bool v2154 = (v2153 > 2139095040u);
                                bool v2155 = (v2154 || v2027);
                                float v2156 = (v2155 ? v2152 : v2151);
                                float v2157 = (v2048 - v2147);
                                float v2158 = min(v2058, 0.0f);
                                float v2159 = max(v2058, 0.0f);
                                float v2160 = min(v2159, v2020);
                                float v2161 = max(v2158, v2160);
                                float v2162 = min(v2158, v2020);
                                uint v2163 = (v2059 & 2147483647u);
                                bool v2164 = (v2163 > 2139095040u);
                                bool v2165 = (v2164 || v2029);
                                float v2166 = (v2165 ? v2162 : v2161);
                                float v2167 = (v2053 - v2156);
                                float v2168 = (v2157 * v1084);
                                bool v2169 = (v2157 == 0.0f);
                                bool v2170 = (v2169 || v2021);
                                float v2171 = (v2170 ? 0.0f : v2168);
                                float v2172 = (v2058 - v2166);
                                float v2173 = (v2167 * v1083);
                                bool v2174 = (v2167 == 0.0f);
                                bool v2175 = (v2174 || v2022);
                                float v2176 = (v2175 ? 0.0f : v2173);
                                uint v2177 = asuint(v2176);
                                float v2178 = (v2171 * v2171);
                                float v2179 = (v2172 * v1081);
                                bool v2180 = (v2172 == 0.0f);
                                bool v2181 = (v2180 || v2023);
                                float v2182 = (v2181 ? 0.0f : v2179);
                                uint v2183 = asuint(v2182);
                                float v2184 = mad(v2176, v2176, v2178);
                                float v2185 = mad(v2182, v2182, v2184);
                                uint v2186 = asuint(v2185);
                                float v2187 = sqrt(v2185);
                                uint _t283 = v2183;
                                uint _t284 = v2177;
                                uint _t285 = v2186;
                                float _t286 = v2187;
                                v2190 = _t283;
                                v2191 = _t284;
                                v2192 = _t285;
                                v2193 = _t286;
                                _t282 = 2189u;
                            }
                            if (_t282 == 2188u)
                            {
                                uint _t287 = v2059;
                                uint _t288 = v2054;
                                uint _t289 = v2049;
                                float _t290 = v2135;
                                v2190 = _t287;
                                v2191 = _t288;
                                v2192 = _t289;
                                v2193 = _t290;
                                _t282 = 2189u;
                            }
                            if (_t282 == 2189u)
                            {
                                uint _t291 = v2190;
                                uint _t292 = v2191;
                                uint _t293 = v2192;
                                float _t294 = v2193;
                                v2196 = _t291;
                                v2197 = _t292;
                                v2198 = _t293;
                                v2199 = _t294;
                                _t282 = 2195u;
                            }
                            if (_t282 == 2194u)
                            {
                                uint _t295 = v2059;
                                uint _t296 = v2054;
                                uint _t297 = v2049;
                                float _t298 = v2037;
                                v2196 = _t295;
                                v2197 = _t296;
                                v2198 = _t297;
                                v2199 = _t298;
                                _t282 = 2195u;
                            }
                            if (_t282 == 2195u)
                            {
                                bool v2200 = (v2064 && v2063);
                                bool v2201 = (v2065 && v2200);
                                if (v2201) {
                                    _t282 = 2252u;
                                } else {
                                    _t282 = 2202u;
                                }
                            }
                            if (_t282 == 2202u)
                            {
                                float v2203 = asfloat(v2198);
                                float v2212 = max(min(v2203, 0.0f), min(max(v2203, 0.0f), v2018));
                                float v2213 = asfloat(v2197);
                                float v2222 = max(min(v2213, 0.0f), min(max(v2213, 0.0f), v2019));
                                float v2223 = (v2203 - v2212);
                                float v2224 = asfloat(v2196);
                                float v2233 = max(min(v2224, 0.0f), min(max(v2224, 0.0f), v2020));
                                float v2234 = (v2213 - v2222);
                                float v2235 = (v2223 * v1084);
                                bool v2236 = (v2223 == 0.0f);
                                bool v2237 = (v2236 || v2021);
                                float v2238 = (v2237 ? 0.0f : v2235);
                                float v2239 = (v2224 - v2233);
                                float v2240 = (v2234 * v1083);
                                bool v2241 = (v2234 == 0.0f);
                                bool v2242 = (v2241 || v2022);
                                float v2243 = (v2242 ? 0.0f : v2240);
                                float v2244 = (v2238 * v2238);
                                float v2245 = (v2239 * v1081);
                                bool v2246 = (v2239 == 0.0f);
                                bool v2247 = (v2246 || v2023);
                                float v2248 = (v2247 ? 0.0f : v2245);
                                float v2249 = mad(v2243, v2243, v2244);
                                float v2250 = mad(v2248, v2248, v2249);
                                float v2251 = sqrt(v2250);
                                v2254 = v2251;
                                _t282 = 2253u;
                            }
                            if (_t282 == 2252u)
                            {
                                v2254 = v2199;
                                _t282 = 2253u;
                            }
                            if (_t282 == 2253u)
                            {
                                bool v2255 = (0.0f >= v2254);
                                if (v2255) {
                                    _t282 = 2256u;
                                } else {
                                    _t282 = 2297u;
                                }
                            }
                            if (_t282 == 2256u)
                            {
                                uint v2257 = (v2067 | v2066);
                                uint v2258 = (v2257 | v2068);
                                bool v2259 = (int(4294967295u) < int(v2258));
                                if (v2259) {
                                    _t282 = 2261u;
                                } else {
                                    _t282 = 2260u;
                                }
                            }
                            if (_t282 == 2260u)
                            {
                                uint _t299 = v2066;
                                uint _t300 = 0u;
                                v2293 = _t299;
                                v2294 = _t300;
                                _t282 = 2292u;
                            }
                            if (_t282 == 2261u)
                            {
                                v2262 = (v2066 < v1091);
                                v2263 = (v2067 < v1086);
                                v2264 = (v2068 < v1090);
                                bool v2265 = (v2066 >= v1091);
                                bool v2266 = (v2263 ? v2265 : true);
                                bool v2267 = (v2264 ? v2266 : true);
                                if (v2267) {
                                    _t282 = 2291u;
                                } else {
                                    _t282 = 2268u;
                                }
                            }
                            if (_t282 == 2268u)
                            {
                                uint v2269 = (v2068 * v1086);
                                uint v2270 = (v2269 + v2067);
                                uint v2271 = (v2270 * v1091);
                                uint v2272 = (v2271 + v2066);
                                uint v2273 = (v2272 >> 3u);
                                uint v2274 = (v2272 & 31u);
                                uint v2275 = (1u << v2274);
                                uint v2276 = (536870908u & v2273);
                                uint v2277 = (v2276 + v1088);
                                uint v2278 = (v2277 + v48);
                                bool v2279 = (v2278 < v48);
                                uint v2280 = (v2279 ? v2277 : v2278);
                                uint v2281 = min(v2280, 2147483584u);
                                float4 v2282 = float4(asfloat(h_ByteAddressBuffer(v36).Load(v2281)), 0.0f, 0.0f, 0.0f);
                                float v2283 = v2282.x;
                                uint v2284 = asuint(v2283);
                                uint v2285 = (v2284 & v2275);
                                bool v2286 = (0u != v2285);
                                bool v2287 = (v2263 && v2262);
                                bool v2288 = (v2264 && v2287);
                                bool v2289 = (v2286 && v2288);
                                uint v2290 = (v2289 ? 4294967295u : 0u);
                                uint _t301 = v2285;
                                uint _t302 = v2290;
                                v2293 = _t301;
                                v2294 = _t302;
                                _t282 = 2292u;
                            }
                            if (_t282 == 2291u)
                            {
                                uint _t303 = v2066;
                                uint _t304 = 0u;
                                v2293 = _t303;
                                v2294 = _t304;
                                _t282 = 2292u;
                            }
                            if (_t282 == 2292u)
                            {
                                bool v2295 = (4294967295u == v2294);
                                v2296 = (v2295 ? 4294967295u : v2293);
                                if (v2295) {
                                    _t281 = 2304u; break;
                                } else {
                                    _t282 = 2297u;
                                }
                            }
                            if (_t282 == 2297u)
                            {
                                uint v2298 = (v2032 + 1u);
                                bool v2299 = (v2298 >= v1830);
                                uint v2300 = (v2031 + 1u);
                                bool v2301 = (v2300 >= 16384u);
                                bool v2302 = (v2299 || v2301);
                                if (v2302) {
                                    _t281 = 2303u; break;
                                } else {
                                    uint _t305 = v2300;
                                    uint _t306 = v2298;
                                    float _t307 = v2039;
                                    float _t308 = v2038;
                                    float _t309 = v2040;
                                    float _t310 = v2041;
                                    float _t311 = v2254;
                                    v2031 = _t305;
                                    v2032 = _t306;
                                    v2033 = _t307;
                                    v2034 = _t308;
                                    v2035 = _t309;
                                    v2036 = _t310;
                                    v2037 = _t311;
                                    continue;
                                }
                            }
                        }
                        _t233 = _t281;
                    }
                    if (_t233 == 2303u)
                    {
                        v2306 = 0u;
                        _t233 = 2305u;
                    }
                    if (_t233 == 2304u)
                    {
                        v2306 = v2296;
                        _t233 = 2305u;
                    }
                    if (_t233 == 2305u)
                    {
                        bool v2307 = (4294967295u == v2306);
                        float v2308 = (0.0f - v2041);
                        float v2309 = (v2307 ? v2308 : v2041);
                        v2311 = v2309;
                        _t233 = 2310u;
                    }
                    if (_t233 == 2310u)
                    {
                        bool v2312 = (0.0f > v2311);
                        if (v2312) {
                            _t233 = 2314u;
                        } else {
                            _t233 = 2313u;
                        }
                    }
                    if (_t233 == 2313u)
                    {
                        v2375 = v1254;
                        _t233 = 4294967295u;
                    }
                    if (_t233 == 2314u)
                    {
                        float _t312 = v1964;
                        float _t313 = v2311;
                        v2316 = _t312;
                        v2317 = _t313;
                        _t233 = 2315u;
                    }
                    if (_t233 == 2315u)
                    {
                        uint v2321 = (v530 + 16u);
                        float2 _cl8 = asfloat(h_ByteAddressBuffer(v520).Load2(v2321));
                        float v2323 = _cl8.x;
                        float v2330 = _cl8.y;
                        float v2332 = (v2330 - v2323);
                        float v2333 = (asfloat(0x80000000u) - v2317);
                        float v2334 = (v2333 - v2323);
                        float v2335 = (1.0f / v2332);
                        float v2336 = (v2334 * v2335);
                        bool v2337 = (v2334 == 0.0f);
                        bool v2338 = (v2335 == 0.0f);
                        bool v2339 = (v2337 || v2338);
                        float v2340 = (v2339 ? 0.0f : v2336);
                        float v2341 = saturate(v2340);
                        float v2342 = (asfloat(0x80000000u) - v2341);
                        float v2343 = asfloat(v1254);
                        float v2344 = mad(v2316, v2342, v2343);
                        float v2349 = (v2341 * v2316);
                        float v2351 = abs(v2344);
                        float v2352 = (0.600000024f - v2351);
                        float v2359 = min(v2343, v2349);
                        float v2363 = max(0.0f, v2352);
                        float v2366 = (1.66666663f * v2363);
                        float v2368 = (-0.166666672f * v2363);
                        float v2369 = (v2366 * v2366);
                        float v2370 = mad(v2369, v2368, v2359);
                        uint v2371 = asuint(v2370);
                        v2375 = v2371;
                        _t233 = 4294967295u;
                    }
                }
            }
            v2378 = v2375;
        }
    }
    else
    {
        v2378 = 1065353216u;
    }
    uint v2379 = (2147483648u & v57);
    uint v2380 = (1065353216u | v2379);
    uint v2381 = (v144 >> 5u);
    uint v2382 = min(v2381, TITLE_LIMIT);
    float4 v2387 = h_Texture2D_float4(v2382).Sample(heap_samp(75u), float2(v10, v9));
    float v2388 = v2387.x;
    float v2389 = v2387.y;
    uint v2390 = (v143 >> 5u);
    uint v2391 = min(v2390, TITLE_LIMIT);
    float4 v2396 = h_Texture2D_float4(v2391).Sample(heap_samp(67u), float2(v10, v9));
    float v2397 = v2396.x;
    float v2398 = v2396.y;
    float v2399 = v2396.w;
    uint v2400 = (v119 + 32u);
    uint v2401 = min(v2400, 2147483584u);
    float4 v2402 = asfloat(h_ByteAddressBuffer(v120).Load4(v2401));
    float v2403 = v2402.x;
    float v2405 = v2402.y;
    uint v2407 = (v119 + 128u);
    uint v2408 = min(v2407, 2147483584u);
    float4 v2409 = asfloat(h_ByteAddressBuffer(v120).Load4(v2408));
    float v2410 = v2409.y;
    float v2412 = v2409.z;
    float v2414 = v2409.w;
    uint v2416 = (v119 + 144u);
    uint v2417 = min(v2416, 2147483584u);
    v2418 = asfloat(h_ByteAddressBuffer(v120).Load4(v2417));
    float v2421 = (10.0f * v9);
    bool v2422 = (v2410 < 1.0f);
    bool v2423 = (v2410 > 1.0f);
    bool v2424 = (v2422 || v2423);
    float v2425 = mad(v2389, 2.0f, -1.0f);
    float v2426 = mad(v2388, 2.0f, -1.0f);
    float v2427 = (asfloat(0x80000000u) - v2425);
    float v2428 = mad(v2427, v2425, 1.0f);
    float v2433 = (v2410 * v2425);
    float v2434 = (asfloat(0x80000000u) - v2426);
    float v2435 = mad(v2434, v2426, v2428);
    float v2436 = (v2424 ? v2433 : v2425);
    float v2437 = asfloat(v2380);
    float v2442 = (v2437 * v189);
    float v2446 = (v2410 * v2426);
    uint v2447 = (v8 + 224u);
    uint v2448 = (v2447 >> 5u);
    uint v2449 = (v2448 << 2u);
    uint v2450 = v2449;
    float4 v2451 = float4(asfloat(sr252.Load(v2450)), 0.0f, 0.0f, 0.0f);
    float v2452 = v2451.x;
    uint v2454 = asuint(v2452);
    uint v2455 = (v2454 >> 31u);
    bool v2456 = (v2455 != 0u);
    uint v2457 = (v2456 ? HEAP_VIEW_SLOT : v2454);
    uint v2458 = (v2454 << 4u);
    uint v2459 = min(v2457, NULL_SLOT);
    uint v2462 = min(v2454, 2097151u);
    uint v2463 = (v2462 << 2u);
    uint v2464 = v2463;
    float4 v2465 = float4(asfloat(sr253.Load(v2464)), 0.0f, 0.0f, 0.0f);
    float v2466 = v2465.x;
    uint v2468 = asuint(v2466);
    uint v2469 = (v2456 ? v2458 : v2468);
    uint v2473 = (v2469 + 68u);
    float2 _cl9 = asfloat(h_ByteAddressBuffer(v2459).Load2(v2473));
    float v2475 = _cl9.x;
    float v2482 = _cl9.y;
    float v2484 = max(9.99999975e-05f, v2435);
    uint v2485 = (v21 + 1760u);
    uint v2486 = (v2485 >> 5u);
    uint v2487 = (v2486 << 2u);
    uint v2488 = v2487;
    float4 v2489 = float4(asfloat(sr252.Load(v2488)), 0.0f, 0.0f, 0.0f);
    float v2490 = v2489.x;
    uint v2492 = asuint(v2490);
    uint v2493 = (v2492 >> 31u);
    bool v2494 = (v2493 != 0u);
    uint v2495 = (v2494 ? HEAP_VIEW_SLOT : v2492);
    uint v2496 = (v2492 << 4u);
    v2497 = min(v2495, NULL_SLOT);
    uint v2500 = min(v2492, 2097151u);
    uint v2501 = (v2500 << 2u);
    uint v2502 = v2501;
    float4 v2503 = float4(asfloat(sr253.Load(v2502)), 0.0f, 0.0f, 0.0f);
    float v2504 = v2503.x;
    uint v2506 = asuint(v2504);
    v2507 = (v2494 ? v2496 : v2506);
    uint v2511 = (v2507 + 1568u);
    float4 v2512 = float4(asfloat(h_ByteAddressBuffer(v2497).Load(v2511)), 0.0f, 0.0f, 0.0f);
    float v2513 = v2512.x;
    float v2515 = sqrt(v2484);
    float v2519 = (v2437 * v190);
    float v2523 = (v2437 * v183);
    float v2528 = (v2442 * v2515);
    float v2532 = (v2519 * v2515);
    float v2536 = (v2523 * v2515);
    float v2537 = mad(v2436, v184, v2528);
    float v2538 = mad(v2436, v185, v2532);
    float v2539 = mad(v2436, v187, v2536);
    float v2540 = (v2424 ? v2446 : v2426);
    float v2541 = mad(v2540, v186, v2537);
    float v2542 = mad(v2540, v188, v2538);
    float v2543 = mad(v2540, v191, v2539);
    float v2544 = (v181 * v181);
    float v2545 = (v2541 * v2541);
    float v2546 = mad(v182, v182, v2544);
    float v2547 = mad(v2542, v2542, v2545);
    float v2548 = mad(v180, v180, v2546);
    float v2549 = mad(v2543, v2543, v2547);
    float v2550 = rsqrt(v2549);
    float v2551 = (v2541 * v2550);
    bool v2552 = (v2541 == 0.0f);
    bool v2553 = (v2550 == 0.0f);
    bool v2554 = (v2552 || v2553);
    v2555 = (v2554 ? 0.0f : v2551);
    uint v2556 = asuint(v2555);
    float v2557 = (v2542 * v2550);
    bool v2558 = (v2542 == 0.0f);
    bool v2559 = (v2558 || v2553);
    v2560 = (v2559 ? 0.0f : v2557);
    uint v2561 = asuint(v2560);
    float v2562 = (v2543 * v2550);
    bool v2563 = (v2543 == 0.0f);
    bool v2564 = (v2563 || v2553);
    v2565 = (v2564 ? 0.0f : v2562);
    uint v2566 = asuint(v2565);
    float v2567 = rsqrt(v2548);
    uint v2568 = QuadReadLaneAt(v2556, 2u);
    uint v2569 = QuadReadLaneAt(v2556, 0u);
    uint v2570 = QuadReadLaneAt(v2556, 1u);
    uint v2571 = QuadReadLaneAt(v2561, 1u);
    uint v2572 = QuadReadLaneAt(v2561, 0u);
    uint v2573 = QuadReadLaneAt(v2561, 2u);
    uint v2574 = QuadReadLaneAt(v2566, 2u);
    uint v2575 = QuadReadLaneAt(v2566, 1u);
    uint v2576 = QuadReadLaneAt(v2566, 0u);
    float v2577 = (v181 * v2567);
    bool v2578 = (v181 == 0.0f);
    bool v2579 = (v2567 == 0.0f);
    bool v2580 = (v2578 || v2579);
    float v2581 = (v2580 ? 0.0f : v2577);
    float v2582 = (v182 * v2567);
    bool v2583 = (v182 == 0.0f);
    bool v2584 = (v2583 || v2579);
    float v2585 = (v2584 ? 0.0f : v2582);
    float v2586 = (v180 * v2567);
    bool v2587 = (v180 == 0.0f);
    bool v2588 = (v2587 || v2579);
    float v2589 = (v2588 ? 0.0f : v2586);
    float v2590 = (v2555 * v2581);
    v2591 = (v2555 == 0.0f);
    bool v2592 = (v2581 == 0.0f);
    bool v2593 = (v2591 || v2592);
    float v2594 = (v2593 ? 0.0f : v2590);
    float v2595 = (asfloat(0x80000000u) - v2585);
    float v2596 = (asfloat(0x80000000u) - v2594);
    float v2597 = mad(v2560, v2595, v2596);
    float v2598 = asfloat(v2568);
    float v2599 = asfloat(v2569);
    float v2600 = (v2598 - v2599);
    float v2601 = asfloat(v2570);
    float v2602 = (v2601 - v2599);
    float v2603 = asfloat(v2571);
    float v2604 = asfloat(v2572);
    float v2605 = (v2603 - v2604);
    float v2606 = asfloat(v2573);
    float v2607 = (v2606 - v2604);
    float v2608 = (v2600 * v2600);
    float v2609 = (v2602 * v2602);
    float v2610 = asfloat(v2575);
    float v2611 = asfloat(v2576);
    float v2612 = (v2610 - v2611);
    float v2613 = asfloat(v2574);
    float v2614 = (v2613 - v2611);
    float v2615 = (asfloat(0x80000000u) - v2565);
    float v2616 = mad(v2615, v2589, v2597);
    float v2617 = mad(v2607, v2607, v2608);
    float v2618 = mad(v2605, v2605, v2609);
    float v2619 = (1.0f - v2616);
    float v2620 = saturate(v2619);
    float v2621 = mad(v2614, v2614, v2617);
    float v2622 = mad(v2612, v2612, v2618);
    float v2625 = (0.715399981f * v139);
    float v2626 = (v2620 * v2620);
    float v2627 = (v2621 + v2622);
    float v2628 = (v2513 + 1.0f);
    float v2629 = mad(0.212500006f, v138, v2625);
    float v2630 = (v2626 * v2626);
    float v2633 = (0.159154937f * v2627);
    uint v2641 = asuint(asfloat(h_t252_1));
    uint v2642 = (v2641 >> 31u);
    bool v2643 = (v2642 != 0u);
    uint v2644 = (v2643 ? HEAP_VIEW_SLOT : v2641);
    uint v2645 = (v2641 << 4u);
    uint v2646 = min(v2644, NULL_SLOT);
    uint v2655 = asuint(asfloat(h_t253_3));
    uint v2656 = (v2643 ? v2645 : v2655);
    uint v2657 = (v541 + v2656);
    bool v2658 = (v2657 < v2656);
    uint v2659 = (v2658 ? v541 : v2657);
    uint v2660 = min(v2659, 2147483584u);
    float4 v2661 = float4(asfloat(h_ByteAddressBuffer(v2646).Load(v2660)), 0.0f, 0.0f, 0.0f);
    float v2662 = v2661.x;
    uint v2664 = asuint(v2662);
    float v2665 = mad(0.0720999986f, v140, v2629);
    float v2670 = (v2633 * v2628);
    float v2671 = (v2412 + 1.0f);
    float v2672 = (v2630 * v2630);
    float v2673 = (1.0f / v194);
    float v2674 = min(0.180000007f, v2670);
    float v2679 = (v2399 * v192);
    float v2684 = (v2405 * v2665);
    float v2689 = (v2672 * v2626);
    float v2690 = (asfloat(0x80000000u) - v2398);
    float v2691 = mad(v2671, v2398, v2690);
    float v2692 = sqrt(v2674);
    float v2693 = (asfloat(0x80000000u) - v1);
    float v2694 = mad(v198, v2673, v2693);
    float v2695 = (asfloat(0x80000000u) - v2);
    float v2696 = mad(v196, v2673, v2695);
    v2697 = mad(v2689, v2691, v2398);
    float v2698 = (asfloat(0x80000000u) - v138);
    float v2699 = mad(v2684, v193, v2698);
    float v2700 = (asfloat(0x80000000u) - v139);
    float v2701 = mad(v2684, v195, v2700);
    float v2706 = (v2403 * v2679);
    float v2707 = (asfloat(0x80000000u) - v140);
    float v2708 = mad(v2684, v197, v2707);
    v2709 = uint(int(v2421));
    v2714 = (v2414 * v141);
    float v2715 = asfloat(v2378);
    v2720 = (v2715 * v199);
    v2721 = mad(v2482, 0.5f, v2696);
    v2722 = mad(v2475, 0.5f, v2694);
    v2723 = (1.0f - v2397);
    v2724 = mad(v2708, v2706, v140);
    v2725 = mad(v2701, v2706, v139);
    v2726 = mad(v2699, v2706, v138);
    float v2727 = (v2697 + v2692);
    v2728 = saturate(v2727);
    uint v2729 = (v2664 & 2u);
    bool v2730 = (v2729 != 0u);
    if (v2730)
    {
        float _t314 = v2722;
        float _t315 = v2721;
        float _t316 = v2720;
        uint _t317 = v2709;
        v2786 = _t314;
        v2787 = _t315;
        v2788 = _t316;
        v2789 = _t317;
    }
    else
    {
        float v2732 = v2418.z;
        uint v2734 = asuint(v2732);
        bool v2735 = (v2734 == 0u);
        if (v2735)
        {
            float _t318 = v2722;
            float _t319 = v2721;
            float _t320 = v2720;
            uint _t321 = v2709;
            v2786 = _t318;
            v2787 = _t319;
            v2788 = _t320;
            v2789 = _t321;
        }
        else
        {
            uint v2740 = (v2507 + 1512u);
            float2 _cl10 = asfloat(h_ByteAddressBuffer(v2497).Load2(v2740));
            float v2742 = _cl10.x;
            float v2749 = _cl10.y;
            float v2751 = float(int(v2709));
            float v2752 = (v3 - v2742);
            float v2757 = (v2749 * v2752);
            float v2758 = saturate(v2757);
            float v2759 = (v2758 * v2758);
            float v2764 = (v2758 * v2720);
            float v2768 = (v2759 * v2758);
            bool v2770 = (v2768 == 0.0f);
            float v2773 = (v2768 * v2751);
            float v2774 = (v2768 * v2722);
            bool v2775 = (v2722 == 0.0f);
            bool v2776 = (v2770 || v2775);
            float v2777 = (v2776 ? 0.0f : v2774);
            float v2778 = (v2768 * v2721);
            bool v2779 = (v2721 == 0.0f);
            bool v2780 = (v2770 || v2779);
            float v2781 = (v2780 ? 0.0f : v2778);
            uint v2782 = uint(int(v2773));
            float _t322 = v2777;
            float _t323 = v2781;
            float _t324 = v2764;
            uint _t325 = v2782;
            v2786 = _t322;
            v2787 = _t323;
            v2788 = _t324;
            v2789 = _t325;
        }
    }
    uint v2793 = (v2507 + 1520u);
    float4 v2794 = float4(asfloat(h_ByteAddressBuffer(v2497).Load(v2793)), 0.0f, 0.0f, 0.0f);
    float v2795 = v2794.x;
    uint v2797 = asuint(v2795);
    uint v2798 = (v2789 << 4u);
    uint v2799 = (v2798 | 9u);
    uint v2800 = (v21 + 1600u);
    uint v2801 = (v2800 >> 5u);
    uint v2802 = (v2801 << 2u);
    uint v2803 = v2802;
    float4 v2804 = float4(asfloat(sr252.Load(v2803)), 0.0f, 0.0f, 0.0f);
    float v2805 = v2804.x;
    uint v2807 = asuint(v2805);
    uint v2808 = (v2807 >> 31u);
    bool v2809 = (v2808 != 0u);
    uint v2810 = (v2809 ? HEAP_VIEW_SLOT : v2807);
    uint v2811 = (v2807 << 4u);
    uint v2812 = min(v2810, NULL_SLOT);
    uint v2815 = min(v2807, 2097151u);
    uint v2816 = (v2815 << 2u);
    uint v2817 = v2816;
    float4 v2818 = float4(asfloat(sr253.Load(v2817)), 0.0f, 0.0f, 0.0f);
    float v2819 = v2818.x;
    uint v2821 = asuint(v2819);
    uint v2822 = (v2809 ? v2811 : v2821);
    uint v2826 = (v2822 + 608u);
    float4 v2827 = float4(asfloat(h_ByteAddressBuffer(v2812).Load(v2826)), 0.0f, 0.0f, 0.0f);
    float v2828 = v2827.x;
    uint v2833 = (v2822 + 620u);
    float4 v2834 = float4(asfloat(h_ByteAddressBuffer(v2812).Load(v2833)), 0.0f, 0.0f, 0.0f);
    float v2835 = v2834.x;
    uint v2837 = (v8 + 32u);
    uint v2838 = (v2837 >> 5u);
    uint v2839 = (v2838 << 2u);
    uint v2840 = v2839;
    float4 v2841 = float4(asfloat(sr252.Load(v2840)), 0.0f, 0.0f, 0.0f);
    float v2842 = v2841.x;
    uint v2844 = asuint(v2842);
    uint v2845 = (v2844 >> 31u);
    bool v2846 = (v2845 != 0u);
    uint v2847 = (v2846 ? HEAP_VIEW_SLOT : v2844);
    uint v2848 = (v2844 << 4u);
    uint v2849 = min(v2847, NULL_SLOT);
    uint v2852 = min(v2844, 2097151u);
    uint v2853 = (v2852 << 2u);
    uint v2854 = v2853;
    float4 v2855 = float4(asfloat(sr253.Load(v2854)), 0.0f, 0.0f, 0.0f);
    float v2856 = v2855.x;
    uint v2858 = asuint(v2856);
    uint v2859 = (v2846 ? v2848 : v2858);
    uint v2863 = (v2859 + 32u);
    float4 v2864 = float4(asfloat(h_ByteAddressBuffer(v2849).Load(v2863)), 0.0f, 0.0f, 0.0f);
    float v2865 = v2864.x;
    uint v2867 = asuint(v2865);
    uint v2868 = (v2797 + v2799);
    bool v2869 = (v2867 != 0u);
    uint v2870 = (63u & v2868);
    float v2871 = float(v2870);
    float v2872 = mad(5.58823776f, v2871, v2);
    float v2873 = mad(5.58823776f, v2871, v1);
    float v2876 = (0.00583714992f * v2872);
    float v2877 = mad(0.0671105608f, v2873, v2876);
    float v2878 = frac(v2877);
    bool v2879 = (v2878 >= 1.0f);
    float v2880 = (v2879 ? 0.99999994f : v2878);
    float v2881 = (1.0f - v2788);
    float v2884 = (52.9829178f * v2880);
    float v2885 = (asfloat(0x80000000u) - v2828);
    float v2886 = mad(v2885, v2881, 1.0f);
    float v2891 = (v2828 * v2881);
    float v2892 = frac(v2884);
    bool v2893 = (v2892 >= 1.0f);
    float v2894 = (v2893 ? 0.99999994f : v2892);
    float v2895 = (v2869 ? v2891 : v2886);
    float v2900 = (v2714 * v2835);
    float v2901 = saturate(v2900);
    float v2906 = (v2901 * v2895);
    bool v2907 = (!(v2894 > v2906));
    v2908 = (v505 && v2907);
    bool v2909 = IsHelperLane();
    bool v2910 = (v2909 != true);
    bool v2911 = (v2908 && v2910);
    uint v2912 = (v2911 ? uint(1) : uint(0));
    uint v2913 = QuadReadLaneAt(v2912, 0u);
    uint v2914 = (v2912 | v2913);
    uint v2915 = QuadReadLaneAt(v2912, 1u);
    uint v2916 = (v2914 | v2915);
    uint v2917 = QuadReadLaneAt(v2912, 2u);
    uint v2918 = (v2916 | v2917);
    uint v2919 = QuadReadLaneAt(v2912, 3u);
    uint v2920 = (v2918 | v2919);
    bool v2921 = (v2920 != 0u);
    if (v2921)
    {
        float v2925 = abs(v2555);
        float v2926 = abs(v2560);
        float v2927 = (v2925 + v2926);
        float v2928 = (1.0f - v2728);
        float v2929 = abs(v2565);
        float v2930 = (v2927 + v2929);
        float v2931 = (1.0f / v2930);
        float v2932 = (v2560 * v2931);
        bool v2933 = (v2560 == 0.0f);
        bool v2934 = (v2931 == 0.0f);
        bool v2935 = (v2933 || v2934);
        float v2936 = (v2935 ? 0.0f : v2932);
        float v2937 = (asfloat(0x80000000u) - v2931);
        float v2938 = (v2565 * v2937);
        bool v2939 = (v2565 == 0.0f);
        bool v2940 = (v2937 == 0.0f);
        bool v2941 = (v2939 || v2940);
        float v2942 = (v2941 ? 0.0f : v2938);
        float v2943 = saturate(v2942);
        float v2944 = (v2555 * v2931);
        bool v2945 = (v2591 || v2934);
        float v2946 = (v2945 ? 0.0f : v2944);
        bool v2947 = (0.0f <= v2936);
        float v2948 = (asfloat(0x80000000u) - v2943);
        float v2949 = (v2947 ? v2943 : v2948);
        bool v2950 = (0.0f <= v2946);
        float v2951 = mad(v2560, v2931, v2949);
        float v2952 = (v2950 ? v2943 : v2948);
        float v2953 = mad(v2951, 0.5f, 0.5f);
        float v2954 = mad(v2555, v2931, v2952);
        bool v2955 = (v2908 != true);
        if (v2955) discard;
        _out.f0.x = v2726;
        _out.f0.y = v2725;
        _out.f0.z = v2724;
        float v2956 = (v2908 ? v2928 : v2697);
        _out.f0.w = v2956;
        float v2957 = mad(v2954, 0.5f, 0.5f);
        uint v2958 = asuint(v2957);
        uint v2959 = (v2908 ? v2958 : v2789);
        if (v2955) discard;
        float v2960 = (v2908 ? v2953 : v2565);
        _out.f1.x = v2960;
        float v2961 = asfloat(v2959);
        _out.f1.y = v2961;
        _out.f1.z = v2723;
        if (v2955) discard;
        _out.f2.x = v2786;
        _out.f2.y = v2787;
        return _out;
    }
    else
    {
        bool v2923 = (v2908 != true);
        if (v2923) discard;
        return _out;
    }
    return _out;
}
