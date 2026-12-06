@tool
class_name Gauge
extends Control
## Une jauge fine dans un cadre de bois sculpté (lot 8a) : le hasina, le tody, la vie d'un boss.
##
## Trois images de même taille (ui/fady/combat/) : le cadre (avec une fenêtre vide), le fond
## de la fenêtre, et son remplissage. Le cadre s'étire en largeur (9-slice : ses bouts sculptés
## restent intacts) ; le remplissage ne couvre que la fenêtre, au prorata de la valeur, en
## pixels du dessin entiers. Quand la valeur change, la jauge glisse doucement vers elle.

## La durée du glissement vers une nouvelle valeur.
const SLIDE_TIME := 0.45
## Un pixel du dessin (les images sont livrées × 2).
const PIXEL := 2.0

@export var frame_texture: Texture2D:
	set(value):
		frame_texture = value
		queue_redraw()
@export var back_texture: Texture2D:
	set(value):
		back_texture = value
		queue_redraw()
@export var fill_texture: Texture2D:
	set(value):
		fill_texture = value
		queue_redraw()
## Les bords du cadre autour de la fenêtre, en pixels de l'image livrée (gauche, haut, droite,
## bas) : ce sont aussi les marges du 9-slice.
@export var margins := Vector4i(8, 6, 8, 4):
	set(value):
		margins = value
		queue_redraw()
@export var max_value := 10.0:
	set(value):
		max_value = maxf(value, 0.001)
		queue_redraw()
@export var value := 0.0:
	set(new_value):
		value = clampf(new_value, 0.0, max_value)
		_slide()

## La valeur affichée (elle rejoint value en glissant).
var shown := 0.0:
	set(new_shown):
		shown = new_shown
		queue_redraw()

var _slide_tween: Tween


## Pose la valeur d'un coup, sans glisser (au début d'une partie).
func set_instantly(new_value: float) -> void:
	value = new_value
	if _slide_tween != null:
		_slide_tween.kill()
	shown = value


func _get_minimum_size() -> Vector2:
	if frame_texture == null:
		return Vector2.ZERO
	return Vector2(margins.x + margins.z + PIXEL * 2.0, frame_texture.get_height())


func _draw() -> void:
	if frame_texture == null:
		return
	var height := float(frame_texture.get_height())
	var rect := Rect2(Vector2(0.0, floorf((size.y - height) / 2.0 / PIXEL) * PIXEL), Vector2(size.x, height))
	if back_texture != null:
		draw_style_box(_box(back_texture), rect)
	var window := Rect2(rect.position + Vector2(margins.x, margins.y),
			Vector2(rect.size.x - margins.x - margins.z, height - margins.y - margins.w))
	var filled := floorf(window.size.x * clampf(shown / max_value, 0.0, 1.0) / PIXEL) * PIXEL
	if fill_texture != null and filled > 0.0:
		# Une colonne du remplissage (au milieu de sa fenêtre), étirée sur la part remplie.
		var source := Rect2(Vector2(margins.x, margins.y), Vector2(PIXEL, window.size.y))
		draw_texture_rect_region(fill_texture, Rect2(window.position, Vector2(filled, window.size.y)), source)
	draw_style_box(_box(frame_texture), rect)


func _box(texture: Texture2D) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = texture
	box.texture_margin_left = margins.x
	box.texture_margin_top = margins.y
	box.texture_margin_right = margins.z
	box.texture_margin_bottom = margins.w
	box.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	return box


func _slide() -> void:
	if not is_inside_tree():
		shown = value
		return
	if _slide_tween != null:
		_slide_tween.kill()
	_slide_tween = create_tween()
	_slide_tween.tween_property(self, "shown", value, SLIDE_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
