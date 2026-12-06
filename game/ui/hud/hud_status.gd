class_name HudStatus
extends RefCounted
## Ce qu'affiche la barre d'état : une « photo » de l'état du joueur à un instant donné.
##
## La carte remplit cette photo, le HUD l'affiche. Le HUD n'a donc pas besoin de connaître
## les systèmes du jeu (tody, sikidy, horloge...) : il ne connaît que ces quelques valeurs.

## Souffles restants, sur le nombre de souffles en pleine forme.
var breath := ChapterRules.MAX_BREATH
var max_breath := ChapterRules.MAX_BREATH
var hasina := 0
var tody := 0
## Le nom du palier de tody (« En paix », « Murmures »...).
var tier_name := ""
var seeds := 0
var day := 1
var is_sacred_day := false
var is_night := false
var wearing_shoes := true
## L'objet porté (&"honey"...), vide si les mains sont libres.
var carried_item: StringName

## Le but (panneau « Ton but ») : l'étape en cours de la quête principale du chapitre, prête
## à afficher.
var goal_text := ""
## Vrai pendant l'enquête : le panneau montre aussi le carnet et la prochaine étape conseillée.
var investigating := true
## Où en est l'enquête : combien de fady nommer, et ce que contient le carnet.
var fady_count := 0
var clues := 0
var hypotheses := 0
var known := 0
## La prochaine étape conseillée (voir Guidance).
var next_step := Guidance.Step.EXPLORE
