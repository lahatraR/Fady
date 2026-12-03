extends Node
## Bus d'événements global du jeu (enregistré en autoload sous le nom « EventBus »).
##
## Pourquoi ce fichier existe : les systèmes de FADY (gameplay, FadyEngine, Tody,
## interface, télémétrie...) ne se connaissent PAS entre eux. Ils communiquent
## uniquement par ce bus : un système émet un signal, ceux qui sont intéressés écoutent.
## On peut ainsi ajouter, retirer ou réécrire un système sans toucher aux autres.
##
## Règle : ce fichier ne contient que des déclarations de signaux, aucune logique.
## On ajoute un signal quand le système qui l'utilise existe, pas avant.
##
## Émettre :   EventBus.player_acted.emit(action)
## Écouter :   EventBus.player_acted.connect(_on_player_acted)

# Ces signaux sont émis depuis d'autres fichiers ; sans cette annotation, Godot
# avertirait à tort qu'ils ne sont « jamais émis » dans cette classe.
@warning_ignore_start("unused_signal")

## Le joueur a fait quelque chose dans le monde (siffler, entrer, tuer...).
## Émis par le gameplay. Écouté par le FadyEngine, le ClueSystem, la télémétrie.
signal player_acted(action: PlayerAction)

## Un fady actif vient d'être brisé par cet acte.
## Émis par le FadyEngine. Écouté plus tard par le TodyManager, le carnet, les PNJ.
signal fady_broken(fady: FadyDefinition, action: PlayerAction)

@warning_ignore_restore("unused_signal")
