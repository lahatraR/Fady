class_name IllustrationTableau
extends Tableau
## Un tableau raconté sur une illustration du storyboard (lot 2) : l'image remplit l'écran
## et s'approche lentement, pendant que le Conteur raconte. On ne joue pas : on écoute.

## Le dessin (576 × 324, affiché × 2).
@export var image: Texture2D
## Ce que raconte le Conteur : une entrée de GameText.PROLOGUE_TALES.
@export var tale: StringName = &""
## De combien l'image s'approche pendant le récit (1 : elle ne bouge pas).
@export var zoom_to := 1.08
## Vers où elle glisse en s'approchant, en pixels du dessin (le regard se pose quelque part).
@export var drift := Vector2.ZERO
## Durée de ce mouvement, en secondes.
@export var drift_time := 24.0
## Vrai pour le tout premier tableau : le carton « Prologue · Le retour » s'affiche au
## centre de l'écran pendant la première phrase.
@export var opens_prologue := false

var _picture: Sprite2D
var _camera: Camera2D


func _ready() -> void:
	_picture = Sprite2D.new()
	_picture.name = "Picture"
	_picture.texture = image
	_picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_picture.scale = Vector2.ONE * Figure.DISPLAY_SCALE
	_picture.position = LocationBackdrop.SIZE / 2.0
	add_child(_picture)
	_camera = Camera2D.new()
	_camera.name = "Camera"
	_camera.position = LocationBackdrop.SIZE / 2.0
	add_child(_camera)
	_camera.make_current()
	get_viewport().size_changed.connect(_fit)
	_fit()


func begin() -> void:
	# Le dessin s'approche, sans à-coup, pendant toute la durée du récit.
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_picture, "scale", Vector2.ONE * Figure.DISPLAY_SCALE * zoom_to, drift_time)
	tween.tween_property(_picture, "position", _picture.position + drift * Figure.DISPLAY_SCALE, drift_time)
	await wait(0.6)
	if opens_prologue:
		await tell(GameText.tale(tale), GameText.PROLOGUE_TITLE, GameText.PROLOGUE_NAME)
	else:
		await tell(GameText.tale(tale))
	finish()


func _fit() -> void:
	var view := get_viewport_rect().size
	var zoom := maxf(view.x / LocationBackdrop.SIZE.x, view.y / LocationBackdrop.SIZE.y)
	_camera.zoom = Vector2.ONE * maxf(zoom, 1.0)
