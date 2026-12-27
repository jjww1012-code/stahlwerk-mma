shader_type canvas_item;
uniform float k = 0.0;
float h(float n){ return fract(sin(n*127.1)*43758.5); }
void fragment(){
	vec2 p=UV-.5; p.x*=1.6; float r=length(p); float a=atan(p.y,p.x); float id=floor(a*46.0); float t=TIME*(2.2+h(id)*2.6); float s=fract(r*1.1-t+h(id+9.0)); float l=smoothstep(.86,1.0,s)*step(.62,h(id+floor(r*1.1-t+h(id+9.0))*7.0));
	float edge=smoothstep(.42,.95,r); float w=1.0-abs(fract(a*46.0)-.5)*2.0; COLOR=vec4(vec3(.95),l*edge*w*k*.34); 
}
