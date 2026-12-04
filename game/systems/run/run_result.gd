class_name RunResult
extends RefCounted
## Le bilan d'une partie terminée : ce qu'affiche l'écran de fin.
##
## Une « photo » remplie par le RunManager, comme HudStatus pour la barre d'état : l'écran
## de fin n'a pas besoin de connaître les systèmes du jeu.

var ending := RunRules.Ending.SOME_HIDDEN
## Le jugement, ou null si le souffle s'est éteint avant.
var judgement: Judgement
## Le nombre de fady actifs pendant la partie.
var active_count := 0
## Fady actifs ni nommés au jugement, ni confirmés : restés dans l'ombre.
var hidden_count := 0
## Tody ajouté par les fausses accusations.
var false_accusation_tody := 0
## Le hasina gagné pendant la partie, dépenses comprises.
var hasina_earned := 0
## Le hasina qui restait à la fin, non dépensé : il retombe avec la partie (GDD, section 7).
var hasina := 0
var tody_before := 0
var tody_after := 0
var broken_by_ignorance := 0
var broken_deliberately := 0
