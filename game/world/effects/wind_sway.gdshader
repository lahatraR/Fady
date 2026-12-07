shader_type canvas_item;
// Le vent dans le feuillage : le haut du dessin se décale d'un pixel (du dessin) à gauche et
// à droite, le bas reste immobile (le tronc ne bouge pas). Le décalage est toujours un
// nombre entier de pixels : le pixel art reste net. Chaque arbre a son propre rythme (il
// dépend de sa place dans le monde) : la forêt ne se balance pas comme un seul bloc.
// Un seul matériau est partagé par tous les arbres (wind_sway.tres) : régler « strength »
// règle le vent de toute la forêt.
//
// Les plantes qu'on traverse (fougères, herbes hautes) ont leur propre matériau
// (wind_parting.tres, « parts » vrai) : elles s'écartent aussi devant le héros. Elles se
// couchent un peu sous ses pas (leur haut descend), ce qui est à gauche de lui penche à gauche,
// ce qui est à droite penche à droite, et un mince passage s'ouvre là où il marche. Le pied
// des plantes ne bouge pas.

// Décalage maximal du haut du dessin, en pixels du dessin.
uniform float strength : hint_range(0.0, 3.0) = 1.0;
// Vitesse du balancement.
uniform float speed = 1.2;
// Jusqu'où le dessin bouge, depuis le haut (0 = rien ne bouge, 1 = tout le dessin).
uniform float foliage = 0.7;
// Vrai : la plante s'écarte devant le héros.
uniform bool parts = false;
// Où est le héros (ses pieds, en pixels du monde) : la végétation le règle à chaque image.
uniform vec2 hero = vec2(-10000.0, -10000.0);
// Jusqu'où (pixels du monde) une plante sent le héros passer : de côté (x), devant ou
// derrière elle (y).
uniform vec2 part_reach = vec2(24.0, 14.0);
// De combien de pixels (du dessin) le haut d'une plante s'écarte, et se couche, au plus.
uniform float part_strength = 2.0;
uniform float part_press = 4.0;

varying vec4 tint;
varying float phase;
// Le pied de la plante, et l'abscisse de ce pixel, dans le monde.
varying vec2 origin;
varying float world_x;

void vertex() {
	tint = COLOR;
	// La position de l'arbre dans le monde décale son rythme.
	origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xy;
	phase = origin.x * 0.013 + origin.y * 0.007;
	world_x = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).x;
}

void fragment() {
	// 1 tout en haut, 0 à la limite du feuillage et en dessous.
	float weight = clamp((foliage - UV.y) / foliage, 0.0, 1.0);
	// Deux ondulations mêlées : un balancement lent et des petites rafales.
	float wind = sin(TIME * speed + phase) * 0.65 + sin(TIME * speed * 2.7 + phase * 1.9) * 0.35;
	// Le héros tout près : la plante s'écarte de lui (0 quand il est loin).
	float push = 0.0;
	float press = 0.0;
	float side = world_x - hero.x;
	if (parts) {
		vec2 away = abs(hero - origin);
		float near = (1.0 - smoothstep(part_reach.x * 0.5, part_reach.x, away.x))
				* (1.0 - smoothstep(part_reach.y * 0.5, part_reach.y, away.y));
		push = sign(side) * near * part_strength;
		press = near * part_press;
	}
	float shift = round((wind * strength + push) * weight);
	float drop = round(press * weight);
	vec2 uv = UV - vec2(shift * TEXTURE_PIXEL_SIZE.x, drop * TEXTURE_PIXEL_SIZE.y);
	vec4 color = texture(TEXTURE, uv);
	// Hors du dessin : transparent (sinon le bord du dessin serait étiré).
	color.a *= step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y);
	// Le passage qui s'ouvre : là où marche le héros, les tiges se sont écartées.
	float opened = abs(round(push * weight));
	color.a *= step(opened, abs(side) / 2.0);
	COLOR = color * tint;
}
