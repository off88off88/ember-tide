shader_type spatial;
// 低多邊形卡通著色：頂點色為底色，alpha 越低越會發光。
uniform float flash = 0.0;
uniform vec3 flash_color : source_color = vec3(1.0);
uniform float rim = 0.35;
void vertex() { COLOR.rgb = pow(COLOR.rgb, vec3(1.35)); }
void fragment() {
	ALBEDO = COLOR.rgb;
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = COLOR.rgb * (1.0 - COLOR.a) * 1.5 + COLOR.rgb * f * rim + flash_color * flash;
	ROUGHNESS = 1.0;
}
void light() {
	float nl = dot(NORMAL, LIGHT) * 0.5 + 0.5;
	float b = smoothstep(0.44, 0.52, nl) * 0.72 + smoothstep(0.78, 0.84, nl) * 0.28;
	DIFFUSE_LIGHT += (0.08 + b) * ATTENUATION * LIGHT_COLOR / PI;
}
