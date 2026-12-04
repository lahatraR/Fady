class_name CrowdFlow
extends Resource
## Des passants qui traversent : ils partent d'un point, marchent jusqu'à un autre, et
## disparaissent (ils sont sortis de l'image). Un nouveau part de temps en temps. Les
## chemins du storyboard (lot 2).

## Le départ et l'arrivée, en pixels du monde.
@export var from := Vector2.ZERO
@export var to := Vector2(400.0, 0.0)
## De combien chacun s'écarte du chemin, sur le côté (ils ne marchent pas en file indienne).
@export var spread := 24.0
## Écart (min, max) entre deux départs, en secondes.
@export var interval := Vector2(2.0, 5.0)
## Vitesse (min, max), en pixels par seconde.
@export var speed := Vector2(40.0, 60.0)
## Leurs styles (voir CrowdGroup).
@export var styles: Array[StringName] = [&"city"]
## Leur façon d'avancer (« walk », « run », « carry_suitcase », « carry_sack »...).
@export var action := &"walk"
## Vrai : des passants sont déjà en chemin au démarrage.
@export var prefill := true
