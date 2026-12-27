shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// 敵方招式預警圈
uniform float t = 0.0;
void fragment() {
	float r = length(UV * 2.0 - 1.0);
	float edge = smoothstep(0.93, 0.96, r) * smoothstep(1.0, 0.98, r);
	float fill = step(r, t) * 0.38 + step(r, 1.0) * 0.14;
	ALBEDO = mix(vec3(0.95, 0.12, 0.04), vec3(1.0, 0.7, 0.3), edge);
	ALPHA = clamp(edge + fill, 0.0, 0.9) * step(r, 1.0);
}
