class_name Afterimage
extends Sprite2D
## Une silhouette laissée en arrière pendant une esquive : l'image du moment, teintée de crème,
## qui s'efface en un instant. Plusieurs à la suite dessinent le mouvement.
##
##     Afterimage.leave(monde, figure)

## Le temps qu'elle met à s'effacer.
const FADE_TIME := 0.22
## Sa teinte de départ (crème, à moitié transparente).
const TINT := Color(0.953, 0.902, 0.784, 0.5)


## Laisse une silhouette de figure dans parent (le monde), là où est la figure.
static func leave(parent: Node, figure: AnimatedSprite2D) -> Afterimage:
	if figure.sprite_frames == null:
		return null
	var ghost := Afterimage.new()
	ghost.texture = figure.sprite_frames.get_frame_texture(figure.animation, figure.frame)
	ghost.centered = figure.centered
	ghost.offset = figure.offset
	ghost.flip_h = figure.flip_h
	ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	parent.add_child(ghost)
	ghost.global_transform = figure.global_transform
	return ghost


func _ready() -> void:
	modulate = TINT
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, FADE_TIME)
	fade.tween_callback(queue_free)
