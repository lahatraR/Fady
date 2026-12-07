extends PlaceTableau
## Ivato : récupérer sa valise sur le tapis, changer un peu d'argent (si l'on veut), puis
## sortir. De l'autre côté des barrières, Nenitoa Lalao et Toky attendent.

## Là où le héros s'arrête devant Nenitoa Lalao, à la sortie.
const MEETING_POINT := Vector2(952.0, 414.0)
## Ce que rapporte le bureau de change, ou ce que Toky avance si l'on n'y est pas passé, en
## ariary : de quoi payer le billet de taxi-brousse (25 000), le hotely et les bananes.
const EXCHANGE := 60000
const ADVANCE := 40000

var _has_bag := false
var _exchanged := false

@onready var _bag: Interactable = $Bag
@onready var _exchange: Interactable = $Exchange
@onready var _exit: ExitZone = $Exit
@onready var _lalao: Villager = $Lalao
@onready var _toky: Villager = $Toky


func _ready() -> void:
	place_title = GameText.PLACE_AIRPORT
	place_subtitle = GameText.PLACE_AIRPORT_SUB
	super()
	# Le héros a posé le pied sur l'île : Analamanga, la région de la capitale, est découverte.
	Campaign.discover_region("analamanga")
	_bag.prompt = GameText.AIRPORT_BAG_PROMPT
	_exchange.prompt = GameText.AIRPORT_EXCHANGE_PROMPT
	_exit.hint = GameText.AIRPORT_EXIT
	_exit.open = false
	_bag.interacted.connect(_on_bag_taken)
	_exchange.interacted.connect(_on_exchange)
	_exit.refused.connect(player.think.bind(GameText.AIRPORT_NO_BAG_THOUGHT))
	_exit.reached.connect(_meet_family, CONNECT_ONE_SHOT)


func begin() -> void:
	await tell(GameText.tale(&"airport"))
	_update_goal()


## Vrai une fois la valise récupérée (pour les tests).
func has_bag() -> bool:
	return _has_bag


func _on_bag_taken(_player: Player) -> void:
	_has_bag = true
	Sfx.play(&"item_take")
	notify(GameText.AIRPORT_BAG_TAKEN)
	player.think(GameText.AIRPORT_BAG_THOUGHT)
	_bag.queue_free()
	_exit.open = true
	_update_goal()


func _on_exchange(_player: Player) -> void:
	_exchanged = true
	Sfx.play(&"seeds")
	Campaign.earn(EXCHANGE)
	notify(GameText.AIRPORT_EXCHANGE_DONE)
	player.think(GameText.AIRPORT_EXCHANGE_THOUGHT)
	_exchange.queue_free()


## « Ton but » : la valise, puis la sortie (le bureau de change reste au choix du joueur).
func _update_goal() -> void:
	if _has_bag:
		set_goal(GameText.GOAL_AIRPORT_EXIT, _exit, GoalMarker.EXIT)
	else:
		set_goal(GameText.GOAL_AIRPORT_BAG, _bag, GoalMarker.OBJECT)


## Les retrouvailles à la sortie : Nenitoa Lalao fait signe, parle (on lui répond) ; Toky
## aussi, et il avance de l'argent si l'on n'en a pas changé.
func _meet_family() -> void:
	set_goal("")
	player.frozen = true
	await lead_player(MEETING_POINT)
	player.look(Vector2.RIGHT)
	Figure.of(_lalao).gesture(&"wave", 1.6)
	await wait(0.8)
	find_relatives(["aunt_lalao", "cousin_toky"])
	await converse(GameText.AIRPORT_TALK, GameText.AIRPORT_ANSWERS)
	await converse(GameText.AIRPORT_TOKY_TALK)
	if not _exchanged:
		await converse([GameText.AIRPORT_TOKY_ADVANCE])
		Campaign.earn(ADVANCE)
	end_conversation()
	await think_and_wait(GameText.AIRPORT_HERO_THOUGHT)
	await tell(GameText.tale(&"airport_end"))
	finish()
