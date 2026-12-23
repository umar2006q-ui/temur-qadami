// Yer ustidan suzib o'tadigan bulut soyalari: yer, o't, daraxt va binolarga bir xil tushadi
uniform sampler2D bsh : repeat_enable, filter_linear_mipmap;
uniform float bulut_k = 0.0; // 0 soya yo'q
float bulut(vec2 p) {
	float n = textureLod(bsh, p * 0.0009 + TIME * vec2(0.0011, 0.0006), 0.0).r * 0.75 + textureLod(bsh, p * 0.0037 + TIME * vec2(0.0021, 0.0009), 0.0).g * 0.25;
	return 1.0 - bulut_k * smoothstep(0.50, 0.62, n);
}
