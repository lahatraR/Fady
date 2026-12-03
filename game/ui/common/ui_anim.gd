class_name UiAnim
extends RefCounted
## Les petites animations de l'interface, communes à tous les écrans : une seule façon
## d'apparaître pour tout le jeu, réglée à un seul endroit.

## Durée de l'apparition, en secondes : assez courte pour ne jamais faire attendre.
const POP_DURATION := 0.15
## Taille de départ : l'écran grandit de 94 % à 100 %.
const POP_START_SCALE := 0.94


## Fait apparaître un écran en douceur : il grandit légèrement depuis son centre et devient
## opaque. À appeler juste après show().
static func pop_in(control: Control) -> void:
	control.pivot_offset = control.size / 2.0
	control.scale = Vector2.ONE * POP_START_SCALE
	control.modulate.a = 0.0
	# set_parallel : les deux animations se jouent en même temps, pas l'une après l'autre.
	var tween := control.create_tween().set_parallel()
	# TRANS_BACK : l'écran dépasse très légèrement sa taille finale puis s'y pose, comme un
	# objet qu'on dépose sur une table.
	tween.tween_property(control, "scale", Vector2.ONE, POP_DURATION) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(control, "modulate:a", 1.0, POP_DURATION)
