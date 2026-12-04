shader_type canvas_item;
// Le soir sur les hautes terres, pour l'écran titre.
//
// Le paysage du lot 5 est peint de jour, avec un ciel bleu uni. Ce shader repeint ce ciel
// (les pixels de la couleur exacte du ciel) en dégradé de coucher de soleil, par bandes
// nettes comme en pixel art, et teinte le reste (collines, nuages) de la lumière du soir.
// L'image d'origine n'est pas modifiée : on peut toujours revenir au jour.

// La couleur du ciel dans l'image de jour.
uniform vec3 sky_key : source_color = vec3(0.6157, 0.7216, 0.7765);
// Le dégradé, du haut du ciel à l'horizon : indigo de nuit, latérite, ocre.
uniform vec3 top_color : source_color = vec3(0.110, 0.141, 0.251);
uniform vec3 middle_color : source_color = vec3(0.478, 0.180, 0.118);
uniform vec3 horizon_color : source_color = vec3(0.914, 0.635, 0.231);
// Où est l'horizon (fraction de la hauteur de l'image), et où le dégradé passe à la latérite.
uniform float horizon : hint_range(0.0, 1.0) = 0.332;
uniform float middle : hint_range(0.0, 1.0) = 0.6;
// Le nombre de bandes du dégradé.
uniform float bands = 10.0;
// La lumière du soir sur tout ce qui n'est pas le ciel.
uniform vec3 land_tint : source_color = vec3(0.78, 0.68, 0.72);

void fragment() {
	vec4 color = texture(TEXTURE, UV);
	if (distance(color.rgb, sky_key) < 0.03) {
		float t = floor(clamp(UV.y / horizon, 0.0, 1.0) * bands) / bands;
		if (t < middle) {
			color.rgb = mix(top_color, middle_color, t / middle);
		} else {
			color.rgb = mix(middle_color, horizon_color, (t - middle) / (1.0 - middle));
		}
	} else {
		color.rgb *= land_tint;
	}
	COLOR = color;
}
