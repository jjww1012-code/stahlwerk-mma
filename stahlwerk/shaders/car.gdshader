shader_type spatial;
render_mode cull_back;
uniform vec3 paint : source_color = vec3(.6,.02,.02);
uniform vec3 trim : source_color = vec3(.02,.02,.022);
uniform float carbon = 0.0;
uniform vec2 wz = vec2(-1.38,1.36);   // Radpositionen hinten, vorn
uniform float wr = .36;
uniform float wy = .335;
uniform vec4 win = vec4(-.95,.70,.0,.0); // Seitenscheibe hinten, vorn
uniform vec4 scr = vec4(.27,1.02,-1.5,-.72); // Frontscheibe z, Heckscheibe z
uniform float zf = 2.27;
uniform float zr = -2.27;
uniform float lights = 0.0;
uniform float brake = 0.0;
uniform float blink = 0.0;
uniform float dirt = 0.0;
varying vec3 lp; varying vec3 ln;
void vertex(){ lp=VERTEX; ln=NORMAL; }
float ln1(float d,float w){ float a=fwidth(d); return 1.0-smoothstep(w,w+a,abs(d)); }
void fragment(){
	float u=UV.x; float ax=abs(lp.x); vec3 c=paint; float met=.35, ro=.16, cc=1.0, sp=.5; vec3 em=vec3(0);
	vec2 dr=vec2(lp.z-wz.x,lp.y-wy), df=vec2(lp.z-wz.y,lp.y-wy); float d=min(length(dr),length(df));
	if(ax>.55 && d<wr+.035 && lp.y<.95) discard;
	float arch=1.0-smoothstep(wr+.045,wr+.05,d); 
	bool cap=u<0.0;
	float aw=fwidth(u);
	// Fenster: Profilabschnitt .5 (Schulter) bis .84 (Dachkante)
	float side=smoothstep(.53,.53+aw,u)*(1.0-smoothstep(.79,.79+aw,u));
	float k=(u-.53)/.26; float z0=win.x+k*win.z, z1=win.y-k*.52; float az=fwidth(lp.z);
	float sw=side*smoothstep(z0,z0+az,lp.z)*(1.0-smoothstep(z1,z1+az,lp.z)); float pil=ln1(lp.z-mix(win.x,win.y,.42),.035); 
	float fs=smoothstep(.70,.70+aw,u)*smoothstep(scr.x,scr.x+az,lp.z)*(1.0-smoothstep(scr.y,scr.y+az,lp.z));
	float rs=smoothstep(.70,.70+aw,u)*smoothstep(scr.z,scr.z+az,lp.z)*(1.0-smoothstep(scr.w,scr.w+az,lp.z));
	float glass=cap?0.0:max(max(sw*(1.0-pil),fs),rs);
	float rim=cap?0.0:max(sw*pil,0.0);
	// Fugen: Tueren, Haube
	float g=0.0; if(!cap){ float dz0=win.x+.18, dz1=win.y+.10; float inside=step(.13,u)*step(u,.53); g=max(ln1(lp.z-dz0-(u-.3)*.35,.004),ln1(lp.z-dz1+(u-.3)*.1,.004))*inside; g=max(g,ln1(u-.60,.0025)*step(scr.y+.04,lp.z)*step(lp.z,zf-.35)); g=max(g,ln1(lp.z-zf+.35,.004)*step(.60,u)); g=max(g,ln1(lp.z-scr.z+.10,.004)*step(.62,u)); 
		float hd=length((vec2(lp.z-dz0-.17,(u-.44)*1.6))*vec2(1.0,4.0)); g=max(g,(1.0-smoothstep(.075,.08,hd))*.7); }
	// Schweller, Unterboden
	float low=cap?step(lp.y,.36):1.0-smoothstep(.17,.175,u);
	c=mix(c,trim,max(low,max(rim,arch*.0))); if(low>.5){ met=0.0; ro=.55; cc=0.0; }
	c=mix(c,vec3(.004),g*.9);
	if(carbon>.5 && !cap && (u>.8||low>.5)){ vec2 w=lp.xz*90.0; float t=step(.5,fract((floor(w.x)+floor(w.y))*.5)); c=mix(vec3(.012),vec3(.05),t); met=.2; }
	if(glass>.5){ c=vec3(.012,.015,.018); met=.0; ro=.03; sp=1.0; cc=1.0; }
	// Scheinwerfer und Rueckleuchten
	float hz=zf-lp.z; vec2 hq=vec2(hz-.30-(u-.53)*1.2,(u-.53)*2.3); float hs=length(hq/vec2(.27,.105+.10*clamp(-hq.x,-.1,.3)))-1.0; float ha=max(fwidth(hs),.01);
	float hl=cap?0.0:(1.0-smoothstep(-ha,ha,hs))*step(.30,ax)*step(0.0,lp.z);
	if(!cap && lp.z>0.0 && ax>.30) c=mix(c,vec3(.006),(1.0-smoothstep(.05,.05+ha,abs(hs-.05)))*.85);
	if(hl>.5){ float l1=length(hq-vec2(-.10,.0)), l2=length(hq-vec2(.06,.0)); float lm=min(l1,l2); float la=fwidth(lm); float lens=1.0-smoothstep(.048,.048+la,lm), ring=(1.0-smoothstep(.058,.058+la,lm))*(1.0-lens);
		c=mix(vec3(.035,.037,.04),vec3(.75),ring); c=mix(c,vec3(.55,.60,.66)*(1.0-smoothstep(.0,.05,lm)*.75),lens); met=.6*(1.0-lens); ro=.06; sp=.8; em+=vec3(1.0,.96,.88)*lights*7.0*lens;
		float drl=(1.0-smoothstep(.10,.10+ha,abs(hs+.16)))*step(hq.y,.01); em+=vec3(.92,.96,1.0)*(.55+lights*2.0)*drl; c=mix(c,vec3(.8),drl); if(blink>.5) em+=vec3(1.0,.45,.02)*3.0*step(.02,hq.y); }
	float tz=lp.z-zr; float ty=smoothstep(.0,.02,.0); 
	bool tail= cap ? (lp.z<0.0 && lp.y>.0) : (tz<.10 && u>.40);
	if(tail && u<.9){ float yy=lp.y; float b=ln1(yy-(zr< -2.3?1.05:zr< -2.25?.64:.74),.03); if(!cap) b*=step(u,.62); if(b>.5){ c=vec3(.25,.005,.005); ro=.1; em+=vec3(1.0,.02,.01)*(lights*1.6+brake*7.0+.10); if(blink>.5&&ax>.55) em+=vec3(1.0,.4,.02)*3.5; } }
	if(cap && lp.z>0.0){ // Kuehlergrill mit Rahmen, darunter Lufteinlass, Rest in Wagenfarbe
		float ya=zf>2.4?.56:zf>2.25?.33:.50; vec2 q=vec2(ax,lp.y-ya); vec2 hb=vec2(.40-abs(q.y)*.5,.085); vec2 e=abs(q)-hb; float gd=max(e.x,e.y); float ga=max(fwidth(gd),.001);
		vec2 w=vec2(lp.x*30.0,lp.y*42.0); w.x+=.5*mod(floor(w.y),2.0); vec2 f=abs(fract(w)-.5); float mesh=step(.36,max(f.x,f.y)); float in_=1.0-smoothstep(-ga,ga,gd);
		c=mix(c,mix(vec3(.004),vec3(.05),mesh),in_); float fr=1.0-smoothstep(.009,.009+ga,abs(gd)); c=mix(c,vec3(.7),fr); met=mix(met,1.0,fr); if(in_>.5){ met=.2; ro=.4; cc=0.0; }
		if(lp.y<ya-.115){ c=vec3(.012); ro=.6; met=0.0; cc=0.0; } }
	float dst=dirt*smoothstep(.7,.1,lp.y); c=mix(c,vec3(.16,.13,.10),dst*.6); ro=mix(ro,.8,dst);
	ALBEDO=c; METALLIC=met; ROUGHNESS=ro; SPECULAR=sp; CLEARCOAT=cc; CLEARCOAT_ROUGHNESS=.03; EMISSION=em;
}
