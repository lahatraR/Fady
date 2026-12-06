class_name DazedStars
extends Node2D
## Des petites étoiles qui tournent au-dessus de la tête : quelqu'un d'étourdi (un lambo qui a
## chargé dans un arbre, ou déséquilibré par une parade ; le héros évanoui).
##
## Dessinées au lot 8a (l'effet faint_stars, en boucle, voir Effect). show() / hide() suffisent.

var _stars: Effect


func _ready() -> void:
	z_index = 20
	_stars = Effect.make(&"faint_stars", Effect.KEEP)
	add_child(_stars)
	_stars.z_index = 0
	hide()
