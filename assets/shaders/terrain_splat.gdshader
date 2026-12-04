shader_type spatial;
render_mode cull_back;

uniform sampler2D grass_tex : source_color, filter_nearest, repeat_enable;
uniform sampler2D dirt_tex : source_color, filter_nearest, repeat_enable;
uniform sampler2D stone_tex : source_color, filter_nearest, repeat_enable;
uniform float tile_scale = 0.16;

varying vec3 world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float sd_segment(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return length(pa - ba * h);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz;
	vec2 q = floor(p * 6.0) / 6.0;
	float jitter = (hash21(q) - 0.5) * 0.75;

	vec2 uv = p * tile_scale;
	vec3 c_grass = texture(grass_tex, uv).rgb;
	vec3 c_dirt = texture(dirt_tex, uv * 0.95).rgb;
	vec3 c_stone = texture(stone_tex, uv * 0.62).rgb;

	// Town plaza (southwest: x=-18, z=18)
	float d_town = length(p - vec2(-18.0, 18.0));
	// Boss arena (northeast: x=18, z=-18)
	float d_boss = length(p - vec2(18.0, -18.0));
	// Mid-ruins plaza (center: x=0, z=0)
	float d_mid = length(p - vec2(1.0, -1.0));

	// Winding main path: Town -> Mid-South -> Center -> Northeast Boss
	float w1 = sd_segment(p, vec2(-18.0, 18.0), vec2(-6.0, 8.0));
	float w2 = sd_segment(p, vec2(-6.0, 8.0), vec2(2.0, -1.0));
	float w3 = sd_segment(p, vec2(2.0, -1.0), vec2(10.0, -9.0));
	float w4 = sd_segment(p, vec2(10.0, -9.0), vec2(18.0, -18.0));
	// Side branch to northern slime meadow & southern wolf grove
	float w5 = sd_segment(p, vec2(-6.0, 8.0), vec2(-13.0, -8.0));
	float w6 = sd_segment(p, vec2(2.0, -1.0), vec2(12.0, 11.0));

	float path_dist = min(min(w1, w2), min(w3, w4));
	float side_dist = min(w5, w6);
	float dirt_mask = 1.0 - smoothstep(2.1, 3.1, path_dist + jitter * 0.6);
	float side_mask = 1.0 - smoothstep(1.6, 2.5, side_dist + jitter * 0.5);
	dirt_mask = max(dirt_mask, side_mask);
	dirt_mask = max(dirt_mask, 1.0 - smoothstep(7.2, 8.8, d_town + jitter));
	dirt_mask = max(dirt_mask, 1.0 - smoothstep(8.0, 9.6, d_boss + jitter));

	// Stone floor inside Town center & Boss altar & mid-ruin ring
	float stone_town = 1.0 - smoothstep(5.4, 6.2, d_town + jitter * 0.45);
	float stone_boss = 1.0 - smoothstep(6.2, 7.1, d_boss + jitter * 0.45);
	float stone_mid = (1.0 - smoothstep(3.0, 3.8, d_mid + jitter * 0.4)) * 0.75;
	float stone_mask = clamp(max(max(stone_town, stone_boss), stone_mid), 0.0, 1.0);

	vec3 col = mix(c_grass, c_dirt, dirt_mask);
	col = mix(col, c_stone, stone_mask);

	// Subtle map border vignette darkening near world edges (|x|,|z| > 30)
	float edge = max(abs(p.x), abs(p.y));
	float edge_fade = 1.0 - smoothstep(29.0, 34.0, edge) * 0.35;

	ALBEDO = col * edge_fade;
	ROUGHNESS = 0.92;
	SPECULAR = 0.05;
}

void light() {
	float ndotl = max(dot(NORMAL, LIGHT), 0.0);
	float atten = smoothstep(0.25, 0.65, ATTENUATION);
	vec3 ramp = mix(vec3(0.66, 0.74, 0.72), vec3(1.04, 1.02, 0.96), ndotl * atten);
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * ramp * 0.68;
}
