class_name Hud
extends CanvasLayer
## L'interface pendant la partie : l'état du joueur en haut, les messages au centre, l'aide
## en bas, et l'écran du sikidy.
##
## Un CanvasLayer est dessiné par-dessus le monde et ne bouge pas avec la caméra : c'est
## là qu'on met tout ce qui doit rester fixe à l'écran. Il échappe aussi à la teinte de nuit.

## Durée d'affichage d'un message avant son fondu, en secondes.
const NOTICE_DURATION := 4.0
const NOTICE_FADE := 1.0

@onready var sikidy_panel: SikidyPanel = %SikidyPanel
@onready var _status: Label = %Status
@onready var _notice: Label = %Notice

var _notice_tween: Tween


func show_status(text: String) -> void:
	_status.text = text


## Affiche un message quelques secondes, puis le fait disparaître en fondu.
func notify(text: String) -> void:
	_notice.text = text
	_notice.modulate.a = 1.0
	# Un nouveau message interrompt le fondu du précédent.
	if _notice_tween != null:
		_notice_tween.kill()
	_notice_tween = create_tween()
	_notice_tween.tween_interval(NOTICE_DURATION)
	_notice_tween.tween_property(_notice, "modulate:a", 0.0, NOTICE_FADE)
