class_name Npc extends StaticBody3D
## feste Figur mit Dialog
var hum: Human
var nm := ""
var talk: Callable
var home_yaw := 0.0
var clip := "idle"
var face := true
var _t := 0.0
static func make(p: Node3D, n: String, look: Dictionary, pos: Vector3, yaw: float, clip_ := "idle", f := Callable(), txt := "") -> Npc:
	var x := Npc.new(); x.nm = n; x.clip = clip_; x.talk = f; x.position = pos; x.rotation.y = yaw; x.home_yaw = yaw; x.collision_layer = 8; x.collision_mask = 0; var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = .27; s.height = 1.75; c.shape = s; c.position.y = .875; x.add_child(c)
	x.hum = Human.new(); x.add_child(x.hum); x.hum.setup(look, {"expr": f.is_valid()}); x.hum.play(clip_); x.hum._fist(.3)
	if f.is_valid(): x.set_meta("act", x._go); x.set_meta("txt", txt if txt != "" else "Mit %s reden" % n)
	p.add_child(x); x.add_to_group("npc"); return x
func _go() -> void: talk.call()
func _process(dt: float) -> void:
	_t -= dt; if _t > 0 or not is_instance_valid(G.player) or not hum.ready_: return
	_t = .05; var d := G.player.global_position - global_position; d.y = 0; var near := d.length() < 4.5 and face and clip in ["idle", "talk", "look"]; var w := atan2(d.x, d.z) if near else global_rotation.y - rotation.y + home_yaw
	var gy := lerp_angle(global_rotation.y, w, .10); global_rotation.y = gy; if near: hum.look = hum.look.lerp(Vector2(clampf(angle_difference(gy, atan2(d.x, d.z)), -.8, .8), 0), .2)
