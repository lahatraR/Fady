class_name Interactable
extends Area2D
## Quelque chose avec quoi le joueur peut interagir (touche E) quand il est à portée.
##
## L'objet ne sait pas ce que l'interaction déclenche : il émet le signal « interacted », et
## c'est la scène qui l'utilise qui décide (ouvrir le sikidy, parler, ramasser...).

## Le joueur a appuyé sur E à portée de cet objet.
signal interacted(player: Player)

## Texte affiché quand le joueur est à portée.
@export var prompt := "E : interagir"
## Le Label qui affiche ce texte (facultatif). Se branche dans l'Inspecteur.
@export var prompt_label: Label


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	if prompt_label != null:
		prompt_label.text = prompt
		prompt_label.hide()


func interact(player: Player) -> void:
	interacted.emit(player)


func _on_body_entered(body: Node2D) -> void:
	var player := body as Player
	if player == null:
		return
	player.set_interactable(self)
	if prompt_label != null:
		prompt_label.show()


func _on_body_exited(body: Node2D) -> void:
	var player := body as Player
	if player == null:
		return
	player.clear_interactable(self)
	if prompt_label != null:
		prompt_label.hide()
