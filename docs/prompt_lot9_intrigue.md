# Prompt du lot 9 : intrigue et quêtes

À coller dans Claude Design, avec en pièces jointes les lots déjà livrés : lot 1 (bible), lot 2
(storyboard), lot 3 (animations), lot 4 (foules), lot 5 (lieux), lot 7 (interface), lot 8
(combat : 8a et 8b), et quelques captures du jeu actuel (le village, le journal, la clairière du
bois sacré, la berge, le songomby).

Le lot 9 dessine ce que l'histoire du chapitre 1 demande maintenant que le combat existe :
l'antagoniste et ses hommes, les personnages de quête qui manquent, les objets qu'on porte et
qu'on reçoit, et l'écran du journal. Les entrées des lieux de combat sur la carte sont passées au
lot 10 (`docs/prompt_lot10_paysages.md`), avec la carte peinte : le lot 9 peut donc partir en même
temps que le lot 10, dans une autre conversation.

```text
Tu es directeur artistique sur FADY, un jeu vidéo 2D en pixel art (Godot 4) qui se passe à Madagascar. Tu as déjà livré les lots 1 à 8 (bible des personnages, storyboard, animations, foules, lieux, carte, interface, combat) : je les joins. On garde exactement ce style, cette palette et ces formats.

## 1. Où en est le jeu
FADY est un RPG d'action en vue de dessus. Le héros revient à Madagascar pour les funérailles de son grand-père, Dadabe, et découvre que quelqu'un brise les fady exprès pour faire croire à une malédiction : la famille finirait par abandonner la terre des ancêtres et la vendre. Le chapitre 1 se passe dans la forêt de l'Est (région Atsinanana).

Ce qui est en place : le village et sa famille, l'enquête sur les fady (indices, sikidy, carnet), le jugement devant l'Arbre des razana, le combat en temps réel, deux lieux de combat (la clairière du bois sacré, la berge de la rivière) avec les adversaires du lot 8b, le songomby comme dernier affrontement, et six quêtes avec un journal (touche L).

Ce que le joueur apprend déjà : ligotés, les pilleurs de tombeaux avouent qu'« un homme de la ville, avec des chaussures qui brillent » les paie pour creuser. La quête principale se termine sur une lettre du père : il n'a pas brisé le fady dont on l'accuse, quelqu'un voulait voir la famille partir.

## 2. L'antagoniste et ses hommes

### 2.1 L'acheteur (l'antagoniste)
Un homme de la ville, la cinquantaine, qui veut racheter les terres du village. Toujours poli, souriant, bien habillé : chemise claire repassée, veste légère, montre, et des chaussures de ville qui brillent (le détail qui le trahit : au village, on va souvent pieds nus, et le bois sacré interdit les chaussures). Il n'est ni étranger caricaturé, ni d'une région ou d'un groupe réel reconnaissable, ni ombiasy. Pas de marque réelle.
- Planche de personnage au format du lot 3 (4 directions, 32 × 32, ancre (16, 29)) : idle, walk, talk (geste de la main), sit (sur une chaise pliante), point (montrer un papier, un plan de terrain).
- Portrait de dialogue au format du lot 7 : neutre, souriant, contrarié, et une variante « masque tombé » (froid) pour la fin d'un chapitre plus tard.
- Son nom est à proposer (un nom malgache plausible, qui ne soit celui d'aucune personne connue) ; signale-le, on le fera valider.

### 2.2 Ses hommes (adversaires humains, au format du lot 8b)
Pour chacun : idle, move, telegraph, attack, hurt, surrender (à genoux, mains levées), bound (ligoté, assis, 2 images), flee. JSON avec active_frames, hitbox et hurtbox. 32 × 32, ancre (16, 29) ; les coups qui débordent en 64 × 64, ancre (32, 45), comme les pilleurs.
- L'homme de main : plus solide que les pilleurs, mains nues ou gourdin court, une casquette, un tee-shirt de chantier. Une attaque en deux temps (une poussée, puis un coup d'épaule) bien préparée.
- Le voleur de zébus : une corde à la main (il essaie d'attraper, pas d'étrangler : la corde fouette le sol), visage couvert d'un tissu. Attention : les voleurs de zébus sont un vrai drame à Madagascar. Ne représente aucun groupe, aucune région, aucun signe distinctif réel ; reste sobre.
- Un portrait de dialogue pour chacun (le visage couvert pour le voleur), pour leurs aveux une fois ligotés.

## 3. Les personnages de quête qui manquent
Au format du lot 3 (planche 32 × 32) avec leur portrait au format du lot 7 (neutre, souriant, triste) :
- Nenitoa Lalao, une tante du héros (environ 45 ans), qui vend au marché : un pagne coloré, un panier sur la tête. Elle manque encore au village.
- Trois habitants avec leurs soucis (quêtes du village) : un vieux bouvier qui a perdu un zébu, deux voisins qui se disputent une limite de rizière (un homme et une femme), une mère inquiète pour son enfant malade (l'enfant couché sur une natte, 2 images de sommeil agité).

## 4. Les objets
### 4.1 Les objets qu'on porte en main
Le héros porte un seul objet à la fois ; il s'affiche au-dessus de sa tête pendant qu'il le porte. Pour chaque offrande déjà livrée (lot 8b : miel, riz dans une feuille de bananier, bananes, canne à sucre, bonbons, eau, tissu blanc, pièces, betsabetsa, toaka gasy) : une petite version 12 × 12 (rendu ×2) lisible au-dessus d'un personnage, avec un contour d'encre.
### 4.2 Les objets de l'histoire
- La lettre du père : l'objet (enveloppe usée, 16 × 16) et une illustration plein écran au format du storyboard (lot 2) de la lettre dépliée, écriture illisible mais vraisemblable, une vieille photo glissée dedans (le visage du père, enfin).
- Un plan de terrain froissé (le papier de l'acheteur), objet 16 × 16 et gros plan au format du lot 7.
- La corde des pilleurs ramassée, un outil de fouille abandonné : objets 16 × 16 (indices).
### 4.3 L'équipement porté
Les 4 tenues du héros (hero_m_abroad, hero_m_local, hero_f_abroad, hero_f_local) avec, en calques à superposer sur les planches existantes (mêmes cases, mêmes ancres) : un lamba porté sur les épaules (3 couleurs : blanc, ocre, à rayures), et des sandales. Si superposer n'est pas possible proprement pour certaines poses, dis lesquelles.

## 5. L'écran du journal
Aujourd'hui le journal est monté avec les pièces du lot 7. Dessine-le pour de bon, dans le même style (bois sculpté, papier crème), livré ×2 et 9-slice indiqué :
- le fond du journal (un carnet de cuir ouvert, deux pages), avec un onglet par sorte de quête (principale, famille, village) ;
- des pictos 24 × 24 : quête nouvelle, en cours, terminée, et « qui l'a confiée » (une petite silhouette) ;
- un séparateur de section et un cadre pour la récompense (argent, hasina).

## 6. Trois illustrations du chapitre 1 (format du storyboard, lot 2)
- Le songomby apaisé qui s'éloigne entre les arbres du bois sacré, à l'aube.
- Le pilleur ligoté qui avoue, la berge la nuit, le héros accroupi pour l'écouter.
- L'acheteur qui arrive au village, chaussures brillantes dans la poussière rouge, les villageois qui le regardent.

## 7. Contraintes techniques (comme les lots précédents)
- Pixel art HD, filtre « nearest », ni demi-pixels ni anticrénelage. Vue de dessus 3/4. Ombre douce déjà dessinée sous chaque personnage.
- Des mouvements doux : 8 images pour une marche (avec, dans le JSON, stride_px : la distance en pixels natifs parcourue pendant un cycle, pieds bien posés), 4 images au moins pour un idle qui respire, une préparation avant chaque action et un léger dépassement après, des images d'étirement pour les gestes rapides, les cheveux et les vêtements qui suivent le corps avec une image de retard. Les boucles s'enchaînent sans à-coup.
- La lumière vient d'en haut à gauche, pour tout le jeu.
- Palette du lot 1 (palette_28) et les couleurs déjà ajoutées. Si tu en ajoutes, liste-les et explique pourquoi.
- Livrables : PNG transparents et SVG source, noms en snake_case anglais (buyer_walk.png, henchman_attack.png). Un LISEZMOI qui liste les tailles, les ancres, les animations, leurs images, leur cadence, et les zones de coup. Les fiches JSON comme au lot 8b (cell, anchor, atlas, rows, hurtbox, hitbox, active_frames).

## 8. Charte culturelle (non négociable)
- Les razana (les ancêtres) ne sont JAMAIS des ennemis ni des monstres. L'ombiasy non plus. Aucun rituel réel (funérailles, retournement des morts, possession) mis en spectacle.
- L'antagoniste et ses hommes ne représentent aucune région, aucune ethnie, aucun groupe, aucune entreprise réels.
- Les tombeaux restent respectés : personne ne se bat dessus, personne n'est montré en train de les ouvrir.
- Aucune mort, aucun sang. Aucune copie d'un jeu existant, aucune marque réelle.
- Si tu hésites sur un détail culturel (un vêtement, un objet, un geste, un nom), signale-le au lieu d'inventer : tout sera relu par des Malgaches.

## 9. Comment on travaille
Propose d'abord ton plan. Livre ensuite en deux fois : d'abord 9a (l'antagoniste, ses hommes, les personnages de quête, les objets en main), attends ma validation, puis 9b (la lettre et les objets de l'histoire, l'équipement, le journal, les illustrations).
```
