class_name Birds
extends Node2D
## Les oiseaux qui passent (priorité 4) : de temps en temps, une petite volée traverse la carte
## d'un bord à l'autre, haut dans le ciel, et son ombre glisse au sol. Le soir et la nuit, ce
## sont des roussettes (fanihy) qui sortent, à peine visibles, sans ombre.
##
## Se place dans la carte avant « World » : les ombres sont au niveau du sol (les personnages et
## les arbres passent dessus), les oiseaux au-dessus de tout (SKY_Z). Un oiseau en vol est
## dessiné au-dessus du point du sol qu'il survole, à sa hauteur ; son ombre est sur ce point,
## un peu poussée vers le bas à droite (le soleil est en haut à gauche).

const BIRD_SHEET := preload("res://art/ambiance/bird.png")
const FANIHY_SHEET := preload("res://art/ambiance/fanihy.png")
## Les images d'un battement d'ailes (haut, à plat, bas, à plat) ; à plat : le vol plané.
const FLAP: Array[int] = [0, 1, 2, 1]
const GLIDE_FRAME := 1
## Au-dessus des arbres et des ombres des nuages, sous les noms et les bulles.
const SKY_Z := Interactable.LABEL_Z_INDEX - 2
## L'ombre : sa couleur, et où elle tombe par rapport au point survolé (× la hauteur).
const SHADOW_COLOR := Color(0.06, 0.07, 0.12, 0.24)
const SHADOW_SLANT := Vector2(0.35, 0.15)
## À partir de cette obscurité (WorldClock.darkness()), ce sont des roussettes.
const FANIHY_FROM := 0.45
## Une volée part et arrive hors de la carte, à cette distance du bord (pixels).
const MARGIN := 60.0

## L'écart entre deux volées (secondes, au hasard entre les deux).
@export var interval := Vector2(16.0, 34.0)
## Combien d'oiseaux dans une volée (de, à), et de roussettes.
@export var flock_size := Vector2i(3, 6)
@export var fanihy_size := Vector2i(1, 3)
## Leur vitesse (pixels par seconde) et leur hauteur (pixels), au hasard entre les deux.
@export var speed := Vector2(70.0, 95.0)
@export var height := Vector2(80.0, 140.0)
## L'horloge : elle dit s'il fait jour (des oiseaux) ou nuit (des roussettes).
@export var clock: WorldClock
## Le terrain survolé (pixels du monde) : la carte.
@export var area := Rect2(0.0, 0.0, 1600.0, 1000.0)

var _rng := RandomNumberGenerator.new()
var _next_flock := 0.0
var _flyers: Array[Flyer] = []


func _ready() -> void:
	_rng.randomize()
	# La première volée passe tôt : on voit vite que le ciel est habité.
	_next_flock = _rng.randf_range(3.0, interval.x * 0.5)


## Combien d'oiseaux volent en ce moment (pour les tests).
func flyer_count() -> int:
	return _flyers.size()


## Vrai si la dernière volée partie est faite de roussettes.
func are_fanihy() -> bool:
	return not _flyers.is_empty() and _flyers.back().sprite.texture == FANIHY_SHEET


## L'opacité de l'ombre d'un oiseau de la dernière volée (0 : pas d'ombre).
func shadow_alpha() -> float:
	return _flyers.back().shadow.self_modulate.a if not _flyers.is_empty() else 0.0


## Où est un oiseau de la dernière volée, et son ombre (pour les tests).
func last_flyer_positions() -> Array[Vector2]:
	if _flyers.is_empty():
		return []
	return [_flyers.back().sprite.position, _flyers.back().shadow.position]


## Une volée part maintenant, d'un bord de la carte vers l'autre. Renvoie le nombre d'oiseaux.
func send_flock() -> int:
	var dark := clock.darkness() if clock != null else 0.0
	var fanihy := dark >= FANIHY_FROM
	var count := _rng.randi_range(fanihy_size.x, fanihy_size.y) if fanihy else _rng.randi_range(flock_size.x, flock_size.y)
	# Surtout d'ouest en est ou d'est en ouest, un peu de biais.
	var going_right := _rng.randf() < 0.5
	var heading := Vector2.RIGHT.rotated(_rng.randf_range(-0.4, 0.4)) * (1.0 if going_right else -1.0)
	var start := Vector2(area.position.x - MARGIN if going_right else area.end.x + MARGIN,
			_rng.randf_range(area.position.y + 100.0, area.end.y - 100.0))
	var flock_speed := _rng.randf_range(speed.x, speed.y) * (0.75 if fanihy else 1.0)
	var flock_height := _rng.randf_range(height.x, height.y)
	for index: int in count:
		var flyer := Flyer.new()
		flyer.sprite = _make_sprite(FANIHY_SHEET if fanihy else BIRD_SHEET)
		flyer.sprite.z_index = SKY_Z
		flyer.shadow = _make_sprite(flyer.sprite.texture)
		flyer.shadow.self_modulate = Color(SHADOW_COLOR, SHADOW_COLOR.a * (1.0 - dark))
		flyer.shadow.visible = flyer.shadow.self_modulate.a > 0.01
		# En petit groupe lâche : chacun un peu derrière, à côté, plus haut ou plus bas.
		flyer.ground = start - heading * index * _rng.randf_range(14.0, 26.0) + heading.orthogonal() * _rng.randf_range(-24.0, 24.0)
		flyer.velocity = heading * flock_speed * _rng.randf_range(0.94, 1.06)
		flyer.height = flock_height + _rng.randf_range(-12.0, 12.0)
		flyer.flap_speed = (6.0 if fanihy else 10.0) * _rng.randf_range(0.9, 1.1)
		flyer.time = _rng.randf_range(0.0, 3.0)
		flyer.sprite.flip_h = not going_right
		flyer.shadow.flip_h = flyer.sprite.flip_h
		_flyers.append(flyer)
		_place(flyer)
	return count


func _process(delta: float) -> void:
	_next_flock -= delta
	if _next_flock <= 0.0:
		_next_flock = _rng.randf_range(interval.x, interval.y) * (1.6 if clock != null and clock.darkness() >= FANIHY_FROM else 1.0)
		send_flock()
	var bounds := area.grow(MARGIN * 1.5)
	for flyer: Flyer in _flyers.duplicate():
		flyer.time += delta
		flyer.ground += flyer.velocity * delta
		if not bounds.has_point(flyer.ground):
			flyer.sprite.queue_free()
			flyer.shadow.queue_free()
			_flyers.erase(flyer)
			continue
		_place(flyer)


## L'oiseau à sa hauteur, son ombre au sol ; il bat des ailes un moment, puis plane.
func _place(flyer: Flyer) -> void:
	# Une petite ondulation : il monte et descend à peine en battant des ailes.
	var bob := sin(flyer.time * 2.0) * 3.0
	flyer.sprite.position = (flyer.ground + Vector2(0.0, -flyer.height + bob)).round()
	flyer.shadow.position = (flyer.ground + SHADOW_SLANT * flyer.height).round()
	# Deux secondes de battements, une seconde de vol plané.
	var cycle := fmod(flyer.time, 3.0)
	var frame := GLIDE_FRAME
	if cycle < 2.0:
		frame = FLAP[int(flyer.time * flyer.flap_speed) % FLAP.size()]
	flyer.sprite.frame = frame
	flyer.shadow.frame = frame


func _make_sprite(sheet: Texture2D) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = sheet
	sprite.hframes = 3
	sprite.scale = Vector2.ONE * PixelArt.SCALE
	add_child(sprite)
	return sprite


## Un oiseau en vol : son dessin, son ombre, le point du sol qu'il survole, sa vitesse, sa
## hauteur, son rythme d'ailes.
class Flyer:
	var sprite: Sprite2D
	var shadow: Sprite2D
	var ground: Vector2
	var velocity: Vector2
	var height: float
	var flap_speed: float
	var time: float
