shader_type spatial;
// 整群敵人共用一次繪製；動作全在頂點著色器計算。
// UV.x = 肢體編號, UV2 = 關節 (y, z)
// INSTANCE_CUSTOM: x 步伐相位, y 揮擊 (0..1 舉起, 負值揮下), z 閃光/蓄力/冰凍, w 燃盡
varying vec3 fx;
void vertex() {
	vec4 cd = INSTANCE_CUSTOM;
	int limb = int(UV.x + 0.5);
	float w = sin(cd.x);
	float a = 0.0;
	if (limb == 1) a = w * 0.75;
	else if (limb == 2) a = -w * 0.75;
	else if (limb == 3) a = -w * 0.5 - max(cd.y, 0.0) * 0.6;
	else if (limb == 4) a = w * 0.35 - cd.y * 2.5;
	else if (limb == 5) a = w * 0.06 + cd.y * 0.2;
	float c = cos(a), s = sin(a);
	vec2 p = VERTEX.yz - UV2;
	VERTEX.yz = vec2(p.x * c - p.y * s, p.x * s + p.y * c) + UV2;
	NORMAL.yz = vec2(NORMAL.y * c - NORMAL.z * s, NORMAL.y * s + NORMAL.z * c);
	if (limb != 1 && limb != 2) {
		VERTEX.y += abs(cos(cd.x)) * 0.05;
		VERTEX.z += cd.y * -0.12 * VERTEX.y;
	}
	// 翅膀：繞身體前後軸拍動
	if (limb == 6 || limb == 7) {
		float g = sin(TIME * 17.0 + cd.x) * 0.75 * (limb == 6 ? 1.0 : -1.0);
		float gc = cos(g), gs = sin(g);
		vec2 q = vec2(VERTEX.x, VERTEX.y - UV2.x);
		VERTEX.xy = vec2(q.x * gc - q.y * gs, q.x * gs + q.y * gc + UV2.x);
	}
	COLOR.rgb = pow(COLOR.rgb, vec3(1.35));
	fx = cd.yzw;
}
void fragment() {
	vec3 col = COLOR.rgb;
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	vec3 em = col * (1.0 - COLOR.a) * 1.7 + col * f * 0.5;
	if (fx.y > 0.0) em += vec3(1.0, 0.93, 0.8) * fx.y;
	else if (fx.y < -1.5) { col = mix(col, vec3(0.25, 0.6, 0.95), 0.75); em += vec3(0.05, 0.2, 0.4) * (0.4 + f); }
	else em += vec3(1.0, 0.18, 0.02) * (-fx.y) * (0.25 + f);
	col = mix(col, vec3(0.02), fx.z);
	em += vec3(1.0, 0.3, 0.05) * fx.z * (f + 0.15);
	ALBEDO = col;
	EMISSION = em;
	ROUGHNESS = 1.0;
}
void light() {
	float nl = dot(NORMAL, LIGHT) * 0.5 + 0.5;
	float b = smoothstep(0.44, 0.52, nl);
	DIFFUSE_LIGHT += (0.1 + b * 0.9) * ATTENUATION * LIGHT_COLOR / PI;
}
