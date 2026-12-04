class_name Talker
extends Node2D
## Donne la parole à un habitant : il salue le héros qui s'approche, lui dit au revoir quand
## il s'éloigne, murmure pour lui-même quand le héros est dans les parages, et s'écrie quand un
## fady est brisé sous ses yeux. Si le tody de la forêt est haut, il se méfie au lieu de
## saluer (GDD, section 10 : le monde se souvient de ce que tu fais).
##
## Se place dans un personnage qui a une zone de portée (un Interactable) : c'est elle qui dit
## quand le héros est tout près. La position de ce nœud est la pointe de la bulle : on la
## règle au-dessus de la tête, dans l'éditeur. Les répliques sont dans GameText.VOICES ;
## il les murmure en petites syllabes chantées (Babble) pendant que la bulle s'affiche.

## Émis à chaque réplique : la situation (« greet », « shocked »...) et le texte.
signal spoke(situation: String, text: String)

const BUBBLE_SCENE := preload("res://world/life/speech_bubble.tscn")
## Jusqu'où (pixels) un habitant voit ce que fait le héros.
const SIGHT := 320.0
## À partir de ce palier de tody, les habitants se méfient du héros.
const WARY_FROM := TodyRules.Tier.ANCESTORS_GAZE

## Qui parle : une entrée de GameText.VOICES (&"elder", &"villager"...).
@export var voice: StringName
## Après un salut, combien de secondes avant de saluer de nouveau.
@export var greet_cooldown := 30.0
## Écart (min, max) entre deux murmures, en secondes, quand le héros est dans les parages.
@export var chatter_interval := Vector2(14.0, 28.0)
## Les notes de sa voix, parmi Babble.NOTES (de la plus grave à la plus aiguë) : un ancien
## parle grave, un jeune plus aigu.
@export var voice_notes := Vector2i(1, 2)

var _bubble: SpeechBubble
var _babble: Babble
var _rng := RandomNumberGenerator.new()
## Le temps écoulé depuis l'arrivée de l'habitant, en secondes.
var _time := 0.0
var _last_greeting := -INF
## Vrai entre le salut et le départ du héros (on lui dira alors au revoir).
var _greeted := false
var _player_near := false
var _chatter_left := 0.0
## La dernière réplique, pour ne pas dire deux fois de suite la même.
var _last_line: Array = []

## Son corps animé, s'il en a un : il parle avec les mains pendant que sa bulle est affichée.
@onready var _figure: Figure = Figure.of(get_parent())


func _ready() -> void:
	assert(GameText.VOICES.has(voice), "Voix inconnue : « %s » (voir GameText.VOICES)" % voice)
	_bubble = BUBBLE_SCENE.instantiate()
	add_child(_bubble)
	# Sa voix part de sa bouche : on l'entend à gauche ou à droite, tant qu'on le voit.
	_babble = Babble.new()
	_babble.name = "Babble"
	_babble.notes = voice_notes
	_babble.max_distance = SIGHT * 1.5
	add_child(_babble)
	var area := get_parent() as Area2D
	assert(area != null, "Un Talker se place dans un personnage qui a une zone de portée")
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)
	EventBus.fady_broken.connect(_on_fady_broken)
	# Une graine par habitant : chacun a son rythme, et une partie se rejoue à l'identique.
	_rng.seed = hash(String(get_path()))
	_chatter_left = _rng.randf_range(chatter_interval.x, chatter_interval.y)


## Vrai tant que l'habitant a une bulle affichée.
func is_speaking() -> bool:
	return _bubble.is_speaking()


## Ce qu'il dit en ce moment.
func current_text() -> String:
	return _bubble.current_text()


func _process(delta: float) -> void:
	_time += delta
	# Il murmure pour lui-même quand le héros passe non loin, sans être venu lui parler.
	if _player_near or _bubble.is_speaking() or not _player_in_sight():
		return
	_chatter_left -= delta
	if _chatter_left <= 0.0:
		_chatter_left = _rng.randf_range(chatter_interval.x, chatter_interval.y)
		_say("chatter")


func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	_player_near = true
	if _time - _last_greeting < greet_cooldown:
		return
	_last_greeting = _time
	_greeted = true
	_say("wary" if _is_wary(body as Player) else "greet")


func _on_body_exited(body: Node2D) -> void:
	if not body is Player:
		return
	_player_near = false
	if _greeted:
		_greeted = false
		_say("farewell")


## Un fady brisé sous ses yeux : il ne peut pas se taire.
func _on_fady_broken(_fady: FadyDefinition, _action: PlayerAction, _deliberate: bool) -> void:
	if _player_in_sight():
		_say("shocked")


func _say(situation: String) -> void:
	var lines: Array = GameText.VOICES[voice][situation]
	var line: Array = lines[_rng.randi_range(0, lines.size() - 1)]
	if line == _last_line and lines.size() > 1:
		line = lines[(lines.find(line) + 1) % lines.size()]
	_last_line = line
	var text: String = line[0]
	var gloss: String = line[1] if line.size() > 1 else ""
	_bubble.say(text, gloss)
	_babble.speak(text)
	# Il parle avec les mains, sauf s'il fait déjà un geste (il salue de la main en disant
	# bonjour : on garde le salut).
	if _figure != null and not _figure.is_gesturing():
		_figure.gesture(&"talk", SpeechBubble.reading_time(text + gloss))
	spoke.emit(situation, text)


func _is_wary(player: Player) -> bool:
	var tier: TodyRules.Tier = TodyManager.tier_of(player.location)
	return tier >= WARY_FROM


func _player_in_sight() -> bool:
	var player := get_tree().get_first_node_in_group(Player.GROUP) as Node2D
	return player != null and player.global_position.distance_to(global_position) <= SIGHT
