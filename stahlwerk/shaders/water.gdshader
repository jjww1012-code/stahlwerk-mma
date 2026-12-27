shader_type spatial;
global uniform float wind_t; uniform sampler2D nz : filter_linear_mipmap, repeat_enable; varying vec3 p;
void vertex(){ p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment(){ vec2 w = texture(nz, p.xz * 0.14 + wind_t * vec2(0.03, 0.02)).ba + texture(nz, p.xz * 0.45 - wind_t * vec2(0.06, 0.03)).ba - 1.0; ALBEDO = COLOR.rgb * COLOR.rgb; ROUGHNESS = 0.04; SPECULAR = 0.7; NORMAL_MAP = vec3(0.5 + w * 0.35, 1.0); NORMAL_MAP_DEPTH = 0.6; ALPHA = 0.86; }
