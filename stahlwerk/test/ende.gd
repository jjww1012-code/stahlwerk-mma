extends Node
func _ready() -> void:
	var m := G.main; await get_tree().process_frame; G.new_game(Looks.cast("Simon"), 9); G.S.hour = 11.0; await m._begin(false); G.ui.close(); await get_tree().create_timer(3).timeout
	Net.start_host(false, false); await get_tree().create_timer(1).timeout; print("ONLINE ", Net.on); G.S.money = 4711; G._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST); print("DARF NICHT KOMMEN")
