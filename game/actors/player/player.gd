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

## Le groupe du joueur : les habitants et les animaux le retrouvent ainsi, sans lien à régler.
const GROUP := &"player"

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
## Durée d'un sifflement, en secondes (le plus long des sons, sans son écho) : on ne peut
## pas resiffler avant la fin du précédent.
const WHISTLE_DURATION := 1.0
## Le groupe des étendues d'eau (la rivière, plus tard des mares) : le héros y entre jusqu'aux
## chevilles. Une zone d'eau n'a qu'à être dans ce groupe.
const WATER_GROUP := &"water"
## De combien de pixels du dessin le héros s'enfonce dans l'eau : ses jambes sont courtes
## (6 pixels), 2 pixels suffisent à cacher les pieds, l'eau aux chevilles.
const WADE_DEPTH := 2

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
## Temps restant avant de pouvoir siffler de nouveau (0 = libre).
var _whistle_time_left := 0.0
## La direction où regarde le héros (pour savoir de quel côté partent les notes sifflées).
var _facing := Vector2.DOWN
## Vrai quand le héros a les pieds dans l'eau.
var _wading := false
## La question posée au moteur physique pour savoir si les pieds sont dans l'eau.
var _feet_query := PhysicsPointQueryParameters2D.new()

@onready var _sprite: Sprite2D = $Sprite
@onready var _notes: WhistleNotes = $WhistleNotes
@onready var _thought: SpeechBubble = $Thought
@onready var _splash: Splash = $Splash


func _ready() -> void:
	add_to_group(GROUP)
	PixelArt.setup_sprite(_sprite, sprite_down)
	# On ne cherche que des zones (Area2D) : la rivière en est une, les murs n'en sont pas.
	_feet_query.collide_with_areas = true
	_feet_query.collide_with_bodies = false


func _physics_process(delta: float) -> void:
	# Le sifflement en cours se termine même si le joueur est figé par un écran.
	_whistle_time_left = maxf(_whistle_time_left - delta, 0.0)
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
	_set_wading(_feet_in_water())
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
	# Le pied retouche le sol (le dessin redescend) : un pas, synchronisé avec l'image.
	if step != _last_step and step % 2 == 0:
		_step_down()
	_last_step = step


## Un pied touche le sol : le bruit qui va avec (l'eau, la terre, chaussé ou pieds nus).
## (Les traces de pas, elles, suivent la distance parcourue : voir Footprints.)
func _step_down() -> void:
	if _wading:
		Sfx.play(&"splash")
		_splash.restart()
	else:
		Sfx.play(&"footstep" if wearing_shoes else &"footstep_bare")


## Vrai quand le héros a les pieds dans l'eau.
func is_wading() -> bool:
	return _wading


## On demande au moteur physique quelles zones contiennent le point des pieds : c'est précis
## (le bord de la rivière compte au pixel près) et ça marche pour toute forme d'eau.
func _feet_in_water() -> bool:
	_feet_query.position = global_position
	for hit: Dictionary in get_world_2d().direct_space_state.intersect_point(_feet_query):
		var area := hit["collider"] as Node
		if area != null and area.is_in_group(WATER_GROUP):
			return true
	return false


## Dans l'eau, on ne dessine pas le bas des jambes et le corps descend d'autant : la surface
## passe aux chevilles. (region = la partie du dessin qu'on affiche.)
func _set_wading(wading: bool) -> void:
	if wading == _wading:
		return
	_wading = wading
	var depth := WADE_DEPTH if wading else 0
	_sprite.region_enabled = wading
	_sprite.region_rect = Rect2(0.0, 0.0, _sprite.texture.get_width(), PixelArt.FOOT_ANCHOR.y - depth)
	_sprite.offset.y = -PixelArt.FOOT_ANCHOR.y + depth


## Tourne le héros vers la direction de la marche. L'axe le plus fort l'emporte : en
## diagonale, c'est le mouvement principal qui décide. À l'arrêt, il garde sa direction.
func _face(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return
	_facing = direction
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
		whistle()
	elif event.is_action_pressed(&"toggle_shoes"):
		wearing_shoes = not wearing_shoes
		Sfx.play(&"cloth")
		shoes_changed.emit(wearing_shoes)


## Siffle : l'un des sifflements au hasard, et l'acte « siffler ». Rien tant que le
## sifflement précédent dure : un appui = un sifflement entendu = un acte. Sinon, marteler F
## empilerait les sons en cacophonie, et chaque appui compterait comme un acte de plus
## (un fady brisé à chaque fois, la nuit).
func whistle() -> void:
	if _whistle_time_left > 0.0:
		return
	_whistle_time_left = WHISTLE_DURATION
	Sfx.play(&"whistle")
	# Les notes partent du côté où il regarde (de face ou de dos : vers la droite).
	_notes.play(-1.0 if _facing.x < 0.0 else 1.0)
	act(PlayerAction.Verb.WHISTLE)


## Le héros pense tout haut : une bulle de pensée au-dessus de sa tête. C'est sa voix
## intérieure (voir InnerVoice) : on entre dans sa tête, pas seulement dans ses gestes.
func think(text: String) -> void:
	_thought.say(text)


## Vrai tant qu'une pensée est affichée.
func is_thinking() -> bool:
	return _thought.is_speaking()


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
