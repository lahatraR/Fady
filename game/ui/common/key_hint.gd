class_name KeyHint
extends Control
## Une touche de clavier dessinée devant une invite (lot 8a) : « E : Apaiser » s'affiche comme
## une petite touche « E », suivie de « Apaiser ».
##
##     KeyHint.show_on(label, "E : Apaiser")
##
## Le Label ne garde que l'action ; une marge à gauche de son texte fait la place de la touche,
## dessinée par ce nœud (enfant du Label). L'ensemble touche + texte garde l'alignement du Label
## (centré, le plus souvent). Un texte sans touche (« Repartir ») s'affiche tel quel.
##
## Godot centre un texte sur toute la largeur du Label, sans tenir compte de sa marge : le Label
## passe donc en alignement à gauche, et c'est cette marge, calculée ici, qui centre l'ensemble.

const FRAME := preload("res://ui/fady/combat/key_frame.png")
## Les marges du 9-slice de la touche (voir ui.json) : gauche, haut, droite, bas.
const FRAME_MARGINS := Vector4i(6, 4, 6, 8)
## La hauteur de la touche (celle de l'image), et l'écart avec le texte.
const HEIGHT := 22.0
const GAP := 6.0
## Le texte de la touche : petit, à l'encre.
const KEY_FONT_SIZE := 14

## La touche à afficher (« E », « Tab »...).
var key := ""

var _box: StyleBoxTexture
## L'alignement d'origine du Label (rendu quand la touche s'en va).
var _alignment := HORIZONTAL_ALIGNMENT_CENTER


## Affiche text dans label, sa touche dessinée devant (s'il commence par « touche : »).
static func show_on(label: Label, text: String) -> void:
	var parts := split(text)
	var hint := label.get_node_or_null(^"KeyHint") as KeyHint
	label.text = parts[1]
	if parts[0].is_empty():
		if hint != null:
			label.horizontal_alignment = hint._alignment
			label.remove_theme_stylebox_override("normal")
			label.resized.disconnect(hint._place)
			# Retirée tout de suite : un nouvel appel ne doit pas la retrouver.
			label.remove_child(hint)
			hint.queue_free()
		return
	if hint == null:
		hint = KeyHint.new()
		hint.name = "KeyHint"
		hint._alignment = label.horizontal_alignment
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.add_child(hint)
		label.resized.connect(hint._place)
	hint.key = parts[0]
	hint._place()


## « E : Apaiser » -> ["E", "Apaiser"] ; un texte sans touche -> ["", texte].
static func split(text: String) -> PackedStringArray:
	var parts := text.split(" : ", true, 1)
	if parts.size() == 2 and not parts[0].is_empty() and parts[0].length() <= 5 and not parts[0].contains(" "):
		return parts
	return PackedStringArray(["", text])


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box = StyleBoxTexture.new()
	_box.texture = FRAME
	_box.texture_margin_left = FRAME_MARGINS.x
	_box.texture_margin_top = FRAME_MARGINS.y
	_box.texture_margin_right = FRAME_MARGINS.z
	_box.texture_margin_bottom = FRAME_MARGINS.w


## La largeur de la touche : assez pour sa lettre, jamais moins que carrée.
func key_width() -> float:
	var font := get_theme_default_font()
	var text_width := font.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, KEY_FONT_SIZE).x
	return maxf(20.0, ceilf((text_width + 12.0) / 2.0) * 2.0)


## Place la touche juste à gauche du texte de son Label (et réserve sa place).
func _place() -> void:
	var label := get_parent() as Label
	if label == null:
		return
	var width := key_width()
	var font := label.get_theme_font("font")
	var font_size := label.get_theme_font_size("font_size")
	var text_width := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	# Où commence l'ensemble touche + texte, selon l'alignement d'origine (arrondi vers la
	# gauche, en pixels du dessin : la marge ne fait jamais dépasser le texte du Label).
	var room := label.size.x - (width + GAP + text_width)
	var start := 0.0
	if _alignment == HORIZONTAL_ALIGNMENT_CENTER:
		start = room / 2.0
	elif _alignment == HORIZONTAL_ALIGNMENT_RIGHT:
		start = room
	start = maxf(floorf(start / 2.0) * 2.0, 0.0)
	var margin := StyleBoxEmpty.new()
	margin.content_margin_left = start + width + GAP
	label.add_theme_stylebox_override("normal", margin)
	position = Vector2(start, roundf((label.size.y - HEIGHT) / 4.0) * 2.0)
	size = Vector2(width, HEIGHT)
	queue_redraw()


func _draw() -> void:
	if _box == null:
		return
	draw_style_box(_box, Rect2(Vector2.ZERO, size))
	var font := get_theme_default_font()
	var text_size := font.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, KEY_FONT_SIZE)
	# La lettre sur le dessus de la touche (le flanc gris fait 3 pixels du dessin en bas).
	var baseline := (size.y - 6.0 - text_size.y) / 2.0 + font.get_ascent(KEY_FONT_SIZE)
	draw_string(font, Vector2((size.x - text_size.x) / 2.0, baseline), key, HORIZONTAL_ALIGNMENT_LEFT, -1,
			KEY_FONT_SIZE, Palette.INK)
