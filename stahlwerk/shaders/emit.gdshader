shader_type spatial;
uniform float e = 1.0;
void fragment(){ vec3 c = COLOR.rgb * COLOR.rgb; ALBEDO = c * 0.4; EMISSION = c * e; }
