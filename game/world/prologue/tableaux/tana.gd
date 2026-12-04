extends PlaceTableau
## Antananarivo : traverser la rue en pente (prudemment : les voitures s'arrêtent, mais
## elles klaxonnent dans la vraie vie) et descendre les escaliers jusqu'au marché, avec
## Nenitoa Lalao et Toky. Puis le soir tombe : la soirée chez Nenitoa Lalao est racontée.

## Durée de la tombée du soir, en secondes.
const DUSK := 3.0

@onready var _exit: ExitZone = $Exit
@onready var _lalao: Node2D = $Lalao
@onready var _toky: Node2D = $Toky


func _ready() -> void:
	place_title = GameText.PLACE_TANA
	place_subtitle = GameText.PLACE_TANA_SUB
	super()
	_exit.hint = GameText.TANA_EXIT
	_exit.reached.connect(_at_market, CONNECT_ONE_SHOT)


func begin() -> void:
	await tell(GameText.tale(&"tana"))
	say(_lalao, GameText.TANA_LALAO_STREET)


func _at_market() -> void:
	player.frozen = true
	player.look(_lalao.global_position - player.global_position)
	await wait(0.6)
	for line: Array in GameText.TANA_LALAO_MARKET:
		await say_and_wait(_lalao, line[0], line[1])
	backdrop.set_night(true, DUSK)
	await wait(DUSK)
	await tell(GameText.tale(&"tana_evening"))
	finish()
