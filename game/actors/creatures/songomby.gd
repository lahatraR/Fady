class_name Songomby
extends Fighter
## Le songomby, la grande bête des contes, dans la clairière du bois sacré : le boss du
## chapitre 1 (lot 8b). Il n'apparaît qu'une fois les razana apaisés, au jugement : nommer les
## fady ouvre le dernier affrontement (conception RPG, section 2).
##
## Trois attaques, chacune annoncée par sa préparation (tele_...) :
## - de loin, la charge : la garde l'arrête, une parade au bon moment le déséquilibre ; dans
##   un arbre ou un rocher, il s'étourdit ;
## - à mi-distance, il pond un nuage qui gratte (lay_cloud), qui dérive vers le héros ;
## - de près, il piétine : une onde au sol qui s'élargit. Elle ne se pare pas : il faut
##   l'esquiver.
##
## Le monde compte : si la région est en colère (tody haut), il entre à mi-courage dans une
## seconde phase, plus sombre et plus vive (songomby_phase2). À bout de courage, il se calme si
## le monde est en paix ; sinon il s'enfuit dans la forêt, toujours en colère.
##
## Tous les réglages sont dans CombatRules (SONGOMBY_...).

## Il entre dans sa seconde phase.
signal enraged

enum State {
	WAIT, ## Il attend au milieu de la clairière.
	ALERT, ## Il a vu le héros.
	APPROACH, ## Il avance vers le héros.
	TELEGRAPH, ## Il prépare une attaque (charge, nuage, piétinement).
	CHARGE, ## Il charge tout droit.
	LAY, ## Il pond le nuage.
	STOMP, ## Il piétine.
	RECOVER, ## Il souffle : il est à découvert.
	HURT, ## Touché.
	STAGGER, ## Déséquilibré (parade) ou étourdi (obstacle).
	CALM, ## Le monde en paix : il se calme, et s'en va.
	FLEE, ## Le monde en colère : il s'enfuit.
	GONE, ## Parti.
}

enum Move { CHARGE, LAY, STOMP }

const PHASE2_MODEL := "songomby_phase2"
## Une charge qui avance moins vite que cette part de sa vitesse s'est écrasée contre un obstacle.
const CRASH_SPEED := 0.35
const CLOUD_HEIGHT := 40.0

var state := State.WAIT
## Vrai dans sa seconde phase.
var enraged_phase := false

var _aim := Vector2.DOWN
var _move := Move.CHARGE
var _move_done := false
var _flee_direction := Vector2.RIGHT
var _stagger_time := 0.0

@onready var _charge: Hitbox = $Charge


func _ready() -> void:
	super()
	courage = CombatRules.SONGOMBY_COURAGE
	_charge.landed.connect(_on_charge_landed)
	_fit_boxes(_figure.action, _figure.facing)


func is_present() -> bool:
	return state < State.CALM


func _physics_process(delta: float) -> void:
	_find_player()
	if state == State.GONE:
		return
	_state_time += delta
	_damp_knockback(delta)
	var pace := CombatRules.SONGOMBY_PHASE2_SPEED if enraged_phase else 1.0
	match state:
		State.WAIT:
			velocity = Vector2.ZERO
			if _hero_within(CombatRules.SONGOMBY_NOTICE_RADIUS, CombatRules.SONGOMBY_GIVE_UP_RADIUS):
				_enter(State.ALERT)
				_play(&"idle", _to_hero())
				_pop_alert(&"boar_squeal")
				noticed.emit()
		State.ALERT:
			velocity = Vector2.ZERO
			if _state_time >= 0.8:
				_alert.hide()
				_enter(State.APPROACH)
		State.APPROACH:
			_approach(pace)
		State.TELEGRAPH:
			velocity = _knockback
			if _move == Move.CHARGE:
				# Il suit le héros des yeux jusqu'au dernier moment.
				_aim = _to_hero().normalized() if _player != null else _aim
			if _state_time >= _duration_of(_telegraph_of(_move)) / pace:
				_attack()
		State.CHARGE:
			velocity = _aim * CombatRules.SONGOMBY_CHARGE_SPEED * pace
			_raise_dust(delta, -_aim * 30.0, 0.1)
		State.LAY:
			velocity = _knockback
			if not _move_done and _state_time >= _frame_time(&"lay", 1):
				_move_done = true
				_lay_cloud()
			if _state_time >= _duration_of(&"lay"):
				_recover()
		State.STOMP:
			velocity = _knockback
			if not _move_done and _state_time >= _frame_time(&"stomp", 1):
				_move_done = true
				_stomp()
			if _state_time >= _duration_of(&"stomp"):
				_recover()
		State.RECOVER:
			velocity = _knockback
			if _state_time >= CombatRules.SONGOMBY_RECOVER_TIME / pace:
				_enter(State.APPROACH)
		State.HURT:
			velocity = _knockback
			if _state_time >= CombatRules.SONGOMBY_HURT_TIME:
				_after_hurt()
		State.STAGGER:
			velocity = _knockback
			if _state_time >= _stagger_time:
				_stars.hide()
				_enter(State.APPROACH)
		State.CALM:
			velocity = Vector2.ZERO
		State.FLEE:
			velocity = _flee_direction * CombatRules.SONGOMBY_FLEE_SPEED
			if _state_time >= CombatRules.SONGOMBY_FLEE_TIME:
				_enter(State.GONE)
				_vanish()
				return
	move_and_slide()
	if state == State.CHARGE:
		_check_charge()


# --- Les attaques ---------------------------------------------------------------------------


## Il avance, puis choisit son attaque selon la distance.
func _approach(pace: float) -> void:
	if not _hero_available():
		velocity = Vector2.ZERO
		_play(&"idle", Vector2.ZERO)
		return
	var to_hero := _to_hero()
	var distance := to_hero.length()
	var rested := _state_time >= 0.5 / pace
	if rested and distance <= CombatRules.SONGOMBY_STOMP_DISTANCE:
		_prepare(Move.STOMP)
	elif rested and distance >= CombatRules.SONGOMBY_CHARGE_DISTANCE:
		_prepare(Move.CHARGE)
	elif _state_time >= 1.4 / pace:
		_prepare(Move.LAY)
	else:
		velocity = to_hero.normalized() * CombatRules.SONGOMBY_WALK_SPEED * pace + _knockback
		_play(&"move", to_hero)


func _prepare(move: Move) -> void:
	_move = move
	_aim = _to_hero().normalized()
	_enter(State.TELEGRAPH)
	_play(_telegraph_of(move), _aim)
	Sfx.play(&"boar_snort" if move == Move.CHARGE else &"boar_grunt")


func _attack() -> void:
	_move_done = false
	match _move:
		Move.CHARGE:
			_enter(State.CHARGE)
			_play(&"charge", _aim)
			_charge.activate(CombatRules.SONGOMBY_CHARGE_DAMAGE, CombatRules.SONGOMBY_CHARGE_KNOCKBACK, &"charge")
		Move.LAY:
			_enter(State.LAY)
			_play(&"lay", _aim)
		Move.STOMP:
			_enter(State.STOMP)
			_play(&"stomp", _aim)


## Le nuage qui gratte : il dérive lentement vers le héros, et reste un moment.
func _lay_cloud() -> void:
	Sfx.play(&"cloth")
	for side: int in [-1, 1]:
		var direction := _aim.rotated(deg_to_rad(25.0 * side))
		Projectile.launch(get_parent(), global_position + direction * 40.0, &"lay_cloud",
				direction * CombatRules.SONGOMBY_CLOUD_SPEED, CombatRules.SONGOMBY_CLOUD_DAMAGE,
				CombatRules.SONGOMBY_CLOUD_KNOCKBACK, CLOUD_HEIGHT).lasting(CombatRules.SONGOMBY_CLOUD_TIME, 1.4)


## Le piétinement : une onde au sol, autour de lui, qui s'élargit. Elle ne se pare pas.
func _stomp() -> void:
	Sfx.play(&"hit")
	Impact.spawn(get_parent(), global_position, Impact.Kind.DUST)
	Projectile.launch(get_parent(), global_position, &"stomp_ring", Vector2.ZERO,
			CombatRules.SONGOMBY_STOMP_DAMAGE, CombatRules.SONGOMBY_STOMP_KNOCKBACK, 0.0).unblockable().lasting(
			CombatRules.SONGOMBY_STOMP_TIME, CombatRules.SONGOMBY_STOMP_GROW)


## Une charge freinée par un obstacle s'est écrasée : il s'étourdit. Trop longue, elle
## s'arrête d'elle-même.
func _check_charge() -> void:
	if get_real_velocity().length() < CombatRules.SONGOMBY_CHARGE_SPEED * CRASH_SPEED and _state_time > 0.08:
		_charge.deactivate()
		Sfx.play(&"hit")
		Impact.spawn(get_parent(), global_position + _aim * 30.0, Impact.Kind.DUST)
		_knockback = -_aim * 140.0
		_stagger(CombatRules.SONGOMBY_STAGGER_TIME)
	elif _state_time >= CombatRules.SONGOMBY_CHARGE_TIME:
		_recover()


func _recover() -> void:
	_charge.deactivate()
	_enter(State.RECOVER)
	_play(&"idle", _aim)


func _on_charge_landed(_hurtbox: Hurtbox, hit: Hit) -> void:
	_charge.deactivate()
	if hit.parried:
		_knockback = -_aim * 180.0
		_stagger(CombatRules.SONGOMBY_STAGGER_TIME)
	else:
		_knockback = -_aim * (140.0 if hit.blocked else 40.0)
		_recover()


func _stagger(duration: float) -> void:
	_enter(State.STAGGER)
	_stagger_time = duration
	_stars.show()
	_play(&"hurt", _aim)


func _on_hurt(hit: Hit) -> void:
	if not is_present():
		return
	_lose_courage(hit, &"boar_hurt")
	_knockback = hit.direction * hit.knockback * CombatRules.SONGOMBY_WEIGHT
	if state in [State.CHARGE, State.STAGGER, State.LAY, State.STOMP] and courage > 0:
		# Lancé ou étourdi, il ne s'arrête pas pour un coup de bâton.
		_check_phase()
		return
	_charge.deactivate()
	_clear_marks()
	_enter(State.HURT)
	_play(&"hurt", -hit.direction)


func _after_hurt() -> void:
	if courage <= 0:
		_end_fight()
		return
	_check_phase()
	_enter(State.APPROACH)


## À mi-courage, si la région est en colère, il entre dans sa seconde phase.
func _check_phase() -> void:
	if enraged_phase or courage > CombatRules.SONGOMBY_COURAGE / 2 or _region_tier() < CombatRules.SONGOMBY_PHASE2_TIER:
		return
	enraged_phase = true
	model = PHASE2_MODEL
	_figure.show_foe(PHASE2_MODEL)
	_figure.flash(Palette.FADY_RED, 0.4)
	Sfx.play(&"world_changes")
	enraged.emit()


# --- La fin du combat -----------------------------------------------------------------------


## À bout de courage : il se calme si le monde est en paix, sinon il s'enfuit.
func _end_fight() -> void:
	_charge.deactivate()
	_clear_marks()
	_body.invincible = true
	if _region_tier() == TodyRules.Tier.AT_PEACE:
		_enter(State.CALM)
		_play(&"calm", _to_hero() if _player != null else Vector2.ZERO)
		Sfx.play(&"breath_restored")
		var tween := create_tween()
		tween.tween_interval(_duration_of(&"calm") + 1.5)
		tween.tween_property(self, "modulate:a", 0.0, 1.2)
		ended.emit(&"calm")
		EventBus.foe_overcome.emit(&"songomby", &"calm")
	else:
		_enter(State.FLEE)
		var away := -_to_hero() if _player != null else Vector2.UP
		_flee_direction = away.normalized() if away != Vector2.ZERO else Vector2.UP
		_play(&"flee", _flee_direction)
		Sfx.play(&"boar_squeal")
		create_tween().tween_property(self, "modulate:a", 0.0, CombatRules.SONGOMBY_FLEE_TIME).set_ease(Tween.EASE_IN)
		ended.emit(&"flee")
		EventBus.foe_overcome.emit(&"songomby", &"flee")


## Le palier de colère de la région où se trouve le héros.
func _region_tier() -> TodyRules.Tier:
	var region: StringName = _player.location if _player != null else &"east_forest"
	return TodyManager.tier_of(region)


static func _telegraph_of(move: Move) -> StringName:
	match move:
		Move.CHARGE:
			return &"tele_charge"
		Move.LAY:
			return &"tele_lay"
	return &"tele_stomp"


func _enter(new_state: State) -> void:
	state = new_state
	_state_time = 0.0


## Les zones de combat suivent le dessin ; sa charge prend la zone de la charge.
func _fit_boxes(action: StringName, facing: StringName) -> void:
	super(action, facing)
	_fit(_charge, FoeSheet.hitbox(model, &"charge", facing))
