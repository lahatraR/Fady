class_name Raider
extends Fighter
## Un pilleur de tombeaux, sur la berge, le jour (lot 8b) : au bâton ou à la fronde. Un
## humain qui profane : on le met hors de combat, jamais à mort.
##
## Sa conduite :
## - il traîne près de ses outils ; s'il voit le héros, il crie (« ! ») et vient à lui ;
## - au bâton, il s'approche, lève son bâton (sa préparation) et frappe ; à la fronde, il garde
##   ses distances, fait tourner sa fronde et tire une pierre. La garde arrête les deux ; parer
##   le bâton au bon moment le déséquilibre ;
## - à bout de courage, il se rend, à genoux. Le héros a un moment pour le ligoter (E) : ligoté,
##   il avoue qui le paie (la carte affiche sa réplique). Sinon, il s'enfuit.
##
## Tous les réglages sont dans CombatRules (RAIDER_...).

## Il s'est rendu : il attend, à genoux.
signal surrendered

enum Weapon {
	STAFF, ## Au bâton : de près.
	SLING, ## À la fronde : de loin.
}

enum State {
	ROAM, ## Il traîne près de ses outils.
	ALERT, ## Il a vu le héros : il crie.
	APPROACH, ## Il vient à portée.
	TELEGRAPH, ## Le bâton levé, la fronde qui tourne.
	ATTACK, ## Le coup part.
	RECOVER, ## Il se remet en garde.
	HURT, ## Touché, il recule.
	STAGGER, ## Déséquilibré par une parade.
	SURRENDER, ## À genoux : il attend qu'on le ligote.
	BOUND, ## Ligoté : le combat est fini pour lui.
	FLEE, ## Il s'enfuit.
	GONE, ## Parti.
}

const SPOT_SCENE := preload("res://world/prologue/spot.tscn")
## La pierre part à la hauteur de la main.
const STONE_HEIGHT := 30.0

@export var weapon := Weapon.STAFF
## De près (au bâton) : à quelle distance du héros il frappe. La corde du voleur de zébus
## (lot 9) porte plus loin qu'un bâton.
@export var reach: float = CombatRules.RAIDER_STAFF_REACH

var state := State.ROAM

var _aim := Vector2.DOWN
var _stone_sent := false
var _flee_direction := Vector2.RIGHT
## Le « E : Ligoter », quand il s'est rendu.
var _bind_spot: Interactable

## Le bâton (seulement pour le pilleur au bâton).
@onready var _staff: Hitbox = get_node_or_null(^"Staff") as Hitbox


func _ready() -> void:
	super()
	courage = CombatRules.RAIDER_COURAGE
	if _staff != null:
		_staff.landed.connect(_on_staff_landed)
	_fit_boxes(_figure.action, _figure.facing)


## Vrai tant qu'il se bat (ni rendu, ni ligoté, ni enfui).
func is_present() -> bool:
	return state < State.SURRENDER


## Vrai s'il est à genoux, prêt à être ligoté.
func has_surrendered() -> bool:
	return state == State.SURRENDER


func _physics_process(delta: float) -> void:
	_find_player()
	if state == State.GONE or state == State.BOUND:
		return
	_state_time += delta
	_damp_knockback(delta)
	match state:
		State.ROAM:
			if _hero_within(CombatRules.RAIDER_NOTICE_RADIUS, CombatRules.RAIDER_GIVE_UP_RADIUS):
				_enter(State.ALERT)
				_play(&"idle", _to_hero())
				_pop_alert(&"boar_grunt")
				noticed.emit()
			else:
				_wander(delta, CombatRules.RAIDER_ROAM_RADIUS, CombatRules.RAIDER_ROAM_SPEED, CombatRules.RAIDER_RUN_SPEED)
		State.ALERT:
			velocity = Vector2.ZERO
			if _state_time >= CombatRules.RAIDER_ALERT_TIME:
				_alert.hide()
				_enter(State.APPROACH)
		State.APPROACH:
			_approach()
		State.TELEGRAPH:
			velocity = _knockback
			if _state_time >= CombatRules.RAIDER_TELEGRAPH_TIME:
				_strike()
		State.ATTACK:
			_attack()
		State.RECOVER:
			velocity = _knockback
			if _state_time >= CombatRules.RAIDER_RECOVER_TIME:
				_enter(State.APPROACH)
		State.HURT:
			velocity = _knockback
			if _state_time >= CombatRules.RAIDER_HURT_TIME:
				if courage <= 0:
					_surrender()
				else:
					_enter(State.APPROACH)
		State.STAGGER:
			velocity = _knockback
			if _state_time >= CombatRules.RAIDER_STAGGER_TIME:
				_stars.hide()
				_enter(State.APPROACH)
		State.SURRENDER:
			velocity = Vector2.ZERO
			if _state_time >= CombatRules.RAIDER_SURRENDER_TIME:
				_flee()
		State.FLEE:
			velocity = _flee_direction * CombatRules.RAIDER_FLEE_SPEED
			if _state_time >= CombatRules.RAIDER_FLEE_TIME:
				_enter(State.GONE)
				_vanish()
				return
	move_and_slide()


# --- Le combat ------------------------------------------------------------------------------


## Il vient à portée : tout près au bâton, à distance à la fronde (il recule si le héros
## s'approche trop).
func _approach() -> void:
	if not _hero_within(CombatRules.RAIDER_GIVE_UP_RADIUS, CombatRules.RAIDER_GIVE_UP_RADIUS):
		_staff_off()
		_alert.hide()
		_go_home()
		_enter(State.ROAM)
		return
	var to_hero := _to_hero()
	var wanted := reach if weapon == Weapon.STAFF else CombatRules.RAIDER_SLING_DISTANCE
	var gap := to_hero.length() - wanted
	if absf(gap) <= (8.0 if weapon == Weapon.STAFF else 50.0) or (weapon == Weapon.STAFF and gap < 0.0):
		_aim = to_hero.normalized()
		_enter(State.TELEGRAPH)
		_play(&"telegraph", _aim)
		return
	velocity = to_hero.normalized() * signf(gap) * CombatRules.RAIDER_RUN_SPEED + _knockback
	_play(&"move", velocity)


func _strike() -> void:
	_enter(State.ATTACK)
	_stone_sent = false
	_play(&"attack", _aim)
	if _staff != null:
		_staff.activate(CombatRules.RAIDER_STAFF_DAMAGE, CombatRules.RAIDER_STAFF_KNOCKBACK, &"staff")
	Sfx.play(&"swing")


## Au bâton, un petit pas en avant pendant le coup ; à la fronde, la pierre part dès la
## première image.
func _attack() -> void:
	if weapon == Weapon.STAFF:
		velocity = _aim * CombatRules.RAIDER_STAFF_LUNGE + _knockback
	else:
		velocity = _knockback
		if not _stone_sent:
			_stone_sent = true
			Projectile.launch(get_parent(), global_position + _aim * 14.0, &"stone",
					_aim * CombatRules.RAIDER_STONE_SPEED, CombatRules.RAIDER_STONE_DAMAGE,
					CombatRules.RAIDER_STONE_KNOCKBACK, STONE_HEIGHT).lasting(1.2)
	if _state_time >= _duration_of(&"attack"):
		_staff_off()
		_enter(State.RECOVER)
		_play(&"idle", _aim)


## Son bâton a touché : arrêté par la garde, il recule ; paré, il est déséquilibré.
func _on_staff_landed(_hurtbox: Hurtbox, hit: Hit) -> void:
	_staff_off()
	if hit.parried:
		_knockback = -_aim * 200.0
		_enter(State.STAGGER)
		_stars.show()
		_play(&"hurt", _aim)
	elif hit.blocked:
		_knockback = -_aim * 160.0


func _on_hurt(hit: Hit) -> void:
	if not is_present():
		return
	_lose_courage(hit, &"hit")
	_knockback = hit.direction * hit.knockback
	if state == State.STAGGER and courage > 0:
		# Déséquilibré, il le reste : le joueur peut enchaîner.
		return
	_staff_off()
	_clear_marks()
	_enter(State.HURT)
	_play(&"hurt", -hit.direction)


# --- La fin du combat -----------------------------------------------------------------------


## À bout de courage, il se rend : à genoux, les mains levées. « E : Ligoter » apparaît.
func _surrender() -> void:
	_enter(State.SURRENDER)
	_staff_off()
	_body.invincible = true
	_play(&"surrender", _to_hero() if _player != null else Vector2.ZERO)
	_bind_spot = SPOT_SCENE.instantiate() as Interactable
	_bind_spot.name = "Bind"
	_bind_spot.prompt = GameText.RAIDER_BIND
	_bind_spot.interacted.connect(_on_bind)
	add_child(_bind_spot)
	surrendered.emit()


func _on_bind(_player_who_binds: Player) -> void:
	if state != State.SURRENDER:
		return
	_remove_bind_spot()
	_enter(State.BOUND)
	velocity = Vector2.ZERO
	_play(&"bound", Vector2.ZERO)
	Sfx.play(&"cloth")
	ended.emit(&"bound")
	EventBus.foe_overcome.emit(StringName(model), &"bound")


## Personne ne l'a ligoté : il détale, loin du héros.
func _flee() -> void:
	_remove_bind_spot()
	_enter(State.FLEE)
	var away := -_to_hero() if _player != null else global_position - home
	_flee_direction = away.normalized() if away != Vector2.ZERO else Vector2.RIGHT
	_play(&"flee", _flee_direction)
	create_tween().tween_property(self, "modulate:a", 0.0, CombatRules.RAIDER_FLEE_TIME).set_ease(Tween.EASE_IN)
	ended.emit(&"flee")
	EventBus.foe_overcome.emit(StringName(model), &"flee")


func _remove_bind_spot() -> void:
	if _bind_spot != null:
		_bind_spot.queue_free()
		_bind_spot = null


# --- Commun ---------------------------------------------------------------------------------


func _staff_off() -> void:
	if _staff != null:
		_staff.deactivate()


func _enter(new_state: State) -> void:
	state = new_state
	_state_time = 0.0


## Les zones de combat suivent le dessin ; son bâton prend la zone de l'attaque.
func _fit_boxes(action: StringName, facing: StringName) -> void:
	super(action, facing)
	if _staff != null:
		_fit(_staff, FoeSheet.hitbox(model, &"attack", facing))
