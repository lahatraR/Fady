class_name Boar
extends CharacterBody2D
## Un lambo, le sanglier sauvage de la forêt : le premier adversaire du jeu (une créature).
## On ne le tue pas : quand il a perdu courage, il s'enfuit dans les fourrés, et revient plus
## tard dans son coin.
##
## Sa vie, en boucle :
## - il flâne autour de son coin (home) ;
## - s'il voit le héros, il s'arrête et grogne (un « ! » au-dessus de lui), puis trotte vers lui ;
## - assez près, il gratte le sol, la tête baissée : c'est la préparation, bien visible. Un peu
##   avant de partir, il fixe sa direction (un éclat ocre) : on peut encore l'esquiver de côté ;
## - il charge tout droit. Touché par sa charge, le héros perd un souffle ;
## - après la charge, il souffle un instant : c'est le moment de frapper.
## Une parade au bon moment le déséquilibre ; une charge dans un arbre l'étourdit. Pendant sa
## charge, les coups ne l'arrêtent pas (ils lui coûtent quand même du courage).
##
## Son dessin et ses zones de combat viennent du lot 8b (foes/wild_boar/) : la zone où on le
## touche (Body) et celle de ses défenses (Tusks) suivent l'animation et la direction jouées.
## Tous les réglages sont dans CombatRules (BOAR_...).

## Il a vu le héros et va l'attaquer.
signal noticed
## Il a reçu un coup de bâton.
signal struck(hit: Hit)
## Sa charge s'est écrasée contre un arbre ou un mur.
signal crashed
## Il a perdu courage et s'enfuit.
signal fled

enum State {
	ROAM, ## Il flâne autour de son coin.
	ALERT, ## Il a vu le héros : il grogne, immobile.
	APPROACH, ## Il trotte vers le héros.
	WINDUP, ## Il gratte le sol : la charge se prépare.
	CHARGE, ## Il charge tout droit.
	RECOVER, ## Il souffle, après la charge : il est à découvert.
	HURT, ## Touché, il recule.
	STAGGER, ## Déséquilibré (parade) ou étourdi (arbre) : il ne bouge plus.
	FLEE, ## Il s'enfuit.
	GONE, ## Il est caché dans les fourrés ; il reviendra.
}

## Son modèle dans le lot 8b.
const MODEL := "wild_boar"
## Pendant la préparation et la charge, un nuage de poussière toutes les ... secondes.
const DUST_EVERY := 0.16
## Une charge qui avance moins vite que cette part de sa vitesse s'est écrasée contre quelque
## chose (un arbre, un mur).
const CRASH_SPEED := 0.35
## Le temps d'apparition quand il revient dans son coin.
const RETURN_FADE := 0.6

var state := State.ROAM
## Son courage : chaque coup de bâton lui en coûte ; à zéro, il s'enfuit.
var courage := CombatRules.BOAR_COURAGE
## Son coin : il y flâne, et y revient.
var home := Vector2.ZERO

var _state_time := 0.0
## La durée de l'étourdissement en cours (parade ou arbre).
var _stagger_time := 0.0
var _player: Player
## La direction de la charge (fixée un peu avant de partir).
var _aim := Vector2.RIGHT
var _aim_locked := false
var _knockback := Vector2.ZERO
var _roam_target := Vector2.ZERO
var _roam_pause := 0.0
var _dust_left := 0.0
var _flee_direction := Vector2.RIGHT
var _rng := RandomNumberGenerator.new()

@onready var _figure: Figure = $Figure
@onready var _tusks: Hitbox = $Tusks
@onready var _body: Hurtbox = $Body
@onready var _feet: CollisionShape2D = $Feet
@onready var _stars: DazedStars = $Stars
@onready var _alert: Label = $Alert


func _ready() -> void:
	add_to_group(CombatRules.ENEMY_GROUP)
	home = global_position
	_rng.randomize()
	_roam_target = home
	_alert.hide()
	_body.hurt.connect(_on_hurt)
	_tusks.landed.connect(_on_tusks_landed)
	_fit_boxes(_figure.action, _figure.facing)


## Vrai tant qu'il est là pour se battre (ni enfui, ni caché).
func is_present() -> bool:
	return state != State.FLEE and state != State.GONE


func _physics_process(delta: float) -> void:
	_find_player()
	if state == State.GONE:
		_wait_in_hiding()
		return
	_state_time += delta
	_knockback *= exp(-CombatRules.KNOCKBACK_DAMPING * delta)
	match state:
		State.ROAM:
			_roam(delta)
		State.ALERT:
			velocity = Vector2.ZERO
			if _state_time >= CombatRules.BOAR_ALERT_TIME:
				_alert.hide()
				_enter(State.APPROACH)
		State.APPROACH:
			_approach()
		State.WINDUP:
			_windup(delta)
		State.CHARGE:
			velocity = _aim * CombatRules.BOAR_CHARGE_SPEED
			_raise_dust(delta, -_aim * 10.0)
		State.RECOVER:
			velocity = _knockback
			if _state_time >= CombatRules.BOAR_RECOVER_TIME:
				_enter(State.APPROACH)
		State.HURT:
			velocity = _knockback
			if _state_time >= CombatRules.BOAR_HURT_TIME:
				if courage <= 0:
					_flee()
				else:
					_enter(State.APPROACH)
		State.STAGGER:
			velocity = _knockback
			if _state_time >= _stagger_time:
				_stars.hide()
				_enter(State.APPROACH)
		State.FLEE:
			velocity = _flee_direction * CombatRules.BOAR_FLEE_SPEED
			if _state_time >= CombatRules.BOAR_FLEE_TIME:
				_hide_in_bushes()
				return
	move_and_slide()
	if state == State.CHARGE:
		_check_charge()


# --- Le héros -------------------------------------------------------------------------------


## Le héros, trouvé une fois pour toutes. Le lambo et lui se traversent (aucun ne bloque
## l'autre) : seule la charge touche le héros, par les défenses (Tusks), pas par le corps.
func _find_player() -> void:
	if _player != null:
		return
	_player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	if _player != null:
		add_collision_exception_with(_player)
		_player.add_collision_exception_with(self)


## Vrai si le héros est là pour se battre : ni dans un écran (dialogue, carnet), ni évanoui,
## ni mené par une scène.
func _hero_available() -> bool:
	return (_player != null and not _player.frozen and not _player.is_guided()
			and not _player.combat.is_fainted())


func _to_hero() -> Vector2:
	return _player.global_position - global_position


# --- Les états ------------------------------------------------------------------------------


func _roam(delta: float) -> void:
	if (_hero_available() and _to_hero().length() <= CombatRules.BOAR_NOTICE_RADIUS
			and home.distance_to(_player.global_position) <= CombatRules.BOAR_GIVE_UP_RADIUS):
		_notice()
		return
	if _roam_pause > 0.0:
		_roam_pause -= delta
		velocity = Vector2.ZERO
		_play(&"idle", Vector2.ZERO)
		return
	var to_target := _roam_target - global_position
	if to_target.length() < 4.0:
		# Arrivé : une pause, puis un autre endroit de son coin.
		_roam_pause = _rng.randf_range(1.5, 4.0)
		_roam_target = home + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf() * CombatRules.BOAR_ROAM_RADIUS
		velocity = Vector2.ZERO
		return
	# Loin de son coin (après une poursuite), il y retourne au trot.
	var far := home.distance_to(global_position) > CombatRules.BOAR_ROAM_RADIUS * 1.5
	velocity = to_target.normalized() * (CombatRules.BOAR_TROT_SPEED if far else CombatRules.BOAR_ROAM_SPEED)
	_play(&"move", to_target)


func _notice() -> void:
	_enter(State.ALERT)
	_play(&"idle", _to_hero())
	_alert.show()
	_alert.scale = Vector2.ONE * 0.4
	create_tween().tween_property(_alert, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sfx.play(&"boar_grunt")
	noticed.emit()


func _approach() -> void:
	if not _hero_available() or home.distance_to(_player.global_position) > CombatRules.BOAR_GIVE_UP_RADIUS:
		_calm_down()
		return
	var to_hero := _to_hero()
	if to_hero.length() <= CombatRules.BOAR_CHARGE_DISTANCE:
		_start_windup()
		return
	velocity = to_hero.normalized() * CombatRules.BOAR_TROT_SPEED + _knockback
	_play(&"move", to_hero)


func _start_windup() -> void:
	_enter(State.WINDUP)
	_aim = _to_hero().normalized()
	_aim_locked = false
	_dust_left = 0.0
	_play(&"telegraph", _aim)
	Sfx.play(&"boar_grunt")


func _windup(delta: float) -> void:
	velocity = _knockback
	if not _hero_available():
		_calm_down()
		return
	if not _aim_locked:
		# Il suit le héros des yeux... puis fixe sa direction : c'est le signal pour esquiver.
		_aim = _to_hero().normalized()
		_play(&"telegraph", _aim)
		if _state_time >= CombatRules.BOAR_WINDUP_TIME - CombatRules.BOAR_AIM_LOCK:
			_aim_locked = true
			_figure.flash(Palette.OCHRE, 0.2)
			Sfx.play(&"boar_snort")
	_raise_dust(delta, _aim * 12.0)
	if _state_time >= CombatRules.BOAR_WINDUP_TIME:
		_enter(State.CHARGE)
		_play(&"attack", _aim)
		_tusks.activate(CombatRules.BOAR_CHARGE_DAMAGE, CombatRules.BOAR_CHARGE_KNOCKBACK, &"charge")


## Après avoir bougé : une charge freinée par un obstacle s'est écrasée ; une charge trop
## longue s'arrête d'elle-même.
func _check_charge() -> void:
	if get_real_velocity().length() < CombatRules.BOAR_CHARGE_SPEED * CRASH_SPEED and _state_time > 0.05:
		_tusks.deactivate()
		Sfx.play(&"hit")
		Impact.spawn(get_parent(), global_position + _aim * 16.0, Impact.Kind.DUST)
		Impact.spawn(get_parent(), global_position + _aim * 16.0 + Vector2(0.0, -12.0), Impact.Kind.HEAVY, -_aim)
		_knockback = -_aim * 120.0
		_stagger(CombatRules.BOAR_DAZE_TIME)
		crashed.emit()
	elif _state_time >= CombatRules.BOAR_CHARGE_TIME:
		_tusks.deactivate()
		_enter(State.RECOVER)
		_play(&"idle", _aim)


## Sa charge a touché le héros : elle s'arrête là. Arrêtée par une garde, il recule ; parée
## au bon moment, il est déséquilibré.
func _on_tusks_landed(_hurtbox: Hurtbox, hit: Hit) -> void:
	_tusks.deactivate()
	if hit.parried:
		_knockback = -_aim * 220.0
		_stagger(CombatRules.BOAR_STAGGER_TIME)
	elif hit.blocked:
		_knockback = -_aim * 180.0
		_enter(State.RECOVER)
		_play(&"idle", _aim)
	else:
		_enter(State.RECOVER)
		_play(&"idle", _aim)


func _stagger(duration: float) -> void:
	_enter(State.STAGGER)
	_stagger_time = duration
	_stars.show()
	_play(&"hurt", _aim)


func _on_hurt(hit: Hit) -> void:
	if not is_present():
		return
	courage = maxi(courage - hit.damage, 0)
	_figure.flash()
	Sfx.play(&"boar_hurt")
	struck.emit(hit)
	if state == State.CHARGE and courage > 0:
		# Lancé, il ne s'arrête pas pour un coup de bâton.
		return
	_knockback = hit.direction * hit.knockback
	if state == State.STAGGER and courage > 0:
		# Étourdi, il le reste : le joueur peut enchaîner.
		return
	_tusks.deactivate()
	_stars.hide()
	_alert.hide()
	_enter(State.HURT)
	_play(&"hurt", -hit.direction)


## Le héros n'est plus là pour se battre (parti loin, dans un écran, évanoui) : il retourne à
## son coin.
func _calm_down() -> void:
	_tusks.deactivate()
	_alert.hide()
	_roam_pause = 0.0
	_roam_target = home
	_enter(State.ROAM)


func _flee() -> void:
	_enter(State.FLEE)
	_tusks.deactivate()
	_stars.hide()
	_body.invincible = true
	# Loin du héros ; s'il n'est pas là, loin de son coin.
	var away := -_to_hero() if _player != null else global_position - home
	_flee_direction = away.normalized() if away != Vector2.ZERO else Vector2.RIGHT
	_play(&"flee", _flee_direction)
	Sfx.play(&"boar_squeal")
	create_tween().tween_property(self, "modulate:a", 0.0, CombatRules.BOAR_FLEE_TIME).set_ease(Tween.EASE_IN)
	fled.emit()
	EventBus.foe_driven_off.emit(StringName(MODEL))


## Disparu dans les fourrés : il ne se montre plus, ne heurte plus rien.
func _hide_in_bushes() -> void:
	_enter(State.GONE)
	hide()
	_feet.set_deferred(&"disabled", true)
	velocity = Vector2.ZERO


## Caché, il attend son heure : il revient dans son coin quand le héros n'est pas tout près.
func _wait_in_hiding() -> void:
	_state_time += get_physics_process_delta_time()
	if _state_time < CombatRules.BOAR_RETURN_TIME:
		return
	if _player != null and _player.global_position.distance_to(home) < CombatRules.BOAR_RETURN_DISTANCE:
		return
	global_position = home
	courage = CombatRules.BOAR_COURAGE
	_body.invincible = false
	_feet.set_deferred(&"disabled", false)
	show()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, RETURN_FADE)
	_calm_down()


# --- Commun ---------------------------------------------------------------------------------


func _enter(new_state: State) -> void:
	state = new_state
	_state_time = 0.0


## Joue une animation, tourné vers direction (ou sans se retourner si direction est nulle).
func _play(action: StringName, direction: Vector2) -> void:
	var facing := _figure.facing if direction == Vector2.ZERO else Figure.facing_of(direction)
	_figure.act(action, facing)
	_fit_boxes(action, facing)


## Les zones de combat suivent le dessin : celles du lot 8b pour cette animation et cette
## direction. Les défenses (Tusks) prennent la zone de l'attaque : elles ne servent qu'à la charge.
func _fit_boxes(action: StringName, facing: StringName) -> void:
	_fit(_body, FoeSheet.hurtbox(MODEL, action, facing))
	_fit(_tusks, FoeSheet.hitbox(MODEL, &"attack", facing))


static func _fit(area: Area2D, box: Rect2) -> void:
	if not box.has_area():
		return
	area.position = box.get_center()
	var shape := (area.get_node(^"Shape") as CollisionShape2D).shape as RectangleShape2D
	shape.size = box.size


## La poussière des sabots, à intervalles réguliers, à cet endroit (par rapport aux pieds).
func _raise_dust(delta: float, where: Vector2) -> void:
	_dust_left -= delta
	if _dust_left <= 0.0:
		_dust_left = DUST_EVERY
		Impact.spawn(get_parent(), global_position + where, Impact.Kind.DUST)
