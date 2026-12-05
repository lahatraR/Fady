class_name Judgement
extends RefCounted
## Le résultat du jugement des razana (calculé par ChapterRules.judge).

## Un verdict par accusation comptée, dans l'ordre des accusations.
var verdicts: Array[ChapterRules.Verdict] = []
## Les fady actifs nommés, chacun une seule fois.
var named: Array[FadyDefinition] = []
## Le nombre de fady actifs restés dans l'ombre. On ne dit pas LESQUELS (GDD : le savoir
## se gagne), seulement combien.
var hidden_count := 0
var wrong_count := 0
var ending := ChapterRules.Ending.SOME_HIDDEN
