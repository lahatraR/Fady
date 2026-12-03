class_name Hud
extends CanvasLayer
## L'interface pendant la partie : l'état du joueur en haut, les messages au centre, l'aide
## en bas, l'écran du sikidy et le menu d'actes.
##
## Un CanvasLayer est dessiné par-dessus le monde et ne bouge pas avec la caméra : c'est
## là qu'on met tout ce qui doit rester fixe à l'écran. Il échappe aussi à la teinte de nuit.

## Durée d'affichage d'un message avant son fondu, en secondes.
const NOTICE_DURATION := 4.0
const NOTICE_FADE := 1.0

@onready var sikidy_panel: SikidyPanel = %SikidyPanel
@onready var act_menu: ActMenu = %ActMenu
@onready var notebook_panel: NotebookPanel = %NotebookPanel
@onready var _status: Label = %Status
@onready var _notice: Label = %Notice

var _notice_tween: Tween
## L'image (frame) où le dernier message a été affiché.
var _notice_frame := -1


func show_status(text: String) -> void:
	_status.text = text


## Affiche un message quelques secondes, puis le fait disparaître en fondu.
## Plusieurs messages envoyés pendant la même image (un choix ET le fady qu'il brise)
## s'affichent ensemble, l'un sous l'autre, au lieu de s'effacer.
func notify(text: String) -> void:
	var frame := Engine.get_process_frames()
	_notice.text = (_notice.text + "\n" + text) if frame == _notice_frame else text
	_notice_frame = frame
	_notice.modulate.a = 1.0
	# Un nouveau message interrompt le fondu du précédent.
	if _notice_tween != null:
		_notice_tween.kill()
	_notice_tween = create_tween()
	_notice_tween.tween_interval(NOTICE_DURATION)
	_notice_tween.tween_property(_notice, "modulate:a", 0.0, NOTICE_FADE)
