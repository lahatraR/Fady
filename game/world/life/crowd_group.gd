class_name CrowdGroup
extends Resource
## Un groupe de passants posés dans un rectangle : une file au guichet, des voyageurs qui
## attendent leurs bagages, des vendeurs derrière leurs étals... (les zones du storyboard,
## lot 2). Crowd les fait naître au démarrage.

## Le rectangle où les poser, en pixels du monde.
@export var area := Rect2(0.0, 0.0, 200.0, 100.0)
## Combien de passants.
@export_range(0, 80) var count := 6
## Leurs styles, parmi ceux de characters/crowd/crowd.json (« city », « traveler »,
## « worker », « rural », « mourner », « elder », « teen », « child »).
@export var styles: Array[StringName] = [&"city"]
## Ce qu'ils font, tiré au hasard pour chacun (« idle », « queue », « talk », « phone »,
## « sell », « sit_mat »...). Une action que le modèle n'a pas devient « idle ».
@export var actions: Array[StringName] = [&"idle"]
## Vers où ils regardent, tiré au hasard pour chacun.
@export var facings: Array[StringName] = [&"down", &"left", &"right", &"up"]
## Rayon de promenade autour de leur place (0 : ils restent là).
@export var radius := 0.0
## Écart minimal entre deux passants (en largeur, en profondeur), pour qu'ils ne se
## marchent pas dessus.
@export var spacing := Vector2(24.0, 12.0)
