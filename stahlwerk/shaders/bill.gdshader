shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap; uniform float cut = 0.0; uniform vec3 cam;
varying vec3 tint; varying flat float hide;
void vertex(){
	vec3 o = MODEL_MATRIX[3].xyz; vec2 s = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz)); vec3 c = CAMERA_POSITION_WORLD; vec3 d = c - o; d.y = 0.0; float l = length(d); d = l > 0.01 ? d / l : vec3(0,0,1); vec3 r = vec3(d.z, 0.0, -d.x);
	hide = step(l, cut); float ty = floor(INSTANCE_CUSTOM.x * 4.0); vec3 w = o + r * VERTEX.x * s.x + vec3(0, VERTEX.y * s.y, 0) + d * 1.0; w += hide * vec3(0, -9000.0, 0);
	VERTEX = w; NORMAL = normalize(d + vec3(0, 0.9, 0) + r * VERTEX.x * 0.0); UV = vec2((UV.x + ty) / 4.0, UV.y); tint = mix(vec3(0.72,0.78,0.7), vec3(1.2,1.1,0.95), INSTANCE_CUSTOM.y);
	MODELVIEW_MATRIX = VIEW_MATRIX; MODELVIEW_NORMAL_MATRIX = mat3(VIEW_MATRIX);
}
void fragment(){ vec4 t = texture(tex, UV); if (t.a < 0.42) discard; ALBEDO = t.rgb * tint; ROUGHNESS = 1.0; SPECULAR = 0.05; BACKLIGHT = t.rgb * 0.3; NORMAL = normalize(NORMAL); }
