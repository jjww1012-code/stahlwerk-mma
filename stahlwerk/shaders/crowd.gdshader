shader_type spatial;
render_mode cull_disabled;
uniform float hype = 0.25;
varying vec4 cd;
vec3 hsv(vec3 c){ vec3 p = abs(fract(c.xxx+vec3(0.,2./3.,1./3.))*6.-3.); return c.z*mix(vec3(1.),clamp(p-1.,0.,1.),c.y); }
void vertex(){
	cd = INSTANCE_CUSTOM; float t = TIME*(4.+3.*cd.x)+cd.y*40.; float up = step(1.-hype,cd.z);
	VERTEX.y += up*(abs(sin(t))*.16+.12); VERTEX.x += sin(t*.4)*.03*VERTEX.y;
	if (COLOR.r>.5 && COLOR.g>.2 || (COLOR.g>.9 && abs(VERTEX.x)>.15)) { VERTEX.y += up*.55*step(.3,cd.w); VERTEX.z += up*.05; }
}
void fragment(){
	vec3 top = hsv(vec3(cd.x,.15+.6*cd.y,.10+.5*cd.w*cd.w)); vec3 sk = mix(vec3(.62,.40,.28),vec3(.20,.11,.07),cd.z*cd.z); vec3 hr = mix(vec3(.03,.02,.015),vec3(.35,.22,.10),cd.y*cd.y); vec3 pt = vec3(.03,.04,.07)*(1.+cd.x);
	ALBEDO = COLOR.r>.5?top:COLOR.g>.5?sk:COLOR.b>.5?pt:hr; ROUGHNESS=.85;
}
