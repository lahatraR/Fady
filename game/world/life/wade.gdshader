// Dans l'eau jusqu'aux chevilles : on ne dessine pas ce qui passe sous la surface.
//
// La figure place ses pieds sur l'origine de son nœud ; quand elle entre dans l'eau, son
// dessin descend de quelques pixels (Figure.sink). La surface reste à l'origine : tout ce qui
// est plus bas qu'elle (y > 0, en coordonnées locales, avant l'agrandissement) est caché.
shader_type canvas_item;

varying float local_y;

void vertex() {
	local_y = VERTEX.y;
}

void fragment() {
	if (local_y > 0.0) {
		discard;
	}
}
