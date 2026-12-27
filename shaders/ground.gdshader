shader_type spatial;
// 塔內地板：pat 決定鋪面花樣，edges 是場地輪廓（每個角度的半徑）。
uniform vec3 c1 : source_color;
uniform vec3 c2 : source_color;
uniform vec3 c3 : source_color;
uniform vec3 glow : source_color = vec3(0.0);
uniform vec3 accent : source_color = vec3(1.0);
uniform float radius = 26.0;
uniform int pat = 0;
uniform float edges[64];
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec2 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }

float hash(vec2 p) { return fract(sin(dot(p, vec2(71.3, 17.7))) * 431.7); }

// 回傳 x 到磚縫的距離、y 磚塊亂數
vec2 tile(vec2 p) {
	float r = length(p);
	if (pat == 0) {
		float ring = floor(r / 2.6);
		float seg = max(6.0, ring * 6.0);
		float ang = (atan(p.y, p.x) / 6.28318 + 0.5) * seg + mod(ring, 2.0) * 0.5;
		float gr = min(fract(r / 2.6), 1.0 - fract(r / 2.6)) * 2.6;
		float ga = min(fract(ang), 1.0 - fract(ang)) * 6.28318 * r / seg;
		return vec2(min(gr, ga), hash(vec2(ring, floor(ang))));
	}
	if (pat == 1) {
		vec2 q = p / 2.4;
		vec2 g = min(fract(q), 1.0 - fract(q)) * 2.4;
		return vec2(min(g.x, g.y), mod(floor(q.x) + floor(q.y), 2.0) * 0.8 + 0.1);
	}
	if (pat == 2) {
		vec2 s = vec2(1.0, 1.7320508);
		vec2 q = p / 2.2;
		vec2 a = mod(q, s) - s * 0.5;
		vec2 b = mod(q - s * 0.5, s) - s * 0.5;
		vec2 g = dot(a, a) < dot(b, b) ? a : b;
		vec2 id = q - g;
		g = abs(g);
		return vec2((0.5 - max(dot(g, normalize(s)), g.x)) * 2.2, hash(floor(id * 4.0 + 0.5)));
	}
	if (pat == 3) {
		float row = floor(p.x / 0.9);
		float y = p.y / 5.0 + hash(vec2(row, 3.0));
		return vec2(min(min(fract(p.x / 0.9), 1.0 - fract(p.x / 0.9)) * 0.9, min(fract(y), 1.0 - fract(y)) * 5.0), hash(vec2(row, floor(y))));
	}
	if (pat == 4) {
		vec2 q = p / 1.6;
		q.x += mod(floor(q.y), 2.0) * 0.5;
		q.x *= 0.5;
		vec2 g = min(fract(q), 1.0 - fract(q)) * vec2(3.2, 1.6);
		return vec2(min(g.x, g.y), hash(floor(q)));
	}
	if (pat == 5) {
		vec2 q = p / 1.7;
		vec2 i = floor(q);
		float d1 = 9.0, d2 = 9.0;
		vec2 id = i;
		for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
			vec2 c = i + vec2(float(x), float(y));
			float d = length(q - c - 0.5 - (vec2(hash(c), hash(c + 7.0)) - 0.5) * 0.8);
			if (d < d1) { d2 = d1; d1 = d; id = c; } else if (d < d2) d2 = d;
		}
		return vec2((d2 - d1) * 1.0, hash(id));
	}
	if (pat == 6) {
		vec2 q = vec2(p.x + p.y, p.x - p.y) / 3.4;
		vec2 g = min(fract(q), 1.0 - fract(q)) * 2.4;
		return vec2(min(g.x, g.y), mod(floor(q.x) + floor(q.y), 2.0) * 0.7 + 0.15);
	}
	if (pat == 7) {
		float a = (atan(p.y, p.x) / 6.28318 + 0.5) * 24.0 + r * 0.12;
		return vec2(min(fract(a), 1.0 - fract(a)) * 6.28318 * r / 24.0, mod(floor(a), 2.0) * 0.9);
	}
	return vec2(1.0, 0.5); // 8：裸岩，不鋪磚
}

void fragment() {
	float a = texture(noise, wp * 0.012).r;
	float b = texture(noise, wp * 0.055 + 0.3).r;
	float d = texture(noise, wp * 0.21).r;
	vec3 col = mix(c1, c2, smoothstep(0.42, 0.58, a * 0.6 + b * 0.4));
	col = mix(col, c3, smoothstep(0.57, 0.66, b * 0.65 + a * 0.35));
	col *= 0.82 + d * 0.36;
	float crack = 1.0 - smoothstep(0.0, 0.022, abs(b - 0.5) + abs(d - 0.5) * 0.12);
	float r = length(wp);
	vec2 t = tile(wp);
	col *= 0.84 + t.y * 0.32;
	col = mix(col, col * 0.45, (1.0 - smoothstep(0.03, 0.09, t.x)) * 0.75);
	float u = fract(atan(wp.x, wp.y) / 6.28318 + 1.0) * 64.0;
	int i = int(u) % 64;
	float e = mix(edges[i], edges[(i + 1) % 64], fract(u));
	float inlay = smoothstep(0.16, 0.08, abs(e - 1.7 - r)) + smoothstep(0.1, 0.05, abs(e - 2.2 - r));
	if (pat != 8 && pat != 3) inlay += smoothstep(0.16, 0.1, abs(r - radius * 0.24)) + smoothstep(0.12, 0.06, abs(r - radius * 0.27));
	col = mix(col, accent * 0.55 + col * 0.3, clamp(inlay, 0.0, 1.0) * 0.6);
	ALBEDO = mix(col, col * 0.55, crack * 0.5);
	EMISSION = glow * crack * (0.7 + 0.3 * sin(TIME * 1.5 + a * 20.0));
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
