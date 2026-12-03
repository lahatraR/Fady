class_name Player
extends CharacterBody2D
## Le joueur : il se déplace, et transforme ce qu'il fait en actes (PlayerAction) sur l'EventBus.
##
## C'est le SEUL endroit du monde qui fabrique des actes. Le « où » et le « quand » y sont
## remplis automatiquement (la région, la nuit, le jour fady, les chaussures, l'objet porté...) :
## le reste du gameplay n'a qu'à dire « le joueur a fait ceci », avec act().

## Le joueur a mis ou enlevé ses chaussures.
signal shoes_changed(wearing: bool)
## Le joueur a pris ou posé un objet (vide = mains libres).
signal item_changed(item: StringName)

## Vitesse de déplacement, en pixels par seconde.
const SPEED := 220.0
## Durée d'un pas, en secondes : un pas sur deux, le dessin monte d'un pixel.
const STEP_DURATION := 0.18
## Après la sortie d'un lieu saint, pendant combien de secondes revenir sur ses pas compte
## comme « se retourner ».
const SACRED_EXIT_WINDOW := 2.0
## À quel point il faut se diriger vers le lieu saint pour « se retourner »
## (1 = droit dessus, 0 = de côté).
const TURN_BACK_THRESHOLD := 0.5

## L'horloge du monde, pour savoir s'il fait nuit et si c'est un jour fady.
## Se branche dans l'Inspecteur.
@export var clock: WorldClock
## La région où se trouve le joueur (une seule dans le prototype).
@export var location: StringName = &"east_forest"

@export_group("Apparence")
## Les 4 dessins du héros, un par direction (game/art/characters/).
@export var sprite_down: Texture2D
@export var sprite_up: Texture2D
@export var sprite_left: Texture2D
@export var sprite_right: Texture2D

var wearing_shoes := true
## L'objet porté (une seule main libre dans le prototype), vide si aucun.
## Le « set » est appelé à chaque affectation : il prévient les autres du changement.
var carried_item: StringName:
	set(value):
		carried_item = value
		item_changed.emit(value)
## Vrai pendant qu'un écran est ouvert (sikidy, menu d'actes) : le joueur ne bouge plus.
var frozen := false

## L'objet à portée avec lequel le joueur peut interagir (touche E), ou null.
var _interactable: Interactable
## Temps restant pendant lequel revenir vers le lieu saint quitté compte comme se retourner.
var _sacred_exit_time_left := 0.0
var _sacred_place_position := Vector2.ZERO
## Depuis combien de temps le héros marche sans s'arrêter (pour le rebond des pas).
var _walk_time := 0.0
## Le numéro du dernier demi-pas, pour jouer un bruit de pas une seule fois par pas.
var _last_step := 0

@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	PixelArt.setup_sprite(_sprite, sprite_down)


func _physics_process(delta: float) -> void:
	if frozen:
		velocity = Vector2.ZERO
		_bob(Vector2.ZERO, delta)
		return
	# get_vector lit les 4 actions de déplacement et renvoie une direction de longueur 1 au
	# plus : aller en diagonale n'est pas plus rapide qu'aller tout droit.
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	# move_and_slide déplace le corps et le fait glisser le long des murs au lieu de s'y bloquer.
	move_and_slide()
	_face(direction)
	_bob(direction, delta)
	_check_turning_back(direction, delta)


## Le rebond de la marche. Pas de courbe douce : en pixel art, on monte d'exactement un
## pixel du dessin (PixelArt.SCALE pixels d'écran), un pas sur deux, sans flou.
func _bob(direction: Vector2, delta: float) -> void:
	if direction == Vector2.ZERO:
		_walk_time = 0.0
		_last_step = 0
		_sprite.position.y = 0.0
		return
	_walk_time += delta
	var step := int(_walk_time / STEP_DURATION)
	_sprite.position.y = -PixelArt.SCALE if step % 2 == 1 else 0
	# Le pied retouche le sol (le dessin redescend) : un bruit de pas, synchronisé avec l'image.
	if step != _last_step and step % 2 == 0:
		Sfx.play(&"footstep")
	_last_step = step


## Tourne le héros vers la direction de la marche. L'axe le plus fort l'emporte : en
## diagonale, c'est le mouvement principal qui décide. À l'arrêt, il garde sa direction.
func _face(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return
	if absf(direction.x) > absf(direction.y):
		_sprite.texture = sprite_right if direction.x > 0.0 else sprite_left
	else:
		_sprite.texture = sprite_down if direction.y > 0.0 else sprite_up


func _unhandled_input(event: InputEvent) -> void:
	if frozen:
		return
	# is_instance_valid : l'objet a pu disparaître entre-temps (une créature tuée...).
	if event.is_action_pressed(&"interact") and is_instance_valid(_interactable):
		_interactable.interact(self)
	elif event.is_action_pressed(&"whistle"):
		act(PlayerAction.Verb.WHISTLE)
	elif event.is_action_pressed(&"toggle_shoes"):
		wearing_shoes = not wearing_shoes
		Sfx.play(&"cloth")
		shoes_changed.emit(wearing_shoes)


## Annonce un acte du joueur au reste du jeu, avec le où et le quand du moment.
## extra_circumstances : ce que le choix ajoute lui-même (par exemple la main gauche).
func act(
		verb: PlayerAction.Verb,
		target: StringName = &"",
		extra_circumstances: Array[PlayerAction.Circumstance] = [],
) -> void:
	var circumstances := _current_circumstances()
	circumstances.append_array(extra_circumstances)
	var action := (
		PlayerAction.new(verb)
		.with_target(target)
		.with_item(carried_item)
		.with_location(location)
		.with_circumstances(circumstances)
	)
	EventBus.player_acted.emit(action)


## Appelé par un Interactable quand le joueur entre dans sa portée.
func set_interactable(interactable: Interactable) -> void:
	_interactable = interactable


## Appelé par un Interactable quand le joueur sort de sa portée.
func clear_interactable(interactable: Interactable) -> void:
	if _interactable == interactable:
		_interactable = null


## Appelé par une zone sacrée quand le joueur en sort.
func on_left_sacred_place(place_position: Vector2) -> void:
	_sacred_exit_time_left = SACRED_EXIT_WINDOW
	_sacred_place_position = place_position


## Juste après avoir quitté un lieu saint, revenir vers lui, c'est « se retourner ».
## Aucune touche dédiée : le geste vient du déplacement lui-même.
func _check_turning_back(direction: Vector2, delta: float) -> void:
	if _sacred_exit_time_left <= 0.0:
		return
	var toward_place := (_sacred_place_position - global_position).normalized()
	if direction.dot(toward_place) > TURN_BACK_THRESHOLD:
		# L'acte part pendant que la fenêtre est ouverte : il porte LEAVING_SACRED_PLACE.
		act(PlayerAction.Verb.TURN_BACK)
		_sacred_exit_time_left = 0.0
	else:
		_sacred_exit_time_left -= delta


## Ce qui est vrai en ce moment autour du joueur.
func _current_circumstances() -> Array[PlayerAction.Circumstance]:
	var circumstances: Array[PlayerAction.Circumstance] = []
	if clock != null and clock.is_night:
		circumstances.append(PlayerAction.Circumstance.NIGHT)
	if clock != null and clock.is_sacred_day:
		circumstances.append(PlayerAction.Circumstance.SACRED_DAY)
	if wearing_shoes:
		circumstances.append(PlayerAction.Circumstance.WEARING_SHOES)
	if _sacred_exit_time_left > 0.0:
		circumstances.append(PlayerAction.Circumstance.LEAVING_SACRED_PLACE)
	return circumstances
