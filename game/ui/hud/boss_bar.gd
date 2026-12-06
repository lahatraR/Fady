class_name BossBar
extends VBoxContainer
## La barre d'un grand adversaire (lot 8a), en bas de l'écran : son nom sur une plaque de bois
## sculpté, et son courage dans une jauge. Elle apparaît quand il arrive, suit chacun de ses
## coups reçus, et s'efface quand le combat finit pour lui (enfui, calmé...).
##
##     boss_bar.track(songomby, "Le songomby")

const ART := "res://ui/fady/combat/"
const FADE_TIME := 0.6
## La jauge : sa largeur à l'écran.
const WIDTH := 420.0

## L'adversaire suivi (null : la barre est cachée).
var foe: Fighter

var _plate: PanelContainer
var _name: Label
var _gauge: Gauge
var _fade: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", -4)
	_plate = PanelContainer.new()
	_plate.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plate_style := StyleBoxTexture.new()
	plate_style.texture = load(ART + "boss_plate.png")
	plate_style.texture_margin_left = 10
	plate_style.texture_margin_top = 8
	plate_style.texture_margin_right = 10
	plate_style.texture_margin_bottom = 8
	plate_style.content_margin_left = 18
	plate_style.content_margin_right = 18
	plate_style.content_margin_top = 2
	plate_style.content_margin_bottom = 4
	plate_style.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	_plate.add_theme_stylebox_override("panel", plate_style)
	_name = Label.new()
	_name.theme_type_variation = &"Heading"
	_name.add_theme_font_size_override("font_size", 18)
	_name.add_theme_color_override("font_color", Palette.CREAM)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_plate.add_child(_name)
	_gauge = Gauge.new()
	_gauge.frame_texture = load(ART + "boss_bar_frame.png")
	_gauge.back_texture = load(ART + "boss_bar_back.png")
	_gauge.fill_texture = load(ART + "boss_bar_fill.png")
	_gauge.margins = Vector4i(10, 6, 10, 6)
	_gauge.custom_minimum_size = Vector2(WIDTH, 20.0)
	_gauge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_gauge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_gauge)
	add_child(_plate)
	move_child(_plate, 0)
	hide()


## Suit cet adversaire : son nom, et son courage (plein maintenant).
func track(new_foe: Fighter, title: String) -> void:
	_forget()
	foe = new_foe
	_name.text = title
	_gauge.max_value = maxf(float(foe.courage), 1.0)
	_gauge.set_instantly(float(foe.courage))
	foe.struck.connect(_on_struck)
	foe.ended.connect(_on_ended)
	foe.tree_exiting.connect(_on_foe_gone)
	_fade_to(1.0)


## Le courage affiché (pour les tests).
func shown_courage() -> float:
	return _gauge.value


func shown_title() -> String:
	return _name.text


func _on_struck(_hit: Hit) -> void:
	if foe != null:
		_gauge.value = float(foe.courage)


func _on_ended(_how: StringName) -> void:
	_forget()
	_fade_to(0.0)


## Il a quitté le monde sans finir son combat (le joueur est parti, par exemple).
func _on_foe_gone() -> void:
	_on_ended(&"gone")


func _forget() -> void:
	if foe == null:
		return
	if is_instance_valid(foe):
		foe.struck.disconnect(_on_struck)
		foe.ended.disconnect(_on_ended)
		foe.tree_exiting.disconnect(_on_foe_gone)
	foe = null


func _fade_to(alpha: float) -> void:
	if _fade != null:
		_fade.kill()
	if alpha > 0.0:
		show()
	_fade = create_tween()
	_fade.tween_property(self, "modulate:a", alpha, FADE_TIME)
	if alpha <= 0.0:
		_fade.tween_callback(hide)
