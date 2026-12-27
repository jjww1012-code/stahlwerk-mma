shader_type spatial;
render_mode cull_back;
uniform sampler2D nz : filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 wp; varying vec3 wn; varying float id;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); id = INSTANCE_CUSTOM.x; }
void fragment(){
	vec3 a = abs(wn); vec2 u = a.y > max(a.x, a.z) ? wp.xz : (a.x > a.z ? wp.zy : wp.xy);
	float n = texture(nz, u * 0.55).r, m = texture(nz, u * 1.9 + 0.3).r, g = texture(nz, u * 0.09).r;
	float t = smoothstep(0.2, 0.75, m * 0.65 + n * 0.45);
	vec3 c = mix(vec3(0.012, 0.026, 0.008), mix(vec3(0.060, 0.125, 0.030), vec3(0.095, 0.150, 0.040), id), t);
	c = mix(c, c * vec3(1.35, 1.15, 0.7), smoothstep(0.55, 0.8, g) * 0.6);
	ALBEDO = c * (0.75 + 0.35 * wn.y); ROUGHNESS = 0.85; SPECULAR = 0.25; AO = 0.35 + 0.65 * t;
	vec2 d = vec2(texture(nz, u * 1.9 + vec2(0.306, 0.3)).r - m, texture(nz, u * 1.9 + vec2(0.3, 0.306)).r - m) * 5.0;
	vec3 tx = a.y > max(a.x, a.z) ? vec3(1, 0, 0) : (a.x > a.z ? vec3(0, 0, 1) : vec3(1, 0, 0)), ty = a.y > max(a.x, a.z) ? vec3(0, 0, 1) : vec3(0, 1, 0);
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(wn - (tx * d.x + ty * d.y) * 0.8), 0.0)).xyz); BACKLIGHT = vec3(0.02, 0.05, 0.01);
}
