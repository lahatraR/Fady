# Prompt du lot 8 : combat

À coller dans Claude Design, avec en pièces jointes les lots déjà livrés : lot 1 (bible), lot 3
(animations), lot 4 (foules), lot 5 (lieux), lot 7 (interface), et quelques captures du jeu actuel.

Le prompt demande deux livraisons : d'abord le héros, les effets et l'interface (8a), pour que le
code du combat avance pendant ce temps, puis les ennemis, le boss et les lieux (8b).

```text
Tu es directeur artistique sur FADY, un jeu vidéo 2D en pixel art (Godot 4) qui se passe à Madagascar. Tu as déjà livré les lots 1 à 7 (bible des personnages, storyboard, animations, foules, lieux, carte, interface) : je les joins. On garde exactement ce style, cette palette et ces formats.

## 1. Ce qui change dans le jeu
FADY devient un RPG d'action en vue de dessus, avec un combat en temps réel. Le héros revient à Madagascar pour les funérailles de son grand-père et découvre que quelqu'un brise les fady exprès pour attirer la colère des ancêtres sur sa famille. Les fady (interdits transmis par les razana, les ancêtres) restent au cœur du jeu : les connaître rend fort, les ignorer rend faible. En combat, briser un fady (frapper en direction d'un tombeau, se battre chaussé dans le bois sacré...) rend l'ennemi plus fort ; respecter le bon fady au bon moment le calme ou le fait reculer.

## 2. Le combat, pour dessiner juste
- Le héros se bat avec un bâton de bouvier : trois coups enchaînés, une esquive (un pas rapide), une parade (le bâton en travers), une offrande (tendre un objet à deux mains vers un esprit) et le kabary (un geste de parole, main levée, qui libère un pouvoir).
- Trois sortes d'adversaires :
  - les esprits, qu'on n'abat pas : on esquive leurs attaques et on les apaise (offrande, fady respecté). Apaisés, ils se dissipent doucement ;
  - les créatures, qu'on met en fuite ;
  - les humains qui profanent (pilleurs de tombeaux, voleurs de zébus), qu'on met hors de combat : ils se rendent, à genoux, puis sont ligotés ou s'enfuient.
- AUCUNE mort, AUCUN sang, aucune horreur gore. Le héros vaincu s'évanouit (à genoux, puis assis), il ne meurt pas.
- Lisibilité avant tout : chaque attaque ennemie a une préparation visible (au moins 0,4 s : se ramasser, briller, gratter le sol) avant de frapper, pour que le joueur puisse esquiver ou parer.
- Le combat a lieu dans le monde, au milieu du décor (pas d'écran de combat séparé).

## 3. Lot 8a : le héros, les effets, l'interface

### 3.1 Le héros en combat
Pour les quatre tenues du héros : hero_m_abroad, hero_m_local, hero_f_abroad, hero_f_local (mêmes poses, tenues différentes).
Même format que le lot 3 : 4 lignes (down, left, right, up ; left = miroir exact de right), une colonne par image, atlas + JSON + SpriteFrames .tres.
Le bâton est dessiné dans les planches de combat (il bouge pendant les coups).
Les coups débordent de la case : pour les animations attack_*, cases de 64 × 64 avec l'ancre aux pieds en (32, 45), le personnage exactement à la même place que dans une case 32 × 32 centrée. Les autres animations restent en 32 × 32, ancre (16, 29).

| Nom | Animation | Images | Images/s | Boucle |
|---|---|---|---|---|
| combat_idle | En garde, bâton en main | 4 | 6 | oui |
| combat_run | Courir bâton en main | 6 | 14 | oui |
| attack_1 | 1er coup, balayage horizontal | 4 | 14 | non |
| attack_2 | 2e coup, revers | 4 | 14 | non |
| attack_3 | 3e coup, de haut en bas, plus lent et plus fort | 6 | 12 | non |
| dodge | Pas rapide de côté, le corps penché | 5 | 16 | non |
| guard | Parade, bâton en travers (tenue) | 2 | 4 | oui |
| guard_hit | Parade qui encaisse un coup, petit recul | 3 | 12 | non |
| hurt | Touché, recul | 3 | 12 | non |
| faint | S'évanouir : à genoux, puis assis | 6 | 8 | non |
| get_up | Se relever | 4 | 8 | non |
| offer | Tendre une offrande à deux mains | 6 | 8 | non |
| kabary | Geste de parole, main levée vers l'avant | 6 | 8 | non |

Dans le JSON, en plus du format du lot 3 :
- pour chaque attaque : les images où le coup touche (« active_frames ») et la zone touchée par direction (un rectangle, en pixels, relatif à l'ancre) ;
- pour toutes les animations : la zone où le héros peut être touché (« hurtbox », un rectangle relatif à l'ancre).

### 3.2 Les effets (dossier effects/)
Chaque effet : une planche, les images, la cadence, l'ancre. Taille entre 16 × 16 et 64 × 64.
- swing_trail : la traînée du bâton, une par coup (attack_1, 2, 3) et par direction.
- hit_spark : l'impact d'un coup (étoile crème et poussière), 4 images.
- guard_spark : une parade réussie (éclat crème et ocre), 4 images.
- dust_step : la poussière d'une esquive ou d'une charge, 5 images.
- hasina_rise : la lumière ocre du hasina qui monte autour du héros, 6 images, en boucle.
- kabary_wave : les ondes de la parole (anneaux crème et ocre qui s'élargissent), 6 images.
- offering_glow : l'offrande acceptée (lueur douce, fumée légère), 6 images.
- appease : un esprit apaisé qui se dissipe en brume, puis en papillons qui s'envolent, 8 images.
- fady_broken : un fady brisé (éclair et cercle rouge fady #C42D3F), 6 images.
- tody_shadow : la colère du monde (ombres qui rampent au sol, à répéter en X), 6 images, en boucle.
- sikidy_reveal : des graines qui s'alignent au-dessus d'un ennemi pour révéler sa faiblesse, 8 images.
- faint_stars : le héros sonné (petits points qui tournent), 4 images, en boucle.

### 3.3 L'interface de combat (comme le lot 7 : livrée ×2, 9-slice indiqué)
- breath_full, breath_empty, breath_break (le souffle qui se brise, 4 images) : la vie du héros, 5 souffles à l'écran.
- hasina_bar et tody_bar : deux jauges fines (cadre en bois sculpté, 9-slice), le hasina en ocre, le tody en latérite qui fonce vers le rouge fady.
- boss_bar : la barre de vie d'un boss, en bas de l'écran, avec une plaque pour son nom (9-slice).
- Les fady actifs dans le lieu : des pictos 24 × 24 (rendu 12 × 12 ×2, comme les icônes du lot 7), chacun en version normale et « brisé » : chaussure (être chaussé), tombeau (frapper vers un tombeau), note de musique (siffler), lune (la nuit), main qui pointe (montrer du doigt), zébu, sanglier, arbre sacré, eau.
- Des touches à afficher dans les invites (« E : Apaiser ») : un cadre de touche 9-slice, plus les icônes souris (clic gauche, clic droit).
- Des icônes d'objets 24 × 24 : offrandes (miel, riz dans une feuille de bananier, pièces, eau ; ajoute ce qui te semble juste et signale-le), soins (repas, plantes), équipement (3 bâtons, 3 lamba, sandales, pieds nus).
- Une icône pour chaque sorte d'adversaire (esprit, créature, humain), pour le carnet.

## 4. Lot 8b : les adversaires du chapitre 1, la forêt de l'Est (région Atsinanana)
Pour chacun : idle, move, telegraph (la préparation de l'attaque), attack, hurt, et sa fin (appeased pour les esprits, flee pour les créatures, surrender pour les humains). 4 directions comme les personnages, sauf ce qui flotte ou vole (left/right suffisent). JSON avec active_frames, hitbox et hurtbox comme pour le héros.
- Angatra : un esprit errant, une silhouette de brume pâle aux bords flous, des yeux qui luisent doucement. Inquiétant, jamais effrayant au point d'être gore. Il souffle une brume froide (projectile). Apaisé, il se dissipe. 32 × 48.
- Lolo : de petites lueurs qui volent en groupe la nuit, rapides, imprévisibles. Apaisées, elles deviennent des papillons de nuit. 16 × 16.
- Kalanoro : un petit être de la forêt, cheveux très longs, pieds tournés vers l'arrière. Farceur : il se cache dans les buissons, vole un objet, jette des graines. On ne l'abat pas : il s'enfuit dans les buissons. 32 × 32.
- Sanglier sauvage : il gratte le sol (préparation), puis charge en ligne droite. Il s'enfuit, blessé dans son orgueil. 32 × 32.
- Pilleur de tombeaux : un humain au visage couvert d'un tissu, assemblé avec les pièces modulaires du lot 4. Deux variantes : au bâton, et à la fronde (projectile : une pierre). Il se rend à genoux, mains levées. 32 × 32.
- Le boss du chapitre : une bête légendaire de la forêt (je propose le songomby ; si ce choix est culturellement maladroit, propose mieux et dis pourquoi). 96 × 96, trois attaques bien préparées, une seconde phase plus sombre quand le tody est haut. À la fin, il est apaisé ou mis en fuite, jamais tué.
- Les lieux où l'on se bat (scènes-modèles 1152 × 648 en calques fond, milieu, premier plan, en jour, nuit et « monde en colère ») : la clairière du bois sacré, la berge de la rivière la nuit. Et des décors à part : buissons qui bougent (cachettes du kalanoro), rochers, troncs couchés, hautes herbes, cordes et outils des pilleurs, offrandes au pied d'un arbre.

## 5. Contraintes techniques (comme les lots précédents)
- Pixel art HD, filtre « nearest », ni demi-pixels ni anticrénelage. Vue de dessus 3/4. Ombre douce déjà dessinée sous chaque personnage ou créature.
- Palette du lot 1 (palette_28) : encre #2A1A14, latérite #7A2E1E, terre rouge #B5462A, ocre #E9A23B, crème #F3E6C8, vert riz #8FB548, vert forêt #2E6B46, vert profond #143A2C, bleu rivière #2F8A9A, indigo nuit #1C2440, rouge fady #C42D3F, gris cendre #8E8A80, et les couleurs déjà ajoutées. Si tu en ajoutes, liste-les et explique pourquoi.
- Livrables : PNG transparents et SVG source, noms en snake_case anglais (angatra_attack.png, hero_m_local_attack_1.png). Un LISEZMOI qui liste les tailles, les ancres, les animations, leurs images, leur cadence, et les zones de coup.

## 6. Charte culturelle (non négociable)
- Les razana (les ancêtres) ne sont JAMAIS des ennemis ni des monstres. L'ombiasy non plus. Aucun rituel réel (funérailles, retournement des morts, possession) mis en spectacle.
- Les esprits ne sont pas des démons : on les apaise, avec respect.
- Les pilleurs et voleurs ne représentent aucune région ni aucun groupe réel.
- Les tombeaux restent respectés : personne ne se bat dessus.
- Aucune mort, aucun sang. Aucune copie d'un jeu existant, aucune marque réelle.
- Si tu hésites sur un détail culturel (une créature, une offrande, un geste), signale-le au lieu d'inventer : tout sera relu par des Malgaches.

## 7. Comment on travaille
Propose d'abord ton plan. Puis livre le lot 8a (héros, effets, interface), attends ma validation, et livre le lot 8b (adversaires, boss, lieux).
```
