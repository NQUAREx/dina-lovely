extends CanvasLayer

const SHADOW_FIELDS := [
	["opacity", "Darkness", 0.0, .65, .01],
	["fade_start", "Fade start", -15.0, -1.0, .5],
	["fade_end", "Fade end", 0.0, 7.0, .5],
	["offset_x", "Offset right", 10.0, 18.0, .5],
	["offset_y", "Offset down", 12.0, 20.0, .5],
	["width", "Width", 6.0, 12.0, .5],
	["height", "Height", 7.0, 13.0, .5],
	["rounding", "Rounding", 1.0, 6.0, .5],
	["ripple_x", "Ripple X", 0.0, 2.0, .1],
	["ripple_y", "Ripple Y", 0.0, 2.0, .1],
	["red", "Tint R", 0.0, 1.0, .01],
	["green", "Tint G", 0.0, 1.0, .01],
	["blue", "Tint B", 0.0, 1.0, .01],
]

var game: Node
var panel: PanelContainer
var toggle: Button
var rooms: VBoxContainer
var shadows: VBoxContainer
var scroll: ScrollContainer
var output: TextEdit
var status: Label
var timer: Timer
var sliders: Dictionary = {}
var gestures: Dictionary = {}

func _ready() -> void:
	layer = 150
	toggle = Button.new()
	toggle.text = "Debug"
	toggle.position = Vector2(390, 246)
	toggle.size = Vector2(140, 48)
	add_child(toggle)
	toggle.pressed.connect(func(): set_menu_open(not panel.visible))

	panel = PanelContainer.new()
	panel.position = Vector2(38, 302)
	panel.size = Vector2(464, 560)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("282433")
	style.border_color = Color("ca9bae")
	style.set_border_width_all(3)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	var vertical := VBoxContainer.new()
	vertical.add_theme_constant_override("separation", 12)
	panel.add_child(vertical)
	var tabs := HBoxContainer.new()
	vertical.add_child(tabs)
	var rooms_tab := add_button(tabs, "Комнаты", show_rooms, 44)
	var shadows_tab := add_button(tabs, "Тени", show_shadows, 44)
	rooms_tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shadows_tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	rooms = VBoxContainer.new()
	rooms.add_theme_constant_override("separation", 8)
	vertical.add_child(rooms)
	for room in game.TITLES.size():
		add_button(rooms, game.tx(game.TITLES[room]), teleport.bind(room), 54)

	shadows = VBoxContainer.new()
	shadows.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vertical.add_child(shadows)
	build_shadows()
	show_rooms()
	set_menu_open(false)

func add_button(parent: Container, text: String, action: Callable, height: float) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = height
	button.pressed.connect(action)
	parent.add_child(button)
	return button

func show_rooms() -> void:
	rooms.show()
	shadows.hide()

func show_shadows() -> void:
	rooms.hide()
	shadows.show()

func teleport(room: int) -> void:
	if game.debug_travel(room):
		set_menu_open(false)

func set_menu_open(open: bool) -> void:
	panel.visible = open
	toggle.text = "Debug  ×" if open else "Debug"

func build_shadows() -> void:
	timer = Timer.new()
	timer.one_shot = true
	timer.wait_time = .2
	timer.timeout.connect(game.refresh_debug_hedge_shadow)
	add_child(timer)

	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	shadows.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for field in SHADOW_FIELDS:
		var row := HBoxContainer.new()
		list.add_child(row)
		var label := Label.new()
		label.text = field[1]
		label.custom_minimum_size = Vector2(135, 38)
		label.add_theme_font_size_override("font_size", 15)
		row.add_child(label)

		var slider := HSlider.new()
		slider.min_value = field[2]
		slider.max_value = field[3]
		slider.step = field[4]
		slider.value = game.hedge_shadow_settings[field[0]]
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.custom_minimum_size = Vector2(120, 38)
		row.add_child(slider)

		var number := Label.new()
		number.custom_minimum_size = Vector2(52, 38)
		number.add_theme_font_size_override("font_size", 15)
		number.text = str(slider.value)
		row.add_child(number)
		slider.value_changed.connect(func(value: float):
			number.text = str(value)
			game.hedge_shadow_settings[field[0]] = value
			timer.start()
		)
		sliders[field[0]] = slider

	var actions := HBoxContainer.new()
	shadows.add_child(actions)
	var copy := add_button(actions, "Copy settings", copy_settings, 44)
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var defaults: Dictionary = game.hedge_shadow_settings.duplicate()
	add_button(actions, "Reset", func():
		for key in defaults:
			sliders[key].value = defaults[key]
	, 44)

	status = Label.new()
	status.text = "Changes apply to the maze"
	status.add_theme_font_size_override("font_size", 14)
	shadows.add_child(status)
	output = TextEdit.new()
	output.custom_minimum_size.y = 58
	output.editable = false
	output.hide()
	shadows.add_child(output)

func copy_settings() -> void:
	var result := "Love in Bloom hedge shadow settings:\n" + JSON.stringify(game.hedge_shadow_settings, "  ")
	DisplayServer.clipboard_set(result)
	# iOS can refuse a clipboard write, so keep the text selectable.
	output.text = result
	output.show()
	output.select_all()
	status.text = "Settings ready: if not copied, select the text below"

# Capture debug touches before the game joystick. The scroll container would
# otherwise also claim the horizontal slider drags.
func handle_touch(event: InputEvent) -> bool:
	if event is InputEventScreenTouch:
		if event.pressed:
			return capture_touch(event.index, event.position)
		if gestures.has(event.index):
			var gesture: Dictionary = gestures[event.index]
			gestures.erase(event.index)
			var button := gesture.target as Button
			if is_instance_valid(button) and button.is_visible_in_tree() and button.get_global_rect().has_point(event.position):
				button.pressed.emit()
			return true
	elif event is InputEventScreenDrag and gestures.has(event.index):
		var gesture: Dictionary = gestures[event.index]
		if gesture.target is HSlider:
			set_slider_from_touch(gesture.target, event.position)
		elif gesture.target == scroll:
			scroll.scroll_vertical -= int(event.position.y - gesture.last.y)
		gesture.last = event.position
		return true
	return false

func capture_touch(index: int, pos: Vector2) -> bool:
	var target: Control
	if toggle.get_global_rect().has_point(pos):
		target = toggle
	elif panel.visible and panel.get_global_rect().has_point(pos):
		target = game.touch_button_at(panel, pos)
		if target == null and scroll.is_visible_in_tree() and scroll.get_global_rect().has_point(pos):
			target = scroll
			for slider in sliders.values():
				if slider.get_global_rect().intersection(scroll.get_global_rect()).has_point(pos):
					target = slider
					set_slider_from_touch(slider, pos)
					break
	else:
		return false

	gestures[index] = {"target": target, "last": pos}
	return true

func set_slider_from_touch(slider: HSlider, pos: Vector2) -> void:
	var rect := slider.get_global_rect()
	var fraction := clampf((pos.x - rect.position.x) / rect.size.x, 0.0, 1.0)
	slider.value = lerpf(slider.min_value, slider.max_value, fraction)
