shader_type spatial;
uniform vec3 c1 : source_color;
uniform vec3 c2 : source_color;
uniform vec3 c3 : source_color;
uniform vec3 glow : source_color = vec3(0.0);
uniform vec3 accent : source_color = vec3(1.0);
uniform float radius = 26.0;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec2 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }
void fragment() {
	float a = texture(noise, wp * 0.012).r;
	float b = texture(noise, wp * 0.055 + 0.3).r;
	float d = texture(noise, wp * 0.21).r;
	vec3 col = mix(c1, c2, smoothstep(0.42, 0.58, a * 0.6 + b * 0.4));
	col = mix(col, c3, smoothstep(0.57, 0.66, b * 0.65 + a * 0.35));
	col *= 0.82 + d * 0.36;
	float crack = 1.0 - smoothstep(0.0, 0.022, abs(b - 0.5) + abs(d - 0.5) * 0.12);
	// 塔內石板：同心圓環與放射縫
	float r = length(wp);
	float ring = floor(r / 2.6);
	float seg = max(6.0, floor(ring * 6.0));
	float ang = (atan(wp.y, wp.x) / 6.28318 + 0.5) * seg + mod(ring, 2.0) * 0.5;
	float gr = min(fract(r / 2.6), 1.0 - fract(r / 2.6)) * 2.6;
	float ga = min(fract(ang), 1.0 - fract(ang)) * 6.28318 * r / seg;
	float seam = 1.0 - smoothstep(0.03, 0.09, min(gr, ga));
	float cell = fract(sin(ring * 71.3 + floor(ang) * 17.7) * 431.7);
	col *= 0.9 + cell * 0.2;
	col = mix(col, col * 0.45, seam * 0.75);
	float inlay = smoothstep(0.16, 0.1, abs(r - radius * 0.42)) + smoothstep(0.12, 0.06, abs(r - radius * 0.46)) + smoothstep(0.2, 0.12, abs(r - radius * 0.93));
	col = mix(col, accent * 0.55 + col * 0.3, clamp(inlay, 0.0, 1.0) * 0.6);
	ALBEDO = mix(col, col * 0.55, crack * 0.5);
	EMISSION = glow * crack * (0.7 + 0.3 * sin(TIME * 1.5 + a * 20.0));
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
