class_name TimedCard
extends Control
## Une carte qui se montre un moment, puis se range toute seule : le billet de taxi-brousse,
## la carte d'une région découverte. Elle ne bloque rien : le jeu continue derrière.
##
## Elle s'efface même si le Conteur prend la parole juste après (il met le monde en pause) :
## sans quoi elle resterait collée par-dessus son récit.

## Durée de la disparition, en secondes.
const FADE_TIME := 0.5

## Combien de temps la carte reste lisible, en secondes.
@export var hold_time := 3.5

var _tween: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()


## Vrai tant que la carte est à l'écran.
func is_showing() -> bool:
	return visible


## Montre la carte (à appeler une fois son texte posé).
func _present() -> void:
	if _tween != null:
		_tween.kill()
	show()
	pivot_offset = size / 2.0
	scale = Vector2.ONE * UiAnim.POP_START_SCALE
	modulate.a = 0.0
	_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween.set_parallel()
	_tween.tween_property(self, "scale", Vector2.ONE, UiAnim.POP_DURATION * 2.0) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "modulate:a", 1.0, UiAnim.POP_DURATION * 2.0)
	_tween.chain().tween_interval(hold_time)
	_tween.chain().tween_property(self, "modulate:a", 0.0, FADE_TIME)
	_tween.chain().tween_callback(hide)
