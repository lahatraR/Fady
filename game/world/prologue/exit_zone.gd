class_name ExitZone
extends Area2D
## La sortie d'un tableau du prologue : quand le héros y entre, la scène peut continuer.
##
## Fermée (open = faux), elle ne laisse pas passer : elle émet « refused » à la place (le
## héros pense alors à ce qu'il a oublié), et son indication reste cachée.

## Le héros est entré dans la sortie (elle est ouverte).
signal reached
## Le héros est entré dans la sortie, mais elle est fermée.
signal refused

## L'indication affichée au-dessus de la sortie quand elle est ouverte (« Sortie ▸ »).
@export var hint := "":
	set(value):
		hint = value
		_refresh()
## Vrai : on peut sortir.
@export var open := true:
	set(value):
		open = value
		_refresh()

var _label: Label
var _time := 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_label = Label.new()
	_label.name = "Hint"
	_label.add_theme_font_size_override(&"font_size", 16)
	_label.z_index = Interactable.LABEL_Z_INDEX
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.size = Vector2(200.0, 24.0)
	_label.position = Vector2(-100.0, -64.0)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)
	_refresh()


func _process(delta: float) -> void:
	# L'indication respire doucement, pour attirer l'œil sans clignoter.
	if _label != null and _label.visible:
		_time += delta
		_label.modulate.a = 0.65 + 0.35 * sin(_time * 3.0)


func _refresh() -> void:
	if _label != null:
		_label.text = hint
		_label.visible = open and not hint.is_empty()


func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	if open:
		reached.emit()
	else:
		refused.emit()
