class_name PixelArt
extends RefCounted
## Les réglages communs du pixel art de FADY, réunis à un seul endroit.
##
## Tous les dessins font 32 × 32 pixels (voir Design/FADY_prototypes_DA/LISEZMOI.md).
## Si un jour la taille ou le cadrage change, seul ce fichier est à modifier.

## Un pixel du dessin = 2 pixels à l'écran. Toujours un nombre ENTIER : avec 1,5, certains
## pixels feraient 1 pixel d'écran et d'autres 2, et le dessin paraîtrait déformé.
const SCALE := 2
## Le point du dessin qui touche le sol : les pieds. Le nœud est placé à cet endroit, ce qui
## permet de trier l'affichage par profondeur (ce qui est plus bas passe devant).
const FOOT_ANCHOR := Vector2(16, 29)


## Prépare un Sprite2D : sa texture, un agrandissement entier, et les pieds sur la position
## du nœud.
static func setup_sprite(sprite: Sprite2D, texture: Texture2D, scale_factor: int = SCALE) -> void:
	sprite.texture = texture
	sprite.centered = false
	sprite.offset = -FOOT_ANCHOR
	sprite.scale = Vector2.ONE * scale_factor


## La hauteur à l'écran d'un dessin posé sur ses pieds : sert à placer un nom au-dessus.
static func height_above_feet(scale_factor: int = SCALE) -> float:
	return FOOT_ANCHOR.y * scale_factor
