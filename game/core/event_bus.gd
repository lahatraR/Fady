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
## deliberate : vrai si le joueur avait déjà confirmé ce fady (il l'a brisé en connaissance
## de cause), faux s'il l'ignorait.
## Émis par le FadyEngine. Écouté par le Notebook, le TodyManager (et plus tard les PNJ).
signal fady_broken(fady: FadyDefinition, action: PlayerAction, deliberate: bool)

## La sauvegarde vient d'être effacée : chaque système recharge un état vierge.
## Émis par le SaveManager. Écouté par le Notebook et le TodyManager.
signal profile_reset()

## Le joueur vient de consulter le sikidy.
## Émis par le Sikidy. Écouté par le Notebook, qui garde le journal des consultations.
signal sikidy_consulted(reading: SikidyReading)

## Le joueur vient de relever un indice dans le monde.
## Émis par la carte. Écouté par le Notebook, qui garde les indices du chapitre.
signal clue_found(text: String)

## Le joueur vient de perdre un souffle (un fady brisé par ignorance).
## Émis par le ChapterManager. Écouté par la carte, qui prévient le joueur (et, à zéro, fait
## s'évanouir le héros), et par la voix intérieure.
signal breath_lost(remaining: int)

## Les razana ont rendu leur jugement : tous les fady nommés (le chapitre est terminé), ou
## pas encore.
## Émis par le ChapterManager. Écouté par la carte (écran du verdict) et les bruitages.
signal judgement_given(report: JudgementReport)

## Le héros a mis un adversaire en fuite (sa clé : « wild_boar »...).
## Émis par l'adversaire. Écouté par le journal des quêtes.
signal foe_driven_off(foe: StringName)

## Le combat est fini avec un adversaire, sans qu'il meure jamais : how dit comment (&"flee" :
## il s'est enfui ; &"appeased" : un esprit a trouvé le repos ; &"bound" : un pilleur est
## ligoté ; &"calm" : une bête s'est couchée, apaisée).
## Émis par l'adversaire. Écouté par le chapitre (ce qui ne revient pas) et la carte.
signal foe_overcome(foe: StringName, how: StringName)

## Le joueur a déposé une offrande au tombeau : voici la réponse des razana.
## Émis par le TodyManager. Écouté par le journal des quêtes.
signal offering_made(answer: HasinaRules.Offering)

## Une quête commence, passe à l'étape suivante (step : son numéro), ou est accomplie.
## Émis par le QuestLog. Écouté par la carte (messages, panneau « Ton but ») et les bruitages.
signal quest_started(quest: QuestDefinition)
signal quest_advanced(quest: QuestDefinition, step: int)
signal quest_completed(quest: QuestDefinition)

@warning_ignore_restore("unused_signal")
