shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
void fragment(){
	vec2 p = UV*13.0; vec2 d = vec2(p.x+p.y,p.x-p.y)*.7071; vec2 f = abs(fract(d)-.5); vec2 w = fwidth(d);
	float l = max(smoothstep(.5-.09-w.x,.5-.09+w.x*.3,f.x),smoothstep(.5-.09-w.y,.5-.09+w.y*.3,f.y));
	ALPHA = mix(l,.26,clamp(max(w.x,w.y)*1.8-.35,0.,1.)); ALBEDO = vec3(.02,.02,.022); ROUGHNESS = .5; METALLIC=.3;
}
