class_name Fireflies
extends CanvasLayer
## Des lucioles qui s'allument la nuit, comme dans la scène de nuit de la direction artistique.
##
## Elles ont leur propre couche : la teinte bleue de la nuit (le CanvasModulate du monde)
## ne s'applique qu'à la couche du monde, elle n'assombrit donc pas les lucioles.
## follow_viewport_enabled fait suivre la caméra à cette couche : les lucioles restent à
## leur place dans le monde quand le joueur se déplace.

## L'horloge du monde, pour savoir quand la nuit tombe. Se branche dans l'Inspecteur.
@export var clock: WorldClock
## Toujours allumées, sans horloge : pour l'écran titre, qui est une nuit sans fin.
@export var always_glowing := false

@onready var _particles: CPUParticles2D = $Particles


func _ready() -> void:
	if always_glowing:
		# preprocess : les lucioles sont déjà là à l'ouverture, au lieu de naître une à une.
		_particles.preprocess = _particles.lifetime
		_particles.emitting = true
		return
	if clock == null:
		return
	clock.phase_changed.connect(_on_phase_changed)
	_on_phase_changed(clock.is_night)


func is_glowing() -> bool:
	return _particles.emitting


## La nuit, les lucioles naissent ; le jour, on arrête d'en créer et les dernières s'éteignent
## d'elles-mêmes à la fin de leur vie.
func _on_phase_changed(is_night: bool) -> void:
	_particles.emitting = is_night
