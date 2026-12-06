class_name PauseMenu
extends Control
## Le menu pause (Échap), d'après la maquette du lot 7 : à gauche les choix (reprendre,
## l'aide, le carnet, le journal, la famille, revenir à l'écran titre, quitter), à droite
## les réglages du son.
##
## Le menu ne décide pas de ce que font ses boutons : il l'annonce (signaux), et la carte
## agit (ouvrir le carnet, changer de scène...). Les sons, eux, se règlent ici directement
## dans AudioSettings : un curseur bougé s'entend tout de suite, même en pause, puisque la
## musique continue de jouer.

## Le joueur reprend la partie.
signal closed
signal help_requested
signal notebook_requested
signal journal_requested
signal family_requested
## Le joueur passe le reste du prologue (le bouton n'existe que pendant le prologue).
signal skip_requested
## Le joueur a confirmé qu'il quitte le chapitre : vers l'écran titre, ou hors du jeu.
signal title_screen_requested
signal quit_requested

## L'icône de chaque famille de sons, normale et coupée.
const SOUND_ICONS := {
	&"Music": ["res://ui/fady/icons/icon_music.png", "res://ui/fady/icons/icon_music_disabled.png"],
	&"Ambience": ["res://ui/fady/icons/icon_ambiance.png", "res://ui/fady/icons/icon_ambiance_disabled.png"],
	&"Sfx": ["res://ui/fady/icons/icon_sfx.png", "res://ui/fady/icons/icon_sfx_disabled.png"],
	&"Voice": ["res://ui/fady/icons/icon_voice.png", "res://ui/fady/icons/icon_voice_disabled.png"],
}
## Le pas des curseurs de volume, en pourcentage.
const VOLUME_STEP := 5.0

## La ligne de réglage de chaque famille, par bus : icône, curseur, pourcentage, case.
var _rows: Dictionary[StringName, SoundRow] = {}
## Ce que le joueur veut faire quand il a cliqué « Retour au titre » ou « Quitter » (en
## attendant sa confirmation).
var _leaving_to_title := true

@onready var _menu_panel: Control = %MenuPanel
@onready var _resume_button: Button = %ResumeButton
@onready var _sound_button: Button = %SoundButton
@onready var _help_button: Button = %HelpButton
@onready var _notebook_button: Button = %NotebookButton
@onready var _journal_button: Button = %JournalButton
@onready var _family_button: Button = %FamilyButton
@onready var _skip_button: Button = %SkipButton
@onready var _title_button: Button = %TitleButton
@onready var _quit_button: Button = %QuitButton
@onready var _sound_rows: GridContainer = %SoundRows
@onready var _muted_note: Label = %MutedNote
@onready var _confirm: ConfirmDialog = %ConfirmDialog


func _ready() -> void:
	# Le menu vit pendant la pause qu'il a demandée.
	process_mode = Node.PROCESS_MODE_ALWAYS
	%PauseTitle.text = GameText.PAUSE_TITLE
	%SoundTitle.text = GameText.SOUND_TITLE
	_resume_button.text = GameText.PAUSE_RESUME
	_sound_button.text = GameText.PAUSE_SOUND
	_help_button.text = GameText.PAUSE_HELP
	_notebook_button.text = GameText.PAUSE_NOTEBOOK
	_journal_button.text = GameText.PAUSE_JOURNAL
	_family_button.text = GameText.PAUSE_FAMILY
	_title_button.text = GameText.PAUSE_TITLE_SCREEN
	_quit_button.text = GameText.PAUSE_QUIT
	_resume_button.pressed.connect(close)
	_sound_button.pressed.connect(_focus_sounds)
	_help_button.pressed.connect(_request.bind(help_requested))
	_notebook_button.pressed.connect(_request.bind(notebook_requested))
	_journal_button.pressed.connect(_request.bind(journal_requested))
	_family_button.pressed.connect(_request.bind(family_requested))
	_skip_button.pressed.connect(_request.bind(skip_requested))
	_title_button.pressed.connect(_ask_leave.bind(true))
	_quit_button.pressed.connect(_ask_leave.bind(false))
	_confirm.confirmed.connect(_on_leave_confirmed)
	_confirm.cancelled.connect(_title_button.grab_focus)
	for bus: StringName in AudioSettings.BUSES:
		_add_sound_row(bus)
	AudioSettings.changed.connect(_refresh_sound)
	hide()


## Ouvre le menu et met le monde en pause.
func open() -> void:
	get_tree().paused = true
	for bus: StringName in _rows:
		_refresh_sound(bus)
	show()
	UiAnim.pop_in(_menu_panel)
	Sfx.play(&"ui_open")
	_resume_button.grab_focus()


## Pendant le prologue : pas encore de carnet ni de journal, mais on peut passer l'histoire
## (text : le libellé du bouton).
func offer_skip(text: String) -> void:
	_skip_button.text = text
	_skip_button.show()
	_notebook_button.hide()
	_journal_button.hide()


## Referme le menu : le monde reprend.
func close() -> void:
	hide()
	get_tree().paused = false
	Sfx.play(&"ui_close")
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and not _confirm.visible and event.is_action_pressed(&"ui_cancel"):
		# D'abord : fermer peut faire quitter la scène (voir HelpPanel).
		get_viewport().set_input_as_handled()
		close()


## Un bouton qui mène ailleurs (l'aide, le carnet, le journal, la famille) : le menu se cache et laisse la carte
## ouvrir l'écran demandé. La pause, elle, est gérée par la carte.
func _request(request: Signal) -> void:
	hide()
	request.emit()


func _ask_leave(to_title: bool) -> void:
	_leaving_to_title = to_title
	_confirm.ask(GameText.CONFIRM_LEAVE, GameText.CONFIRM_LEAVE_TITLE if to_title else GameText.CONFIRM_LEAVE_QUIT)


func _on_leave_confirmed() -> void:
	hide()
	if _leaving_to_title:
		title_screen_requested.emit()
	else:
		quit_requested.emit()


## « Sons » : le focus passe au premier curseur, pour régler au clavier (flèches).
func _focus_sounds() -> void:
	_rows[AudioSettings.BUSES[0]].slider.grab_focus()


func _add_sound_row(bus: StringName) -> void:
	var row := SoundRow.new()
	row.icon = TextureRect.new()
	row.icon.texture = load(SOUND_ICONS[bus][0])
	row.icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	row.icon.custom_minimum_size = Vector2(28, 28)
	var label := Label.new()
	label.text = GameText.SOUND_NAMES[bus]
	label.custom_minimum_size = Vector2(130, 0)
	row.slider = HSlider.new()
	row.slider.min_value = 0.0
	row.slider.max_value = 100.0
	row.slider.step = VOLUME_STEP
	row.slider.custom_minimum_size = Vector2(240, 28)
	row.slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.percent = Label.new()
	row.percent.custom_minimum_size = Vector2(64, 0)
	row.percent.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.percent.add_theme_color_override("font_color", Palette.OCHRE)
	var mute_box := VBoxContainer.new()
	mute_box.add_theme_constant_override("separation", 0)
	var mute_label := Label.new()
	mute_label.text = GameText.SOUND_MUTE
	mute_label.add_theme_font_size_override("font_size", 14)
	mute_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.mute = CheckBox.new()
	row.mute.theme_type_variation = &"MuteBox"
	row.mute.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mute_box.add_child(mute_label)
	mute_box.add_child(row.mute)
	for cell: Control in [row.icon, label, row.slider, row.percent, mute_box]:
		_sound_rows.add_child(cell)
	# value_changed : le volume suit le curseur pendant qu'on le glisse (on entend le
	# changement tout de suite). toggled : la case « couper ».
	row.slider.value_changed.connect(func(value: float) -> void: AudioSettings.set_volume(bus, value / 100.0))
	row.mute.toggled.connect(func(muted: bool) -> void: AudioSettings.set_muted(bus, muted))
	_rows[bus] = row


## Une famille de sons a changé (ici ou ailleurs) : sa ligne suit, sans relancer de signal.
func _refresh_sound(bus: StringName) -> void:
	var row: SoundRow = _rows.get(bus)
	if row == null:
		return
	var muted: bool = AudioSettings.is_muted(bus)
	row.slider.set_value_no_signal(roundf(AudioSettings.volume(bus) * 100.0))
	row.mute.set_pressed_no_signal(muted)
	row.percent.text = GameText.SOUND_PERCENT % roundi(row.slider.value)
	row.icon.texture = load(SOUND_ICONS[bus][1 if muted else 0])
	var muted_names: PackedStringArray = []
	for other: StringName in AudioSettings.BUSES:
		if AudioSettings.is_muted(other):
			muted_names.append(GameText.SOUND_MUTED[other])
	_muted_note.text = "   ".join(muted_names)


## Une ligne de réglage du son.
class SoundRow:
	var icon: TextureRect
	var slider: HSlider
	var percent: Label
	var mute: CheckBox
