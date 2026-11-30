extends Node2D
## All coordinates are world pixels. Artwork is a shared nearest-filtered atlas.
var debug_mode := false
const HEDGE_LIFT := 16.0
# One soft upper-left light source for every cast and contact shadow.
const SHADOW_DIRECTION := Vector2(.62,.78)
const SHADOW_TINT := Color(.045,.055,.085,1.0)
const SHADOW_CAST_LAYERS := [Vector2(7.0,.065),Vector2(3.0,.075),Vector2(0.0,.085)]
const SHADOW_CONTACT_LAYERS := [Vector2(1.28,.045),Vector2(1.08,.045),Vector2(.88,.05),Vector2(.66,.055),Vector2(.42,.06)]
const SHADOW_CAST_KINDS := {"tree":true,"tree_apples":true,"crate":true,"column":true,"column_wreath":true,"heart_stand":true,"well":true,"bench":true,"cat_hut":true,"house":true,"pond":true,"lamp":true,"lamp_off":true,"candle":true,"candle_heart":true,"letter_box":true,"chest":true,"skull_stand":true,"swing":true,"secret_book":true,"arch":true,"stats_stone":true,"quest_bench":true,"quest_rock":true,"quest_pebble":true,"flashlight_pedestal":true,"stand_flashlight":true,"riddle_stone":true,"stone":true}
var hedge_shadow_settings := {"opacity":.31,"fade_start":-7.0,"fade_end":5.0,"offset_x":16.0,"offset_y":19.0,"width":10.0,"height":8.0,"rounding":4.0,"ripple_x":.45,"ripple_y":.45,"red":.84,"green":.78,"blue":.70}
var hedge_shadow_base:Image
var debug_overlay: CanvasLayer

# Constant lookup lists for per-frame checks (array literals are rebuilt on every evaluation).
const ROOMS_0_1 := [0,1]
const TREE_KINDS := ["tree","tree_apples"]
const FLOWER_KINDS := ["flowers","blueflowers"]
const ROOMS_1_2_4 := [1,2,4]
const HEDGE_TREE_KINDS := ["hedge_tree","hedge_tree_apples"]
const ROOMS_4_6 := [4,6]
const DIG_TOOL_KINDS := ["quest_axe","pickaxe","shovel"]
const LARGE_SPRITE_KINDS := ["house","pond"]
const CRATE_KINDS := ["crate","weapon_crate"]
const FINAL_TOOL_KINDS := ["axe","shears","drill"]
const TABLE_TOOL_SCALE := .65
const SEAT_KINDS := ["seat","swing"]
const FRUIT_KINDS := ["berries","tree_apples"]
const EMBEDDED_KINDS := ["berries","tree_apples","hedge_tree_apples","hedge_target"]
const LIFTED_DISPLAY_KINDS := ["accessory","cat_fish","riddle_stone"]
const QUEST_TOOL_KINDS := ["quest_axe","pickaxe"]
const FINAL_KIT_KINDS := ["axe","shears","drill","tool_table"]
const UNDRAWN_KINDS := ["hedge_target","tool_table","pet_cat"]
const GROUND_ONLY_KINDS := ["berries","dug"]
const ROOMS_5_6 := [5,6]
const GUNNER_TYPES := [5,6,7]
const SELF_SHADOWED_KINDS := ["flowers","blueflowers","quest_tree"]
const DOOR_KINDS := ["arch","doorway"]
const GLOW_KINDS := ["lamp","candle","candle_heart","heart_stand","note"]
const HAND_TOOL_KINDS := ["can","rake","fertilizer","shovel","flashlight","axe","shears","drill","quest_axe","pickaxe"]
const ROOMS_0_1_2 := [0,1,2]
const SIDES := [-1,1]
const FACES_0_4_5 := [0,4,5]
const ALL_TREE_KINDS := ["tree","tree_apples","hedge_tree","hedge_tree_apples"]
const WIDE_SHADOW_KINDS := ["house","pond","quest_rock","weapon_crate"]
const SMALL_SHADOW_KINDS := ["quest_axe","pickaxe","shovel","quest_pebble","gate_key","accessory"]
const FACES_HAND_BEHIND := [0,1,4,6]
const QUEST_TASKS := ["quest_chop","quest_mine"]
const FACES_1_3 := [1,3]
const NO_PICKUP_OUTLINE_KINDS := ["doorway","arch"]
const HedgeField := preload("res://scripts/hedge_field.gd")
const TILE := 48.0
const MAZE_GATE_COLUMN := 15
const MAZE_HUT_OFFSET := Vector2i(3,-4)
const LARGE_ROOM_ROWS := 25
const GARDEN_BEDS := 12
const FLOWER_STAGE_FULL := 3
const SPROUT_DRY_TIME := 9.0
const FLOWER_GROWTH_SECONDS := [9.6, 12.0, 14.4]
const GROUND_DEPTH := .58
const ACCESSORIES := ["black_dress","dark_scarf","wreath","veil","crown","rose_scarf","peach_dress","heart_tiara","pink_watch","white_scarf","white_dress","daisy_wreath","silver_crown","rose_wreath","lavender_dress","white_veil","gold_brocade","gold_mantle","gold_veil","emerald_diadem","gold_beads"]
const ACCESSORY_SLOTS := {"black_dress":"dress","dark_scarf":"scarf","wreath":"head","crown":"head","heart_tiara":"head","daisy_wreath":"head","silver_crown":"head","rose_wreath":"head","veil":"face","white_veil":"face","rose_scarf":"scarf","white_scarf":"scarf","peach_dress":"dress","white_dress":"dress","lavender_dress":"dress","pink_watch":"wrist","gold_brocade":"dress","gold_mantle":"scarf","gold_veil":"face","emerald_diadem":"head","gold_beads":"neck"}
const ROOM_ACCESSORIES := [["wreath","pink_watch"],["veil","white_scarf"],["crown","white_dress"],["rose_scarf","daisy_wreath"],["peach_dress","silver_crown"],["rose_wreath","lavender_dress"],["heart_tiara","white_veil","gold_brocade","gold_mantle","gold_veil","emerald_diadem","gold_beads"]]
const OUTFIT_ORDER := ["black_dress","peach_dress","white_dress","lavender_dress","gold_brocade","dark_scarf","rose_scarf","white_scarf","gold_mantle","veil","white_veil","gold_veil","gold_beads","wreath","crown","heart_tiara","daisy_wreath","silver_crown","rose_wreath","emerald_diadem","pink_watch"]
var beam_traps:=preload("res://scripts/beam_traps.gd").new(self)
var beam_pond:=preload("res://scripts/beam_pond.gd").new(self)
var beam_crusher:=preload("res://scripts/beam_crusher.gd").new(self)
var royal_cloth:=preload("res://scripts/royal_cloth.gd").new()
const HALL_SEAM := 0.0
var drawing_neighbor := false
var reply_deposit_active := false
var reply_deposit_progress := -1.0
var reply_slot := Vector2.ZERO
var reply_hand_start := Vector2.ZERO
const ROOM_FIELDS := ["pending_spawns","prepared_wave","arena_barrier_lift","poison_zones","grid","wall_shadow_rows","objects","enemies","shots","particles","skulls","damage_numbers","path_texture","path_ground","path_pads","hedge_trees","grass_details","path_targets","path_navigation","footprints","stride_distance","left_foot","hedge_field","berry_cells","paths","skull_clock","grass_texture","health","invincible","wave","wave_timer","combat_done","puzzle","chest_open","magazine","reload_time","rpg_reload","attack_cd","attack_flash","player"]
var room_cache:Dictionary={}
var room_cache_seed := -1
var web_building_rooms := false
var build_deadline_usec := 0
const WEB_BUILD_SLICE_USEC := 8000
var room_build_count := 0
var interaction_clock:=0.0
var arena_save:=preload("res://scripts/arena_checkpoint.gd").new(self)
var web_save_callback:JavaScriptObject
const stats:=preload("res://scripts/journey_stats.gd")
var torch:=preload("res://scripts/flashlight_state.gd").new(self)
var companion:=preload("res://scripts/cat_companion.gd").new(self)
var weapon_crates:=preload("res://scripts/weapon_crates.gd").new(self)
var scene_fx:=preload("res://scripts/scene_fx.gd").new(self)
var boundary_backdrop:=preload("res://scripts/boundary_backdrop.gd").new(self)
var gate_junctions:=preload("res://scripts/gate_junctions.gd").new(self)
var dig_quest := preload("res://scripts/dig_quest.gd").new(self)
var note_flowers := preload("res://scripts/note_flowers.gd").new(self)
var world_tools := preload("res://scripts/world_tools.gd").new(self)
var garden_quest := preload("res://scripts/garden_quest.gd").new(self)
var garden_lawn := preload("res://scripts/garden_lawn.gd").new()
const SPEED := 150.0
const BEAM_HAZARD_RATE := .85
const SAVE_PATH := "user://garden_save_v1.json"
const TITLES := ["room_maze", "room_darkness", "room_obstacles", "room_digging", "room_combat", "room_garden", "room_final"]
const REQUIRED := ["dawn", "flower", "star"]
const CREAM := Color("f5e3cf")
const PINK := Color("e5a6bd")
const INK := Color("45394f")
var hedge_tree_textures:Dictionary={"hedge_tree":preload("res://assets/hedge_tree.png"),"hedge_tree_apples":preload("res://assets/hedge_tree_apples.png")}
var hedge_material: Texture2D = preload("res://assets/hedge_material.png")
var rpg_textures:Dictionary={"loaded":preload("res://assets/rpg_loaded.png"),"empty":preload("res://assets/rpg_empty.png")}
var tool_table_texture:Texture2D=preload("res://assets/tool_table.png")
var atlas: Texture2D = preload("res://assets/atlas.png")
var romance_ground: Texture2D = preload("res://assets/ground_romance.png")
var grass_clumps:Texture2D=preload("res://assets/grass_clumps.png")
var grass_variants:Texture2D=preload("res://assets/grass_variants.png")
var stone_peek:Texture2D=preload("res://assets/stone_peek.png")
var ground: Texture2D = preload("res://assets/ground.png")
var glow: Texture2D = preload("res://assets/glow.png")
var hand_grips:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://assets/hand_grips.json"))
var body_font: Font = preload("res://assets/body.ttf")
var label_atlas_pixels:Image
var garden_sprite_masks:Dictionary={}
var label_sprite_bounds:Dictionary={}
var title_font: Font = preload("res://assets/title.ttf")
var outlines: Dictionary = {}
var sprites: Dictionary
var content: Dictionary
var save_data: Dictionary
var fog: ColorRect
var skulls: Array[Dictionary] = []
var damage_numbers: Array[Dictionary] = []
var room_remains: Dictionary = {}
var rocket_audio:=preload("res://scripts/rocket_audio.gd").new(self)
var rocket_voice: AudioStreamPlayer
var path_texture: Texture2D
var path_ground: Image
var path_pads: Array[Dictionary] = []
var hedge_trees: Dictionary = {}
var rpg_windup := -1.0
var rpg_aim := Vector2.RIGHT
var grass_details: Array[Dictionary] = []
var path_targets: Array[Dictionary] = []
var path_navigation: AStarGrid2D
var footprints: Array[Dictionary] = []
var stride_distance := 0.0
var left_foot := false
var hedge_field: RefCounted
var berry_cells: Dictionary = {}
var paths: Array = []
var skull_clock := 2.0
var held_item := ""
var magazine := 30
var reload_time := 0.0
var rpg_reload := 0.0
const RPG_RELOAD := 3.24
var grass_texture: Texture2D
var generating_paths := false
var resting := ""
var rest_anchor := Vector2.ZERO
var weapon := ""
var shots: Array[Dictionary] = []
var plants: Dictionary = {}
var fertilized: Array = []
var has_fertilizer := false
var task_time := 0.0
var task_duration := 1.0
var task_return_direction := 2
var task_return_facing := Vector2.DOWN
var task_return_aim := Vector2.RIGHT
var walk_facing := Vector2.DOWN
var food_hearts_left := 0
var food_heart_clock := .13
var task_kind := ""
var task_target := Vector2.ZERO
var transition := false
var touch_scrolls: Dictionary = {}
var scroll_starts: Dictionary = {}
var level := 0
var grid: Array[String] = []
var objects: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var particles: Array[Dictionary] = []
var player := Vector2.ZERO
var camera := Vector2.ZERO
var direction := 2
var moving := false
var time := 0.0
var health := 8.0
var invincible := 0.0
var attack_cd := 0.0
var attack_flash := 0.0
var aim := Vector2.RIGHT
var wave := 0
var pending_spawns:Array[Dictionary]=[]
var prepared_wave:=0
var arena_barrier_lift:=0.0
var wave_timer := 2.0
var combat_done := false
var garden_can := false
var water := 0
var watered: Array = []
var puzzle: Array[String] = []
var chest_open := false
var playing := false
var paused := true
var touch_mode := false
var last_ui_pointer_position := Vector2(-10000,-10000)
var last_ui_pointer_time := -10000
var touch_buttons: Dictionary = {}
var joy_active := false
var joy_id := 0
var joy_origin := Vector2.ZERO
var joy_vector := Vector2.ZERO
var attack_held := false
var drill_touch_id := -1
var neighbor_return_gate := false
var ui_hearts:Control
var ui: CanvasLayer
var root: Control
var hud: Control
var modal: Control
var rotate_overlay: Control
var objective: Label
var enemy_wave_bar: Control
var enemy_count_progress: ProgressBar
var enemy_count_label: Label
var garden_need_art: Dictionary = {}
var hint: Label
var drop_button:Button
var eat_basket_button:Button
var action_button: Button
var attack_button: Button
var switch_button: Button
var toast: Label
var toast_time := 0.0
var nearest := -1
var audio_pool: Array[AudioStreamPlayer] = []
var audio_cursor := 0
var step_clock := 0.0
var foliage_voice: AudioStreamPlayer
var foliage_gain:=0.0
var foliage_motion:=0.0
var leaf_bits := preload("res://assets/leaf_bits.png")
var flashlight_noise := FastNoiseLite.new()
var flashlight_motion := 0.0
var leaf_debris := preload("res://scripts/leaf_debris.gd")
var vegetation_fx_anchor := Vector2.INF
var vegetation_fx_spacing := 38.0
var vegetation_fx_cooldown := 0.0
var vegetation_was_touched := false
var gate_creak_delay := -1.0
var poison_zones:Array[Dictionary]=[]
var rune_stones:=preload("res://scripts/riddle_stones.gd").new(self)
var battle:=preload("res://scripts/battle_director.gd").new(self)
var rifle_kick := 0.0
var rifle_kick_dir := Vector2.ZERO
var shake := 0.0
var shake_offset := Vector2.ZERO
var ambience_clock := 3.0
var sound: AudioStreamPlayer
var sound_on := true
var session_prepared := false
const HIDDEN_REACH := 56.0

func tx(key: String) -> String:
	return str(content.get("ui",{}).get(key,{}).get("text",""))

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	label_atlas_pixels=atlas.get_image()
	sprites = JSON.parse_string(FileAccess.get_file_as_string("res://assets/atlas.json"))
	if not OS.has_feature("web"):content = JSON.parse_string(FileAccess.get_file_as_string("res://content/letters.json"))
	if OS.has_feature("web"):
		debug_mode = bool(JavaScriptBridge.eval("new URLSearchParams(window.location.search).has('debug')"))
		var live = JavaScriptBridge.eval("JSON.stringify(window.gardenContent || null)")
		if live is String:
			var parsed = JSON.parse_string(live)
			if parsed is Dictionary and parsed.get("letters") is Array: content = parsed
	load_save()
	flashlight_noise.seed=int(save_data.seed)^0x464c4153
	flashlight_noise.frequency=1.0
	ensure_riddle()
	held_item = save_data.get("held_item","")
	body_font.fallbacks = [preload("res://assets/symbols.ttf")]
	title_font.fallbacks = [preload("res://assets/symbols.ttf")]
	setup_audio()
	setup_fog()
	var pillar_overlay:=Node2D.new()
	pillar_overlay.set_script(preload("res://scripts/pillar_overlay.gd"))
	add_child(pillar_overlay)
	setup_ui()
	var target := clampi(int(save_data.level),0,6) if save_data.started else 0
	if OS.has_feature("web"):await prepare_rooms_web(target, false)
	else:prepare_room_cache(target)
	arena_save.restore_hands();companion.restore();session_prepared=true
	camera = camera_target()
	sync_room_theme()
	touch_mode = true
	show_menu()
	if debug_mode:
		debug_overlay = load("res://scripts/debug_menu.gd").new()
		debug_overlay.game = self
		add_child(debug_overlay)
	get_viewport().size_changed.connect(layout_ui)
	layout_ui()
	if OS.has_feature("web"):
		# The room build suspended rendering. Keep the loading screen until
		# the canvas has drawn the menu with rendering enabled again.
		await RenderingServer.frame_post_draw
		web_save_callback=JavaScriptBridge.create_callback(func(_args):
			if playing:persist())
		JavaScriptBridge.get_interface("window").gardenSaveNow=web_save_callback
		JavaScriptBridge.eval("window.gardenHideLoading && window.gardenHideLoading()")

func default_save() -> Dictionary:
	return {"garden_chores":{},"garden_growth_version":2,"dig_quest":{},"flower_notes":[],"world_kit":[],"weapon_crates_opened":[],"arena_medkit_claimed":false,"arena_checkpoint":{},"flashlight_location":{},"stats":stats.DEFAULTS.duplicate(),"cat_tamed":false,"cat_fish":false,"cat_room":-1,"cat_position":[],"world_edits":{},"world_tool_locations":{},"bed_serial":0,"house_open":false,"skull_taken":false,"skull_inserted":false,"reply_sent":false,"gate_keys":[],"gate_key_drops":{},"loose_accessories":[],"accessory_drop_version":1,"accessories":["black_dress","dark_scarf"],"wearing":["black_dress","dark_scarf"],"open_gates":[],"riddle_stones":[],"riddle_inserted":[],"riddle_stone_order":[],"riddle_stone_positions":{},"riddle_stone_exposed":false,"riddle_order":[],"riddle_clues":[],"riddle_letters":[],"riddle_input":[],"held_item":"","tool_positions":{},"cleaned":[],"rake":false,"eaten":[],"seed":randi(),"loose_weapons":[],"buried_exposed":false,"plants":{},"fertilized":[],"has_fertilizer":false,"weapon":"","weapons_taken":[],"dig_target":[],"flashlight":false,"shovel":false,"dug":[],"version":2,"level":0,"completed_levels":[],"letters":[],"secrets":[],"finished":false,"garden_can":false,"water":0,"watered":[],"sound":true,"started":false}

func load_save() -> void:
	save_data = default_save()
	var legacy_accessories:=false
	if FileAccess.file_exists(SAVE_PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if parsed is Dictionary and int(parsed.get("version", 0)) in [1,2]:
			for key in save_data:
				if parsed.has(key) and typeof(parsed[key]) == typeof(save_data[key]):
					save_data[key] = parsed[key]
			legacy_accessories=not parsed.has("accessory_drop_version")
			# JSON numbers decode as floats.
			var old_level := int(parsed.get("level",0))
			if int(parsed.get("version",1))==1:
				old_level = old_level+3 if old_level>0 else 0
				save_data.completed_levels = save_data.completed_levels.map(func(v): return int(v)+3 if int(v)>0 else 0)
			if int(parsed.get("garden_growth_version",1))<2:
				for plant in save_data.plants.values():
					if int(plant.get("stage",0))>=2:
						plant.stage=FLOWER_STAGE_FULL
						plant.remaining=0.0
					elif float(plant.get("remaining",0.0))>0.0:
						plant.remaining=minf(float(plant.remaining),FLOWER_GROWTH_SECONDS[int(plant.stage)])
				save_data.garden_growth_version=2
			save_data.version = 2
			save_data.level = clampi(old_level,0,6)
			save_data.seed = int(parsed.get("seed",save_data.seed))
			save_data.bed_serial=int(parsed.get("bed_serial",0))
			save_data.cat_room=int(parsed.get("cat_room",-1))
			if not parsed.has("stats"):
				for eaten in save_data.eaten:
					stats.add(self,"berries" if str(eaten).begins_with("berry_") else "apples")
			save_data.water = clampi(int(parsed.get("water", 0)), 0, 6)
			if not parsed.has("weapons_taken") and not str(save_data.weapon).is_empty(): save_data.weapons_taken.append(save_data.weapon)
	# JSON numeric array entries must use the same integer type as runtime room IDs.
	for key in ["open_gates","gate_keys","completed_levels"]:
		save_data[key]=save_data[key].map(func(v):return int(v))
	for room in save_data.completed_levels:
		if room<6 and room not in save_data.open_gates:save_data.open_gates.append(room)
	for room in range(int(save_data.level)):
		if room not in save_data.open_gates:save_data.open_gates.append(room)
	stats.repair(self)
	arena_save.sanitize_dead_save()
	repair_accessory_save(legacy_accessories)
	sound_on = save_data.sound

# Frequent background writes (each drill excavation, ...) are merged: at most
# one write per PERSIST_COALESCE_SEC, and never more than that stale.
const PERSIST_COALESCE_SEC := .75
var persist_pending:=false
var last_saved_text:=""
var persist_soon_at:=0.0
func persist_soon() -> void:
	if not persist_pending:
		persist_pending=true
		persist_soon_at=time+PERSIST_COALESCE_SEC

func persist() -> void:
	companion.save()
	arena_save.capture()
	save_data.erase("music")
	save_data.plants = plants
	save_data.fertilized = fertilized
	save_data.has_fertilizer = has_fertilizer
	save_data.weapon = weapon
	save_data.sound = sound_on
	save_data.held_item = held_item
	if level==6:save_data.riddle_input=puzzle.duplicate()
	persist_pending=false
	# An inspection session may use the saved world as a starting point.
	if debug_mode:return
	# Compact JSON: the save is rewritten on every checkpoint, and an
	# indented dump of the whole state took several ms per write.
	var text:=JSON.stringify(save_data)
	# Periodic autosaves (cat every 8 s, arena every 5 s) usually find nothing
	# new: skip the file write and the browser storage sync it triggers.
	if text==last_saved_text and FileAccess.file_exists(SAVE_PATH):return
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(text)
		file.flush()
		last_saved_text=text
	else:
		if is_instance_valid(toast): notify(tx("storage_unavailable"))

func setup_audio() -> void:
	rocket_voice=AudioStreamPlayer.new();rocket_voice.volume_db=-10
	var flight := preload("res://assets/rpg_flight.wav").duplicate() as AudioStreamWAV
	flight.loop_mode=AudioStreamWAV.LOOP_FORWARD;flight.loop_begin=0;flight.loop_end=int(flight.get_length()*flight.mix_rate)
	rocket_voice.stream=flight
	if OS.has_feature("web"):rocket_voice.playback_type=AudioServer.PLAYBACK_TYPE_SAMPLE
	add_child(rocket_voice)
	rocket_audio.setup()
	foliage_voice = AudioStreamPlayer.new()
	var leaves:=preload("res://assets/rustle.wav").duplicate() as AudioStreamWAV
	leaves.loop_mode=AudioStreamWAV.LOOP_FORWARD;leaves.loop_begin=0;leaves.loop_end=int(leaves.get_length()*leaves.mix_rate)
	foliage_voice.stream=leaves
	foliage_voice.volume_db = -80
	if OS.has_feature("web"):foliage_voice.playback_type=AudioServer.PLAYBACK_TYPE_SAMPLE
	add_child(foliage_voice)
	for i in range(10):
		var voice := AudioStreamPlayer.new()
		voice.volume_db = -12
		if OS.has_feature("web"):voice.playback_type=AudioServer.PLAYBACK_TYPE_SAMPLE
		add_child(voice)
		audio_pool.append(voice)

func sfx(name: String = "chime") -> void:
	if name in ["rpg_launch","rpg_explosion"]:
		rocket_audio.event(name, player)
		return
	if not sound_on or DisplayServer.get_name()=="headless": return
	var voice := audio_pool[audio_cursor % audio_pool.size()]
	audio_cursor += 1
	var sample_name := name
	if name in ["step_grass","step_stone","attack"]: sample_name += ["","_2","_3"][randi()%3]
	voice.stream = preload("res://scripts/audio_bank.gd").STREAMS.get(sample_name)
	voice.volume_db = {"shears":-3,"shovel_break":-10,"chop_wood":-10,"axe":-10,"pick_stone":-12,"craft_bench":-12,"dig":-18,"punch_swing":-20,"punch_hit":-17,"sword_swing":-19,"birds":-29,"crickets":-28,"gate_open":-11,"gate_unlock":-13,"rustle":-12,"step_grass":-21,"step_stone":-21,"ambient":-32,"water":-14,"fill":-14,"ui":-23,"explosion":-11,"rpg_launch":-10,"rpg_explosion":-8,"rpg_load":-22,"rifle":-13,"pistol":-10}.get(name,-15)
	voice.pitch_scale = randf_range(.98,1.02) if name in ["rifle","water","fill"] else randf_range(.94,1.06)
	voice.play()

func haptic(duration: int = 18) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.gardenHaptic && window.gardenHaptic(" + str(duration) + ")")

func panel_style(color: Color, border: Color = Color("a07890"), radius: int = 12) -> StyleBoxTexture:
	var state:="paper" if color.r>.8 else "panel" if color.r<.23 else "normal"
	if border==PINK:state="hover"
	if border==CREAM:state="pressed"
	var style:=StyleBoxTexture.new()
	style.texture=load("res://assets/ui/frame_"+state+".png")
	style.set_texture_margin(SIDE_LEFT,12)
	style.set_texture_margin(SIDE_RIGHT,12)
	style.set_texture_margin(SIDE_TOP,12)
	style.set_texture_margin(SIDE_BOTTOM,12)
	style.content_margin_left=16
	style.content_margin_right=16
	style.content_margin_top=8
	style.content_margin_bottom=8
	return style

func decorate_panel(panel:Control)->void:
	# A Node2D keeps decoration out of Container minimum-size calculations.
	var decoration:=Node2D.new()
	panel.add_child(decoration)
	panel.move_child(decoration,0)
	if not panel is Button:
		var wallpaper:=Control.new()
		wallpaper.set_script(preload("res://scripts/ui_wallpaper.gd"))
		wallpaper.panel=panel
		decoration.add_child(wallpaper)
	var pattern:=Control.new()
	pattern.set_script(preload("res://scripts/ui_pattern.gd"))
	pattern.panel=panel
	decoration.add_child(pattern)

func label(text: String, size: int, color: Color = CREAM, fancy: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", title_font if fancy else body_font)
	l.add_theme_font_size_override("font_size", maxi(14, roundi(size * 1.1)))
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func button(text: String, callback: Callable, width: float = 250) -> Button:
	var b := Button.new()
	b.text = text
	if not text.is_empty():decorate_panel(b)
	b.custom_minimum_size = Vector2(minf(width, 420), 76)
	b.add_theme_font_override("font", title_font)
	b.add_theme_font_size_override("font_size", 30)
	b.clip_text = true
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.add_theme_color_override("font_color", CREAM)
	b.add_theme_stylebox_override("normal", panel_style(Color("51445f")))
	b.add_theme_stylebox_override("hover", panel_style(Color("70536e"), PINK))
	b.add_theme_stylebox_override("pressed", panel_style(Color("97677d"), CREAM))
	var disabled_style:=panel_style(Color("51445f"))
	disabled_style.texture=preload("res://assets/ui/frame_disabled.png")
	b.add_theme_stylebox_override("disabled",disabled_style)
	b.add_theme_color_override("font_disabled_color",Color("9c859b"))
	b.add_theme_color_override("font_hover_color",Color("fff0d4"))
	var focus_style:=StyleBoxFlat.new()
	focus_style.bg_color=Color.TRANSPARENT
	focus_style.border_color=Color("f5d5a6")
	focus_style.set_border_width_all(2)
	focus_style.set_corner_radius_all(4)
	b.add_theme_stylebox_override("focus",focus_style)
	if text.is_empty():
		for state in ["normal","hover","pressed","disabled","focus"]:
			var empty:=StyleBoxEmpty.new()
			empty.content_margin_left=16
			empty.content_margin_right=16
			empty.content_margin_top=8
			empty.content_margin_bottom=8
			b.add_theme_stylebox_override(state,empty)
	b.resized.connect(fit_button_text.bind(b))
	b.pressed.connect(ui_button_hearts.bind(b))
	b.pressed.connect(callback)
	return b

const ACTION_ICON_GROUPS := {
	"dig":["dig_action","digging_progress","pickup_shovel"],
	"axe":["chop_tree","pickup_axe"],"pickaxe":["mine_rock"],
	"craft":["craft_shovel","craft_pickaxe"],"repair":["repair_shovel"],
	"water":["water_action","pickup_can"],"fill":["fill_water"],
	"rake":["clean_bed","uproot_flower","pickup_rake"],
	"fertilizer":["fertilize_bed","pickup_fertilizer"],"grow":["plant_growing"],
	"seed":["new_bed_action"],"shears":["snip_plant","pickup_shears"],
	"drill":["drill_action","pickup_drill"],"letter":["read_letter"],
	"book":["read_book"],"stats":["read_statistics"],
	"key":["pickup_gate_key","gate_key_action"],"gate":["open_gate","open_house_door"],
	"chest":["open_chest"],"rune":["pickup_rune","press_rune","insert_rune"],
	"reset":["puzzle_reset_action"],"wear":["wear_accessory"],
	"sit":["sit_action"],"stand":["stand_action"],"swing":["swing_action"],
	"apple":["eat_apple"],"berries":["eat_berries"],"fish":["take_fish"],
	"feed":["feed_cat"],"cat":["meet_cat"],"pet":["pet_cat_action"],
	"skull":["take_skull"],"insert_skull":["insert_skull"],"write":["write_reply"],
	"medkit":["use_medkit"],"material":["pickup_material"],"flashlight":["pickup_flashlight"]}

var action_icon_cache:Dictionary={}
var action_icon_text:=""
var action_icon_styled:=false
func update_action_icon()->void:
	# Theme overrides re-layout the button every time they are set, even to the
	# same value; update_hud runs this every 70 ms, so apply them once.
	if not action_icon_styled:
		action_icon_styled=true
		action_button.expand_icon=true
		action_button.add_theme_constant_override("icon_max_width",32)
		action_button.add_theme_constant_override("h_separation",6)
	var pickup:=""
	if nearest>=0 and nearest<objects.size():
		var obj:Dictionary=objects[nearest]
		if level==5 and garden_quest.tree_needs_trim(obj):
			action_button.icon=garden_quest.icon("shears")
			action_icon_text=""
			return
		if level==5 and obj.kind in garden_quest.KINDS and action_button.text!=tx("new_bed_action"):
			action_button.icon=garden_quest.icon(garden_quest.icon_needed(obj))
			action_icon_text=""
			return
		if obj.kind in ["quest_pebble","quest_rock_fragments","quest_branch"]:pickup=str(obj.kind)+str(obj.get("stone_variant",0)) if obj.kind=="quest_pebble" else str(obj.kind)
		if obj.kind in ["axe","quest_axe","pickaxe","shovel","can","rake","fertilizer","flashlight","shears","drill"]:pickup="axe" if obj.kind=="quest_axe" else str(obj.kind)
	if not pickup.is_empty():
		var cache_key:="tool:"+pickup
		if not action_icon_cache.has(cache_key):
			var id:int=sprites[pickup]
			var source:=Rect2i(id%16*32,id/16*48,32,48)
			var used:=label_atlas_pixels.get_region(source).get_used_rect()
			var icon:=AtlasTexture.new();icon.atlas=atlas;icon.region=Rect2(Vector2(source.position+used.position),Vector2(used.size))
			action_icon_cache[cache_key]=icon
		action_button.icon=action_icon_cache[cache_key];action_icon_text=""
		return
	if action_button.text==action_icon_text and action_button.icon!=null:return
	action_icon_text=action_button.text
	var name:="take"
	for icon_name in ACTION_ICON_GROUPS:
		for key in ACTION_ICON_GROUPS[icon_name]:
			if content.ui.has(key) and action_button.text==tx(key):name=icon_name;break
	if not action_icon_cache.has(name):action_icon_cache[name]=load("res://assets/ui/action_"+name+".png")
	action_button.icon=action_icon_cache[name]

func ui_button_hearts(control:Button)->void:
	if control==action_button or not is_instance_valid(ui_hearts):return
	var point:=control.get_global_rect().get_center()
	if Time.get_ticks_msec()-last_ui_pointer_time<1500 and control.get_global_rect().has_point(last_ui_pointer_position):
		point=last_ui_pointer_position
	ui_hearts.emit_at(point)

func fit_button_text(control: Button) -> void:
	var available_width := maxf(1, control.size.x - control.get_theme_stylebox("normal").get_minimum_size().x - 4)
	if control.icon!=null:available_width-=40
	var font_size := 30
	while font_size > 16 and control.get_theme_font("font").get_string_size(control.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > available_width:
		font_size -= 1
	control.add_theme_font_size_override("font_size", font_size)

func setup_ui() -> void:
	var effect_layer:=CanvasLayer.new();effect_layer.layer=80;add_child(effect_layer)
	ui_hearts=Control.new();ui_hearts.set_script(preload("res://scripts/ui_hearts.gd"));effect_layer.add_child(ui_hearts)
	ui = CanvasLayer.new()
	ui.layer = 2
	add_child(ui)
	root = Control.new()
	root.theme = Theme.new()
	root.theme.default_font = body_font
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(root)
	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hud)
	var top := Panel.new()
	top.position = Vector2(16, 36)
	top.size = Vector2(508, 100)
	top.add_theme_stylebox_override("panel", panel_style(Color(0.12,0.14,0.22,0.92)))
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(top)
	decorate_panel(top)
	objective = label("", 28)
	objective.add_theme_font_override("font", title_font)
	objective.autowrap_mode = TextServer.AUTOWRAP_OFF
	objective.clip_text = true
	objective.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	objective.position = Vector2(48, 36)
	objective.size = Vector2(358, 100)
	objective.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hud.add_child(objective)
	setup_enemy_progress()
	var menu_button := button("", show_menu, 68)
	menu_button.tooltip_text=tx("menu_action")
	menu_button.icon=preload("res://assets/pause_icon.png")
	menu_button.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
	menu_button.expand_icon=true
	menu_button.add_theme_constant_override("icon_max_width",40)
	menu_button.custom_minimum_size=Vector2(68,68)
	menu_button.size=Vector2(68,68)
	menu_button.name = "MenuButton"
	hud.add_child(menu_button)
	hint = label("", 15)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.add_child(hint)
	action_button = button(tx("read_letter"), interact, 248)
	action_button.autowrap_mode=TextServer.AUTOWRAP_OFF
	action_button.button_down.connect(func():
		if held_item=="drill" and nearest<0:world_tools.start_drill())
	action_button.button_up.connect(world_tools.stop_drill)
	hud.add_child(action_button)
	attack_button = button(tx("attack_action"), func(): attack(), 120)
	attack_button.icon=preload("res://assets/ui/action_attack.png")
	attack_button.expand_icon=true
	attack_button.add_theme_constant_override("icon_max_width",32)
	attack_button.button_down.connect(func(): attack_held = true)
	attack_button.button_up.connect(func(): attack_held = false)
	hud.add_child(attack_button)
	switch_button = button("",world_tools.cycle,56)
	switch_button.tooltip_text=tx("cycle_tools_action")
	switch_button.icon=preload("res://assets/cycle_tools_icon.png")
	switch_button.expand_icon=true
	switch_button.add_theme_constant_override("icon_max_width",36)
	switch_button.custom_minimum_size=Vector2(80,80)
	drop_button=button("",drop_current_item,56)
	drop_button.tooltip_text=tx("drop_item_action")
	var drop_icon:=AtlasTexture.new()
	drop_icon.atlas=preload("res://assets/drop_item_icon.png")
	drop_icon.region=Rect2(5,4,15,19)
	drop_button.icon=drop_icon
	drop_button.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
	drop_button.vertical_icon_alignment=VERTICAL_ALIGNMENT_CENTER
	drop_button.expand_icon=true
	drop_button.add_theme_constant_override("icon_max_width",36)
	drop_button.custom_minimum_size=Vector2(80,80)
	eat_basket_button=button("",garden_quest.eat_basket,80)
	eat_basket_button.tooltip_text=tx("eat_berries")
	eat_basket_button.icon=preload("res://assets/ui/action_berries.png")
	eat_basket_button.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
	eat_basket_button.expand_icon=true
	eat_basket_button.add_theme_constant_override("icon_max_width",36)
	eat_basket_button.custom_minimum_size=Vector2(80,80)
	eat_basket_button.hide()
	for state in ["normal","hover","pressed","disabled"]:
		var frame:=panel_style(Color("51445f"),PINK if state=="hover" else CREAM if state=="pressed" else Color("a07890"))
		if state=="disabled":frame.texture=preload("res://assets/ui/frame_disabled.png")
		drop_button.add_theme_stylebox_override(state,frame)
		switch_button.add_theme_stylebox_override(state,frame)
		eat_basket_button.add_theme_stylebox_override(state,frame)
	hud.add_child(drop_button)
	hud.add_child(switch_button)
	hud.add_child(eat_basket_button)
	var stick := Control.new()
	stick.set_script(preload("res://scripts/touch_stick.gd"))
	stick.game = self
	stick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stick.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.add_child(stick)
	toast = label("", 23, Color("ffe6b3"))
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.add_theme_color_override("font_outline_color", Color("201c30"))
	toast.add_theme_constant_override("outline_size", 3)
	root.add_child(toast)
	rotate_overlay = Control.new()
	rotate_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(rotate_overlay)
	var bg := ColorRect.new()
	bg.color = Color("242538")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rotate_overlay.add_child(bg)
	var tip := label(tx("portrait_hint"), 24, CREAM, true)
	tip.name = "OrientationMessage"
	tip.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	tip.position = Vector2(-220,-125)
	tip.size = Vector2(440,250)
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotate_overlay.add_child(tip)
	rotate_overlay.z_index = 100

func setup_enemy_progress() -> void:
	enemy_wave_bar = Panel.new()
	enemy_wave_bar.position = Vector2(16, 144)
	enemy_wave_bar.size = Vector2(508, 44)
	enemy_wave_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy_wave_bar.add_theme_stylebox_override("panel", panel_style(Color(.12, .14, .22, .94), Color("8d718c"), 8))
	hud.add_child(enemy_wave_bar)
	decorate_panel(enemy_wave_bar)
	var icon := TextureRect.new()
	var icon_texture := AtlasTexture.new()
	icon_texture.atlas = atlas
	var sprite_id: int = sprites["enemy0"]
	var tile_origin := Vector2i(sprite_id % 16 * 32, sprite_id / 16 * 48)
	var used := label_atlas_pixels.get_region(Rect2i(tile_origin, Vector2i(32, 48))).get_used_rect()
	icon_texture.region = Rect2(Vector2(tile_origin + used.position), Vector2(used.size))
	icon.texture = icon_texture
	icon.position = Vector2(238, 6)
	icon.size = Vector2(32, 32)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy_wave_bar.add_child(icon)
	enemy_count_progress = ProgressBar.new()
	enemy_count_progress.position = Vector2(10, 10)
	enemy_count_progress.size = Vector2(488, 24)
	enemy_count_progress.show_percentage = false
	enemy_count_progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var background := StyleBoxFlat.new()
	background.bg_color = Color("302538")
	background.border_color=Color("bf8b9e")
	background.set_border_width_all(2)
	background.set_corner_radius_all(3)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("cc95a5")
	fill.border_color=Color("edc4b2")
	fill.set_border_width_all(1)
	fill.set_corner_radius_all(3)
	enemy_count_progress.add_theme_stylebox_override("background", background)
	enemy_count_progress.add_theme_stylebox_override("fill", fill)
	enemy_wave_bar.add_child(enemy_count_progress)
	enemy_count_label = label("", 15)
	enemy_count_label.position = Vector2(278, 10)
	enemy_count_label.size = Vector2(210, 24)
	enemy_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	enemy_count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	enemy_count_label.add_theme_color_override("font_outline_color", Color("201c30"))
	enemy_count_label.add_theme_constant_override("outline_size", 3)
	enemy_wave_bar.add_child(enemy_count_label)
	enemy_wave_bar.move_child(icon, enemy_wave_bar.get_child_count()-1)
	enemy_wave_bar.hide()

func layout_ui() -> void:
	var size := get_viewport_rect().size
	if not is_instance_valid(hud): return
	hud.get_node("MenuButton").position = Vector2(440, 52)
	switch_button.position=Vector2(339,624)
	drop_button.position=Vector2(435,624)
	eat_basket_button.position=Vector2(435,720)
	action_button.position = Vector2(269, 812)
	action_button.custom_minimum_size = Vector2(248,88)
	attack_button.position = Vector2(365, 720)
	attack_button.custom_minimum_size = Vector2(150,82)
	hint.position = Vector2(36, 914)
	hint.size = Vector2(468, 32)
	toast.position = Vector2(32, 146)
	toast.size = Vector2(476, 112)
	rotate_overlay.visible = false
	var orientation_text: Label = rotate_overlay.get_node("OrientationMessage")
	orientation_text.position = Vector2(-240,-180)
	orientation_text.size = Vector2(480,360)

func clear_modal() -> void:
	if is_instance_valid(modal):
		root.remove_child(modal)
		modal.queue_free()
	modal = null
	paused = false
	if playing and is_instance_valid(hud): hud.show()
	joy_active = false
	joy_vector = Vector2.ZERO
	attack_held = false

func modal_box(width: float = 610, height: float = 430, paper: bool = false) -> VBoxContainer:
	clear_modal()
	paused = true
	modal = Control.new()
	modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(modal)
	var shade := ColorRect.new()
	shade.color = Color(0.07,0.08,0.14,0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(500, minf(height, 740))
	panel.add_theme_stylebox_override("panel", panel_style(CREAM if paper else Color("292c42"), Color("c899a4"), 16))
	center.add_child(panel)
	decorate_panel(panel)
	var margin := MarginContainer.new()
	for key in ["margin_left","margin_right","margin_top","margin_bottom"]: margin.add_theme_constant_override(key, 22)
	panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 24)
	margin.add_child(box)
	panel.modulate.a = 0
	create_tween().tween_property(panel, "modulate:a", 1.0, 0.25)
	return box

func show_menu() -> void:
	var box := modal_box(590, 0)
	box.add_child(label(tx("menu_tagline"), 18, CREAM))
	box.add_child(label(content.game_title, 35, CREAM, true))
	box.add_child(label(tx("menu_goal"), 18, CREAM))
	if playing: box.add_child(button(tx("return_to_garden") if health>0 else tx("retry_room"), func():
		if health<=0: arena_save.restart()
		clear_modal()))
	elif save_data.started: box.add_child(button(tx("continue_game"), resume_game))
	box.add_child(button(tx("new_game"), confirm_new if save_data.started else new_game))
	box.add_child(button(tx("collected_letters_prefix") + tx("journal_count").format({"count":save_data.letters.size(),"total":content.letters.size()}), show_journal))
	if save_data.finished: box.add_child(button(tx("replay_card"), show_card))
	hud.visible = playing

func confirm_new() -> void:
	var box := modal_box(540, 260)
	box.add_child(label(tx("new_game_title"), 28, CREAM, true))
	box.add_child(label(tx("new_game_warning"), 17))
	box.add_child(button(tx("start_new_story"), new_game))
	box.add_child(button(tx("back"), show_menu))

func new_game() -> void:
	room_remains.clear();food_hearts_left=0;room_cache.clear();room_cache_seed=-1
	save_data = default_save()
	held_item="";sync_hands();save_data.started=true;ensure_riddle()
	playing=false;paused=true
	if OS.has_feature("web"):await prepare_rooms_web(0)
	else:prepare_room_cache(0)
	session_prepared=true;playing=true;sync_room_theme();persist();show_intro()

func resume_game() -> void:
	if session_prepared and level==int(save_data.level):
		playing=true;clear_modal();hud.show();return
	playing=false;paused=true
	var target:=int(save_data.level)
	if OS.has_feature("web") and (room_cache_seed!=int(save_data.seed) or room_cache.size()!=7):await prepare_rooms_web(target)
	else:prepare_room_cache(target)
	arena_save.restore_hands();companion.restore();session_prepared=true;playing=true;sync_room_theme();clear_modal();hud.show()

func sync_room_theme() -> void:
	if OS.has_feature("web"):JavaScriptBridge.eval("window.gardenSetRoom?.("+str(level)+")")

# Walking through a corridor hands the room containers over by reference
# (copy=false): deep-copying every room field of both rooms in that one frame
# was the largest single hitch of a crossing. Only one room is live at a time,
# and build_level() detaches the live containers before reusing them.
func cache_current_room(copy:bool=true) -> void:
	var state:Dictionary={"saved_at":time}
	if debug_mode:
		state.debug_spawn = room_cache.get(level, {}).get("debug_spawn", player)
	for field in ROOM_FIELDS:
		var value:Variant=get(field)
		state[field]=value.duplicate(true) if copy and (value is Array or value is Dictionary) else value
	room_cache[level]=state

func activate_cached_room(index: int, copy:bool=true) -> void:
	royal_cloth.reset()
	var state:Dictionary=room_cache[index]
	level=index
	if index!=1 and held_item=="flashlight":held_item="";sync_hands()
	for field in ROOM_FIELDS:
		var value:Variant=state[field]
		set(field,value.duplicate(true) if copy and (value is Array or value is Dictionary) else value)
	var elapsed:float=maxf(0,time-float(state.saved_at))
	for list in [particles,footprints,damage_numbers,skulls]:
		for item in list:item.life-=elapsed
		for n in range(list.size()-1,-1,-1):
			if list[n].life<=0:list.remove_at(n)
	plants=save_data.plants.duplicate(true);fertilized=save_data.fertilized.duplicate();watered=save_data.watered.duplicate();water=int(save_data.water)
	chest_open=save_data.finished
	if chest_open:puzzle.assign(save_data.riddle_order)
	if ((held_item in ["can","rake","fertilizer"] or held_item in garden_quest.TOOLS) and index!=5) or (held_item in ["shovel","quest_axe","pickaxe"] and index!=3):held_item="";sync_hands()
	weapon=held_item if held_item in ["sword","rifle","rpg"] else "";sync_hands()
	objects.assign(objects.filter(func(obj):return not obj.get("dropped_accessory",false)))
	restore_accessory_drops();restore_gate_key();normalize_dig_site();world_tools.install();restore_weapon_drops();torch.install();companion.install();rune_stones.install();dig_quest.install()
	weapon_crates.install()
	if level==5:garden_quest.restore_tools()
	ensure_arena_chest_clearance()
	for door in objects:
		if door.kind=="doorway":door.gate_amount=1.0 if door_is_open(str(door.id)) else 0.0
	task_time=0;rpg_windup=-1;resting="";moving=false;nearest=-1
	if is_instance_valid(fog):fog.visible=level==1
	camera=camera_target();update_hud();update_fog()

func prepare_room_cache(target: int) -> void:
	if room_cache_seed!=int(save_data.seed) or room_cache.size()!=7:
		room_cache.clear()
		for room in range(7):build_level(room);note_flowers.prebake();cache_current_room()
		room_cache_seed=int(save_data.seed)
	activate_cached_room(target)
	warm_up_runtime()

# Web exports run the engine and DOM on one thread. Return to the browser
# between batches even while a single room is still being generated.
func yield_room_build() -> void:
	if not web_building_rooms or Time.get_ticks_usec() < build_deadline_usec:
		return
	await get_tree().process_frame
	build_deadline_usec = Time.get_ticks_usec() + WEB_BUILD_SLICE_USEC

func prepare_rooms_web(target: int, hide_after: bool = true) -> void:
	# Prepare static room data once; never generate rooms while walking through a hall.
	var old_process_mode := process_mode
	var rendered_before := RenderingServer.render_loop_enabled
	var was_visible := visible
	process_mode = Node.PROCESS_MODE_DISABLED
	hide()
	web_building_rooms = true
	# The browser covers the entire canvas until the room cache is ready.
	RenderingServer.render_loop_enabled = false
	JavaScriptBridge.eval("window.gardenShowLoading?.();window.gardenRoomProgress?.(0)")
	await get_tree().process_frame
	while JavaScriptBridge.eval("window.gardenLoadingCanBuild === false"):
		await get_tree().process_frame
	room_cache.clear()
	for room in range(7):
		build_deadline_usec = Time.get_ticks_usec() + WEB_BUILD_SLICE_USEC
		await build_level(room)
		note_flowers.prebake()
		cache_current_room()
		JavaScriptBridge.eval("window.gardenRoomProgress?.("+str(float(room+1)/7)+")")
		await get_tree().process_frame
	room_cache_seed=int(save_data.seed)
	activate_cached_room(target)
	warm_up_runtime()
	web_building_rooms = false
	visible = was_visible
	RenderingServer.render_loop_enabled = rendered_before
	process_mode = old_process_mode
	warm_up_gpu()
	if hide_after:JavaScriptBridge.eval("window.gardenHideLoading?.()")

# Everything below used to be created the first time it came into view, which
# made the game hitch while walking (texture loads and GPU uploads, GPU
# read-backs, outline bitmaps, shader compilation, first audio playback on
# the web). It now happens once behind the loading screen.
var runtime_resources_warm:=false
func warm_up_runtime() -> void:
	if not runtime_resources_warm:
		runtime_resources_warm=true
		for room in range(1,7):
			for variant in range(16 if room==1 else 4):wall_block_texture(room,variant)
		for kind in HEDGE_TREE_KINDS:
			for variant in range(6):
				var key:String=kind+str(variant)
				if not hedge_tree_textures.has(key):hedge_tree_textures[key]=load("res://assets/"+kind+"_variant"+str(variant)+".png")
				hedge_tree_outline(kind,variant)
		for name in ACTION_ICON_GROUPS.keys()+["take"]:
			if not action_icon_cache.has(name):action_icon_cache[name]=load("res://assets/ui/action_"+name+".png")
		boundary_backdrop.warm_up()
		beam_pond.warm_up()
		beam_traps.warm_up()
		garden_quest.warm_up()
		royal_cloth.atlas()
		for node in get_children():
			if node.has_method("warm_up"):node.warm_up()
		if OS.has_feature("web") and AudioServer.has_method("register_stream_as_sample"):
			for stream in preload("res://scripts/audio_bank.gd").STREAMS.values()+[foliage_voice.stream,rocket_voice.stream]:
				if stream!=null and not AudioServer.is_stream_registered_as_sample(stream):AudioServer.register_stream_as_sample(stream)
			# The first sample playback of each player set up its WebAudio
			# nodes in the middle of play (the first footstep took ~50 ms).
			for voice in audio_pool+[foliage_voice,rocket_voice]:
				var stream:AudioStream=voice.stream
				if stream==null:voice.stream=preload("res://scripts/audio_bank.gd").STREAMS.ui
				var volume:float=voice.volume_db
				voice.volume_db=-80;voice.play();voice.stop()
				voice.volume_db=volume;voice.stream=stream
	# Pickup rings of every sprite the rooms can highlight.
	var names:={}
	for state in room_cache.values():
		for obj in state.objects:names[str(obj.kind)]=true
	for name in ACCESSORIES:names["accessory_"+name]=true
	for kind in TREE_KINDS:
		for variant in range(6):names[kind+"_variant"+str(variant)]=true
	for name in ["axe","shovel","shovel_broken","pickaxe","can","rake","fertilizer","flashlight","flashlight_rest","shears","drill","house_door","dug"]:names[name]=true
	for name in names:
		if sprites.has(name) and name not in HEDGE_TREE_KINDS:sprite_outline(name)
	for name in ["quest_tree"]+range(1,7).map(func(n):return "quest_tree_damage%d"%n):
		if ResourceLoader.exists("res://assets/"+name+"_trunk.png"):sprite_outline(name+"_outline")
	# Art that used to be built on its first appearance: gate lamps, garden
	# highlight rings and need badges, berry/leaf crown rings, the cat's leaf
	# masks, buried notes.
	gate_junctions.warm_up()
	garden_quest.warm_up_outlines()
	for kind in ["rake","fertilizer","water","shears","basket"]:garden_need_badge(kind)
	for variant in range(12):
		for berry in [false,true]:
			var crown_id:int=int(sprites[("crown_berry_" if berry else "crown_leaf_")+str(variant)])
			crown_outline(("crown_berry_" if berry else "crown_leaf_")+str(variant),Rect2(Vector2(crown_id%16*32+8,crown_id/16*48+24),Vector2(17,17)))
		companion.leaf_mask(variant)
	for name in ["note","note_open"]:buried_paper(name)
	# Static wall geometry of every cached room (walls only change in
	# build_level/set_cell, which clear these caches again).
	var old_level:=level
	var old_grid:=grid
	for room in room_cache:
		# The maze draws its hedge instead of wall blocks.
		if room==0:continue
		var state:Dictionary=room_cache[room]
		if not wall_render_cache.has(room):wall_render_cache[room]=build_wall_rows(room,state.grid,state.objects)
		level=room;grid=state.grid
		for row in wall_render_cache[room]:
			for wall in row:stone_layout(wall.cell)
	level=old_level;grid=old_grid

# Compile the two custom canvas shaders while the loading screen still covers
# the canvas; WebGL compiles a shader on its first draw.
func warm_up_gpu() -> void:
	if not OS.has_feature("web"):return
	if DisplayServer.get_name()=="headless":return
	var probe:=Sprite2D.new()
	probe.texture=atlas;probe.region_enabled=true;probe.region_rect=Rect2(0,0,2,2)
	probe.position=Vector2(4,4);probe.modulate.a=.01
	var material:=ShaderMaterial.new();material.shader=preload("res://shaders/pillar_occlusion.gdshader")
	probe.material=material
	add_child(probe)
	var fog_was_visible:=false
	if is_instance_valid(fog):fog_was_visible=fog.visible;fog.visible=true
	# A visible gate lamp: the first lit canvas frame compiles the lighting
	# shader variants, which used to happen when the first gate came into view.
	var lamp:PointLight2D=gate_junctions.lamp("warm_up")
	lamp.position=get_viewport_rect().size/2;lamp.energy=.01;lamp.visible=true
	warm_up_glyphs()
	# One synchronous, unpresented frame: _process cannot hide the fog first.
	RenderingServer.force_draw(false)
	lamp.visible=false
	if is_instance_valid(fog):fog.visible=fog_was_visible
	probe.queue_free()
	if glyph_canvas.is_valid():RenderingServer.free_rid(glyph_canvas);glyph_canvas=RID()

# Rasterise the glyphs of every in-play text size (toast, objective, wave
# counter, floating labels) before play; a glyph is otherwise rasterised and
# uploaded the first time it is drawn at that size.
func warm_up_glyphs() -> void:
	var chars:={}
	for entry in content.get("ui",{}).values():
		if entry is Dictionary:
			for c in str(entry.get("text","")):chars[c]=true
	for c in "0123456789/:×%+-.,!?":chars[c]=true
	var text:="".join(chars.keys())
	var canvas:=RenderingServer.canvas_item_create()
	RenderingServer.canvas_item_set_parent(canvas,get_canvas_item())
	RenderingServer.canvas_item_set_modulate(canvas,Color(1,1,1,.01))
	for size in [13,16,19,24]:body_font.draw_string(canvas,Vector2(0,40),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size)
	title_font.draw_string(canvas,Vector2(0,40),text,HORIZONTAL_ALIGNMENT_LEFT,-1,31)
	body_font.draw_string_outline(canvas,Vector2(0,40),text,HORIZONTAL_ALIGNMENT_LEFT,-1,17,3)
	body_font.draw_string(canvas,Vector2(0,40),text,HORIZONTAL_ALIGNMENT_LEFT,-1,17)
	body_font.draw_string_outline(canvas,Vector2(0,40),text,HORIZONTAL_ALIGNMENT_LEFT,-1,25,3)
	body_font.draw_string(canvas,Vector2(0,40),text,HORIZONTAL_ALIGNMENT_LEFT,-1,25)
	glyph_canvas=canvas

var glyph_canvas:RID
func show_intro() -> void:
	var box:=modal_box(650,0)
	box.add_child(label(str(content.game_title),30,CREAM,true))
	box.add_child(label(tx("start_intro"),18))
	box.add_child(label(tx("gate_key_intro"),18,CREAM))
	box.add_child(label(tx("controls_help"),18,CREAM))
	box.add_child(button(tx("begin_room"),func():clear_modal();hud.show()))

func show_journal() -> void:
	var box := modal_box(670, 460)
	box.add_child(label(tx("journal_title"), 29, CREAM, true))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.y = 285
	box.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation",24)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for letter in content.letters:
		if letter.id in save_data.letters:
			var id: String = letter.id
			list.add_child(button(letter.title, func(): show_letter(id, true)))
	if save_data.letters.is_empty(): list.add_child(label(tx("journal_empty"), 18))
	box.add_child(button(tx("back"), show_menu))

func show_letter(id: String, journal: bool = false, source_stack: Control = null) -> void:
	var letter: Dictionary = {}
	for item in content.letters:
		if item.id == id: letter = item
	if letter.is_empty(): return
	if is_instance_valid(source_stack):
		if id not in save_data.letters: return
		source_stack.suspend()
	else:
		clear_modal()
	paused=true;hud.hide()
	var view := Control.new()
	view.set_script(preload("res://scripts/letter_view.gd"))
	view.game=self;view.letter=letter_with_clue(letter);view.journal=journal
	view.stack_view = source_stack
	if is_instance_valid(source_stack):
		var index: int = source_stack.letters.find_custom(func(entry):return str(entry.id)==id)
		index=clampi(index,0,maxi(0,source_stack.letters.size()-1))
		view.stack_rect = source_stack.card_rect(index)
		view.stack_rotation = source_stack.card_rotation(index)
	view.start=screen(player)
	for obj in objects:
		if obj.id==id:view.start=screen(item_display_position(obj));break
	root.add_child(view);modal=view
	log_reading_open(id, "archive" if is_instance_valid(source_stack) else "journal" if journal else "world")

func log_reading_open(id: String, source: String = "") -> void:
	if OS.has_feature("web") and not debug_mode:
		JavaScriptBridge.eval("void window.gardenReadingOpened?.(%s,%s)" % [JSON.stringify(id), JSON.stringify(source)])

func show_letter_stack(obj: Dictionary) -> void:
	clear_modal()
	paused = true
	hud.hide()
	var view := Control.new()
	view.set_script(preload("res://scripts/letter_stack.gd"))
	view.game = self
	view.box_object = obj
	view.start = screen(obj.pos)
	root.add_child(view)
	modal = view
	sfx("paper")

func collect(id: String) -> void:
	if id=="garden" and not garden_mission_ready():return
	if id not in save_data.letters:
		save_data.letters.append(id)
		if id.begins_with("secret"):
			save_data.secrets.append(id)
		burst(player, 22, PINK)
		spawn_gate_key(id)
		persist()
		sfx()
	sfx("paper")
	show_letter(id)

func ensure_riddle() -> void:
	rune_stones.ensure()
	var symbols: Array = content.get("puzzle",{}).get("symbols",[])
	if symbols.size()!=7:return
	var unique_input: Array = []
	for symbol in save_data.riddle_input:
		if symbol in symbols and symbol not in unique_input:unique_input.append(symbol)
	save_data.riddle_input=unique_input
	if save_data.riddle_order.size()==7 and save_data.riddle_clues.size()==7 and save_data.riddle_letters.size()==7:return
	var rng := RandomNumberGenerator.new();rng.seed=int(save_data.seed)^0x4c4f5645
	var order: Array = symbols.duplicate()
	var clues: Array = range(7)
	for array in [order,clues]:
		for i in range(6,0,-1):
			var j := rng.randi_range(0,i);var temp=array[i];array[i]=array[j];array[j]=temp
	save_data.riddle_order=order;save_data.riddle_clues=clues;save_data.riddle_letters=[];save_data.riddle_input=[]
	for candidates in content.puzzle.room_letters:save_data.riddle_letters.append(candidates[rng.randi_range(0,candidates.size()-1)])

func riddle_clue(room: int, icons: bool = false) -> String:
	var index := int(save_data.riddle_clues[room])
	var order: Array = save_data.riddle_order
	if index==0:return tx("riddle_start_clue").format({"symbol":riddle_symbol(str(order[0]),icons)})
	return tx("riddle_link_clue").format({"before":riddle_symbol(str(order[index-1]),icons),"after":riddle_symbol(str(order[index]),icons)})

func riddle_symbol(id: String, icons: bool) -> String:
	return "{rune:"+id+"}" if icons else tx("symbol_"+id)

func letter_with_clue(letter: Dictionary) -> Dictionary:
	var result := letter.duplicate(true)
	var room: int = save_data.riddle_letters.find(str(letter.id))
	if room>=0:
		result.body_text=str(letter.text)
		result.clue_room=room
		result.text=str(letter.text)+"\n\n"+tx("riddle_note_heading")+"\n"+riddle_clue(room)
	return result

func press_riddle_symbol(id: String, pos: Vector2) -> void:
	if save_data.finished or chest_open:return
	if id=="puzzle_reset":
		puzzle.clear();persist();sfx("ui");notify(tx("puzzle_reset_notice"));return
	if id not in content.puzzle.symbols:return
	if not rune_stones.ready():notify(tx("rune_need_all"));return
	if id in puzzle:return
	if puzzle.size()>=7:notify(tx("puzzle_full_input"));return
	puzzle.append(id);persist();sfx("ui");burst(pos,8,Color("ffe1a6"))
	notify(tx("puzzle_full_input") if puzzle.size()==7 else tx("puzzle_symbol_added").format({"symbol":tx("symbol_"+id)}))

func check_riddle_chest() -> void:
	if chest_open:show_card();return
	if debug_mode:finish_game();return
	if not rune_stones.ready():notify(tx("rune_need_all"));return
	for id in save_data.riddle_letters:
		if id not in save_data.letters:notify(tx("puzzle_notes_missing"));return
	if puzzle.size()!=7:notify(tx("puzzle_short_input"));return
	if puzzle==save_data.riddle_order:finish_game()
	else:notify(tx("puzzle_wrong_input"))

func show_card() -> void:
	var box := modal_box(900, 490, true)
	box.add_child(label(tx("card_heading"), 12, Color("a26c7e")))
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 420
	row.add_child(left)
	var picture := TextureRect.new()
	picture.texture = load(content.photo) if ResourceLoader.exists(content.photo) else preload("res://assets/keepsake.png")
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.custom_minimum_size = Vector2(420, 190)
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	left.add_child(picture)
	left.add_child(label(content.photo_caption, 13, Color("a26c7e"), true))
	left.add_child(label(tx("card_signature_format").format({"signature":content.signature}), 21, INK, true))
	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 420
	row.add_child(right)
	right.add_child(label(tx("card_recipient_format").format({"recipient":content.recipient}), 19, Color("a26c7e"), true))
	right.add_child(label(content.card_title, 28, INK, true))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(420, 210)
	right.add_child(scroll)
	var text := label(content.card_text, 17, INK)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(text)
	box.add_child(button(tx("return_to_menu"), show_menu))
	sfx()
	log_reading_open("final_card")

func put_object(kind: String, cell: Vector2i, id: String = "", solid: bool = false) -> void:
	objects.append({"kind":kind,"pos":Vector2(cell)*TILE+Vector2.ONE*TILE/2,"id":id,"solid":solid})

var wall_shadow_rows:Array[Array]=[]
const WALL_SHADOW_COLORS := [Color(.045,.055,.085,.28),Color(.045,.055,.085,.28),Color(.045,.055,.085,0),Color(.045,.055,.085,0)]

# Per-room caches of static wall geometry. Walls and gate posts only change
# while a room is generated (or through set_cell), never during drawing.
var wall_render_cache:Dictionary={}
var stone_layout_cache:Dictionary={}

func invalidate_wall_caches(room:int=-1) -> void:
	floor_shadow_cache.clear()
	if room<0:wall_render_cache.clear()
	else:wall_render_cache.erase(room)
	stone_layout_cache.clear()

func wall_render_row(y:int,first_x:int,last_x:int) -> Array[Dictionary]:
	if not wall_render_cache.has(level):wall_render_cache[level]=build_wall_rows(level,grid,objects)
	var result:Array[Dictionary]=[]
	for wall in wall_render_cache[level][y]:
		var column:int=wall.cell.x
		if column>=first_x and column<last_x:result.append(wall)
	return result

# Static wall renderables of one room, row by row. Uses only the given room
# data, so every cached room can be prepared during loading.
func build_wall_rows(room:int,map:Array,room_objects:Array) -> Array:
	var pillars:={}
	for door in room_objects:
		if door.kind!="doorway":continue
		var centre:=Vector2i(door.pos/48)
		pillars[Vector2i(centre.x-2,centre.y)]=true;pillars[Vector2i(centre.x+2,centre.y)]=true
	var rows:Array=[]
	for row in range(map.size()):
		var walls:Array[Dictionary]=[]
		var hall:bool=(room<6 and row<5) or (room>0 and row>=map.size()-5)
		if not hall:
			var line:String=map[row]
			for x in range(line.length()):
				if line[x]=="#" and not pillars.has(Vector2i(x,row)):
					walls.append({"kind":corridor_wall_kind(row),"pos":Vector2(x+.5,row+.5)*TILE,"id":"","wall":true,"cell":Vector2i(x,row)})
		rows.append(walls)
	return rows

func set_cell(x: int, y: int, value: String) -> void:
	wall_shadow_rows.clear()
	invalidate_wall_caches(level)
	grid[y] = grid[y].substr(0,x) + value + grid[y].substr(x+1)

func build_level(index: int) -> void:
	# The live containers may be a cached room's own (see cache_current_room):
	# clear fresh shallow copies instead, never that room's data.
	for field in ROOM_FIELDS:
		var value:Variant=get(field)
		if value is Array or value is Dictionary:set(field,value.duplicate())
	wall_shadow_rows.clear()
	invalidate_wall_caches(index)
	poison_zones=[]
	room_build_count+=1
	level = index
	hedge_trees.clear();hedge_field=null;path_texture=null;path_ground=null;path_pads.clear();rpg_windup=-1
	if not save_data.has("open_gates"):save_data.open_gates=[]
	berry_cells.clear();paths.clear();grass_details.clear();path_targets.clear();path_navigation=null;footprints.clear();stride_distance=0.0;damage_numbers.clear()
	skull_clock=2.0
	skulls.clear()
	if is_instance_valid(fog): fog.visible = level==1
	shots.clear()
	task_time = 0
	plants = save_data.get("plants",{}).duplicate(true)
	fertilized = save_data.get("fertilized",[]).duplicate()
	has_fertilizer = save_data.get("has_fertilizer",false)
	weapon = save_data.get("weapon","")
	grid.clear()
	objects.clear()
	enemies.clear()
	particles.clear()
	health = 8
	invincible = 1.0
	wave = 0
	arena_barrier_lift=0.0
	pending_spawns.clear();prepared_wave=0
	wave_timer = 2.5
	combat_done = "courage" in save_data.letters
	garden_can = save_data.garden_can
	water = int(save_data.water)
	watered = save_data.watered.duplicate()
	chest_open = save_data.finished
	puzzle.clear()
	if level==6:puzzle.assign(save_data.riddle_order if save_data.finished else save_data.riddle_input)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(save_data.seed)+level*16427
	if level == 0:
		# Perfect maze: every corridor is connected; letters occupy distinct far branches.
		for y in range(23): grid.append("#".repeat(31))
		# Reserve a sheltered pocket before carving. Its even/even cell is
		# outside the maze traversal graph. Padding later flips the rows.
		var hut_cell:=Vector2i(MAZE_GATE_COLUMN,grid.size()-1)+MAZE_HUT_OFFSET
		put_object("cat_hut",hut_cell,"cat_hut",true)
		var stack: Array[Vector2i] = [Vector2i(1,1)]
		set_cell(1,1,".")
		while not stack.is_empty():
			var p: Vector2i = stack.back()
			var candidates: Array[Vector2i] = []
			for d in [Vector2i(2,0),Vector2i(-2,0),Vector2i(0,2),Vector2i(0,-2)]:
				var q: Vector2i = p+d
				if q.x>0 and q.y>0 and q.x<30 and q.y<22 and grid[q.y][q.x]=="#": candidates.append(q)
			if candidates.is_empty(): stack.pop_back()
			else:
				var q := candidates[rng.randi_range(0,candidates.size()-1)]
				set_cell((p.x+q.x)/2,(p.y+q.y)/2,".")
				set_cell(q.x,q.y,".")
				stack.append(q)
		# The front faces down in the finished room. Open the front and
		# side approach without placing the hut on a maze passage.
		set_cell(hut_cell.x,hut_cell.y,".")
		set_cell(hut_cell.x,hut_cell.y-1,".")
		set_cell(hut_cell.x,hut_cell.y-2,".")
		set_cell(hut_cell.x-1,hut_cell.y,".")
		# A few loops reduce backtracking while preserving the labyrinth.
		for p in [Vector2i(8,5),Vector2i(16,11),Vector2i(22,17),Vector2i(10,19)]: set_cell(p.x,p.y,".")
		put_object("note",Vector2i(13,3),"dawn")
		put_object("note",Vector2i(27,11),"flower")
		put_object("note",Vector2i(5,19),"star")
		put_object("note",Vector2i(29,1),"secret_moon")
		put_object("note",Vector2i(17,21),"secret_bench")
		put_object("arch",Vector2i(29,21),"exit")
		# A sheltered central starting alcove, connected to the first maze row.
		for y in range(1,4):
			for x in range(14,17): set_cell(x,y,".")
		player = Vector2(15.5,1.5)*TILE
	else:
		for y in range(19):
			grid.append("#".repeat(27) if y==0 or y==18 else "#"+".".repeat(25)+"#")
		player = Vector2(13.5,15.5)*TILE
		if level==1:
			put_object("stand_flashlight",Vector2i(13,11),"flashlight")
			put_object("note",Vector2i(5,5),"shade_1")
			put_object("note",Vector2i(21,8),"shade_2")
			put_object("note",Vector2i(7,13),"shade_3")
			for x in [8,18]:
				for y in [5,11]: put_object("stone",Vector2i(x,y),"",true)
			put_object("arch",Vector2i(13,2),"exit")
		elif level==2:
			build_beam_hall()
		elif level==3:
			dig_quest.migrate_room_height()
			grid.clear()
			# The playable distance between the north and south walls is now
			# 24 tiles, twice the original 12; corridor padding is added below.
			for y in range(LARGE_ROOM_ROWS): grid.append("#".repeat(27) if y in [0,LARGE_ROOM_ROWS-1] else "#"+".".repeat(25)+"#")
			player=Vector2(13.5,22.5)*TILE

			if save_data.dig_target.size()!=2 or float(save_data.dig_target[1])>=(grid.size()+3)*TILE or float(save_data.dig_target[1])<7*TILE:
				save_data.dig_target=[randf_range(4,22)*TILE,randf_range(7,grid.size()+2)*TILE]
			for key in save_data.dug:
				var parts: PackedStringArray = str(key).split(":")
				if parts.size()==2: objects.append({"kind":"dug","id":"","solid":false,"pos":Vector2(float(parts[0]),float(parts[1])-5*TILE)})
			put_object("arch",Vector2i(13,2),"exit")
		elif level == 4:
			for p in [Vector2i(5,5),Vector2i(21,5),Vector2i(5,13),Vector2i(21,13)]:
				put_object("stone",p,"",true)
				put_object("lamp",p+Vector2i(0,-1))
			put_object("chest",Vector2i(13,7),"courage")
			for i in range(3):
				var w:String=["rpg","rifle","sword"][i]
				put_object("weapon_crate",Vector2i(9+i*4,12),"crate_"+w,true);objects[-1].weapon=w
			put_object("arch",Vector2i(13,2),"exit")
		elif level == 5:
			grid.clear()
			for y in range(LARGE_ROOM_ROWS):
				grid.append("#".repeat(27) if y in [0,LARGE_ROOM_ROWS-1] else "#"+".".repeat(25)+"#")
			player.y+=(LARGE_ROOM_ROWS-19)*TILE
			put_object("rake",Vector2i(7,14),"rake")
			put_object("can",Vector2i(5,14),"can")
			put_object("fertilizer",Vector2i(5,12),"fertilizer")
			put_object("well",Vector2i(13,8),"well",true)
			put_object("bench",Vector2i(4,9),"seat",true)
			put_object("swing",Vector2i(22,13),"swing",true)
			for i in range(GARDEN_BEDS):
				put_object("sprout",Vector2i(4+(i%4)*6,4+(i/4)*7),str(i))
			put_object("note",Vector2i(13,5),"garden")
			put_object("arch",Vector2i(13,2),"exit")
			for p in [Vector2i(3,4),Vector2i(23,4),Vector2i(3,12),Vector2i(23,12)]: put_object("tree",p,"",true)
		else:
			put_object("chest",Vector2i(13,6),"final")
			var buttons := [Vector2i(8,10),Vector2i(11,10),Vector2i(14,10),Vector2i(17,10),Vector2i(9,13),Vector2i(13,13),Vector2i(17,13)]
			for n in range(7):put_object("stone",buttons[n],str(content.puzzle.symbols[n]),true)
			put_object("stone",Vector2i(21,13),"puzzle_reset",true)
			put_object("note",Vector2i(13,16),"final_hint")
			for x in [7,19]:
				for y in [5,8,11,14]: put_object("candle",Vector2i(x,y))
	if level>0:
		for x in range(2,25,2):
			for y in [2,16]:
				if abs(x-13)>2:
					put_object("blueflowers" if level==4 else "flowers",Vector2i(x,y))
		for y in range(3,17,4):
			for x in [2,24]: put_object("tree",Vector2i(x,y),"",true)
		if level==6:
			put_object("arch",Vector2i(13,3))
			for x in [10,16]: put_object("blueflowers",Vector2i(x,6))
	# Decorative borders and flowers never block a corridor.
	for y in range(1,grid.size()-1):
		for x in range(1,grid[0].length()-1):
			if grid[y][x] == "#":
				if rng.randf()<0.07: put_object("tree",Vector2i(x,y))
			elif rng.randf() < (0.11 if level==0 else 0.035):
				var p := Vector2(x,y)*TILE + Vector2(8,9)
				objects.append({"kind":"flowers" if rng.randf()<0.6 else "blueflowers","pos":p,"id":"","solid":false})
	for y in range(3,grid.size()-1,6):
		for x in [1,grid[0].length()-2]:
			if grid[y][x]==".": put_object("lamp",Vector2i(x,y))
	add_corridors()
	await finish_room_layout(rng)
	if level==0:companion.place_fish(rng)
	for obj in objects:
		var key := str(level)+":"+str(obj.id)
		if save_data.tool_positions.has(key):
			obj.pos = Vector2(save_data.tool_positions[key][0],save_data.tool_positions[key][1]);obj.ground_tool=true
	if level==5:
		garden_quest.place(false)
		var beds := objects.filter(func(o):return o.kind=="sprout")
		var choices: Array[Vector2] = []
		for y in range(8,grid.size()-8):
			await yield_room_build()
			for x in range(3,grid[0].length()-3):
				var point:=Vector2(x+.5,y+.5)*TILE
				if garden_layout_clear(point):choices.append(point)
		for bed in beds:
			await yield_room_build()
			var spaced:=choices.filter(func(point):
				return beds.all(func(other):return not other.has("layout_placed") or point.distance_to(other.pos)>=104))
			var pool:=spaced if not spaced.is_empty() else choices
			if pool.is_empty():break
			bed.pos=pool[rng.randi_range(0,pool.size()-1)]
			bed.layout_placed=true
			choices=choices.filter(func(point):return point.distance_to(bed.pos)>=65)
		sync_hands()
	if level==3: objects.assign(objects.filter(func(o): return o.kind in ["shovel","dug","doorway","note"]))
	for id in watered:
		if id not in save_data.cleaned:save_data.cleaned.append(id)
		if id not in fertilized:fertilized.append(id)
		if not plants.has(id): plants[id] = {"stage":FLOWER_STAGE_FULL,"remaining":0.0}
	normalize_dig_site()
	place_accessory(rng)
	await prepare_foliage_and_paths(rng)
	if level==5:
		garden_quest.mark_trees()
		garden_quest.place(true)
	prepare_room_details(rng)
	prepare_gate_jambs()
	if level==0:
		var foliage_grid:Array[String]=grid.duplicate()
		for row in range(grid.size()):
			if corridor_row(row):foliage_grid[row]=foliage_grid[row].replace("#"," ")
			else:
				for column in range(foliage_grid[row].length()):
					if gate_junctions.pillar_cell(Vector2i(column,row)):foliage_grid[row][column]=" "
		hedge_field=HedgeField.new()
		var checkpoint := yield_room_build if web_building_rooms else Callable()
		await hedge_field.build(foliage_grid,int(save_data.seed)+level*16427,hedge_trees,berry_cells,hedge_material.get_image(),checkpoint)
	if level==6:
		objects.assign(objects.filter(func(obj):return obj.kind not in ["crate","column","column_wreath","lamp","candle","candle_heart","heart_stand"] or not Rect2(Vector2(20.8*48,8.8*48),Vector2(3.4*48,9.7*48)).has_point(obj.pos)))
	await prepare_grass_details()
	if level not in [0,1]:prepare_wall_shadows()
	restore_accessory_drops()
	restore_gate_key()
	world_tools.install();restore_weapon_drops();torch.install();companion.install();rune_stones.install();dig_quest.install()
	if level==5:garden_quest.restore_tools()
	if index==4:
		arena_save.restore_room();restore_gate_key();rune_stones.install();dig_quest.install()
		weapon_crates.install()
		ensure_arena_chest_clearance()
		battle.navigation_checked=-INF
		await battle.ensure_navigation()
	camera = camera_target()
	nearest = -1
	update_hud()

func build_beam_hall() -> void:
	const WIDTH := 31
	const HEIGHT := 29
	const LEFT_DIVIDER := 10
	const RIGHT_DIVIDER := 20
	grid.clear()
	for y in range(HEIGHT):
		if y in [0,HEIGHT-1]:
			grid.append("#".repeat(WIDTH))
			continue
		grid.append("#"+".".repeat(WIDTH-2)+"#")
		# The two vestibules keep the gates on the existing corridor axis.
		# The bottom one opens only left, and the top one only right.
		if y not in [5,6,7,25,26,27]:set_cell(LEFT_DIVIDER,y,"#")
		if y not in [1,2,3,21,22,23]:set_cell(RIGHT_DIVIDER,y,"#")
		if y in [4,24]:
			for x in range(LEFT_DIVIDER+1,RIGHT_DIVIDER):set_cell(x,y,"#")
	beam_crusher.build_walls()
	var hazard_rng:=RandomNumberGenerator.new()
	hazard_rng.randomize()
	beam_traps.reset(hazard_rng)
	beam_pond.reset(hazard_rng)
	beam_crusher.prepare()
	player=Vector2(13.5,26.5)*TILE
	put_object("arch",Vector2i(13,2),"exit")

func retry_beam_hall() -> void:
	beam_pond.riding=-1
	beam_pond.hop=0.0
	player=Vector2(13.5,grid.size()-7.5)*TILE
	moving=false
	walk_facing=Vector2.UP
	direction=0
	stride_distance=0
	royal_cloth.reset()
	camera=camera_target()
	companion.restore()
	shake=5
	sfx("hurt")
	haptic(25)
	notify(tx("obstacle_retry"))

func corridor_row(row: int) -> bool:
	return (level<6 and row<5) or (level>0 and row>=grid.size()-5)

func corridor_floor_point(point: Vector2) -> bool:
	var north:float=(15.5 if level==0 else 13.5)*TILE
	var south:float=13.5*TILE
	return (level<6 and point.y<0 and point.y>=-24*TILE and absf(point.x-north)<1.5*TILE) or (level>0 and point.y>=grid.size()*TILE and point.y<(grid.size()+24)*TILE and absf(point.x-south)<1.5*TILE)

func inside_main_room() -> bool:
	return player.y>=7*TILE and player.y<=(grid.size()-7)*TILE

func camera_target() -> Vector2:
	var half := get_viewport_rect().size/2
	var y:=player.y if not inside_main_room() else clampf(player.y,half.y-220,grid.size()*TILE-half.y+64)
	return Vector2(clampf(player.x,half.x-48,grid[0].length()*TILE-half.x+48),y)

func arena_exit_sealed()->bool:
	return level==4 and wave>0 and not combat_done

func arena_barrier_limit() -> float:
	return arena_barrier_floor().position.y-7

func arena_barrier_position() -> Vector2:
	return Vector2(13.5,grid.size()-5.5)*TILE

func arena_barrier_floor() -> Rect2:
	var size := Vector2(3,1)*TILE
	return Rect2(arena_barrier_position()-size/2,size)

func projectile_blocked(pos:Vector2)->bool:
	return blocked(pos+Vector2(0,26),true)

const BODY_PROBE := [Vector2(-10,-7),Vector2(10,-7),Vector2(-10,7),Vector2(10,7)]
const PROJECTILE_PROBE := [Vector2.ZERO]
const GATE_POST_SIDES := [-96.0,96.0]
const GATE_JAMB_X := [-110.0,82.0]
# Combat AI calls blocked() thousands of times per frame; only doorways and
# solid objects can block, so they are gathered once per frame (again if the
# object list changes size, or after invalidate_collision_objects()). `solid`
# is still read on every call, so objects that stop being solid are seen at once.
var collision_list:Array[Dictionary]=[]
var collision_list_frame:=-1
var collision_list_size:=-1
var collision_list_source:Array=[]
func collision_objects() -> Array[Dictionary]:
	var frame:=Engine.get_process_frames()
	if frame!=collision_list_frame or objects.size()!=collision_list_size or not is_same(collision_list_source,objects):
		collision_list_frame=frame;collision_list_size=objects.size();collision_list_source=objects
		collision_list.clear()
		for obj in objects:
			if obj.kind=="doorway" or obj.get("solid",false):collision_list.append(obj)
	return collision_list

func invalidate_collision_objects() -> void:
	collision_list_frame=-1

func blocked(pos: Vector2,projectile:bool=false) -> bool:
	if dig_quest.blocks(pos):return true
	if arena_exit_sealed():
		var barrier := arena_barrier_floor()
		if projectile and barrier.has_point(pos):return true
		if not projectile and pos.y>arena_barrier_limit() and absf(pos.x-barrier.get_center().x)<barrier.size.x/2+10:return true
	if level==6 and save_data.finished and Rect2(Vector2(21.75*48,12.9*48),Vector2(1.5*48,4.0*48)).grow(8).has_point(pos):return true
	if pos.y<0 or pos.y>=grid.size()*TILE:
		for offset in (PROJECTILE_PROBE if projectile else BODY_PROBE):
			var point:Vector2=pos+offset
			if point.y>=0 and point.y<grid.size()*TILE:continue
			if not corridor_floor_point(point):return true
		return false
	if not projectile:
		var north_x:float=(15.5 if level==0 else 13.5)*TILE
		if level<6 and pos.y<5.5*TILE+16 and absf(pos.x-north_x)>62:return true
		if level>0 and pos.y>(grid.size()-5.5)*TILE-16 and absf(pos.x-13.5*TILE)>62:return true
		if pos.x<.75*TILE or pos.x>(grid[0].length()-.75)*TILE:return true
	for offset in (PROJECTILE_PROBE if projectile else BODY_PROBE):
		var c := Vector2i((pos+offset)/TILE)
		if c.y<0 or c.y>=grid.size():
			if corridor_floor_point(pos+offset):continue
			return true
		if c.x<0 or c.x>=grid[0].length() or grid[c.y][c.x]==" ": return true
		if grid[c.y][c.x]=="#" and (hedge_field==null or corridor_row(c.y) or gate_junctions.pillar_cell(c)):return true
	if hedge_field!=null and hedge_field.blocks(pos):return true
	for obj in collision_objects():
		if obj.kind=="doorway" and gate_blocks(obj,pos,projectile):return true
		if obj.solid:
			if obj.kind=="pond":
				# Full drawn pond footprint; its anchor is the bottom, not its centre.
				if ((pos-obj.pos-Vector2(0,-44))/Vector2(73,65)).length()<1:return true
			elif obj.kind=="cat_hut":
				if Rect2(obj.pos+Vector2(-34,-48),Vector2(68,76)).has_point(pos):return true
			elif obj.kind=="garden_table":
				if Rect2(obj.pos+Vector2(-48,-19),Vector2(96,38)).has_point(pos):return true
			elif pos.distance_to(obj.pos)<(58 if obj.kind=="house" else 24):return true
	return false

func gate_blocks(door:Dictionary,point:Vector2,projectile:bool=false)->bool:
	var local:Vector2=point-door.pos
	var pad:=Vector2.ZERO if projectile else Vector2(10,7)
	for side in GATE_POST_SIDES:
		if Rect2(Vector2(side-32,-4)-pad,Vector2(64,10)+pad*2).has_point(local):return true
	for x in GATE_JAMB_X:
		if Rect2(Vector2(x,-10)-pad,Vector2(32,16)+pad*2).has_point(local):return true
	if door.id!="exit":return false
	var opened:bool=door_is_open("exit") and float(door.get("gate_amount",0))>.25
	var leaf:=Rect2(Vector2(-72,-8)-pad,Vector2(72 if opened else 144,12)+pad*2)
	return leaf.has_point(local)

func prepare_gate_jambs()->void:
	gate_junctions.prepare()
	for cell in hedge_trees.keys():
		if grid[cell.y][cell.x]!="#" or gate_junctions.pillar_cell(cell):hedge_trees.erase(cell)
	objects.assign(objects.filter(func(obj):
		if not obj.get("integrated_hedge",false):return true
		var cell:=Vector2i(obj.pos/TILE)
		return grid[cell.y][cell.x]=="#" and not gate_junctions.pillar_cell(cell)))
	for cell in berry_cells.keys():
		if grid[cell.y][cell.x]!="#" or gate_junctions.pillar_cell(cell):
			var id:String=berry_cells[cell];berry_cells.erase(cell)
			objects.assign(objects.filter(func(obj):return obj.kind!="berries" or obj.id!=id))

func movement_speed()->float:
	return SPEED*float({"rifle":.90,"rpg":.62}.get(held_item,1.0))

func move_player(delta: float, input: Vector2) -> void:
	moving = input.length()>0.1
	if not moving: return
	walk_facing=input.normalized()
	var before := player
	var motion := input.limit_length()*movement_speed()*delta
	if hedge_field!=null:motion=hedge_field.resist_motion(player,motion,input,delta)
	var next := player+Vector2(motion.x,0)
	if not blocked(next): player = next
	next = player+Vector2(0,motion.y)
	if not blocked(next): player = next
	var travelled := before.distance_to(player)
	stats.add(self,"distance",travelled)
	companion.record()
	stride_distance += travelled
	if stride_distance>=24.0:
		stride_distance=fmod(stride_distance,24.0)
		leave_footprint(input.normalized())
	step_clock -= delta
	if step_clock<=0:
		var cell := Vector2i(player/TILE)
		sfx("step_stone" if stone_surface(player) else "step_grass")
		step_clock = .31
	if not weapon.is_empty() and (level==4 or save_data.finished) and attack_flash<=0:aim=input.normalized()
	if not weapon.is_empty() and (level==4 or save_data.finished) and attack_flash>0:return
	if abs(input.x)>abs(input.y): direction = 1 if input.x<0 else 3
	else: direction = 0 if input.y<0 else 2

func _physics_process(delta: float) -> void:
	var previous_position:=player
	if playing and not transition and level!=1 and held_item=="flashlight":torch.drop_at_exit()
	if playing and not paused and not transition:update_vegetation(minf(delta,.04))
	# Simulation must not depend on audio, particles or HUD updating successfully.
	if reload_time>0 and playing and not paused:
		reload_time=maxf(0,reload_time-delta)
		if reload_time==0: magazine=30;sfx("reload")
	if not resting.is_empty():
		moving=false
		if joy_vector.length()>.2:stand_up()
	if resting.is_empty() and playing and not paused and not transition and task_time<=0:
		var previous_foot:=player
		move_player(delta,joy_vector if joy_active else Vector2.ZERO)
		release_at_gate(previous_foot)
	if level==2 and playing and not paused and not transition and not rotate_overlay.visible:
		var hazard_delta:=delta*BEAM_HAZARD_RATE
		var beam_hit:=beam_traps.step(hazard_delta)
		var drowned:=beam_pond.step(hazard_delta)
		companion.carry_on_pond()
		var crushed:=beam_crusher.tick(hazard_delta,previous_position)
		if beam_hit or drowned or crushed:
			retry_beam_hall()
			return
	if playing and not paused and not transition and ("gold_brocade" in save_data.wearing or "gold_mantle" in save_data.wearing):
		var heading:=aim if not weapon.is_empty() and (attack_flash>0 or rpg_windup>=0) else walk_facing
		royal_cloth.update(player-previous_position,heading,delta,"gold_brocade" in save_data.wearing,"gold_mantle" in save_data.wearing)

var room_theme_frames:=-1
func _process(delta: float) -> void:
	if persist_pending and time>=persist_soon_at:persist()
	if room_theme_frames>=0:
		room_theme_frames-=1
		if room_theme_frames<0:sync_room_theme()
	if playing and not paused and not transition and not rotate_overlay.visible and not save_data.finished:
		stats.track_time(self,delta)
	dig_quest.update(delta)
	note_flowers.update(delta)
	world_tools.update(delta)
	rune_stones.update()
	companion.update(delta)
	arena_save.update(delta)
	update_foliage_audio(delta)
	if playing and not paused:
		var previous := rpg_reload;rpg_reload=maxf(0,rpg_reload-delta)
		if previous>.3 and rpg_reload<=.3 and weapon=="rpg":sfx("rpg_load")
	rocket_audio.update(delta)
	for door in objects:
		if door.kind=="doorway":
			door.gate_amount=move_toward(float(door.get("gate_amount",0)),1.0 if door_is_open(str(door.id)) else 0.0,delta*2.5)
			if door.id=="exit" and door_is_open("exit"):resolve_gate_overlap(door)
	if level==2:beam_pond.age_prints(delta)
	for i in range(footprints.size()-1,-1,-1):
		footprints[i].life-=delta
		if footprints[i].life<=0:footprints.remove_at(i)
	for i in range(damage_numbers.size()-1,-1,-1):
		damage_numbers[i].life-=delta;damage_numbers[i].pos.y-=delta*30
		if damage_numbers[i].life<=0:damage_numbers.remove_at(i)
	# Browser visibility already suspends rendering; the DOM orientation gate
	# covers landscape. Never gate simulation on a JavaScriptBridge value:
	# its Variant conversion can disagree with native touch processing on WebKit.
	time += delta
	toast_time -= delta
	toast.visible = toast_time>0
	if gate_creak_delay>=0:
		gate_creak_delay-=delta
		if gate_creak_delay<0:sfx("gate_open")
	rifle_kick = maxf(0,rifle_kick-delta*23)
	shake = maxf(0,shake-delta*13)
	shake_offset = Vector2(sin(time*47),cos(time*53))*shake
	ambience_clock -= delta
	if ambience_clock<=0 and playing and not paused:
		sfx("birds" if level==0 else "crickets" if level==1 else "ambient")
		ambience_clock = 10.0 if level in ROOMS_0_1 else randf_range(7,13)
	if not paused and not transition and playing and not rotate_overlay.visible:
		update_food_hearts(delta)
		update_new_rooms(delta)
		update_tasks(delta)
		if level==5:
			update_plants(delta)
			garden_quest.update(delta)
			garden_lawn.update(delta)
		if not shots.is_empty():update_shots(delta)
		if level<6 and player.y < -HALL_SEAM:next_level()
		elif level>0 and player.y>grid.size()*TILE+HALL_SEAM:travel(level-1)
		camera = camera.lerp(camera_target(),1-exp(-delta*9))
		invincible = maxf(0,invincible-delta)
		attack_cd -= delta
		attack_flash = maxf(0,attack_flash-delta)
		if rpg_windup>=0:
			aim=rpg_aim
			direction=(1 if aim.x<0 else 3) if absf(aim.x)>absf(aim.y) else (0 if aim.y<0 else 2)
			rpg_windup-=delta
			if rpg_windup<0 and weapon=="rpg":attack(true)
		if attack_held and task_time<=0: attack()
		if level == 4 and not combat_done and battle.player_in_arena(): update_combat(minf(delta,0.04))
		if level==4:
			arena_barrier_lift=move_toward(arena_barrier_lift,1.0 if arena_exit_sealed() else 0.0,delta*2.2)
		interaction_clock-=delta
		if interaction_clock<=0:
			interaction_clock=.07;find_nearest();update_hud()
	for i in range(particles.size()-1,-1,-1):
		particles[i].life -= delta
		if particles[i].life<=0:particles.remove_at(i);continue
		if particles[i].get("physical_fx",false):
			scene_fx.step(particles[i],delta)
		elif particles[i].get("foliage",false):
			leaf_debris.step(particles[i],delta)
		else:
			particles[i].pos += particles[i].vel*delta
			particles[i].vel *= 0.98
	update_fog()
	queue_redraw()

func touch_button_at(node: Node, pos: Vector2) -> Button:
	var children := node.get_children()
	children.reverse()
	for child in children:
		var found := touch_button_at(child, pos)
		if found: return found
	if node is Button and node.is_visible_in_tree() and not node.disabled and node.get_global_rect().has_point(pos):
		return node
	return null

func _input(event: InputEvent) -> void:
	if debug_overlay != null and debug_overlay.handle_touch(event):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton or event is InputEventMouseMotion or event is InputEventScreenTouch or event is InputEventScreenDrag:
		last_ui_pointer_position=event.position
		last_ui_pointer_time=Time.get_ticks_msec()
	# Handle the active finger before GUI Controls consume iOS drag events.
	if playing and not paused and not transition and not rotate_overlay.visible:
		if event is InputEventScreenDrag and joy_active and event.index==joy_id:
			joy_vector = ((event.position-joy_origin)/52.0).limit_length()
			get_viewport().set_input_as_handled()
			return
		if event is InputEventScreenTouch and event.pressed and not joy_active and event.position.x<get_viewport_rect().size.x*0.48 and touch_button_at(root,event.position)==null:
			joy_active = true
			joy_id = event.index
			joy_origin = event.position
			joy_vector = Vector2.ZERO
			get_viewport().set_input_as_handled()
			return
	if event is InputEventScreenDrag and touch_scrolls.has(event.index):
		var sc = touch_scrolls[event.index].get_ref()
		if is_instance_valid(sc): sc.scroll_vertical -= int(event.relative.y)
		if absf(event.position.y-float(scroll_starts[event.index]))>9: touch_buttons.erase(event.index)
		get_viewport().set_input_as_handled()
		return
	if not event is InputEventScreenTouch: return
	if not event.pressed and event.index==drill_touch_id:
		drill_touch_id=-1;world_tools.stop_drill()
	touch_mode = true
	if not event.pressed and joy_active and event.index==joy_id:
		joy_active = false
		joy_vector = Vector2.ZERO
	if rotate_overlay.visible: return
	if event.pressed:
		var sc := scroll_at(modal,event.position) if is_instance_valid(modal) else null
		if sc:
			touch_scrolls[event.index] = weakref(sc)
			scroll_starts[event.index] = event.position.y
		var surface: Node = modal if paused and is_instance_valid(modal) else root
		var target := touch_button_at(surface,event.position)
		if target:
			haptic(12)
			sfx("ui")
			touch_buttons[event.index] = weakref(target)
			if target==attack_button: attack_held = true; attack()
			if target==action_button and held_item=="drill" and nearest<0:drill_touch_id=event.index;world_tools.start_drill()
			get_viewport().set_input_as_handled()
	elif touch_buttons.has(event.index):
		var target = touch_buttons[event.index].get_ref()
		touch_buttons.erase(event.index)
		attack_held = false
		if is_instance_valid(target) and target.is_visible_in_tree() and target.get_global_rect().has_point(event.position): target.pressed.emit()
		get_viewport().set_input_as_handled()

	if not event.pressed:
		touch_scrolls.erase(event.index)
		scroll_starts.erase(event.index)

func _unhandled_input(event: InputEvent) -> void:
	if paused or not playing: return
	if event is InputEventScreenTouch:
		touch_mode = true
		if event.pressed and event.position.x<get_viewport_rect().size.x*0.48 and not joy_active:
			joy_active = true
			joy_id = event.index
			joy_origin = event.position
			joy_vector = Vector2.ZERO
		elif not event.pressed and joy_active and event.index==joy_id:
			joy_active = false
			joy_vector = Vector2.ZERO
	if event is InputEventScreenDrag and joy_active and event.index==joy_id:
		joy_vector = ((event.position-joy_origin)/52).limit_length()

func available(obj: Dictionary) -> bool:
	if level==2 and obj.kind=="tree":return false
	if level==5 and obj.kind in garden_quest.KINDS:return garden_quest.available(obj)
	if level==5 and garden_quest.tree_needs_trim(obj):return held_item=="garden_shears"
	if obj.has("flight_start") and time<float(obj.flight_start)+float(obj.flight_duration):return false
	if dig_quest.owns(obj):return dig_quest.available(obj)
	if obj.kind=="fallen_tree":return false
	if obj.kind in CRATE_KINDS:return false
	if obj.kind.begins_with("weapon_") and level==4 and not weapon_crates.unlocked(str(obj.weapon)):return false
	if obj.kind=="letter_box":return true
	if obj.kind=="riddle_stone":return obj.id not in save_data.riddle_stones and (not obj.get("hidden_hedge",false) or obj.pos.distance_to(player)<=HIDDEN_REACH)
	if obj.kind=="medkit":return true
	if obj.kind=="flashlight_pedestal":return false
	if obj.kind=="cat_fish":return not save_data.cat_fish and not save_data.cat_tamed
	if obj.kind=="cat_hut":return not save_data.cat_tamed
	if obj.kind=="pet_cat":return corridor_row(floori(player.y/TILE)) and corridor_row(floori(obj.pos.y/TILE)) and save_data.cat_tamed and held_item.is_empty() and (nearest<0 or nearest>=objects.size() or objects[nearest].kind=="pet_cat")
	if obj.kind=="stats_stone":return true
	if level==6 and obj.kind=="stone" and (save_data.finished or obj.id in puzzle):return false
	if obj.get("integrated_tree",false):return world_tools.tree_target(obj) or obj.kind=="hedge_tree_apples"
	if obj.kind=="skull_relic":return save_data.get("house_open",false) and not save_data.get("skull_taken",false) and not save_data.get("skull_inserted",false)
	if obj.kind=="skull_stand":return true
	if obj.kind=="house_door":return not obj.get("opened",false)
	if obj.kind in FINAL_TOOL_KINDS:return save_data.finished and obj.kind not in save_data.get("world_kit",[]) and held_item!=obj.kind
	if obj.kind=="secret_book":return true
	if world_tools.tree_target(obj) or world_tools.flower_target(obj) or obj.kind=="hedge_target":return true
	if obj.kind=="gate_key":return int(obj.room) not in save_data.gate_keys and int(obj.room) not in save_data.open_gates and (level!=5 or garden_mission_ready())
	if obj.kind=="accessory":return obj.accessory not in save_data.wearing and (obj.get("dropped_accessory",false) or obj.accessory not in save_data.accessories)
	if obj.kind=="doorway":return obj.id=="exit" and not door_is_open("exit")
	if obj.id in SEAT_KINDS:return true
	if obj.id=="rake": return held_item!="rake"
	if obj.get("hidden_hedge",false) and obj.pos.distance_to(player)>HIDDEN_REACH:return false
	if obj.kind in FRUIT_KINDS: return obj.id not in save_data.eaten
	if obj.id=="flashlight": return level==1 and held_item!="flashlight"
	if obj.id=="shovel": return held_item!="shovel"
	var id: String = obj.id
	if id.is_empty(): return false
	if id == "crossing": return id not in save_data.letters
	if id == "courage": return combat_done and id not in save_data.letters
	if id == "garden": return garden_mission_ready() and id not in save_data.letters
	if obj.kind == "note": return id not in save_data.letters
	if id == "can": return held_item!="can"
	if id == "fertilizer": return not has_fertilizer
	if obj.kind == "sprout": return id not in watered or held_item=="rake"
	return true

func required_flower_count() -> int:
	var count:=0
	for id in range(GARDEN_BEDS):
		if str(id) in watered:count+=1
	return count

func required_flowers_ready() -> bool:return required_flower_count()==GARDEN_BEDS

func garden_mission_ready() -> bool:
	return required_flowers_ready() and garden_quest.ready()

func garden_goal_advanced() -> void:
	if not garden_mission_ready():return
	if "garden" in save_data.letters:spawn_gate_key("garden")
	else:notify(tx("garden_chores_done"))

func interaction_reachable(obj: Dictionary) -> bool:
	if obj.kind=="cat_hut":return companion.can_feed(obj)
	var target:Vector2=obj.pos
	var length:=player.distance_to(target)
	var embedded:bool=obj.get("hidden_hedge",false) or obj.kind in EMBEDDED_KINDS or (world_tools.tree_target(obj) and obj.get("integrated_hedge",false))
	for step in range(1,ceili(length/2)):
		var point:=player.lerp(target,float(step)*2/maxf(length,1))
		var cell:=Vector2i(point/TILE)
		if cell.y<0 or cell.y>=grid.size():
			if corridor_floor_point(point):continue
			return false
		if cell.x<0 or cell.x>=grid[0].length():return false
		if hedge_field!=null:
			if hedge_field.blocks(point):
				# Reach into the near face for fruit/hidden letters, never through the wall.
				return embedded and hedge_field.blocks(target) and point.distance_to(target)<=22
		elif grid[cell.y][cell.x]=="#":return false
	return true

func find_nearest() -> void:
	world_tools.refresh_targets()
	companion.refresh_target()
	nearest = -1
	if level==5 and held_item=="garden_basket":
		var table:=garden_quest.nearby_table()
		if table>=0 and available(objects[table]) and interaction_reachable(objects[table]):
			nearest=table
			return
	var distance_squared:=95.0*95.0
	for i in range(objects.size()):
		if objects[i].kind=="pet_cat":continue
		var d:=player.distance_squared_to(objects[i].pos)
		var reach:=95.0 if objects[i].kind=="cat_hut" else 79.0
		if d<distance_squared and d<reach*reach and available(objects[i]) and interaction_reachable(objects[i]):
			distance_squared=d
			nearest=i

	if nearest<0 and held_item.is_empty():
		for i in range(objects.size()):
			if objects[i].kind=="pet_cat" and available(objects[i]) and player.distance_to(objects[i].pos)<60 and interaction_reachable(objects[i]):nearest=i;break

func item_name(obj: Dictionary) -> String:
	if level==5 and obj.kind in garden_quest.KINDS:return garden_quest.item_name(obj)
	if level==5 and garden_quest.tree_needs_trim(obj):return ""
	if dig_quest.owns(obj):return dig_quest.name_for(obj)
	if obj.kind=="letter_box":return tx("journal_title")
	if obj.kind=="riddle_stone":return rune_stones.name_for(obj)
	if obj.kind=="medkit":return tx("item_medkit")
	if obj.kind in ["cat_fish","cat_hut","pet_cat","stats_stone"]:return tx("item_"+obj.kind)
	if obj.kind=="secret_book":return tx("secret_book_name")
	if obj.kind in ["axe","shears","drill"]:return tx("item_"+obj.kind)
	if world_tools.tree_target(obj):return tx("item_tree")
	if world_tools.flower_target(obj):return tx("item_flower")
	if obj.kind=="hedge_target":return tx("item_hedge")
	if obj.kind=="skull_relic":return tx("item_skull")
	if obj.kind=="skull_stand":return tx("item_skull_stand")
	if obj.kind=="house_door":return tx("item_house_door")
	if obj.kind=="gate_key":return tx("item_gate_key")
	if obj.kind=="accessory":return tx("accessory_"+str(obj.accessory))
	if obj.kind.begins_with("rack_") or obj.kind.begins_with("weapon_"):
		var weapon_name:String=obj.get("weapon",str(obj.id))
		return tx("weapon_"+weapon_name)
	if obj.kind in ["note","note_open"]:return tx("item_letter")
	if obj.kind=="chest":return tx("item_final_chest") if obj.id=="final" else tx("item_chest")
	if obj.kind=="berries":return tx("item_berries")
	if obj.kind=="tree_apples":return tx("item_apple")
	if obj.kind in ["doorway","arch"]:return tx("item_gate")
	if obj.id in ["can","rake","fertilizer","shovel","flashlight","well"]:return tx("item_"+str(obj.id))
	if obj.id=="seat":return tx("item_bench")
	if obj.id=="swing":return tx("item_swing")
	if level==6 and obj.kind=="stone":return tx("item_puzzle_reset") if obj.id=="puzzle_reset" else rune_stones.name_for(obj)
	return ""

func item_display_position(obj: Dictionary) -> Vector2:
	var pos:Vector2=obj.pos
	if obj.has("flight_start"):
		var t:=clampf((time-float(obj.flight_start))/float(obj.flight_duration),0,1)
		return Vector2(obj.flight_from).lerp(pos,1-pow(1-t,2))+Vector2(0,-sin(t*PI)*60) if t<1 else pos
	if obj.kind=="skull_relic":pos.y-=46
	if obj.kind=="gate_key" and obj.has("key_origin"):
		var t:=clampf((time-float(obj.get("rise_start",time-1)))/.55,0,1)
		pos=Vector2(obj.key_origin).lerp(pos,smoothstep(0,1,t))+Vector2(0,-sin(t*PI)*30)
	elif obj.kind in LIFTED_DISPLAY_KINDS and not obj.get("buried_stone",false):pos.y+=sin(time*2)*2
	elif obj.kind=="note" and obj.id!="buried":pos.y+=sin(time*2+pos.x)*4+25*(1-clampf((time-float(obj.get("rise_start",time-1)))/.45,0,1))
	return pos

func item_visual_bounds(obj: Dictionary) -> Rect2:
	var garden_shears:bool=obj.kind=="garden_shears"
	if level==5 and not garden_shears and (obj.kind in garden_quest.KINDS or garden_quest.tree_needs_trim(obj)):return garden_quest.bounds(obj)
	var position:Vector2=item_display_position(obj)
	if obj.kind=="berries" and hedge_field!=null:
		var bounds:=Rect2()
		for index in hedge_field.near_ids(position,52):
			if hedge_field.crowns[index].berry!=obj.id:continue
			var pose:Vector3=hedge_field.draw_poses.get(index,Vector3.ZERO)
			var part:=Rect2(Vector2(pose.x,pose.y)-Vector2.ONE*pose.z,Vector2.ONE*pose.z*2)
			bounds=bounds.merge(part) if bounds.has_area() else part
		if bounds.has_area():return bounds
	if obj.get("integrated_hedge",false):return Rect2(position+Vector2(-32,-96),Vector2(64,80))
	if obj.kind in ["doorway","arch"]:return Rect2(position+Vector2(-100,-90),Vector2(200,90))
	if obj.kind=="quest_tree":return Rect2(position+Vector2(-64,-172),Vector2(128,192))
	var name:String=rune_stones.texture(obj) if obj.kind=="riddle_stone" or (level==6 and obj.kind=="stone") else "house_door_open" if obj.kind=="house_door" and obj.get("opened",false) else "accessory_"+str(obj.accessory) if obj.kind=="accessory" else ("flashlight" if obj.get("ground_tool",false) else "flashlight_rest") if obj.kind=="stand_flashlight" else obj.kind
	if name=="quest_axe":name="axe"
	if garden_shears:name="shears"
	if name=="quest_pebble":name+="%d"%int(obj.get("stone_variant",0))
	if not sprites.has(name):return Rect2(position-Vector2(24,32),Vector2(48,32))
	if not label_sprite_bounds.has(name):
		var id:int=sprites[name]
		label_sprite_bounds[name]=Rect2(label_atlas_pixels.get_region(Rect2i(id%16*32,id/16*48,32,48)).get_used_rect())
	var source:Rect2=label_sprite_bounds[name]
	if obj.get("ground_tool",false):
		var local:=Rect2((source.position*2-Vector2(32,86))*.65+Vector2(0,20),source.size*1.3)
		var result:=Rect2(position+local.position.rotated(float(obj.get("ground_angle",PI/2))),Vector2.ZERO)
		for corner in [local.position,local.position+Vector2(local.size.x,0),local.end,local.position+Vector2(0,local.size.y)]:result=result.expand(position+corner.rotated(float(obj.get("ground_angle",PI/2))))
		return result
	var scale_factor:=TABLE_TOOL_SCALE if obj.get("on_table",false) or garden_shears else .65 if obj.kind in DIG_TOOL_KINDS else 3.0 if obj.kind=="chest" and obj.id=="final" else .5 if obj.kind=="gate_key" else .7 if obj.kind=="skull_relic" else 2.0 if obj.kind=="house_door" else 1.0
	var bounds:=Rect2(position+(source.position*2-Vector2(32,86))*scale_factor,source.size*2*scale_factor)
	if level==6 and obj.kind=="stone":bounds=bounds.expand(position+Vector2(0,-60))
	return bounds

func draw_item_names() -> void:
	if not playing or paused:return
	var candidates:Array[Dictionary]=[]
	for obj in objects:
		if obj.pos.distance_squared_to(player)>95*95 or not available(obj) or not interaction_reachable(obj):continue
		var text:=item_name(obj)
		if text.is_empty():continue
		var bounds:=item_visual_bounds(obj)
		var p:=screen(Vector2(bounds.get_center().x,bounds.position.y)-Vector2(0,8)).round()
		var width:=ceilf(minf(240,body_font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x))+8
		var box:=Rect2(p+Vector2(-width/2,-16),Vector2(width,21))
		candidates.append({"box":box,"p":p,"text":text,"distance":obj.pos.distance_squared_to(player)})
	candidates.sort_custom(func(a,b):return a.distance<b.distance)
	var occupied:Array[Rect2]=[]
	for candidate in candidates:
		var box:Rect2=candidate.box
		if occupied.any(func(other):return other.intersects(box)):continue
		occupied.append(box)
		var p:Vector2=candidate.p;var text:String=candidate.text
		# Neutral translucent backing only; text keeps full opacity.
		draw_rect(box,Color(.3,.3,.3,.25))
		draw_string(body_font,p+Vector2(-120,0),text,HORIZONTAL_ALIGNMENT_CENTER,240,16,CREAM)

func action_text(obj: Dictionary) -> String:
	if level==5 and obj.kind in garden_quest.KINDS:return garden_quest.action_text(obj)
	if level==5 and garden_quest.tree_needs_trim(obj):return tx("snip_plant")
	if dig_quest.owns(obj):return dig_quest.action_for(obj)
	if obj.kind=="letter_box":return tx("read_letter")
	if obj.kind=="riddle_stone":return tx("pickup_rune")
	if obj.kind=="medkit":return tx("use_medkit")
	if obj.kind=="cat_fish":return tx("take_fish")
	if obj.kind=="cat_hut":return tx("feed_cat" if save_data.cat_fish else "meet_cat")
	if obj.kind=="pet_cat":return tx("pet_cat_action")
	if obj.kind=="stats_stone":return tx("read_statistics")
	if obj.kind=="secret_book":return tx("read_book")
	if obj.kind in ["axe","shears","drill"]:return tx("pickup_"+obj.kind)
	if world_tools.tree_target(obj):return tx("chop_tree")
	if world_tools.flower_target(obj) or obj.kind=="hedge_target":return tx("snip_plant")
	if obj.kind=="sprout" and held_item=="rake" and int(plants.get(obj.id,{}).get("stage",0))>=FLOWER_STAGE_FULL:return tx("uproot_flower")
	if obj.kind=="skull_relic":return tx("take_skull")
	if obj.kind=="skull_stand":return tx("write_reply") if save_data.get("skull_inserted",false) else tx("insert_skull")
	if obj.kind=="house_door":return tx("open_house_door")
	if obj.kind=="gate_key":return tx("pickup_gate_key")
	if obj.kind=="accessory":return tx("wear_accessory")
	if not resting.is_empty():return tx("stand_action")
	if obj.id=="seat": return tx("sit_action")
	if obj.id=="swing": return tx("swing_action")
	if obj.id=="rake": return tx("pickup_rake")
	if obj.kind in ["berries","tree_apples"]: return tx("eat_apple") if obj.kind=="tree_apples" else tx("eat_berries")
	if obj.id=="flashlight": return tx("pickup_flashlight")
	if obj.id=="shovel": return tx("pickup_shovel")
	if str(obj.id).begins_with("drop_"):return tx("pickup_prefix")+str({"rpg":tx("weapon_rpg"),"rifle":tx("weapon_rifle"),"sword":tx("weapon_sword")}.get(obj.weapon,obj.weapon))
	if obj.id=="fertilizer": return tx("pickup_fertilizer")
	if obj.id == "exit": return tx("open_gate") if level in save_data.gate_keys or door_is_open("exit") or not room_letters_complete() else tx("gate_key_action")
	if obj.id == "well": return tx("fill_water")
	if obj.id == "can": return tx("pickup_can")
	if obj.kind == "sprout":
		if obj.id not in save_data.cleaned: return tx("clean_bed")
		if obj.id not in fertilized: return tx("fertilize_bed")
		if float(plants.get(obj.id,{}).get("remaining",0))>0: return tx("plant_growing")
		return tx("water_action")
	if obj.id == "final": return tx("open_chest")
	if level==6 and obj.kind=="stone":return tx("puzzle_reset_action") if obj.id=="puzzle_reset" else tx("press_rune") if obj.id in save_data.riddle_inserted else tx("insert_rune")
	return tx("read_letter")

func interact() -> void:
	if paused or transition: return
	if not resting.is_empty(): stand_up();return
	if task_time>0:return
	if nearest>=0 and dig_quest.use(objects[nearest]):return
	if new_bed_action_ready():world_tools.make_bed();return
	if level==5 and nearest>=0 and garden_quest.tree_needs_trim(objects[nearest]):
		if interaction_reachable(objects[nearest]):garden_quest.trim_tree(objects[nearest])
		return
	if nearest>=0 and world_tools.use_object(objects[nearest]):return
	if held_item=="drill" and nearest<0:return
	if level==3 and held_item=="shovel" and task_time<=0 and nearest<0:
		dig_here()
		return
	if nearest<0:
		if garden_quest.can_eat_basket():garden_quest.eat_basket()
		return
	var obj := objects[nearest]
	if not interaction_reachable(obj):find_nearest();return
	var id: String = obj.id
	if task_time>0: return
	if level==5 and obj.kind in garden_quest.KINDS:
		garden_quest.interact(obj);return
	if companion.interact(obj):find_nearest();return
	if obj.kind=="riddle_stone":rune_stones.collect(obj);return
	if obj.kind=="medkit":
		if health>=8:notify(tx("health_full"));return
		save_data.arena_medkit_claimed=true
		health=8;objects.erase(obj);burst(player,12,Color("a9e7b6"));sfx("chime");notify(tx("medkit_used"));find_nearest();persist();return
	if obj.kind=="letter_box":show_letter_stack(obj);return
	if obj.kind=="stats_stone":stats.show(self);return
	if obj.kind in ["axe","shears","drill"]:world_tools.pickup(obj.kind);return
	if obj.kind=="secret_book":show_secret_book();return
	if obj.kind=="skull_relic":
		save_data.skull_taken=true;persist();sfx("chime");notify(tx("skull_collected"));find_nearest();return
	if obj.kind=="skull_stand":
		if not save_data.get("skull_inserted",false):
			if not save_data.get("skull_taken",false):notify(tx("skull_missing"));return
			save_data.skull_taken=false;save_data.skull_inserted=true;persist();sfx("chest");burst(obj.pos,12,PINK)
		open_reply_letter();return
	if obj.kind=="house_door":
		obj.opened=true;save_data.house_open=true;persist();sfx("gate_open");find_nearest();return
	if obj.kind=="gate_key":
		if int(obj.room) not in save_data.gate_keys:save_data.gate_keys.append(int(obj.room))
		objects.erase(obj);persist();sfx("chime");notify(tx("gate_key_found"));find_nearest();return
	if obj.kind=="accessory":
		collect_accessory(str(obj.accessory));return
	if id in ["seat","swing"]:
		resting=id;rest_anchor=obj.pos;player=obj.pos+Vector2(0,8);direction=2;joy_active=false;joy_vector=Vector2.ZERO
		moving=false;attack_held=false;attack_flash=0;rifle_kick=0;rpg_windup=-1
	elif id in ["rake","can","fertilizer","shovel","flashlight","quest_axe","pickaxe"]:
		equip_tool(id);persist();sfx("ui")
	elif obj.kind in ["berries","tree_apples"]:
		eat_fruit("berries" if obj.kind=="berries" else "apples",id)
	elif id=="exit":
		if not door_is_open("exit"):use_exit()
	elif id=="back":return
	elif id.begins_with("drop_"):
		return_held_tool()
		var previous := weapon
		held_item=str(obj.weapon)
		weapon=obj.weapon
		objects.erase(obj)
		save_data.loose_weapons=save_data.loose_weapons.filter(func(d):return d.id!=id)
		if not previous.is_empty():
			var dropped := {"kind":"weapon_"+previous,"id":"drop_"+previous+"_"+str(Time.get_ticks_msec()),"weapon":previous,"room":level,"pos":player+Vector2(0,25),"solid":false}
			objects.append(dropped)
			var saved := dropped.duplicate();saved.pos=[dropped.pos.x,dropped.pos.y];save_data.loose_weapons.append(saved)
		persist()
		# Weapon pickup hints are optional in the live edition content.
		var help:=str(content.get("ui",{}).get(weapon+"_help",{}).get("text","")).strip_edges()
		if not help.is_empty():notify(help)
	elif id=="well":
		if not garden_can: notify(tx("can_required"))
		else: begin_task("fill",obj.pos,2.4)
	elif obj.kind=="sprout":
		if id not in save_data.cleaned:
			if not save_data.rake: notify(tx("rake_required"))
			else: begin_task("rake:"+id,obj.pos,1.0)
		elif id not in fertilized:
			if not has_fertilizer: notify(tx("fertilizer_required"))
			else:
				begin_task("fertilize:"+id,obj.pos,1.6)
				persist()
		elif float(plants.get(id,{}).get("remaining",0))>0: notify(tx("plant_wait"))
		elif not garden_can: notify(tx("can_location"))
		elif water==0: notify(tx("water_empty"))
		else:
			var plant:Dictionary=plants.get(id,{"stage":0})
			if plant.get("withered",false):plant.absorbed_fertilizer=true
			plant.remaining=-1.0
			plant.erase("withered")
			plants[id]=plant
			begin_task("water:"+id,obj.pos,2.2)
	elif id=="final":
		check_riddle_chest()
	elif level==6 and obj.kind=="stone":
		rune_stones.use_socket(id,obj.pos)
	else: collect(id)
	find_nearest()

func stand_up() -> void:
	player=rest_anchor+Vector2(0,46);resting="";companion.resume_after_rest()

func sync_hands() -> void:
	garden_can=held_item=="can";save_data.garden_can=garden_can
	has_fertilizer=held_item=="fertilizer";save_data.has_fertilizer=has_fertilizer
	save_data.rake=held_item=="rake";save_data.shovel=held_item=="shovel";save_data.flashlight=held_item=="flashlight"
	var previous_weapon:=weapon
	weapon=held_item if held_item in ["sword","rifle","rpg"] else ""
	if save_data.finished and not weapon.is_empty() and weapon not in save_data.world_kit:save_data.world_kit.append(weapon)
	if previous_weapon!=weapon:attack_held=false;attack_flash=0;rpg_windup=-1;rifle_kick=0

func return_held_tool(force_drop:bool=false,drop_at:Vector2=Vector2.INF) -> void:
	world_tools.stop_drill()
	var point:=item_drop_spot(player+Vector2(0,26)) if drop_at==Vector2.INF else drop_at
	if held_item=="flashlight":torch.drop(point);return
	if held_item in garden_quest.TOOLS:garden_quest.drop(point);return
	world_tools.drop_held(force_drop,point)
	if held_item in ["sword","rifle","rpg"]:
		if save_data.finished and not force_drop:
			if held_item not in save_data.world_kit:save_data.world_kit.append(held_item)
			held_item="";sync_hands();return
		save_data.world_kit.erase(held_item)
		var dropped := {"kind":"weapon_"+held_item,"id":"drop_"+held_item+"_"+str(Time.get_ticks_usec()),"weapon":held_item,"room":level,"pos":point,"solid":false}
		objects.append(dropped)
		var saved := dropped.duplicate();saved.pos=[dropped.pos.x,dropped.pos.y];save_data.loose_weapons.append(saved)
		held_item="";weapon="";sync_hands()
	if held_item in ["rake","can","fertilizer","shovel","flashlight","quest_axe","pickaxe"]:
		for obj in objects:
			if obj.id==held_item:
				obj.ground_tool=true
				obj.pos=point
				save_data.tool_positions[str(level)+":"+held_item]=[obj.pos.x,obj.pos.y]
		held_item="";sync_hands()

func item_drop_spot(origin:Vector2)->Vector2:
	for offset in [Vector2.ZERO,Vector2(28,0),Vector2(-28,0),Vector2(0,28),Vector2(0,-28),Vector2(28,28),Vector2(-28,28)]:
		var point:Vector2=origin+offset
		if not (valid_ground(point) or corridor_floor_point(point)) or blocked(point):continue
		var occupied:=objects.any(func(o):
			if o.pos.distance_squared_to(point)>=26*26:return false
			if level==5 and o.kind in garden_quest.TOOLS:return garden_quest.visible(o)
			return o.id!=held_item and (o.kind in ["note","accessory","medkit","gate_key","cat_fish","stand_flashlight","axe","shears","drill"] or o.id in ["can","rake","fertilizer","shovel"] or o.kind.begins_with("weapon_")))
		if not occupied:return point
	return accessory_drop_position(origin)

func drop_current_item()->void:
	if paused or task_time>0 or transition:return
	attack_held=false;attack_flash=0;rpg_windup=-1
	return_held_tool(true);persist();find_nearest();update_hud()
func room_bound_item()->bool:
	return held_item in garden_quest.TOOLS or held_item in ["can","rake","fertilizer","shovel","flashlight","quest_axe","pickaxe"] or (held_item in ["sword","rifle","rpg"] and not save_data.finished)
func room_drop_point(north:bool)->Vector2:
	return player
func release_at_gate(previous_foot:Vector2=Vector2.INF)->void:
	if not room_bound_item():return
	var north_center:float=(15.5 if level==0 else 13.5)*TILE
	var north:bool=level<6 and door_is_open("exit") and player.y<5.3*TILE and walk_facing.y<-.05 and player.x>north_center+10 and player.x<north_center+72
	if north:
		var doors:=objects.filter(func(obj):return obj.kind=="doorway" and obj.id=="exit")
		north=not doors.is_empty() and float(doors[0].get("gate_amount",0))>=.25
	var south:bool=level>0 and level-1 in save_data.open_gates and door_is_open("back") and not arena_exit_sealed() and player.y>(grid.size()-5.3)*TILE and walk_facing.y>.05 and absf(player.x-13.5*TILE)<72
	# A tool is released when crossing out through the gate, not merely for
	# standing in its corridor while facing outward (for example at the torch).
	if previous_foot!=Vector2.INF:
		north=north and previous_foot.y>=5.3*TILE and player.y<5.3*TILE
		south=south and previous_foot.y<=(grid.size()-5.3)*TILE and player.y>(grid.size()-5.3)*TILE
	if north or south:
		return_held_tool(false,player);persist();find_nearest()

func equip_tool(id: String) -> void:
	if id=="flashlight" and level!=1:return
	return_held_tool()
	held_item=id;sync_hands()

func has_maze_letters() -> bool:
	for id in REQUIRED:
		if id not in save_data.letters: return false
	return true

func room_letters_complete() -> bool:
	match level:
		0:return has_maze_letters()
		1:return dark_letters_found()
		2:return "crossing" in save_data.letters
		3:return "buried" in save_data.letters
		4:return "courage" in save_data.letters
		5:return "garden" in save_data.letters and garden_mission_ready()
	return false

func key_letter_candidates() -> Array:
	return [REQUIRED,["shade_1","shade_2","shade_3"],["crossing"],["buried"],["courage"],["garden"],[]][level]

func gate_key_position(source: Vector2) -> Vector2:
	for offset in [Vector2(56,8),Vector2(-56,8),Vector2(0,56),Vector2(0,-56),Vector2(40,40),Vector2(-40,40),Vector2(40,-40),Vector2(-40,-40)]:
		var point:Vector2=source+offset
		if valid_ground(point) and not blocked(point):return point
	return accessory_drop_position(source+Vector2(0,60))

func spawn_gate_key(letter_id: String, animated: bool = true) -> void:
	if level>=6 or not room_letters_complete() or door_is_open("exit") or level in save_data.gate_keys or save_data.gate_key_drops.has(str(level)):return
	var source:=player
	for obj in objects:
		if obj.id==letter_id:source=obj.pos;break
	var pos:=gate_key_position(source)
	save_data.gate_key_drops[str(level)]={"letter":letter_id,"pos":[pos.x,pos.y]}
	objects.append({"kind":"gate_key","id":"gate_key_"+str(level),"room":level,"pos":pos,"solid":false,"key_origin":source,"rise_start":time if animated else time-1})

func restore_gate_key() -> void:
	objects.assign(objects.filter(func(obj):return obj.kind!="gate_key"))
	if level>=6 or door_is_open("exit") or level in save_data.gate_keys:return
	if not save_data.gate_key_drops.has(str(level)) and room_letters_complete():
		var source:=""
		for id in save_data.letters:
			if id in key_letter_candidates():source=id
		spawn_gate_key(source,false)
		return
	if save_data.gate_key_drops.has(str(level)):
		var drop:Dictionary=save_data.gate_key_drops[str(level)]
		objects.append({"kind":"gate_key","id":"gate_key_"+str(level),"room":level,"pos":Vector2(drop.pos[0],drop.pos[1]),"solid":false})

func normalize_dig_site() -> void:
	if level!=3 or not save_data.buried_exposed or save_data.dig_target.size()!=2:return
	var pos:=Vector2(save_data.dig_target[0],save_data.dig_target[1])
	var notes:Array=objects.filter(func(obj):return obj.id=="buried")
	for index in range(1,notes.size()):objects.erase(notes[index])
	if notes.is_empty():objects.append({"kind":"note","id":"buried","pos":pos,"solid":false})
	else:notes[0].pos=pos

func garden_need(bed: Dictionary) -> String:
	var id:String=bed.id
	if task_time>0 and task_target==bed.pos:return ""
	if id not in save_data.cleaned:return "rake"
	if id not in fertilized:return "fertilizer"
	if float(plants.get(id,{}).get("remaining",0))>0:return ""
	if int(plants.get(id,{}).get("stage",0))<FLOWER_STAGE_FULL:return "water"
	return ""

func draw_garden_needs() -> void:
	if level!=5:return
	for bed in objects:
		if bed.kind!="sprout":continue
		var kind:=garden_need(bed)
		if kind.is_empty():continue
		var plant_name:String=world_tools.bed_plant(bed.id)
		if plant_name.is_empty():plant_name="bed_empty"
		if not label_sprite_bounds.has(plant_name):
			var plant_id:int=sprites[plant_name]
			label_sprite_bounds[plant_name]=Rect2(label_atlas_pixels.get_region(Rect2i(plant_id%16*32,plant_id/16*48,32,48)).get_used_rect())
		var top:float=bed.pos.y+(label_sprite_bounds[plant_name].position.y*2-86)*(.9+float(world_tools.variant(bed.id))*.035)
		var pos:=screen(Vector2(bed.pos.x,top-42+sin(time*2.2+float(world_tools.variant(bed.id)))*3)).round()
		if not get_viewport_rect().grow(45).has_point(pos):continue
		draw_garden_need(kind,pos)
		var plant:Dictionary=plants.get(bed.id,{})
		if kind=="water" and int(plant.get("stage",0))>0:
			var dry_fraction:=clampf(float(plant.get("dry_in",SPROUT_DRY_TIME))/SPROUT_DRY_TIME,0,1)
			var meter:=Rect2(pos+Vector2(-15,43),Vector2(30,5))
			draw_rect(meter,INK)
			draw_rect(Rect2(meter.position+Vector2.ONE,Vector2(roundf(28*dry_fraction),3)),Color("e7ad84"))

# Badge art of one garden need (made once, at loading by warm_up_runtime).
func garden_need_badge(kind:String)->Dictionary:
	if not garden_need_art.has(kind):
		var name:="need_"+kind
		var source:Image
		if sprites.has(name):
			var id:int=sprites[name]
			source=label_atlas_pixels.get_region(Rect2i(id%16*32+4,id/16*48+16,24,28))
		else:source=garden_quest.hint_source(kind)
		var border:=Image.create(26,30,false,Image.FORMAT_RGBA8)
		for y in range(source.get_height()):
			for x in range(source.get_width()):
				if source.get_pixel(x,y).a<.2:continue
				for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
					border.set_pixelv(Vector2i(x+1,y+1)+offset,Color("fff3a6"))
		garden_need_art[kind]={"texture":ImageTexture.create_from_image(source),"outline":ImageTexture.create_from_image(border)}
	return garden_need_art[kind]

func draw_garden_need(kind:String,pos:Vector2)->void:
	if not get_viewport_rect().grow(45).has_point(pos):return
	var art:Dictionary=garden_need_badge(kind)
	var box:=Rect2(pos-Vector2(19.5,1.5),Vector2(39,45))
	for offset in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
		draw_texture_rect(art.outline,Rect2(box.position+offset,box.size),false,Color(.2,.13,.25))
	draw_texture_rect(art.outline,box,false)
	draw_texture_rect(art.texture,Rect2(pos-Vector2(18,0),Vector2(36,42)),false)
	var arrow:=pos+Vector2(0,38)
	draw_colored_polygon(PackedVector2Array([arrow+Vector2(-5,-3),arrow+Vector2(5,-3),arrow+Vector2(0,3)]),Color("ffe4a8"))

func use_exit(walking: bool = false) -> void:
	if transition:return
	if level_complete() and level<6 and not door_is_open("exit"):
		if walking:return
		if level not in save_data.gate_keys:notify(tx("gate_key_required"));return
		save_data.gate_keys.erase(level)
		save_data.gate_key_drops.erase(str(level))
		save_data.open_gates.append(level);persist();sfx("gate_unlock");gate_creak_delay=.14;haptic(30)
		if OS.has_feature("web") and not debug_mode:
			JavaScriptBridge.eval("void window.gardenGateOpened?.(%d)" % level)
		for door in objects:
			if door.kind=="doorway" and door.id=="exit":door.unlock_time=time
		return
	if level==0 and not has_maze_letters(): notify(tx("maze_notes_required"))
	elif level==1 and not dark_letters_found(): notify(tx("darkness_notes_required"))
	elif level==2 and "crossing" not in save_data.letters: notify(tx("gate_key_required"))
	elif level==3 and "buried" not in save_data.letters: notify(tx("buried_note_required"))
	elif level==4 and "courage" not in save_data.letters: notify(tx("combat_note_required"))
	elif level==5 and not level_complete():
		if not garden_quest.chores_ready() or not required_flowers_ready():notify(tx("garden_chores_required"))
	elif level<6: next_level()
	if player.y<3*TILE: player.y=3.2*TILE

func next_level() -> void:
	if level>=6 or not door_is_open("exit"): return
	if level not in save_data.completed_levels: save_data.completed_levels.append(level)
	travel(level+1)

func finish_game() -> void:
	chest_open = true
	puzzle.assign(save_data.riddle_order);save_data.riddle_input=puzzle.duplicate()
	shake = 14
	haptic(100)
	sfx("chest")
	save_data.finished = true
	if 6 not in save_data.completed_levels: save_data.completed_levels.append(6)
	persist()
	sfx()
	paused = true
	for obj in objects:
		if obj.id=="final": burst(obj.pos,65,PINK)
	var tween := create_tween()
	tween.tween_interval(2.1)
	tween.tween_callback(show_card)

func update_hud() -> void:
	if not is_instance_valid(objective): return
	if nearest>=objects.size() or (nearest>=0 and not available(objects[nearest])):nearest=-1
	objective.text = tx(TITLES[level])
	enemy_wave_bar.visible = playing and level==4 and wave>0 and not combat_done and (not enemies.is_empty() or not pending_spawns.is_empty())
	toast.position.y = 198 if enemy_wave_bar.visible else 146
	if enemy_wave_bar.visible:
		enemy_count_progress.max_value = battle.WAVES[clampi(wave-1, 0, battle.WAVE_COUNT-1)].size()
		enemy_count_progress.value = enemies.size()+pending_spawns.size()
		enemy_count_label.text = str(enemies.size()+pending_spawns.size())
	action_button.disabled = task_time>0
	var can_make_bed:=new_bed_action_ready()
	var can_eat:=garden_quest.can_eat_basket()
	action_button.visible = (nearest>=0 or can_make_bed or can_eat or (level==3 and save_data.shovel) or (held_item=="drill" and world_tools.soil(world_tools.ground_point()))) and playing
	if can_make_bed:action_button.text=tx("new_bed_action")
	elif nearest>=0:action_button.text=action_text(objects[nearest])
	elif can_eat:action_button.text=tx("eat_berries")
	if level==3 and held_item=="shovel" and nearest<0: action_button.text=tx("dig_action") if task_time<=0 else tx("digging_progress")
	if held_item=="drill" and nearest<0:action_button.text=tx("drill_action")
	update_action_icon()
	fit_button_text(action_button)
	switch_button.visible = playing and not save_data.get("world_kit",[]).is_empty()
	drop_button.visible=playing and not held_item.is_empty()
	drop_button.disabled=task_time>0
	eat_basket_button.visible=playing and can_eat and nearest>=0
	eat_basket_button.disabled=task_time>0
	switch_button.disabled=task_time>0
	attack_button.visible = playing and ((level==4 and wave>0 and not combat_done) or (save_data.finished and not weapon.is_empty()))
	hint.text = ""

func notify(text: String) -> void:
	toast.text = text
	toast_time = 4.0

func burst(pos: Vector2, count: int, color: Color) -> void:
	for i in range(count*2):
		if particles.size()>=420: break
		particles.append({"pos":pos+Vector2(0,-22),"vel":Vector2(randf_range(-65,65),randf_range(-100,20)),"life":randf_range(.7,1.6),"color":color,"heart":i%4==0})

func spawn_wave() -> void:
	wave += 1
	prepared_wave=0
	poison_zones.clear()
	wave_timer = 3.0
	battle.spawn()
	weapon_crates.install(true)
	persist()

func update_combat(delta: float) -> void:
	battle.update_poison(delta)
	battle.emit_pending(delta)
	if enemies.is_empty() and pending_spawns.is_empty():
		wave_timer -= delta
		if wave<battle.WAVE_COUNT and wave_timer<=1.3 and prepared_wave!=wave+1:
			prepared_wave=wave+1;weapon_crates.install(true);persist()
		if wave_timer<=0:
			if wave<battle.WAVE_COUNT:
				# Returning towards the entrance during the first countdown must
				# not leave the heroine on the wrong side of the rising blocks.
				if wave==0 and player.y>arena_barrier_limit()-10.0 and absf(player.x-13.5*TILE)<82:return
				spawn_wave()
			else:
				combat_done = true
				shots.assign(shots.filter(func(shot):return shot.kind not in ["enemy_bullet","enemy_rocket"]))
				poison_zones.clear()
				notify(tx("combat_complete"))
				sfx()
		return
	battle.tick(delta)

func rifle_muzzle() -> Vector2:
	# Atlas barrel tip (31,25), sprite anchor (16,43), rendered at 1.2x.
	var left := aim.x<0
	var angle := atan2(-aim.y,-aim.x) if left else aim.angle()
	return right_hand_position()+Vector2(-21.6 if left else 21.6,-6.0).rotated(angle)

func attack(launch_ready: bool = false) -> void:
	var fists:=weapon.is_empty() and level==4 and wave>0 and not combat_done
	if (rpg_windup>=0 and not launch_ready) or paused or (not save_data.finished and (level!=4 or combat_done)) or attack_cd>0 or transition or (weapon.is_empty() and not fists) or reload_time>0 or (weapon=="rpg" and rpg_reload>0): return
	if weapon=="rifle" and magazine<=0:
		reload_time=1.8;sfx("reload");return
	if not launch_ready and save_data.finished:
		aim=walk_facing.normalized()
	elif not launch_ready:
		var closest := INF
		for enemy in enemies:
			var d: float = player.distance_to(enemy.pos)
			if d<closest:closest=d;aim=(enemy.pos-player).normalized()
		if aim.length()<.1:aim=Vector2.UP
	else:aim=rpg_aim
	if absf(aim.x)>absf(aim.y):direction=1 if aim.x<0 else 3
	else:direction=0 if aim.y<0 else 2
	if weapon=="rpg" and not launch_ready:
		rpg_aim=aim;rpg_windup=.20;return
	attack_cd = .4 if fists else {"sword":.48,"rifle":.13,"rpg":RPG_RELOAD}[weapon]
	attack_flash=.22
	sfx("punch_swing" if fists else "sword_swing" if weapon=="sword" else "rifle" if weapon=="rifle" else "rpg_launch")
	shake = 2.5 if weapon!="rpg" else 5
	haptic(14)
	if fists:
		var hit:=false
		for i in range(enemies.size()-1,-1,-1):
			var diff:Vector2=enemies[i].pos-player
			if enemies[i].state!="spawn" and diff.length()<67 and aim.dot(diff.normalized())>.05:
				damage_enemy(i,8,diff.normalized()*12);hit=true
		if hit:sfx("punch_hit")
	elif weapon=="sword":
		var contact:=false
		for i in range(enemies.size()-1,-1,-1):
			var diff: Vector2 = enemies[i].pos-player
			if enemies[i].state!="spawn" and diff.length()<130 and aim.dot(diff.normalized())>-.35:
				damage_enemy(i,16,diff.normalized()*28);contact=true
		if contact:sfx("sword_hit")
	else:
		shots.append({"pos":rpg_muzzle() if weapon=="rpg" else rifle_muzzle(),"vel":aim.rotated(randf_range(-.0432,.0432) if weapon=="rifle" else 0)*(570 if weapon=="rifle" else 75),"life":1.4 if weapon=="rifle" else 4.5,"kind":weapon,"age":0.0})
		if weapon=="rpg":
			scene_fx.launch(rpg_muzzle(),player+Vector2(14,-28)-aim*34,aim)
			stats.add(self,"rockets")
			rpg_reload=RPG_RELOAD
			for step in range(12):
				var recoil := player-aim*6
				if blocked(recoil):break
				player=recoil
		if weapon=="rifle":
			rifle_kick=4.025;rifle_kick_dir=aim;shake=maxf(shake,3.68)
			for step in range(4):
				if blocked(player-aim*1.15):break
				player-=aim*1.15
			magazine-=1
			if magazine==0:reload_time=1.8;sfx("reload")

func hurt(amount:float=1.0) -> void:
	if invincible>0: return
	health = maxf(0,health-amount)
	invincible = 1.3
	sfx("hurt")
	shake = 8
	haptic(60)
	burst(player,12,PINK)
	if health<=0:
		stats.add(self,"retries")
		arena_save.mark_dead()
		var box := modal_box(590,330)
		box.add_child(label(tx("death_title"), 30, CREAM, true))
		box.add_child(label(tx("death_help"),18))
		box.add_child(button(tx("retry_action"), func(): arena_save.restart()))
		box.add_child(button(tx("menu_action"), show_menu))

	persist()

# _draw() calls screen() hundreds of times; the viewport size cannot change
# inside one draw callback, so it is read once there. Camera and shake are
# still read on every call (the neighbour pass temporarily moves the camera).
var draw_half_view:=Vector2.ZERO
var draw_view_cached:=false

func screen(pos: Vector2) -> Vector2:
	if draw_view_cached:return pos+(draw_half_view-camera+shake_offset).round()
	return pos+(get_viewport_rect().size/2-camera+shake_offset).round()

# [texture, organic, jitter, mirrored] of one wall block, cached per room.
func stone_layout(cell:Vector2i) -> Array:
	var key:=Vector3i(cell.x,cell.y,level)
	if stone_layout_cache.has(key):return stone_layout_cache[key]
	var wall_room:=boundary_room(cell.y)
	var organic:=wall_room==1
	var layout:=boundary_layout(cell,wall_room)
	var result:=[wall_block_texture(wall_room,layout.variant),organic,Vector2(layout.jitter),organic and bool(layout.mirror)]
	stone_layout_cache[key]=result
	return result

# Block tops and stacked blocks use identical artwork; one texture per variant.
func wall_block_texture(room_id:int,variant:int) -> Texture2D:
	var key:="wall_room%d_exposed"%room_id
	if variant>0:key+=str(variant)
	if not hedge_tree_textures.has(key):
		hedge_tree_textures[key]=load("res://assets/"+key+".png")
	return hedge_tree_textures[key]

func arena_barrier_pixels() -> float:
	return roundf(24.0*smoothstep(0.0,1.0,arena_barrier_lift))

func draw_arena_barrier(pos:Vector2,lift:float) -> void:
	# Move the real arena wall top upwards out of its floor slot and reveal
	# the front bricks below it. The base stays fixed at floor level.
	var roof_depth:=roundf(lerpf(46.0,68.0,lift/24.0))
	var edge_trim:=roundf(5.0*(1.0-lift/24.0))
	for column in range(12,15):
		var layout:=boundary_layout(Vector2i(column,grid.size()-6),4)
		var texture:=wall_block_texture(4,layout.variant)
		var anchor:=pos+Vector2((column-13)*TILE,0)
		var left:=edge_trim if column==12 else 0.0
		var width:=32.0-edge_trim if column!=13 else 32.0
		var x:=left*2-32
		draw_texture_rect_region(texture,Rect2(anchor+Vector2(x,22-lift-roof_depth),Vector2(width*2,roof_depth)),Rect2(left,0,width,34))
		if lift>0.0:
			var face_height:=lift+2.0
			draw_texture_rect_region(texture,Rect2(anchor+Vector2(x,22-lift),Vector2(width*2,face_height)),Rect2(left,34,width,face_height/1.2))

func draw_sprite(name: String, pos: Vector2, color: Color = Color.WHITE, scale_factor: float = 1.0) -> void:
	if name=="quest_axe":name="axe"
	if name=="quest_tree" or name.begins_with("quest_tree_damage"):scale_factor*=2.0
	if name=="shovel" and level==3 and dig_quest.state().get("broken",false):name="shovel_broken"
	name=dig_quest.damage_texture(name)
	var world:=pos-screen(Vector2.ZERO)
	var variant:=posmod(floori(world.x/48)*17+floori(world.y/48)*7,6) if color.a>.9 else 0
	if color.a>.9 and name in TREE_KINDS:name+="_variant"+str(variant)
	if name=="stone":
		var cell:=Vector2i(floori(world.x/TILE),floori(world.y/TILE))
		var stone:Array=stone_layout(cell)
		var stone_texture:Texture2D=stone[0]
		if stone[1]:pos+=stone[2]*scale_factor
		# Keep the roof footprint and original stone pixels, reduce only the
		# vertical extrusion from 20 to 12 source pixels (base stays fixed).
		var mirrored:bool=stone[3]
		if mirrored:
			draw_set_transform(pos,0,Vector2(-1,1));pos=Vector2.ZERO
		draw_texture_rect_region(stone_texture,Rect2(pos+Vector2(-32,-70)*scale_factor,Vector2(64,68)*scale_factor),Rect2(0,0,32,34),color)
		draw_texture_rect_region(stone_texture,Rect2(pos+Vector2(-32,-2)*scale_factor,Vector2(64,36)*scale_factor),Rect2(0,34,32,30),color)
		if mirrored:draw_set_transform(Vector2.ZERO)
		return
	var id := int(sprites.get(name,0))
	if name in HEDGE_TREE_KINDS:
		if not hedge_tree_textures.has(name+str(variant)):hedge_tree_textures[name+str(variant)]=load("res://assets/"+name+"_variant"+str(variant)+".png")
		draw_texture_rect(hedge_tree_textures[name+str(variant)],Rect2(pos+Vector2(-32,-96)*scale_factor,Vector2(64,96)*scale_factor),false,color)
		return
	# These two sprites have a painted floor oval below the post. The pedestal
	# belongs to the shared dark-room corridor, so trim it in both room passes.
	if name=="pedestal" or (name=="lamp_off" and level==1):
		draw_texture_rect_region(atlas,Rect2(pos-Vector2(32,86)*scale_factor,Vector2(64,78)*scale_factor),Rect2(Vector2(id%16*32,id/16*48),Vector2(32,39)),color)
		return
	var size := Vector2(64,96)*scale_factor
	draw_texture_rect_region(atlas,Rect2(pos-Vector2(32,86)*scale_factor,size),Rect2(Vector2(id%16*32,id/16*48),Vector2(32,48)),color)

func draw_pickup_outline(name: String, pos: Vector2, scale_factor: float) -> void:
	if name=="quest_tree":name=dig_quest.damage_texture(name)+"_outline";scale_factor*=2.0
	if name=="quest_axe":name="axe"
	if name=="shovel" and level==3 and dig_quest.state().broken:name="shovel_broken"
	var world:=pos-screen(Vector2.ZERO)
	var variant:=posmod(floori(world.x/48)*17+floori(world.y/48)*7,6)
	if name in TREE_KINDS:name+="_variant"+str(variant)
	if name in HEDGE_TREE_KINDS:
		var key:=name+str(variant)
		if not hedge_tree_textures.has(key):hedge_tree_textures[key]=load("res://assets/"+name+"_variant"+str(variant)+".png")
		# Atlas sprites display 32 source pixels in 64 world pixels. Their
		# one-source-pixel ring is therefore two world pixels. Native-size
		# canopies use the same ring width, not a one-native-pixel outline.
		var radius:=64/32
		var box:=Rect2(pos-Vector2(32+radius,96+radius)*scale_factor,Vector2(64+radius*2,80+radius*2)*scale_factor)
		draw_pickup_outline_border(hedge_tree_outline(name,variant),box)
		return
	var box := Rect2(pos-Vector2(25.5,33.5),Vector2(51,51)) if (name.begins_with("hedge") and not name.begins_with("hedge_tree")) else Rect2(pos-Vector2(34,88)*scale_factor,Vector2(68,100)*scale_factor)
	draw_pickup_outline_border(sprite_outline(name),box)

func hedge_tree_outline(name:String,variant:int) -> Texture2D:
	var key:=name+str(variant)
	if not outlines.has(key):
		var radius:=64/32
		var crown:Texture2D=load("res://assets/"+name+"_variant"+str(variant)+"_crown.png")
		var source:Image=crown.get_image().get_region(Rect2i(0,0,64,80))
		outlines[key]=outline_texture(source,64,80,radius,51,Color("fff3a6"),true,Vector2i(64+radius*2,80+radius*2))
	return outlines[key]

func sprite_outline(name:String) -> Texture2D:
	if not outlines.has(name):
		var id := int(sprites.get(name,0))
		var source := label_atlas_pixels.get_region(Rect2i(id%16*32,id/16*48+(16 if (name.begins_with("hedge") and not name.begins_with("hedge_tree")) else 0),32,32 if (name.begins_with("hedge") and not name.begins_with("hedge_tree")) else 48))
		if name.begins_with("quest_tree"):
			var trunk:Texture2D=load("res://assets/"+name.replace("_outline","")+"_trunk.png")
			source=trunk.get_image()
		elif name.begins_with("tree"):
			if tree_crown_pixels==null:tree_crown_pixels=load("res://assets/tree_crowns.png").get_image()
			source=tree_crown_pixels.get_region(Rect2i(id%16*32,id/16*48,32,48))
		outlines[name] = outline_texture(source,32,source.get_height(),1,51,Color("fff3a6"),true,Vector2i(34,source.get_height()+2))
	return outlines[name]

var tree_crown_pixels:Image

# Pickup ring of a sprite: every pixel within `radius` (4-neighbourhood) of an
# opaque source pixel becomes `ring`; with clear_inside the opaque pixels
# themselves stay transparent. Opaque means alpha byte >= threshold, which is
# exactly get_pixel().a >= .2 (51) or >= .5 (128). Works on raw bytes: the
# per-pixel Color API made the first highlight of each sprite stutter.
func outline_texture(source:Image,width:int,height:int,radius:int,threshold:int,ring:Color,clear_inside:bool,size:Vector2i) -> ImageTexture:
	var image:=source
	if image.get_format()!=Image.FORMAT_RGBA8:
		image=source.duplicate();image.convert(Image.FORMAT_RGBA8)
	var pixels:=image.get_data()
	var stride:=image.get_width()*4
	var out:=PackedByteArray();out.resize(size.x*size.y*4)
	var rgba:=PackedByteArray([ring.r8,ring.g8,ring.b8,ring.a8])
	for y in range(height):
		for x in range(width):
			if pixels[y*stride+x*4+3]<threshold:continue
			for step in range(1,radius+1):
				for d in [Vector2i(x+radius-step,y+radius),Vector2i(x+radius+step,y+radius),Vector2i(x+radius,y+radius-step),Vector2i(x+radius,y+radius+step)]:
					var o:int=(d.y*size.x+d.x)*4
					out[o]=rgba[0];out[o+1]=rgba[1];out[o+2]=rgba[2];out[o+3]=rgba[3]
	if clear_inside:
		for y in range(height):
			for x in range(width):
				if pixels[y*stride+x*4+3]<threshold:continue
				var o:int=((y+radius)*size.x+x+radius)*4
				# Same bytes as set_pixel(Color.TRANSPARENT), which is white with zero alpha.
				out[o]=255;out[o+1]=255;out[o+2]=255;out[o+3]=0
	return ImageTexture.create_from_image(Image.create_from_data(size.x,size.y,false,Image.FORMAT_RGBA8,out))

func draw_pickup_outline_border(texture:Texture2D,box:Rect2)->void:
	# Shared final pass gives native canopies the same dark two-world-pixel
	# backing as every atlas item; the yellow source ring remains on top.
	for offset in [Vector2(-2,0),Vector2(2,0),Vector2(0,-2),Vector2(0,2)]:draw_texture_rect(texture,Rect2(box.position+offset,box.size),false,Color(.2,.13,.25))
	draw_texture_rect(texture,box,false)

func shadow_hidden_in_dark_room(pos:Vector2)->bool:
	if level!=1:return false
	var world_y:float=pos.y-screen(Vector2.ZERO).y
	return world_y>=5*TILE and world_y<(grid.size()-5)*TILE

func draw_shadow(pos: Vector2, width: float = 24) -> void:
	if shadow_hidden_in_dark_room(pos):return
	var center:=pos+SHADOW_DIRECTION*6.0
	draw_set_transform(center,0,Vector2(1,.28))
	for layer in SHADOW_CONTACT_LAYERS:
		draw_circle(Vector2.ZERO,width*layer.x,Color(SHADOW_TINT.r,SHADOW_TINT.g,SHADOW_TINT.b,layer.y))
	draw_set_transform(Vector2.ZERO)

func symbol(id: String, pos: Vector2, color: Color) -> void:
	if id=="sun":
		draw_circle(pos,6,color)
		for i in range(8):
			var v := Vector2.from_angle(i*TAU/8)
			draw_line(pos+v*10,pos+v*14,color,2)
	elif id=="flower":
		for i in range(5): draw_circle(pos+Vector2.from_angle(i*TAU/5)*7,5,color)
		draw_circle(pos,4,Color("ffe5ad"))
	elif id=="star":
		var points := PackedVector2Array()
		for i in range(10): points.append(pos+Vector2.from_angle(i*PI/5-PI/2)*(13 if i%2==0 else 5))
		draw_colored_polygon(points,color)
	elif id=="moon":
		draw_arc(pos,10,PI*.3,PI*1.7,12,color,4)
	elif id=="heart":draw_heart(pos,1.8,color)
	elif id=="leaf":
		draw_colored_polygon(PackedVector2Array([pos+Vector2(-9,9),pos+Vector2(-9,-2),pos+Vector2(1,-9),pos+Vector2(10,-10),pos+Vector2(8,3),pos]),color)
		draw_line(pos+Vector2(-8,8),pos+Vector2(6,-6),INK,2)
	elif id=="drop":draw_colored_polygon(PackedVector2Array([pos+Vector2(0,-12),pos+Vector2(8,1),pos+Vector2(7,8),pos+Vector2(0,11),pos+Vector2(-7,8),pos+Vector2(-8,1)]),color)
	elif id=="puzzle_reset":
		draw_arc(pos,10,.4,TAU-.4,16,Color("e59aaf"),3)
		draw_line(pos+Vector2(9,-5),pos+Vector2(13,-5),Color("e59aaf"),3)

func draw_heart(pos: Vector2, size: float, color: Color) -> void:
	var p := PackedVector2Array([Vector2(-4,-2),Vector2(-4,-4),Vector2(-2,-5),Vector2(0,-3),Vector2(2,-5),Vector2(4,-4),Vector2(4,-2),Vector2(0,3)])
	for i in range(p.size()): p[i]=pos+p[i]*size
	draw_colored_polygon(p,color)

func _draw() -> void:
	if grid.is_empty():return
	draw_half_view=get_viewport_rect().size/2;draw_view_cached=true
	# Only draw the visible edge of one cached neighbour. Its simulation stays frozen.
	var corridor_pedestal:=Vector2.INF
	var corridor_torch:=Vector2.INF
	var corridor_torch_ground:=false
	var corridor_torch_angle:=PI/2
	var destination:=-1
	if level<6 and camera.y<get_viewport_rect().size.y/2+100:destination=level+1
	elif level>0 and camera.y>grid.size()*TILE-get_viewport_rect().size.y/2-100:destination=level-1
	if destination<=level:_draw_world()
	if destination>=0 and room_cache.has(destination):
		var old_level:=level;var old_camera:=camera;var old_height:=grid.size()*TILE
		var old_state:Dictionary={}
		for field in ROOM_FIELDS:old_state[field]=get(field)
		var state:Dictionary=room_cache[destination]
		var old_center:float=(15.5 if level==0 else 13.5)*TILE if destination>level else 13.5*TILE
		for field in ROOM_FIELDS:set(field,state[field])
		level=destination
		var new_center:float=13.5*TILE if destination>old_level else (15.5 if destination==0 else 13.5)*TILE
		var offset:=Vector2(new_center-old_center,grid.size()*TILE+HALL_SEAM*2 if destination>old_level else -old_height-HALL_SEAM*2)
		camera=old_camera+offset;player=old_state.player+offset;drawing_neighbor=true;neighbor_return_gate=destination<old_level
		_draw_world()
		if level==1:
			for obj in objects:
				if not torch.neighbor_overlay(obj):continue
				if obj.kind=="flashlight_pedestal":corridor_pedestal=screen(obj.pos)
				if obj.kind=="stand_flashlight" and held_item!="flashlight" and int(save_data.flashlight_location.get("room",1))==1:corridor_torch=screen(obj.pos);corridor_torch_ground=obj.get("ground_tool",false);corridor_torch_angle=float(obj.get("ground_angle",PI/2))
		drawing_neighbor=false;neighbor_return_gate=false;level=old_level;camera=old_camera
		for field in ROOM_FIELDS:set(field,old_state[field])
	if destination>level:_draw_world()
	boundary_backdrop.draw_shared_corridors()
	# Corridor props must survive the foreground room floor pass.
	if corridor_pedestal!=Vector2.INF:
		draw_sprite("pedestal",corridor_pedestal)
	if corridor_torch!=Vector2.INF:
		if corridor_torch_ground:
			draw_set_transform(corridor_torch,corridor_torch_angle);draw_sprite("flashlight",Vector2(0,20),Color.WHITE,.65);draw_set_transform(Vector2.ZERO)
		else:draw_sprite("flashlight_rest",corridor_torch)
	var view:=get_viewport_rect().size
	for i in range(8):
		var c:=Color(.06,.07,.13,.025*(8-i))
		draw_rect(Rect2(Vector2(i*5,i*5),view-Vector2.ONE*i*10),c,false,5)
	draw_view_cached=false
	# Shared darkness shader handles the neighbour and current room consistently.

func open_reply_letter() -> void:
	if OS.has_feature("web"):
		paused=true;joy_active=false;joy_vector=Vector2.ZERO;attack_held=false
		var stand:Dictionary=objects.filter(func(obj):return obj.kind=="skull_stand")[0]
		var origin:=screen(stand.pos);var hand:=screen(player+Vector2(10,-32))
		JavaScriptBridge.eval("window.gardenOpenReply?.("+JSON.stringify({"start":[origin.x,origin.y],"hand":[hand.x,hand.y]})+")")
		while bool(JavaScriptBridge.eval("Boolean(document.getElementById('reply-letter'))")):
			await get_tree().process_frame
		if str(JavaScriptBridge.eval("window.gardenReplyResult || \"\""))=="sent":await deposit_reply()
		paused=false
	else:
		var box:=modal_box(500,320,true)
		box.add_child(label(tx("reply_title"),28,INK,true));box.add_child(label(tx("reply_browser_only"),18,INK))
		box.add_child(button(tx("back"),clear_modal))

func deposit_reply() -> void:
	var stands:=objects.filter(func(obj):return obj.kind=="skull_stand")
	if stands.is_empty():return
	paused=true;reply_deposit_active=true
	var stand:Vector2=stands[0].pos
	var points:Array[Vector2]=[]
	if player.y<stand.y+40:points.append(Vector2(stand.x+(70 if player.x>=stand.x else -70),player.y))
	points.append(Vector2(player.x if points.is_empty() else points[-1].x,stand.y+70))
	points.append(stand+Vector2(0,70));points.append(stand+Vector2(0,50))
	for point in points:
		var budget:float=player.distance_to(point)/SPEED+.4
		var stamp:=Time.get_ticks_usec()
		while player.distance_to(point)>3 and budget>0:
			await get_tree().process_frame
			var now:=Time.get_ticks_usec();var delta:=clampf(float(now-stamp)/1000000,.001,.04);stamp=now;budget-=delta
			move_player(delta,(point-player).normalized()*minf(1,player.distance_to(point)/(SPEED*delta)))
			camera=camera.lerp(camera_target(),1-exp(-delta*9));queue_redraw()
	moving=false;direction=0;walk_facing=Vector2.UP
	reply_slot=stand+Vector2(0,-20);reply_hand_start=player+Vector2(10,-32);reply_deposit_progress=0
	sfx("paper")
	var tween:=create_tween()
	tween.tween_method(func(value):reply_deposit_progress=value;queue_redraw(),0.0,1.0,1.25)
	await tween.finished
	reply_deposit_progress=-1;reply_deposit_active=false;save_data.reply_sent=true;persist();sfx("paper");notify(tx("reply_sent"))

func draw_reply_deposit() -> void:
	if not reply_deposit_active:return
	if reply_deposit_progress<0:
		draw_sprite("note",screen(player+Vector2(10,-32)),Color.WHITE,.5);return
	var progress:=reply_deposit_progress
	var reach:=smoothstep(0,.6,progress)
	var hand:=reply_hand_start.lerp(reply_slot+Vector2(5,7),reach*.75)
	var dress:="black_dress"
	for item in save_data.wearing:
		if item in ["white_dress","peach_dress","lavender_dress"]:dress=item
	var cloth:Color={"black_dress":Color("55516c"),"white_dress":Color("d9d4da"),"peach_dress":Color("a96872"),"lavender_dress":Color("8b77a6")}[dress]
	draw_line(screen(reply_hand_start),screen(hand),cloth.darkened(.2),7)
	draw_line(screen(reply_hand_start)+Vector2(-1,0),screen(hand)+Vector2(-1,0),cloth,4)
	draw_sprite("reply_hand_"+dress,screen(hand)+Vector2(0,10),Color.WHITE,.55)
	var bottom:=hand.lerp(reply_slot,smoothstep(.12,.65,progress))
	var push:=smoothstep(.65,1,progress)
	if not label_sprite_bounds.has("note"):
		var sprite_id:int=sprites.note
		label_sprite_bounds.note=Rect2(label_atlas_pixels.get_region(Rect2i(sprite_id%16*32,sprite_id/16*48,32,48)).get_used_rect())
	var source:Rect2=label_sprite_bounds.note
	var height:=source.size.y*(1-push)
	if height>.1:
		var id:int=sprites.note
		draw_texture_rect_region(atlas,Rect2(screen(bottom)+Vector2(-source.size.x/2,-height),Vector2(source.size.x,height)),Rect2(Vector2(id%16*32,id/16*48)+source.position,Vector2(source.size.x,height)))
	if progress>.6:
		var lip:=screen(reply_slot)+Vector2(0,2)
		draw_line(lip-Vector2(14,0),lip+Vector2(14,0),Color("e1c5be"),3)

func prepare_wall_shadows() -> void:
	wall_shadow_rows.resize(grid.size())
	for y in range(grid.size()):
		var shadows:Array=[]
		wall_shadow_rows[y]=shadows
		if corridor_row(y):continue
		for x in range(grid[y].length()):
			var cell:=Vector2i(x,y)
			if grid[y][x]!="#" or gate_junctions.skip_wall(cell):continue
			for direction in [Vector2i.RIGHT,Vector2i.DOWN]:
				var adjacent:Vector2i=cell+direction
				if not valid_ground((Vector2(adjacent)+Vector2(.5,.5))*TILE):continue
				var origin:=Vector2(adjacent)*TILE
				var along:=Vector2(direction.y,direction.x)*TILE
				var depth:=Vector2(direction)*SHADOW_DIRECTION*29.0
				shadows.append({"column":x,"points":PackedVector2Array([origin,origin+along,origin+along+depth,origin+depth])})

func draw_wall_shadows(first:Vector2i,last:Vector2i,origin:Vector2) -> void:
	if wall_shadow_rows.is_empty():prepare_wall_shadows()
	draw_set_transform(origin)
	for y in range(maxi(0,first.y),mini(wall_shadow_rows.size(),last.y)):
		for shadow in wall_shadow_rows[y]:
			if shadow.column>=first.x and shadow.column<last.x:
				draw_polygon(shadow.points,WALL_SHADOW_COLORS)
	draw_set_transform(Vector2.ZERO)

func renderable_before(a:Dictionary,b:Dictionary) -> bool:
	# The torch and stand may differ by a fraction of a pixel after loading
	# their saved coordinates. Match their order in the neighbour overlay.
	if absf(a.pos.y-b.pos.y)<.5 and absf(a.pos.x-b.pos.x)<.5:
		if a.kind=="flashlight_pedestal" and b.kind=="stand_flashlight":return true
		if b.kind=="flashlight_pedestal" and a.kind=="stand_flashlight":return false
	if a.pos.y==b.pos.y:
		# Wall blocks support taller gate pillars at the same ground depth.
		if a.get("wall",false)!=b.get("wall",false):return a.get("wall",false)
		if a.kind=="dug" and b.kind!="dug":return true
		if b.kind=="dug" and a.kind!="dug":return false
		return a.pos.x<b.pos.x
	return a.pos.y<b.pos.y

# Walls are pre-sorted by (row, column), so only the dynamic items need a
# full sort. A merge with the same comparator yields the same depth order.
func merge_renderables(items:Array[Dictionary],walls:Array[Dictionary]) -> Array[Dictionary]:
	if walls.is_empty():return items
	var merged:Array[Dictionary]=[]
	merged.resize(items.size()+walls.size())
	var i:=0;var j:=0;var n:=0
	while i<items.size() and j<walls.size():
		if renderable_before(items[i],walls[j]):merged[n]=items[i];i+=1
		else:merged[n]=walls[j];j+=1
		n+=1
	while i<items.size():merged[n]=items[i];i+=1;n+=1
	while j<walls.size():merged[n]=walls[j];j+=1;n+=1
	return merged

func _draw_world() -> void:
	if grid.is_empty(): return
	var viewport := get_viewport_rect()
	var viewport_120:=viewport.grow(120)
	var viewport_160:=viewport.grow(160)
	var viewport_40:=viewport.grow(40)
	var viewport_60:=viewport.grow(60)
	var view := viewport.size
	var world_origin := screen(Vector2.ZERO)
	var columns := grid[0].length()
	var rows := grid.size()
	var baked_floor := grass_texture!=null and level not in ROOMS_4_6
	var from := Vector2i((camera-view/2)/TILE)-Vector2i(2,3)
	var to := Vector2i((camera+view/2)/TILE)+Vector2i(3,4)
	var renderables: Array[Dictionary] = []
	# Static wall blocks arrive already in draw order (row, then column).
	var wall_items: Array[Dictionary] = []
	if not drawing_neighbor:renderables=draw_corridor_extensions()
	for y in range(maxi(0,from.y),mini(rows,to.y)):
		var corridor := corridor_row(y)
		if drawing_neighbor and corridor:continue
		var row:String=grid[y]
		# The middle of the room has no floor clipping or doorway bridges.
		var full_floor_row := y>=6 and y<rows-7
		var py := world_origin.y+y*TILE
		var floor_visible := py<viewport.end.y+2 and py+TILE>viewport.position.y-2
		var first_x:=maxi(0,from.x)
		var last_x:=mini(columns,to.x)
		if not corridor and level!=0:wall_items.append_array(wall_render_row(y,first_x,last_x))
		if full_floor_row and baked_floor and floor_visible:
			# Interior grass rows are one contiguous region of the baked texture.
			# A single stretched region maps every screen pixel to the same texel
			# as the per-cell draws; only the clipped border cells stay separate.
			var lo:=first_x
			while lo<last_x and world_origin.x+lo*TILE+TILE<=viewport.position.x-2:lo+=1
			var hi:=last_x-1
			while hi>=lo and world_origin.x+hi*TILE>=viewport.end.x+2:hi-=1
			var span_start:=maxi(lo,1)
			var span_end:=mini(hi,columns-2)
			if span_end>=span_start and row.substr(span_start,span_end-span_start+1).find(" ")<0:
				for x in [lo,hi]:
					if (x==0 or x==columns-1) and row[x]!=" ":
						draw_ground_region(grass_texture,Rect2(Vector2(world_origin.x+x*TILE,py),Vector2.ONE*TILE),Rect2(Vector2(x,y)*24,Vector2(24,24)))
						if lo==hi:break
				var count:=span_end-span_start+1
				draw_texture_rect_region(grass_texture,Rect2(Vector2(world_origin.x+span_start*TILE,py),Vector2(count*TILE,TILE)),Rect2(Vector2(span_start,y)*24,Vector2(count*24,24)))
				continue
		for x in range(first_x,last_x):
			var cell := row[x]
			if cell==" ":continue
			var p := Vector2(world_origin.x+x*TILE,py)
			if floor_visible and p.x<viewport.end.x+2 and p.x+TILE>viewport.position.x-2:
				var destination := Rect2(p,Vector2.ONE*TILE)
				if corridor:
					draw_ground_region(ground,destination,Rect2(Vector2(24,0),Vector2(24,24)))
					draw_corridor_edge_shade(p,x,15 if level==0 and y<5 else 13)
				else:
					var tile := (2 if (x+y)%3 else 1) if level in ROOMS_4_6 else 3 if level==0 else 0
					var floor_texture:Texture2D=grass_texture if baked_floor else romance_ground if level==6 else ground
					var source := Rect2(Vector2(x,y)*24 if baked_floor else Vector2(tile*24,0),Vector2(24,24))
					if full_floor_row and x>0 and x<columns-1:
						draw_texture_rect_region(floor_texture,destination,source)
					else:
						draw_ground_region(floor_texture,destination,source)
				if level==6 and x>=10 and x<=16 and y>=5 and y<=15:
					draw_rect(Rect2(p,Vector2.ONE*TILE),Color(.49,.26,.39,.5))
					if x==10 or x==16:draw_line(p+Vector2(5,0),p+Vector2(5,48),Color("c5918e"),2)

	if not drawing_neighbor:note_flowers.draw_growing();boundary_backdrop.draw_tree_shadows()

	# One pass over the room objects also gathers the later shadow/hole passes,
	# in their original order, instead of scanning every object three more times.
	var flower_shadow_objects:Array[Dictionary]=[]
	var quest_tree_objects:Array[Dictionary]=[]
	var dug_objects:Array[Dictionary]=[]
	for obj in objects:
		var object_kind:String=obj.kind
		if object_kind in FLOWER_KINDS or object_kind=="sprout":flower_shadow_objects.append(obj)
		elif object_kind=="quest_tree":quest_tree_objects.append(obj)
		elif object_kind=="dug":dug_objects.append(obj)
		# Every visibility test below (doorway, regular and integrated hedge
		# bounds) lies inside the viewport grown by 160 px: skip the filters
		# for objects that are off screen anyway.
		var p := screen(obj.pos)
		if not viewport_160.has_point(p):continue
		if level==5 and obj.kind in garden_quest.KINDS and not garden_quest.visible(obj):continue
		if level==5 and obj.kind=="gate_key" and not garden_mission_ready():continue
		if obj.kind in QUEST_TOOL_KINDS and obj.id==held_item:continue
		if obj.has("flight_start") and time<float(obj.flight_start):continue
		if obj.kind in FINAL_KIT_KINDS and not save_data.finished:continue
		if obj.kind in UNDRAWN_KINDS:continue
		if obj.kind=="cat_fish" and (save_data.cat_fish or save_data.cat_tamed):continue
		if obj.kind=="riddle_stone" and obj.id in save_data.riddle_stones:continue
		if obj.kind=="stand_flashlight" and (held_item=="flashlight" or int(save_data.flashlight_location.get("room",1))!=level):continue
		if drawing_neighbor and corridor_row(floori(obj.pos.y/TILE)):continue
		if obj.kind=="accessory" and not available(obj):continue
		if obj.get("integrated_hedge",false):
			if viewport_120.has_point(p):
				var tree:Dictionary=obj.duplicate();tree.kind="hedge_tree_apples" if obj.kind=="tree_apples" and obj.id not in save_data.eaten else "hedge_tree";tree.integrated_tree=true
				renderables.append(tree)
			continue
		var bounds:=Rect2(p-Vector2(144,160),Vector2(288,224)) if obj.kind=="doorway" else Rect2(p-Vector2(100,150),Vector2(200,250))
		if not bounds.intersects(viewport):continue
		if obj.kind in GROUND_ONLY_KINDS:continue
		if obj.kind=="skull_relic" and (not save_data.get("house_open",false) or save_data.get("skull_taken",false) or save_data.get("skull_inserted",false)):continue
		if obj.get("hidden_hedge",false) and obj.pos.distance_to(player)>HIDDEN_REACH:continue
		if obj.id=="courage" and not combat_done: continue
		if obj.id=="garden" and not garden_mission_ready(): continue
		if obj.kind=="note" and obj.id in save_data.letters:
			var opened := obj.duplicate();opened.kind="note_open";renderables.append(opened);continue
		if obj.id=="can" and garden_can: continue
		if obj.id=="rake" and save_data.rake: continue
		if obj.kind=="berries" and obj.id in save_data.eaten: continue
		if obj.id=="fertilizer" and has_fertilizer: continue
		if obj.id=="shovel" and save_data.shovel: continue
		renderables.append(obj)
	for enemy in enemies: renderables.append({"kind":"enemy_rocketeer" if enemy.type==7 else "enemy_gunner" if enemy.type in ROOMS_5_6 else "enemy"+str(int(enemy.type)%3),"pos":enemy.pos,"id":"","enemy":enemy})
	renderables.append({"kind":"player","pos":player,"id":""})
	if not drawing_neighbor and playing and save_data.cat_tamed:renderables.append({"kind":"pet_cat","pos":companion.position,"id":"pet_cat"})
	draw_paths()
	if level==2:
		beam_pond.draw_ground()
		beam_crusher.draw_track()
		beam_traps.draw_log_shadows()
		beam_traps.draw_spikes()
		beam_traps.append_renderables(renderables)
		var crusher:=beam_crusher.drawable()
		if not crusher.is_empty():renderables.append(crusher)
	var barrier_rise:=arena_barrier_pixels() if level==4 else 0.0
	if level==4:
		var entrance:=arena_barrier_position()
		var entrance_screen:=screen(entrance)
		if viewport.grow(96).has_point(entrance_screen):
			var slot := arena_barrier_floor()
			draw_rect(Rect2(screen(slot.position)+Vector2(2,0),slot.size-Vector2(4,0)),Color("322d3d"))
			if barrier_rise==0.0:draw_arena_barrier(entrance_screen,0.0)
	world_tools.draw_ground()
	if level not in ROOMS_0_1:
		draw_wall_shadows(from,to,world_origin)
	for flower in flower_shadow_objects:
		if flower.kind in FLOWER_KINDS and viewport_40.has_point(screen(flower.pos)):
			draw_shadow(screen(flower.pos),14)
		elif flower.kind=="sprout" and int(plants.get(flower.id,{}).get("stage",0))>=FLOWER_STAGE_FULL:
			var point:=screen(flower.pos)
			if viewport_60.has_point(point):
				draw_cast_shadow(world_tools.bed_plant(flower.id),point,.9+float(world_tools.variant(flower.id))*.035)
	if level==6 and save_data.finished:draw_tool_table()
	for tree in quest_tree_objects:
		if tree.kind=="quest_tree":
			draw_cast_shadow("quest_tree",screen(tree.pos),2.0)
			draw_shadow(screen(tree.pos),24)
	draw_footprints()
	if not drawing_neighbor:companion.draw_prints()
	battle.draw_poison()
	var particle_view:=viewport.grow(20)
	for part in particles:
		if not part.get("ground",false):continue
		var position:=screen(part.pos)
		if not particle_view.has_point(position) or not shadow_floor_cell(Vector2i(part.pos/TILE)):continue
		var dust_color:Color=part.color;dust_color.a=minf(1,part.life*2)
		draw_rect(Rect2(position,Vector2(3,3)),dust_color)
	for remains in room_remains.get(level,[]):
		var point:=screen(remains.pos)
		var scale_factor:=float(remains.get("scale",1.0))
		if viewport.grow(96*scale_factor).has_point(point):
			draw_sprite(remains.kind,point,Color.WHITE,scale_factor)
	for hole in dug_objects:
		if hole.kind=="dug":draw_sprite("dug",screen(hole.pos))
	if not drawing_neighbor and (level not in ROOMS_1_2_4 or not inside_main_room()):
		draw_cast_shadow("hero"+str(visual_facing())+"_0",screen(player),1.0)
		draw_shadow(screen(player),18)
	var visible_crowns:=PackedInt32Array()
	if hedge_field!=null:
		visible_crowns=hedge_field.visible_ids(Rect2(camera-view/2-Vector2(48,96),view+Vector2(96,192)))
		hedge_field.prepare_draw(visible_crowns,player)
		for item in renderables:
			if item.get("integrated_tree",false):draw_cast_shadow(item.kind,screen(item.pos),1)
		for index in ([] if level==0 else visible_crowns):
			var crown:Dictionary=hedge_field.crowns[index]
			var r:float=crown.radius
			var pos:=screen(crown.base+crown.offset)
			draw_texture_rect(glow,Rect2(pos-Vector2(r+11,r*.95),Vector2(r*2+22,r*2+12)),false,Color(0,0,0,.7))
		draw_hedge_body(Rect2(camera-view/2-Vector2(48,96),view+Vector2(96,192)))
		# Each tree has one visible crown/trunk layer, sorted with the heroine below.
		draw_hedge_canopy(visible_crowns,-1)

	draw_leaf_debris()
	scene_fx.draw(true)
	renderables.sort_custom(renderable_before)
	renderables=merge_renderables(renderables,wall_items)
	for item in renderables:
		var p := screen(item.pos)
		var kind: String = "tree" if item.kind=="tree_apples" and item.id in save_data.eaten else item.kind
		if kind=="player":
			if drawing_neighbor:
				if hedge_field!=null:draw_hedge_canopy(visible_crowns,1)
				continue
			if level in ROOMS_1_2_4 and inside_main_room():
				draw_cast_shadow("hero"+str(visual_facing())+"_0",p,1.0)
				draw_shadow(p,19)
			var frame := player_walk_frame()
			if not resting.is_empty():p+=Vector2(0,-18+sin(time*2.4)*12 if resting=="swing" else -18)
			var color := Color(1,.65,.73) if invincible>0 and int(time*12)%2==0 else Color.WHITE
			var hero_pos:=p+body_motion()
			if level==2:hero_pos.y-=beam_pond.lift()
			if hand_is_behind():draw_hand_items()
			draw_player_outfit(hero_pos,frame,color)
			if attack_flash>0 and weapon=="sword":
				var angle := aim.angle()
				draw_arc(p+Vector2(0,-20),88,angle-1.1,angle+1.1,22,Color(1,.84,.75,attack_flash/.19),7)
				draw_arc(p+Vector2(0,-20),101,angle-.8,angle+.8,18,Color(1,.65,.79,attack_flash/.19),3)
			if hedge_field!=null:
				draw_hedge_canopy(visible_crowns,1)
		elif kind=="hall_beam":
			beam_traps.draw(item)
		elif kind=="beam_crusher":
			beam_crusher.draw_block()
		elif level==5 and kind in garden_quest.KINDS:
			draw_shadow(p,16.0 if kind in garden_quest.TOOLS else 24.0)
			var highlighted:bool=not drawing_neighbor and task_time<=0 and nearest>=0 and objects[nearest].id==item.id
			garden_quest.draw_object(item,p,highlighted)
		elif level==5 and garden_quest.tree_needs_trim(item):
			draw_object_shadows(item,kind,p)
			var highlighted:=not drawing_neighbor and task_time<=0 and nearest>=0 and objects[nearest]==item
			garden_quest.draw_object(item,p,highlighted)
		elif kind=="pet_cat":companion.draw_cat()
		elif item.get("integrated_tree",false):
			if not drawing_neighbor and task_time<=0 and item.pos.distance_squared_to(player)<9025 and available(item) and interaction_reachable(item):
				draw_pickup_outline(item.kind,p,1.0)
			draw_hedge_tree_top(item.kind,item.pos)
		elif item.has("enemy"):
			var enemy: Dictionary = item.enemy
			if enemy.state=="warn":
				draw_circle(p,125 if enemy.get("boss",false) else 70,Color(.91,.43,.58,.19))
				draw_arc(p,125 if enemy.get("boss",false) else 70,0,TAU,32,PINK,2)
				draw_string(body_font,p+Vector2(-5,-69),tx("enemy_attack_alert"),HORIZONTAL_ALIGNMENT_LEFT,-1,24,CREAM)
			draw_cast_shadow(kind,p,1.8 if enemy.get("boss",false) else 1.0)
			draw_shadow(p,20)
			draw_sprite(kind,p+Vector2(0,sin(time*5+item.pos.x)*3),Color(1,.2,.25) if time<float(enemy.get("hit_until",0)) else Color(1,.65,.75,.45 if enemy.state=="spawn" else 1) if enemy.get("boss",false) else (Color(.65,1,.85) if enemy.type==3 else Color(.75,.8,1) if enemy.type==4 else Color.WHITE),1.8 if enemy.get("boss",false) else 1.2 if enemy.type==4 else .72 if enemy.type==5 else .85 if enemy.type==3 else 1.0)
			if enemy.type in GUNNER_TYPES:battle.draw_gun(enemy,p)
			if enemy.get("boss",false): draw_string(body_font,p+Vector2(-62,-115),tx("boss_name"),HORIZONTAL_ALIGNMENT_LEFT,-1,16,CREAM)
			var bar_width := 100.0 if enemy.get("boss",false) else 36.0
			draw_rect(Rect2(p+Vector2(-bar_width/2,-100 if enemy.get("boss",false) else -57),Vector2(bar_width,5)),INK)
			draw_rect(Rect2(p+Vector2(-bar_width/2,-100 if enemy.get("boss",false) else -57),Vector2(bar_width*float(enemy.hp)/float(enemy.get("max_hp",enemy.hp)),5)),PINK)
		else:
			# Cheap distance and wall checks first: available() is pure but costly.
			if not drawing_neighbor and task_time<=0 and not item.has("wall") and item.pos.distance_squared_to(player)<9025 and kind not in NO_PICKUP_OUTLINE_KINDS and available(item) and interaction_reachable(item):
				var highlight := "quest_pebble"+str(item.get("stone_variant",0)) if kind=="quest_pebble" else rune_stones.texture(item) if kind=="riddle_stone" or (level==6 and kind=="stone") else "house_door" if kind=="house_door" else "accessory_"+str(item.accessory) if kind=="accessory" else "dug" if item.id=="buried" else ("flashlight" if item.get("ground_tool",false) else "flashlight_rest") if kind=="stand_flashlight" else kind
				if kind=="sprout":draw_pickup_outline("bed_border"+str(world_tools.variant(item.id)),p,.9+float(world_tools.variant(item.id))*.035)
				elif item.get("ground_tool",false):
					draw_set_transform(p,float(item.get("ground_angle",PI/2)));draw_pickup_outline(highlight,Vector2(0,20),.65);draw_set_transform(Vector2.ZERO)
				elif item.get("integrated_tree",false):draw_pickup_outline(highlight,p,1.0)
				else:draw_pickup_outline(highlight,screen(item_display_position(item)),TABLE_TOOL_SCALE if item.get("on_table",false) else .65 if kind in DIG_TOOL_KINDS else 3.0 if kind=="chest" and item.id=="final" else .5 if kind=="gate_key" else .7 if kind=="skull_relic" else 2.0 if kind=="house_door" else 1.0)
			if not item.has("wall") and item.id!="buried" and not item.get("integrated_tree",false) and kind not in SELF_SHADOWED_KINDS:
				draw_object_shadows(item,kind,p)
			if item.get("ground_tool",false):
				draw_set_transform(p,float(item.get("ground_angle",PI/2)));draw_sprite("flashlight" if kind=="stand_flashlight" else kind,Vector2(0,20),Color.WHITE,.65);draw_set_transform(Vector2.ZERO)
			elif item.get("on_table",false):draw_sprite(kind,p,Color.WHITE,TABLE_TOOL_SCALE)
			elif kind in DIG_TOOL_KINDS:draw_sprite(kind,screen(item_display_position(item)),Color.WHITE,.65)
			elif kind=="quest_pebble":draw_sprite("quest_pebble"+str(item.get("stone_variant",0)),p)
			elif kind=="quest_falling":dig_quest.draw_falling(item,p)
			elif kind=="cat_hut":
				draw_sprite(kind,p)
				if not save_data.cat_tamed:draw_sprite("cat_sit"+str(1 if fposmod(time,4.7)>4.55 else 0),p,Color.WHITE,.8)
			elif kind=="cat_fish":draw_sprite(kind,screen(item_display_position(item)))
			elif kind=="sprout":
				var remaining := float(plants.get(item.id,{}).get("remaining",0))
				var bed_scale:=.9+float(world_tools.variant(item.id))*.035
				# Soil and stones are foreground layers above the shared path pad.
				var plant:Dictionary=plants.get(item.id,{})
				var fertilizer_visible:bool=item.id in fertilized and not plant.get("absorbed_fertilizer",false)
				# Earlier saves identify watered beds by their growth state.
				fertilizer_visible=fertilizer_visible and int(plant.get("stage",0))==0 and remaining<=0 and not plant.get("withered",false)
				draw_sprite("bed_fertilized" if fertilizer_visible else "bed_empty",p,Color.WHITE,bed_scale)
				if remaining>0:
					var moisture:=smoothstep(0.0,3.0,remaining)
					draw_sprite("bed_wet",p,Color(1,1,1,moisture),bed_scale)
				draw_sprite("bed_border"+str(world_tools.variant(item.id)),p,Color.WHITE,bed_scale)
				world_tools.draw_bed_plant(item.id,p,bed_scale)

			elif kind=="swing":
				draw_sprite(kind,p)
				var swing_offset := sin(time*2.4)*12 if resting=="swing" else sin(time*1.5)*2
				draw_line(p+Vector2(-10,-66),p+Vector2(-10,-18+swing_offset),CREAM,2)
				draw_line(p+Vector2(12,-66),p+Vector2(12,-18+swing_offset),CREAM,2)
				draw_rect(Rect2(p+Vector2(-17,-20+swing_offset),Vector2(36,7)),Color("aa8066"))
			elif kind in LARGE_SPRITE_KINDS: draw_sprite(kind,p,Color.WHITE,2.0)
			elif kind=="house_door":draw_sprite("house_door_empty" if save_data.get("skull_taken",false) or save_data.get("skull_inserted",false) else "house_door_open" if item.get("opened",false) else "house_door",p,Color.WHITE,2.0)
			elif kind=="skull_relic":draw_sprite(kind,screen(item_display_position(item)),Color.WHITE,.7)
			elif kind=="letter_box":draw_sprite("letter_box_open" if item.get("archive_open",false) else "letter_box",p)
			elif kind=="skull_stand":draw_sprite("skull_stand_full" if save_data.get("skull_inserted",false) else "skull_stand",p)
			elif kind=="doorway":
				gate_junctions.draw(item,p)
				# The raised blocks cover the inner lip of each footing.
				if level==4 and item.id=="back" and barrier_rise>0.0:draw_arena_barrier(p,barrier_rise)
				if item.id=="exit":draw_gate(p,1.0 if drawing_neighbor and (neighbor_return_gate or door_is_open("exit")) else float(item.get("gate_amount",0.0)))
			elif kind=="flashlight_pedestal":draw_sprite("pedestal",p)
			elif kind=="stand_flashlight":draw_sprite("flashlight_rest",p)
			elif kind=="weapon_crate":weapon_crates.draw(item,p)
			elif kind.begins_with("weapon_"):draw_sprite(kind,screen(item_display_position(item)))
			elif kind.begins_with("rack_") and item.id in save_data.weapons_taken: draw_sprite("rack_empty",p)
			elif kind=="mound": draw_sprite("dug" if item.id in save_data.dug else "mound",p)
			elif kind=="chest": draw_sprite("chest_open" if ((item.id=="final" and chest_open) or item.id in save_data.letters) else "chest",p,Color.WHITE,3.0 if item.id=="final" else 1.0)
			elif kind=="riddle_stone":draw_sprite(rune_stones.texture(item),screen(item_display_position(item)))
			elif level==6 and kind=="stone" and not item.get("wall",false):draw_sprite(rune_stones.texture(item),p)
			elif kind=="note" and item.id=="buried":draw_buried_paper(p,item.id in save_data.letters)
			elif kind=="note_open" and item.id=="buried":draw_buried_paper(p,true)
			elif kind in FLOWER_KINDS:
				draw_sprite(kind+"_pressed_"+str(clampi(roundi(float(item.get("press",0))*2),0,2)),p)
			elif kind=="gate_key":draw_sprite(kind,screen(item_display_position(item)),Color.WHITE,.5)
			elif kind=="accessory":draw_sprite("accessory_"+str(item.accessory),screen(item_display_position(item)))
			elif kind=="note": draw_sprite(kind,screen(item_display_position(item)))
			else: draw_sprite(kind,p)
			if kind in DOOR_KINDS:
				var open: bool = door_is_open(str(item.id))
				draw_texture_rect(glow,Rect2(p-Vector2(65,110),Vector2(130,150)),false,Color(.9,1,.9,1 if open else .2))
				if not open and kind!="doorway": draw_line(p+Vector2(-18,-36),p+Vector2(18,-36),Color("ab839a"),4)

	rune_stones.draw_insertions()
	# Batched radial textures approximate soft warm light without expensive real-time lights.
	for item in renderables:
		if level==6 and item.kind=="stone" and rune_stones.activated(str(item.id)):
			var center:=screen(item.pos)+Vector2(0,-48)
			var breathing:=1.0+sin(time*2.2+item.pos.x*.01)*.055
			draw_texture_rect(glow,Rect2(center-Vector2.ONE*58*breathing,Vector2.ONE*116*breathing),false,Color(1,.88,.72,.9))
			draw_texture_rect(glow,Rect2(center-Vector2.ONE*29,Vector2.ONE*58),false,Color(1,.92,.8,1))
		if item.kind in GLOW_KINDS or (item.kind=="chest" and chest_open):
			var p := screen(item.pos)-Vector2(0,42)
			var size := 150.0+sin(time*3+item.pos.x)*5
			draw_texture_rect(glow,Rect2(p-Vector2.ONE*size/2,Vector2.ONE*size),false)
	if not drawing_neighbor and nearest>=0 and playing and not paused and objects[nearest].kind!="sprout" and available(objects[nearest]):
		var p := screen(objects[nearest].pos)+Vector2(0,-88+sin(time*4)*3)
		draw_colored_polygon(PackedVector2Array([p+Vector2(-6,-5),p+Vector2(6,-5),p+Vector2(0,2)]),Color("ffe4a8"))
	draw_garden_needs()
	if level==5 and not drawing_neighbor:garden_quest.draw_hints()
	if not drawing_neighbor:draw_item_names()
	# Deterministic ambient fireflies and butterflies, no nodes allocated per frame.
	var ambient_view := viewport.grow(36.0)
	for i in range(132):
		var world := Vector2(fposmod(i*137.7,columns*TILE),fposmod(i*193.3,rows*TILE))+Vector2(sin(time*.3+i)*26,cos(time*.4+i)*18)
		var p := world+world_origin
		if not ambient_view.has_point(p):continue
		if world.y<6*TILE or world.y>(rows-6)*TILE or corridor_row(floori(world.y/TILE)) or not valid_ground(world):continue
		var alpha := .25+.4*(sin(time*1.7+i)+1)/2
		if level==5 and i%3==0:
			var flap := absf(sin(time*6+i))*5+1
			draw_rect(Rect2(p-Vector2(flap,2),Vector2(flap*2,4)),Color(.92,.66,.84,alpha))
		else:
			draw_texture_rect(glow,Rect2(p-Vector2(13,13),Vector2(28,28)),false,Color(1,.9,.65,alpha))
			draw_rect(Rect2(p,Vector2(2,2)),Color(1,.87,.62,alpha))
		if i%4==0:
			if not valid_ground(world+Vector2(sin(time*.7+i)*20,sin(time*.4+i)*30)): continue
			var petal := p+Vector2(sin(time*.7+i)*20, sin(time*.4+i)*30)
			draw_set_transform(petal,time*.3+i)
			draw_rect(Rect2(Vector2(-2,-1),Vector2(4,2)),Color(.95,.65,.78,.35))
			draw_set_transform(Vector2.ZERO)
	for part in particles:
		if part.get("ground",false) or part.get("foliage",false) or part.get("physical_fx",false):continue
		var position:=screen(part.pos)
		if not particle_view.has_point(position):continue
		var c: Color = part.color
		c.a = minf(1,part.life)
		if part.heart:draw_heart(position,1.2,c)
		else:draw_rect(Rect2(position,Vector2(3,3)),c)
	if level==1:draw_dark_room_skulls()
	if not drawing_neighbor:
		draw_extra_effects()
		weapon_crates.draw_fist()
		scene_fx.draw(false)
		draw_reply_deposit()
		world_tools.draw_falling()

	if level==6 and not drawing_neighbor:
		for n in range(puzzle.size()):
			var center := Vector2(74+n*65,225)
			draw_circle(center,23,Color(.12,.1,.18,.8));symbol(puzzle[n],center,CREAM)

func scroll_at(node: Node, pos: Vector2) -> ScrollContainer:
	if not is_instance_valid(node): return null
	for child in node.get_children():
		var found := scroll_at(child,pos)
		if found: return found
	if node is ScrollContainer and node.is_visible_in_tree() and node.get_global_rect().has_point(pos): return node
	return null

func add_corridors() -> void:
	if level==0:
		grid.reverse()
		for obj in objects: obj.pos.y = grid.size()*TILE-obj.pos.y
		player.y = grid.size()*TILE-player.y
	var width := grid[0].length()
	for i in range(5):
		grid.push_front("#".repeat(width))
		grid.append("#".repeat(width))
	for obj in objects: obj.pos.y += 5*TILE
	player.y += 5*TILE
	var north := MAZE_GATE_COLUMN if level==0 else 13
	var south := 1 if level==0 else 13
	for y in range(5):
		grid[y]=" ".repeat(width)
		grid[grid.size()-1-y]=" ".repeat(width)
	for y in range(0,7):
		for x in range(north-1,north+2): set_cell(x,y,".")
		if y<5:
			set_cell(north-2,y,"#");set_cell(north+2,y,"#")
	if level>0:
		for y in range(grid.size()-7,grid.size()):
			for x in range(south-1,south+2):set_cell(x,y,".")
			if y>=grid.size()-5:
				set_cell(south-2,y,"#");set_cell(south+2,y,"#")
	for side in [-2,2]:
		set_cell(north+side,5,"#")
		if level>0:set_cell(south+side,grid.size()-6,"#")
	for obj in objects:
		if obj.id=="exit":
			obj.kind="doorway"
			obj.pos=Vector2(north+.5,5.5)*TILE
	if level>0: put_object("doorway",Vector2i(south,grid.size()-6),"back")

func travel(destination: int) -> void:
	if transition or destination<0 or destination>6:return
	if room_cache_seed!=int(save_data.seed) or room_cache.size()!=7:prepare_room_cache(level)
	transition=true
	var previous:=level;var old_height:float=grid.size()*TILE
	var old_player:=player;var old_camera:=camera;var old_invincible:=invincible;var old_health:=health
	if held_item=="flashlight":return_held_tool(false,room_drop_point(destination>level))
	var carried_weapon:Dictionary={}
	var carried_shots:Array=[]
	if save_data.finished and held_item in ["sword","rifle","rpg"]:
		for field in ["magazine","reload_time","rpg_reload","attack_cd","attack_flash","rpg_windup","rpg_aim"]:carried_weapon[field]=get(field)
		carried_shots=shots.filter(func(shot):return shot.pos.distance_to(old_player)<650).duplicate(true)
		shots.assign(shots.filter(func(shot):return shot.pos.distance_to(old_player)>=650))
	var north:float=(15.5 if level==0 else 13.5)*TILE
	var old_center:float=north if destination>level else 13.5*TILE
	if held_item not in ["axe","shears","drill"] and not (save_data.finished and held_item in ["sword","rifle","rpg"]):return_held_tool(false,room_drop_point(destination>level))
	# State that must be captured in the room being left (the cat, the arena
	# checkpoint); the file itself is written once at the end of the travel.
	companion.save();arena_save.capture()
	var carried_prints:Array=footprints.filter(func(item):return item.pos.distance_to(old_player)<650).duplicate(true)
	var carried_particles:Array=particles.filter(func(item):return item.pos.distance_to(old_player)<650).duplicate(true)
	footprints.assign(footprints.filter(func(item):return item.pos.distance_to(old_player)>=650));particles.assign(particles.filter(func(item):return item.pos.distance_to(old_player)>=650))
	if destination<previous and destination not in save_data.open_gates:save_data.open_gates.append(destination)
	cache_current_room(false);activate_cached_room(destination,false)
	var new_center:float=13.5*TILE if destination>previous else (15.5 if destination==0 else 13.5)*TILE
	var delta:=Vector2(new_center-old_center,grid.size()*TILE+HALL_SEAM*2 if destination>previous else -old_height-HALL_SEAM*2)
	player=old_player+delta;camera=old_camera+delta;invincible=old_invincible;health=old_health
	companion.handoff(delta)
	for field in carried_weapon:set(field,carried_weapon[field])
	for shot in carried_shots:shot.pos+=delta;shots.append(shot)
	for item in carried_prints:item.pos+=delta;footprints.append(item)
	for item in carried_particles:item.pos+=delta;particles.append(item)
	save_data.level=destination;transition=false
	if is_instance_valid(fog):fog.visible=level==1
	# The page frame swap (JavaScript) and the save write each cost several ms
	# in the browser; they run on later frames, not in the crossing frame.
	# Leaving the page still flushes the pending save (gardenSaveNow).
	update_fog();find_nearest();update_hud();room_theme_frames=3;persist_soon()

func debug_travel(destination: int) -> bool:
	if not debug_mode or transition or not session_prepared or not room_cache.has(destination):
		return false
	if reply_deposit_active or (playing and paused and not is_instance_valid(modal)):
		return false

	transition = true
	world_tools.stop_drill()
	drill_touch_id = -1
	beam_pond.riding = -1
	beam_pond.hop = 0.0
	if destination != level:
		if room_bound_item():
			return_held_tool()
		companion.save()
		arena_save.capture()
		cache_current_room(false)
		activate_cached_room(destination, false)

	var spawn: Vector2 = room_cache[destination].debug_spawn
	player = spawn if valid_ground(spawn) and not blocked(spawn) else accessory_drop_position(spawn)
	health = maxi(1, health)
	invincible = maxf(1.0, invincible)
	task_time = 0
	rpg_windup = -1
	resting = ""
	moving = false
	walk_facing = Vector2.UP
	direction = 0
	stride_distance = 0
	royal_cloth.reset()
	save_data.started = true
	save_data.level = destination
	playing = true
	clear_modal()
	transition = false
	if destination == TITLES.size() - 1:
		position_at_debug_chest()
	companion.restore()
	camera = camera_target()
	room_theme_frames = -1
	sync_room_theme()
	find_nearest()
	update_hud()
	update_fog()
	queue_redraw()
	return true

func position_at_debug_chest() -> void:
	var entrance := player
	var chest_index := objects.find_custom(func(obj):return obj.id == "final")
	if chest_index < 0:return
	var chest: Dictionary = objects[chest_index]
	for offset in [
		Vector2(0, 46), Vector2(-36, 32), Vector2(36, 32),
		Vector2(-40, 12), Vector2(40, 12), Vector2(0, 16), Vector2.ZERO,
	]:
		var point: Vector2 = chest.pos + offset
		if not valid_ground(point) or blocked(point):continue
		player = point
		find_nearest()
		if nearest >= 0 and objects[nearest].id == "final":return
	player = entrance

func begin_task(kind: String, target: Vector2, duration: float) -> void:
	task_return_direction=direction;task_return_facing=walk_facing;task_return_aim=aim
	task_kind = kind
	task_target = target
	task_time = duration
	task_duration = duration
	moving = false
	if kind.begins_with("dig:"):scene_fx.soil(target,12);world_tools.soil_fx_clock=.075
	var toward := target-player
	walk_facing=toward.normalized()
	if absf(toward.x)>absf(toward.y):direction=1 if toward.x<0 else 3
	else:direction=0 if toward.y<0 else 2
	if garden_quest.is_trimming(kind):return
	var garden_sound:String=garden_quest.TASK_SOUNDS.get(kind.get_slice(":",0),"")
	if not garden_sound.is_empty():
		sfx(garden_sound);return
	sfx("chop_wood" if kind=="quest_chop" else "pick_stone" if kind=="quest_mine" else "craft_bench" if kind.begins_with("quest_") else "axe" if kind.begins_with("axe:") else "shears" if kind.begins_with("snip") else "rake" if kind in ["new_bed"] or kind.begins_with("uproot:") else "rake" if kind.begins_with("rake:") else "fill" if kind=="fill" else "dig" if kind.begins_with("dig:") else "paper" if kind.begins_with("fertilize:") else "paper" if kind.begins_with("quest_") else "water")

func update_tasks(delta: float) -> void:
	if task_time<=0: return
	if level==5 and garden_quest.is_trimming(task_kind):
		var elapsed:=task_duration-task_time
		garden_quest.update_snips(elapsed,elapsed+delta)
	task_time -= delta
	if task_time>0: return
	if level==5 and garden_quest.complete(task_kind,task_target):pass
	elif dig_quest.complete(task_kind,task_target):pass
	elif world_tools.complete(task_kind,task_target):pass
	elif task_kind=="drill":pass
	elif task_kind=="fill":
		water = 6
		save_data.water = water
		notify(tx("water_filled"))
	elif task_kind.begins_with("water:"):
		var id := task_kind.trim_prefix("water:")
		stats.add(self,"waterings")
		water -= 1
		save_data.water = water
		plants[id].absorbed_fertilizer=true
		plants[id].remaining = FLOWER_GROWTH_SECONDS[clampi(int(plants[id].stage),0,FLOWER_STAGE_FULL-1)]
		burst(task_target,12,Color("9fdce1"))
	elif task_kind.begins_with("dig:"):
		world_tools.excavate(task_target)
		dig_quest.wear_shovel()
	elif task_kind.begins_with("rake:"):
		save_data.cleaned.append(task_kind.trim_prefix("rake:"));burst(task_target,8,Color("8ca465"))
	elif task_kind.begins_with("fertilize:"):
		fertilized.append(task_kind.trim_prefix("fertilize:"));burst(task_target,10,Color("c8aa7d"))
	if task_kind.begins_with("dig:"):normalize_dig_site()
	direction=task_return_direction;walk_facing=task_return_facing;aim=task_return_aim
	find_nearest();update_hud();persist()

func update_plants(delta: float) -> void:
	var changed:=false
	for id in plants:
		var plant:Dictionary=plants[id]
		var stage:=int(plant.stage)
		if stage>=FLOWER_STAGE_FULL:continue
		var remaining:=float(plant.remaining)
		if remaining<0.0:continue # Currently being watered.
		if remaining>0.0:
			plant.remaining=maxf(0.0,remaining-delta)
			if plant.remaining>0.0:continue
			plant.stage=stage+1
			plant.dry_in=SPROUT_DRY_TIME
			if plant.stage==FLOWER_STAGE_FULL and id not in watered:
				stats.add(self,"blooms")
				watered.append(id)
				save_data.watered = watered.duplicate()
				sfx("chime")
				if level==5:garden_goal_advanced()
			changed=true
		elif stage>0:
			plant.dry_in=maxf(0.0,float(plant.get("dry_in",SPROUT_DRY_TIME))-delta)
			if plant.dry_in==0.0:
				plant.stage=0
				plant.withered=true
				changed=true
	if changed:persist()

func damage_enemy(index: int, damage: float, push: Vector2) -> void:
	if index<0 or index>=enemies.size(): return
	var enemy := enemies[index]
	if enemy.state=="spawn": return

	enemy.hit_until=time+.18
	if not room_remains.has(level):room_remains[level]=[]
	var pool := Vector2(roundf(enemy.pos.x/28)*28,roundf(enemy.pos.y/28)*28)
	if not room_remains[level].any(func(r):return r.kind=="blood_pool" and r.pos.distance_to(pool)<20):
		room_remains[level].append({"kind":"blood_pool","pos":pool+Vector2(0,5),"scale":randf_range(1.0,1.5)})
	for n in range(22):particles.append({"pos":enemy.pos+Vector2(0,-28),"vel":Vector2(randf_range(-65,65),randf_range(-85,0)),"life":randf_range(.3,.6),"color":Color("c74960"),"heart":false})
	enemy.hp -= damage
	enemy.alert=4.0;enemy.aggro=true
	if not enemy.get("boss",false):enemy.state = "rest";enemy.timer = .3
	var target: Vector2 = enemy.pos+push
	if not blocked(target): enemy.pos=target
	burst(enemy.pos,8,Color("e9c2d5"))
	if enemy.hp<=0:
		stats.add(self,"kills")
		room_remains[level].append({"kind":"corpse"+str(5 if enemy.get("boss",false) else 6 if enemy.type in [5,6] else 7 if enemy.type==7 else int(enemy.type)),"pos":enemy.pos,"scale":1.8 if enemy.get("boss",false) else .72 if enemy.type==5 else 1.0})
		enemies.remove_at(index)

func update_shots(delta: float) -> void:
	for i in range(shots.size()-1,-1,-1):
		var shot := shots[i]
		if float(shot.life)<=0 or not Vector2(shot.vel).is_finite() or Vector2(shot.vel).length_squared()<.001:
			shots.remove_at(i);continue
		if shot.kind in ["enemy_bullet","enemy_rocket"]:
			battle.normalize_projectile(shot)
			if float(shot.range_left)<=.25:shots.remove_at(i);continue
		shot.age += delta
		if shot.kind=="rpg":shot.vel=shot.vel.normalized()*(75.0+425.0*(1.0-exp(-shot.age*2.7)))
		var start: Vector2 = shot.pos
		var motion:Vector2=shot.vel*delta
		if shot.kind in ["enemy_bullet","enemy_rocket"] and shot.has("range_left"):motion=motion.limit_length(maxf(0,float(shot.range_left)))
		var end: Vector2 = start+motion
		var segment := end-start
		var distance := segment.length()
		var wall_t := 1.1
		for step in range(1,maxi(2,ceili(distance/8.0)+1)):
			var t := minf(1.0,float(step)*8.0/maxf(distance,.001))
			if projectile_blocked(start.lerp(end,t)):wall_t=t;break
		if shot.kind in ["enemy_bullet","enemy_rocket"]:
			var t:=clampf((player+Vector2(0,-26)-start).dot(segment)/maxf(.001,segment.length_squared()),0,1)
			var contact:=start.lerp(end,t).distance_to(player+Vector2(0,-26))<18 and t<=wall_t
			shot.pos=start.lerp(end,clampf(t if contact else wall_t,0,1)) if contact or wall_t<=1 else end
			shot.life-=delta
			if shot.kind=="enemy_rocket":scene_fx.trail(shot,start,shot.pos,delta)
			if shot.has("range_left"):shot.range_left=maxf(0,float(shot.range_left)-motion.length())
			var expired:bool=shot.life<=0 or float(shot.get("range_left",1))<=.25
			if contact:hurt(float(shot.get("damage",1.0)))
			if shot.kind=="enemy_rocket" and (contact or wall_t<=1 or expired):scene_fx.explosion(shot.pos);sfx_at("rpg_explosion",shot.pos)
			if contact or wall_t<=1 or expired:shots.remove_at(i)
			continue
		var hit_index := -1
		var hit_t := wall_t
		for j in range(enemies.size()):
			var enemy := enemies[j]
			if enemy.state=="spawn":continue
			var center: Vector2 = enemy.pos+Vector2(0,-24 if enemy.get("boss",false) else -16)
			var radius := 48.0 if enemy.get("boss",false) else 22.0 if enemy.type==5 else 30.0
			var offset := start-center
			var a := segment.length_squared()
			if a<.0001:
				if offset.length()<=radius and hit_t>0:hit_t=0;hit_index=j
				continue
			var b := 2.0*offset.dot(segment)
			var c := offset.length_squared()-radius*radius
			var discriminant := b*b-4*a*c
			if discriminant<0:continue
			var t := 0.0 if c<=0 else (-b-sqrt(discriminant))/(2*a)
			if t>=0 and t<=1 and t<hit_t:hit_t=t;hit_index=j
		shot.pos=start.lerp(end,minf(1.0,hit_t))
		shot.life-=delta
		if shot.kind=="rpg":scene_fx.trail(shot,start,shot.pos,delta)
		var hit: bool = hit_index>=0 or wall_t<=1 or shot.life<=0
		if not hit:continue
		if shot.kind=="rpg":
			shake=maxf(shake,10.0*clampf(1-player.distance_to(shot.pos)/750,0,1));sfx_at("rpg_explosion",shot.pos);scene_fx.explosion(shot.pos)
		if hit_index>=0:damage_enemy(hit_index,99.0 if shot.kind=="rpg" else 8.5,shot.vel.normalized()*9)
		shots.remove_at(i)

func draw_hand_items() -> void:
	if level==5 and held_item in garden_quest.TOOLS:garden_quest.draw_held()
	if (level==4 or save_data.finished) and not weapon.is_empty():
		var p := screen(right_hand_position())-aim*(attack_flash/.22)*(14.0 if weapon=="rpg" else 11.5)
		var swing := sin((1-attack_flash/.22)*PI)*1.5 if weapon=="sword" and attack_flash>0 else 0.0
		var left := aim.x<0
		var rotation := (aim.angle()+PI/2) if weapon=="sword" else (atan2(-aim.y,-aim.x) if left else aim.angle())
		draw_set_transform(p,rotation+swing,Vector2(-1 if left and weapon!="sword" else 1,1))
		if weapon=="rpg":draw_texture_rect(rpg_textures["empty" if rpg_reload>0 else "loaded"],Rect2(Vector2(-32,-25.6),Vector2(76.8,38.4)),false)
		else:
			var grip:=Vector2(15,38) if weapon=="sword" else Vector2(13,30)
			var id:int=sprites["weapon_"+weapon]
			draw_texture_rect_region(atlas,Rect2(-grip*1.2,Vector2(32,48)*1.2),Rect2(Vector2(id%16*32,id/16*48),Vector2(32,48)))
		draw_set_transform(Vector2.ZERO)
		if attack_flash>0 and weapon=="sword":
			var angle := aim.angle()
			var progress := 1.0-attack_flash/.22
			for trail in range(4):
				var sweep := angle-1.2+progress*2.4-trail*.12
				draw_arc(screen(player)+Vector2(0,-20),95+trail*5,sweep-.65,sweep+.2,18,Color(1,.93,.79,(1-progress)*(.55-trail*.1)),4-trail*.5)
		if attack_flash>0 and weapon!="sword":
			var muzzle := screen(rifle_muzzle()) if weapon=="rifle" else screen(rpg_muzzle())
			draw_texture_rect(glow,Rect2(muzzle-Vector2(30,30),Vector2(60,60)),false,Color(1,.8,.5,attack_flash*4))
	if weapon=="rpg" and rpg_reload>0 and (level==4 or save_data.finished):
		var bar := screen(player)+Vector2(-25,-95)
		draw_rect(Rect2(bar,Vector2(50,5)),INK);draw_rect(Rect2(bar,Vector2(50*(1-rpg_reload/RPG_RELOAD),5)),CREAM)
		if rpg_reload<.3:
			var insertion := screen(player)+Vector2(14,-28)-aim*(rpg_reload/.3)*26
			draw_set_transform(insertion,aim.angle());draw_sprite("rocket_item",Vector2(0,16),Color.WHITE,.45);draw_set_transform(Vector2.ZERO)
	if weapon=="rifle" and (level==4 or save_data.finished):
		draw_string(body_font,screen(player)+Vector2(6,-55),tx("ammo_counter").format({"current":magazine,"capacity":30}),HORIZONTAL_ALIGNMENT_LEFT,-1,13,CREAM)
		if reload_time>0:
			var bar := screen(player)+Vector2(-28,-102)
			draw_rect(Rect2(bar,Vector2(56,6)),INK);draw_rect(Rect2(bar,Vector2(56*(1-reload_time/1.8),6)),CREAM)
	if held_item in HAND_TOOL_KINDS:
		var pose:=held_tool_pose()
		var texture:String="fertilizer_open" if task_time>0 and task_kind.begins_with("fertilize:") else "shears_closed" if held_item=="shears" and task_time>0 and task_time<task_duration*.55 else "drill_spin"+str(int(time*22)%2) if held_item=="drill" and world_tools.drilling else held_item
		draw_set_transform(screen(pose.hand),pose.angle,pose.flip)
		if texture=="quest_axe":texture="axe"
		if texture=="shovel" and level==3 and dig_quest.state().broken:texture="shovel_broken"
		var id:int=sprites[texture]
		draw_texture_rect_region(atlas,Rect2(-pose.anchor*pose.scale,Vector2(32,48)*pose.scale),Rect2(Vector2(id%16*32,id/16*48),Vector2(32,48)))
		draw_set_transform(Vector2.ZERO)
	if level==3 and task_kind=="quest_chop" and task_time>0:
		var bar:=screen(dig_quest.point("tree"))+Vector2(-35,-185)
		draw_rect(Rect2(bar,Vector2(70,6)),INK)
		draw_rect(Rect2(bar,Vector2(70*(1-float(dig_quest.state().hits)/float(dig_quest.state().tree_hits)),6)),Color("a8c394"))

func draw_extra_effects() -> void:
	if playing and held_item=="can":
		var water_position := screen(player) + Vector2(-26, -134 if level==4 and wave>0 and not combat_done else -120)
		var display_water := float(water)
		if task_time>0 and task_duration>0:
			var progress := clampf(1-task_time/task_duration, 0, 1)
			if task_kind=="fill":display_water = lerpf(water, 6, progress)
			elif task_kind.begins_with("water:") or task_kind.begins_with("garden_water:"):display_water = maxf(0, water-progress)
		draw_rect(Rect2(water_position-Vector2.ONE, Vector2(54, 8)), Color("232d43"))
		draw_rect(Rect2(water_position, Vector2(52, 6)), Color("36536e"))
		var fill_width := roundf(52 * clampf(display_water/6.0, 0, 1))
		if fill_width>0:
			draw_rect(Rect2(water_position, Vector2(fill_width, 6)), Color("73cdef"))
	if level==4 and inside_main_room() and wave>0 and not combat_done and playing:
		var p:=screen(player)+Vector2(-27,-104)
		draw_rect(Rect2(p-Vector2.ONE,Vector2(56,9)),Color("292735"));draw_rect(Rect2(p,Vector2(54,7)),Color("574153"))
		draw_rect(Rect2(p,Vector2(54*clampf(health/8.0,0,1),7)),Color("d38fa8") if invincible>0 else Color("99b990"))
	for shot in shots:
		var p := screen(shot.pos)
		if shot.kind=="rpg":
			scene_fx.draw_jet(p,shot.vel.normalized(),shot.age)
			draw_set_transform(p,shot.vel.angle())
			draw_sprite("rocket_item",Vector2(0,20),Color.WHITE,.55)
			draw_set_transform(Vector2.ZERO)
			draw_texture_rect(glow,Rect2(p-Vector2(25,25),Vector2(50,50)),false,Color(1,.7,.35,.6))
		elif shot.kind=="enemy_rocket":
			draw_set_transform(p,shot.vel.angle());draw_sprite("rocket_item",Vector2(0,20),Color.WHITE,.55);draw_set_transform(Vector2.ZERO)
			scene_fx.draw_jet(p,shot.vel.normalized(),shot.age)
		elif shot.kind=="enemy_bullet":battle.draw_bullet(shot,p)
		else:battle.draw_bullet(shot,p)
	if not hand_is_behind():draw_hand_items()
	var watering:=task_kind=="fill" or task_kind.begins_with("water:") or task_kind.begins_with("garden_water:")
	var raking:=task_kind.begins_with("rake:") or task_kind.begins_with("garden_rake:")
	if task_time>0 and (watering or raking or task_kind.begins_with("fertilize:")):
		var pose:=held_tool_pose()
		var origin:=screen(pose.tip)
		var target:=screen(task_target)+Vector2(0,-10)
		if task_kind=="fill":origin=target+Vector2(0,-45);target=screen(pose.hand)+Vector2(0,10)
		for i in range(22 if watering else 12):
			var progress:=fposmod((task_duration-task_time)*2.1+i*.047,1.0)
			var drop:=origin.lerp(target,progress)+Vector2(sin(i*3.1)*2,progress*progress*8)
			draw_rect(Rect2(drop,Vector2(2,3) if watering else Vector2(2,2)),Color("b8e8ed") if watering else Color("8b9c61") if raking else Color("e4c99d"))
		if not watering:
			var bar:=screen(player)+Vector2(-25,-93)
			draw_rect(Rect2(bar,Vector2(50,5)),INK)
			draw_rect(Rect2(bar,Vector2(50*clampf(1-task_time/maxf(.01,task_duration),0,1),5)),PINK)

func setup_fog() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 1
	add_child(layer)
	fog = ColorRect.new()
	fog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader:=preload("res://shaders/flashlight.gdshader")
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("hero_atlas",atlas)
	fog.material = material
	layer.add_child(fog)

func update_fog() -> void:
	gate_junctions.update_lights()
	if not is_instance_valid(fog):return
	if level not in ROOMS_0_1_2 or not room_cache.has(1):fog.visible=false;return
	var material:ShaderMaterial=fog.material
	var dark_grid:Array=grid if level==1 else room_cache[1].grid
	var dark_height:float=dark_grid.size()*TILE
	var origin:=Vector2.ZERO
	if level==0:origin=Vector2(2*TILE,-dark_height)
	elif level==2:origin=Vector2(0,grid.size()*TILE)
	var local_player:=player-origin
	var opacity:=smoothstep(0,1,clampf(minf(local_player.y,dark_height-local_player.y)/(5*TILE),0,1))
	var dark_objects:Array=objects if level==1 else room_cache[1].objects
	fog.visible=true
	var gate_lights:=PackedVector2Array()
	for door in dark_objects:
		if door.kind=="doorway":
			for side in SIDES:gate_lights.append(screen(door.pos+origin)+Vector2(side*99,-47))
	material.set_shader_parameter("gate_lights",gate_lights)
	material.set_shader_parameter("gate_light_count",gate_lights.size())
	material.set_shader_parameter("room_band",Vector2(screen(origin+Vector2(0,3*TILE)).y,screen(origin+Vector2(0,dark_height-3*TILE)).y))
	material.set_shader_parameter("room_opacity",opacity)
	var facing: Vector2 = walk_facing.normalized()
	if joy_vector.length()>.2: facing=joy_vector.normalized()
	material.set_shader_parameter("light_pos",screen(held_tool_pose().tip) if held_item=="flashlight" else screen(player)+Vector2(14,-33))
	material.set_shader_parameter("hero_pos",screen(player)+Vector2(0,-35))
	material.set_shader_parameter("view_size",get_viewport_rect().size)
	var facing_id:=visual_facing()
	var occlude_hero:=held_item=="flashlight" and level==1 and facing_id in FACES_0_4_5 and resting.is_empty()
	material.set_shader_parameter("hero_occludes_light",occlude_hero)
	if occlude_hero:
		var frame:=player_walk_frame()
		var frame_names:Array[String]=["hero%d_%d"%[facing_id,frame]]
		var cloth_tiles:=PackedVector2Array([Vector2(-1,0),Vector2(-1,0)])
		var lining_tiles:=cloth_tiles.duplicate()
		var row_ranges:=PackedVector2Array()
		row_ranges.resize(18)
		for item in OUTFIT_ORDER:
			if item not in save_data.wearing:continue
			var garment:int=royal_cloth.ITEMS.find(item)
			if garment<0:
				frame_names.append("wear_%s_%d_%d"%[item,facing_id,frame])
				continue
			cloth_tiles[garment]=royal_cloth.tile(garment,facing_id,frame)
			lining_tiles[garment]=royal_cloth.lining_tile(garment,facing_id,frame)
			var nodes:PackedVector2Array=royal_cloth.vertices(garment)
			material.set_shader_parameter("dress_nodes" if garment==0 else "mantle_nodes",nodes)
			for row in range(9):
				var limits:=Vector2(nodes[row*7].y,nodes[row*7].y)
				for col in range(1,7):
					var y:=nodes[row*7+col].y
					limits=Vector2(minf(limits.x,y),maxf(limits.y,y))
				row_ranges[garment*9+row]=limits
		material.set_shader_parameter("cloth_tiles",cloth_tiles)
		if cloth_tiles[0].x>=0 or cloth_tiles[1].x>=0:
			material.set_shader_parameter("cloth_atlas",royal_cloth.atlas())
			material.set_shader_parameter("lining_tiles",lining_tiles)
			material.set_shader_parameter("cloth_row_ranges",row_ranges)
		var tiles:=PackedVector2Array()
		for frame_name in frame_names:
			if not sprites.has(frame_name):continue
			if tiles.size()>=7:break
			var id:int=sprites[frame_name]
			tiles.append(Vector2(id%16,id/16))
		var tile_count:=tiles.size()
		while tiles.size()<7:tiles.append(Vector2.ZERO)
		material.set_shader_parameter("hero_tiles",tiles)
		material.set_shader_parameter("hero_tile_count",tile_count)
		material.set_shader_parameter("hero_top_left",screen(player)+body_motion()-Vector2(32,86))
	var stride := 1.0 if moving and not paused else 0.0
	flashlight_motion=move_toward(flashlight_motion,stride,minf(get_process_delta_time(),.1)*3)
	var motion := flashlight_motion
	# Coherent noise changes targets continuously; no per-frame random jumps.
	var n_sway := flashlight_noise.get_noise_2d(time*2.8,11)
	var n_focus := flashlight_noise.get_noise_2d(time*.85,57)
	var n_size := flashlight_noise.get_noise_2d(time*.55,103)
	var n_soft := flashlight_noise.get_noise_2d(time*.7,211)
	var n_brightness := flashlight_noise.get_noise_2d(time*1.9,401)
	var sway := n_sway*(.018+motion*.15)+n_size*.018
	var interval := floorf(time/3.8)
	var chance := fposmod(sin(interval*12.9898+float(flashlight_noise.seed%1000))*43758.5453,1)
	var phase := fposmod(time,3.8)
	var dip := (.28*exp(-pow((phase-1.0)/.085,2))+.16*exp(-pow((phase-1.25)/.10,2))) if chance>.42 else 0.0
	material.set_shader_parameter("light_dir",facing.rotated(sway))
	material.set_shader_parameter("optics",Vector4(1+n_focus*(.015+motion*.12),1+n_size*(.01+motion*.09),1+n_soft*(.02+motion*.18),.97+n_brightness*.04-dip))
	material.set_shader_parameter("enabled",held_item=="flashlight")
	material.set_shader_parameter("ground_light",false)
	if held_item!="flashlight":
		for obj in dark_objects:
			if obj.id!="flashlight":continue
			var light_origin:=screen(obj.pos+origin)+(Vector2(9,1) if obj.get("ground_tool",false) else Vector2(23,-44))
			material.set_shader_parameter("enabled",true)
			material.set_shader_parameter("ground_light",true)
			material.set_shader_parameter("light_pos",light_origin)
			material.set_shader_parameter("light_dir",Vector2.RIGHT.rotated(float(obj.get("beam_angle",0))+sway*.3))
			break

func dark_letter_count() -> int:
	var count := 0
	for id in ["shade_1","shade_2","shade_3"]:
		if id in save_data.letters: count+=1
	return count

func dark_letters_found() -> bool:
	return dark_letter_count()==3

func update_new_rooms(delta: float) -> void:
	if level==1:
		skull_clock -= delta
		if skull_clock<=0:
			skull_clock=randf_range(2.0,3.5)
			if held_item=="flashlight":
				var facing: Vector2 = walk_facing.normalized()
				if joy_vector.length()>.2:facing=joy_vector.normalized()
				for attempt in range(6):
					var pos := player+Vector2(14,-33)+facing.rotated(randf_range(-.25,.25))*randf_range(75,145)
					if not blocked(pos):skulls.append({"pos":pos,"life":.8});break

		for i in range(skulls.size()-1,-1,-1):
			skulls[i].life -= delta
			if skulls[i].life<=0: skulls.remove_at(i)

func draw_dark_room_skulls() -> void:
	for skull in skulls:
		draw_sprite("skull",screen(skull.pos),Color(1,1,1,minf(1,skull.life)))

func dig_here() -> void:
	if level==3 and dig_quest.state().get("broken",false):notify(tx("shovel_needs_repair"));return
	if task_time>0:return
	var pos:Vector2=world_tools.ground_point()
	if not world_tools.soil(pos):notify(tx("digging_bounds"));return
	if world_tools.has_sample(pos):return
	begin_task("dig:%d:%d"%[pos.x,pos.y],pos,.5)

func draw_corridor_extensions() -> Array[Dictionary]:
	var walls:Array[Dictionary]=[]
	var north := 15 if level==0 else 13
	var south := 13
	for end in ROOMS_0_1:
		if (level==0 and end==1) or (level==6 and end==0):continue
		var center:int=north if end==0 else south
		for j in range(1,6):
			var y:=-j if end==0 else grid.size()-1+j
			if (end==0 and y*TILE < -HALL_SEAM*2-5*TILE) or (end==1 and y*TILE >= grid.size()*TILE+HALL_SEAM*2+5*TILE):continue
			if screen(Vector2(0,y*TILE)).y < -120 or screen(Vector2(0,y*TILE)).y>get_viewport_rect().size.y+120:continue
			for x in range(center-2,center+3):
				var pos:=screen(Vector2(x,y)*TILE)
				draw_ground_region(ground,Rect2(pos,Vector2(48,48)),Rect2(Vector2(24,0),Vector2(24,24)))
				draw_corridor_edge_shade(pos,x,center)
				# Shared corridor wall pass follows both room floors.
	return walls

func draw_corridor_edge_shade(pos:Vector2,column:int,center:int)->void:
	var row:=floori((pos.y-screen(Vector2.ZERO).y)/TILE)
	if boundary_room(row)==1:return
	if column==center-1:
		draw_rect(Rect2(pos,Vector2(7,48)),Color(.10,.10,.16,.24))
		draw_rect(Rect2(pos+Vector2(7,0),Vector2(5,48)),Color(.10,.10,.16,.09))
	elif column==center+1:
		draw_rect(Rect2(pos+Vector2(43,0),Vector2(5,48)),Color(.10,.10,.16,.15))

func corridor_wall_kind(row: int) -> String:
	return "stone"

func boundary_layout(cell:Vector2i,owner:int)->Dictionary:
	var hall:=corridor_row(cell.y)
	var cx:=15 if level==0 and cell.y<5 else 13
	var side:=1 if cell.x>cx else -1
	# Canonical coordinates: upper-room south maps onto lower-room north.
	var row:=cell.y-grid.size() if hall and cell.y>=grid.size()-5 else cell.y
	var x:=absi(cell.x-cx) if hall else cell.x
	var pattern:=x*73856093+row*19349663+owner*104729
	var pick:=posmod(pattern+int(save_data.seed)*83492791,2147483647)
	var jitter:=Vector2(posmod(pick/17,7)-3,posmod(pick/43,5)-2)
	if hall:jitter.x*=side
	return {"variant":posmod(pick,16 if owner==1 else 4),"jitter":jitter,"mirror":hall and side>0}

func boundary_room(row:int)->int:
	# Rooms advance northwards: both halves belong to the physically upper room.
	return mini(level+1,6) if row<5 else level

func valid_ground(pos: Vector2) -> bool:
	if pos.x<0 or pos.y<0 or pos.x>=grid[0].length()*TILE or pos.y>=grid.size()*TILE: return false
	var c := Vector2i(pos/TILE)
	return c.x>=0 and c.y>=0 and c.y<grid.size() and c.x<grid[0].length() and grid[c.y][c.x]=="."

func decorate_beam_hall(rng:RandomNumberGenerator)->void:
	# Small groves along open banks and in the broad turnarounds. Keep the
	# middle of each turn and the three-cell rail lane free of solid props.
	var groves := [
		[Vector2i(2,7),Vector2i(3,7),Vector2i(2,8)],
		[Vector2i(7,6),Vector2i(8,7),Vector2i(8,6)],
		[Vector2i(21,7),Vector2i(22,7),Vector2i(22,6)],
		[Vector2i(28,6),Vector2i(28,7),Vector2i(29,7)],
		[Vector2i(27,30),Vector2i(28,30),Vector2i(28,29)],
		[Vector2i(6,31),Vector2i(7,31),Vector2i(7,32)],
		[Vector2i(4,9),Vector2i(5,9)],
		[Vector2i(2,29),Vector2i(3,30)],
		[Vector2i(2,32),Vector2i(3,32)],
		[Vector2i(24,7),Vector2i(25,7)],
		[Vector2i(23,29),Vector2i(24,30)],
		[Vector2i(25,32),Vector2i(26,32)],
		[Vector2i(3,11),Vector2i(4,11)],
		[Vector2i(5,30),Vector2i(6,29)],
		[Vector2i(12,11),Vector2i(12,12)],
		[Vector2i(17,10),Vector2i(18,11)],
		[Vector2i(12,27),Vector2i(12,28)],
		[Vector2i(16,27),Vector2i(17,28)],
		[Vector2i(21,31),Vector2i(22,31)],
		[Vector2i(29,31),Vector2i(29,32)],
		[Vector2i(23,6),Vector2i(24,6)],
		[Vector2i(29,8),Vector2i(28,8)],
		[Vector2i(16,31),Vector2i(17,31)],
		[Vector2i(18,31),Vector2i(18,32)],
	]
	for cluster in groves:
		var cell:Vector2i=cluster[rng.randi_range(0,cluster.size()-1)]
		put_object("tree_apples" if rng.randf()<.25 else "tree",cell,"beam_tree_%d"%objects.size(),true)
	# Use the edges of staging areas and banks, keeping the routes and
	# the gate's central approach clear.
	var crate_groups := [
		[Vector2i(11,31),Vector2i(11,32)],
		[Vector2i(16,32),Vector2i(17,32)],
		[Vector2i(2,11),Vector2i(2,12)],
		[Vector2i(8,30),Vector2i(9,31)],
		[Vector2i(14,10),Vector2i(15,11)],
		[Vector2i(19,26),Vector2i(19,27)],
		[Vector2i(26,30),Vector2i(27,31)],
		[Vector2i(26,6),Vector2i(27,6)],
	]
	for group in crate_groups:
		var cell:Vector2i=group[rng.randi_range(0,group.size()-1)]
		var point:=(Vector2(cell)+Vector2(.5,.5))*TILE
		if valid_ground(point) and not blocked(point):
			put_object("crate",cell,"",true)
	var flowers := [
		Vector2i(4,7),Vector2i(5,6),Vector2i(6,8),Vector2i(9,8),
		Vector2i(12,11),Vector2i(15,10),Vector2i(18,11),
		Vector2i(16,27),Vector2i(19,28),Vector2i(18,28),Vector2i(21,27),
		Vector2i(29,29),Vector2i(27,32),Vector2i(23,31),Vector2i(22,30),
		Vector2i(25,7),Vector2i(27,6),Vector2i(3,31),Vector2i(4,32),Vector2i(8,32),
	]
	for cell in flowers:
		var point:=(Vector2(cell)+Vector2(.5,.5))*TILE
		if valid_ground(point) and not blocked(point):
			put_object("blueflowers" if rng.randf()<.35 else "flowers",cell)

func finish_room_layout(rng: RandomNumberGenerator) -> void:
	if level==0:
		for x in range(15,30):set_cell(x,6,".")
		for y in range(grid.size()-5,grid.size()):grid[y]=" ".repeat(grid[0].length())
		grid[grid.size()-6]="#".repeat(grid[0].length())
	if level==6:
		put_object("skull_stand",Vector2i(4,14),"skull_stand",true)
		put_object("secret_book",Vector2i(4,10),"secret_book",true)
		put_object("stats_stone",Vector2i(22,10),"stats_stone",true)
		put_object("letter_box",Vector2i(4,18),"letter_archive",true)
		for y in range(5):grid[y]=" ".repeat(grid[0].length())
		grid[5]="#".repeat(grid[0].length())
	if level==2:
		objects.assign(objects.filter(func(o):return o.kind=="doorway"))
		# The letter waits on the dry bank after the lily crossing.
		put_object("note",Vector2i(rng.randi_range(13,18),26),"crossing")
		beam_traps.place_gap_obstacles(rng)
		decorate_beam_hall(rng)
		return
	objects.assign(objects.filter(func(o):return o.kind=="doorway" or valid_ground(o.pos)))
	if level==1:
		for obj in objects:
			if obj.kind=="stand_flashlight":obj.pos=Vector2(14.1,grid.size()-2.5)*TILE
		for spec in [["house",Vector2i(10,12)],["pond",Vector2i(19,15)],["bench",Vector2i(17,19)],["tree",Vector2i(8,17)],["tree",Vector2i(20,10)]]:
			put_object(spec[0],spec[1],"seat" if spec[0]=="bench" else "",true)
	if level in [1,5]:scatter_room_props(rng)
	if level==1:
		for obj in objects.duplicate():
			if obj.kind=="house":objects.append({"kind":"house_door","id":"house_door","pos":obj.pos+Vector2(0,.5),"solid":false,"opened":save_data.get("house_open",false)});objects.append({"kind":"skull_relic","id":"skull_relic","pos":obj.pos+Vector2(0,14),"solid":false})
	# Do not place trees on hedge cells or shuffle previously opened doors.
	var candidates: Array[Vector2] = []
	for y in range(8,grid.size()-8):
		await yield_room_build()
		for x in range(2,grid[0].length()-2):
			var pos := Vector2(x+.5,y+.5)*TILE
			if valid_ground(pos) and not blocked(pos) and not objects.any(func(o): return o.kind in ["house","pond"] and Rect2(o.pos-Vector2(75,160),Vector2(150,185)).has_point(pos)):candidates.append(pos)
	for obj in objects:
		if obj.id=="final_hint":
			obj.pos=Vector2(rng.randf_range(9.5,17.5),grid.size()-8.5)*TILE
			continue
		if (obj.kind!="note" and obj.id!="courage") or obj.id=="buried":continue
		if obj.id=="courage":
			var clear_candidates:Array[Vector2]=[]
			for point in candidates:
				await yield_room_build()
				if arena_chest_clear(point,obj):clear_candidates.append(point)
			if not clear_candidates.is_empty():obj.pos=clear_candidates[rng.randi_range(0,clear_candidates.size()-1)]
			else:push_error("Arena has no unobstructed reward chest position")
			continue
		if candidates.is_empty():break
		var index := rng.randi_range(0,candidates.size()-1)
		obj.pos=candidates[index];candidates.remove_at(index)
	if level==3 and save_data.buried_exposed and "buried" not in save_data.letters:
		objects.append({"kind":"note","id":"buried","pos":Vector2(save_data.dig_target[0],save_data.dig_target[1]),"solid":false})

func ensure_arena_chest_clearance()->void:
	if level!=4:return
	for chest in objects:
		if chest.id!="courage" or arena_chest_clear(chest.pos,chest):continue
		var candidates:Array[Vector2]=[]
		for y in range(8,grid.size()-8):
			for x in range(2,grid[0].length()-2):
				var point:=Vector2(x+.5,y+.5)*TILE
				if arena_chest_clear(point,chest):candidates.append(point)
		if candidates.is_empty():push_error("Arena has no unobstructed reward chest position");return
		var rng:=RandomNumberGenerator.new();rng.seed=int(save_data.seed)+48951
		chest.pos=candidates[rng.randi_range(0,candidates.size()-1)]

func arena_chest_clear(point:Vector2,chest:Dictionary)->bool:
	# Check the chest footprint and its visible sprite, not only a walkable point.
	for offset in [Vector2.ZERO,Vector2(-30,-20),Vector2(30,-20),Vector2(-30,16),Vector2(30,16)]:
		if not valid_ground(point+offset) or blocked(point+offset):return false
	var box:=Rect2(point-Vector2(32,86),Vector2(64,96)).grow(8)
	for prop in objects:
		if prop==chest:continue
		var bounds:=Rect2(prop.pos-Vector2(32,86),Vector2(64,96))
		if prop.kind=="weapon_crate":bounds=Rect2(prop.pos-Vector2(64,86),Vector2(128,96))
		elif prop.kind=="doorway":bounds=Rect2(prop.pos-Vector2(144,160),Vector2(288,224))
		if box.intersects(bounds):return false
	return true

func scatter_room_props(rng: RandomNumberGenerator) -> void:
	# Each new game's seed places landmarks and tools independently across the room.
	# Saves rebuild the exact same layout; returning through a corridor never rerolls it.
	var kinds:=["house","pond","bench","tree","tree_apples","well","swing","can","rake","fertilizer","stand_flashlight"]
	var placed:Array[Dictionary]=[]
	for obj in objects:
		if obj.kind not in kinds or obj.get("ground_tool",false):continue
		if obj.kind=="stand_flashlight":continue # Its pedestal belongs in the entrance corridor.
		for attempt in range(180):
			var candidate:=Vector2(rng.randf_range(3.5,grid[0].length()-3.5),rng.randf_range(9.5,grid.size()-9.5))*TILE
			var radius:=105.0 if obj.kind in ["house","pond"] else 64.0
			if not valid_ground(candidate) or blocked(candidate):continue
			if placed.any(func(other):return candidate.distance_to(other.pos)<radius+float(other.radius)):continue
			obj.pos=candidate;placed.append({"pos":candidate,"radius":radius});break

func prepare_foliage_and_paths(rng: RandomNumberGenerator) -> void:
	if level==0:
		var edges: Array[Vector2i] = []
		for y in range(8,grid.size()-8):
			for x in range(2,grid[0].length()-2):
				if grid[y][x]!="#":continue
				if objects.any(func(obj):return obj.kind=="cat_hut" and obj.pos.distance_to(Vector2(x+.5,y+.5)*TILE)<100):continue
				if grid[y][x-1]=="." or grid[y][x+1]=="." or grid[y-1][x]=="." or grid[y+1][x]==".":edges.append(Vector2i(x,y))
		for obj in objects:
			if not str(obj.id).begins_with("secret"):continue
			var n := rng.randi_range(0,edges.size()-1)
			obj.pos=(Vector2(edges[n])+Vector2(.5,.5))*TILE;obj.hidden_hedge=true;edges.remove_at(n)
		for i in range(mini(12,edges.size())):
			var n := rng.randi_range(0,edges.size()-1)
			var cell := edges[n];edges.remove_at(n)
			var id := "berry_%d_%d"%[cell.x,cell.y]
			berry_cells[cell]=id
			put_object("berries",cell,id)
	if level not in [1,5]:return
	# A main garden walk connects the two doors; each destination joins it once.
	generating_paths=true
	var start:=Vector2(13.5,grid.size()-6.5)*TILE
	var end:=Vector2(13.5,7.5)*TILE
	var spine:=Curve2D.new();spine.bake_interval=6
	var spine_points:Array[Vector2]=[start]
	for n in range(1,5):
		var point:=start.lerp(end,float(n)/5)
		point.x+=rng.randf_range(-200,240);point.y+=rng.randf_range(-38,38)
		spine_points.append(point)
	spine_points.append(end)
	for n in range(spine_points.size()):
		var tangent:Vector2=(spine_points[mini(n+1,spine_points.size()-1)]-spine_points[maxi(0,n-1)])/7
		spine.add_point(spine_points[n],-tangent,tangent)
	var main_path:=roughen_path(await continuous_path(spine.get_baked_points(),start,end,rng),int(save_data.seed)+level)
	if main_path.size()>1:paths.append(main_path)
	if main_path.size()>12:
		# A second independent walk reconnects with the main route at both ends.
		var from:=main_path[int(main_path.size()*.15)]
		var to:=main_path[int(main_path.size()*.82)]
		var left_x:=start.x-rng.randf_range(360,420)
		var knots:Array[Vector2]=[from,Vector2(left_x+rng.randf_range(-25,25),start.lerp(end,.34).y),Vector2(left_x+rng.randf_range(-25,25),start.lerp(end,.69).y),to]
		var alternate:=Curve2D.new();alternate.bake_interval=6
		for n in range(knots.size()):
			var handle:Vector2=(knots[mini(n+1,knots.size()-1)]-knots[maxi(0,n-1)])/5
			alternate.add_point(knots[n],-handle,handle)
		paths.append(roughen_path(alternate.get_baked_points(),int(save_data.seed)+9811))
	path_pads.append({"pos":start,"radius":43.0})
	path_pads.append({"pos":end,"radius":43.0})
	var targets:Array[Dictionary]=[]
	for obj in objects:
		if obj.kind=="stand_flashlight" and corridor_row(floori(obj.pos.y/TILE)):continue
		if obj.kind in ["sprout","well","bench","swing","can","rake","fertilizer","note","stand_flashlight","house","pond","accessory"]:
			var radius:=90.0 if obj.kind=="house" else 80.0 if obj.kind=="pond" else 52.0 if obj.kind in ["well","bench","swing"] else 42.0 if obj.kind=="sprout" else 30.0
			obj.path_pad_radius=radius
			path_pads.append({"pos":obj.pos,"radius":radius})
			targets.append(obj)
	while not targets.is_empty():
		var best:=INF;var selected:=0;var anchor:=start
		for n in range(targets.size()):
			await yield_room_build()
			for path in anchor_paths(targets[n]):
				for point in path:
					var distance:float=point.distance_to(targets[n].pos)
					if distance<best:best=distance;selected=n;anchor=point
		var target:Dictionary=targets[selected];targets.remove_at(selected)
		var radius:float=target.path_pad_radius
		if best<=radius*.65:continue
		# Select a clear approach from the existing walk instead of routing
		# around an object. The shortest visible gentle curve wins.
		var branch:=PackedVector2Array()
		var approach_cost:=INF
		var clearance:=path_clearance_grid()
		var bend_fraction:=rng.randf_range(.34,.52)*(1 if rng.randf()<.5 else -1)
		for path in anchor_paths(target):
			for sample in range(0,path.size(),6):
				await yield_room_build()
				var candidate:Vector2=path[sample]
				var distance:float=candidate.distance_to(target.pos)
				if distance>=approach_cost:continue
				var outward:Vector2=(candidate-target.pos).normalized()
				var tip:Vector2=target.pos+outward*radius*.15
				var side:Vector2=(tip-candidate).normalized().orthogonal()
				for bend_sign in [-1,1]:
					var bend_amount:=clampf(distance*absf(bend_fraction)*bend_sign,-180,180)
					var curve:=Curve2D.new();curve.bake_interval=6
					# Broad offset waypoints give a wandering route, not a direct link.
					var waypoint_a:=candidate.lerp(tip,.34)+side*bend_amount
					var waypoint_b:=candidate.lerp(tip,.7)+side*bend_amount*.45
					var knots:Array[Vector2]=[candidate,waypoint_a,waypoint_b,tip]
					for k in range(knots.size()):
						var handle:Vector2=(knots[mini(k+1,knots.size()-1)]-knots[maxi(0,k-1)])/5
						curve.add_point(knots[k],-handle,handle)
					var points:=roughen_path(curve.get_baked_points(),int(save_data.seed)+selected*137+level*731)
					var clear:=true
					for point in points:
						if not path_point_safe(point):clear=false;break
					if clear:
						var cost:=distance+parallel_path_cost(points,clearance)
						if cost<approach_cost:branch=points;approach_cost=cost
		if branch.size()<2:continue
		# Begin at the last shared contact, so close parallel strips cannot form loops.
		var merge:=0;var junction:=branch[0]
		for n in range(branch.size()-2):
			for path in paths:
				for point in path:
					if branch[n].distance_to(point)<20:merge=n;junction=point;break
		var trimmed:=PackedVector2Array([junction])
		for n in range(merge+1,branch.size()):trimmed.append(branch[n])
		if trimmed.size()>1:
			paths.append(trimmed)
			path_targets.append({"id":target.id,"object":target,"path":paths.size()-1,"end":trimmed[-1]})
	if level==5:await add_garden_quest_paths()
	generating_paths=false
	await build_path_meshes()

func add_garden_quest_paths() -> void:
	# Short offshoots join the existing network in front of each station. Use
	# the same footprint, surface, and seeded irregular edges as garden paths.
	for obj in objects:
		if obj.kind not in garden_quest.KINDS or obj.kind=="garden_grass":continue
		var point:Vector2=obj.pos+Vector2(0,44 if obj.solid else 24)
		var closest:=INF
		var origin:=point
		for path in paths:
			await yield_room_build()
			for sample in path:
				var gap:float=point.distance_squared_to(sample)
				if gap<closest and not blocked(sample):closest=gap;origin=sample
		path_pads.append({"pos":point,"radius":20.0})
		if closest<16*16:continue
		var line:=PackedVector2Array()
		var steps:=maxi(2,ceili(origin.distance_to(point)/5.0))
		for index in range(steps+1):line.append(origin.lerp(point,float(index)/steps))
		var branch:=roughen_path(line,int(save_data.seed)+int(obj.pos.x)*31+int(obj.pos.y)*17)
		var obstructed:=false
		for sample in branch:
			if not blocked(sample):continue
			obstructed=true
			break
		if obstructed:
			var rng:=RandomNumberGenerator.new()
			rng.seed=int(save_data.seed)+587
			generating_paths=false
			var detour:=await continuous_path(branch,origin,point,rng)
			generating_paths=true
			if detour.size()>1:
				detour.insert(0,origin)
				detour.append(point)
				branch=detour
		paths.append(branch)
		path_targets.append({"id":obj.id,"object":obj,"path":paths.size()-1,"end":point})

func path_clearance_grid() -> Dictionary:
	var cells:Dictionary={}
	for path in paths:
		for n in range(1,path.size()-1,6):
			var cell:=Vector2i(path[n]/112)
			if not cells.has(cell):cells[cell]=[]
			cells[cell].append({"pos":path[n],"tangent":(path[n+1]-path[n-1]).normalized()})
	return cells

func parallel_path_cost(points: PackedVector2Array, cells: Dictionary) -> float:
	var penalty:=0.0
	for n in range(9,points.size()-9,6):
		var centre:=Vector2i(points[n]/112)
		var tangent:Vector2=(points[n+1]-points[n-1]).normalized()
		var nearest:=112.0
		var shared:=false
		for y in range(centre.y-1,centre.y+2):
			for x in range(centre.x-1,centre.x+2):
				for other in cells.get(Vector2i(x,y),[]):
					var distance:float=points[n].distance_to(other.pos)
					if distance<20:nearest=112;shared=true;break
					if absf(tangent.dot(other.tangent))>.82:nearest=minf(nearest,distance)
		if not shared:penalty+=maxf(0,112-nearest)*1.5
	return penalty

func anchor_paths(target: Dictionary) -> Array:
	# Nearby tools can form a short sequence. Other destinations branch off
	# the two main walks; some beds may share a smaller branch and a fork.
	if target.kind in ["can","rake","fertilizer"] or (target.kind=="sprout" and int(target.id)%3==1):return paths
	return paths.slice(0,mini(2,paths.size()))

func roughen_path(points: PackedVector2Array, path_seed: int) -> PackedVector2Array:
	if points.size()<3:return points
	var noise:=FastNoiseLite.new();noise.seed=path_seed;noise.frequency=.014;noise.fractal_octaves=3
	var result:=points.duplicate()
	var travelled:=0.0;var total:=0.0
	for n in range(1,points.size()):total+=points[n].distance_to(points[n-1])
	for n in range(1,points.size()-1):
		travelled+=points[n].distance_to(points[n-1])
		var strength:=clampf(minf(travelled,total-travelled)/40,0,1)
		var tangent:Vector2=(points[n+1]-points[n-1]).normalized()
		var candidate:=points[n]+tangent.orthogonal()*noise.get_noise_2d(points[n].x,points[n].y)*16*strength
		if valid_ground(candidate):result[n]=candidate
	return result

func draw_paths() -> void:
	if path_texture!=null:
		draw_texture_rect(path_texture,Rect2(screen(Vector2.ZERO),Vector2(grid[0].length(),grid.size())*TILE),false)

func update_vegetation(delta: float) -> void:
	vegetation_fx_cooldown=maxf(0,vegetation_fx_cooldown-delta)
	var flower_source := Vector2.INF
	if hedge_field!=null:hedge_field.update(delta,player)
	var contact := false
	for obj in objects:
		if obj.kind not in FLOWER_KINDS:continue
		var away: Vector2 = obj.pos-player
		var distance := away.length()
		var target := clampf((25-distance)/15,0,1)
		if distance<25:contact=true;flower_source=obj.pos
		if target>.01 or obj.has("press"):obj.press=lerpf(float(obj.get("press",0)),target,1-exp(-delta*11))
	var intent:=joy_vector.length() if joy_active else 0.0
	foliage_motion=maxf(hedge_field.contact_strength if hedge_field!=null else 0.0,1.0 if contact else 0.0)*minf(1,intent*2)
	if hedge_field!=null:foliage_motion=maxf(foliage_motion,clampf((hedge_field.motion_strength-3)/90,0,1)*.3)

	var hedge_touch: bool = level==0 and hedge_field!=null and hedge_field.contact_strength>.02
	var touched: bool = contact or hedge_touch
	var moved_since_emission := vegetation_fx_anchor==Vector2.INF or player.distance_to(vegetation_fx_anchor)>=vegetation_fx_spacing
	if touched and vegetation_fx_cooldown<=0 and (not vegetation_was_touched or moved_since_emission):
		vegetation_fx_cooldown=randf_range(.1417,.275)
		vegetation_fx_spacing=randf_range(5,9.33)
		vegetation_fx_anchor=player
		if randf()>.65:vegetation_was_touched=touched;return
		if hedge_touch:
			var best := INF
			var source := Vector2.INF
			for index in hedge_field.near_ids(player,42):
				var crown: Dictionary = hedge_field.crowns[index]
				var distance: float = crown.base.distance_squared_to(player)
				if not crown.get("hidden",false) and distance<best:best=distance;source=crown.base+crown.offset
			if source!=Vector2.INF:emit_vegetation_bits(source.lerp(player,.65),false)
		elif flower_source!=Vector2.INF:emit_vegetation_bits(flower_source,true)
	vegetation_was_touched=touched

func emit_vegetation_bits(origin: Vector2, petals: bool) -> void:
	if particles.size()>360:return
	var leaves:=0
	for part in particles:
		if part.get("foliage",false):
			leaves+=1
			if leaves>=16:return
	var amount := 1 if petals or randf()<.7 else 2
	for i in range(amount):particles.append(leaf_debris.spawn(origin,petals and i==0))

func draw_leaf_debris() -> void:
	var visible:=get_viewport_rect().grow(24)
	var room:=Rect2(Vector2.ZERO,Vector2(grid[0].length(),grid.size())*TILE)
	for part in particles:
		if not part.get("foliage",false):continue
		if not room.has_point(part.pos):continue
		var height: float = part.get("leaf_height",0.0)
		var point:=screen(part.pos)
		if not visible.has_point(point) and not visible.has_point(point-Vector2(0,height)):continue
		var flutter := sin(float(part.get("age",0))*float(part.get("flutter",4))+float(part.get("phase",0)))
		var floating: bool = not part.get("landed",false)
		var color: Color = part.color
		color.a=minf(1,float(part.life)/.7)
		if height>2 and shadow_floor_cell(part.pos) and not shadow_hidden_in_dark_room(screen(part.pos)):
			draw_set_transform(screen(part.pos).round(),0,Vector2(1,.4))
			draw_circle(Vector2.ZERO,2,Color(0,0,0,.12*color.a))
			draw_set_transform(Vector2.ZERO)
		var scale_factor: float = part.get("size",1.0)
		var position: Vector2 = part.pos-Vector2(0,height+flutter*minf(1,height/10)*1.3)
		draw_set_transform(screen(position).round(),float(part.spin),Vector2(.65+.35*absf(flutter) if floating else 1,1))
		draw_texture_rect_region(leaf_bits,Rect2(Vector2(-4,-4)*scale_factor,Vector2(8,8)*scale_factor),Rect2(int(part.get("variant",0))*8,0,8,8),color)
		draw_set_transform(Vector2.ZERO)

func update_foliage_audio(delta: float) -> void:
	if not is_instance_valid(foliage_voice):return
	var target:=foliage_motion if sound_on and playing and not paused and not transition and task_time<=0 else 0.0
	# One continuous recording, with gain envelopes. No periodic play()/stop() retriggers.
	foliage_gain=move_toward(foliage_gain,target,delta*(12 if target>foliage_gain else 5))
	if foliage_gain>.001:
		foliage_voice.volume_db=-18+linear_to_db(maxf(.001,foliage_gain*foliage_gain))
		if not foliage_voice.playing:foliage_voice.play()
	elif foliage_voice.playing:foliage_voice.stop()

var buried_paper_cache: Dictionary = {}
func draw_buried_paper(pos: Vector2, opened: bool) -> void:
	draw_texture_rect(buried_paper("note_open" if opened else "note"),Rect2(pos-Vector2(32,86),Vector2(64,96)),false)

func buried_paper(name:String) -> Texture2D:
	var opened:=name=="note_open"
	if not buried_paper_cache.has(name):
		var source := label_atlas_pixels
		var id: int = sprites[name]
		var image := Image.create(32,48,false,Image.FORMAT_RGBA8)
		for y in range(16 if opened else 26,43):
			for x in range(5,28):
				if y>=37 and Vector2((x-16)/10.0,(y-37)/5.0).length()>.9:continue
				image.set_pixel(x,y,source.get_pixel(id%16*32+x,id/16*48+y))
		buried_paper_cache[name]=ImageTexture.create_from_image(image)
	return buried_paper_cache[name]

func build_path_meshes() -> void:
	# Rasterise the whole network once. Shared junctions become one surface,
	# with no overlapping strips, stone borders, caps or camera-dependent edges.
	var size:=Vector2i(grid[0].length()*24,grid.size()*24)
	var coverage:=PackedFloat32Array();coverage.resize(size.x*size.y)
	for path:PackedVector2Array in paths:
		for n in range(path.size()-1):
			if n % 8 == 0:await yield_room_build()
			var steps:=maxi(1,ceili(path[n].distance_to(path[n+1])/2))
			for step in range(steps):
				var t:=float(step)/steps
				var point:=path[n].lerp(path[n+1],t)/2
				# A 7.5-pixel stamp reaches less than five pixels along
				# its foreshortened axis. Samples beyond that add zero coverage.
				for y in range(maxi(0,int(point.y-5)),mini(size.y,int(point.y+6))):
					for x in range(maxi(0,int(point.x-9)),mini(size.x,int(point.x+10))):
						var distance:=((Vector2(x+.5,y+.5)-point)/Vector2(1,GROUND_DEPTH)).length()
						var value:=7.5-distance
						coverage[y*size.x+x]=maxf(coverage[y*size.x+x],value+.01)
	# Pads and walks share the same union field and the same opaque soil pixels.
	for pad in path_pads:
		var centre:Vector2=pad.pos/2
		var radius:float=pad.radius/2
		for y in range(maxi(0,int(centre.y-radius*GROUND_DEPTH-1)),mini(size.y,int(centre.y+radius*GROUND_DEPTH+2))):
			for x in range(maxi(0,int(centre.x-radius-1)),mini(size.x,int(centre.x+radius+2))):
				var value:=radius-((Vector2(x+.5,y+.5)-centre)/Vector2(1,GROUND_DEPTH)).length()
				coverage[y*size.x+x]=maxf(coverage[y*size.x+x],value)
	var image:=Image.create(size.x,size.y,false,Image.FORMAT_RGBA8)
	for y in range(size.y):
		if y % 8 == 0:await yield_room_build()
		for x in range(size.x):
			var value:=coverage[y*size.x+x]
			if value<=0:continue
			var noise:=posmod((x/2)*73+(y/2)*137+int(save_data.seed),17)
			if value<.75 and noise<6:continue
			var above:=coverage[maxi(0,y-1)*size.x+x]
			var below:=coverage[mini(size.y-1,y+1)*size.x+x]
			var rim:=Color("795b3e") if above>below+.2 else Color("c39b65") if below>above+.2 else Color("967047")
			var color:=rim if value<1.25 else Color("ac8050") if value<2.3 else Color("bc925d")
			if value>2.3 and posmod(x*97+y*71,43)==0:color=Color("cda572")
			image.set_pixel(x,y,color)
	path_texture=ImageTexture.create_from_image(image)
	path_ground=image

func leave_footprint(direction: Vector2) -> void:
	stats.add(self,"steps")
	left_foot=not left_foot
	var stone := stone_surface(player)
	var position := player-direction*5+direction.orthogonal()*(5 if left_foot else -5)
	var rotation:=direction.angle()+PI/2
	if level==2 and (beam_pond.BOUNDS.has_point(player) or beam_pond.BOUNDS.grow(9).has_point(position)):
		beam_pond.record_print(position,rotation)
		return
	footprints.append({"pos":position,"rotation":rotation,"life":6.75,"stone":stone})
	if footprints.size()>113:footprints.pop_front()
	for n in range(8):
		if particles.size()>=420:break
		particles.append({"pos":position+Vector2(randf_range(-3,3),0),"vel":-direction*randf_range(5,14)+Vector2(randf_range(-9,9),randf_range(-12,-3)),"life":randf_range(.25,.5),"color":Color("b6ab9b") if stone else Color("a6b786"),"heart":false,"ground":true})

func draw_footprints() -> void:
	var id:int=sprites["footprint"]
	var visible := get_viewport_rect().grow(20)
	for footprint in footprints:
		var point:=screen(footprint.pos)
		if not visible.has_point(point):continue
		if level==2 and beam_pond.BOUNDS.grow(9).has_point(footprint.pos):continue
		if not world_tools.print_clear(footprint.pos,footprint.rotation):continue
		draw_set_transform(point,footprint.rotation)
		var garden_mark:bool=level==5 and footprint.pos.y>=7*TILE and footprint.pos.y<=(grid.size()-7)*TILE
		var color:=Color("74583f") if footprint.stone and garden_mark else Color("b8ab9a") if footprint.stone else Color("243a2d")
		color.a=(.78 if garden_mark else .56)*minf(1.0,footprint.life/2)
		draw_texture_rect_region(atlas,Rect2(Vector2(-4,-7),Vector2(8,14)),Rect2(Vector2(id%16*32+12,id/16*48+32),Vector2(8,14)),color)
	draw_set_transform(Vector2.ZERO)

func stone_surface(pos: Vector2) -> bool:
	if corridor_floor_point(pos) or corridor_row(floori(pos.y/TILE)):return true
	if level in [4,6]:return true
	for path in paths:
		for point in path:
			if pos.distance_squared_to(point)<225:return true
	return false

func path_point_safe(pos: Vector2) -> bool:
	if generating_paths:return valid_ground(pos)
	return valid_ground(pos) and not blocked(pos) and not objects.any(func(o):return o.solid and pos.distance_to(o.pos)<(110 if o.kind in ["house","pond"] else 72 if o.kind=="well" else 48)) and (generating_paths or not objects.any(func(o):return o.kind=="sprout" and o.pos.distance_to(pos)<45))

func continuous_path(points: PackedVector2Array, start: Vector2, end: Vector2, rng: RandomNumberGenerator) -> PackedVector2Array:
	var safe := true
	for point in points:
		if not path_point_safe(point):safe=false;break
	if safe:return points
	# Route around obstacles rather than splitting a branch into fading fragments.
	if path_navigation==null:
		path_navigation=AStarGrid2D.new();path_navigation.region=Rect2i(0,0,grid[0].length()*3,grid.size()*3)
		path_navigation.cell_size=Vector2(16,16);path_navigation.offset=Vector2(8,8)
		path_navigation.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES;path_navigation.update()
		for y in range(path_navigation.region.size.y):
			await yield_room_build()
			for x in range(path_navigation.region.size.x):
				var id := Vector2i(x,y);var pos := Vector2(id)*16+Vector2(8,8)
				path_navigation.set_point_solid(id,not path_point_safe(pos));path_navigation.set_point_weight_scale(id,rng.randf_range(.9,1.2))
	var from := nearest_path_node(start);var to := nearest_path_node(end)
	if from.x<0 or to.x<0:return PackedVector2Array()
	var route := path_navigation.get_point_path(from,to)
	for pass_index in range(8):
		for n in range(1,route.size()-1):
			var point := (route[n-1]+route[n]*2+route[n+1])/4
			if path_point_safe(point) and path_point_safe((point+route[n-1])/2) and path_point_safe((point+route[n+1])/2):route[n]=point
	return route

func nearest_path_node(pos: Vector2) -> Vector2i:
	var origin := Vector2i(pos/16)
	for radius in range(6):
		var best := Vector2i(-1,-1);var distance := INF
		for y in range(origin.y-radius,origin.y+radius+1):
			for x in range(origin.x-radius,origin.x+radius+1):
				var id := Vector2i(x,y)
				if not path_navigation.region.has_point(id) or path_navigation.is_point_solid(id):continue
				var d := pos.distance_squared_to(Vector2(id)*16+Vector2(8,8))
				if d<distance:distance=d;best=id
		if best.x>=0:return best
	return Vector2i(-1,-1)

func prepare_grass_details() -> void:
	var rng := RandomNumberGenerator.new();rng.seed=int(save_data.seed)+level*3763+9181
	for y in range(6,grid.size()-5):
		for x in range(1,grid[0].length()-1):
			if grid[y][x]!="." or rng.randf()>.34:continue
			grass_details.append({"pos":Vector2(x,y)*TILE+Vector2(rng.randf_range(5,43),rng.randf_range(6,44)),"kind":"grass_detail"+str(rng.randi_range(0,7))})

	grass_texture=null
	if level in [4,6]:return
	var base := grass_variants.get_image();base.convert(Image.FORMAT_RGBA8)
	var image := Image.create(grid[0].length()*24,grid.size()*24,false,Image.FORMAT_RGBA8)
	var lawn_stamps:Array[Dictionary]=[]
	for y in range(grid.size()):
		for x in range(grid[0].length()):
			image.blit_rect(base,Rect2i(posmod(x+int(save_data.seed),4)*24,(96 if level==0 else 0)+posmod(y+int(save_data.seed/7),4)*24,24,24),Vector2i(x*24,y*24))
	# Individual relief motifs are scattered once into the room bitmap. No repeated
	# large tile pattern, extra scene objects, or per-frame grass work is needed.
	var clumps:=grass_clumps.get_image();clumps.convert(Image.FORMAT_RGBA8)
	var palette:=1 if level==0 else 0
	var motifs:Array[Image]=[]
	for variant in range(16):
		for size in [8,11,14,18,22]:
			var motif:=clumps.get_region(Rect2i(variant*16,palette*16,16,16))
			motif.resize(size,size,Image.INTERPOLATE_NEAREST);motifs.append(motif)
	for y in range(2,image.get_height()-2,8):
		await yield_room_build()
		for x in range(2,image.get_width()-2,8):
			if rng.randf()<.42:continue
			var bare:=sin(x*.037+float(save_data.seed%77))*.55+cos(y*.043-x*.012)*.45
			if bare>.30:continue
			var point:=Vector2i(x+rng.randi_range(-3,3),y+rng.randi_range(-3,3))
			var cell:=Vector2i(Vector2(point)/24)
			if not shadow_floor_cell(cell) or corridor_row(cell.y):continue
			var chance:=rng.randf()
			var variant:=rng.randi_range(0,11) if chance<.975 else rng.randi_range(12,13) if chance<.992 else rng.randi_range(14,15)
			var motif:Image=motifs[variant*5+rng.randi_range(0,4)]
			var motif_size:=motif.get_width()
			var origin:=point-Vector2i(motif_size/2,motif_size*3/4)
			if level==5:lawn_stamps.append({"art":motif,"pos":origin,"root":point,"blades":variant<12})
			else:image.blend_rect(motif,Rect2i(Vector2i.ZERO,motif.get_size()),origin)
	var sheet := atlas.get_image();sheet.convert(Image.FORMAT_RGBA8)
	var detail_stamps:Dictionary={}
	for detail in grass_details:
		var id: int = sprites[detail.kind]
		if not detail_stamps.has(id):
			var motif:=sheet.get_region(Rect2i(id%16*32,id/16*48,32,48))
			motif.resize(19,29,Image.INTERPOLATE_NEAREST)
			detail_stamps[id]=motif
		var stamp:Image=detail_stamps[id]
		var point:=Vector2i(detail.pos/2)
		if level==5:lawn_stamps.append({"art":stamp,"pos":point+Vector2i(-10,-20),"root":point,"blades":false})
		else:image.blend_rect(stamp,Rect2i(0,0,19,29),point+Vector2i(-10,-20))
	if level==5:
		var piles:=objects.filter(func(obj):return obj.kind=="garden_grass")
		grass_texture=garden_lawn.prepare(image,lawn_stamps,piles,garden_quest.state().grass)
		return
	if level==0:
		if debug_mode:hedge_shadow_base=image.duplicate()
		await bake_hedge_shadow(image)
	grass_texture=ImageTexture.create_from_image(image)
	note_flowers.ground_built(grass_texture,image)

func refresh_debug_hedge_shadow()->void:
	if hedge_shadow_base==null or not room_cache.has(0):return
	var old_grid:=grid
	if level!=0:grid=room_cache[0].grid
	var image:Image=hedge_shadow_base.duplicate()
	bake_hedge_shadow(image)
	var texture:=ImageTexture.create_from_image(image)
	if level==0:grass_texture=texture
	room_cache[0].grass_texture=texture
	grid=old_grid
	queue_redraw()

func bake_hedge_shadow(image:Image)->void:
	# Joined rounded footprints form one continuous hedge shadow. A shallow
	# scallop only modulates the outer edge, never separate crown circles.
	var width:=image.get_width()
	var coverage:=PackedFloat32Array();coverage.resize(width*image.get_height())
	for y in range(5,grid.size()-5):
		for x in range(grid[0].length()):
			await yield_room_build()
			if grid[y][x]!="#":continue
			var centre:=Vector2(x*24+hedge_shadow_settings.offset_x,y*24+hedge_shadow_settings.offset_y)
			for py in range(maxi(0,y*24-12),mini(image.get_height(),y*24+46)):
				for px in range(maxi(0,x*24-12),mini(width,x*24+45)):
					var delta:Vector2=(Vector2(px,py)-centre).abs()-Vector2(hedge_shadow_settings.width,hedge_shadow_settings.height)
					var distance:float=Vector2(maxf(delta.x,0),maxf(delta.y,0)).length()+minf(maxf(delta.x,delta.y),0)-hedge_shadow_settings.rounding
					var ripple:float=hedge_shadow_settings.ripple_x*sin(float(px)*TAU/24.0)+hedge_shadow_settings.ripple_y*sin(float(py)*TAU/24.0)
					var alpha:float=hedge_shadow_settings.opacity*(1.0-smoothstep(hedge_shadow_settings.fade_start,hedge_shadow_settings.fade_end,distance+ripple))
					coverage[py*width+px]=maxf(coverage[py*width+px],alpha)
	for y in range(5*24,(grid.size()-5)*24):
		if y % 4 == 0:await yield_room_build()
		for x in range(width):
			var alpha:=coverage[y*width+x]
			if alpha<=0:continue
			var color:=image.get_pixel(x,y)
			image.set_pixel(x,y,Color(color.r*(1-alpha*hedge_shadow_settings.red),color.g*(1-alpha*hedge_shadow_settings.green),color.b*(1-alpha*hedge_shadow_settings.blue),color.a))

func level_complete() -> bool:
	match level:
		0:return has_maze_letters()
		1:return dark_letters_found()
		2:return "crossing" in save_data.letters
		3:return "buried" in save_data.letters
		4:return "courage" in save_data.letters
		5:return room_letters_complete()
	return save_data.finished

func draw_gate(pos: Vector2, amount: float) -> void:
	draw_gate_leaf("gate_panel",pos+Vector2(-72,-65))
	draw_gate_leaf("gate_ajar" if amount>.25 else "gate_panel",pos+Vector2(0,-65))
	gate_junctions.draw_hinges(pos,amount)
	if amount<=0:
		draw_sprite("lock_closed",pos+Vector2(0,-23),Color.WHITE,.5)
	else:
		var fall := clampf(amount*2,0,1)
		var lock_pos := pos+Vector2(8*fall,lerpf(-23,30,fall*fall))
		draw_sprite("lock_open_key",lock_pos,Color.WHITE,.5)

func draw_gate_leaf(name: String, pos: Vector2) -> void:
	if name=="gate_ajar":
		draw_texture_rect(preload("res://assets/open_gate_leaf.png"),Rect2(pos+Vector2(-9,-42.5),Vector2(90,119)),false)
		return
	var id: int = sprites[name]
	draw_texture_rect_region(atlas,Rect2(pos,Vector2(72,68)),Rect2(Vector2(id%16*32,id/16*48+16),Vector2(32,32)))

func sfx_at(name: String, pos: Vector2) -> void:
	if name in ["rpg_launch","rpg_explosion"]:
		rocket_audio.event(name, pos)
		return
	if not sound_on or DisplayServer.get_name()=="headless":return
	var distance := player.distance_to(pos)
	if distance>1400:return
	sfx(name)
	var voice := audio_pool[(audio_cursor-1)%audio_pool.size()]
	voice.volume_db-=linear_to_db(1.0+distance/180.0)

func door_is_open(id: String) -> bool:
	return id=="back" or level in save_data.get("open_gates",[])

func draw_cast_shadow(name: String, pos: Vector2, scale_factor: float) -> void:
	if shadow_hidden_in_dark_room(pos):return
	var origin := pos-screen(Vector2.ZERO)
	# Fixed upper-left light: silhouettes always fall down-right, including
	# rooms with lamps or the handheld flashlight.
	for layer in SHADOW_CAST_LAYERS:
		var offset:float=layer.x
		var alpha:float=layer.y
		var projection:=Transform2D(Vector2(1,0),Vector2(-SHADOW_DIRECTION.x*.5,-SHADOW_DIRECTION.y*.52),pos+SHADOW_DIRECTION*(4.0+offset))
		if (level not in ROOMS_1_2_4 and name.begins_with("hero")) or name.begins_with("cat_"):
			if absf(projection.determinant())<.01:continue
			var quad:=PackedVector2Array()
			for vertex in [Vector2(-32,-86),Vector2(32,-86),Vector2(32,10),Vector2(-32,10)]:quad.append(projection*(vertex*scale_factor))
			draw_floor_shadow(quad,Color(SHADOW_TINT.r,SHADOW_TINT.g,SHADOW_TINT.b,alpha),projection,sprites[name],scale_factor,name.begins_with("hero"))
			continue
		if name in ALL_TREE_KINDS:
			var world_projection:=projection;world_projection.origin=origin+SHADOW_DIRECTION*(4.0+offset)
			if draw_tree_shadow_clipped(name,world_projection,scale_factor,alpha):continue
		draw_set_transform_matrix(projection)
		draw_sprite(name,Vector2.ZERO,Color(SHADOW_TINT.r,SHADOW_TINT.g,SHADOW_TINT.b,alpha),scale_factor)
		draw_set_transform(Vector2.ZERO)

func draw_object_shadows(item:Dictionary,kind:String,pos:Vector2)->void:
	# Room-one props also include the flashlight pedestal in the shared
	# corridor. Its other half draws that prop in the neighbour overlay, so
	# keep it shadowless in both halves as well as inside the dark room.
	if level==1:return
	# Keep one shared light direction, tint and layered softness while sizing the
	# projected silhouette to the same scale as the sprite drawn below it.
	var shadow_name:=kind
	var shadow_scale:=1.0
	var should_cast:bool=SHADOW_CAST_KINDS.has(kind)
	if kind=="flashlight_pedestal":shadow_name="pedestal"
	elif kind=="stand_flashlight":
		if item.get("ground_tool",false):should_cast=false
		else:shadow_name="flashlight_rest"
	elif kind=="quest_pebble":shadow_name="quest_pebble%d"%int(item.get("stone_variant",0))
	elif kind=="riddle_stone":shadow_name=rune_stones.texture(item)
	elif kind=="stone" and level==6:shadow_name=rune_stones.texture(item)
	elif kind=="chest" and item.id=="final":shadow_scale=3.0
	elif kind in LARGE_SPRITE_KINDS:shadow_scale=2.0
	if kind=="weapon_crate":weapon_crates.draw_shadow(item,pos)
	elif should_cast and sprites.has(shadow_name):draw_cast_shadow(shadow_name,pos,shadow_scale)
	var width:=20.0
	if kind in TREE_KINDS:width=30.0
	elif kind in WIDE_SHADOW_KINDS:width=28.0
	elif kind=="chest" and item.id=="final":width=38.0
	elif kind=="cat_hut":width=24.0
	elif item.get("on_table",false) or item.get("ground_tool",false) or kind in SMALL_SHADOW_KINDS:width=13.0
	draw_shadow(pos,width)

func draw_tree_shadow_clipped(name: String, projection: Transform2D, scale_factor: float, alpha:float) -> bool:
	if absf(projection.determinant())<.0001:return true
	var integrated:=name.begins_with("hedge_tree")
	var anchor:=Vector2(32,96 if integrated else 86)
	var quad:=PackedVector2Array()
	var bounds:=Rect2()
	for corner in [Vector2.ZERO,Vector2(64,0),Vector2(64,96),Vector2(0,96)]:
		var point:Vector2=projection*((corner-anchor)*scale_factor)
		quad.append(point)
		bounds=Rect2(point,Vector2.ZERO) if quad.size()==1 else bounds.expand(point)
	var map_rect:=Rect2(Vector2.ZERO,Vector2(grid[0].length(),grid.size())*TILE)
	if map_rect.encloses(bounds):return false
	var map_polygon:=PackedVector2Array([Vector2.ZERO,Vector2(map_rect.end.x,0),map_rect.end,Vector2(0,map_rect.end.y)])
	var texture:Texture2D=hedge_tree_textures[name] if integrated else atlas
	var id:int=sprites[name];var inverse:=projection.affine_inverse()
	draw_set_transform(screen(Vector2.ZERO))
	for clipped in Geometry2D.intersect_polygons(quad,map_polygon):
		var uv:=PackedVector2Array()
		for point in clipped:
			var local:Vector2=inverse*point/scale_factor+anchor
			uv.append(local/Vector2(64,96) if integrated else (Vector2(id%16*32,id/16*48)+local/2)/Vector2(atlas.get_size()))
		draw_polygon(clipped,PackedColorArray([Color(SHADOW_TINT.r,SHADOW_TINT.g,SHADOW_TINT.b,alpha)]),uv,texture)
	draw_set_transform(Vector2.ZERO)
	return true

func prepare_room_details(rng: RandomNumberGenerator) -> void:
	if level in [4,6]:
		objects.assign(objects.filter(func(o):return o.kind not in ["flowers","blueflowers","tree"]))
		for spec in [["crate",Vector2i(3,10)],["column",Vector2i(23,10)],["crate",Vector2i(22,19)],["column",Vector2i(4,19)],["crate",Vector2i(4,11)],["crate",Vector2i(22,18)],["column",Vector2i(5,8)],["column",Vector2i(21,8)],["crate",Vector2i(3,20)],["crate",Vector2i(23,20)]]:
			var prop_position := (Vector2(spec[1]) + Vector2(.5, .5)) * TILE
			if objects.any(func(obj): return obj.kind=="letter_box" and obj.pos.distance_to(prop_position)<100):continue
			if valid_ground(prop_position):put_object(spec[0],spec[1],"",true)
	if level==1:
		for obj in objects:
			if obj.kind=="lamp":obj.kind="lamp_off"
	if level==0:
		var candidates:Array[Vector2i]=[]
		for y in range(6,grid.size()-6):
			for x in range(grid[0].length()):
				if grid[y][x]!="#":continue
				var point:=(Vector2(x,y)+Vector2(.5,.5))*TILE
				if objects.any(func(o):return o.get("hidden_hedge",false) and o.pos.distance_to(point)<75):continue
				if (x>0 and grid[y][x-1]==".") or (x+1<grid[0].length() and grid[y][x+1]==".") or grid[y-1][x]=="." or grid[y+1][x]==".":candidates.append(Vector2i(x,y))
		var planted:=0
		while not candidates.is_empty() and planted<22:
			var n:=rng.randi_range(0,candidates.size()-1);var cell:=candidates[n];candidates.remove_at(n)
			var point:=(Vector2(cell)+Vector2(.5,.5))*TILE
			if objects.any(func(o):return o.kind=="tree" and o.pos.distance_to(point)<125):continue
			if berry_cells.has(cell):
				var id:String=berry_cells[cell];berry_cells.erase(cell)
				objects.assign(objects.filter(func(o):return o.kind!="berries" or o.id!=id))
			put_object("tree",cell,"",false);planted+=1
	if level==5:
		for x in [4,8,19,23]:
			var row := 6 if rng.randf()<.5 else grid.size()-7
			if grid[row][x]=="#":put_object("tree",Vector2i(x,row),"",false)
	if level==6:
		for obj in objects:
			if obj.kind=="column":obj.kind="column_wreath"
			elif obj.kind=="candle":obj.kind="candle_heart"
		for cell in [Vector2i(9,10),Vector2i(17,10),Vector2i(8,20),Vector2i(18,20)]:put_object("heart_stand",cell,"",true)
	var trees:Array=objects.filter(func(o):return o.kind in ["tree","tree_apples"] and not o.id.begins_with("beam_gap_"))
	var apple_flags:Array[bool]=[]
	for obj in trees:apple_flags.append(rng.randf()<.45)
	if trees.size()>1:
		if not apple_flags.has(true):apple_flags[rng.randi_range(0,trees.size()-1)]=true
		if not apple_flags.has(false):apple_flags[rng.randi_range(0,trees.size()-1)]=false
	for index in range(trees.size()):
		var obj:Dictionary=trees[index]
		obj.kind="tree_apples" if apple_flags[index] else "tree"
		if apple_flags[index]:obj.id="apple_%d_%d"%[level,index]
	for obj in objects:
		if obj.kind not in ["tree","tree_apples"]:continue
		var cell:=Vector2i(obj.pos/TILE)
		if cell.y>=0 and cell.y<grid.size() and cell.x>=0 and cell.x<grid[0].length() and grid[cell.y][cell.x]=="#":
			obj.integrated_hedge=true;hedge_trees[cell]=obj

func shadow_floor_cell(cell: Vector2i) -> bool:
	if cell.y<0 or cell.y>=grid.size():return corridor_floor_point((Vector2(cell)+Vector2(.5,.5))*TILE)
	return cell.x>=0 and cell.y>=0 and cell.y<grid.size() and cell.x<grid[0].length() and grid[cell.y][cell.x]=="."

func shadow_ray_clear(destination: Vector2) -> bool:
	var distance:=player.distance_to(destination)
	for step in range(5,ceili(distance/4)+1):
		if not shadow_floor_cell(Vector2i(player.lerp(destination,minf(1,step*4/distance))/TILE)):return false
	return true

# Clipped shadow pieces depend only on the inputs below and on the room grid
# (cleared with the wall caches), so an unchanged pose reuses the geometry.
var floor_shadow_cache:Dictionary={}

func draw_floor_shadow(polygon: PackedVector2Array, color: Color, projection: Transform2D = Transform2D.IDENTITY, sprite_id: int = -1, scale_factor: float = 1.0, use_player_ray:bool=true) -> void:
	var origin:=-screen(Vector2.ZERO)
	var key:=[polygon,color,projection,sprite_id,scale_factor,use_player_ray,player,level,origin,grid.size()]
	var pieces:Array=floor_shadow_cache.get(key,[])
	if not floor_shadow_cache.has(key):
		var bounds:=Rect2(polygon[0],Vector2.ZERO)
		for point in polygon:bounds=bounds.expand(point)
		var first:=Vector2i((bounds.position+origin)/TILE)-Vector2i.ONE
		var last:=Vector2i((bounds.end+origin)/TILE)+Vector2i.ONE
		for y in range(first.y,last.y+1):
			for x in range(first.x,last.x+1):
				if not shadow_floor_cell(Vector2i(x,y)):continue
				var corner:=screen(Vector2(x,y)*TILE)
				var tile:=PackedVector2Array([corner,corner+Vector2(TILE,0),corner+Vector2(TILE,TILE),corner+Vector2(0,TILE)])
				for clipped in Geometry2D.intersect_polygons(polygon,tile):
					if clipped.size()<3:continue
					var centre:=Vector2.ZERO
					for point in clipped:centre+=point
					if use_player_ray and not shadow_ray_clear(centre/clipped.size()+origin):continue
					# Sliver pieces (collinear points) cannot be triangulated: drawing
					# them rendered nothing and logged an error every frame.
					if Geometry2D.triangulate_polygon(clipped).is_empty():continue
					if sprite_id<0:pieces.append([clipped,null])
					else:
						var uv:=PackedVector2Array()
						for point in clipped:
							var local:Vector2=projection.affine_inverse()*point/scale_factor+Vector2(32,86)
							uv.append((Vector2(sprite_id%16*32,sprite_id/16*48)+local/2)/Vector2(atlas.get_size()))
						pieces.append([clipped,uv])
		if floor_shadow_cache.size()>=12:floor_shadow_cache.clear()
		floor_shadow_cache[key]=pieces
	for piece in pieces:
		if piece[1]==null:draw_colored_polygon(piece[0],color)
		else:draw_polygon(piece[0],PackedColorArray([color]),piece[1],atlas)

func resolve_gate_overlap(door: Dictionary) -> void:
	var relative:Vector2=player-door.pos
	if absf(relative.y)>16 or absf(relative.x)>86 or not blocked(player):return
	for radius in range(4,101,4):
		for normal in [Vector2.DOWN,Vector2.UP,Vector2.RIGHT,Vector2.LEFT,Vector2(1,1).normalized(),Vector2(-1,1).normalized(),Vector2(1,-1).normalized(),Vector2(-1,-1).normalized()]:
			var candidate:Vector2=player+normal*radius
			if not blocked(candidate):player=candidate;return

func body_motion()->Vector2:
	return -rifle_kick_dir*rifle_kick+Vector2(sin(time*9)*1.2 if moving else 0,sin(time*3)*1.4 if not moving else -absf(sin(time*12))*3)

func hand_is_behind()->bool:
	return visual_facing() in FACES_HAND_BEHIND

func right_hand_position()->Vector2:
	var face:=visual_facing();var frame:=player_walk_frame()
	var grip:Array=hand_grips[str(face)+":"+str(frame)]
	return player+body_motion()+(Vector2(grip[0],grip[1])-Vector2(16,43))*2

func held_tool_pose() -> Dictionary:
	var toward:Vector2=walk_facing.normalized()
	if toward.length()<.1:toward=[Vector2.UP,Vector2.LEFT,Vector2.DOWN,Vector2.RIGHT][direction]
	var using:=task_time>0
	if using:toward=(task_target-player).normalized()
	var hand:=right_hand_position()
	if using:toward=(task_target+Vector2(0,-55 if task_kind=="fill" else -10)-hand).normalized()
	var anchors:Dictionary={"can":Vector2(14,24),"rake":Vector2(16,31),"fertilizer":Vector2(16,32),"shovel":Vector2(16,29),"flashlight":Vector2(16,32),"axe":Vector2(15,34),"quest_axe":Vector2(15,34),"pickaxe":Vector2(16,32),"shears":Vector2(16,35),"drill":Vector2(16,28)}
	var tips:Dictionary={"can":Vector2(30,28),"rake":Vector2(19,14),"fertilizer":Vector2(16,23),"shovel":Vector2(16,45),"flashlight":Vector2(16,21),"axe":Vector2(24,19),"quest_axe":Vector2(24,19),"pickaxe":Vector2(22,20),"shears":Vector2(18,19),"drill":Vector2(16,45)}
	var anchor:Vector2=anchors.get(held_item,Vector2(16,32));var tip:Vector2=tips.get(held_item,Vector2(25,23))
	var scale_factor:=1.3 if held_item!="flashlight" else 1.0
	var local_tip:Vector2=(tip-anchor)*scale_factor
	var flip:=Vector2(-1,1) if toward.x<0 else Vector2.ONE
	var angle:=toward.angle()-(local_tip*flip).angle()
	if using and task_kind.begins_with("fertilize:"):angle+=sin(time*16)*.07
	if using and (task_kind.begins_with("rake:") or task_kind=="new_bed" or task_kind.begins_with("uproot:") or task_kind.begins_with("garden_rake:")):hand+=toward*sin(time*13)*9
	if using and task_kind.begins_with("dig:"):angle+=sin((task_duration-task_time)/task_duration*PI)*.6
	if using and (task_kind in QUEST_TASKS or task_kind.begins_with("axe:") or task_kind.begins_with("snip")):angle+=sin((task_duration-task_time)/task_duration*PI)*1.1
	if held_item=="drill" and world_tools.drilling:hand+=Vector2(sin(time*70),cos(time*60))*1.2
	return {"hand":hand,"angle":angle,"flip":flip,"anchor":anchor,"scale":scale_factor,"tip":hand+(local_tip*flip).rotated(angle)}

func place_accessory(rng: RandomNumberGenerator) -> void:
	var choices:Array[Vector2]=[]
	for y in range(8,grid.size()-7):
		for x in range(2,grid[0].length()-2):
			var point:=(Vector2(x,y)+Vector2(.5,.5))*TILE
			if not valid_ground(point) or blocked(point):continue
			if level==2 and (y!=grid.size()-9 or x not in [12,17]):continue
			# The excavation tree is installed after accessories; reserve its
			# centered trunk and crown so random pickups cannot spawn inside it.
			if level==3 and point.distance_to(Vector2(grid[0].length(),grid.size())*TILE*.5)<105:continue
			if level==6 and Rect2(Vector2(21.2*48,9*48),Vector2(2.6*48,9*48)).has_point(point):continue
			if level in [4,6]:
				var reserved:=[Vector2i(3,10),Vector2i(23,10),Vector2i(22,19),Vector2i(4,19),Vector2i(4,11),Vector2i(22,18),Vector2i(5,8),Vector2i(21,8),Vector2i(3,20),Vector2i(23,20),Vector2i(9,10),Vector2i(17,10),Vector2i(8,20),Vector2i(18,20)]
				if reserved.any(func(cell):return point.distance_to((Vector2(cell)+Vector2(.5,.5))*TILE)<80):continue
			if objects.any(func(o):return o.pos.distance_to(point)<80):continue
			choices.append(point)
	if choices.is_empty():choices.append(player+Vector2(35,0))
	for slot in range(ROOM_ACCESSORIES[level].size()):
		var pos:=accessory_drop_position(player+Vector2(40*slot,40)) if choices.is_empty() else choices[rng.randi_range(0,choices.size()-1)]
		var item:String=ROOM_ACCESSORIES[level][slot]
		objects.append({"kind":"accessory","id":"accessory_"+str(level)+"_"+str(slot),"accessory":item,"pos":pos,"solid":false})
		choices=choices.filter(func(point):return point.distance_squared_to(pos)>110*110)

func accessory_origin(item: String) -> int:
	for room in range(ROOM_ACCESSORIES.size()):
		if item in ROOM_ACCESSORIES[room]:return room
	return 0

func repair_accessory_save(legacy: bool) -> void:
	# Unknown/removed cosmetics are discarded; progress, letters and rooms are untouched.
	save_data.accessories=save_data.accessories.filter(func(item):return item in ACCESSORIES)
	save_data.wearing=save_data.wearing.filter(func(item):return item in ACCESSORIES)
	for base in ["black_dress","dark_scarf"]:
		if base in save_data.accessories:continue
		save_data.accessories.append(base)
		var slot:String=ACCESSORY_SLOTS[base]
		if not save_data.wearing.any(func(item):return ACCESSORY_SLOTS[item]==slot):save_data.wearing.append(base)
		elif not save_data.loose_accessories.any(func(drop):return drop.get("accessory","")==base):
			var originals:Array=save_data.accessories.filter(func(item):return item!=base and ACCESSORY_SLOTS[item]==slot)
			save_data.loose_accessories.append({"id":"accessory_drop_"+base,"accessory":base,"room":accessory_origin(originals[0]) if not originals.is_empty() else 0,"pos":[]})
	var slots:Dictionary={};var worn:Array=[]
	for item in save_data.wearing:
		var slot:String=ACCESSORY_SLOTS[item]
		if slots.has(slot):worn.erase(slots[slot])
		slots[slot]=item;worn.append(item)
	save_data.wearing=worn
	save_data.loose_accessories=save_data.loose_accessories.filter(func(drop):return drop is Dictionary and drop.get("accessory","") in ACCESSORIES and drop.accessory not in save_data.wearing)
	if legacy:
		for item in save_data.accessories:
			if item in save_data.wearing or save_data.loose_accessories.any(func(drop):return drop.accessory==item):continue
			save_data.loose_accessories.append({"id":"accessory_drop_"+item,"accessory":item,"room":accessory_origin(item),"pos":[]})
	save_data.accessory_drop_version=1

func accessory_drop_position(origin: Vector2) -> Vector2:
	for offset in [Vector2(0,16),Vector2(20,0),Vector2(-20,0),Vector2(0,-20),Vector2.ZERO]:
		var point:Vector2=origin+offset
		if valid_ground(point) and not blocked(point):return point
	var best:=player;var distance:=INF
	for y in range(7,grid.size()-6):
		for x in range(1,grid[0].length()-1):
			var point:=(Vector2(x,y)+Vector2(.5,.5))*TILE
			var d:=point.distance_squared_to(origin)
			if d<distance and valid_ground(point) and not blocked(point):best=point;distance=d
	return best

func restore_accessory_drops() -> void:
	for drop in save_data.loose_accessories:
		if int(drop.room)!=level or drop.accessory in save_data.wearing:continue
		var pos:=player
		if drop.pos.size()==2:pos=Vector2(drop.pos[0],drop.pos[1])
		else:
			for object in objects:
				if object.kind=="accessory" and object.accessory==drop.accessory:pos=object.pos;break
		if not valid_ground(pos) or blocked(pos):pos=accessory_drop_position(pos)
		drop.pos=[pos.x,pos.y]
		objects.append({"kind":"accessory","id":drop.id,"accessory":drop.accessory,"pos":pos,"solid":false,"dropped_accessory":true})

func drop_accessory(item: String) -> void:
	var pos:=accessory_drop_position(player)
	var id:="accessory_drop_"+item
	save_data.loose_accessories=save_data.loose_accessories.filter(func(drop):return drop.accessory!=item)
	save_data.loose_accessories.append({"id":id,"accessory":item,"room":level,"pos":[pos.x,pos.y]})
	objects.append({"kind":"accessory","id":id,"accessory":item,"pos":pos,"solid":false,"dropped_accessory":true})

func collect_accessory(item: String) -> void:
	if item not in ACCESSORIES or item in save_data.wearing:return
	objects.assign(objects.filter(func(object):return not (object.kind=="accessory" and object.accessory==item)))
	save_data.loose_accessories=save_data.loose_accessories.filter(func(drop):return drop.accessory!=item)
	for old in save_data.wearing.duplicate():
		if ACCESSORY_SLOTS[old]==ACCESSORY_SLOTS[item]:
			save_data.wearing.erase(old);drop_accessory(old)
	if item not in save_data.accessories:save_data.accessories.append(item)
	save_data.wearing.append(item)
	var cloth_index:=royal_cloth.ITEMS.find(item)
	if cloth_index>=0:royal_cloth.panels[cloth_index].reset()
	persist();sfx("chime");burst(player,8,PINK);find_nearest()
	notify(tx("accessory_found") % tx("accessory_"+item))

func facing_octant(vector: Vector2) -> int:
	if vector.length_squared()<.0001:return direction
	var octant:=posmod(roundi(vector.angle()/(PI/4)),8)
	return [3,7,2,6,1,4,0,5][octant]

func visual_facing() -> int:
	if not resting.is_empty():return direction
	return facing_octant(aim if not weapon.is_empty() and (attack_flash>0 or rpg_windup>=0) else walk_facing)

func player_walk_frame() -> int:
	if not moving or not resting.is_empty() or (paused and not reply_deposit_active):return 0
	return int(time*16)%8 if visual_facing() in FACES_1_3 else int(time*12)%4

func draw_player_outfit(pos: Vector2, frame: int, color: Color) -> void:
	var facing:=visual_facing()
	draw_sprite("hero"+str(facing)+"_"+str(frame),pos,color)
	for item in OUTFIT_ORDER:
		if item not in save_data.wearing:continue
		var garment:int=royal_cloth.ITEMS.find(item)
		if garment<0:draw_sprite("wear_%s_%d_%d"%[item,facing,frame],pos,color)
		else:royal_cloth.draw(self,garment,facing,frame,pos,color)

func eat_fruit(kind:String,id:String="") -> void:
	stats.add(self,kind)
	if not id.is_empty():save_data.eaten.append(id)
	health=minf(8,health+2)
	sfx("eat")
	persist()
	food_hearts_left=10;food_heart_clock=.13
	food_heart_burst()

func food_heart_burst() -> void:
	for n in range(18):
		particles.append({"pos":player+Vector2(0,-32),"vel":Vector2(randf_range(-75,75),randf_range(-110,15)),"life":randf_range(.65,1.15),"color":Color("ef436b"),"heart":true})

func update_food_hearts(delta: float) -> void:
	if food_hearts_left<=0:return
	food_heart_clock-=delta
	while food_heart_clock<=0 and food_hearts_left>0:
		food_heart_clock+=.13;food_hearts_left-=1
		particles.append({"pos":player+Vector2(randf_range(-5,5),-48),"vel":Vector2(randf_range(-4,4),-23),"life":1.8,"color":Color("ef436b"),"heart":true})

func draw_hedge_tree_top(kind: String, position: Vector2) -> void:
	var variant:=posmod(floori(position.x/48)*17+floori(position.y/48)*7,6)
	var key:=kind+str(variant)
	if not hedge_tree_textures.has(key):hedge_tree_textures[key]=load("res://assets/"+kind+"_variant"+str(variant)+".png")
	# Native-size pixels preserve the full ordinary canopy without scaling shimmer.
	draw_texture_rect_region(hedge_tree_textures[key],Rect2(screen(position)+Vector2(-32,-96),Vector2(64,80)),Rect2(Vector2.ZERO,Vector2(64,80)))

func draw_hedge_canopy(indices: PackedInt32Array, side: int = 0) -> void:
	# Quantize the camera once, not each overlapping crown independently.
	# Relative crown positions remain constant while the camera moves.
	draw_set_transform(screen(Vector2.ZERO))
	# A single fixed Y-order is split around the heroine. Each crown is drawn whole,
	# once. The margin includes maximum bend and radius, keeping front crowns below waist.
	# The shears target is the same for every crown of this pass.
	var shears_active:bool=not drawing_neighbor and held_item=="shears" and nearest>=0 and objects[nearest].kind=="hedge_target"
	var shears_cell:Vector2i=objects[nearest].cell if shears_active else Vector2i.ZERO
	# Hundreds of crowns per frame: read shared state once, not per crown.
	var front_crowns:Dictionary=hedge_field.front_crowns
	var crowns:Array[Dictionary]=hedge_field.crowns
	var poses:Dictionary=hedge_field.draw_poses
	var eaten:Array=save_data.eaten
	for index in indices:
		if side!=0 and front_crowns.has(index)!=(side>0):continue
		var node:Dictionary=crowns[index]
		var pose:Vector3=poses.get(index,Vector3.ZERO)
		var radius:float=pose.z
		var centre:=Vector2(pose.x,pose.y)
		var berry_id:String=str(node.berry)
		var berry:bool=not berry_id.is_empty() and node.berry not in eaten
		var id_key:int=int(node.variant)*2+(1 if berry else 0)
		if not crown_sprite_ids.has(id_key):
			var id:int=int(sprites[("crown_berry_" if berry else "crown_leaf_")+str(node.variant)])
			crown_sprite_ids[id_key]=Rect2(Vector2(id%16*32+8,id/16*48+24),Vector2(17,17))
		var source:Rect2=crown_sprite_ids[id_key]
		if (berry and node.base.distance_to(player)<79) or (shears_active and Vector2i(node.base/TILE)==shears_cell):
			draw_crown_outline(node,centre,radius,berry,source)
		draw_texture_rect_region(atlas,Rect2(centre-Vector2.ONE*radius,Vector2.ONE*radius*2),source)
	# The stone lip sits on the hedge surface, after neighbouring leaf crowns.
	# A single stored index avoids another full canopy scan every frame.
	var marker:int=hedge_field.stone_marker_index
	if marker>=0 and hedge_field.draw_poses.has(marker) and not hedge_field.crowns[marker].get("hidden",false):
		var behind:bool=not hedge_field.front_crowns.has(marker)
		if not ((side<0 and not behind) or (side>0 and behind)):
			var pose:Vector3=hedge_field.draw_poses[marker]
			draw_texture_rect(stone_peek,Rect2(Vector2(pose.x,pose.y)-Vector2.ONE*pose.z,Vector2.ONE*pose.z*2),false)
	draw_set_transform(Vector2.ZERO)

# Atlas source rectangles of crown_leaf_N / crown_berry_N, resolved once per variant.
var crown_sprite_ids:Dictionary={}

func crown_outline(texture_name:String,source:Rect2) -> Texture2D:
	if not outlines.has(texture_name):
		var image:=label_atlas_pixels.get_region(Rect2i(source))
		outlines[texture_name]=outline_texture(image,17,17,1,128,Color("ffe7a6"),false,Vector2i(19,19))
	return outlines[texture_name]

func draw_crown_outline(node:Dictionary,centre:Vector2,radius:float,berry:bool,source:Rect2) -> void:
	var texture_name:="crown_berry_" if berry else "crown_leaf_"
	texture_name+=str(node.variant)
	draw_texture_rect(crown_outline(texture_name,source),Rect2(centre-Vector2.ONE*radius*19/17,Vector2.ONE*radius*2*19/17),false)

func draw_hedge_body(bounds: Rect2) -> void:
	if hedge_field==null or hedge_field.body_texture==null:return
	var texture:Texture2D=hedge_field.body_texture
	var region:=bounds.intersection(Rect2(Vector2.ZERO,Vector2(texture.get_size())*2))
	if not region.has_area():return
	draw_set_transform(screen(Vector2.ZERO))
	# Most of the wall never deforms. Draw it as texture regions, not hundreds of meshes.
	var patch:=Rect2()
	for index in hedge_field.active:
		if hedge_field.crowns[index].offset.length_squared()<.002:continue
		var point:Vector2=hedge_field.crowns[index].base
		if point.distance_squared_to(player)>148*148:continue
		if patch.has_area():patch=patch.expand(point)
		else:patch=Rect2(point-Vector2.ONE,Vector2.ONE*2)
	if patch.has_area():
		patch=patch.grow(64)
		patch=Rect2((patch.position/32).floor()*32,(patch.end/32).ceil()*32-(patch.position/32).floor()*32).intersection(region)
	if not patch.has_area():
		draw_body_region(texture,region)
		draw_set_transform(Vector2.ZERO)
		return
	for rectangle in [Rect2(region.position,Vector2(region.size.x,patch.position.y-region.position.y)),Rect2(Vector2(region.position.x,patch.end.y),Vector2(region.size.x,region.end.y-patch.end.y)),Rect2(Vector2(region.position.x,patch.position.y),Vector2(patch.position.x-region.position.x,patch.size.y)),Rect2(Vector2(patch.end.x,patch.position.y),Vector2(region.end.x-patch.end.x,patch.size.y))]:
		if rectangle.has_area():draw_body_region(texture,rectangle)
	var first:Vector2i=Vector2i((patch.position/32).floor())
	var last:Vector2i=Vector2i((patch.end/32).ceil())
	var offsets:Dictionary={}
	for y in range(first.y,last.y):
		for x in range(first.x,last.x):
			if not hedge_field.body_tiles.has(Vector2i(x,y)):continue
			var polygon:=PackedVector2Array();var uv:=PackedVector2Array()
			for corner in [Vector2i(x,y),Vector2i(x+1,y),Vector2i(x+1,y+1),Vector2i(x,y+1)]:
				var extent:=Vector2(texture.get_size())*2
				var point:Vector2=(Vector2(corner)*32).clamp(Vector2.ZERO,extent)
				if not offsets.has(corner):offsets[corner]=hedge_field.body_offset(point)
				polygon.append((point+offsets[corner]).round().clamp(Vector2.ZERO,extent)-Vector2(0,HEDGE_LIFT))
				uv.append(point/(Vector2(texture.get_size())*2))
			draw_polygon(polygon,PackedColorArray([Color.WHITE]),uv,texture)
	draw_set_transform(Vector2.ZERO)

func draw_body_region(texture: Texture2D, region: Rect2) -> void:
	draw_texture_rect_region(texture,Rect2(region.position-Vector2(0,HEDGE_LIFT),region.size),Rect2(region.position/2,region.size/2))

func show_secret_book() -> void:
	show_text_page(tx("secret_book_title"), tx("secret_book_text"))
	log_reading_open("secret_book")

func show_text_page(title:String,body:String) -> void:
	clear_modal();paused=true
	modal=Control.new();modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);root.add_child(modal)
	var view:=Control.new();view.set_script(preload("res://scripts/letter_view.gd"));view.game=self
	view.letter={"title":title,"text":body};view.start=screen(objects[nearest].pos) if nearest>=0 else get_viewport_rect().size/2
	modal.add_child(view)

func draw_tool_table() -> void:
	draw_texture_rect(tool_table_texture,Rect2(screen(Vector2(22.5*48-36,14.5*48-116)),Vector2(72,232)),false)

func new_bed_action_ready() -> bool:
	if level!=5 or held_item!="rake" or not resting.is_empty():return false
	if nearest>=0 and objects[nearest].kind not in ["bench","swing","tree","tree_apples"]:
		var toward:Vector2=objects[nearest].pos-player
		# Keep the usual interaction when facing a nearby object. Facing away
		# lets the player use clear ground even within its interaction radius.
		if toward.length_squared()<1.0 or toward.normalized().dot(walk_facing)>.72:return false
	return world_tools.can_bed()

func restore_weapon_drops() -> void:
	objects.assign(objects.filter(func(obj):return not str(obj.id).begins_with("drop_")))
	for saved in save_data.loose_weapons:
		if int(saved.get("room",4))!=level or str(saved.weapon) in save_data.world_kit:continue
		var obj:Dictionary=saved.duplicate();obj.pos=Vector2(saved.pos[0],saved.pos[1]);objects.append(obj)

func rpg_muzzle() -> Vector2:
	var left:=aim.x<0
	var angle:=atan2(-aim.y,-aim.x) if left else aim.angle()
	return right_hand_position()+Vector2(-44 if left else 44,-5.6).rotated(angle)

# The seeded beds keep a wider gap so the garden paths have room to branch.
func garden_layout_clear(point:Vector2) -> bool:
	if not valid_ground(point) or blocked(point):return false
	var plant:=Rect2(point-Vector2(42,96),Vector2(84,110))
	for obj in objects:
		if obj.kind=="sprout":continue
		var obstacle:=Rect2()
		if obj.kind=="well":obstacle=Rect2(obj.pos-Vector2(42,90),Vector2(84,104)).grow(12)
		elif obj.kind in ["tree","tree_apples","bench","swing"]:obstacle=Rect2(obj.pos-Vector2(38,95),Vector2(76,110)).grow(10)
		elif obj.solid:obstacle=Rect2(obj.pos-Vector2(28,50),Vector2(56,65)).grow(8)
		elif obj.kind!="pet_cat" and obj.pos.distance_to(point)<60:return false
		if obstacle.has_area() and plant.intersects(obstacle):return false
	return true

func garden_bed_clear(point:Vector2,include_beds:bool=true,ignore_id:String="") -> bool:
	if not valid_ground(point):return false
	var id:=ignore_id if not ignore_id.is_empty() else str(100+int(save_data.bed_serial))
	var layers:=garden_bed_layers(point,id)
	# Only the soil and stones need to stay on solid grass. Leaves extend up
	# the screen like every other sprite.
	var footprint:Rect2=layers[0].bounds.merge(layers[1].bounds)
	for offset in [Vector2.ZERO,Vector2(footprint.size.x,0),Vector2(0,footprint.size.y),footprint.size]:
		var corner:Vector2=footprint.position+offset
		if corner.y<6*TILE or corner.y>=(grid.size()-6)*TILE:return false
		if not valid_ground(corner) or world_tools.is_excavated(corner):return false
	if world_tools.is_excavated(point):return false
	if path_ground!=null:
		# Use the same opaque pixels that the path renderer draws.
		for y in range(floori(footprint.position.y/2),ceili(footprint.end.y/2)):
			for x in range(floori(footprint.position.x/2),ceili(footprint.end.x/2)):
				var sample:=Vector2(x*2+1,y*2+1)
				if not footprint.has_point(sample) or path_ground.get_pixel(x,y).a==0.0:continue
				for layer in [layers[0],layers[1]]:
					if layer.bounds.has_point(sample) and layer.mask.get_bitv(Vector2i((sample-layer.origin)/layer.pixel_size)):return false
	for obj in objects:
		if absf(obj.pos.x-point.x)>146 or absf(obj.pos.y-point.y)>192:continue
		if obj.kind=="sprout":
			if not include_beds or obj.id==ignore_id:continue
			var existing:=garden_bed_layers(obj.pos,obj.id)
			var visible:String=world_tools.bed_plant(obj.id)
			if not visible.is_empty():
				existing.append(garden_sprite_mask(visible,obj.pos,.9+float(world_tools.variant(obj.id))*.035))
			if garden_layers_overlap(layers,existing):return false
			continue
		var sprite:=garden_obstacle_mask(obj)
		if not sprite.is_empty() and garden_layers_overlap(layers,[sprite]):return false
	return true

func garden_bed_layers(point:Vector2,id:String) -> Array[Dictionary]:
	var border:int=world_tools.variant(id)
	var plant:="bloom%d_plant"%world_tools.flower_variant(id)
	var scale_factor:=.9+float(border)*.035
	return [
		garden_sprite_mask("bed_empty",point,scale_factor),
		garden_sprite_mask("bed_border%d"%border,point,scale_factor),
		garden_sprite_mask(plant,point,scale_factor),
	]

func garden_obstacle_mask(obj:Dictionary) -> Dictionary:
	var kind:String=obj.kind
	if kind in garden_quest.KINDS:
		return {"bounds":item_visual_bounds(obj)} if garden_quest.visible(obj) else {}
	if garden_quest.tree_needs_trim(obj):return {"bounds":garden_quest.bounds(obj)}
	if kind in ["doorway","pet_cat","dug"] or (kind=="accessory" and not available(obj)):return {}
	if (obj.id=="can" and garden_can) or (obj.id=="rake" and save_data.rake) or (obj.id=="fertilizer" and has_fertilizer):return {}
	if obj.id=="garden" and not required_flowers_ready():return {}
	if kind=="riddle_stone" and obj.id in save_data.riddle_stones:return {}
	if obj.get("ground_tool",false):return {"bounds":item_visual_bounds(obj)}
	var scale_factor:=.5 if kind=="gate_key" else 2.0 if kind in ["house","pond"] else 1.0
	if kind in ["tree","tree_apples"]:
		if obj.id in save_data.eaten:kind="tree"
		var cell:=Vector2i(obj.pos/TILE)
		kind+="_variant%d"%posmod(cell.x*17+cell.y*7,6)
	elif kind=="accessory":kind="accessory_"+str(obj.accessory)
	elif kind=="riddle_stone":kind=rune_stones.texture(obj)
	elif kind=="note" and obj.id in save_data.letters:kind="note_open"
	return garden_sprite_mask(kind,obj.pos,scale_factor) if sprites.has(kind) else {}

func garden_sprite_mask(name:String,point:Vector2,scale_factor:float) -> Dictionary:
	if not garden_sprite_masks.has(name):
		var id:int=sprites[name]
		var image:=label_atlas_pixels.get_region(Rect2i(id%16*32,id/16*48,32,48))
		var mask:=BitMap.new()
		mask.create_from_image_alpha(image,.15)
		garden_sprite_masks[name]={"mask":mask,"source":Rect2(image.get_used_rect())}
	var cached:Dictionary=garden_sprite_masks[name]
	var origin:=point-Vector2(32,86)*scale_factor
	var pixel_size:=2.0*scale_factor
	return {"mask":cached.mask,"bounds":Rect2(origin+cached.source.position*pixel_size,cached.source.size*pixel_size),"origin":origin,"pixel_size":pixel_size}

func garden_layers_overlap(bed:Array[Dictionary],obstacle:Array[Dictionary]) -> bool:
	for a in bed:
		for b in obstacle:
			var overlap:Rect2=a.bounds.intersection(b.bounds)
			if not overlap.has_area():continue
			# Check the visible pixels only, so transparent sprite corners do not
			# take up buildable space. Rotated dropped tools use their drawn bounds.
			for y in range(floori(overlap.position.y),ceili(overlap.end.y)):
				for x in range(floori(overlap.position.x),ceili(overlap.end.x)):
					var p:=Vector2(x+.5,y+.5)
					if not overlap.has_point(p):continue
					if a.mask.get_bitv(Vector2i((p-a.origin)/a.pixel_size)) and (not b.has("mask") or b.mask.get_bitv(Vector2i((p-b.origin)/b.pixel_size))):return true
	return false

func draw_ground_region(texture:Texture2D,destination:Rect2,source:Rect2)->void:
	var world:Vector2=destination.position-screen(Vector2.ZERO)
	var row:=floori((world.y+24)/48)
	var clip:Rect2
	if corridor_row(row):
		var cx:float=(15.5 if level==0 and row<5 else 13.5)*48
		clip=Rect2(screen(Vector2(cx-96,world.y)),Vector2(192,48))
	else:
		var left:=24.0
		var right:=grid[0].length()*48-24.0
		clip=Rect2(screen(Vector2(left,5.5*48-26)),Vector2(right-left,(grid.size()-11)*48))
	# Door openings join the corridor floor through the boundary wall row.
	if (row==5 and level<6) or (row in [grid.size()-7,grid.size()-6] and level>0):
		var cx:float=(15.5 if level==0 and row==5 else 13.5)*48
		var bridge_top:float=5*48 if row==5 else (grid.size()-6)*48-2
		var bridge:=Rect2(screen(Vector2(cx-72,bridge_top)),Vector2(144,48 if row==5 else 50))
		var part:=destination.intersection(bridge)
		if part.has_area():
			var scale:=source.size/destination.size
			draw_texture_rect_region(texture,part,Rect2(source.position+(part.position-destination.position)*scale,part.size*scale))
	var cropped:=destination.intersection(clip)
	if not cropped.has_area():return
	var ratio:=source.size/destination.size
	draw_texture_rect_region(texture,cropped,Rect2(source.position+(cropped.position-destination.position)*ratio,cropped.size*ratio))
