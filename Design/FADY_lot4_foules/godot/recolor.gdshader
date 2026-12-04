// FADY — recoloration des pièces livrées en gris (lumière / base / ombre)
shader_type canvas_item;
uniform vec4 light_color : source_color = vec4(0.957, 0.941, 0.902, 1.0);
uniform vec4 base_color : source_color = vec4(0.812, 0.784, 0.729, 1.0);
uniform vec4 shade_color : source_color = vec4(0.557, 0.541, 0.502, 1.0);
const vec3 KEY_LIGHT = vec3(0.957, 0.941, 0.902); // #F4F0E6
const vec3 KEY_BASE  = vec3(0.812, 0.784, 0.729); // #CFC8BA
const vec3 KEY_SHADE = vec3(0.557, 0.541, 0.502); // #8E8A80
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (distance(c.rgb, KEY_LIGHT) < 0.02) c.rgb = light_color.rgb;
	else if (distance(c.rgb, KEY_BASE) < 0.02) c.rgb = base_color.rgb;
	else if (distance(c.rgb, KEY_SHADE) < 0.02) c.rgb = shade_color.rgb;
	COLOR = c;
}
