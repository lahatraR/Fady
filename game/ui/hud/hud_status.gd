class_name HudStatus
extends RefCounted
## Ce qu'affiche la barre d'état : une « photo » de l'état du joueur à un instant donné.
##
## La carte remplit cette photo, le HUD l'affiche. Le HUD n'a donc pas besoin de connaître
## les systèmes du jeu (tody, sikidy, horloge...) : il ne connaît que ces quelques valeurs.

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
