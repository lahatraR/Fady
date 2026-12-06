class_name Hit
extends RefCounted
## Un coup porté : ce qu'il coûte, d'où il vient, comment il pousse. Et, une fois reçu, ce
## qui s'est passé (arrêté par une garde, paré au bon moment).
##
## La zone qui frappe (Hitbox) le fabrique au moment du choc et le donne à la zone touchée
## (Hurtbox). Celui qui reçoit le coup y écrit sa réponse (blocked, parried) : l'attaquant la
## lit ensuite (un lambo dont la charge est parée est déséquilibré).

## Ce que coûte le coup : du courage pour un lambo, un souffle pour le héros.
var damage := 1
## La direction de la poussée, de l'attaquant vers la cible (longueur 1).
var direction := Vector2.ZERO
## La force de la poussée, en pixels par seconde au moment du choc.
var knockback := 0.0
## Qui frappe (le héros, un lambo).
var source: Node2D
## La sorte de coup : &"stick", &"stick_heavy" (le 3e coup), &"charge".
var kind := &""
## Où le coup a porté, dans le monde (là où jaillit l'éclat).
var position := Vector2.ZERO
## Vrai si la garde ne l'arrête pas (une vague, l'onde d'un piétinement) : il faut l'esquiver.
var unblockable := false

## Réponse de celui qui reçoit : le coup a été arrêté par sa garde.
var blocked := false
## Réponse de celui qui reçoit : la garde a été levée au bon moment (parade parfaite).
var parried := false


## Le corps auquel appartient une zone de coup (le joueur, un lambo) : son premier parent qui
## est un corps physique. C'est lui qu'on pousse, et on mesure les directions de ses pieds à
## d'autres pieds : un coup vers la gauche pousse vers la gauche, quelle que soit la hauteur
## où il porte.
static func body_of(node: Node) -> Node2D:
	var parent := node.get_parent()
	while parent != null and not parent is PhysicsBody2D:
		parent = parent.get_parent()
	return parent as Node2D
