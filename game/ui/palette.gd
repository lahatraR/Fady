class_name Palette
extends RefCounted
## La palette de FADY (Design/FADY_prototypes_DA/palette/palette.md), pour le code.
##
## Les thèmes ui/theme/*.tres reprennent ces couleurs : l'éditeur de thème de Godot ne peut
## pas lire des constantes GDScript. Si une couleur change, la changer aux deux endroits
## (un test vérifie qu'ils restent identiques).

## Encre de bois : contours, texte sur papier, ombres profondes.
const INK := Color("#2A1A14")
## Latérite sombre : ombres chaudes, bois, cadres sculptés, boutons.
const LATERITE := Color("#7A2E1E")
## Terre rouge : sol du village, chemins, survol des boutons.
const RED_EARTH := Color("#B5462A")
## Ocre-or lambahoany : lumière, hasina, bordures et accents de l'interface.
const OCHRE := Color("#E9A23B")
## Crème lamba : papier du carnet, texte clair.
const CREAM := Color("#F3E6C8")
## Vert riz : rizières, graine « permis ».
const RICE_GREEN := Color("#8FB548")
## Vert forêt : végétation de la forêt de l'Est.
const FOREST_GREEN := Color("#2E6B46")
## Vert profond : bois sacré, ombres de forêt.
const DEEP_GREEN := Color("#143A2C")
## Bleu rivière : eau, gué.
const RIVER_BLUE := Color("#2F8A9A")
## Indigo nuit : nuit, fonds de l'interface.
const NIGHT_INDIGO := Color("#1C2440")
## Rouge fady : danger, graine « interdit », transgression.
const FADY_RED := Color("#C42D3F")
## Gris cendre : monde en colère, graine « inconnu », éléments désactivés.
const ASH_GREY := Color("#8E8A80")
