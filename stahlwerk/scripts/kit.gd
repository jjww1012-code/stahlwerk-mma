class_name Kit
## Oberflaechen-Baukasten
const RED := Color(.86, .16, .13); const INK := Color(.055, .06, .068); const PAPER := Color(.93, .92, .89); const STEEL := Color(.16, .175, .195); const DIM := Color(.62, .63, .64); const GOLD := Color(.93, .72, .28)
static var th: Theme
static func box(c: Color, r := 3, pad := 10, bd := 0, bc := Color.WHITE) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.set_content_margin_all(pad); if bd: s.set_border_width_all(bd); s.border_color = bc
	return s
static var _fm := Mutex.new() # Schilder entstehen auch in Hintergrund-Threads
static var _fc := {}
static func font(w := 600, cond := true) -> SystemFont:
	var key := w * 2 + int(cond)
	_fm.lock()
	if not _fc.has(key): _fc[key] = _font(w, cond)
	var r: SystemFont = _fc[key]; _fm.unlock(); return r
static func _font(w: int, cond: bool) -> SystemFont:
	var f := SystemFont.new(); f.font_names = PackedStringArray(["Avenir Next Condensed", "Bahnschrift", "Roboto Condensed", "Arial Narrow", "Arial"] if cond else ["Avenir Next", "Segoe UI", "Roboto", "Arial"]); f.font_weight = w; f.antialiasing = TextServer.FONT_ANTIALIASING_LCD if false else TextServer.FONT_ANTIALIASING_GRAY; return f
static func theme() -> Theme:
	if th: return th
	th = Theme.new(); th.default_font = font(500, false); th.default_font_size = 17
	th.set_stylebox("normal", "Button", box(Color(1, 1, 1, .07), 3, 11)); th.set_stylebox("hover", "Button", box(Color(RED, .85), 3, 11)); th.set_stylebox("pressed", "Button", box(RED.darkened(.25), 3, 11)); th.set_stylebox("focus", "Button", box(Color(0, 0, 0, 0), 3, 11, 2, Color(RED, .9))); th.set_stylebox("disabled", "Button", box(Color(1, 1, 1, .025), 3, 11)); th.set_color("font_color", "Button", PAPER); th.set_color("font_disabled_color", "Button", Color(PAPER, .3)); th.set_color("font_color", "Label", PAPER)
	for t in ["LineEdit", "TextEdit"]: th.set_stylebox("normal", t, box(Color(0, 0, 0, .45), 3, 10, 1, Color(1, 1, 1, .15))); th.set_stylebox("focus", t, box(Color(0, 0, 0, .5), 3, 10, 2, RED)); th.set_color("font_color", t, PAPER)
	th.set_stylebox("panel", "PanelContainer", box(Color(INK, .93), 4, 18)); th.set_stylebox("slider", "HSlider", box(Color(1, 1, 1, .16), 2, 2)); th.set_stylebox("grabber_area", "HSlider", box(RED, 2, 2)); th.set_stylebox("grabber_area_highlight", "HSlider", box(RED.lightened(.15), 2, 2))
	th.set_stylebox("background", "ProgressBar", box(Color(0, 0, 0, .55), 2, 0)); th.set_stylebox("fill", "ProgressBar", box(RED, 2, 0)); th.set_constant("separation", "VBoxContainer", 7); th.set_constant("separation", "HBoxContainer", 8)
	return th
static func lab(s: String, sz := 17, c := PAPER, big := false) -> Label:
	var l := Label.new(); l.text = s; l.add_theme_font_size_override("font_size", sz); l.add_theme_color_override("font_color", c); if big: l.add_theme_font_override("font", font(700))
	return l
static func btn(s: String, f: Callable, sz := 18, al := HORIZONTAL_ALIGNMENT_LEFT) -> Button:
	var b := Button.new(); b.text = s; b.alignment = al; b.add_theme_font_size_override("font_size", sz); b.pressed.connect(func(): Sfx.ui(); f.call()); return b
static func bar(c: Color, w := 180, h := 10) -> ProgressBar:
	var p := ProgressBar.new(); p.show_percentage = false; p.custom_minimum_size = Vector2(w, h); p.add_theme_stylebox_override("fill", box(c, 2, 0)); p.value = 100; return p
static func slider(s: String, a: float, b: float, v: float, f: Callable, fmt := "") -> HBoxContainer:
	var h := HBoxContainer.new(); var l := lab(s, 15, Color(PAPER, .85)); l.custom_minimum_size.x = 165; h.add_child(l); var q := HSlider.new(); q.min_value = a; q.max_value = b; q.step = (b - a) / 100.0; q.value = v; q.size_flags_horizontal = Control.SIZE_EXPAND_FILL; q.size_flags_vertical = Control.SIZE_SHRINK_CENTER; q.custom_minimum_size.x = 130; h.add_child(q)
	if fmt != "": var n := lab(fmt % v, 15, DIM); n.custom_minimum_size.x = 58; h.add_child(n); q.value_changed.connect(func(x): n.text = fmt % x)
	q.value_changed.connect(f); return h
static func panel(w := 0.0, h := 0.0) -> PanelContainer:
	var p := PanelContainer.new(); p.theme = theme(); p.custom_minimum_size = Vector2(w, h); return p
static func scroll(h := 400.0) -> Array:
	var s := ScrollContainer.new(); s.custom_minimum_size.y = h; s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; s.size_flags_vertical = Control.SIZE_EXPAND_FILL; s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; var v := VBoxContainer.new(); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.add_child(v); return [s, v]
