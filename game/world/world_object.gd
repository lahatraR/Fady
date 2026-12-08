class_name WorldObject
extends Interactable
## Un objet ou un être du monde sur lequel le joueur peut agir : tombeau, lémurien, ancien...
##
## « extends Interactable » : un WorldObject EST un Interactable (il hérite de la portée, du
## message « E » et du signal interacted) et y ajoute une liste de choix (ActOption).
## Tout se règle dans l'Inspecteur : ajouter un objet au monde ne demande aucun code.

## Un choix vient d'être appliqué (perform) : une quête peut y répondre (guetter la pierre de
## limite jusqu'à la nuit...).
signal performed(option: ActOption)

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
## L'empreinte au sol d'un objet solide (tombeau, autel...), en pixels du DESSIN comme pour un
## décor : le héros ne le traverse pas, et peut agir dessus depuis n'importe quel côté.
## (0, 0) : on passe à travers (une touffe de fougères, la rizière).
@export var footprint := Vector2.ZERO

## Pour un objet solide, jusqu'où (pixels) autour de son empreinte on peut agir dessus.
const REACH_MARGIN := 36.0
## Les pieds d'une personne (l'ancien, le cousin) : comme ceux des habitants.
const PERSON_FEET := Vector2(18, 10)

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
		var wander := get_node_or_null(^"Wander") as Wanderer
		if wander != null:
			wander.feet = PERSON_FEET


func _ready() -> void:
	# super() exécute d'abord le _ready() d'Interactable (portée, message « E »).
	super()
	add_to_group(GROUP)
	_name_label.text = display_name
	if footprint != Vector2.ZERO:
		_make_solid()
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


## Change son dessin (et son nom) en cours de partie : la natte de Lalao devient son étal.
func set_drawing(new_texture: Texture2D, new_name := "") -> void:
	texture = new_texture
	if not new_name.is_empty():
		display_name = new_name
		_name_label.text = display_name
	PixelArt.setup_sprite(_sprite, texture)
	_sprite.show()
	_body.hide()
	_place_name_above(PixelArt.height_above_feet(PixelArt.SCALE, texture))


## Un objet solide : un obstacle sur son empreinte, et une portée qui en fait le tour (un
## rectangle autour de l'empreinte au lieu d'un cercle autour de ses pieds).
func _make_solid() -> void:
	var size := footprint * PixelArt.SCALE
	var shape := RectangleShape2D.new()
	shape.size = size
	var solid := StaticBody2D.new()
	solid.name = "Solid"
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = Vector2(0.0, -size.y / 2.0)
	solid.add_child(collision)
	add_child(solid)
	var reach := RectangleShape2D.new()
	reach.size = size + Vector2.ONE * REACH_MARGIN * 2.0
	var reach_shape := $Reach as CollisionShape2D
	reach_shape.shape = reach
	reach_shape.position = collision.position


## Le point de l'objet le plus proche de from : le bord de son empreinte s'il est solide.
func focus_point(from: Vector2) -> Vector2:
	if footprint == Vector2.ZERO:
		return global_position
	var size := footprint * PixelArt.SCALE
	var area := Rect2(global_position - Vector2(size.x / 2.0, size.y), size)
	return Vector2(clampf(from.x, area.position.x, area.end.x), clampf(from.y, area.position.y, area.end.y))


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
	performed.emit(option)
	if option.removes_object:
		queue_free()
