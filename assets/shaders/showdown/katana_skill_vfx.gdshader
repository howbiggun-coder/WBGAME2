shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;

uniform vec4 slash_color : source_color = vec4(1.0, 0.35, 0.58, 1.0);
uniform vec4 core_color : source_color = vec4(1.0, 0.94, 0.86, 1.0);
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float intensity : hint_range(0.0, 4.0) = 2.2;
uniform float noise_scale : hint_range(1.0, 32.0) = 8.0;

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

float fbm(vec2 p) {
	float v = 0.0;
	v += 0.62 * smooth_noise(p);
	v += 0.38 * smooth_noise(p * 2.15 + vec2(3.7, 7.1));
	return v;
}

void fragment() {
	// UV.x = 沿弧月斬擊軌跡推進 (0..1)，UV.y = 內緣(0) -> 刀鋒外緣(1)
	// progress = 0.0 為起始亮鋒，0.3~0.6 展現最飽滿居合弧月，0.6~1.0 櫻紋流動侵蝕消散
	float sweep_head = clamp(progress * 1.45 + 0.24, 0.24, 1.18);
	float lead_mask = 1.0 - smoothstep(sweep_head - 0.14, sweep_head + 0.04, UV.x);
	float arc_taper = smoothstep(0.0, 0.14, UV.x) * (1.0 - smoothstep(0.80, 1.0, UV.x));

	// 流動櫻吹雪能量絲紋與尾段硬邊侵蝕
	vec2 flow_uv = vec2(UV.x * noise_scale * 0.75 - progress * 2.4, UV.y * noise_scale * 1.35);
	float energy_n = fbm(flow_uv);
	float erode_thresh = smoothstep(0.28, 0.98, progress);
	float tail_fade = smoothstep(erode_thresh - 0.18, erode_thresh + 0.10, UV.x * 0.55 + energy_n * 0.65);

	// 三層商業弧月刀光結構：外緣銳利刀鋒 / 櫻緋能量流光 / 內側高速氣浪絲線
	float outer_blade = smoothstep(0.58, 0.90, UV.y) * (1.0 - smoothstep(0.92, 1.0, UV.y));
	float inner_mist = pow(clamp(UV.y, 0.0, 1.0), 1.6) * (0.45 + 0.55 * energy_n) * (1.0 - smoothstep(0.88, 1.0, UV.y));
	float core_razor = smoothstep(0.76, 0.91, UV.y) * (1.0 - smoothstep(0.92, 0.99, UV.y));

	// 零星櫻瓣星屑光點閃爍
	float petal_spark = smoothstep(0.76, 0.92, smooth_noise(vec2(UV.x * noise_scale * 2.4, UV.y * noise_scale * 2.6 + progress * 1.8)))
		* smoothstep(0.22, 0.78, UV.y) * (1.0 - smoothstep(0.84, 1.0, UV.y));

	float global_env = (1.0 - smoothstep(0.82, 1.0, progress)) * arc_taper * lead_mask;
	float shape = (outer_blade * 1.15 + inner_mist * 0.55 + petal_spark * 0.75) * tail_fade * global_env;

	float alpha = clamp(shape * 1.35, 0.0, 1.0);
	if (alpha < 0.01) {
		discard;
	}

	float core_mix = clamp(core_razor * 1.15 + petal_spark * 0.65, 0.0, 1.0);
	vec3 col = mix(slash_color.rgb, core_color.rgb, core_mix);
	ALBEDO = col * intensity;
	ALPHA = alpha;
}
