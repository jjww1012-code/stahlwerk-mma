shader_type spatial;
render_mode cull_back;
global uniform float night;
uniform sampler2D nz : filter_linear_mipmap, repeat_enable;
uniform vec4 tora = vec4(0.0); uniform vec4 torb = vec4(0.0); uniform vec4 kelc = vec4(0.0); uniform vec3 keld = vec3(0.0);
varying flat vec4 cu; varying flat float fc; varying flat float id; varying vec3 lp; varying flat vec3 ic; varying vec3 wp; varying vec3 vl; varying vec3 ln;
void vertex(){
	cu = INSTANCE_CUSTOM; ic = COLOR.rgb; fc = COLOR.a; id = floor(UV2.x + 0.5); vec3 s = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), 1.0); lp = VERTEX * s; ln = NORMAL;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec3 v = wp - CAMERA_POSITION_WORLD; vl = vec3(dot(v, MODEL_MATRIX[0].xyz) / s.x, v.y, dot(v, MODEL_MATRIX[2].xyz)); NORMAL = normalize(NORMAL / s);
}
vec3 unp(float v){ v = floor(v + 0.5); vec3 q = vec3(floor(v / 4096.0), mod(floor(v / 64.0), 64.0), mod(v, 64.0)) / 63.0; return q * q; }
float h1(vec2 p){ return fract(sin(dot(p, vec2(12.99, 78.23))) * 4375.85); }
vec3 pal(float a){ return 0.5 + 0.5 * cos(6.283 * (a + vec3(0.0, 0.33, 0.67))); }
// Raum hinter der Scheibe: Strahl gegen Kasten
vec3 room(vec3 o, vec3 d, vec3 lo, vec3 hi, float sd, bool shop, out float glow){
	vec3 iv = 1.0 / (d + vec3(1e-5)); vec3 t3 = max((lo - o) * iv, (hi - o) * iv); float t = min(t3.x, min(t3.y, t3.z)); vec3 p = o + d * t; vec3 wc = mix(vec3(0.55,0.50,0.42), pal(sd) * 0.6 + 0.2, 0.25); vec3 c; glow = 0.0;
	if (t == t3.y) { c = d.y > 0.0 ? vec3(0.60) : vec3(0.22,0.14,0.08); if (d.y > 0.0) { vec2 q = p.xz - vec2((lo.x + hi.x) * 0.5, lo.z * 0.5); glow = smoothstep(0.35, 0.25, length(q)); } }
	else if (t == t3.z) { c = wc; vec2 q = vec2((p.x - lo.x) / (hi.x - lo.x), p.y - lo.y); if (shop){ vec2 g = vec2(p.x * 3.2, q.y * 2.4); vec2 i = floor(g), f = fract(g); float in_ = step(0.12, f.x) * step(f.x, 0.88) * step(0.10, f.y) * step(f.y, 0.35 + 0.5 * h1(i + sd)); c = mix(vec3(0.16,0.12,0.09), mix(vec3(0.42,0.38,0.32), pal(h1(i * 1.7 + sd)), 0.28) * 0.75, in_); } else { float pic = step(abs(q.x - 0.35 - 0.3 * sd), 0.16) * step(abs(q.y - 1.7), 0.32); c = mix(c, pal(sd * 3.1) * 0.4 + 0.1, pic); c = mix(c, vec3(0.20,0.12,0.07), step(q.y, 0.9) * step(abs(q.x - 0.7), 0.2)); } }
	else c = wc * 0.8;
	float dep = clamp(-p.z / max(-lo.z, 0.1), 0.0, 1.0); return c * mix(0.62, 0.16, dep);
}
void fragment(){
	{ vec2 tq = wp.xz - tora.xy; if (abs(dot(tq, tora.zw)) < torb.x && abs(dot(tq, vec2(-tora.w, tora.z))) < torb.y && wp.y > torb.z && wp.y < torb.w) discard; tq = wp.xz - kelc.xy; if (wp.y < keld.z + 0.05 && abs(dot(tq, kelc.zw)) < keld.x && abs(dot(tq, vec2(-kelc.w, kelc.z))) < keld.y) discard; }
	float sv = floor(cu.y * 8.0 + 0.5), st = floor(cu.z * 16.0 + 0.5); float n = texture(nz, wp.xz * 0.07 + wp.y * 0.05).r, nf = texture(nz, vec2(wp.x + wp.z, wp.y) * 0.6).g; vec3 wall = ic * ic * ic * 0.82 * (0.86 + 0.2 * n);
	vec3 stone = vec3(0.50,0.40,0.29); if (sv < 3.0) stone = vec3(0.56,0.44,0.34); if (sv > 5.0) stone = vec3(0.6,0.57,0.5); bool own = sv > 7.5; vec3 door_c = ic * ic * ic * 0.82; if (own) { stone = unp(sv - 8.0); sv = 5.0; } vec3 c = stone; float r = 0.88, s = 0.25, m = 0.0; vec3 em = vec3(0.0); float gid = cu.x;
	if (id < 0.5) c = stone * (0.86 + 0.22 * n + 0.14 * (nf - 0.5)) * 1.08;
	else if (id < 1.5) c = wall * 0.95;
	else if (id < 2.5) { c = st == 1.0 || st == 6.0 ? vec3(0.66,0.64,0.59) : vec3(0.74); r = 0.4; if (fc > 1.5) c = unp(fc - 2.0); }
	else if (id < 3.5 || id == 12.0) {
		bool shop = id == 12.0; vec3 d = normalize(vl); float cw = cu.w * 10.0; vec3 hi = vec3(cw * 0.5 - 0.05, shop ? 3.45 : 1.55, 0.0), lo = vec3(-cw * 0.5 + 0.05, shop ? 0.42 : -1.5, shop ? -5.0 : -3.6); float gl; vec3 o = lp; o.z = -0.001; c = room(o, d, lo, hi, gid, shop, gl); float lit = step(shop ? 0.10 : 0.62, fract(gid * 7.31)); vec3 lc = mix(vec3(1.0,0.74,0.45), vec3(0.92,0.95,1.0), step(0.75, fract(gid * 3.7)));
		if (!shop){ float t = -0.12 / min(d.z, -0.05); vec3 q = o + d * t; float cur = step(0.40, fract(gid * 5.3)); float hx = st == 2.0 || st == 3.0 ? cw * 0.45 : 0.6; float fold = 0.82 + 0.18 * sin(q.x * 62.0 + sin(q.y * 1.7)); if (cur > 0.5 && abs(q.x) > hx * (0.42 + 0.3 * fract(gid * 11.0))) { c = mix(vec3(0.62,0.59,0.53), pal(gid) * 0.35 + 0.3, 0.3) * fold * 0.62; gl = 0.0; } else if (fract(gid * 9.1) > 0.7 && q.y > 0.2) { c = vec3(0.55,0.54,0.50) * (0.8 + 0.2 * step(0.5, fract(q.y * 22.0))) * 0.6; gl = 0.0; } }
		else {
			// Auslage: Schaufensterpuppen (Kopf, Hals, Schultern, Taille, Rock/Beine) auf niedrigem Podest
			float t = -0.75 / min(d.z, -0.05); vec3 q = o + d * t; float slot = q.x / 0.95 + 40.0; float b = floor(slot); float r1 = h1(vec2(b, gid * 9.0)); float r2 = h1(vec2(b * 3.1, gid * 5.0)); float dx = abs(fract(slot) - 0.5) * 0.95; float y = q.y - 0.62;
			if (q.y > 0.42 && q.y < 0.62 && abs(q.x) < hi.x) { c = vec3(0.42,0.38,0.33) * 0.5; gl = 0.0; }
			else if (r1 > 0.66 && y > 0.0 && y < 1.72 && abs(q.x) < hi.x) {
				float w = y > 1.48 ? 0.085 * sqrt(max(0.0, 1.0 - pow((y - 1.60) / 0.12, 2.0))) : y > 1.40 ? 0.045 : y > 0.95 ? mix(0.13, 0.205, smoothstep(0.95, 1.32, y)) * smoothstep(1.42, 1.36, y) + 0.03 : y > 0.55 ? mix(0.19, 0.14, (y - 0.55) / 0.40) : 0.15;
				bool leg = y < 0.55; bool in_ = dx < w && !(leg && dx < 0.025);
				if (in_) { vec3 cl = mix(vec3(0.10,0.11,0.13), mix(vec3(0.42,0.30,0.20), vec3(0.16,0.22,0.32), step(0.5, r2)), step(0.35, fract(r1 * 7.0))); if (fract(r2 * 9.0) > 0.7) cl = vec3(0.62,0.58,0.52); vec3 body = y > 1.40 ? vec3(0.70,0.66,0.60) : leg ? cl * 0.45 : cl; c = body * (0.45 + 0.55 * sqrt(max(0.0, 1.0 - pow(dx / max(w, 0.01), 2.0)))) * 0.8; gl = 0.0; }
			}
		}
		em = c * lit * lc * night * (shop ? 2.2 : 1.7) + gl * lit * lc * (0.4 + night * 2.0) * (shop ? 1.0 : night); c *= 0.75; r = 0.04; s = 0.9; }
	else if (id == 4.0) { c = vec3(0.018,0.018,0.020); r = 0.45; s = 0.5; m = 0.2; }
	else if (id == 5.0) { c = gid > 0.66 ? vec3(0.035,0.09,0.065) : gid > 0.33 ? vec3(0.17,0.075,0.03) : vec3(0.08,0.035,0.025); if (st == 7.0) c = door_c; c *= 0.8 + 0.4 * texture(nz, vec2(lp.x * 2.5, lp.y * 0.2)).r; r = 0.4; s = 0.45; }
	else if (id == 6.0 || id == 7.0) { float gi = floor(fract(gid * 13.0) * 7.0); vec3 sc = gi < 1.0 ? vec3(0.035,0.038,0.042) : gi < 2.0 ? vec3(0.16,0.025,0.03) : gi < 3.0 ? vec3(0.025,0.075,0.05) : gi < 4.0 ? vec3(0.03,0.05,0.11) : gi < 5.0 ? vec3(0.15,0.10,0.055) : gi < 6.0 ? vec3(0.09,0.085,0.08) : vec3(0.05,0.055,0.06); if (id == 7.0) { if (st == 7.0) sc = ic * ic * ic * 1.5; c = sc * 0.8; r = 0.45; em = sc * night * 0.5; } else { if (st == 7.0) sc = ic * ic * ic * 1.15; c = mix(sc * (st == 7.0 ? 1.0 : 1.3) + 0.03, st == 7.0 ? sc : vec3(0.72,0.70,0.63), step(0.5, fract(lp.x * 2.5 + 0.25))) * (0.9 + 0.2 * nf); r = 0.95; } }
	else if (id == 8.0) { c = vec3(0.11,0.105,0.10) * (0.7 + 0.7 * nf); r = 0.55; }
	else if (id == 9.0) { c = vec3(0.34,0.35,0.36) * (0.8 + 0.3 * n); r = 0.5; m = 0.35; }
	else if (id == 14.0) { c = vec3(0.085,0.09,0.10) * (0.7 + 0.6 * nf); r = 0.55; }
	else if (id == 15.0) { c = vec3(0.16,0.20,0.21); r = 0.05; s = 0.9; if (mod(FRAGCOORD.x + FRAGCOORD.y, 2.0) < 1.0) discard; }
	else if (id == 10.0) { c = st == 7.0 ? door_c * (0.85 + 0.3 * nf) : st == 8.0 ? vec3(0.10,0.035,0.02) : sv < 1.0 ? vec3(0.05,0.12,0.07) : sv < 2.0 ? vec3(0.16,0.07,0.04) : vec3(0.10,0.13,0.17); r = 0.6; }
	else if (id == 11.0) { c = vec3(0.035,0.036,0.04); r = 0.35; m = 0.4; s = 0.5; }
	else { c = gid > 0.6 ? vec3(0.55,0.55,0.53) : gid > 0.3 ? vec3(0.20,0.11,0.06) : vec3(0.30,0.31,0.32); r = 0.5; }
	ALBEDO = c; ROUGHNESS = r; SPECULAR = s; METALLIC = m; EMISSION = em;
}
