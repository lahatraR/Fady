class_name HudStatus
extends RefCounted
## Ce qu'affiche la barre d'état : une « photo » de l'état du joueur à un instant donné.
##
## La carte remplit cette photo, le HUD l'affiche. Le HUD n'a donc pas besoin de connaître
## les systèmes du jeu (tody, sikidy, horloge...) : il ne connaît que ces quelques valeurs.

## Souffles restants, sur le nombre de souffles du début de partie.
var breath := 3
var max_breath := 3
var hasina := 0
var tody := 0
## Le nom du palier de tody (« En paix », « Murmures »...).
var tier_name := ""
var seeds := 0
var day := 1
## Le nombre de jours de la partie.
var run_days := 3
var is_sacred_day := false
var is_night := false
var wearing_shoes := true
## L'objet porté (&"honey"...), vide si les mains sont libres.
var carried_item: StringName

## Le but du chapitre (panneau « Ton but ») : combien de fady nommer, et où en est le carnet.
var fady_count := 0
var clues := 0
var hypotheses := 0
var known := 0
## La prochaine étape conseillée (voir Guidance).
var next_step := Guidance.Step.EXPLORE
