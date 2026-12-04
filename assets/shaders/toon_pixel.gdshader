shader_type spatial;
render_mode cull_back;

uniform vec4 albedo_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform sampler2D albedo_tex : source_color, filter_nearest, repeat_enable;
uniform bool use_texture = false;
uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;
uniform float fade_alpha : hint_range(0.0, 1.0) = 1.0;
uniform float emission_strength : hint_range(0.0, 4.0) = 0.0;
uniform vec4 emission_color : source_color = vec4(1.0, 0.9, 0.7, 1.0);
uniform vec3 shadow_tint : source_color = vec3(0.56, 0.64, 0.68);
uniform float roughness_val : hint_range(0.0, 1.0) = 0.85;

float bayer4(vec2 pos) {
	int x = int(mod(pos.x, 4.0));
	int y = int(mod(pos.y, 4.0));
	int idx = x + y * 4;
	float m[16] = float[16](
		0.0/16.0,  8.0/16.0,  2.0/16.0, 10.0/16.0,
		12.0/16.0, 4.0/16.0, 14.0/16.0,  6.0/16.0,
		3.0/16.0, 11.0/16.0,  1.0/16.0,  9.0/16.0,
		15.0/16.0, 7.0/16.0, 13.0/16.0,  5.0/16.0
	);
	return m[idx];
}

void fragment() {
	if (fade_alpha < 0.99) {
		float thresh = bayer4(floor(FRAGCOORD.xy));
		if (fade_alpha <= thresh) {
			discard;
		}
	}

	vec3 base = albedo_color.rgb;
	if (use_texture) {
		vec4 tex = texture(albedo_tex, UV * uv_scale);
		base *= tex.rgb;
	}

	ALBEDO = mix(base, vec3(1.0, 0.98, 0.92), hit_flash);
	ROUGHNESS = roughness_val;
	SPECULAR = 0.15;
	EMISSION = emission_color.rgb * emission_strength + vec3(1.0) * (hit_flash * 0.85);
}

void light() {
	float ndotl = dot(NORMAL, LIGHT);
	float toon_band = smoothstep(0.02, 0.16, ndotl);
	float atten = smoothstep(0.25, 0.55, ATTENUATION);
	float lit = toon_band * atten;
	vec3 ramp = mix(shadow_tint, vec3(1.05, 1.03, 0.98), lit);
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * ramp * 0.68;
}
