shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 col : source_color = vec4(0.5, 0.8, 1.0, 1.0);
uniform float t = 0.0;
void fragment() {
	float head = t * 1.7;
	float d = head - UV.x;
	float trail = d < 0.0 ? 0.0 : exp(-d * 3.2);
	float edge = pow(UV.y, 1.6) * smoothstep(1.0, 0.93, UV.y);
	float streak = 0.75 + 0.25 * sin(UV.y * 40.0);
	float a = trail * edge * streak * (1.0 - smoothstep(0.55, 1.0, t)) * smoothstep(0.0, 0.05, UV.x) * smoothstep(1.0, 0.95, UV.x);
	ALBEDO = mix(col.rgb, vec3(1.0), pow(UV.y, 7.0) * trail) * a * 2.0;
}
