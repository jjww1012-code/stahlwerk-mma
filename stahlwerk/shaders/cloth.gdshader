shader_type spatial;
render_mode cull_disabled;
// mode 0: Textur mit Einfaerbung, 1: Kampfshorts, 2: Handschuhe
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, hint_default_white; uniform sampler2D nz : filter_linear_mipmap, repeat_enable; uniform sampler2D txt : filter_linear, repeat_disable; uniform int mode = 0; uniform vec3 col : source_color = vec3(1.0); uniform vec3 col2 : source_color = vec3(1.0); uniform float tintamt = 0.0; uniform float tint2 = 0.0; uniform int pat = 0; uniform float hem = 0.62;
varying vec3 rp;
void vertex(){ rp = CUSTOM0.xyz; }
void fragment(){
	float n = texture(nz, (rp.xy + rp.zx) * 1.7).r, f = texture(nz, rp.xy * 26.0 + rp.zz * 9.0).g; vec3 c; float r = 0.85;
	if (mode == 0){ vec4 t = texture(tex, UV); if (t.a < 0.35) discard; float l = dot(t.rgb, vec3(0.33)); c = rp.y > 0.565 ? mix(t.rgb, col * (0.25 + 1.5 * l), tintamt) : mix(t.rgb, col2 * (0.25 + 1.5 * l), tint2); }
	else if (mode == 1){ c = col; float tl = dot(vec3(abs(rp.x), rp.yz) - vec3(0.110,0.049,0.012), vec3(0.1139,-0.9923,0.0475)) / 0.4212; if (rp.y > 0.158 || tl > hem) discard; float side = smoothstep(0.035, 0.03, abs(rp.z - 0.012)) * step(0.1, abs(rp.x));
		if (pat == 1) c = mix(c, col2, side); else if (pat == 2) c = mix(c, col2, step(0.5, fract((rp.y + abs(rp.x) * 0.8) * 7.0)) * step(0.05, abs(rp.x))); else if (pat == 3) c = mix(c, col2, smoothstep(0.48, 0.55, n)); else if (pat == 4) c = mix(c, col2, smoothstep(-0.02, -0.2, rp.y)); else if (pat == 5) c = mix(c, col2, step(0.0, rp.x));
		if (rp.y > 0.105) c = mix(col2, c, 0.15) * 0.8; 
		vec2 q = vec2((rp.x + 0.075) / 0.15, 1.0 - (rp.y - 0.112) / 0.035); if (rp.z > 0.0 && q.x > 0.0 && q.x < 1.0 && q.y > 0.0 && q.y < 1.0) c = mix(c, col, texture(txt, q).r);
		c *= 0.82 + 0.3 * n; c *= 0.93 + 0.14 * f; r = 0.62; }
	else { c = col; float u = dot(vec3(abs(rp.x), rp.yz) - vec3(0.431,0.245,0.176), vec3(0.3536,-0.6230,0.6959)) / 0.0891; if (u < -0.62 || u > 1.34) discard; c = mix(c, col2, smoothstep(0.03, 0.0, abs(u + 0.42) - 0.09)); c = mix(c, col2, smoothstep(0.03, 0.0, abs(u - 1.27) - 0.05) * 0.8); r = 0.5; c *= 0.8 + 0.35 * n; r = 0.42; }
	ALBEDO = c; ROUGHNESS = r; SPECULAR = 0.35; if (!FRONT_FACING) ALBEDO *= 0.45;
}
