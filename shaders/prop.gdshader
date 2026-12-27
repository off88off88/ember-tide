shader_type spatial;
// 場景物件專用：擋在鏡頭與主角之間的部分會打洞透出。
// 低多邊形卡通著色：頂點色為底色，alpha 越低越會發光。
global uniform vec3 hero_at;
varying vec3 wv;
uniform float rim = 0.35;
void vertex() {
	wv = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
 COLOR.rgb = pow(COLOR.rgb, vec3(1.35)); }
void fragment() {
	vec3 hv = (VIEW_MATRIX * vec4(hero_at + vec3(0.0, 1.1, 0.0), 1.0)).xyz;
	vec2 off = wv.xy / wv.z - hv.xy / hv.z;
	float near = 1.0 - smoothstep(0.07, 0.15, length(off));
	if (wv.z > hv.z + 0.9 && near > 0.0) {
		vec2 g = mod(FRAGCOORD.xy, 4.0);
		float th = mod(floor(g.x) * 5.0 + floor(g.y) * 11.0, 16.0) / 16.0;
		if (th < near * 0.9) discard;
	}
	ALBEDO = COLOR.rgb;
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = COLOR.rgb * (1.0 - COLOR.a) * 1.5 + COLOR.rgb * f * rim;
	ROUGHNESS = 1.0;
}
void light() {
	float nl = dot(NORMAL, LIGHT) * 0.5 + 0.5;
	float b = smoothstep(0.44, 0.52, nl) * 0.72 + smoothstep(0.78, 0.84, nl) * 0.28;
	DIFFUSE_LIGHT += (0.08 + b) * ATTENUATION * LIGHT_COLOR / PI;
}
