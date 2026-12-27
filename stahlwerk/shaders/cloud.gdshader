shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
uniform sampler2D nz : filter_linear_mipmap, repeat_enable; uniform float low = 0.3;
varying flat float sd;
void vertex(){ vec3 o = MODEL_MATRIX[3].xyz; float s = length(MODEL_MATRIX[0].xyz); sd = fract(o.x * 0.013 + o.z * 0.027); MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s * 0.62, INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); }
void fragment(){
	vec2 p = UV * 2.0 - 1.0; vec2 q = UV * 0.32 + sd * 7.0; float n = texture(nz, q).r * 0.55 + texture(nz, q * 2.9).r * 0.30 + texture(nz, q * 8.0).g * 0.15;
	float a = smoothstep(0.30, 0.75, (1.0 - dot(p, p)) * 0.75 + (n - 0.5) * 1.5); float up = clamp(0.5 - p.y * 0.6 + (n - 0.5) * 0.9, 0.0, 1.0);
	ALBEDO = mix(vec3(0.50,0.56,0.68), mix(vec3(1.0,0.98,0.95), vec3(1.0,0.80,0.62), low), up); ALPHA = a * 0.85 * smoothstep(4.0, 60.0, -VERTEX.z);
}
