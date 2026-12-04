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


## La taille des cases des personnages et des objets dessinés sur la grille de 32 × 32.
const CELL := Vector2i(32, 32)


## Prépare un Sprite2D : sa texture, un agrandissement entier, et les pieds sur la position
## du nœud.
static func setup_sprite(sprite: Sprite2D, texture: Texture2D, scale_factor: int = SCALE) -> void:
	sprite.texture = texture
	sprite.centered = false
	sprite.offset = -feet_of(texture)
	sprite.scale = Vector2.ONE * scale_factor


## Le point du dessin qui touche le sol. Deux familles de dessins cohabitent :
## - les cases de 32 × 32 (personnages, objets) : les pieds sont en FOOT_ANCHOR ;
## - les accessoires des lieux (lot 5 : maison, puits, grenier...), recadrés au plus juste :
##   ils sont posés par le milieu de leur bord du bas.
static func feet_of(texture: Texture2D) -> Vector2:
	if texture == null or Vector2i(texture.get_size()) == CELL:
		return FOOT_ANCHOR
	return Vector2(floorf(texture.get_width() / 2.0), texture.get_height() - 1)


## La hauteur à l'écran d'un dessin posé sur ses pieds : sert à placer un nom au-dessus.
## Sans dessin, celle d'un personnage (une case de 32 × 32).
static func height_above_feet(scale_factor: int = SCALE, texture: Texture2D = null) -> float:
	return feet_of(texture).y * scale_factor
