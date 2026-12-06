class_name Lalomena
extends Fighter
## Le lalomena, la bête de la rivière des contes, sur la berge, la nuit (lot 8b) : le
## mini-boss du chapitre. On ne le tue pas : à bout de courage, il replonge dans la rivière.
##
## Sa conduite :
## - il garde la rive ; s'il voit le héros, il mugit (« ! ») et avance vers lui, lourdement ;
## - de près, il baisse la tête (sa préparation) et charge : la garde l'arrête, une parade au
##   bon moment le déséquilibre ;
## - de loin, il se dresse et soulève trois vagues en éventail : elles ne se parent pas, il
##   faut les esquiver ;
## - après chaque attaque, il souffle un instant : c'est le moment de frapper. Il est lourd :
##   les coups le font peu reculer, et ne l'arrêtent pas pendant sa charge.
##
## Tous les réglages sont dans CombatRules (LALOMENA_...).

enum State {
	ROAM, ## Il garde la rive.
	ALERT, ## Il a vu le héros : il mugit.
	APPROACH, ## Il avance vers le héros.
	TELEGRAPH, ## Il se prépare : tête baissée (charge) ou dressé (vagues).
	CHARGE, ## Il charge tout droit.
	WAVES, ## Il soulève les vagues.
	RECOVER, ## Il souffle : il est à découvert.
	HURT, ## Touché.
	STAGGER, ## Déséquilibré par une parade.
	FLEE, ## Il replonge dans la rivière.
	GONE, ## Reparti dans l'eau.
}

## Les vagues partent à cette hauteur, un peu devant lui.
const WAVE_HEIGHT := 12.0
const WAVE_AHEAD := 30.0

var state := State.ROAM

var _aim := Vector2.DOWN
## Vrai si l'attaque préparée est la charge (sinon, les vagues).
var _charging := false
var _waves_sent := false

@onready var _horns: Hitbox = $Horns


func _ready() -> void:
	super()
	courage = CombatRules.LALOMENA_COURAGE
	_horns.landed.connect(_on_horns_landed)
	_fit_boxes(_figure.action, _figure.facing)


func is_present() -> bool:
	return state != State.FLEE and state != State.GONE


func _physics_process(delta: float) -> void:
	_find_player()
	if state == State.GONE:
		return
	_state_time += delta
	_damp_knockback(delta)
	match state:
		State.ROAM:
			if _hero_within(CombatRules.LALOMENA_NOTICE_RADIUS, CombatRules.LALOMENA_GIVE_UP_RADIUS):
				_enter(State.ALERT)
				_play(&"idle", _to_hero())
				_pop_alert(&"splash")
				noticed.emit()
			else:
				_wander(delta, CombatRules.LALOMENA_ROAM_RADIUS, CombatRules.LALOMENA_ROAM_SPEED, CombatRules.LALOMENA_WALK_SPEED)
		State.ALERT:
			velocity = Vector2.ZERO
			if _state_time >= 0.7:
				_alert.hide()
				_enter(State.APPROACH)
		State.APPROACH:
			_approach()
		State.TELEGRAPH:
			velocity = _knockback
			if _state_time >= CombatRules.LALOMENA_TELEGRAPH_TIME:
				_attack()
		State.CHARGE:
			velocity = _aim * CombatRules.LALOMENA_CHARGE_SPEED
			_raise_dust(delta, -_aim * 20.0)
			if _state_time >= CombatRules.LALOMENA_CHARGE_TIME:
				_recover()
		State.WAVES:
			velocity = _knockback
			if not _waves_sent and _state_time >= _frame_time(&"attack", 2):
				_waves_sent = true
				_raise_waves()
			if _state_time >= _duration_of(&"attack"):
				_recover()
		State.RECOVER:
			velocity = _knockback
			if _state_time >= CombatRules.LALOMENA_RECOVER_TIME:
				_enter(State.APPROACH)
		State.HURT:
			velocity = _knockback
			if _state_time >= CombatRules.LALOMENA_HURT_TIME:
				if courage <= 0:
					_flee()
				else:
					_enter(State.APPROACH)
		State.STAGGER:
			velocity = _knockback
			if _state_time >= CombatRules.LALOMENA_STAGGER_TIME:
				_stars.hide()
				_enter(State.APPROACH)
		State.FLEE:
			velocity = Vector2(0.0, -40.0)
			if _state_time >= CombatRules.LALOMENA_FLEE_TIME:
				_enter(State.GONE)
				_vanish()
				return
	move_and_slide()


## Il avance ; de près il charge, de loin il soulève les vagues.
func _approach() -> void:
	if not _hero_within(CombatRules.LALOMENA_GIVE_UP_RADIUS, CombatRules.LALOMENA_GIVE_UP_RADIUS):
		_horns.deactivate()
		_alert.hide()
		_go_home()
		_enter(State.ROAM)
		return
	var to_hero := _to_hero()
	var distance := to_hero.length()
	if distance <= CombatRules.LALOMENA_CHARGE_DISTANCE or (_state_time >= 1.2 and distance <= CombatRules.LALOMENA_NOTICE_RADIUS):
		_aim = to_hero.normalized()
		_charging = distance <= CombatRules.LALOMENA_CHARGE_DISTANCE
		_enter(State.TELEGRAPH)
		_play(&"telegraph", _aim)
		Sfx.play(&"boar_snort")
		return
	velocity = to_hero.normalized() * CombatRules.LALOMENA_WALK_SPEED + _knockback
	_play(&"move", to_hero)


func _attack() -> void:
	_play(&"attack", _aim)
	if _charging:
		_enter(State.CHARGE)
		_horns.activate(CombatRules.LALOMENA_CHARGE_DAMAGE, CombatRules.LALOMENA_CHARGE_KNOCKBACK, &"charge")
	else:
		_enter(State.WAVES)
		_waves_sent = false


## Trois vagues en éventail, vers le héros : elles ne se parent pas.
func _raise_waves() -> void:
	Sfx.play(&"splash")
	for side: int in [-1, 0, 1]:
		var direction := _aim.rotated(deg_to_rad(CombatRules.LALOMENA_WAVE_SPREAD * side))
		Projectile.launch(get_parent(), global_position + direction * WAVE_AHEAD, &"river_wave",
				direction * CombatRules.LALOMENA_WAVE_SPEED, CombatRules.LALOMENA_WAVE_DAMAGE,
				CombatRules.LALOMENA_WAVE_KNOCKBACK, WAVE_HEIGHT).unblockable().lasting(CombatRules.LALOMENA_WAVE_TIME)


func _recover() -> void:
	_horns.deactivate()
	_enter(State.RECOVER)
	_play(&"idle", _aim)


## Sa charge a touché : arrêtée par la garde, il recule ; parée, il est déséquilibré.
func _on_horns_landed(_hurtbox: Hurtbox, hit: Hit) -> void:
	_horns.deactivate()
	if hit.parried:
		_knockback = -_aim * 160.0
		_enter(State.STAGGER)
		_stars.show()
		_play(&"hurt", _aim)
	else:
		_knockback = -_aim * (120.0 if hit.blocked else 40.0)
		_recover()


func _on_hurt(hit: Hit) -> void:
	if not is_present():
		return
	_lose_courage(hit, &"boar_hurt")
	_knockback = hit.direction * hit.knockback * CombatRules.LALOMENA_WEIGHT
	if (state == State.CHARGE or state == State.STAGGER) and courage > 0:
		# Lancé, il ne s'arrête pas ; déséquilibré, il le reste.
		return
	_horns.deactivate()
	_clear_marks()
	_enter(State.HURT)
	_play(&"hurt", -hit.direction)


## À bout de courage, il replonge dans la rivière.
func _flee() -> void:
	_enter(State.FLEE)
	_horns.deactivate()
	_clear_marks()
	_body.invincible = true
	_play(&"flee", Vector2.UP)
	Sfx.play(&"splash")
	create_tween().tween_property(self, "modulate:a", 0.0, CombatRules.LALOMENA_FLEE_TIME).set_ease(Tween.EASE_IN)
	ended.emit(&"flee")
	EventBus.foe_overcome.emit(StringName(model), &"flee")


func _enter(new_state: State) -> void:
	state = new_state
	_state_time = 0.0


## Les zones de combat suivent le dessin ; ses cornes prennent la zone de l'attaque.
func _fit_boxes(action: StringName, facing: StringName) -> void:
	super(action, facing)
	_fit(_horns, FoeSheet.hitbox(model, &"attack", facing))
