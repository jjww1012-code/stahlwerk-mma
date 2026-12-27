shader_type spatial;
render_mode cull_back;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D nz : filter_linear_mipmap, repeat_enable; uniform sampler2D tat : filter_linear_mipmap; uniform sampler2D txt : filter_linear, repeat_disable;
uniform vec3 tint = vec3(1.0); uniform float sat = 1.0; uniform vec3 hairc = vec3(0.05,0.03,0.02); uniform float stubble = 0.0; uniform float buzz = 0.0; uniform float bodyhair = 0.0; uniform float freckles = 0.0; uniform float sweat = 0.2; uniform vec3 lipc = vec3(1.0);
uniform int nt = 0; uniform vec4 ta[8]; uniform vec4 tb[8]; uniform vec4 tc[8]; uniform vec4 td[8];
uniform vec4 dface = vec4(0.0); // Auge L, Auge R, Nase, Mund
uniform vec4 dbody = vec4(0.0); // Rippen L, Rippen R, Bein L, Bein R
uniform float cut = 0.0; uniform float red = 0.0; uniform float scar = 0.0;
varying vec3 rp; varying vec3 rn; varying vec4 mk;
void vertex(){ rp = CUSTOM0.xyz; mk = CUSTOM1; rn = COLOR.rgb * 2.0 - 1.0; }
float n3(vec3 p, float s){ vec3 a = abs(rn); return (texture(nz, p.zy * s).r * a.x + texture(nz, p.xz * s).r * a.y + texture(nz, p.xy * s).r * a.z) / (a.x + a.y + a.z); }
float g3(vec3 p, float s){ vec3 a = abs(rn); return (texture(nz, p.zy * s).g * a.x + texture(nz, p.xz * s).g * a.y + texture(nz, p.xy * s).g * a.z) / (a.x + a.y + a.z); }
float bl(vec3 c, float r){ return exp(-dot(rp - c, rp - c) / (r * r)); }
void fragment(){
	vec3 c = texture(tex, UV).rgb; float l = dot(c, vec3(0.3,0.59,0.11)); c = mix(vec3(l), c, sat) * tint; float fine = g3(rp, 14.0), mid = n3(rp, 3.0);
	c *= 0.94 + 0.12 * fine; c = mix(c, c * lipc, mk.a);
	if (freckles > 0.0) c = mix(c, c * vec3(0.62,0.45,0.36), freckles * smoothstep(0.62, 0.72, g3(rp, 9.0)) * (bl(vec3(0.0,0.705,0.14), 0.07) + 0.35 * smoothstep(0.35, 0.55, rp.y) * step(rp.y, 0.6)));
	float hn = g3(rp * vec3(1.0,0.55,1.0), 22.0);
	c = mix(c, hairc * (0.5 + hn), clamp(mk.g * stubble * (0.45 + 0.75 * smoothstep(0.35, 0.7, hn)), 0.0, 0.92));
	c = mix(c, hairc * (0.5 + hn), clamp(mk.r * buzz * (0.45 + 0.75 * smoothstep(0.35, 0.7, hn)), 0.0, 0.95));
	if (bodyhair > 0.0){ float m = (smoothstep(0.16, 0.02, abs(rp.x)) * smoothstep(0.22, 0.36, rp.y) * smoothstep(0.55, 0.47, rp.y) + smoothstep(0.035, 0.0, abs(rp.x)) * smoothstep(0.3, 0.2, rp.y)) * step(0.02, rp.z) * step(0.03, rp.y); m += smoothstep(0.0, -0.25, rp.y) * 0.45 + smoothstep(0.30, 0.40, abs(rp.x)) * 0.35 * step(abs(rp.x), 0.45); float s = g3(rp * vec3(1.0,0.35,1.0), 18.0); c = mix(c, hairc, clamp(m, 0.0, 1.0) * bodyhair * smoothstep(0.5, 0.78, s) * 0.85); }
	for (int i = 0; i < nt; i++){
		vec3 d = rp - ta[i].xyz; vec2 uv; float ok;
		if (ta[i].w < 0.5){ vec3 nn = cross(tb[i].xyz, tc[i].xyz); uv = vec2(dot(d, tb[i].xyz) / tb[i].w, dot(d, tc[i].xyz) / tc[i].w); ok = smoothstep(0.05, 0.3, dot(rn, nn)) * step(abs(dot(d, nn)), 0.16); }
		else { vec3 ax = tb[i].xyz; float al = dot(d, ax); vec3 r = d - ax * al; vec3 r2 = cross(ax, tc[i].xyz); uv = vec2(atan(dot(r, r2), dot(r, tc[i].xyz)) / 3.14159 * tc[i].w, al / tb[i].w); ok = smoothstep(0.115, 0.095, length(r)); }
		float idx = floor(td[i].x); float op = td[i].y;
		if (ok > 0.0 && abs(uv.y) < 1.0 && (abs(uv.x) < 1.0 || ta[i].w > 0.5)){
			vec2 q = (ta[i].w > 0.5 ? vec2(fract(uv.x * 0.5 + 0.5), uv.y * 0.5 + 0.5) : uv * 0.5 + 0.5); q.y = 1.0 - q.y; float a; vec2 e = fwidth(uv);
			if (idx > 15.5) a = textureLod(txt, q, 0.0).r; else a = textureLod(tat, (vec2(mod(idx, 4.0), floor(idx / 4.0)) + clamp(q, 0.01, 0.99)) / 4.0, clamp(log2(max(e.x, e.y) * 256.0), 0.0, 5.0)).r;
			vec3 ink = td[i].z > 0.5 ? vec3(0.32,0.03,0.03) : td[i].w > 0.5 ? vec3(0.03,0.07,0.25) : vec3(0.012,0.018,0.022); c = mix(c, ink + c * 0.10, a * ok * op * (0.78 + 0.2 * mid)); }
	}
	// Treffer: Roetung, Blutergüsse, Cut
	float eL = bl(vec3(0.034,0.722,0.135), 0.030), eR = bl(vec3(-0.034,0.722,0.135), 0.030), ns = bl(vec3(0.0,0.70,0.16), 0.022), mo = bl(vec3(0.012,0.664,0.155), 0.026);
	float br = eL * dface.x + eR * dface.y + ns * dface.z * 0.7 + mo * dface.w * 0.6; br += dbody.x * bl(vec3(0.13,0.24,0.06), 0.09) + dbody.y * bl(vec3(-0.13,0.24,0.06), 0.09) + dbody.z * bl(vec3(0.17,-0.16,0.03), 0.11) + dbody.w * bl(vec3(-0.17,-0.16,0.03), 0.11);
	c = mix(c, c * vec3(1.05,0.55,0.55), clamp(red * smoothstep(0.35, 0.65, mid) * 0.5 + br * 0.9, 0.0, 0.85)); c = mix(c, vec3(0.16,0.03,0.09), clamp(br - 0.45, 0.0, 0.75) * (0.6 + 0.5 * mid));
	float bd = 0.0; if (cut > 0.0){ vec3 p = rp - vec3(0.036,0.752,0.145); float w = (g3(rp, 5.0) - 0.5) * 0.02; bd = smoothstep(0.006, 0.002, abs(p.y + p.x * 0.4)) * smoothstep(0.018, 0.01, abs(p.x)) + smoothstep(0.012 * cut, 0.004, abs(p.x + w - 0.004)) * smoothstep(0.004, -0.004, p.y) * smoothstep(-0.15 * cut, -0.13 * cut, p.y); bd *= step(0.0, rp.z); }
	bd += smoothstep(0.55, 1.0, dface.z) * smoothstep(0.012, 0.006, abs(rp.x)) * smoothstep(0.694, 0.688, rp.y) * smoothstep(0.655, 0.665, rp.y) * step(0.1, rp.z);
	if (scar > 0.0){ vec3 p = rp - vec3(-0.045,0.745,0.135); float s = smoothstep(0.0016, 0.0006, abs(p.x + p.y * 0.35)) * smoothstep(0.035, 0.028, abs(p.y)) * step(0.0, rp.z); c = mix(c, c * vec3(1.25,0.95,0.92) + 0.05, s * scar); }
	c = mix(c, vec3(0.22,0.008,0.006), clamp(bd, 0.0, 0.92));
	float cd = length(VERTEX); // Poren und feine Falten als echtes Relief
	if (cd < 5.0) { float bh = g3(rp, 26.0) * 0.6 + n3(rp, 60.0) * 0.4; float k = 0.00028 * smoothstep(5.0, 1.2, cd); vec3 px = dFdx(VERTEX), py = dFdy(VERTEX); vec3 r1 = cross(py, NORMAL), r2 = cross(NORMAL, px); float det = dot(px, r1); NORMAL = normalize(abs(det) * NORMAL - sign(det) * k * (dFdx(bh) * r1 + dFdy(bh) * r2)); c *= 0.96 + 0.08 * bh; }
	c *= mix(vec3(1.0), vec3(1.07, 0.96, 0.93), smoothstep(0.35, 0.7, mid)); // Durchblutung
	ALBEDO = c; float sw = sweat * smoothstep(0.38, 0.62, mid); ROUGHNESS = mix(mix(0.56, 0.24, sw), 0.12, clamp(bd, 0.0, 1.0)) + (fine - 0.5) * 0.12; SPECULAR = 0.42; BACKLIGHT = c * vec3(0.22,0.07,0.04);
	RIM = 0.08; RIM_TINT = 0.7;
}
