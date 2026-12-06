class_name Hud
extends CanvasLayer
## L'interface pendant la partie : la barre d'état en haut, les messages au centre, l'aide
## en bas, l'écran du sikidy, le menu d'actes et le carnet.
##
## Un CanvasLayer est dessiné par-dessus le monde et ne bouge pas avec la caméra : c'est
## là qu'on met tout ce qui doit rester fixe à l'écran. Il échappe aussi à la teinte de nuit.

## Durée d'affichage d'un message, en secondes : au moins NOTICE_DURATION, plus le temps de
## lire les longs (NOTICE_READING caractères par seconde), sans dépasser NOTICE_LONGEST.
const NOTICE_DURATION := 4.5
const NOTICE_READING := 22.0
const NOTICE_LONGEST := 9.0
const NOTICE_FADE := 1.0
const NOTICE_FADE_IN := 0.25
## Au plus tant de messages à la fois, l'un sous l'autre : un nouveau message ne chasse plus
## celui qu'on était en train de lire, il se met dessous.
const NOTICE_MAX_LINES := 3
## L'aide des touches, en bas de l'écran, reste le temps de les apprendre (en secondes de jeu),
## puis s'efface en douceur : la touche H les redonne toutes.
const CONTROLS_HELP_TIME := 150.0
const CONTROLS_HELP_FADE := 3.0

## Les icônes qui changent selon l'état (preload charge l'image une fois, au chargement).
const PHASE_ICONS := {
	false: preload("res://art/icons/icon_day.png"),
	true: preload("res://art/icons/icon_night.png"),
}
const SHOES_ICONS := {
	true: preload("res://art/icons/icon_shoes.png"),
	false: preload("res://art/icons/icon_barefoot.png"),
}
## L'icône de chaque objet que le joueur peut porter.
const ITEM_ICONS := {
	&"honey": preload("res://art/icons/icon_honey.png"),
}

@onready var sikidy_panel: SikidyPanel = %SikidyPanel
@onready var act_menu: ActMenu = %ActMenu
@onready var notebook_panel: NotebookPanel = %NotebookPanel
@onready var judgement_panel: JudgementPanel = %JudgementPanel
@onready var verdict_panel: VerdictPanel = %VerdictPanel
@onready var help_panel: HelpPanel = %HelpPanel
@onready var narrator: Narrator = %Narrator
@onready var pause_menu: PauseMenu = %PauseMenu
@onready var dialogue: DialoguePanel = %Dialogue
@onready var family_panel: FamilyPanel = %FamilyPanel
@onready var journal_panel: JournalPanel = %JournalPanel
@onready var _notice: Label = %Notice
@onready var _breath_value: Label = %BreathValue
@onready var _hasina_value: Label = %HasinaValue
@onready var _tody_value: Label = %TodyValue
@onready var _seeds_value: Label = %SeedsValue
@onready var _phase_icon: TextureRect = %PhaseIcon
@onready var _day_value: Label = %DayValue
@onready var _shoes_icon: TextureRect = %ShoesIcon
@onready var _shoes_value: Label = %ShoesValue
@onready var _item_group: Control = %ItemGroup
@onready var _item_icon: TextureRect = %ItemIcon
@onready var _item_value: Label = %ItemValue

@onready var _status_bar: Control = $StatusBar
@onready var _controls_help: Label = $Help
@onready var _goal: Control = %Goal
@onready var _goal_title: Label = %GoalTitle
@onready var _goal_main: Label = %GoalMain
@onready var _goal_notebook: Label = %GoalNotebook
@onready var _goal_next: Label = %GoalNext

var _notice_tween: Tween
## La dernière étape conseillée : quand elle change, on la fait briller un instant.
var _shown_step := -1
## Les messages à l'écran, du plus ancien au plus récent : [texte, instant où il s'efface].
var _notices: Array[Array] = []
## Le temps de jeu écoulé (il s'arrête avec la pause) : les messages et l'aide le suivent.
var _clock := 0.0
var _controls_help_faded := false


func _ready() -> void:
	_goal_title.text = GameText.GOAL_TITLE
	_controls_help.text = GameText.HUD_KEYS
	# Le Conteur prend tout l'écran : la barre d'état, le but et les messages s'effacent.
	narrator.started.connect(_set_cinematic.bind(true))
	narrator.finished.connect(_set_cinematic.bind(false))


## Met la barre d'état à jour à partir d'une photo de l'état du joueur.
func show_status(status: HudStatus) -> void:
	_show_goal(status)
	_breath_value.text = "%d/%d" % [status.breath, status.max_breath]
	# Au dernier souffle, la valeur passe au rouge fady : le danger se voit d'un coup d'œil.
	if status.breath <= 1:
		_breath_value.add_theme_color_override("font_color", Palette.FADY_RED)
	else:
		_breath_value.remove_theme_color_override("font_color")
	_hasina_value.text = str(status.hasina)
	_tody_value.text = "%d · %s" % [status.tody, status.tier_name]
	_seeds_value.text = str(status.seeds)
	_phase_icon.texture = PHASE_ICONS[status.is_night]
	var day_text := GameText.DAY_NUMBER % status.day
	if status.is_sacred_day:
		day_text += GameText.SACRED_DAY_TAG
	_day_value.text = "%s · %s" % [day_text, GameText.PHASE_NIGHT if status.is_night else GameText.PHASE_DAY]
	_shoes_icon.texture = SHOES_ICONS[status.wearing_shoes]
	_shoes_value.text = GameText.SHOES_ON if status.wearing_shoes else GameText.SHOES_OFF
	# Le groupe « objet porté » n'apparaît que quand le joueur porte quelque chose.
	_item_group.visible = not status.carried_item.is_empty()
	if _item_group.visible:
		var icon: Texture2D = ITEM_ICONS.get(status.carried_item)
		_item_icon.texture = icon if icon != null else Offerings.icon(status.carried_item)
		var item_name: String = GameText.ITEM_NAMES.get(status.carried_item,
				GameText.SUBJECTS.get(status.carried_item, String(status.carried_item)))
		# Une majuscule au début seulement (« Riz dans une feuille »).
		_item_value.text = item_name.left(1).to_upper() + item_name.substr(1)


## Affiche un message le temps de le lire, puis le fait disparaître en fondu. Un nouveau
## message se met sous ceux qu'on lit encore (NOTICE_MAX_LINES au plus) : aucun n'est chassé
## avant son heure. Le même message répété reste simplement un peu plus longtemps.
func notify(text: String) -> void:
	var until := _clock + clampf(NOTICE_DURATION + text.length() / NOTICE_READING, NOTICE_DURATION, NOTICE_LONGEST)
	for notice: Array in _notices:
		if notice[0] == text:
			notice[1] = until
			_show_notices()
			return
	_notices.append([text, until])
	while _notices.size() > NOTICE_MAX_LINES:
		_notices.pop_front()
	_show_notices()


func _process(delta: float) -> void:
	_clock += delta
	var live := _notices.filter(func(notice: Array) -> bool: return notice[1] > _clock)
	if live.size() != _notices.size():
		_notices.assign(live)
		if _notices.is_empty():
			_fade_notice_out()
		else:
			_notice.text = _notices_text()
	if not _controls_help_faded and _clock >= CONTROLS_HELP_TIME:
		_controls_help_faded = true
		create_tween().tween_property(_controls_help, "modulate:a", 0.0, CONTROLS_HELP_FADE)


func _notices_text() -> String:
	var lines: PackedStringArray = []
	for notice: Array in _notices:
		lines.append(notice[0])
	return "\n".join(lines)


func _show_notices() -> void:
	_notice.text = _notices_text()
	if _notice_tween != null:
		_notice_tween.kill()
	# Il était effacé : il apparaît en douceur ; il était là : il reste.
	if _notice.modulate.a < 1.0:
		_notice_tween = create_tween()
		_notice_tween.tween_property(_notice, "modulate:a", 1.0, NOTICE_FADE_IN * (1.0 - _notice.modulate.a))


func _fade_notice_out() -> void:
	if _notice_tween != null:
		_notice_tween.kill()
	_notice_tween = create_tween()
	_notice_tween.tween_property(_notice, "modulate:a", 0.0, NOTICE_FADE)


## Le panneau « Ton but » : l'étape en cours de la quête principale ; pendant l'enquête,
## aussi où en est le carnet, et la prochaine étape conseillée. Le joueur ne se demande jamais
## ce qu'il doit faire (et rien ne le presse).
func _show_goal(status: HudStatus) -> void:
	_goal_main.text = status.goal_text
	_goal_notebook.visible = status.investigating
	_goal_next.visible = status.investigating
	if not status.investigating:
		return
	_goal_notebook.text = GameText.GOAL_NOTEBOOK % [status.clues, status.hypotheses, status.known]
	_goal_next.text = GameText.GOAL_NEXT % GameText.NEXT_STEPS[status.next_step]
	if status.next_step != _shown_step:
		# Une nouvelle étape : elle s'allume en crème puis revient à l'ocre.
		if _shown_step != -1:
			_goal_next.modulate = Color(1.6, 1.6, 1.6)
			create_tween().tween_property(_goal_next, "modulate", Color.WHITE, 1.2)
		_shown_step = status.next_step


## Le Conteur parle : on lui laisse l'écran. Il se tait : tout revient.
func _set_cinematic(on: bool) -> void:
	for control: Control in [_status_bar, _controls_help, _goal, _notice]:
		control.visible = not on


## Vrai si un écran du HUD est ouvert (le Conteur ne doit pas lui couper la parole).
func has_open_screen() -> bool:
	for screen: Control in [sikidy_panel, act_menu, notebook_panel, judgement_panel, verdict_panel, help_panel, pause_menu,
			family_panel, journal_panel, dialogue]:
		if screen.visible:
			return true
	return false
