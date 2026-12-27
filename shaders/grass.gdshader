shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform vec3 base : source_color;
uniform vec3 tip : source_color;
uniform vec3 hero = vec3(0.0);
varying float h;
varying float tint;
void vertex() {
	h = UV.y;
	vec3 w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	tint = fract(sin(dot(w.xz, vec2(12.9, 78.2))) * 437.5);
	VERTEX.x += sin(TIME * 1.8 + w.x * 0.4 + w.z * 0.3) * 0.12 * h * h;
	vec2 away = w.xz - hero.xz;
	float k = max(0.0, 1.3 - length(away)) * h;
	VERTEX.y *= 1.0 - k * 0.5;
	NORMAL = vec3(0.0, 1.0, 0.0);
}
void fragment() {
	ALBEDO = mix(base, tip, h) * (0.8 + tint * 0.4);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
