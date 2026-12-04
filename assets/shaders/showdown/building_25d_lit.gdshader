shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float alpha_cutout : hint_range(0.0, 1.0) = 0.45;
uniform float fade_alpha : hint_range(0.0, 1.0) = 1.0;
uniform vec3 shadow_tint : source_color = vec3(0.44, 0.46, 0.56);

float bayer4(vec2 pos) {
	int x = int(mod(pos.x, 4.0));
	int y = int(mod(pos.y, 4.0));
	int idx = x + y * 4;
	float m[16] = float[16](
		 0.0/16.0,  8.0/16.0,  2.0/16.0, 10.0/16.0,
		12.0/16.0,  4.0/16.0, 14.0/16.0,  6.0/16.0,
		 3.0/16.0, 11.0/16.0,  1.0/16.0,  9.0/16.0,
		15.0/16.0,  7.0/16.0, 13.0/16.0,  5.0/16.0
	);
	return m[idx];
}

void fragment() {
	vec4 tex = texture(albedo_tex, UV);
	if (tex.a < alpha_cutout) {
		discard;
	}
	if (fade_alpha < 0.99) {
		float thresh = bayer4(floor(FRAGCOORD.xy));
		if (fade_alpha <= thresh) {
			discard;
		}
	}

	ALBEDO = tex.rgb;
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_cutout;
	ROUGHNESS = 0.88;
	SPECULAR = 0.04;

	// 公會屋暖黃彩繪窗格保留微微暖光，即使太陽轉至側面或樹影掠過依然有溫度
	float warm_window = smoothstep(0.74, 0.94, tex.r)
		* smoothstep(0.45, 0.72, tex.g)
		* (1.0 - smoothstep(0.28, 0.52, tex.b))
		* smoothstep(0.32, 0.56, tex.r - tex.b);
	EMISSION = tex.rgb * (warm_window * 0.35);
}

void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		// 插畫立牌採用朝上偏置法線接收方向光與樹影，避免太陽角度轉動時整棟建築面死黑
		vec3 up_v = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
		vec3 card_n = normalize(mix(NORMAL, up_v, 0.76));
		float ndotl = clamp(dot(card_n, LIGHT) * 0.42 + 0.72, 0.55, 1.0);
		float atten = smoothstep(0.06, 0.85, ATTENUATION);
		float lit_mix = mix(0.45, 1.0, atten) * ndotl;

		vec3 sun_warm = vec3(1.03, 1.00, 0.94);
		DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * sun_warm * (lit_mix * 0.36)
			+ ALBEDO * shadow_tint * LIGHT_COLOR * (0.075 * (1.0 - atten));
	} else {
		DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * (0.32 * ATTENUATION);
	}
}
