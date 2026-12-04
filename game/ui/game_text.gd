class_name GameText
extends RefCounted
## Les textes affichés au joueur, réunis au même endroit.
##
## Pour le prototype, ils sont en français et écrits ici. Plus tard, ils passeront par le
## système de traduction de Godot (français, anglais) : les écrans qui les utilisent
## n'auront pas à changer.

const VERBS := {
	PlayerAction.Verb.ENTER: "entrer",
	PlayerAction.Verb.TOUCH: "toucher",
	PlayerAction.Verb.POINT_AT: "pointer du doigt",
	PlayerAction.Verb.WHISTLE: "siffler",
	PlayerAction.Verb.DIG: "creuser",
	PlayerAction.Verb.CROSS: "traverser",
	PlayerAction.Verb.KILL: "tuer",
	PlayerAction.Verb.EAT: "manger",
	PlayerAction.Verb.GIVE: "offrir",
	PlayerAction.Verb.SAY: "prononcer",
	PlayerAction.Verb.INTERRUPT: "couper la parole",
	PlayerAction.Verb.TURN_BACK: "se retourner",
	PlayerAction.Verb.TAKE: "prendre",
}

## Les choses et les êtres que le joueur peut interroger. Liste provisoire : plus tard,
## ce seront ceux qu'il a réellement rencontrés pendant l'exploration.
const SUBJECTS := {
	&"lemur": "lémurien",
	&"fosa": "fosa",
	&"tomb": "tombeau",
	&"sacred_wood": "bois sacré",
	&"river": "rivière",
	&"honey": "miel",
	&"spirit_name": "nom d'un esprit",
	&"elder": "ancien",
	&"villager": "villageois",
	&"field": "rizière",
	&"altar": "autel",
}

const CIRCUMSTANCES := {
	PlayerAction.Circumstance.NIGHT: "la nuit",
	PlayerAction.Circumstance.SACRED_DAY: "un jour fady",
	PlayerAction.Circumstance.WEARING_SHOES: "chaussé",
	PlayerAction.Circumstance.LEFT_HAND: "main gauche",
	PlayerAction.Circumstance.LEAVING_SACRED_PLACE: "en sortant d'un lieu saint",
}

const PHASE_DAY := "Jour"
const PHASE_NIGHT := "Nuit"
const NIGHT_FALLS := "La nuit tombe sur la forêt."
const DAY_BREAKS := "Le jour se lève."
const SACRED_DAY_BREAKS := "Le jour se lève. Aujourd'hui est un jour fady."
## « Jour 2/3 » : le jour en cours, sur le nombre de jours de la partie.
const DAY_NUMBER := "Jour %d/%d"
const SACRED_DAY_TAG := " (jour fady)"
const SHOES_ON := "Chaussé"
const SHOES_OFF := "Pieds nus"

const SIKIDY_ANSWERS := {
	SikidyRules.Answer.NOT_ASKED: "",
	SikidyRules.Answer.FORBIDDEN: "INTERDIT",
	SikidyRules.Answer.ALLOWED: "permis",
	SikidyRules.Answer.UNKNOWN: "inconnu",
}

const NOTEBOOK_EMPTY := "Rien pour l'instant."
const HYPOTHESIS_SUSPECTED := "soupçonné"
const HYPOTHESIS_CONFIRMED := "confirmé"
const FADY_NOTED := "Ce fady est maintenant dans ton carnet (Tab)."

const BREATH_LEFT := "Tu perds un souffle. Il t'en reste %d."
const BREATH_LAST := "Tu perds un souffle. C'est ton dernier : ne brise plus de fady par ignorance."
const LAST_NIGHT := "Dernière nuit. À l'aube, l'Arbre des razana te convoquera au jugement."
const SUMMONED := "L'aube se lève : l'Arbre des razana te convoque au jugement."
const WORLD_CHANGES := "Le monde change : %s"
const WORLD_CALMS := "Le monde s'apaise : %s"

const OMBIASY_HASINA := "Ton hasina : %d. L'ombiasy accepte de l'échanger."
const BUY_SEEDS := "+%d graines  (%d hasina)"
const BUY_BREATH := "+1 souffle  (%d hasina)"
const BREATH_FULL := "Souffle complet"

const OFFERING_ACCEPTED := "Tu déposes %d hasina sur le tombeau. Les razana s'apaisent (tody −%d)."
const OFFERING_NOTHING_TO_FORGIVE := "Les razana n'ont rien contre toi : garde ton hasina."
const OFFERING_NOT_ENOUGH := "Une offrande demande %d hasina. Tu n'en as que %d."

const JUDGEMENT_INTRO := "L'Arbre des razana attend %d noms. Désigne les fady qui pèsent sur cette forêt.
Chaque fausse accusation offense les ancêtres (+%d tody)."
const JUDGEMENT_COUNTER := "%d / %d noms choisis"
const JUDGEMENT_EMPTY := "Rien dans ton carnet."
const JUDGEMENT_HASINA := "Il te reste %d hasina : il retombera avec la fin du chapitre."
const MAYBE := "Peut-être : %s"

const ENDING_TITLES := {
	RunRules.Ending.ALL_NAMED: "Les razana sont apaisés",
	RunRules.Ending.SOME_HIDDEN: "La forêt garde ses secrets",
	RunRules.Ending.BREATH_LOST: "Ton souffle s'éteint",
}
const ENDING_TEXTS := {
	RunRules.Ending.ALL_NAMED: "Tu as nommé chaque fady de la forêt. Les ancêtres t'ont entendu.",
	RunRules.Ending.SOME_HIDDEN: "Les ancêtres ont entendu ta parole, mais tout n'a pas été dit.",
	RunRules.Ending.BREATH_LOST: "À force de briser des fady sans les comprendre, tu t'es égaré. La forêt te rejette.",
}
const END_DAY := "Chapitre terminé au jour %d."
const END_NAMED := "Fady nommés devant l'Arbre des razana :"
## Le mot fady est malgache : il ne prend pas de « s » au pluriel.
const END_HIDDEN_ONE := "1 fady reste dans l'ombre."
const END_HIDDEN_MANY := "%d fady restent dans l'ombre."
const END_NONE_HIDDEN := "Aucun fady ne reste dans l'ombre."
const END_WRONG := "Fausses accusations : %d (+%d tody)."
const END_BROKEN := "Fady brisés : %d par ignorance, %d en connaissance de cause."
const END_HASINA := "Hasina : %d gagné, %d dépensé, %d perdu avec la fin du chapitre. Ton savoir, lui, reste."
const END_TODY := "Tody de la forêt : %d → %d (%s)."

const WELCOME := "Bienvenue au village. Ton but est en haut à droite.   H : aide   Échap : pause"

## Après la fin d'un chapitre : la suite, et ce que dit le Conteur.
const END_RETRY := "Réessayer le chapitre"
const END_REPLAY := "Rejouer le chapitre"
const END_TITLE_SCREEN := "Écran titre"
const END_TALE := {
	RunRules.Ending.ALL_NAMED: "« Ainsi s'acheva le premier chapitre. Mais le voyage, lui, ne faisait que commencer… »",
	RunRules.Ending.SOME_HIDDEN: "« Ce n'était pas la fin de l'histoire. Les mêmes fady l'attendaient, et cette fois, son carnet se souviendrait. »",
	RunRules.Ending.BREATH_LOST: "« Ce n'était pas la fin de l'histoire. Il reviendrait, plus prudent, avec tout ce qu'il avait appris. »",
}
const END_NEXT_SOON := "La suite arrive bientôt : le voyage en taxi-brousse à travers Madagascar."

## L'écran titre.
const TITLE := "FADY"
const TAGLINE := "Le retour au pays, pour un deuil."
const MENU_CONTINUE := "Continuer"
const MENU_NEW_GAME := "Nouvelle partie"
const MENU_STORY := "L'histoire"
const MENU_HELP := "Comment jouer"
const MENU_QUIT := "Quitter"
## Sous les boutons : où en est le joueur (« Chapitre 1 · La forêt de l'Est »).
const MENU_WHERE := "%s · %s"
const MENU_WHERE_DONE := "%s · %s · terminé"
const MENU_NO_SAVE := "Une histoire en chapitres."
const MENU_FOOTER := "prototype"
const CONFIRM_NEW_GAME := "Recommencer l'histoire depuis le début ?\nTon carnet, tes soupçons et ta progression seront effacés."
const CONFIRM_NEW_GAME_YES := "Tout effacer"
const CONFIRM_CANCEL := "Annuler"

## Le menu pause (Échap) et les réglages du son.
const PAUSE_TITLE := "Pause"
const PAUSE_RESUME := "Reprendre"
const PAUSE_SOUND := "Sons"
const PAUSE_HELP := "Comment jouer"
const PAUSE_NOTEBOOK := "Carnet"
const PAUSE_TITLE_SCREEN := "Retour à l'écran titre"
const PAUSE_QUIT := "Quitter le jeu"
const SOUND_TITLE := "Sons"
## Une famille de sons par bus audio (voir AudioSettings), dans l'ordre du menu.
const SOUND_NAMES := {
	&"Music": "Musique",
	&"Ambience": "Ambiance",
	&"Sfx": "Bruitages",
	&"Voice": "Voix",
}
const SOUND_MUTED := {
	&"Music": "Musique coupée",
	&"Ambience": "Ambiance coupée",
	&"Sfx": "Bruitages coupés",
	&"Voice": "Voix coupées",
}
const SOUND_MUTE := "couper"
const SOUND_PERCENT := "%d %%"
const CONFIRM_LEAVE := "Quitter le chapitre en cours ?\nTon carnet est sauvegardé, mais le chapitre reprendra au premier jour."
const CONFIRM_LEAVE_TITLE := "Retour au titre"
const CONFIRM_LEAVE_QUIT := "Quitter le jeu"

## Le panneau « Ton but », toujours visible en haut à droite pendant le chapitre.
const GOAL_TITLE := "Ton but"
const GOAL_MAIN := "Nommer les %d fady de la forêt devant l'Arbre des razana."
const GOAL_DAYS_LEFT := "Jugement à l'aube du jour %d : encore %d jours."
const GOAL_LAST_DAY := "Dernier jour : jugement demain à l'aube."
const GOAL_LAST_NIGHT := "Dernière nuit : jugement à l'aube !"
const GOAL_NOTEBOOK := "Carnet : %d indices · %d soupçons · %d fady connus"
const GOAL_NEXT := "▸ %s"
## La prochaine étape conseillée (voir Guidance).
const NEXT_STEPS := {
	Guidance.Step.EXPLORE: "Parle aux habitants et observe les lieux : approche-toi et appuie sur E.",
	Guidance.Step.WRITE_DOWN: "Ouvre ton carnet (Tab) et note ce que tu soupçonnes.",
	Guidance.Step.CONSULT: "Vérifie tes soupçons chez l'ombiasy, au village : son sikidy dit ce qui est fady.",
	Guidance.Step.KEEP_LOOKING: "Cherche d'autres indices : la forêt, la rivière, le bois sacré…",
	Guidance.Step.GO_TO_TREE: "Tu as assez de pistes : va nommer les fady à l'Arbre des razana, dans la forêt.",
	Guidance.Step.HURRY: "Rends-toi à l'Arbre des razana avant l'aube, dans la forêt !",
}

## Le Conteur : la voix qui raconte, en bas de l'écran, entre deux bandes de cinéma. Il parle
## du héros à la troisième personne, et parfois au joueur lui-même (« Retenez bien ceci »).
const CONTEUR_NAME := "Le Conteur"
const CONTEUR_NEXT := "Espace ▸"
const CONTEUR_SKIP := "Échap : passer"
## Le début du chapitre, la première fois. {fady} : le nombre de fady, {breath} : de souffles.
const TALE_CHAPTER_START: Array[String] = [
	"Il était revenu au village de son enfance pour enterrer son grand-père. Mais au village, on ne parlait que d'une chose.",
	"Des fady avaient été brisés dans la forêt de l'Est. Depuis, le malheur rôdait. Et personne ne lui dirait lesquels : ici, un fady ne s'explique pas. Il se devine.",
	"Les règles étaient au nombre de trois.",
	"Un : retrouver les {fady} fady cachés de la forêt de l'Est.",
	"Deux : les nommer devant l'Arbre des razana, avant l'aube du quatrième jour.",
	"Trois : ne pas les briser par ignorance. Chaque erreur coûte un souffle, et il n'en avait que {breath}.",
	"Pour cela, il avait des yeux et des oreilles (E), un carnet (Tab)… et l'ombiasy du village, qui lit les réponses dans les graines.",
]
## Le même chapitre, quand on le réessaie : plus court, le joueur connaît les règles.
const TALE_CHAPTER_RETRY: Array[String] = [
	"Il fallait recommencer. Les mêmes fady pesaient sur la forêt de l'Est.",
	"Mais cette fois, il n'arrivait pas les mains vides : son carnet se souvenait de tout ce qu'il avait appris.",
	"Un : trouver les {fady} fady. Deux : les nommer avant l'aube du quatrième jour. Trois : ne pas les briser par ignorance.",
]
const TALE_FIRST_CLUE: Array[String] = [
	"Un premier indice. Retenez bien ceci : un indice seul ne dit jamais tout.",
	"C'est en les rapprochant qu'on devine un fady : un geste, une chose, un moment.",
	"Il ouvrit son carnet (Tab) pour y écrire ce qu'il soupçonnait. L'ombiasy pourrait ensuite le lui confirmer.",
]
const TALE_FIRST_BROKEN: Array[String] = [
	"Et voilà. Un fady venait d'être brisé, et la terre l'avait senti.",
	"Il y laissa un souffle. Mais ce fady-là, il ne l'oublierait plus : il était écrit dans son carnet, et il pourrait le nommer devant l'Arbre.",
]
const TALE_FIRST_BROKEN_DELIBERATE: Array[String] = [
	"Il savait. Et il l'avait fait quand même.",
	"Les razana, eux, n'oublient jamais : le tody monte, et le monde s'assombrit.",
]
const TALE_FIRST_NIGHT: Array[String] = [
	"La première nuit tomba sur le village.",
	"La nuit, certains gestes changent de sens. Ce qui est permis au soleil peut devenir fady sous la lune.",
]
const TALE_LAST_DAY: Array[String] = [
	"Le troisième jour se leva. Le dernier.",
	"À l'aube suivante, l'Arbre des razana l'appellerait, qu'il soit prêt ou non. Il était temps de choisir quels fady nommer.",
]

## L'histoire, une carte après l'autre (les images sont dans story_screen.gd, dans le même
## ordre). Elle reprend la prémisse du GDD (section 12) : le héros revient au village et
## doit réapprendre les fady, comme le joueur.
const STORY: Array[String] = [
	"Après des années loin de Madagascar, tu reviens au village de ton enfance, pour les funérailles de ton grand-père.",
	"Ici, la vie suit les fady : des interdits transmis par les razana, les ancêtres. Chaque village, chaque famille a les siens.",
	"Un fady peut porter sur un geste, un lieu, un animal, un moment. Celui qui le brise attire le tody : le mal qu'il a fait revient vers lui.",
	"Depuis quelque temps, le malheur frappe le village : récoltes perdues, esprits agités. Les anciens le disent : des fady ont été brisés dans la forêt.",
	"Mais toi, tu as oublié les fady d'ici. Personne ne te les dira : c'est à toi de les retrouver.",
	"Observe le monde. Écoute les anciens. Consulte l'ombiasy : son sikidy, l'art de lire les graines, répond à tes questions.",
	"Dans trois jours, l'Arbre des razana te demandera de nommer les fady de la forêt. Et les razana se souviendront de tes choix.",
]
const STORY_CONTINUE := "Espace : continuer"
const STORY_SKIP := "Échap : passer l'histoire"

## L'aide « Comment jouer ». help_panel.gd la met en page ; dans les textes, des balises
## maison : {key}E{/key} met une touche en valeur, {goal} le but, {seeds} une icône.
const HELP_TITLE := "Comment jouer"
const HELP_GOAL := "{goal}Ton but{/goal} : retrouver les fady cachés de la forêt, puis les nommer devant l'Arbre des razana avant l'aube du 4e jour."
const HELP_WIN := "{goal}Tu gagnes{/goal} le chapitre si tu nommes tous ses fady au jugement."
const HELP_LOSE := "{lose}Tu perds{/lose} si ton souffle tombe à zéro, ou si des fady restent dans l'ombre au jugement. Tu pourras alors réessayer le chapitre : les mêmes fady t'attendront, et ton carnet gardera ce que tu as appris."
const HELP_STEPS_TITLE := "Pour trouver les fady"
const HELP_STEPS: Array[String] = [
	"Approche-toi des anciens, des lieux et des objets, puis appuie sur {key}E{/key} : observe, écoute, agis. Le monde laisse des indices.",
	"Consulte l'ombiasy. Choisis un geste, une cible, un moment : son sikidy dit, pour chacun, s'il fait partie d'un fady. Chaque question coûte des graines {seeds}.",
	"Ouvre ton carnet avec {key}Tab{/key} : relis tes indices et note tes soupçons.",
	"Rends-toi à l'Arbre des razana, dans la forêt, et désigne les fady que tu as trouvés.",
]
const HELP_DANGERS_TITLE := "Attention"
## Un danger par ligne, précédé de l'icône de la barre d'état qui le montre en jeu : le joueur
## reconnaîtra les mêmes images en haut de l'écran.
const HELP_DANGERS := {
	"breath": "Briser un fady sans le savoir te coûte un souffle. Sans souffle, le chapitre est perdu.",
	"tody": "Chaque fady brisé fait monter le tody : le monde s'assombrit, le sikidy se brouille, et les ancêtres s'en souviennent d'un chapitre à l'autre.",
	"hasina": "Briser un fady rapporte du hasina : échange-le chez l'ombiasy (graines, souffle) ou offre-le au tombeau pour apaiser les ancêtres.",
}
const HELP_KEYS_TITLE := "Touches"
const HELP_KEYS := "{key}ZQSD{/key} ou flèches : se déplacer    {key}E{/key} : agir    {key}F{/key} : siffler    {key}C{/key} : chaussures    {key}Tab{/key} : carnet    {key}H{/key} : aide    {key}Échap{/key} : pause"
const HELP_CLOSE := "Compris !"
const HELP_START := "Commencer le chapitre"

## Ce que disent les habitants (voir Talker), par personnage puis par situation :
## « greet » quand le héros s'approche, « wary » à la place si le tody est haut (ils se
## méfient), « farewell » quand il s'éloigne, « chatter » pour eux-mêmes quand il est dans
## les parages, « shocked » quand il brise un fady sous leurs yeux.
## Une réplique : [texte] ou [malgache, traduction]. Le malgache est à faire relire par des
## locuteurs (GDD, section 13).
const VOICES := {
	&"elder": {
		"greet": [
			["Manao ahoana, zanako.", "Bonjour, mon enfant."],
			["Tonga soa, zanako.", "Bienvenue, mon enfant."],
			["Tu as les yeux de ton grand-père."],
		],
		"wary": [
			["Ry zanako…", "Ô mon enfant…"],
			["Le tody te suit comme une ombre."],
		],
		"farewell": [["Veloma.", "Au revoir."]],
		"chatter": [
			["Ton grand-père connaissait chaque fady de cette forêt."],
			["Aza manadino ny razana.", "N'oublie pas les ancêtres."],
			["Autrefois, les jeunes écoutaient les anciens."],
		],
		"shocked": [
			["Fady izany !", "C'est fady !"],
			["Malheur… Les razana ont vu."],
		],
	},
	&"villager": {
		"greet": [
			["Manao ahoana !", "Bonjour !"],
			["Tonga soa !", "Bienvenue !"],
			["Tu es revenu pour les funérailles ?"],
		],
		"wary": [
			["Ne t'approche pas trop…"],
			["On dit que tu attires le malheur."],
		],
		"farewell": [["Veloma !", "Au revoir !"]],
		"chatter": [
			["Le riz pousse mal cette année."],
			["Mon fils ne veut plus aller en forêt."],
			["Ton grand-père était respecté de tous."],
		],
		"shocked": [
			["Fady izany !", "C'est fady !"],
			["Mitandrema !", "Fais attention !"],
		],
	},
	&"ombiasy": {
		"greet": [
			["Tonga soa. Mipetraha.", "Bienvenue. Assieds-toi."],
			["Les graines t'attendaient."],
		],
		"wary": [["Le sikidy se trouble quand tu approches."]],
		"farewell": [["Mandehana soa.", "Va en paix."]],
		"chatter": [
			["Les graines ne mentent pas. Ce sont les hommes qui lisent mal."],
			["Le monde parle à qui sait regarder."],
		],
		"shocked": [["Fady izany !", "C'est fady !"]],
	},
}

## Les pensées du héros (voir InnerVoice), chacune dite une seule fois par partie. Elles
## disent ce qu'il ressent, jamais quels sont les fady : la déduction reste au joueur.
const THOUGHTS := {
	&"arrival": "Le village… Tout est pareil, et pourtant je ne reconnais rien.",
	&"forest": "La forêt de l'Est. Enfant, je n'avais pas le droit d'y aller seul.",
	&"sacred_wood": "Ici, même le vent se tait.",
	&"first_whistle": "Grand-père sifflait cet air-là.",
	&"first_clue": "Ça me dit quelque chose… Je devrais le noter dans mon carnet.",
	&"broken_ignorant": "Qu'est-ce que j'ai fait… ? J'ai senti le sol trembler.",
	&"broken_deliberate": "Je savais. Je l'ai fait quand même.",
	&"night": "La nuit tombe si vite, ici. Je l'avais oublié.",
	&"dawn": "Un jour de moins. Les razana attendent.",
	&"last_day": "Dernier jour. Demain à l'aube, l'Arbre des razana me jugera.",
	&"last_breath": "J'ai le souffle court… Grand-père, aide-moi.",
}
## Les souvenirs qui reviennent quand le héros reste immobile un moment, dans le désordre.
const MEMORIES: Array[String] = [
	"Grand-père me portait sur ses épaules, sur cette place.",
	"L'odeur de la terre rouge… Je suis rentré.",
	"Pourquoi suis-je parti si longtemps ?",
	"Grand-père aurait su quoi faire.",
	"J'entends encore sa voix quand il racontait les razana.",
]


## Un motif en clair : « siffler + la nuit ». Les colonnes vides sont omises.
static func describe_pattern(pattern: FadyPattern) -> String:
	var parts: PackedStringArray = []
	for label: String in element_labels(pattern):
		if not label.is_empty():
			parts.append(label)
	return " + ".join(parts)


## Le texte de chaque colonne d'un motif, dans l'ordre de SikidyRules.Column ("" si vide).
static func element_labels(pattern: FadyPattern) -> Array[String]:
	var act: String = VERBS[pattern.act] if pattern.has_act else ""
	var subject: String = SUBJECTS.get(pattern.subject, String(pattern.subject))
	var circumstance: String = CIRCUMSTANCES[pattern.circumstance] if pattern.has_circumstance else ""
	return [act, subject, circumstance]


## Une consultation en clair : « siffler : INTERDIT  ·  la nuit : inconnu ».
static func describe_reading(reading: SikidyReading) -> String:
	var parts: PackedStringArray = []
	var labels := element_labels(reading.question)
	for column: int in labels.size():
		if not labels[column].is_empty():
			parts.append("%s : %s" % [labels[column], SIKIDY_ANSWERS[reading.answers[column]]])
	return "  ·  ".join(parts)
