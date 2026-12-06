# Prompts pour Claude Design : récupérer le lot 8a, puis le lot 10 (paysages vivants)

Deux prompts à envoyer, dans cet ordre :

1. **Le prompt A**, dans la conversation du lot 8, pour récupérer le lot 8a. Il est livré mais
   n'est pas dans `Design/`.
2. **Le prompt B (lot 10)**, dans une nouvelle conversation. Il demande de rendre beaux les paysages
   du chapitre 1 et les mouvements du héros.

Le lot 9 (`docs/prompt_lot9_intrigue.md`) ne dépend plus du lot 10 : les entrées des lieux sont
passées du lot 9 au lot 10. On peut donc lancer le lot 9 en même temps, dans une autre conversation.

**Pièces jointes du lot 10 :**
- le lot 1 (bible, palette_28), le lot 3 (animations du héros), le lot 4 (foules), le lot 5 (lieux) et
  le lot 8b (adversaires et lieux de combat) ;
- les captures du jeu actuel, sans interface, dans `Design/captures_pour_lot10/` (9 images : la carte
  entière de jour et de nuit, le village, la rizière, la forêt, le bois sacré, le village la nuit, et
  les deux lieux de combat).

**Une limite à connaître.** Claude Design dessine en écrivant des programmes : le LISEZMOI du lot 5
cite `build_lot5.py`. C'est pour cela que tout paraît « fait vite » :
- des aplats ;
- des rectangles aux bords droits ;
- du bruit pixel par pixel au lieu de vraies textures.

Le prompt B lui donne des règles de beauté précises et vérifiables, et une liste de contrôle à passer
avant de livrer. C'est la meilleure façon d'obtenir mieux de lui. Si le résultat reste trop raide, la
suite logique serait un artiste pixel pour quelques pièces maîtresses, mais on n'en est pas là.

---

## Prompt A : récupérer le lot 8a

```text
Le lot 8 (combat) a été livré en deux parties. J'ai bien téléchargé le lot 8b (les adversaires, les lieux de combat, les offrandes), mais pas le lot 8a.

Peux-tu me redonner le lot 8a complet, en un seul dossier à télécharger nommé FADY_lot8a :
- les animations de combat du héros pour les 4 tenues (hero_m_abroad, hero_m_local, hero_f_abroad, hero_f_local) ;
- les effets (coups, hasina, apaisement « appease », fady brisé, sikidy) ;
- l'interface de combat ;
- les fiches JSON, les SVG sources et le LISEZMOI.

Ne redessine rien : je veux la version déjà livrée, celle à laquelle le LISEZMOI du lot 8b renvoie (« comme au lot 8a », « l'effet appease du lot 8a », « comme les attaques du héros »).

À la fin, liste tous les fichiers livrés avec leur taille en pixels, pour que je vérifie qu'il ne manque rien.
```

---

## Prompt B : lot 10, paysages vivants

```text
Tu es directeur artistique sur FADY, un jeu vidéo 2D en pixel art (Godot 4) qui se passe à Madagascar. Tu as déjà livré les lots 1 à 8 ; je joins les lots 1, 3, 4, 5 et 8b, et 9 captures du jeu actuel sans interface (dossier captures_pour_lot10).

Ce lot ne crée pas de nouveau contenu d'histoire. Il rend BEAUX et VIVANTS les paysages du chapitre 1, et plus DOUX les mouvements du héros. Le jeu doit rester du pixel art, mais un pixel art soigné, qu'on a envie de regarder.

## 1. Ce qui ne va pas aujourd'hui (regarde les captures)
- La carte est faite de rectangles posés côte à côte : la cour est un rectangle de terre aux bords droits, le chemin rouge est fait de deux rectangles, la rivière est une bande verticale parfaitement droite, et l'herbe du village passe d'un coup à la forêt.
- Les sols sont soit des aplats, soit un bruit pixel par pixel (la forêt) : rien ne ressemble à de l'herbe, de la terre ou de la mousse.
- Le bois sacré est une tache sombre en forme de polygone.
- Les arbres sont tous à la même échelle, plantés un par un sur un fond vide ; il n'y a pas de sous-bois, pas de lisière, rien qui passe devant le héros.
- Rien n'a d'ombre de contact, rien ne bouge (sauf la rivière, à peine).
- Les lieux de combat (clairière, berge) sont faits de grands disques plats.
- Résultat : tout paraît fait à la hâte. Je veux l'inverse : une image calme, riche, cohérente, qui respire.

## 2. Les règles de beauté (valables pour tout le lot, et pour la suite)
### Lumière
- Un seul soleil, en haut à gauche, pour TOUT le jeu. Les ombres portées partent vers le bas à droite.
- Chaque objet posé au sol a une ombre de contact (1 à 2 pixels sombres là où il touche le sol), et les grands objets (arbres, maisons) une ombre portée douce, en 2 tons au plus.
- Un peu d'occlusion : le sol s'assombrit légèrement au pied des murs, des troncs, des rochers, sous les feuillages.
### Couleur
- Des rampes de 3 à 5 tons par matière, avec un décalage de teinte : les ombres tirent vers le bleu ou le violet, les lumières vers le jaune. Jamais une rampe obtenue en ajoutant seulement du noir ou du blanc.
- Pas de bruit pixel par pixel. Les textures se font par grappes de 2 à 6 pixels (touffes d'herbe, cailloux, feuilles, mottes de terre), réparties en rythmes inégaux.
- Du tramage (dithering) seulement pour les transitions douces, avec parcimonie.
### Formes
- Dans la nature, aucune ligne droite de plus de 6 pixels natifs. Les bords sont irréguliers et organiques (une herbe qui déborde sur la terre, une terre qui grignote l'herbe).
- Des masses, pas des points : les arbres se regroupent en bosquets, les herbes en touffes, les fleurs en taches.
- Trois tailles pour chaque espèce d'arbre, au moins deux variantes par taille.
### Lisibilité
- Le sol est calme (contraste faible, valeurs moyennes) ; les personnages restent ce qui contraste le plus à l'écran.
- Les chemins guident l'œil vers les lieux importants (la case de Bebe Soa, l'Arbre gardien, le bois sacré, la rivière).
- Des zones de repos pour l'œil : tout ne doit pas être couvert de détails.
### Profondeur
- Trois plans : le sol ; le milieu (arbres, maisons, accessoires, triés avec les personnages selon leur pied) ; le premier plan (feuillages et branches qui passent DEVANT le héros, surtout sur les bords de l'image).
### Interdits
- Aucun texte peint sur le sol (le jeu affiche les noms de lieux lui-même).
- Pas d'anticrénelage, pas de demi-pixels, pas de dégradés lisses.

## 3. Lot 10a : la carte du chapitre 1, peinte (à livrer en premier)
### 3.1 La carte entière
La carte jouable mesure 1600 × 1000 pixels affichés, soit 800 × 500 pixels natifs (affichage ×2). Garde son organisation (captures 01 et 02) :
- à l'ouest, le village : la maison de famille, la cour de terre battue, la cuisine dehors, le grenier à riz, le puits, l'épicerie, des nattes, le tombeau sur sa colline (petit, sobre, au loin, comme au lot 5) ;
- au sud du village, le chemin de terre rouge et la rizière ;
- au milieu, la rivière, du nord au sud ;
- à l'est, la forêt de l'Est (forêt humide de la côte Est) ;
- au nord-est de la forêt, le bois sacré et son Arbre gardien.
Tu peux améliorer la composition (une rivière qui serpente, un chemin qui tourne, une cour aux bords naturels, une lisière de forêt), tant que les lieux restent à peu près au même endroit. Livre une carte de leurs positions pour que je replace les personnages et les collisions.

Livrables de la carte :
- le sol peint d'un seul tenant, de jour et de nuit : ch1_map_ground_day.png, ch1_map_ground_night.png (800 × 500 natif, et la version ×2) ;
- chaque élément du plan du milieu en PNG séparé (maisons, arbres, rochers, clôtures, accessoires), avec son ancre (bas, centre) et le rectangle de son pied (pour la collision), comme au lot 5 ;
- les arbres en deux parties : le tronc (au plan du milieu) et le feuillage (séparé, pour que je le fasse onduler au vent et le rende transparent quand le héros passe dessous) ;
- le premier plan : ch1_map_fg.png (feuillages de bordure, branches) ;
- un masque de marche ch1_map_walkable.png (blanc : on marche ; noir : on ne passe pas ; bleu : l'eau) ;
- un fichier ch1_map_layout.json : la position de chaque élément, les zones (rivière, rizière, cour, chemins, bois sacré en polygone), les entrées des lieux de combat ;
- deux aperçus composés, jour et nuit, avec quelques personnages du lot 4 pour vérifier la lisibilité.

### 3.2 L'eau
- La rivière : une texture d'eau sans couture (64 × 64 natif), 8 images en boucle, à faire défiler ; une bordure d'écume et de berge animée (4 images) ; quelques reflets qui scintillent (4 images).
- La rizière : de l'eau qui miroite entre les plants (4 images), et des plants de riz qui bougent au vent (3 images).

### 3.3 Le kit de végétation (forêt humide de l'Est, et village)
Pour chaque plante : 3 tailles, 2 variantes au moins, feuillage séparé quand c'est un arbre :
- forêt : grand arbre à contreforts, ravinala, palmier, bambou, fougère arborescente, bananier, pandanus, lianes, souches, troncs couchés moussus, fougères au sol ;
- village : manguier, haie, clôture de bois, herbes hautes, fleurs sauvages, plantes en pot devant les maisons ;
- partout : touffes d'herbe, cailloux, feuilles mortes, racines (petits éléments 8 × 8 à 16 × 16 natifs, à semer pour casser la répétition).

### 3.4 Le bois sacré
Un sol à part (mousse, racines, feuilles), plus sombre et plus calme, avec des rayons de lumière qui tombent entre les feuillages (un calque à poser en mode additif, 2 à 4 images qui varient lentement). Un lieu respecté : pas d'ossements, pas de crânes, pas de mise en scène de rituel.

### 3.5 Les deux lieux de combat refaits
La clairière du bois sacré et la berge (lot 8b), refaites avec les mêmes règles, au même format que le lot 8b (576 × 324 natif, calques bg, mid, fg ; jour, nuit, monde en colère ; même JSON sites, mêmes clés, mêmes positions des buissons et des points d'apparition). Remplace les grands disques plats par de vrais feuillages, en masses.

### 3.6 Les entrées des lieux de combat (sur la carte)
- L'orée du bois sacré : un sentier qui s'enfonce entre deux grands arbres, un petit autel de pierres à l'entrée (sans tombeau), environ 96 × 96 natif.
- La descente vers la berge : quelques marches de terre et de racines vers la rivière, des roseaux, environ 96 × 64 natif.
- Un repère discret qui pulse doucement (2 à 4 images), 16 × 16, pour signaler un passage.

## 4. Lot 10b : l'atmosphère et la vie (après ma validation du 10a)
### 4.1 Les heures du jour
Aujourd'hui, la nuit est un simple voile bleu posé sur l'image. Je veux de vraies lumières :
- une table de couleurs (LUT 3D en bande 256 × 16 : 16 cases de 16 × 16, sans filtrage) pour chaque moment : aube, jour, heure dorée (fin d'après-midi), crépuscule, nuit, et « monde en colère » ;
- pour chacune, un aperçu de la carte entière passée par la table, pour que je vérifie le rendu.
### 4.2 Les lumières
Des halos à poser en mode additif : fenêtres éclairées, feu de la cuisine dehors (6 images, en boucle), lanternes, reflets de lune sur la rivière, lueur de l'Arbre gardien la nuit (très discrète).
### 4.3 Les calques d'ambiance
- Ombres de nuages : un grand calque doux, sans couture, en grappes de pixels (2 tons), que je fais défiler lentement.
- Brume du matin sur la rizière et la rivière (8 images, à poser entre le milieu et le premier plan).
- Poussière dorée et pollen dans la lumière (petits points animés, 6 images).
### 4.4 La vie
De petites animations qui rendent le monde vivant :
- des oiseaux qui traversent le ciel, avec leur ombre au sol (6 images) ;
- des papillons, des libellules au-dessus de l'eau (4 images) ;
- des feuilles qui tombent (6 images) ;
- la fumée de la cuisine (8 images) ;
- du linge qui flotte sur un fil (4 images) ;
- des herbes hautes qui s'écartent quand on passe (4 images) ;
- des ronds dans l'eau, un poisson qui saute (6 images) ;
- des lucioles la nuit (déjà dans le jeu : propose-m'en une version plus fine si tu peux).

## 5. Lot 10c : des mouvements plus doux pour le héros (après ma validation du 10b)
Aujourd'hui la marche du héros a 6 images ; le jeu l'accélère, et les pieds glissent sur le sol. Pour les 4 tenues (hero_m_abroad, hero_m_local, hero_f_abroad, hero_f_local), au format du lot 3 (32 × 32, ancre (16, 29), 4 directions) :
- walk : 8 images, environ 12 images par seconde ;
- run : 8 images ;
- idle : 6 images (la respiration, un léger mouvement des vêtements) ;
- idle_look : 10 à 12 images (il regarde autour de lui), joué de temps en temps ;
- start et stop : 2 images chacun (le poids qui part, le poids qui se pose).
Dans le JSON, pour walk et run, ajoute stride_px : la distance en pixels natifs parcourue pendant un cycle complet, pieds bien posés. Je réglerai la vitesse de l'animation sur la vitesse du héros pour que les pieds ne glissent plus.
Mouvement secondaire : les cheveux, le lamba, le sac suivent le corps avec une image de retard.

Ces règles valent pour toutes les animations à venir : 8 images pour une marche, 4 images au moins pour un idle qui respire, une préparation avant chaque action et un léger dépassement après, des images d'étirement (« smear ») pour les gestes rapides, et jamais une silhouette qui saute de plus de 2 pixels d'une image à l'autre sans raison.

## 6. Contraintes techniques (comme les lots précédents)
- Pixel art HD, filtre « nearest ». Vue de dessus 3/4. Taille native, affichage ×2.
- Palette du lot 1 (palette_28) et les couleurs déjà ajoutées. Pour la lumière et la végétation, tu peux ajouter des tons : liste-les et explique pourquoi.
- Livrables : PNG transparents (sauf les sols, opaques) et SVG source, noms en snake_case anglais. Un LISEZMOI qui liste les tailles, les ancres, les calques, les animations, leurs images, leur cadence, et l'ordre de superposition.
- Les animations en boucle doivent boucler sans à-coup (la dernière image s'enchaîne avec la première).

## 7. Contrôle avant de livrer (vérifie-le toi-même sur tes aperçus)
- Aucun bord droit de plus de 6 pixels dans la nature.
- Aucune surface de plus de 32 × 32 pixels natifs sans grappe de détail, ni répétition visible d'un motif.
- Chaque objet a son ombre de contact ; toutes les ombres vont dans le même sens.
- Sur l'aperçu avec des personnages, on voit chaque personnage du premier coup d'œil, de jour comme de nuit.
- Les animations bouclent sans saut.
Mets dans le LISEZMOI ce que tu n'as pas réussi à respecter, au lieu de le cacher.

## 8. Charte culturelle (non négociable)
- Les razana (les ancêtres) ne sont JAMAIS des ennemis ni des monstres. L'ombiasy non plus. Aucun rituel réel (funérailles, retournement des morts, possession) mis en spectacle.
- Les tombeaux restent respectés : sobres, petits, à distance ; personne ne se bat dessus.
- Le bois sacré est un lieu respecté : pas d'ossements, pas d'objets rituels inventés.
- Une flore juste pour la côte Est (forêt humide) : si tu hésites sur une plante, signale-le au lieu d'inventer.
- Aucune mort, aucun sang. Aucune copie d'un jeu existant, aucune marque réelle.
- Tout sera relu par des Malgaches.

## 9. Comment on travaille
Propose d'abord ton plan, avec un petit essai : un morceau de 200 × 125 natifs de la carte (le coin du village avec la rivière), de jour, avec deux personnages, pour qu'on valide le style avant tout le reste. Livre ensuite en trois fois, et attends ma validation entre chaque : 10a (la carte, l'eau, la végétation, le bois sacré, les lieux de combat, les entrées), 10b (les heures du jour, les lumières, l'ambiance, la vie), 10c (les mouvements du héros).
```
