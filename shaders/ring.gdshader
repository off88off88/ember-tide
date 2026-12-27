shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 col : source_color = vec4(1.0);
uniform float t = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float R = 1.0 - pow(1.0 - t, 3.0);
	float band = smoothstep(R - 0.28, R - 0.02, r) * smoothstep(R, R - 0.03, r);
	float ang = atan(p.y, p.x);
	band *= 0.7 + 0.3 * sin(ang * 24.0 + r * 9.0);
	float core = (1.0 - smoothstep(0.0, R, r)) * 0.25;
	ALBEDO = col.rgb * (band + core) * (1.0 - t) * 2.0;
}
