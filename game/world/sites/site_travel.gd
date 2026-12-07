class_name SiteTravel
extends Node
## Les passages entre la carte et ses lieux (Place) : les lieux de combat (BattleSite) et
## l'intérieur des maisons où l'on entre (Interior).
##
## Chaque lieu est posé à l'écart, hors des murs de la carte. Entre la carte et le lieu, un
## fondu au noir : le héros change de place, et la caméra ne montre plus que le lieu (ses
## limites suivent).
## - Un lieu de combat : sur la carte, un passage (« E : Entrer dans la clairière ») y mène ;
##   dans le lieu, un autre ramène là d'où l'on vient.
## - Une maison : on marche dans sa porte (un seuil, Doorway), sans touche ; dedans, on marche
##   sur la natte du seuil pour ressortir, devant la porte.

## Le héros vient d'arriver dans ce lieu.
signal entered(place: Place)
## Le héros vient de quitter ce lieu (il est de retour sur la carte).
signal left(place: Place)

## La durée du fondu, dans un sens puis dans l'autre.
const FADE := 0.55
const SPOT_SCENE := preload("res://world/prologue/spot.tscn")
## Les lieux : leur coin haut-gauche dans le monde (hors de la carte, 1600 × 1000), et leur
## passage sur la carte.
const SITES := {
	"sacred_grove": {"at": Vector2(1800, 0), "passage": Vector2(1380, 410), "prompt": GameText.SITE_ENTER_GROVE},
	"riverbank": {"at": Vector2(1800, 700), "passage": Vector2(520, 730), "prompt": GameText.SITE_ENTER_RIVERBANK},
}
## Les maisons où l'on entre (lot 10d) : le coin haut-gauche de leur intérieur dans le monde
## (hors de la carte, après les lieux de combat), et le pas de leur porte sur la carte (le
## milieu de la porte, au pied de la façade).
const INTERIORS := {
	"ombiasy_house": {"at": Vector2(3400, 0), "door": Vector2(762, 555)},
	"elder_house": {"at": Vector2(3400, 1400), "door": Vector2(140, 800)},
}
## Le seuil devant une porte : sa taille (en pixels du monde), posée au pied de la façade.
const DOOR_SIZE := Vector2(24, 20)
## En ressortant, le héros se tient un peu devant sa porte (hors du seuil), tourné vers dehors.
const DOOR_STEP_OUT := 30.0

var player: Player
var effects: ScreenEffects
var clock: WorldClock
var hud: Hud
## Les lieux, par nom (« sacred_grove »).
var sites: Dictionary[String, BattleSite] = {}
## Les passages de la carte, par nom de lieu.
var passages: Dictionary[String, Interactable] = {}
## Les intérieurs des maisons, par nom (« ombiasy_house »).
var interiors: Dictionary[String, Interior] = {}
## Les seuils des portes sur la carte, par nom de maison.
var doors: Dictionary[String, Doorway] = {}
## Le lieu où se trouve le héros, ou null s'il est sur la carte.
var current: Place

var _map_limits := Rect2()
var _return_point := Vector2.ZERO
## Où regarde le héros en revenant sur la carte (ZERO : il garde son regard).
var _return_facing := Vector2.ZERO
var _travelling := false


## Pose les lieux, leurs passages et les portes des maisons dans le monde (trié en profondeur).
func attach(world: Node2D) -> void:
	var camera := _camera()
	_map_limits = Rect2(camera.limit_left, camera.limit_top,
			camera.limit_right - camera.limit_left, camera.limit_bottom - camera.limit_top)
	for key: String in SITES:
		var data: Dictionary = SITES[key]
		var site := BattleSite.new()
		site.name = key.to_pascal_case()
		site.site = key
		site.clock = clock
		site.position = data["at"]
		world.add_child(site)
		site.exit_requested.connect(leave)
		sites[key] = site
		var passage := SPOT_SCENE.instantiate() as Interactable
		passage.name = "PassageTo" + key.to_pascal_case()
		passage.prompt = data["prompt"]
		passage.position = data["passage"]
		passage.interacted.connect(enter.bind(site).unbind(1))
		world.add_child(passage)
		passages[key] = passage
	for key: String in INTERIORS:
		var data: Dictionary = INTERIORS[key]
		var interior := Interior.new()
		interior.name = key.to_pascal_case()
		interior.interior = key
		interior.position = data["at"]
		world.add_child(interior)
		interior.exit_requested.connect(leave)
		interiors[key] = interior
		var step: Vector2 = data["door"]
		var door := Doorway.new()
		door.name = "DoorTo" + key.to_pascal_case()
		door.direction = Vector2.UP
		door.position = step + Vector2(0.0, DOOR_SIZE.y / 2.0 - 2.0)
		door.set_size(DOOR_SIZE)
		door.crossed.connect(enter.bind(interior, step + Vector2(0.0, DOOR_STEP_OUT)))
		world.add_child(door)
		doors[key] = door


## Va dans ce lieu. On en reviendra là où l'on était (un passage), ou en back_at, tourné
## vers dehors (une porte).
func enter(place: Place, back_at := Vector2.INF) -> void:
	if _travelling or current != null:
		return
	var through_door := back_at.is_finite()
	_return_point = back_at if through_door else player.global_position
	_return_facing = Vector2.DOWN if through_door else Vector2.ZERO
	await _move(place.arrival_point(), place.bounds(), place.arrival_facing())
	current = place
	hud.notify(place.display_name)
	entered.emit(place)


## Repart du lieu, vers le passage ou la porte d'où l'on était venu.
func leave() -> void:
	if _travelling or current == null:
		return
	var place := current
	await _move(_return_point, _map_limits, _return_facing)
	current = null
	left.emit(place)


## Quitte le lieu sans fondu (le héros évanoui est ramené chez Bebe Soa : la carte s'occupe
## du noir et du réveil).
func leave_now() -> void:
	if current == null:
		return
	var place := current
	current = null
	_set_limits(_map_limits)
	left.emit(place)


## Vrai pendant un passage (le fondu).
func is_travelling() -> bool:
	return _travelling


func _move(to: Vector2, limits: Rect2, facing := Vector2.ZERO) -> void:
	_travelling = true
	player.frozen = true
	await effects.fade_to(Color.BLACK, FADE).finished
	player.global_position = to
	if facing != Vector2.ZERO:
		player.look(facing)
	_set_limits(limits)
	_camera().reset_smoothing()
	effects.fade_from(Color.BLACK, FADE)
	player.frozen = false
	_travelling = false


func _set_limits(limits: Rect2) -> void:
	var camera := _camera()
	camera.limit_left = int(limits.position.x)
	camera.limit_top = int(limits.position.y)
	camera.limit_right = int(limits.end.x)
	camera.limit_bottom = int(limits.end.y)


func _camera() -> Camera2D:
	return player.get_node(^"Camera") as Camera2D
