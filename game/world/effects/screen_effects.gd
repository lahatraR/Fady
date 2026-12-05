class_name ScreenEffects
extends CanvasLayer
## Les effets qui touchent tout l'écran : l'ambiance selon le tody (le « monde en colère »),
## l'éclair d'une transgression, et le tremblement de la caméra.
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

## La caméra à faire trembler. Se branche dans l'Inspecteur.
@export var camera: Camera2D

## Le palier actuellement affiché.
var current_tier: TodyRules.Tier = TodyRules.Tier.AT_PEACE

var _shake_strength := 0.0
var _shake_time_left := 0.0
var _shake_duration := 0.0
var _mood_tween: Tween
var _flash_tween: Tween

@onready var _mood: ColorRect = $Mood
@onready var _flash: ColorRect = $Flash


func _ready() -> void:
	_flash.color.a = 0.0
	_apply_mood(MOOD_BY_TIER[current_tier])


## Montre l'ambiance d'un palier de tody. instant = sans transition (début de partie).
func show_tier(tier: TodyRules.Tier, instant: bool = false) -> void:
	current_tier = tier
	var target := MOOD_BY_TIER[tier]
	if _mood_tween != null:
		_mood_tween.kill()
	if instant:
		_apply_mood(target)
		return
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


func _process(delta: float) -> void:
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
	# En paix, la couche est cachée : inutile de faire travailler la carte graphique pour rien.
	_mood.visible = mood != Vector2.ZERO


func _mood_strength(parameter: String) -> float:
	return (_mood.material as ShaderMaterial).get_shader_parameter(parameter)
