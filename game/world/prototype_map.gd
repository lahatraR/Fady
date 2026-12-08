extends Node2D
## Le prototype jouable : un village et une forêt en carrés (GDD, section 20).
##
## Ce script lance le chapitre et relie les pièces entre elles. Il ne contient aucune règle :
## les zones, les objets et le joueur émettent des actes, le FadyEngine les juge, et ce
## script se contente de prévenir le joueur.

## La région du chapitre en cours (voir Campaign). Une seule carte pour l'instant.
const REGION := &"east_forest"
## Durée du dévoilement du monde à l'arrivée, en secondes.
const ARRIVAL_FADE := 1.2
## Évanoui, le héros reste un instant à terre, puis l'écran devient noir (en secondes).
const FAINT_DELAY := 1.2
const FAINT_FADE := 0.8
## Où il se réveille : sur la natte, à côté de Bebe Soa.
const WAKE_OFFSET := Vector2(44, 14)
const TITLE_SCENE := "res://ui/title/title_screen.tscn"
const WORLD_OBJECT_SCENE := preload("res://world/world_object.tscn")
## L'étal de l'épicier, devant son épicerie.
const STALL_POSITION := Vector2(482, 506)
## Le temps que la lumière du hasina reste autour du héros quand il en gagne.
const HASINA_GLOW_TIME := 1.8

var _last_tier: TodyRules.Tier
## L'objet du monde dont le menu d'actes est ouvert, ou null.
var _current_object: WorldObject
## Les indices laissés par les fady actifs de ce chapitre.
var _clues: ClueBoard
## Vrai quand l'aide a été ouverte depuis le menu pause : on y revient en la refermant.
var _help_from_pause := false
## Vrai quand les touches du combat ont déjà été rappelées (au premier adversaire qui attaque).
var _combat_explained := false
## Les passages vers les lieux de combat du lot 8b (la clairière, la berge).
var _travel: SiteTravel
## Qui l'on rencontre dans ces lieux, et quand.
var _encounters: Encounters
## Les présentations d'adversaires déjà affichées (une fois chacune).
var _foes_introduced: Array[String] = []
## Vrai quand le joueur a appris que le bâton traverse les esprits.
var _spirits_explained := false
## Vrai quand le joueur a appris que le kalanoro se cache dans un buisson.
var _hiding_explained := false
## Le hasina affiché la dernière fois (-1 : rien encore) : quand il monte, sa lumière entoure
## le héros.
var _shown_hasina := -1
## Les fady brisés depuis l'aube : leur picto reste rouge et fêlé jusqu'au jour suivant.
var _broken_today: Array[StringName] = []
## Le repère du but : il montre à qui parler, ou où aller (voir _point_marker).
var _marker: GoalMarker
## Ce que le but du moment demande de montrer (avant de savoir où est le héros), ou null.
var _goal_target: Node2D
## Les habitants, par personnage (« grandma_soa ») : ceux à qui une quête demande de parler.
var _villagers: Dictionary[String, Villager] = {}
## Les conversations au village (la famille, les habitants, l'ombiasy pour une quête).
var _talk: FamilyTalk

@onready var _player: Player = %Player
@onready var _clock: WorldClock = %WorldClock
@onready var _hud: Hud = %Hud
@onready var _ombiasy: Interactable = %Ombiasy
@onready var _guardian: Interactable = %Guardian
@onready var _effects: ScreenEffects = %ScreenEffects


func _ready() -> void:
	# Chaque chapitre a ses fady, toujours les mêmes : sa graine est écrite dans Campaign.
	var chapter: Dictionary = Campaign.current()
	var chapter_seed: int = chapter["seed"]
	Campaign.begin_chapter()
	Chapter.start(REGION, chapter_seed)
	# Un chapitre déjà commencé reprend au jour où le joueur l'a laissé, de jour ou de nuit.
	_clock.set_time(ChapterManager.day, ChapterManager.is_night)
	print("%s lancé dans %s, graine %d, visite %d" % [chapter["title"], REGION, chapter_seed, Campaign.visits])
	_last_tier = TodyManager.tier_of(REGION)
	# Le tody est conservé d'un chapitre à l'autre : le monde garde, dès le départ, l'ambiance
	# de son palier. Sans transition : il était déjà ainsi.
	_effects.show_tier(_last_tier, true)
	# On arrive du noir (écran titre ou nouvelle partie) : le monde se dévoile.
	_effects.fade_from(Color.BLACK, ARRIVAL_FADE)
	# Même chose pour la musique : elle démarre dans l'humeur du palier, de jour ou de nuit.
	Music.play_world(_clock.is_night, _last_tier)
	EventBus.fady_broken.connect(_on_fady_broken)
	_clock.phase_changed.connect(_on_phase_changed)
	_player.shoes_changed.connect(_on_player_changed)
	_player.item_changed.connect(_on_player_changed)
	_ombiasy.interacted.connect(_on_ombiasy_interacted)
	_guardian.interacted.connect(_on_guardian_interacted)
	_hud.sikidy_panel.closed.connect(_on_screen_closed)
	# Un échange chez l'ombiasy change le hasina, les graines ou le souffle : la barre d'état,
	# visible derrière l'écran, suit tout de suite.
	_hud.sikidy_panel.exchanged.connect(_refresh_status)
	_hud.act_menu.option_chosen.connect(_on_act_chosen)
	_hud.act_menu.closed.connect(_on_screen_closed)
	_hud.notebook_panel.closed.connect(_on_screen_closed)
	_hud.journal_panel.closed.connect(_on_screen_closed)
	_hud.judgement_panel.closed.connect(_on_screen_closed)
	_hud.judgement_panel.accused.connect(_on_accused)
	_hud.help_panel.closed.connect(_on_help_closed)
	_hud.verdict_panel.continue_requested.connect(_on_verdict_closed)
	_hud.verdict_panel.title_screen_requested.connect(_go_to_title_screen)
	_hud.pause_menu.closed.connect(_on_screen_closed)
	_hud.pause_menu.help_requested.connect(_on_pause_help_requested)
	_hud.pause_menu.notebook_requested.connect(_on_pause_notebook_requested)
	_hud.pause_menu.journal_requested.connect(_on_pause_journal_requested)
	# L'arbre de la famille, depuis le menu pause : le monde reste en pause, et l'on revient
	# au menu en le refermant.
	_hud.pause_menu.family_requested.connect(_hud.family_panel.open)
	_hud.family_panel.closed.connect(_hud.pause_menu.open)
	_hud.pause_menu.title_screen_requested.connect(_go_to_title_screen)
	_hud.pause_menu.quit_requested.connect(get_tree().quit)
	# Un indice relevé change le panneau « Ton but » (compteur, prochaine étape).
	EventBus.clue_found.connect(_on_clue_found)
	EventBus.breath_lost.connect(_on_breath_lost)
	EventBus.judgement_given.connect(_on_judgement_given)
	# Les quêtes : un message quand l'une commence, avance ou est accomplie.
	EventBus.quest_started.connect(_on_quest_started)
	EventBus.quest_advanced.connect(_on_quest_advanced)
	EventBus.quest_completed.connect(_on_quest_completed)
	_add_offering_stall()
	# Un groupe réunit des nœuds dispersés dans la scène : ici, tous les objets du monde.
	# bind() ajoute l'objet à l'appel, pour savoir LEQUEL a été utilisé.
	for object: WorldObject in get_tree().get_nodes_in_group(WorldObject.GROUP):
		object.interacted.connect(_on_world_object_interacted.bind(object))
	_place_clues()
	_check_clue_spots()
	_add_family_talk()
	_add_sites()
	_add_combat()
	_add_village_quests()
	_add_goal_marker()
	_refresh_status()
	_hud.notify(GameText.WELCOME)
	# Après le message d'accueil : la quête principale du chapitre commence (la première fois).
	QuestLog.start_chapter(Campaign.chapter)
	_refresh_status()


## Tab ouvre le carnet, sauf si un autre écran est déjà ouvert (le joueur est alors figé).
## L'écran du carnet, lui, gère Tab pour se refermer.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"open_notebook") and not _player.frozen:
		_player.frozen = true
		_hud.notebook_panel.open()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"open_journal") and not _player.frozen:
		_player.frozen = true
		_hud.journal_panel.open()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"open_help") and not _player.frozen:
		_open_help()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"ui_cancel") and not _player.frozen:
		_player.frozen = true
		_hud.pause_menu.open()
		get_viewport().set_input_as_handled()


## L'aide (H) met le monde en pause : lire les règles ne doit pas coûter de temps de jeu.
## (Le carnet, lui, ne l'arrête pas : réfléchir fait partie du jeu.) L'aide et la musique
## continuent de vivre pendant la pause (process_mode ALWAYS).
func _open_help() -> void:
	_player.frozen = true
	get_tree().paused = true
	_hud.help_panel.open()


func _on_help_closed() -> void:
	# Ouverte depuis le menu pause : on y retourne, le monde reste en pause.
	if _help_from_pause:
		_help_from_pause = false
		_hud.pause_menu.open()
		return
	get_tree().paused = false
	_on_screen_closed()


func _on_pause_help_requested() -> void:
	_help_from_pause = true
	_hud.help_panel.open()


## Le carnet depuis le menu pause : la pause se lève (le carnet ne l'arrête pas), mais le
## joueur reste figé tant que le carnet est ouvert.
func _on_pause_notebook_requested() -> void:
	get_tree().paused = false
	_hud.notebook_panel.open()


## Le journal des quêtes depuis le menu pause : comme le carnet.
func _on_pause_journal_requested() -> void:
	get_tree().paused = false
	_hud.journal_panel.open()


## Retour à l'écran titre (menu pause ou verdict des razana). Tout est déjà sauvegardé : le
## chapitre reprendra au village, le même jour (voir Chapter).
func _go_to_title_screen() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)


func _on_world_object_interacted(_by: Player, object: WorldObject) -> void:
	# Un parent qui n'est pas un villageois à qui parler (l'Ancien près des zébus, Fara sur
	# la place) : s'approcher de lui suffit à le retrouver.
	if Campaign.is_relative(object.character) and not Campaign.has_found(object.character):
		Campaign.find_relative(object.character)
	_current_object = object
	_player.frozen = true
	_hud.act_menu.open(object.display_name, object.available_options(_player), object.portrait)


func _on_act_chosen(option: ActOption) -> void:
	var text := option.message
	if option.is_offering:
		text = _make_offering()
	# Un choix d'observation montre l'indice de son endroit, s'il y en a un.
	elif not option.clue_spot.is_empty():
		var clue := _clues.next_clue(option.clue_spot)
		if not clue.is_empty():
			text = clue
			EventBus.clue_found.emit(clue)
			# Un léger éclat ocre-or : le joueur sent qu'il a trouvé quelque chose.
			_effects.flash(Palette.OCHRE, 0.15)
	# Le message du choix d'abord : si l'acte brise un fady, son message s'affichera dessous.
	if not text.is_empty():
		_hud.notify(text)
	_current_object.perform(option, _player)


## Une offrande au tombeau : du hasina contre l'apaisement des razana (le tody baisse).
## Renvoie le message à afficher : la réponse des razana.
func _make_offering() -> String:
	var hasina_before: int = TodyManager.hasina
	var tody_before: int = TodyManager.tody_of(REGION)
	var answer: HasinaRules.Offering = TodyManager.make_offering()
	match answer:
		HasinaRules.Offering.NOTHING_TO_FORGIVE:
			return GameText.OFFERING_NOTHING_TO_FORGIVE
		HasinaRules.Offering.NOT_ENOUGH_HASINA:
			return GameText.OFFERING_NOT_ENOUGH % [HasinaRules.OFFERING_PRICE, hasina_before]
	Sfx.play(&"offering")
	_effects.flash(Palette.OCHRE, 0.15)
	# L'offrande acceptée : une lueur douce et un filet de fumée, là où elle est posée.
	var spot := _player.global_position if _current_object == null else _current_object.global_position
	Effect.spawn(_player.get_parent(), spot, &"offering_glow")
	var relief: int = tody_before - TodyManager.tody_of(REGION)
	var text := GameText.OFFERING_ACCEPTED % [HasinaRules.OFFERING_PRICE, relief]
	var tier_text := _follow_tier()
	if not tier_text.is_empty():
		text += "\n" + tier_text
	return text


## Le monde suit le palier de tody de la région. S'il a changé, dans un sens ou dans l'autre,
## on le montre et on le fait entendre (ambiance, musique), et on renvoie la phrase qui
## l'annonce. Sinon, on renvoie une chaîne vide.
func _follow_tier() -> String:
	var tier: TodyRules.Tier = TodyManager.tier_of(REGION)
	if tier == _last_tier:
		return ""
	var worse := tier > _last_tier
	_last_tier = tier
	# Le monde glisse vers l'ambiance du nouveau palier : on VOIT ses transgressions et ses
	# réparations, et on les ENTEND (la musique change d'humeur).
	_effects.show_tier(tier)
	Music.show_tier(tier)
	if worse:
		# Une montée sourde couvre le gong du fady.
		Sfx.play(&"world_changes")
		return GameText.WORLD_CHANGES % TodyRules.tier_name(tier)
	return GameText.WORLD_CALMS % TodyRules.tier_name(tier)


## Place les indices des fady tirés pour ce chapitre : les indices écrits, rangés endroit
## par endroit, et les objets-indices du décor, qui n'apparaissent que pour un fady actif.
func _place_clues() -> void:
	var active_fady: Array[FadyDefinition] = FadyEngine.active_fady
	# Un chapitre qui reprend : chaque endroit repart après les indices déjà relevés.
	var found: Array[String] = Notebook.clues_found
	_clues = ClueBoard.new(active_fady, found)
	var active_ids: Array[StringName] = []
	for fady: FadyDefinition in active_fady:
		active_ids.append(fady.id)
	var catalog: FadyCatalog = FadyEngine.catalog
	for prop: ClueProp in get_tree().get_nodes_in_group(ClueProp.GROUP):
		if catalog.get_fady(prop.fady_id) == null:
			push_warning("Objet-indice « %s » lié à un fady inconnu : « %s »" % [prop.name, prop.fady_id])
		prop.reveal_if_active(active_ids)


## Contrôle qualité des données : un indice du catalogue dont l'endroit n'existe pas sur
## cette carte ne serait jamais vu. On le signale en jaune dans le débogueur.
func _check_clue_spots() -> void:
	var known_spots: Array[StringName] = []
	for object: WorldObject in get_tree().get_nodes_in_group(WorldObject.GROUP):
		for option: ActOption in object.options:
			if not option.clue_spot.is_empty() and not known_spots.has(option.clue_spot):
				known_spots.append(option.clue_spot)
	var catalog: FadyCatalog = FadyEngine.catalog
	for spot: StringName in ClueBoard.missing_spots(catalog.all(), known_spots):
		push_warning("Indice sans endroit sur cette carte : « %s » (faute de frappe dans fady_catalog.json ?)" % spot)


func _on_ombiasy_interacted(_by: Player) -> void:
	# Une quête l'attend (les plantes pour Kiady) : il en parle d'abord. Sinon, le sikidy.
	if _talk.talk_for_quest("ombiasy", _ombiasy):
		return
	_player.frozen = true
	_hud.sikidy_panel.open()


## Le joueur se présente devant l'Arbre des razana, quand il se sent prêt. L'Arbre n'écoute
## qu'une parole par jour ; une fois les razana apaisés, il n'y a plus rien à nommer.
func _on_guardian_interacted(_by: Player) -> void:
	if Campaign.is_completed(Campaign.chapter):
		_hud.notify(GameText.TREE_AT_PEACE)
	elif not ChapterManager.can_be_judged(_clock.day):
		_hud.notify(GameText.TREE_HEARD_TODAY)
	else:
		_player.frozen = true
		_hud.judgement_panel.open()


## Le joueur a prononcé son jugement : les razana jugent ce jour-là.
func _on_accused(accusations: Array[Accusation]) -> void:
	ChapterManager.judge(accusations, _clock.day)


## Ferme l'écran ouvert, s'il y en a un (le joueur reprend la main ; on le refige ensuite).
func _close_screens() -> void:
	for screen: Control in [_hud.act_menu, _hud.sikidy_panel, _hud.notebook_panel, _hud.journal_panel, _hud.judgement_panel]:
		if screen.visible:
			screen.call(&"close")


## Un fady brisé par ignorance a coûté un souffle. Au dernier, le héros s'évanouit.
func _on_breath_lost(remaining: int) -> void:
	# En différé : le fady brisé finit d'abord d'être traité, et son message (émis juste
	# après) s'affiche au-dessus.
	if remaining == 0:
		_player.combat.faint.call_deferred()
		return
	var text := GameText.BREATH_LAST if remaining == 1 else GameText.BREATH_LEFT % remaining
	_hud.notify.call_deferred(text)


## Les razana ont rendu leur jugement : le temps se suspend, le joueur est figé, et le
## verdict donne le bilan. Tous les fady nommés : le chapitre est terminé, la campagne le
## retient. Sinon, rien n'est perdu : le joueur reprendra l'enquête.
func _on_judgement_given(report: JudgementReport) -> void:
	_clock.set_paused(true)
	_close_screens()
	_player.frozen = true
	_refresh_status()
	if report.ending == ChapterRules.Ending.ALL_NAMED:
		Campaign.complete_chapter()
	_hud.verdict_panel.open(report)


## Le verdict refermé : le temps reprend, le joueur aussi. Les razana apaisés, le dernier
## affrontement s'ouvre : le songomby s'éveille dans la clairière du bois sacré.
func _on_verdict_closed() -> void:
	_clock.set_paused(false)
	_on_screen_closed()
	if Campaign.is_completed(Campaign.chapter) and not ChapterManager.is_overcome(&"grove_songomby"):
		_hud.notify(GameText.SONGOMBY_AWAKES)


## La famille, au village : on peut parler à chacun (FamilyTalk). Le retrouver l'ajoute à
## l'arbre, et un message le dit.
func _add_family_talk() -> void:
	_talk = FamilyTalk.new()
	_talk.name = "FamilyTalk"
	_talk.dialogue = _hud.dialogue
	_talk.player = _player
	add_child(_talk)
	_talk.attach(self)
	Campaign.relative_found.connect(_on_relative_found)


## Les quêtes du village (lot 9 : le zébu perdu, la limite de la rizière, l'enfant malade, la
## carte de Miantra) et la scène de l'acheteur : chacune place ses gens selon où elle en est ;
## elles parlent par le dialogue et les messages.
func _add_village_quests() -> void:
	for node: Node in find_children("*", "Node", false, false):
		var quest := node as VillageQuest
		if quest == null:
			continue
		quest.dialogue = _hud.dialogue
		quest.hud = _hud
		quest.effects = _effects
		quest.clock = _clock
		quest.talk = _talk


## L'étal de l'épicier : on y achète une offrande pour les esprits (Offerings.SOLD). Il fait
## partie du décor (l'épicerie est déjà dessinée) : seuls son nom et son « E » apparaissent.
func _add_offering_stall() -> void:
	var stall := WORLD_OBJECT_SCENE.instantiate() as WorldObject
	stall.name = "OfferingStall"
	stall.subject = &"grocery"
	stall.display_name = GameText.OFFERING_STALL
	stall.part_of_scenery = true
	stall.position = STALL_POSITION
	for item: StringName in Offerings.SOLD:
		var price: int = Offerings.SOLD[item]
		var phrase: String = GameText.OFFERING_PHRASES[item]
		var option := ActOption.new()
		option.label = GameText.BUY_OFFERING % [phrase, GameText.ariary(price)]
		option.emits_act = false
		option.gives_item = item
		option.price = price
		option.message = GameText.BOUGHT_OFFERING % phrase
		stall.options.append(option)
	get_node(^"World/Objects").add_child(stall)


## Les lieux de combat (la clairière du bois sacré, la berge), à l'écart de la carte.
func _add_sites() -> void:
	_travel = SiteTravel.new()
	_travel.name = "SiteTravel"
	_travel.player = _player
	_travel.effects = _effects
	_travel.clock = _clock
	_travel.hud = _hud
	add_child(_travel)
	_travel.attach(get_node(^"World") as Node2D)
	_encounters = Encounters.new()
	_encounters.name = "Encounters"
	_encounters.travel = _travel
	_encounters.clock = _clock
	_encounters.spawned.connect(_on_foe_spawned)
	_encounters.foe_ended.connect(_on_foe_ended)
	_encounters.overcome.connect(_on_encounter_overcome)
	add_child(_encounters)


## Le combat : les coups font trembler l'écran, le premier adversaire qui attaque rappelle
## les touches, et le héros à bout de souffle se réveille chez Bebe Soa.
## Le repère du but (un chevron ocre au-dessus de la personne ou de l'endroit). Il suit le
## héros d'un lieu à l'autre : dans une maison, il ne montre que ce qui s'y trouve.
func _add_goal_marker() -> void:
	_marker = GoalMarker.new()
	_marker.name = "GoalMarker"
	_marker.hero = _player
	add_child(_marker)
	for node: Node in get_node(^"World").find_children("*", "Area2D", true, false):
		var villager := node as Villager
		if villager != null and not villager.character.is_empty():
			_villagers[villager.character] = villager
	_travel.entered.connect(_point_marker.unbind(1))
	_travel.left.connect(_point_marker.unbind(1))


## À qui parler, ou où aller, pour le but du moment. Rien quand il faut chercher (explorer,
## relever des indices, noter) : là, le joueur garde l'initiative.
func _target_for(step: QuestStep, status: HudStatus) -> Node2D:
	if step != null and not step.talk.is_empty():
		return _villagers.get(step.talk)
	if not status.investigating:
		return null
	match status.next_step:
		Guidance.Step.CONSULT:
			return _ombiasy
		Guidance.Step.GO_TO_TREE:
			return _guardian
	return null


## Le repère montre le but s'il est là où se trouve le héros. L'ombiasy est chez lui : de la
## carte, le repère montre sa porte. Dans un lieu, le héros sait par où ressortir : le repère
## ne montre rien de la carte.
func _point_marker() -> void:
	if _marker == null:
		return
	var target := _goal_target
	var place := _travel.current
	if target == _ombiasy:
		if place == null:
			target = _travel.doors.get("ombiasy_house")
		elif place != _travel.interiors.get("ombiasy_house"):
			target = null
	elif place != null:
		target = null
	if target == null:
		_marker.clear()
	else:
		_marker.point_at(target)


func _add_combat() -> void:
	_player.combat.hurt.connect(_on_hero_hurt)
	_player.combat.struck.connect(_on_hero_struck)
	_player.combat.guarded.connect(_on_hero_guarded)
	_player.combat.fainted.connect(_on_hero_fainted)
	for node: Node in get_tree().get_nodes_in_group(CombatRules.ENEMY_GROUP):
		var boar := node as Boar
		if boar == null:
			continue
		boar.noticed.connect(_on_enemy_noticed)
		boar.crashed.connect(_effects.shake.bind(4.0, 0.2))
		boar.fled.connect(_hud.notify.bind(GameText.BOAR_FLED))


## Un adversaire des lieux de combat vient d'apparaître : on écoute ce qu'il fait, pour le
## dire au joueur.
func _on_foe_spawned(foe: Foe) -> void:
	foe.noticed.connect(_on_foe_noticed.bind(foe))
	if foe is Spirit:
		(foe as Spirit).passed_through.connect(_on_spirit_passed_through)
	if foe is Angatra:
		var angatra := foe as Angatra
		angatra.soothed.connect(_hud.notify.bind(GameText.SPIRIT_SOOTHED))
		angatra.waiting.connect(_hud.notify.bind(GameText.SPIRIT_WAITS))
		angatra.unsettled.connect(_hud.notify.bind(GameText.SPIRIT_UNSETTLED))
	elif foe is Raider:
		(foe as Raider).surrendered.connect(_hud.notify.bind(GameText.RAIDER_SURRENDERS))
	elif foe is Kalanoro:
		var kalanoro := foe as Kalanoro
		kalanoro.stole.connect(_on_kalanoro_stole)
		kalanoro.hid.connect(_on_kalanoro_hid)
		kalanoro.missed.connect(_hud.notify.bind(GameText.KALANORO_MISSED))
	elif foe is Songomby:
		(foe as Songomby).enraged.connect(_on_songomby_enraged)
	# Un grand adversaire : sa barre, son nom, en bas de l'écran.
	var boss_name: String = GameText.BOSS_NAMES.get(foe.model, "")
	if not boss_name.is_empty() and foe is Fighter:
		_hud.boss_bar.track(foe as Fighter, boss_name)


## La première fois qu'on croise chaque adversaire : ce qu'il faut savoir pour l'affronter.
func _on_foe_noticed(foe: Foe) -> void:
	var text: String = GameText.FOE_NOTICED.get(foe.model, "")
	if text.is_empty() or _foes_introduced.has(text):
		return
	_foes_introduced.append(text)
	_hud.notify(text)


func _on_spirit_passed_through() -> void:
	if _spirits_explained:
		return
	_spirits_explained = true
	_hud.notify(GameText.SPIRIT_STICK_HINT)


func _on_kalanoro_stole(item: StringName) -> void:
	_hiding_explained = true
	_hud.notify(GameText.KALANORO_STOLE % GameText.ITEM_NAMES.get(item, String(item)))
	_refresh_status()


func _on_kalanoro_hid() -> void:
	if _hiding_explained:
		return
	_hiding_explained = true
	_hud.notify(GameText.KALANORO_HIDES)


func _on_songomby_enraged() -> void:
	_effects.flash(Palette.FADY_RED)
	_effects.shake(8.0, 0.4)
	_hud.notify(GameText.SONGOMBY_ENRAGED)


## Le combat est fini pour un adversaire : on dit comment, et ce que ça rapporte.
func _on_foe_ended(foe: Foe, how: StringName, hasina: int) -> void:
	var text := _ending_text(foe, how)
	if text.is_empty():
		return
	_hud.notify(GameText.FOE_REWARD % [text, hasina] if hasina > 0 else text)
	_refresh_status()


func _ending_text(foe: Foe, how: StringName) -> String:
	if foe is Angatra:
		return GameText.SPIRIT_APPEASED
	if foe is Lolo:
		return GameText.LOLO_APPEASED
	if foe is Raider:
		return GameText.RAIDER_CONFESSIONS.get(foe.model, "") if how == &"bound" else GameText.RAIDER_FLED
	if foe is Kalanoro:
		var item := (foe as Kalanoro).gave_back
		return GameText.KALANORO_FOUND if item.is_empty() else GameText.KALANORO_GAVE_BACK % GameText.ITEM_NAMES.get(item, String(item))
	if foe is Lalomena:
		return GameText.LALOMENA_FLED
	if foe is Songomby:
		return GameText.SONGOMBY_CALMED if how == &"calm" else GameText.SONGOMBY_FLED
	return ""


func _on_encounter_overcome(encounter: StringName) -> void:
	if encounter == &"grove_lolo":
		_hud.notify(GameText.LOLO_ALL_APPEASED)


func _on_hero_hurt(_hit: Hit) -> void:
	_effects.shake(6.0, 0.3)
	_refresh_status()


## Le 3e coup, plus lourd, se sent jusque dans l'écran.
func _on_hero_struck(hit: Hit) -> void:
	if hit.kind == &"stick_heavy":
		_effects.shake(3.0, 0.15)


func _on_hero_guarded(hit: Hit) -> void:
	_effects.shake(4.0 if hit.parried else 2.0, 0.15)


func _on_enemy_noticed() -> void:
	if _combat_explained:
		return
	_combat_explained = true
	_hud.notify(GameText.COMBAT_HINT)


## À bout de souffle (un coup de trop, un fady brisé de trop), le héros s'évanouit : l'écran
## devient noir, et il se réveille le lendemain matin sur la natte de Bebe Soa, soigné. Il y
## a laissé un peu d'argent et de hasina, mais jamais ce qu'il a appris : on ne recommence
## jamais le chapitre (conception RPG, section 4).
func _on_hero_fainted() -> void:
	_close_screens()
	_player.frozen = true
	_hud.notify(GameText.FAINTED)
	await get_tree().create_timer(FAINT_DELAY).timeout
	await _effects.fade_to(Color.BLACK, FAINT_FADE).finished
	# Tombé dans un lieu de combat : on le ramène au village, sur la carte.
	_travel.leave_now()
	var grandma := get_node(^"World/Family/BebeSoa") as Node2D
	_player.global_position = grandma.global_position + WAKE_OFFSET
	(_player.get_node(^"Camera") as Camera2D).reset_smoothing()
	_player.combat.revive()
	var loss: ChapterRules.FaintLoss = ChapterManager.wake_up()
	_clock.skip_to_dawn()
	_refresh_status()
	_effects.fade_from(Color.BLACK, ARRIVAL_FADE)
	_player.frozen = false
	_hud.notify(GameText.woke_up(loss.money, loss.hasina))


func _on_relative_found(key: String) -> void:
	_hud.notify(GameText.FAMILY_FOUND % GameText.person(key))


func _on_quest_started(quest: QuestDefinition) -> void:
	_hud.notify(GameText.QUEST_STARTED % quest.title)
	_refresh_status()


## Une quête passe à l'étape suivante : le message dit quoi faire maintenant.
func _on_quest_advanced(quest: QuestDefinition, step: int) -> void:
	var goal := GameText.quest_goal(quest.steps[step].goal, QuestLog.progress(quest), FadyEngine.active_fady.size())
	_hud.notify(GameText.QUEST_STEP % [quest.title, goal])
	_refresh_status()


## Une quête accomplie : le message, et ce qu'elle rapporte (les parents retrouvés ont leur
## propre message, juste après).
func _on_quest_completed(quest: QuestDefinition) -> void:
	var text := GameText.QUEST_DONE % quest.title
	var reward := GameText.quest_reward(quest.reward_money, quest.reward_hasina)
	if not reward.is_empty():
		text += "\n" + reward
	_hud.notify(text)
	_refresh_status.call_deferred()


func _on_clue_found(_clue: String) -> void:
	_refresh_status.call_deferred()


## Un écran (sikidy, menu d'actes, carnet) vient de se fermer : le joueur reprend la main.
func _on_screen_closed() -> void:
	_player.frozen = false
	_current_object = null
	_refresh_status()


func _on_fady_broken(fady: FadyDefinition, _action: PlayerAction, deliberate: bool) -> void:
	var how := "volontairement" if deliberate else "sans le savoir"
	var message := "Tu as brisé un fady %s : %s" % [how, fady.description]
	if not deliberate:
		message += "\n" + GameText.FADY_NOTED
	var tier_text := _follow_tier()
	if not tier_text.is_empty():
		message += "\n" + tier_text
	# Le choc de la transgression : un éclair rouge fady sur le héros, l'écran qui tremble.
	_effects.flash(Palette.FADY_RED)
	_effects.shake()
	Effect.spawn(_player.get_parent(), _player.global_position, &"fady_broken")
	if not _broken_today.has(fady.id):
		_broken_today.append(fady.id)
	_hud.notify(message)
	_refresh_status()


func _on_phase_changed(is_night: bool) -> void:
	# Le chapitre retient le jour et la phase : il reprendra là, si le joueur quitte.
	ChapterManager.note_time(_clock.day, is_night)
	Music.set_night(is_night)
	if not is_night:
		# Un jour nouveau : les fady brisés hier ne sont plus marqués.
		_broken_today.clear()
		_refresh_status()
	if is_night:
		_hud.notify(GameText.NIGHT_FALLS)
	else:
		_hud.notify(GameText.SACRED_DAY_BREAKS if _clock.is_sacred_day else GameText.DAY_BREAKS)
	_refresh_status()


## Le joueur a changé (chaussures, objet porté) : on met l'affichage à jour.
func _on_player_changed(_value: Variant) -> void:
	_refresh_status()


## Prend une « photo » de l'état du joueur et la donne au HUD.
func _refresh_status() -> void:
	var status := HudStatus.new()
	status.breath = ChapterManager.breath
	status.max_breath = ChapterRules.MAX_BREATH
	status.hasina = TodyManager.hasina
	status.tody = TodyManager.tody_of(REGION)
	status.tier = TodyRules.tier_for(status.tody)
	status.tier_name = TodyRules.tier_name(status.tier)
	status.seeds = Sikidy.seeds
	status.day = _clock.day
	status.is_sacred_day = _clock.is_sacred_day
	status.is_night = _clock.is_night
	status.wearing_shoes = _player.wearing_shoes
	status.carried_item = _player.carried_item
	_fill_goal(status)
	_fill_fady_marks(status)
	_hud.show_status(status)
	# Le hasina monte : sa lumière ocre entoure le héros un instant.
	if _shown_hasina >= 0 and status.hasina > _shown_hasina:
		Effect.attach(_player, &"hasina_rise", HASINA_GLOW_TIME)
	_shown_hasina = status.hasina


## Les fady que le joueur connaît (son carnet) parmi ceux du chapitre : leur picto, rouge et
## fêlé s'il en a brisé un depuis l'aube, et leur texte au survol.
func _fill_fady_marks(status: HudStatus) -> void:
	var active: Array[FadyDefinition] = FadyEngine.active_fady
	for fady: FadyDefinition in active:
		if fady.picto.is_empty() or not Notebook.is_confirmed(fady.id):
			continue
		status.fady_marks.append({"picto": fady.picto, "broken": _broken_today.has(fady.id),
				"text": fady.description})


## Le but : l'étape en cours de la quête principale du chapitre. Pendant l'enquête, aussi le
## carnet et la prochaine étape conseillée (voir Guidance).
func _fill_goal(status: HudStatus) -> void:
	var active_fady: Array[FadyDefinition] = FadyEngine.active_fady
	var clues: Array[String] = Notebook.clues_found
	var hypotheses: Array[FadyPattern] = Notebook.hypotheses
	var readings: Array[SikidyReading] = Notebook.readings
	var known: int = Notebook.confirmed_count()
	status.fady_count = active_fady.size()
	status.clues = clues.size()
	status.hypotheses = hypotheses.size()
	status.known = known
	var progress := Guidance.Progress.new()
	progress.clues = status.clues
	progress.readings = readings.size()
	progress.hypotheses = status.hypotheses
	progress.known = status.known
	progress.fady_count = status.fady_count
	status.next_step = Guidance.next_step(progress)
	var quest: QuestDefinition = QuestLog.main_quest(Campaign.chapter)
	var step: QuestStep = null if quest == null else QuestLog.current_step(quest)
	if step != null:
		status.goal_text = GameText.quest_goal(step.goal, QuestLog.progress(quest), status.fady_count)
		status.investigating = step.investigate
	elif quest != null and QuestLog.is_done(quest.id):
		status.goal_text = GameText.GOAL_CHAPTER_DONE
		status.investigating = false
	else:
		# Pas encore de quête (juste avant qu'elle commence) : le but du chapitre.
		status.goal_text = GameText.GOAL_MAIN % status.fady_count
		status.investigating = true
	_goal_target = _target_for(step, status)
	_point_marker()
