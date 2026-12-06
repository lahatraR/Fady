class_name Player
extends CharacterBody2D
## Le joueur : il se déplace, et transforme ce qu'il fait en actes (PlayerAction) sur l'EventBus.
##
## C'est le SEUL endroit du monde qui fabrique des actes. Le « où » et le « quand » y sont
## remplis automatiquement (la région, la nuit, le jour fady, les chaussures, l'objet porté...) :
## le reste du gameplay n'a qu'à dire « le joueur a fait ceci », avec act().
##
## Il se bat aussi : son enfant « Combat » (HeroCombat) frappe, esquive et pare. Pendant un
## coup, une esquive ou un recul, c'est lui qui décide des mouvements et des gestes.

## Le joueur a mis ou enlevé ses chaussures.
signal shoes_changed(wearing: bool)
## Le joueur a pris ou posé un objet (vide = mains libres).
signal item_changed(item: StringName)
## Le héros est arrivé là où une scène le menait (walk_to).
signal arrived

## Le groupe du joueur : les habitants et les animaux le retrouvent ainsi, sans lien à régler.
const GROUP := &"player"

## Vitesse de marche, en pixels par seconde : un pas posé, pour avoir le temps de regarder.
const SPEED := 175.0
## Le temps pour atteindre sa pleine vitesse, et le temps pour s'arrêter : il part et s'arrête
## en douceur, sans à-coup, mais sans glisser comme sur de la glace.
const START_TIME := 0.09
const STOP_TIME := 0.12
## La vitesse pour laquelle la marche du lot 3 est dessinée : jouée à cette vitesse, ses
## pieds ne glissent pas sur le sol. Plus vite ou plus lentement, l'animation suit la vitesse.
const WALK_NATURAL_SPEED := 146.0
## En dessous de cette vitesse (quand il finit de s'arrêter), il ne marche plus : il respire.
const IDLE_BELOW := 20.0
## La vitesse à laquelle les pieds de « combat_run » (lot 8a) ne glissent pas.
const COMBAT_RUN_NATURAL_SPEED := 190.0
## Les images de la marche où un pied touche le sol : un bruit de pas à chacune.
const STEP_FRAMES: Array[int] = [0, 3]
## Quand une scène le mène quelque part (walk_to), il va d'un pas tranquille.
const GUIDED_SPEED := 140.0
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

## Le héros, parmi les personnages du lot 3 (dossier characters/). Il arrive de l'étranger :
## il porte encore sa tenue de là-bas.
@export var character := "hero_m_abroad"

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
## Temps restant avant de pouvoir siffler de nouveau (0 = libre).
var _whistle_time_left := 0.0
## La direction où regarde le héros (pour savoir de quel côté partent les notes sifflées).
var _facing := Vector2.DOWN
## Vrai quand le héros a les pieds dans l'eau.
var _wading := false
## La question posée au moteur physique pour savoir si les pieds sont dans l'eau.
var _feet_query := PhysicsPointQueryParameters2D.new()
## La vitesse de la marche, qui suit les touches en douceur (voir START_TIME et STOP_TIME).
var _walk_velocity := Vector2.ZERO
## Vrai pendant qu'une scène le mène quelque part (walk_to) : le joueur n'a plus la main.
var _guided := false
var _guided_target := Vector2.ZERO

## Le combat du héros : frapper, esquiver, parer, être touché.
@onready var combat: HeroCombat = $Combat
@onready var _figure: Figure = $Figure
@onready var _notes: WhistleNotes = $WhistleNotes
@onready var _thought: SpeechBubble = $Thought
@onready var _splash: Splash = $Splash


func _ready() -> void:
	add_to_group(GROUP)
	_figure.show_model(character, true)
	_figure.frame_changed.connect(_on_figure_frame_changed)
	# On ne cherche que des zones (Area2D) : la rivière en est une, les murs n'en sont pas.
	_feet_query.collide_with_areas = true
	_feet_query.collide_with_bodies = false


func _physics_process(delta: float) -> void:
	# Le sifflement en cours se termine même si le joueur est figé par un écran.
	_whistle_time_left = maxf(_whistle_time_left - delta, 0.0)
	if _guided:
		_walk_velocity = Vector2.ZERO
		_walk_guided(delta)
		return
	if frozen:
		velocity = Vector2.ZERO
		_walk_velocity = Vector2.ZERO
		if not combat.is_busy():
			_animate(Vector2.ZERO)
		return
	var direction := _move_direction()
	_walk_velocity = _steer(direction * SPEED, delta)
	# Le combat a le dernier mot : pendant un coup ou une esquive, il décide de la vitesse.
	velocity = combat.motion(_walk_velocity, delta)
	# move_and_slide déplace le corps et le fait glisser le long des murs au lieu de s'y bloquer.
	move_and_slide()
	_set_wading(_feet_in_water())
	if not combat.is_busy():
		_animate(direction)
	_check_turning_back(direction, delta)


## La marche suit les touches en douceur : elle prend sa vitesse en START_TIME, et s'arrête
## en STOP_TIME. Changer de direction passe par un court ralenti, comme un vrai pas.
func _steer(wanted: Vector2, delta: float) -> Vector2:
	var rate := SPEED / (START_TIME if wanted != Vector2.ZERO else STOP_TIME)
	return _walk_velocity.move_toward(wanted, rate * delta)


## Une scène mène le héros jusqu'à ce point (le prologue, pour les retrouvailles) : il y va
## tout droit, sans se heurter aux murs, et le joueur n'a plus la main jusqu'à « arrived ».
func walk_to(point: Vector2) -> void:
	_guided = true
	_guided_target = point


## Vrai pendant qu'une scène le mène quelque part.
func is_guided() -> bool:
	return _guided


## La direction où regarde le héros (longueur 1) : là où partent ses coups au clavier.
func facing_vector() -> Vector2:
	return _facing.normalized()


## La direction demandée par les touches de déplacement. get_vector lit les 4 actions et
## renvoie une direction de longueur 1 au plus : aller en diagonale n'est pas plus rapide
## qu'aller tout droit.
func _move_direction() -> Vector2:
	return Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")


## Se tourne vers une direction (vers quelqu'un qui lui parle), sans bouger.
func look(direction: Vector2) -> void:
	if direction.length_squared() < 0.0001:
		return
	_facing = direction
	_figure.act(&"idle", Figure.facing_of(direction))


func _walk_guided(delta: float) -> void:
	var to_target := _guided_target - global_position
	var step := GUIDED_SPEED * delta
	if to_target.length() <= step:
		global_position = _guided_target
		_guided = false
		velocity = Vector2.ZERO
		_animate(Vector2.ZERO)
		arrived.emit()
		return
	global_position += to_target.normalized() * step
	_figure.speed_scale = GUIDED_SPEED / WALK_NATURAL_SPEED
	_facing = to_target.normalized()
	_figure.act(&"walk", Figure.facing_of(to_target))


## Marche dans la direction du mouvement, ou reste immobile (il respire) en gardant la
## direction où il regardait. La marche est jouée à la vitesse du pas : plus lente au départ
## et à l'arrêt, pour que les pieds ne glissent jamais.
##
## Près d'un adversaire (ou juste après s'être battu), il tient son bâton : en garde à l'arrêt,
## et il court bâton en main (lot 8a).
func _animate(direction: Vector2) -> void:
	var speed := _walk_velocity.length()
	var armed := combat.is_alert() and combat.has_combat_art()
	if direction == Vector2.ZERO and speed < IDLE_BELOW:
		_figure.speed_scale = 1.0
		_figure.act(&"combat_idle" if armed else &"idle")
		return
	var heading := direction if direction != Vector2.ZERO else _walk_velocity
	_facing = heading
	var natural := COMBAT_RUN_NATURAL_SPEED if armed else WALK_NATURAL_SPEED
	_figure.speed_scale = maxf(speed, IDLE_BELOW * 2.0) / natural
	_figure.act(&"combat_run" if armed else &"walk", Figure.facing_of(heading))


## Le bruit des pas suit l'image : il sonne quand le pied dessiné touche le sol.
func _on_figure_frame_changed() -> void:
	if (_figure.action == &"walk" or _figure.action == &"combat_run") and STEP_FRAMES.has(_figure.frame):
		_step_down()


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


## Dans l'eau, le corps descend et le bas des jambes n'est pas dessiné : la surface passe
## aux chevilles.
func _set_wading(wading: bool) -> void:
	if wading == _wading:
		return
	_wading = wading
	_figure.sink(WADE_DEPTH if wading else 0)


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
	elif event.is_action_pressed(&"attack"):
		combat.attack(_attack_direction(event))
	elif event.is_action_pressed(&"dodge"):
		combat.dodge(_move_direction())


## Où frapper : vers la souris pour un clic, devant soi au clavier.
func _attack_direction(event: InputEvent) -> Vector2:
	if event is InputEventMouseButton:
		return get_global_mouse_position() - combat.global_position
	return facing_vector()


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
