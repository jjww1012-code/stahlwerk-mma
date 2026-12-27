class_name Sky2 extends Node3D
## Sonne, Himmel, Nebel, Tageszeit
var env := Environment.new()
var sun := DirectionalLight3D.new()
var we := WorldEnvironment.new()
var sm: ShaderMaterial
func _init() -> void:
	sm = ShaderMaterial.new(); sm.shader = load("res://shaders/sky.gdshader"); sm.set_shader_parameter("nz", World.load_tex("res://assets/noise.png"))
	var s := Sky.new(); s.sky_material = sm; s.radiance_size = Sky.RADIANCE_SIZE_128; s.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.background_mode = Environment.BG_SKY; env.sky = s; env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.ambient_light_sky_contribution = .62; env.ambient_light_color = Color(.66, .62, .57)
	env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = .98; env.tonemap_white = 6.0
	env.ssao_enabled = true; env.ssao_radius = 1.9; env.ssao_intensity = 2.6
	env.glow_enabled = true; env.glow_intensity = .5; env.glow_bloom = .02; env.glow_hdr_threshold = 1.2
	env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_EXPONENTIAL; env.fog_density = .00009; env.fog_aerial_perspective = .6; env.fog_sky_affect = 0.0; env.fog_height = 180; env.fog_height_density = 0.00025
	env.adjustment_enabled = true; env.adjustment_saturation = 1.17; env.adjustment_contrast = 1.22
	we.environment = env; add_child(we)
	sun.shadow_enabled = true; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS; sun.directional_shadow_max_distance = 220; sun.directional_shadow_split_1 = .06; sun.directional_shadow_split_2 = .18; sun.directional_shadow_split_3 = .45; sun.shadow_blur = 1.2; sun.light_angular_distance = .5; sun.shadow_bias = .06; sun.shadow_normal_bias = 1.4; add_child(sun)
func set_time(h: float) -> void:
	# Stunde 0..24
	var a := (h - 6.0) / 12.0 * PI; var el := sin(a) * .92; var d := Vector3(cos(a) * .85, el, .45).normalized() # Sonne im Sueden (+z), Osten = +x
	var day := smoothstep(-.06, .16, d.y); var low := 1.0 - smoothstep(.02, .42, d.y)
	var moon := d.y < -.04; var ld := Vector3(-.4, .75, .35).normalized() if moon else Vector3(d.x, maxf(d.y, .05), d.z).normalized()
	sun.look_at_from_position(ld * 10, Vector3.ZERO, Vector3.UP)
	sun.light_color = Color(.55, .66, 1.0) if moon else Color(1, .945, .845).lerp(Color(1, .55, .26), low * .85); sun.light_energy = .75 if moon else lerpf(.0, 2.45, smoothstep(-.03, .22, d.y)) * 1.14
	env.ambient_light_energy = lerpf(2.3, .46, day); env.background_energy_multiplier = 1.0
	env.fog_light_color = Color(.07, .09, .15).lerp(Color(.62, .72, .84).lerp(Color(.85, .62, .48), low * .6), day); env.fog_light_energy = lerpf(.5, .85, day); env.fog_sun_scatter = (.16 + .30 * low) * day
	sm.set_shader_parameter("sd", d); sm.set_shader_parameter("day", day); sm.set_shader_parameter("low", low)
	dark = 1.0 - smoothstep(-.02, .2, d.y)
	RenderingServer.global_shader_parameter_set("night", 1.0 - smoothstep(-.02, .2, d.y))

## Licht der naechsten Laternen: wenige echte Lampen wandern mit dem Spieler mit
var dark := 0.0
var lamps: Array = []
var lt := 0.0
func _process(dt: float) -> void:
	lt -= dt; if lt > 0: return
	lt = .4
	if lamps.is_empty(): for i in 8: var l := OmniLight3D.new(); l.omni_range = 15; l.omni_attenuation = 1.1; l.light_color = Color(1, .80, .52); l.shadow_enabled = false; l.visible = false; add_child(l); lamps.append(l)
	var c := get_viewport().get_camera_3d()
	if dark < .15 or not c or not G.world: for l in lamps: l.visible = false
	else: _near_lamps(c.global_position - c.global_basis.z * 14)
func _near_lamps(p: Vector3) -> void:
	var q: Array = []
	for k in G.world.chunks:
		var h = G.world.chunks[k]; if not h.near or not is_instance_valid(h.nn) or not h.nn.has_meta("lamps"): continue
		if absf(p.x - (k.x + .5) * 512.0) > 330 or absf(p.z - (k.y + .5) * 512.0) > 330: continue
		for a in h.nn.get_meta("lamps"): var d: float = a.distance_squared_to(p); if d < 5600: q.append([d, a])
	q.sort_custom(func(a, b): return a[0] < b[0])
	for i in 8: lamps[i].visible = i < q.size(); if i < q.size(): lamps[i].global_position = q[i][1] + Vector3(0, 3.75, 0); lamps[i].light_energy = 3.2 * dark
