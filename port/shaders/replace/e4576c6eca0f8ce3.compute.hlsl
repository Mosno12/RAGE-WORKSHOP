// larp-dxc: -Gis
// Lifted lossless optimization of e4576c6eca0f8ce3.compute (Batch 2 new (+6.2..+79.6% vs Tier 3, +95.6% vs T1)).
// Verified mathematically & visually faithful on RTX 5060 (Blackwell, SM 6.6) against Tier 3 larp-shader.
#include "view_heap_layout.hlsli"

cbuffer UserData : register(b0, space0) { uint4 ud[2]; };
ByteAddressBuffer sr252 : register(t252, space1);

ByteAddressBuffer h_ByteAddressBuffer(uint i) { ByteAddressBuffer r = ResourceDescriptorHeap[i]; return r; }
RWBuffer<uint4> h_RWBuffer_uint4(uint i) { RWBuffer<uint4> r = ResourceDescriptorHeap[i]; return r; }

groupshared uint g_lds[1025];

[WaveSize(32)]
[numthreads(64, 1, 1)]
void main(uint3 _gid : SV_GroupID, uint3 _gtid : SV_GroupThreadID, uint _gidx : SV_GroupIndex)
{
    // Hoisted invariant table/shift loads
    uint h_t252_0 = sr252.Load(min((((ud[1].x + 64u) >> 5u) << 2u), 2147483584u));
    uint v152 = 0u;
    uint v153 = 0u;
    uint v154 = 0u;
    uint v155 = 0u;
    uint v156 = 0u;
    uint v157 = 0u;
    uint v158 = 0u;
    uint v159 = 0u;
    uint v160 = 0u;
    uint v161 = 0u;
    uint v162 = 0u;
    uint v163 = 0u;
    uint v164 = 0u;
    uint v165 = 0u;
    uint v166 = 0u;
    uint v167 = 0u;
    uint v168 = 0u;
    uint v169 = 0u;
    uint v170 = 0u;
    uint v171 = 0u;
    uint v172 = 0u;
    uint v173 = 0u;
    uint v209 = 0u;
    uint v210 = 0u;
    uint v211 = 0u;
    uint v212 = 0u;
    uint v235 = 0u;
    uint v236 = 0u;
    uint v237 = 0u;
    uint v255 = 0u;
    uint v256 = 0u;
    uint v269 = 0u;
    uint v272 = 0u;
    uint v273 = 0u;
    uint v276 = 0u;
    uint v277 = 0u;
    uint v278 = 0u;
    uint v282 = 0u;
    uint v283 = 0u;
    uint v284 = 0u;
    uint v285 = 0u;
    uint v326 = 0u;
    uint v327 = 0u;
    uint v328 = 0u;
    uint v329 = 0u;
    uint v352 = 0u;
    uint v353 = 0u;
    uint v354 = 0u;
    uint v372 = 0u;
    uint v373 = 0u;
    uint v386 = 0u;
    uint v389 = 0u;
    uint v390 = 0u;
    uint v393 = 0u;
    uint v394 = 0u;
    uint v395 = 0u;
    uint v399 = 0u;
    uint v400 = 0u;
    uint v401 = 0u;
    uint v402 = 0u;
    uint v443 = 0u;
    uint v444 = 0u;
    uint v445 = 0u;
    uint v446 = 0u;
    uint v469 = 0u;
    uint v470 = 0u;
    uint v471 = 0u;
    uint v489 = 0u;
    uint v490 = 0u;
    uint v503 = 0u;
    uint v506 = 0u;
    uint v507 = 0u;
    uint v510 = 0u;
    uint v511 = 0u;
    uint v512 = 0u;
    uint v516 = 0u;
    uint v517 = 0u;
    uint v518 = 0u;
    uint v519 = 0u;
    uint v560 = 0u;
    uint v561 = 0u;
    uint v562 = 0u;
    uint v563 = 0u;
    uint v564 = 0u;
    uint v587 = 0u;
    uint v588 = 0u;
    uint v589 = 0u;
    uint v590 = 0u;
    uint v608 = 0u;
    uint v609 = 0u;
    uint v610 = 0u;
    uint v623 = 0u;
    uint v626 = 0u;
    uint v627 = 0u;
    uint v630 = 0u;
    uint v631 = 0u;
    uint v632 = 0u;
    uint v636 = 0u;
    uint v637 = 0u;
    uint v638 = 0u;
    uint v639 = 0u;
    uint v677 = 0u;
    uint v678 = 0u;
    uint v679 = 0u;
    uint v680 = 0u;
    uint v719 = 0u;
    uint v720 = 0u;
    uint v721 = 0u;
    uint v722 = 0u;
    uint v762 = 0u;
    uint v763 = 0u;
    uint v764 = 0u;
    uint v765 = 0u;
    uint v804 = 0u;
    uint v805 = 0u;
    uint v806 = 0u;
    uint v807 = 0u;
    uint v817 = 0u;
    uint v818 = 0u;
    uint v819 = 0u;
    uint v820 = 0u;
    uint v821 = 0u;
    uint v822 = 0u;
    uint v823 = 0u;
    uint v824 = 0u;
    uint v825 = 0u;
    uint v826 = 0u;
    uint v827 = 0u;
    uint v828 = 0u;
    uint v829 = 0u;
    uint v830 = 0u;
    uint v831 = 0u;
    uint v832 = 0u;
    uint v833 = 0u;
    uint v834 = 0u;
    uint v835 = 0u;
    uint v836 = 0u;
    uint v837 = 0u;
    uint v10683 = 0u;
    uint v10684 = 0u;
    uint v10685 = 0u;
    uint v10686 = 0u;
    uint v10687 = 0u;
    uint v10688 = 0u;
    uint v10689 = 0u;
    uint v10690 = 0u;
    uint v10691 = 0u;
    uint v10692 = 0u;
    uint v10693 = 0u;
    uint v10694 = 0u;
    uint v10695 = 0u;
    uint v10696 = 0u;
    uint v10697 = 0u;
    uint v10698 = 0u;
    uint v10699 = 0u;
    uint v10700 = 0u;
    uint v6 = 0u;
    uint v25 = 0u;
    uint v26 = 0u;
    uint v1 = 0u;
    uint v4 = 0u;
    uint v2 = 0u;
    uint v34 = 0u;
    uint v37 = 0u;
    uint v40 = 0u;
    uint v10 = 0u;
    uint v62 = 0u;
    uint v50 = 0u;
    bool v86 = false;
    uint v174 = 0u;
    uint v81 = 0u;
    uint v92 = 0u;
    uint v180 = 0u;
    uint v101 = 0u;
    bool v183 = false;
    bool v214 = false;
    bool v239 = false;
    uint v102 = 0u;
    uint v105 = 0u;
    bool v176 = false;
    bool v79 = false;
    uint v80 = 0u;
    uint v297 = 0u;
    bool v300 = false;
    bool v331 = false;
    bool v356 = false;
    uint v107 = 0u;
    uint v110 = 0u;
    bool v84 = false;
    uint v82 = 0u;
    uint v414 = 0u;
    bool v417 = false;
    bool v448 = false;
    bool v473 = false;
    uint v112 = 0u;
    uint v115 = 0u;
    bool v85 = false;
    uint v83 = 0u;
    uint v531 = 0u;
    bool v534 = false;
    bool v566 = false;
    bool v592 = false;
    uint v175 = 0u;
    uint v117 = 0u;
    uint v120 = 0u;
    bool v91 = false;
    uint v70 = 0u;
    uint v93 = 0u;
    uint v130 = 0u;
    uint v131 = 0u;
    uint v134 = 0u;
    uint v681 = 0u;
    uint v136 = 0u;
    uint v139 = 0u;
    uint v723 = 0u;
    uint v141 = 0u;
    uint v144 = 0u;
    uint v766 = 0u;
    uint v146 = 0u;
    uint v149 = 0u;
    uint v59 = 0u;
    uint v63 = 0u;
    uint v64 = 0u;
    uint v65 = 0u;
    uint v47 = 0u;
    uint v10712 = 0u;
    uint v10713 = 0u;
    uint v10723 = 0u;
    uint v10786 = 0u;
    bool v10702 = false;
    uint v10964 = 0u;
    uint v10977 = 0u;
    uint v10986 = 0u;
    uint v11102 = 0u;
    uint v11228 = 0u;
    uint v11239 = 0u;
    uint v11240 = 0u;
    uint v11250 = 0u;
    uint v11316 = 0u;
    uint v11502 = 0u;
    uint v11515 = 0u;
    uint v11524 = 0u;
    uint v44 = 0u;
    uint v10667 = 0u;
    uint v10382 = 0u;
    uint v10187 = 0u;
    uint v9808 = 0u;
    uint v9513 = 0u;
    uint v9226 = 0u;
    uint v8939 = 0u;
    uint v8840 = 0u;
    uint v8511 = 0u;
    uint v8024 = 0u;
    uint v7737 = 0u;
    uint v7450 = 0u;
    uint v6798 = 0u;
    uint v7155 = 0u;
    uint v6860 = 0u;
    uint v6701 = 0u;
    uint v1902 = 0u;
    uint v3007 = 0u;
    uint v4609 = 0u;
    uint v3397 = 0u;
    uint v179 = 0u;
    uint v182 = 0u;
    uint v296 = 0u;
    uint v299 = 0u;
    uint v413 = 0u;
    uint v416 = 0u;
    uint v530 = 0u;
    uint v533 = 0u;
    uint v61 = 0u;
    v1 = _gid.x;
    v2 = _gid.y;
    uint v3 = _gidx;
    v4 = (v3 & 7u);
    uint v5 = (v3 >> 3u);
    v6 = (v5 & 7u);
    v10 = ud[1].x;
    uint v11 = (v10 + 96u);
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
    uint v29 = (v25 + 16u);
    uint v30 = min(v29, 2147483584u);
    float4 v31 = asfloat(h_ByteAddressBuffer(v26).Load4(v30));
    float v32 = v31.x;
    v34 = asuint(v32);
    float v35 = v31.y;
    v37 = asuint(v35);
    float v38 = v31.z;
    v40 = asuint(v38);
    float v41 = v31.w;
    uint v43 = asuint(v41);
    v44 = (v43 << 8u);
    uint v45 = (v44 + 256u);
    bool v46 = (v45 < v37);
    v47 = (v46 ? v45 : v37);
    bool v48 = (v44 >= v47);
    if (v48)
    {
        uint v10676 = (v6 << 2u);
        uint v10677 = (v4 << 2u);
        uint v10678 = (v1 << 5u);
        uint v10679 = (v10678 + v10676);
        uint v10680 = (v2 << 5u);
        uint v10681 = (v10680 + v10677);
        uint _t1 = v10681;
        uint _t2 = v10679;
        uint _t3 = 0u;
        uint _t4 = 0u;
        uint _t5 = 0u;
        uint _t6 = 0u;
        uint _t7 = 0u;
        uint _t8 = 0u;
        uint _t9 = 0u;
        uint _t10 = 0u;
        uint _t11 = 0u;
        uint _t12 = 0u;
        uint _t13 = 0u;
        uint _t14 = 0u;
        uint _t15 = 0u;
        uint _t16 = 0u;
        uint _t17 = 0u;
        uint _t18 = 0u;
        v10683 = _t1;
        v10684 = _t2;
        v10685 = _t3;
        v10686 = _t4;
        v10687 = _t5;
        v10688 = _t6;
        v10689 = _t7;
        v10690 = _t8;
        v10691 = _t9;
        v10692 = _t10;
        v10693 = _t11;
        v10694 = _t12;
        v10695 = _t13;
        v10696 = _t14;
        v10697 = _t15;
        v10698 = _t16;
        v10699 = _t17;
        v10700 = _t18;
    }
    else
    {
        v50 = (v6 << 2u);
        uint v51 = min(v25, 2147483584u);
        float4 v52 = asfloat(h_ByteAddressBuffer(v26).Load4(v51));
        float v53 = v52.y;
        uint v55 = asuint(v53);
        float v56 = v52.z;
        uint v58 = asuint(v56);
        v59 = (v6 << 5u);
        uint v60 = (v1 << 5u);
        v61 = (v60 + v50);
        v62 = (v4 << 2u);
        v63 = (8u | v59);
        v64 = (16u | v59);
        v65 = (24u | v59);
        uint v66 = (1u | v61);
        uint v67 = (2u | v61);
        uint v68 = (3u | v61);
        uint v69 = (v2 << 5u);
        v70 = (v69 + v62);
        uint v71 = (v4 + v59);
        uint v72 = (v71 << 3u);
        uint v73 = (v4 + v63);
        uint v74 = (v73 << 3u);
        uint v75 = (v4 + v64);
        uint v76 = (v75 << 3u);
        uint v77 = (v4 + v65);
        uint v78 = (v77 << 3u);
        v79 = (v34 <= v66);
        v80 = (v37 * v66);
        v81 = (v37 * v61);
        v82 = (v37 * v67);
        v83 = (v37 * v68);
        v84 = (v34 <= v67);
        v85 = (v34 <= v68);
        v86 = (v34 <= v61);
        uint v87 = (2048u + v72);
        uint v88 = (2048u + v74);
        uint v89 = (2048u + v76);
        uint v90 = (2048u + v78);
        v91 = (v40 <= v70);
        v92 = (v55 << 3u);
        v93 = (v58 << 3u);
        uint v94 = (v10 >> 5u);
        uint v95 = (v94 << 2u);
        uint v96 = v95;
        float4 v97 = float4(asfloat(sr252.Load(v96)), 0.0f, 0.0f, 0.0f);
        float v98 = v97.x;
        uint v100 = asuint(v98);
        v101 = min(v100, NULL_SLOT);
        v102 = (v87 >> 2u);
        uint v104 = (v72 + 2052u);
        v105 = (v104 >> 2u);
        v107 = (v88 >> 2u);
        uint v109 = (v74 + 2052u);
        v110 = (v109 >> 2u);
        v112 = (v89 >> 2u);
        uint v114 = (v76 + 2052u);
        v115 = (v114 >> 2u);
        v117 = (v90 >> 2u);
        uint v119 = (v78 + 2052u);
        v120 = (v119 >> 2u);
        uint v122 = (v10 + 32u);
        uint v123 = (v122 >> 5u);
        uint v124 = (v123 << 2u);
        uint v125 = v124;
        float4 v126 = float4(asfloat(sr252.Load(v125)), 0.0f, 0.0f, 0.0f);
        float v127 = v126.x;
        uint v129 = asuint(v127);
        v130 = min(v129, NULL_SLOT);
        v131 = (v72 >> 2u);
        uint v133 = (v72 + 4u);
        v134 = (v133 >> 2u);
        v136 = (v74 >> 2u);
        uint v138 = (v74 + 4u);
        v139 = (v138 >> 2u);
        v141 = (v76 >> 2u);
        uint v143 = (v76 + 4u);
        v144 = (v143 >> 2u);
        v146 = (v78 >> 2u);
        uint v148 = (v78 + 4u);
        v149 = (v148 >> 2u);
        uint _t19 = 0u;
        uint _t20 = v44;
        uint _t21 = 0u;
        uint _t22 = 0u;
        uint _t23 = 0u;
        uint _t24 = 0u;
        uint _t25 = 0u;
        uint _t26 = 0u;
        uint _t27 = 0u;
        uint _t28 = 0u;
        uint _t29 = 0u;
        uint _t30 = 0u;
        uint _t31 = 0u;
        uint _t32 = 0u;
        uint _t33 = 0u;
        uint _t34 = 0u;
        uint _t35 = 0u;
        uint _t36 = 0u;
        uint _t37 = 0u;
        uint _t38 = 0u;
        uint _t39 = 0u;
        uint _t40 = 0u;
        v152 = _t19;
        v153 = _t20;
        v154 = _t21;
        v155 = _t22;
        v156 = _t23;
        v157 = _t24;
        v158 = _t25;
        v159 = _t26;
        v160 = _t27;
        v161 = _t28;
        v162 = _t29;
        v163 = _t30;
        v164 = _t31;
        v165 = _t32;
        v166 = _t33;
        v167 = _t34;
        v168 = _t35;
        v169 = _t36;
        v170 = _t37;
        v171 = _t38;
        v172 = _t39;
        v173 = _t40;
        for (;;)
        {
            uint _t41 = 151u;
            v174 = (v153 + v62);
            v175 = (v153 + v50);
            v176 = (v37 <= v174);
            bool v177 = (v176 || v86);
            if (v177) {
                _t41 = 280u;
            } else {
                _t41 = 178u;
            }
            if (_t41 == 178u)
            {
                v179 = (v37 - v174);
                v180 = (v174 + v81);
                bool v181 = (4u < v179);
                v182 = (v181 ? 4u : v179);
                v183 = (4u == v182);
                if (v183) {
                    _t41 = 185u;
                } else {
                    _t41 = 184u;
                }
            }
            if (_t41 == 184u)
            {
                uint _t42 = v179;
                uint _t43 = v180;
                uint _t44 = v182;
                uint _t45 = 0u;
                v209 = _t42;
                v210 = _t43;
                v211 = _t44;
                v212 = _t45;
                _t41 = 208u;
            }
            if (_t41 == 185u)
            {
                uint v186 = (v92 + v180);
                uint v187 = (1u | v186);
                uint v188 = (2u | v186);
                uint v191 = min(v186, 134217727u);
                uint4 v192 = h_RWBuffer_uint4(v101).Load(int(v191));
                uint v193 = v192.x;
                uint v194 = (v193 & 65535u);
                uint v195 = (3u | v186);
                uint v196 = min(v187, 134217727u);
                uint4 v197 = h_RWBuffer_uint4(v101).Load(int(v196));
                uint v198 = v197.x;
                uint v199 = (v198 & 65535u);
                uint v200 = min(v188, 134217727u);
                uint4 v201 = h_RWBuffer_uint4(v101).Load(int(v200));
                uint v202 = v201.x;
                uint v203 = (v202 & 65535u);
                uint v204 = min(v195, 134217727u);
                uint4 v205 = h_RWBuffer_uint4(v101).Load(int(v204));
                uint v206 = v205.x;
                uint v207 = (v206 & 65535u);
                uint _t46 = v194;
                uint _t47 = v199;
                uint _t48 = v203;
                uint _t49 = v207;
                v209 = _t46;
                v210 = _t47;
                v211 = _t48;
                v212 = _t49;
                _t41 = 208u;
            }
            if (_t41 == 208u)
            {
                if (v183) {
                    _t41 = 279u;
                } else {
                    _t41 = 213u;
                }
            }
            if (_t41 == 213u)
            {
                v214 = (3u == v211);
                if (v214) {
                    _t41 = 216u;
                } else {
                    _t41 = 215u;
                }
            }
            if (_t41 == 215u)
            {
                uint _t50 = v209;
                uint _t51 = v210;
                uint _t52 = v211;
                v235 = _t50;
                v236 = _t51;
                v237 = _t52;
                _t41 = 234u;
            }
            if (_t41 == 216u)
            {
                uint v217 = (v92 + v210);
                uint v218 = (1u | v217);
                uint v221 = min(v217, 134217727u);
                uint4 v222 = h_RWBuffer_uint4(v101).Load(int(v221));
                uint v223 = v222.x;
                uint v224 = (v223 & 65535u);
                uint v225 = (2u | v217);
                uint v226 = min(v218, 134217727u);
                uint4 v227 = h_RWBuffer_uint4(v101).Load(int(v226));
                uint v228 = v227.x;
                uint v229 = (v228 & 65535u);
                uint v230 = min(v225, 134217727u);
                uint4 v231 = h_RWBuffer_uint4(v101).Load(int(v230));
                uint v232 = v231.x;
                uint v233 = (v232 & 65535u);
                uint _t53 = v224;
                uint _t54 = v229;
                uint _t55 = v233;
                v235 = _t53;
                v236 = _t54;
                v237 = _t55;
                _t41 = 234u;
            }
            if (_t41 == 234u)
            {
                if (v214) {
                    _t41 = 274u;
                } else {
                    _t41 = 238u;
                }
            }
            if (_t41 == 238u)
            {
                v239 = (2u == v237);
                if (v239) {
                    _t41 = 241u;
                } else {
                    _t41 = 240u;
                }
            }
            if (_t41 == 240u)
            {
                uint _t56 = v235;
                uint _t57 = v236;
                v255 = _t56;
                v256 = _t57;
                _t41 = 254u;
            }
            if (_t41 == 241u)
            {
                uint v242 = (v92 + v236);
                uint v245 = min(v242, 134217727u);
                uint4 v246 = h_RWBuffer_uint4(v101).Load(int(v245));
                uint v247 = v246.x;
                uint v248 = (v247 & 65535u);
                uint v249 = (1u | v242);
                uint v250 = min(v249, 134217727u);
                uint4 v251 = h_RWBuffer_uint4(v101).Load(int(v250));
                uint v252 = v251.x;
                uint v253 = (v252 & 65535u);
                uint _t58 = v248;
                uint _t59 = v253;
                v255 = _t58;
                v256 = _t59;
                _t41 = 254u;
            }
            if (_t41 == 254u)
            {
                if (v239) {
                    _t41 = 270u;
                } else {
                    _t41 = 257u;
                }
            }
            if (_t41 == 257u)
            {
                bool v258 = (1u == v237);
                if (v258) {
                    _t41 = 260u;
                } else {
                    _t41 = 259u;
                }
            }
            if (_t41 == 259u)
            {
                v269 = 0u;
                _t41 = 268u;
            }
            if (_t41 == 260u)
            {
                uint v261 = (v92 + v256);
                uint v264 = min(v261, 134217727u);
                uint4 v265 = h_RWBuffer_uint4(v101).Load(int(v264));
                uint v266 = v265.x;
                uint v267 = (v266 & 65535u);
                v269 = v267;
                _t41 = 268u;
            }
            if (_t41 == 268u)
            {
                uint _t60 = v269;
                uint _t61 = 0u;
                v272 = _t60;
                v273 = _t61;
                _t41 = 271u;
            }
            if (_t41 == 270u)
            {
                uint _t62 = v255;
                uint _t63 = v256;
                v272 = _t62;
                v273 = _t63;
                _t41 = 271u;
            }
            if (_t41 == 271u)
            {
                uint _t64 = v272;
                uint _t65 = v273;
                uint _t66 = 0u;
                v276 = _t64;
                v277 = _t65;
                v278 = _t66;
                _t41 = 275u;
            }
            if (_t41 == 274u)
            {
                uint _t67 = v235;
                uint _t68 = v236;
                uint _t69 = v237;
                v276 = _t67;
                v277 = _t68;
                v278 = _t69;
                _t41 = 275u;
            }
            if (_t41 == 275u)
            {
                uint _t70 = v276;
                uint _t71 = v277;
                uint _t72 = v278;
                uint _t73 = 0u;
                v282 = _t70;
                v283 = _t71;
                v284 = _t72;
                v285 = _t73;
                _t41 = 281u;
            }
            if (_t41 == 279u)
            {
                uint _t74 = v209;
                uint _t75 = v210;
                uint _t76 = v211;
                uint _t77 = v212;
                v282 = _t74;
                v283 = _t75;
                v284 = _t76;
                v285 = _t77;
                _t41 = 281u;
            }
            if (_t41 == 280u)
            {
                uint _t78 = 0u;
                uint _t79 = 0u;
                uint _t80 = 0u;
                uint _t81 = 0u;
                v282 = _t78;
                v283 = _t79;
                v284 = _t80;
                v285 = _t81;
                _t41 = 281u;
            }
            if (_t41 == 281u)
            {
                uint v286 = (v282 & 65535u);
                uint v287 = (v283 & 65535u);
                uint v288 = (v287 << 16u);
                uint v289 = (v286 | v288);
                uint v290 = (v284 & 65535u);
                uint v291 = (v285 & 65535u);
                uint v292 = (v291 << 16u);
                uint v293 = (v290 | v292);
                GroupMemoryBarrierWithGroupSync();
                g_lds[v102] = v289;
                g_lds[v105] = v293;
                bool v294 = (v176 || v79);
                if (v294) {
                    _t41 = 397u;
                } else {
                    _t41 = 295u;
                }
            }
            if (_t41 == 295u)
            {
                v296 = (v37 - v174);
                v297 = (v174 + v80);
                bool v298 = (4u < v296);
                v299 = (v298 ? 4u : v296);
                v300 = (4u == v299);
                if (v300) {
                    _t41 = 302u;
                } else {
                    _t41 = 301u;
                }
            }
            if (_t41 == 301u)
            {
                uint _t82 = v296;
                uint _t83 = v297;
                uint _t84 = v299;
                uint _t85 = 0u;
                v326 = _t82;
                v327 = _t83;
                v328 = _t84;
                v329 = _t85;
                _t41 = 325u;
            }
            if (_t41 == 302u)
            {
                uint v303 = (v92 + v297);
                uint v304 = (1u + v303);
                uint v305 = (2u + v303);
                uint v308 = min(v303, 134217727u);
                uint4 v309 = h_RWBuffer_uint4(v101).Load(int(v308));
                uint v310 = v309.x;
                uint v311 = (v310 & 65535u);
                uint v312 = (3u + v303);
                uint v313 = min(v304, 134217727u);
                uint4 v314 = h_RWBuffer_uint4(v101).Load(int(v313));
                uint v315 = v314.x;
                uint v316 = (v315 & 65535u);
                uint v317 = min(v305, 134217727u);
                uint4 v318 = h_RWBuffer_uint4(v101).Load(int(v317));
                uint v319 = v318.x;
                uint v320 = (v319 & 65535u);
                uint v321 = min(v312, 134217727u);
                uint4 v322 = h_RWBuffer_uint4(v101).Load(int(v321));
                uint v323 = v322.x;
                uint v324 = (v323 & 65535u);
                uint _t86 = v311;
                uint _t87 = v316;
                uint _t88 = v320;
                uint _t89 = v324;
                v326 = _t86;
                v327 = _t87;
                v328 = _t88;
                v329 = _t89;
                _t41 = 325u;
            }
            if (_t41 == 325u)
            {
                if (v300) {
                    _t41 = 396u;
                } else {
                    _t41 = 330u;
                }
            }
            if (_t41 == 330u)
            {
                v331 = (3u == v328);
                if (v331) {
                    _t41 = 333u;
                } else {
                    _t41 = 332u;
                }
            }
            if (_t41 == 332u)
            {
                uint _t90 = v326;
                uint _t91 = v327;
                uint _t92 = v328;
                v352 = _t90;
                v353 = _t91;
                v354 = _t92;
                _t41 = 351u;
            }
            if (_t41 == 333u)
            {
                uint v334 = (v92 + v327);
                uint v335 = (1u + v334);
                uint v338 = min(v334, 134217727u);
                uint4 v339 = h_RWBuffer_uint4(v101).Load(int(v338));
                uint v340 = v339.x;
                uint v341 = (v340 & 65535u);
                uint v342 = (2u + v334);
                uint v343 = min(v335, 134217727u);
                uint4 v344 = h_RWBuffer_uint4(v101).Load(int(v343));
                uint v345 = v344.x;
                uint v346 = (v345 & 65535u);
                uint v347 = min(v342, 134217727u);
                uint4 v348 = h_RWBuffer_uint4(v101).Load(int(v347));
                uint v349 = v348.x;
                uint v350 = (v349 & 65535u);
                uint _t93 = v341;
                uint _t94 = v346;
                uint _t95 = v350;
                v352 = _t93;
                v353 = _t94;
                v354 = _t95;
                _t41 = 351u;
            }
            if (_t41 == 351u)
            {
                if (v331) {
                    _t41 = 391u;
                } else {
                    _t41 = 355u;
                }
            }
            if (_t41 == 355u)
            {
                v356 = (2u == v354);
                if (v356) {
                    _t41 = 358u;
                } else {
                    _t41 = 357u;
                }
            }
            if (_t41 == 357u)
            {
                uint _t96 = v352;
                uint _t97 = v353;
                v372 = _t96;
                v373 = _t97;
                _t41 = 371u;
            }
            if (_t41 == 358u)
            {
                uint v359 = (v92 + v353);
                uint v362 = min(v359, 134217727u);
                uint4 v363 = h_RWBuffer_uint4(v101).Load(int(v362));
                uint v364 = v363.x;
                uint v365 = (v364 & 65535u);
                uint v366 = (1u + v359);
                uint v367 = min(v366, 134217727u);
                uint4 v368 = h_RWBuffer_uint4(v101).Load(int(v367));
                uint v369 = v368.x;
                uint v370 = (v369 & 65535u);
                uint _t98 = v365;
                uint _t99 = v370;
                v372 = _t98;
                v373 = _t99;
                _t41 = 371u;
            }
            if (_t41 == 371u)
            {
                if (v356) {
                    _t41 = 387u;
                } else {
                    _t41 = 374u;
                }
            }
            if (_t41 == 374u)
            {
                bool v375 = (1u == v354);
                if (v375) {
                    _t41 = 377u;
                } else {
                    _t41 = 376u;
                }
            }
            if (_t41 == 376u)
            {
                v386 = 0u;
                _t41 = 385u;
            }
            if (_t41 == 377u)
            {
                uint v378 = (v92 + v373);
                uint v381 = min(v378, 134217727u);
                uint4 v382 = h_RWBuffer_uint4(v101).Load(int(v381));
                uint v383 = v382.x;
                uint v384 = (v383 & 65535u);
                v386 = v384;
                _t41 = 385u;
            }
            if (_t41 == 385u)
            {
                uint _t100 = v386;
                uint _t101 = 0u;
                v389 = _t100;
                v390 = _t101;
                _t41 = 388u;
            }
            if (_t41 == 387u)
            {
                uint _t102 = v372;
                uint _t103 = v373;
                v389 = _t102;
                v390 = _t103;
                _t41 = 388u;
            }
            if (_t41 == 388u)
            {
                uint _t104 = v389;
                uint _t105 = v390;
                uint _t106 = 0u;
                v393 = _t104;
                v394 = _t105;
                v395 = _t106;
                _t41 = 392u;
            }
            if (_t41 == 391u)
            {
                uint _t107 = v352;
                uint _t108 = v353;
                uint _t109 = v354;
                v393 = _t107;
                v394 = _t108;
                v395 = _t109;
                _t41 = 392u;
            }
            if (_t41 == 392u)
            {
                uint _t110 = v393;
                uint _t111 = v394;
                uint _t112 = v395;
                uint _t113 = 0u;
                v399 = _t110;
                v400 = _t111;
                v401 = _t112;
                v402 = _t113;
                _t41 = 398u;
            }
            if (_t41 == 396u)
            {
                uint _t114 = v326;
                uint _t115 = v327;
                uint _t116 = v328;
                uint _t117 = v329;
                v399 = _t114;
                v400 = _t115;
                v401 = _t116;
                v402 = _t117;
                _t41 = 398u;
            }
            if (_t41 == 397u)
            {
                uint _t118 = 0u;
                uint _t119 = 0u;
                uint _t120 = 0u;
                uint _t121 = 0u;
                v399 = _t118;
                v400 = _t119;
                v401 = _t120;
                v402 = _t121;
                _t41 = 398u;
            }
            if (_t41 == 398u)
            {
                uint v403 = (v399 & 65535u);
                uint v404 = (v400 & 65535u);
                uint v405 = (v404 << 16u);
                uint v406 = (v403 | v405);
                uint v407 = (v401 & 65535u);
                uint v408 = (v402 & 65535u);
                uint v409 = (v408 << 16u);
                uint v410 = (v407 | v409);
                GroupMemoryBarrierWithGroupSync();
                g_lds[v107] = v406;
                g_lds[v110] = v410;
                bool v411 = (v176 || v84);
                if (v411) {
                    _t41 = 514u;
                } else {
                    _t41 = 412u;
                }
            }
            if (_t41 == 412u)
            {
                v413 = (v37 - v174);
                v414 = (v174 + v82);
                bool v415 = (4u < v413);
                v416 = (v415 ? 4u : v413);
                v417 = (4u == v416);
                if (v417) {
                    _t41 = 419u;
                } else {
                    _t41 = 418u;
                }
            }
            if (_t41 == 418u)
            {
                uint _t122 = v413;
                uint _t123 = v414;
                uint _t124 = v416;
                uint _t125 = 0u;
                v443 = _t122;
                v444 = _t123;
                v445 = _t124;
                v446 = _t125;
                _t41 = 442u;
            }
            if (_t41 == 419u)
            {
                uint v420 = (v92 + v414);
                uint v421 = (1u | v420);
                uint v422 = (2u + v420);
                uint v425 = min(v420, 134217727u);
                uint4 v426 = h_RWBuffer_uint4(v101).Load(int(v425));
                uint v427 = v426.x;
                uint v428 = (v427 & 65535u);
                uint v429 = (3u + v420);
                uint v430 = min(v421, 134217727u);
                uint4 v431 = h_RWBuffer_uint4(v101).Load(int(v430));
                uint v432 = v431.x;
                uint v433 = (v432 & 65535u);
                uint v434 = min(v422, 134217727u);
                uint4 v435 = h_RWBuffer_uint4(v101).Load(int(v434));
                uint v436 = v435.x;
                uint v437 = (v436 & 65535u);
                uint v438 = min(v429, 134217727u);
                uint4 v439 = h_RWBuffer_uint4(v101).Load(int(v438));
                uint v440 = v439.x;
                uint v441 = (v440 & 65535u);
                uint _t126 = v428;
                uint _t127 = v433;
                uint _t128 = v437;
                uint _t129 = v441;
                v443 = _t126;
                v444 = _t127;
                v445 = _t128;
                v446 = _t129;
                _t41 = 442u;
            }
            if (_t41 == 442u)
            {
                if (v417) {
                    _t41 = 513u;
                } else {
                    _t41 = 447u;
                }
            }
            if (_t41 == 447u)
            {
                v448 = (3u == v445);
                if (v448) {
                    _t41 = 450u;
                } else {
                    _t41 = 449u;
                }
            }
            if (_t41 == 449u)
            {
                uint _t130 = v443;
                uint _t131 = v444;
                uint _t132 = v445;
                v469 = _t130;
                v470 = _t131;
                v471 = _t132;
                _t41 = 468u;
            }
            if (_t41 == 450u)
            {
                uint v451 = (v92 + v444);
                uint v452 = (1u | v451);
                uint v455 = min(v451, 134217727u);
                uint4 v456 = h_RWBuffer_uint4(v101).Load(int(v455));
                uint v457 = v456.x;
                uint v458 = (v457 & 65535u);
                uint v459 = (2u + v451);
                uint v460 = min(v452, 134217727u);
                uint4 v461 = h_RWBuffer_uint4(v101).Load(int(v460));
                uint v462 = v461.x;
                uint v463 = (v462 & 65535u);
                uint v464 = min(v459, 134217727u);
                uint4 v465 = h_RWBuffer_uint4(v101).Load(int(v464));
                uint v466 = v465.x;
                uint v467 = (v466 & 65535u);
                uint _t133 = v458;
                uint _t134 = v463;
                uint _t135 = v467;
                v469 = _t133;
                v470 = _t134;
                v471 = _t135;
                _t41 = 468u;
            }
            if (_t41 == 468u)
            {
                if (v448) {
                    _t41 = 508u;
                } else {
                    _t41 = 472u;
                }
            }
            if (_t41 == 472u)
            {
                v473 = (2u == v471);
                if (v473) {
                    _t41 = 475u;
                } else {
                    _t41 = 474u;
                }
            }
            if (_t41 == 474u)
            {
                uint _t136 = v469;
                uint _t137 = v470;
                v489 = _t136;
                v490 = _t137;
                _t41 = 488u;
            }
            if (_t41 == 475u)
            {
                uint v476 = (v92 + v470);
                uint v479 = min(v476, 134217727u);
                uint4 v480 = h_RWBuffer_uint4(v101).Load(int(v479));
                uint v481 = v480.x;
                uint v482 = (v481 & 65535u);
                uint v483 = (1u | v476);
                uint v484 = min(v483, 134217727u);
                uint4 v485 = h_RWBuffer_uint4(v101).Load(int(v484));
                uint v486 = v485.x;
                uint v487 = (v486 & 65535u);
                uint _t138 = v482;
                uint _t139 = v487;
                v489 = _t138;
                v490 = _t139;
                _t41 = 488u;
            }
            if (_t41 == 488u)
            {
                if (v473) {
                    _t41 = 504u;
                } else {
                    _t41 = 491u;
                }
            }
            if (_t41 == 491u)
            {
                bool v492 = (1u == v471);
                if (v492) {
                    _t41 = 494u;
                } else {
                    _t41 = 493u;
                }
            }
            if (_t41 == 493u)
            {
                v503 = 0u;
                _t41 = 502u;
            }
            if (_t41 == 494u)
            {
                uint v495 = (v92 + v490);
                uint v498 = min(v495, 134217727u);
                uint4 v499 = h_RWBuffer_uint4(v101).Load(int(v498));
                uint v500 = v499.x;
                uint v501 = (v500 & 65535u);
                v503 = v501;
                _t41 = 502u;
            }
            if (_t41 == 502u)
            {
                uint _t140 = v503;
                uint _t141 = 0u;
                v506 = _t140;
                v507 = _t141;
                _t41 = 505u;
            }
            if (_t41 == 504u)
            {
                uint _t142 = v489;
                uint _t143 = v490;
                v506 = _t142;
                v507 = _t143;
                _t41 = 505u;
            }
            if (_t41 == 505u)
            {
                uint _t144 = v506;
                uint _t145 = v507;
                uint _t146 = 0u;
                v510 = _t144;
                v511 = _t145;
                v512 = _t146;
                _t41 = 509u;
            }
            if (_t41 == 508u)
            {
                uint _t147 = v469;
                uint _t148 = v470;
                uint _t149 = v471;
                v510 = _t147;
                v511 = _t148;
                v512 = _t149;
                _t41 = 509u;
            }
            if (_t41 == 509u)
            {
                uint _t150 = v510;
                uint _t151 = v511;
                uint _t152 = v512;
                uint _t153 = 0u;
                v516 = _t150;
                v517 = _t151;
                v518 = _t152;
                v519 = _t153;
                _t41 = 515u;
            }
            if (_t41 == 513u)
            {
                uint _t154 = v443;
                uint _t155 = v444;
                uint _t156 = v445;
                uint _t157 = v446;
                v516 = _t154;
                v517 = _t155;
                v518 = _t156;
                v519 = _t157;
                _t41 = 515u;
            }
            if (_t41 == 514u)
            {
                uint _t158 = 0u;
                uint _t159 = 0u;
                uint _t160 = 0u;
                uint _t161 = 0u;
                v516 = _t158;
                v517 = _t159;
                v518 = _t160;
                v519 = _t161;
                _t41 = 515u;
            }
            if (_t41 == 515u)
            {
                uint v520 = (v516 & 65535u);
                uint v521 = (v517 & 65535u);
                uint v522 = (v521 << 16u);
                uint v523 = (v520 | v522);
                uint v524 = (v518 & 65535u);
                uint v525 = (v519 & 65535u);
                uint v526 = (v525 << 16u);
                uint v527 = (v524 | v526);
                GroupMemoryBarrierWithGroupSync();
                g_lds[v112] = v523;
                g_lds[v115] = v527;
                bool v528 = (v176 || v85);
                if (v528) {
                    _t41 = 634u;
                } else {
                    _t41 = 529u;
                }
            }
            if (_t41 == 529u)
            {
                v530 = (v37 - v174);
                v531 = (v174 + v83);
                bool v532 = (4u < v530);
                v533 = (v532 ? 4u : v530);
                v534 = (4u == v533);
                if (v534) {
                    _t41 = 536u;
                } else {
                    _t41 = 535u;
                }
            }
            if (_t41 == 535u)
            {
                uint _t162 = v531;
                uint _t163 = v530;
                uint _t164 = v533;
                uint _t165 = 0u;
                uint _t166 = 0u;
                v560 = _t162;
                v561 = _t163;
                v562 = _t164;
                v563 = _t165;
                v564 = _t166;
                _t41 = 559u;
            }
            if (_t41 == 536u)
            {
                uint v537 = (v92 + v531);
                uint v538 = (1u + v537);
                uint v539 = (2u + v537);
                uint v542 = min(v537, 134217727u);
                uint4 v543 = h_RWBuffer_uint4(v101).Load(int(v542));
                uint v544 = v543.x;
                uint v545 = (v544 & 65535u);
                uint v546 = (3u + v537);
                uint v547 = min(v538, 134217727u);
                uint4 v548 = h_RWBuffer_uint4(v101).Load(int(v547));
                uint v549 = v548.x;
                uint v550 = (v549 & 65535u);
                uint v551 = min(v539, 134217727u);
                uint4 v552 = h_RWBuffer_uint4(v101).Load(int(v551));
                uint v553 = v552.x;
                uint v554 = (v553 & 65535u);
                uint v555 = min(v546, 134217727u);
                uint4 v556 = h_RWBuffer_uint4(v101).Load(int(v555));
                uint v557 = v556.x;
                uint v558 = (v557 & 65535u);
                uint _t167 = v546;
                uint _t168 = v545;
                uint _t169 = v550;
                uint _t170 = v554;
                uint _t171 = v558;
                v560 = _t167;
                v561 = _t168;
                v562 = _t169;
                v563 = _t170;
                v564 = _t171;
                _t41 = 559u;
            }
            if (_t41 == 559u)
            {
                if (v534) {
                    _t41 = 633u;
                } else {
                    _t41 = 565u;
                }
            }
            if (_t41 == 565u)
            {
                v566 = (3u == v562);
                if (v566) {
                    _t41 = 568u;
                } else {
                    _t41 = 567u;
                }
            }
            if (_t41 == 567u)
            {
                uint _t172 = v560;
                uint _t173 = v561;
                uint _t174 = v562;
                uint _t175 = v563;
                v587 = _t172;
                v588 = _t173;
                v589 = _t174;
                v590 = _t175;
                _t41 = 586u;
            }
            if (_t41 == 568u)
            {
                uint v569 = (v92 + v560);
                uint v570 = (1u + v569);
                uint v573 = min(v569, 134217727u);
                uint4 v574 = h_RWBuffer_uint4(v101).Load(int(v573));
                uint v575 = v574.x;
                uint v576 = (v575 & 65535u);
                uint v577 = (2u + v569);
                uint v578 = min(v570, 134217727u);
                uint4 v579 = h_RWBuffer_uint4(v101).Load(int(v578));
                uint v580 = v579.x;
                uint v581 = (v580 & 65535u);
                uint v582 = min(v577, 134217727u);
                uint4 v583 = h_RWBuffer_uint4(v101).Load(int(v582));
                uint v584 = v583.x;
                uint v585 = (v584 & 65535u);
                uint _t176 = v577;
                uint _t177 = v576;
                uint _t178 = v581;
                uint _t179 = v585;
                v587 = _t176;
                v588 = _t177;
                v589 = _t178;
                v590 = _t179;
                _t41 = 586u;
            }
            if (_t41 == 586u)
            {
                if (v566) {
                    _t41 = 628u;
                } else {
                    _t41 = 591u;
                }
            }
            if (_t41 == 591u)
            {
                v592 = (2u == v589);
                if (v592) {
                    _t41 = 594u;
                } else {
                    _t41 = 593u;
                }
            }
            if (_t41 == 593u)
            {
                uint _t180 = v587;
                uint _t181 = v588;
                uint _t182 = v589;
                v608 = _t180;
                v609 = _t181;
                v610 = _t182;
                _t41 = 607u;
            }
            if (_t41 == 594u)
            {
                uint v595 = (v92 + v587);
                uint v598 = min(v595, 134217727u);
                uint4 v599 = h_RWBuffer_uint4(v101).Load(int(v598));
                uint v600 = v599.x;
                uint v601 = (v600 & 65535u);
                uint v602 = (1u + v595);
                uint v603 = min(v602, 134217727u);
                uint4 v604 = h_RWBuffer_uint4(v101).Load(int(v603));
                uint v605 = v604.x;
                uint v606 = (v605 & 65535u);
                uint _t183 = v602;
                uint _t184 = v601;
                uint _t185 = v606;
                v608 = _t183;
                v609 = _t184;
                v610 = _t185;
                _t41 = 607u;
            }
            if (_t41 == 607u)
            {
                if (v592) {
                    _t41 = 624u;
                } else {
                    _t41 = 611u;
                }
            }
            if (_t41 == 611u)
            {
                bool v612 = (1u == v610);
                if (v612) {
                    _t41 = 614u;
                } else {
                    _t41 = 613u;
                }
            }
            if (_t41 == 613u)
            {
                v623 = 0u;
                _t41 = 622u;
            }
            if (_t41 == 614u)
            {
                uint v615 = (v92 + v608);
                uint v618 = min(v615, 134217727u);
                uint4 v619 = h_RWBuffer_uint4(v101).Load(int(v618));
                uint v620 = v619.x;
                uint v621 = (v620 & 65535u);
                v623 = v621;
                _t41 = 622u;
            }
            if (_t41 == 622u)
            {
                uint _t186 = v623;
                uint _t187 = 0u;
                v626 = _t186;
                v627 = _t187;
                _t41 = 625u;
            }
            if (_t41 == 624u)
            {
                uint _t188 = v609;
                uint _t189 = v610;
                v626 = _t188;
                v627 = _t189;
                _t41 = 625u;
            }
            if (_t41 == 625u)
            {
                uint _t190 = v626;
                uint _t191 = v627;
                uint _t192 = 0u;
                v630 = _t190;
                v631 = _t191;
                v632 = _t192;
                _t41 = 629u;
            }
            if (_t41 == 628u)
            {
                uint _t193 = v588;
                uint _t194 = v589;
                uint _t195 = v590;
                v630 = _t193;
                v631 = _t194;
                v632 = _t195;
                _t41 = 629u;
            }
            if (_t41 == 629u)
            {
                uint _t196 = v630;
                uint _t197 = v631;
                uint _t198 = v632;
                uint _t199 = 0u;
                v636 = _t196;
                v637 = _t197;
                v638 = _t198;
                v639 = _t199;
                _t41 = 635u;
            }
            if (_t41 == 633u)
            {
                uint _t200 = v561;
                uint _t201 = v562;
                uint _t202 = v563;
                uint _t203 = v564;
                v636 = _t200;
                v637 = _t201;
                v638 = _t202;
                v639 = _t203;
                _t41 = 635u;
            }
            if (_t41 == 634u)
            {
                uint _t204 = 0u;
                uint _t205 = 0u;
                uint _t206 = 0u;
                uint _t207 = 0u;
                v636 = _t204;
                v637 = _t205;
                v638 = _t206;
                v639 = _t207;
                _t41 = 635u;
            }
            if (_t41 == 635u)
            {
                bool v640 = (v37 <= v175);
                uint v641 = (v638 & 65535u);
                uint v642 = (v639 & 65535u);
                uint v643 = (v642 << 16u);
                uint v644 = (v641 | v643);
                uint v645 = (v636 & 65535u);
                uint v646 = (v637 & 65535u);
                uint v647 = (v646 << 16u);
                uint v648 = (v645 | v647);
                GroupMemoryBarrierWithGroupSync();
                g_lds[v117] = v648;
                g_lds[v120] = v644;
                bool v649 = (v640 || v91);
                if (v649) {
                    _t41 = 675u;
                } else {
                    _t41 = 650u;
                }
            }
            if (_t41 == 650u)
            {
                uint v651 = (v175 * v40);
                uint v652 = (v651 + v70);
                uint v653 = (v652 + v93);
                uint v654 = (1u | v653);
                uint v657 = min(v653, 134217727u);
                uint4 v658 = h_RWBuffer_uint4(v130).Load(int(v657));
                uint v659 = v658.x;
                uint v660 = (v659 & 65535u);
                uint v661 = min(v654, 134217727u);
                uint4 v662 = h_RWBuffer_uint4(v130).Load(int(v661));
                uint v663 = v662.x;
                uint v664 = (v663 & 65535u);
                uint v665 = (2u | v653);
                uint v666 = (3u | v653);
                uint v667 = min(v665, 134217727u);
                uint4 v668 = h_RWBuffer_uint4(v130).Load(int(v667));
                uint v669 = v668.x;
                uint v670 = (v669 & 65535u);
                uint v671 = min(v666, 134217727u);
                uint4 v672 = h_RWBuffer_uint4(v130).Load(int(v671));
                uint v673 = v672.x;
                uint v674 = (v673 & 65535u);
                uint _t208 = v674;
                uint _t209 = v660;
                uint _t210 = v670;
                uint _t211 = v664;
                v677 = _t208;
                v678 = _t209;
                v679 = _t210;
                v680 = _t211;
                _t41 = 676u;
            }
            if (_t41 == 675u)
            {
                uint _t212 = 0u;
                uint _t213 = 0u;
                uint _t214 = 0u;
                uint _t215 = 0u;
                v677 = _t212;
                v678 = _t213;
                v679 = _t214;
                v680 = _t215;
                _t41 = 676u;
            }
            if (_t41 == 676u)
            {
                v681 = (1u | v175);
                uint v682 = (v679 & 65535u);
                uint v683 = (v677 & 65535u);
                uint v684 = (v683 << 16u);
                uint v685 = (v682 | v684);
                uint v686 = (v678 & 65535u);
                uint v687 = (v680 & 65535u);
                uint v688 = (v687 << 16u);
                uint v689 = (v686 | v688);
                bool v690 = (v37 <= v681);
                GroupMemoryBarrierWithGroupSync();
                g_lds[v131] = v689;
                g_lds[v134] = v685;
                bool v691 = (v690 || v91);
                if (v691) {
                    _t41 = 717u;
                } else {
                    _t41 = 692u;
                }
            }
            if (_t41 == 692u)
            {
                uint v693 = (v681 * v40);
                uint v694 = (v693 + v70);
                uint v695 = (v694 + v93);
                uint v696 = (1u + v695);
                uint v699 = min(v695, 134217727u);
                uint4 v700 = h_RWBuffer_uint4(v130).Load(int(v699));
                uint v701 = v700.x;
                uint v702 = (v701 & 65535u);
                uint v703 = min(v696, 134217727u);
                uint4 v704 = h_RWBuffer_uint4(v130).Load(int(v703));
                uint v705 = v704.x;
                uint v706 = (v705 & 65535u);
                uint v707 = (2u + v695);
                uint v708 = (3u + v695);
                uint v709 = min(v707, 134217727u);
                uint4 v710 = h_RWBuffer_uint4(v130).Load(int(v709));
                uint v711 = v710.x;
                uint v712 = (v711 & 65535u);
                uint v713 = min(v708, 134217727u);
                uint4 v714 = h_RWBuffer_uint4(v130).Load(int(v713));
                uint v715 = v714.x;
                uint v716 = (v715 & 65535u);
                uint _t216 = v702;
                uint _t217 = v716;
                uint _t218 = v706;
                uint _t219 = v712;
                v719 = _t216;
                v720 = _t217;
                v721 = _t218;
                v722 = _t219;
                _t41 = 718u;
            }
            if (_t41 == 717u)
            {
                uint _t220 = 0u;
                uint _t221 = 0u;
                uint _t222 = 0u;
                uint _t223 = 0u;
                v719 = _t220;
                v720 = _t221;
                v721 = _t222;
                v722 = _t223;
                _t41 = 718u;
            }
            if (_t41 == 718u)
            {
                v723 = (2u | v175);
                uint v724 = (v719 & 65535u);
                uint v725 = (v721 & 65535u);
                uint v726 = (v725 << 16u);
                uint v727 = (v724 | v726);
                uint v728 = (v722 & 65535u);
                uint v729 = (v720 & 65535u);
                uint v730 = (v729 << 16u);
                uint v731 = (v728 | v730);
                bool v732 = (v37 <= v723);
                GroupMemoryBarrierWithGroupSync();
                g_lds[v136] = v727;
                g_lds[v139] = v731;
                bool v733 = (v732 || v91);
                if (v733) {
                    _t41 = 760u;
                } else {
                    _t41 = 734u;
                }
            }
            if (_t41 == 734u)
            {
                uint v735 = (v723 * v40);
                uint v736 = (v735 + v70);
                uint v737 = (v93 + v736);
                uint v738 = (1u | v736);
                uint v739 = (2u + v737);
                uint v740 = (v93 + v738);
                uint v743 = min(v737, 134217727u);
                uint4 v744 = h_RWBuffer_uint4(v130).Load(int(v743));
                uint v745 = v744.x;
                uint v746 = (v745 & 65535u);
                uint v747 = (3u + v737);
                uint v748 = min(v739, 134217727u);
                uint4 v749 = h_RWBuffer_uint4(v130).Load(int(v748));
                uint v750 = v749.x;
                uint v751 = (v750 & 65535u);
                uint v752 = min(v740, 134217727u);
                uint4 v753 = h_RWBuffer_uint4(v130).Load(int(v752));
                uint v754 = v753.x;
                uint v755 = (v754 & 65535u);
                uint v756 = min(v747, 134217727u);
                uint4 v757 = h_RWBuffer_uint4(v130).Load(int(v756));
                uint v758 = v757.x;
                uint v759 = (v758 & 65535u);
                uint _t224 = v746;
                uint _t225 = v755;
                uint _t226 = v759;
                uint _t227 = v751;
                v762 = _t224;
                v763 = _t225;
                v764 = _t226;
                v765 = _t227;
                _t41 = 761u;
            }
            if (_t41 == 760u)
            {
                uint _t228 = 0u;
                uint _t229 = 0u;
                uint _t230 = 0u;
                uint _t231 = 0u;
                v762 = _t228;
                v763 = _t229;
                v764 = _t230;
                v765 = _t231;
                _t41 = 761u;
            }
            if (_t41 == 761u)
            {
                v766 = (3u | v175);
                uint v767 = (v762 & 65535u);
                uint v768 = (v763 & 65535u);
                uint v769 = (v768 << 16u);
                uint v770 = (v767 | v769);
                uint v771 = (v765 & 65535u);
                uint v772 = (v764 & 65535u);
                uint v773 = (v772 << 16u);
                uint v774 = (v771 | v773);
                bool v775 = (v37 <= v766);
                GroupMemoryBarrierWithGroupSync();
                g_lds[v141] = v770;
                g_lds[v144] = v774;
                bool v776 = (v775 || v91);
                if (v776) {
                    _t41 = 802u;
                } else {
                    _t41 = 777u;
                }
            }
            if (_t41 == 777u)
            {
                uint v778 = (v766 * v40);
                uint v779 = (v778 + v70);
                uint v780 = (v779 + v93);
                uint v781 = (1u + v780);
                uint v782 = (2u + v780);
                uint v785 = min(v780, 134217727u);
                uint4 v786 = h_RWBuffer_uint4(v130).Load(int(v785));
                uint v787 = v786.x;
                uint v788 = (v787 & 65535u);
                uint v789 = (3u + v780);
                uint v790 = min(v781, 134217727u);
                uint4 v791 = h_RWBuffer_uint4(v130).Load(int(v790));
                uint v792 = v791.x;
                uint v793 = (v792 & 65535u);
                uint v794 = min(v782, 134217727u);
                uint4 v795 = h_RWBuffer_uint4(v130).Load(int(v794));
                uint v796 = v795.x;
                uint v797 = (v796 & 65535u);
                uint v798 = min(v789, 134217727u);
                uint4 v799 = h_RWBuffer_uint4(v130).Load(int(v798));
                uint v800 = v799.x;
                uint v801 = (v800 & 65535u);
                uint _t232 = v788;
                uint _t233 = v793;
                uint _t234 = v797;
                uint _t235 = v801;
                v804 = _t232;
                v805 = _t233;
                v806 = _t234;
                v807 = _t235;
                _t41 = 803u;
            }
            if (_t41 == 802u)
            {
                uint _t236 = 0u;
                uint _t237 = 0u;
                uint _t238 = 0u;
                uint _t239 = 0u;
                v804 = _t236;
                v805 = _t237;
                v806 = _t238;
                v807 = _t239;
                _t41 = 803u;
            }
            if (_t41 == 803u)
            {
                uint v808 = (v806 & 65535u);
                uint v809 = (v807 & 65535u);
                uint v810 = (v809 << 16u);
                uint v811 = (v808 | v810);
                uint v812 = (v804 & 65535u);
                uint v813 = (v805 & 65535u);
                uint v814 = (v813 << 16u);
                uint v815 = (v812 | v814);
                GroupMemoryBarrierWithGroupSync();
                g_lds[v146] = v815;
                g_lds[v149] = v811;
                uint _t240 = 0u;
                uint _t241 = v154;
                uint _t242 = v155;
                uint _t243 = v156;
                uint _t244 = v157;
                uint _t245 = v158;
                uint _t246 = v159;
                uint _t247 = v160;
                uint _t248 = v161;
                uint _t249 = v162;
                uint _t250 = v163;
                uint _t251 = v164;
                uint _t252 = v165;
                uint _t253 = v166;
                uint _t254 = v167;
                uint _t255 = v168;
                uint _t256 = v169;
                uint _t257 = v170;
                uint _t258 = v171;
                uint _t259 = v172;
                uint _t260 = v173;
                v817 = _t240;
                v818 = _t241;
                v819 = _t242;
                v820 = _t243;
                v821 = _t244;
                v822 = _t245;
                v823 = _t246;
                v824 = _t247;
                v825 = _t248;
                v826 = _t249;
                v827 = _t250;
                v828 = _t251;
                v829 = _t252;
                v830 = _t253;
                v831 = _t254;
                v832 = _t255;
                v833 = _t256;
                v834 = _t257;
                v835 = _t258;
                v836 = _t259;
                v837 = _t260;
                _t41 = 816u;
            }
            if (_t41 == 816u)
            {
                for (;;)
                {
                    uint _t261 = 816u;
                    uint v838 = (v817 + v59);
                    uint v839 = (v838 << 3u);
                    uint v840 = (v817 << 5u);
                    uint v841 = (v4 + v840);
                    uint v842 = (v841 << 3u);
                    uint v843 = (2048u + v839);
                    uint v844 = (2056u + v839);
                    GroupMemoryBarrierWithGroupSync();
                    uint v845 = (v842 >> 2u);
                    uint v847 = g_lds[v845];
                    uint v848 = (v842 + 4u);
                    uint v849 = (v848 >> 2u);
                    uint v851 = g_lds[v849];
                    uint v852 = (v842 + 64u);
                    uint v853 = (v852 >> 2u);
                    uint v855 = g_lds[v853];
                    uint v856 = (v842 + 68u);
                    uint v857 = (v856 >> 2u);
                    uint v859 = g_lds[v857];
                    uint v860 = (v843 >> 2u);
                    uint v862 = g_lds[v860];
                    uint v863 = (v839 + 2052u);
                    uint v864 = (v863 >> 2u);
                    uint v866 = g_lds[v864];
                    uint v867 = (v842 + 128u);
                    uint v868 = (v867 >> 2u);
                    uint v870 = g_lds[v868];
                    uint v871 = (v842 + 132u);
                    uint v872 = (v871 >> 2u);
                    uint v874 = g_lds[v872];
                    uint v875 = (v842 + 192u);
                    uint v876 = (v875 >> 2u);
                    uint v878 = g_lds[v876];
                    uint v879 = (v842 + 196u);
                    uint v880 = (v879 >> 2u);
                    uint v882 = g_lds[v880];
                    uint v883 = (v844 >> 2u);
                    uint v885 = g_lds[v883];
                    uint v886 = (v839 + 2060u);
                    uint v887 = (v886 >> 2u);
                    uint v889 = g_lds[v887];
                    uint v890 = (v862 & 255u);
                    uint v891 = (v862 >> 8u);
                    uint v892 = (v891 & 255u);
                    uint v893 = (v892 << 8u);
                    uint v894 = (v890 | v893);
                    uint v895 = (v866 & 255u);
                    uint v896 = (v895 << 16u);
                    uint v897 = (v894 | v896);
                    uint v898 = (v866 >> 8u);
                    uint v899 = (v898 & 255u);
                    uint v900 = (v899 << 24u);
                    uint v901 = (v897 | v900);
                    uint v902 = (v862 >> 16u);
                    uint v903 = (v902 & 255u);
                    uint v904 = (v862 >> 24u);
                    uint v905 = (v904 << 8u);
                    uint v906 = (v903 | v905);
                    uint v907 = (v866 >> 16u);
                    uint v908 = (v907 & 255u);
                    uint v909 = (v908 << 16u);
                    uint v910 = (v906 | v909);
                    uint v911 = (v866 >> 24u);
                    uint v912 = (v911 << 24u);
                    uint v913 = (v910 | v912);
                    uint v914 = (v855 & 255u);
                    uint v915 = (v855 >> 8u);
                    uint v916 = (v915 & 255u);
                    uint v917 = (v916 << 8u);
                    uint v918 = (v914 | v917);
                    uint v919 = (v878 & 255u);
                    uint v920 = (v919 << 16u);
                    uint v921 = (v918 | v920);
                    uint v922 = (v878 >> 8u);
                    uint v923 = (v922 & 255u);
                    uint v924 = (v923 << 24u);
                    uint v925 = (v921 | v924);
                    uint v926 = (v847 & 255u);
                    uint v927 = (v847 >> 8u);
                    uint v928 = (v927 & 255u);
                    uint v929 = (v928 << 8u);
                    uint v930 = (v926 | v929);
                    uint v931 = (v870 & 255u);
                    uint v932 = (v931 << 16u);
                    uint v933 = (v930 | v932);
                    uint v934 = (v870 >> 8u);
                    uint v935 = (v934 & 255u);
                    uint v936 = (v935 << 24u);
                    uint v937 = (v933 | v936);
                    uint v938 = (v859 & 255u);
                    uint v939 = (v859 >> 8u);
                    uint v940 = (v939 & 255u);
                    uint v941 = (v940 << 8u);
                    uint v942 = (v938 | v941);
                    uint v943 = (v882 & 255u);
                    uint v944 = (v943 << 16u);
                    uint v945 = (v942 | v944);
                    uint v946 = (v882 >> 8u);
                    uint v947 = (v946 & 255u);
                    uint v948 = (v947 << 24u);
                    uint v949 = (v945 | v948);
                    uint v950 = (v851 >> 16u);
                    uint v951 = (v950 & 255u);
                    uint v952 = (v851 >> 24u);
                    uint v953 = (v952 << 8u);
                    uint v954 = (v951 | v953);
                    uint v955 = (v874 >> 16u);
                    uint v956 = (v955 & 255u);
                    uint v957 = (v956 << 16u);
                    uint v958 = (v954 | v957);
                    uint v959 = (v874 >> 24u);
                    uint v960 = (v959 << 24u);
                    uint v961 = (v958 | v960);
                    uint v962 = (v913 & 65535u);
                    uint v964 = (v925 & 65535u);
                    uint v1009 = uint(asuint16((asfloat16(uint16_t(v962)) * asfloat16(uint16_t(v964)))));
                    uint v1010 = (v1009 & 65535u);
                    uint v1011 = (v913 >> 16u);
                    uint v1013 = (v925 >> 16u);
                    uint v1058 = uint(asuint16((asfloat16(uint16_t(v1011)) * asfloat16(uint16_t(v1013)))));
                    uint v1059 = (v1058 & 65535u);
                    uint v1060 = (v1059 << 16u);
                    uint v1061 = (v1010 | v1060);
                    uint v1062 = (v901 & 65535u);
                    uint v1064 = (v937 & 65535u);
                    uint v1066 = (v1061 & 65535u);
                    uint v1111 = uint(asuint16(mad(asfloat16(uint16_t(v1062)), asfloat16(uint16_t(v1064)), asfloat16(uint16_t(v1066)))));
                    uint v1112 = (v1111 & 65535u);
                    uint v1113 = (v901 >> 16u);
                    uint v1115 = (v937 >> 16u);
                    uint v1117 = (v1061 >> 16u);
                    uint v1162 = uint(asuint16(mad(asfloat16(uint16_t(v1113)), asfloat16(uint16_t(v1115)), asfloat16(uint16_t(v1117)))));
                    uint v1163 = (v1162 & 65535u);
                    uint v1164 = (v1163 << 16u);
                    uint v1165 = (v1112 | v1164);
                    uint v1166 = (v1165 & 65535u);
                    uint v1168 = (v1165 >> 16u);
                    uint v1213 = uint(asuint16((asfloat16(uint16_t(v1166)) + asfloat16(uint16_t(v1168)))));
                    uint v1214 = (v1213 & 65535u);
                    uint v1216 = (v833 & 65535u);
                    uint v1261 = uint(asuint16((asfloat16(uint16_t(v1214)) + asfloat16(uint16_t(v1216)))));
                    uint v1262 = (v1261 & 65535u);
                    uint v1263 = (v833 & 4294901760u);
                    uint v1264 = (v1263 | v1262);
                    uint v1265 = (v847 >> 16u);
                    uint v1266 = (v1265 & 255u);
                    uint v1267 = (v847 >> 24u);
                    uint v1268 = (v1267 << 8u);
                    uint v1269 = (v1266 | v1268);
                    uint v1270 = (v870 >> 16u);
                    uint v1271 = (v1270 & 255u);
                    uint v1272 = (v1271 << 16u);
                    uint v1273 = (v1269 | v1272);
                    uint v1274 = (v870 >> 24u);
                    uint v1275 = (v1274 << 24u);
                    uint v1276 = (v1273 | v1275);
                    uint v1277 = (v855 >> 16u);
                    uint v1278 = (v1277 & 255u);
                    uint v1279 = (v855 >> 24u);
                    uint v1280 = (v1279 << 8u);
                    uint v1281 = (v1278 | v1280);
                    uint v1282 = (v878 >> 16u);
                    uint v1283 = (v1282 & 255u);
                    uint v1284 = (v1283 << 16u);
                    uint v1285 = (v1281 | v1284);
                    uint v1286 = (v878 >> 24u);
                    uint v1287 = (v1286 << 24u);
                    uint v1288 = (v1285 | v1287);
                    uint v1289 = (v1288 & 65535u);
                    uint v1334 = uint(asuint16((asfloat16(uint16_t(v962)) * asfloat16(uint16_t(v1289)))));
                    uint v1335 = (v1334 & 65535u);
                    uint v1336 = (v1288 >> 16u);
                    uint v1381 = uint(asuint16((asfloat16(uint16_t(v1011)) * asfloat16(uint16_t(v1336)))));
                    uint v1382 = (v1381 & 65535u);
                    uint v1383 = (v1382 << 16u);
                    uint v1384 = (v1335 | v1383);
                    uint v1385 = (v1276 & 65535u);
                    uint v1387 = (v1384 & 65535u);
                    uint v1432 = uint(asuint16(mad(asfloat16(uint16_t(v1062)), asfloat16(uint16_t(v1385)), asfloat16(uint16_t(v1387)))));
                    uint v1433 = (v1432 & 65535u);
                    uint v1434 = (v1276 >> 16u);
                    uint v1436 = (v1384 >> 16u);
                    uint v1481 = uint(asuint16(mad(asfloat16(uint16_t(v1113)), asfloat16(uint16_t(v1434)), asfloat16(uint16_t(v1436)))));
                    uint v1482 = (v1481 & 65535u);
                    uint v1483 = (v1482 << 16u);
                    uint v1484 = (v1433 | v1483);
                    uint v1485 = (v851 & 255u);
                    uint v1486 = (v851 >> 8u);
                    uint v1487 = (v1486 & 255u);
                    uint v1488 = (v1487 << 8u);
                    uint v1489 = (v1485 | v1488);
                    uint v1490 = (v874 & 255u);
                    uint v1491 = (v1490 << 16u);
                    uint v1492 = (v1489 | v1491);
                    uint v1493 = (v874 >> 8u);
                    uint v1494 = (v1493 & 255u);
                    uint v1495 = (v1494 << 24u);
                    uint v1496 = (v1492 | v1495);
                    uint v1497 = (v859 >> 16u);
                    uint v1498 = (v1497 & 255u);
                    uint v1499 = (v859 >> 24u);
                    uint v1500 = (v1499 << 8u);
                    uint v1501 = (v1498 | v1500);
                    uint v1502 = (v882 >> 16u);
                    uint v1503 = (v1502 & 255u);
                    uint v1504 = (v1503 << 16u);
                    uint v1505 = (v1501 | v1504);
                    uint v1506 = (v882 >> 24u);
                    uint v1507 = (v1506 << 24u);
                    uint v1508 = (v1505 | v1507);
                    uint v1509 = (v1484 & 65535u);
                    uint v1511 = (v1484 >> 16u);
                    uint v1556 = uint(asuint16((asfloat16(uint16_t(v1509)) + asfloat16(uint16_t(v1511)))));
                    uint v1557 = (v1556 & 65535u);
                    uint v1559 = (v832 & 65535u);
                    uint v1604 = uint(asuint16((asfloat16(uint16_t(v1557)) + asfloat16(uint16_t(v1559)))));
                    uint v1605 = (v1604 & 65535u);
                    uint v1606 = (v832 & 4294901760u);
                    uint v1607 = (v1606 | v1605);
                    uint v1608 = (v949 & 65535u);
                    uint v1653 = uint(asuint16((asfloat16(uint16_t(v962)) * asfloat16(uint16_t(v1608)))));
                    uint v1654 = (v1653 & 65535u);
                    uint v1655 = (v949 >> 16u);
                    uint v1700 = uint(asuint16((asfloat16(uint16_t(v1011)) * asfloat16(uint16_t(v1655)))));
                    uint v1701 = (v1700 & 65535u);
                    uint v1702 = (v1701 << 16u);
                    uint v1703 = (v1654 | v1702);
                    uint v1704 = (v1496 & 65535u);
                    uint v1706 = (v1703 & 65535u);
                    uint v1751 = uint(asuint16(mad(asfloat16(uint16_t(v1062)), asfloat16(uint16_t(v1704)), asfloat16(uint16_t(v1706)))));
                    uint v1752 = (v1751 & 65535u);
                    uint v1753 = (v1496 >> 16u);
                    uint v1755 = (v1703 >> 16u);
                    uint v1800 = uint(asuint16(mad(asfloat16(uint16_t(v1113)), asfloat16(uint16_t(v1753)), asfloat16(uint16_t(v1755)))));
                    uint v1801 = (v1800 & 65535u);
                    uint v1802 = (v1801 << 16u);
                    uint v1803 = (v1752 | v1802);
                    uint v1804 = (v1803 & 65535u);
                    uint v1806 = (v1803 >> 16u);
                    uint v1851 = uint(asuint16((asfloat16(uint16_t(v1804)) + asfloat16(uint16_t(v1806)))));
                    uint v1852 = (v1851 & 65535u);
                    uint v1854 = (v831 & 65535u);
                    uint v1899 = uint(asuint16((asfloat16(uint16_t(v1852)) + asfloat16(uint16_t(v1854)))));
                    uint v1900 = (v1899 & 65535u);
                    uint v1901 = (v834 & 4294901760u);
                    v1902 = (v1901 | v1900);
                    uint v1903 = (v1508 & 65535u);
                    uint v1948 = uint(asuint16((asfloat16(uint16_t(v962)) * asfloat16(uint16_t(v1903)))));
                    uint v1949 = (v1948 & 65535u);
                    uint v1950 = (v1508 >> 16u);
                    uint v1995 = uint(asuint16((asfloat16(uint16_t(v1011)) * asfloat16(uint16_t(v1950)))));
                    uint v1996 = (v1995 & 65535u);
                    uint v1997 = (v1996 << 16u);
                    uint v1998 = (v1949 | v1997);
                    uint v1999 = (v817 + v63);
                    uint v2000 = (v1999 << 3u);
                    uint v2001 = (v961 & 65535u);
                    uint v2003 = (v1998 & 65535u);
                    uint v2048 = uint(asuint16(mad(asfloat16(uint16_t(v1062)), asfloat16(uint16_t(v2001)), asfloat16(uint16_t(v2003)))));
                    uint v2049 = (v2048 & 65535u);
                    uint v2050 = (v961 >> 16u);
                    uint v2052 = (v1998 >> 16u);
                    uint v2097 = uint(asuint16(mad(asfloat16(uint16_t(v1113)), asfloat16(uint16_t(v2050)), asfloat16(uint16_t(v2052)))));
                    uint v2098 = (v2097 & 65535u);
                    uint v2099 = (v2098 << 16u);
                    uint v2100 = (v2049 | v2099);
                    uint v2101 = (v2100 & 65535u);
                    uint v2103 = (v2100 >> 16u);
                    uint v2148 = uint(asuint16((asfloat16(uint16_t(v2101)) + asfloat16(uint16_t(v2103)))));
                    uint v2149 = (v2148 & 65535u);
                    uint v2151 = (v830 & 65535u);
                    uint v2196 = uint(asuint16((asfloat16(uint16_t(v2149)) + asfloat16(uint16_t(v2151)))));
                    uint v2197 = (v2196 & 65535u);
                    uint v2198 = (v913 & 4294901760u);
                    uint v2199 = (v2198 | v2197);
                    uint v2200 = (2048u + v2000);
                    uint v2201 = (2056u + v2000);
                    uint v2202 = (v2200 >> 2u);
                    uint v2204 = g_lds[v2202];
                    uint v2205 = (v2000 + 2052u);
                    uint v2206 = (v2205 >> 2u);
                    uint v2208 = g_lds[v2206];
                    uint v2209 = (v2201 >> 2u);
                    uint v2211 = g_lds[v2209];
                    uint v2212 = (v2000 + 2060u);
                    uint v2213 = (v2212 >> 2u);
                    uint v2215 = g_lds[v2213];
                    uint v2216 = (v2204 & 255u);
                    uint v2217 = (v2204 >> 8u);
                    uint v2218 = (v2217 & 255u);
                    uint v2219 = (v2218 << 8u);
                    uint v2220 = (v2216 | v2219);
                    uint v2221 = (v2208 & 255u);
                    uint v2222 = (v2221 << 16u);
                    uint v2223 = (v2220 | v2222);
                    uint v2224 = (v2208 >> 8u);
                    uint v2225 = (v2224 & 255u);
                    uint v2226 = (v2225 << 24u);
                    uint v2227 = (v2223 | v2226);
                    uint v2228 = (v2204 >> 16u);
                    uint v2229 = (v2228 & 255u);
                    uint v2230 = (v2204 >> 24u);
                    uint v2231 = (v2230 << 8u);
                    uint v2232 = (v2229 | v2231);
                    uint v2233 = (v2208 >> 16u);
                    uint v2234 = (v2233 & 255u);
                    uint v2235 = (v2234 << 16u);
                    uint v2236 = (v2232 | v2235);
                    uint v2237 = (v2208 >> 24u);
                    uint v2238 = (v2237 << 24u);
                    uint v2239 = (v2236 | v2238);
                    uint v2240 = (v2239 & 65535u);
                    uint v2285 = uint(asuint16((asfloat16(uint16_t(v2240)) * asfloat16(uint16_t(v964)))));
                    uint v2286 = (v2285 & 65535u);
                    uint v2287 = (v2239 >> 16u);
                    uint v2332 = uint(asuint16((asfloat16(uint16_t(v2287)) * asfloat16(uint16_t(v1013)))));
                    uint v2333 = (v2332 & 65535u);
                    uint v2334 = (v2333 << 16u);
                    uint v2335 = (v2286 | v2334);
                    uint v2379 = uint(asuint16((asfloat16(uint16_t(v2240)) * asfloat16(uint16_t(v1608)))));
                    uint v2380 = (v2379 & 65535u);
                    uint v2424 = uint(asuint16((asfloat16(uint16_t(v2287)) * asfloat16(uint16_t(v1655)))));
                    uint v2425 = (v2424 & 65535u);
                    uint v2426 = (v2425 << 16u);
                    uint v2427 = (v2380 | v2426);
                    uint v2428 = (v2227 & 65535u);
                    uint v2430 = (v2335 & 65535u);
                    uint v2475 = uint(asuint16(mad(asfloat16(uint16_t(v2428)), asfloat16(uint16_t(v1064)), asfloat16(uint16_t(v2430)))));
                    uint v2476 = (v2475 & 65535u);
                    uint v2477 = (v2227 >> 16u);
                    uint v2479 = (v2335 >> 16u);
                    uint v2524 = uint(asuint16(mad(asfloat16(uint16_t(v2477)), asfloat16(uint16_t(v1115)), asfloat16(uint16_t(v2479)))));
                    uint v2525 = (v2524 & 65535u);
                    uint v2526 = (v2525 << 16u);
                    uint v2527 = (v2476 | v2526);
                    uint v2528 = (v2527 & 65535u);
                    uint v2530 = (v2527 >> 16u);
                    uint v2575 = uint(asuint16((asfloat16(uint16_t(v2528)) + asfloat16(uint16_t(v2530)))));
                    uint v2576 = (v2575 & 65535u);
                    uint v2578 = (v829 & 65535u);
                    uint v2623 = uint(asuint16((asfloat16(uint16_t(v2576)) + asfloat16(uint16_t(v2578)))));
                    uint v2624 = (v2623 & 65535u);
                    uint v2625 = (v901 & 4294901760u);
                    uint v2626 = (v2625 | v2624);
                    uint v2670 = uint(asuint16((asfloat16(uint16_t(v2240)) * asfloat16(uint16_t(v1289)))));
                    uint v2671 = (v2670 & 65535u);
                    uint v2715 = uint(asuint16((asfloat16(uint16_t(v2287)) * asfloat16(uint16_t(v1336)))));
                    uint v2716 = (v2715 & 65535u);
                    uint v2717 = (v2716 << 16u);
                    uint v2718 = (v2671 | v2717);
                    uint v2762 = uint(asuint16((asfloat16(uint16_t(v2240)) * asfloat16(uint16_t(v1903)))));
                    uint v2763 = (v2762 & 65535u);
                    uint v2807 = uint(asuint16((asfloat16(uint16_t(v2287)) * asfloat16(uint16_t(v1950)))));
                    uint v2808 = (v2807 & 65535u);
                    uint v2809 = (v2808 << 16u);
                    uint v2810 = (v2763 | v2809);
                    uint v2811 = (v817 + v64);
                    uint v2812 = (v2811 << 3u);
                    uint v2813 = (v2718 & 65535u);
                    uint v2858 = uint(asuint16(mad(asfloat16(uint16_t(v2428)), asfloat16(uint16_t(v1385)), asfloat16(uint16_t(v2813)))));
                    uint v2859 = (v2858 & 65535u);
                    uint v2860 = (v2718 >> 16u);
                    uint v2905 = uint(asuint16(mad(asfloat16(uint16_t(v2477)), asfloat16(uint16_t(v1434)), asfloat16(uint16_t(v2860)))));
                    uint v2906 = (v2905 & 65535u);
                    uint v2907 = (v2906 << 16u);
                    uint v2908 = (v2859 | v2907);
                    uint v2909 = (v2908 & 65535u);
                    uint v2911 = (v2908 >> 16u);
                    uint v2956 = uint(asuint16((asfloat16(uint16_t(v2909)) + asfloat16(uint16_t(v2911)))));
                    uint v2957 = (v2956 & 65535u);
                    uint v2959 = (v828 & 65535u);
                    uint v3004 = uint(asuint16((asfloat16(uint16_t(v2957)) + asfloat16(uint16_t(v2959)))));
                    uint v3005 = (v3004 & 65535u);
                    uint v3006 = (v835 & 4294901760u);
                    v3007 = (v3006 | v3005);
                    uint v3008 = (v2427 & 65535u);
                    uint v3053 = uint(asuint16(mad(asfloat16(uint16_t(v2428)), asfloat16(uint16_t(v1704)), asfloat16(uint16_t(v3008)))));
                    uint v3054 = (v3053 & 65535u);
                    uint v3055 = (v2427 >> 16u);
                    uint v3100 = uint(asuint16(mad(asfloat16(uint16_t(v2477)), asfloat16(uint16_t(v1753)), asfloat16(uint16_t(v3055)))));
                    uint v3101 = (v3100 & 65535u);
                    uint v3102 = (v3101 << 16u);
                    uint v3103 = (v3054 | v3102);
                    uint v3104 = (v3103 & 65535u);
                    uint v3106 = (v3103 >> 16u);
                    uint v3151 = uint(asuint16((asfloat16(uint16_t(v3104)) + asfloat16(uint16_t(v3106)))));
                    uint v3152 = (v3151 & 65535u);
                    uint v3154 = (v827 & 65535u);
                    uint v3199 = uint(asuint16((asfloat16(uint16_t(v3152)) + asfloat16(uint16_t(v3154)))));
                    uint v3200 = (v3199 & 65535u);
                    uint v3201 = (v827 & 4294901760u);
                    uint v3202 = (v3201 | v3200);
                    uint v3203 = (v2810 & 65535u);
                    uint v3248 = uint(asuint16(mad(asfloat16(uint16_t(v2428)), asfloat16(uint16_t(v2001)), asfloat16(uint16_t(v3203)))));
                    uint v3249 = (v3248 & 65535u);
                    uint v3250 = (v2810 >> 16u);
                    uint v3295 = uint(asuint16(mad(asfloat16(uint16_t(v2477)), asfloat16(uint16_t(v2050)), asfloat16(uint16_t(v3250)))));
                    uint v3296 = (v3295 & 65535u);
                    uint v3297 = (v3296 << 16u);
                    uint v3298 = (v3249 | v3297);
                    uint v3299 = (v3298 & 65535u);
                    uint v3301 = (v3298 >> 16u);
                    uint v3346 = uint(asuint16((asfloat16(uint16_t(v3299)) + asfloat16(uint16_t(v3301)))));
                    uint v3347 = (v3346 & 65535u);
                    uint v3349 = (v826 & 65535u);
                    uint v3394 = uint(asuint16((asfloat16(uint16_t(v3347)) + asfloat16(uint16_t(v3349)))));
                    uint v3395 = (v3394 & 65535u);
                    uint v3396 = (v837 & 4294901760u);
                    v3397 = (v3396 | v3395);
                    uint v3398 = (2048u + v2812);
                    uint v3399 = (2056u + v2812);
                    uint v3400 = (v3398 >> 2u);
                    uint v3402 = g_lds[v3400];
                    uint v3403 = (v2812 + 2052u);
                    uint v3404 = (v3403 >> 2u);
                    uint v3406 = g_lds[v3404];
                    uint v3407 = (v3399 >> 2u);
                    uint v3409 = g_lds[v3407];
                    uint v3410 = (v2812 + 2060u);
                    uint v3411 = (v3410 >> 2u);
                    uint v3413 = g_lds[v3411];
                    uint v3414 = (v3402 >> 16u);
                    uint v3415 = (v3414 & 255u);
                    uint v3416 = (v3402 >> 24u);
                    uint v3417 = (v3416 << 8u);
                    uint v3418 = (v3415 | v3417);
                    uint v3419 = (v3406 >> 16u);
                    uint v3420 = (v3419 & 255u);
                    uint v3421 = (v3420 << 16u);
                    uint v3422 = (v3418 | v3421);
                    uint v3423 = (v3406 >> 24u);
                    uint v3424 = (v3423 << 24u);
                    uint v3425 = (v3422 | v3424);
                    uint v3426 = (v3402 & 255u);
                    uint v3427 = (v3402 >> 8u);
                    uint v3428 = (v3427 & 255u);
                    uint v3429 = (v3428 << 8u);
                    uint v3430 = (v3426 | v3429);
                    uint v3431 = (v3406 & 255u);
                    uint v3432 = (v3431 << 16u);
                    uint v3433 = (v3430 | v3432);
                    uint v3434 = (v3406 >> 8u);
                    uint v3435 = (v3434 & 255u);
                    uint v3436 = (v3435 << 24u);
                    uint v3437 = (v3433 | v3436);
                    uint v3438 = (v3425 & 65535u);
                    uint v3483 = uint(asuint16((asfloat16(uint16_t(v3438)) * asfloat16(uint16_t(v964)))));
                    uint v3484 = (v3483 & 65535u);
                    uint v3485 = (v3425 >> 16u);
                    uint v3530 = uint(asuint16((asfloat16(uint16_t(v3485)) * asfloat16(uint16_t(v1013)))));
                    uint v3531 = (v3530 & 65535u);
                    uint v3532 = (v3531 << 16u);
                    uint v3533 = (v3484 | v3532);
                    uint v3577 = uint(asuint16((asfloat16(uint16_t(v3438)) * asfloat16(uint16_t(v1608)))));
                    uint v3578 = (v3577 & 65535u);
                    uint v3622 = uint(asuint16((asfloat16(uint16_t(v3485)) * asfloat16(uint16_t(v1655)))));
                    uint v3623 = (v3622 & 65535u);
                    uint v3624 = (v3623 << 16u);
                    uint v3625 = (v3578 | v3624);
                    uint v3626 = (v3437 & 65535u);
                    uint v3628 = (v3533 & 65535u);
                    uint v3673 = uint(asuint16(mad(asfloat16(uint16_t(v3626)), asfloat16(uint16_t(v1064)), asfloat16(uint16_t(v3628)))));
                    uint v3674 = (v3673 & 65535u);
                    uint v3675 = (v3437 >> 16u);
                    uint v3677 = (v3533 >> 16u);
                    uint v3722 = uint(asuint16(mad(asfloat16(uint16_t(v3675)), asfloat16(uint16_t(v1115)), asfloat16(uint16_t(v3677)))));
                    uint v3723 = (v3722 & 65535u);
                    uint v3724 = (v3723 << 16u);
                    uint v3725 = (v3674 | v3724);
                    uint v3726 = (v3725 & 65535u);
                    uint v3728 = (v3725 >> 16u);
                    uint v3773 = uint(asuint16((asfloat16(uint16_t(v3726)) + asfloat16(uint16_t(v3728)))));
                    uint v3774 = (v3773 & 65535u);
                    uint v3776 = (v825 & 65535u);
                    uint v3821 = uint(asuint16((asfloat16(uint16_t(v3774)) + asfloat16(uint16_t(v3776)))));
                    uint v3822 = (v3821 & 65535u);
                    uint v3823 = (v3533 & 4294901760u);
                    uint v3824 = (v3823 | v3822);
                    uint v3868 = uint(asuint16((asfloat16(uint16_t(v3438)) * asfloat16(uint16_t(v1289)))));
                    uint v3869 = (v3868 & 65535u);
                    uint v3913 = uint(asuint16((asfloat16(uint16_t(v3485)) * asfloat16(uint16_t(v1336)))));
                    uint v3914 = (v3913 & 65535u);
                    uint v3915 = (v3914 << 16u);
                    uint v3916 = (v3869 | v3915);
                    uint v3917 = (v885 >> 16u);
                    uint v3918 = (v3917 & 255u);
                    uint v3919 = (v885 >> 24u);
                    uint v3920 = (v3919 << 8u);
                    uint v3921 = (v3918 | v3920);
                    uint v3922 = (v889 >> 16u);
                    uint v3923 = (v3922 & 255u);
                    uint v3924 = (v3923 << 16u);
                    uint v3925 = (v3921 | v3924);
                    uint v3926 = (v889 >> 24u);
                    uint v3927 = (v3926 << 24u);
                    uint v3928 = (v3925 | v3927);
                    uint v3929 = (v3916 & 65535u);
                    uint v3974 = uint(asuint16(mad(asfloat16(uint16_t(v3626)), asfloat16(uint16_t(v1385)), asfloat16(uint16_t(v3929)))));
                    uint v3975 = (v3974 & 65535u);
                    uint v3976 = (v3916 >> 16u);
                    uint v4021 = uint(asuint16(mad(asfloat16(uint16_t(v3675)), asfloat16(uint16_t(v1434)), asfloat16(uint16_t(v3976)))));
                    uint v4022 = (v4021 & 65535u);
                    uint v4023 = (v4022 << 16u);
                    uint v4024 = (v3975 | v4023);
                    uint v4025 = (v4024 & 65535u);
                    uint v4027 = (v4024 >> 16u);
                    uint v4072 = uint(asuint16((asfloat16(uint16_t(v4025)) + asfloat16(uint16_t(v4027)))));
                    uint v4073 = (v4072 & 65535u);
                    uint v4075 = (v824 & 65535u);
                    uint v4120 = uint(asuint16((asfloat16(uint16_t(v4073)) + asfloat16(uint16_t(v4075)))));
                    uint v4121 = (v4120 & 65535u);
                    uint v4122 = (v878 & 4294901760u);
                    uint v4123 = (v4122 | v4121);
                    uint v4124 = (v3625 & 65535u);
                    uint v4169 = uint(asuint16(mad(asfloat16(uint16_t(v3626)), asfloat16(uint16_t(v1704)), asfloat16(uint16_t(v4124)))));
                    uint v4170 = (v4169 & 65535u);
                    uint v4171 = (v3625 >> 16u);
                    uint v4216 = uint(asuint16(mad(asfloat16(uint16_t(v3675)), asfloat16(uint16_t(v1753)), asfloat16(uint16_t(v4171)))));
                    uint v4217 = (v4216 & 65535u);
                    uint v4218 = (v4217 << 16u);
                    uint v4219 = (v4170 | v4218);
                    uint v4220 = (v4219 & 65535u);
                    uint v4222 = (v4219 >> 16u);
                    uint v4267 = uint(asuint16((asfloat16(uint16_t(v4220)) + asfloat16(uint16_t(v4222)))));
                    uint v4268 = (v4267 & 65535u);
                    uint v4270 = (v823 & 65535u);
                    uint v4315 = uint(asuint16((asfloat16(uint16_t(v4268)) + asfloat16(uint16_t(v4270)))));
                    uint v4316 = (v4315 & 65535u);
                    uint v4317 = (v882 & 4294901760u);
                    uint v4318 = (v4317 | v4316);
                    uint v4362 = uint(asuint16((asfloat16(uint16_t(v3438)) * asfloat16(uint16_t(v1903)))));
                    uint v4363 = (v4362 & 65535u);
                    uint v4407 = uint(asuint16((asfloat16(uint16_t(v3485)) * asfloat16(uint16_t(v1950)))));
                    uint v4408 = (v4407 & 65535u);
                    uint v4409 = (v4408 << 16u);
                    uint v4410 = (v4363 | v4409);
                    uint v4411 = (v817 + v65);
                    uint v4412 = (v4411 << 3u);
                    uint v4413 = (v817 + 2u);
                    bool v4414 = (v817 == 6u);
                    uint v4415 = (v4410 & 65535u);
                    uint v4460 = uint(asuint16(mad(asfloat16(uint16_t(v3626)), asfloat16(uint16_t(v2001)), asfloat16(uint16_t(v4415)))));
                    uint v4461 = (v4460 & 65535u);
                    uint v4462 = (v4410 >> 16u);
                    uint v4507 = uint(asuint16(mad(asfloat16(uint16_t(v3675)), asfloat16(uint16_t(v2050)), asfloat16(uint16_t(v4462)))));
                    uint v4508 = (v4507 & 65535u);
                    uint v4509 = (v4508 << 16u);
                    uint v4510 = (v4461 | v4509);
                    uint v4511 = (v4510 & 65535u);
                    uint v4513 = (v4510 >> 16u);
                    uint v4558 = uint(asuint16((asfloat16(uint16_t(v4511)) + asfloat16(uint16_t(v4513)))));
                    uint v4559 = (v4558 & 65535u);
                    uint v4561 = (v822 & 65535u);
                    uint v4606 = uint(asuint16((asfloat16(uint16_t(v4559)) + asfloat16(uint16_t(v4561)))));
                    uint v4607 = (v4606 & 65535u);
                    uint v4608 = (v836 & 4294901760u);
                    v4609 = (v4608 | v4607);
                    uint v4610 = (2048u + v4412);
                    uint v4611 = (2056u + v4412);
                    uint v4612 = (v4610 >> 2u);
                    uint v4614 = g_lds[v4612];
                    uint v4615 = (v4412 + 2052u);
                    uint v4616 = (v4615 >> 2u);
                    uint v4618 = g_lds[v4616];
                    uint v4619 = (v4611 >> 2u);
                    uint v4621 = g_lds[v4619];
                    uint v4622 = (v4412 + 2060u);
                    uint v4623 = (v4622 >> 2u);
                    uint v4625 = g_lds[v4623];
                    uint v4626 = (v4614 >> 16u);
                    uint v4627 = (v4626 & 255u);
                    uint v4628 = (v4614 >> 24u);
                    uint v4629 = (v4628 << 8u);
                    uint v4630 = (v4627 | v4629);
                    uint v4631 = (v4618 >> 16u);
                    uint v4632 = (v4631 & 255u);
                    uint v4633 = (v4632 << 16u);
                    uint v4634 = (v4630 | v4633);
                    uint v4635 = (v4618 >> 24u);
                    uint v4636 = (v4635 << 24u);
                    uint v4637 = (v4634 | v4636);
                    uint v4638 = (v4614 & 255u);
                    uint v4639 = (v4614 >> 8u);
                    uint v4640 = (v4639 & 255u);
                    uint v4641 = (v4640 << 8u);
                    uint v4642 = (v4638 | v4641);
                    uint v4643 = (v4618 & 255u);
                    uint v4644 = (v4643 << 16u);
                    uint v4645 = (v4642 | v4644);
                    uint v4646 = (v4618 >> 8u);
                    uint v4647 = (v4646 & 255u);
                    uint v4648 = (v4647 << 24u);
                    uint v4649 = (v4645 | v4648);
                    uint v4650 = (v4637 & 65535u);
                    uint v4695 = uint(asuint16((asfloat16(uint16_t(v4650)) * asfloat16(uint16_t(v964)))));
                    uint v4696 = (v4695 & 65535u);
                    uint v4697 = (v4637 >> 16u);
                    uint v4742 = uint(asuint16((asfloat16(uint16_t(v4697)) * asfloat16(uint16_t(v1013)))));
                    uint v4743 = (v4742 & 65535u);
                    uint v4744 = (v4743 << 16u);
                    uint v4745 = (v4696 | v4744);
                    uint v4746 = (v4649 & 65535u);
                    uint v4748 = (v4745 & 65535u);
                    uint v4793 = uint(asuint16(mad(asfloat16(uint16_t(v4746)), asfloat16(uint16_t(v1064)), asfloat16(uint16_t(v4748)))));
                    uint v4794 = (v4793 & 65535u);
                    uint v4795 = (v4649 >> 16u);
                    uint v4797 = (v4745 >> 16u);
                    uint v4842 = uint(asuint16(mad(asfloat16(uint16_t(v4795)), asfloat16(uint16_t(v1115)), asfloat16(uint16_t(v4797)))));
                    uint v4843 = (v4842 & 65535u);
                    uint v4844 = (v4843 << 16u);
                    uint v4845 = (v4794 | v4844);
                    uint v4889 = uint(asuint16((asfloat16(uint16_t(v4650)) * asfloat16(uint16_t(v1608)))));
                    uint v4890 = (v4889 & 65535u);
                    uint v4934 = uint(asuint16((asfloat16(uint16_t(v4697)) * asfloat16(uint16_t(v1655)))));
                    uint v4935 = (v4934 & 65535u);
                    uint v4936 = (v4935 << 16u);
                    uint v4937 = (v4890 | v4936);
                    uint v4938 = (v4845 & 65535u);
                    uint v4940 = (v4845 >> 16u);
                    uint v4985 = uint(asuint16((asfloat16(uint16_t(v4938)) + asfloat16(uint16_t(v4940)))));
                    uint v4986 = (v4985 & 65535u);
                    uint v4988 = (v821 & 65535u);
                    uint v5033 = uint(asuint16((asfloat16(uint16_t(v4986)) + asfloat16(uint16_t(v4988)))));
                    uint v5034 = (v5033 & 65535u);
                    uint v5035 = (v925 & 4294901760u);
                    uint v5036 = (v5035 | v5034);
                    uint v5080 = uint(asuint16((asfloat16(uint16_t(v4650)) * asfloat16(uint16_t(v1289)))));
                    uint v5081 = (v5080 & 65535u);
                    uint v5125 = uint(asuint16((asfloat16(uint16_t(v4697)) * asfloat16(uint16_t(v1336)))));
                    uint v5126 = (v5125 & 65535u);
                    uint v5127 = (v5126 << 16u);
                    uint v5128 = (v5081 | v5127);
                    uint v5129 = (v5128 & 65535u);
                    uint v5174 = uint(asuint16(mad(asfloat16(uint16_t(v4746)), asfloat16(uint16_t(v1385)), asfloat16(uint16_t(v5129)))));
                    uint v5175 = (v5174 & 65535u);
                    uint v5176 = (v5128 >> 16u);
                    uint v5221 = uint(asuint16(mad(asfloat16(uint16_t(v4795)), asfloat16(uint16_t(v1434)), asfloat16(uint16_t(v5176)))));
                    uint v5222 = (v5221 & 65535u);
                    uint v5223 = (v5222 << 16u);
                    uint v5224 = (v5175 | v5223);
                    uint v5225 = (v5224 & 65535u);
                    uint v5227 = (v5224 >> 16u);
                    uint v5272 = uint(asuint16((asfloat16(uint16_t(v5225)) + asfloat16(uint16_t(v5227)))));
                    uint v5273 = (v5272 & 65535u);
                    uint v5275 = (v820 & 65535u);
                    uint v5320 = uint(asuint16((asfloat16(uint16_t(v5273)) + asfloat16(uint16_t(v5275)))));
                    uint v5321 = (v5320 & 65535u);
                    uint v5322 = (v1288 & 4294901760u);
                    uint v5323 = (v5322 | v5321);
                    uint v5324 = (v4937 & 65535u);
                    uint v5369 = uint(asuint16(mad(asfloat16(uint16_t(v4746)), asfloat16(uint16_t(v1704)), asfloat16(uint16_t(v5324)))));
                    uint v5370 = (v5369 & 65535u);
                    uint v5371 = (v4937 >> 16u);
                    uint v5416 = uint(asuint16(mad(asfloat16(uint16_t(v4795)), asfloat16(uint16_t(v1753)), asfloat16(uint16_t(v5371)))));
                    uint v5417 = (v5416 & 65535u);
                    uint v5418 = (v5417 << 16u);
                    uint v5419 = (v5370 | v5418);
                    uint v5420 = (v885 & 255u);
                    uint v5421 = (v885 >> 8u);
                    uint v5422 = (v5421 & 255u);
                    uint v5423 = (v5422 << 8u);
                    uint v5424 = (v5420 | v5423);
                    uint v5425 = (v889 & 255u);
                    uint v5426 = (v5425 << 16u);
                    uint v5427 = (v5424 | v5426);
                    uint v5428 = (v889 >> 8u);
                    uint v5429 = (v5428 & 255u);
                    uint v5430 = (v5429 << 24u);
                    uint v5431 = (v5427 | v5430);
                    uint v5432 = (v5419 & 65535u);
                    uint v5434 = (v5419 >> 16u);
                    uint v5479 = uint(asuint16((asfloat16(uint16_t(v5432)) + asfloat16(uint16_t(v5434)))));
                    uint v5480 = (v5479 & 65535u);
                    uint v5482 = (v819 & 65535u);
                    uint v5527 = uint(asuint16((asfloat16(uint16_t(v5480)) + asfloat16(uint16_t(v5482)))));
                    uint v5528 = (v5527 & 65535u);
                    uint v5529 = (v937 & 4294901760u);
                    uint v5530 = (v5529 | v5528);
                    uint v5574 = uint(asuint16((asfloat16(uint16_t(v4650)) * asfloat16(uint16_t(v1903)))));
                    uint v5575 = (v5574 & 65535u);
                    uint v5619 = uint(asuint16((asfloat16(uint16_t(v4697)) * asfloat16(uint16_t(v1950)))));
                    uint v5620 = (v5619 & 65535u);
                    uint v5621 = (v5620 << 16u);
                    uint v5622 = (v5575 | v5621);
                    uint v5623 = (v5622 & 65535u);
                    uint v5668 = uint(asuint16(mad(asfloat16(uint16_t(v4746)), asfloat16(uint16_t(v2001)), asfloat16(uint16_t(v5623)))));
                    uint v5669 = (v5668 & 65535u);
                    uint v5670 = (v5622 >> 16u);
                    uint v5715 = uint(asuint16(mad(asfloat16(uint16_t(v4795)), asfloat16(uint16_t(v2050)), asfloat16(uint16_t(v5670)))));
                    uint v5716 = (v5715 & 65535u);
                    uint v5717 = (v5716 << 16u);
                    uint v5718 = (v5669 | v5717);
                    uint v5719 = (v5718 & 65535u);
                    uint v5721 = (v5718 >> 16u);
                    uint v5766 = uint(asuint16((asfloat16(uint16_t(v5719)) + asfloat16(uint16_t(v5721)))));
                    uint v5767 = (v5766 & 65535u);
                    uint v5769 = (v818 & 65535u);
                    uint v5814 = uint(asuint16((asfloat16(uint16_t(v5767)) + asfloat16(uint16_t(v5769)))));
                    uint v5815 = (v5814 & 65535u);
                    uint v5816 = (v1508 & 4294901760u);
                    uint v5817 = (v5816 | v5815);
                    uint v5818 = (v842 + 256u);
                    uint v5819 = (v5818 >> 2u);
                    uint v5821 = g_lds[v5819];
                    uint v5822 = (v842 + 260u);
                    uint v5823 = (v5822 >> 2u);
                    uint v5825 = g_lds[v5823];
                    uint v5826 = (v842 + 320u);
                    uint v5827 = (v5826 >> 2u);
                    uint v5829 = g_lds[v5827];
                    uint v5830 = (v842 + 324u);
                    uint v5831 = (v5830 >> 2u);
                    uint v5833 = g_lds[v5831];
                    uint v5834 = (v842 + 384u);
                    uint v5835 = (v5834 >> 2u);
                    uint v5837 = g_lds[v5835];
                    uint v5838 = (v842 + 388u);
                    uint v5839 = (v5838 >> 2u);
                    uint v5841 = g_lds[v5839];
                    uint v5842 = (v842 + 448u);
                    uint v5843 = (v5842 >> 2u);
                    uint v5845 = g_lds[v5843];
                    uint v5846 = (v842 + 452u);
                    uint v5847 = (v5846 >> 2u);
                    uint v5849 = g_lds[v5847];
                    uint v5850 = (v5821 & 255u);
                    uint v5851 = (v5821 >> 8u);
                    uint v5852 = (v5851 & 255u);
                    uint v5853 = (v5852 << 8u);
                    uint v5854 = (v5850 | v5853);
                    uint v5855 = (v5837 & 255u);
                    uint v5856 = (v5855 << 16u);
                    uint v5857 = (v5854 | v5856);
                    uint v5858 = (v5837 >> 8u);
                    uint v5859 = (v5858 & 255u);
                    uint v5860 = (v5859 << 24u);
                    uint v5861 = (v5857 | v5860);
                    uint v5862 = (v5829 & 255u);
                    uint v5863 = (v5829 >> 8u);
                    uint v5864 = (v5863 & 255u);
                    uint v5865 = (v5864 << 8u);
                    uint v5866 = (v5862 | v5865);
                    uint v5867 = (v5845 & 255u);
                    uint v5868 = (v5867 << 16u);
                    uint v5869 = (v5866 | v5868);
                    uint v5870 = (v5845 >> 8u);
                    uint v5871 = (v5870 & 255u);
                    uint v5872 = (v5871 << 24u);
                    uint v5873 = (v5869 | v5872);
                    uint v5874 = (v5829 >> 16u);
                    uint v5875 = (v5874 & 255u);
                    uint v5876 = (v5829 >> 24u);
                    uint v5877 = (v5876 << 8u);
                    uint v5878 = (v5875 | v5877);
                    uint v5879 = (v5845 >> 16u);
                    uint v5880 = (v5879 & 255u);
                    uint v5881 = (v5880 << 16u);
                    uint v5882 = (v5878 | v5881);
                    uint v5883 = (v5845 >> 24u);
                    uint v5884 = (v5883 << 24u);
                    uint v5885 = (v5882 | v5884);
                    uint v5886 = (v5821 >> 16u);
                    uint v5887 = (v5886 & 255u);
                    uint v5888 = (v5821 >> 24u);
                    uint v5889 = (v5888 << 8u);
                    uint v5890 = (v5887 | v5889);
                    uint v5891 = (v5837 >> 16u);
                    uint v5892 = (v5891 & 255u);
                    uint v5893 = (v5892 << 16u);
                    uint v5894 = (v5890 | v5893);
                    uint v5895 = (v5837 >> 24u);
                    uint v5896 = (v5895 << 24u);
                    uint v5897 = (v5894 | v5896);
                    uint v5898 = (v5833 & 255u);
                    uint v5899 = (v5833 >> 8u);
                    uint v5900 = (v5899 & 255u);
                    uint v5901 = (v5900 << 8u);
                    uint v5902 = (v5898 | v5901);
                    uint v5903 = (v5849 & 255u);
                    uint v5904 = (v5903 << 16u);
                    uint v5905 = (v5902 | v5904);
                    uint v5906 = (v5849 >> 8u);
                    uint v5907 = (v5906 & 255u);
                    uint v5908 = (v5907 << 24u);
                    uint v5909 = (v5905 | v5908);
                    uint v5910 = (v5833 >> 16u);
                    uint v5911 = (v5910 & 255u);
                    uint v5912 = (v5833 >> 24u);
                    uint v5913 = (v5912 << 8u);
                    uint v5914 = (v5911 | v5913);
                    uint v5915 = (v5849 >> 16u);
                    uint v5916 = (v5915 & 255u);
                    uint v5917 = (v5916 << 16u);
                    uint v5918 = (v5914 | v5917);
                    uint v5919 = (v5849 >> 24u);
                    uint v5920 = (v5919 << 24u);
                    uint v5921 = (v5918 | v5920);
                    uint v5922 = (v3928 & 65535u);
                    uint v5924 = (v5873 & 65535u);
                    uint v5969 = uint(asuint16((asfloat16(uint16_t(v5922)) * asfloat16(uint16_t(v5924)))));
                    uint v5970 = (v5969 & 65535u);
                    uint v5971 = (v3928 >> 16u);
                    uint v5973 = (v5873 >> 16u);
                    uint v6018 = uint(asuint16((asfloat16(uint16_t(v5971)) * asfloat16(uint16_t(v5973)))));
                    uint v6019 = (v6018 & 65535u);
                    uint v6020 = (v6019 << 16u);
                    uint v6021 = (v5970 | v6020);
                    uint v6022 = (v5825 & 255u);
                    uint v6023 = (v5825 >> 8u);
                    uint v6024 = (v6023 & 255u);
                    uint v6025 = (v6024 << 8u);
                    uint v6026 = (v6022 | v6025);
                    uint v6027 = (v5841 & 255u);
                    uint v6028 = (v6027 << 16u);
                    uint v6029 = (v6026 | v6028);
                    uint v6030 = (v5841 >> 8u);
                    uint v6031 = (v6030 & 255u);
                    uint v6032 = (v6031 << 24u);
                    uint v6033 = (v6029 | v6032);
                    uint v6034 = (v5825 >> 16u);
                    uint v6035 = (v6034 & 255u);
                    uint v6036 = (v5825 >> 24u);
                    uint v6037 = (v6036 << 8u);
                    uint v6038 = (v6035 | v6037);
                    uint v6039 = (v5841 >> 16u);
                    uint v6040 = (v6039 & 255u);
                    uint v6041 = (v6040 << 16u);
                    uint v6042 = (v6038 | v6041);
                    uint v6043 = (v5841 >> 24u);
                    uint v6044 = (v6043 << 24u);
                    uint v6045 = (v6042 | v6044);
                    uint v6046 = (v2211 >> 16u);
                    uint v6047 = (v6046 & 255u);
                    uint v6048 = (v2211 >> 24u);
                    uint v6049 = (v6048 << 8u);
                    uint v6050 = (v6047 | v6049);
                    uint v6051 = (v2215 >> 16u);
                    uint v6052 = (v6051 & 255u);
                    uint v6053 = (v6052 << 16u);
                    uint v6054 = (v6050 | v6053);
                    uint v6055 = (v2215 >> 24u);
                    uint v6056 = (v6055 << 24u);
                    uint v6057 = (v6054 | v6056);
                    uint v6058 = (v5921 & 65535u);
                    uint v6103 = uint(asuint16((asfloat16(uint16_t(v5922)) * asfloat16(uint16_t(v6058)))));
                    uint v6104 = (v6103 & 65535u);
                    uint v6105 = (v5921 >> 16u);
                    uint v6150 = uint(asuint16((asfloat16(uint16_t(v5971)) * asfloat16(uint16_t(v6105)))));
                    uint v6151 = (v6150 & 65535u);
                    uint v6152 = (v6151 << 16u);
                    uint v6153 = (v6104 | v6152);
                    uint v6154 = (v5431 & 65535u);
                    uint v6156 = (v5861 & 65535u);
                    uint v6158 = (v6021 & 65535u);
                    uint v6203 = uint(asuint16(mad(asfloat16(uint16_t(v6154)), asfloat16(uint16_t(v6156)), asfloat16(uint16_t(v6158)))));
                    uint v6204 = (v6203 & 65535u);
                    uint v6205 = (v5431 >> 16u);
                    uint v6207 = (v5861 >> 16u);
                    uint v6209 = (v6021 >> 16u);
                    uint v6254 = uint(asuint16(mad(asfloat16(uint16_t(v6205)), asfloat16(uint16_t(v6207)), asfloat16(uint16_t(v6209)))));
                    uint v6255 = (v6254 & 65535u);
                    uint v6256 = (v6255 << 16u);
                    uint v6257 = (v6204 | v6256);
                    uint v6258 = (v5885 & 65535u);
                    uint v6303 = uint(asuint16((asfloat16(uint16_t(v5922)) * asfloat16(uint16_t(v6258)))));
                    uint v6304 = (v6303 & 65535u);
                    uint v6305 = (v5885 >> 16u);
                    uint v6350 = uint(asuint16((asfloat16(uint16_t(v5971)) * asfloat16(uint16_t(v6305)))));
                    uint v6351 = (v6350 & 65535u);
                    uint v6352 = (v6351 << 16u);
                    uint v6353 = (v6304 | v6352);
                    uint v6354 = (v6045 & 65535u);
                    uint v6356 = (v6153 & 65535u);
                    uint v6401 = uint(asuint16(mad(asfloat16(uint16_t(v6154)), asfloat16(uint16_t(v6354)), asfloat16(uint16_t(v6356)))));
                    uint v6402 = (v6401 & 65535u);
                    uint v6403 = (v6045 >> 16u);
                    uint v6405 = (v6153 >> 16u);
                    uint v6450 = uint(asuint16(mad(asfloat16(uint16_t(v6205)), asfloat16(uint16_t(v6403)), asfloat16(uint16_t(v6405)))));
                    uint v6451 = (v6450 & 65535u);
                    uint v6452 = (v6451 << 16u);
                    uint v6453 = (v6402 | v6452);
                    uint v6454 = (v6257 & 65535u);
                    uint v6456 = (v6257 >> 16u);
                    uint v6501 = uint(asuint16((asfloat16(uint16_t(v6454)) + asfloat16(uint16_t(v6456)))));
                    uint v6502 = (v6501 & 65535u);
                    uint v6503 = (v5897 & 65535u);
                    uint v6505 = (v6353 & 65535u);
                    uint v6550 = uint(asuint16(mad(asfloat16(uint16_t(v6154)), asfloat16(uint16_t(v6503)), asfloat16(uint16_t(v6505)))));
                    uint v6551 = (v6550 & 65535u);
                    uint v6552 = (v5897 >> 16u);
                    uint v6554 = (v6353 >> 16u);
                    uint v6599 = uint(asuint16(mad(asfloat16(uint16_t(v6205)), asfloat16(uint16_t(v6552)), asfloat16(uint16_t(v6554)))));
                    uint v6600 = (v6599 & 65535u);
                    uint v6601 = (v6600 << 16u);
                    uint v6602 = (v6551 | v6601);
                    uint v6603 = (v6453 & 65535u);
                    uint v6605 = (v6453 >> 16u);
                    uint v6650 = uint(asuint16((asfloat16(uint16_t(v6603)) + asfloat16(uint16_t(v6605)))));
                    uint v6651 = (v6650 & 65535u);
                    uint v6653 = (v1264 & 65535u);
                    uint v6698 = uint(asuint16((asfloat16(uint16_t(v6502)) + asfloat16(uint16_t(v6653)))));
                    uint v6699 = (v6698 & 65535u);
                    uint v6700 = (v1264 & 4294901760u);
                    v6701 = (v6700 | v6699);
                    uint v6702 = (v6602 & 65535u);
                    uint v6704 = (v6602 >> 16u);
                    uint v6749 = uint(asuint16((asfloat16(uint16_t(v6702)) + asfloat16(uint16_t(v6704)))));
                    uint v6750 = (v6749 & 65535u);
                    uint v6752 = (v2199 & 65535u);
                    uint v6797 = uint(asuint16((asfloat16(uint16_t(v6651)) + asfloat16(uint16_t(v6752)))));
                    v6798 = (v6797 & 65535u);
                    uint v6799 = (v2211 & 255u);
                    uint v6800 = (v2211 >> 8u);
                    uint v6801 = (v6800 & 255u);
                    uint v6802 = (v6801 << 8u);
                    uint v6803 = (v6799 | v6802);
                    uint v6804 = (v2215 & 255u);
                    uint v6805 = (v6804 << 16u);
                    uint v6806 = (v6803 | v6805);
                    uint v6807 = (v2215 >> 8u);
                    uint v6808 = (v6807 & 255u);
                    uint v6809 = (v6808 << 24u);
                    uint v6810 = (v6806 | v6809);
                    uint v6812 = (v1607 & 65535u);
                    uint v6857 = uint(asuint16((asfloat16(uint16_t(v6750)) + asfloat16(uint16_t(v6812)))));
                    uint v6858 = (v6857 & 65535u);
                    uint v6859 = (v1607 & 4294901760u);
                    v6860 = (v6859 | v6858);
                    uint v6861 = (v5909 & 65535u);
                    uint v6906 = uint(asuint16((asfloat16(uint16_t(v5922)) * asfloat16(uint16_t(v6861)))));
                    uint v6907 = (v6906 & 65535u);
                    uint v6908 = (v5909 >> 16u);
                    uint v6953 = uint(asuint16((asfloat16(uint16_t(v5971)) * asfloat16(uint16_t(v6908)))));
                    uint v6954 = (v6953 & 65535u);
                    uint v6955 = (v6954 << 16u);
                    uint v6956 = (v6907 | v6955);
                    uint v6957 = (v6033 & 65535u);
                    uint v6959 = (v6956 & 65535u);
                    uint v7004 = uint(asuint16(mad(asfloat16(uint16_t(v6154)), asfloat16(uint16_t(v6957)), asfloat16(uint16_t(v6959)))));
                    uint v7005 = (v7004 & 65535u);
                    uint v7006 = (v6033 >> 16u);
                    uint v7008 = (v6956 >> 16u);
                    uint v7053 = uint(asuint16(mad(asfloat16(uint16_t(v6205)), asfloat16(uint16_t(v7006)), asfloat16(uint16_t(v7008)))));
                    uint v7054 = (v7053 & 65535u);
                    uint v7055 = (v7054 << 16u);
                    uint v7056 = (v7005 | v7055);
                    uint v7057 = (v7056 & 65535u);
                    uint v7059 = (v7056 >> 16u);
                    uint v7104 = uint(asuint16((asfloat16(uint16_t(v7057)) + asfloat16(uint16_t(v7059)))));
                    uint v7105 = (v7104 & 65535u);
                    uint v7107 = (v1902 & 65535u);
                    uint v7152 = uint(asuint16((asfloat16(uint16_t(v7105)) + asfloat16(uint16_t(v7107)))));
                    uint v7153 = (v7152 & 65535u);
                    uint v7154 = (v6956 & 4294901760u);
                    v7155 = (v7154 | v7153);
                    uint v7156 = (v6057 & 65535u);
                    uint v7201 = uint(asuint16((asfloat16(uint16_t(v7156)) * asfloat16(uint16_t(v5924)))));
                    uint v7202 = (v7201 & 65535u);
                    uint v7203 = (v6057 >> 16u);
                    uint v7248 = uint(asuint16((asfloat16(uint16_t(v7203)) * asfloat16(uint16_t(v5973)))));
                    uint v7249 = (v7248 & 65535u);
                    uint v7250 = (v7249 << 16u);
                    uint v7251 = (v7202 | v7250);
                    uint v7252 = (v6810 & 65535u);
                    uint v7254 = (v7251 & 65535u);
                    uint v7299 = uint(asuint16(mad(asfloat16(uint16_t(v7252)), asfloat16(uint16_t(v6156)), asfloat16(uint16_t(v7254)))));
                    uint v7300 = (v7299 & 65535u);
                    uint v7301 = (v6810 >> 16u);
                    uint v7303 = (v7251 >> 16u);
                    uint v7348 = uint(asuint16(mad(asfloat16(uint16_t(v7301)), asfloat16(uint16_t(v6207)), asfloat16(uint16_t(v7303)))));
                    uint v7349 = (v7348 & 65535u);
                    uint v7350 = (v7349 << 16u);
                    uint v7351 = (v7300 | v7350);
                    uint v7352 = (v7351 & 65535u);
                    uint v7354 = (v7351 >> 16u);
                    uint v7399 = uint(asuint16((asfloat16(uint16_t(v7352)) + asfloat16(uint16_t(v7354)))));
                    uint v7400 = (v7399 & 65535u);
                    uint v7402 = (v2626 & 65535u);
                    uint v7447 = uint(asuint16((asfloat16(uint16_t(v7400)) + asfloat16(uint16_t(v7402)))));
                    uint v7448 = (v7447 & 65535u);
                    uint v7449 = (v3928 & 4294901760u);
                    v7450 = (v7449 | v7448);
                    uint v7494 = uint(asuint16((asfloat16(uint16_t(v7156)) * asfloat16(uint16_t(v6258)))));
                    uint v7495 = (v7494 & 65535u);
                    uint v7539 = uint(asuint16((asfloat16(uint16_t(v7203)) * asfloat16(uint16_t(v6305)))));
                    uint v7540 = (v7539 & 65535u);
                    uint v7541 = (v7540 << 16u);
                    uint v7542 = (v7495 | v7541);
                    uint v7543 = (v7542 & 65535u);
                    uint v7588 = uint(asuint16(mad(asfloat16(uint16_t(v7252)), asfloat16(uint16_t(v6503)), asfloat16(uint16_t(v7543)))));
                    uint v7589 = (v7588 & 65535u);
                    uint v7590 = (v7542 >> 16u);
                    uint v7635 = uint(asuint16(mad(asfloat16(uint16_t(v7301)), asfloat16(uint16_t(v6552)), asfloat16(uint16_t(v7590)))));
                    uint v7636 = (v7635 & 65535u);
                    uint v7637 = (v7636 << 16u);
                    uint v7638 = (v7589 | v7637);
                    uint v7639 = (v7638 & 65535u);
                    uint v7641 = (v7638 >> 16u);
                    uint v7686 = uint(asuint16((asfloat16(uint16_t(v7639)) + asfloat16(uint16_t(v7641)))));
                    uint v7687 = (v7686 & 65535u);
                    uint v7689 = (v3007 & 65535u);
                    uint v7734 = uint(asuint16((asfloat16(uint16_t(v7687)) + asfloat16(uint16_t(v7689)))));
                    uint v7735 = (v7734 & 65535u);
                    uint v7736 = (v5431 & 4294901760u);
                    v7737 = (v7736 | v7735);
                    uint v7781 = uint(asuint16((asfloat16(uint16_t(v7156)) * asfloat16(uint16_t(v6861)))));
                    uint v7782 = (v7781 & 65535u);
                    uint v7826 = uint(asuint16((asfloat16(uint16_t(v7203)) * asfloat16(uint16_t(v6908)))));
                    uint v7827 = (v7826 & 65535u);
                    uint v7828 = (v7827 << 16u);
                    uint v7829 = (v7782 | v7828);
                    uint v7830 = (v7829 & 65535u);
                    uint v7875 = uint(asuint16(mad(asfloat16(uint16_t(v7252)), asfloat16(uint16_t(v6957)), asfloat16(uint16_t(v7830)))));
                    uint v7876 = (v7875 & 65535u);
                    uint v7877 = (v7829 >> 16u);
                    uint v7922 = uint(asuint16(mad(asfloat16(uint16_t(v7301)), asfloat16(uint16_t(v7006)), asfloat16(uint16_t(v7877)))));
                    uint v7923 = (v7922 & 65535u);
                    uint v7924 = (v7923 << 16u);
                    uint v7925 = (v7876 | v7924);
                    uint v7926 = (v7925 & 65535u);
                    uint v7928 = (v7925 >> 16u);
                    uint v7973 = uint(asuint16((asfloat16(uint16_t(v7926)) + asfloat16(uint16_t(v7928)))));
                    uint v7974 = (v7973 & 65535u);
                    uint v7976 = (v3202 & 65535u);
                    uint v8021 = uint(asuint16((asfloat16(uint16_t(v7974)) + asfloat16(uint16_t(v7976)))));
                    uint v8022 = (v8021 & 65535u);
                    uint v8023 = (v3202 & 4294901760u);
                    v8024 = (v8023 | v8022);
                    uint v8068 = uint(asuint16((asfloat16(uint16_t(v7156)) * asfloat16(uint16_t(v6058)))));
                    uint v8069 = (v8068 & 65535u);
                    uint v8113 = uint(asuint16((asfloat16(uint16_t(v7203)) * asfloat16(uint16_t(v6105)))));
                    uint v8114 = (v8113 & 65535u);
                    uint v8115 = (v8114 << 16u);
                    uint v8116 = (v8069 | v8115);
                    uint v8117 = (v3409 >> 16u);
                    uint v8118 = (v8117 & 255u);
                    uint v8119 = (v3409 >> 24u);
                    uint v8120 = (v8119 << 8u);
                    uint v8121 = (v8118 | v8120);
                    uint v8122 = (v3413 >> 16u);
                    uint v8123 = (v8122 & 255u);
                    uint v8124 = (v8123 << 16u);
                    uint v8125 = (v8121 | v8124);
                    uint v8126 = (v3413 >> 24u);
                    uint v8127 = (v8126 << 24u);
                    uint v8128 = (v8125 | v8127);
                    uint v8129 = (v8116 & 65535u);
                    uint v8174 = uint(asuint16(mad(asfloat16(uint16_t(v7252)), asfloat16(uint16_t(v6354)), asfloat16(uint16_t(v8129)))));
                    uint v8175 = (v8174 & 65535u);
                    uint v8176 = (v8116 >> 16u);
                    uint v8221 = uint(asuint16(mad(asfloat16(uint16_t(v7301)), asfloat16(uint16_t(v6403)), asfloat16(uint16_t(v8176)))));
                    uint v8222 = (v8221 & 65535u);
                    uint v8223 = (v8222 << 16u);
                    uint v8224 = (v8175 | v8223);
                    uint v8225 = (v8128 & 65535u);
                    uint v8270 = uint(asuint16((asfloat16(uint16_t(v8225)) * asfloat16(uint16_t(v5924)))));
                    uint v8271 = (v8270 & 65535u);
                    uint v8272 = (v8128 >> 16u);
                    uint v8317 = uint(asuint16((asfloat16(uint16_t(v8272)) * asfloat16(uint16_t(v5973)))));
                    uint v8318 = (v8317 & 65535u);
                    uint v8319 = (v8318 << 16u);
                    uint v8320 = (v8271 | v8319);
                    uint v8364 = uint(asuint16((asfloat16(uint16_t(v8225)) * asfloat16(uint16_t(v6258)))));
                    uint v8365 = (v8364 & 65535u);
                    uint v8409 = uint(asuint16((asfloat16(uint16_t(v8272)) * asfloat16(uint16_t(v6305)))));
                    uint v8410 = (v8409 & 65535u);
                    uint v8411 = (v8410 << 16u);
                    uint v8412 = (v8365 | v8411);
                    uint v8413 = (v8224 & 65535u);
                    uint v8415 = (v8224 >> 16u);
                    uint v8460 = uint(asuint16((asfloat16(uint16_t(v8413)) + asfloat16(uint16_t(v8415)))));
                    uint v8461 = (v8460 & 65535u);
                    uint v8463 = (v3397 & 65535u);
                    uint v8508 = uint(asuint16((asfloat16(uint16_t(v8461)) + asfloat16(uint16_t(v8463)))));
                    uint v8509 = (v8508 & 65535u);
                    uint v8510 = (v3625 & 4294901760u);
                    v8511 = (v8510 | v8509);
                    uint v8512 = (v3409 & 255u);
                    uint v8513 = (v3409 >> 8u);
                    uint v8514 = (v8513 & 255u);
                    uint v8515 = (v8514 << 8u);
                    uint v8516 = (v8512 | v8515);
                    uint v8517 = (v3413 & 255u);
                    uint v8518 = (v8517 << 16u);
                    uint v8519 = (v8516 | v8518);
                    uint v8520 = (v3413 >> 8u);
                    uint v8521 = (v8520 & 255u);
                    uint v8522 = (v8521 << 24u);
                    uint v8523 = (v8519 | v8522);
                    uint v8524 = (v4621 & 255u);
                    uint v8525 = (v4621 >> 8u);
                    uint v8526 = (v8525 & 255u);
                    uint v8527 = (v8526 << 8u);
                    uint v8528 = (v8524 | v8527);
                    uint v8529 = (v4625 & 255u);
                    uint v8530 = (v8529 << 16u);
                    uint v8531 = (v8528 | v8530);
                    uint v8532 = (v4625 >> 8u);
                    uint v8533 = (v8532 & 255u);
                    uint v8534 = (v8533 << 24u);
                    uint v8535 = (v8531 | v8534);
                    uint v8536 = (v8523 & 65535u);
                    uint v8538 = (v8320 & 65535u);
                    uint v8583 = uint(asuint16(mad(asfloat16(uint16_t(v8536)), asfloat16(uint16_t(v6156)), asfloat16(uint16_t(v8538)))));
                    uint v8584 = (v8583 & 65535u);
                    uint v8585 = (v8523 >> 16u);
                    uint v8587 = (v8320 >> 16u);
                    uint v8632 = uint(asuint16(mad(asfloat16(uint16_t(v8585)), asfloat16(uint16_t(v6207)), asfloat16(uint16_t(v8587)))));
                    uint v8633 = (v8632 & 65535u);
                    uint v8634 = (v8633 << 16u);
                    uint v8635 = (v8584 | v8634);
                    uint v8636 = (v8635 & 65535u);
                    uint v8638 = (v8635 >> 16u);
                    uint v8683 = uint(asuint16((asfloat16(uint16_t(v8636)) + asfloat16(uint16_t(v8638)))));
                    uint v8684 = (v8683 & 65535u);
                    uint v8685 = (v8412 & 65535u);
                    uint v8730 = uint(asuint16(mad(asfloat16(uint16_t(v8536)), asfloat16(uint16_t(v6503)), asfloat16(uint16_t(v8685)))));
                    uint v8731 = (v8730 & 65535u);
                    uint v8732 = (v8412 >> 16u);
                    uint v8777 = uint(asuint16(mad(asfloat16(uint16_t(v8585)), asfloat16(uint16_t(v6552)), asfloat16(uint16_t(v8732)))));
                    uint v8778 = (v8777 & 65535u);
                    uint v8779 = (v8778 << 16u);
                    uint v8780 = (v8731 | v8779);
                    uint v8781 = (v4621 >> 16u);
                    uint v8782 = (v8781 & 255u);
                    uint v8783 = (v4621 >> 24u);
                    uint v8784 = (v8783 << 8u);
                    uint v8785 = (v8782 | v8784);
                    uint v8786 = (v4625 >> 16u);
                    uint v8787 = (v8786 & 255u);
                    uint v8788 = (v8787 << 16u);
                    uint v8789 = (v8785 | v8788);
                    uint v8790 = (v4625 >> 24u);
                    uint v8791 = (v8790 << 24u);
                    uint v8792 = (v8789 | v8791);
                    uint v8794 = (v3824 & 65535u);
                    uint v8839 = uint(asuint16((asfloat16(uint16_t(v8684)) + asfloat16(uint16_t(v8794)))));
                    v8840 = (v8839 & 65535u);
                    uint v8841 = (v8780 & 65535u);
                    uint v8843 = (v8780 >> 16u);
                    uint v8888 = uint(asuint16((asfloat16(uint16_t(v8841)) + asfloat16(uint16_t(v8843)))));
                    uint v8889 = (v8888 & 65535u);
                    uint v8891 = (v4123 & 65535u);
                    uint v8936 = uint(asuint16((asfloat16(uint16_t(v8889)) + asfloat16(uint16_t(v8891)))));
                    uint v8937 = (v8936 & 65535u);
                    uint v8938 = (v5841 & 4294901760u);
                    v8939 = (v8938 | v8937);
                    uint v8983 = uint(asuint16((asfloat16(uint16_t(v8225)) * asfloat16(uint16_t(v6861)))));
                    uint v8984 = (v8983 & 65535u);
                    uint v9028 = uint(asuint16((asfloat16(uint16_t(v8272)) * asfloat16(uint16_t(v6908)))));
                    uint v9029 = (v9028 & 65535u);
                    uint v9030 = (v9029 << 16u);
                    uint v9031 = (v8984 | v9030);
                    uint v9032 = (v9031 & 65535u);
                    uint v9077 = uint(asuint16(mad(asfloat16(uint16_t(v8536)), asfloat16(uint16_t(v6957)), asfloat16(uint16_t(v9032)))));
                    uint v9078 = (v9077 & 65535u);
                    uint v9079 = (v9031 >> 16u);
                    uint v9124 = uint(asuint16(mad(asfloat16(uint16_t(v8585)), asfloat16(uint16_t(v7006)), asfloat16(uint16_t(v9079)))));
                    uint v9125 = (v9124 & 65535u);
                    uint v9126 = (v9125 << 16u);
                    uint v9127 = (v9078 | v9126);
                    uint v9128 = (v9127 & 65535u);
                    uint v9130 = (v9127 >> 16u);
                    uint v9175 = uint(asuint16((asfloat16(uint16_t(v9128)) + asfloat16(uint16_t(v9130)))));
                    uint v9176 = (v9175 & 65535u);
                    uint v9178 = (v4318 & 65535u);
                    uint v9223 = uint(asuint16((asfloat16(uint16_t(v9176)) + asfloat16(uint16_t(v9178)))));
                    uint v9224 = (v9223 & 65535u);
                    uint v9225 = (v5837 & 4294901760u);
                    v9226 = (v9225 | v9224);
                    uint v9270 = uint(asuint16((asfloat16(uint16_t(v8225)) * asfloat16(uint16_t(v6058)))));
                    uint v9271 = (v9270 & 65535u);
                    uint v9315 = uint(asuint16((asfloat16(uint16_t(v8272)) * asfloat16(uint16_t(v6105)))));
                    uint v9316 = (v9315 & 65535u);
                    uint v9317 = (v9316 << 16u);
                    uint v9318 = (v9271 | v9317);
                    uint v9319 = (v9318 & 65535u);
                    uint v9364 = uint(asuint16(mad(asfloat16(uint16_t(v8536)), asfloat16(uint16_t(v6354)), asfloat16(uint16_t(v9319)))));
                    uint v9365 = (v9364 & 65535u);
                    uint v9366 = (v9318 >> 16u);
                    uint v9411 = uint(asuint16(mad(asfloat16(uint16_t(v8585)), asfloat16(uint16_t(v6403)), asfloat16(uint16_t(v9366)))));
                    uint v9412 = (v9411 & 65535u);
                    uint v9413 = (v9412 << 16u);
                    uint v9414 = (v9365 | v9413);
                    uint v9415 = (v9414 & 65535u);
                    uint v9417 = (v9414 >> 16u);
                    uint v9462 = uint(asuint16((asfloat16(uint16_t(v9415)) + asfloat16(uint16_t(v9417)))));
                    uint v9463 = (v9462 & 65535u);
                    uint v9465 = (v4609 & 65535u);
                    uint v9510 = uint(asuint16((asfloat16(uint16_t(v9463)) + asfloat16(uint16_t(v9465)))));
                    uint v9511 = (v9510 & 65535u);
                    uint v9512 = (v9318 & 4294901760u);
                    v9513 = (v9512 | v9511);
                    uint v9514 = (v8792 & 65535u);
                    uint v9559 = uint(asuint16((asfloat16(uint16_t(v9514)) * asfloat16(uint16_t(v5924)))));
                    uint v9560 = (v9559 & 65535u);
                    uint v9561 = (v8792 >> 16u);
                    uint v9606 = uint(asuint16((asfloat16(uint16_t(v9561)) * asfloat16(uint16_t(v5973)))));
                    uint v9607 = (v9606 & 65535u);
                    uint v9608 = (v9607 << 16u);
                    uint v9609 = (v9560 | v9608);
                    uint v9610 = (v8535 & 65535u);
                    uint v9612 = (v9609 & 65535u);
                    uint v9657 = uint(asuint16(mad(asfloat16(uint16_t(v9610)), asfloat16(uint16_t(v6156)), asfloat16(uint16_t(v9612)))));
                    uint v9658 = (v9657 & 65535u);
                    uint v9659 = (v8535 >> 16u);
                    uint v9661 = (v9609 >> 16u);
                    uint v9706 = uint(asuint16(mad(asfloat16(uint16_t(v9659)), asfloat16(uint16_t(v6207)), asfloat16(uint16_t(v9661)))));
                    uint v9707 = (v9706 & 65535u);
                    uint v9708 = (v9707 << 16u);
                    uint v9709 = (v9658 | v9708);
                    uint v9710 = (v9709 & 65535u);
                    uint v9712 = (v9709 >> 16u);
                    uint v9757 = uint(asuint16((asfloat16(uint16_t(v9710)) + asfloat16(uint16_t(v9712)))));
                    uint v9758 = (v9757 & 65535u);
                    uint v9760 = (v5036 & 65535u);
                    uint v9805 = uint(asuint16((asfloat16(uint16_t(v9758)) + asfloat16(uint16_t(v9760)))));
                    uint v9806 = (v9805 & 65535u);
                    uint v9807 = (v8128 & 4294901760u);
                    v9808 = (v9807 | v9806);
                    uint v9852 = uint(asuint16((asfloat16(uint16_t(v9514)) * asfloat16(uint16_t(v6258)))));
                    uint v9853 = (v9852 & 65535u);
                    uint v9897 = uint(asuint16((asfloat16(uint16_t(v9561)) * asfloat16(uint16_t(v6305)))));
                    uint v9898 = (v9897 & 65535u);
                    uint v9899 = (v9898 << 16u);
                    uint v9900 = (v9853 | v9899);
                    uint v9901 = (v9900 & 65535u);
                    uint v9946 = uint(asuint16(mad(asfloat16(uint16_t(v9610)), asfloat16(uint16_t(v6503)), asfloat16(uint16_t(v9901)))));
                    uint v9947 = (v9946 & 65535u);
                    uint v9948 = (v9900 >> 16u);
                    uint v9993 = uint(asuint16(mad(asfloat16(uint16_t(v9659)), asfloat16(uint16_t(v6552)), asfloat16(uint16_t(v9948)))));
                    uint v9994 = (v9993 & 65535u);
                    uint v9995 = (v9994 << 16u);
                    uint v9996 = (v9947 | v9995);
                    uint v9997 = (v9996 & 65535u);
                    uint v9999 = (v9996 >> 16u);
                    uint v10044 = uint(asuint16((asfloat16(uint16_t(v9997)) + asfloat16(uint16_t(v9999)))));
                    uint v10045 = (v10044 & 65535u);
                    uint v10089 = uint(asuint16((asfloat16(uint16_t(v9514)) * asfloat16(uint16_t(v6861)))));
                    uint v10090 = (v10089 & 65535u);
                    uint v10134 = uint(asuint16((asfloat16(uint16_t(v9561)) * asfloat16(uint16_t(v6908)))));
                    uint v10135 = (v10134 & 65535u);
                    uint v10136 = (v10135 << 16u);
                    uint v10137 = (v10090 | v10136);
                    uint v10139 = (v5323 & 65535u);
                    uint v10184 = uint(asuint16((asfloat16(uint16_t(v10045)) + asfloat16(uint16_t(v10139)))));
                    uint v10185 = (v10184 & 65535u);
                    uint v10186 = (v5885 & 4294901760u);
                    v10187 = (v10186 | v10185);
                    uint v10188 = (v10137 & 65535u);
                    uint v10233 = uint(asuint16(mad(asfloat16(uint16_t(v9610)), asfloat16(uint16_t(v6957)), asfloat16(uint16_t(v10188)))));
                    uint v10234 = (v10233 & 65535u);
                    uint v10235 = (v10137 >> 16u);
                    uint v10280 = uint(asuint16(mad(asfloat16(uint16_t(v9659)), asfloat16(uint16_t(v7006)), asfloat16(uint16_t(v10235)))));
                    uint v10281 = (v10280 & 65535u);
                    uint v10282 = (v10281 << 16u);
                    uint v10283 = (v10234 | v10282);
                    uint v10284 = (v10283 & 65535u);
                    uint v10286 = (v10283 >> 16u);
                    uint v10331 = uint(asuint16((asfloat16(uint16_t(v10284)) + asfloat16(uint16_t(v10286)))));
                    uint v10332 = (v10331 & 65535u);
                    uint v10334 = (v5530 & 65535u);
                    uint v10379 = uint(asuint16((asfloat16(uint16_t(v10332)) + asfloat16(uint16_t(v10334)))));
                    uint v10380 = (v10379 & 65535u);
                    uint v10381 = (v9900 & 4294901760u);
                    v10382 = (v10381 | v10380);
                    uint v10426 = uint(asuint16((asfloat16(uint16_t(v9514)) * asfloat16(uint16_t(v6058)))));
                    uint v10427 = (v10426 & 65535u);
                    uint v10471 = uint(asuint16((asfloat16(uint16_t(v9561)) * asfloat16(uint16_t(v6105)))));
                    uint v10472 = (v10471 & 65535u);
                    uint v10473 = (v10472 << 16u);
                    uint v10474 = (v10427 | v10473);
                    uint v10475 = (v10474 & 65535u);
                    uint v10520 = uint(asuint16(mad(asfloat16(uint16_t(v9610)), asfloat16(uint16_t(v6354)), asfloat16(uint16_t(v10475)))));
                    uint v10521 = (v10520 & 65535u);
                    uint v10522 = (v10474 >> 16u);
                    uint v10567 = uint(asuint16(mad(asfloat16(uint16_t(v9659)), asfloat16(uint16_t(v6403)), asfloat16(uint16_t(v10522)))));
                    uint v10568 = (v10567 & 65535u);
                    uint v10569 = (v10568 << 16u);
                    uint v10570 = (v10521 | v10569);
                    uint v10571 = (v10570 & 65535u);
                    uint v10573 = (v10570 >> 16u);
                    uint v10618 = uint(asuint16((asfloat16(uint16_t(v10571)) + asfloat16(uint16_t(v10573)))));
                    uint v10619 = (v10618 & 65535u);
                    uint v10621 = (v5817 & 65535u);
                    uint v10666 = uint(asuint16((asfloat16(uint16_t(v10619)) + asfloat16(uint16_t(v10621)))));
                    v10667 = (v10666 & 65535u);
                    if (v4414) {
                        break;
                    } else {
                        uint _t262 = v4413;
                        uint _t263 = v10667;
                        uint _t264 = v10382;
                        uint _t265 = v10187;
                        uint _t266 = v9808;
                        uint _t267 = v9513;
                        uint _t268 = v9226;
                        uint _t269 = v8939;
                        uint _t270 = v8840;
                        uint _t271 = v8511;
                        uint _t272 = v8024;
                        uint _t273 = v7737;
                        uint _t274 = v7450;
                        uint _t275 = v6798;
                        uint _t276 = v7155;
                        uint _t277 = v6860;
                        uint _t278 = v6701;
                        uint _t279 = v1902;
                        uint _t280 = v3007;
                        uint _t281 = v4609;
                        uint _t282 = v3397;
                        v817 = _t262;
                        v818 = _t263;
                        v819 = _t264;
                        v820 = _t265;
                        v821 = _t266;
                        v822 = _t267;
                        v823 = _t268;
                        v824 = _t269;
                        v825 = _t270;
                        v826 = _t271;
                        v827 = _t272;
                        v828 = _t273;
                        v829 = _t274;
                        v830 = _t275;
                        v831 = _t276;
                        v832 = _t277;
                        v833 = _t278;
                        v834 = _t279;
                        v835 = _t280;
                        v836 = _t281;
                        v837 = _t282;
                        continue;
                    }
                }
                _t41 = 10668u;
            }
            if (_t41 == 10668u)
            {
                uint v10669 = (v153 + 32u);
                bool v10670 = (v10669 >= v47);
                uint v10671 = (v152 + 1u);
                bool v10672 = (v10671 >= 4096u);
                bool v10673 = (v10670 || v10672);
                if (v10673) {
                    break;
                } else {
                    uint _t283 = v10671;
                    uint _t284 = v10669;
                    uint _t285 = v10667;
                    uint _t286 = v10382;
                    uint _t287 = v10187;
                    uint _t288 = v9808;
                    uint _t289 = v9513;
                    uint _t290 = v9226;
                    uint _t291 = v8939;
                    uint _t292 = v8840;
                    uint _t293 = v8511;
                    uint _t294 = v8024;
                    uint _t295 = v7737;
                    uint _t296 = v7450;
                    uint _t297 = v6798;
                    uint _t298 = v7155;
                    uint _t299 = v6860;
                    uint _t300 = v6701;
                    uint _t301 = v1902;
                    uint _t302 = v3007;
                    uint _t303 = v4609;
                    uint _t304 = v3397;
                    v152 = _t283;
                    v153 = _t284;
                    v154 = _t285;
                    v155 = _t286;
                    v156 = _t287;
                    v157 = _t288;
                    v158 = _t289;
                    v159 = _t290;
                    v160 = _t291;
                    v161 = _t292;
                    v162 = _t293;
                    v163 = _t294;
                    v164 = _t295;
                    v165 = _t296;
                    v166 = _t297;
                    v167 = _t298;
                    v168 = _t299;
                    v169 = _t300;
                    v170 = _t301;
                    v171 = _t302;
                    v172 = _t303;
                    v173 = _t304;
                    continue;
                }
            }
        }
        uint _t305 = v70;
        uint _t306 = v61;
        uint _t307 = v10667;
        uint _t308 = v10382;
        uint _t309 = v10187;
        uint _t310 = v9808;
        uint _t311 = v9513;
        uint _t312 = v9226;
        uint _t313 = v8939;
        uint _t314 = v8840;
        uint _t315 = v8511;
        uint _t316 = v8024;
        uint _t317 = v7737;
        uint _t318 = v7450;
        uint _t319 = v6798;
        uint _t320 = v7155;
        uint _t321 = v6860;
        uint _t322 = v6701;
        v10683 = _t305;
        v10684 = _t306;
        v10685 = _t307;
        v10686 = _t308;
        v10687 = _t309;
        v10688 = _t310;
        v10689 = _t311;
        v10690 = _t312;
        v10691 = _t313;
        v10692 = _t314;
        v10693 = _t315;
        v10694 = _t316;
        v10695 = _t317;
        v10696 = _t318;
        v10697 = _t319;
        v10698 = _t320;
        v10699 = _t321;
        v10700 = _t322;
    }
    bool v10701 = (v34 <= v10684);
    v10702 = (v40 <= v10683);
    bool v10703 = (v10702 || v10701);
    if (!(v10703))
    {
        uint v10705 = min(v25, 2147483584u);
        float4 v10706 = asfloat(h_ByteAddressBuffer(v26).Load4(v10705));
        float v10707 = v10706.x;
        uint v10709 = asuint(v10707);
        uint v10710 = (v40 * v10684);
        uint v10711 = (1u | v10683);
        v10712 = (v10710 + v10683);
        v10713 = (v10709 << 3u);
        uint v10714 = (v10713 + v10712);
        uint v10722 = asuint(asfloat(h_t252_0));
        v10723 = min(v10722, NULL_SLOT);
        uint v10726 = min(v10714, 134217727u);
        uint4 v10727 = h_RWBuffer_uint4(v10723).Load(int(v10726));
        uint v10728 = v10727.x;
        uint v10729 = (v10728 & 65535u);
        uint v10731 = (v10700 & 65535u);
        uint v10776 = uint(asuint16((asfloat16(uint16_t(v10729)) + asfloat16(uint16_t(v10731)))));
        uint v10777 = (v10776 & 65535u);
        uint v10778 = (v10777 << 16u);
        uint v10779 = (v10777 | v10778);
        uint v10780 = (v10779 & 65535u);
        uint v10781 = (v10779 >> 16u);
        h_RWBuffer_uint4(v10723)[v10726] = uint4(v10780, v10781, v10780, v10781);
        bool v10782 = (v40 > v10711);
        if (v10782)
        {
            uint v10784 = (1u | v10712);
            uint v10785 = (2u | v10683);
            v10786 = (v10713 + v10784);
            uint v10787 = min(v10786, 134217727u);
            uint4 v10788 = h_RWBuffer_uint4(v10723).Load(int(v10787));
            uint v10789 = v10788.x;
            uint v10790 = (v10789 & 65535u);
            uint v10792 = (v10699 & 65535u);
            uint v10837 = uint(asuint16((asfloat16(uint16_t(v10790)) + asfloat16(uint16_t(v10792)))));
            uint v10838 = (v10837 & 65535u);
            uint v10839 = (v10838 << 16u);
            uint v10840 = (v10838 | v10839);
            uint v10841 = (v10840 & 65535u);
            uint v10842 = (v10840 >> 16u);
            h_RWBuffer_uint4(v10723)[v10787] = uint4(v10841, v10842, v10841, v10842);
            bool v10843 = (v40 > v10785);
            if (v10843)
            {
                uint v10845 = (v10786 + 1u);
                uint v10846 = (3u | v10683);
                uint v10847 = min(v10845, 134217727u);
                uint4 v10848 = h_RWBuffer_uint4(v10723).Load(int(v10847));
                uint v10849 = v10848.x;
                uint v10850 = (v10849 & 65535u);
                uint v10852 = (v10698 & 65535u);
                uint v10897 = uint(asuint16((asfloat16(uint16_t(v10850)) + asfloat16(uint16_t(v10852)))));
                uint v10898 = (v10897 & 65535u);
                uint v10899 = (v10898 << 16u);
                uint v10900 = (v10898 | v10899);
                uint v10901 = (v10900 & 65535u);
                uint v10902 = (v10900 >> 16u);
                h_RWBuffer_uint4(v10723)[v10847] = uint4(v10901, v10902, v10901, v10902);
                bool v10903 = (v40 > v10846);
                if (v10903)
                {
                    uint v10905 = (3u | v10712);
                    uint v10906 = (v10713 + v10905);
                    uint v10907 = min(v10906, 134217727u);
                    uint4 v10908 = h_RWBuffer_uint4(v10723).Load(int(v10907));
                    uint v10909 = v10908.x;
                    uint v10910 = (v10909 & 65535u);
                    uint v10912 = (v10697 & 65535u);
                    uint v10957 = uint(asuint16((asfloat16(uint16_t(v10910)) + asfloat16(uint16_t(v10912)))));
                    uint v10958 = (v10957 & 65535u);
                    uint v10959 = (v10958 << 16u);
                    uint v10960 = (v10958 | v10959);
                    uint v10961 = (v10960 & 65535u);
                    uint v10962 = (v10960 >> 16u);
                    h_RWBuffer_uint4(v10723)[v10907] = uint4(v10961, v10962, v10961, v10962);
                }
            }
        }
    }
    v10964 = (1u | v10684);
    bool v10965 = (v34 <= v10964);
    bool v10966 = (v10965 || v10702);
    if (!(v10966))
    {
        uint v10968 = min(v25, 2147483584u);
        float4 v10969 = asfloat(h_ByteAddressBuffer(v26).Load4(v10968));
        float v10970 = v10969.x;
        uint v10972 = asuint(v10970);
        uint v10973 = (v40 * v10964);
        uint v10974 = (1u | v10683);
        uint v10975 = (v10973 + v10683);
        uint v10976 = (v10972 << 3u);
        v10977 = (v10976 + v10975);
        uint v10985 = asuint(asfloat(h_t252_0));
        v10986 = min(v10985, NULL_SLOT);
        uint v10989 = min(v10977, 134217727u);
        uint4 v10990 = h_RWBuffer_uint4(v10986).Load(int(v10989));
        uint v10991 = v10990.x;
        uint v10992 = (v10991 & 65535u);
        uint v10994 = (v10696 & 65535u);
        uint v11039 = uint(asuint16((asfloat16(uint16_t(v10992)) + asfloat16(uint16_t(v10994)))));
        uint v11040 = (v11039 & 65535u);
        uint v11041 = (v11040 << 16u);
        uint v11042 = (v11040 | v11041);
        uint v11043 = (v11042 & 65535u);
        uint v11044 = (v11042 >> 16u);
        h_RWBuffer_uint4(v10986)[v10989] = uint4(v11043, v11044, v11043, v11044);
        bool v11045 = (v40 > v10974);
        if (v11045)
        {
            uint v11047 = (v10977 + 1u);
            uint v11048 = (2u | v10683);
            uint v11049 = min(v11047, 134217727u);
            uint4 v11050 = h_RWBuffer_uint4(v10986).Load(int(v11049));
            uint v11051 = v11050.x;
            uint v11052 = (v11051 & 65535u);
            uint v11054 = (v10695 & 65535u);
            uint v11099 = uint(asuint16((asfloat16(uint16_t(v11052)) + asfloat16(uint16_t(v11054)))));
            uint v11100 = (v11099 & 65535u);
            uint v11101 = (v11100 << 16u);
            v11102 = (v11100 | v11101);
            uint v11103 = (v11102 & 65535u);
            uint v11104 = (v11102 >> 16u);
            h_RWBuffer_uint4(v10986)[v11049] = uint4(v11103, v11104, v11103, v11104);
            bool v11105 = (v40 > v11048);
            if (v11105)
            {
                uint v11107 = (v10977 + 2u);
                uint v11108 = min(v11107, 134217727u);
                uint4 v11109 = h_RWBuffer_uint4(v10986).Load(int(v11108));
                uint v11110 = v11109.x;
                uint v11111 = (v11110 & 65535u);
                uint v11113 = (v10694 & 65535u);
                uint v11158 = uint(asuint16((asfloat16(uint16_t(v11111)) + asfloat16(uint16_t(v11113)))));
                uint v11159 = (v11158 & 65535u);
                uint v11160 = (v11102 & 4294901760u);
                uint v11161 = (v11160 | v11159);
                uint v11162 = (3u | v10683);
                uint v11163 = (v11161 & 65535u);
                uint v11164 = (v11163 << 16u);
                uint v11165 = (v11163 | v11164);
                uint v11166 = (v11165 & 65535u);
                uint v11167 = (v11165 >> 16u);
                h_RWBuffer_uint4(v10986)[v11108] = uint4(v11166, v11167, v11166, v11167);
                bool v11168 = (v40 > v11162);
                if (v11168)
                {
                    uint v11170 = (v10977 + 3u);
                    uint v11171 = min(v11170, 134217727u);
                    uint4 v11172 = h_RWBuffer_uint4(v10986).Load(int(v11171));
                    uint v11173 = v11172.x;
                    uint v11174 = (v11173 & 65535u);
                    uint v11176 = (v10693 & 65535u);
                    uint v11221 = uint(asuint16((asfloat16(uint16_t(v11174)) + asfloat16(uint16_t(v11176)))));
                    uint v11222 = (v11221 & 65535u);
                    uint v11223 = (v11222 << 16u);
                    uint v11224 = (v11222 | v11223);
                    uint v11225 = (v11224 & 65535u);
                    uint v11226 = (v11224 >> 16u);
                    h_RWBuffer_uint4(v10986)[v11171] = uint4(v11225, v11226, v11225, v11226);
                }
            }
        }
    }
    v11228 = (2u | v10684);
    bool v11229 = (v34 <= v11228);
    bool v11230 = (v11229 || v10702);
    if (!(v11230))
    {
        uint v11232 = min(v25, 2147483584u);
        float4 v11233 = asfloat(h_ByteAddressBuffer(v26).Load4(v11232));
        float v11234 = v11233.x;
        uint v11236 = asuint(v11234);
        uint v11237 = (v40 * v11228);
        uint v11238 = (1u | v10683);
        v11239 = (v11237 + v10683);
        v11240 = (v11236 << 3u);
        uint v11241 = (v11240 + v11239);
        uint v11249 = asuint(asfloat(h_t252_0));
        v11250 = min(v11249, NULL_SLOT);
        uint v11253 = min(v11241, 134217727u);
        uint4 v11254 = h_RWBuffer_uint4(v11250).Load(int(v11253));
        uint v11255 = v11254.x;
        uint v11256 = (v11255 & 65535u);
        uint v11258 = (v10692 & 65535u);
        uint v11303 = uint(asuint16((asfloat16(uint16_t(v11256)) + asfloat16(uint16_t(v11258)))));
        uint v11304 = (v11303 & 65535u);
        uint v11305 = (v10692 & 4294901760u);
        uint v11306 = (v11305 | v11304);
        uint v11307 = (v11306 & 65535u);
        uint v11308 = (v11307 << 16u);
        uint v11309 = (v11307 | v11308);
        uint v11310 = (v11309 & 65535u);
        uint v11311 = (v11309 >> 16u);
        h_RWBuffer_uint4(v11250)[v11253] = uint4(v11310, v11311, v11310, v11311);
        bool v11312 = (v40 > v11238);
        if (v11312)
        {
            uint v11314 = (1u | v11239);
            uint v11315 = (2u | v10683);
            v11316 = (v11240 + v11314);
            uint v11317 = min(v11316, 134217727u);
            uint4 v11318 = h_RWBuffer_uint4(v11250).Load(int(v11317));
            uint v11319 = v11318.x;
            uint v11320 = (v11319 & 65535u);
            uint v11322 = (v10691 & 65535u);
            uint v11367 = uint(asuint16((asfloat16(uint16_t(v11320)) + asfloat16(uint16_t(v11322)))));
            uint v11368 = (v11367 & 65535u);
            uint v11369 = (v10691 & 4294901760u);
            uint v11370 = (v11369 | v11368);
            uint v11371 = (v11370 & 65535u);
            uint v11372 = (v11371 << 16u);
            uint v11373 = (v11371 | v11372);
            uint v11374 = (v11373 & 65535u);
            uint v11375 = (v11373 >> 16u);
            h_RWBuffer_uint4(v11250)[v11317] = uint4(v11374, v11375, v11374, v11375);
            bool v11376 = (v40 > v11315);
            if (v11376)
            {
                uint v11378 = (v11316 + 1u);
                uint v11379 = (3u | v10683);
                uint v11380 = min(v11378, 134217727u);
                uint4 v11381 = h_RWBuffer_uint4(v11250).Load(int(v11380));
                uint v11382 = v11381.x;
                uint v11383 = (v11382 & 65535u);
                uint v11385 = (v10690 & 65535u);
                uint v11430 = uint(asuint16((asfloat16(uint16_t(v11383)) + asfloat16(uint16_t(v11385)))));
                uint v11431 = (v11430 & 65535u);
                uint v11432 = (v10690 & 4294901760u);
                uint v11433 = (v11432 | v11431);
                uint v11434 = (v11433 & 65535u);
                uint v11435 = (v11434 << 16u);
                uint v11436 = (v11434 | v11435);
                uint v11437 = (v11436 & 65535u);
                uint v11438 = (v11436 >> 16u);
                h_RWBuffer_uint4(v11250)[v11380] = uint4(v11437, v11438, v11437, v11438);
                bool v11439 = (v40 > v11379);
                if (v11439)
                {
                    uint v11441 = (v11316 + 2u);
                    uint v11442 = min(v11441, 134217727u);
                    uint4 v11443 = h_RWBuffer_uint4(v11250).Load(int(v11442));
                    uint v11444 = v11443.x;
                    uint v11445 = (v11444 & 65535u);
                    uint v11447 = (v10689 & 65535u);
                    uint v11492 = uint(asuint16((asfloat16(uint16_t(v11445)) + asfloat16(uint16_t(v11447)))));
                    uint v11493 = (v11492 & 65535u);
                    uint v11494 = (v10689 & 4294901760u);
                    uint v11495 = (v11494 | v11493);
                    uint v11496 = (v11495 & 65535u);
                    uint v11497 = (v11496 << 16u);
                    uint v11498 = (v11496 | v11497);
                    uint v11499 = (v11498 & 65535u);
                    uint v11500 = (v11498 >> 16u);
                    h_RWBuffer_uint4(v11250)[v11442] = uint4(v11499, v11500, v11499, v11500);
                }
            }
        }
    }
    v11502 = (3u | v10684);
    bool v11503 = (v34 <= v11502);
    bool v11504 = (v11503 || v10702);
    if (!(v11504))
    {
        uint v11506 = min(v25, 2147483584u);
        float4 v11507 = asfloat(h_ByteAddressBuffer(v26).Load4(v11506));
        float v11508 = v11507.x;
        uint v11510 = asuint(v11508);
        uint v11511 = (v40 * v11502);
        uint v11512 = (1u | v10683);
        uint v11513 = (v11511 + v10683);
        uint v11514 = (v11510 << 3u);
        v11515 = (v11514 + v11513);
        uint v11523 = asuint(asfloat(h_t252_0));
        v11524 = min(v11523, NULL_SLOT);
        uint v11527 = min(v11515, 134217727u);
        uint4 v11528 = h_RWBuffer_uint4(v11524).Load(int(v11527));
        uint v11529 = v11528.x;
        uint v11530 = (v11529 & 65535u);
        uint v11532 = (v10688 & 65535u);
        uint v11577 = uint(asuint16((asfloat16(uint16_t(v11530)) + asfloat16(uint16_t(v11532)))));
        uint v11578 = (v11577 & 65535u);
        uint v11579 = (v10688 & 4294901760u);
        uint v11580 = (v11579 | v11578);
        uint v11581 = (v11580 & 65535u);
        uint v11582 = (v11581 << 16u);
        uint v11583 = (v11581 | v11582);
        uint v11584 = (v11583 & 65535u);
        uint v11585 = (v11583 >> 16u);
        h_RWBuffer_uint4(v11524)[v11527] = uint4(v11584, v11585, v11584, v11585);
        bool v11586 = (v40 > v11512);
        if (v11586)
        {
            uint v11588 = (v11515 + 1u);
            uint v11589 = (2u | v10683);
            uint v11590 = min(v11588, 134217727u);
            uint4 v11591 = h_RWBuffer_uint4(v11524).Load(int(v11590));
            uint v11592 = v11591.x;
            uint v11593 = (v11592 & 65535u);
            uint v11595 = (v10687 & 65535u);
            uint v11640 = uint(asuint16((asfloat16(uint16_t(v11593)) + asfloat16(uint16_t(v11595)))));
            uint v11641 = (v11640 & 65535u);
            uint v11642 = (v10687 & 4294901760u);
            uint v11643 = (v11642 | v11641);
            uint v11644 = (v11643 & 65535u);
            uint v11645 = (v11644 << 16u);
            uint v11646 = (v11644 | v11645);
            uint v11647 = (v11646 & 65535u);
            uint v11648 = (v11646 >> 16u);
            h_RWBuffer_uint4(v11524)[v11590] = uint4(v11647, v11648, v11647, v11648);
            bool v11649 = (v40 > v11589);
            if (v11649)
            {
                uint v11651 = (v11515 + 2u);
                uint v11652 = (3u | v10683);
                uint v11653 = min(v11651, 134217727u);
                uint4 v11654 = h_RWBuffer_uint4(v11524).Load(int(v11653));
                uint v11655 = v11654.x;
                uint v11656 = (v11655 & 65535u);
                uint v11658 = (v10686 & 65535u);
                uint v11703 = uint(asuint16((asfloat16(uint16_t(v11656)) + asfloat16(uint16_t(v11658)))));
                uint v11704 = (v11703 & 65535u);
                uint v11705 = (v10686 & 4294901760u);
                uint v11706 = (v11705 | v11704);
                uint v11707 = (v11706 & 65535u);
                uint v11708 = (v11707 << 16u);
                uint v11709 = (v11707 | v11708);
                uint v11710 = (v11709 & 65535u);
                uint v11711 = (v11709 >> 16u);
                h_RWBuffer_uint4(v11524)[v11653] = uint4(v11710, v11711, v11710, v11711);
                bool v11712 = (v40 > v11652);
                if (v11712)
                {
                    uint v11714 = (v11515 + 3u);
                    uint v11715 = min(v11714, 134217727u);
                    uint4 v11716 = h_RWBuffer_uint4(v11524).Load(int(v11715));
                    uint v11717 = v11716.x;
                    uint v11718 = (v11717 & 65535u);
                    uint v11720 = (v10685 & 65535u);
                    uint v11765 = uint(asuint16((asfloat16(uint16_t(v11718)) + asfloat16(uint16_t(v11720)))));
                    uint v11766 = (v11765 & 65535u);
                    uint v11767 = (v11766 << 16u);
                    uint v11768 = (v11766 | v11767);
                    uint v11769 = (v11768 & 65535u);
                    uint v11770 = (v11768 >> 16u);
                    h_RWBuffer_uint4(v11524)[v11715] = uint4(v11769, v11770, v11769, v11770);
                }
            }
        }
    }
    return;
}
