shader_type canvas_item;
// Le courant de la rivière sur le sol peint (lot 10) : de petits reflets clairs glissent vers le
// sud, un pixel du dessin à la fois (le pixel art reste net). Une seconde couche, plus lente et
// plus rare, pose des éclats de ciel : les reflets se croisent au lieu de défiler d'un bloc.
// Seuls les pixels d'eau bougent (le masque est blanc là où il y a de l'eau), et seulement l'eau
// sombre : l'écume et le bord clair restent en place.

// Blanc là où il y a de l'eau (ch1_water_mask.png, même taille que le sol).
uniform sampler2D water_mask : filter_nearest;
// Vitesse du courant, en pixels du dessin par seconde.
uniform float speed = 7.0;
// La part des tronçons de rangée qui portent un reflet (0 = aucun, 1 = tous).
uniform float density : hint_range(0.0, 1.0) = 0.3;
uniform vec4 crest_color : source_color = vec4(0.392, 0.714, 0.729, 1.0);
uniform vec4 sky_color : source_color = vec4(0.616, 0.722, 0.776, 1.0);

varying vec4 tint;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	float wet = step(0.5, texture(water_mask, UV).r);
	// Le pixel du dessin, en nombres entiers.
	vec2 px = floor(UV / TEXTURE_PIXEL_SIZE);
	// La rangée « glisse » vers le sud : on lit la rangée d'où vient l'eau.
	float row = px.y - floor(TIME * speed);
	float segment = floor(px.x / 7.0);
	float start = floor(hash(vec2(row, segment + 17.0)) * 4.0);
	float dash = 2.0 + floor(hash(vec2(segment + 3.0, row - 5.0)) * 3.0);
	float local = mod(px.x, 7.0);
	float crest = step(hash(vec2(segment, row)), density) * step(start, local) * step(local, start + dash - 1.0);
	float sky_row = px.y - floor(TIME * speed * 0.45) + 211.0;
	float sky = step(hash(vec2(floor((px.x + 3.0) / 11.0), sky_row)), 0.1) * step(mod(px.x + 3.0, 11.0), 1.0);
	// L'eau sombre seulement (le bord clair et l'écume ne bougent pas).
	float deep = step(dot(base.rgb, vec3(0.333)), 0.47);
	vec3 color = base.rgb;
	color = mix(color, crest_color.rgb, crest * wet * deep);
	color = mix(color, sky_color.rgb, sky * wet * deep * (1.0 - crest));
	COLOR = vec4(color, base.a) * tint;
}
