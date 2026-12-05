class_name MapTableau
extends Tableau
## Le trajet vu sur la carte de Madagascar (lot 6) : le petit taxi-brousse avance sur une
## route nationale, et chaque région qu'il traverse pour la première fois sort du parchemin
## (elle est « découverte », et le reste pour toute la partie : Campaign s'en souvient).
##
## On voit d'abord toute l'île, puis la carte s'approche du trajet. Chaque région découverte
## a sa carte (lot 7) : son nom, sa province, les fady qu'on y connaît.

## Les images du taxi-brousse de la carte (2 images par sens, à 8 images par seconde).
const TAXI_FILE := "res://art/map/taxi_brousse_%s_%d.png"
## Le taxi se pose sous ses roues : au milieu, 2 pixels au-dessus du bas (26 × 20).
const TAXI_ANCHOR := Vector2(13.0, 18.0)
## De combien la carte s'approche pour suivre le trajet.
const CLOSE_ZOOM := 2.0
const ZOOM_TIME := 1.8
const REGION_CARD := preload("res://ui/cards/region_card.tscn")

## La route suivie (« RN2 »), et les points de départ et d'arrivée, en pixels de la carte
## (le taxi part du point de la route le plus proche, et s'arrête au plus proche de l'arrivée).
@export var road_name := "RN2"
@export var from_point := Vector2(604.0, 329.8)
@export var to_point := Vector2(633.0, 331.0)
## Durée du trajet, en secondes.
@export var travel_time := 8.0
## Ce que raconte le Conteur avant le départ et à l'arrivée (GameText.PROLOGUE_TALES).
@export var tale_before: StringName = &""
@export var tale_after: StringName = &""
## Vrai : on commence par voir toute l'île.
@export var show_whole_island := true
## Le nom écrit à l'arrivée (« Moramanga », « Le village »), ou rien.
@export var destination := ""

var map: MadagascarMap

var _camera: Camera2D
var _taxi: AnimatedSprite2D
var _curve: Curve2D
var _from := 0.0
var _to := 0.0
var _region := ""
var _banner: Label
var _banner_tween: Tween
var _region_card: RegionCard
## Le dernier nom affiché (une région découverte, ou l'arrivée).
var _last_banner := ""


func _ready() -> void:
	map = MadagascarMap.new()
	map.name = "Map"
	add_child(map)
	for slug: String in Campaign.discovered_regions:
		map.set_state(slug, &"discovered")
	# Le bandeau d'abord : poser le taxi peut déjà découvrir une région (on part de Tana).
	_banner = _make_banner()
	_curve = map.road(road_name)
	_from = _curve.get_closest_offset(from_point)
	_to = _curve.get_closest_offset(to_point)
	_taxi = AnimatedSprite2D.new()
	_taxi.name = "Taxi"
	_taxi.sprite_frames = _taxi_frames()
	_taxi.centered = false
	_taxi.offset = -TAXI_ANCHOR
	_taxi.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_taxi)
	_place_taxi(_from)
	_taxi.play(&"right")
	_camera = Camera2D.new()
	_camera.name = "Camera"
	add_child(_camera)
	_camera.make_current()
	if show_whole_island:
		_camera.position = MadagascarMap.SIZE / 2.0
		_camera.zoom = Vector2.ONE * _fit_zoom()
	else:
		_camera.position = _trip_center()
		_camera.zoom = Vector2.ONE * _fit_zoom() * CLOSE_ZOOM


func begin() -> void:
	await wait(0.8)
	await tell(GameText.tale(tale_before))
	if show_whole_island:
		var zoom_in := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		zoom_in.tween_property(_camera, "position", _trip_center(), ZOOM_TIME)
		zoom_in.tween_property(_camera, "zoom", Vector2.ONE * _fit_zoom() * CLOSE_ZOOM, ZOOM_TIME)
		await zoom_in.finished
	var drive := create_tween()
	drive.tween_method(_place_taxi, _from, _to, travel_time)
	await drive.finished
	_taxi.stop()
	if not destination.is_empty():
		_show_banner(destination)
		await wait(1.6)
	await tell(GameText.tale(tale_after))
	finish()


func _process(_delta: float) -> void:
	# Le taxi est un repère sur la carte : il garde la même taille à l'écran, que l'on voie
	# toute l'île ou que la carte s'approche.
	_taxi.scale = Vector2.ONE * _fit_zoom() / _camera.zoom.x


## Où est le taxi (pour les tests).
func taxi_position() -> Vector2:
	return _taxi.position


## Pose le taxi sur la route (offset : la distance parcourue depuis le début de la route).
## S'il entre dans une région encore inconnue, elle est découverte.
func _place_taxi(offset: float) -> void:
	var here := _curve.sample_baked(offset)
	var ahead := _curve.sample_baked(offset + 2.0)
	_taxi.position = here.round()
	var going := &"right" if ahead.x >= here.x else &"left"
	if _taxi.animation != going:
		_taxi.play(going)
	var slug := map.region_at(here)
	if slug != _region:
		_region = slug
		if not slug.is_empty() and map.state_of(slug) == &"unknown":
			_discover(slug)


func _discover(slug: String) -> void:
	map.set_state(slug, &"discovered")
	Campaign.discover_region(slug)
	Sfx.play(&"clue_found")
	var fady := region_fady(slug)
	_region_card.present(map.region_name(slug), map.province_of(slug), fady.x, fady.y)
	_last_banner = map.region_name(slug)
	# La région s'allume un instant, puis reprend sa couleur.
	var sprite := map.region_sprite(slug)
	sprite.modulate = Color(1.6, 1.5, 1.2)
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 1.2)


## Les fady d'une région de la carte : combien sont connus (nommés devant les razana), sur
## combien elle en a. (0, 0) : aucun chapitre ne s'y passe.
static func region_fady(slug: String) -> Vector2i:
	for chapter: Dictionary in Campaign.CHAPTERS:
		if chapter.get("map_region", "") != slug:
			continue
		var region_fady_list := FadyEngine.catalog.eligible_for_region(chapter["region"])
		var known := 0
		for fady: FadyDefinition in region_fady_list:
			if Notebook.is_confirmed(fady.id):
				known += 1
		return Vector2i(known, region_fady_list.size())
	return Vector2i.ZERO


func _show_banner(text: String) -> void:
	_banner.text = text
	_last_banner = text
	if _banner_tween != null:
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_property(_banner, "modulate:a", 1.0, 0.4)
	_banner_tween.tween_interval(2.4)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, 0.6)


## Le dernier nom affiché au-dessus de la carte, région découverte ou arrivée (pour les
## tests).
func banner_text() -> String:
	return _last_banner


## La carte de la dernière région découverte (pour les tests).
func region_card() -> RegionCard:
	return _region_card


## Le milieu du trajet : la caméra s'y pose pour le suivre en entier.
func _trip_center() -> Vector2:
	return (_curve.sample_baked(_from) + _curve.sample_baked(_to)) / 2.0


## La carte couvre toute la fenêtre, sans bande noire.
func _fit_zoom() -> float:
	var view := get_viewport_rect().size
	return maxf(maxf(view.x / MadagascarMap.SIZE.x, view.y / MadagascarMap.SIZE.y), 1.0)


## Le bandeau de l'arrivée et la carte des régions, en haut de l'écran (hors du monde : ils
## ne grossissent pas avec la carte).
func _make_banner() -> Label:
	var layer := CanvasLayer.new()
	layer.name = "Banner"
	add_child(layer)
	_region_card = REGION_CARD.instantiate() as RegionCard
	layer.add_child(_region_card)
	var label := Label.new()
	label.theme_type_variation = &"Heading"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	label.offset_left = -400.0
	label.offset_right = 400.0
	label.offset_top = 48.0
	label.add_theme_color_override(&"font_outline_color", Color(0.11, 0.14, 0.25))
	label.add_theme_constant_override(&"outline_size", 8)
	label.modulate.a = 0.0
	layer.add_child(label)
	return label


static func _taxi_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for side: StringName in [&"right", &"left"]:
		frames.add_animation(side)
		frames.set_animation_speed(side, 8.0)
		for index: int in 2:
			frames.add_frame(side, load(TAXI_FILE % [side, index]) as Texture2D)
	return frames
