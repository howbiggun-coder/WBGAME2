shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float alpha_cutout : hint_range(0.0, 1.0) = 0.45;
uniform vec3 shadow_tint : source_color = vec3(0.45, 0.44, 0.56);
uniform float fabric_grain_strength : hint_range(0.0, 1.0) = 0.22;
uniform float weathering_strength : hint_range(0.0, 1.0) = 0.22;
uniform float rim_strength : hint_range(0.0, 1.5) = 0.42;
uniform float metallic_sheen : hint_range(0.0, 2.0) = 0.85;
uniform float relief_strength : hint_range(0.0, 1.5) = 0.35;

varying vec3 v_relief_view_n;
varying vec3 v_tangent_view;
varying vec3 v_binormal_view;
varying vec4 v_edge_alpha;
varying float v_gold_mask;
varying float v_steel_mask;
varying float v_skin_mask;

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
	vec4 tex = texture(albedo_tex, UV);
	if (tex.a < alpha_cutout) {
		discard;
	}

	vec2 ts = 1.0 / max(vec2(textureSize(albedo_tex, 0)), vec2(64.0));
	vec2 e = ts * 2.2;

	vec4 t_r = texture(albedo_tex, clamp(UV + vec2( e.x, 0.0), 0.0, 1.0));
	vec4 t_l = texture(albedo_tex, clamp(UV + vec2(-e.x, 0.0), 0.0, 1.0));
	vec4 t_u = texture(albedo_tex, clamp(UV + vec2(0.0, -e.y), 0.0, 1.0));
	vec4 t_d = texture(albedo_tex, clamp(UV + vec2(0.0,  e.y), 0.0, 1.0));
	v_edge_alpha = vec4(t_r.a, t_l.a, t_u.a, t_d.a);
	v_tangent_view = TANGENT;
	v_binormal_view = BINORMAL;

	float lum_c = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	float lum_r = dot(t_r.rgb, vec3(0.299, 0.587, 0.114));
	float lum_l = dot(t_l.rgb, vec3(0.299, 0.587, 0.114));
	float lum_u = dot(t_u.rgb, vec3(0.299, 0.587, 0.114));
	float lum_d = dot(t_d.rgb, vec3(0.299, 0.587, 0.114));

	// 肌膚偵測：暖杏粉膚色區維持平滑，避免臉部出現浮雕噪點
	float skin_m = smoothstep(0.76, 0.92, tex.r)
		* smoothstep(0.56, 0.78, tex.g)
		* smoothstep(0.42, 0.68, tex.b)
		* (1.0 - smoothstep(0.18, 0.35, tex.r - tex.b));
	float hair_crown = 1.0 - smoothstep(0.18, 0.38, UV.y);
	v_skin_mask = skin_m * smoothstep(0.12, 0.25, UV.y) * (1.0 - smoothstep(0.36, 0.50, UV.y));

	// 金雲紋刺繡／金鍔 與 冷藍銀武士刀／護腕精準分離（避免象牙白羽織與銀白長髮誤判成鋼鐵反光）
	float warm_gold = smoothstep(0.48, 0.68, tex.r)
		* smoothstep(0.34, 0.56, tex.g)
		* (1.0 - smoothstep(0.26, 0.48, tex.b))
		* smoothstep(0.16, 0.34, tex.r - tex.b);
	float max_c = max(tex.r, max(tex.g, tex.b));
	float min_c = min(tex.r, min(tex.g, tex.b));
	float cool_steel = (1.0 - warm_gold) * (1.0 - v_skin_mask)
		* smoothstep(0.42, 0.68, lum_c) * (1.0 - smoothstep(0.84, 0.96, lum_c))
		* smoothstep(0.015, 0.055, tex.b - tex.r)
		* (1.0 - smoothstep(0.12, 0.28, max_c - min_c))
		* (1.0 - hair_crown * 0.85);
	v_gold_mask = warm_gold;
	v_steel_mask = cool_steel;

	// 由貼圖明暗與 Alpha 邊緣斜率推導 2.5D 立體浮雕法線，並保護手繪墨線不產生白邊鋸齒
	float min_nb_lum = min(lum_c, min(lum_l, min(lum_r, min(lum_u, lum_d))));
	float ink_guard = smoothstep(0.18, 0.45, min_nb_lum);
	float grad_x = (lum_l - lum_r) * 0.95 * ink_guard + (t_l.a - t_r.a) * 1.15;
	float grad_y = (lum_d - lum_u) * 0.95 * ink_guard + (t_d.a - t_u.a) * 1.15;
	float relief_mask = mix(1.0, 0.16, v_skin_mask);
	vec3 tangent_n = normalize(vec3(
		grad_x * relief_strength * relief_mask,
		grad_y * relief_strength * relief_mask,
		1.0
	));
	v_relief_view_n = normalize(
		TANGENT * tangent_n.x +
		BINORMAL * tangent_n.y +
		NORMAL * tangent_n.z
	);

	// 布料細緻織紋粒子與裙擺／戰靴微做舊磨損層次
	vec3 col = tex.rgb;
	float weave = sin(UV.x * 240.0) * sin(UV.y * 240.0);
	float micro_grain = smooth_noise(UV * 120.0) - 0.5;
	float cloth_area = (1.0 - v_skin_mask) * (1.0 - warm_gold) * (1.0 - cool_steel);
	col *= 1.0 + (weave * 0.032 + micro_grain * 0.025) * fabric_grain_strength * cloth_area;

	// 下半身靴邊／裙擺微做舊灰塵與磨損邊緣層次
	float lower_wear = smoothstep(0.56, 0.94, UV.y) * cloth_area;
	float edge_scuff = clamp(abs(lum_c - (lum_r + lum_l + lum_u + lum_d) * 0.25) * 3.0, 0.0, 1.0);
	float patina_mask = lower_wear * (0.45 + 0.55 * smooth_noise(UV * 24.0)) + edge_scuff * 0.28 * cloth_area;
	vec3 patina_col = mix(col * 0.90 + vec3(0.06, 0.05, 0.03), vec3(0.45, 0.40, 0.34), 0.26);
	col = mix(col, patina_col, clamp(patina_mask, 0.0, 1.0) * weathering_strength * 0.45);

	ALBEDO = col;
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_cutout;
	ROUGHNESS = mix(0.86, 0.34, clamp(warm_gold + cool_steel, 0.0, 1.0));
	SPECULAR = mix(0.06, 0.45, clamp(warm_gold + cool_steel, 0.0, 1.0));
}

void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		float atten = smoothstep(0.05, 0.85, ATTENUATION);
		vec3 up_v = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);

		// 融合朝上基準與 2.5D 立體浮雕法線：既不因轉圈背光死黑，又能對太陽方向產生真實立體受光明暗
		vec3 lit_n = normalize(mix(v_relief_view_n, up_v, 0.48));
		float ndotl = dot(lit_n, LIGHT);
		float wrap = clamp(ndotl * 0.45 + 0.70, 0.48, 1.0);
		float lit = wrap * atten;

		// 依據太陽在立牌平面的投影方向計算「太陽側外輪廓逆光金邊」
		vec2 light_uv = vec2(dot(LIGHT, v_tangent_view), dot(LIGHT, v_binormal_view));
		float l_len = length(light_uv);
		vec2 rim_dir = (l_len > 0.01) ? (light_uv / l_len) : vec2(0.0, -1.0);
		float hx = (rim_dir.x >= 0.0) ? v_edge_alpha.x : v_edge_alpha.y;
		float hy = (rim_dir.y >= 0.0) ? v_edge_alpha.w : v_edge_alpha.z;
		float ax = abs(rim_dir.x);
		float ay = abs(rim_dir.y);
		float edge_alpha = (hx * ax + hy * ay) / max(ax + ay, 0.001);
		float outer_rim = clamp(1.0 - smoothstep(0.15, 0.72, edge_alpha), 0.0, 1.0);
		float rim_glow_amt = outer_rim * rim_strength * atten * (1.0 - v_skin_mask * 0.55);

		// 金雲紋刺繡與武士刀刀刃隨轉角／太陽方向閃耀金屬光澤
		vec3 half_vec = normalize(LIGHT + VIEW);
		float ndoth = max(dot(v_relief_view_n, half_vec), 0.0);
		float metal_hl = (pow(ndoth, 14.0) * 0.85 + 0.18 * smoothstep(0.35, 0.90, ndotl))
			* clamp(v_gold_mask + v_steel_mask, 0.0, 1.0) * metallic_sheen * atten;

		vec3 sun_warm = vec3(1.04, 1.00, 0.93);
		vec3 direct_lit = ALBEDO * LIGHT_COLOR * sun_warm * (lit * 0.36);
		vec3 shadow_col = ALBEDO * shadow_tint * LIGHT_COLOR * (0.075 * (1.0 - atten * 0.85));
		vec3 rim_col = mix(vec3(1.0, 0.90, 0.64), ALBEDO, 0.25) * LIGHT_COLOR * (rim_glow_amt * 0.28);
		vec3 spec_col = mix(vec3(0.92, 0.96, 1.0), vec3(1.0, 0.85, 0.45), v_gold_mask) * LIGHT_COLOR * (metal_hl * 0.20);

		DIFFUSE_LIGHT += direct_lit + shadow_col + rim_col;
		SPECULAR_LIGHT += spec_col;
	} else {
		float ndl = clamp(dot(v_relief_view_n, LIGHT) * 0.35 + 0.35, 0.0, 0.45);
		DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * (ndl * ATTENUATION);
	}
}
