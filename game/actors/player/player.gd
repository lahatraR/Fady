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
## L'interaction choisie (touche E) a changé (null : plus rien à portée).
signal focus_changed(interactable: Interactable)

## Le groupe du joueur : les habitants et les animaux le retrouvent ainsi, sans lien à régler.
const GROUP := &"player"

## Vitesse de marche, en pixels par seconde : un pas posé, pour avoir le temps de regarder.
const SPEED := 175.0
## Le temps pour atteindre sa pleine vitesse, et le temps pour s'arrêter : il part et s'arrête
## en douceur, sans à-coup, mais sans glisser comme sur de la glace.
const START_TIME := 0.09
const STOP_TIME := 0.12
## La vitesse pour laquelle la marche est dessinée, quand sa planche ne la dit pas (le lot 3 ;
## celle du lot 10c donne la longueur du pas : voir Figure.natural_speed).
const WALK_NATURAL_SPEED := 146.0
## La marche suit la vitesse du pas, mais sa cadence ne dépasse pas celle du dessin multipliée
## par ceci : plus vite, les jambes s'affoleraient. Le héros va plus vite que ses jambes de
## 7 pixels ne le permettent (175 px/s pour un pas de 32 px) : à pleine vitesse, ses pieds
## glissent un peu. C'est le choix du jeu : une marche posée plutôt qu'un petit trot.
const WALK_MAX_SCALE := 1.2
## Immobile depuis tant de secondes (au hasard entre les deux), il regarde autour de lui ;
## puis de nouveau, après chaque regard.
const LOOK_AROUND_AFTER := Vector2(6.0, 12.0)
## En dessous de cette vitesse (quand il finit de s'arrêter), il ne marche plus : il respire.
const IDLE_BELOW := 20.0
## La vitesse à laquelle les pieds de « combat_run » (lot 8a) ne glissent pas.
const COMBAT_RUN_NATURAL_SPEED := 190.0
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
## Le choix de l'interaction (touche E) quand plusieurs sont à portée : la plus proche, mais ce
## qui est devant le héros passe avant ce qui est derrière lui (devant, la distance compte pour
## moitié ; derrière, pour une fois et demie).
const FACING_WEIGHT := 0.5
## L'avance, en pixels, de l'interaction déjà choisie : le choix ne saute pas d'un personnage à
## l'autre pour un pixel de différence.
const FOCUS_STICK := 12.0
## Au coin d'un obstacle, de combien de pixels au plus le héros est guidé pour le contourner,
## au lieu de buter sur l'angle.
const CORNER_SLIP := 8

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

## Tout ce qui est à portée (touche E). Le héros en choisit un : _interactable.
var _in_reach: Array[Interactable] = []
## L'interaction choisie, celle de la touche E (la seule dont le message s'affiche), ou null.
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
## Ce que fait le corps hors combat (lot 10c) : il reste, part, marche, s'arrête ou regarde
## autour de lui. Partir, s'arrêter et regarder sont joués une fois, en entier.
enum Gait { STILL, STARTING, WALKING, STOPPING, LOOKING }
var _gait := Gait.STILL
## Depuis combien de secondes il est immobile, et au bout de combien il regardera autour de lui.
var _still_time := 0.0
var _look_after := 0.0
## Vrai pendant qu'une scène le mène quelque part (walk_to) : le joueur n'a plus la main.
var _guided := false
var _guided_target := Vector2.ZERO

## Le combat du héros : frapper, esquiver, parer, être touché.
@onready var combat: HeroCombat = $Combat
@onready var _figure: Figure = $Figure
@onready var _notes: WhistleNotes = $WhistleNotes
@onready var _thought: SpeechBubble = $Thought
@onready var _splash: Splash = $Splash
## L'objet porté, tenu au-dessus de la tête (lot 9).
var _carried: CarriedSprite


func _ready() -> void:
	add_to_group(GROUP)
	_figure.show_model(character, true)
	_figure.frame_changed.connect(_on_figure_frame_changed)
	_carried = CarriedSprite.new()
	_carried.name = "Carried"
	_figure.add_child(_carried)
	item_changed.connect(_on_item_changed)
	_on_item_changed(carried_item)
	_look_after = randf_range(LOOK_AROUND_AFTER.x, LOOK_AROUND_AFTER.y)
	# On ne cherche que des zones (Area2D) : la rivière en est une, les murs n'en sont pas.
	_feet_query.collide_with_areas = true
	_feet_query.collide_with_bodies = false


func _physics_process(delta: float) -> void:
	# Le sifflement en cours se termine même si le joueur est figé par un écran.
	_whistle_time_left = maxf(_whistle_time_left - delta, 0.0)
	# Le héros et les habitants bougent : la bonne interaction peut changer à chaque instant.
	_choose_interactable()
	if _guided:
		_walk_velocity = Vector2.ZERO
		_walk_guided(delta)
		return
	if frozen:
		velocity = Vector2.ZERO
		_walk_velocity = Vector2.ZERO
		if not combat.is_busy():
			# Figé par un écran ou une conversation : il ne regarde pas ailleurs.
			_animate(Vector2.ZERO, delta, false)
		return
	var direction := _move_direction()
	_walk_velocity = _steer(direction * SPEED, delta)
	# Le combat a le dernier mot : pendant un coup ou une esquive, il décide de la vitesse.
	velocity = combat.motion(_walk_velocity, delta)
	# move_and_slide déplace le corps et le fait glisser le long des murs au lieu de s'y bloquer.
	move_and_slide()
	if not combat.is_busy():
		_slip_around_corner(direction, delta)
	_set_wading(_feet_in_water())
	if not combat.is_busy():
		_animate(direction, delta)
	_check_turning_back(direction, delta)


## La marche suit les touches en douceur : elle prend sa vitesse en START_TIME, et s'arrête
## en STOP_TIME. Changer de direction passe par un court ralenti, comme un vrai pas.
func _steer(wanted: Vector2, delta: float) -> Vector2:
	var rate := SPEED / (START_TIME if wanted != Vector2.ZERO else STOP_TIME)
	return _walk_velocity.move_toward(wanted, rate * delta)


## Au coin d'un obstacle, en marchant droit dessus : si le passage est libre quelques pixels à
## côté, le héros y glisse. Sans ça, il bute sur l'angle pour un pixel et doit reculer.
func _slip_around_corner(direction: Vector2, delta: float) -> void:
	if get_slide_collision_count() == 0 or direction == Vector2.ZERO:
		return
	# En diagonale, move_and_slide le fait déjà glisser le long de l'obstacle.
	if absf(direction.x) > 0.01 and absf(direction.y) > 0.01:
		return
	var ahead := direction * SPEED * 0.5 * delta
	if not test_move(global_transform, ahead):
		return
	var side := Vector2(-direction.y, direction.x)
	for shift: int in range(1, CORNER_SLIP + 1):
		for towards: float in [1.0, -1.0]:
			var aside := side * float(shift) * towards
			if test_move(global_transform, aside) or test_move(global_transform.translated(aside), ahead):
				continue
			move_and_collide(side * towards * minf(SPEED * 0.6 * delta, float(shift)))
			return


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


## Vrai si le joueur pousse le héros dans ce sens (un seuil de porte : on entre en marchant
## vers la porte). Jamais pendant une scène, un passage, ou quand il est mené (walk_to).
func is_pushing(direction: Vector2) -> bool:
	return not frozen and not _guided and _move_direction().dot(direction) > 0.7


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
	_gait = Gait.STILL
	_figure.speed_scale = 1.0
	_figure.act(&"idle", Figure.facing_of(direction))


func _walk_guided(delta: float) -> void:
	var to_target := _guided_target - global_position
	var step := GUIDED_SPEED * delta
	if to_target.length() <= step:
		global_position = _guided_target
		_guided = false
		velocity = Vector2.ZERO
		_animate(Vector2.ZERO, 0.0, false)
		arrived.emit()
		return
	global_position += to_target.normalized() * step
	_facing = to_target.normalized()
	_gait = Gait.WALKING
	_figure.speed_scale = _walk_scale(GUIDED_SPEED)
	_figure.act(&"walk", Figure.facing_of(to_target))


## Le corps suit le mouvement (lot 10c) : le poids part (start), il marche, le poids se pose
## (stop), il respire ; immobile un moment, il regarde autour de lui. La marche est jouée à la
## vitesse du pas (voir WALK_MAX_SCALE). may_look : faux quand il ne doit pas regarder ailleurs
## (un écran, une conversation, une scène).
##
## Près d'un adversaire (ou juste après s'être battu), il tient son bâton : en garde à l'arrêt,
## et il court bâton en main (lot 8a).
func _animate(direction: Vector2, delta: float, may_look := true) -> void:
	var speed := _walk_velocity.length()
	if combat.is_alert() and combat.has_combat_art():
		_gait = Gait.STILL
		if direction == Vector2.ZERO and speed < IDLE_BELOW:
			_figure.speed_scale = 1.0
			_figure.act(&"combat_idle")
			return
		var heading := direction if direction != Vector2.ZERO else _walk_velocity
		_facing = heading
		_figure.speed_scale = maxf(speed, IDLE_BELOW * 2.0) / COMBAT_RUN_NATURAL_SPEED
		_figure.act(&"combat_run", Figure.facing_of(heading))
		return
	if direction != Vector2.ZERO:
		_facing = direction
		_walk_on(Figure.facing_of(direction), speed)
	else:
		_stand(delta, may_look)


## Il marche : d'abord le poids qui part (deux images, sans attendre la marche), puis la marche.
func _walk_on(facing: StringName, speed: float) -> void:
	if _gait in [Gait.STILL, Gait.LOOKING, Gait.STOPPING] and _figure.can(&"start"):
		_play_once(Gait.STARTING, &"start", facing)
		return
	if _gait == Gait.STARTING and _is_playing(&"start"):
		_figure.turn(facing)
		return
	_gait = Gait.WALKING
	_figure.speed_scale = _walk_scale(speed)
	_figure.act(&"walk", facing)


## Il ne marche plus : le poids se pose (un dernier pas), puis il respire ; immobile un moment,
## il regarde autour de lui.
func _stand(delta: float, may_look: bool) -> void:
	if _gait in [Gait.WALKING, Gait.STARTING] and _figure.can(&"stop"):
		_play_once(Gait.STOPPING, &"stop", _figure.facing)
		_step_down()
		return
	if (_gait == Gait.STOPPING and _is_playing(&"stop")) or (_gait == Gait.LOOKING and _is_playing(&"idle_look")):
		return
	if _gait != Gait.STILL or not may_look:
		_gait = Gait.STILL
		_still_time = 0.0
	_still_time += delta
	if _still_time >= _look_after and _figure.can(&"idle_look"):
		_look_after = randf_range(LOOK_AROUND_AFTER.x, LOOK_AROUND_AFTER.y)
		_play_once(Gait.LOOKING, &"idle_look", _figure.facing)
		return
	_figure.speed_scale = 1.0
	_figure.act(&"idle")


## Un mouvement joué une fois, à sa cadence (partir, s'arrêter, regarder autour de soi).
func _play_once(gait: Gait, action_name: StringName, facing: StringName) -> void:
	_gait = gait
	_figure.speed_scale = 1.0
	_figure.act(action_name, facing)


func _is_playing(action_name: StringName) -> bool:
	return _figure.action == action_name and _figure.is_playing()


## La cadence de la marche : celle du pas, pour que les pieds posés ne glissent pas, sans
## dépasser WALK_MAX_SCALE.
func _walk_scale(speed: float) -> float:
	var natural := _figure.natural_speed(&"walk")
	if natural <= 0.0:
		natural = WALK_NATURAL_SPEED
	return clampf(speed / natural, 0.5, WALK_MAX_SCALE)


## Le bruit des pas suit l'image : il sonne quand le pied dessiné touche le sol, au début de
## chaque moitié du cycle (images 0 et 4 d'une marche de 8, 0 et 3 d'une course de 6).
## Il porte un autre objet (ou plus rien) : il le tient au-dessus de sa tête, et la bulle de ses
## pensées monte d'autant pour ne pas le cacher.
func _on_item_changed(item: StringName) -> void:
	_carried.item = item
	_thought.lift = CarriedSprite.HEIGHT if _carried.visible else 0.0


func _on_figure_frame_changed() -> void:
	var action := _figure.action
	if action != &"walk" and action != &"run" and action != &"combat_run":
		return
	var half := maxi(_figure.sprite_frames.get_frame_count(_figure.animation) / 2, 1)
	if _figure.frame % half == 0:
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
	if not _in_reach.has(interactable):
		_in_reach.append(interactable)
	_choose_interactable()


## Appelé par un Interactable quand le joueur sort de sa portée (les autres restent à portée).
func clear_interactable(interactable: Interactable) -> void:
	_in_reach.erase(interactable)
	if _interactable == interactable:
		_interactable = null
		if is_instance_valid(interactable):
			interactable.set_focused(false)
		focus_changed.emit(null)
	_choose_interactable()


## L'interaction choisie en ce moment (celle de la touche E), ou null.
func focused_interactable() -> Interactable:
	return _interactable if is_instance_valid(_interactable) else null


## Le « coût » d'une interaction : sa distance au héros, plus courte si elle est devant lui,
## plus longue si elle est derrière. La moins chère est choisie.
func interaction_cost(interactable: Interactable) -> float:
	var offset := interactable.focus_point(global_position) - global_position
	var distance := offset.length()
	if distance < 1.0:
		return 0.0
	return distance * (1.0 - FACING_WEIGHT * facing_vector().dot(offset / distance))


## Choisit, parmi tout ce qui est à portée, ce avec quoi E agira. Un seul message « E »
## s'affiche : le sien. Deux parents côte à côte : E parle à celui qu'on regarde.
func _choose_interactable() -> void:
	var best: Interactable = null
	var best_cost := INF
	for candidate: Interactable in _in_reach:
		if not is_instance_valid(candidate):
			continue
		var cost := interaction_cost(candidate)
		if candidate == _interactable:
			cost -= FOCUS_STICK
		if cost < best_cost:
			best = candidate
			best_cost = cost
	if best == _interactable:
		return
	if is_instance_valid(_interactable):
		_interactable.set_focused(false)
	_interactable = best
	if best != null:
		best.set_focused(true)
	focus_changed.emit(best)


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
