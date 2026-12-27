shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, fog_disabled;
uniform vec4 col : source_color = vec4(1.0, 0.6, 0.2, 1.0);
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float s = sin(a * 3.0 + r * 9.0 - TIME * 4.0) * 0.5 + 0.5;
	float s2 = sin(a * 5.0 - r * 14.0 - TIME * 3.0) * 0.5 + 0.5;
	vec3 c = mix(col.rgb * 0.25, col.rgb * 1.6, s * s2);
	ALBEDO = mix(c, vec3(1.0), smoothstep(0.35, 0.0, r) * 0.8);
	ALPHA = smoothstep(1.0, 0.92, r) * 0.95;
}
