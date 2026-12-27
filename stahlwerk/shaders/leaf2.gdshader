shader_type spatial;
// Baeume aus scripts/baum.gd. COLOR.rgb = Selbstverschattung, COLOR.a = Windstaerke (0 = Rinde)
render_mode cull_disabled;
global uniform float wind_t;
uniform sampler2D tex : source_color, filter_linear_mipmap;
// Ein- und Ausblenden nach Abstand zur Kamera (m, waagrecht): von .x bis .y per Punktraster
uniform vec2 ein = vec2(-2.0, -1.0);
uniform vec2 aus = vec2(100000.0, 100001.0);
varying flat vec3 tint;
varying flat vec2 sicht;
varying vec3 schatten;
varying float laub;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	float l = length(MAIN_CAM_INV_VIEW_MATRIX[3].xz - o.xz);
	sicht = vec2(1.0 - smoothstep(ein.x, ein.y, l), 1.0 - smoothstep(aus.x, aus.y, l));
	float h = fract(o.x * 0.37 + o.z * 0.61);
	tint = mix(vec3(0.84, 0.90, 0.80), vec3(1.16, 1.08, 0.96), h) * mix(vec3(0.95, 1.0, 1.05), vec3(1.07, 1.0, 0.90), fract(h * 7.31));
	schatten = COLOR.rgb;
	float k = COLOR.a;
	laub = step(0.01, k);
	float ph = o.x * 0.13 + o.z * 0.17;
	// Stamm und Laub schwanken gemeinsam, das Laub zittert zusaetzlich
	float hoch = max(VERTEX.y, 0.0);
	vec2 schwank = vec2(sin(wind_t * 1.1 + ph), cos(wind_t * 0.9 + ph * 1.3)) * hoch * hoch * 0.00028;
	vec2 zitter = vec2(sin(wind_t * 2.3 + ph + VERTEX.y * 1.7 + VERTEX.x * 1.1), cos(wind_t * 1.9 + ph + VERTEX.z * 1.6)) * 0.045 * k;
	VERTEX.xz += schwank + zitter;
	VERTEX.y += sin(wind_t * 2.7 + VERTEX.x * 1.9 + VERTEX.z * 1.3) * 0.022 * k;
	if (l < ein.x || l > aus.y) { VERTEX = vec3(0.0); }
}
void fragment() {
	float r = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	// Karten, die man genau von der Kante sieht, ausduennen (sonst Streifen)
	vec3 g = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	float kante = mix(1.0, smoothstep(0.04, 0.20, abs(dot(g, VIEW))), laub);
	vec4 t = texture(tex, UV);
	float mip = max(textureQueryLod(tex, UV).x, 0.0);
	if (r < sicht.x || r >= sicht.y || r > kante) { discard; }
	ALPHA = mix(1.0, min(t.a * (1.0 + mip * 0.22), 1.0), laub);
	ALPHA_SCISSOR_THRESHOLD = 0.45;
	ALBEDO = t.rgb * schatten * mix(vec3(1.0), tint, 0.35 + 0.65 * laub);
	// gewoelbte Normalen gelten fuer beide Kartenseiten
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	ROUGHNESS = mix(0.95, 0.62, laub);
	SPECULAR = mix(0.15, 0.26, laub);
	BACKLIGHT = t.rgb * schatten * vec3(0.85, 0.95, 0.30) * laub;
}
