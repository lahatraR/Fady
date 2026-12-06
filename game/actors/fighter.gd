class_name Fighter
extends Foe
## Un adversaire qui se bat jusqu'à perdre courage (le lambo, les pilleurs, le lalomena, le
## songomby) : chaque coup de bâton lui en coûte ; à zéro, le combat finit pour lui (il
## s'enfuit, se rend, se calme). Les esprits et le kalanoro, eux, ne se frappent pas.
##
## Ses enfants, en plus de ceux de Foe : Stars (les étoiles d'un adversaire étourdi) et Alert
## (le « ! » quand il voit le héros).

## Son courage : chaque coup de bâton lui en coûte. Chacun règle le sien (CombatRules).
var courage := 1

@onready var _stars: DazedStars = $Stars
@onready var _alert: Label = $Alert


func _ready() -> void:
	super()
	_alert.hide()


## Le « ! » au-dessus de lui (il a vu le héros), avec son cri.
func _pop_alert(sound: StringName = &"") -> void:
	_alert.show()
	_alert.scale = Vector2.ONE * 0.4
	create_tween().tween_property(_alert, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if not sound.is_empty():
		Sfx.play(sound)


## Un coup de bâton : il perd du courage, l'éclat du coup le traverse. Renvoie vrai s'il n'en
## a plus.
func _lose_courage(hit: Hit, sound: StringName = &"") -> bool:
	courage = maxi(courage - hit.damage, 0)
	_figure.flash()
	if not sound.is_empty():
		Sfx.play(sound)
	struck.emit(hit)
	return courage <= 0


## Cache les marques au-dessus de sa tête (étoiles, « ! »).
func _clear_marks() -> void:
	_stars.hide()
	_alert.hide()
