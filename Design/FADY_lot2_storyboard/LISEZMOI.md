# FADY — Lot 2 : storyboard du prologue

Neuf images-clés, scènes 0 à 8. Elles servent à valider la mise en scène et le nombre de personnes à l'écran, et elles donnent les données de départ pour programmer les routines.

## Fichiers (`storyboard/`)

| Fichier | Contenu |
|---|---|
| `scene_NN_<nom>.png` | Image propre, en taille réelle du monde : 576 × 324 |
| `scene_NN_<nom>_x2.png` | La même image affichée ×2 : 1152 × 648, filtre « nearest » |
| `scene_NN_<nom>_annotated.png` | 1152 × 648, avec les annotations dessinées |
| `scene_NN_<nom>.json` | Zones, chemins et arrêts, en coordonnées monde (576 × 324) |

## Format JSON (pour Godot)

```json
{
  "scene": 2, "world_size": [576, 324], "display_scale": 2, "people": 79, "vehicles": 0,
  "zones": [{"id": "belt", "letter": "A", "kind": "wait", "rect": [x, y, w, h], "label": "…"}],
  "paths": [{"id": "queue", "kind": "walk|run|vehicle", "points": [[x, y], …], "label": "…"}],
  "stops": [{"id": "change", "number": 1, "x": 0, "y": 0, "label": "…"}]
}
```

Types de zones (`kind`) : `wait` (on attend), `queue` (file), `sit` (on s'assoit), `work` (on travaille), `sell` (on vend), `talk` (on discute), `look` (on regarde), `flow` (passage).
Un chemin se parcourt du premier point au dernier.

Légende des images annotées :
- trait ocre : on marche ;
- tirets ocre : on court ;
- trait bleu clair : véhicules ;
- cadre crème en tirets, avec une lettre : une zone ;
- pastille rouge numérotée : un arrêt.

## Limites de ce lot

- Personne n'est encore animé : tous les personnages sont dans leur pose immobile, sur les sprites du lot 1. Les actions (marchander, porter, s'asseoir, rire…) sont décrites par les annotations ; leurs animations arrivent aux lots 3 et 4.
- Les véhicules et les animaux sont des versions provisoires, dessinées pour le storyboard. Les versions animées en 4 directions arrivent au lot 4.
- Les décors sont faits en un seul calque. Les scènes-modèles découpées en 3 calques (fond, plan du milieu, premier plan) arrivent au lot 5.
- Le héros alterne homme et femme d'une scène à l'autre, pour montrer les deux. Le JSON ne dépend pas de ce choix.

## À valider

- Veillée et funérailles (scène 7) : la procession n'est montrée que de loin, en vignette, sans corps ni cercueil.
- Tenues de deuil : sombres, avec lamba blanc.
- La forme du kabary : l'orateur debout, l'assemblée face à lui.
- L'uniforme de l'agent de circulation (scène 3) : générique, sans insigne réel.
