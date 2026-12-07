extends PlaceTableau
## La gare routière, à l'aube : le jour se lève pendant qu'on y est. Acheter un billet au
## guichet, trouver le taxi-brousse de l'Est (celui qu'on charge), monter. Les rabatteurs
## crient les destinations.

## Le temps que met le jour à se lever, en secondes.
const DAWN := 45.0
## Écart (min, max) entre deux cris de rabatteur, en secondes.
const BARK_INTERVAL := Vector2(3.0, 6.0)
## Où le héros attend devant la portière avant de monter.
const DOOR := Vector2(780.0, 500.0)
## Le prix du billet pour l'Est, en ariary.
const TICKET_PRICE := 25000

var _has_ticket := false
var _bark_left := 2.0
var _rng := RandomNumberGenerator.new()

@onready var _ticket: Interactable = $Ticket
@onready var _board: Interactable = $Board
@onready var _taxi: Vehicle = $Taxi
@onready var _loader: Node2D = $Loader
@onready var _barkers: Array[Node2D] = [$BarkerA, $BarkerB]


func _ready() -> void:
	place_title = GameText.PLACE_BUS_STATION
	place_subtitle = GameText.PLACE_BUS_STATION_SUB
	super()
	_rng.seed = 4
	_ticket.prompt = GameText.STATION_TICKET_PROMPT
	_board.prompt = GameText.STATION_BOARD_PROMPT
	_ticket.interacted.connect(_on_ticket)
	_board.interacted.connect(_on_board)


func begin() -> void:
	backdrop.set_night(false, DAWN)
	await tell(GameText.tale(&"bus_station"))
	_update_goal()


func _process(delta: float) -> void:
	_bark_left -= delta
	if _bark_left > 0.0:
		return
	_bark_left = _rng.randf_range(BARK_INTERVAL.x, BARK_INTERVAL.y)
	var barker := _barkers[_rng.randi_range(0, _barkers.size() - 1)]
	var line: Array = GameText.STATION_BARKERS[_rng.randi_range(0, GameText.STATION_BARKERS.size() - 1)]
	say(barker, line[0], line[1])
	if _rng.randf() < 0.3:
		say(_loader, GameText.STATION_LOADER)


## Vrai une fois le billet acheté (pour les tests).
func has_ticket() -> bool:
	return _has_ticket


## « Ton but » : le billet au guichet, puis le taxi-brousse de l'Est.
func _update_goal() -> void:
	if _has_ticket:
		set_goal(GameText.GOAL_STATION_BOARD, _board, GoalMarker.OBJECT)
	else:
		set_goal(GameText.GOAL_STATION_TICKET, _ticket, GoalMarker.OBJECT)


func _on_ticket(_player: Player) -> void:
	if not Campaign.spend(TICKET_PRICE):
		player.think(GameText.NOT_ENOUGH_MONEY_THOUGHT)
		return
	_has_ticket = true
	Sfx.play(&"seeds")
	if prologue != null:
		prologue.show_ticket(TICKET_PRICE)
	notify(GameText.STATION_TICKET_DONE)
	player.think(GameText.STATION_TICKET_THOUGHT)
	_ticket.queue_free()
	_update_goal()


func _on_board(_player: Player) -> void:
	if not _has_ticket:
		player.think(GameText.STATION_NO_TICKET_THOUGHT)
		return
	set_goal("")
	_board.queue_free()
	set_process(false)
	player.frozen = true
	await lead_player(DOOR)
	# Il monte : on ne le voit plus, il est dans le taxi-brousse.
	var hide_hero := create_tween()
	hide_hero.tween_property(player, "modulate:a", 0.0, 0.5)
	await hide_hero.finished
	await tell(GameText.tale(&"bus_station_end"))
	# Le taxi-brousse part vers la gauche et sort de l'image.
	_taxi.drive(true)
	var leave := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	leave.tween_property(_taxi, "position:x", -260.0, 4.0)
	await leave.finished
	finish()
