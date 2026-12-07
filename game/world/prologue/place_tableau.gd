class_name PlaceTableau
extends Tableau
## Un tableau où l'on joue : un lieu du lot 5 (trois calques), le héros, et ce qui s'y passe
## (passants, véhicules, gens à retrouver, endroits où appuyer sur E).
##
## Le tableau construit lui-même le décor, le héros, la caméra et les murs : chaque scène
## n'a qu'à poser ce qui lui est propre (foule, voies, sorties...). Le tableau est trié en Y :
## les passants, les véhicules et le héros passent les uns devant les autres au bon moment.
##
## Les murs : un rectangle où l'on peut marcher (walk_area), et des obstacles (le tapis à
## bagages, les guichets, les bus...) où l'on ne peut pas entrer. Tout se règle dans
## l'Inspecteur, en pixels du monde (le dessin du lieu, affiché × 2 : 1152 × 648).

const PLAYER_SCENE := preload("res://actors/player/player.tscn")
## Épaisseur des murs autour de la zone de marche, en pixels.
const WALL_THICKNESS := 64.0
## Combien de temps quelqu'un parle des mains pendant une réplique du dialogue, en secondes.
const TALK_GESTURE := 2.4

## Le lieu (dossier art/places/), par exemple « airport ».
@export var place := "airport"
## Vrai : de nuit, lampes allumées.
@export var night := false
## Où le héros apparaît, et vers où il regarde.
@export var player_start := Vector2(576.0, 520.0)
@export var player_facing := Vector2.DOWN
## Le rectangle où l'on peut marcher.
@export var walk_area := Rect2(16.0, 96.0, 1120.0, 536.0)
## Les endroits où l'on ne peut pas entrer.
@export var obstacles: Array[Rect2] = []

var backdrop: LocationBackdrop
var player: Player
var camera: Camera2D
## Le repère du but : il montre où aller (voir set_goal).
var marker: GoalMarker


func _ready() -> void:
	y_sort_enabled = true
	backdrop = LocationBackdrop.new()
	backdrop.name = "Backdrop"
	backdrop.place = place
	backdrop.night = night
	add_child(backdrop)
	move_child(backdrop, 0)
	player = PLAYER_SCENE.instantiate() as Player
	player.location = &"prologue"
	player.position = player_start
	add_child(player)
	player.look(player_facing)
	marker = GoalMarker.new()
	marker.name = "GoalMarker"
	marker.hero = player
	add_child(marker)
	camera = Camera2D.new()
	camera.name = "Camera"
	camera.position = LocationBackdrop.SIZE / 2.0
	add_child(camera)
	camera.make_current()
	get_viewport().size_changed.connect(_fit_camera)
	_fit_camera()
	_build_walls()


## Le lieu couvre toute la fenêtre, sans bande noire : si la fenêtre n'a pas les proportions
## du dessin, on agrandit un peu et on rogne les bords.
func _fit_camera() -> void:
	var view := get_viewport_rect().size
	var zoom := maxf(view.x / LocationBackdrop.SIZE.x, view.y / LocationBackdrop.SIZE.y)
	camera.zoom = Vector2.ONE * maxf(zoom, 1.0)


## « Ton but », et le repère vers target (quelqu'un, un objet, une sortie) : height, la
## hauteur du repère au-dessus de lui (GoalMarker.HEAD pour quelqu'un).
func set_goal(text: String, target: Node2D = null, height := GoalMarker.HEAD) -> void:
	super(text, target, height)
	if target == null or text.is_empty():
		marker.clear()
	else:
		marker.point_at(target, height)


## Les paroles de quelqu'un, dans une bulle au-dessus de sa tête. Renvoie le temps qu'il
## faut pour la lire.
func say(speaker: Node2D, text: String, gloss: String = "") -> float:
	var bubble := speaker.get_node_or_null(^"Bubble") as SpeechBubble
	if bubble == null:
		bubble = Talker.BUBBLE_SCENE.instantiate() as SpeechBubble
		bubble.name = "Bubble"
		bubble.position = Vector2(0.0, -Villager.VOICE_HEIGHT)
		speaker.add_child(bubble)
	bubble.say(text, gloss)
	var figure := Figure.of(speaker)
	var duration := SpeechBubble.reading_time(text + gloss)
	if figure != null and not figure.is_performing() and not figure.is_seated():
		figure.gesture(&"talk", duration)
	return duration


## Quelqu'un parle dans le panneau de dialogue : s'il est dans le décor, il parle aussi des
## mains (s'il n'est pas assis ni en plein geste à deux).
func _on_line_spoken(who: String) -> void:
	for child: Node in get_children():
		var figure := Figure.of(child)
		if figure == null or Portraits.face_key(figure.character) != Portraits.face_key(who):
			continue
		if not figure.is_performing() and not figure.is_seated():
			figure.gesture(&"talk", TALK_GESTURE)
		return


## Dit une phrase et attend qu'on ait eu le temps de la lire.
func say_and_wait(speaker: Node2D, text: String, gloss: String = "") -> void:
	await wait(say(speaker, text, gloss))


## Le héros pense tout haut, et on attend qu'il ait fini.
func think_and_wait(text: String) -> void:
	player.think(text)
	await wait(SpeechBubble.reading_time(text))


## Mène le héros jusqu'à ce point ; on attend qu'il y soit.
func lead_player(point: Vector2) -> void:
	player.walk_to(point)
	await player.arrived


func _build_walls() -> void:
	var walls := StaticBody2D.new()
	walls.name = "Walls"
	add_child(walls)
	var area := walk_area
	var t := WALL_THICKNESS
	var sides: Array[Rect2] = [
		Rect2(area.position.x - t, area.position.y - t, area.size.x + 2.0 * t, t),
		Rect2(area.position.x - t, area.end.y, area.size.x + 2.0 * t, t),
		Rect2(area.position.x - t, area.position.y, t, area.size.y),
		Rect2(area.end.x, area.position.y, t, area.size.y),
	]
	sides.append_array(obstacles)
	for rect: Rect2 in sides:
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		var collision := CollisionShape2D.new()
		collision.shape = shape
		collision.position = rect.get_center()
		walls.add_child(collision)
