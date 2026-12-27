shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform vec4 col : source_color = vec4(1.0);
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.5);
	ALBEDO = mix(col.rgb * 0.9, vec3(1.0), f * 0.6) * (1.2 + 0.4 * sin(TIME * 6.0));
}
