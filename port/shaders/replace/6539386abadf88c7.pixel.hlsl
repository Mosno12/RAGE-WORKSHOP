// larp-dxc: -Gis
// Lifted lossless optimization of 6539386abadf88c7.pixel (Batch 2 upgrade (+11.4..+12.9% vs Tier 3)).
// Verified mathematically & visually faithful on RTX 5060 (Blackwell, SM 6.6) against Tier 3 larp-shader.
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
    uint h_t252_0 = sr252.Load(min((((ud[2].x + 800u) >> 5u) << 2u), 2147483584u));
    uint h_t253_1 = sr253.Load(min((min(h_t252_0, 2097151u) << 2u), 2147483584u));
    uint v469 = 0u;
    uint v470 = 0u;
    uint v471 = 0u;
    uint v472 = 0u;
    float v473 = 0.0f;
    float v474 = 0.0f;
    uint v476 = 0u;
    uint v477 = 0u;
    uint v478 = 0u;
    uint v479 = 0u;
    float v480 = 0.0f;
    float v481 = 0.0f;
    bool v482 = false;
    uint v484 = 0u;
    uint v485 = 0u;
    uint v486 = 0u;
    uint v487 = 0u;
    float v488 = 0.0f;
    float v489 = 0.0f;
    bool v490 = false;
    uint v610 = 0u;
    uint v611 = 0u;
    float v612 = 0.0f;
    float v613 = 0.0f;
    uint v947 = 0u;
    float v948 = 0.0f;
    float v953 = 0.0f;
    uint v954 = 0u;
    float v955 = 0.0f;
    float v1013 = 0.0f;
    float v1014 = 0.0f;
    uint v1040 = 0u;
    uint v1041 = 0u;
    uint v1042 = 0u;
    uint v1043 = 0u;
    float v1044 = 0.0f;
    float v1045 = 0.0f;
    float v1046 = 0.0f;
    float v1047 = 0.0f;
    uint v1049 = 0u;
    uint v1050 = 0u;
    uint v1051 = 0u;
    uint v1052 = 0u;
    float v1053 = 0.0f;
    float v1054 = 0.0f;
    float v1055 = 0.0f;
    float v1056 = 0.0f;
    uint v1057 = 0u;
    uint v1082 = 0u;
    float v1083 = 0.0f;
    float v1084 = 0.0f;
    uint v1092 = 0u;
    float v1093 = 0.0f;
    float v1094 = 0.0f;
    uint v1104 = 0u;
    float v1105 = 0.0f;
    float v1106 = 0.0f;
    float v1154 = 0.0f;
    float v1170 = 0.0f;
    float v1173 = 0.0f;
    float v1574 = 0.0f;
    float v1575 = 0.0f;
    float v1576 = 0.0f;
    uint v1577 = 0u;
    float4 v209 = float4(0.0f, 0.0f, 0.0f, 0.0f);
    uint v15 = 0u;
    uint v19 = 0u;
    uint v17 = 0u;
    float v210 = 0.0f;
    float v16 = 0.0f;
    bool v202 = false;
    float v14 = 0.0f;
    bool v203 = false;
    float v18 = 0.0f;
    bool v204 = false;
    float v137 = 0.0f;
    bool v206 = false;
    float v212 = 0.0f;
    float v139 = 0.0f;
    float v205 = 0.0f;
    uint v176 = 0u;
    uint v21 = 0u;
    uint v526 = 0u;
    uint v8 = 0u;
    uint v492 = 0u;
    uint v551 = 0u;
    uint v541 = 0u;
    float v182 = 0.0f;
    float v181 = 0.0f;
    float v180 = 0.0f;
    uint v515 = 0u;
    uint v604 = 0u;
    float v596 = 0.0f;
    float v597 = 0.0f;
    float v598 = 0.0f;
    float v869 = 0.0f;
    float v782 = 0.0f;
    float v875 = 0.0f;
    float v786 = 0.0f;
    float v863 = 0.0f;
    float v788 = 0.0f;
    float v851 = 0.0f;
    bool v882 = false;
    float v846 = 0.0f;
    bool v883 = false;
    float v856 = 0.0f;
    bool v884 = false;
    bool v890 = false;
    bool v881 = false;
    uint v864 = 0u;
    uint v789 = 0u;
    uint v870 = 0u;
    uint v783 = 0u;
    uint v876 = 0u;
    uint v787 = 0u;
    uint v505 = 0u;
    uint v608 = 0u;
    uint v845 = 0u;
    uint v595 = 0u;
    uint v1066 = 0u;
    float v1077 = 0.0f;
    uint v1064 = 0u;
    uint v1085 = 0u;
    float v1079 = 0.0f;
    float v1089 = 0.0f;
    bool v1090 = false;
    bool v1087 = false;
    uint v1065 = 0u;
    uint v1098 = 0u;
    float v1078 = 0.0f;
    float v1100 = 0.0f;
    float v1075 = 0.0f;
    bool v1080 = false;
    bool v1101 = false;
    uint v1107 = 0u;
    uint v1095 = 0u;
    uint v48 = 0u;
    uint v36 = 0u;
    float v1125 = 0.0f;
    bool v1110 = false;
    bool v1102 = false;
    bool v1112 = false;
    float v1155 = 0.0f;
    uint v57 = 0u;
    float v183 = 0.0f;
    uint v144 = 0u;
    float v10 = 0.0f;
    float v9 = 0.0f;
    uint v143 = 0u;
    uint v130 = 0u;
    uint v131 = 0u;
    float v190 = 0.0f;
    float v184 = 0.0f;
    float v185 = 0.0f;
    float v186 = 0.0f;
    float v188 = 0.0f;
    float v187 = 0.0f;
    float v189 = 0.0f;
    float v191 = 0.0f;
    float v68 = 0.0f;
    float v67 = 0.0f;
    float v69 = 0.0f;
    float v194 = 0.0f;
    float v192 = 0.0f;
    float v1 = 0.0f;
    float v198 = 0.0f;
    float v2 = 0.0f;
    float v196 = 0.0f;
    float v193 = 0.0f;
    float v195 = 0.0f;
    float v197 = 0.0f;
    float v70 = 0.0f;
    float v199 = 0.0f;
    uint v1307 = 0u;
    uint v1297 = 0u;
    uint v1498 = 0u;
    float v3 = 0.0f;
    float v1508 = 0.0f;
    float v1510 = 0.0f;
    float v1509 = 0.0f;
    float v1503 = 0.0f;
    bool v1696 = false;
    float v1347 = 0.0f;
    float v1352 = 0.0f;
    float v1516 = 0.0f;
    float v1357 = 0.0f;
    bool v1383 = false;
    float v1514 = 0.0f;
    float v1513 = 0.0f;
    float v1512 = 0.0f;
    float v1486 = 0.0f;
    float v1511 = 0.0f;
    uint v438 = 0u;
    uint v428 = 0u;
    uint v433 = 0u;
    uint v422 = 0u;
    float v385 = 0.0f;
    float v394 = 0.0f;
    uint v312 = 0u;
    uint v302 = 0u;
    uint v307 = 0u;
    uint v296 = 0u;
    float v245 = 0.0f;
    float v267 = 0.0f;
    uint v858 = 0u;
    uint v779 = 0u;
    uint v781 = 0u;
    uint v784 = 0u;
    uint v1027 = 0u;
    float v1059 = 0.0f;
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
    uint v60 = (v58 >> 5u);
    uint v61 = min(v60, TITLE_LIMIT);
    float4 v66 = h_Texture2D_float4(v61).Sample(heap_samp(82u), float2(v10, v9));
    v67 = v66.x;
    v68 = v66.y;
    v69 = v66.z;
    v70 = v66.w;
    uint v71 = (v8 + 96u);
    uint v72 = (v71 >> 5u);
    uint v73 = (v72 << 2u);
    uint v74 = v73;
    float4 v75 = float4(asfloat(sr252.Load(v74)), 0.0f, 0.0f, 0.0f);
    float v76 = v75.x;
    uint v78 = asuint(v76);
    uint v79 = (v78 >> 31u);
    bool v80 = (v79 != 0u);
    uint v81 = (v80 ? HEAP_VIEW_SLOT : v78);
    uint v82 = (v78 << 4u);
    uint v83 = min(v81, NULL_SLOT);
    uint v86 = min(v78, 2097151u);
    uint v87 = (v86 << 2u);
    uint v88 = v87;
    float4 v89 = float4(asfloat(sr253.Load(v88)), 0.0f, 0.0f, 0.0f);
    float v90 = v89.x;
    uint v92 = asuint(v90);
    uint v93 = (v80 ? v82 : v92);
    uint v97 = (v93 + 20u);
    float4 v98 = float4(asfloat(h_ByteAddressBuffer(v83).Load(v97)), 0.0f, 0.0f, 0.0f);
    float v99 = v98.x;
    uint v101 = asuint(v99);
    float v107 = _cl0.z;
    uint v109 = asuint(v107);
    float v115 = _cl0.y;
    uint v117 = asuint(v115);
    uint v118 = ud[2].z;
    uint v119 = (v118 >> 5u);
    uint v120 = (v119 << 2u);
    uint v121 = v120;
    float4 v122 = float4(asfloat(sr252.Load(v121)), 0.0f, 0.0f, 0.0f);
    float v123 = v122.x;
    uint v125 = asuint(v123);
    uint v126 = (v125 >> 31u);
    bool v127 = (v126 != 0u);
    uint v128 = (v127 ? HEAP_VIEW_SLOT : v125);
    uint v129 = (v125 << 4u);
    v130 = (v127 ? v129 : 0u);
    v131 = min(v128, NULL_SLOT);
    uint v134 = (v130 + 160u);
    uint v135 = min(v134, 2147483584u);
    float4 v136 = asfloat(h_ByteAddressBuffer(v131).Load4(v135));
    v137 = v136.x;
    v139 = v136.y;
    uint v142 = (v101 * 48u);
    v143 = (v117 << 5u);
    v144 = (v109 << 5u);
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
    bool v177 = (v137 < 0.0f);
    bool v178 = (v137 > 0.0f);
    bool v179 = (v177 || v178);
    v180 = _in.f7.z;
    v181 = _in.f7.y;
    v182 = _in.f7.x;
    v183 = _in.f2.x;
    v184 = _in.f2.z;
    v185 = _in.f6.y;
    v186 = _in.f6.x;
    v187 = _in.f5.y;
    v188 = _in.f6.z;
    v189 = _in.f5.x;
    v190 = _in.f2.y;
    v191 = _in.f5.z;
    v192 = _in.f10.w;
    v193 = _in.f10.x;
    v194 = _in.f11.w;
    v195 = _in.f10.y;
    v196 = _in.f11.y;
    v197 = _in.f10.z;
    v198 = _in.f11.x;
    v199 = _in.f3;
    uint v200 = (v130 + 144u);
    float v201 = (v16 * v16);
    v202 = (v16 == 0.0f);
    v203 = (v14 == 0.0f);
    v204 = (v18 == 0.0f);
    v205 = saturate(v70);
    v206 = (v137 == 0.0f);
    uint v207 = min(v200, 2147483584u);
    float v208 = mad(v14, v14, v201);
    v209 = asfloat(h_ByteAddressBuffer(v131).Load4(v207));
    v210 = mad(v18, v18, v208);
    uint _t1;
    if (v179) {
        _t1 = 342u;
    } else {
        _t1 = 211u;
    }
    if (_t1 == 211u)
    {
        v212 = v209.w;
        bool v214 = (v212 < 0.0f);
        bool v215 = (v212 > 0.0f);
        bool v216 = (v214 || v215);
        if (v216) {
            _t1 = 218u;
        } else {
            _t1 = 217u;
        }
    }
    if (_t1 == 217u)
    {
        uint _t2 = 0u;
        uint _t3 = 0u;
        uint _t4 = 0u;
        uint _t5 = 0u;
        float _t6 = 0.0f;
        float _t7 = 0.0f;
        bool _t8 = true;
        v484 = _t2;
        v485 = _t3;
        v486 = _t4;
        v487 = _t5;
        v488 = _t6;
        v489 = _t7;
        v490 = _t8;
        _t1 = 4294967295u;
    }
    if (_t1 == 218u)
    {
        uint v219 = QuadReadLaneAt(v15, 0u);
        uint v220 = QuadReadLaneAt(v15, 1u);
        uint v221 = QuadReadLaneAt(v19, 0u);
        uint v222 = QuadReadLaneAt(v19, 2u);
        uint v223 = QuadReadLaneAt(v17, 0u);
        uint v224 = QuadReadLaneAt(v17, 2u);
        uint v225 = QuadReadLaneAt(v19, 1u);
        uint v226 = QuadReadLaneAt(v15, 2u);
        uint v227 = QuadReadLaneAt(v17, 1u);
        float v228 = asfloat(v220);
        float v229 = asfloat(v219);
        float v230 = (v228 - v229);
        float v231 = asfloat(v222);
        float v232 = asfloat(v221);
        float v233 = (v231 - v232);
        float v234 = asfloat(v224);
        float v235 = asfloat(v223);
        float v236 = (v234 - v235);
        float v237 = asfloat(v225);
        float v238 = (v237 - v232);
        float v239 = asfloat(v226);
        float v240 = (v239 - v229);
        v245 = (v230 * v233);
        float v246 = asfloat(v227);
        float v247 = (v246 - v235);
        float v252 = (v238 * v236);
        float v253 = (asfloat(0x80000000u) - v245);
        float v254 = mad(v238, v240, v253);
        float v259 = (v247 * v240);
        float v260 = (asfloat(0x80000000u) - v252);
        float v261 = mad(v247, v233, v260);
        float v262 = (v254 * v254);
        float v263 = (asfloat(0x80000000u) - v259);
        float v264 = mad(v230, v236, v263);
        float v265 = mad(v261, v261, v262);
        float v266 = mad(v264, v264, v265);
        v267 = rsqrt(v210);
        float v268 = rsqrt(v266);
        float v269 = (v16 * v267);
        bool v270 = (v267 == 0.0f);
        bool v271 = (v202 || v270);
        float v272 = (v271 ? 0.0f : v269);
        float v273 = (v14 * v267);
        bool v274 = (v203 || v270);
        float v275 = (v274 ? 0.0f : v273);
        float v276 = (v18 * v267);
        bool v277 = (v204 || v270);
        float v278 = (v277 ? 0.0f : v276);
        float v279 = (v254 * v268);
        bool v280 = (v254 == 0.0f);
        bool v281 = (v268 == 0.0f);
        bool v282 = (v280 || v281);
        float v283 = (v282 ? 0.0f : v279);
        float v284 = (v261 * v268);
        bool v285 = (v261 == 0.0f);
        bool v286 = (v285 || v281);
        float v287 = (v286 ? 0.0f : v284);
        float v288 = (v268 * v264);
        bool v289 = (v264 == 0.0f);
        bool v290 = (v281 || v289);
        float v291 = (v290 ? 0.0f : v288);
        float v292 = (v283 * v283);
        float v293 = mad(v287, v287, v292);
        float v294 = mad(v291, v291, v293);
        float v295 = rsqrt(v294);
        v296 = asuint(v295);
        float v297 = (v295 * v283);
        bool v298 = (v295 == 0.0f);
        bool v299 = (v283 == 0.0f);
        bool v300 = (v298 || v299);
        float v301 = (v300 ? 0.0f : v297);
        v302 = asuint(v301);
        float v303 = (v295 * v287);
        bool v304 = (v287 == 0.0f);
        bool v305 = (v298 || v304);
        float v306 = (v305 ? 0.0f : v303);
        v307 = asuint(v306);
        float v308 = (v295 * v291);
        bool v309 = (v291 == 0.0f);
        bool v310 = (v298 || v309);
        float v311 = (v310 ? 0.0f : v308);
        v312 = asuint(v311);
        float v313 = (v272 * v301);
        bool v314 = (v272 == 0.0f);
        bool v315 = (v301 == 0.0f);
        bool v316 = (v314 || v315);
        float v317 = (v316 ? 0.0f : v313);
        float v318 = (asfloat(0x80000000u) - v275);
        float v319 = (asfloat(0x80000000u) - v317);
        float v320 = mad(v318, v306, v319);
        float v321 = (asfloat(0x80000000u) - v278);
        float v322 = mad(v321, v311, v320);
        float v323 = abs(v322);
        float v324 = log2(v323);
        float v325 = (v137 * v324);
        bool v326 = (v324 == 0.0f);
        bool v327 = (v206 || v326);
        float v328 = (v327 ? 0.0f : v325);
        float v329 = exp2(v328);
        float v330 = (1.0f - v329);
        float v331 = (v212 + v330);
        float v338 = min(v139, v331);
        bool v339 = (v338 > v205);
        if (v339) {
            _t1 = 341u;
        } else {
            _t1 = 340u;
        }
    }
    if (_t1 == 340u)
    {
        uint _t9 = v312;
        uint _t10 = v302;
        uint _t11 = v307;
        uint _t12 = v296;
        float _t13 = v245;
        float _t14 = v267;
        bool _t15 = true;
        v476 = _t9;
        v477 = _t10;
        v478 = _t11;
        v479 = _t12;
        v480 = _t13;
        v481 = _t14;
        v482 = _t15;
        _t1 = 475u;
    }
    if (_t1 == 341u)
    {
        uint _t16 = v312;
        uint _t17 = v302;
        uint _t18 = v307;
        uint _t19 = v296;
        float _t20 = v245;
        float _t21 = v267;
        v469 = _t16;
        v470 = _t17;
        v471 = _t18;
        v472 = _t19;
        v473 = _t20;
        v474 = _t21;
        _t1 = 468u;
    }
    if (_t1 == 342u)
    {
        uint v343 = QuadReadLaneAt(v15, 0u);
        uint v344 = QuadReadLaneAt(v15, 1u);
        uint v345 = QuadReadLaneAt(v19, 0u);
        uint v346 = QuadReadLaneAt(v19, 2u);
        uint v347 = QuadReadLaneAt(v15, 2u);
        uint v348 = QuadReadLaneAt(v17, 0u);
        uint v349 = QuadReadLaneAt(v17, 2u);
        uint v350 = QuadReadLaneAt(v19, 1u);
        uint v351 = QuadReadLaneAt(v17, 1u);
        float v352 = v209.w;
        float v354 = asfloat(v344);
        float v355 = asfloat(v343);
        float v356 = (v354 - v355);
        float v357 = asfloat(v346);
        float v358 = asfloat(v345);
        float v359 = (v357 - v358);
        float v360 = asfloat(v347);
        float v361 = (v360 - v355);
        float v362 = asfloat(v349);
        float v363 = asfloat(v348);
        float v364 = (v362 - v363);
        float v365 = asfloat(v350);
        float v366 = (v365 - v358);
        float v371 = (v356 * v359);
        float v372 = asfloat(v351);
        float v373 = (v372 - v363);
        float v378 = (v366 * v364);
        float v379 = (asfloat(0x80000000u) - v371);
        float v380 = mad(v366, v361, v379);
        v385 = (v373 * v361);
        float v386 = (asfloat(0x80000000u) - v378);
        float v387 = mad(v373, v359, v386);
        float v388 = (v380 * v380);
        float v389 = (asfloat(0x80000000u) - v385);
        float v390 = mad(v356, v364, v389);
        float v391 = mad(v387, v387, v388);
        float v392 = mad(v390, v390, v391);
        float v393 = rsqrt(v392);
        v394 = rsqrt(v210);
        float v395 = (v380 * v393);
        bool v396 = (v380 == 0.0f);
        bool v397 = (v393 == 0.0f);
        bool v398 = (v396 || v397);
        float v399 = (v398 ? 0.0f : v395);
        float v400 = (v387 * v393);
        bool v401 = (v387 == 0.0f);
        bool v402 = (v401 || v397);
        float v403 = (v402 ? 0.0f : v400);
        float v404 = (v393 * v390);
        bool v405 = (v390 == 0.0f);
        bool v406 = (v397 || v405);
        float v407 = (v406 ? 0.0f : v404);
        float v408 = (v399 * v399);
        float v409 = (v16 * v394);
        bool v410 = (v394 == 0.0f);
        bool v411 = (v202 || v410);
        float v412 = (v411 ? 0.0f : v409);
        float v413 = (v14 * v394);
        bool v414 = (v203 || v410);
        float v415 = (v414 ? 0.0f : v413);
        float v416 = (v18 * v394);
        bool v417 = (v204 || v410);
        float v418 = (v417 ? 0.0f : v416);
        float v419 = mad(v403, v403, v408);
        float v420 = mad(v407, v407, v419);
        float v421 = rsqrt(v420);
        v422 = asuint(v421);
        float v423 = (v421 * v399);
        bool v424 = (v421 == 0.0f);
        bool v425 = (v399 == 0.0f);
        bool v426 = (v424 || v425);
        float v427 = (v426 ? 0.0f : v423);
        v428 = asuint(v427);
        float v429 = (v421 * v403);
        bool v430 = (v403 == 0.0f);
        bool v431 = (v424 || v430);
        float v432 = (v431 ? 0.0f : v429);
        v433 = asuint(v432);
        float v434 = (v421 * v407);
        bool v435 = (v407 == 0.0f);
        bool v436 = (v424 || v435);
        float v437 = (v436 ? 0.0f : v434);
        v438 = asuint(v437);
        float v439 = (v412 * v427);
        bool v440 = (v412 == 0.0f);
        bool v441 = (v427 == 0.0f);
        bool v442 = (v440 || v441);
        float v443 = (v442 ? 0.0f : v439);
        float v444 = (asfloat(0x80000000u) - v415);
        float v445 = (asfloat(0x80000000u) - v443);
        float v446 = mad(v444, v432, v445);
        float v447 = (asfloat(0x80000000u) - v418);
        float v448 = mad(v447, v437, v446);
        float v449 = abs(v448);
        float v450 = log2(v449);
        float v451 = (v137 * v450);
        bool v452 = (v450 == 0.0f);
        bool v453 = (v206 || v452);
        float v454 = (v453 ? 0.0f : v451);
        float v455 = exp2(v454);
        float v456 = (1.0f - v455);
        float v457 = (v352 + v456);
        float v464 = min(v139, v457);
        bool v465 = (v464 > v205);
        if (v465) {
            _t1 = 467u;
        } else {
            _t1 = 466u;
        }
    }
    if (_t1 == 466u)
    {
        uint _t22 = v438;
        uint _t23 = v428;
        uint _t24 = v433;
        uint _t25 = v422;
        float _t26 = v385;
        float _t27 = v394;
        bool _t28 = true;
        v476 = _t22;
        v477 = _t23;
        v478 = _t24;
        v479 = _t25;
        v480 = _t26;
        v481 = _t27;
        v482 = _t28;
        _t1 = 475u;
    }
    if (_t1 == 467u)
    {
        uint _t29 = v438;
        uint _t30 = v428;
        uint _t31 = v433;
        uint _t32 = v422;
        float _t33 = v385;
        float _t34 = v394;
        v469 = _t29;
        v470 = _t30;
        v471 = _t31;
        v472 = _t32;
        v473 = _t33;
        v474 = _t34;
        _t1 = 468u;
    }
    if (_t1 == 468u)
    {
        uint _t35 = v469;
        uint _t36 = v470;
        uint _t37 = v471;
        uint _t38 = v472;
        float _t39 = v473;
        float _t40 = v474;
        bool _t41 = false;
        v476 = _t35;
        v477 = _t36;
        v478 = _t37;
        v479 = _t38;
        v480 = _t39;
        v481 = _t40;
        v482 = _t41;
        _t1 = 475u;
    }
    if (_t1 == 475u)
    {
        uint _t42 = v476;
        uint _t43 = v477;
        uint _t44 = v478;
        uint _t45 = v479;
        float _t46 = v480;
        float _t47 = v481;
        bool _t48 = v482;
        v484 = _t42;
        v485 = _t43;
        v486 = _t44;
        v487 = _t45;
        v488 = _t46;
        v489 = _t47;
        v490 = _t48;
        _t1 = 4294967295u;
    }
    uint v491 = (v176 & 65535u);
    v492 = (v491 * 76u);
    uint v493 = (v21 + 288u);
    uint v494 = (v493 >> 5u);
    uint v495 = (v494 << 2u);
    uint v496 = v495;
    float4 v497 = float4(asfloat(sr252.Load(v496)), 0.0f, 0.0f, 0.0f);
    float v498 = v497.x;
    uint v500 = asuint(v498);
    uint v501 = (v500 >> 31u);
    bool v502 = (v501 != 0u);
    uint v503 = (v502 ? HEAP_VIEW_SLOT : v500);
    uint v504 = (v500 << 4u);
    v505 = min(v503, NULL_SLOT);
    uint v508 = min(v500, 2097151u);
    uint v509 = (v508 << 2u);
    uint v510 = v509;
    float4 v511 = float4(asfloat(sr253.Load(v510)), 0.0f, 0.0f, 0.0f);
    float v512 = v511.x;
    uint v514 = asuint(v512);
    v515 = (v502 ? v504 : v514);
    uint v519 = (v515 + 40u);
    float4 v520 = float4(asfloat(h_ByteAddressBuffer(v505).Load(v519)), 0.0f, 0.0f, 0.0f);
    float v521 = v520.x;
    uint v523 = asuint(v521);
    uint v524 = (1u & v523);
    bool v525 = (v524 == 1u);
    v526 = (v492 + 72u);
    if (v525)
    {
        uint v536 = asuint(asfloat(h_t252_0));
        uint v537 = (v536 >> 31u);
        bool v538 = (v537 != 0u);
        uint v539 = (v538 ? HEAP_VIEW_SLOT : v536);
        uint v540 = (v536 << 4u);
        v541 = min(v539, NULL_SLOT);
        uint v550 = asuint(asfloat(h_t253_1));
        v551 = (v538 ? v540 : v550);
        uint v552 = (v526 + v551);
        bool v553 = (v552 < v551);
        uint v554 = (v553 ? v526 : v552);
        uint v555 = min(v554, 2147483584u);
        float4 v556 = float4(asfloat(h_ByteAddressBuffer(v541).Load(v555)), 0.0f, 0.0f, 0.0f);
        float v557 = v556.x;
        uint v559 = asuint(v557);
        uint v560 = (v559 & 16u);
        bool v561 = (v560 != 0u);
        if (v561)
        {
            v1173 = 1.0f;
        }
        else
        {
            uint v563 = (v8 + 384u);
            uint v564 = (v563 >> 5u);
            uint v565 = (v564 << 2u);
            uint v566 = v565;
            float4 v567 = float4(asfloat(sr252.Load(v566)), 0.0f, 0.0f, 0.0f);
            float v568 = v567.x;
            uint v570 = asuint(v568);
            uint v571 = (v570 >> 31u);
            bool v572 = (v571 != 0u);
            uint v573 = (v572 ? HEAP_VIEW_SLOT : v570);
            uint v574 = (v570 << 4u);
            uint v575 = (v572 ? v574 : 0u);
            uint v576 = min(v573, NULL_SLOT);
            uint v579 = (v575 + 192u);
            uint v580 = min(v579, 2147483584u);
            float4 v581 = asfloat(h_ByteAddressBuffer(v576).Load4(v580));
            float v582 = v581.x;
            float v584 = v581.y;
            float v586 = v581.z;
            uint v588 = (v492 + v551);
            bool v589 = (v588 < v551);
            uint v590 = (v589 ? v492 : v588);
            uint v591 = min(v590, 2147483584u);
            float4 v592 = float4(asfloat(h_ByteAddressBuffer(v541).Load(v591)), 0.0f, 0.0f, 0.0f);
            float v593 = v592.x;
            v595 = asuint(v593);
            v596 = (v182 - v582);
            v597 = (v181 - v584);
            v598 = (v180 - v586);
            bool v599 = (0u >= v595);
            uint _t49;
            if (v599) {
                _t49 = 1038u;
            } else {
                _t49 = 600u;
            }
            if (_t49 == 600u)
            {
                uint v601 = (v21 + 2272u);
                uint v602 = (v601 >> 5u);
                uint v603 = (v602 << 2u);
                v604 = v603;
                v608 = (v515 + 32u);
                uint _t50 = 0u;
                uint _t51 = 0u;
                float _t52 = v488;
                float _t53 = 0.0f;
                v610 = _t50;
                v611 = _t51;
                v612 = _t52;
                v613 = _t53;
                _t49 = 609u;
            }
            if (_t49 == 609u)
            {
                uint _t54 = 0u;
                for (;;)
                {
                    uint _t55 = 609u;
                    uint v614 = (v611 << 2u);
                    uint v615 = (v614 + 4u);
                    uint v616 = (v492 + v615);
                    uint v617 = (v616 + v551);
                    bool v618 = (v617 < v551);
                    uint v619 = (v618 ? v616 : v617);
                    uint v620 = min(v619, 2147483584u);
                    float4 v621 = float4(asfloat(h_ByteAddressBuffer(v541).Load(v620)), 0.0f, 0.0f, 0.0f);
                    float v622 = v621.x;
                    uint v623 = asuint(v622);
                    uint v624 = (v623 * 84u);
                    float4 v626 = float4(asfloat(sr252.Load(v604)), 0.0f, 0.0f, 0.0f);
                    float v627 = v626.x;
                    uint v629 = asuint(v627);
                    uint v630 = (v629 >> 31u);
                    bool v631 = (v630 != 0u);
                    uint v632 = (v631 ? HEAP_VIEW_SLOT : v629);
                    uint v633 = (v629 << 4u);
                    uint v634 = min(v632, NULL_SLOT);
                    uint v637 = min(v629, 2097151u);
                    uint v638 = (v637 << 2u);
                    uint v639 = v638;
                    float4 v640 = float4(asfloat(sr253.Load(v639)), 0.0f, 0.0f, 0.0f);
                    float v641 = v640.x;
                    uint v643 = asuint(v641);
                    uint v644 = (v631 ? v633 : v643);
                    uint _t57 = v624;
                    uint _t56 = _t57 + v644;
                    float4 _cl1 = asfloat(h_ByteAddressBuffer(v634).Load4(min((_t56 < v644) ? _t57 : _t56, 2147483584u)));
                    float v650 = _cl1.y;
                    float v657 = _cl1.z;
                    float v664 = _cl1.w;
                    uint v665 = (v624 + 16u);
                    uint v666 = (v665 + v644);
                    bool v667 = (v666 < v644);
                    uint v668 = (v667 ? v665 : v666);
                    uint v669 = min(v668, 2147483584u);
                    float4 _cl2 = asfloat(h_ByteAddressBuffer(v634).Load4(v669));
                    float v671 = _cl2.x;
                    float v678 = _cl2.y;
                    float v685 = _cl2.z;
                    float v692 = _cl2.w;
                    uint v693 = (v624 + 32u);
                    uint v694 = (v693 + v644);
                    bool v695 = (v694 < v644);
                    uint v696 = (v695 ? v693 : v694);
                    uint v697 = min(v696, 2147483584u);
                    float4 _cl3 = asfloat(h_ByteAddressBuffer(v634).Load4(v697));
                    float v699 = _cl3.x;
                    float v706 = _cl3.y;
                    float v713 = _cl3.z;
                    float v720 = _cl3.w;
                    uint v721 = (v624 + 48u);
                    uint v722 = (v721 + v644);
                    bool v723 = (v722 < v644);
                    uint v724 = (v723 ? v721 : v722);
                    uint v725 = min(v724, 2147483584u);
                    float4 _cl4 = asfloat(h_ByteAddressBuffer(v634).Load4(v725));
                    float v727 = _cl4.x;
                    float v734 = _cl4.y;
                    uint v735 = asuint(v734);
                    float v742 = _cl4.z;
                    float v749 = _cl4.w;
                    uint v750 = (v624 + 64u);
                    uint v751 = (v750 + v644);
                    bool v752 = (v751 < v644);
                    uint v753 = (v752 ? v750 : v751);
                    uint v754 = min(v753, 2147483584u);
                    float4 _cl5 = asfloat(h_ByteAddressBuffer(v634).Load4(v754));
                    float v756 = _cl5.x;
                    float v763 = _cl5.y;
                    float v770 = _cl5.z;
                    float v777 = _cl5.w;
                    uint v778 = (v735 >> 10u);
                    v779 = (v778 & 1023u);
                    uint v780 = (v735 >> 20u);
                    v781 = (v780 & 1023u);
                    v782 = float(v779);
                    v783 = asuint(v782);
                    v784 = (v735 & 1023u);
                    float v785 = (1.0f / v782);
                    v786 = float(v781);
                    v787 = asuint(v786);
                    v788 = float(v784);
                    v789 = asuint(v788);
                    float v790 = (1.0f / v786);
                    float v791 = (1.0f / v788);
                    float v792 = (v770 - v749);
                    float v793 = (v777 - v756);
                    float v794 = (v763 - v742);
                    float v795 = (v596 - v671);
                    float v796 = (v597 - v699);
                    float v797 = (v792 * v785);
                    bool v798 = (v792 == 0.0f);
                    bool v799 = (v785 == 0.0f);
                    bool v800 = (v798 || v799);
                    float v801 = (v800 ? 0.0f : v797);
                    uint v802 = asuint(v801);
                    float v803 = (v793 * v790);
                    bool v804 = (v793 == 0.0f);
                    bool v805 = (v790 == 0.0f);
                    bool v806 = (v804 || v805);
                    float v807 = (v806 ? 0.0f : v803);
                    uint v808 = asuint(v807);
                    float v813 = (v650 * v795);
                    float v817 = (v657 * v795);
                    float v818 = (v794 * v791);
                    bool v819 = (v794 == 0.0f);
                    bool v820 = (v791 == 0.0f);
                    bool v821 = (v819 || v820);
                    float v822 = (v821 ? 0.0f : v818);
                    uint v823 = asuint(v822);
                    uint v824 = WaveReadLaneFirst(v802);
                    bool v825 = IsHelperLane();
                    uint v826 = (v825 ? v802 : v824);
                    float v830 = (v664 * v795);
                    uint v831 = WaveReadLaneFirst(v808);
                    uint v832 = (v825 ? v808 : v831);
                    float v833 = mad(v678, v796, v813);
                    uint v834 = WaveReadLaneFirst(v823);
                    uint v835 = (v825 ? v823 : v834);
                    float v836 = (v598 - v727);
                    float v837 = mad(v685, v796, v817);
                    float v838 = mad(v692, v796, v830);
                    float v844 = _cl1.x;
                    v845 = asuint(v844);
                    v846 = asfloat(v826);
                    float v847 = (1.0f / v846);
                    float v848 = mad(v706, v836, v833);
                    float v849 = mad(v713, v836, v837);
                    float v850 = mad(v720, v836, v838);
                    v851 = asfloat(v835);
                    float v852 = (1.0f / v851);
                    float v853 = (v848 - v742);
                    float v854 = (v849 - v749);
                    float v855 = (v850 - v756);
                    v856 = asfloat(v832);
                    float v857 = (1.0f / v856);
                    v858 = asuint(v857);
                    float v859 = (v853 * v852);
                    bool v860 = (v853 == 0.0f);
                    bool v861 = (v852 == 0.0f);
                    bool v862 = (v860 || v861);
                    v863 = (v862 ? 0.0f : v859);
                    v864 = asuint(v863);
                    float v865 = (v854 * v847);
                    bool v866 = (v854 == 0.0f);
                    bool v867 = (v847 == 0.0f);
                    bool v868 = (v866 || v867);
                    v869 = (v868 ? 0.0f : v865);
                    v870 = asuint(v869);
                    float v871 = (v855 * v857);
                    bool v872 = (v855 == 0.0f);
                    bool v873 = (v857 == 0.0f);
                    bool v874 = (v872 || v873);
                    v875 = (v874 ? 0.0f : v871);
                    v876 = asuint(v875);
                    bool v877 = (0.0f <= v869);
                    bool v878 = (0.0f <= v875);
                    bool v879 = (!(0.0f <= v863));
                    bool v880 = (v877 ? v879 : true);
                    v881 = (v878 ? v880 : true);
                    v882 = (v851 == 0.0f);
                    v883 = (v846 == 0.0f);
                    v884 = (v856 == 0.0f);
                    if (v881) {
                        _t55 = 951u;
                    } else {
                        _t55 = 885u;
                    }
                    if (_t55 == 885u)
                    {
                        bool v886 = (v869 < v782);
                        bool v887 = (v875 < v786);
                        bool v888 = (!(v863 < v788));
                        bool v889 = (v886 ? v888 : true);
                        v890 = (v887 ? v889 : true);
                        if (v890) {
                            _t55 = 945u;
                        } else {
                            _t55 = 891u;
                        }
                    }
                    if (_t55 == 891u)
                    {
                        float v892 = (v788 - v863);
                        float v894 = (v782 - v869);
                        float v896 = (v786 - v875);
                        float v903 = min(v892, v863);
                        float v909 = min(v894, v869);
                        float v915 = min(v896, v875);
                        float v916 = (v851 * v903);
                        bool v917 = (v903 == 0.0f);
                        bool v918 = (v882 || v917);
                        float v919 = (v918 ? 0.0f : v916);
                        float v921 = (v846 * v909);
                        bool v922 = (v909 == 0.0f);
                        bool v923 = (v883 || v922);
                        float v924 = (v923 ? 0.0f : v921);
                        float v926 = (v856 * v915);
                        bool v927 = (v915 == 0.0f);
                        bool v928 = (v884 || v927);
                        float v929 = (v928 ? 0.0f : v926);
                        float v936 = min(v919, v924);
                        float v943 = min(v936, v929);
                        float v944 = (0.0f - v943);
                        uint _t58 = 0u;
                        float _t59 = v944;
                        v947 = _t58;
                        v948 = _t59;
                        _t55 = 946u;
                    }
                    if (_t55 == 945u)
                    {
                        uint _t60 = v858;
                        float _t61 = v613;
                        v947 = _t60;
                        v948 = _t61;
                        _t55 = 946u;
                    }
                    if (_t55 == 946u)
                    {
                        uint v949 = (v890 ? 1u : v947);
                        float v950 = (v890 ? v612 : v948);
                        float _t62 = v950;
                        uint _t63 = v949;
                        float _t64 = v950;
                        v953 = _t62;
                        v954 = _t63;
                        v955 = _t64;
                        _t55 = 952u;
                    }
                    if (_t55 == 951u)
                    {
                        float _t65 = v612;
                        uint _t66 = v858;
                        float _t67 = v613;
                        v953 = _t65;
                        v954 = _t66;
                        v955 = _t67;
                        _t55 = 952u;
                    }
                    if (_t55 == 952u)
                    {
                        uint v956 = (v881 ? 1u : v954);
                        bool v957 = (0u != v956);
                        if (v957) {
                            _t55 = 959u;
                        } else {
                            _t55 = 958u;
                        }
                    }
                    if (_t55 == 958u)
                    {
                        float _t68 = v953;
                        float _t69 = v955;
                        v1013 = _t68;
                        v1014 = _t69;
                        _t55 = 1012u;
                    }
                    if (_t55 == 959u)
                    {
                        float v960 = min(v863, 0.0f);
                        float v961 = max(v863, 0.0f);
                        float v962 = min(v961, v788);
                        float v963 = max(v960, v962);
                        float v964 = min(v960, v788);
                        uint v965 = (v864 & 2147483647u);
                        bool v966 = (v965 > 2139095040u);
                        uint v967 = (v789 & 2147483647u);
                        bool v968 = (v967 > 2139095040u);
                        bool v969 = (v966 || v968);
                        float v970 = (v969 ? v964 : v963);
                        float v971 = min(v869, 0.0f);
                        float v972 = max(v869, 0.0f);
                        float v973 = min(v972, v782);
                        float v974 = max(v971, v973);
                        float v975 = min(v971, v782);
                        uint v976 = (v870 & 2147483647u);
                        bool v977 = (v976 > 2139095040u);
                        uint v978 = (v783 & 2147483647u);
                        bool v979 = (v978 > 2139095040u);
                        bool v980 = (v977 || v979);
                        float v981 = (v980 ? v975 : v974);
                        float v982 = min(v875, 0.0f);
                        float v983 = max(v875, 0.0f);
                        float v984 = min(v983, v786);
                        float v985 = max(v982, v984);
                        float v986 = min(v982, v786);
                        uint v987 = (v876 & 2147483647u);
                        bool v988 = (v987 > 2139095040u);
                        uint v989 = (v787 & 2147483647u);
                        bool v990 = (v989 > 2139095040u);
                        bool v991 = (v988 || v990);
                        float v992 = (v991 ? v986 : v985);
                        float v993 = (v863 - v970);
                        float v994 = (v869 - v981);
                        float v995 = (v875 - v992);
                        float v996 = (v851 * v993);
                        bool v997 = (v993 == 0.0f);
                        bool v998 = (v882 || v997);
                        float v999 = (v998 ? 0.0f : v996);
                        float v1000 = (v846 * v994);
                        bool v1001 = (v994 == 0.0f);
                        bool v1002 = (v883 || v1001);
                        float v1003 = (v1002 ? 0.0f : v1000);
                        float v1004 = (v856 * v995);
                        bool v1005 = (v995 == 0.0f);
                        bool v1006 = (v884 || v1005);
                        float v1007 = (v1006 ? 0.0f : v1004);
                        float v1008 = (v999 * v999);
                        float v1009 = mad(v1003, v1003, v1008);
                        float v1010 = mad(v1007, v1007, v1009);
                        float v1011 = sqrt(v1010);
                        float _t70 = v1011;
                        float _t71 = v1007;
                        v1013 = _t70;
                        v1014 = _t71;
                        _t55 = 1012u;
                    }
                    if (_t55 == 1012u)
                    {
                        float4 v1015 = float4(asfloat(h_ByteAddressBuffer(v505).Load(v608)), 0.0f, 0.0f, 0.0f);
                        float v1016 = v1015.x;
                        bool v1019 = (v845 != 4294967295u);
                        float v1023 = max(v1016, 0.0f);
                        uint v1024 = asuint(v1023);
                        bool v1025 = (v1013 <= v1023);
                        bool v1026 = (v1025 && v1019);
                        v1027 = (v1026 ? 0u : v1024);
                        bool v1028 = (v845 == 4294967295u);
                        bool v1029 = (v1025 ? v1028 : true);
                        if (v1029) {
                            _t55 = 1031u;
                        } else {
                            _t54 = 1030u; break;
                        }
                    }
                    if (_t55 == 1031u)
                    {
                        uint v1032 = (v611 + 1u);
                        bool v1033 = (v1032 >= v595);
                        uint v1034 = (v610 + 1u);
                        bool v1035 = (v1034 >= 128u);
                        bool v1036 = (v1033 || v1035);
                        if (v1036) {
                            _t54 = 1037u; break;
                        } else {
                            uint _t72 = v1034;
                            uint _t73 = v1032;
                            float _t74 = v1013;
                            float _t75 = v1014;
                            v610 = _t72;
                            v611 = _t73;
                            v612 = _t74;
                            v613 = _t75;
                            continue;
                        }
                    }
                }
                _t49 = _t54;
            }
            if (_t49 == 1030u)
            {
                uint _t76 = v779;
                uint _t77 = v845;
                uint _t78 = v781;
                uint _t79 = v784;
                float _t80 = v1013;
                float _t81 = v875;
                float _t82 = v869;
                float _t83 = v863;
                uint _t84 = v1027;
                v1049 = _t76;
                v1050 = _t77;
                v1051 = _t78;
                v1052 = _t79;
                v1053 = _t80;
                v1054 = _t81;
                v1055 = _t82;
                v1056 = _t83;
                v1057 = _t84;
                _t49 = 4294967295u;
            }
            if (_t49 == 1037u)
            {
                uint _t85 = v779;
                uint _t86 = v845;
                uint _t87 = v781;
                uint _t88 = v784;
                float _t89 = v1013;
                float _t90 = v875;
                float _t91 = v869;
                float _t92 = v863;
                v1040 = _t85;
                v1041 = _t86;
                v1042 = _t87;
                v1043 = _t88;
                v1044 = _t89;
                v1045 = _t90;
                v1046 = _t91;
                v1047 = _t92;
                _t49 = 1039u;
            }
            if (_t49 == 1038u)
            {
                uint _t93 = v484;
                uint _t94 = v485;
                uint _t95 = v486;
                uint _t96 = v487;
                float _t97 = v488;
                float _t98 = v489;
                float _t99 = 0.0f;
                float _t100 = 0.0f;
                v1040 = _t93;
                v1041 = _t94;
                v1042 = _t95;
                v1043 = _t96;
                v1044 = _t97;
                v1045 = _t98;
                v1046 = _t99;
                v1047 = _t100;
                _t49 = 1039u;
            }
            if (_t49 == 1039u)
            {
                uint _t101 = v1040;
                uint _t102 = v1041;
                uint _t103 = v1042;
                uint _t104 = v1043;
                float _t105 = v1044;
                float _t106 = v1045;
                float _t107 = v1046;
                float _t108 = v1047;
                uint _t109 = 4294967295u;
                v1049 = _t101;
                v1050 = _t102;
                v1051 = _t103;
                v1052 = _t104;
                v1053 = _t105;
                v1054 = _t106;
                v1055 = _t107;
                v1056 = _t108;
                v1057 = _t109;
                _t49 = 4294967295u;
            }
            bool v1058 = (4294967295u == v1057);
            v1059 = (v1058 ? 1.0f : v596);
            if (v1058)
            {
                v1170 = v1059;
            }
            else
            {
                float v1061 = floor(v1055);
                float v1062 = floor(v1054);
                float v1063 = floor(v1056);
                v1064 = uint(int(v1061));
                v1065 = uint(int(v1062));
                v1066 = uint(int(v1063));
                bool v1067 = (0.0f >= v1053);
                if (v1067)
                {
                    uint v1073 = (v515 + 12u);
                    float4 v1074 = float4(asfloat(h_ByteAddressBuffer(v505).Load(v1073)), 0.0f, 0.0f, 0.0f);
                    v1075 = v1074.x;
                    v1077 = (0.5f - v1056);
                    v1078 = (0.5f - v1054);
                    v1079 = (0.5f - v1055);
                    v1080 = (v1075 == 0.0f);
                    uint _t110 = 4294967295u;
                    float _t111 = 0.0f;
                    float _t112 = 0.0f;
                    v1082 = _t110;
                    v1083 = _t111;
                    v1084 = _t112;
                    for (;;)
                    {
                        uint _t113 = 1081u;
                        v1085 = (v1082 + v1066);
                        float v1086 = float(int(v1085));
                        v1087 = (v1085 < v1052);
                        float v1088 = (v1077 + v1086);
                        v1089 = (v1088 * v1088);
                        v1090 = (v1085 >= v1052);
                        uint _t114 = 4294967295u;
                        float _t115 = v1083;
                        float _t116 = v1084;
                        v1092 = _t114;
                        v1093 = _t115;
                        v1094 = _t116;
                        _t113 = 1091u;
                        if (_t113 == 1091u)
                        {
                            for (;;)
                            {
                                uint _t117 = 1091u;
                                v1095 = (v1092 + v1064);
                                float v1096 = float(int(v1095));
                                bool v1097 = (v1095 < v1049);
                                v1098 = (v1095 | v1085);
                                float v1099 = (v1079 + v1096);
                                v1100 = mad(v1099, v1099, v1089);
                                v1101 = (v1097 ? v1090 : true);
                                v1102 = (v1097 && v1087);
                                uint _t118 = 4294967295u;
                                float _t119 = v1093;
                                float _t120 = v1094;
                                v1104 = _t118;
                                v1105 = _t119;
                                v1106 = _t120;
                                _t117 = 1103u;
                                if (_t117 == 1103u)
                                {
                                    for (;;)
                                    {
                                        uint _t121 = 1103u;
                                        v1107 = (v1104 + v1065);
                                        float v1108 = float(int(v1107));
                                        uint v1109 = (v1098 | v1107);
                                        v1110 = (v1107 < v1051);
                                        float v1111 = (v1078 + v1108);
                                        v1112 = (int(4294967295u) < int(v1109));
                                        float v1113 = mad(v1111, v1111, v1100);
                                        float v1114 = sqrt(v1113);
                                        float v1115 = (-1.5f + v1114);
                                        float v1116 = (-0.666666687f * v1115);
                                        bool v1117 = (v1115 == 0.0f);
                                        float v1118 = (v1117 ? 0.0f : v1116);
                                        float v1119 = saturate(v1118);
                                        float v1120 = log2(v1119);
                                        float v1121 = (v1075 * v1120);
                                        bool v1122 = (v1120 == 0.0f);
                                        bool v1123 = (v1080 || v1122);
                                        float v1124 = (v1123 ? 0.0f : v1121);
                                        v1125 = exp2(v1124);
                                        bool v1126 = (v1110 ? v1101 : true);
                                        bool v1127 = (v1112 ? v1126 : true);
                                        if (v1127) {
                                            _t121 = 1152u;
                                        } else {
                                            _t121 = 1128u;
                                        }
                                        if (_t121 == 1128u)
                                        {
                                            uint v1129 = (v1107 * v1049);
                                            uint v1130 = (v1129 + v1095);
                                            uint v1131 = (v1130 * v1052);
                                            uint v1132 = (v1131 + v1085);
                                            uint v1133 = (v1132 >> 3u);
                                            uint v1134 = (v1132 & 31u);
                                            uint v1135 = (1u << v1134);
                                            uint v1136 = (536870908u & v1133);
                                            uint v1137 = (v1136 + v1050);
                                            uint v1138 = (v1137 + v48);
                                            bool v1139 = (v1138 < v48);
                                            uint v1140 = (v1139 ? v1137 : v1138);
                                            uint v1141 = min(v1140, 2147483584u);
                                            float4 v1142 = float4(asfloat(h_ByteAddressBuffer(v36).Load(v1141)), 0.0f, 0.0f, 0.0f);
                                            float v1143 = v1142.x;
                                            uint v1144 = asuint(v1143);
                                            uint v1145 = (v1144 & v1135);
                                            float v1146 = (v1125 + v1106);
                                            bool v1147 = (0u != v1145);
                                            bool v1148 = (v1110 && v1102);
                                            bool v1149 = (v1112 && v1148);
                                            bool v1150 = (v1147 && v1149);
                                            float v1151 = (v1150 ? v1146 : v1106);
                                            v1154 = v1151;
                                            _t121 = 1153u;
                                        }
                                        if (_t121 == 1152u)
                                        {
                                            v1154 = v1106;
                                            _t121 = 1153u;
                                        }
                                        if (_t121 == 1153u)
                                        {
                                            v1155 = (v1125 + v1105);
                                            uint v1156 = (v1104 + 1u);
                                            bool v1157 = (v1104 == 1u);
                                            if (v1157) {
                                                break;
                                            } else {
                                                uint _t122 = v1156;
                                                float _t123 = v1155;
                                                float _t124 = v1154;
                                                v1104 = _t122;
                                                v1105 = _t123;
                                                v1106 = _t124;
                                                continue;
                                            }
                                        }
                                    }
                                    _t117 = 1158u;
                                }
                                if (_t117 == 1158u)
                                {
                                    uint v1159 = (v1092 + 1u);
                                    bool v1160 = (v1092 == 1u);
                                    if (v1160) {
                                        break;
                                    } else {
                                        uint _t125 = v1159;
                                        float _t126 = v1155;
                                        float _t127 = v1154;
                                        v1092 = _t125;
                                        v1093 = _t126;
                                        v1094 = _t127;
                                        continue;
                                    }
                                }
                            }
                            _t113 = 1161u;
                        }
                        if (_t113 == 1161u)
                        {
                            uint v1162 = (v1082 + 1u);
                            bool v1163 = (v1082 == 1u);
                            if (v1163) {
                                break;
                            } else {
                                uint _t128 = v1162;
                                float _t129 = v1155;
                                float _t130 = v1154;
                                v1082 = _t128;
                                v1083 = _t129;
                                v1084 = _t130;
                                continue;
                            }
                        }
                    }
                    float v1165 = (1.0f / v1155);
                    float v1166 = (asfloat(0x80000000u) - v1154);
                    float v1167 = mad(v1166, v1165, 1.0f);
                    v1170 = v1167;
                }
                else
                {
                    v1170 = 1.0f;
                }
            }
            v1173 = v1170;
        }
    }
    else
    {
        v1173 = 1.0f;
    }
    uint v1174 = (2147483648u & v57);
    uint v1175 = (1065353216u | v1174);
    float v1176 = asfloat(v1175);
    float v1181 = (v1176 * v183);
    uint v1182 = (v144 >> 5u);
    uint v1183 = min(v1182, TITLE_LIMIT);
    float4 v1188 = h_Texture2D_float4(v1183).Sample(heap_samp(75u), float2(v10, v9));
    float v1189 = v1188.x;
    float v1190 = v1188.y;
    uint v1191 = (v143 >> 5u);
    uint v1192 = min(v1191, TITLE_LIMIT);
    float4 v1197 = h_Texture2D_float4(v1192).Sample(heap_samp(67u), float2(v10, v9));
    float v1198 = v1197.x;
    float v1199 = v1197.y;
    float v1200 = v1197.w;
    uint v1201 = (v130 + 32u);
    uint v1202 = min(v1201, 2147483584u);
    float4 v1203 = asfloat(h_ByteAddressBuffer(v131).Load4(v1202));
    float v1204 = v1203.x;
    float v1206 = v1203.y;
    uint v1208 = (v130 + 128u);
    uint v1209 = min(v1208, 2147483584u);
    float4 v1210 = asfloat(h_ByteAddressBuffer(v131).Load4(v1209));
    float v1211 = v1210.y;
    float v1213 = v1210.z;
    float v1215 = v1210.w;
    float v1219 = (10.0f * v9);
    bool v1220 = (v1211 < 1.0f);
    bool v1221 = (v1211 > 1.0f);
    bool v1222 = (v1220 || v1221);
    float v1223 = mad(v1190, 2.0f, -1.0f);
    float v1224 = mad(v1189, 2.0f, -1.0f);
    float v1225 = (asfloat(0x80000000u) - v1223);
    float v1226 = mad(v1225, v1223, 1.0f);
    float v1231 = (v1211 * v1223);
    float v1232 = (asfloat(0x80000000u) - v1224);
    float v1233 = mad(v1232, v1224, v1226);
    float v1234 = (v1222 ? v1231 : v1223);
    float v1238 = (v1176 * v190);
    float v1242 = (v1211 * v1224);
    float v1246 = (v1176 * v184);
    float v1247 = max(9.99999975e-05f, v1233);
    uint v1248 = (v8 + 224u);
    uint v1249 = (v1248 >> 5u);
    uint v1250 = (v1249 << 2u);
    uint v1251 = v1250;
    float4 v1252 = float4(asfloat(sr252.Load(v1251)), 0.0f, 0.0f, 0.0f);
    float v1253 = v1252.x;
    uint v1255 = asuint(v1253);
    uint v1256 = (v1255 >> 31u);
    bool v1257 = (v1256 != 0u);
    uint v1258 = (v1257 ? HEAP_VIEW_SLOT : v1255);
    uint v1259 = (v1255 << 4u);
    uint v1260 = min(v1258, NULL_SLOT);
    uint v1263 = min(v1255, 2097151u);
    uint v1264 = (v1263 << 2u);
    uint v1265 = v1264;
    float4 v1266 = float4(asfloat(sr253.Load(v1265)), 0.0f, 0.0f, 0.0f);
    float v1267 = v1266.x;
    uint v1269 = asuint(v1267);
    uint v1270 = (v1257 ? v1259 : v1269);
    uint v1274 = (v1270 + 68u);
    float2 _cl6 = asfloat(h_ByteAddressBuffer(v1260).Load2(v1274));
    float v1276 = _cl6.x;
    float v1283 = _cl6.y;
    uint v1285 = (v21 + 1760u);
    uint v1286 = (v1285 >> 5u);
    uint v1287 = (v1286 << 2u);
    uint v1288 = v1287;
    float4 v1289 = float4(asfloat(sr252.Load(v1288)), 0.0f, 0.0f, 0.0f);
    float v1290 = v1289.x;
    uint v1292 = asuint(v1290);
    uint v1293 = (v1292 >> 31u);
    bool v1294 = (v1293 != 0u);
    uint v1295 = (v1294 ? HEAP_VIEW_SLOT : v1292);
    uint v1296 = (v1292 << 4u);
    v1297 = min(v1295, NULL_SLOT);
    uint v1300 = min(v1292, 2097151u);
    uint v1301 = (v1300 << 2u);
    uint v1302 = v1301;
    float4 v1303 = float4(asfloat(sr253.Load(v1302)), 0.0f, 0.0f, 0.0f);
    float v1304 = v1303.x;
    uint v1306 = asuint(v1304);
    v1307 = (v1294 ? v1296 : v1306);
    uint v1311 = (v1307 + 1568u);
    float4 v1312 = float4(asfloat(h_ByteAddressBuffer(v1297).Load(v1311)), 0.0f, 0.0f, 0.0f);
    float v1313 = v1312.x;
    float v1315 = sqrt(v1247);
    float v1320 = (v1238 * v1315);
    float v1324 = (v1181 * v1315);
    float v1328 = (v1246 * v1315);
    float v1329 = mad(v1234, v185, v1320);
    float v1330 = mad(v1234, v186, v1324);
    float v1331 = mad(v1234, v188, v1328);
    float v1332 = (v1222 ? v1242 : v1224);
    float v1333 = mad(v1332, v187, v1329);
    float v1334 = mad(v1332, v189, v1330);
    float v1335 = mad(v1332, v191, v1331);
    float v1336 = (v181 * v181);
    float v1337 = (v1333 * v1333);
    float v1338 = mad(v182, v182, v1336);
    float v1339 = mad(v1334, v1334, v1337);
    float v1340 = mad(v180, v180, v1338);
    float v1341 = mad(v1335, v1335, v1339);
    float v1342 = rsqrt(v1341);
    float v1343 = (v1333 * v1342);
    bool v1344 = (v1333 == 0.0f);
    bool v1345 = (v1342 == 0.0f);
    bool v1346 = (v1344 || v1345);
    v1347 = (v1346 ? 0.0f : v1343);
    uint v1348 = asuint(v1347);
    float v1349 = (v1334 * v1342);
    bool v1350 = (v1334 == 0.0f);
    bool v1351 = (v1350 || v1345);
    v1352 = (v1351 ? 0.0f : v1349);
    uint v1353 = asuint(v1352);
    float v1354 = (v1335 * v1342);
    bool v1355 = (v1335 == 0.0f);
    bool v1356 = (v1355 || v1345);
    v1357 = (v1356 ? 0.0f : v1354);
    uint v1358 = asuint(v1357);
    float v1359 = rsqrt(v1340);
    uint v1360 = QuadReadLaneAt(v1348, 2u);
    uint v1361 = QuadReadLaneAt(v1348, 0u);
    uint v1362 = QuadReadLaneAt(v1348, 1u);
    uint v1363 = QuadReadLaneAt(v1353, 1u);
    uint v1364 = QuadReadLaneAt(v1353, 0u);
    uint v1365 = QuadReadLaneAt(v1353, 2u);
    uint v1366 = QuadReadLaneAt(v1358, 2u);
    uint v1367 = QuadReadLaneAt(v1358, 1u);
    uint v1368 = QuadReadLaneAt(v1358, 0u);
    float v1369 = (v181 * v1359);
    bool v1370 = (v181 == 0.0f);
    bool v1371 = (v1359 == 0.0f);
    bool v1372 = (v1370 || v1371);
    float v1373 = (v1372 ? 0.0f : v1369);
    float v1374 = (v182 * v1359);
    bool v1375 = (v182 == 0.0f);
    bool v1376 = (v1375 || v1371);
    float v1377 = (v1376 ? 0.0f : v1374);
    float v1378 = (v180 * v1359);
    bool v1379 = (v180 == 0.0f);
    bool v1380 = (v1379 || v1371);
    float v1381 = (v1380 ? 0.0f : v1378);
    float v1382 = (v1347 * v1373);
    v1383 = (v1347 == 0.0f);
    bool v1384 = (v1373 == 0.0f);
    bool v1385 = (v1383 || v1384);
    float v1386 = (v1385 ? 0.0f : v1382);
    float v1387 = (asfloat(0x80000000u) - v1377);
    float v1388 = (asfloat(0x80000000u) - v1386);
    float v1389 = mad(v1352, v1387, v1388);
    float v1390 = asfloat(v1360);
    float v1391 = asfloat(v1361);
    float v1392 = (v1390 - v1391);
    float v1393 = asfloat(v1362);
    float v1394 = (v1393 - v1391);
    float v1395 = asfloat(v1363);
    float v1396 = asfloat(v1364);
    float v1397 = (v1395 - v1396);
    float v1398 = asfloat(v1365);
    float v1399 = (v1398 - v1396);
    float v1400 = (v1392 * v1392);
    float v1401 = (v1394 * v1394);
    float v1402 = asfloat(v1367);
    float v1403 = asfloat(v1368);
    float v1404 = (v1402 - v1403);
    float v1405 = asfloat(v1366);
    float v1406 = (v1405 - v1403);
    float v1407 = (asfloat(0x80000000u) - v1357);
    float v1408 = mad(v1407, v1381, v1389);
    float v1409 = mad(v1399, v1399, v1400);
    float v1410 = mad(v1397, v1397, v1401);
    float v1411 = (1.0f - v1408);
    float v1412 = saturate(v1411);
    float v1413 = mad(v1406, v1406, v1409);
    float v1414 = mad(v1404, v1404, v1410);
    float v1417 = (0.715399981f * v68);
    float v1418 = (v1412 * v1412);
    float v1419 = (v1413 + v1414);
    float v1420 = (v1313 + 1.0f);
    float v1421 = mad(0.212500006f, v67, v1417);
    float v1422 = (v1418 * v1418);
    float v1425 = (0.159154937f * v1419);
    uint v1430 = asuint(asfloat(h_t252_0));
    uint v1431 = (v1430 >> 31u);
    bool v1432 = (v1431 != 0u);
    uint v1433 = (v1432 ? HEAP_VIEW_SLOT : v1430);
    uint v1434 = (v1430 << 4u);
    uint v1435 = min(v1433, NULL_SLOT);
    uint v1444 = asuint(asfloat(h_t253_1));
    uint v1445 = (v1432 ? v1434 : v1444);
    uint v1446 = (v526 + v1445);
    bool v1447 = (v1446 < v1445);
    uint v1448 = (v1447 ? v526 : v1446);
    uint v1449 = min(v1448, 2147483584u);
    float4 v1450 = float4(asfloat(h_ByteAddressBuffer(v1435).Load(v1449)), 0.0f, 0.0f, 0.0f);
    float v1451 = v1450.x;
    uint v1453 = asuint(v1451);
    float v1454 = mad(0.0720999986f, v69, v1421);
    float v1459 = (v1425 * v1420);
    float v1460 = (v1213 + 1.0f);
    float v1461 = (v1422 * v1422);
    float v1462 = (1.0f / v194);
    float v1463 = min(0.180000007f, v1459);
    float v1468 = (v1200 * v192);
    float v1473 = (v1206 * v1454);
    float v1478 = (v1461 * v1418);
    float v1479 = (asfloat(0x80000000u) - v1199);
    float v1480 = mad(v1460, v1199, v1479);
    float v1481 = sqrt(v1463);
    float v1482 = (asfloat(0x80000000u) - v1);
    float v1483 = mad(v198, v1462, v1482);
    float v1484 = (asfloat(0x80000000u) - v2);
    float v1485 = mad(v196, v1462, v1484);
    v1486 = mad(v1478, v1480, v1199);
    float v1487 = (asfloat(0x80000000u) - v67);
    float v1488 = mad(v1473, v193, v1487);
    float v1489 = (asfloat(0x80000000u) - v68);
    float v1490 = mad(v1473, v195, v1489);
    float v1495 = (v1204 * v1468);
    float v1496 = (asfloat(0x80000000u) - v69);
    float v1497 = mad(v1473, v197, v1496);
    v1498 = uint(int(v1219));
    v1503 = (v1215 * v70);
    float v1504 = (v1173 * v199);
    bool v1505 = (v1173 == 0.0f);
    bool v1506 = (v199 == 0.0f);
    bool v1507 = (v1505 || v1506);
    v1508 = (v1507 ? 0.0f : v1504);
    v1509 = mad(v1283, 0.5f, v1485);
    v1510 = mad(v1276, 0.5f, v1483);
    v1511 = (1.0f - v1198);
    v1512 = mad(v1497, v1495, v69);
    v1513 = mad(v1490, v1495, v68);
    v1514 = mad(v1488, v1495, v67);
    float v1515 = (v1486 + v1481);
    v1516 = saturate(v1515);
    uint v1517 = (v1453 & 2u);
    bool v1518 = (v1517 != 0u);
    if (v1518)
    {
        float _t131 = v1510;
        float _t132 = v1509;
        float _t133 = v1508;
        uint _t134 = v1498;
        v1574 = _t131;
        v1575 = _t132;
        v1576 = _t133;
        v1577 = _t134;
    }
    else
    {
        float v1520 = v209.z;
        uint v1522 = asuint(v1520);
        bool v1523 = (v1522 == 0u);
        if (v1523)
        {
            float _t135 = v1510;
            float _t136 = v1509;
            float _t137 = v1508;
            uint _t138 = v1498;
            v1574 = _t135;
            v1575 = _t136;
            v1576 = _t137;
            v1577 = _t138;
        }
        else
        {
            uint v1528 = (v1307 + 1512u);
            float2 _cl7 = asfloat(h_ByteAddressBuffer(v1297).Load2(v1528));
            float v1530 = _cl7.x;
            float v1537 = _cl7.y;
            float v1539 = float(int(v1498));
            float v1540 = (v3 - v1530);
            float v1545 = (v1537 * v1540);
            float v1546 = saturate(v1545);
            float v1547 = (v1546 * v1546);
            float v1548 = (v1546 * v1508);
            bool v1549 = (v1546 == 0.0f);
            bool v1550 = (v1508 == 0.0f);
            bool v1551 = (v1549 || v1550);
            float v1552 = (v1551 ? 0.0f : v1548);
            float v1556 = (v1547 * v1546);
            bool v1558 = (v1556 == 0.0f);
            float v1561 = (v1556 * v1539);
            float v1562 = (v1556 * v1510);
            bool v1563 = (v1510 == 0.0f);
            bool v1564 = (v1558 || v1563);
            float v1565 = (v1564 ? 0.0f : v1562);
            float v1566 = (v1556 * v1509);
            bool v1567 = (v1509 == 0.0f);
            bool v1568 = (v1558 || v1567);
            float v1569 = (v1568 ? 0.0f : v1566);
            uint v1570 = uint(int(v1561));
            float _t139 = v1565;
            float _t140 = v1569;
            float _t141 = v1552;
            uint _t142 = v1570;
            v1574 = _t139;
            v1575 = _t140;
            v1576 = _t141;
            v1577 = _t142;
        }
    }
    uint v1581 = (v1307 + 1520u);
    float4 v1582 = float4(asfloat(h_ByteAddressBuffer(v1297).Load(v1581)), 0.0f, 0.0f, 0.0f);
    float v1583 = v1582.x;
    uint v1585 = asuint(v1583);
    uint v1586 = (v1577 << 4u);
    uint v1587 = (v1586 | 9u);
    uint v1588 = (v21 + 1600u);
    uint v1589 = (v1588 >> 5u);
    uint v1590 = (v1589 << 2u);
    uint v1591 = v1590;
    float4 v1592 = float4(asfloat(sr252.Load(v1591)), 0.0f, 0.0f, 0.0f);
    float v1593 = v1592.x;
    uint v1595 = asuint(v1593);
    uint v1596 = (v1595 >> 31u);
    bool v1597 = (v1596 != 0u);
    uint v1598 = (v1597 ? HEAP_VIEW_SLOT : v1595);
    uint v1599 = (v1595 << 4u);
    uint v1600 = min(v1598, NULL_SLOT);
    uint v1603 = min(v1595, 2097151u);
    uint v1604 = (v1603 << 2u);
    uint v1605 = v1604;
    float4 v1606 = float4(asfloat(sr253.Load(v1605)), 0.0f, 0.0f, 0.0f);
    float v1607 = v1606.x;
    uint v1609 = asuint(v1607);
    uint v1610 = (v1597 ? v1599 : v1609);
    uint v1614 = (v1610 + 608u);
    float4 v1615 = float4(asfloat(h_ByteAddressBuffer(v1600).Load(v1614)), 0.0f, 0.0f, 0.0f);
    float v1616 = v1615.x;
    uint v1621 = (v1610 + 620u);
    float4 v1622 = float4(asfloat(h_ByteAddressBuffer(v1600).Load(v1621)), 0.0f, 0.0f, 0.0f);
    float v1623 = v1622.x;
    uint v1625 = (v8 + 32u);
    uint v1626 = (v1625 >> 5u);
    uint v1627 = (v1626 << 2u);
    uint v1628 = v1627;
    float4 v1629 = float4(asfloat(sr252.Load(v1628)), 0.0f, 0.0f, 0.0f);
    float v1630 = v1629.x;
    uint v1632 = asuint(v1630);
    uint v1633 = (v1632 >> 31u);
    bool v1634 = (v1633 != 0u);
    uint v1635 = (v1634 ? HEAP_VIEW_SLOT : v1632);
    uint v1636 = (v1632 << 4u);
    uint v1637 = min(v1635, NULL_SLOT);
    uint v1640 = min(v1632, 2097151u);
    uint v1641 = (v1640 << 2u);
    uint v1642 = v1641;
    float4 v1643 = float4(asfloat(sr253.Load(v1642)), 0.0f, 0.0f, 0.0f);
    float v1644 = v1643.x;
    uint v1646 = asuint(v1644);
    uint v1647 = (v1634 ? v1636 : v1646);
    uint v1651 = (v1647 + 32u);
    float4 v1652 = float4(asfloat(h_ByteAddressBuffer(v1637).Load(v1651)), 0.0f, 0.0f, 0.0f);
    float v1653 = v1652.x;
    uint v1655 = asuint(v1653);
    uint v1656 = (v1585 + v1587);
    bool v1657 = (v1655 != 0u);
    uint v1658 = (63u & v1656);
    float v1659 = float(v1658);
    float v1660 = mad(5.58823776f, v1659, v2);
    float v1661 = mad(5.58823776f, v1659, v1);
    float v1664 = (0.00583714992f * v1660);
    float v1665 = mad(0.0671105608f, v1661, v1664);
    float v1666 = frac(v1665);
    bool v1667 = (v1666 >= 1.0f);
    float v1668 = (v1667 ? 0.99999994f : v1666);
    float v1669 = (1.0f - v1576);
    float v1672 = (52.9829178f * v1668);
    float v1673 = (asfloat(0x80000000u) - v1616);
    float v1674 = mad(v1673, v1669, 1.0f);
    float v1675 = (v1616 * v1669);
    bool v1676 = (v1616 == 0.0f);
    bool v1677 = (v1669 == 0.0f);
    bool v1678 = (v1676 || v1677);
    float v1679 = (v1678 ? 0.0f : v1675);
    float v1680 = frac(v1672);
    bool v1681 = (v1680 >= 1.0f);
    float v1682 = (v1681 ? 0.99999994f : v1680);
    float v1683 = (v1657 ? v1679 : v1674);
    float v1688 = (v1503 * v1623);
    float v1689 = saturate(v1688);
    float v1690 = (v1689 * v1683);
    bool v1691 = (v1689 == 0.0f);
    bool v1692 = (v1683 == 0.0f);
    bool v1693 = (v1691 || v1692);
    float v1694 = (v1693 ? 0.0f : v1690);
    bool v1695 = (!(v1682 > v1694));
    v1696 = (v490 && v1695);
    bool v1697 = IsHelperLane();
    bool v1698 = (v1697 != true);
    bool v1699 = (v1696 && v1698);
    uint v1700 = (v1699 ? uint(1) : uint(0));
    uint v1701 = QuadReadLaneAt(v1700, 0u);
    uint v1702 = (v1700 | v1701);
    uint v1703 = QuadReadLaneAt(v1700, 1u);
    uint v1704 = (v1702 | v1703);
    uint v1705 = QuadReadLaneAt(v1700, 2u);
    uint v1706 = (v1704 | v1705);
    uint v1707 = QuadReadLaneAt(v1700, 3u);
    uint v1708 = (v1706 | v1707);
    bool v1709 = (v1708 != 0u);
    if (v1709)
    {
        float v1713 = abs(v1347);
        float v1714 = abs(v1352);
        float v1715 = (v1713 + v1714);
        float v1716 = (1.0f - v1516);
        float v1717 = abs(v1357);
        float v1718 = (v1715 + v1717);
        float v1719 = (1.0f / v1718);
        float v1720 = (v1352 * v1719);
        bool v1721 = (v1352 == 0.0f);
        bool v1722 = (v1719 == 0.0f);
        bool v1723 = (v1721 || v1722);
        float v1724 = (v1723 ? 0.0f : v1720);
        float v1725 = (asfloat(0x80000000u) - v1719);
        float v1726 = (v1357 * v1725);
        bool v1727 = (v1357 == 0.0f);
        bool v1728 = (v1725 == 0.0f);
        bool v1729 = (v1727 || v1728);
        float v1730 = (v1729 ? 0.0f : v1726);
        float v1731 = saturate(v1730);
        float v1732 = (v1347 * v1719);
        bool v1733 = (v1383 || v1722);
        float v1734 = (v1733 ? 0.0f : v1732);
        bool v1735 = (0.0f <= v1724);
        float v1736 = (asfloat(0x80000000u) - v1731);
        float v1737 = (v1735 ? v1731 : v1736);
        bool v1738 = (0.0f <= v1734);
        float v1739 = mad(v1352, v1719, v1737);
        float v1740 = (v1738 ? v1731 : v1736);
        float v1741 = mad(v1739, 0.5f, 0.5f);
        float v1742 = mad(v1347, v1719, v1740);
        bool v1743 = (v1696 != true);
        if (v1743) discard;
        _out.f0.x = v1514;
        _out.f0.y = v1513;
        _out.f0.z = v1512;
        float v1744 = (v1696 ? v1716 : v1486);
        _out.f0.w = v1744;
        float v1745 = mad(v1742, 0.5f, 0.5f);
        uint v1746 = asuint(v1745);
        uint v1747 = (v1696 ? v1746 : v1577);
        if (v1743) discard;
        float v1748 = (v1696 ? v1741 : v1357);
        _out.f1.x = v1748;
        float v1749 = asfloat(v1747);
        _out.f1.y = v1749;
        _out.f1.z = v1511;
        if (v1743) discard;
        _out.f2.x = v1574;
        _out.f2.y = v1575;
        return _out;
    }
    else
    {
        bool v1711 = (v1696 != true);
        if (v1711) discard;
        return _out;
    }
    return _out;
}
