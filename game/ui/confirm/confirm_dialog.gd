class_name ConfirmDialog
extends Control
## Une question avant un geste qu'on ne peut pas défaire : effacer sa progression, quitter
## un chapitre en cours. Deux boutons : oui (le geste) et non (Annuler, ou Échap).
##
## Le fond assombrit l'écran derrière et arrête les clics : on ne peut rien faire d'autre
## avant d'avoir répondu.

signal confirmed
signal cancelled

@onready var _message: Label = %Message
@onready var _yes_button: Button = %YesButton
@onready var _no_button: Button = %NoButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_yes_button.pressed.connect(_answer.bind(true))
	_no_button.pressed.connect(_answer.bind(false))
	hide()


## Pose la question. Le bouton « non » a le focus : Entrée par mégarde n'efface rien.
func ask(message: String, yes_text: String, no_text: String = GameText.CONFIRM_CANCEL) -> void:
	_message.text = message
	_yes_button.text = yes_text
	_no_button.text = no_text
	show()
	UiAnim.pop_in(%Panel)
	Sfx.play(&"ui_open")
	_no_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		# D'abord : fermer peut faire quitter la scène (voir HelpPanel).
		get_viewport().set_input_as_handled()
		_answer(false)


func _answer(yes: bool) -> void:
	hide()
	Sfx.play(&"ui_click" if yes else &"ui_close")
	if yes:
		confirmed.emit()
	else:
		cancelled.emit()
