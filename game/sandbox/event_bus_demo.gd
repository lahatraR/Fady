extends Node
## Bac à sable : montre l'EventBus en action. Ne fait pas partie du jeu.
## Ouvre event_bus_demo.tscn puis appuie sur F6 (« lancer la scène actuelle »).
##
## Ce script joue deux rôles qui, dans le vrai jeu, vivront dans deux fichiers séparés :
## - l'ÉMETTEUR : le joueur qui siffle ;
## - l'ÉCOUTEUR : le futur FadyEngine.


func _ready() -> void:
	# 1. S'abonner : « à chaque émission de player_acted, appelle _on_player_acted ».
	EventBus.player_acted.connect(_on_player_acted)
	print("Démo prête : appuie sur Espace pour tuer un lémur dans la forêt, la nuit.")


func _unhandled_input(event: InputEvent) -> void:
	# « ui_accept » est une action fournie par Godot : Espace ou Entrée par défaut.
	if event.is_action_pressed(&"ui_accept"):
		# 2. Émettre : on décrit le fait, sans savoir qui écoute (ni même si quelqu'un écoute).
		var action := (
			PlayerAction.new(PlayerAction.Verb.KILL)
			.with_target(&"lemur")
			.with_location(&"east_forest")
			.with_circumstances([PlayerAction.Circumstance.NIGHT])
		)
		EventBus.player_acted.emit(action)


## 3. Réagir : Godot appelle cette fonction à chaque émission du signal.
func _on_player_acted(action: PlayerAction) -> void:
	print("[Écouteur] Action reçue : ", action)
