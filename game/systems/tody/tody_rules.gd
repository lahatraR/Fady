class_name TodyRules
extends RefCounted
## Les règles du hasina et du tody (GDD, sections 5 et 7). Uniquement des calculs, aucun
## état : on peut les tester et les équilibrer sans lancer de partie.
##
## Toutes les valeurs d'équilibrage sont réunies ici. Ce sont des valeurs de départ :
## les tests avec des joueurs diront s'il faut les changer.

## Les cinq paliers de tody. Chacun change le monde (GDD, section 7).
enum Tier { AT_PEACE, WHISPERS, ANCESTORS_GAZE, WRATH, CURSED }

## Tody minimum pour atteindre chaque palier, dans l'ordre de Tier.
const TIER_THRESHOLDS: Array[int] = [0, 5, 15, 30, 50]
## Noms de travail du GDD, affichés tels quels dans le prototype.
const TIER_NAMES: Array[String] = ["En paix", "Murmures", "Regard des ancêtres", "Colère", "Maudit"]

## Briser un fady sans le connaître rapporte moins de hasina...
const IGNORANT_HASINA_MULTIPLIER := 0.5
## ... et coûte plus de tody : « tu n'as pas compris le monde » (GDD, section 5).
const IGNORANT_TODY_MULTIPLIER := 2


## Hasina gagné en brisant ce fady.
## deliberate : le joueur avait déjà confirmé ce fady, il l'a brisé en connaissance de cause.
static func hasina_gain(fady: FadyDefinition, deliberate: bool) -> int:
	if deliberate:
		return fady.hasina_reward
	return floori(fady.hasina_reward * IGNORANT_HASINA_MULTIPLIER)


## Tody ajouté en brisant ce fady.
static func tody_gain(fady: FadyDefinition, deliberate: bool) -> int:
	if deliberate:
		return fady.tody_weight
	return fady.tody_weight * IGNORANT_TODY_MULTIPLIER


## Le palier atteint avec ce tody : le plus haut dont le seuil est atteint.
static func tier_for(tody: int) -> Tier:
	var tier := Tier.AT_PEACE
	for i: int in TIER_THRESHOLDS.size():
		if tody >= TIER_THRESHOLDS[i]:
			tier = i as Tier
	return tier


static func tier_name(tier: Tier) -> String:
	return TIER_NAMES[tier]
