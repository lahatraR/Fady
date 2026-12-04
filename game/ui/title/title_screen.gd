class_name TitleScreen
extends Control
## L'écran titre, la porte d'entrée du jeu : les hautes terres au coucher du soleil, la
## famille qui passe sur la route, la musique du conte, et le menu (maquette du lot 7).
##
## FADY est une histoire en chapitres, pas un roguelike :
## - « Continuer » reprend là où le joueur en est (Campaign) : le prologue s'il ne l'a pas
##   fini, sinon le chapitre en cours, avec tout ce qu'il sait ;
## - « Nouvelle partie » recommence l'histoire. S'il y a une progression, on demande d'abord
##   confirmation : elle va être effacée. Puis le prologue raconte le retour du héros, et
##   le premier chapitre commence.
## - « L'histoire » raconte le résumé en cartes illustrées (StoryScreen).

const GAME_SCENE := "res://world/prototype_map.tscn"
const PROLOGUE_SCENE := "res://world/prologue/prologue.tscn"
## Le fondu au noir avant la partie, et l'arrivée de l'écran titre, en secondes.
const START_FADE := 0.8
const ARRIVAL_FADE := 1.2
## La taille de l'image du paysage : l'écran l'agrandit pour couvrir toute la fenêtre.
const STAGE_SIZE := Vector2(1152.0, 648.0)
## Les fenêtres éclairées des maisons : elles vacillent comme une flamme de lampe.
const LIGHTS_ALPHA := 0.8
const LIGHTS_FLICKER := 0.12

@onready var _stage: Node2D = %Stage
@onready var _lights: CanvasItem = %Lights
@onready var _header: Control = %Header
@onready var _tagline: Label = %Tagline
@onready var _menu: Control = %Menu
@onready var _where: Label = %Where
@onready var _continue_button: Button = %ContinueButton
@onready var _new_game_button: Button = %NewGameButton
@onready var _story_button: Button = %StoryButton
@onready var _help_button: Button = %HelpButton
@onready var _quit_button: Button = %QuitButton
@onready var _footer: Label = %Footer
@onready var _confirm: ConfirmDialog = %ConfirmDialog
@onready var _story: StoryScreen = %StoryScreen
@onready var _help: HelpPanel = %HelpPanel
@onready var _curtain: ColorRect = %Curtain

var _time := 0.0


func _ready() -> void:
	_tagline.text = GameText.TAGLINE
	_continue_button.text = GameText.MENU_CONTINUE
	_new_game_button.text = GameText.MENU_NEW_GAME
	_story_button.text = GameText.MENU_STORY
	_help_button.text = GameText.MENU_HELP
	_quit_button.text = GameText.MENU_QUIT
	_footer.text = GameText.MENU_FOOTER
	_continue_button.pressed.connect(_on_continue_pressed)
	_new_game_button.pressed.connect(_on_new_game_pressed)
	_story_button.pressed.connect(_on_story_pressed)
	_help_button.pressed.connect(_on_help_pressed)
	_quit_button.pressed.connect(get_tree().quit)
	_confirm.confirmed.connect(_begin_new_game)
	_confirm.cancelled.connect(_show_menu)
	_story.finished.connect(_on_story_finished)
	_help.closed.connect(_on_help_closed)
	get_viewport().size_changed.connect(_fit_stage)
	_fit_stage()
	Music.play_tale()
	_arrive()


func _process(delta: float) -> void:
	_time += delta
	# Deux ondulations de vitesses différentes : la flamme ne bat pas comme une horloge.
	_lights.modulate.a = LIGHTS_ALPHA + LIGHTS_FLICKER * (sin(_time * 2.3) * 0.7 + sin(_time * 7.1) * 0.3)


## Le paysage couvre toute la fenêtre, centré, sans bande noire : si la fenêtre est plus
## large ou plus haute que l'image, on agrandit un peu et on rogne les bords.
func _fit_stage() -> void:
	var view := get_viewport_rect().size
	var zoom := maxf(view.x / STAGE_SIZE.x, view.y / STAGE_SIZE.y)
	_stage.scale = Vector2.ONE * zoom
	_stage.position = ((view - STAGE_SIZE * zoom) / 2.0).round()


## L'arrivée : le paysage sort du noir, puis le titre descend, puis le menu apparaît.
func _arrive() -> void:
	_curtain.show()
	_curtain.modulate.a = 1.0
	_header.modulate.a = 0.0
	_menu.hide()
	var tween := create_tween()
	tween.tween_property(_curtain, "modulate:a", 0.0, ARRIVAL_FADE)
	tween.tween_callback(_curtain.hide)
	var header_y := _header.position.y
	_header.position.y = header_y - 24.0
	tween.tween_property(_header, "modulate:a", 1.0, 0.5)
	tween.parallel().tween_property(_header, "position:y", header_y, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_show_menu)


func _show_menu() -> void:
	var has_progress: bool = Campaign.has_progress()
	_continue_button.disabled = not has_progress
	_where.text = _where_text() if has_progress else GameText.MENU_NO_SAVE
	_menu.show()
	UiAnim.pop_in(_menu)
	# Le bouton utile a le focus : on peut tout faire au clavier (Entrée).
	if has_progress:
		_continue_button.grab_focus()
	else:
		_new_game_button.grab_focus()


## « Chapitre 1 · La forêt de l'Est », et « terminé » s'il a déjà été réussi ; ou le
## prologue, s'il n'est pas fini.
func _where_text() -> String:
	if not Campaign.prologue_done:
		return GameText.MENU_WHERE_PROLOGUE
	var chapter: Dictionary = Campaign.current()
	var template := GameText.MENU_WHERE_DONE if Campaign.is_completed(Campaign.chapter) else GameText.MENU_WHERE
	return template % [chapter["title"], chapter["name"]]


func _on_continue_pressed() -> void:
	_start_game()


func _on_new_game_pressed() -> void:
	if Campaign.has_progress():
		_menu.hide()
		_confirm.ask(GameText.CONFIRM_NEW_GAME, GameText.CONFIRM_NEW_GAME_YES)
		return
	_begin_new_game()


## Une nouvelle histoire : le profil est effacé (carnet, tody, progression), puis le
## prologue commence (il expliquera les règles à la fin, avant le premier chapitre). Les
## réglages du son, rangés à part (AudioSettings), ne bougent pas.
func _begin_new_game() -> void:
	SaveManager.reset()
	Campaign.new_campaign()
	_start_game()


func _on_story_pressed() -> void:
	_menu.hide()
	_story.play()


func _on_help_pressed() -> void:
	_menu.hide()
	_help.open()


func _on_story_finished() -> void:
	_show_menu()


func _on_help_closed() -> void:
	_show_menu()


## La scène où reprendre : le prologue s'il n'est pas fini, sinon le chapitre en cours.
static func next_scene() -> String:
	return GAME_SCENE if Campaign.prologue_done else PROLOGUE_SCENE


## Fondu au noir, puis le prologue ou le chapitre en cours. Lancé d'ici, comme par un
## joueur : le Conteur racontera. Le conte s'efface tout seul quand le monde lance sa musique.
func _start_game() -> void:
	Campaign.narrated = true
	_menu.hide()
	_curtain.show()
	_curtain.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(_curtain, "modulate:a", 1.0, START_FADE)
	tween.tween_callback(get_tree().change_scene_to_file.bind(next_scene()))
