class_name ActOption
extends Resource
## Un choix proposé quand le joueur interagit avec un objet du monde (touche E) :
## « Tuer le lémurien », « Offrir un cadeau de la main gauche »...
##
## C'est une Resource : un objet de données qui se règle dans l'Inspecteur et s'enregistre
## avec la scène. Chaque objet du monde (WorldObject) en possède une liste. Ajouter un choix
## à un objet ne demande aucune ligne de code.

## Texte du choix dans le menu.
@export var label := ""

@export_group("Acte")
## Faux pour un choix qui n'est pas un acte (écouter, reposer un objet...).
@export var emits_act := true
@export var verb: PlayerAction.Verb = PlayerAction.Verb.TOUCH
## Ce sur quoi porte l'acte. Vide = l'objet lui-même.
@export var target: StringName
## Circonstances ajoutées par ce choix, par exemple LEFT_HAND.
@export var extra_circumstances: Array[PlayerAction.Circumstance] = []

@export_group("Effets")
## Message affiché après le choix (ce que dit un personnage, ce qui se passe...).
@export_multiline var message := ""
## Si renseigné, le choix montre l'indice de cet endroit (« sacred_wood_edge », « elder »...)
## à la place du message. Le message ne sert alors que s'il n'y a pas d'indice ici.
@export var clue_spot: StringName
## L'objet disparaît du monde (une créature tuée...).
@export var removes_object := false
## Le joueur prend cet objet en main, par exemple &"honey".
@export var gives_item: StringName
## Le choix n'apparaît que si le joueur porte cet objet.
@export var requires_item: StringName
## Le joueur pose l'objet qu'il porte.
@export var consumes_item := false
## Ce que coûte le choix, en ariary (un achat). Il n'apparaît que si le joueur peut payer.
@export var price := 0
## Le joueur dépose une offrande aux razana : il paie du hasina et le tody de la région baisse
## (prix dans HasinaRules). C'est la carte qui s'en charge, et le message vient de sa réponse.
@export var is_offering := false
