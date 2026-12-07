class_name Place
extends Node2D
## Un lieu monté dans la carte, à l'écart de son terrain : un lieu de combat (BattleSite) ou
## l'intérieur d'une maison (Interior).
##
## SiteTravel y mène le héros par un fondu au noir, et la caméra ne montre plus que lui (ses
## limites suivent bounds()). Le monde ne change pas de scène : l'horloge, le HUD, les quêtes
## continuent comme ailleurs.

## Le joueur veut repartir (le passage du lieu, ou le seuil de la porte).
signal exit_requested

## La taille d'un lieu, en pixels du monde : un écran.
const SIZE := Vector2(1152, 648)

## Le nom du lieu (« Clairière du bois sacré », « Chez l'ombiasy »).
var display_name := ""


## Le rectangle du lieu dans le monde (pour la caméra).
func bounds() -> Rect2:
	return Rect2(global_position, SIZE)


## Où le héros arrive dans le lieu, dans le monde.
func arrival_point() -> Vector2:
	return global_position + SIZE / 2.0


## Où le héros regarde en arrivant (Vector2.ZERO : il garde son regard).
func arrival_facing() -> Vector2:
	return Vector2.ZERO


## Vrai si ce point du monde est dans le lieu.
func contains(world_point: Vector2) -> bool:
	return bounds().has_point(world_point)
