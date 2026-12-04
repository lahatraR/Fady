// FADY — chaleur qui tremble (paysage Sud). À poser sur un ColorRect au-dessus du calque « mid ».
// Non testé dans Godot : à vérifier à la première intégration.
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float start_y = 0.46;   // part de l'écran (0 = haut) où commence la vibration
uniform float amp_px = 2.0;     // amplitude en pixels d'écran (1 pixel d'art à l'échelle ×2)
uniform float speed = 6.0;
void fragment() {
    vec2 uv = SCREEN_UV;
    if (uv.y > start_y) {
        float px = SCREEN_PIXEL_SIZE.x * amp_px;
        uv.x += round(sin(uv.y / SCREEN_PIXEL_SIZE.y / 6.0 + TIME * speed)) * px;
    }
    COLOR = texture(screen_tex, uv);
}
