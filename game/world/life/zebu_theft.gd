class_name ZebuTheft
extends VillageQuest
## « Le zébu perdu » (lot 9) : il manque un zébu à Ingahy Rabe, le vieux bouvier.
##
## Le zébu n'est pas perdu : ses traces partent du parc, sur la route, et passent le gué (à côté,
## des pieds nus d'homme). À l'orée de la forêt, il est attaché à un ravinala, et le voleur de
## zébus le garde. On le ligote (il avoue qu'on le paie pour vider les parcs) ou il s'enfuit.
## On prend alors la corde (le zébu suit le héros) et on l'attache au poteau du parc.
##
## Selon l'étape :
## - avant le combat : le zébu tire sur sa corde, attaché ; le voleur n'est là qu'à l'étape des
##   traces suivies (étape 1) ;
## - ensuite : « Prendre la corde du zébu ». Le héros tient la corde (le bandeau du bas la
##   montre) et le zébu le suit, sauf s'il s'éloigne trop (une maison, la forêt profonde) : il
##   l'attend. S'il prend autre chose, il lâche la corde : le zébu s'arrête là ;
## - une fois attaché au poteau : il broute dans le parc, avec les autres.

const QUEST := &"village_zebu"
const ROPE := &"zebu_rope"
const THIEF_SCENE := preload("res://actors/raiders/zebu_thief.tscn")
## Au-delà de cette distance du héros, le zébu ne le suit plus : il l'attend.
const FOLLOW_RANGE := 420.0
## Sa vitesse quand il rejoint le parc, en pixels par seconde.
const WALK_SPEED := 40.0
## Où se trouve la corde qu'on prend, par rapport au zébu (près de sa tête).
const ROPE_OFFSET := Vector2(-30.0, 2.0)

## Le zébu d'Ingahy Rabe, attaché au ravinala (sa place de départ dans la scène).
@export var zebu: Animal
## La corde tendue du zébu au ravinala, tant qu'il est attaché.
@export var tie_line: Line2D
## « Prendre la corde du zébu » (posé sur le zébu quand on peut la prendre).
@export var rope: WorldObject
## Les traces qu'on examine, près du parc, et celles qui mènent au gué (le décor au sol).
@export var tracks: WorldObject
@export var trail: Node2D
## Où le voleur monte la garde, et où le zébu broute une fois rentré.
@export var thief_spot: Marker2D
@export var park_spot: Marker2D

var _thief: Raider
var _follow: Follower
var _wander: Wanderer
var _figure: Figure
var _tied_at: Vector2
var _walk: Tween


func quest_id() -> StringName:
	return QUEST


func _ready() -> void:
	super()
	_follow = zebu.get_node(^"Follow") as Follower
	_wander = zebu.get_node(^"Wander") as Wanderer
	_figure = Figure.of(zebu)
	_tied_at = zebu.global_position
	_follow.active = false


func _physics_process(_delta: float) -> void:
	if not is_leading():
		return
	var near := zebu.global_position.distance_to(_player.global_position) <= FOLLOW_RANGE
	if near != _follow.active:
		_follow.active = near
		if not near:
			_figure.act(&"graze")


## Vrai quand le héros tient la corde du zébu.
func is_leading() -> bool:
	return _player != null and _player.carried_item == ROPE


## Vrai tant que le zébu est encore attaché au ravinala.
func is_tied() -> bool:
	return stage() < 2


func place() -> void:
	var now := stage()
	show_object(tracks, now < 1)
	trail.visible = now < 2
	if now == 1 and (_thief == null or not is_instance_valid(_thief)):
		_thief = spawn_foe(THIEF_SCENE, thief_spot.global_position, zebu.get_parent())
	if now >= 3:
		_go_home()
		if is_done():
			take_away(_thief)
			_thief = null
		return
	if now < 2:
		_stay_tied()
		return
	# Le voleur n'est plus là : on peut prendre la corde (sauf si on la tient déjà).
	tie_line.visible = false
	if is_leading():
		_start_following()
	else:
		_stop_here()


## Attaché au ravinala, il tire sur sa corde (il ne flâne pas).
func _stay_tied() -> void:
	_follow.active = false
	zebu.global_position = _tied_at
	_wander.rest_action = &"pull"
	_wander.radius = 0.0
	_wander.process_mode = Node.PROCESS_MODE_DISABLED
	_figure.act(&"pull", &"left")
	tie_line.visible = true
	show_object(rope, false)


## Il reste où il est (le héros n'a pas la corde) : on peut la prendre.
func _stop_here() -> void:
	_follow.active = false
	_set_rest(&"graze", 0.0)
	_figure.act(&"graze")
	rope.global_position = zebu.global_position + ROPE_OFFSET
	show_object(rope, true)


func _start_following() -> void:
	show_object(rope, false)
	_wander.process_mode = Node.PROCESS_MODE_DISABLED
	_follow.active = true


## Attaché au poteau : il rejoint le parc et y broute avec les autres.
func _go_home() -> void:
	_follow.active = false
	tie_line.visible = false
	show_object(rope, false)
	var home := park_spot.global_position
	if _arriving or zebu.global_position.distance_to(home) < 4.0:
		_settle_in_park()
		return
	_wander.process_mode = Node.PROCESS_MODE_DISABLED
	_figure.act(&"walk", Figure.facing_of(home - zebu.global_position))
	if _walk != null:
		_walk.kill()
	_walk = create_tween()
	_walk.tween_property(zebu, ^"global_position", home, zebu.global_position.distance_to(home) / WALK_SPEED)
	_walk.tween_callback(_settle_in_park)


func _settle_in_park() -> void:
	zebu.global_position = park_spot.global_position
	_set_rest(&"graze", 30.0)
	_figure.act(&"graze", &"right")


## Ce qu'il fait à l'arrêt, et jusqu'où il flâne autour de sa place (là où il est).
func _set_rest(action: StringName, radius: float) -> void:
	_wander.home = zebu.position
	_wander.rest_action = action
	_wander.radius = radius
	_wander.process_mode = Node.PROCESS_MODE_INHERIT


func _on_item_changed(item: StringName) -> void:
	if stage() != 2:
		return
	if item == ROPE:
		_start_following()
	elif not rope.visible:
		# Il n'a plus la corde. Attachée au poteau, la quête avance juste après (sa
		# vérification est prévue pour la fin de l'image) : on attend de le savoir.
		_on_rope_left.call_deferred()


## La corde a quitté ses mains sans être attachée au poteau (il a pris autre chose) : le zébu
## s'arrête et l'attend.
func _on_rope_left() -> void:
	if stage() != 2 or is_leading():
		return
	_stop_here()
	notify(GameText.ZEBU_DROPPED)
