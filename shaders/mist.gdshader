shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
// 塔外的雲海
uniform vec3 low : source_color;
uniform vec3 top : source_color;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec2 wp;
void vertex() { wp = VERTEX.xz; }
void fragment() {
	float a = texture(noise, wp * 0.006 + TIME * 0.003).r;
	float b = texture(noise, wp * 0.017 - TIME * 0.005).r;
	float n = smoothstep(0.35, 0.7, a * 0.6 + b * 0.4);
	ALBEDO = mix(mix(low * 0.55, mix(low, top, 0.55), n), low, smoothstep(50.0, 95.0, length(wp)));
}
