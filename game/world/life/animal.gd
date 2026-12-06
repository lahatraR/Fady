class_name Animal
extends Node2D
## Un animal du village (lot 4) : zébu, poule, chien, chat, canard. Il flâne autour de sa
## place et fait ce que font les bêtes (brouter, picorer, s'asseoir, nager).
##
## Les animaux qui comptent pour les fady (le lémurien, le fosa) sont des objets du monde
## (WorldObject) : on peut agir sur eux. Ceux-ci sont le décor vivant du village.
##
## Tout se règle sur ce nœud, dans l'Inspecteur : il transmet les réglages à ses enfants.

## L'animal et sa robe, une entrée de animals/animals.json (« zebu_peau1 », « chicken_blanc »).
@export var animal := ""
## Ce qu'il fait à l'arrêt : « graze » (zébu), « peck » (poule), « sit » (chien, chat),
## « swim » (canard). Chaque animal n'a que les siennes (voir animals.json).
@export var rest_action := &"walk"
## Sa façon de se déplacer (« walk », « swim » pour un canard dans la rivière).
@export var walk_action := &"walk"
## Rayon de promenade autour de sa place, en pixels (0 : il reste là).
@export var radius := 40.0
## Vitesse, en pixels par seconde.
@export var speed := 18.0
## Durée (min, max) d'une pause entre deux trajets, en secondes.
@export var pause := Vector2(2.0, 6.0)
## La direction où il regarde au départ.
@export var facing := &"down"

## Ses pieds, en pixels à l'écran, selon l'animal (le début de son nom dans animals.json) :
## le héros ne passe pas à travers un zébu, ni même à travers une poule.
const FEET_BY_KIND := {
	"zebu": Vector2(36, 10),
	"dog": Vector2(16, 6),
	"cat": Vector2(12, 6),
	"chicken": Vector2(8, 4),
	"duck": Vector2(10, 5),
}


## Passe AVANT le _ready des enfants : son corps et sa façon de flâner sont réglés quand ils
## démarrent.
func _enter_tree() -> void:
	var figure := $Figure as Figure
	figure.animal = animal
	figure.action = rest_action
	figure.facing = facing
	var wander := $Wander as Wanderer
	wander.radius = radius
	wander.speed = speed
	wander.pause = pause
	wander.rest_action = rest_action
	wander.walk_action = walk_action
	for kind: String in FEET_BY_KIND:
		if animal.begins_with(kind):
			wander.feet = FEET_BY_KIND[kind]
