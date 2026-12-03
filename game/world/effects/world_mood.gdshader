// Le « monde en colère » (GDD, section 13) : plus le tody monte, plus le monde perd ses
// couleurs et plus les bords de l'écran s'assombrissent.
//
// Un shader est un petit programme exécuté par la carte graphique pour CHAQUE pixel de
// l'écran. Celui-ci lit l'image du monde déjà dessinée (screen_texture), la transforme,
// et la redessine par-dessus.
shader_type canvas_item;

// L'image de l'écran, telle que dessinée avant cette couche. « nearest » : on garde les
// pixels nets du pixel art.
uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
// 0 = couleurs d'origine, 1 = entièrement gris cendre.
uniform float desaturation : hint_range(0.0, 1.0) = 0.0;
// 0 = aucun assombrissement, 1 = bords de l'écran presque noirs (les « ombres longues »).
uniform float darkness : hint_range(0.0, 1.0) = 0.0;
// Le gris cendre de la palette FADY, pour un gris chaud plutôt qu'un gris froid.
uniform vec4 ash_color : source_color = vec4(0.557, 0.541, 0.502, 1.0);

void fragment() {
	vec3 color = texture(screen_texture, SCREEN_UV).rgb;
	// La luminosité perçue d'un pixel : l'œil voit le vert plus clair que le bleu.
	float brightness = dot(color, vec3(0.299, 0.587, 0.114));
	vec3 ashen = brightness * ash_color.rgb / dot(ash_color.rgb, vec3(0.299, 0.587, 0.114));
	color = mix(color, ashen, desaturation);
	// Vignette : plus on s'éloigne du centre de l'écran, plus c'est sombre.
	float distance_to_center = distance(SCREEN_UV, vec2(0.5));
	color *= 1.0 - darkness * smoothstep(0.25, 0.75, distance_to_center);
	COLOR = vec4(color, 1.0);
}
