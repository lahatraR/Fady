class_name InnerVoice
extends Node
## La voix intérieure du héros : ce qu'il ressent en arrivant au village, en entrant dans la
## forêt, quand la nuit tombe, quand il brise un fady, quand le souffle lui manque... Ses
## pensées s'affichent dans une bulle au-dessus de sa tête (Player.think). On ne fait pas
## que diriger ses gestes : on entre dans sa tête.
##
## Chaque pensée n'est dite qu'une fois par partie, sauf le choc d'un fady brisé. Les plus
## importantes passent devant les autres. Quand il reste immobile un moment, un souvenir de
## son grand-père lui revient. Les textes sont dans GameText.THOUGHTS et GameText.MEMORIES.

## L'importance d'une pensée : une pensée moins importante n'interrompt pas celle affichée.
enum Priority { MEMORY, NORMAL, URGENT }

## Délai avant la première pensée, le temps que le monde se dévoile.
const ARRIVAL_DELAY := 2.5
## Après combien de secondes sans bouger un souvenir revient.
const IDLE_MEMORY_AFTER := 14.0

## Le héros. Se branche dans l'Inspecteur.
@export var player: Player
## L'horloge du monde, pour la nuit et les nouveaux jours. Se branche dans l'Inspecteur.
@export var clock: WorldClock

## Les pensées déjà dites dans cette partie.
var _said: Array[StringName] = []
## L'importance de la pensée affichée en ce moment.
var _priority := Priority.MEMORY
var _idle_time := 0.0
var _memories: Array[String] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_memories = GameText.MEMORIES.duplicate()
	_rng.randomize()
	EventBus.player_acted.connect(_on_player_acted)
	EventBus.fady_broken.connect(_on_fady_broken)
	EventBus.clue_found.connect(_on_clue_found)
	EventBus.breath_lost.connect(_on_breath_lost)
	clock.phase_changed.connect(_on_phase_changed)
	get_tree().create_timer(ARRIVAL_DELAY, false).timeout.connect(think_once.bind(&"arrival"))


## Dit une pensée de GameText.THOUGHTS, si elle n'a pas encore été dite dans cette partie.
func think_once(key: StringName, priority: Priority = Priority.NORMAL) -> void:
	if _said.has(key):
		return
	if _think(GameText.THOUGHTS[key], priority):
		_said.append(key)


## Vrai si cette pensée a déjà été dite dans cette partie.
func has_said(key: StringName) -> bool:
	return _said.has(key)


func _process(delta: float) -> void:
	# Un souvenir revient quand il reste immobile, sans écran ouvert, l'esprit libre.
	if player.frozen or player.velocity != Vector2.ZERO or player.is_thinking():
		_idle_time = 0.0
		return
	_idle_time += delta
	if _idle_time >= IDLE_MEMORY_AFTER and not _memories.is_empty():
		_idle_time = 0.0
		_think(_memories.pop_at(_rng.randi_range(0, _memories.size() - 1)), Priority.MEMORY)


## Affiche la pensée, sauf si une pensée plus importante est déjà à l'écran. Renvoie vrai si
## elle a été dite.
func _think(text: String, priority: Priority) -> bool:
	if player.is_thinking() and priority < _priority:
		return false
	_priority = priority
	player.think(text)
	return true


func _on_player_acted(action: PlayerAction) -> void:
	match action.verb:
		PlayerAction.Verb.CROSS:
			if action.target == &"river":
				think_once(&"forest")
		PlayerAction.Verb.ENTER:
			if action.target == &"sacred_wood":
				think_once(&"sacred_wood")
		PlayerAction.Verb.WHISTLE:
			think_once(&"first_whistle")


## Le choc d'une transgression passe devant tout le reste. (Ce signal arrive AVANT celui de
## l'acte qui l'a causé : la pensée de l'acte, moins importante, n'effacera pas celle-ci.)
func _on_fady_broken(_fady: FadyDefinition, _action: PlayerAction, deliberate: bool) -> void:
	var key := &"broken_deliberate" if deliberate else &"broken_ignorant"
	_think(GameText.THOUGHTS[key], Priority.URGENT)


func _on_clue_found(_text: String) -> void:
	think_once(&"first_clue")


func _on_breath_lost(remaining: int) -> void:
	if remaining == 1:
		# En différé : elle remplace le choc du fady brisé, émis dans le même instant.
		think_once.call_deferred(&"last_breath", Priority.URGENT)


func _on_phase_changed(is_night: bool) -> void:
	if is_night:
		think_once(&"night")
	elif clock.day == RunRules.RUN_DAYS:
		think_once(&"last_day")
	elif clock.day > 1 and clock.day < RunRules.RUN_DAYS:
		think_once(&"dawn")
