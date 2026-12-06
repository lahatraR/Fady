class_name Hurtbox
extends Area2D
## La zone où l'on peut être touché (le corps du héros, celui d'un lambo).
##
## Elle ne décide de rien : elle reçoit le coup et prévient son propriétaire (signal hurt),
## qui y répond (perdre un souffle, reculer, parer). Pendant une esquive ou juste après un
## coup reçu, elle est « invincible » : les coups passent à travers.
##
## Sa forme : une CollisionShape2D enfant, comme toute Area2D.

## Un coup vient de la toucher. Le propriétaire peut y écrire sa réponse (hit.blocked...).
signal hurt(hit: Hit)
## Un coup l'a traversée sans rien lui faire (le bâton dans la brume d'un esprit).
signal passed_through(hit: Hit)

## Son camp : un coup ne touche jamais quelqu'un de son propre camp.
@export var team := CombatRules.Team.HERO

## Vrai pour un esprit : les coups le traversent toujours. On l'apaise, on ne le frappe pas.
@export var ethereal := false
## Vrai pendant une esquive ou juste après un coup reçu.
var invincible := false


func _ready() -> void:
	# On peut la voir (monitorable) sans qu'elle regarde quoi que ce soit (monitoring).
	collision_layer = CombatRules.HURTBOX_LAYER
	collision_mask = 0
	monitoring = false
	monitorable = true


## Reçoit un coup. Renvoie faux s'il passe à travers (invincible).
func receive(hit: Hit) -> bool:
	if invincible:
		return false
	if ethereal:
		passed_through.emit(hit)
		return false
	hurt.emit(hit)
	return true
