extends Node
## Le jeu calcule ses mouvements au rythme de l'écran (autoload FramePacing).
##
## Godot calcule les mouvements 60 fois par seconde. Sur un écran à 120 ou 144 Hz, une image sur
## deux ou trois montrait alors le monde au même endroit : le héros et la caméra avançaient par
## petits à-coups. Ici, on cale ces calculs sur la fréquence de l'écran : chaque image affichée
## a son pas de mouvement, et tout glisse. Les vitesses ne changent pas (tout est compté en
## secondes, pas en images).

## Jamais moins de 60 calculs par seconde, jamais plus de 240 (au-delà, le gain ne se voit plus).
const MIN_RATE := 60
const MAX_RATE := 240


func _ready() -> void:
	apply()


## Règle les calculs sur la fréquence de l'écran où est la fenêtre. Sans écran (les tests),
## ou si l'écran ne dit pas sa fréquence, on garde les 60 calculs par seconde de Godot.
func apply() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var rate := DisplayServer.screen_get_refresh_rate()
	if rate <= 0.0:
		return
	Engine.physics_ticks_per_second = clampi(roundi(rate), MIN_RATE, MAX_RATE)
	# Si une image prend du retard, on rattrape jusqu'à 1/15 de seconde de calculs d'un coup.
	Engine.max_physics_steps_per_frame = maxi(8, ceili(Engine.physics_ticks_per_second / 15.0))
