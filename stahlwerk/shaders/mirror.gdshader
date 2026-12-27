shader_type spatial;
render_mode unshaded, cull_back;
uniform sampler2D t : source_color, filter_linear;
void fragment(){ vec2 e = min(UV, 1.0 - UV); vec3 c = texture(t, vec2(1.0 - UV.x, UV.y)).rgb; ALBEDO = c * vec3(0.93, 0.96, 0.95) * smoothstep(-0.004, 0.004, min(e.x, e.y)); }
