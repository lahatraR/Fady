class_name SwingTrail
extends Node2D
## Le bâton du héros pendant un coup, et sa traînée (un croissant crème qui s'efface).
##
## Image provisoire, en attendant les planches de combat du lot 8a (attack_1 à 3, où le
## bâton est dessiné dans la main, et l'effet swing_trail) : le bâton est un trait de bois
## qui tourne autour de la main, de l'arrière vers l'avant, pendant le geste.
##
## Placé à la hauteur des mains du héros (enfant de HeroCombat) ; swing() lance un geste.

## La longueur du bâton, et la distance de la main où commence la traînée, en pixels du monde.
const STICK_LENGTH := 34.0
const TRAIL_INNER := 12.0
## Combien de temps la traînée reste visible après le geste.
const TRAIL_FADE := 0.12
## L'opacité du croissant : assez forte pour qu'il reste crème sur l'herbe (plus légère, le
## vert passe à travers et le croissant paraît verdâtre).
const TRAIL_ALPHA := 0.8
## Le bâton est un trait épais de deux pixels du dessin.
const STICK_WIDTH := 2.0 * PixelArt.SCALE

## Le bois du bâton (couleur « bois » de la palette du lot 1).
const WOOD := Color8(107, 66, 38)

var _start_angle := 0.0
var _arc := 0.0
var _duration := 0.0
var _elapsed := 0.0
var _swinging := false


func _ready() -> void:
	# Au-dessus du héros : le bâton passe devant lui, quelle que soit sa direction.
	z_index = 1
	hide()


## Un geste : le bâton balaie arc degrés autour de direction, en duration secondes.
## clockwise : dans le sens des aiguilles d'une montre (le 2e coup, un revers, va dans l'autre).
func swing(direction: Vector2, arc_degrees: float, duration: float, clockwise: bool) -> void:
	_arc = deg_to_rad(arc_degrees) * (1.0 if clockwise else -1.0)
	_start_angle = direction.angle() - _arc / 2.0
	_duration = maxf(duration, 0.01)
	_elapsed = 0.0
	_swinging = true
	show()
	queue_redraw()


## Arrête tout (un coup interrompu par une esquive ou un choc).
func stop() -> void:
	_swinging = false
	hide()


func _process(delta: float) -> void:
	if not _swinging:
		return
	_elapsed += delta
	if _elapsed >= _duration + TRAIL_FADE:
		stop()
		return
	queue_redraw()


func _draw() -> void:
	var progress := clampf(_elapsed / _duration, 0.0, 1.0)
	# Le geste démarre lentement et finit vite (ease in) : on sent le bâton partir.
	var swept := _arc * progress * progress
	var tip_angle := _start_angle + swept
	var fade := 1.0 - clampf((_elapsed - _duration) / TRAIL_FADE, 0.0, 1.0)
	# La traînée : un croissant du début du geste jusqu'au bâton.
	if absf(swept) > 0.05:
		var points := PackedVector2Array()
		var steps := 10
		for i: int in steps + 1:
			var angle := _start_angle + swept * float(i) / steps
			points.append(Vector2.from_angle(angle) * STICK_LENGTH)
		var edge := points.duplicate()
		for i: int in range(steps, -1, -1):
			var angle := _start_angle + swept * float(i) / steps
			# Le croissant s'amincit vers son début (la traînée la plus ancienne).
			var inner := lerpf(STICK_LENGTH - 4.0, TRAIL_INNER, float(i) / steps)
			points.append(Vector2.from_angle(angle) * inner)
		draw_colored_polygon(points, Color(Palette.CREAM, TRAIL_ALPHA * fade))
		# Le bord extérieur, net : c'est lui que l'œil suit.
		draw_polyline(edge, Color(Palette.CREAM, fade), PixelArt.SCALE)
	# Le bâton, tant que le geste dure.
	if _elapsed <= _duration:
		var tip := Vector2.from_angle(tip_angle) * STICK_LENGTH
		draw_line(Vector2.ZERO, tip, Palette.INK, STICK_WIDTH + 2.0 * PixelArt.SCALE)
		draw_line(Vector2.ZERO, tip, WOOD, STICK_WIDTH)
