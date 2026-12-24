shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Uzoqdagi saflar: bitta to'rtburchakda 10 otliq (rasm/lashkar.png, asbob/lashkar.gd). INSTANCE_CUSTOM: x har to'pga xos son
uniform sampler2D rasm : source_color, filter_linear_mipmap, repeat_disable;
uniform float jamoa = 0.0;
uniform float yaqin = 0.0; // shundan yaqini chizilmaydi
uniform float tez = 0.0; // 0 turibdi, 1 chopyapti
varying flat vec2 kat;
varying flat float och;
void vertex() {
	vec3 m = MODEL_MATRIX[3].xyz, k = CAMERA_POSITION_WORLD - m;
	float yon = atan(MODEL_MATRIX[2].x, MODEL_MATRIX[2].z), b = atan(k.x, k.z), xs = INSTANCE_CUSTOM.x;
	float hol = tez < 0.5 ? 0.0 : 1.0 + floor(fract(TIME * 2.3 + xs * 7.0) * 6.0);
	m.y += tez * abs(sin(TIME * 7.2 + xs * 22.0)) * 0.12;
	vec3 q;
	if (k.y > length(k.xz) * 1.4) { // tepadan
		kat = vec2(jamoa * 3.0 + (hol < 0.5 ? 0.0 : hol < 3.5 ? 1.0 : 2.0), 14.0);
		q = vec3(VERTEX.x, 1.2, -VERTEX.y);
		float c = cos(yon), s = sin(yon);
		q = vec3(q.x * c + q.z * s, q.y, -q.x * s + q.z * c);
	} else {
		kat = vec2(mod(round((yon - b) / (PI / 4.0)), 8.0), jamoa * 7.0 + hol);
		q = vec3(cos(b), 0.0, -sin(b)) * VERTEX.x + normalize(vec3(INV_VIEW_MATRIX[1].x, INV_VIEW_MATRIX[1].y + 0.4, INV_VIEW_MATRIX[1].z)) * (VERTEX.y + 2.3);
	}
	och = 0.88 + 0.3 * fract(xs * 13.7);
	if (length(k) < yaqin) q *= 0.0;
	VERTEX = transpose(mat3(MODEL_MATRIX)) * (m + q - MODEL_MATRIX[3].xyz);
	NORMAL = transpose(mat3(MODEL_MATRIX)) * vec3(0.0, 1.0, 0.0);
}
void fragment() {
	vec4 c = texture(rasm, (kat + clamp(UV, 0.01, 0.99)) / vec2(8.0, 15.0));
	ALBEDO = c.rgb * och * 0.62;
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = 0.4;
	ROUGHNESS = 1.0;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
