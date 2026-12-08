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

## Le nom des objets qu'on porte sur soi (les offrandes du lot 8b), dans la barre d'état et
## l'étal de l'épicier.
const ITEM_NAMES := {
	&"honey": "miel",
	&"rice_leaf": "riz dans une feuille",
	&"banana": "bananes",
	&"sugarcane": "canne à sucre",
	&"sweets": "bonbons",
	&"water": "eau",
	&"white_cloth": "tissu blanc",
	&"coins": "pièces",
	&"betsabetsa": "betsabetsa",
	&"toaka_gasy": "toaka gasy",
	&"lalao_basket": "panier de Lalao",
	&"healing_herbs": "plantes de l'ombiasy",
	&"zebu_rope": "corde du zébu",
	&"miantra_phone": "téléphone de Miantra",
}

const CIRCUMSTANCES := {
	PlayerAction.Circumstance.NIGHT: "la nuit",
	PlayerAction.Circumstance.SACRED_DAY: "un jour fady",
	PlayerAction.Circumstance.WEARING_SHOES: "chaussé",
	PlayerAction.Circumstance.LEFT_HAND: "main gauche",
	PlayerAction.Circumstance.LEAVING_SACRED_PLACE: "en sortant d'un lieu saint",
}

## « Jour 4 · Journée » plutôt que « Jour 4 · Jour ».
const PHASE_DAY := "Journée"
const PHASE_NIGHT := "Nuit"
const NIGHT_FALLS := "La nuit tombe sur la forêt."
const DAY_BREAKS := "Le jour se lève."
const SACRED_DAY_BREAKS := "Le jour se lève. Aujourd'hui est un jour fady."
## « Jour 2 » : le jour en cours (ce n'est pas un compte à rebours).
const DAY_NUMBER := "Jour %d"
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
const BREATH_LAST := "Tu perds un souffle. C'est ton dernier : une erreur de plus, et tu tomberas."

## Le combat (conception RPG, section 4).
## Les touches, en bas de l'écran pendant le jeu.
const HUD_KEYS := "ZQSD / flèches : se déplacer   ·   E : interagir   ·   F : siffler   ·   C : chaussures   ·   Tab : carnet   ·   L : journal   ·   H : aide   ·   Échap : pause\nJ / clic gauche : frapper   ·   Espace : esquiver   ·   K / clic droit : parer"
## Le premier adversaire qui attaque : on rappelle les touches du combat.
const COMBAT_HINT := "Un lambo, un sanglier sauvage, te fonce dessus !\nJ ou clic gauche : frapper   ·   Espace : esquiver   ·   K ou clic droit : parer"
const BOAR_FLED := "Le lambo s'enfuit dans les fourrés. Il reviendra."
## Les lieux de combat du lot 8b : on y entre par un passage, on en repart de même.
const SITE_ENTER_GROVE := "E : Entrer dans la clairière"
const SITE_ENTER_RIVERBANK := "E : Descendre sur la berge"
const SITE_LEAVE := "E : Repartir"
## Les esprits (l'angatra, les lolo) : on ne les frappe pas, on les apaise.
const SPIRIT_STICK_HINT := "Le bâton traverse la brume : un esprit ne se frappe pas.\nPare son souffle (K) pour le calmer, puis tends-lui une offrande (E)."
const SPIRIT_OFFER := "E : Offrir (%s)"
const SPIRIT_NO_OFFERING := "Il attend une offrande"
const SPIRIT_SOOTHED := "L'angatra s'est calmé. Il attend une offrande : du miel, des bananes, du riz..."
const SPIRIT_WAITS := "Tu n'as rien à lui offrir. L'épicier du village vend des offrandes."
const SPIRIT_UNSETTLED := "Sans offrande, l'angatra s'agite de nouveau."
const SPIRIT_APPEASED := "L'angatra trouve le repos : il se dissipe en brume légère."
const LOLO_APPEASED := "Une lolo redevient papillon de nuit, et s'envole."
const LOLO_ALL_APPEASED := "Les lolo sont toutes redevenues papillons. La clairière est calme."
## La première rencontre avec chaque adversaire des lieux de combat : ce qu'il faut savoir.
const FOE_NOTICED := {
	"angatra": "Un angatra, une âme égarée, sort de la brume. Le bâton n'y peut rien : pare son souffle (K).",
	"lolo": "Des lolo, petites lueurs de la nuit, tournent autour de toi. Pare leurs élans (K) pour les calmer.",
	"kalanoro": "Un kalanoro ! Le petit être de la forêt te lance des graines... et lorgne ce que tu as en main.",
	"raider_staff": "Des pilleurs de tombeaux ! Mets-les hors de combat, sans les tuer : à genoux, ils se laissent ligoter (E).",
	"raider_sling": "Des pilleurs de tombeaux ! Mets-les hors de combat, sans les tuer : à genoux, ils se laissent ligoter (E).",
	"lalomena": "Le lalomena sort de la rivière ! Ses vagues ne se parent pas : esquive-les (Espace).",
	"songomby": "Le songomby ! La grande bête des contes gratte la terre du bois sacré. Son piétinement ne se pare pas.",
}
## Ce que rapporte la fin d'un combat, ajouté au message (« ... (+2 hasina) »).
const FOE_REWARD := "%s  (+%d hasina)"
## Les pilleurs de tombeaux : à genoux, on les ligote ; ligotés, ils avouent qui les paie.
const RAIDER_BIND := "E : Ligoter"
const RAIDER_SURRENDERS := "Le pilleur se rend, à genoux. Ligote-le (E) avant qu'il s'enfuie."
const RAIDER_FLED := "Le pilleur s'enfuit le long de la rive."
const RAIDER_CONFESSIONS := {
	"raider_staff": "« Ne nous livre pas... On nous paie pour creuser. Un homme de la ville, avec des chaussures qui brillent. »",
	"raider_sling": "« Il veut ce qu'il y a dans les tombeaux. Il ne dit jamais pourquoi, et il paie bien. »",
}
## Les hommes payés du village (lot 9, quêtes du village) : le voleur de zébus et l'homme de
## main. Ils se battent comme les pilleurs, et avouent, ligotés, ce qu'on les paie pour faire.
const VILLAGE_FOE_NOTICED := {
	"zebu_thief": "Le voleur de zébus ! Il fait tournoyer sa corde : esquive-la (Espace) ou pare-la (K), puis frappe. À genoux, ligote-le (E).",
	"henchman": "Un homme près de la pierre, dans le noir ! Il charge de l'épaule : pare (K) ou esquive (Espace). À genoux, ligote-le (E).",
}
const VILLAGE_FOE_SURRENDERS := {
	"zebu_thief": "Le voleur se rend, à genoux. Ligote-le (E) avant qu'il s'enfuie.",
	"henchman": "L'homme de main se rend, à genoux. Ligote-le (E) avant qu'il s'enfuie.",
}
const VILLAGE_FOE_FLED := {
	"zebu_thief": "Le voleur s'enfuit dans la forêt. Le zébu est resté attaché.",
	"henchman": "L'homme de main s'enfuit dans la nuit, vers la route.",
}
## Ligotés, ils avouent (un dialogue, avec leur visage).
const VILLAGE_CONFESSIONS := {
	"zebu_thief": [
		{"who": "zebu_thief", "mood": &"sadness", "say": "« Ne me livre pas aux gendarmes... Je ne vole pas pour moi. »"},
		{"who": "zebu_thief", "mood": &"embarrassment", "say": "« On me paie pour vider les parcs. Un zébu de moins, puis un autre, et un jour la famille vend sa terre. »"},
		{"who": "zebu_thief", "mood": &"neutral", "say": "« Qui ? Un homme de la ville. Je ne sais pas son nom. Il paie en billets neufs. »"},
	],
	"henchman": [
		{"who": "henchman", "mood": &"anger", "say": "« Lâche-moi ! Ce n'est qu'une pierre... »"},
		{"who": "henchman", "mood": &"embarrassment", "say": "« On me paie pour déplacer les pierres de limite, la nuit. Les voisins se disputent, et un jour ils en ont assez : ils vendent. »"},
		{"who": "henchman", "mood": &"neutral", "say": "« Qui me paie ? Un monsieur poli, de la ville. Il a des papiers pour tout. »"},
	],
}
## Ce qui arrive à un homme ligoté, quand la quête est finie.
const VILLAGE_FOE_TAKEN := "Le chef du fokontany est venu chercher l'homme ligoté."
## Guetter la pierre de limite jusqu'à la nuit (l'homme de main ne vient que la nuit).
const WATCH_LABEL := "Guetter jusqu'à la nuit"
const WATCH_TILL_NIGHT := "Tu t'assois dans l'ombre de la diguette, et tu guettes. Le soleil se couche sur les rizières..."
const WATCH_NIGHT_FALLS := "La nuit est tombée. Une lampe s'approche des rizières."
## Le zébu d'Ingahy Rabe suit le héros qui tient sa corde ; s'il la lâche, le zébu l'attend.
const ZEBU_DROPPED := "Tu lâches la corde : le zébu s'arrête et t'attend."
## Kiady, fiévreux, sur sa natte : on lui donne les plantes de l'ombiasy.
const KIADY_GIVE := "E : Donner les plantes"
const KIADY_DRINKS := "Ramatoa Fanja fait infuser les feuilles. Kiady boit en grimaçant, puis se rendort, plus calme."
## Miantra prête son téléphone pour relever les pierres de limite (« La carte de Miantra »).
const MIANTRA_LENDS := "Miantra te prête son téléphone. Pose-le sur chaque pierre de limite (E)."
const MIANTRA_LENDS_AGAIN := "Miantra te redonne son téléphone."
const MIANTRA_PHONE_LEFT := "Les mains pleines, tu rends son téléphone à Miantra. Redemande-le-lui, devant l'épicerie."
## La fin du chapitre 1 : l'acheteur arrive au village (BuyerArrival).
const BUYER_ENGINE := "Un bruit de moteur monte de la piste. Une voiture, jusqu'ici ?"
const BUYER_RELATION := "un homme de la ville"
const BUYER_TALK: Array[Dictionary] = [
	{"who": "buyer", "mood": &"joy", "say": "« Bonjour, bonjour ! Ne vous levez pas, Bebe Soa. J'ai apporté ma chaise. »",
		"do": "Un homme en costume clair s'est assis au milieu de la cour, sur une chaise pliante."},
	{"who": "buyer", "mood": &"sadness", "say": "« Andriamatoa Rakotobe. On m'a dit les malheurs de la famille : la rizière, les zébus... Je compatis, sincèrement. »"},
	{"who": "buyer", "mood": &"joy", "say": "« Je suis venu vous proposer de racheter ces terres fatiguées. Un bon prix, et comptant. Vous seriez enfin tranquilles. »"},
	{"who": "hero_m", "mood": &"neutral", "say": "« ... »",
		"do": "Tu regardes ses chaussures. Elles brillent, dans la poussière rouge."},
]
const BUYER_PAPERS: Array[Dictionary] = [
	{"who": "miantra", "mood": &"neutral", "say": "« Bonjour, Andriamatoa. Ces terres, vous les avez vues sur quel plan ? On peut voir vos papiers ? »",
		"do": "Miantra a quitté son banc. Elle se tient à côté de toi."},
	{"who": "buyer", "mood": &"joy", "say": "« Bien sûr, mademoiselle. J'ai des papiers pour tout. »",
		"do": "Il sourit. Il ne sort rien de sa veste."},
	{"who": "buyer", "mood": &"neutral", "say": "« Réfléchissez. Rien ne presse... pour l'instant. Bonne journée, Bebe Soa. »",
		"do": "Il replie sa chaise, sans cesser de sourire."},
]
const BUYER_GONE_TALK: Array[Dictionary] = [
	{"who": "miantra", "mood": &"anger", "say": "« Des papiers pour tout, il dit. Il n'a rien montré. Ne signez rien, d'accord ? Rien du tout. »"},
	{"who": "miantra", "mood": &"embarrassment", "say": "« Bon. Je retourne à mon banc. Si tu as besoin de moi... tu sais où me trouver. »"},
]
const BUYER_THOUGHT := "« Ne vends jamais la terre des ancêtres. »"
const BUYER_GONE := "La voiture redescend la piste. Dans la cour, la poussière rouge retombe."

## Le kalanoro : il chipe, il se cache, on le débusque.
const KALANORO_SEARCH := "E : Fouiller le buisson"
const KALANORO_STOLE := "Le kalanoro te chipe ce que tu portais (%s) et file se cacher !"
const KALANORO_HIDES := "Le kalanoro file se cacher dans un buisson. Lequel remue plus que les autres ?"
const KALANORO_MISSED := "Rien dans ce buisson. Un petit rire, plus loin dans les feuilles."
const KALANORO_FOUND := "Débusqué ! Le kalanoro détale dans la forêt."
const KALANORO_GAVE_BACK := "Débusqué ! Le kalanoro te rend ce qu'il t'avait chipé (%s) et détale dans la forêt."
## Le lalomena, le mini-boss de la berge.
const LALOMENA_FLED := "Le lalomena replonge dans la rivière. La berge retrouve son calme."
## Le songomby, le boss du chapitre 1, après le jugement.
const SONGOMBY_AWAKES := "Un grondement monte du bois sacré... Une bête des contes s'est réveillée dans la clairière."
const SONGOMBY_ENRAGED := "La colère de la région l'enrage : le songomby s'assombrit et redouble de force !"
const SONGOMBY_CALMED := "Le songomby se calme. Il te regarde longtemps, puis s'éloigne entre les arbres. Le bois sacré est en paix."
const SONGOMBY_FLED := "Le songomby s'enfuit dans la forêt, toujours en colère. Un monde en paix (le tody apaisé) calme les bêtes."
## L'étal de l'épicier : on y achète des offrandes pour les esprits.
const OFFERING_STALL := "Étal de l'épicier"
const BUY_OFFERING := "Acheter %s (%s)"
const BOUGHT_OFFERING := "Tu achètes %s : une offrande, pour un esprit qui a besoin de repos."
## Les offrandes de l'étal, avec leur article (« Acheter des bananes »).
const OFFERING_PHRASES := {
	&"banana": "des bananes",
	&"rice_leaf": "du riz dans une feuille de bananier",
	&"sweets": "des bonbons",
}
## À bout de souffle, le héros s'évanouit, puis se réveille le lendemain chez Bebe Soa.
const FAINTED := "Tout devient noir..."
const WOKE_UP := "Tu te réveilles au matin, sur la natte de Bebe Soa. Elle t'a veillé toute la nuit : ton souffle est revenu."
const WOKE_UP_LOSS := "Dans ta chute, tu as perdu %s."
## L'Arbre des razana, quand on ne peut pas (ou plus) y être jugé.
const TREE_HEARD_TODAY := "L'Arbre des razana a déjà entendu ta parole aujourd'hui. Reviens demain."
const TREE_AT_PEACE := "Les razana sont apaisés. Les feuilles de l'Arbre bruissent doucement."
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
const MAYBE := "Peut-être : %s"

## Le verdict des razana (VerdictPanel).
const ENDING_TITLES := {
	ChapterRules.Ending.ALL_NAMED: "Les razana sont apaisés",
	ChapterRules.Ending.SOME_HIDDEN: "La forêt garde ses secrets",
}
const ENDING_TEXTS := {
	ChapterRules.Ending.ALL_NAMED: "Tu as nommé chaque fady de la forêt. Les ancêtres t'ont entendu.",
	ChapterRules.Ending.SOME_HIDDEN: "Les ancêtres ont entendu ta parole, mais tout n'a pas été dit. Ils attendront.",
}
const END_DAY := {
	ChapterRules.Ending.ALL_NAMED: "Chapitre terminé au jour %d.",
	ChapterRules.Ending.SOME_HIDDEN: "Jugement rendu au jour %d.",
}
const END_NAMED := "Fady nommés devant l'Arbre des razana :"
## Le mot fady est malgache : il ne prend pas de « s » au pluriel.
const END_HIDDEN_ONE := "1 fady reste dans l'ombre."
const END_HIDDEN_MANY := "%d fady restent dans l'ombre."
const END_NONE_HIDDEN := "Aucun fady ne reste dans l'ombre."
const END_WRONG := "Fausses accusations : %d (+%d tody)."
const END_BROKEN := "Fady brisés : %d par ignorance, %d en connaissance de cause."
const END_HASINA := "Hasina : %d gagné, %d dépensé, %d en réserve."
const END_TODY := "Tody de la forêt : %d → %d (%s)."

const WELCOME := "Bienvenue au village. Ton but est en haut à droite.   H : aide   Échap : pause"

## Après le verdict : la suite, et ce que dit le Conteur.
const END_CONTINUE := {
	ChapterRules.Ending.ALL_NAMED: "Continuer d'explorer",
	ChapterRules.Ending.SOME_HIDDEN: "Reprendre l'enquête",
}
const END_TITLE_SCREEN := "Écran titre"
const END_TALE := {
	ChapterRules.Ending.ALL_NAMED: "« Ainsi s'acheva le premier chapitre. Mais le voyage, lui, ne faisait que commencer… »",
	ChapterRules.Ending.SOME_HIDDEN: "« Ce n'était pas la fin de l'histoire. Il lui restait à chercher, puis à revenir devant l'Arbre un autre jour. Son carnet, lui, n'oubliait rien. »",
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
## Une partie commencée dont le prologue n'est pas fini : « Continuer » le reprend.
const MENU_WHERE_PROLOGUE := "Prologue · Le retour"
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
const PAUSE_JOURNAL := "Journal"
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
const CONFIRM_LEAVE := "Quitter le chapitre en cours ?\nTout est sauvegardé : tu reprendras au village, le même jour."
const CONFIRM_LEAVE_TITLE := "Retour au titre"
const CONFIRM_LEAVE_QUIT := "Quitter le jeu"

## Le panneau « Ton but », toujours visible en haut à droite pendant le chapitre.
const GOAL_TITLE := "Ton but"
## La rangée de pictos sous la barre d'état : les fady que le joueur connaît.
const FADY_ROW_TITLE := "Fady connus"
## Les grands adversaires : leur nom sur la plaque de leur barre, en bas de l'écran.
const BOSS_NAMES := {
	"lalomena": "Le lalomena",
	"songomby": "Le songomby",
}
const GOAL_MAIN := "Nommer les %d fady de la forêt devant l'Arbre des razana."
const GOAL_NOTEBOOK := "Carnet : %d indices · %d soupçons · %d fady connus"
const GOAL_NEXT := "▸ %s"
## Quand la quête principale du chapitre est accomplie.
const GOAL_CHAPTER_DONE := "Le chapitre est terminé. Aide ta famille (L : journal), ou continue d'explorer."

## Le journal des quêtes (touche L, ou le menu pause).
const JOURNAL_TITLE := "Journal"
const JOURNAL_MAIN := "L'histoire"
const JOURNAL_FAMILY := "La famille"
const JOURNAL_VILLAGE := "Le village"
const JOURNAL_EMPTY := "Rien pour l'instant. Parle à ta famille, au village."
const JOURNAL_EMPTY_VILLAGE := "Rien pour l'instant. Parle aux habitants du village."
const JOURNAL_FROM := "Confiée par %s"
const JOURNAL_DONE := "Accomplie"
const JOURNAL_CLOSE := "Fermer"
## Les messages quand une quête commence, avance, ou est accomplie.
const QUEST_STARTED := "Nouvelle quête : « %s ». (L : journal)"
const QUEST_STEP := "« %s » : %s"
const QUEST_DONE := "Quête accomplie : « %s »."
const QUEST_REWARD := "Tu reçois %s."
## La prochaine étape conseillée (voir Guidance).
const NEXT_STEPS := {
	Guidance.Step.EXPLORE: "Parle aux habitants et observe les lieux : approche-toi et appuie sur E.",
	Guidance.Step.WRITE_DOWN: "Ouvre ton carnet (Tab) et note ce que tu soupçonnes.",
	Guidance.Step.CONSULT: "Vérifie tes soupçons chez l'ombiasy : sa case est à l'écart, passé le pont, à l'orée de la forêt. Son sikidy dit ce qui est fady.",
	Guidance.Step.KEEP_LOOKING: "Cherche d'autres indices : la forêt, la rivière, le bois sacré…",
	Guidance.Step.GO_TO_TREE: "Tu as assez de pistes : va nommer les fady à l'Arbre des razana, dans la forêt."
}

## Le Conteur : la voix qui raconte, en bas de l'écran, entre deux bandes de cinéma. Il parle
## du héros à la troisième personne, et parfois au joueur lui-même (« Retenez bien ceci »).
const CONTEUR_NAME := "Le Conteur"
const CONTEUR_NEXT := "Espace ▸"
const CONTEUR_SKIP := "Échap : passer"
## Le début du chapitre, la première fois. {fady} : le nombre de fady, {breath} : de souffles.
const TALE_CHAPTER_START: Array[String] = [
	"Il était revenu au village de son enfance pour enterrer son grand-père. Au lendemain des funérailles, on ne parlait que d'une chose.",
	"Des fady avaient été brisés dans la forêt de l'Est. Depuis, le malheur rôdait. Et personne ne lui dirait lesquels : ici, un fady ne s'explique pas. Il se devine.",
	"Les règles étaient au nombre de trois.",
	"Un : retrouver les {fady} fady cachés de la forêt de l'Est.",
	"Deux : les nommer devant l'Arbre des razana, quand il serait prêt. Pas avant.",
	"Trois : ne pas les briser par ignorance. Chaque erreur coûte un souffle ; il en avait {breath}, et à bout de souffle, on tombe.",
	"Pour cela, il avait des yeux et des oreilles (E), un carnet (Tab)… et l'ombiasy, qui vit à l'écart du village et lit les réponses dans les graines.",
]
## Le même chapitre, quand on y revient (Continuer) : plus court, le joueur connaît les règles.
const TALE_CHAPTER_RESUME: Array[String] = [
	"Il reprit le chemin de la forêt de l'Est. Les mêmes fady y pesaient toujours.",
	"Mais il n'arrivait pas les mains vides : son carnet se souvenait de tout ce qu'il avait appris.",
	"Un : trouver les {fady} fady. Deux : les nommer devant l'Arbre des razana. Trois : ne pas les briser par ignorance.",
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
	"Quand tu seras prêt, l'Arbre des razana te demandera de nommer les fady de la forêt. Et les razana se souviendront de tes choix.",
]
const STORY_CONTINUE := "Espace : continuer"
const STORY_SKIP := "Échap : passer l'histoire"

## L'aide « Comment jouer ». help_panel.gd la met en page ; dans les textes, des balises
## maison : {key}E{/key} met une touche en valeur, {goal} le but, {seeds} une icône.
const HELP_TITLE := "Comment jouer"
const HELP_GOAL := "{goal}Ton but{/goal} : retrouver les fady cachés de la forêt, puis les nommer devant l'Arbre des razana, quand tu te sens prêt."
const HELP_WIN := "{goal}Le chapitre est terminé{/goal} quand tu as nommé tous ses fady au jugement. S'il en manque, reviens un autre jour : l'Arbre n'écoute qu'une parole par jour."
const HELP_LOSE := "{lose}À bout de souffle{/lose}, tu t'évanouis : tu te réveilles le lendemain chez Bebe Soa, un peu plus pauvre (argent, hasina). Tu ne perds jamais ce que tu as appris."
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
	"breath": "Briser un fady sans le savoir te coûte un souffle, un coup reçu aussi. Sans souffle, tu t'évanouis.",
	"tody": "Chaque fady brisé fait monter le tody : le monde s'assombrit, le sikidy se brouille, et les ancêtres s'en souviennent d'un chapitre à l'autre.",
	"hasina": "Briser un fady rapporte du hasina : échange-le chez l'ombiasy (graines, souffle) ou offre-le au tombeau pour apaiser les ancêtres.",
}
const HELP_KEYS_TITLE := "Touches"
const HELP_KEYS := "{key}ZQSD{/key} ou flèches : se déplacer    {key}E{/key} : agir    {key}F{/key} : siffler    {key}C{/key} : chaussures    {key}Tab{/key} : carnet    {key}L{/key} : journal    {key}H{/key} : aide    {key}Échap{/key} : pause\n{key}J{/key} ou clic gauche : frapper    {key}Espace{/key} : esquiver    {key}K{/key} ou clic droit (maintenu) : parer"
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
	# La famille retrouvée au village (voir Villager). Elle accueille le héros, parle de la
	# veillée, et met sur la piste sans rien dire des fady : « l'ancien sait ».
	&"grandma": {
		"greet": [
			["Tonga soa, zafiko.", "Bienvenue, mon petit-enfant."],
			["Tu as les mains de ton grand-père."],
			["Approche, que je te voie."],
		],
		"wary": [
			["Ry zafiko… Qu'as-tu fait ?", "Ô mon petit-enfant… Qu'as-tu fait ?"],
			["Les razana ne sont pas contents, zafiko."],
		],
		"farewell": [["Veloma, zafiko.", "Au revoir, mon petit-enfant."]],
		"chatter": [
			["Ton grand-père aimait s'asseoir ici, le soir."],
			["Écoute les anciens : eux savent ce qui est fady ici."],
			["Tu es resté si longtemps loin de nous…"],
		],
		"shocked": [
			["Fady izany !", "C'est fady !"],
			["Ry zafiko !", "Ô mon petit-enfant !"],
		],
	},
	&"family": {
		"greet": [
			["Manao ahoana ! Tonga soa !", "Bonjour ! Bienvenue !"],
			["Tu as fait bon voyage ?"],
			["Te voilà enfin. Tu nous as manqué."],
		],
		"wary": [
			["On murmure des choses sur toi…"],
			["Fais attention à ce que tu fais ici."],
		],
		"farewell": [["Veloma !", "Au revoir !"], ["À tout à l'heure."]],
		"chatter": [
			["La veillée sera longue, ce soir."],
			["Il faudra du riz pour tout le monde."],
			["Tu reconnais la maison ? Rien n'a changé."],
			["L'ancien, dans sa maison près des zébus, connaît tous les fady de la forêt. Va l'écouter."],
		],
		"shocked": [
			["Fady izany !", "C'est fady !"],
			["Mitandrema !", "Fais attention !"],
		],
	},
	&"child": {
		"greet": [
			["C'est toi qui viens de loin ?"],
			["Manao ahoana !", "Bonjour !"],
			["Tu as pris l'avion ? C'est vrai ?"],
		],
		"wary": [["Maman dit qu'il ne faut pas jouer avec toi…"]],
		"farewell": [["Veloma !", "Au revoir !"]],
		"chatter": [
			["Tu ne me trouveras pas !"],
			["Bebe Soa raconte des histoires de razana, le soir."],
		],
		"shocked": [
			["Oh ! C'est fady, ça !"],
			["Je vais le dire à Bebe Soa !"],
		],
	},
}

## Les pensées du héros (voir InnerVoice), chacune dite une seule fois par visite du chapitre. Elles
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


## ─── Le prologue ─────────────────────────────────────────────────────────────────────────
## Le retour du héros, tableau après tableau (voir Prologue). Le Conteur raconte au passé,
## à la troisième personne ; les gens parlent dans des bulles ; le héros pense en italique.
## Les mots malgaches ont leur traduction en petit sous la bulle (la « glose »).
## Les répliques malgaches sont à faire relire par quelqu'un qui parle la langue.

const PROLOGUE_TITLE := "Prologue"
const PROLOGUE_NAME := "Le retour"
const PROLOGUE_SKIP := "Passer le prologue"
## « Ton but » dans les tableaux où l'on joue : ce qu'il y a à faire maintenant (un repère
## montre aussi où aller). Court : le panneau est petit, et le Conteur a déjà raconté.
const GOAL_AIRPORT_BAG := "Récupère ta valise sur le tapis à bagages."
const GOAL_AIRPORT_EXIT := "Sors : de l'autre côté des barrières, quelqu'un t'attend."
const GOAL_TANA := "Descends au marché, en bas des escaliers, avec Nenitoa Lalao."
const GOAL_STATION_TICKET := "Achète un billet pour l'Est au guichet."
const GOAL_STATION_BOARD := "Monte dans le taxi-brousse de l'Est : celui qu'on charge."
const GOAL_HALT_REPAIR := "Le chauffeur répare la roue. En attendant : le hotely, les bananes."
const GOAL_HALT_WAIT := "Attends que le chauffeur ait fini."
const GOAL_HALT_BOARD := "Le chauffeur appelle : remonte dans le taxi-brousse."
const GOAL_ARRIVAL := "Salue ta famille : encore %d personnes."
const GOAL_ARRIVAL_ONE := "Salue ta famille : encore une personne."
const GOAL_VIGIL_LISTEN := "Écoute l'Ancien : il va prendre la parole."
const GOAL_VIGIL_REST := "Va te reposer jusqu'à l'aube."

## Ce que raconte le Conteur, tableau par tableau (voir GameText.tale).
const PROLOGUE_TALES := {
	&"call": [
		"Le téléphone vibra au milieu de la nuit. Là-bas, à l'étranger, il pleuvait, comme presque tous les soirs.",
		"Au bout du fil, la voix de sa mère. Très loin, très calme. Trop calme.",
		"« Dadabe est mort. Les funérailles auront lieu au village. Rentre, zanako. »",
		"Il y avait des années qu'il n'était pas rentré. Il fit sa valise avant l'aube, sans bien savoir ce qu'il y mettait.",
	],
	&"plane": [
		"Onze heures de vol. Le chariot passait et repassait dans l'allée ; quelque part derrière, un bébé pleurait.",
		"À côté de lui, un vieil homme rentrait au pays après quarante ans d'absence. Il n'avait pas fermé l'œil de la nuit.",
		"« Tu verras, lui dit le vieil homme. On croit avoir oublié. Et puis la terre rouge te rappelle qui tu es. »",
		"Par le hublot, l'île apparut enfin : des collines rouges, des rizières en escalier, la lumière du matin.",
	],
	&"airport": [
		"Ivato, l'aéroport d'Antananarivo. L'air sentait la terre chaude et le kérosène.",
		"Il fallait récupérer sa valise sur le tapis, puis sortir : de l'autre côté des barrières, quelqu'un l'attendait.",
	],
	&"airport_end": [
		"Nenitoa Lalao, la sœur de sa mère, l'emmena chez elle, en ville. Le village était encore loin, à l'Est.",
	],
	&"tana": [
		"Antananarivo, la ville aux mille collines. Les taxis-be crachaient leur fumée, les marchands criaient, tout le monde semblait pressé.",
		"Nenitoa Lalao voulait passer au marché, en bas des escaliers, avant de rentrer.",
	],
	&"tana_evening": [
		"Le soir, chez Nenitoa Lalao, on mangea du riz et des brèdes, et l'on parla de Dadabe jusque tard.",
		"Il dormit mal. Le lendemain, à l'aube, il faudrait prendre le taxi-brousse pour l'Est.",
	],
	&"bus_station": [
		"À l'aube, la gare routière était déjà pleine. Des dizaines de taxis-brousse attendaient, le toit chargé de sacs, de valises et de cages à poules.",
		"Il fallait acheter un billet au guichet d'une coopérative, puis trouver le bon taxi-brousse : celui de l'Est.",
	],
	&"bus_station_end": [
		"Puis il fallut attendre qu'il soit plein. Ici, un taxi-brousse ne part pas à l'heure : il part quand il est plein.",
		"Enfin, le moteur toussa, et l'on prit la route de l'Est.",
	],
	&"map_departure": [
		"La RN2, la route de l'Est : d'Antananarivo jusqu'à la mer, à Toamasina.",
	],
	&"map_highlands": [
		"Les Hautes Terres défilaient derrière la vitre.",
	],
	&"ride_highlands": [
		"Des rizières en terrasses, des maisons de brique à étage, des collines rongées de lavaka rouges.",
		"Coincé entre un sac de riz et une cage à poules, il regardait défiler le pays de son enfance.",
		"Un passager chantait à mi-voix. Personne ne se plaignait : sur la RN2, on a le temps.",
	],
	&"halt": [
		"Un pneu creva un peu après Moramanga. Le chauffeur sortit la roue de secours sans un mot : ça arrivait souvent.",
		"Le temps de réparer, les passagers se dégourdirent les jambes. Au bord de la route, il y avait un hotely et des étals de fruits.",
	],
	&"map_east": [
		"On reprit la route. La forêt de l'Est n'était plus très loin.",
	],
	&"map_village": [
		"Après les Hautes Terres, la forêt de l'Est : plus verte, plus humide, plus dense.",
	],
	&"ride_east": [
		"Les ravinala ouvraient leurs grands éventails au bord de la route. Des cases sur pilotis, des pirogues sur les canaux.",
		"Puis le chauffeur s'arrêta sans prévenir. « C'est ici. » Le village était au bout du sentier, à un kilomètre à pied.",
	],
	&"arrival": [
		"Le dernier kilomètre, il le fit à pied, sa valise à la main. Au bout du sentier, la cour de la maison familiale était pleine de monde.",
		"Toute la famille était là pour les funérailles. Il fallait saluer chacun : ici, on ne passe pas devant un parent sans le saluer.",
	],
	&"arrival_end": [
		"Le soir tomba sur la cour. On étendit les nattes, on alluma les lampes : la veillée commençait.",
	],
	&"vigil": [
		"Toute la nuit, on veilla Dadabe. Les femmes chantaient des cantiques, les hommes servaient le café, les enfants s'endormaient sur les nattes.",
		"Les voisins arrivaient l'un après l'autre, et glissaient une enveloppe à la famille : dans le deuil, on s'entraide.",
		"Au milieu de la cour, l'Ancien allait prendre la parole.",
	],
	&"vigil_end": [
		"À l'aube, le cortège partit vers le tombeau, sur la colline.",
	],
	&"funeral": [
		"Il suivit le cortège au milieu des siens. Les chants montaient vers la colline, et le vent les emportait.",
		"Dadabe rejoignit le tombeau de la famille. Désormais, il était l'un des razana : les ancêtres qui veillent sur les vivants.",
	],
	&"next_day": [
		"Le lendemain, le village se réveilla dans un silence étrange.",
		"Dans les rizières, le riz était couché, comme piétiné. La digue avait cédé pendant la nuit. Un zébu refusait de se lever.",
		"« Des fady ont été brisés », murmuraient les anciens. On fit venir l'ombiasy.",
		"Et lui, revenu de si loin pour quelques jours, comprit qu'il ne repartirait pas tout de suite.",
	],
}

## Les lieux, en bas de l'écran à l'arrivée.
const PLACE_AIRPORT := "Aéroport d'Ivato"
const PLACE_AIRPORT_SUB := "Antananarivo"
const PLACE_TANA := "Antananarivo"
const PLACE_TANA_SUB := "Le marché, en bas des escaliers"
const PLACE_BUS_STATION := "La gare routière"
const PLACE_BUS_STATION_SUB := "À l'aube"
const PLACE_ROAD := "La RN2"
const PLACE_ROAD_SUB := "Quelque part après Moramanga"
const PLACE_VILLAGE := "Le village"
const PLACE_VILLAGE_SUB := "Région Atsinanana"
const PLACE_VIGIL := "La veillée"
const PLACE_VIGIL_SUB := "La nuit des funérailles"

## Ivato.
const AIRPORT_BAG_PROMPT := "E : Prendre ta valise"
const AIRPORT_BAG_TAKEN := "Tu as ta valise."
const AIRPORT_BAG_THOUGHT := "La voilà. Cabossée, mais entière."
const AIRPORT_EXCHANGE_PROMPT := "E : Changer de l'argent"
const AIRPORT_EXCHANGE_DONE := "Tu as changé de l'argent : des ariary."
const AIRPORT_EXCHANGE_THOUGHT := "Des ariary… J'avais oublié la couleur des billets."
const AIRPORT_NO_BAG_THOUGHT := "Ma valise ! Je ne pars pas sans elle."
const AIRPORT_EXIT := "Sortie ▸"
## Les retrouvailles à la sortie (une réplique : qui parle, son expression, ce qu'il dit, sa
## traduction s'il parle malgache, ce qu'il fait).
const AIRPORT_TALK: Array[Dictionary] = [
	{"who": "aunt_lalao", "mood": &"joy", "say": "« Tonga soa, zanako ! »", "gloss": "Bienvenue, mon enfant !",
		"do": "Elle te serre à t'étouffer, puis te tient à bout de bras pour mieux te regarder."},
	{"who": "aunt_lalao", "mood": &"surprise", "say": "« Tu as maigri ! Là-bas, on ne te nourrit pas ? »"},
]
## Ce que le héros peut lui répondre, et ce qu'elle dit alors.
const AIRPORT_ANSWERS: Array[Dictionary] = [
	{"text": "« Tu m'as manqué, Nenitoa. »",
		"reply": {"who": "aunt_lalao", "mood": &"joy", "say": "« Flatteur ! Allez, on rentre. Ce soir, tu manges chez moi. »"}},
	{"text": "« On mange bien, là-bas… »",
		"reply": {"who": "aunt_lalao", "mood": &"embarrassment", "say": "« Ça se voit ! Ce soir, tu manges chez moi, et deux fois. »"}},
]
const AIRPORT_TOKY_TALK: Array[Dictionary] = [
	{"who": "cousin_toky", "mood": &"joy", "say": "« Salut, cousin. Dadabe parlait de toi tout le temps. »",
		"do": "Il prend ta valise sans te demander ton avis."},
]
## Si le héros n'a pas changé d'argent, Toky lui en avance.
const AIRPORT_TOKY_ADVANCE: Dictionary = {"who": "cousin_toky", "mood": &"surprise",
	"say": "« Tu n'as pas changé d'argent ? Tiens, je t'avance de quoi payer le taxi-brousse. »",
	"do": "Il glisse quelques billets dans ta poche."}
const AIRPORT_HERO_THOUGHT := "Nenitoa Lalao n'a pas changé. Toky, lui, est devenu un homme."

## Antananarivo.
const TANA_EXIT := "Le marché ▾"
const TANA_LALAO_STREET := "Reste près de moi. Et regarde les voitures !"
const TANA_MARKET_TALK: Array[Dictionary] = [
	{"who": "aunt_lalao", "mood": &"joy", "say": "« Des mofo gasy pour ce soir, et des bananes. »",
		"gloss": "mofo gasy : des galettes de riz", "do": "Elle marchande en riant avec la vendeuse."},
	{"who": "aunt_lalao", "mood": &"neutral", "say": "« Demain, Toky te mène à la gare. On ne rentre jamais au village les mains vides. »"},
]

## La gare routière.
const STATION_TICKET_PROMPT := "E : Acheter un billet pour l'Est"
const STATION_TICKET_DONE := "Tu as ton billet : taxi-brousse pour l'Est."
const STATION_TICKET_THOUGHT := "Une place au fond, entre deux inconnus. Comme avant."
const STATION_BOARD_PROMPT := "E : Monter dans le taxi-brousse"
const STATION_NO_TICKET_THOUGHT := "Il me faut d'abord un billet, au guichet."
const STATION_BARKERS: Array[Array] = [
	["Toamasina ! Toamasina !", ""],
	["Moramanga ! Mbola misy toerana !", "Moramanga ! Il reste des places !"],
	["Antsirabe ! Antsirabe !", ""],
]
const STATION_LOADER := "Les bagages, sur le toit !"

## La halte au bord de la route.
const HALT_HOTELY_PROMPT := "E : Manger au hotely"
const HALT_HOTELY_THOUGHT := "Du riz, un laoka, un verre de ranon'ampango… Le goût de l'enfance."
const HALT_FRUIT_PROMPT := "E : Acheter des bananes"
const HALT_FRUIT_DONE := "Tu as acheté des bananes pour la famille."
const HALT_DRIVER_CALL: Array[Array] = [["Andao !", "On y va !"], ["On repart, tout le monde !", ""]]
const HALT_BOARD_PROMPT := "E : Remonter dans le taxi-brousse"
const HALT_NOT_READY_THOUGHT := "Le chauffeur n'a pas fini. J'ai encore le temps."

## L'arrivée au village : les retrouvailles. Pour chacun : ce qu'il dit (des répliques, comme
## AIRPORT_TALK), ce que le héros peut répondre, et ce qu'il pense ensuite.
const GREET_PROMPT := "E : Saluer"
const REUNIONS := {
	&"grandma": {
		"lines": [
			{"who": "grandma_soa", "mood": &"joy", "say": "« Tonga soa, zafiko. »", "gloss": "Bienvenue, mon petit-enfant.",
				"do": "Elle prend ton visage dans ses mains et ne dit plus rien pendant un long moment. Puis : « Tu as les yeux de ton Dadabe. »"},
		],
		"answers": [
			{"text": "La serrer dans tes bras", "reply": {"who": "grandma_soa", "mood": &"joy", "say": "« Te voilà enfin… »",
				"do": "Elle est toute petite contre toi. Ses mains sentent la fumée du feu de bois."}},
			{"text": "Baisser les yeux", "reply": {"who": "grandma_soa", "mood": &"sadness",
				"say": "« Ne baisse pas les yeux, zafiko. Tu es rentré : c'est ce qu'il voulait. »"}},
		],
		"thought": "Je n'aurais pas dû attendre si longtemps pour revenir.",
	},
	&"mother": {
		"lines": [
			{"who": "mother", "mood": &"sadness", "say": "« Tu es là. C'est tout ce qui compte. »", "do": "Elle s'essuie les yeux du coin de son lamba."},
		],
		"answers": [
			{"text": "Lui prendre la main", "reply": {"who": "mother", "mood": &"joy", "say": "« Tu as mangé ? Il reste du riz dans la marmite. »",
				"do": "Elle sourit, pour la première fois de la journée."}},
			{"text": "Lui demander pardon", "reply": {"who": "mother", "mood": &"sadness", "say": "« Pardon de quoi ? Tu es mon enfant. »",
				"do": "Elle te serre la main, très fort."}},
		],
		"thought": "Maman. Elle a vieilli d'un coup.",
	},
	&"brother": {
		"lines": [
			{"who": "brother_mamy", "mood": &"neutral", "say": "« Tu es venu, alors. »", "do": "Il te serre la main sans te regarder."},
		],
		"answers": [
			{"text": "« Je suis là, maintenant. »", "reply": {"who": "brother_mamy", "mood": &"anger", "say": "« Maintenant. Quand tout est fini. »",
				"do": "Il retourne s'asseoir sur le banc."}},
			{"text": "Ne rien dire", "reply": {"who": "brother_mamy", "mood": &"embarrassment",
				"say": "« … Bon. Il y a du travail demain. Tu aideras. »"}},
		],
		"thought": "Mamy ne m'a jamais pardonné d'être parti.",
	},
	&"aunt": {
		"lines": [
			{"who": "aunt_voahangy", "mood": &"sadness", "say": "« Ry zanako ! »", "gloss": "Oh, mon enfant !",
				"do": "Elle te serre dans ses bras et pleure sans retenue."},
			{"who": "aunt_voahangy", "mood": &"sadness", "say": "« Si seulement tu étais arrivé avant… Il t'a demandé, à la fin. »"},
		],
		"answers": [
			{"text": "« Qu'est-ce qu'il a dit ? »", "reply": {"who": "aunt_voahangy", "mood": &"neutral",
				"say": "« Que tu reviendrais. Il en était sûr. »", "do": "Elle sèche ses larmes et te tapote la joue."}},
			{"text": "La consoler", "reply": {"who": "aunt_voahangy", "mood": &"joy",
				"say": "« C'est toi qu'on devrait consoler, et c'est moi qui pleure ! »", "do": "Elle rit à travers ses larmes."}},
		],
		"thought": "Il m'a demandé, à la fin.",
	},
	&"sister": {
		"lines": [
			{"who": "sister_nirina", "mood": &"joy", "say": "« Kanto, dis bonjour à ton oncle ! »", "do": "La petite Ony dort contre elle, dans son lamba."},
			{"who": "niece_kanto", "mood": &"embarrassment", "say": "« … Bonjour. »", "do": "Elle se cache derrière sa mère, puis te regarde entre ses doigts."},
		],
		"answers": [
			{"text": "Faire coucou à Kanto", "reply": {"who": "niece_kanto", "mood": &"joy", "say": "« Coucou ! »",
				"do": "Elle éclate de rire et se cache de nouveau."}},
			{"text": "Regarder Ony dormir", "reply": {"who": "sister_nirina", "mood": &"joy",
				"say": "« Elle s'appelle Ony. Elle est née à la saison des pluies. Tu n'étais pas là. »"}},
		],
		"thought": "Nirina a deux filles. Et je ne les avais jamais vues.",
	},
	&"uncle": {
		"lines": [
			{"who": "uncle_haja", "mood": &"neutral", "say": "« Bienvenue. Ici, la maison a ses règles, et la forêt aussi. »",
				"do": "Il pose la main sur ton épaule, gravement."},
			{"who": "uncle_haja", "mood": &"neutral", "say": "« Ouvre les yeux, et ne fais rien sans demander. »"},
		],
		"answers": [
			{"text": "« Quelles règles ? »", "reply": {"who": "uncle_haja", "mood": &"surprise",
				"say": "« Tu as oublié ? Les anciens te les diront. Écoute-les, surtout l'Ancien. »"}},
			{"text": "Hocher la tête", "reply": {"who": "uncle_haja", "mood": &"joy", "say": "« Bien. Tu as gardé le respect, au moins. »"}},
		],
		"thought": "Les règles… Je les ai toutes oubliées.",
	},
	&"cousins": {
		"lines": [
			{"who": "nephew_tsiry", "mood": &"surprise", "say": "« Tu nous as rapporté quoi, de là-bas ? »"},
			{"who": "cousin_fara", "mood": &"anger", "say": "« Tsiry ! On ne demande pas ça ! »", "do": "Elle lui tire l'oreille, mais elle rit."},
		],
		"answers": [
			{"text": "Promettre un cadeau", "reply": {"who": "nephew_tsiry", "mood": &"joy", "say": "« Promis ? Promis promis ? »"}},
			{"text": "Rire avec eux", "reply": {"who": "cousin_fara", "mood": &"joy", "say": "« Tu n'as pas changé, toi. »"}},
		],
		"thought": "Ils ont grandi sans moi.",
		"gift": "Il leur tendit les bananes de la route. Les enfants éclatèrent de rire.",
	},
	&"neighbour": {
		"lines": [
			{"who": "neighbour", "mood": &"neutral", "say": "« Ton Dadabe… À ton âge, il a traversé la rivière en crue pour aller chercher le médecin. »"},
			{"who": "neighbour", "mood": &"neutral", "say": "« Tout le village s'en souvient. »"},
		],
		"answers": [],
		"thought": "Je ne connaissais pas cette histoire.",
	},
}
## La veillée.
const VIGIL_KABARY_PROMPT := "E : Écouter l'Ancien"
const VIGIL_KABARY: Array[Dictionary] = [
	{"who": "great_uncle", "mood": &"sadness", "say": "« Dadabe nous a quittés. Mais il ne nous quitte pas : il rejoint les razana, et les razana veillent sur nous. »",
		"do": "Tout le monde se tait. Même les enfants."},
	{"who": "great_uncle", "mood": &"neutral", "say": "« Respectez ce qu'ils nous ont laissé. Ce qui est fady reste fady, même quand on ne sait plus pourquoi. »"},
]
const VIGIL_COFFEE_PROMPT := "E : Boire un café"
const VIGIL_COFFEE_THOUGHT := "Du café noir, très sucré. Personne ne dormira cette nuit."
const VIGIL_SONG := "Les cantiques montent dans la nuit."
const VIGIL_REST := "Se reposer jusqu'à l'aube ▸"
const VIGIL_NOT_YET_THOUGHT := "Pas avant d'avoir écouté l'Ancien."

## Les gens à qui l'on parle : le nom affiché sur la plaque, sous leur visage.
const PEOPLE := {
	"grandpa_ranaivo_photo": "Dadabe Ranaivo",
	"grandma_soa": "Bebe Soa",
	"great_uncle": "L'Ancien",
	"uncle_haja": "Dadatoa Haja",
	"father": "Ton père",
	"mother": "Maman",
	"aunt_voahangy": "Nenitoa Voahangy",
	"aunt_lalao": "Nenitoa Lalao",
	"brother_mamy": "Mamy",
	"sister_nirina": "Nirina",
	"hero_m": "Toi",
	"cousin_fara": "Fara",
	"cousin_toky": "Toky",
	"niece_kanto": "Kanto",
	"nephew_tsiry": "Tsiry",
	"baby_ony": "Ony",
	"neighbour": "Le voisin",
	"ombiasy": "L'ombiasy",
	# Les habitants du village et les hommes de l'acheteur (lot 9).
	"rabe": "Ingahy Rabe",
	"bezaka": "Ingahy Bezaka",
	"hanta": "Ramatoa Hanta",
	"fanja": "Ramatoa Fanja",
	"kiady": "Kiady",
	"miantra": "Miantra",
	"buyer": "Andriamatoa Rakotobe",
	"henchman": "L'homme de main",
	"zebu_thief": "Le voleur de zébus",
}

## L'écran « La famille » (lot 7) : l'arbre se remplit à mesure qu'on retrouve chacun.
const PAUSE_FAMILY := "La famille"
const FAMILY_TITLE := "La famille"
const FAMILY_COUNT := "%d / %d retrouvés"
const FAMILY_UNKNOWN := "?"
const FAMILY_NOTE := "Pointillés : lien supposé, à confirmer."
const FAMILY_FOUND := "Dans l'arbre de la famille : %s"
const FAMILY_CLOSE := "Revenir"

## Au village, pendant le chapitre : parler avec la famille (E). Chacun a plusieurs choses à
## dire, une à chaque fois qu'on lui parle (et ça recommence) ; certaines rappellent le but.
const TALK_PROMPT := "E : Parler"
const FAMILY_TALK := {
	"grandma_soa": [
		[{"who": "grandma_soa", "mood": &"neutral", "say": "« L'Ancien, en bas près des zébus, connaît tous les fady de la forêt. Va l'écouter, zafiko. »"}],
		[{"who": "grandma_soa", "mood": &"joy", "say": "« Ton Dadabe disait : la forêt ne punit pas, elle se souvient. »",
			"do": "Elle sourit en regardant vers les arbres."}],
	],
	"mother": [
		[{"who": "mother", "mood": &"neutral", "say": "« Ne va pas dans la forêt sans savoir ce qui y est fady. Demande d'abord. »"}],
		[{"who": "mother", "mood": &"joy", "say": "« Tu restes quelques jours, au moins ? »"}],
	],
	"aunt_voahangy": [
		[{"who": "aunt_voahangy", "mood": &"neutral", "say": "« L'ombiasy lit dans les graines. Il vit à l'écart, passé le pont, à l'orée de la forêt. Si tu doutes d'un geste, va le voir avant de le faire. »"}],
		[{"who": "aunt_voahangy", "mood": &"joy", "say": "« Tu as l'air fatigué. Assieds-toi un peu avec nous. »"}],
	],
	"sister_nirina": [
		[{"who": "sister_nirina", "mood": &"neutral", "say": "« Note tout ce que tu entends dans ton carnet. Les anciens ne répètent jamais deux fois. »",
			"do": "Ony gazouille dans son lamba."}],
		[{"who": "sister_nirina", "mood": &"joy", "say": "« Kanto ne parle plus que de toi depuis hier. »"}],
	],
	"brother_mamy": [
		[{"who": "brother_mamy", "mood": &"neutral", "say": "« Les fady, on les nomme devant l'Arbre des razana. Et on ne se trompe pas devant les ancêtres. »"}],
		[{"who": "brother_mamy", "mood": &"anger", "say": "« Si tu brises un fady, c'est toute la famille qui paie. Fais attention. »"}],
	],
	"uncle_haja": [
		[{"who": "uncle_haja", "mood": &"neutral", "say": "« Chaque fady brisé fait monter le tody. Et le tody, les ancêtres s'en souviennent. »"}],
		[{"who": "uncle_haja", "mood": &"neutral", "say": "« Ouvre les yeux. La forêt laisse des indices à qui sait regarder. »"}],
	],
	"cousin_toky": [
		[{"who": "cousin_toky", "mood": &"joy", "say": "« Ici, pas de réseau. Même mon téléphone respecte les fady. »", "do": "Il agite son téléphone vers le ciel."}],
		[{"who": "cousin_toky", "mood": &"neutral", "say": "« Les vieux disent que la rivière a ses règles, elle aussi. Je n'y mets plus les pieds sans demander. »"}],
	],
	"niece_kanto": [
		[{"who": "niece_kanto", "mood": &"joy", "say": "« Tu joues avec nous ? »", "do": "Elle te fait coucou, puis s'enfuit en riant."}],
	],
	"nephew_tsiry": [
		[{"who": "nephew_tsiry", "mood": &"embarrassment", "say": "« … »", "do": "Il se cache derrière le grenier, puis te regarde en souriant."}],
	],
	"aunt_lalao": [
		[{"who": "aunt_lalao", "mood": &"joy", "say": "« Les mofo gasy sont encore tièdes. Pour toi, c'est gratuit. Pour ton frère, c'est le double ! »",
			"do": "Elle rit en couvrant son panier d'un torchon."}],
		[{"who": "aunt_lalao", "mood": &"neutral", "say": "« À Tana, on oublie le goût des bananes d'ici. J'en remonterai plein le taxi-brousse. »"}],
		[{"who": "aunt_lalao", "mood": &"anger", "say": "« Cet homme de la ville qui achète des terres... S'il vient ici, ne signe rien. Et ne laisse personne signer. »"}],
		[{"who": "aunt_lalao", "mood": &"joy", "say": "« Miantra demande souvent de tes nouvelles, tu sais... Enfin, je dis ça, je ne dis rien. »",
			"do": "Elle te regarde du coin de l'œil, très contente d'elle."}],
	],
}

## Les habitants du village (lot 9) : on leur parle comme à la famille, mais ils n'entrent pas
## dans l'arbre. Ce qu'ils disent les jours ordinaires ; leurs quêtes passent d'abord (et celui
## qui en a confié une la rappelle tant qu'elle n'est pas finie : voir QuestStep.reminder).
const VILLAGE_TALK := {
	"rabe": [
		[{"who": "rabe", "mood": &"joy", "say": "« Le jeune zébu ne me quitte plus d'un pas. Il a eu peur, celui-là. »"}],
		[{"who": "rabe", "mood": &"neutral", "say": "« Un zébu, c'est la richesse d'une famille. Et sa mémoire : on en offre aux razana, aux grands jours. »"}],
	],
	"bezaka": [
		[{"who": "bezaka", "mood": &"joy", "say": "« La pierre est revenue à sa place. Hanta et moi, on l'a portée ensemble, comme nos pères. »"}],
		[{"who": "bezaka", "mood": &"neutral", "say": "« Le riz demande de l'eau, de la patience, et de bons voisins. »",
			"do": "Il essuie ses mains pleines de boue sur son short."}],
	],
	"hanta": [
		[{"who": "hanta", "mood": &"neutral", "say": "« Le soir, toute la rizière chante. Les grenouilles, tu les entends ? »"}],
		[{"who": "hanta", "mood": &"sadness", "say": "« Ma mère disait : le riz ne pousse pas sous la colère. »"}],
	],
	"fanja": [
		[{"who": "fanja", "mood": &"joy", "say": "« Kiady s'est assis tout seul ce matin, et il a réclamé du riz. Bon signe ! »"}],
		[{"who": "fanja", "mood": &"neutral", "say": "« Dans ce village, personne n'élève un enfant seul. Les voisins, les grands-mères... et maintenant toi. »"}],
	],
	# Miantra Vahantrasoa, l'amie d'enfance du héros (étape 5).
	"miantra": [
		[{"who": "miantra", "mood": &"joy", "say": "« Une barre de réseau, parfois deux. Ici, à côté de l'épicerie, c'est le meilleur bureau du village. »",
			"do": "Elle lève son téléphone vers le ciel, l'air de défier quelqu'un."}],
		[{"who": "miantra", "mood": &"neutral", "say": "« Mes clients sont à Tana, à Paris, à Montréal. Moi, je suis ici. Je n'ai jamais eu envie de partir. »"}],
		[{"who": "miantra", "mood": &"embarrassment", "say": "« Tu te souviens du grand manguier ? Tu restais à la deuxième branche, et moi je te lançais les mangues. »",
			"do": "Elle rit, puis regarde son écran un peu trop longtemps."}],
	],
}

## L'argent (en ariary). Les billets et les pièces du lot 7 sont stylisés : aucun vrai billet.
const WALLET_TITLE := "Porte-monnaie"
const WALLET_CAPTION := "De quoi payer le voyage et manger en route."
const MONEY_GAINED := "+ %s"
const MONEY_SPENT := "− %s"
const NOT_ENOUGH_MONEY_THOUGHT := "Je n'ai pas assez d'argent."

## Le billet de taxi-brousse (lot 7). Le nom de la coopérative est inventé (à vérifier qu'aucune
## vraie coopérative ne le porte).
const TICKET_COMPANY := "Koperativa Lalana Mena"
const TICKET_ROWS: Array[Array] = [
	["Départ", "Antananarivo · 5 h 30"],
	["Arrivée", "Brickaville (descente au village)"],
	["Place", "7 · au fond, côté fenêtre"],
	["Toit", "1 valise"],
]

## La carte « arrivée dans une région » (lot 7).
const REGION_PROVINCE := "Province de %s"
const REGION_FADY := "Fady connus"
const REGION_NO_FADY := "Aucun fady connu ici pour l'instant."


## Une somme en ariary, avec l'espace des milliers : « 37 500 Ar ».
static func ariary(amount: int) -> String:
	var digits := str(absi(amount))
	var grouped := ""
	while digits.length() > 3:
		# Une espace insécable : « 37 500 Ar » ne se coupe jamais en fin de ligne.
		grouped = String.chr(0xA0) + digits.right(3) + grouped
		digits = digits.left(digits.length() - 3)
	return ("-" if amount < 0 else "") + digits + grouped + " Ar"


## Le réveil chez Bebe Soa, et ce que le héros a perdu en s'évanouissant (s'il a perdu
## quelque chose) : « … Dans ta chute, tu as perdu 2 000 Ar et 2 hasina. »
## Le but d'une étape de quête, prêt à afficher : « {fady} » devient le nombre de fady du
## chapitre, et une condition qui se compte montre où l'on en est : « … (1/3) ».
static func quest_goal(goal: String, progress: Vector2i, fady_count: int) -> String:
	var text := goal.format({"fady": fady_count})
	if progress.y > 0:
		text += " (%d/%d)" % [progress.x, progress.y]
	return text


## Ce que rapporte une quête : « 5 000 Ar et 1 hasina ». Vide si elle ne rapporte rien
## d'argent ni de hasina (les parents retrouvés ont leur propre message).
static func quest_reward(money: int, hasina: int) -> String:
	var parts: Array[String] = []
	if money > 0:
		parts.append(ariary(money))
	if hasina > 0:
		parts.append("%d hasina" % hasina)
	if parts.is_empty():
		return ""
	return QUEST_REWARD % " et ".join(parts)


static func woke_up(money: int, hasina: int) -> String:
	var lost: Array[String] = []
	if money > 0:
		lost.append(ariary(money))
	if hasina > 0:
		lost.append("%d hasina" % hasina)
	if lost.is_empty():
		return WOKE_UP
	return WOKE_UP + " " + WOKE_UP_LOSS % " et ".join(lost)


## Le nom affiché d'une personne (PEOPLE), ou la clé elle-même si on ne la connaît pas.
static func person(key: String) -> String:
	return str(PEOPLE.get(key, key))


## Les lignes d'un récit du Conteur (PROLOGUE_TALES), ou aucune si la clé n'existe pas.
static func tale(key: StringName) -> Array[String]:
	var lines: Array[String] = []
	for line: Variant in PROLOGUE_TALES.get(key, []):
		lines.append(str(line))
	return lines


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
