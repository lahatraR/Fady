class_name Footprints
extends Node2D
## Les traces du héros : des empreintes dans la terre, qui s'effacent peu à peu, et des ronds
## dans l'eau quand il marche dans la rivière. Les autres ronds de la rivière (une goutte, un
## poisson : RiverLife) se dessinent ici aussi (add_ripple) : un seul dessin pour tous.
##
## On voit dans la poussière s'il était chaussé ou pieds nus : une semelle, ou des orteils.
## Se place dans la carte entre le sol et les personnages (juste avant « World ») : les traces
## se dessinent sur la terre et sur l'eau, sous les pieds de tout le monde. Tout est dessiné
## en code, au pixel du dessin, comme les notes sifflées : pas d'image à fournir.
##
## Une trace tous les STRIDE pixels parcourus, et non à chaque bruit de pas : la trace garde
## le même écart, que le héros marche vite ou lentement, et assez serré pour se lire comme
## un chemin (plus espacées, les empreintes se perdaient dans les taches du sol).

## Les empreintes, pointe du pied vers le haut (« # » = un pixel du dessin). Elles sont
## dessinées pour le pied droit : celles du pied gauche sont retournées comme dans un miroir.
const SHOE := [
	"###",
	"###",
	"###",
	"...",
	"###",
]
const BARE := [
	"#.#.",
	"...#",
	"###.",
	".##.",
	".##.",
]
## Une trace tous les tant de pixels parcourus.
const STRIDE := 30.0
## L'écart entre un pied et le milieu du chemin (pixels d'écran).
const FOOT_GAP := 4.0
## Un bond plus grand d'une image à l'autre n'est pas un pas : le héros a été déplacé d'un
## coup (début de partie, test). On ne trace pas de chemin entre les deux endroits.
const JUMP := 60.0
## Combien de temps une empreinte reste (secondes), dont les dernières où elle s'efface.
const PRINT_LIFETIME := 9.0
const PRINT_FADE := 3.0
## Au-delà, les plus anciennes disparaissent : on ne garde pas tout le chemin de la partie.
const MAX_PRINTS := 80
## De l'encre un peu transparente : la terre tassée paraît plus sombre. Plus pâle, les
## empreintes se confondraient avec les taches déjà peintes dans la latérite.
const PRINT_COLOR := Color(Palette.INK, 0.6)
## Un rond dans l'eau : son rayon au début et à la fin (pixels du dessin), et sa durée.
const RIPPLE_RADIUS := Vector2(2.0, 8.0)
const RIPPLE_LIFETIME := 1.1
## L'eau est vue de biais : un rond y paraît aplati (hauteur = largeur × ce rapport).
const RIPPLE_FLATTEN := 0.45
const RIPPLE_COLOR := Color(Palette.CREAM, 0.55)
## Debout dans l'eau sans bouger, un rond de temps en temps (secondes) : l'eau bouge
## autour des chevilles.
const IDLE_RIPPLE_INTERVAL := 1.3

## Le héros, dont on suit les pas. Se branche dans l'Inspecteur.
@export var player: Player

var _prints: Array[Print] = []
var _ripples: Array[Ripple] = []
var _left_foot := false
var _idle_ripple_left := 0.0
## Où la dernière trace a été laissée, et où était le héros à l'image précédente.
var _last_mark_at: Vector2
var _previous_position: Vector2


func _ready() -> void:
	_last_mark_at = player.global_position
	_previous_position = player.global_position


## Le nombre d'empreintes et de ronds dans l'eau encore visibles (pour les tests).
func print_count() -> int:
	return _prints.size()


func ripple_count() -> int:
	return _ripples.size()


## Vrai si la dernière empreinte est celle d'un pied nu.
func last_print_is_bare() -> bool:
	return not _prints.is_empty() and _prints.back().pattern == BARE


func _process(delta: float) -> void:
	_follow_steps()
	_ripple_while_standing(delta)
	if _prints.is_empty() and _ripples.is_empty():
		return
	for footprint: Print in _prints:
		footprint.age += delta
	for ripple: Ripple in _ripples:
		ripple.age += delta
	# Les traces sont rangées de la plus ancienne à la plus récente, et vivent toutes aussi
	# longtemps : celles qui ont fait leur temps sont toujours au début de la liste.
	while not _prints.is_empty() and _prints[0].age >= PRINT_LIFETIME:
		_prints.pop_front()
	while not _ripples.is_empty() and _ripples[0].age >= RIPPLE_LIFETIME:
		_ripples.pop_front()
	queue_redraw()


## Une trace de plus quand le héros a fait un pas de STRIDE pixels depuis la dernière.
func _follow_steps() -> void:
	var here := player.global_position
	if here.distance_to(_previous_position) > JUMP:
		_last_mark_at = here
	_previous_position = here
	var travelled := here - _last_mark_at
	if travelled.length() < STRIDE:
		return
	_last_mark_at = here
	if player.is_wading():
		_add_ripple(here)
	else:
		_add_print(here, travelled)


func _add_print(where: Vector2, direction: Vector2) -> void:
	# Les empreintes suivent l'axe principal de la marche : en pixel art, on ne les tourne
	# que d'un quart de tour à la fois (tournées de biais, les pixels deviendraient flous).
	var axis := _main_axis(direction)
	_left_foot = not _left_foot
	# La droite du marcheur : s'il monte, c'est la droite de l'écran ; s'il va à droite,
	# c'est le bas.
	var right := Vector2(-axis.y, axis.x)
	var footprint := Print.new()
	footprint.position = (where + right * FOOT_GAP * (-1.0 if _left_foot else 1.0)).round()
	footprint.angle = axis.angle() + PI / 2.0
	footprint.left = _left_foot
	footprint.pattern = SHOE if player.wearing_shoes else BARE
	_prints.append(footprint)
	if _prints.size() > MAX_PRINTS:
		_prints.pop_front()
	queue_redraw()


## Debout dans l'eau, de petits ronds autour des chevilles, de temps en temps.
func _ripple_while_standing(delta: float) -> void:
	if not player.is_wading() or player.velocity != Vector2.ZERO:
		return
	_idle_ripple_left -= delta
	if _idle_ripple_left <= 0.0:
		_add_ripple(player.global_position)


## Un rond sous les pieds du héros.
func _add_ripple(where: Vector2) -> void:
	add_ripple(where)
	_idle_ripple_left = IDLE_RIPPLE_INTERVAL


## Un rond dans l'eau, ici. size : sa taille (1 = celui d'un pas ; un poisson qui retombe en
## fait un plus grand).
func add_ripple(where: Vector2, size := 1.0) -> void:
	var ripple := Ripple.new()
	ripple.position = where.round()
	ripple.size = size
	_ripples.append(ripple)
	queue_redraw()


func _draw() -> void:
	for footprint: Print in _prints:
		# Opaque, puis elle s'efface pendant ses dernières secondes.
		var fading := clampf((PRINT_LIFETIME - footprint.age) / PRINT_FADE, 0.0, 1.0)
		# On place, tourne et retourne (pied gauche) le motif, puis on le dessine tel quel.
		var mirror := Vector2(-1.0 if footprint.left else 1.0, 1.0)
		draw_set_transform(footprint.position, footprint.angle, mirror)
		_draw_pattern(footprint.pattern, Color(PRINT_COLOR, PRINT_COLOR.a * fading))
	draw_set_transform(Vector2.ZERO)
	var pixel := Vector2.ONE * PixelArt.SCALE
	for ripple: Ripple in _ripples:
		var progress := ripple.age / RIPPLE_LIFETIME
		# Il s'élargit vite puis ralentit, en s'effaçant.
		var radius := lerpf(RIPPLE_RADIUS.x, RIPPLE_RADIUS.y, 1.0 - pow(1.0 - progress, 2.0)) * ripple.size
		var color := Color(RIPPLE_COLOR, RIPPLE_COLOR.a * (1.0 - progress))
		for cell: Vector2i in _ring_cells(radius):
			draw_rect(Rect2(ripple.position + (Vector2(cell) - Vector2(0.5, 0.5)) * pixel, pixel), color)


## Dessine un motif centré sur l'origine, un rectangle par pixel du dessin.
func _draw_pattern(pattern: Array, color: Color) -> void:
	var pixel := float(PixelArt.SCALE)
	var width: int = (pattern[0] as String).length()
	var origin := -Vector2(width, pattern.size()) * pixel / 2.0
	for y: int in pattern.size():
		var row: String = pattern[y]
		for x: int in width:
			if row[x] == "#":
				draw_rect(Rect2(origin + Vector2(x, y) * pixel, Vector2.ONE * pixel), color)


## L'axe le plus fort de la direction : haut, bas, gauche ou droite.
static func _main_axis(direction: Vector2) -> Vector2:
	if absf(direction.x) > absf(direction.y):
		return Vector2(signf(direction.x), 0.0)
	return Vector2(0.0, signf(direction.y))


## Les pixels (du dessin) d'un ovale de ce rayon, chacun une seule fois.
static func _ring_cells(radius: float) -> Array[Vector2i]:
	var cells: Dictionary[Vector2i, bool] = {}
	var steps := maxi(8, ceili(TAU * radius))
	for index: int in steps:
		var angle := TAU * index / steps
		cells[Vector2i(roundi(cos(angle) * radius), roundi(sin(angle) * radius * RIPPLE_FLATTEN))] = true
	return cells.keys()


## Une empreinte : où, tournée de combien, quel pied, quel motif, depuis combien de temps.
class Print:
	var position: Vector2
	var angle: float
	var left: bool
	var pattern: Array
	var age := 0.0


## Un rond dans l'eau : où, depuis combien de temps, et sa taille (1 = celui d'un pas).
class Ripple:
	var position: Vector2
	var age := 0.0
	var size := 1.0
