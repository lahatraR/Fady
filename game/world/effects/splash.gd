class_name Splash
extends CPUParticles2D
## Les gouttes qui jaillissent quand on marche dans l'eau : une petite gerbe, qui retombe.
## restart() = une gerbe.
##
## Réglée en code plutôt que dans l'Inspecteur : les couleurs viennent de la Palette, et
## chaque goutte fait exactement un pixel du dessin.


func _ready() -> void:
	emitting = false
	one_shot = true
	# Toutes les gouttes partent en même temps, d'un coup.
	explosiveness = 1.0
	amount = 8
	lifetime = 0.35
	# Vers le haut, en éventail, puis la pesanteur les ramène à la surface de l'eau.
	direction = Vector2.UP
	spread = 55.0
	gravity = Vector2(0.0, 700.0)
	initial_velocity_min = 80.0
	initial_velocity_max = 140.0
	emission_shape = EMISSION_SHAPE_RECTANGLE
	emission_rect_extents = Vector2(7.0, 1.0)
	scale_amount_min = PixelArt.SCALE
	scale_amount_max = PixelArt.SCALE
	# Crème (l'écume) au départ, puis bleu rivière de plus en plus transparent.
	var fade := Gradient.new()
	fade.set_color(0, Palette.CREAM)
	fade.set_color(1, Color(Palette.RIVER_BLUE, 0.0))
	color_ramp = fade
