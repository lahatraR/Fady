shader_type canvas_item;
// Les ombres des nuages qui passent lentement sur le monde (lot 10b), de jour.
//
// Posé sur un rectangle qui couvre toute la carte, au-dessus du décor et des personnages (une
// ombre de nuage tombe sur tout). Les ombres suivent la grille du pixel art (un pixel du
// dessin = 2 pixels du monde) : un cœur d'ombre net, et une frange tramée (un pixel sur deux)
// qui adoucit le bord sans flou.

// La taille du rectangle, en pixels du monde.
uniform vec2 map_size = vec2(1600.0, 1000.0);
// Le vent qui pousse les nuages, en pixels du monde par seconde (lent : on doit à peine le voir).
uniform vec2 wind = vec2(6.0, 2.5);
// La taille d'un nuage, en pixels du monde.
uniform float cloud_scale = 420.0;
// La part du sol à l'ombre (0,38 = un gros tiers).
uniform float coverage = 0.38;
// La couleur de l'ombre (le vert le plus sombre du sous-bois) et son opacité au cœur.
uniform vec4 shadow_color : source_color = vec4(0.063, 0.172, 0.141, 0.18);
// 1 en plein jour ; 0 la nuit (réglé par le jeu : la nuit, il n'y a pas d'ombre de nuage).
uniform float strength : hint_range(0.0, 1.0) = 1.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float clouds(vec2 p) {
	float value = 0.0;
	float amplitude = 0.55;
	for (int i = 0; i < 4; i++) {
		value += amplitude * noise(p);
		p = p * 2.03 + vec2(17.0, 9.0);
		amplitude *= 0.48;
	}
	return value;
}

void fragment() {
	vec2 cell = floor(UV * map_size / 2.0);
	vec2 p = (cell * 2.0 - wind * TIME) / cloud_scale;
	float edge = clouds(p) - (1.0 - coverage);
	float core = step(0.035, edge);
	float checker = mod(cell.x + cell.y, 2.0);
	float fringe = step(0.0, edge) * (1.0 - core) * checker;
	COLOR = vec4(shadow_color.rgb, shadow_color.a * (core + 0.6 * fringe) * strength);
}
