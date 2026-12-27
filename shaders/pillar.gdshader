shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 col : source_color = vec4(1.0, 0.5, 0.2, 1.0);
uniform float t = 0.0;
uniform float swirl = 3.0;
void fragment() {
	float n = sin(UV.x * 25.13 + UV.y * swirl * 4.0 - TIME * 14.0) * 0.5 + 0.5;
	n *= sin(UV.x * 12.566 - UV.y * swirl * 2.0 + TIME * 9.0) * 0.4 + 0.6;
	float v = smoothstep(0.0, 0.55, UV.y);
	float a = v * (0.3 + n) * smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(0.6, 1.0, t));
	ALBEDO = mix(col.rgb, vec3(1.0), v * n * 0.45) * a;
}
