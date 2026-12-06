class_name Interactable
extends Area2D
## Quelque chose avec quoi le joueur peut interagir (touche E) quand il est à portée.
##
## L'objet ne sait pas ce que l'interaction déclenche : il émet le signal « interacted », et
## c'est la scène qui l'utilise qui décide (ouvrir le sikidy, proposer des actes...).
##
## Son nom et le message « E » n'apparaissent que quand le héros l'a choisi : à portée, et le
## plus proche de ce qu'il regarde (voir Player._choose_interactable). Plusieurs objets à
## portée, un seul message : le monde reste lisible, et ce sont les dessins qui parlent.

## Le joueur a appuyé sur E à portée de cet objet.
signal interacted(player: Player)

## Les textes passent devant tout le reste du monde. Le monde est trié par profondeur : sans
## ça, le joueur, qui se tient juste devant l'objet, cacherait le « E : ... ».
const LABEL_Z_INDEX := 10

## Texte affiché quand le joueur est à portée. Peut changer en cours de partie : le
## message suit. « E : ... » : la touche est dessinée devant l'action (voir KeyHint).
@export var prompt := "E : interagir":
	set(value):
		prompt = value
		if prompt_label != null and prompt_label.is_inside_tree():
			KeyHint.show_on(prompt_label, value)
## Le Label qui affiche ce texte (facultatif). Se branche dans l'Inspecteur.
@export var prompt_label: Label
## Le Label du nom de l'objet (facultatif), visible lui aussi seulement à portée.
@export var name_label: Label

## Le joueur actuellement à portée, ou null.
var _player_in_range: Player
## Vrai quand le héros l'a choisi (la touche E agira sur lui) : son message s'affiche.
var focused := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	if prompt_label != null:
		KeyHint.show_on(prompt_label, prompt)
	for label: Label in [prompt_label, name_label]:
		if label != null:
			label.z_index = LABEL_Z_INDEX
	_show_labels(false)


## Appelé quand le nœud quitte l'arbre (objet supprimé, scène fermée...). Si le joueur était
## à portée, on le prévient : sinon il garderait une référence vers un objet disparu.
func _exit_tree() -> void:
	if _player_in_range != null:
		_player_in_range.clear_interactable(self)
		_player_in_range = null


func interact(player: Player) -> void:
	interacted.emit(player)


## Appelé par le héros : il l'a choisi (ou ne l'a plus choisi) pour la touche E.
func set_focused(value: bool) -> void:
	focused = value
	_show_labels(value)


## Le point de l'objet le plus proche de from, pour mesurer s'il est le plus proche du héros.
## Par défaut, ses pieds ; un grand objet renvoie le bord de son empreinte (voir WorldObject).
func focus_point(_from: Vector2) -> Vector2:
	return global_position


func _on_body_entered(body: Node2D) -> void:
	var player := body as Player
	if player == null:
		return
	_player_in_range = player
	player.set_interactable(self)


func _on_body_exited(body: Node2D) -> void:
	var player := body as Player
	if player == null:
		return
	_player_in_range = null
	player.clear_interactable(self)
	focused = false
	_show_labels(false)


func _show_labels(shown: bool) -> void:
	for label: Label in [prompt_label, name_label]:
		if label != null:
			label.visible = shown
