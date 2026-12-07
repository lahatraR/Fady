class_name GoalMarker
extends Node2D
## Un repère discret vers le but du moment (« Ton but ») : un petit chevron ocre qui flotte
## au-dessus de la personne ou de l'endroit. Quand ce but est hors de l'écran, le chevron
## attend au bord de l'écran, tourné vers lui.
##
## Il s'efface quand le héros arrive tout près (le message « E » prend le relais) et pendant
## les scènes (héros figé ou mené). Il ne passe jamais sous l'interface (la barre d'état, le
## panneau « Ton but ») : un but caché dessous est montré du bord, comme un but hors de
## l'écran. Il ne dit jamais quoi faire : le panneau « Ton but » le dit.
## Il montre seulement où aller.
##
## Dessiné en pixels du monde (× 2, comme le reste du pixel art), sans texture : un tableau de
## lettres ci-dessous. Il ne tourne que par quarts de tour, pour que ses pixels restent nets.

## Le chevron, pointe en bas : E = encre, O = ocre, C = crème (le reflet, en haut à gauche).
const SHAPE: Array[String] = [
	"EEEEEEEEE",
	"ECCOOOOOE",
	".ECOOOOE.",
	"..EOOOE..",
	"...EOE...",
	"....E....",
]
const COLORS := {"E": Palette.INK, "O": Palette.OCHRE, "C": Palette.CREAM}
## Un pixel du dessin, en pixels du monde.
const PIXEL := 2.0
## Hauteur du repère au-dessus de ce qu'il montre, en pixels du monde : une personne (au-dessus
## de sa tête), un objet posé, une sortie (au-dessus de son indication « Sortie ▸ »).
const HEAD := 84.0
const OBJECT := 36.0
const EXIT := 72.0
## Plus près que ça, le héros est arrivé : le repère s'efface (le message « E » apparaît à
## peu près là, à portée de l'objet).
const NEAR := 72.0
## Là où le repère peut se montrer : l'écran, moins ses bords et les bandeaux de l'interface
## (en haut, la barre d'état, « Ton but » et les messages ; en bas, le rappel des touches), en
## pixels de l'écran. Un but caché dessous (ou hors de l'écran) : le repère attend au bord de
## cette zone, tourné vers lui.
const EDGE_MARGIN := 36.0
const TOP_MARGIN := 104.0
const BOTTOM_MARGIN := 92.0
## Le but se voit, mais pas le dessus de sa tête (il est tout en haut, sous l'interface) : le
## repère se met à côté de lui, à cette distance (pixels du monde), tourné vers lui.
const SIDE := 26.0
## Le repère flotte : il monte et descend d'un pixel du dessin.
const BOB_SPEED := 3.2
## Le temps d'apparaître ou de s'effacer, en secondes.
const FADE_TIME := 0.35
const MAX_ALPHA := 0.92

## Le héros : le repère s'efface près du but, et pendant les scènes.
var hero: Player
## Ce que montre le repère, ou null.
var target: Node2D
## Où flotte le chevron par rapport à la cible (au-dessus de sa tête, par défaut).
var lift := Vector2(0.0, -HEAD)

var _time := 0.0
var _alpha := 0.0


func _ready() -> void:
	# Il dessine en coordonnées du monde, par-dessus les noms et les messages.
	top_level = true
	global_position = Vector2.ZERO
	z_index = Interactable.LABEL_Z_INDEX + 1


## Montre ce nœud. height : la hauteur du chevron au-dessus de lui (0 : posé dessus).
func point_at(node: Node2D, height := HEAD) -> void:
	target = node
	lift = Vector2(0.0, -height)


## Plus de but à montrer.
func clear() -> void:
	target = null


## Vrai si le repère se voit en ce moment (pour les tests).
func is_showing() -> bool:
	return _alpha > 0.0 and _wanted()


## Là où le repère est dessiné (pour les tests) : au-dessus du but, à côté de lui, ou au bord
## de l'écran.
func spot() -> Vector2:
	if not _has_target():
		return Vector2.INF
	return _placement()[0]


func _process(delta: float) -> void:
	_time += delta
	var was := _alpha
	_alpha = move_toward(_alpha, MAX_ALPHA if _wanted() else 0.0, delta * MAX_ALPHA / FADE_TIME)
	# Effacé, il ne se redessine plus (rien à montrer, rien à calculer).
	if _alpha > 0.0 or was > 0.0:
		queue_redraw()


func _has_target() -> bool:
	return target != null and is_instance_valid(target) and target.is_inside_tree()


func _wanted() -> bool:
	if not _has_target() or not target.is_visible_in_tree():
		return false
	if hero == null or not is_instance_valid(hero):
		return true
	if hero.frozen or hero.is_guided():
		return false
	return hero.global_position.distance_to(target.global_position) > NEAR


func _draw() -> void:
	if _alpha <= 0.01 or not _has_target():
		return
	var placement := _placement()
	var tip: Vector2 = placement[0]
	var quarter: int = placement[1]
	# Un pixel du dessin de plus ou de moins : il flotte vers le but, sans glisser entre deux
	# pixels.
	var bob := PIXEL if sin(_time * BOB_SPEED) > 0.0 else 0.0
	_draw_chevron(tip + Vector2.DOWN.rotated(quarter * PI / 2.0) * bob, quarter)


## Où dessiner la pointe du chevron, et vers où il pointe (en quarts de tour : 0 vers le bas,
## 1 vers la gauche, 2 vers le haut, 3 vers la droite).
func _placement() -> Array:
	var aim := target.global_position + lift
	var view := _view_rect()
	if view.has_point(aim):
		return [aim, 0]
	var feet := target.global_position
	if view.has_point(feet):
		# On le voit, mais pas le dessus de sa tête : à côté de lui, à mi-hauteur si possible.
		var height := clampf(feet.y + lift.y * 0.5, view.position.y + PIXEL * 6.0, feet.y)
		var right := Vector2(feet.x + SIDE, height)
		if view.has_point(right):
			return [right, 1]
		return [Vector2(feet.x - SIDE, height), 3]
	# Hors de l'écran : au bord, tourné vers le but.
	var at := _clamp_to(view, aim)
	var away := aim - at
	if absf(away.x) > absf(away.y):
		return [at, 3 if away.x > 0.0 else 1]
	return [at, 0 if away.y > 0.0 else 2]


## Le chevron, sa pointe au point donné ; quarter : combien de quarts de tour (sens horaire).
func _draw_chevron(tip: Vector2, quarter: int) -> void:
	var rows := SHAPE.size()
	var columns := SHAPE[0].length()
	# La pointe est le dernier pixel du milieu : le dessin part de là vers le haut.
	var origin := Vector2(-columns * PIXEL / 2.0, -rows * PIXEL)
	draw_set_transform(tip.round(), quarter * PI / 2.0)
	for y: int in rows:
		for x: int in columns:
			var key := SHAPE[y][x]
			if not COLORS.has(key):
				continue
			var color: Color = COLORS[key]
			color.a = _alpha
			draw_rect(Rect2(origin + Vector2(x, y) * PIXEL, Vector2.ONE * PIXEL), color)
	draw_set_transform(Vector2.ZERO)


## Là où le repère peut se montrer (voir TOP_MARGIN), en pixels du monde.
func _view_rect() -> Rect2:
	var view := get_viewport_rect()
	var free_area := Rect2(view.position + Vector2(EDGE_MARGIN, TOP_MARGIN),
			view.size - Vector2(2.0 * EDGE_MARGIN, TOP_MARGIN + BOTTOM_MARGIN))
	var to_world := get_viewport().get_canvas_transform().affine_inverse()
	var corner_a := to_world * free_area.position
	var corner_b := to_world * free_area.end
	return Rect2(corner_a, corner_b - corner_a)


static func _clamp_to(rect: Rect2, point: Vector2) -> Vector2:
	return point.clamp(rect.position, rect.end)
