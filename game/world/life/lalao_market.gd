class_name LalaoMarket
extends Node
## Nenitoa Lalao au marché du village (lot 9, quête « Le panier de Nenitoa Lalao »).
##
## Elle arrive de Tana : le taxi-brousse l'a laissée au bord de la route, avec un panier trop
## lourd. Le héros le prend (il le porte au-dessus de sa tête) et elle le suit jusqu'à la place.
## Il le pose sur sa natte : l'étal s'installe, elle s'assoit derrière, et elle y reste.
##
## Tout se déduit de la quête (QuestLog), qui est sauvegardée : une partie reprise la retrouve
## au bord de la route avec son panier, ou à son étal. Le panier, lui, n'est pas sauvegardé :
## si le héros le lâche en chemin (il prend autre chose), il retourne aux pieds de Lalao, qui
## s'arrête et l'attend là.

const QUEST := &"lalao_market"
const BASKET := &"lalao_basket"
## Où se pose le panier quand il revient à Lalao, par rapport à ses pieds.
const BASKET_OFFSET := Vector2(24.0, 4.0)
## Où elle s'assoit à son étal, par rapport au pied de la natte : juste derrière.
const SEAT_OFFSET := Vector2(0.0, -46.0)
## Au-delà de cette distance du héros, elle ne le suit plus : elle l'attend (elle n'entre pas
## dans la forêt ni dans les maisons).
const FOLLOW_RANGE := 420.0
## Sa vitesse quand elle va s'asseoir à son étal, en pixels par seconde.
const WALK_SPEED := 60.0

@export var lalao: Villager
## Le panier posé au bord de la route (« Prendre le panier »).
@export var basket: WorldObject
## Sa natte, sur la place (« Poser le panier »), puis l'étal une fois installé, et son nom.
@export var stall: WorldObject
@export var stall_texture: Texture2D
@export var stall_name := "Étal de Lalao"

var _player: Player
var _follow: Follower
var _wander: Wanderer
var _figure: Figure
var _walk: Tween


func _ready() -> void:
	_follow = lalao.get_node(^"Follow") as Follower
	_wander = lalao.get_node(^"Wander") as Wanderer
	_figure = Figure.of(lalao)
	_follow.active = false
	EventBus.quest_advanced.connect(_on_quest_changed.unbind(1))
	EventBus.quest_completed.connect(_on_quest_changed)
	_place.call_deferred()


func _physics_process(_delta: float) -> void:
	if _player == null or not is_carrying():
		return
	var near := lalao.global_position.distance_to(_player.global_position) <= FOLLOW_RANGE
	if near != _follow.active:
		_follow.active = near
		if not near:
			_figure.act(&"idle")


## Vrai quand le panier est posé sur la natte : l'étal est installé.
func is_set_up() -> bool:
	return QuestLog.is_done(QUEST) or QuestLog.step_index(QUEST) >= 1


## Vrai quand le héros porte le panier.
func is_carrying() -> bool:
	return _player != null and _player.carried_item == BASKET


## Chacun à sa place selon la quête (au début, et quand une partie reprend).
func _place() -> void:
	_player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	if _player != null and not _player.item_changed.is_connected(_on_item_changed):
		_player.item_changed.connect(_on_item_changed)
	if is_set_up():
		_set_up_stall()
		_sit_at_stall()
	else:
		_show_basket(not is_carrying())


func _set_up_stall() -> void:
	stall.set_drawing(stall_texture, stall_name)
	_show_basket(false)


## Elle s'assoit derrière son étal, tournée vers la place, et n'en bouge plus.
func _sit_at_stall() -> void:
	_follow.active = false
	var seat := stall.global_position + SEAT_OFFSET
	lalao.global_position = seat
	_wander.home = lalao.position
	_wander.rest_action = &"sit_mat"
	_wander.process_mode = Node.PROCESS_MODE_INHERIT
	_figure.act(&"sit_mat", &"down")


## Le panier au bord de la route (ou à ses pieds), qu'on peut prendre ; ou caché.
func _show_basket(shown: bool) -> void:
	basket.visible = shown
	basket.process_mode = Node.PROCESS_MODE_INHERIT if shown else Node.PROCESS_MODE_DISABLED
	var reach := basket.get_node_or_null(^"Reach") as CollisionShape2D
	if reach != null:
		reach.set_deferred(&"disabled", not shown)


func _on_item_changed(item: StringName) -> void:
	if is_set_up():
		return
	if item == BASKET:
		# Il a pris le panier : elle le suit.
		_show_basket(false)
		_wander.process_mode = Node.PROCESS_MODE_DISABLED
		_follow.active = true
	elif not basket.visible:
		# Il n'a plus le panier. Posé sur la natte, la quête avance juste après (sa
		# vérification est déjà prévue pour la fin de l'image) : on attend de le savoir.
		_on_basket_left.call_deferred()


## Le panier a quitté ses mains sans être posé sur la natte (il a pris autre chose) : il
## revient aux pieds de Lalao, qui s'arrête et l'attend là.
func _on_basket_left() -> void:
	if is_set_up() or is_carrying() or basket.visible:
		return
	_follow.active = false
	_wander.home = lalao.position
	_wander.process_mode = Node.PROCESS_MODE_INHERIT
	basket.global_position = lalao.global_position + BASKET_OFFSET
	_show_basket(true)


## Le panier est posé sur la natte : l'étal s'installe, et elle va s'asseoir derrière.
func _on_quest_changed(quest: QuestDefinition) -> void:
	if quest.id != QUEST or not is_set_up() or stall.texture == stall_texture:
		return
	_set_up_stall()
	_follow.active = false
	var seat := stall.global_position + SEAT_OFFSET
	var distance := lalao.global_position.distance_to(seat)
	_figure.act(&"walk", Figure.facing_of(seat - lalao.global_position))
	if _walk != null:
		_walk.kill()
	_walk = create_tween()
	_walk.tween_property(lalao, ^"global_position", seat, distance / WALK_SPEED)
	_walk.tween_callback(_sit_at_stall)
