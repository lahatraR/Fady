// Les couleurs de tout l'écran : l'heure du jour (priorité 4), puis le « monde en colère »
// (GDD, section 13).
// - L'heure : le soir, la nuit et l'aube passent l'image par leur table de couleurs
//   (hours_lut.png, dessinée par paint_hours.py) ; le jour, l'image reste telle qu'elle est
//   peinte. Entre deux moments, les deux tables se mélangent.
// - La colère : plus le tody monte, plus le monde perd ses couleurs et plus les bords de
//   l'écran s'assombrissent.
//
// Un shader est un petit programme exécuté par la carte graphique pour CHAQUE pixel de
// l'écran. Celui-ci lit l'image du monde déjà dessinée (screen_texture), la transforme,
// et la redessine par-dessus. Tout se fait ici, en une seule lecture de l'écran.
shader_type canvas_item;

// L'image de l'écran, telle que dessinée avant cette couche. « nearest » : on garde les
// pixels nets du pixel art.
uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
// Les tables de couleurs, l'une sous l'autre : heure dorée, crépuscule, nuit, aube. Chacune
// fait 16 cases de 16 × 16 : dans la case b, le pixel (r, g) donne la couleur que prend
// (r, g, b). « linear » : la carte graphique mélange les pixels voisins d'une case (r et g) ;
// on mélange nous-mêmes deux cases voisines (b).
uniform sampler2D hours_lut : filter_linear, repeat_disable;
// Le poids de chaque table : x = heure dorée, y = crépuscule, z = nuit, w = aube. Ce qui
// manque pour faire 1, c'est le jour (l'image telle quelle).
uniform vec4 hours = vec4(0.0);
// 0 = couleurs d'origine, 1 = entièrement gris cendre.
uniform float desaturation : hint_range(0.0, 1.0) = 0.0;
// 0 = aucun assombrissement, 1 = bords de l'écran presque noirs (les « ombres longues »).
uniform float darkness : hint_range(0.0, 1.0) = 0.0;
// Le gris cendre de la palette FADY, pour un gris chaud plutôt qu'un gris froid.
uniform vec4 ash_color : source_color = vec4(0.557, 0.541, 0.502, 1.0);

const float CELLS = 16.0;
const float TABLES = 4.0;

// La couleur que prend « color » dans la table numéro « table » (0 = heure dorée).
vec3 graded(vec3 color, float table) {
	float blue = clamp(color.b, 0.0, 1.0) * (CELLS - 1.0);
	float low = floor(blue);
	float high = min(low + 1.0, CELLS - 1.0);
	// Au centre des pixels de la case : le mélange ne déborde jamais sur la case voisine.
	vec2 inside = clamp(color.rg, 0.0, 1.0) * (CELLS - 1.0) + 0.5;
	vec2 size = vec2(CELLS * CELLS, CELLS * TABLES);
	vec3 a = texture(hours_lut, (vec2(low * CELLS, table * CELLS) + inside) / size).rgb;
	vec3 b = texture(hours_lut, (vec2(high * CELLS, table * CELLS) + inside) / size).rgb;
	return mix(a, b, blue - low);
}

void fragment() {
	vec3 color = texture(screen_texture, SCREEN_UV).rgb;
	// L'heure : on ne lit que les tables qui comptent en ce moment.
	float day = 1.0 - (hours.x + hours.y + hours.z + hours.w);
	vec3 hour_color = color * day;
	if (hours.x > 0.0) {
		hour_color += graded(color, 0.0) * hours.x;
	}
	if (hours.y > 0.0) {
		hour_color += graded(color, 1.0) * hours.y;
	}
	if (hours.z > 0.0) {
		hour_color += graded(color, 2.0) * hours.z;
	}
	if (hours.w > 0.0) {
		hour_color += graded(color, 3.0) * hours.w;
	}
	color = hour_color;
	// La luminosité perçue d'un pixel : l'œil voit le vert plus clair que le bleu.
	float brightness = dot(color, vec3(0.299, 0.587, 0.114));
	vec3 ashen = brightness * ash_color.rgb / dot(ash_color.rgb, vec3(0.299, 0.587, 0.114));
	color = mix(color, ashen, desaturation);
	// Vignette : plus on s'éloigne du centre de l'écran, plus c'est sombre.
	float distance_to_center = distance(SCREEN_UV, vec2(0.5));
	color *= 1.0 - darkness * smoothstep(0.25, 0.75, distance_to_center);
	COLOR = vec4(color, 1.0);
}
