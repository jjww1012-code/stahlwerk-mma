shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
global uniform float wind_t; uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
varying vec3 tint; varying float bark;
void vertex(){ vec3 o = MODEL_MATRIX[3].xyz; float ph = o.x * 0.13 + o.z * 0.17; float k = COLOR.a; VERTEX.xz += vec2(sin(wind_t * 1.3 + ph + VERTEX.y * 0.4), cos(wind_t * 1.1 + ph)) * 0.05 * k * (0.3 + VERTEX.y * 0.05); tint = COLOR.rgb * mix(vec3(0.8,0.85,0.75), vec3(1.2,1.1,1.0), fract(o.x * 0.37 + o.z * 0.61)); bark = 1.0 - step(0.01, k); }
void fragment(){ vec4 t = texture(tex, UV); ALBEDO = t.rgb * tint; ALPHA = mix(t.a, 1.0, bark); ALPHA_SCISSOR_THRESHOLD = 0.42; ROUGHNESS = 0.9; SPECULAR = 0.15; BACKLIGHT = t.rgb * vec3(0.85,0.95,0.28) * (1.0 - bark); ROUGHNESS = mix(0.62, 0.95, bark); SPECULAR = 0.28; }
