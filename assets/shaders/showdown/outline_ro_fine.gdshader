shader_type spatial;
render_mode cull_front, unshaded;

uniform vec4 outline_color : source_color = vec4(0.29, 0.21, 0.18, 1.0);
uniform float outline_width : hint_range(0.0, 0.05) = 0.008;

void vertex() {
	vec4 mv_pos = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec3 mv_norm = normalize(MODELVIEW_NORMAL_MATRIX * NORMAL);
	// 抑制輪廓朝攝影機前凸，避免近看五官與武器銳邊穿模或糊邊
	mv_norm.z -= 0.05;
	mv_norm = normalize(mv_norm);

	// 兼顧透視與正交縮放視距自適應：拉近特寫維持極細膩線條，拉遠不消失
	float is_ortho = step(0.5, PROJECTION_MATRIX[3][3]);
	float cam_span = mix(max(-mv_pos.z, 0.5) * 0.45, 1.0 / max(abs(PROJECTION_MATRIX[1][1]), 0.01), is_ortho);
	float adaptive_scale = clamp(cam_span * 0.26, 0.75, 1.38);

	vec3 displaced = mv_pos.xyz + mv_norm * (outline_width * adaptive_scale);
	VERTEX = (inverse(MODELVIEW_MATRIX) * vec4(displaced, 1.0)).xyz;
}

void fragment() {
	ALBEDO = outline_color.rgb;
}
