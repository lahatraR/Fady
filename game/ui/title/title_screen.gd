class_name TitleScreen
extends Control
## L'écran titre, la porte d'entrée du jeu : une nuit de forêt, les lucioles, la musique du
## conte, et le menu (Jouer, L'histoire, Comment jouer, Quitter).
##
## La toute première fois, « Jouer » raconte d'abord l'histoire, puis explique comment jouer,
## avant de lancer la partie : un joueur qui découvre le jeu sait ce qu'il va faire. Ensuite,
## « Jouer » lance directement la partie ; l'histoire et l'aide restent dans le menu.

const GAME_SCENE := "res://world/prototype_map.tscn"
## Section de la sauvegarde où l'écran titre retient que l'histoire a déjà été vue.
const SAVE_SECTION := "intro"
## Le fondu au noir avant la partie, en secondes.
const START_FADE := 0.8

@onready var _menu: Control = %Menu
@onready var _title: Label = %Title
@onready var _tagline: Label = %Tagline
@onready var _play_button: Button = %PlayButton
@onready var _story_button: Button = %StoryButton
@onready var _help_button: Button = %HelpButton
@onready var _quit_button: Button = %QuitButton
@onready var _story: StoryScreen = %StoryScreen
@onready var _help: HelpPanel = %HelpPanel
@onready var _curtain: ColorRect = %Curtain

## Vrai pendant le parcours de la première partie : histoire, puis aide, puis la partie.
var _first_run := false


func _ready() -> void:
	_title.text = GameText.TITLE
	_tagline.text = GameText.TAGLINE
	_play_button.text = GameText.MENU_PLAY
	_story_button.text = GameText.MENU_STORY
	_help_button.text = GameText.MENU_HELP
	_quit_button.text = GameText.MENU_QUIT
	_play_button.pressed.connect(_on_play_pressed)
	_story_button.pressed.connect(_on_story_pressed)
	_help_button.pressed.connect(_on_help_pressed)
	_quit_button.pressed.connect(get_tree().quit)
	_story.finished.connect(_on_story_finished)
	_help.closed.connect(_on_help_closed)
	_curtain.hide()
	Music.play_tale()
	_show_menu()


## Vrai si le joueur a déjà vu l'histoire (et l'aide) avant une partie.
func intro_seen() -> bool:
	var data: Dictionary = SaveManager.get_section(SAVE_SECTION)
	return data.get("seen", false) == true


func _on_play_pressed() -> void:
	if intro_seen():
		_start_game()
		return
	_first_run = true
	_menu.hide()
	_story.play()


func _on_story_pressed() -> void:
	_first_run = false
	_menu.hide()
	_story.play()


func _on_help_pressed() -> void:
	_first_run = false
	_menu.hide()
	_help.open()


func _on_story_finished() -> void:
	if _first_run:
		_help.open(GameText.HELP_START)
	else:
		_show_menu()


func _on_help_closed() -> void:
	if _first_run:
		SaveManager.set_section(SAVE_SECTION, {"seen": true})
		_start_game()
	else:
		_show_menu()


func _show_menu() -> void:
	_menu.show()
	UiAnim.pop_in(_menu)
	_play_button.grab_focus()


## Fondu au noir, puis la partie. Le conte s'efface tout seul quand le monde lance sa musique.
func _start_game() -> void:
	_menu.hide()
	_curtain.show()
	_curtain.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(_curtain, "modulate:a", 1.0, START_FADE)
	tween.tween_callback(get_tree().change_scene_to_file.bind(GAME_SCENE))
