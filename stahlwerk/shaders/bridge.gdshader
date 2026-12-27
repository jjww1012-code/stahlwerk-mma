shader_type spatial;
render_mode cull_disabled;
uniform sampler2D nz : filter_linear_mipmap, repeat_enable;
varying vec4 c0; varying vec3 wp;
float h1(vec2 p){ return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex(){ c0 = CUSTOM0; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment(){
	float s = floor(c0.a * 255.0 + 0.5); vec3 c = c0.rgb * c0.rgb; float n = texture(nz, UV * 0.15).r; float g = texture(nz, UV * 0.9).g; vec3 em = vec3(0.0);
	c *= 0.7 + 0.6 * n; ROUGHNESS = 0.85;
	if (s == 1.0){ vec2 q = wp.xz; c = vec3(0.066, 0.067, 0.071) * (0.86 + 0.28 * texture(nz, q * 1.1).g) * (0.86 + 0.28 * texture(nz, q * 0.0043).a) * (1.0 + (texture(nz, q * 4.7).g - 0.5) * 0.9); ROUGHNESS = 0.82; float m = UV2.x * 0.5; if (UV2.y > 0.5){ if (abs(UV.x - m) < 0.07 && fract(UV.y / 9.0) < 0.5) c = vec3(0.6); if (abs(abs(UV.x - m) - m + 0.3) < 0.06) c = vec3(0.55); } }
	if (s == 5.0){ vec2 q = wp.xz * 2.2; q.x += step(1.0, mod(q.y, 2.0)) * 0.5; vec2 f = abs(fract(q) - 0.5); c = mix(vec3(0.215,0.205,0.19), vec3(0.17,0.166,0.16), n) * (0.9 + 0.2 * h1(floor(q))) * mix(0.72, 1.0, smoothstep(0.5, 0.46, max(f.x, f.y))); }
	if (s == 7.0){ vec2 q = vec2(UV.y / 0.62, UV.x / 0.31); q.x += 0.5 * mod(floor(q.y), 2.0); vec2 f = abs(fract(q) - 0.5); float j = smoothstep(0.5, 0.44, f.x) * smoothstep(0.5, 0.42, f.y); float t = h1(floor(q)); c = c0.rgb * c0.rgb * mix(vec3(1.0), vec3(1.12, 0.92, 0.84), t) * (0.72 + 0.4 * h1(floor(q) + 3.7)) * (0.75 + 0.5 * g) * mix(0.55, 1.0, j) * (0.8 + 0.4 * n); ROUGHNESS = 0.92; }
	if (s == 8.0){ float b = floor(UV.y / 0.16); float f = abs(fract(UV.y / 0.16) - 0.5); c = c0.rgb * c0.rgb * (0.7 + 0.6 * h1(vec2(b, 1.0))) * (0.75 + 0.5 * g) * smoothstep(0.5, 0.45, f); }
	if (s == 6.0){ bool ho = UV2.x > 0.5; float p = abs(fract(UV.y / 2.0) - 0.5) * 2.0; bool an = ho ? (p < 0.06 || abs(UV.x - 0.5) < 0.06 || UV.x > 0.9) : (p < 0.035 || abs(fract(UV.y / 0.13) - 0.5) * 0.13 < 0.011 || abs(UV.x - 0.1) < 0.022 || UV.x > 0.96);
		float w = fwidth(UV.y); if (!an && (ho || w < 0.05 || fract(FRAGCOORD.x * 0.5 + floor(FRAGCOORD.y) * 0.5) < 0.6)) discard; c = c0.rgb * c0.rgb * (0.8 + 0.4 * g); ROUGHNESS = 0.5; }
	// Tunnel: 9 Fliesenwand, 10 Gewoelbe mit Lichtband, 11 Leuchtkoerper
	if (s == 9.0){ vec2 q = vec2(UV.y / 0.30, UV.x / 0.15); vec2 f = abs(fract(q) - 0.5); float fw = max(fwidth(q.x), fwidth(q.y)); float fu = mix(smoothstep(0.5, 0.45, max(f.x, f.y)), 0.92, clamp(fw * 1.6, 0.0, 1.0)); c = vec3(0.70, 0.69, 0.63) * (0.90 + 0.12 * h1(floor(q)) * clamp(1.0 - fw, 0.0, 1.0)) * mix(0.55, 1.0, fu); if (UV.x > 1.05 && UV.x < 1.35) c *= vec3(0.16, 0.36, 0.30); if (UV.x < 0.45) c *= 0.55; c *= mix(0.80, 1.0, smoothstep(0.35, 0.65, texture(nz, UV * vec2(0.4, 0.03)).r)); float fg = fract(UV.y / 12.0); c *= smoothstep(0.0, 0.004, fg); ROUGHNESS = 0.28; em = c * (0.13 + 0.10 * smoothstep(0.0, 3.0, UV.x)); }
	if (s == 10.0){ c = vec3(0.30, 0.295, 0.28) * (0.75 + 0.5 * n) * (0.85 + 0.3 * g); float fg = fract(UV.y / 12.0); c *= smoothstep(0.0, 0.006, fg); float l = step(fract(UV.y / 6.0), 0.62) * step(abs(abs(UV.x) - 2.55), 0.13); em = vec3(1.0, 0.93, 0.80) * l * 5.5 + c * (0.12 + 0.35 * exp(-abs(abs(UV.x) - 2.55) * 1.6)); }
	if (s == 11.0){ c = c0.rgb; em = c * 2.6; }
	if (s == 3.0){ float t = fract(UV.y / 4.0); c = vec3(0.55,0.54,0.50) * (0.75 + 0.4 * n); c *= smoothstep(0.0, 0.02, t); em = c * 0.22; }
	if (s == 4.0){ float t = fract(UV.y / 8.0); float m = UV2.x * 0.5; float l = step(t, 0.28) * step(abs(abs(UV.x - m) - m * 0.45), 0.16); em = vec3(1.0,0.86,0.62) * l * 5.0 + c * 0.12; }
	ALBEDO = c; EMISSION = em; if (!FRONT_FACING) NORMAL = -NORMAL;
}
