// Le dessin d'une figure (personnage ou animal), avec deux effets :
//
// - dans l'eau jusqu'aux chevilles (wade) : on ne dessine pas ce qui passe sous la surface.
//   La figure place ses pieds sur l'origine de son nœud ; quand elle entre dans l'eau, son
//   dessin descend de quelques pixels (Figure.sink). La surface reste à l'origine : tout ce
//   qui est plus bas qu'elle (y > 0, en coordonnées locales, avant l'agrandissement) est caché.
// - l'éclat d'un coup reçu (flash) : le dessin vire à une seule couleur (crème), un instant.
//   L'ombre, à demi transparente, ne change pas.
shader_type canvas_item;

uniform bool wade = false;
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(0.953, 0.902, 0.784, 1.0);

varying float local_y;

void vertex() {
	local_y = VERTEX.y;
}

void fragment() {
	if (wade && local_y > 0.0) {
		discard;
	}
	// COLOR contient déjà le pixel du dessin (et la teinte du nœud).
	float solid = step(0.5, COLOR.a);
	COLOR.rgb = mix(COLOR.rgb, flash_color.rgb, flash * solid);
}
