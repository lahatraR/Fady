class_name Prologue
extends Node
## Le prologue : le retour du héros, de l'appel en pleine nuit jusqu'au lendemain des
## funérailles. Ensuite commence le chapitre 1.
##
## C'est une suite de tableaux (Tableau) : l'appel, l'avion, Ivato, Tana, la gare routière,
## la carte, la route, l'arrivée au village, la veillée... Le Prologue les joue l'un après
## l'autre, avec un fondu au noir entre deux, et prête à chacun son Conteur et son dialogue
## (avec les visages du lot 1). L'ordre est
## dans l'Inspecteur (« tableaux ») : on peut en ajouter, en retirer, les déplacer.
##
## Échap ouvre le menu pause, d'où l'on peut passer tout le prologue.

const GAME_SCENE := "res://world/prototype_map.tscn"
const TITLE_SCENE := "res://ui/title/title_screen.tscn"
## Durée d'un fondu au noir (ou d'une sortie du noir), en secondes.
const FADE := 0.7
## Combien de temps le carton du lieu reste à l'écran, en secondes.
const PLACE_CARD_TIME := 3.2
## Combien de temps un message reste à l'écran, en secondes.
const NOTICE_TIME := 2.6

## Les tableaux, dans l'ordre de l'histoire.
@export var tableaux: Array[PackedScene] = []
## Le tableau par lequel commencer (pour en essayer un dans l'éditeur sans tout rejouer).
@export var first := 0

## Le tableau en cours, et sa place dans la liste.
var current: Tableau
var index := -1

var _ending := false
## Ce dont le prologue se souvient d'un tableau à l'autre (les bananes achetées sur la route,
## offertes aux enfants au village).
var _memory: Dictionary[StringName, bool] = {}
var _notice_tween: Tween
var _card_tween: Tween

@onready var narrator: Narrator = %Narrator
@onready var dialogue: DialoguePanel = %Dialogue
@onready var _stage: Node2D = %Stage
@onready var _curtain: ColorRect = %Curtain
@onready var _place_card: Control = %PlaceCard
@onready var _place_title: Label = %PlaceTitle
@onready var _place_subtitle: Label = %PlaceSubtitle
@onready var _notice: Label = %Notice
@onready var _pause_menu: PauseMenu = %PauseMenu
@onready var _help_panel: HelpPanel = %HelpPanel
@onready var _family_panel: FamilyPanel = %FamilyPanel
@onready var _ticket: TicketCard = %Ticket
@onready var _ambience: AudioStreamPlayer = %Ambience


func _ready() -> void:
	# Pas de fady pendant le prologue : ceux d'une partie précédente ne comptent plus.
	FadyEngine.end_chapter()
	Music.play_tale()
	_pause_menu.offer_skip(GameText.PROLOGUE_SKIP)
	_pause_menu.skip_requested.connect(_on_skip_requested)
	_pause_menu.help_requested.connect(_help_panel.open)
	_pause_menu.family_requested.connect(_family_panel.open)
	_family_panel.closed.connect(_pause_menu.open)
	_pause_menu.title_screen_requested.connect(_go_to_title_screen)
	_pause_menu.quit_requested.connect(get_tree().quit)
	_help_panel.closed.connect(_on_help_closed)
	_place_card.modulate.a = 0.0
	_notice.modulate.a = 0.0
	_curtain.show()
	_curtain.modulate.a = 1.0
	play_from(first)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") and not _ending and not _has_open_screen():
		# Le menu met le monde en pause : le héros ne bouge plus, les passants non plus.
		_pause_menu.open()
		get_viewport().set_input_as_handled()


## Vrai si un écran est déjà ouvert (le menu, l'aide, l'arbre de la famille).
func _has_open_screen() -> bool:
	return _pause_menu.visible or _help_panel.visible or _family_panel.visible


## Joue les tableaux à partir de celui-ci.
func play_from(at: int) -> void:
	index = at - 1
	_next()


## Un petit message en haut de l'écran.
func notify(text: String) -> void:
	_notice.text = text
	if _notice_tween != null:
		_notice_tween.kill()
	# Le Conteur met le monde en pause quand il parle : les messages, eux, continuent.
	_notice_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_notice_tween.tween_property(_notice, "modulate:a", 1.0, 0.3)
	_notice_tween.tween_interval(NOTICE_TIME)
	_notice_tween.tween_property(_notice, "modulate:a", 0.0, 0.6)


## Montre le billet de taxi-brousse qu'on vient d'acheter (son prix, en ariary).
func show_ticket(price: int) -> void:
	_ticket.present(price)


## Retient quelque chose pour la suite du prologue.
func remember(key: StringName) -> void:
	_memory[key] = true


func remembers(key: StringName) -> bool:
	return _memory.has(key)


## Le message affiché en ce moment (pour les tests).
func notice_text() -> String:
	return _notice.text if _notice.modulate.a > 0.0 else ""


func _next() -> void:
	# Le prologue est passé : ce que le tableau finissait ne mène plus nulle part.
	if _ending:
		return
	index += 1
	if index >= tableaux.size():
		_end()
		return
	var tween := create_tween()
	if current != null:
		tween.tween_property(_curtain, "modulate:a", 1.0, FADE)
	tween.tween_callback(_show_tableau)


func _show_tableau() -> void:
	if current != null:
		current.queue_free()
	current = tableaux[index].instantiate() as Tableau
	current.prologue = self
	current.dialogue = dialogue
	current.finished.connect(_next, CONNECT_ONE_SHOT)
	_stage.add_child(current)
	_play_ambience(current.ambience)
	var tween := create_tween()
	tween.tween_property(_curtain, "modulate:a", 0.0, FADE)
	tween.tween_callback(_on_tableau_shown.bind(current))


func _on_tableau_shown(tableau: Tableau) -> void:
	# Passé pendant le fondu : le tableau ne commence pas.
	if tableau != current or _ending:
		return
	if not tableau.place_title.is_empty():
		_show_place_card(tableau.place_title, tableau.place_subtitle)
	tableau.begin()


func _show_place_card(title: String, subtitle: String) -> void:
	_place_title.text = title
	_place_subtitle.text = subtitle
	_place_subtitle.visible = not subtitle.is_empty()
	if _card_tween != null:
		_card_tween.kill()
	_card_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_card_tween.tween_property(_place_card, "modulate:a", 1.0, 0.6)
	_card_tween.tween_interval(PLACE_CARD_TIME)
	_card_tween.tween_property(_place_card, "modulate:a", 0.0, 0.8)


## Le fond sonore du tableau : il remplace celui d'avant, en fondu.
func _play_ambience(stream: AudioStream) -> void:
	if stream == _ambience.stream and _ambience.playing:
		return
	_ambience.stop()
	_ambience.stream = stream
	if stream == null:
		return
	_ambience.volume_db = -40.0
	_ambience.play()
	create_tween().tween_property(_ambience, "volume_db", -8.0, 2.0)


## Fin du prologue : le chapitre 1 commence, après l'aide « Comment jouer ».
func _end() -> void:
	if _ending:
		return
	_ending = true
	Campaign.finish_prologue()
	# Passé en plein récit : le Conteur se tait (sans quoi il parlerait par-dessus l'aide).
	narrator.hush()
	dialogue.close()
	get_tree().paused = false
	var tween := create_tween()
	tween.tween_property(_curtain, "modulate:a", 1.0, FADE)
	tween.tween_callback(_help_panel.open.bind(GameText.HELP_START))


func _on_help_closed() -> void:
	if _ending:
		get_tree().change_scene_to_file(GAME_SCENE)
		return
	# Ouverte depuis le menu pause : on y retourne.
	_pause_menu.open()


func _on_skip_requested() -> void:
	get_tree().paused = false
	if current != null:
		current.process_mode = Node.PROCESS_MODE_DISABLED
	_end()


func _go_to_title_screen() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)
