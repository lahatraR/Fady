extends PlaceTableau
## La veillée : la nuit, dans la cour. On chante, on sert le café, on veille Dadabe. L'Ancien
## prend la parole (le kabary) : il faut l'écouter avant d'aller se reposer jusqu'à l'aube.

var _heard := false

@onready var _elder: Node2D = $Elder
@onready var _kabary: Interactable = $Elder/Listen
@onready var _coffee: Interactable = $Coffee
@onready var _rest: ExitZone = $Rest


func _ready() -> void:
	place_title = GameText.PLACE_VIGIL
	place_subtitle = GameText.PLACE_VIGIL_SUB
	super()
	_kabary.prompt = GameText.VIGIL_KABARY_PROMPT
	_coffee.prompt = GameText.VIGIL_COFFEE_PROMPT
	_rest.hint = GameText.VIGIL_REST
	_rest.open = false
	_kabary.interacted.connect(_listen.unbind(1))
	_coffee.interacted.connect(_drink.unbind(1))
	_rest.refused.connect(player.think.bind(GameText.VIGIL_NOT_YET_THOUGHT))
	_rest.reached.connect(_until_dawn, CONNECT_ONE_SHOT)


func begin() -> void:
	await tell(GameText.tale(&"vigil"))
	notify(GameText.VIGIL_SONG)


## Vrai une fois le kabary écouté (pour les tests).
func has_heard() -> bool:
	return _heard


func _listen() -> void:
	_kabary.queue_free()
	player.frozen = true
	player.look(_elder.global_position - player.global_position)
	find_relatives(["great_uncle"])
	await converse(GameText.VIGIL_KABARY)
	end_conversation()
	_heard = true
	_rest.open = true
	player.frozen = false


func _drink() -> void:
	_coffee.queue_free()
	Sfx.play(&"item_take")
	player.think(GameText.VIGIL_COFFEE_THOUGHT)


func _until_dawn() -> void:
	player.frozen = true
	backdrop.set_night(false, 4.0)
	await wait(4.0)
	await tell(GameText.tale(&"vigil_end"))
	finish()
