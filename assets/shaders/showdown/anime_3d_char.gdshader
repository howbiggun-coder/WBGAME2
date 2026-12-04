shader_type spatial;
render_mode cull_back;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec3 shadow_tint : source_color = vec3(0.46, 0.45, 0.56);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.22;
uniform bool is_face = false;

void fragment() {
	vec4 tex = texture(albedo_tex, UV);
	ALBEDO = tex.rgb * tint_color.rgb;
	ROUGHNESS = is_face ? 0.92 : 0.68;
	SPECULAR = is_face ? 0.0 : 0.14;
}

void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		float atten = smoothstep(0.05, 0.85, ATTENUATION);
		vec3 up_v = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);

		if (is_face) {
			// 平滑臉部法線抑制鼻影與顴骨醜陋黑塊，並透過 ATTENUATION 忠實隨角色走入建築長陰影而變暗
			// 以 Godot 4 PBR 1/PI 量級校準曝光，100% 保留粉嫩腮紅與暖杏膚色不泛白
			vec3 face_n = normalize(mix(NORMAL, up_v, 0.78));
			float face_wrap = smoothstep(-0.32, 0.48, dot(face_n, LIGHT));
			float face_lit = mix(0.82, 1.0, face_wrap) * atten;

			vec3 sun_warm = vec3(1.02, 0.99, 0.96);
			vec3 face_shadow = ALBEDO * mix(vec3(0.68, 0.62, 0.72), shadow_tint, 0.55);
			DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * sun_warm * (face_lit * 0.34)
				+ face_shadow * LIGHT_COLOR * (0.06 * (1.0 - atten));
		} else {
			// 二次元乾淨賽璐珞分階陰影＋柔和邊緣高光＋鎧甲/髮絲細緻反光
			float ndotl = dot(NORMAL, LIGHT);
			float cel = smoothstep(-0.04, 0.14, ndotl);
			float lit = cel * atten;

			float fresnel = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
			float rim_mask = smoothstep(0.62, 0.88, fresnel);
			float rim_dir = 0.35 + 0.65 * clamp(ndotl * 0.5 + 0.5, 0.0, 1.0);
			float rim = rim_mask * rim_dir * rim_strength * atten;

			vec3 sun_warm = vec3(1.04, 1.00, 0.92);
			vec3 direct_lit = ALBEDO * LIGHT_COLOR * sun_warm * (lit * 0.36);
			vec3 cel_shadow = ALBEDO * shadow_tint * LIGHT_COLOR * (0.075 * (1.0 - lit));
			vec3 rim_glow = mix(ALBEDO, vec3(1.0, 0.96, 0.86), 0.55) * LIGHT_COLOR * (rim * 0.35);
			DIFFUSE_LIGHT += direct_lit + cel_shadow + rim_glow;

			vec3 half_vec = normalize(LIGHT + VIEW);
			float spec_band = smoothstep(0.93, 0.965, dot(NORMAL, half_vec)) * lit;
			SPECULAR_LIGHT += LIGHT_COLOR * (spec_band * 0.06);
		}
	} else {
		float ndl = is_face ? 0.30 : clamp(dot(NORMAL, LIGHT) * 0.30 + 0.08, 0.0, 0.38);
		DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * (ndl * ATTENUATION);
	}
}
