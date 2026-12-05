extends Control
## Main menu: Play, Level Select, Story Mode (coming soon), Quit. Built in code so there is nothing to wire up.

const BG := preload("res://assets/1.png")

var _main_box: VBoxContainer
var _levels_box: VBoxContainer


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var bg := TextureRect.new()
	bg.texture = BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(bg)

	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.35)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 22)
	center.add_child(root)

	var title := _label("EVERLAST DEMO", 64)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(title)	
	var subtitle := _label("A Haven Project by Sirtaj, Iknoor, and Venkat", 20)
	title.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM 


	_main_box = VBoxContainer.new()
	_main_box.add_theme_constant_override("separation", 10)
	root.add_child(_main_box)
	var play := _button(_main_box, "Play", _on_play)
	_button(_main_box, "Level Select", _show_levels)
	var story := _button(_main_box, "Story Mode (coming soon)", func() -> void: pass)
	story.disabled = true
	_button(_main_box, "Quit", func() -> void: get_tree().quit())

	_levels_box = VBoxContainer.new()
	_levels_box.add_theme_constant_override("separation", 8)
	_levels_box.visible = false
	root.add_child(_levels_box)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	_levels_box.add_child(grid)
	for i in GameState.LEVELS.size():
		var b := _button(grid, "Level %d" % (i + 1), _start_level.bind(i))
		b.custom_minimum_size = Vector2(130, 44)
	_button(_levels_box, "Back", _show_main)

	play.grab_focus()


func _label(text: String, size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 8)
	return l


func _button(parent: Node, text: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(300, 46)
	b.add_theme_font_size_override("font_size", 22)
	b.pressed.connect(callback)
	parent.add_child(b)
	return b


func _show_levels() -> void:
	_main_box.visible = false
	_levels_box.visible = true
	(_levels_box.get_child(0).get_child(0) as Button).grab_focus()


func _show_main() -> void:
	_levels_box.visible = false
	_main_box.visible = true
	(_main_box.get_child(0) as Button).grab_focus()


func _on_play() -> void:
	GameState.total_bounces = 0
	_start_level(0)


func _start_level(index: int) -> void:
	GameState.current_level = index
	get_tree().change_scene_to_file(GameState.level_path())
