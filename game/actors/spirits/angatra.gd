class_name Angatra
extends Spirit
## Un angatra, esprit errant de la clairière, la nuit : une silhouette de brume pâle aux yeux
## qui luisent (lot 8b). Rien de gore : une âme perdue, qu'on aide à trouver le repos.
##
## Sa conduite :
## - il flotte autour de son coin ; s'il voit le héros, il se tient à distance de lui ;
## - il se gonfle, ses yeux passent du bleu au jaune (sa préparation, bien visible), puis il
##   souffle une brume froide droit devant lui ;
## - parer ce souffle le calme (CombatRules.SPIRIT_...) ; esquiver le laisse agité ;
## - calmé, il ne souffle plus : il attend une offrande. E, une offrande en main (des bananes,
##   du miel...) : il se dissipe en brume légère. Sans offrande, il s'agite de nouveau au bout
##   d'un moment.
##
## Tous les réglages sont dans CombatRules (ANGATRA_...).

## Le héros lui a tendu une offrande : il trouve le repos.
signal offered(item: StringName)
## Le héros, les mains vides, s'est approché de lui calmé : il attend une offrande.
signal waiting
## Personne ne lui a rien offert : il s'agite de nouveau.
signal unsettled

enum State {
	DRIFT, ## Il flotte autour de son coin.
	FLOAT, ## Il a vu le héros : il se tient à distance.
	TELEGRAPH, ## Il se gonfle : le souffle se prépare.
	BREATHE, ## Il souffle sa brume froide.
	RECOVER, ## Il reprend son souffle.
	SOOTHED, ## Calmé : il attend une offrande.
	GONE, ## Apaisé, il s'en va.
}

const SPOT_SCENE := preload("res://world/prologue/spot.tscn")
## Le souffle part à cette hauteur (la bouche), un peu devant lui.
const MIST_HEIGHT := 50.0
const MIST_AHEAD := 18.0

var state := State.DRIFT

var _aim := Vector2.RIGHT
var _mist_sent := false
## Le « E : Offrir » qui apparaît quand il est calmé.
var _offer_spot: Interactable


func _ready() -> void:
	super()
	unrest = CombatRules.ANGATRA_UNREST


func _physics_process(delta: float) -> void:
	_find_player()
	if state == State.GONE:
		return
	_state_time += delta
	_damp_knockback(delta)
	match state:
		State.DRIFT:
			if _hero_within(CombatRules.ANGATRA_NOTICE_RADIUS, CombatRules.ANGATRA_GIVE_UP_RADIUS):
				_enter(State.FLOAT)
				noticed.emit()
			else:
				_wander(delta, CombatRules.ANGATRA_DRIFT_RADIUS, CombatRules.ANGATRA_DRIFT_SPEED, CombatRules.ANGATRA_FLOAT_SPEED)
		State.FLOAT:
			_keep_distance()
		State.TELEGRAPH:
			velocity = _knockback
			if _state_time >= CombatRules.ANGATRA_TELEGRAPH_TIME:
				_enter(State.BREATHE)
				_mist_sent = false
				_play(&"attack", _aim)
		State.BREATHE:
			velocity = _knockback
			# La brume part sur la 2e image du souffle (la bouche ouverte).
			if not _mist_sent and _state_time >= _frame_time(&"attack", 1):
				_mist_sent = true
				_breathe()
			if _state_time >= _duration_of(&"attack"):
				_enter(State.RECOVER)
				_play(&"idle", _aim)
		State.RECOVER:
			velocity = _knockback
			if _state_time >= CombatRules.ANGATRA_RECOVER_TIME:
				_enter(State.FLOAT)
		State.SOOTHED:
			_wait_for_offering(delta)
	move_and_slide()


## Il se tient à distance du héros, face à lui ; puis il se prépare à souffler.
func _keep_distance() -> void:
	if not _hero_within(CombatRules.ANGATRA_GIVE_UP_RADIUS, CombatRules.ANGATRA_GIVE_UP_RADIUS):
		_go_home()
		_enter(State.DRIFT)
		return
	var from_hero := -_to_hero()
	var wanted := _player.global_position + from_hero.normalized() * CombatRules.ANGATRA_KEEP_DISTANCE
	var to_wanted := wanted - global_position
	velocity = to_wanted.limit_length(CombatRules.ANGATRA_FLOAT_SPEED) if to_wanted.length() > 6.0 else Vector2.ZERO
	velocity += _knockback
	_play(&"move" if velocity.length() > 10.0 else &"idle", _to_hero())
	if _state_time >= 1.0 and absf(from_hero.length() - CombatRules.ANGATRA_KEEP_DISTANCE) < 60.0:
		_aim = _to_hero().normalized()
		_enter(State.TELEGRAPH)
		_play(&"telegraph", _aim)


## Le souffle de brume froide, droit vers le héros (visé au début de la préparation).
func _breathe() -> void:
	var start := global_position + _aim * MIST_AHEAD
	var mist := Projectile.launch(get_parent(), start, &"cold_mist", _aim * CombatRules.ANGATRA_MIST_SPEED,
			CombatRules.ANGATRA_MIST_DAMAGE, CombatRules.ANGATRA_MIST_KNOCKBACK, MIST_HEIGHT)
	mist.lasting(CombatRules.ANGATRA_MIST_TIME)
	mist.landed.connect(_calm_by)


func _on_soothed() -> void:
	_enter(State.SOOTHED)
	velocity = Vector2.ZERO
	_play(&"idle", Vector2.ZERO)
	_offer_spot = SPOT_SCENE.instantiate() as Interactable
	_offer_spot.name = "Offer"
	_offer_spot.prompt = GameText.SPIRIT_OFFER
	_offer_spot.interacted.connect(_on_offer)
	add_child(_offer_spot)


## Calmé, il flotte doucement sur place et attend. Trop longtemps sans offrande : il s'agite
## de nouveau.
func _wait_for_offering(_delta: float) -> void:
	velocity = Vector2(0.0, sin(_state_time * 2.0) * 6.0)
	if _player != null:
		_figure.turn(_facing_toward(_to_hero()))
		# Le « E » dit ce que le héros peut faire : offrir ce qu'il porte, ou rien encore.
		var item := _player.carried_item
		_offer_spot.prompt = (GameText.SPIRIT_OFFER % GameText.ITEM_NAMES[item]
				if Offerings.is_offering(item) else GameText.SPIRIT_NO_OFFERING)
	if _state_time >= CombatRules.ANGATRA_WAIT_TIME:
		unrest = 1
		_remove_offer_spot()
		_enter(State.FLOAT)
		unsettled.emit()


func _on_offer(player: Player) -> void:
	if not Offerings.is_offering(player.carried_item):
		waiting.emit()
		return
	var item := player.carried_item
	player.carried_item = &""
	Sfx.play(&"offering")
	# L'offrande acceptée : une lueur douce, un filet de fumée.
	Effect.spawn(get_parent(), global_position, &"offering_glow")
	_remove_offer_spot()
	_enter(State.GONE)
	offered.emit(item)
	_appease()


func _remove_offer_spot() -> void:
	if _offer_spot != null:
		_offer_spot.queue_free()
		_offer_spot = null


## Le bâton le traverse (Spirit) ; il ne recule même pas.
func _on_hurt(_hit: Hit) -> void:
	pass



func _enter(new_state: State) -> void:
	state = new_state
	_state_time = 0.0
