class_name ActMenu
extends PanelContainer
## Le menu des choix quand le joueur interagit avec un objet du monde (touche E).
##
## Les boutons sont créés en code, un par choix : le même menu sert pour tous les objets,
## quel que soit leur nombre de choix. Le menu ne fait rien lui-même : il dit quel choix
## a été fait (option_chosen), et c'est la carte qui l'applique.

## Le joueur a choisi ce choix. Émis AVANT closed.
signal option_chosen(option: ActOption)
## Le menu vient de se fermer (choix fait ou annulé).
signal closed

@onready var _title: Label = %Title
@onready var _portrait: Control = %Portrait
@onready var _face: TextureRect = %Face
@onready var _portrait_name: Label = %Name
@onready var _options_box: VBoxContainer = %Options
@onready var _cancel_button: Button = %CancelButton


func _ready() -> void:
	_cancel_button.pressed.connect(close)
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		# D'abord : fermer peut faire quitter la scène (voir HelpPanel).
		get_viewport().set_input_as_handled()
		close()


## portrait : le visage de la personne à qui l'on parle (rien pour un objet ou un lieu).
func open(title: String, options: Array[ActOption], portrait: Texture2D = null) -> void:
	_title.text = title
	# Avec un visage, le nom passe sous le portrait, sur sa plaque (comme dans un dialogue).
	_title.visible = portrait == null
	_portrait.visible = portrait != null
	_face.texture = portrait
	_portrait_name.text = title
	# On retire les boutons du menu précédent. remove_child les enlève tout de suite de la
	# mise en page ; queue_free les détruit proprement à la fin de l'image en cours.
	for old_button: Node in _options_box.get_children():
		_options_box.remove_child(old_button)
		old_button.queue_free()
	for option: ActOption in options:
		var button := Button.new()
		button.text = option.label
		button.custom_minimum_size = Vector2(320, 36)
		# bind() ajoute un argument à l'appel : le bouton dira QUEL choix a été cliqué.
		button.pressed.connect(_on_option_pressed.bind(option))
		_options_box.add_child(button)
	show()
	UiAnim.pop_in(self)
	Sfx.play(&"ui_open")
	var first_focus: Button = _cancel_button if options.is_empty() else _options_box.get_child(0)
	first_focus.grab_focus()


func close() -> void:
	hide()
	closed.emit()


func _on_option_pressed(option: ActOption) -> void:
	hide()
	option_chosen.emit(option)
	closed.emit()
