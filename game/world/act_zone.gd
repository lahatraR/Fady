class_name ActZone
extends Area2D
## Une zone du monde qui déclenche un acte quand le joueur y entre :
## entrer dans le bois sacré, traverser la rivière...
##
## Elle se règle entièrement dans l'Inspecteur (le verbe, la cible, lieu saint ou non) :
## ajouter une zone ne demande aucune ligne de code. La zone ne sait pas si cet acte est
## fady : elle le signale, c'est tout.

## L'acte fait en entrant dans la zone.
@export var verb: PlayerAction.Verb = PlayerAction.Verb.ENTER
## Ce sur quoi porte l'acte, par exemple &"sacred_wood".
@export var target: StringName
## Vrai pour un lieu saint : en sortir ouvre un court moment où « se retourner » compte.
@export var sacred_place := false
## Facultatif : la forme dessinée de la zone (un Polygon2D). Si elle est renseignée, la zone
## de détection est construite à partir d'elle : ce qu'on voit est exactement ce qui compte.
## Redessiner la forme dans l'éditeur suffit, la détection suit.
@export var visual_shape: Polygon2D


func _ready() -> void:
	if visual_shape != null:
		var detection := CollisionPolygon2D.new()
		detection.polygon = visual_shape.polygon
		detection.position = visual_shape.position
		add_child(detection)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	# Une Area2D détecte tous les corps physiques : on ne réagit qu'au joueur.
	var player := body as Player
	if player != null:
		player.act(verb, target)


func _on_body_exited(body: Node2D) -> void:
	var player := body as Player
	if player != null and sacred_place:
		player.on_left_sacred_place(global_position)
