class_name ScreenEffects
extends CanvasLayer
## Les effets qui touchent tout l'écran : les couleurs de l'heure (l'or du soir, le bleu de la
## nuit, le lilas de l'aube : les tables de couleurs de WorldClock), l'ambiance selon le tody (le
## « monde en colère », avec les ombres qui rampent au bord de l'écran), l'éclair d'une
## transgression, et le tremblement de la caméra.
##
## Cette couche est dessinée AU-DESSUS du monde mais SOUS le HUD : le monde se désature,
## l'interface reste nette et lisible. Elle ne connaît aucune règle : la carte lui dit quoi
## montrer.

## L'ambiance de chaque palier de tody, dans l'ordre de TodyRules.Tier :
## x = désaturation, y = assombrissement des bords. Valeurs de départ, à régler à l'œil.
const MOOD_BY_TIER: Array[Vector2] = [
	Vector2(0.0, 0.0), # En paix : couleurs chaudes intactes.
	Vector2(0.2, 0.15), # Murmures : le monde pâlit à peine.
	Vector2(0.4, 0.3), # Regard des ancêtres.
	Vector2(0.65, 0.45), # Colère.
	Vector2(0.85, 0.6), # Maudit : presque tout est gris cendre.
]
## Durée du passage d'une ambiance à l'autre, en secondes : le monde change doucement.
const MOOD_FADE := 1.5
const FLASH_FADE := 0.45
## Les ombres qui rampent au bas et au haut de l'écran (lot 8a : tody_shadow) : leur opacité à
## chaque palier, dans l'ordre de TodyRules.Tier. En paix et aux murmures, il n'y en a pas.
const SHADOWS_BY_TIER: Array[float] = [0.0, 0.0, 0.45, 0.7, 0.9]
const SHADOW_SHEET := preload("res://art/effects/fx_tody_shadow.png")
const SHADOW_FRAMES := 6
const SHADOW_FPS := 6.0

## La caméra à faire trembler. Se branche dans l'Inspecteur.
@export var camera: Camera2D
## L'horloge du monde : elle dit quelles tables de couleurs appliquer (le soir, la nuit, l'aube).
## Sans horloge, l'écran garde les couleurs du jour.
@export var clock: WorldClock

## Le palier actuellement affiché.
var current_tier: TodyRules.Tier = TodyRules.Tier.AT_PEACE

var _shake_strength := 0.0
var _shake_time_left := 0.0
var _shake_duration := 0.0
var _mood_tween: Tween
var _flash_tween: Tween
var _shadow_tween: Tween
## Les images des ombres, déjà agrandies × 2 (pour se répéter en pixels nets).
var _shadow_frames: Array[Texture2D] = []
## La bande du bas et celle du haut (retournée).
var _shadows: Array[TextureRect] = []
var _shadow_time := 0.0
## Ce que montre la couche des couleurs (Mood) : l'ambiance du tody (désaturation,
## assombrissement des bords) et le poids des tables de l'heure (dorée, crépuscule, nuit, aube).
var _tody_mood := Vector2.ZERO
var _hours := Vector4.ZERO

@onready var _mood: ColorRect = $Mood
@onready var _flash: ColorRect = $Flash


func _ready() -> void:
	_flash.color.a = 0.0
	_apply_mood(MOOD_BY_TIER[current_tier])
	_make_shadows()
	_set_shadows(SHADOWS_BY_TIER[current_tier])


## Vrai si les ombres du tody sont visibles (pour les tests).
func shadows_visible() -> bool:
	return not _shadows.is_empty() and _shadows[0].visible and _shadows[0].modulate.a > 0.0


## Montre l'ambiance d'un palier de tody. instant = sans transition (début de partie).
func show_tier(tier: TodyRules.Tier, instant: bool = false) -> void:
	current_tier = tier
	var target := MOOD_BY_TIER[tier]
	if _mood_tween != null:
		_mood_tween.kill()
	if _shadow_tween != null:
		_shadow_tween.kill()
	if instant:
		_apply_mood(target)
		_set_shadows(SHADOWS_BY_TIER[tier])
		return
	_shadow_tween = create_tween()
	_shadow_tween.tween_method(_set_shadows, _shadows[0].modulate.a, SHADOWS_BY_TIER[tier], MOOD_FADE)
	var start := Vector2(_mood_strength("desaturation"), _mood_strength("darkness"))
	_mood.visible = true
	_mood_tween = create_tween()
	# tween_method appelle _apply_mood avec des valeurs qui vont progressivement de start à target.
	_mood_tween.tween_method(_apply_mood, start, target, MOOD_FADE)


## Un éclair de couleur sur tout l'écran, qui s'efface en un instant.
func flash(color: Color, strength: float = 0.35) -> void:
	_flash.color = Color(color, strength)
	if _flash_tween != null:
		_flash_tween.kill()
	_flash_tween = create_tween()
	_flash_tween.tween_property(_flash, "color:a", 0.0, FLASH_FADE)


## L'écran part entièrement de cette couleur et s'en dégage doucement : l'arrivée dans le
## monde, après le fondu au noir de l'écran titre ou d'une nouvelle partie.
func fade_from(color: Color, duration: float) -> void:
	_flash.color = color
	if _flash_tween != null:
		_flash_tween.kill()
	_flash_tween = create_tween()
	_flash_tween.tween_property(_flash, "color:a", 0.0, duration).set_ease(Tween.EASE_IN)


## L'écran se couvre peu à peu de cette couleur (un évanouissement). Renvoie l'animation :
## on peut attendre sa fin (await ... .finished).
func fade_to(color: Color, duration: float) -> Tween:
	_flash.color = Color(color, 0.0)
	if _flash_tween != null:
		_flash_tween.kill()
	_flash_tween = create_tween()
	_flash_tween.tween_property(_flash, "color:a", 1.0, duration).set_ease(Tween.EASE_OUT)
	return _flash_tween


## Fait trembler la caméra. strength : décalage maximal en pixels.
func shake(strength: float = 6.0, duration: float = 0.35) -> void:
	_shake_strength = strength
	_shake_duration = duration
	_shake_time_left = duration


## Le poids des tables de couleurs de l'heure : x = heure dorée, y = crépuscule, z = nuit,
## w = aube (zéro partout : le jour).
func hours() -> Vector4:
	return _hours


func _process(delta: float) -> void:
	_animate_shadows(delta)
	if clock != null:
		_show_hours(clock.light())
	if camera == null or _shake_time_left <= 0.0:
		return
	_shake_time_left -= delta
	if _shake_time_left <= 0.0:
		camera.offset = Vector2.ZERO
		return
	# Le tremblement faiblit jusqu'à s'arrêter. round() : un décalage en pixels entiers,
	# pour ne pas brouiller le pixel art.
	var power := _shake_strength * (_shake_time_left / _shake_duration)
	camera.offset = Vector2(randf_range(-power, power), randf_range(-power, power)).round()


func _apply_mood(mood: Vector2) -> void:
	var material := _mood.material as ShaderMaterial
	material.set_shader_parameter("desaturation", mood.x)
	material.set_shader_parameter("darkness", mood.y)
	_tody_mood = mood
	_update_mood_visibility()


## Les tables de couleurs de l'heure, d'après la lumière de l'horloge (WorldClock.light()).
func _show_hours(light: PackedFloat32Array) -> void:
	var hours_now := Vector4(light[WorldClock.Moment.GOLDEN], light[WorldClock.Moment.DUSK],
			light[WorldClock.Moment.NIGHT], light[WorldClock.Moment.DAWN])
	if hours_now == _hours:
		return
	_hours = hours_now
	(_mood.material as ShaderMaterial).set_shader_parameter("hours", hours_now)
	_update_mood_visibility()


## En plein jour et en paix, la couche est cachée : inutile de faire travailler la carte
## graphique pour rien.
func _update_mood_visibility() -> void:
	_mood.visible = _tody_mood != Vector2.ZERO or _hours != Vector4.ZERO


## Les deux bandes d'ombre, sous l'éclair (l'éclair d'une transgression passe par-dessus).
func _make_shadows() -> void:
	var sheet := SHADOW_SHEET.get_image()
	var width := sheet.get_width() / SHADOW_FRAMES
	for k: int in SHADOW_FRAMES:
		var image := sheet.get_region(Rect2i(k * width, 0, width, sheet.get_height()))
		image.resize(width * PixelArt.SCALE, sheet.get_height() * PixelArt.SCALE, Image.INTERPOLATE_NEAREST)
		_shadow_frames.append(ImageTexture.create_from_image(image))
	var height := float(sheet.get_height() * PixelArt.SCALE)
	for top: bool in [false, true]:
		var band := TextureRect.new()
		band.name = "TodyShadowTop" if top else "TodyShadowBottom"
		band.texture = _shadow_frames[0]
		band.stretch_mode = TextureRect.STRETCH_TILE
		band.mouse_filter = Control.MOUSE_FILTER_IGNORE
		band.flip_v = top
		band.anchor_right = 1.0
		band.anchor_top = 0.0 if top else 1.0
		band.anchor_bottom = 0.0 if top else 1.0
		band.offset_top = 0.0 if top else -height
		band.offset_bottom = height if top else 0.0
		add_child(band)
		move_child(band, _flash.get_index())
		_shadows.append(band)


func _set_shadows(alpha: float) -> void:
	for band: TextureRect in _shadows:
		band.modulate.a = alpha
		band.visible = alpha > 0.0


func _animate_shadows(delta: float) -> void:
	if _shadows.is_empty() or not _shadows[0].visible:
		return
	_shadow_time += delta
	var frame := int(_shadow_time * SHADOW_FPS) % SHADOW_FRAMES
	for band: TextureRect in _shadows:
		band.texture = _shadow_frames[frame]


func _mood_strength(parameter: String) -> float:
	return (_mood.material as ShaderMaterial).get_shader_parameter(parameter)
