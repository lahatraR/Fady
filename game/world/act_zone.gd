class_name ActZone
extends Area2D
## Une zone du monde qui déclenche un acte quand le joueur y entre :
## entrer dans le bois sacré, traverser la rivière...
##
## Elle se règle entièrement dans l'Inspecteur (le verbe, la cible) : ajouter une zone ne
## demande aucune ligne de code. La zone ne sait pas si cet acte est fady : elle le signale,
## c'est tout.

## L'acte fait en entrant dans la zone.
@export var verb: PlayerAction.Verb = PlayerAction.Verb.ENTER
## Ce sur quoi porte l'acte, par exemple &"sacred_wood".
@export var target: StringName


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	# Une Area2D détecte tous les corps physiques : on ne réagit qu'au joueur.
	var player := body as Player
	if player != null:
		player.act(verb, target)
