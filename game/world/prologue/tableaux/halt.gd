extends PlaceTableau
## La halte au bord de la RN2 : un pneu a crevé. Le temps que le chauffeur répare, on peut
## manger au hotely et acheter des bananes (on les offrira aux enfants, au village). Quand
## le chauffeur appelle, on remonte.

## Le temps de changer la roue, en secondes (plus court si l'on a tout fait).
const REPAIR_TIME := 30.0
const REPAIR_TIME_IF_DONE := 3.0
## Les prix, en ariary : un repas au hotely, un régime de bananes.
const HOTELY_PRICE := 3000
const BANANAS_PRICE := 2000

var _ready_to_go := false
var _ate := false
var _bought := false
var _repair_left := REPAIR_TIME
var _repairing := false

@onready var _hotely: Interactable = $Hotely
@onready var _fruit: Interactable = $Fruit
@onready var _board: Interactable = $Board
@onready var _driver: Node2D = $Driver


func _ready() -> void:
	place_title = GameText.PLACE_ROAD
	place_subtitle = GameText.PLACE_ROAD_SUB
	super()
	_hotely.prompt = GameText.HALT_HOTELY_PROMPT
	_fruit.prompt = GameText.HALT_FRUIT_PROMPT
	_board.prompt = GameText.HALT_BOARD_PROMPT
	_hotely.interacted.connect(_on_hotely)
	_fruit.interacted.connect(_on_fruit)
	_board.interacted.connect(_on_board)


func begin() -> void:
	await tell(GameText.tale(&"halt"))
	_repairing = true
	_update_goal()


func _process(delta: float) -> void:
	if not _repairing or _ready_to_go:
		return
	_repair_left -= delta
	if _ate and _bought:
		_repair_left = minf(_repair_left, REPAIR_TIME_IF_DONE)
	if _repair_left <= 0.0:
		_call_passengers()


## Vrai quand le chauffeur a fini (pour les tests).
func is_ready_to_go() -> bool:
	return _ready_to_go


func _call_passengers() -> void:
	_ready_to_go = true
	_update_goal()
	Figure.of(_driver).gesture(&"wave", 2.0)
	for line: Array in GameText.HALT_DRIVER_CALL:
		await say_and_wait(_driver, line[0], line[1])


## « Ton but » : pendant la réparation, le hotely puis les bananes (au choix du joueur) ;
## quand le chauffeur appelle, remonter.
func _update_goal() -> void:
	if not _repairing:
		return
	if _ready_to_go:
		set_goal(GameText.GOAL_HALT_BOARD, _board, GoalMarker.OBJECT)
	elif not _ate:
		set_goal(GameText.GOAL_HALT_REPAIR, _hotely, GoalMarker.OBJECT)
	elif not _bought:
		set_goal(GameText.GOAL_HALT_REPAIR, _fruit, GoalMarker.OBJECT)
	else:
		set_goal(GameText.GOAL_HALT_WAIT, _driver)


func _on_hotely(_player: Player) -> void:
	if not Campaign.spend(HOTELY_PRICE):
		player.think(GameText.NOT_ENOUGH_MONEY_THOUGHT)
		return
	_ate = true
	Sfx.play(&"seeds")
	player.think(GameText.HALT_HOTELY_THOUGHT)
	_hotely.queue_free()
	_update_goal()


func _on_fruit(_player: Player) -> void:
	if not Campaign.spend(BANANAS_PRICE):
		player.think(GameText.NOT_ENOUGH_MONEY_THOUGHT)
		return
	_bought = true
	Sfx.play(&"seeds")
	notify(GameText.HALT_FRUIT_DONE)
	# Les bananes voyagent avec lui : les cousins en profiteront, au village.
	if prologue != null:
		prologue.remember(&"bananas")
	_fruit.queue_free()
	_update_goal()


func _on_board(_player: Player) -> void:
	if not _ready_to_go:
		player.think(GameText.HALT_NOT_READY_THOUGHT)
		return
	set_goal("")
	_board.queue_free()
	player.frozen = true
	var hide_hero := create_tween()
	hide_hero.tween_property(player, "modulate:a", 0.0, 0.5)
	await hide_hero.finished
	finish()
