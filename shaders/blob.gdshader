shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
void fragment() {
	float r = length(UV * 2.0 - 1.0);
	ALBEDO = vec3(0.01, 0.01, 0.03);
	ALPHA = smoothstep(1.0, 0.2, r) * 0.5;
}
