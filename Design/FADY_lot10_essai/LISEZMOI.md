# FADY — Lot 10, essai : un coin du village au bord de la rivière

Fait directement dans le projet (pas par Claude Design), pour juger le style du lot 10 avant de
dessiner toute la carte. Les règles suivies sont celles de `docs/prompt_lot10_paysages.md`.

## Fichiers

| Fichier | Contenu |
|---|---|
| `essai_village_riviere_natif.png` | La scène en taille native, 200 × 125 |
| `essai_village_riviere_x2.png` | La même à la taille du jeu (×2, filtre « Nearest ») |
| `essai_village_riviere_x5_apercu.png` | Agrandie ×5, pour regarder les détails |
| `essai_village_riviere.gif` | Les reflets de l'eau qui suivent le courant (4 images, 180 ms) |
| `comparaison_avant_apres.png` | À gauche, le jeu aujourd'hui ; à droite, l'essai, à la même échelle |
| `source/essai_village_riviere.py` | Le programme qui dessine tout. Lancement : `python essai_village_riviere.py <dossier Design> <dossier de sortie>` |

## Ce que montre l'essai

- **Le terrain :**
  - une cour de terre battue aux bords irréguliers, avec des traces de balai ;
  - un chemin de latérite qui tourne, plus clair en son milieu usé ;
  - une rivière qui serpente, plus profonde au milieu, avec sa berge de sable mouillé et un peu
    d'écume.
- **L'herbe :** un vert calme, en grandes taches nettes, avec des touffes, des fleurs en grappes et
  des cailloux. Il n'y a ni bruit ni pixel isolé.
- **La lumière :** un seul soleil en haut à gauche. Les ombres portées vont en bas à droite, et le
  bord de l'herbe pose une ombre fine sur la terre.
- **Les plantes :**
  - un manguier fait de boules de feuilles éclairées une à une ;
  - un ravinala en éventail, avec ses vieilles feuilles sèches au bord ;
  - des buissons et des roseaux.
- **Les éléments repris des lots précédents :** le héros (lot 3), Bebe Soa (lot 3) et le mortier
  (lot 5), pour vérifier qu'on les voit bien.

## Tons ajoutés à la palette 28 (à valider)

La palette 28 n'a que quatre verts et deux bleus d'eau : impossible d'éclairer une herbe ou une
rivière sans tons intermédiaires. L'essai en ajoute huit, tous entre deux couleurs existantes :

| Nom | RVB | Pourquoi |
|---|---|---|
| herbe_ombre | 36, 86, 60 | entre profond et forêt, pour l'ombre de l'herbe |
| herbe | 96, 146, 62 | le vert du sol, plus calme que « riz » |
| herbe_soleil | 188, 204, 100 | le haut des touffes et des feuilles au soleil |
| terre_ombre | 160, 122, 80 | l'ombre sur la terre battue |
| lat_clair | 204, 104, 62 | la latérite usée, au soleil |
| eau_profonde | 30, 84, 112 | le milieu de la rivière |
| eau_claire | 100, 182, 186 | les reflets, le bord peu profond |
| sable_mouille | 150, 116, 76 | le sable au bord de l'eau |

## Pas encore fait

- La nuit, les heures du jour et les lumières.
- Le vent dans les feuillages, et des roseaux qui bougent.
- Le feuillage séparé du tronc.
- Les lisières de forêt et le premier plan.
