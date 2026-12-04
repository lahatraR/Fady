extends PlaceTableau
## Ivato : récupérer sa valise sur le tapis, changer un peu d'argent (si l'on veut), puis
## sortir. De l'autre côté des barrières, Nenitoa Lalao et Toky attendent.

## Là où le héros s'arrête devant Nenitoa Lalao, à la sortie.
const MEETING_POINT := Vector2(952.0, 414.0)

var _has_bag := false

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


func _on_exchange(_player: Player) -> void:
	Sfx.play(&"seeds")
	notify(GameText.AIRPORT_EXCHANGE_DONE)
	player.think(GameText.AIRPORT_EXCHANGE_THOUGHT)
	_exchange.queue_free()


## Les retrouvailles à la sortie : Nenitoa Lalao fait signe, parle ; Toky aussi.
func _meet_family() -> void:
	player.frozen = true
	await lead_player(MEETING_POINT)
	player.look(Vector2.RIGHT)
	Figure.of(_lalao).gesture(&"wave", 1.6)
	await wait(0.8)
	for line: Array in GameText.AIRPORT_LALAO:
		await say_and_wait(_lalao, line[0], line[1])
	for line: Array in GameText.AIRPORT_TOKY:
		await say_and_wait(_toky, line[0], line[1])
	await think_and_wait(GameText.AIRPORT_HERO_THOUGHT)
	await tell(GameText.tale(&"airport_end"))
	finish()
