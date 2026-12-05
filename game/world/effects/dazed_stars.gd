class_name DazedStars
extends Node2D
## Des petits points qui tournent au-dessus de la tête : quelqu'un d'étourdi (un lambo qui a
## chargé dans un arbre, ou déséquilibré par une parade ; le héros évanoui).
##
## Image provisoire, en attendant l'effet faint_stars du lot 8a. show() / hide() suffisent.

## Le nombre de points, la taille du cercle (une ellipse aplatie, vue de dessus) et sa vitesse.
const COUNT := 3
const RADIUS := Vector2(12.0, 4.0)
const TURNS_PER_SECOND := 1.2

var _angle := 0.0


func _ready() -> void:
	z_index = 20
	hide()


func _process(delta: float) -> void:
	if not visible:
		return
	_angle = fmod(_angle + TAU * TURNS_PER_SECOND * delta, TAU)
	queue_redraw()


func _draw() -> void:
	var size := 2.0 * PixelArt.SCALE
	for i: int in COUNT:
		var angle := _angle + TAU * i / COUNT
		# round() : les points restent sur la grille des pixels du dessin.
		var point := (Vector2(cos(angle), sin(angle)) * RADIUS / PixelArt.SCALE).round() * PixelArt.SCALE
		draw_rect(Rect2(point - Vector2.ONE * size / 2.0, Vector2.ONE * size), Palette.INK)
		draw_rect(Rect2(point - Vector2.ONE * (size / 2.0 - 1.0), Vector2.ONE * (size - 2.0)), Palette.OCHRE if i == 0 else Palette.CREAM)
