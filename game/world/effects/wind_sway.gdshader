shader_type canvas_item;
// Le vent dans le feuillage : le haut du dessin se décale d'un pixel (du dessin) à gauche et
// à droite, le bas reste immobile (le tronc ne bouge pas). Le décalage est toujours un
// nombre entier de pixels : le pixel art reste net. Chaque arbre a son propre rythme (il
// dépend de sa place dans le monde) : la forêt ne se balance pas comme un seul bloc.
// Un seul matériau est partagé par tous les arbres (wind_sway.tres) : régler « strength »
// règle le vent de toute la forêt.

// Décalage maximal du haut du dessin, en pixels du dessin.
uniform float strength : hint_range(0.0, 3.0) = 1.0;
// Vitesse du balancement.
uniform float speed = 1.2;
// Jusqu'où le dessin bouge, depuis le haut (0 = rien ne bouge, 1 = tout le dessin).
uniform float foliage = 0.7;

varying vec4 tint;
varying float phase;

void vertex() {
	tint = COLOR;
	// La position de l'arbre dans le monde décale son rythme.
	vec2 origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xy;
	phase = origin.x * 0.013 + origin.y * 0.007;
}

void fragment() {
	// 1 tout en haut, 0 à la limite du feuillage et en dessous.
	float weight = clamp((foliage - UV.y) / foliage, 0.0, 1.0);
	// Deux ondulations mêlées : un balancement lent et des petites rafales.
	float wind = sin(TIME * speed + phase) * 0.65 + sin(TIME * speed * 2.7 + phase * 1.9) * 0.35;
	float shift = round(wind * strength * weight);
	vec2 uv = UV - vec2(shift * TEXTURE_PIXEL_SIZE.x, 0.0);
	vec4 color = texture(TEXTURE, uv);
	// Hors du dessin : transparent (sinon le bord du dessin serait étiré).
	color.a *= step(0.0, uv.x) * step(uv.x, 1.0);
	COLOR = color * tint;
}
