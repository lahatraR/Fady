class_name Lolo
extends Spirit
## Une lolo, petite lueur de la clairière, la nuit (lot 8b). Elles vont en groupe : chacune
## tourne autour de leur coin, à sa place dans la ronde (orbit_angle).
##
## Sa conduite :
## - elle tourne avec les autres ; si elle voit le héros, elle tourne autour de lui ;
## - de temps en temps, elle grossit et tournoie (sa préparation), puis fonce sur lui ;
## - arrêtée par la garde, elle se calme d'un coup : elle redevient papillon de nuit (« lolo »
##   veut aussi dire papillon, à faire confirmer) et s'envole. Pas besoin d'offrande.
##
## Tous les réglages sont dans CombatRules (LOLO_...).

enum State {
	ORBIT, ## Elle tourne autour de son coin, avec les autres.
	CIRCLE, ## Elle tourne autour du héros.
	TELEGRAPH, ## Elle grossit et tournoie : l'élan se prépare.
	DASH, ## Elle fonce sur le héros.
	GONE, ## Apaisée, elle s'envole.
}

var state := State.ORBIT
## Sa place dans la ronde (en radians) : les lolo d'un groupe se répartissent le cercle.
var orbit_angle := 0.0

var _aim := Vector2.RIGHT
## Le temps avant son prochain élan.
var _rest := 0.0

@onready var _strike: Hitbox = $Strike


func _ready() -> void:
	super()
	unrest = 1
	_rest = CombatRules.LOLO_REST_TIME * _rng.randf_range(0.5, 1.5)
	_strike.landed.connect(_on_strike_landed)


func _physics_process(delta: float) -> void:
	_find_player()
	if state == State.GONE:
		return
	_state_time += delta
	orbit_angle = wrapf(orbit_angle + CombatRules.LOLO_ORBIT_SPEED * delta, 0.0, TAU)
	match state:
		State.ORBIT:
			_fly_to(home + Vector2.from_angle(orbit_angle) * CombatRules.LOLO_ORBIT_RADIUS)
			if _hero_within(CombatRules.LOLO_NOTICE_RADIUS, CombatRules.LOLO_GIVE_UP_RADIUS):
				_enter(State.CIRCLE)
				noticed.emit()
		State.CIRCLE:
			_circle(delta)
		State.TELEGRAPH:
			velocity = Vector2.ZERO
			if _state_time >= CombatRules.LOLO_TELEGRAPH_TIME:
				_enter(State.DASH)
				_play(&"attack", _aim)
				_strike.activate(CombatRules.LOLO_DAMAGE, CombatRules.LOLO_KNOCKBACK, &"lolo")
		State.DASH:
			velocity = _aim * CombatRules.LOLO_DASH_SPEED
			if _state_time >= CombatRules.LOLO_DASH_TIME:
				_strike.deactivate()
				_rest = CombatRules.LOLO_REST_TIME * _rng.randf_range(0.7, 1.4)
				_enter(State.CIRCLE)
	move_and_slide()


## Autour du héros, à sa place dans la ronde ; puis, son repos fini, elle prend son élan.
func _circle(delta: float) -> void:
	if not _hero_within(CombatRules.LOLO_GIVE_UP_RADIUS, CombatRules.LOLO_GIVE_UP_RADIUS):
		_enter(State.ORBIT)
		return
	_fly_to(_player.global_position + Vector2.from_angle(orbit_angle) * CombatRules.LOLO_CIRCLE_RADIUS)
	_rest -= delta
	if _rest <= 0.0:
		_aim = _to_hero().normalized()
		_enter(State.TELEGRAPH)
		_play(&"telegraph", _aim)


## Vole vers sa place : vite quand elle en est loin, en douceur quand elle y arrive.
func _fly_to(target: Vector2) -> void:
	var to_target := target - global_position
	velocity = (to_target * 4.0).limit_length(CombatRules.LOLO_DASH_SPEED * 0.6)
	_play(&"move", to_target)


## Arrêtée par la garde : elle se calme (Spirit), et s'envole aussitôt.
func _on_strike_landed(_hurtbox: Hurtbox, hit: Hit) -> void:
	_strike.deactivate()
	_calm_by(hit)


func _on_soothed() -> void:
	_strike.deactivate()
	_enter(State.GONE)
	_appease()


## Le bâton la traverse (Spirit).
func _on_hurt(_hit: Hit) -> void:
	pass


## Les zones de combat suivent le dessin ; son élan prend la zone de l'attaque.
func _fit_boxes(action: StringName, facing: StringName) -> void:
	super(action, facing)
	_fit(_strike, FoeSheet.hitbox(model, &"attack", facing))


func _enter(new_state: State) -> void:
	state = new_state
	_state_time = 0.0
