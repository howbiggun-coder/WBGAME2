shader_type spatial;
render_mode cull_back;

// 既有向下相容 Uniform
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec3 shadow_tint : source_color = vec3(0.46, 0.45, 0.56);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.22;
uniform bool is_face = false;

// SSR 商業成品級質感升級 Uniform
uniform sampler2D detail_normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform float fabric_weave_strength : hint_range(0.0, 1.0) = 0.28;
uniform float weathering_strength : hint_range(0.0, 1.0) = 0.24;
uniform float metallic_gold_boost : hint_range(0.0, 2.0) = 0.85;
uniform float hair_angel_ring : hint_range(0.0, 1.5) = 0.55;
uniform float ao_crevice_strength : hint_range(0.0, 1.0) = 0.30;
uniform float detail_uv_scale : hint_range(1.0, 64.0) = 16.0;
uniform int material_mode : hint_range(0, 3) = 0;

varying float v_gold_mask;
varying float v_steel_mask;
varying float v_crevice_ao;
varying float v_wear_edge;
varying vec3 v_binormal_view;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float smooth_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

void fragment() {
	v_binormal_view = BINORMAL;
	int eff_mode = is_face ? 1 : material_mode;
	vec4 tex = texture(albedo_tex, UV);
	vec3 base = tex.rgb * tint_color.rgb;
	float lum = dot(base, vec3(0.299, 0.587, 0.114));

	// 縫隙微陰影 AO（取鄰域亮度凹陷，強化裙褶／領口／金色編繩立體層次）
	float e = 0.0028;
	float n_lum = 0.0;
	n_lum += dot(texture(albedo_tex, UV + vec2( e, 0.0)).rgb, vec3(0.299, 0.587, 0.114));
	n_lum += dot(texture(albedo_tex, UV + vec2(-e, 0.0)).rgb, vec3(0.299, 0.587, 0.114));
	n_lum += dot(texture(albedo_tex, UV + vec2(0.0,  e)).rgb, vec3(0.299, 0.587, 0.114));
	n_lum += dot(texture(albedo_tex, UV + vec2(0.0, -e)).rgb, vec3(0.299, 0.587, 0.114));
	n_lum *= 0.25;
	float crevice = clamp((n_lum - lum) * 3.8, 0.0, 1.0);
	float ridge = clamp((lum - n_lum) * 3.5, 0.0, 1.0);
	v_crevice_ao = 1.0 - crevice * ao_crevice_strength * 0.55;

	// 自動質感分區（金雲紋／金鍔、拉絲精鋼、皮革做舊）
	float warm_gold = smoothstep(0.45, 0.65, base.r)
		* smoothstep(0.32, 0.54, base.g)
		* (1.0 - smoothstep(0.28, 0.52, base.b))
		* smoothstep(0.14, 0.34, base.r - base.b);
	float cool_steel = (1.0 - warm_gold)
		* smoothstep(0.56, 0.80, lum)
		* (1.0 - smoothstep(0.10, 0.26, max(base.r, max(base.g, base.b)) - min(base.r, min(base.g, base.b))));
	v_gold_mask = warm_gold;
	v_steel_mask = (eff_mode == 3) ? max(cool_steel, 0.65 * (1.0 - warm_gold)) : cool_steel * 0.45;

	// 細節微紋理與做舊磨損
	vec2 d_uv = UV * detail_uv_scale;
	float weave = sin(d_uv.x * PI * 4.0) * sin(d_uv.y * PI * 4.0);
	float grain = smooth_noise(d_uv * 2.2) - 0.5;
	float wear_noise = smooth_noise(UV * 18.0);
	float dark_leather = (1.0 - smoothstep(0.24, 0.42, lum)) * (1.0 - warm_gold);
	float edge_wear = clamp(ridge * 0.75 + dark_leather * (0.45 + 0.55 * wear_noise), 0.0, 1.0);
	v_wear_edge = edge_wear;

	if (eff_mode == 0) {
		// 和風絹布織紋＋裙擺皮革微做舊磨損層次
		float cloth_mask = (1.0 - warm_gold) * (1.0 - dark_leather * 0.7);
		base *= 1.0 + (weave * 0.035 + grain * 0.025) * fabric_weave_strength * cloth_mask;
		vec3 patina = mix(base * 1.18 + vec3(0.06, 0.05, 0.03), vec3(0.42, 0.36, 0.30), 0.32);
		base = mix(base, patina, edge_wear * weathering_strength * 0.42 * (1.0 - warm_gold));
		base *= v_crevice_ao;
		ROUGHNESS = mix(0.84, 0.38, warm_gold);
		SPECULAR = mix(0.10, 0.45, warm_gold) * v_crevice_ao;
	} else if (eff_mode == 1) {
		// 臉部／肌膚保持純淨暖杏絲絨感，僅極微細潤澤
		ROUGHNESS = 0.92;
		SPECULAR = 0.0;
	} else if (eff_mode == 2) {
		// 銀白淡紫長髮絲質纖維流向紋理
		float strand = sin(d_uv.x * 5.2 + sin(d_uv.y * 1.6) * 0.8) * 0.030;
		base *= (1.0 + strand * (0.4 + fabric_weave_strength * 0.6)) * mix(1.0, v_crevice_ao, 0.65);
		ROUGHNESS = 0.52;
		SPECULAR = 0.18;
	} else {
		// 模式 3：拉絲精鋼武士刀刃與彫金圓鍔
		float brushed = sin(d_uv.x * 8.0 + grain * 1.2) * 0.028 * (1.0 - warm_gold);
		base *= (1.0 + brushed) * v_crevice_ao;
		base = mix(base, base * (1.0 + 0.10 * metallic_gold_boost), warm_gold);
		ROUGHNESS = mix(0.28, 0.22, warm_gold);
		SPECULAR = 0.65;
	}

	// 可選外掛法線貼圖（臉部強制維持平滑，避免鼻影與毛孔噪點）
	if (eff_mode != 1) {
		vec3 dn = texture(detail_normal_tex, d_uv).xyz;
		if (dn.z > 0.45 && length(dn.xy - vec2(0.5)) < 0.48) {
			NORMAL_MAP = dn;
			NORMAL_MAP_DEPTH = clamp(fabric_weave_strength * 0.65, 0.0, 0.8);
		}
	}

	ALBEDO = base;
}

void light() {
	int eff_mode = is_face ? 1 : material_mode;
	if (LIGHT_IS_DIRECTIONAL) {
		float atten = smoothstep(0.05, 0.85, ATTENUATION);
		vec3 up_v = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);

		if (eff_mode == 1) {
			// 模式 1：臉部／肌膚柔順暖粉次表面散射＋平滑法線無醜鼻影＋真實接收建築長陰影 ATTENUATION
			vec3 face_n = normalize(mix(NORMAL, up_v, 0.78));
			float raw_ndl = dot(face_n, LIGHT);
			float face_wrap = smoothstep(-0.32, 0.48, raw_ndl);
			float face_lit = mix(0.82, 1.0, face_wrap) * atten;

			// 亮暗交界暖粉次表面散射微紅潤帶
			float sss_band = smoothstep(-0.38, 0.08, raw_ndl) * (1.0 - smoothstep(0.08, 0.52, raw_ndl)) * atten;
			vec3 sss_pink = vec3(1.0, 0.64, 0.60) * (sss_band * 0.055);

			vec3 sun_warm = vec3(1.02, 0.99, 0.96);
			vec3 face_shadow = ALBEDO * mix(vec3(0.68, 0.62, 0.72), shadow_tint, 0.55);
			DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * (sun_warm * (face_lit * 0.34) + sss_pink)
				+ face_shadow * LIGHT_COLOR * (0.06 * (1.0 - atten));
		} else {
			float ndotl = dot(NORMAL, LIGHT);
			float cel = smoothstep(-0.04, 0.14, ndotl);
			float lit = cel * atten;

			float fresnel = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
			float rim_mask = smoothstep(0.60, 0.88, fresnel);
			float rim_dir = 0.35 + 0.65 * clamp(ndotl * 0.5 + 0.5, 0.0, 1.0);
			float rim = rim_mask * rim_dir * rim_strength * atten;

			vec3 sun_warm = vec3(1.04, 1.00, 0.92);
			vec3 direct_lit = ALBEDO * LIGHT_COLOR * sun_warm * (lit * 0.36);
			vec3 cel_shadow = ALBEDO * shadow_tint * LIGHT_COLOR * (0.075 * (1.0 - lit));
			vec3 rim_tint = (eff_mode == 2) ? vec3(0.96, 0.90, 1.0) : vec3(1.0, 0.95, 0.84);
			vec3 rim_glow = mix(ALBEDO, rim_tint, 0.58) * LIGHT_COLOR * (rim * 0.35);

			vec3 half_vec = normalize(LIGHT + VIEW);

			if (eff_mode == 2) {
				// 模式 2：銀白淡紫長髮雙層絲質各向異性「天使光環」
				vec3 tangent_dir = normalize(mix(v_binormal_view, up_v, 0.52));
				float t_dot_h = dot(tangent_dir, half_vec);
				float sin_th = sqrt(max(0.0, 1.0 - t_dot_h * t_dot_h));
				float band_hi = smoothstep(0.84, 0.94, sin_th) * smoothstep(-0.08, 0.36, ndotl);
				float band_soft = pow(sin_th, 12.0) * 0.38 * smoothstep(-0.18, 0.30, ndotl);
				float angel_hl = (band_hi * 0.95 + band_soft) * hair_angel_ring * atten;
				vec3 angel_col = mix(vec3(0.96, 0.92, 1.0), vec3(1.0, 0.98, 0.95), band_hi);
				DIFFUSE_LIGHT += direct_lit + cel_shadow + rim_glow;
				SPECULAR_LIGHT += angel_col * LIGHT_COLOR * (angel_hl * 0.26);
			} else if (eff_mode == 3) {
				// 模式 3：拉絲精鋼武士刀刃鋭利反光＋彫金圓鍔高光
				float blade_spec = smoothstep(0.84, 0.93, dot(NORMAL, half_vec)) * lit;
				float gold_spec = pow(max(dot(NORMAL, half_vec), 0.0), 22.0) * lit;
				vec3 spec_col = mix(vec3(0.92, 0.96, 1.0), vec3(1.0, 0.86, 0.46), v_gold_mask);
				float spec_amt = mix(blade_spec * 0.34, gold_spec * 0.32 * metallic_gold_boost, v_gold_mask);
				DIFFUSE_LIGHT += direct_lit + cel_shadow + rim_glow;
				SPECULAR_LIGHT += spec_col * LIGHT_COLOR * spec_amt;
			} else {
				// 模式 0：和風絹布＋金雲紋刺繡＋做舊皮革微反光
				float gold_spec = pow(max(dot(NORMAL, half_vec), 0.0), 18.0) * lit * v_gold_mask * metallic_gold_boost;
				float cloth_spec = smoothstep(0.93, 0.97, dot(NORMAL, half_vec)) * lit * (1.0 - v_gold_mask);
				vec3 spec_col = mix(LIGHT_COLOR, vec3(1.0, 0.85, 0.45) * LIGHT_COLOR, v_gold_mask);
				DIFFUSE_LIGHT += direct_lit + cel_shadow + rim_glow;
				SPECULAR_LIGHT += spec_col * (gold_spec * 0.26 + cloth_spec * 0.05) * v_crevice_ao;
			}
		}
	} else {
		float ndl = (eff_mode == 1) ? 0.30 : clamp(dot(NORMAL, LIGHT) * 0.30 + 0.08, 0.0, 0.38);
		DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * (ndl * ATTENUATION);
	}
}
