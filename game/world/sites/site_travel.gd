class_name SiteTravel
extends Node
## Les passages entre la carte et ses lieux de combat (BattleSite).
##
## Chaque lieu est posé à l'écart, hors des murs de la carte. Sur la carte, un passage
## (« E : Entrer dans la clairière ») y mène ; dans le lieu, un autre ramène là d'où l'on
## vient. Entre les deux, un fondu au noir : le héros change de place, et la caméra ne montre
## plus que le lieu (ses limites suivent).

## Le héros vient d'arriver dans ce lieu.
signal entered(site: BattleSite)
## Le héros vient de quitter ce lieu (il est de retour sur la carte).
signal left(site: BattleSite)

## La durée du fondu, dans un sens puis dans l'autre.
const FADE := 0.55
const SPOT_SCENE := preload("res://world/prologue/spot.tscn")
## Les lieux : leur coin haut-gauche dans le monde (hors de la carte, 1600 × 1000), et leur
## passage sur la carte.
const SITES := {
	"sacred_grove": {"at": Vector2(1800, 0), "passage": Vector2(1380, 410), "prompt": GameText.SITE_ENTER_GROVE},
	"riverbank": {"at": Vector2(1800, 700), "passage": Vector2(520, 730), "prompt": GameText.SITE_ENTER_RIVERBANK},
}

var player: Player
var effects: ScreenEffects
var clock: WorldClock
var hud: Hud
## Les lieux, par nom (« sacred_grove »).
var sites: Dictionary[String, BattleSite] = {}
## Les passages de la carte, par nom de lieu.
var passages: Dictionary[String, Interactable] = {}
## Le lieu où se trouve le héros, ou null s'il est sur la carte.
var current: BattleSite

var _map_limits := Rect2()
var _return_point := Vector2.ZERO
var _travelling := false


## Pose les lieux et leurs passages dans le monde (trié en profondeur).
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


## Va dans ce lieu (depuis son passage sur la carte).
func enter(site: BattleSite) -> void:
	if _travelling or current != null:
		return
	_return_point = player.global_position
	await _move(site.arrival_point(), site.bounds())
	current = site
	hud.notify(site.display_name)
	entered.emit(site)


## Repart du lieu, vers le passage d'où l'on était venu.
func leave() -> void:
	if _travelling or current == null:
		return
	var site := current
	await _move(_return_point, _map_limits)
	current = null
	left.emit(site)


## Quitte le lieu sans fondu (le héros évanoui est ramené chez Bebe Soa : la carte s'occupe
## du noir et du réveil).
func leave_now() -> void:
	if current == null:
		return
	var site := current
	current = null
	_set_limits(_map_limits)
	left.emit(site)


## Vrai pendant un passage (le fondu).
func is_travelling() -> bool:
	return _travelling


func _move(to: Vector2, limits: Rect2) -> void:
	_travelling = true
	player.frozen = true
	await effects.fade_to(Color.BLACK, FADE).finished
	player.global_position = to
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
