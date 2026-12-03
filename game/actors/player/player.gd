class_name Player
extends CharacterBody2D
## Le joueur : il se déplace, et transforme ce qu'il fait en actes (PlayerAction) sur l'EventBus.
##
## C'est le SEUL endroit du monde qui fabrique des actes. Le « où » et le « quand » y sont
## remplis automatiquement (la région, la nuit, les chaussures...) : le reste du gameplay
## n'a qu'à dire « le joueur a fait ceci », avec act().

## Le joueur a mis ou enlevé ses chaussures.
signal shoes_changed(wearing: bool)

## Vitesse de déplacement, en pixels par seconde.
const SPEED := 220.0

## L'horloge du monde, pour savoir s'il fait nuit. Se branche dans l'Inspecteur.
@export var clock: WorldClock
## La région où se trouve le joueur (une seule dans le prototype).
@export var location: StringName = &"east_forest"

var wearing_shoes := true
## Vrai pendant qu'un écran est ouvert (le sikidy...) : le joueur ne bouge plus et n'agit plus.
var frozen := false
## L'objet à portée avec lequel le joueur peut interagir (touche E), ou null.
var _interactable: Interactable


func _physics_process(_delta: float) -> void:
	if frozen:
		velocity = Vector2.ZERO
		return
	# get_vector lit les 4 actions de déplacement et renvoie une direction de longueur 1 au
	# plus : aller en diagonale n'est pas plus rapide qu'aller tout droit.
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	# move_and_slide déplace le corps et le fait glisser le long des murs au lieu de s'y bloquer.
	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	if frozen:
		return
	if event.is_action_pressed(&"interact") and _interactable != null:
		_interactable.interact(self)
	elif event.is_action_pressed(&"whistle"):
		act(PlayerAction.Verb.WHISTLE)
	elif event.is_action_pressed(&"toggle_shoes"):
		wearing_shoes = not wearing_shoes
		shoes_changed.emit(wearing_shoes)


## Annonce un acte du joueur au reste du jeu, avec le où et le quand du moment.
func act(verb: PlayerAction.Verb, target: StringName = &"") -> void:
	var action := (
		PlayerAction.new(verb)
		.with_target(target)
		.with_location(location)
		.with_circumstances(_current_circumstances())
	)
	EventBus.player_acted.emit(action)


## Appelé par un Interactable quand le joueur entre dans sa portée.
func set_interactable(interactable: Interactable) -> void:
	_interactable = interactable


## Appelé par un Interactable quand le joueur sort de sa portée.
func clear_interactable(interactable: Interactable) -> void:
	if _interactable == interactable:
		_interactable = null


## Ce qui est vrai en ce moment autour du joueur.
func _current_circumstances() -> Array[PlayerAction.Circumstance]:
	var circumstances: Array[PlayerAction.Circumstance] = []
	if clock != null and clock.is_night:
		circumstances.append(PlayerAction.Circumstance.NIGHT)
	if wearing_shoes:
		circumstances.append(PlayerAction.Circumstance.WEARING_SHOES)
	return circumstances
