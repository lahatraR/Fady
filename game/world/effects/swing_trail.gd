class_name SwingTrail
extends Node2D
## Le bâton du héros pendant un coup, et sa traînée (un croissant crème qui s'efface).
##
## Avec les planches de combat du héros (lot 8a : attack_1 à 3), le bâton est dans le dessin et
## la traînée aussi est dessinée (swing_trail) : swing_drawn() la pose sur la figure, image par
## image avec le coup. Pour un personnage sans planche de combat, swing() dessine ici un
## croissant qui suit le geste, et draws_stick le bâton : un trait de bois qui tourne autour de
## la main, de l'arrière vers l'avant.
##
## Placé à la hauteur des mains du héros (enfant de HeroCombat).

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

## Dessiner aussi le bâton (seulement sans planche de combat).
var draws_stick := true

## La traînée dessinée (créée au premier coup, posée sur la figure du héros).
var _drawn: Effect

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


## Un geste avec les planches de combat : la traînée dessinée de ce coup (&"attack_1"...),
## dans cette direction, posée sur la figure (elle en suit les images, à la même cadence).
## De dos, le bâton balaie devant le héros, loin de nous : la traînée passe derrière lui.
func swing_drawn(figure: AnimatedSprite2D, attack: StringName, facing: StringName) -> void:
	var trail := StringName("trail_%s_%s" % [attack, facing])
	if not Effect.exists(trail):
		return
	if _drawn == null or _drawn.get_parent() != figure:
		if _drawn != null:
			_drawn.queue_free()
		_drawn = Effect.make(trail, Effect.KEEP)
		# La figure est déjà agrandie × 2 : la traînée l'est avec elle.
		_drawn.display_scale = 1.0
		figure.add_child(_drawn)
		_drawn.z_index = 0
	_drawn.show_behind_parent = facing == &"up"
	_drawn.speed_scale = figure.speed_scale
	_drawn.show_effect(trail)
	_drawn.show()
	show()


## Vrai pendant qu'une traînée dessinée se joue (pour les tests).
func is_drawing() -> bool:
	return _drawn != null and _drawn.visible and _drawn.is_playing()


## Arrête tout (un coup interrompu par une esquive ou un choc).
func stop() -> void:
	if _drawn != null:
		_drawn.hide()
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
	# Le bâton, tant que le geste dure (s'il n'est pas déjà dans le dessin du héros).
	if draws_stick and _elapsed <= _duration:
		var tip := Vector2.from_angle(tip_angle) * STICK_LENGTH
		draw_line(Vector2.ZERO, tip, Palette.INK, STICK_WIDTH + 2.0 * PixelArt.SCALE)
		draw_line(Vector2.ZERO, tip, WOOD, STICK_WIDTH)
