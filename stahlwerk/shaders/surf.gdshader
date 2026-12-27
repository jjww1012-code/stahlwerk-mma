shader_type spatial;
render_mode cull_back;
uniform sampler2D nz : filter_linear_mipmap_anisotropic, repeat_enable; uniform int kind = 0;
varying vec3 p; varying vec3 wn; varying vec3 vc;
void vertex(){ p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); vc = COLOR.rgb; }
float h1(vec2 a){ return fract(sin(dot(a, vec2(127.1, 311.7))) * 43758.5453); }
void fragment(){
	vec3 a = abs(wn); vec2 uv = a.y > 0.6 ? p.xz : vec2(dot(p.xz, normalize(vec2(-wn.z, wn.x) + 1e-5)), p.y); vec3 c = vc * vc; float aa = clamp((fwidth(uv.x) + fwidth(uv.y)), 0.002, 1.0); float fd = 1.0 - smoothstep(0.1, 0.5, aa);
	float n = texture(nz, uv * 0.13).r, g = texture(nz, uv * 0.9).g; float r = 0.85; float s = 0.3;
	if (kind == 0){ vec2 q = uv / vec2(0.9, 0.42); q.x += 0.5 * mod(floor(q.y), 2.0); vec2 f = abs(fract(q) - 0.5); c *= mix(1.0, (0.84 + 0.3 * h1(floor(q))) * mix(0.62, 1.0, smoothstep(0.5, 0.47, max(f.x, f.y))), fd * step(a.y, 0.6)); c *= 0.8 + 0.3 * n + 0.16 * (g - 0.5); }
	else if (kind == 1){ vec2 q = uv / vec2(0.16, 1.7); q.y += h1(vec2(floor(q.x), 1.0)) * 7.0; float f = abs(fract(q.x) - 0.5); float k = texture(nz, vec2(uv.x * 2.4, uv.y * 0.16) + h1(floor(q))).r; c *= (0.72 + 0.35 * h1(floor(q)) + 0.4 * (k - 0.5)) * mix(1.0, 0.55, smoothstep(0.47, 0.5, f) * fd); r = 0.42; s = 0.45; }
	else if (kind == 2){ vec2 q = uv / 0.3; vec2 f = abs(fract(q) - 0.5); c *= mix(0.96, mix(0.55, 1.0, smoothstep(0.5, 0.475, max(f.x, f.y))), fd) * (0.94 + 0.1 * h1(floor(q))); r = 0.22; s = 0.5; }
	else if (kind == 3){ c *= 0.86 + 0.22 * n; r = 0.3; s = 0.45; }
	else if (kind == 4){ c *= 0.7 + 0.6 * texture(nz, uv * 5.0).g; r = 1.0; s = 0.05; }
	else if (kind == 5){ c *= 0.93 + 0.1 * n + 0.06 * (g - 0.5); r = 0.95; s = 0.15; }
	else if (kind == 6){ vec2 q = uv / vec2(0.25, 0.08); q.x += 0.5 * mod(floor(q.y), 2.0); vec2 f = abs(fract(q) - 0.5) * vec2(0.25, 0.08); float m = smoothstep(0.0, 0.008, min(0.125 - f.x, 0.04 - f.y) - 0.004); float bd = 1.0 - smoothstep(0.02, 0.07, aa); c = mix(vec3(0.16,0.145,0.13), c * mix(1.0, 0.7 + 0.6 * h1(floor(q)), bd), mix(0.85, m, bd)); }
	else { vec2 q = uv; vec2 f = abs(fract(q) - 0.5); float sp = smoothstep(0.78, 0.84, texture(nz, uv * 9.0).g) * (1.0 - smoothstep(0.004, 0.02, aa)) * step(a.y, 2.0); c *= mix(0.55, 1.0, smoothstep(0.5, 0.493, max(f.x, f.y))) * (0.86 + 0.28 * texture(nz, uv * 3.0).g) * (0.9 + 0.2 * n); c += sp * vec3(0.10, 0.11, 0.13); r = 0.72; }
	ALBEDO = c; ROUGHNESS = r; SPECULAR = s;
}
