shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// 天氣粒子：固定數量的小片在主角周圍循環。VERTEX 是盒內的起始位置，UV 是角落。
global uniform vec3 hero_at;
uniform vec3 vel = vec3(0.0, -4.0, 0.0);
uniform vec3 col : source_color = vec3(1.0);
uniform float size = 0.06;
uniform float stretch = 1.0;
uniform float sway = 0.5;
uniform float alpha = 0.8;
varying float a;
void vertex() {
	vec3 box = vec3(34.0, 13.0, 30.0);
	vec3 p = VERTEX * box + vel * TIME * (0.8 + 0.4 * VERTEX.x);
	p.xz += sin(TIME * vec2(0.9, 1.3) + VERTEX.zx * 40.0) * sway;
	vec3 o = vec3(hero_at.x, 0.0, hero_at.z - 3.0);
	p.xz = mod(p.xz - o.xz, box.xz) - box.xz * 0.5 + o.xz;
	p.y = mod(p.y, box.y);
	vec3 v = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
	vec2 dir = (VIEW_MATRIX * vec4(vel, 0.0)).xy;
	dir = length(dir) > 0.01 ? normalize(dir) : vec2(0.0, 1.0);
	if (stretch < 1.5) { float s = TIME * 2.0 + VERTEX.z * 30.0; dir = vec2(sin(s), cos(s)); }
	vec2 side = vec2(dir.y, -dir.x);
	float flip = stretch < 0.9 ? 0.3 + 0.7 * abs(sin(TIME * 3.0 + VERTEX.y * 50.0)) : 1.0;
	v.xy += (side * UV.x * flip + dir * UV.y * max(stretch, 1.0)) * size;
	a = smoothstep(3.0, 7.0, -v.z) * smoothstep(0.0, 1.0, p.y) * smoothstep(box.y, box.y - 2.0, p.y);
	POSITION = PROJECTION_MATRIX * vec4(v, 1.0);
}
void fragment() {
	ALBEDO = col;
	ALPHA = a * alpha * (1.0 - smoothstep(0.55, 1.0, length(UV)));
}
