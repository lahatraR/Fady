shader_type canvas_item;
// La rivière coule : la texture de l'eau glisse vers le sud, un pixel du dessin à la fois
// (le pixel art reste net). Une seconde couche de crêtes, en miroir et plus lente, passe
// par-dessus : les vagues se croisent et l'eau scintille, au lieu de défiler d'un bloc.

// Vitesse du courant, en pixels du dessin par seconde.
uniform float speed = 8.0;
// Vitesse de la seconde couche, par rapport à la première.
uniform float shimmer_speed = 0.45;
// Visibilité des crêtes de la seconde couche (0 = aucune).
uniform float shimmer = 0.5;

varying vec4 tint;

void vertex() {
	// La couleur du sommet contient la teinte du nœud (modulate) : on la garde pour la fin.
	tint = COLOR;
}

void fragment() {
	vec2 texel = TEXTURE_PIXEL_SIZE;
	// floor : on avance d'un pixel entier à la fois, jamais d'un demi-pixel flou.
	vec4 water = texture(TEXTURE, UV - vec2(0.0, floor(TIME * speed) * texel.y));
	vec2 mirrored = vec2(1.0 - UV.x, UV.y + 0.37);
	vec4 crests = texture(TEXTURE, mirrored - vec2(0.0, floor(TIME * speed * shimmer_speed) * texel.y));
	// Seuls les pixels clairs (les crêtes) de la seconde couche se posent sur l'eau.
	float is_crest = step(dot(water.rgb, vec3(0.333)) + 0.12, dot(crests.rgb, vec3(0.333)));
	COLOR = mix(water, crests, is_crest * shimmer) * tint;
}
