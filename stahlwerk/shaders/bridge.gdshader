shader_type spatial;
render_mode cull_disabled;
uniform sampler2D nz : filter_linear_mipmap, repeat_enable;
varying vec4 c0;
void vertex(){ c0 = CUSTOM0; }
void fragment(){
	float s = floor(c0.a * 255.0 + 0.5); vec3 c = c0.rgb * c0.rgb; float n = texture(nz, UV * 0.15).r; float g = texture(nz, UV * 0.9).g; vec3 em = vec3(0.0);
	c *= 0.7 + 0.6 * n; ROUGHNESS = 0.85;
	if (s == 1.0){ c = vec3(0.075) * (0.7 + 0.6 * g); float m = UV2.x * 0.5; if (abs(UV.x - m) < 0.08 && fract(UV.y / 9.0) < 0.5) c = vec3(0.6); if (abs(abs(UV.x - m) - m + 1.1) < 0.07) c = vec3(0.6); }
	if (s == 3.0){ float t = fract(UV.y / 4.0); c = vec3(0.55,0.54,0.50) * (0.75 + 0.4 * n); c *= smoothstep(0.0, 0.02, t); em = c * 0.22; }
	if (s == 4.0){ float t = fract(UV.y / 8.0); float m = UV2.x * 0.5; float l = step(t, 0.28) * step(abs(abs(UV.x - m) - m * 0.45), 0.16); em = vec3(1.0,0.86,0.62) * l * 5.0 + c * 0.12; }
	if (s == 1.0) em = c * 0.05;
	ALBEDO = c; EMISSION = em; if (!FRONT_FACING) NORMAL = -NORMAL;
}
