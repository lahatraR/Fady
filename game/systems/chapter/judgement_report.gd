class_name JudgementReport
extends RefCounted
## Le bilan d'un jugement des razana : ce qu'affiche l'écran du verdict (VerdictPanel).
##
## Une « photo » remplie par le ChapterManager, comme HudStatus pour la barre d'état : l'écran
## du verdict n'a pas besoin de connaître les systèmes du jeu.

var ending := ChapterRules.Ending.SOME_HIDDEN
## Le jugement lui-même : les verdicts, les fady nommés.
var judgement: Judgement
## Le jour où il a été rendu.
var day := 1
## Le nombre de fady actifs dans le chapitre.
var active_count := 0
## Fady actifs que le jugement n'a pas nommés : restés dans l'ombre.
var hidden_count := 0
## Tody ajouté par les fausses accusations.
var false_accusation_tody := 0
## Le hasina gagné depuis le début du chapitre, dépenses comprises.
var hasina_earned := 0
## Le hasina en réserve au moment du jugement.
var hasina := 0
## Le tody de la forêt au début du chapitre, et au moment du jugement.
var tody_before := 0
var tody_after := 0
var broken_by_ignorance := 0
var broken_deliberately := 0
