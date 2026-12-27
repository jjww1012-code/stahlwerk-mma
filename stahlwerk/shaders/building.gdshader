shader_type spatial;
render_mode cull_back;
global uniform float night;
uniform sampler2D nz : filter_linear_mipmap, repeat_enable;
varying vec4 c0; varying vec3 wp; varying vec3 wn;
varying flat float hs;
instance uniform float d3 = 0.0;
uniform vec4 tora = vec4(0.0); uniform vec4 torb = vec4(0.0); uniform vec4 kelc = vec4(0.0); uniform vec3 keld = vec3(0.0); // Kellereingang: hier ist die Fassade offen
uniform int nsb = 0; uniform vec4 sba[32]; uniform vec4 sbb[32];
float hh(int a, int b){ uint h = (uint(a) * 73856093u) ^ (uint(b) * 19349663u); h = (h ^ (h >> 13u)) * 1274126177u; return float((h ^ (h >> 16u)) & 65535u) / 65535.0; }
bool insite(vec3 c){ for (int i = 0; i < nsb; i++){ vec2 q = c.xz - sba[i].xy; if (abs(dot(q, sba[i].zw)) < sbb[i].x + 0.45 && abs(dot(q, vec2(-sba[i].w, sba[i].z))) < sbb[i].y + 0.6 && c.y > sbb[i].z - 1.0 && c.y < sbb[i].w + 0.9) return true; } return false; }
float h1(vec2 p){ return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void vertex(){ c0 = CUSTOM0; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = NORMAL; hs = floor(c0.a * 255.0 + 0.5); }
float box(vec2 p, vec2 b, float aa){ vec2 d = abs(p) - b; return smoothstep(aa, -aa, max(d.x, d.y)); }
void fragment(){
	{ vec2 tq = wp.xz - tora.xy; if (abs(dot(tq, tora.zw)) < torb.x && abs(dot(tq, vec2(-tora.w, tora.z))) < torb.y && wp.y > torb.z && wp.y < torb.w) discard; tq = wp.xz - kelc.xy; if (wp.y < keld.z + 0.05 && abs(dot(tq, kelc.zw)) < keld.x && abs(dot(tq, vec2(-kelc.w, kelc.z))) < keld.y) discard; }
	float st = floor(hs / 8.0), sv = mod(hs, 8.0); vec3 base = c0.rgb * c0.rgb * c0.rgb * 0.82; if (hs >= 200.0) base = c0.rgb * c0.rgb; float nn = texture(nz, wp.xz * 0.07 + wp.y * 0.05).r, nf = texture(nz, vec2(wp.x + wp.z, wp.y) * 0.6).g;
	float rough = 0.9, spec = 0.25, metal = 0.0; vec3 em = vec3(0.0); vec3 col = base; vec3 N = NORMAL;
	if (hs < 200.0) { float lu = dot(base, vec3(0.3, 0.6, 0.1)); base = max(mix(vec3(lu), base, 0.80), vec3(0.0)) * 0.92; col = base; } float wmask = 0.0; float dist = length(VERTEX); bool real3 = d3 > 0.5 && dist < 73.0 && !IN_SHADOW_PASS;
	if (st >= 13.0 && hs < 200.0){ // Materialien der von Hand gebauten Haeuser
		col = c0.rgb * c0.rgb * c0.rgb * 0.80; col = mix(vec3(dot(col, vec3(0.3, 0.6, 0.1))), col, 0.80); vec2 uv = UV; float fd = clamp(1.0 - fwidth(uv.y) * 6.0, 0.0, 1.0); float g1 = texture(nz, uv * 0.9).r, g2 = texture(nz, uv * 4.1).g; wmask = 1.0; rough = 0.82;
		if (st < 13.5) { col *= 0.90 + 0.16 * g1 + 0.06 * (g2 - 0.5); wmask = 0.0; }
		else if (st < 14.5) { vec2 q = uv / vec2(0.26, 0.17); q.x += 0.5 * mod(floor(q.y), 2.0); vec2 f = fract(q); float id = h1(floor(q)); float ed = smoothstep(0.0, 0.16, f.y - 0.25 * pow(abs(f.x - 0.5) * 2.0, 2.0)); col *= mix(1.0, (0.72 + 0.5 * id) * (0.45 + 0.55 * ed) * (0.8 + 0.2 * smoothstep(0.0, 0.06, min(f.x, 1.0 - f.x))), fd); rough = 0.5 + 0.2 * id; wmask = 0.0; }
		else if (st < 15.5) { vec2 q = uv / vec2(0.25, 0.075); q.x += 0.5 * mod(floor(q.y), 2.0); vec2 f = fract(q); float m = smoothstep(0.0, 0.05, min(f.x, 1.0 - f.x)) * smoothstep(0.0, 0.14, min(f.y, 1.0 - f.y)); col = mix(col, mix(vec3(0.42,0.39,0.35), col * (0.75 + 0.5 * h1(floor(q))), m), fd); }
		else if (st < 16.5) { vec2 q = uv / vec2(0.82, 0.41); q.x += 0.5 * mod(floor(q.y), 2.0); vec2 f = abs(fract(q) - 0.5) * vec2(0.82, 0.41); float m = smoothstep(0.0, 0.018, min(0.41 - f.x, 0.205 - f.y)); col *= mix(1.0, (0.86 + 0.26 * h1(floor(q))) * mix(0.55, 1.0, m), fd) * (0.88 + 0.22 * g1); }
		else if (st < 17.5) { col *= 0.75 + 0.45 * texture(nz, vec2(uv.x * 3.0, uv.y * 0.25)).r; rough = 0.55; wmask = 0.0; }
		else if (st < 18.5) { rough = 0.38; spec = 0.5; wmask = 0.0; }
		else if (st < 19.5) { col *= 0.94 + 0.10 * g1; }
		else if (st < 20.5) { em = col * (0.25 + 1.6 * night); wmask = 0.0; }
		else { vec2 q = uv / vec2(0.24, 0.30); vec2 f = fract(q); col *= mix(1.0, (0.78 + 0.4 * h1(floor(q))) * (0.5 + 0.5 * smoothstep(0.0, 0.25, f.y)) * (0.7 + 0.4 * sin(f.x * 3.14159)), fd); wmask = 0.0; }
	} else if (st >= 10.0 && hs < 200.0){ // Scheibe hinter einer echten Oeffnung: 10 Fenster, 11 Schaufenster, 12 dunkle Tiefe
		vec2 z = UV2, w = UV - z * 0.5; vec2 a = abs(w), h = z * 0.5; float aa = clamp(fwidth(UV.x) + fwidth(UV.y), 0.004, 0.6) * 0.7; vec3 fc = c0.rgb * 255.0 / 252.0; fc *= fc; float r = h1(floor(wp.xz * 1.3) + floor(wp.y * 0.7) + sv);
		if (st > 11.5) { col = vec3(0.03,0.025,0.022); rough = 0.8; }
		else {
			float fr = smoothstep(-aa, aa, max(a.x - h.x + 0.06, a.y - h.y + 0.06)); if (st < 10.5) fr = max(fr, max(smoothstep(aa, -aa, a.x - 0.035), smoothstep(aa, -aa, abs(w.y - h.y * 0.36) - 0.035)));
			vec3 g = mix(vec3(0.03,0.034,0.04), vec3(0.10,0.09,0.075), r) + step(0.6, r) * step(h.x * 0.5, a.x) * 0.22; if (st > 10.5) g = vec3(0.07,0.065,0.06) * (0.6 + 0.8 * texture(nz, w * 0.6 + r).r);
			col = mix(g, fc, fr); rough = mix(0.07, 0.5, fr); spec = mix(0.85, 0.3, fr); em = (1.0 - fr) * step(st > 10.5 ? 0.15 : 0.62, h1(vec2(r, sv))) * vec3(1.0,0.74,0.45) * night * (st > 10.5 ? 0.7 : 0.45);
		}
	} else if (hs >= 200.0){
		float rt = floor((hs - 200.0) / 8.0); vec2 uv = UV;
		if (rt == 1.0 || rt == 2.0){
			vec2 t = rt == 1.0 ? vec2(0.24, 0.34) : vec2(0.30, 0.22); vec2 q = uv / t; q.x += 0.5 * mod(floor(q.y), 2.0); vec2 f = fract(q); float id = h1(floor(q));
			float fd = clamp(1.0 - fwidth(uv.y) * 5.0, 0.0, 1.0);
			col *= mix(1.0, (0.78 + 0.4 * id) * (0.55 + 0.45 * smoothstep(0.0, 0.25, f.y)) * (rt == 1.0 ? 0.75 + 0.35 * sin(f.x * 3.14159) : 1.0), fd);
			col *= 0.75 + 0.5 * nn; rough = rt == 1.0 ? 0.85 : 0.6;
		} else if (rt == 3.0){ col *= 0.85 + 0.15 * sin(uv.x * 12.0); rough = 0.5; metal = 0.3; } else col *= 0.7 + 0.6 * nn;
	} else {
		vec2 uv = UV; float L = UV2.x, ev = UV2.y; float aa = clamp(fwidth(uv.x) + fwidth(uv.y), 0.004, 0.6) * 0.7;
		float fade = 1.0 - smoothstep(0.35, 0.6, aa);
		col *= 0.86 + 0.2 * nn + 0.08 * (nf - 0.5); col *= mix(0.72, 1.0, smoothstep(0.0, 1.2, uv.y)); 
		bool old = st == 1.0 || st == 6.0; float fh = old ? 3.55 : st == 2.0 ? 3.4 : st == 3.0 ? 5.5 : st == 5.0 ? 9.0 : 2.85;
		float gf = st == 6.0 ? 4.3 : old ? 4.0 : fh; float nfl = floor((ev - gf + 0.7) / fh); 
		if (nfl > 0.0) { float r = (ev - gf - (old ? 0.55 : 0.25)) / nfl; fh = clamp(r, fh * 0.8, fh * 1.25); }
		float fl = uv.y < gf ? 0.0 : 1.0 + floor((uv.y - gf) / fh); float fy = uv.y < gf ? uv.y : mod(uv.y - gf, fh); float cfh = fl == 0.0 ? gf : fh;
		bool in_wall = uv.y < ev - 0.15 && fl <= max(nfl, 0.0) && uv.y < gf + nfl * fh;
		float sp = old ? 2.35 : st == 2.0 ? 2.0 : st == 5.0 ? 5.0 : st == 3.0 ? 6.0 : 2.9 + 0.2 * sv; float n = max(floor((L - 0.6) / sp), 0.0);
		vec3 stone = vec3(0.50,0.40,0.29); if (sv < 3.0) stone = vec3(0.56,0.44,0.34); if (sv > 5.0) stone = vec3(0.6,0.57,0.5);
		if (old) {
			if (fl == 0.0 && st == 1.0){ float q = abs(fract(uv.y / 0.42) - 0.5); col = mix(col, stone, 0.8) * mix(1.0, mix(0.65, 1.0, smoothstep(0.5, 0.42, q)), fade); }
			float g = smoothstep(aa, -aa, abs(uv.y - gf + 0.12) - 0.14); g = max(g, smoothstep(aa, -aa, abs(uv.y - ev + 0.22) - 0.26)); if (fl >= 1.0) g = max(g, smoothstep(aa, -aa, abs(fy - 0.02) - 0.07));
			col = mix(col, stone * (0.95 + 0.2 * nf), g * 0.9); col *= 1.0 - 0.35 * smoothstep(0.25, 0.0, ev - 0.5 - uv.y) * step(uv.y, ev - 0.48);
			float ed = min(uv.x, L - uv.x); float qn = smoothstep(aa, -aa, ed - (mod(floor(uv.y / 0.45), 2.0) < 0.5 ? 0.35 : 0.5)); if (sv > 1.0) col = mix(col, stone * mix(0.8, 1.0, smoothstep(0.0, 0.05, abs(fract(uv.y / 0.45) - 0.5) * -1.0 + 0.5)), qn * 0.85);
		}
		if (st == 8.0 && uv.y > gf){ float bw = 0.09; vec2 q = vec2(mod(uv.x, 1.3), fy); float d = min(abs(q.x - 0.65), min(abs(fy), abs(fy - fh * 0.5))); float dg = abs(q.x / 1.3 - fy / fh) * 0.8; if (h1(vec2(floor(uv.x / 1.3), fl)) > 0.55) d = min(d, dg); col = mix(col, vec3(0.10,0.05,0.03), smoothstep(aa, -aa, d - bw)); }
		if (st == 3.0) { col *= 0.88 + 0.12 * step(0.5, fract(uv.x * 2.0)); rough = 0.55; }
		if (st == 5.0 || st == 7.0){ vec2 q = uv / vec2(0.8, 0.4); q.x += 0.5 * mod(floor(q.y), 2.0); vec2 f = abs(fract(q) - 0.5); col *= mix(1.0, (0.78 + 0.4 * h1(floor(q))) * mix(0.7, 1.0, smoothstep(0.5, 0.46, max(f.x, f.y))), fade); }
		if (dist < 90.0) { float str = texture(nz, vec2(uv.x * 0.55 + sv, uv.y * 0.035)).r; float bl = texture(nz, uv * 0.11 + sv * 0.3).g; col *= mix(1.0, 0.72 + 0.42 * smoothstep(0.30, 0.62, str), 0.22) * (0.88 + 0.24 * bl); col = mix(col, col * vec3(0.62, 0.60, 0.55), smoothstep(1.1, 0.0, uv.y + bl * 0.7) * 0.55); wmask = 1.0; }
		if (st == 9.0) { } else if (n >= 1.0 && in_wall && st != 7.0 && st != 4.0 || (st == 4.0 && L > 2.2 && L < 7.5)) {
			if (st == 4.0) { n = 1.0; }
			float cw = L / n; float ci = floor(uv.x / cw); vec2 p = vec2((fract(uv.x / cw) - 0.5) * cw, fy); vec2 id = vec2(ci + floor(wp.x * 0.07) , fl + floor(L * 3.0)); float r = h1(id + sv);
			bool door = fl == 0.0 && st != 6.0 && st != 3.0 && ci == floor(n * hh(int(floor(L * 7.0)), int(sv) + 11)) && L > 5.0;
			vec2 hw = old ? vec2(0.56, 1.02) : st == 2.0 ? vec2(cw * 0.5 - 0.14, 0.95) : st == 5.0 ? vec2(0.55, 2.4) : st == 3.0 ? vec2(cw * 0.42, 0.6) : vec2(0.62, 0.68); float cy = old ? 0.62 + hw.y : st == 5.0 ? 4.6 : st == 3.0 ? cfh - 1.2 : 0.9 + hw.y;
			if (st == 4.0){ hw = vec2(min(L * 0.5 - 0.25, 2.6), 1.05); cy = 1.07; }
			if (door){ hw = vec2(0.62, 1.15); cy = 1.17; } bool shop = st == 6.0 && fl == 0.0; if (shop){ hw = vec2(cw * 0.5 - 0.16, 1.45); cy = 1.85; }
			vec2 w = p - vec2(0.0, cy); if (st == 5.0) w.y += max(0.0, 0.0); float ar = (st == 5.0 || (old && fl == 1.0 && sv > 4.0)) ? 1.0 : 0.0; vec2 wq = w; if (ar > 0.5 && w.y > hw.y - hw.x) wq = vec2(length(vec2(w.x, w.y - hw.y + hw.x)) , 0.0);
			float win = box(wq, vec2(hw.x, ar > 0.5 && w.y > hw.y - hw.x ? 9.0 : hw.y), aa);
			vec3 dv = vec3(wn.z, 0.0, -wn.x); vec3 wc3 = wp - dv * p.x - vec3(0.0, p.y - cy, 0.0); bool none = (nsb > 0 && fl <= 1.0 && insite(wc3)) || (old && !shop && !door && uv.y - fy + 2.75 > ev) || (shop && ev < 3.6) || (st == 5.0 && ev < 7.2);
			if (none) { }
			else if (real3) {
				vec2 q = abs(w); bool hole = q.x < hw.x && q.y < hw.y; if (ar > 0.5 && w.y > hw.y - hw.x) hole = length(vec2(w.x, w.y - hw.y + hw.x)) < hw.x; if (hole) discard;
				col *= 1.0 - 0.25 * smoothstep(0.35, 0.0, max(q.x - hw.x, q.y - hw.y));
			} else {
			if (old && !shop){ float s = box(w - vec2(0.0, 0.02), hw + vec2(0.17, 0.17), aa); col = mix(col, stone * 1.08, s); float lin = box(w - vec2(0.0, hw.y + 0.27), vec2(hw.x + 0.26, 0.08), aa); col = mix(col, stone * 1.25, lin); col *= 1.0 - 0.4 * box(w - vec2(0.0, hw.y + 0.16), vec2(hw.x + 0.22, 0.035), aa); }
			float sill = box(w + vec2(0.0, hw.y + 0.07), vec2(hw.x + 0.12, 0.06), aa); if (!door && !shop && st != 4.0 && st != 3.0) col = mix(col, old ? stone * 1.2 : vec3(0.55), sill);
			if ((st == 0.0 && sv < 3.0 || st == 8.0) && !door){ vec2 sw = vec2(abs(w.x) - hw.x - 0.33, w.y); float s = box(sw, vec2(0.29, hw.y + 0.03), aa); vec3 sc = sv < 1.0 ? vec3(0.05,0.12,0.07) : sv < 2.0 ? vec3(0.16,0.07,0.04) : vec3(0.10,0.13,0.17); col = mix(col, sc * (0.7 + 0.4 * step(0.5, fract(w.y * 9.0))), s * step(sw.x + 0.29, 0.6)); }
			// Glas
			vec3 V = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz); vec3 tg = normalize(cross(vec3(0,1,0), wn)); vec2 pv = vec2(dot(V, tg), V.y) / max(dot(V, wn), 0.25); vec2 ip = w - pv * 0.9;
			vec3 room = mix(vec3(0.035,0.035,0.04), vec3(0.11,0.095,0.075), h1(id * 1.7)) * (0.6 + 0.5 * step(ip.y, 0.0)); float cu = step(0.55, r) * step(hw.x * 0.45, abs(w.x)); room = mix(room, vec3(0.45,0.43,0.40), cu * 0.8 * float(!shop));
			if (shop){ vec2 gi = floor(ip * vec2(1.6, 2.2)); vec3 gc = 0.5 + 0.5 * cos(6.283 * (h1(gi + id) + vec3(0.0, 0.33, 0.67))); gc = mix(vec3(dot(gc, vec3(0.33))), gc, 0.45); room = mix(vec3(0.10,0.09,0.08), gc * 0.16, step(0.5, h1(gi * 3.1 + id)) * step(ip.y, 0.1) * smoothstep(0.5, 0.35, abs(fract(ip.x * 1.6) - 0.5))); }
			float lit = step(shop ? 0.15 : 0.62, h1(id * 2.3 + 0.7)) ; vec3 lc = mix(vec3(1.0,0.72,0.42), vec3(0.9,0.92,1.0), step(0.8, h1(id * 5.1)));
			vec3 g = room; float fr = 0.0; vec2 a = abs(w); fr = 1.0 - box(w, hw - vec2(0.07), aa); if (!door && !shop && st != 3.0) fr = max(fr, smoothstep(aa, -aa, a.x - 0.035)); if (old && !shop) fr = max(fr, smoothstep(aa, -aa, abs(w.y - hw.y * 0.35) - 0.03)); if (st == 3.0) fr = max(fr, smoothstep(aa, -aa, abs(fract(w.x) - 0.5) - 0.03));
			vec3 fc = shop || st == 2.0 ? vec3(0.05,0.05,0.055) : vec3(0.62,0.61,0.58); vec3 wc = mix(g, fc, fr); float ao = 0.45 * smoothstep(0.22, 0.0, hw.y - w.y) + 0.3 * smoothstep(0.12, 0.0, hw.x - a.x); wc *= 1.0 - ao;
			float gl = win * (1.0 - fr);
			if (door){ vec3 dc = mix(vec3(0.13,0.06,0.03), vec3(0.04,0.09,0.07), step(0.5, h1(id + 9.0))); wc = dc * (0.7 + 0.5 * smoothstep(0.03, 0.06, abs(abs(w.x) - 0.3))) * mix(1.0, 0.75, step(0.8, w.y)); gl = 0.0; }
			if (st == 4.0){ wc = vec3(0.42,0.42,0.40) * (0.75 + 0.25 * step(0.12, fract(uv.y * 2.6))); gl = 0.0; }
			wmask *= 1.0 - win; col = mix(col, wc, win); rough = mix(rough, 0.07, gl); spec = mix(spec, 0.85, gl); em += gl * lit * lc * (0.35 + 0.65 * room / 0.1 * 0.4) * night * (shop ? 1.3 : 0.8);
			if (shop){ float sg = box(p - vec2(0.0, 3.68), vec2(cw * 0.5 + 0.1, 0.24), aa); float gid = h1(vec2(floor(L * 5.0), sv)); vec3 sc = 0.5 + 0.5 * cos(6.283 * (gid + vec3(0.0, 0.33, 0.67))); sc = mix(vec3(0.05), mix(vec3(dot(sc, vec3(0.33))), sc, 0.55) * 0.16, step(0.4, gid)); col = mix(col, sc, sg); em += sg * sc * night * 0.6;
				float aw = box(p - vec2(0.0, 3.22), vec2(cw * 0.5 - 0.05, 0.2), aa) * step(0.45, hh(int(ci) + int(floor(L * 7.0)), 5)); col = mix(col, mix(sc * 1.6 + 0.05, vec3(0.7,0.68,0.62), step(0.5, fract(uv.x * 2.2))), aw); }
			// franzoesische Balkone
			if (old && fl >= 1.0 && hh(int(fl), int(sv) * 31 + int(floor(L * 7.0))) > 0.45 && (sv < 6.0)){ float rl = box(p - vec2(0.0, 0.62), vec2(0.86, 0.5), aa); float br = max(smoothstep(aa, -aa, abs(fract(p.x * 8.0) - 0.5) / 8.0 - 0.012), max(smoothstep(aa, -aa, abs(p.y - 1.1) - 0.025), smoothstep(aa, -aa, abs(p.y - 0.18) - 0.05))); col = mix(col, vec3(0.03), rl * br * (0.35 + 0.65 * fade)); rough = mix(rough, 0.6, rl * br); float sl = box(p - vec2(0.0, 0.08), vec2(0.95, 0.08), aa); col = mix(col, stone * 1.15, sl); }
			}
		}
	}
	if (dist < 45.0 && (wmask > 0.5 || hs >= 200.0)) { // Putz und Ziegel bekommen echtes Relief
		float bh = (hs >= 200.0 ? texture(nz, UV * 0.9).g * 0.55 + texture(nz, UV * 3.3).r * 0.45 : texture(nz, UV * 1.7).g * 0.6 + texture(nz, UV * 6.1).r * 0.4); float bs = (hs >= 200.0 ? 0.024 : 0.0016) * smoothstep(45.0, 18.0, dist);
		vec3 px = dFdx(VERTEX), py = dFdy(VERTEX); vec3 r1 = cross(py, N), r2 = cross(N, px); float det = dot(px, r1); N = normalize(abs(det) * N - sign(det) * bs * (dFdx(bh) * r1 + dFdy(bh) * r2)); }
	ALBEDO = col; ROUGHNESS = rough; SPECULAR = spec; METALLIC = metal; EMISSION = em; NORMAL = N;
}
