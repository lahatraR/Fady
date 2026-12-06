class_name Kalanoro
extends Foe
## Le kalanoro, petit être de la forêt, dans la clairière du bois sacré, le jour (lot 8b).
## Ni monstre ni démon : un farceur des contes, vif et chapardeur. On ne le frappe pas : il est
## trop vif pour le bâton. On le débusque.
##
## Sa conduite :
## - il flâne près des buissons ; s'il voit le héros, il se tient à distance et lui lance des
##   graines (trois, en éventail : la garde les arrête) ;
## - si le héros s'approche trop, il chipe ce qu'il a en main (une offrande, le miel...), ou
##   détale ; après quelques volées aussi, il file se cacher dans un buisson ;
## - caché, son buisson remue plus vite que les autres : c'est l'indice. « E : Fouiller » sur le
##   bon buisson le débusque : il rend ce qu'il a chipé et s'enfuit pour de bon. Sur un mauvais
##   buisson, rien. Trop longtemps caché, il ressort et recommence.
##
## Tous les réglages sont dans CombatRules (KALANORO_...).

## Il a chipé ce que le héros avait en main.
signal stole(item: StringName)
## Il vient de se cacher dans un buisson.
signal hid
## Le héros a fouillé un buisson vide.
signal missed
## Le héros l'a débusqué : il rend ce qu'il avait chipé (ou rien).
signal found(item: StringName)

enum State {
	ROAM, ## Il flâne.
	KEEP_AWAY, ## Il a vu le héros : il se tient à distance.
	TELEGRAPH, ## Il prend son élan pour lancer.
	THROW, ## Les graines partent.
	STEAL, ## Il chipe ce que le héros a en main.
	RUN, ## Il file vers un buisson.
	HIDDEN, ## Caché dans un buisson.
	FLEE, ## Débusqué, il s'enfuit pour de bon.
	GONE, ## Parti.
}

const SPOT_SCENE := preload("res://world/prologue/spot.tscn")
const SEED_HEIGHT := 22.0

var state := State.ROAM
## Ce qu'il a chipé au héros (vide : rien).
var stolen := &""
## Ce qu'il a rendu en s'enfuyant (vide : rien).
var gave_back := &""

var _aim := Vector2.DOWN
var _seeds_sent := false
var _volleys := 0
## Le buisson qu'il vise, ou celui où il est caché.
var _bush: AnimatedSprite2D
var _flee_direction := Vector2.RIGHT
## Les « E : Fouiller » posés sur chaque buisson du lieu, pendant qu'il est caché.
var _search_spots: Array[Interactable] = []


func _ready() -> void:
	super()
	# Le bâton ne le touche jamais : il esquive.
	_body.ethereal = true
	_body.passed_through.connect(_on_dodged)


## Vrai tant qu'il est là pour jouer (même caché).
func is_present() -> bool:
	return state != State.FLEE and state != State.GONE


## Vrai s'il est caché dans un buisson.
func is_hidden() -> bool:
	return state == State.HIDDEN


## Le buisson où il est caché (ou qu'il vise), ou null.
func hiding_bush() -> AnimatedSprite2D:
	return _bush


func _physics_process(delta: float) -> void:
	_find_player()
	if state == State.GONE:
		return
	_state_time += delta
	match state:
		State.ROAM:
			if _hero_within(CombatRules.KALANORO_NOTICE_RADIUS, CombatRules.KALANORO_GIVE_UP_RADIUS):
				_enter(State.KEEP_AWAY)
				noticed.emit()
			else:
				_wander(delta, CombatRules.KALANORO_ROAM_RADIUS, CombatRules.KALANORO_ROAM_SPEED, CombatRules.KALANORO_RUN_SPEED)
		State.KEEP_AWAY:
			_keep_away()
		State.TELEGRAPH:
			velocity = Vector2.ZERO
			if _state_time >= CombatRules.KALANORO_TELEGRAPH_TIME:
				_enter(State.THROW)
				_seeds_sent = false
				_play(&"attack", _aim)
		State.THROW:
			velocity = Vector2.ZERO
			if not _seeds_sent and _state_time >= _frame_time(&"attack", 1):
				_seeds_sent = true
				_throw_seeds()
			if _state_time >= _duration_of(&"attack"):
				_volleys += 1
				if _volleys >= CombatRules.KALANORO_VOLLEYS:
					_run_to_bush()
				else:
					_enter(State.KEEP_AWAY)
		State.STEAL:
			velocity = Vector2.ZERO
			if _state_time >= _duration_of(&"steal"):
				_run_to_bush()
		State.RUN:
			_run()
		State.HIDDEN:
			if _state_time >= CombatRules.KALANORO_HIDE_TIME:
				_come_out()
		State.FLEE:
			velocity = _flee_direction * CombatRules.KALANORO_RUN_SPEED
			if _state_time >= _duration_of(&"flee") + 0.6:
				_enter(State.GONE)
				_vanish()
				return
	move_and_slide()


# --- Le jeu ---------------------------------------------------------------------------------


## À distance du héros, il prépare une volée. Trop près, il chipe ou détale.
func _keep_away() -> void:
	if not _hero_within(CombatRules.KALANORO_GIVE_UP_RADIUS, CombatRules.KALANORO_GIVE_UP_RADIUS):
		_go_home()
		_enter(State.ROAM)
		return
	var to_hero := _to_hero()
	if to_hero.length() <= CombatRules.KALANORO_TOO_CLOSE:
		_too_close()
		return
	var gap := to_hero.length() - CombatRules.KALANORO_KEEP_DISTANCE
	if absf(gap) <= 40.0 and _state_time >= 0.6:
		_aim = to_hero.normalized()
		_enter(State.TELEGRAPH)
		_play(&"telegraph", _aim)
		return
	velocity = to_hero.normalized() * signf(gap) * CombatRules.KALANORO_RUN_SPEED * 0.6
	_play(&"move", velocity)


## Le héros est tout près : s'il a quelque chose en main, il le chipe ; sinon il détale.
func _too_close() -> void:
	var item := _player.carried_item
	if not item.is_empty() and stolen.is_empty():
		stolen = item
		_player.carried_item = &""
		Sfx.play(&"item_take")
		_enter(State.STEAL)
		_play(&"steal", _to_hero())
		stole.emit(item)
		return
	_run_to_bush()


## Trois graines en éventail, vers le héros.
func _throw_seeds() -> void:
	Sfx.play(&"seeds")
	for side: int in [-1, 0, 1]:
		var direction := _aim.rotated(deg_to_rad(CombatRules.KALANORO_SEED_SPREAD * side))
		Projectile.launch(get_parent(), global_position + direction * 10.0, &"seed",
				direction * CombatRules.KALANORO_SEED_SPEED, CombatRules.KALANORO_SEED_DAMAGE,
				CombatRules.KALANORO_SEED_KNOCKBACK, SEED_HEIGHT).lasting(1.1)


## Le bâton passe dans le vide : il a esquivé. Il file se cacher.
func _on_dodged(_hit: Hit) -> void:
	if state in [State.KEEP_AWAY, State.TELEGRAPH, State.THROW, State.ROAM]:
		_run_to_bush()


## Il file vers un buisson du lieu (pas celui d'où il sort).
func _run_to_bush() -> void:
	var bushes := _site_bushes()
	if bushes.is_empty():
		_enter(State.KEEP_AWAY)
		return
	var choices := bushes.filter(func(bush: AnimatedSprite2D) -> bool: return bush != _bush)
	_bush = choices[_rng.randi() % choices.size()] if not choices.is_empty() else bushes[0]
	_volleys = 0
	_enter(State.RUN)


func _run() -> void:
	var to_bush := _bush.global_position - global_position
	if to_bush.length() <= 8.0:
		_hide()
		return
	velocity = to_bush.normalized() * CombatRules.KALANORO_RUN_SPEED
	_play(&"move", to_bush)


## Il plonge dans le buisson : le buisson remue plus vite, et chaque buisson du lieu peut
## être fouillé.
func _hide() -> void:
	_enter(State.HIDDEN)
	velocity = Vector2.ZERO
	_play(&"hide", Vector2.DOWN)
	await get_tree().create_timer(_duration_of(&"hide")).timeout
	if state != State.HIDDEN:
		return
	# Caché, il ne gêne plus personne : seul le buisson remue.
	_vanish()
	_bush.speed_scale = CombatRules.KALANORO_BUSH_SHAKE
	for bush: AnimatedSprite2D in _site_bushes():
		var spot := SPOT_SCENE.instantiate() as Interactable
		spot.name = "Search"
		spot.prompt = GameText.KALANORO_SEARCH
		spot.position = bush.position
		spot.interacted.connect(_on_searched.bind(bush).unbind(1))
		get_parent().add_child(spot, true)
		_search_spots.append(spot)
	hid.emit()


## Le héros fouille ce buisson : c'est le bon, il est débusqué ; sinon, rien.
func _on_searched(bush: AnimatedSprite2D) -> void:
	if state != State.HIDDEN:
		return
	if bush != _bush:
		Sfx.play(&"cloth")
		missed.emit()
		return
	_leave_bush()
	_enter(State.FLEE)
	var item := stolen
	stolen = &""
	if not item.is_empty() and _player != null and _player.carried_item.is_empty():
		_player.carried_item = item
		gave_back = item
		Sfx.play(&"item_take")
	var away := -_to_hero() if _player != null else Vector2.RIGHT
	_flee_direction = away.normalized() if away != Vector2.ZERO else Vector2.RIGHT
	_play(&"flee", _flee_direction)
	create_tween().tween_property(self, "modulate:a", 0.0, _duration_of(&"flee") + 0.6).set_ease(Tween.EASE_IN)
	found.emit(item)
	ended.emit(&"flee")
	EventBus.foe_overcome.emit(StringName(model), &"flee")


## Personne ne l'a trouvé : il ressort de son buisson, et recommence.
func _come_out() -> void:
	_leave_bush()
	_enter(State.KEEP_AWAY)


## Il sort du buisson : il se montre de nouveau, les « E : Fouiller » disparaissent.
func _leave_bush() -> void:
	for spot: Interactable in _search_spots:
		if is_instance_valid(spot):
			spot.queue_free()
	_search_spots.clear()
	if _bush != null:
		_bush.speed_scale = 1.0
		global_position = _bush.global_position + Vector2(0.0, 6.0)
	show()
	modulate.a = 1.0
	_feet.set_deferred(&"disabled", false)
	_body.invincible = false


func _site_bushes() -> Array[AnimatedSprite2D]:
	var site := get_parent() as BattleSite
	if site == null:
		var none: Array[AnimatedSprite2D] = []
		return none
	return site.bushes


func _exit_tree() -> void:
	# Parti du lieu (le héros est reparti) : les buissons redeviennent tranquilles.
	if _bush != null and is_instance_valid(_bush):
		_bush.speed_scale = 1.0
	for spot: Interactable in _search_spots:
		if is_instance_valid(spot):
			spot.queue_free()
	_search_spots.clear()



func _enter(new_state: State) -> void:
	state = new_state
	_state_time = 0.0
