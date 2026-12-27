shader_type spatial;
render_mode cull_disabled;
// Schalen-Haare: COLOR.r = Schicht 0..1, COLOR.g = Maske, COLOR.b = lokale Laenge
uniform sampler2D nz : filter_linear, repeat_enable; uniform vec3 col : source_color = vec3(0.05,0.03,0.02); uniform float dens = 1.0; uniform float scale = 60.0; uniform float curl = 0.0; uniform float grey = 0.0;
varying vec3 rp; varying vec4 vc; varying vec3 rn;
void vertex(){ rp = CUSTOM0.xyz; vc = COLOR; rn = CUSTOM1.xyz * 2.0 - 1.0; }
float h2(vec2 p){ return fract(sin(dot(p, vec2(127.1,311.7))) * 43758.5453); }
void fragment(){
	vec3 a = abs(rn); vec2 uv = a.x > a.y && a.x > a.z ? rp.zy : a.y > a.z ? rp.xz : rp.xy; uv.y += vc.r * 0.004; uv += curl * vc.r * 0.006 * vec2(sin(rp.y * 900.0), cos(rp.x * 800.0 + rp.z * 700.0));
	vec2 g = uv * scale * 14.0; vec2 id = floor(g); vec2 f = fract(g) - 0.5; float r = h2(id); vec2 o = vec2(h2(id + 3.1), h2(id + 7.7)) - 0.5; float d = length(f - o * 0.5);
	float m = vc.g; float len = r * 0.6 + 0.4; if (r * 1.0 > dens * m * 1.25) discard; if (vc.r > 0.02 && (vc.r > len || d > 0.52 * (1.0 - vc.r * 0.75))) discard; if (vc.r <= 0.02 && m < 0.25) discard;
	vec3 c = col * (0.35 + 0.75 * vc.r) * (0.75 + 0.5 * h2(id + 1.7)); c = mix(c, vec3(0.45), step(1.0 - grey, h2(id + 5.0))); ALBEDO = c; ROUGHNESS = 0.55; SPECULAR = 0.35;
}
