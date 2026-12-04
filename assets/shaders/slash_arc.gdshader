shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform vec4 core_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 rim_color : source_color = vec4(0.55, 0.88, 1.0, 1.0);
uniform float progress : hint_range(0.0, 1.0) = 0.5;
uniform float alpha_mult : hint_range(0.0, 1.5) = 1.0;

void fragment() {
	// UV.x = angle along arc (0..1), UV.y = inner(0)..outer(1)
	float angle_mask = smoothstep(0.0, 0.16, UV.x) * (1.0 - smoothstep(0.75, 1.0, UV.x));
	float sweep = smoothstep(progress - 0.55, progress - 0.1, UV.x) * (1.0 - smoothstep(progress + 0.02, progress + 0.18, UV.x));
	float radial = smoothstep(0.18, 0.78, UV.y) * (1.0 - smoothstep(0.88, 1.0, UV.y));

	// Crescent thickness peaks near outer edge
	float crescent = pow(UV.y, 1.4) * radial * max(angle_mask, sweep);
	float a = clamp(crescent * 1.45 * alpha_mult, 0.0, 1.0);
	if (a < 0.05) {
		discard;
	}

	vec3 col = mix(rim_color.rgb, core_color.rgb, smoothstep(0.45, 0.92, UV.y));
	ALBEDO = col * 1.35;
	ALPHA = a;
}
