shader_type spatial;
render_mode cull_front, unshaded;

uniform vec4 outline_color : source_color = vec4(0.11, 0.09, 0.14, 1.0);
uniform float outline_width : hint_range(0.0, 0.15) = 0.032;
uniform float fade_alpha : hint_range(0.0, 1.0) = 1.0;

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

void vertex() {
	VERTEX += NORMAL * outline_width;
}

void fragment() {
	if (fade_alpha < 0.99) {
		float thresh = bayer4(floor(FRAGCOORD.xy));
		if (fade_alpha <= thresh) {
			discard;
		}
	}
	ALBEDO = outline_color.rgb;
}
