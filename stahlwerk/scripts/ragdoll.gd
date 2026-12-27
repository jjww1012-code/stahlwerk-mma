class_name Ragdoll extends Node3D
## Physik-Koerper (Jolt) fuer K.o. und Stuerze. Uebernimmt Pose und Schwung, danach steuert die Physik das Skelett.
const P := [["hips", "chest", .14, 14.0, ""], ["chest", "neck", .15, 20.0, "hips"], ["head", "", .105, 5.0, "chest"], ["uarmL", "larmL", .05, 2.6, "chest"], ["larmL", "handL", .045, 2.0, "uarmL"], ["uarmR", "larmR", .05, 2.6, "chest"], ["larmR", "handR", .045, 2.0, "uarmR"], ["ulegL", "llegL", .075, 9.0, "hips"], ["llegL", "footL", .055, 5.0, "ulegL"], ["ulegR", "llegR", .075, 9.0, "hips"], ["llegR", "footR", .055, 5.0, "ulegR"]]
var h: Human
var rb := {}
var off := {}
var t := 0.0
static func start(hu: Human, vel: Vector3, bone := "", imp := Vector3.ZERO) -> Ragdoll:
	var r := Ragdoll.new(); r.h = hu; r.top_level = true; hu.add_child(r); r.global_transform = Transform3D(); r._build(vel); hu.ragdoll = true
	if bone != "" and r.rb.has(bone): var b: RigidBody3D = r.rb[bone]; b.apply_impulse(imp, Vector3(0, .05, 0))
	return r
func _build(vel: Vector3) -> void:
	var sg := h.sk.global_transform
	for q in P:
		var i: int = Human.B.idx[q[0]]; var g := sg * h.sk.get_bone_global_pose(i); var a := g.origin; var e: Vector3 = (sg * h.sk.get_bone_global_pose(Human.B.idx[q[1]])).origin if q[1] != "" else a + g.basis * Vector3(0, .17, .02)
		var d := e - a; var L := d.length(); var y := d / maxf(L, .01); var x := (Vector3.RIGHT if absf(y.x) < .9 else Vector3.FORWARD).cross(y).normalized(); var b := RigidBody3D.new(); b.mass = q[3]; b.collision_layer = 64; b.collision_mask = 1 | 4 | 16 | 64; b.linear_damp = .15; b.angular_damp = 2.2; b.continuous_cd = true
		var pm := PhysicsMaterial.new(); pm.friction = .85; pm.bounce = .02; b.physics_material_override = pm; var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = q[2]; s.height = maxf(L + q[2] * (.6 if q[1] != "" else .2), q[2] * 2.05); c.shape = s; b.add_child(c)
		add_child(b); b.global_transform = Transform3D(Basis(x, y, x.cross(y)), (a + e) / 2); b.linear_velocity = vel; rb[q[0]] = b; off[q[0]] = b.global_transform.affine_inverse() * g
	for q in P:
		if q[4] == "": continue
		var a: RigidBody3D = rb[q[4]]; var b: RigidBody3D = rb[q[0]]; var o := (sg * h.sk.get_bone_global_pose(Human.B.idx[q[0]])).origin
		if q[0].begins_with("larm") or q[0].begins_with("lleg"):
			var j := HingeJoint3D.new(); add_child(j); var ya := a.global_basis.y; var ax := h.global_basis.x * (1.0 if q[0].begins_with("lleg") else -1.0); ax = (ax - ya * ax.dot(ya)).normalized(); j.global_transform = Transform3D(Basis(ax, ya, ax.cross(ya)) * Basis(Vector3.UP, PI / 2), o); var cur := ya.signed_angle_to(b.global_basis.y, ax); j.node_a = a.get_path(); j.node_b = b.get_path(); j.set_flag(HingeJoint3D.FLAG_USE_LIMIT, true); j.set_param(HingeJoint3D.PARAM_LIMIT_LOWER, -maxf(.05, 2.3 - cur)); j.set_param(HingeJoint3D.PARAM_LIMIT_UPPER, maxf(.05, cur - .02))
		else:
			var j := ConeTwistJoint3D.new(); add_child(j); var yb := b.global_basis.y; j.global_transform = Transform3D(Basis(yb, b.global_basis.z, yb.cross(b.global_basis.z)).orthonormalized(), o); j.node_a = a.get_path(); j.node_b = b.get_path(); var sw: float = {"head": .7, "chest": .45}.get(q[0], 1.15); j.set_param(ConeTwistJoint3D.PARAM_SWING_SPAN, sw); j.set_param(ConeTwistJoint3D.PARAM_TWIST_SPAN, .5)
func _physics_process(dt: float) -> void:
	t += dt
	for k in rb: var b: RigidBody3D = rb[k]; if b.linear_velocity.length() > 14: b.linear_velocity = b.linear_velocity.limit_length(14)
func _process(_dt: float) -> void:
	if not is_instance_valid(h) or not h.ready_: return
	var sg := h.sk.global_transform.affine_inverse(); var gp := {}
	for i in h.sk.get_bone_count():
		var n: String = Human.B.bones[i]; var p := h.sk.get_bone_parent(i); var pg: Transform3D = gp.get(p, Transform3D()); var g: Transform3D
		if rb.has(n):
			var w: Transform3D = rb[n].get_global_transform_interpolated() * off[n]; g = sg * w; g.basis = g.basis.orthonormalized(); h.sk.set_bone_pose_rotation(i, (pg.basis.inverse() * g.basis).get_rotation_quaternion())
			if p < 0: h.sk.set_bone_pose_position(i, g.origin)
			else: g.origin = pg * h.sk.get_bone_pose_position(i)
		else: g = pg * h.sk.get_bone_pose(i)
		gp[i] = g
func pelvis() -> Vector3: return rb["hips"].global_position
func speed() -> float: return rb["chest"].linear_velocity.length()
## Richtung Kopf -> Fuesse auf dem Boden
func dir() -> Vector3: var d: Vector3 = rb["hips"].global_position - rb["head"].global_position; d.y = 0; return d.normalized() if d.length() > .05 else h.global_basis.z
func stop() -> void: h.snap(); h.ragdoll = false; queue_free()
