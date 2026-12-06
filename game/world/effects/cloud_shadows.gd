class_name CloudShadows
extends ColorRect
## Les ombres des nuages (lot 10b) : elles passent lentement sur la carte, de jour, et
## s'effacent avec le soir (la nuit, il n'y en a pas). Le dessin est fait par le shader
## (cloud_shadows.gdshader) ; ce script règle seulement sa force selon l'heure.

## L'horloge du monde : plus il fait nuit, moins il y a d'ombre.
@export var clock: WorldClock


func _process(_delta: float) -> void:
	var day := 1.0 - (clock.darkness() if clock != null else 0.0)
	(material as ShaderMaterial).set_shader_parameter(&"strength", day)
