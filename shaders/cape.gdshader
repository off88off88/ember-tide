shader_type spatial;
render_mode cull_disabled;
uniform vec4 col : source_color = vec4(0.6, 0.1, 0.12, 1.0);
uniform vec4 trim : source_color = vec4(0.9, 0.75, 0.4, 1.0);
uniform float speed = 0.0;
void vertex() {
	float k = UV.y;
	VERTEX.z -= k * k * (0.12 + speed * 0.75) + sin(TIME * (3.0 + speed * 6.0) - k * 4.0 + UV.x * 1.5) * 0.06 * k;
	VERTEX.y += k * k * speed * 0.35;
}
void fragment() {
	bool edge = UV.y > 0.93 || UV.x < 0.06 || UV.x > 0.94;
	ALBEDO = edge ? trim.rgb : col.rgb * (0.75 + 0.25 * sin(UV.x * 18.0));
	ROUGHNESS = 1.0;
}
void light() {
	float nl = abs(dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += (0.35 + 0.65 * smoothstep(0.2, 0.5, nl)) * ATTENUATION * LIGHT_COLOR / PI;
}
