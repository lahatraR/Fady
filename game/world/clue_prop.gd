class_name ClueProp
extends Sprite2D
## Un objet du décor qui n'apparaît QUE si un fady précis a été tiré : des sandales à l'orée
## du bois sacré, un pot de miel sur la berge, des fruits au pied de l'arbre du lémurien...
##
## C'est un indice visible, sans un mot. Comme pour les indices écrits, un fady qui n'est pas
## tiré ne laisse aucune trace. C'est la carte qui décide, en début de chapitre, ce qui s'affiche.

const GROUP := &"clue_props"

## Le fady dont cet objet est la trace : son id dans data/fady_catalog.json.
@export var fady_id: StringName


func _ready() -> void:
	add_to_group(GROUP)
	PixelArt.setup_sprite(self, texture)
	# Caché par défaut : il ne doit jamais apparaître avant que les fady du chapitre soient tirés.
	hide()


## Montre l'objet si son fady fait partie des fady du chapitre.
func reveal_if_active(active_fady_ids: Array[StringName]) -> void:
	visible = active_fady_ids.has(fady_id)
