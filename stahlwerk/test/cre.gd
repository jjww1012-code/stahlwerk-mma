extends CanvasLayer
func _ready() -> void:
	var out := OS.get_cmdline_user_args()[0]; var c := Creator.new(); add_child(c); c.start(Looks.cast("Oleg"), func(_a): pass, func(): pass); var i := 1
	for t in ["Körper", "Bart", "Tattoos"]:
		c._open(t); c.holder.rotation.y = .25; for k in 70: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(out + "_%d.jpg" % i, .88); i += 1
	c.queue_free(); c = Creator.new(); add_child(c); c.start(Looks.cast("Pedro"), func(_a): pass, func(): pass); c._open("Straße"); for k in 60: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out + "_4.jpg", .88); get_tree().quit()
