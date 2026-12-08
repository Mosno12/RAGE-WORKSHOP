// larp-dxc: -Gis
// Lifted lossless optimization of 4c0ac499ad613809.compute (Batch 2 new (+11.3..+12.3% vs Tier 3)).
// Verified mathematically & visually faithful on RTX 5060 (Blackwell, SM 6.6) against Tier 3 larp-shader.
#include "view_heap_layout.hlsli"

cbuffer UserData : register(b0, space0) { uint4 ud[2]; };
ByteAddressBuffer sr252 : register(t252, space1);
ByteAddressBuffer sr253 : register(t253, space1);

ByteAddressBuffer h_ByteAddressBuffer(uint i) { ByteAddressBuffer r = ResourceDescriptorHeap[i]; return r; }
RWTexture1D<float4> h_RWTexture1D_float4(uint i) { RWTexture1D<float4> r = ResourceDescriptorHeap[i]; return r; }

[numthreads(128, 1, 1)]
void main(uint3 _gid : SV_GroupID, uint3 _gtid : SV_GroupThreadID, uint _gidx : SV_GroupIndex)
{
    float v170 = 0.0f;
    float v171 = 0.0f;
    bool v172 = false;
    bool v173 = false;
    float v266 = 0.0f;
    float v267 = 0.0f;
    float v268 = 0.0f;
    float v269 = 0.0f;
    float v300 = 0.0f;
    float v301 = 0.0f;
    float v302 = 0.0f;
    float v303 = 0.0f;
    float v392 = 0.0f;
    float v449 = 0.0f;
    float v549 = 0.0f;
    float v550 = 0.0f;
    bool v551 = false;
    bool v552 = false;
    float v645 = 0.0f;
    float v646 = 0.0f;
    float v647 = 0.0f;
    float v648 = 0.0f;
    float v679 = 0.0f;
    float v680 = 0.0f;
    float v681 = 0.0f;
    float v682 = 0.0f;
    float v771 = 0.0f;
    float v828 = 0.0f;
    float v930 = 0.0f;
    float v931 = 0.0f;
    bool v932 = false;
    bool v933 = false;
    float v1026 = 0.0f;
    float v1027 = 0.0f;
    float v1028 = 0.0f;
    float v1029 = 0.0f;
    float v1060 = 0.0f;
    float v1061 = 0.0f;
    float v1062 = 0.0f;
    float v1063 = 0.0f;
    float v1152 = 0.0f;
    float v1211 = 0.0f;
    float4 v30 = float4(0.0f, 0.0f, 0.0f, 0.0f);
    uint v10 = 0u;
    uint v8 = 0u;
    uint v66 = 0u;
    uint v56 = 0u;
    float v81 = 0.0f;
    float v87 = 0.0f;
    float v72 = 0.0f;
    float v118 = 0.0f;
    float v123 = 0.0f;
    float v108 = 0.0f;
    bool v125 = false;
    float v116 = 0.0f;
    bool v124 = false;
    float v218 = 0.0f;
    float v209 = 0.0f;
    float v217 = 0.0f;
    bool v219 = false;
    bool v271 = false;
    float v329 = 0.0f;
    float v312 = 0.0f;
    float v345 = 0.0f;
    bool v82 = false;
    float v466 = 0.0f;
    float v456 = 0.0f;
    float v497 = 0.0f;
    float v502 = 0.0f;
    float v487 = 0.0f;
    bool v504 = false;
    float v495 = 0.0f;
    bool v503 = false;
    float v597 = 0.0f;
    float v588 = 0.0f;
    float v596 = 0.0f;
    bool v598 = false;
    bool v650 = false;
    float v708 = 0.0f;
    float v691 = 0.0f;
    float v724 = 0.0f;
    bool v458 = false;
    float v835 = 0.0f;
    float v847 = 0.0f;
    float v878 = 0.0f;
    float v883 = 0.0f;
    float v868 = 0.0f;
    bool v885 = false;
    float v876 = 0.0f;
    bool v884 = false;
    float v978 = 0.0f;
    float v969 = 0.0f;
    float v977 = 0.0f;
    bool v979 = false;
    bool v1031 = false;
    float v1089 = 0.0f;
    float v1072 = 0.0f;
    float v1105 = 0.0f;
    float v204 = 0.0f;
    float v206 = 0.0f;
    float v346 = 0.0f;
    float v367 = 0.0f;
    float v583 = 0.0f;
    float v585 = 0.0f;
    float v725 = 0.0f;
    float v746 = 0.0f;
    float v964 = 0.0f;
    float v966 = 0.0f;
    float v1106 = 0.0f;
    float v1127 = 0.0f;
    uint v1 = _gid.x;
    uint v5 = ud[1].z;
    uint v6 = (v1 + v5);
    uint v7 = _gtid.x;
    v8 = ud[1].y;
    uint v9 = (v6 << 7u);
    v10 = (v9 + v7);
    uint v11 = (v8 + 64u);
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
    uint v25 = (v22 ? v24 : 0u);
    uint v26 = min(v23, NULL_SLOT);
    uint v29 = min(v25, 2147483584u);
    v30 = asfloat(h_ByteAddressBuffer(v26).Load4(v29));
    float v31 = v30.y;
    uint v33 = asuint(v31);
    bool v34 = (v33 > v10);
    if (v34)
    {
        float v38 = v30.x;
        float v40 = v30.z;
        float v42 = v30.w;
        float v44 = float(v10);
        uint v45 = (v8 >> 5u);
        uint v46 = (v45 << 2u);
        uint v47 = v46;
        float4 v48 = float4(asfloat(sr252.Load(v47)), 0.0f, 0.0f, 0.0f);
        float v49 = v48.x;
        uint v51 = asuint(v49);
        uint v52 = (v51 >> 31u);
        bool v53 = (v52 != 0u);
        uint v54 = (v53 ? HEAP_VIEW_SLOT : v51);
        uint v55 = (v51 << 4u);
        v56 = min(v54, NULL_SLOT);
        uint v59 = min(v51, 2097151u);
        uint v60 = (v59 << 2u);
        uint v61 = v60;
        float4 v62 = float4(asfloat(sr253.Load(v61)), 0.0f, 0.0f, 0.0f);
        float v63 = v62.x;
        uint v65 = asuint(v63);
        v66 = (v53 ? v55 : v65);
        uint v70 = (v66 + 12u);
        float4 v71 = float4(asfloat(h_ByteAddressBuffer(v56).Load(v70)), 0.0f, 0.0f, 0.0f);
        v72 = v71.x;
        float v74 = (1.0f / v40);
        float v75 = (asfloat(0x80000000u) - v42);
        float v76 = mad(v38, v44, v75);
        float v77 = (v76 * v74);
        bool v78 = (v76 == 0.0f);
        bool v79 = (v74 == 0.0f);
        bool v80 = (v78 || v79);
        v81 = (v80 ? 0.0f : v77);
        v82 = (v72 > v81);
        if (v82)
        {
            uint v85 = min(v66, 2147483584u);
            float4 v86 = float4(asfloat(h_ByteAddressBuffer(v56).Load(v85)), 0.0f, 0.0f, 0.0f);
            v87 = v86.x;
            bool v89 = (v87 < v81);
            bool v90 = (v87 > v81);
            bool v91 = (v89 || v90);
            if (v91)
            {
                uint v97 = (v66 + 4u);
                float2 _cl0 = asfloat(h_ByteAddressBuffer(v56).Load2(v97));
                float v99 = _cl0.x;
                float v106 = _cl0.y;
                v108 = (v87 - v81);
                float v109 = (asfloat(0x80000000u) - v87);
                float v110 = mad(3.0f, v99, v109);
                float v113 = (-6.0f * v99);
                float v114 = mad(-3.0f, v106, v110);
                float v115 = mad(3.0f, v87, v113);
                v116 = (v72 + v114);
                float v117 = (v99 - v87);
                v118 = mad(3.0f, v106, v115);
                float v119 = abs(v116);
                bool v120 = (9.99999975e-06f <= v119);
                v123 = (3.0f * v117);
                v124 = (v118 == 0.0f);
                v125 = (v108 == 0.0f);
                if (v120)
                {
                    float v177 = abs(v108);
                    bool v178 = (9.99999975e-06f <= v177);
                    if (v178)
                    {
                        float v181 = (1.0f / v116);
                        float v182 = (v118 * v181);
                        bool v183 = (v181 == 0.0f);
                        bool v184 = (v124 || v183);
                        float v185 = (v184 ? 0.0f : v182);
                        float v186 = (v123 * v181);
                        bool v187 = (v123 == 0.0f);
                        bool v188 = (v187 || v183);
                        float v189 = (v188 ? 0.0f : v186);
                        float v190 = (v108 * v181);
                        bool v191 = (v125 || v183);
                        float v192 = (v191 ? 0.0f : v190);
                        float v193 = (v185 * v185);
                        float v194 = (-27.0f * v192);
                        bool v195 = (v192 == 0.0f);
                        float v196 = (v195 ? 0.0f : v194);
                        float v197 = (asfloat(0x80000000u) - v193);
                        float v198 = mad(3.0f, v189, v197);
                        float v199 = mad(v185, v185, v193);
                        float v200 = (asfloat(0x80000000u) - v199);
                        float v201 = mad(9.0f, v189, v200);
                        float v202 = (0.111111112f * v198);
                        bool v203 = (v198 == 0.0f);
                        v204 = (v203 ? 0.0f : v202);
                        float v205 = mad(v201, v185, v196);
                        v206 = (v204 * v204);
                        float v207 = (0.0185185187f * v205);
                        bool v208 = (v205 == 0.0f);
                        v209 = (v208 ? 0.0f : v207);
                        float v210 = (v206 * v204);
                        bool v211 = (v206 == 0.0f);
                        bool v212 = (v204 == 0.0f);
                        bool v213 = (v211 || v212);
                        float v214 = (v213 ? 0.0f : v210);
                        float v215 = (0.333333343f * v185);
                        bool v216 = (v185 == 0.0f);
                        v217 = (v216 ? 0.0f : v215);
                        v218 = mad(v209, v209, v214);
                        v219 = (0.0f < v218);
                        if (v219)
                        {
                            float v222 = sqrt(v218);
                            float v223 = (v222 + v209);
                            bool v224 = (0.0f > v223);
                            float v225 = (asfloat(0x80000000u) - v223);
                            float v226 = log2(v225);
                            float v227 = (v224 ? v226 : v223);
                            float v228 = (0.333333343f * v227);
                            bool v229 = (v227 == 0.0f);
                            float v230 = (v229 ? 0.0f : v228);
                            float v231 = (v224 ? v230 : v223);
                            float v232 = exp2(v231);
                            float v233 = (v224 ? v232 : v223);
                            float v234 = (0.0f - v233);
                            float v235 = (v224 ? v234 : v223);
                            bool v236 = (!(0.0f > v223));
                            float v237 = log2(v235);
                            float v238 = (0.333333343f * v237);
                            bool v239 = (v237 == 0.0f);
                            float v240 = (v239 ? 0.0f : v238);
                            float v241 = exp2(v240);
                            float v242 = (v236 ? v241 : v235);
                            float v243 = (v209 - v222);
                            bool v244 = (0.0f > v243);
                            float v245 = (asfloat(0x80000000u) - v243);
                            float v246 = log2(v245);
                            float v247 = (v244 ? v246 : v243);
                            float v248 = (0.333333343f * v247);
                            bool v249 = (v247 == 0.0f);
                            float v250 = (v249 ? 0.0f : v248);
                            float v251 = (v244 ? v250 : v243);
                            float v252 = exp2(v251);
                            float v253 = (v244 ? v252 : v243);
                            float v254 = (0.0f - v253);
                            float v255 = (v244 ? v254 : v243);
                            bool v256 = (!(0.0f > v243));
                            float v257 = log2(v255);
                            float v258 = (0.333333343f * v257);
                            bool v259 = (v257 == 0.0f);
                            float v260 = (v259 ? 0.0f : v258);
                            float v261 = exp2(v260);
                            float v262 = (v256 ? v261 : v255);
                            float v263 = (v242 - v217);
                            float v264 = (v263 + v262);
                            float _t1 = v263;
                            float _t2 = v264;
                            float _t3 = v242;
                            float _t4 = v222;
                            v266 = _t1;
                            v267 = _t2;
                            v268 = _t3;
                            v269 = _t4;
                        }
                        else
                        {
                            float _t5 = v217;
                            float _t6 = v209;
                            float _t7 = v204;
                            float _t8 = v206;
                            v266 = _t5;
                            v267 = _t6;
                            v268 = _t7;
                            v269 = _t8;
                        }
                        if (v219)
                        {
                            v392 = v267;
                        }
                        else
                        {
                            v271 = (0.0f == v218);
                            if (v271)
                            {
                                bool v274 = (0.0f > v267);
                                float v275 = (asfloat(0x80000000u) - v267);
                                float v276 = log2(v275);
                                float v277 = (v274 ? v276 : v268);
                                float v278 = (0.333333343f * v277);
                                bool v279 = (v277 == 0.0f);
                                float v280 = (v279 ? 0.0f : v278);
                                float v281 = (v274 ? v280 : v268);
                                float v282 = exp2(v281);
                                float v283 = (v274 ? v282 : v268);
                                float v284 = (0.0f - v283);
                                float v285 = (v274 ? v284 : v268);
                                bool v286 = (!(0.0f > v267));
                                float v287 = log2(v267);
                                float v288 = (0.333333343f * v287);
                                bool v289 = (v287 == 0.0f);
                                float v290 = (v289 ? 0.0f : v288);
                                float v291 = exp2(v290);
                                float v292 = (v286 ? v291 : v285);
                                float v293 = (asfloat(0x80000000u) - v266);
                                float v294 = mad(v292, 2.0f, v293);
                                float v295 = (v293 - v292);
                                float v296 = saturate(v294);
                                bool v297 = (v296 == v294);
                                float v298 = (v297 ? v294 : v295);
                                float _t9 = v295;
                                float _t10 = v298;
                                float _t11 = v292;
                                float _t12 = v296;
                                v300 = _t9;
                                v301 = _t10;
                                v302 = _t11;
                                v303 = _t12;
                            }
                            else
                            {
                                float _t13 = v266;
                                float _t14 = v267;
                                float _t15 = v268;
                                float _t16 = v269;
                                v300 = _t13;
                                v301 = _t14;
                                v302 = _t15;
                                v303 = _t16;
                            }
                            if (v271)
                            {
                                v392 = v301;
                            }
                            else
                            {
                                float v305 = (asfloat(0x80000000u) - v302);
                                float v306 = (v303 * v305);
                                bool v307 = (v303 == 0.0f);
                                bool v308 = (v305 == 0.0f);
                                bool v309 = (v307 || v308);
                                float v310 = (v309 ? 0.0f : v306);
                                float v311 = sqrt(v305);
                                v312 = (v311 * 2.0f);
                                float v313 = rsqrt(v310);
                                float v314 = (v301 * v313);
                                bool v315 = (v301 == 0.0f);
                                bool v316 = (v313 == 0.0f);
                                bool v317 = (v315 || v316);
                                float v318 = (v317 ? 0.0f : v314);
                                float v319 = abs(v318);
                                float v320 = mad(v319, -0.0187292993f, 0.0742610022f);
                                float v321 = (1.0f - v319);
                                bool v322 = (!(0.0f <= v318));
                                float v323 = mad(v319, v320, -0.212114394f);
                                float v324 = sqrt(v321);
                                float v325 = mad(v319, v323, 1.57072878f);
                                float v326 = (v324 * v325);
                                float v327 = (asfloat(0x80000000u) - v324);
                                float v328 = mad(v327, v325, 3.14159274f);
                                v329 = (v322 ? v328 : v326);
                                float v330 = (0.0530516468f * v329);
                                bool v331 = (v329 == 0.0f);
                                float v332 = (v331 ? 0.0f : v330);
                                float v333 = trunc(v332);
                                float v334 = (asfloat(0x80000000u) - v333);
                                float v335 = mad(0.0530516468f, v329, v334);
                                float v336 = round(v335);
                                float v337 = (v335 - v336);
                                bool v338 = (v335 == 0.0f);
                                float v339 = (v338 ? v335 : v337);
                                float v340 = (v339 * 6.28318548f);
                                float v341 = cos(v340);
                                float v342 = abs(v339);
                                bool v343 = (v342 == 0.25f);
                                float v344 = (v343 ? 0.0f : v341);
                                v345 = (asfloat(0x80000000u) - v300);
                                v346 = mad(v312, v344, v345);
                                float v347 = saturate(v346);
                                bool v348 = (v347 != v346);
                                if (v348)
                                {
                                    float v351 = (6.28318548f + v329);
                                    float v352 = (0.0530516468f * v351);
                                    bool v353 = (v351 == 0.0f);
                                    float v354 = (v353 ? 0.0f : v352);
                                    float v355 = trunc(v354);
                                    float v356 = (asfloat(0x80000000u) - v355);
                                    float v357 = mad(0.0530516468f, v351, v356);
                                    float v358 = round(v357);
                                    float v359 = (v357 - v358);
                                    bool v360 = (v357 == 0.0f);
                                    float v361 = (v360 ? v357 : v359);
                                    float v362 = (v361 * 6.28318548f);
                                    float v363 = cos(v362);
                                    float v364 = abs(v361);
                                    bool v365 = (v364 == 0.25f);
                                    float v366 = (v365 ? 0.0f : v363);
                                    v367 = mad(v366, v312, v345);
                                    float v368 = saturate(v367);
                                    bool v369 = (v368 != v367);
                                    if (v369)
                                    {
                                        float v372 = (12.566371f + v329);
                                        float v373 = (0.0530516468f * v372);
                                        bool v374 = (v372 == 0.0f);
                                        float v375 = (v374 ? 0.0f : v373);
                                        float v376 = trunc(v375);
                                        float v377 = (asfloat(0x80000000u) - v376);
                                        float v378 = mad(0.0530516468f, v372, v377);
                                        float v379 = round(v378);
                                        float v380 = (v378 - v379);
                                        bool v381 = (v378 == 0.0f);
                                        float v382 = (v381 ? v378 : v380);
                                        float v383 = (v382 * 6.28318548f);
                                        float v384 = cos(v383);
                                        float v385 = abs(v382);
                                        bool v386 = (v385 == 0.25f);
                                        float v387 = (v386 ? 0.0f : v384);
                                        float v388 = mad(v387, v312, v345);
                                        v392 = v388;
                                    }
                                    else
                                    {
                                        v392 = v367;
                                    }
                                }
                                else
                                {
                                    v392 = v346;
                                }
                            }
                        }
                    }
                    else
                    {
                        v392 = 0.0f;
                    }
                }
                else
                {
                    float v127 = abs(v118);
                    bool v128 = (9.99999975e-06f <= v127);
                    if (v128)
                    {
                        float v141 = (-4.0f * v118);
                        float v142 = (1.0f / v118);
                        float v143 = (v142 * 0.5f);
                        float v144 = (v141 * v108);
                        bool v145 = (v141 == 0.0f);
                        bool v146 = (v145 || v125);
                        float v147 = (v146 ? 0.0f : v144);
                        float v148 = mad(v123, v123, v147);
                        float v149 = sqrt(v148);
                        float v150 = (v149 - v123);
                        float v151 = (v150 * v143);
                        bool v152 = (v150 == 0.0f);
                        bool v153 = (v143 == 0.0f);
                        bool v154 = (v152 || v153);
                        float v155 = (v154 ? 0.0f : v151);
                        float v156 = saturate(v155);
                        bool v157 = (v156 != v155);
                        float v158 = (asfloat(0x80000000u) - v123);
                        float v159 = (v158 - v149);
                        float v160 = (v159 * v143);
                        bool v161 = (v159 == 0.0f);
                        bool v162 = (v161 || v153);
                        float v163 = (v162 ? 0.0f : v160);
                        float v164 = (v157 ? v163 : v149);
                        float v165 = saturate(v163);
                        float v166 = (v157 ? v165 : v155);
                        bool v167 = (v165 == v163);
                        bool v168 = (v167 && v157);
                        float _t17 = v164;
                        float _t18 = v166;
                        bool _t19 = v157;
                        bool _t20 = v168;
                        v170 = _t17;
                        v171 = _t18;
                        v172 = _t19;
                        v173 = _t20;
                    }
                    else
                    {
                        float v130 = (1.0f / v123);
                        float v131 = abs(v123);
                        bool v132 = (9.99999975e-06f <= v131);
                        float v133 = (asfloat(0x80000000u) - v108);
                        float v134 = (v133 * v130);
                        bool v135 = (v133 == 0.0f);
                        bool v136 = (v130 == 0.0f);
                        bool v137 = (v135 || v136);
                        float v138 = (v137 ? 0.0f : v134);
                        float _t21 = v138;
                        float _t22 = v130;
                        bool _t23 = true;
                        bool _t24 = v132;
                        v170 = _t21;
                        v171 = _t22;
                        v172 = _t23;
                        v173 = _t24;
                    }
                    float v174 = (v173 ? v170 : -1.0f);
                    float v175 = (v172 ? v174 : v171);
                    v392 = v175;
                }
            }
            else
            {
                v392 = 0.0f;
            }
            uint v396 = (v66 + 16u);
            float4 _cl1 = asfloat(h_ByteAddressBuffer(v56).Load4(v396));
            float v398 = _cl1.x;
            float v405 = _cl1.y;
            float v412 = _cl1.z;
            float v419 = _cl1.w;
            float v421 = (1.0f - v392);
            float v422 = (3.0f * v392);
            bool v423 = (v392 == 0.0f);
            float v424 = (v423 ? 0.0f : v422);
            float v425 = (v392 * v392);
            float v426 = (3.0f * v421);
            bool v427 = (v421 == 0.0f);
            float v428 = (v427 ? 0.0f : v426);
            float v429 = (v412 * v428);
            bool v430 = (v412 == 0.0f);
            bool v431 = (v428 == 0.0f);
            bool v432 = (v430 || v431);
            float v433 = (v432 ? 0.0f : v429);
            float v434 = (v405 * v424);
            bool v435 = (v405 == 0.0f);
            bool v436 = (v424 == 0.0f);
            bool v437 = (v435 || v436);
            float v438 = (v437 ? 0.0f : v434);
            float v439 = mad(v419, v392, v433);
            float v440 = (v421 * v421);
            float v441 = mad(v398, v421, v438);
            float v442 = (v425 * v439);
            bool v443 = (v425 == 0.0f);
            bool v444 = (v439 == 0.0f);
            bool v445 = (v443 || v444);
            float v446 = (v445 ? 0.0f : v442);
            float v447 = mad(v440, v441, v446);
            v449 = v447;
        }
        else
        {
            v449 = v81;
        }
        if (v82)
        {
            v1211 = v449;
        }
        else
        {
            uint v454 = (v66 + 44u);
            float4 v455 = float4(asfloat(h_ByteAddressBuffer(v56).Load(v454)), 0.0f, 0.0f, 0.0f);
            v456 = v455.x;
            v458 = (v456 > v449);
            if (v458)
            {
                uint v464 = (v66 + 32u);
                float4 v465 = float4(asfloat(h_ByteAddressBuffer(v56).Load(v464)), 0.0f, 0.0f, 0.0f);
                v466 = v465.x;
                bool v468 = (v466 < v449);
                bool v469 = (v466 > v449);
                bool v470 = (v468 || v469);
                if (v470)
                {
                    uint v476 = (v66 + 36u);
                    float2 _cl2 = asfloat(h_ByteAddressBuffer(v56).Load2(v476));
                    float v478 = _cl2.x;
                    float v485 = _cl2.y;
                    v487 = (v466 - v449);
                    float v488 = (asfloat(0x80000000u) - v466);
                    float v489 = mad(3.0f, v478, v488);
                    float v492 = (-6.0f * v478);
                    float v493 = mad(-3.0f, v485, v489);
                    float v494 = mad(3.0f, v466, v492);
                    v495 = (v456 + v493);
                    float v496 = (v478 - v466);
                    v497 = mad(3.0f, v485, v494);
                    float v498 = abs(v495);
                    bool v499 = (9.99999975e-06f <= v498);
                    v502 = (3.0f * v496);
                    v503 = (v497 == 0.0f);
                    v504 = (v487 == 0.0f);
                    if (v499)
                    {
                        float v556 = abs(v487);
                        bool v557 = (9.99999975e-06f <= v556);
                        if (v557)
                        {
                            float v560 = (1.0f / v495);
                            float v561 = (v497 * v560);
                            bool v562 = (v560 == 0.0f);
                            bool v563 = (v503 || v562);
                            float v564 = (v563 ? 0.0f : v561);
                            float v565 = (v502 * v560);
                            bool v566 = (v502 == 0.0f);
                            bool v567 = (v566 || v562);
                            float v568 = (v567 ? 0.0f : v565);
                            float v569 = (v487 * v560);
                            bool v570 = (v504 || v562);
                            float v571 = (v570 ? 0.0f : v569);
                            float v572 = (v564 * v564);
                            float v573 = (-27.0f * v571);
                            bool v574 = (v571 == 0.0f);
                            float v575 = (v574 ? 0.0f : v573);
                            float v576 = (asfloat(0x80000000u) - v572);
                            float v577 = mad(3.0f, v568, v576);
                            float v578 = mad(v564, v564, v572);
                            float v579 = (asfloat(0x80000000u) - v578);
                            float v580 = mad(9.0f, v568, v579);
                            float v581 = (0.111111112f * v577);
                            bool v582 = (v577 == 0.0f);
                            v583 = (v582 ? 0.0f : v581);
                            float v584 = mad(v580, v564, v575);
                            v585 = (v583 * v583);
                            float v586 = (0.0185185187f * v584);
                            bool v587 = (v584 == 0.0f);
                            v588 = (v587 ? 0.0f : v586);
                            float v589 = (v585 * v583);
                            bool v590 = (v585 == 0.0f);
                            bool v591 = (v583 == 0.0f);
                            bool v592 = (v590 || v591);
                            float v593 = (v592 ? 0.0f : v589);
                            float v594 = (0.333333343f * v564);
                            bool v595 = (v564 == 0.0f);
                            v596 = (v595 ? 0.0f : v594);
                            v597 = mad(v588, v588, v593);
                            v598 = (0.0f < v597);
                            if (v598)
                            {
                                float v601 = sqrt(v597);
                                float v602 = (v601 + v588);
                                bool v603 = (0.0f > v602);
                                float v604 = (asfloat(0x80000000u) - v602);
                                float v605 = log2(v604);
                                float v606 = (v603 ? v605 : v602);
                                float v607 = (0.333333343f * v606);
                                bool v608 = (v606 == 0.0f);
                                float v609 = (v608 ? 0.0f : v607);
                                float v610 = (v603 ? v609 : v602);
                                float v611 = exp2(v610);
                                float v612 = (v603 ? v611 : v602);
                                float v613 = (0.0f - v612);
                                float v614 = (v603 ? v613 : v602);
                                bool v615 = (!(0.0f > v602));
                                float v616 = log2(v614);
                                float v617 = (0.333333343f * v616);
                                bool v618 = (v616 == 0.0f);
                                float v619 = (v618 ? 0.0f : v617);
                                float v620 = exp2(v619);
                                float v621 = (v615 ? v620 : v614);
                                float v622 = (v588 - v601);
                                bool v623 = (0.0f > v622);
                                float v624 = (asfloat(0x80000000u) - v622);
                                float v625 = log2(v624);
                                float v626 = (v623 ? v625 : v622);
                                float v627 = (0.333333343f * v626);
                                bool v628 = (v626 == 0.0f);
                                float v629 = (v628 ? 0.0f : v627);
                                float v630 = (v623 ? v629 : v622);
                                float v631 = exp2(v630);
                                float v632 = (v623 ? v631 : v622);
                                float v633 = (0.0f - v632);
                                float v634 = (v623 ? v633 : v622);
                                bool v635 = (!(0.0f > v622));
                                float v636 = log2(v634);
                                float v637 = (0.333333343f * v636);
                                bool v638 = (v636 == 0.0f);
                                float v639 = (v638 ? 0.0f : v637);
                                float v640 = exp2(v639);
                                float v641 = (v635 ? v640 : v634);
                                float v642 = (v621 - v596);
                                float v643 = (v642 + v641);
                                float _t25 = v642;
                                float _t26 = v643;
                                float _t27 = v621;
                                float _t28 = v601;
                                v645 = _t25;
                                v646 = _t26;
                                v647 = _t27;
                                v648 = _t28;
                            }
                            else
                            {
                                float _t29 = v596;
                                float _t30 = v588;
                                float _t31 = v583;
                                float _t32 = v585;
                                v645 = _t29;
                                v646 = _t30;
                                v647 = _t31;
                                v648 = _t32;
                            }
                            if (v598)
                            {
                                v771 = v646;
                            }
                            else
                            {
                                v650 = (0.0f == v597);
                                if (v650)
                                {
                                    bool v653 = (0.0f > v646);
                                    float v654 = (asfloat(0x80000000u) - v646);
                                    float v655 = log2(v654);
                                    float v656 = (v653 ? v655 : v647);
                                    float v657 = (0.333333343f * v656);
                                    bool v658 = (v656 == 0.0f);
                                    float v659 = (v658 ? 0.0f : v657);
                                    float v660 = (v653 ? v659 : v647);
                                    float v661 = exp2(v660);
                                    float v662 = (v653 ? v661 : v647);
                                    float v663 = (0.0f - v662);
                                    float v664 = (v653 ? v663 : v647);
                                    bool v665 = (!(0.0f > v646));
                                    float v666 = log2(v646);
                                    float v667 = (0.333333343f * v666);
                                    bool v668 = (v666 == 0.0f);
                                    float v669 = (v668 ? 0.0f : v667);
                                    float v670 = exp2(v669);
                                    float v671 = (v665 ? v670 : v664);
                                    float v672 = (asfloat(0x80000000u) - v645);
                                    float v673 = mad(v671, 2.0f, v672);
                                    float v674 = (v672 - v671);
                                    float v675 = saturate(v673);
                                    bool v676 = (v675 == v673);
                                    float v677 = (v676 ? v673 : v674);
                                    float _t33 = v674;
                                    float _t34 = v677;
                                    float _t35 = v671;
                                    float _t36 = v675;
                                    v679 = _t33;
                                    v680 = _t34;
                                    v681 = _t35;
                                    v682 = _t36;
                                }
                                else
                                {
                                    float _t37 = v645;
                                    float _t38 = v646;
                                    float _t39 = v647;
                                    float _t40 = v648;
                                    v679 = _t37;
                                    v680 = _t38;
                                    v681 = _t39;
                                    v682 = _t40;
                                }
                                if (v650)
                                {
                                    v771 = v680;
                                }
                                else
                                {
                                    float v684 = (asfloat(0x80000000u) - v681);
                                    float v685 = (v682 * v684);
                                    bool v686 = (v682 == 0.0f);
                                    bool v687 = (v684 == 0.0f);
                                    bool v688 = (v686 || v687);
                                    float v689 = (v688 ? 0.0f : v685);
                                    float v690 = sqrt(v684);
                                    v691 = (v690 * 2.0f);
                                    float v692 = rsqrt(v689);
                                    float v693 = (v680 * v692);
                                    bool v694 = (v680 == 0.0f);
                                    bool v695 = (v692 == 0.0f);
                                    bool v696 = (v694 || v695);
                                    float v697 = (v696 ? 0.0f : v693);
                                    float v698 = abs(v697);
                                    float v699 = mad(v698, -0.0187292993f, 0.0742610022f);
                                    float v700 = (1.0f - v698);
                                    bool v701 = (!(0.0f <= v697));
                                    float v702 = mad(v698, v699, -0.212114394f);
                                    float v703 = sqrt(v700);
                                    float v704 = mad(v698, v702, 1.57072878f);
                                    float v705 = (v703 * v704);
                                    float v706 = (asfloat(0x80000000u) - v703);
                                    float v707 = mad(v706, v704, 3.14159274f);
                                    v708 = (v701 ? v707 : v705);
                                    float v709 = (0.0530516468f * v708);
                                    bool v710 = (v708 == 0.0f);
                                    float v711 = (v710 ? 0.0f : v709);
                                    float v712 = trunc(v711);
                                    float v713 = (asfloat(0x80000000u) - v712);
                                    float v714 = mad(0.0530516468f, v708, v713);
                                    float v715 = round(v714);
                                    float v716 = (v714 - v715);
                                    bool v717 = (v714 == 0.0f);
                                    float v718 = (v717 ? v714 : v716);
                                    float v719 = (v718 * 6.28318548f);
                                    float v720 = cos(v719);
                                    float v721 = abs(v718);
                                    bool v722 = (v721 == 0.25f);
                                    float v723 = (v722 ? 0.0f : v720);
                                    v724 = (asfloat(0x80000000u) - v679);
                                    v725 = mad(v691, v723, v724);
                                    float v726 = saturate(v725);
                                    bool v727 = (v726 != v725);
                                    if (v727)
                                    {
                                        float v730 = (6.28318548f + v708);
                                        float v731 = (0.0530516468f * v730);
                                        bool v732 = (v730 == 0.0f);
                                        float v733 = (v732 ? 0.0f : v731);
                                        float v734 = trunc(v733);
                                        float v735 = (asfloat(0x80000000u) - v734);
                                        float v736 = mad(0.0530516468f, v730, v735);
                                        float v737 = round(v736);
                                        float v738 = (v736 - v737);
                                        bool v739 = (v736 == 0.0f);
                                        float v740 = (v739 ? v736 : v738);
                                        float v741 = (v740 * 6.28318548f);
                                        float v742 = cos(v741);
                                        float v743 = abs(v740);
                                        bool v744 = (v743 == 0.25f);
                                        float v745 = (v744 ? 0.0f : v742);
                                        v746 = mad(v745, v691, v724);
                                        float v747 = saturate(v746);
                                        bool v748 = (v747 != v746);
                                        if (v748)
                                        {
                                            float v751 = (12.566371f + v708);
                                            float v752 = (0.0530516468f * v751);
                                            bool v753 = (v751 == 0.0f);
                                            float v754 = (v753 ? 0.0f : v752);
                                            float v755 = trunc(v754);
                                            float v756 = (asfloat(0x80000000u) - v755);
                                            float v757 = mad(0.0530516468f, v751, v756);
                                            float v758 = round(v757);
                                            float v759 = (v757 - v758);
                                            bool v760 = (v757 == 0.0f);
                                            float v761 = (v760 ? v757 : v759);
                                            float v762 = (v761 * 6.28318548f);
                                            float v763 = cos(v762);
                                            float v764 = abs(v761);
                                            bool v765 = (v764 == 0.25f);
                                            float v766 = (v765 ? 0.0f : v763);
                                            float v767 = mad(v766, v691, v724);
                                            v771 = v767;
                                        }
                                        else
                                        {
                                            v771 = v746;
                                        }
                                    }
                                    else
                                    {
                                        v771 = v725;
                                    }
                                }
                            }
                        }
                        else
                        {
                            v771 = 0.0f;
                        }
                    }
                    else
                    {
                        float v506 = abs(v497);
                        bool v507 = (9.99999975e-06f <= v506);
                        if (v507)
                        {
                            float v520 = (-4.0f * v497);
                            float v521 = (1.0f / v497);
                            float v522 = (v521 * 0.5f);
                            float v523 = (v520 * v487);
                            bool v524 = (v520 == 0.0f);
                            bool v525 = (v524 || v504);
                            float v526 = (v525 ? 0.0f : v523);
                            float v527 = mad(v502, v502, v526);
                            float v528 = sqrt(v527);
                            float v529 = (v528 - v502);
                            float v530 = (v529 * v522);
                            bool v531 = (v529 == 0.0f);
                            bool v532 = (v522 == 0.0f);
                            bool v533 = (v531 || v532);
                            float v534 = (v533 ? 0.0f : v530);
                            float v535 = saturate(v534);
                            bool v536 = (v535 != v534);
                            float v537 = (asfloat(0x80000000u) - v502);
                            float v538 = (v537 - v528);
                            float v539 = (v538 * v522);
                            bool v540 = (v538 == 0.0f);
                            bool v541 = (v540 || v532);
                            float v542 = (v541 ? 0.0f : v539);
                            float v543 = (v536 ? v542 : v528);
                            float v544 = saturate(v542);
                            float v545 = (v536 ? v544 : v534);
                            bool v546 = (v544 == v542);
                            bool v547 = (v546 && v536);
                            float _t41 = v543;
                            float _t42 = v545;
                            bool _t43 = v536;
                            bool _t44 = v547;
                            v549 = _t41;
                            v550 = _t42;
                            v551 = _t43;
                            v552 = _t44;
                        }
                        else
                        {
                            float v509 = (1.0f / v502);
                            float v510 = abs(v502);
                            bool v511 = (9.99999975e-06f <= v510);
                            float v512 = (asfloat(0x80000000u) - v487);
                            float v513 = (v512 * v509);
                            bool v514 = (v512 == 0.0f);
                            bool v515 = (v509 == 0.0f);
                            bool v516 = (v514 || v515);
                            float v517 = (v516 ? 0.0f : v513);
                            float _t45 = v517;
                            float _t46 = v509;
                            bool _t47 = true;
                            bool _t48 = v511;
                            v549 = _t45;
                            v550 = _t46;
                            v551 = _t47;
                            v552 = _t48;
                        }
                        float v553 = (v552 ? v549 : -1.0f);
                        float v554 = (v551 ? v553 : v550);
                        v771 = v554;
                    }
                }
                else
                {
                    v771 = 0.0f;
                }
                uint v775 = (v66 + 48u);
                float4 _cl3 = asfloat(h_ByteAddressBuffer(v56).Load4(v775));
                float v777 = _cl3.x;
                float v784 = _cl3.y;
                float v791 = _cl3.z;
                float v798 = _cl3.w;
                float v800 = (1.0f - v771);
                float v801 = (3.0f * v771);
                bool v802 = (v771 == 0.0f);
                float v803 = (v802 ? 0.0f : v801);
                float v804 = (v771 * v771);
                float v805 = (3.0f * v800);
                bool v806 = (v800 == 0.0f);
                float v807 = (v806 ? 0.0f : v805);
                float v808 = (v791 * v807);
                bool v809 = (v791 == 0.0f);
                bool v810 = (v807 == 0.0f);
                bool v811 = (v809 || v810);
                float v812 = (v811 ? 0.0f : v808);
                float v813 = (v784 * v803);
                bool v814 = (v784 == 0.0f);
                bool v815 = (v803 == 0.0f);
                bool v816 = (v814 || v815);
                float v817 = (v816 ? 0.0f : v813);
                float v818 = mad(v798, v771, v812);
                float v819 = (v800 * v800);
                float v820 = mad(v777, v800, v817);
                float v821 = (v804 * v818);
                bool v822 = (v804 == 0.0f);
                bool v823 = (v818 == 0.0f);
                bool v824 = (v822 || v823);
                float v825 = (v824 ? 0.0f : v821);
                float v826 = mad(v819, v820, v825);
                v828 = v826;
            }
            else
            {
                v828 = v449;
            }
            if (v458)
            {
                v1211 = v828;
            }
            else
            {
                uint v833 = (v66 + 64u);
                float4 v834 = float4(asfloat(h_ByteAddressBuffer(v56).Load(v833)), 0.0f, 0.0f, 0.0f);
                v835 = v834.x;
                bool v837 = (v835 < v828);
                bool v838 = (v835 > v828);
                bool v839 = (v837 || v838);
                if (v839)
                {
                    uint v845 = (v66 + 76u);
                    float4 v846 = float4(asfloat(h_ByteAddressBuffer(v56).Load(v845)), 0.0f, 0.0f, 0.0f);
                    v847 = v846.x;
                    bool v849 = (v847 < v828);
                    bool v850 = (v847 > v828);
                    bool v851 = (v849 || v850);
                    if (v851)
                    {
                        uint v857 = (v66 + 68u);
                        float2 _cl4 = asfloat(h_ByteAddressBuffer(v56).Load2(v857));
                        float v859 = _cl4.x;
                        float v866 = _cl4.y;
                        v868 = (v835 - v828);
                        float v869 = (asfloat(0x80000000u) - v835);
                        float v870 = mad(3.0f, v859, v869);
                        float v873 = (-6.0f * v859);
                        float v874 = mad(-3.0f, v866, v870);
                        float v875 = mad(3.0f, v835, v873);
                        v876 = (v847 + v874);
                        float v877 = (v859 - v835);
                        v878 = mad(3.0f, v866, v875);
                        float v879 = abs(v876);
                        bool v880 = (9.99999975e-06f <= v879);
                        v883 = (3.0f * v877);
                        v884 = (v878 == 0.0f);
                        v885 = (v868 == 0.0f);
                        if (v880)
                        {
                            float v937 = abs(v868);
                            bool v938 = (9.99999975e-06f <= v937);
                            if (v938)
                            {
                                float v941 = (1.0f / v876);
                                float v942 = (v878 * v941);
                                bool v943 = (v941 == 0.0f);
                                bool v944 = (v884 || v943);
                                float v945 = (v944 ? 0.0f : v942);
                                float v946 = (v883 * v941);
                                bool v947 = (v883 == 0.0f);
                                bool v948 = (v947 || v943);
                                float v949 = (v948 ? 0.0f : v946);
                                float v950 = (v868 * v941);
                                bool v951 = (v885 || v943);
                                float v952 = (v951 ? 0.0f : v950);
                                float v953 = (v945 * v945);
                                float v954 = (-27.0f * v952);
                                bool v955 = (v952 == 0.0f);
                                float v956 = (v955 ? 0.0f : v954);
                                float v957 = (asfloat(0x80000000u) - v953);
                                float v958 = mad(3.0f, v949, v957);
                                float v959 = mad(v945, v945, v953);
                                float v960 = (asfloat(0x80000000u) - v959);
                                float v961 = mad(9.0f, v949, v960);
                                float v962 = (0.111111112f * v958);
                                bool v963 = (v958 == 0.0f);
                                v964 = (v963 ? 0.0f : v962);
                                float v965 = mad(v961, v945, v956);
                                v966 = (v964 * v964);
                                float v967 = (0.0185185187f * v965);
                                bool v968 = (v965 == 0.0f);
                                v969 = (v968 ? 0.0f : v967);
                                float v970 = (v966 * v964);
                                bool v971 = (v966 == 0.0f);
                                bool v972 = (v964 == 0.0f);
                                bool v973 = (v971 || v972);
                                float v974 = (v973 ? 0.0f : v970);
                                float v975 = (0.333333343f * v945);
                                bool v976 = (v945 == 0.0f);
                                v977 = (v976 ? 0.0f : v975);
                                v978 = mad(v969, v969, v974);
                                v979 = (0.0f < v978);
                                if (v979)
                                {
                                    float v982 = sqrt(v978);
                                    float v983 = (v982 + v969);
                                    bool v984 = (0.0f > v983);
                                    float v985 = (asfloat(0x80000000u) - v983);
                                    float v986 = log2(v985);
                                    float v987 = (v984 ? v986 : v983);
                                    float v988 = (0.333333343f * v987);
                                    bool v989 = (v987 == 0.0f);
                                    float v990 = (v989 ? 0.0f : v988);
                                    float v991 = (v984 ? v990 : v983);
                                    float v992 = exp2(v991);
                                    float v993 = (v984 ? v992 : v983);
                                    float v994 = (0.0f - v993);
                                    float v995 = (v984 ? v994 : v983);
                                    bool v996 = (!(0.0f > v983));
                                    float v997 = log2(v995);
                                    float v998 = (0.333333343f * v997);
                                    bool v999 = (v997 == 0.0f);
                                    float v1000 = (v999 ? 0.0f : v998);
                                    float v1001 = exp2(v1000);
                                    float v1002 = (v996 ? v1001 : v995);
                                    float v1003 = (v969 - v982);
                                    bool v1004 = (0.0f > v1003);
                                    float v1005 = (asfloat(0x80000000u) - v1003);
                                    float v1006 = log2(v1005);
                                    float v1007 = (v1004 ? v1006 : v1003);
                                    float v1008 = (0.333333343f * v1007);
                                    bool v1009 = (v1007 == 0.0f);
                                    float v1010 = (v1009 ? 0.0f : v1008);
                                    float v1011 = (v1004 ? v1010 : v1003);
                                    float v1012 = exp2(v1011);
                                    float v1013 = (v1004 ? v1012 : v1003);
                                    float v1014 = (0.0f - v1013);
                                    float v1015 = (v1004 ? v1014 : v1003);
                                    bool v1016 = (!(0.0f > v1003));
                                    float v1017 = log2(v1015);
                                    float v1018 = (0.333333343f * v1017);
                                    bool v1019 = (v1017 == 0.0f);
                                    float v1020 = (v1019 ? 0.0f : v1018);
                                    float v1021 = exp2(v1020);
                                    float v1022 = (v1016 ? v1021 : v1015);
                                    float v1023 = (v1002 - v977);
                                    float v1024 = (v1023 + v1022);
                                    float _t49 = v1023;
                                    float _t50 = v1024;
                                    float _t51 = v1002;
                                    float _t52 = v982;
                                    v1026 = _t49;
                                    v1027 = _t50;
                                    v1028 = _t51;
                                    v1029 = _t52;
                                }
                                else
                                {
                                    float _t53 = v977;
                                    float _t54 = v969;
                                    float _t55 = v964;
                                    float _t56 = v966;
                                    v1026 = _t53;
                                    v1027 = _t54;
                                    v1028 = _t55;
                                    v1029 = _t56;
                                }
                                if (v979)
                                {
                                    v1152 = v1027;
                                }
                                else
                                {
                                    v1031 = (0.0f == v978);
                                    if (v1031)
                                    {
                                        bool v1034 = (0.0f > v1027);
                                        float v1035 = (asfloat(0x80000000u) - v1027);
                                        float v1036 = log2(v1035);
                                        float v1037 = (v1034 ? v1036 : v1028);
                                        float v1038 = (0.333333343f * v1037);
                                        bool v1039 = (v1037 == 0.0f);
                                        float v1040 = (v1039 ? 0.0f : v1038);
                                        float v1041 = (v1034 ? v1040 : v1028);
                                        float v1042 = exp2(v1041);
                                        float v1043 = (v1034 ? v1042 : v1028);
                                        float v1044 = (0.0f - v1043);
                                        float v1045 = (v1034 ? v1044 : v1028);
                                        bool v1046 = (!(0.0f > v1027));
                                        float v1047 = log2(v1027);
                                        float v1048 = (0.333333343f * v1047);
                                        bool v1049 = (v1047 == 0.0f);
                                        float v1050 = (v1049 ? 0.0f : v1048);
                                        float v1051 = exp2(v1050);
                                        float v1052 = (v1046 ? v1051 : v1045);
                                        float v1053 = (asfloat(0x80000000u) - v1026);
                                        float v1054 = mad(v1052, 2.0f, v1053);
                                        float v1055 = (v1053 - v1052);
                                        float v1056 = saturate(v1054);
                                        bool v1057 = (v1056 == v1054);
                                        float v1058 = (v1057 ? v1054 : v1055);
                                        float _t57 = v1055;
                                        float _t58 = v1058;
                                        float _t59 = v1052;
                                        float _t60 = v1056;
                                        v1060 = _t57;
                                        v1061 = _t58;
                                        v1062 = _t59;
                                        v1063 = _t60;
                                    }
                                    else
                                    {
                                        float _t61 = v1026;
                                        float _t62 = v1027;
                                        float _t63 = v1028;
                                        float _t64 = v1029;
                                        v1060 = _t61;
                                        v1061 = _t62;
                                        v1062 = _t63;
                                        v1063 = _t64;
                                    }
                                    if (v1031)
                                    {
                                        v1152 = v1061;
                                    }
                                    else
                                    {
                                        float v1065 = (asfloat(0x80000000u) - v1062);
                                        float v1066 = (v1063 * v1065);
                                        bool v1067 = (v1063 == 0.0f);
                                        bool v1068 = (v1065 == 0.0f);
                                        bool v1069 = (v1067 || v1068);
                                        float v1070 = (v1069 ? 0.0f : v1066);
                                        float v1071 = sqrt(v1065);
                                        v1072 = (v1071 * 2.0f);
                                        float v1073 = rsqrt(v1070);
                                        float v1074 = (v1061 * v1073);
                                        bool v1075 = (v1061 == 0.0f);
                                        bool v1076 = (v1073 == 0.0f);
                                        bool v1077 = (v1075 || v1076);
                                        float v1078 = (v1077 ? 0.0f : v1074);
                                        float v1079 = abs(v1078);
                                        float v1080 = mad(v1079, -0.0187292993f, 0.0742610022f);
                                        float v1081 = (1.0f - v1079);
                                        bool v1082 = (!(0.0f <= v1078));
                                        float v1083 = mad(v1079, v1080, -0.212114394f);
                                        float v1084 = sqrt(v1081);
                                        float v1085 = mad(v1079, v1083, 1.57072878f);
                                        float v1086 = (v1084 * v1085);
                                        float v1087 = (asfloat(0x80000000u) - v1084);
                                        float v1088 = mad(v1087, v1085, 3.14159274f);
                                        v1089 = (v1082 ? v1088 : v1086);
                                        float v1090 = (0.0530516468f * v1089);
                                        bool v1091 = (v1089 == 0.0f);
                                        float v1092 = (v1091 ? 0.0f : v1090);
                                        float v1093 = trunc(v1092);
                                        float v1094 = (asfloat(0x80000000u) - v1093);
                                        float v1095 = mad(0.0530516468f, v1089, v1094);
                                        float v1096 = round(v1095);
                                        float v1097 = (v1095 - v1096);
                                        bool v1098 = (v1095 == 0.0f);
                                        float v1099 = (v1098 ? v1095 : v1097);
                                        float v1100 = (v1099 * 6.28318548f);
                                        float v1101 = cos(v1100);
                                        float v1102 = abs(v1099);
                                        bool v1103 = (v1102 == 0.25f);
                                        float v1104 = (v1103 ? 0.0f : v1101);
                                        v1105 = (asfloat(0x80000000u) - v1060);
                                        v1106 = mad(v1072, v1104, v1105);
                                        float v1107 = saturate(v1106);
                                        bool v1108 = (v1107 != v1106);
                                        if (v1108)
                                        {
                                            float v1111 = (6.28318548f + v1089);
                                            float v1112 = (0.0530516468f * v1111);
                                            bool v1113 = (v1111 == 0.0f);
                                            float v1114 = (v1113 ? 0.0f : v1112);
                                            float v1115 = trunc(v1114);
                                            float v1116 = (asfloat(0x80000000u) - v1115);
                                            float v1117 = mad(0.0530516468f, v1111, v1116);
                                            float v1118 = round(v1117);
                                            float v1119 = (v1117 - v1118);
                                            bool v1120 = (v1117 == 0.0f);
                                            float v1121 = (v1120 ? v1117 : v1119);
                                            float v1122 = (v1121 * 6.28318548f);
                                            float v1123 = cos(v1122);
                                            float v1124 = abs(v1121);
                                            bool v1125 = (v1124 == 0.25f);
                                            float v1126 = (v1125 ? 0.0f : v1123);
                                            v1127 = mad(v1126, v1072, v1105);
                                            float v1128 = saturate(v1127);
                                            bool v1129 = (v1128 != v1127);
                                            if (v1129)
                                            {
                                                float v1132 = (12.566371f + v1089);
                                                float v1133 = (0.0530516468f * v1132);
                                                bool v1134 = (v1132 == 0.0f);
                                                float v1135 = (v1134 ? 0.0f : v1133);
                                                float v1136 = trunc(v1135);
                                                float v1137 = (asfloat(0x80000000u) - v1136);
                                                float v1138 = mad(0.0530516468f, v1132, v1137);
                                                float v1139 = round(v1138);
                                                float v1140 = (v1138 - v1139);
                                                bool v1141 = (v1138 == 0.0f);
                                                float v1142 = (v1141 ? v1138 : v1140);
                                                float v1143 = (v1142 * 6.28318548f);
                                                float v1144 = cos(v1143);
                                                float v1145 = abs(v1142);
                                                bool v1146 = (v1145 == 0.25f);
                                                float v1147 = (v1146 ? 0.0f : v1144);
                                                float v1148 = mad(v1147, v1072, v1105);
                                                v1152 = v1148;
                                            }
                                            else
                                            {
                                                v1152 = v1127;
                                            }
                                        }
                                        else
                                        {
                                            v1152 = v1106;
                                        }
                                    }
                                }
                            }
                            else
                            {
                                v1152 = 0.0f;
                            }
                        }
                        else
                        {
                            float v887 = abs(v878);
                            bool v888 = (9.99999975e-06f <= v887);
                            if (v888)
                            {
                                float v901 = (-4.0f * v878);
                                float v902 = (1.0f / v878);
                                float v903 = (v902 * 0.5f);
                                float v904 = (v901 * v868);
                                bool v905 = (v901 == 0.0f);
                                bool v906 = (v905 || v885);
                                float v907 = (v906 ? 0.0f : v904);
                                float v908 = mad(v883, v883, v907);
                                float v909 = sqrt(v908);
                                float v910 = (v909 - v883);
                                float v911 = (v910 * v903);
                                bool v912 = (v910 == 0.0f);
                                bool v913 = (v903 == 0.0f);
                                bool v914 = (v912 || v913);
                                float v915 = (v914 ? 0.0f : v911);
                                float v916 = saturate(v915);
                                bool v917 = (v916 != v915);
                                float v918 = (asfloat(0x80000000u) - v883);
                                float v919 = (v918 - v909);
                                float v920 = (v919 * v903);
                                bool v921 = (v919 == 0.0f);
                                bool v922 = (v921 || v913);
                                float v923 = (v922 ? 0.0f : v920);
                                float v924 = (v917 ? v923 : v909);
                                float v925 = saturate(v923);
                                float v926 = (v917 ? v925 : v915);
                                bool v927 = (v925 == v923);
                                bool v928 = (v927 && v917);
                                float _t65 = v924;
                                float _t66 = v926;
                                bool _t67 = v917;
                                bool _t68 = v928;
                                v930 = _t65;
                                v931 = _t66;
                                v932 = _t67;
                                v933 = _t68;
                            }
                            else
                            {
                                float v890 = (1.0f / v883);
                                float v891 = abs(v883);
                                bool v892 = (9.99999975e-06f <= v891);
                                float v893 = (asfloat(0x80000000u) - v868);
                                float v894 = (v893 * v890);
                                bool v895 = (v893 == 0.0f);
                                bool v896 = (v890 == 0.0f);
                                bool v897 = (v895 || v896);
                                float v898 = (v897 ? 0.0f : v894);
                                float _t69 = v898;
                                float _t70 = v890;
                                bool _t71 = true;
                                bool _t72 = v892;
                                v930 = _t69;
                                v931 = _t70;
                                v932 = _t71;
                                v933 = _t72;
                            }
                            float v934 = (v933 ? v930 : -1.0f);
                            float v935 = (v932 ? v934 : v931);
                            v1152 = v935;
                        }
                    }
                    else
                    {
                        v1152 = 1.0f;
                    }
                }
                else
                {
                    v1152 = 0.0f;
                }
                uint v1156 = (v66 + 80u);
                float4 _cl5 = asfloat(h_ByteAddressBuffer(v56).Load4(v1156));
                float v1158 = _cl5.x;
                float v1165 = _cl5.y;
                float v1172 = _cl5.z;
                float v1179 = _cl5.w;
                float v1181 = (1.0f - v1152);
                float v1182 = (3.0f * v1152);
                bool v1183 = (v1152 == 0.0f);
                float v1184 = (v1183 ? 0.0f : v1182);
                float v1185 = (v1152 * v1152);
                float v1186 = (3.0f * v1181);
                bool v1187 = (v1181 == 0.0f);
                float v1188 = (v1187 ? 0.0f : v1186);
                float v1189 = (v1172 * v1188);
                bool v1190 = (v1172 == 0.0f);
                bool v1191 = (v1188 == 0.0f);
                bool v1192 = (v1190 || v1191);
                float v1193 = (v1192 ? 0.0f : v1189);
                float v1194 = (v1165 * v1184);
                bool v1195 = (v1165 == 0.0f);
                bool v1196 = (v1184 == 0.0f);
                bool v1197 = (v1195 || v1196);
                float v1198 = (v1197 ? 0.0f : v1194);
                float v1199 = mad(v1179, v1152, v1193);
                float v1200 = (v1181 * v1181);
                float v1201 = mad(v1158, v1181, v1198);
                float v1202 = (v1185 * v1199);
                bool v1203 = (v1185 == 0.0f);
                bool v1204 = (v1199 == 0.0f);
                bool v1205 = (v1203 || v1204);
                float v1206 = (v1205 ? 0.0f : v1202);
                float v1207 = mad(v1200, v1201, v1206);
                v1211 = v1207;
            }
        }
        uint v1212 = (v8 + 32u);
        uint v1213 = (v1212 >> 5u);
        uint v1214 = (v1213 << 2u);
        uint v1215 = v1214;
        float4 v1216 = float4(asfloat(sr252.Load(v1215)), 0.0f, 0.0f, 0.0f);
        float v1217 = v1216.x;
        uint v1219 = asuint(v1217);
        uint v1220 = min(v1219, NULL_SLOT);
        h_RWTexture1D_float4(v1220)[v10] = float4(v1211, v1211, v1211, v1211);
    }
    return;
}
