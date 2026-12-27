shader_type spatial;
// Fernbaeume aus assets/trees2.png (8 Arten nebeneinander). INSTANCE_CUSTOM.x = (Art + 0.5) / 8, .y = Farbwuerfel
render_mode cull_disabled, shadows_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap;
// Einblenden von .x bis .y Meter (Gegenstueck zu leaf2 "aus"); Vorgabe = immer sichtbar
uniform vec2 ein = vec2(-2.0, -1.0);
varying flat vec3 tint;
varying flat float weg;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec2 s = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	vec3 d = CAMERA_POSITION_WORLD - o;
	d.y = 0.0;
	float l = length(d);
	d = l > 0.01 ? d / l : vec3(0.0, 0.0, 1.0);
	vec3 r = vec3(d.z, 0.0, -d.x);
	weg = 1.0 - smoothstep(ein.x, ein.y, l);
	float art = floor(INSTANCE_CUSTOM.x * 8.0);
	float h = INSTANCE_CUSTOM.y;
	tint = mix(vec3(0.84, 0.90, 0.80), vec3(1.16, 1.08, 0.96), h) * mix(vec3(0.95, 1.0, 1.05), vec3(1.07, 1.0, 0.90), fract(h * 7.31));
	vec3 w = o + r * VERTEX.x * s.x + vec3(0.0, VERTEX.y * s.y, 0.0) + d;
	if (l < ein.x) { w.y -= 9000.0; }
	NORMAL = normalize(d * 0.8 + r * VERTEX.x * 1.5 + vec3(0.0, 0.25 + VERTEX.y * 0.8, 0.0));
	VERTEX = w;
	// jede zweite Instanz gespiegelt
	float u = fract(h * 13.7) < 0.5 ? UV.x : 1.0 - UV.x;
	UV = vec2((clamp(u, 0.004, 0.996) + art) / 8.0, UV.y);
	MODELVIEW_MATRIX = VIEW_MATRIX;
	MODELVIEW_NORMAL_MATRIX = mat3(VIEW_MATRIX);
}
void fragment() {
	float r = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	vec4 t = texture(tex, UV);
	float mip = max(textureQueryLod(tex, UV).x, 0.0);
	if (r < weg || t.a * (1.0 + mip * 0.18) < 0.42) { discard; }
	ALBEDO = t.rgb * tint;
	ROUGHNESS = 1.0;
	SPECULAR = 0.05;
	BACKLIGHT = t.rgb * vec3(0.30, 0.33, 0.12);
}
