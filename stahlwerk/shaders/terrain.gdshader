shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
global uniform float night; global uniform float wet; global uniform float wind_t;
uniform sampler2D hmap : filter_nearest, repeat_disable;
uniform sampler2D map : filter_linear, repeat_disable;
uniform sampler2D lc : filter_linear, repeat_disable;
uniform sampler2D over : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D nz : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_t : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float has_map = 0.0;
uniform float canopy = 0.0;
uniform vec2 origin;
uniform vec4 kela = vec4(0.0); uniform vec2 kelb = vec2(0.0); uniform vec4 kelc = vec4(0.0); uniform vec3 keld = vec3(0.0); // Kellertreppe: Loch im Boden
uniform vec4 portals[8]; uniform vec4 portald[8]; uniform int nport = 0;
varying vec3 wp; varying vec2 lp;
float r2(vec2 p){ return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float hh(ivec2 p){ return texelFetch(hmap, clamp(p, ivec2(0), ivec2(128)), 0).r; }
void vertex(){
	ivec2 p = ivec2(round(VERTEX.xz / 4.0));
	float h = hh(p);
	int s = canopy > 0.5 ? 4 : 1; float d = 8.0 * float(s);
	vec3 n = vec3(hh(p - ivec2(s,0)) - hh(p + ivec2(s,0)), d, hh(p - ivec2(0,s)) - hh(p + ivec2(0,s)));
	if (p.x < s || p.x > 128 - s) n.x *= 2.0; if (p.y < s || p.y > 128 - s) n.z *= 2.0;
	lp = VERTEX.xz;
	float sk = VERTEX.y; VERTEX.y = h + sk;
	if (canopy > 0.5 && sk > -0.5) { float fo = textureLod(lc, ((lp + 2.0) / 4.0 + 0.5) / 130.0, 0.0).r; VERTEX.y += smoothstep(0.5, 0.95, fo) * 0.0; }
	NORMAL = normalize(n); TANGENT = vec3(1,0,0); BINORMAL = vec3(0,0,1);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment(){
	for (int i = 0; i < nport; i++){ vec2 q = wp.xz - portals[i].xz; vec2 dr = portald[i].xy; float a = dot(q, dr), b = abs(dot(q, vec2(-dr.y, dr.x)));
		if (a > -2.0 && a < 24.0 && b < portald[i].z && wp.y < portals[i].y + 7.5 && wp.y > portals[i].y - portald[i].w) discard; }
	{ vec2 q = wp.xz - kela.xy; if (abs(dot(q, kela.zw)) < kelb.x && abs(dot(q, vec2(-kela.w, kela.z))) < kelb.y) discard; q = wp.xz - kelc.xy; if (wp.y < keld.z && abs(dot(q, kelc.zw)) < keld.x && abs(dot(q, vec2(-kelc.w, kelc.z))) < keld.y) discard; }
	vec2 uv = wp.xz; float dist = length(VERTEX);
	vec4 n1 = texture(nz, uv * 0.031), n2 = texture(nz, uv * 0.23), n3 = texture(nz, uv * 0.0043), n4 = texture(nz, uv * 1.1);
	vec4 L = texture(lc, ((lp + 2.0) / 4.0 + 0.5) / 130.0);
	float slope = 1.0 - normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz).y;
	float ew = (n1.r - 0.5) * 0.5; L = clamp(L + ew * step(0.02, L) * step(L, vec4(0.98)), 0.0, 1.0);
	vec3 gt = texture(grass_t, uv * 0.37).rgb;
	vec3 grass = mix(vec3(0.062,0.118,0.030), vec3(0.128,0.160,0.055), n3.r * 0.8 + n1.g * 0.3) * (0.40 + 1.2 * gt.g);
	vec3 farm = mix(vec3(0.30,0.24,0.12), vec3(0.24,0.27,0.09), step(0.5, fract(n3.g * 3.0))) * (0.7 + 0.5 * n2.r);
	farm *= 0.85 + 0.15 * sin(uv.x * 2.1 + uv.y * 0.7);
	vec3 ff = mix(vec3(0.085,0.062,0.033), vec3(0.075,0.09,0.03), smoothstep(0.45, 0.7, n1.b)) * (0.5 + n2.g);
	vec3 vine = mix(grass, vec3(0.20,0.16,0.09), smoothstep(0.3, 0.7, sin(uv.x * 2.6) * 0.5 + 0.5) * 0.6);
	vec3 col = grass; col = mix(col, farm, L.g); col = mix(col, vine, L.a); col = mix(col, grass * vec3(1.05,1.1,0.95) * 0.95, L.b); col = mix(col, ff, L.r);
	col = mix(col, vec3(0.23,0.20,0.17) * (0.5 + n2.r), smoothstep(0.35, 0.5, slope + (n1.a - 0.5) * 0.1));
	float ro = 0.95, sp = 0.2; vec3 nm = vec3(0.5, 0.5, 1.0); float nd = 0.0;
	nm.xy = mix(vec2(0.5), n2.ba, 0.6); nd = 0.7 * (1.0 - smoothstep(20.0, 90.0, dist));
	if (has_map > 0.5){
		vec4 m = (vec4(127.5) / 255.0 - texture(map, (lp + 1.0) / 514.0)) * 255.0 / 20.0;
		float aa = clamp(fwidth(lp.x) + fwidth(lp.y), 0.03, 1.5);
		// Wege
		float c = smoothstep(aa, -aa, m.b + (n2.r - 0.5) * 0.5);
		col = mix(col, mix(vec3(0.26,0.23,0.19), vec3(0.17,0.145,0.115), L.r) * (0.55 + 0.9 * n4.r) * (0.8 + 0.4 * n1.r), c);
		// Gehweg / Platz
		float b = smoothstep(aa, -aa, m.g);
		vec2 q = uv * 2.2; q.x += step(1.0, mod(q.y, 2.0)) * 0.5; vec2 f = abs(fract(q) - 0.5); float jn = smoothstep(0.5, 0.46, max(f.x, f.y)); jn = mix(0.93, jn, clamp(0.06 / aa, 0.0, 1.0) * 0.6 + 0.0) ;
		vec3 pv = mix(vec3(0.215,0.205,0.19), vec3(0.17,0.166,0.16), n1.r) * (0.90 + 0.20 * fract(sin(dot(floor(q), vec2(12.98, 78.2))) * 43758.5)) * mix(0.72, 1.0, jn);
		col = mix(col, pv, b); ro = mix(ro, 0.8, b); nd = mix(nd, 0.15, b);
		// Bordstein
		float k = smoothstep(aa, -aa, abs(m.r - 0.09) - 0.09) * b; col = mix(col, vec3(0.30,0.295,0.28) * (0.9 + 0.2 * n4.r), k);
		// Asphalt
		float a = smoothstep(aa, -aa, m.r);
		float ck = smoothstep(0.006, 0.0, abs(n1.r - 0.5)) * smoothstep(0.6, 0.8, n3.b) * smoothstep(60.0, 15.0, dist);
		vec3 as = vec3(0.066,0.067,0.071) * (0.86 + 0.28 * n4.g) * (0.86 + 0.28 * n3.a); as *= mix(1.0, 0.82, smoothstep(0.9, 0.2, abs(-m.r - 1.4))); as = mix(as, vec3(0.03), ck * 0.6);
		as = mix(as, vec3(0.09), smoothstep(-0.45, 0.0, m.r) * 0.35);
		// Flicken mit Teernaht, Kanaldeckel, polierte Fahrspuren
		float nr = 1.0 - smoothstep(35.0, 110.0, dist); vec2 pc = floor(uv / vec2(9.0, 7.0)); vec2 pf = fract(uv / vec2(9.0, 7.0)) * vec2(9.0, 7.0); float ph = r2(pc); vec2 po = vec2(2.0 + 5.0 * r2(pc + 3.1), 1.6 + 3.6 * r2(pc + 7.7)); vec2 ps = vec2(0.7 + 1.5 * r2(pc + 1.3), 0.5 + 1.1 * r2(pc + 5.9));
		vec2 pd = abs(pf - po) - ps; float pe = max(pd.x, pd.y); float pt = step(0.72, ph) * smoothstep(aa, -aa, pe); as *= mix(1.0, ph > 0.88 ? 1.35 : 0.68, pt * 0.8); as = mix(as, vec3(0.018), step(0.72, ph) * smoothstep(0.035 + aa, 0.015, abs(pe)) * 0.8 * nr);
		vec2 mc = floor(uv / 19.0); vec2 mp = (fract(uv / 19.0) - 0.2 - 0.6 * vec2(r2(mc + 0.7), r2(mc + 2.9))) * 19.0; float ml = length(mp); float mh = smoothstep(0.22 + aa, 0.22 - aa, ml) * step(m.r, -1.0); as = mix(as, vec3(0.075,0.072,0.068) * (0.6 + 0.6 * step(0.5, fract(mp.x * 9.0)) * step(0.5, fract(mp.y * 9.0))), mh * nr); as = mix(as, vec3(0.02), smoothstep(0.03, 0.0, abs(ml - 0.235)) * step(m.r, -1.0) * nr);
		float trk = smoothstep(0.55, 0.0, abs(abs(-m.r - 1.75) - 0.75)); float oil = smoothstep(0.52, 0.75, n1.g) * 0.5 + trk * 0.4; float gr = texture(nz, uv * 4.7).g; as *= 1.0 + (gr - 0.5) * 0.9 * (1.0 - smoothstep(4.0, 22.0, dist)); float pud = smoothstep(0.60, 0.70, n3.r * 0.6 + n1.r * 0.4) * wet;
		as *= mix(1.0, 0.45, wet); col = mix(col, as, a); ro = mix(ro, mix(mix(0.88, 0.58, clamp(oil + mh * 0.6, 0.0, 1.0)), mix(0.30, 0.03, pud), wet), a); sp = mix(sp, 0.42, a); nd = mix(nd, mix(0.45, 0.05, pud), a); nm.xy = mix(nm.xy, mix(vec2(0.5), texture(nz, uv * 3.1).ba, 0.55), a);
		// Wasser
		float w = smoothstep(aa, -aa, m.a); vec2 wn = texture(nz, uv * 0.11 + vec2(wind_t * 0.03, wind_t * 0.021)).ba + texture(nz, uv * 0.27 - vec2(wind_t * 0.05, 0.0)).ba - 1.0;
		col = mix(col, vec3(0.035,0.06,0.055) + 0.02 * smoothstep(-1.5, 0.0, m.a), w); ro = mix(ro, 0.06, w); sp = mix(sp, 0.6, w); nm.xy = mix(nm.xy, vec2(0.5) + wn * 0.3, w); nd = mix(nd, 0.5, w);
	} else {
		vec3 o = texture(over, (wp.xz + 15360.0) / 30720.0).rgb; col = mix(col, o * (0.75 + 0.5 * n1.r), 0.8);
	}
	float far = smoothstep(350.0, 1100.0, dist); vec3 o2 = texture(over, (wp.xz + 15360.0) / 30720.0).rgb; col = mix(col, o2 * (0.8 + 0.4 * n1.r), far * 0.75);
	ALBEDO = col; ROUGHNESS = ro; SPECULAR = sp; NORMAL_MAP = nm; NORMAL_MAP_DEPTH = nd;
}
