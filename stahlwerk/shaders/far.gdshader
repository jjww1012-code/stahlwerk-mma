shader_type spatial;
render_mode cull_back;
uniform sampler2D hmap : filter_linear, repeat_disable;
uniform sampler2D over : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D loaded : filter_nearest, repeat_disable;
uniform sampler2D nz : filter_linear_mipmap, repeat_enable;
varying vec3 wp;
float hs(vec2 p){ return textureLod(hmap, (p + 15360.0 + 32.0) / 30784.0, 0.0).r; }
void vertex(){ vec2 p = VERTEX.xz; float h = hs(p); NORMAL = normalize(vec3(hs(p - vec2(64,0)) - hs(p + vec2(64,0)), 128.0, hs(p - vec2(0,64)) - hs(p + vec2(0,64)))); VERTEX.y = h; wp = VERTEX; }
void fragment(){ vec2 u = (wp.xz + 15360.0) / 30720.0; if (texture(loaded, u).r > 0.5) discard; vec3 o = texture(over, u).rgb; ALBEDO = o * (0.72 + 0.55 * texture(nz, wp.xz * 0.004).r); ROUGHNESS = 1.0; SPECULAR = 0.05; }
