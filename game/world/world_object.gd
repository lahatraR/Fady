class_name WorldObject
extends Interactable
## Un objet ou un être du monde sur lequel le joueur peut agir : tombeau, lémurien, ancien...
##
## « extends Interactable » : un WorldObject EST un Interactable (il hérite de la portée, du
## message « E » et du signal interacted) et y ajoute une liste de choix (ActOption).
## Tout se règle dans l'Inspecteur : ajouter un objet au monde ne demande aucun code.

## Groupe qui réunit tous les objets du monde, pour les retrouver depuis la carte.
const GROUP := &"world_objects"

## Ce qu'est cet objet pour le reste du jeu (&"lemur", &"tomb"...) : la cible des actes.
@export var subject: StringName
## Le nom affiché au-dessus de l'objet et en titre du menu.
@export var display_name := ""
## Le dessin de l'objet (32 × 32, pieds en bas). Glisse un PNG de game/art/ ici, dans l'Inspecteur.
@export var texture: Texture2D
## Ou, pour une personne : son corps animé, un personnage du dossier characters/ (par exemple
## « great_uncle »). Il remplace alors le dessin.
@export var character := ""
## Le visage d'une personne (portrait 96 × 96 du lot 1), montré quand on lui parle.
@export var portrait: Texture2D
## Vrai si l'objet est déjà dessiné dans le décor (la rizière, c'est le sol de rizière du
## lot 5) : on ne dessine rien de plus, seuls son nom et le « E » apparaissent à portée.
@export var part_of_scenery := false
## La couleur du carré affiché quand l'objet n'a pas encore de dessin.
@export var color := Color.WHITE
## Les choix proposés au joueur.
@export var options: Array[ActOption] = []

@onready var _body: ColorRect = $Body
@onready var _sprite: Sprite2D = $Sprite
@onready var _figure: Figure = $Figure
@onready var _name_label: Label = $Name


## _enter_tree passe AVANT le _ready des enfants (_ready, lui, va des enfants vers le parent) :
## le corps animé connaît ainsi son personnage dès son propre _ready, et ceux qui le font
## bouger (Wanderer, Talker) le trouvent déjà habillé.
func _enter_tree() -> void:
	if not character.is_empty():
		($Figure as Figure).character = character


func _ready() -> void:
	# super() exécute d'abord le _ready() d'Interactable (portée, message « E »).
	super()
	add_to_group(GROUP)
	_name_label.text = display_name
	if part_of_scenery:
		_body.hide()
		_sprite.hide()
		_figure.hide()
		return
	if not character.is_empty():
		_body.hide()
		_sprite.hide()
		_place_name_above(PixelArt.height_above_feet())
		return
	_figure.hide()
	if texture == null:
		# Pas encore de dessin : le carré de couleur reste, l'objet est quand même jouable.
		_body.color = color
		_sprite.hide()
		return
	PixelArt.setup_sprite(_sprite, texture)
	_body.hide()
	_place_name_above(PixelArt.height_above_feet(PixelArt.SCALE, texture))


## Le nom passe au-dessus de la tête du dessin, qui est plus haut que le carré.
func _place_name_above(height: float) -> void:
	_name_label.position.y = -height - _name_label.size.y - 2


## Les choix possibles en ce moment (certains demandent de porter un objet).
func available_options(player: Player) -> Array[ActOption]:
	var available: Array[ActOption] = []
	for option: ActOption in options:
		if option.price > Campaign.money:
			continue
		if option.requires_item.is_empty() or option.requires_item == player.carried_item:
			available.append(option)
	return available


## Applique un choix : l'acte d'abord (que le monde juge), puis ses effets.
func perform(option: ActOption, player: Player) -> void:
	if option.price > 0 and not Campaign.spend(option.price):
		return
	if option.emits_act:
		var act_target := subject if option.target.is_empty() else option.target
		player.act(option.verb, act_target, option.extra_circumstances)
	if option.consumes_item:
		player.carried_item = &""
		Sfx.play(&"item_drop")
	if not option.gives_item.is_empty():
		player.carried_item = option.gives_item
		Sfx.play(&"item_take")
	if option.removes_object:
		queue_free()
