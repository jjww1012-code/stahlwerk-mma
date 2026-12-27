shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic; uniform vec3 col : source_color = vec3(0.1); uniform float thr = 0.4; uniform float amt = 1.0;
void fragment(){ vec4 t = texture(tex, UV); float l = dot(t.rgb, vec3(0.33)); ALBEDO = mix(t.rgb, col * (0.35 + 2.2 * l), amt); ALPHA = t.a; ALPHA_SCISSOR_THRESHOLD = thr; ROUGHNESS = 0.5; SPECULAR = 0.4; }
