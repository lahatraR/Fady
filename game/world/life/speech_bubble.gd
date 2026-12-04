class_name SpeechBubble
extends Node2D
## Une bulle au-dessus d'un personnage : ce qu'il dit (un habitant) ou ce qu'il pense (le héros).
##
## Le nœud est la pointe de la bulle : on le place au-dessus de la tête, la bulle grandit vers
## le haut à partir de là. Elle apparaît, reste le temps de lire, puis s'efface toute seule.
## Une nouvelle phrase remplace celle en cours.

## Émis quand la bulle a disparu (phrase lue jusqu'au bout).
signal finished

enum Style {
	SPEECH, ## Paroles : papier crème et bordure latérite, comme le carnet.
	THOUGHT, ## Pensées du héros : un nuage sombre et doux, en italique, avec des petits ronds.
}

## Le groupe de toutes les bulles : chacune évite de cacher les autres.
const GROUP := &"speech_bubbles"
## Écart entre deux bulles empilées, en pixels.
const STACK_GAP := 4.0
## Au-delà de cette largeur (pixels), le texte passe à la ligne.
const MAX_TEXT_WIDTH := 230.0
## Les signes qui restent collés au mot d'avant (en français, « fait ? » ne se coupe pas).
const GLUED_SIGNS: Array[String] = ["?", "!", ":", ";", "»"]
## Hauteur de la pointe (paroles) ou des petits ronds (pensées) sous la bulle.
const TAIL_HEIGHT := 8.0
const POP_DURATION := 0.18
const FADE_DURATION := 0.35
## Temps de lecture : une base, plus un peu par lettre, dans des bornes raisonnables.
const READ_BASE := 1.4
const READ_PER_CHARACTER := 0.055
const READ_MIN := 2.2
const READ_MAX := 6.5

@export var style := Style.SPEECH

var _tween: Tween
## La phrase en cours, sans les retours à la ligne ajoutés pour la mise en page.
var _raw_text := ""
## La position prévue de la pointe (au-dessus de la tête), avant tout empilement.
var _anchor := Vector2.ZERO
var _background: Color
var _border: Color

@onready var _panel: PanelContainer = $Panel
@onready var _text: Label = %Text
@onready var _gloss: Label = %Gloss


func _ready() -> void:
	add_to_group(GROUP)
	_anchor = position
	_apply_style()
	hide()


## Affiche une phrase. gloss : sa traduction, en petit dessous (pour le malgache).
func say(text: String, gloss: String = "") -> void:
	_raw_text = text
	_text.text = _wrap(_text, text)
	_gloss.text = _wrap(_gloss, gloss)
	_gloss.visible = not gloss.is_empty()
	# La bulle prend la taille de son texte, centrée au-dessus de la pointe.
	_panel.reset_size()
	var bubble_size := _panel.get_combined_minimum_size()
	_panel.size = bubble_size
	_panel.position = Vector2(-bubble_size.x / 2.0, -bubble_size.y - TAIL_HEIGHT).round()
	position = _anchor
	_avoid_other_bubbles()
	queue_redraw()
	show()
	if _tween != null:
		_tween.kill()
	# Elle grandit depuis la pointe, comme une parole qui sort de la bouche.
	scale = Vector2.ONE * 0.6
	modulate.a = 0.0
	_tween = create_tween()
	_tween.set_parallel()
	_tween.tween_property(self, "scale", Vector2.ONE, POP_DURATION) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "modulate:a", 1.0, POP_DURATION)
	_tween.chain().tween_interval(reading_time(text + gloss))
	_tween.chain().tween_property(self, "modulate:a", 0.0, FADE_DURATION)
	_tween.chain().tween_callback(_on_faded)


## Vrai tant que la bulle est affichée.
func is_speaking() -> bool:
	return visible


## Le texte affiché en ce moment.
func current_text() -> String:
	return _raw_text


## La place de la bulle dans le monde (sans l'effet d'apparition).
func world_rect() -> Rect2:
	return Rect2(global_position + _panel.position, _panel.size)


## Efface la bulle tout de suite.
func silence() -> void:
	if _tween != null:
		_tween.kill()
	hide()


## Combien de temps laisser une phrase à l'écran pour qu'on ait le temps de la lire.
static func reading_time(text: String) -> float:
	return clampf(READ_BASE + READ_PER_CHARACTER * text.length(), READ_MIN, READ_MAX)


## Si une autre bulle affichée occupe déjà la place (le héros pense pendant qu'un habitant
## lui parle), celle-ci monte juste au-dessus, comme dans une bande dessinée.
func _avoid_other_bubbles() -> void:
	for attempt: int in 4:
		var moved := false
		for other: SpeechBubble in get_tree().get_nodes_in_group(GROUP):
			if other == self or not other.is_speaking():
				continue
			var mine := world_rect().grow(STACK_GAP)
			var theirs := other.world_rect()
			if mine.intersects(theirs):
				position.y -= mine.end.y - theirs.position.y
				moved = true
		if not moved:
			return


func _on_faded() -> void:
	hide()
	finished.emit()


## Coupe le texte en lignes d'au plus MAX_TEXT_WIDTH pixels, mot par mot, avec la police
## du label. (Le retour à la ligne automatique de Godot calcule la hauteur avant de connaître
## la largeur : la bulle serait trop grande d'une image.)
static func _wrap(label: Label, text: String) -> String:
	var font := label.get_theme_font(&"font")
	var font_size := label.get_theme_font_size(&"font_size")
	var words: PackedStringArray = []
	for word: String in text.split(" ", false):
		if GLUED_SIGNS.has(word) and not words.is_empty():
			words[-1] += " " + word
		else:
			words.append(word)
	var lines: PackedStringArray = []
	var line := ""
	for word: String in words:
		var longer := word if line.is_empty() else line + " " + word
		if line.is_empty() or font.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= MAX_TEXT_WIDTH:
			line = longer
		else:
			lines.append(line)
			line = word
	lines.append(line)
	return "\n".join(lines)


func _apply_style() -> void:
	var box := StyleBoxFlat.new()
	box.content_margin_left = 8.0
	box.content_margin_right = 8.0
	box.content_margin_top = 3.0
	box.content_margin_bottom = 4.0
	if style == Style.SPEECH:
		_background = Palette.CREAM
		_border = Palette.LATERITE
		box.set_border_width_all(2)
		box.set_corner_radius_all(3)
		_text.add_theme_color_override(&"font_color", Palette.INK)
		_gloss.add_theme_color_override(&"font_color", Palette.LATERITE)
	else:
		_background = Color(Palette.NIGHT_INDIGO, 0.88)
		_border = _background
		box.set_corner_radius_all(8)
		_text.add_theme_color_override(&"font_color", Palette.CREAM)
		# Les pensées sont en italique : une voix intérieure, pas une parole.
		_text.add_theme_font_override(&"font", _italic(_text.get_theme_font(&"font")))
	box.bg_color = _background
	box.border_color = _border
	_panel.add_theme_stylebox_override(&"panel", box)
	_gloss.add_theme_font_override(&"font", _italic(_gloss.get_theme_font(&"font")))


## Une version penchée d'une police (une fausse italique, faite par Godot).
static func _italic(base: Font) -> FontVariation:
	var italic := FontVariation.new()
	italic.base_font = base
	italic.variation_transform = Transform2D(Vector2(1.0, 0.0), Vector2(0.2, 1.0), Vector2.ZERO)
	return italic


## La pointe (paroles) ou les petits ronds (pensées), sous la bulle, vers la tête.
func _draw() -> void:
	if style == Style.SPEECH:
		var tip := Vector2(0.0, 0.0)
		var left := Vector2(-6.0, -TAIL_HEIGHT - 2.0)
		var right := Vector2(6.0, -TAIL_HEIGHT - 2.0)
		draw_colored_polygon(PackedVector2Array([left + Vector2(-2, 0), right + Vector2(2, 0), tip + Vector2(0, 2)]), _border)
		draw_colored_polygon(PackedVector2Array([left, right, tip]), _background)
	else:
		draw_circle(Vector2(-3.0, -5.0), 3.0, _background)
		draw_circle(Vector2(-7.0, 0.0), 1.8, _background)
