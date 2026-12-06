class_name Foe
extends CharacterBody2D
## Ce que tous les adversaires du jeu ont en commun (le sanglier, les esprits, les pilleurs,
## les bêtes des contes) : un corps animé tiré du lot 8b, une zone où on le touche, le héros à
## surveiller, un coin où il vit, et la façon de jouer une animation tourné vers quelqu'un.
##
## Chaque adversaire en hérite (« extends Foe ») et n'écrit que sa propre conduite : quand il
## attaque, comment il se défend, comment le combat finit pour lui. Aucun n'est tué : il
## s'enfuit, il est apaisé, il se rend.
##
## Ses enfants attendus : Figure (son dessin, avec « foe » réglé), Body (Hurtbox), Feet (ses
## pieds, la forme qui heurte les murs). Ses zones de combat suivent l'animation jouée, comme
## le lot 8b les a dessinées (FoeSheet).

## Il a vu le héros et va l'attaquer.
signal noticed
## Il a reçu un coup.
signal struck(hit: Hit)
## Le combat est fini pour lui (il s'enfuit, il est apaisé, il est ligoté...). how : la fin
## jouée, le nom de son animation (&"flee", &"appeased", &"bound"...).
signal ended(how: StringName)

## Le temps d'apparition quand il revient dans son coin.
const RETURN_FADE := 0.6

## Son coin : il y flâne, et y revient.
var home := Vector2.ZERO
## Son modèle dans le lot 8b (foes/<model>/), lu sur sa Figure.
var model := ""

var _state_time := 0.0
var _player: Player
var _knockback := Vector2.ZERO
var _roam_target := Vector2.ZERO
var _roam_pause := 0.0
var _dust_left := 0.0
var _rng := RandomNumberGenerator.new()
## Vrai pour ce qui flotte ou vole (l'angatra, les lolo) : dessiné tourné à gauche ou à
## droite seulement.
var _two_sided := false

@onready var _figure: Figure = $Figure
@onready var _body: Hurtbox = $Body
@onready var _feet: CollisionShape2D = $Feet


func _ready() -> void:
	add_to_group(CombatRules.ENEMY_GROUP)
	model = _figure.foe
	_two_sided = not FoeSheet.directions(model).has(&"down")
	home = global_position
	_rng.randomize()
	_roam_target = home
	_body.hurt.connect(_on_hurt)


## Vrai tant qu'il est là pour se battre. Chacun le précise.
func is_present() -> bool:
	return true


## Un coup l'a touché. Chacun y répond à sa façon.
func _on_hurt(_hit: Hit) -> void:
	pass


# --- Le héros -------------------------------------------------------------------------------


## Le héros, trouvé une fois pour toutes. L'adversaire et lui se traversent (aucun ne bloque
## l'autre) : seuls les coups les touchent.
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


## Vrai si le héros est à portée de vue, et pas trop loin de son coin (il ne le poursuit pas
## à travers toute la carte).
func _hero_within(notice_radius: float, give_up_radius: float) -> bool:
	return (_hero_available() and _to_hero().length() <= notice_radius
			and home.distance_to(_player.global_position) <= give_up_radius)


# --- Le mouvement ---------------------------------------------------------------------------


## Flâne autour de son coin : il va à un endroit au hasard, s'arrête, repart. Loin de son coin
## (après une poursuite), il y retourne plus vite.
func _wander(delta: float, radius: float, speed: float, return_speed: float) -> void:
	if _roam_pause > 0.0:
		_roam_pause -= delta
		velocity = Vector2.ZERO
		_play(&"idle", Vector2.ZERO)
		return
	var to_target := _roam_target - global_position
	if to_target.length() < 4.0:
		_roam_pause = _rng.randf_range(1.5, 4.0)
		_roam_target = home + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf() * radius
		velocity = Vector2.ZERO
		return
	var far := home.distance_to(global_position) > radius * 1.5
	velocity = to_target.normalized() * (return_speed if far else speed)
	_play(&"move", to_target)


## Retourne flâner dans son coin.
func _go_home() -> void:
	_roam_pause = 0.0
	_roam_target = home


## Le recul reçu s'amortit vite.
func _damp_knockback(delta: float) -> void:
	_knockback *= exp(-CombatRules.KNOCKBACK_DAMPING * delta)


## Revient dans son coin, en apparaissant doucement, prêt à recommencer.
func _reappear() -> void:
	global_position = home
	_body.invincible = false
	_feet.set_deferred(&"disabled", false)
	show()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, RETURN_FADE)
	_go_home()


## Disparaît (caché dans les fourrés, replongé dans la rivière) : il ne se montre plus, ne
## heurte plus rien.
func _vanish() -> void:
	hide()
	_feet.set_deferred(&"disabled", true)
	_body.invincible = true
	velocity = Vector2.ZERO


# --- Le dessin ------------------------------------------------------------------------------


## Joue une animation, tourné vers direction (ou sans se retourner si direction est nulle).
func _play(action: StringName, direction: Vector2) -> void:
	var facing := _figure.facing if direction == Vector2.ZERO else _facing_toward(direction)
	_figure.act(action, facing)
	_fit_boxes(action, facing)


## La direction dessinée la plus proche : gauche ou droite pour ce qui flotte.
func _facing_toward(direction: Vector2) -> StringName:
	if not _two_sided:
		return Figure.facing_of(direction)
	if is_zero_approx(direction.x):
		return _figure.facing
	return &"right" if direction.x > 0.0 else &"left"


## Les zones de combat suivent le dessin. Par défaut, seule la zone où on le touche ; chacun
## y ajoute celle de son coup.
func _fit_boxes(action: StringName, facing: StringName) -> void:
	_fit(_body, FoeSheet.hurtbox(model, action, facing))


## Pose une zone de combat sur ce rectangle (relatif aux pieds). Un rectangle vide ne change
## rien.
static func _fit(area: Area2D, box: Rect2) -> void:
	if not box.has_area():
		return
	area.position = box.get_center()
	var shape := (area.get_node(^"Shape") as CollisionShape2D).shape as RectangleShape2D
	shape.size = box.size


## La poussière des pieds, à intervalles réguliers, à cet endroit (par rapport aux pieds).
func _raise_dust(delta: float, where: Vector2, every: float = 0.16) -> void:
	_dust_left -= delta
	if _dust_left <= 0.0:
		_dust_left = every
		Impact.spawn(get_parent(), global_position + where, Impact.Kind.DUST)


## Le moment où passe cette image de l'animation (pour lancer un projectile sur la bonne
## image).
func _frame_time(action: StringName, frame: int) -> float:
	var animation: Dictionary = (FoeSheet.data(model).get("animations", {}) as Dictionary).get(String(action), {})
	return float(frame) / maxf(float(animation.get("fps", 6)), 1.0)


## La durée de l'animation du modèle (images / cadence), pour enchaîner à sa fin.
func _duration_of(action: StringName) -> float:
	var animation: Dictionary = (FoeSheet.data(model).get("animations", {}) as Dictionary).get(String(action), {})
	return float(animation.get("frames", 1)) / maxf(float(animation.get("fps", 6)), 1.0)
