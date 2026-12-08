extends Node
## Le journal des quêtes (autoload « QuestLog ») : quelles quêtes sont en cours, à quelle
## étape, lesquelles sont accomplies (conception RPG, section 6).
##
## Les quêtes elles-mêmes sont écrites dans data/quests.json (QuestCatalog). Ici, on retient
## seulement où en est le joueur, et on fait avancer les étapes :
## - une étape « parler à » avance quand le joueur parle à cette personne (talked_to) ;
## - une étape « until » avance toute seule dès que sa condition est vraie (check).
##
## Pour les conditions, le journal lit l'état du jeu (le carnet, la famille, la campagne). Les
## faits qui ne laissent pas de trace ailleurs (un acte, un adversaire mis en fuite, une
## offrande) sont notés ici quand ils arrivent, et sauvegardés.
##
## Il annonce ce qui change sur l'EventBus (quest_started, quest_advanced, quest_completed) ;
## la carte prévient le joueur, le panneau « Ton but » et l'écran du journal affichent.

const SAVE_SECTION := "quests"

var catalog: QuestCatalog

## Les quêtes en cours : leur id, et le numéro de l'étape où en est le joueur.
var _active: Dictionary[StringName, int] = {}
## Les quêtes accomplies, dans l'ordre.
var _done: Array[StringName] = []
## Les faits déjà arrivés (« acted:take:honey »...), parmi ceux qu'une quête attend.
var _facts: Array[String] = []
var _awaited: Array[String] = []
## Vrai quand une vérification des conditions est déjà prévue (à la fin de l'image).
var _check_planned := false


func _ready() -> void:
	catalog = QuestCatalog.load_from_file()
	_awaited = catalog.awaited_facts()
	_load()
	EventBus.profile_reset.connect(_load)
	EventBus.player_acted.connect(_on_player_acted)
	EventBus.foe_driven_off.connect(_on_foe_driven_off)
	EventBus.offering_made.connect(_on_offering_made)
	# Ce qui peut rendre une condition vraie : on vérifie, une fois que chacun a fini de
	# traiter l'événement (le carnet a noté l'indice, la campagne a retenu le chapitre...).
	EventBus.clue_found.connect(_plan_check.unbind(1))
	EventBus.sikidy_consulted.connect(_plan_check.unbind(1))
	EventBus.fady_broken.connect(_plan_check.unbind(3))
	EventBus.judgement_given.connect(_plan_check.unbind(1))
	Campaign.relative_found.connect(_plan_check.unbind(1))
	Campaign.chapter_completed.connect(_plan_check.unbind(1))


## Le joueur entre dans ce chapitre (la première fois, ou en revenant) : ses quêtes « dès le
## chapitre » commencent, si ce n'est déjà fait.
func start_chapter(chapter: int) -> void:
	for quest: QuestDefinition in catalog.all():
		if quest.chapter == chapter and quest.starts == QuestDefinition.Start.CHAPTER and not has_started(quest.id):
			_start(quest)
	check()


func is_active(id: StringName) -> bool:
	return _active.has(id)


func is_done(id: StringName) -> bool:
	return _done.has(id)


func has_started(id: StringName) -> bool:
	return is_active(id) or is_done(id)


## Le numéro de l'étape en cours, ou -1 si la quête n'est pas en cours.
func step_index(id: StringName) -> int:
	return _active.get(id, -1)


## L'étape en cours de cette quête, ou null si elle n'est pas en cours.
func current_step(quest: QuestDefinition) -> QuestStep:
	var index := step_index(quest.id)
	if index < 0:
		return null
	return quest.steps[index]


## Les quêtes commencées (en cours, puis accomplies), dans l'ordre du fichier.
func started_quests() -> Array[QuestDefinition]:
	var result: Array[QuestDefinition] = []
	for quest: QuestDefinition in catalog.all():
		if is_active(quest.id):
			result.append(quest)
	for quest: QuestDefinition in catalog.all():
		if is_done(quest.id):
			result.append(quest)
	return result


## La quête principale de ce chapitre, ou null.
func main_quest(chapter: int) -> QuestDefinition:
	for quest: QuestDefinition in catalog.all():
		if quest.kind == QuestDefinition.Kind.MAIN and quest.chapter == chapter:
			return quest
	return null


## Où en est la condition de l'étape en cours, pour celles qui se comptent : x ce qui est
## fait, y ce qu'il faut. (-1, -1) pour les autres.
func progress(quest: QuestDefinition) -> Vector2i:
	var step := current_step(quest)
	if step == null or step.until == null or not (step.until.kind in QuestCondition.COUNTED):
		return Vector2i(-1, -1)
	return Vector2i(mini(_count(step.until), step.until.amount), step.until.amount)


## Ce que cette personne a à dire pour une quête : les répliques de l'étape « parler à »
## en cours, sinon celles de la quête qu'elle confie, sinon le rappel d'une quête qu'elle a
## confiée et qui se joue ailleurs (QuestStep.reminder). Vide si elle n'a rien de tel à dire :
## elle dit alors ses mots de tous les jours.
func lines_for(person: String) -> Array[Dictionary]:
	var quest := _quest_waiting_for(person)
	if quest != null:
		return current_step(quest).lines if is_active(quest.id) else quest.offer
	for given: QuestDefinition in catalog.all():
		if given.giver == person and is_active(given.id) and not current_step(given).reminder.is_empty():
			return current_step(given).reminder
	return []


## Le joueur a parlé à cette personne, et elle a dit ses répliques (lines_for) : l'étape
## avance, ou la quête qu'elle confie commence.
func talked_to(person: String) -> void:
	var quest := _quest_waiting_for(person)
	if quest == null:
		return
	if is_active(quest.id):
		_advance(quest)
	else:
		_start(quest)


## Fait avancer chaque quête dont l'étape en cours a une condition devenue vraie.
func check() -> void:
	_check_planned = false
	var advanced := true
	# Une étape peut en terminer une autre dans la foulée (un parent déjà retrouvé...) :
	# on recommence tant que quelque chose avance.
	while advanced:
		advanced = false
		for quest: QuestDefinition in catalog.all():
			var step := current_step(quest)
			if step != null and step.until != null and _is_met(step.until, quest):
				_advance(quest)
				advanced = true


func _plan_check() -> void:
	if _check_planned:
		return
	_check_planned = true
	check.call_deferred()


## La quête qui attend cette personne : d'abord une étape « parler à » en cours, puis une
## quête qu'elle confie, de ce chapitre, pas encore commencée.
func _quest_waiting_for(person: String) -> QuestDefinition:
	for quest: QuestDefinition in catalog.all():
		var step := current_step(quest)
		if step != null and step.talk == person:
			return quest
	for quest: QuestDefinition in catalog.all():
		if (quest.starts == QuestDefinition.Start.TALK and quest.giver == person
				and quest.chapter == Campaign.chapter and not has_started(quest.id)):
			return quest
	return null


func _start(quest: QuestDefinition) -> void:
	_active[quest.id] = 0
	_save()
	EventBus.quest_started.emit(quest)
	_plan_check()


func _advance(quest: QuestDefinition) -> void:
	var next := step_index(quest.id) + 1
	if next >= quest.steps.size():
		_complete(quest)
		return
	_active[quest.id] = next
	_save()
	EventBus.quest_advanced.emit(quest, next)
	_plan_check()


## La quête est accomplie : elle le dit d'abord, puis donne ce qu'elle rapporte (l'argent,
## le hasina, et les parents qu'elle fait retrouver, chacun annoncé à son tour).
func _complete(quest: QuestDefinition) -> void:
	_active.erase(quest.id)
	_done.append(quest.id)
	_save()
	EventBus.quest_completed.emit(quest)
	if quest.reward_money > 0:
		Campaign.earn(quest.reward_money)
	if quest.reward_hasina > 0:
		TodyManager.gain_hasina(quest.reward_hasina)
	for key: String in quest.reward_found:
		Campaign.find_relative(key)


func _is_met(condition: QuestCondition, quest: QuestDefinition) -> bool:
	match condition.kind:
		QuestCondition.Kind.CHAPTER_DONE:
			return Campaign.is_completed(quest.chapter)
		QuestCondition.Kind.FOUND:
			return Campaign.has_found(condition.person)
		QuestCondition.Kind.CLUES, QuestCondition.Kind.READINGS, QuestCondition.Kind.KNOWN:
			return _count(condition) >= condition.amount
	return _facts.has(condition.fact)


## Ce que le carnet contient, pour une condition qui se compte.
func _count(condition: QuestCondition) -> int:
	match condition.kind:
		QuestCondition.Kind.CLUES:
			return Notebook.clues_found.size()
		QuestCondition.Kind.READINGS:
			return Notebook.readings.size()
		QuestCondition.Kind.KNOWN:
			return Notebook.confirmed_count()
	return 0


func _on_player_acted(action: PlayerAction) -> void:
	for fact: String in QuestCondition.facts_of(action):
		_note(fact)


func _on_foe_driven_off(foe: StringName) -> void:
	_note(QuestCondition.drove_off_fact(foe))


## Une offrande compte dès qu'elle est déposée : acceptée, ou quand les razana n'avaient
## rien à pardonner. Pas quand le hasina manquait : elle n'a pas été faite.
func _on_offering_made(answer: HasinaRules.Offering) -> void:
	if answer != HasinaRules.Offering.NOT_ENOUGH_HASINA:
		_note(QuestCondition.offering_fact())


func _note(fact: String) -> void:
	if not _awaited.has(fact) or _facts.has(fact):
		return
	_facts.append(fact)
	_save()
	_plan_check()


func _save() -> void:
	SaveManager.set_section(SAVE_SECTION, {
		"active": _active,
		"done": _done,
		"facts": _facts,
	})


func _load() -> void:
	_active.clear()
	_done.clear()
	_facts.clear()
	var data: Dictionary = SaveManager.get_section(SAVE_SECTION)
	if data.is_empty():
		return
	var errors: Array[String] = []
	var reader := DataReader.new(data, SAVE_SECTION, errors)
	var active := reader.get_object("active")
	if active != null:
		for id: String in active.keys():
			var quest := catalog.get_quest(StringName(id))
			# Une quête retirée du fichier, ou raccourcie, ne doit pas casser la sauvegarde.
			if quest != null:
				_active[quest.id] = clampi(active.get_int(id), 0, quest.steps.size() - 1)
			else:
				active.get_int(id)
	for id: StringName in reader.get_string_name_list("done"):
		if catalog.get_quest(id) != null and not _done.has(id):
			_done.append(id)
	for fact: StringName in reader.get_string_name_list("facts"):
		_facts.append(String(fact))
	reader.reject_unknown_keys()
	DataReader.report(errors, "sauvegarde")
