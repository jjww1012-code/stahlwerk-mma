shader_type sky;
global uniform float wind_t;
uniform sampler2D nz : filter_linear_mipmap, repeat_enable;
uniform vec3 sd = vec3(0.3,0.7,0.4); uniform float day = 1.0; uniform float low = 0.0;
float h(vec3 p){ return fract(sin(dot(p, vec3(12.98, 78.23, 37.7))) * 43758.5); }
void sky(){
	vec3 d = EYEDIR; float y = max(d.y, 0.0);
	vec3 zen = mix(vec3(0.075,0.215,0.58), vec3(0.12,0.17,0.38), low); vec3 hor = mix(vec3(0.66,0.74,0.84), vec3(1.0,0.60,0.36), low * 0.85);
	float s = max(dot(d, sd), 0.0); vec3 c = mix(hor, zen, pow(clamp(y * 1.25, 0.0, 1.0), 0.45)); c = mix(c, vec3(0.42,0.42,0.52), low * 0.45 * smoothstep(0.6, -0.4, dot(normalize(d.xz + 1e-4), normalize(sd.xz + 1e-4))));
	c += vec3(1.0,0.75,0.45) * pow(s, 14.0) * (0.12 + 0.35 * low);
	vec3 n = mix(vec3(0.050,0.066,0.112), vec3(0.018,0.026,0.060), sqrt(y)); vec3 g = floor(d * 190.0); float st = step(0.9975, h(g)) * smoothstep(0.05, 0.3, d.y) * h(g + 1.0);
	c = mix(n + st * 0.5, c, day);
	if (d.y > 0.01){ // Haufenwolken mit Lichtkante, darueber feine Schleier
		vec2 q = d.xz / (d.y + 0.22) * 0.021; float w = wind_t * 0.0006; vec2 wr = (texture(nz, q * 1.3 + w).ba - 0.5) * 0.02;
		float f = texture(nz, q + w + wr).r * 0.56 + texture(nz, q * 2.9 - w + wr).r * 0.27 + texture(nz, q * 8.3).g * 0.17; vec2 ls = normalize(sd.xz + 1e-4) * 0.006; float f2 = texture(nz, q + w + wr + ls).r * 0.56 + texture(nz, q * 2.9 - w + wr + ls * 2.9).r * 0.27 + 0.085;
		float cl = smoothstep(0.52, 0.66, f) * smoothstep(0.01, 0.20, d.y); float lit = clamp(0.62 + (f - f2) * 6.0 - smoothstep(0.58, 0.85, f) * 0.35, 0.0, 1.0);
		vec3 cc = mix(mix(vec3(0.50,0.56,0.66), vec3(0.50,0.38,0.44), low), mix(vec3(1.08,1.05,1.0), vec3(1.25,0.74,0.46), low), lit); cc += vec3(1.0,0.8,0.55) * pow(s, 9.0) * (1.0 - cl) * 0.8; cc *= mix(0.03, 1.0, day); c = mix(c, cc, cl * 0.92);
		float ci = smoothstep(0.52, 0.80, texture(nz, q * vec2(0.35, 1.5) + 0.3 + w * 0.4).g) * smoothstep(0.12, 0.5, d.y); c = mix(c, mix(vec3(0.95), vec3(1.0,0.70,0.55), low) * mix(0.03, 1.0, day), ci * 0.28 * (1.0 - cl)); }
	if (!AT_CUBEMAP_PASS) c += vec3(1.0,0.9,0.7) * smoothstep(0.99985, 0.99995, s) * 18.0 * day;
	vec3 md = normalize(vec3(-0.4,0.75,0.35)); c += vec3(0.8,0.85,0.9) * smoothstep(0.9997, 0.9998, dot(d, md)) * (1.0 - day) * (0.8 + 0.4 * texture(nz, d.xz * 6.0).r);
	COLOR = c;
}
