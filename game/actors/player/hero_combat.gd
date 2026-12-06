class_name HeroCombat
extends Node2D
## Le héros se bat (conception RPG, section 4) : trois coups de bâton enchaînés, l'esquive,
## la parade. Touché, il recule et clignote ; à bout de souffle, il s'évanouit.
##
## C'est un enfant du joueur (Player), placé à la hauteur de ses mains. Le joueur lui
## transmet les touches (attack, dodge ; la garde se lit en continu) et lui demande, à chaque
## image, comment bouger (motion) : pendant un coup, une esquive ou un recul, c'est le combat
## qui décide.
##
## Les gestes viennent des planches de combat du lot 8a (attack_1 à 3, dodge, guard,
## guard_hit, hurt, faint), où le bâton est dessiné dans la main. Un héros sans ces planches
## garde les animations du lot 3, et le bâton est alors dessiné par le code (SwingTrail
## pendant les coups, _draw() en garde).
##
## Tous les réglages (durées, vitesses, reculs) sont dans CombatRules.

## Le héros a reçu un coup qui lui coûte du souffle.
signal hurt(hit: Hit)
## Un coup de bâton a porté.
signal struck(hit: Hit)
## La garde a arrêté un coup (hit.parried : une parade parfaite).
signal guarded(hit: Hit)
## À bout de souffle, le héros s'évanouit.
signal fainted

enum State {
	FREE, ## Il se déplace librement.
	ATTACK, ## Un coup de bâton (l'un des trois de l'enchaînement).
	DODGE, ## Une esquive.
	GUARD, ## En garde, le bâton en travers.
	HURT, ## Touché, il recule.
	FAINTED, ## Évanoui.
}

## Le dernier des trois coups de l'enchaînement.
const LAST_SWING := 2

var state := State.FREE

## Le temps passé dans l'état en cours.
var _state_time := 0.0
## Le coup en cours dans l'enchaînement (0, 1 ou 2) et sa direction.
var _swing := 0
var _swing_direction := Vector2.DOWN
## Le bâton a déjà frappé pendant ce coup.
var _swing_struck := false
## Le bâton a touché quelqu'un pendant ce coup : le héros ne s'avance plus.
var _swing_landed := false
## Le joueur a appuyé pendant le coup : le suivant partira dès que possible.
var _attack_queued := false
var _queued_direction := Vector2.DOWN
## Le repos après le 3e coup, avant de pouvoir recommencer.
var _combo_rest := 0.0
var _dodge_direction := Vector2.DOWN
var _dodge_cooldown := 0.0
var _afterimage_left := 0.0
## La direction de la garde : on la garde en reculant.
var _guard_direction := Vector2.DOWN
## Le recul donné par un coup reçu, qui s'amortit.
var _knockback := Vector2.ZERO
## Le temps pendant lequel les coups passent à travers le héros.
var _invincible_left := 0.0
## Vrai quand cette invincibilité vient d'un coup reçu : le héros clignote.
var _blinking := false
## Le temps qui reste au héros bâton en main depuis son dernier geste de combat.
var _alert_left := 0.0
## Le temps qui reste à la garde pour encaisser un coup (guard_hit), avant de reprendre « guard ».
var _guard_hit_left := 0.0

@onready var _player: Player = get_parent()
@onready var _figure: Figure = _player.get_node(^"Figure")
@onready var _stick: Hitbox = $Stick
@onready var _body: Hurtbox = $Body
@onready var _trail: SwingTrail = $Trail
@onready var _stars: DazedStars = $Stars


func _ready() -> void:
	_body.hurt.connect(_on_hurt)
	_stick.landed.connect(_on_stick_landed)


## Vrai si le héros a ses planches de combat (lot 8a) : le bâton est alors dans le dessin.
func has_combat_art() -> bool:
	return _figure.sprite_frames != null and _figure.sprite_frames.has_animation(&"attack_1_down")


## Vrai quand le héros tient son bâton : un adversaire est proche, ou il vient de se battre.
## Loin de tout danger, il marche les mains libres (le village reste paisible).
func is_alert() -> bool:
	if state != State.FREE or _alert_left > 0.0:
		return true
	for enemy: Node in get_tree().get_nodes_in_group(CombatRules.ENEMY_GROUP):
		var foe := enemy as Node2D
		if foe != null and foe.is_visible_in_tree() and foe.global_position.distance_to(_player.global_position) < CombatRules.ALERT_RADIUS:
			return true
	return false


## Vrai quand le combat décide des gestes du héros (le joueur ne l'anime plus lui-même).
func is_busy() -> bool:
	return state != State.FREE


## Vrai quand le héros est évanoui.
func is_fainted() -> bool:
	return state == State.FAINTED


## Un coup de bâton vers direction. Pendant un coup, l'appui est retenu : le coup suivant
## part dès que le bâton a fini de toucher (l'enchaînement).
func attack(direction: Vector2) -> void:
	var aim := direction.normalized() if direction != Vector2.ZERO else _player.facing_vector()
	match state:
		State.FREE, State.GUARD:
			if _combo_rest <= 0.0:
				_start_swing(0, aim)
		State.ATTACK:
			_attack_queued = true
			_queued_direction = aim


## Une esquive vers direction (là où l'on va ; à l'arrêt, là où l'on regarde). Possible
## pendant la fin d'un coup : on peut frapper puis s'écarter aussitôt.
func dodge(direction: Vector2) -> void:
	if _dodge_cooldown > 0.0:
		return
	match state:
		State.HURT, State.FAINTED, State.DODGE:
			return
		State.ATTACK:
			if _state_time < _swing_end():
				return
	_end_swing()
	_dodge_direction = direction.normalized() if direction != Vector2.ZERO else _player.facing_vector()
	_enter(State.DODGE)
	_set_invincible(CombatRules.DODGE_INVINCIBLE, false)
	_afterimage_left = 0.0
	if has_combat_art():
		# Le pas d'esquive dure exactement le temps de l'esquive.
		_figure.speed_scale = _length_of(&"dodge_down") / CombatRules.DODGE_TIME
		_figure.act(&"dodge", Figure.facing_of(_dodge_direction))
	else:
		_figure.speed_scale = 2.0
		_figure.act(&"run", Figure.facing_of(_dodge_direction))
	Sfx.play(&"dodge")
	Impact.spawn(_world(), _player.global_position, Impact.Kind.DUST)


## Le héros revient à lui (la carte le réveille chez Bebe Soa).
func revive() -> void:
	_stars.hide()
	_knockback = Vector2.ZERO
	_set_invincible(0.0, false)
	_enter(State.FREE)
	_figure.act(&"idle", &"down")


## La vitesse du héros pour cette image. wanted : ce que demande le joueur (sa direction
## multipliée par sa vitesse de marche).
func motion(wanted: Vector2, delta: float) -> Vector2:
	_knockback *= exp(-CombatRules.KNOCKBACK_DAMPING * delta)
	match state:
		State.ATTACK:
			return _swing_direction * _lunge_speed() + _knockback
		State.DODGE:
			var progress := clampf(_state_time / CombatRules.DODGE_TIME, 0.0, 1.0)
			return _dodge_direction * CombatRules.DODGE_SPEED * lerpf(1.0, CombatRules.DODGE_END_SPEED, progress)
		State.GUARD:
			return wanted * CombatRules.GUARD_SPEED + _knockback
		State.HURT:
			return _knockback
		State.FAINTED:
			return Vector2.ZERO
	return wanted + _knockback


func _physics_process(delta: float) -> void:
	_state_time += delta
	_alert_left = maxf(_alert_left - delta, 0.0)
	_guard_hit_left = maxf(_guard_hit_left - delta, 0.0)
	_dodge_cooldown = maxf(_dodge_cooldown - delta, 0.0)
	_combo_rest = maxf(_combo_rest - delta, 0.0)
	_update_invincibility(delta)
	match state:
		State.ATTACK:
			_update_swing()
		State.DODGE:
			_update_dodge(delta)
		State.HURT:
			if _state_time >= CombatRules.HURT_TIME:
				_enter(State.FREE)
		State.FREE, State.GUARD:
			_update_guard()


# --- Les coups ------------------------------------------------------------------------------


func _start_swing(index: int, direction: Vector2) -> void:
	_swing = index
	_swing_direction = direction
	_swing_struck = false
	_swing_landed = false
	_attack_queued = false
	_stick.deactivate()
	# La zone du bâton, devant le héros, dans la direction du coup.
	_stick.position = direction * CombatRules.SWING_REACH
	_enter(State.ATTACK)
	_player.look(direction)
	if has_combat_art():
		_figure.speed_scale = 1.0
		_figure.act(StringName("attack_%d" % (index + 1)), Figure.facing_of(direction))
		# Rejouer le même coup (un enchaînement recommencé) : depuis la première image.
		_figure.frame = 0
	# Le bâton et sa traînée sont dans les planches du héros quand il les a (on le sait
	# seulement une fois sa tenue choisie). Sinon, le croissant est dessiné ici ; le 2e coup est
	# un revers : il balaie dans l'autre sens.
	_trail.draws_stick = not has_combat_art()
	if has_combat_art():
		_trail.swing_drawn(_figure, StringName("attack_%d" % (index + 1)), Figure.facing_of(direction))
	else:
		_trail.swing(direction, CombatRules.SWING_ARC[index], _swing_end(), index != 1)
	Sfx.play(&"swing")


## Le moment où le bâton a fini de toucher (le geste, puis le choc).
func _swing_end() -> float:
	return CombatRules.SWING_WINDUP[_swing] + CombatRules.SWING_ACTIVE[_swing]


func _update_swing() -> void:
	var windup := CombatRules.SWING_WINDUP[_swing]
	if _state_time >= windup and not _swing_struck:
		_swing_struck = true
		var heavy := _swing == LAST_SWING
		_stick.activate(CombatRules.SWING_DAMAGE[_swing], CombatRules.SWING_KNOCKBACK[_swing],
				&"stick_heavy" if heavy else &"stick")
	if _state_time < _swing_end():
		return
	_stick.deactivate()
	if _attack_queued and _swing < LAST_SWING:
		_start_swing(_swing + 1, _queued_direction)
	elif _state_time >= _swing_end() + CombatRules.SWING_RECOVERY[_swing]:
		if _swing == LAST_SWING:
			_combo_rest = CombatRules.COMBO_REST
		_enter(State.FREE)


## Le petit pas en avant du coup, pour qu'on sente le poids du geste : seulement tant que le
## bâton n'a pas fini de toucher. Le coup qui porte arrête le héros, et il ne s'avance pas dans
## un adversaire déjà tout près devant lui (sinon il le traverserait et se dessinerait dessus).
func _lunge_speed() -> float:
	if _state_time >= _swing_end() or _swing_landed or _enemy_ahead():
		return 0.0
	return CombatRules.SWING_LUNGE[_swing]


func _enemy_ahead() -> bool:
	for enemy: Node in get_tree().get_nodes_in_group(CombatRules.ENEMY_GROUP):
		var to_enemy := (enemy as Node2D).global_position - _player.global_position
		if to_enemy.length() < CombatRules.LUNGE_STOP and to_enemy.dot(_swing_direction) > 0.0:
			return true
	return false


## Un coup interrompu (une esquive, un coup reçu) : le bâton ne frappe plus.
func _end_swing() -> void:
	_stick.deactivate()
	_trail.stop()
	_attack_queued = false


func _on_stick_landed(_hurtbox: Hurtbox, hit: Hit) -> void:
	var heavy := hit.kind == &"stick_heavy"
	_swing_landed = true
	HitStop.freeze(get_tree(), CombatRules.HIT_STOP_HEAVY if heavy else CombatRules.HIT_STOP)
	Impact.spawn(_world(), hit.position, Impact.Kind.HEAVY if heavy else Impact.Kind.HIT, hit.direction)
	Sfx.play(&"hit")
	struck.emit(hit)


# --- L'esquive ------------------------------------------------------------------------------


func _update_dodge(delta: float) -> void:
	_afterimage_left -= delta
	if _afterimage_left <= 0.0:
		_afterimage_left = CombatRules.AFTERIMAGE_EVERY
		Afterimage.leave(_world(), _figure)
	if _state_time >= CombatRules.DODGE_TIME:
		_dodge_cooldown = CombatRules.DODGE_COOLDOWN
		_figure.speed_scale = 1.0
		_enter(State.FREE)


# --- La garde -------------------------------------------------------------------------------


## La garde se tient tant que la touche est enfoncée (K ou clic droit).
func _update_guard() -> void:
	var wants_guard := Input.is_action_pressed(&"guard") and not _player.frozen
	if wants_guard and state == State.FREE:
		_guard_direction = _player.facing_vector()
		_enter(State.GUARD)
	elif not wants_guard and state == State.GUARD:
		_enter(State.FREE)
	if state == State.GUARD:
		# Il recule ou avance sans se retourner : il garde l'adversaire en face.
		var facing := Figure.facing_of(_guard_direction)
		if has_combat_art():
			if _guard_hit_left <= 0.0:
				_figure.act(&"guard", facing)
		else:
			var moving := _player.velocity.length() > 1.0
			_figure.act(&"walk" if moving else &"idle", facing)


## Vrai si le coup vient de face (dans l'angle couvert par la garde).
func _covers(hit: Hit) -> bool:
	return (-hit.direction).dot(_guard_direction) >= cos(deg_to_rad(CombatRules.GUARD_ANGLE))


# --- Les coups reçus ------------------------------------------------------------------------


func _on_hurt(hit: Hit) -> void:
	if state == State.FAINTED:
		return
	if state == State.GUARD and not hit.unblockable and _covers(hit):
		_block(hit)
		return
	_end_swing()
	_knockback = hit.direction * hit.knockback
	_figure.flash(Palette.RED_EARTH)
	_set_invincible(CombatRules.HURT_INVINCIBLE, true)
	HitStop.freeze(get_tree(), CombatRules.HIT_STOP_HURT)
	Impact.spawn(_world(), hit.position, Impact.Kind.HEAVY, hit.direction)
	Sfx.play(&"hurt")
	var remaining: int = ChapterManager.take_hit(hit.damage)
	hurt.emit(hit)
	if remaining <= 0:
		faint()
		return
	_enter(State.HURT)
	_figure.act(&"hurt" if has_combat_art() else &"idle", Figure.facing_of(-hit.direction))


## La garde arrête le coup. Levée au bon moment, c'est une parade parfaite : l'attaquant est
## déséquilibré (il lit hit.parried), et le héros ne recule pas.
func _block(hit: Hit) -> void:
	hit.blocked = true
	hit.parried = _state_time <= CombatRules.PARRY_WINDOW
	if hit.parried:
		HitStop.freeze(get_tree(), CombatRules.HIT_STOP_PARRY)
		Sfx.play(&"parry")
	else:
		_knockback = hit.direction * hit.knockback * CombatRules.GUARD_PUSH
		Sfx.play(&"guard")
	Impact.spawn(_world(), hit.position, Impact.Kind.PARRY if hit.parried else Impact.Kind.GUARD, -hit.direction)
	if has_combat_art():
		_guard_hit_left = _length_of(&"guard_hit_down")
		_figure.act(&"guard_hit", Figure.facing_of(_guard_direction))
		_figure.frame = 0
	guarded.emit(hit)


## Le héros s'évanouit, à bout de souffle (un coup de trop, ou un fady brisé de trop). La carte
## le ramène ensuite chez Bebe Soa, et revive() le relève.
func faint() -> void:
	if state == State.FAINTED:
		return
	_end_swing()
	_enter(State.FAINTED)
	_set_invincible(0.0, false)
	_body.invincible = true
	_figure.speed_scale = 1.0
	if has_combat_art():
		# À genoux, puis assis, le bâton tombé à côté de lui (l'animation s'arrête assise).
		_figure.act(&"faint", _figure.facing)
	else:
		_figure.act(&"sleep_sit", &"down")
	_stars.show()
	fainted.emit()


func _set_invincible(duration: float, blinking: bool) -> void:
	_invincible_left = duration
	_blinking = blinking
	_body.invincible = duration > 0.0
	if not blinking:
		_figure.self_modulate.a = 1.0


func _update_invincibility(delta: float) -> void:
	if _invincible_left <= 0.0 or state == State.FAINTED:
		return
	_invincible_left -= delta
	if _invincible_left <= 0.0:
		_set_invincible(0.0, false)
	elif _blinking:
		var shown := int(_invincible_left / CombatRules.BLINK_EVERY) % 2 == 0
		_figure.self_modulate.a = 1.0 if shown else 0.35


# --- Commun ---------------------------------------------------------------------------------


func _enter(new_state: State) -> void:
	if state == State.DODGE and new_state != State.DODGE:
		_figure.speed_scale = 1.0
	if new_state != State.FREE and new_state != State.FAINTED:
		_alert_left = CombatRules.ALERT_TIME
	state = new_state
	_state_time = 0.0
	queue_redraw()


## Le monde, où l'on pose les éclats et les silhouettes (ils ne suivent pas le héros).
func _world() -> Node:
	return _player.get_parent()


## La durée d'une animation du héros, en secondes (ses images divisées par sa cadence).
func _length_of(animation_name: StringName) -> float:
	var frames := _figure.sprite_frames
	if frames == null or not frames.has_animation(animation_name):
		return 0.0
	return frames.get_frame_count(animation_name) / maxf(frames.get_animation_speed(animation_name), 1.0)


## En garde, sans planche de combat : le bâton tenu en travers, devant le héros.
func _draw() -> void:
	if state != State.GUARD or has_combat_art():
		return
	var across := _guard_direction.orthogonal() * 14.0
	var center := _guard_direction * 10.0
	draw_line(center - across, center + across, Palette.INK, SwingTrail.STICK_WIDTH + 2.0 * PixelArt.SCALE)
	draw_line(center - across, center + across, SwingTrail.WOOD, SwingTrail.STICK_WIDTH)
