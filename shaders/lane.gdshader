shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// 敵方衝刺路線：由起點往終點填滿，箭頭指出方向
uniform float t = 0.0;
void fragment() {
	float side = abs(UV.x * 2.0 - 1.0);
	float edge = smoothstep(0.86, 0.92, side);
	float arrow = step(0.5, fract(UV.y * 5.0 - side * 0.35 - t * 2.0)) * 0.16;
	ALBEDO = mix(vec3(0.95, 0.12, 0.04), vec3(1.0, 0.7, 0.3), edge);
	ALPHA = clamp(edge * 0.7 + 0.14 + arrow + step(UV.y, t) * 0.26, 0.0, 0.85);
}
