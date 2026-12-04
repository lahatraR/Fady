class_name Hud
extends CanvasLayer
## L'interface pendant la partie : la barre d'état en haut, les messages au centre, l'aide
## en bas, l'écran du sikidy, le menu d'actes et le carnet.
##
## Un CanvasLayer est dessiné par-dessus le monde et ne bouge pas avec la caméra : c'est
## là qu'on met tout ce qui doit rester fixe à l'écran. Il échappe aussi à la teinte de nuit.

## Durée d'affichage d'un message avant son fondu, en secondes.
const NOTICE_DURATION := 4.0
const NOTICE_FADE := 1.0

## Les icônes qui changent selon l'état (preload charge l'image une fois, au chargement).
const PHASE_ICONS := {
	false: preload("res://art/icons/icon_day.png"),
	true: preload("res://art/icons/icon_night.png"),
}
const SHOES_ICONS := {
	true: preload("res://art/icons/icon_shoes.png"),
	false: preload("res://art/icons/icon_barefoot.png"),
}
## L'icône de chaque objet que le joueur peut porter.
const ITEM_ICONS := {
	&"honey": preload("res://art/icons/icon_honey.png"),
}

@onready var sikidy_panel: SikidyPanel = %SikidyPanel
@onready var act_menu: ActMenu = %ActMenu
@onready var notebook_panel: NotebookPanel = %NotebookPanel
@onready var judgement_panel: JudgementPanel = %JudgementPanel
@onready var run_end_panel: RunEndPanel = %RunEndPanel
@onready var help_panel: HelpPanel = %HelpPanel
@onready var _notice: Label = %Notice
@onready var _breath_value: Label = %BreathValue
@onready var _hasina_value: Label = %HasinaValue
@onready var _tody_value: Label = %TodyValue
@onready var _seeds_value: Label = %SeedsValue
@onready var _phase_icon: TextureRect = %PhaseIcon
@onready var _day_value: Label = %DayValue
@onready var _shoes_icon: TextureRect = %ShoesIcon
@onready var _shoes_value: Label = %ShoesValue
@onready var _item_group: Control = %ItemGroup
@onready var _item_icon: TextureRect = %ItemIcon
@onready var _item_value: Label = %ItemValue

var _notice_tween: Tween
## L'image (frame) où le dernier message a été affiché.
var _notice_frame := -1


## Met la barre d'état à jour à partir d'une photo de l'état du joueur.
func show_status(status: HudStatus) -> void:
	_breath_value.text = "%d/%d" % [status.breath, status.max_breath]
	# Au dernier souffle, la valeur passe au rouge fady : le danger se voit d'un coup d'œil.
	if status.breath <= 1:
		_breath_value.add_theme_color_override("font_color", Palette.FADY_RED)
	else:
		_breath_value.remove_theme_color_override("font_color")
	_hasina_value.text = str(status.hasina)
	_tody_value.text = "%d · %s" % [status.tody, status.tier_name]
	_seeds_value.text = str(status.seeds)
	_phase_icon.texture = PHASE_ICONS[status.is_night]
	var day_text := GameText.DAY_NUMBER % [status.day, status.run_days]
	if status.is_sacred_day:
		day_text += GameText.SACRED_DAY_TAG
	_day_value.text = "%s · %s" % [day_text, GameText.PHASE_NIGHT if status.is_night else GameText.PHASE_DAY]
	_shoes_icon.texture = SHOES_ICONS[status.wearing_shoes]
	_shoes_value.text = GameText.SHOES_ON if status.wearing_shoes else GameText.SHOES_OFF
	# Le groupe « objet porté » n'apparaît que quand le joueur porte quelque chose.
	_item_group.visible = not status.carried_item.is_empty()
	if _item_group.visible:
		_item_icon.texture = ITEM_ICONS.get(status.carried_item)
		var item_name: String = GameText.SUBJECTS.get(status.carried_item, String(status.carried_item))
		_item_value.text = item_name.capitalize()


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
