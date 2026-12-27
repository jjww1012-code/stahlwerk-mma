shader_type spatial;
render_mode cull_disabled;
// Kirchenfenster: innen farbig leuchtend, aussen dunkles Bleiglas. UV in Metern, COLOR.a: Buntheit
uniform float tag = 1.0;
varying vec4 vc;
void vertex(){ vc = COLOR; }
float h1(vec2 a){ return fract(sin(dot(a, vec2(127.1, 311.7))) * 43758.5453); }
vec3 pal(float h){ return h < .2 ? vec3(.75,.06,.05) : h < .42 ? vec3(.05,.16,.72) : h < .58 ? vec3(.95,.62,.08) : h < .72 ? vec3(.08,.45,.16) : h < .84 ? vec3(.42,.10,.55) : vec3(.95,.90,.72); }
void fragment(){
	vec2 q = UV / vec2(.17, .23); q.x += .5 * mod(floor(q.y), 2.0); vec2 i = floor(q), f = fract(q); float d = 9.0, d2 = 9.0; vec2 id = i;
	for(int y=-1;y<2;y++) for(int x=-1;x<2;x++){ vec2 g = vec2(float(x),float(y)); vec2 o = vec2(h1(i+g), h1(i+g+7.3)) * .7 + .15; float l = length(g + o - f); if(l < d){ d2 = d; d = l; id = i + g; } else if(l < d2) d2 = l; }
	float lead = smoothstep(.02, .10, d2 - d); float aa = clamp(fwidth(q.x) + fwidth(q.y), 0.0, 1.0); lead = mix(lead, .82, aa);
	vec3 c = mix(vec3(.86,.90,.92) * (.8 + .25 * h1(id)), pal(h1(id + floor(UV.y * .7))), vc.a); 
	if(FRONT_FACING){ ALBEDO = mix(vec3(.02), c * vec3(.10,.12,.16) + .02, lead); ROUGHNESS = .18; METALLIC = .3; SPECULAR = .7; }
	else { ALBEDO = vec3(.02); EMISSION = c * lead * 1.5 * tag; ROUGHNESS = .5; }
}
