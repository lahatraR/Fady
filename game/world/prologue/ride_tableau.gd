class_name RideTableau
extends Tableau
## En taxi-brousse : le paysage défile (lot 5), le taxi-brousse roule (lot 4).
##
## Le paysage a trois calques qui défilent à des vitesses différentes : les lointains
## lentement, le premier plan plus vite que la route. C'est ce qui donne la profondeur.
## Chaque calque est une bande (le dessin, puis son miroir) qui se répète sans couture.

const STRIP_FILE := "res://art/places/%s/%s_day_%s_strip.png"
## La vitesse de chaque calque, par rapport à la route (conseil du lot 5).
const DEPTHS := {"bg": 0.3, "mid": 1.0, "fg": 1.4}
const LAYER_Z := {"bg": -100, "mid": -90, "fg": 5}
## La route, dessinée par-dessus le paysage : de l'asphalte, des bas-côtés de poussière.
const ROAD_TOP := 552.0
const ROAD_HEIGHT := 40.0
const SHOULDER := 6.0
const ASPHALT := Color("4F5F70")
const DUST := Color("D8C49A")
## Où roule le taxi-brousse (ses roues), en pixels du monde.
const TAXI_POSITION := Vector2(520.0, 586.0)

## Le paysage (dossier art/places/), « highlands » ou « east_coast ».
@export var landscape := "highlands"
## La vitesse de la route, en pixels par seconde.
@export var speed := 170.0
## Ce que raconte le Conteur pendant le trajet (GameText.PROLOGUE_TALES).
@export var tale: StringName = &""
## Durée minimale du trajet, en secondes (même si le joueur passe vite le récit).
@export var min_time := 7.0

var taxi: Vehicle
var _camera: Camera2D
var _layers: Dictionary[String, Parallax2D] = {}


func _ready() -> void:
	for layer_name: String in DEPTHS:
		_add_layer(layer_name)
	_add_road()
	taxi = Vehicle.new()
	taxi.name = "Taxi"
	taxi.model = "taxi_brousse"
	taxi.facing = &"right"
	taxi.position = TAXI_POSITION
	taxi.z_index = 0
	add_child(taxi)
	_camera = Camera2D.new()
	_camera.name = "Camera"
	_camera.position = LocationBackdrop.SIZE / 2.0
	add_child(_camera)
	_camera.make_current()
	var view := get_viewport_rect().size
	_camera.zoom = Vector2.ONE * maxf(maxf(view.x / LocationBackdrop.SIZE.x, view.y / LocationBackdrop.SIZE.y), 1.0)


func begin() -> void:
	var started := Time.get_ticks_msec()
	await wait(1.2)
	await tell(GameText.tale(tale))
	var elapsed := (Time.get_ticks_msec() - started) / 1000.0
	if elapsed < min_time:
		await wait(min_time - elapsed)
	finish()


## Le calque d'un paysage (« bg », « mid », « fg »), pour les tests.
func layer(layer_name: String) -> Parallax2D:
	return _layers.get(layer_name)


func _add_layer(layer_name: String) -> void:
	var texture := load(STRIP_FILE % [landscape, landscape, layer_name]) as Texture2D
	var parallax := Parallax2D.new()
	parallax.name = layer_name.to_pascal_case()
	parallax.z_index = LAYER_Z[layer_name]
	parallax.repeat_size = Vector2(texture.get_width() * Figure.DISPLAY_SCALE, 0.0)
	parallax.repeat_times = 2
	parallax.autoscroll = Vector2(-speed * float(DEPTHS[layer_name]), 0.0)
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2.ONE * Figure.DISPLAY_SCALE
	parallax.add_child(sprite)
	add_child(parallax)
	_layers[layer_name] = parallax


func _add_road() -> void:
	var road := Node2D.new()
	road.name = "Road"
	road.z_index = -80
	add_child(road)
	var width := LocationBackdrop.SIZE.x
	for rect: Array in [
		[Rect2(0.0, ROAD_TOP - SHOULDER, width, SHOULDER), DUST],
		[Rect2(0.0, ROAD_TOP, width, ROAD_HEIGHT), ASPHALT],
		[Rect2(0.0, ROAD_TOP + ROAD_HEIGHT, width, SHOULDER), DUST],
	]:
		var band := ColorRect.new()
		band.position = (rect[0] as Rect2).position
		band.size = (rect[0] as Rect2).size
		band.color = rect[1]
		band.mouse_filter = Control.MOUSE_FILTER_IGNORE
		road.add_child(band)
