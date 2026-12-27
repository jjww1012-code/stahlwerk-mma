class_name Garten
## Hecken in den Wohngebieten. Daten "hk" in n_*.bin: x, z, Richtung, Laenge, Hoehe
static var netz: ArrayMesh
static var stoff: ShaderMaterial
static var _mx := Mutex.new() # wird aus mehreren Hintergrund-Threads gerufen
static func _bau() -> void: _mx.lock(); _bau_neu(); _mx.unlock()
static func _bau_neu() -> void:
	if netz: return
	var nt := NoiseTexture2D.new()
	var fn := FastNoiseLite.new()
	fn.noise_type = FastNoiseLite.TYPE_CELLULAR
	fn.cellular_return_type = FastNoiseLite.RETURN_DISTANCE
	fn.frequency = .06
	nt.noise = fn; nt.seamless = true; nt.width = 256; nt.height = 256; nt.generate_mipmaps = true
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/hedge.gdshader")
	m.set_shader_parameter("nz", nt)
	stoff = m
	# Querschnitt mit runden Kanten, 5 Ringe laengs; Einheit 1 x 1 x 1 m, unten offen
	var qs := [Vector2(.5, 0), Vector2(.54, .35), Vector2(.52, .72), Vector2(.40, .95), Vector2(.0, 1.02), Vector2(-.40, .95), Vector2(-.52, .72), Vector2(-.54, .35), Vector2(-.5, 0)]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ringe := 5
	for i in ringe:
		for j in qs.size():
			var q: Vector2 = qs[j]
			var w := sin(i * 2.4 + j * 1.7) * .035 if i > 0 and i < ringe - 1 else 0.0
			st.add_vertex(Vector3(float(i) / (ringe - 1) - .5, q.y * (1.0 + w), q.x * (1.0 + w * 2.0)))
	for i in ringe - 1:
		for j in qs.size() - 1:
			var a := i * qs.size() + j
			var b := a + qs.size()
			for k: int in [a, b, a + 1, a + 1, b, b + 1]: st.add_index(k)
	for e: int in [0, (ringe - 1) * qs.size()]:
		for j in range(1, qs.size() - 1):
			for k: int in ([e, e + j, e + j + 1] if e == 0 else [e, e + j + 1, e + j]): st.add_index(k)
	st.generate_normals()
	netz = st.commit()
static func hecken(n: Node3D, d: PackedFloat32Array, h: PackedFloat32Array, o: Vector3) -> void:
	if d.size() < 5: return
	_bau()
	# in Stuecke von 128 m teilen, damit nur nahe Hecken gezeichnet werden
	var gr := {}
	for i in range(0, d.size(), 5):
		var k := Vector2i(floori((d[i] - o.x) / 128.0), floori((d[i + 1] - o.z) / 128.0))
		if not gr.has(k): gr[k] = []
		var r := Vector2(cos(d[i + 2]), sin(d[i + 2])) * d[i + 3] * .5
		var y0 := World.hsamp(h, d[i] - r.x - o.x, d[i + 1] - r.y - o.z)
		var y1 := World.hsamp(h, d[i] + r.x - o.x, d[i + 1] + r.y - o.z)
		var x := Vector3(r.x * 2.0, y1 - y0, r.y * 2.0)
		var z := Vector3(-r.y, 0, r.x).normalized() * .72
		gr[k].append(Transform3D(Basis(x, Vector3.UP * d[i + 4], z), Vector3(d[i], (y0 + y1) * .5 - .06, d[i + 1])))
	var fl := PackedVector3Array()
	for k: Vector2i in gr:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = netz
		mm.instance_count = gr[k].size()
		var c := Vector3(o.x + k.x * 128.0 + 64.0, gr[k][0].origin.y, o.z + k.y * 128.0 + 64.0)
		for i in gr[k].size():
			var t: Transform3D = gr[k][i]
			mm.set_instance_transform(i, Transform3D(t.basis, t.origin - c))
			mm.set_instance_custom_data(i, Color(fposmod(roundf(t.basis.y.y * 7.0) * .37, 1.0), 0, 0))
			for s: float in [-.5, .5]:
				var a := t * Vector3(-.5, 0, s); var b := t * Vector3(.5, 0, s); var e := t * Vector3(.5, 1, s); var f := t * Vector3(-.5, 1, s)
				fl.append_array([a, b, e, a, e, f])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm; mi.material_override = stoff; mi.position = c
		mi.visibility_range_end = 330.0; mi.visibility_range_end_margin = 30.0
		n.add_child(mi)
	var sb := StaticBody3D.new(); sb.collision_layer = 1; sb.collision_mask = 0
	var ps := ConcavePolygonShape3D.new(); ps.set_faces(fl); ps.backface_collision = true
	var cs := CollisionShape3D.new(); cs.shape = ps; sb.add_child(cs); n.add_child(sb)
