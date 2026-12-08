class_name MiantraMap
extends VillageQuest
## « La carte de Miantra » (lot 9, étape 5). Miantra Vahantrasoa, l'amie d'enfance du héros,
## est développeuse d'applications. Elle travaille assise sur son tabouret, à côté de
## l'épicerie : c'est le seul endroit du village où le réseau passe. Elle dessine la carte des
## terres du village, pour que chaque famille puisse demander son certificat foncier.
##
## Quand la quête commence, elle prête son téléphone au héros, qui le pose sur trois pierres de
## limite (« Relever le point ») : au bord de la route, au bout de la diguette, près du grand
## manguier. Le journal les donne dans cet ordre, mais un point relevé en avance compte aussi.
## Il lui rapporte le téléphone : sa carte révèle qu'une demande de titre est affichée au
## guichet foncier, sur les rizières d'en bas et sur la terre de la famille.
##
## Le téléphone se tient à la main : rien au-dessus de la tête. S'il prend autre chose, il le
## rend à Miantra, et il suffit de lui reparler pour qu'elle le lui redonne. Une partie reprise
## au milieu commence les mains vides : même chose. La quête finie, elle a repris son téléphone.

const QUEST := &"miantra_map"
const PHONE := &"miantra_phone"
## La dernière étape où l'on relève une pierre (la suivante : rapporter le téléphone).
const LAST_SURVEY_STEP := 2

@export var miantra: Villager

## Vrai si le héros tenait le téléphone, à la dernière nouvelle.
var _had_phone := false


func quest_id() -> StringName:
	return QUEST


func _ready() -> void:
	super()
	EventBus.quest_started.connect(_on_started)


func _start() -> void:
	if talk != null and not talk.talk_ended.is_connected(_on_talk_ended):
		talk.talk_ended.connect(_on_talk_ended)
	super()
	_had_phone = _is_holding()


## Vrai pendant les étapes où l'on relève les pierres.
func is_surveying() -> bool:
	var now := stage()
	return now >= 0 and now <= LAST_SURVEY_STEP


func _is_holding() -> bool:
	return _player != null and _player.carried_item == PHONE


## La quête finie, Miantra a repris son téléphone.
func place() -> void:
	if is_done() and _is_holding():
		_player.carried_item = &""


func _on_started(quest: QuestDefinition) -> void:
	if quest.id == QUEST:
		_lend(GameText.MIANTRA_LENDS)


## On lui reparle pendant le relevé sans le téléphone en main : elle le redonne.
func _on_talk_ended(key: String) -> void:
	if key == "miantra" and is_surveying() and not _is_holding():
		_lend(GameText.MIANTRA_LENDS_AGAIN)


func _lend(text: String) -> void:
	if _player == null:
		return
	_player.carried_item = PHONE
	Sfx.play(&"item_take")
	notify(text)


func _on_item_changed(item: StringName) -> void:
	var holding := item == PHONE
	if _had_phone and not holding and is_surveying():
		notify(GameText.MIANTRA_PHONE_LEFT)
	_had_phone = holding
	place()
