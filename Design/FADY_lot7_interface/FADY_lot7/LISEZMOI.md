# FADY — Lot 7 : interface

## Règles communes

- Le kit est dessiné en pixel art natif et livré **×2** (PNG). Les SVG sont à la taille native, avec une taille d'affichage ×2. Filtre « Nearest ».
- Toutes les tailles et les marges ci-dessous sont en **pixels livrés**. L'écran fait 1152 × 648.
- **Le texte n'est pas dans les images** : Godot le pose par-dessus, en Alegreya Sans (texte) et Alegreya SC (titres). Les polices sont dans `fonts/`, sous licence SIL Open Font License (`OFL.txt`) : usage commercial permis, à créditer.
- Taille de texte conseillée en 1152 × 648 : 20 à 26 px pour le texte, 28 à 34 px pour les titres. Jamais moins de 15 px.
- Motifs : la vannerie (`weave_tile`) et le bois sculpté (`carve_strip`) reprennent weave.svg et carve.svg des prototypes.

## Qui parle ? Trois styles qu'on ne confond pas

| Qui | Forme | Couleurs | Texte |
|---|---|---|---|
| **Le Conteur** | Bandeau en bas, sur toute la largeur, avec les bandes noires de cinéma en haut et en bas. Bande sculptée et signe des trois graines. | Encre presque opaque, filet ocre | Alegreya Sans Medium, crème, 24–26 px, droit. Nom « Le Conteur » en petites capitales ocre. |
| **Pensées du héros** | Bulle arrondie et queue en trois petits ronds | Indigo, liseré jacaranda | Alegreya Sans **italique**, crème |
| **Habitants** | Bulle rectangulaire, pointe vers la personne | Crème, bord latérite | Alegreya Sans Medium, encre. Nom en dessous, en latérite. |

## Éléments du kit

Les marges 9-slice sont identiques sur les 4 côtés. Godot : `StyleBoxTexture` → `texture_margin_*`, ou `NinePatchRect` → `patch_margin_*`.


### `panels/`

| Fichier | Taille | 9-slice | Usage |
|---|---|---|---|
| `panel_indigo` | 48 × 48 | 16 | Menus, pause, porte-monnaie |
| `panel_parchment` | 48 × 48 | 16 | Dialogues, famille, carte de région |
| `panel_wood` | 48 × 48 | 12 | Cadre de portrait ou de photo (centre transparent) |

### `patterns/`

| Fichier | Taille | 9-slice | Usage |
|---|---|---|---|
| `carve_strip` | 48 × 16 | — | Bois sculpté, à répéter en X |
| `weave_tile` | 32 × 16 | — | Vannerie, à répéter en X et Y |

### `buttons/`

| Fichier | Taille | 9-slice | Usage |
|---|---|---|---|
| `button_normal` | 96 × 32 | 12 | Bouton |
| `button_hover` | 96 × 32 | 12 | Bouton |
| `button_pressed` | 96 × 32 | 12 | Bouton |
| `button_disabled` | 96 × 32 | 12 | Bouton |
| `button_focus` | 96 × 32 | 12 | Bouton |

### `sliders/`

| Fichier | Taille | 9-slice | Usage |
|---|---|---|---|
| `slider_track` | 24 × 12 | 6 | Rail du curseur (étirer en X) |
| `slider_fill` | 24 × 12 | 6 | Partie remplie (étirer en X) |
| `slider_grabber_normal` | 16 × 24 | — | Poignée |
| `slider_grabber_hover` | 16 × 24 | — | Poignée |
| `slider_grabber_pressed` | 16 × 24 | — | Poignée |

### `checkboxes/`

| Fichier | Taille | 9-slice | Usage |
|---|---|---|---|
| `checkbox_mute_off` | 22 × 22 | — | Case « couper » (cochée = son coupé) |
| `checkbox_mute_hover` | 22 × 22 | — | Case « couper » (cochée = son coupé) |
| `checkbox_mute_on` | 22 × 22 | — | Case « couper » (cochée = son coupé) |
| `checkbox_mute_on_hover` | 22 × 22 | — | Case « couper » (cochée = son coupé) |

### `icons/`

| Fichier | Taille | 9-slice | Usage |
|---|---|---|---|
| `icon_music` | 24 × 24 | — | Icône 12 × 12 |
| `icon_ambiance` | 24 × 24 | — | Icône 12 × 12 |
| `icon_sfx` | 24 × 24 | — | Icône 12 × 12 |
| `icon_voice` | 24 × 24 | — | Icône 12 × 12 |
| `icon_sound_on` | 24 × 24 | — | Icône 12 × 12 |
| `icon_sound_off` | 24 × 24 | — | Icône 12 × 12 |
| `icon_play` | 24 × 24 | — | Icône 12 × 12 |
| `icon_book` | 24 × 24 | — | Icône 12 × 12 |
| `icon_question` | 24 × 24 | — | Icône 12 × 12 |
| `icon_home` | 24 × 24 | — | Icône 12 × 12 |
| `icon_quit` | 24 × 24 | — | Icône 12 × 12 |
| `icon_tree` | 24 × 24 | — | Icône 12 × 12 |
| `icon_coin` | 24 × 24 | — | Icône 12 × 12 |
| `icon_map` | 24 × 24 | — | Icône 12 × 12 |
| `icon_ticket` | 24 × 24 | — | Icône 12 × 12 |
| `icon_seed` | 24 × 24 | — | Icône 12 × 12 |
| `icon_seed_empty` | 24 × 24 | — | Icône 12 × 12 |
| `icon_close` | 24 × 24 | — | Icône 12 × 12 |
| `icon_phone` | 24 × 24 | — | Icône 12 × 12 |
| `icon_music_disabled` | 24 × 24 | — | Icône, état désactivé |
| `icon_ambiance_disabled` | 24 × 24 | — | Icône, état désactivé |
| `icon_sfx_disabled` | 24 × 24 | — | Icône, état désactivé |
| `icon_voice_disabled` | 24 × 24 | — | Icône, état désactivé |
| `icon_sound_on_disabled` | 24 × 24 | — | Icône, état désactivé |
| `icon_sound_off_disabled` | 24 × 24 | — | Icône, état désactivé |
| `icon_play_disabled` | 24 × 24 | — | Icône, état désactivé |
| `icon_book_disabled` | 24 × 24 | — | Icône, état désactivé |
| `icon_question_disabled` | 24 × 24 | — | Icône, état désactivé |
| `icon_home_disabled` | 24 × 24 | — | Icône, état désactivé |
| `icon_quit_disabled` | 24 × 24 | — | Icône, état désactivé |
| `icon_tree_disabled` | 24 × 24 | — | Icône, état désactivé |
| `icon_map_disabled` | 24 × 24 | — | Icône, état désactivé |
| `icon_ticket_disabled` | 24 × 24 | — | Icône, état désactivé |
| `icon_phone_disabled` | 24 × 24 | — | Icône, état désactivé |

### `bubbles/`

| Fichier | Taille | 9-slice | Usage |
|---|---|---|---|
| `bubble_thought` | 48 × 40 | 14 | Pensée du héros (texte crème, italique) |
| `bubble_thought_tail` | 28 × 28 | — | Queue de la pensée |
| `bubble_speech` | 48 × 40 | 12 | Parole des habitants (texte encre) |
| `bubble_speech_tail_left` | 24 × 20 | — | Pointe |
| `bubble_speech_tail_right` | 24 × 20 | — | Pointe |

### `narrator/`

| Fichier | Taille | 9-slice | Usage |
|---|---|---|---|
| `narrator_band` | 48 × 92 | — | Bandeau du Conteur (étirer en X ; bande sculptée par-dessus) |
| `narrator_mark` | 40 × 24 | — | Signe du Conteur |
| `letterbox_bar` | 16 × 52 | — | Bande de cinéma (étirer en X), en haut et en bas |

### `family/`

| Fichier | Taille | 9-slice | Usage |
|---|---|---|---|
| `portrait_frame_found` | 104 × 104 | 12 | Cadre de visage (centre transparent) |
| `portrait_frame_unknown` | 104 × 104 | 12 | Cadre de visage (centre transparent) |
| `portrait_frame_photo` | 104 × 104 | 12 | Cadre de visage (centre transparent) |
| `portrait_frame_current` | 104 × 104 | 12 | Cadre de visage (centre transparent) |
| `face_unknown` | 96 × 96 | — | Visage pas encore retrouvé |
| `nameplate` | 80 × 20 | 8 | Plaque de nom |

### `money/`

| Fichier | Taille | 9-slice | Usage |
|---|---|---|---|
| `coin_1` | 28 × 28 | — | Pièce de 1 Ar (stylisée) |
| `coin_2` | 28 × 28 | — | Pièce de 2 Ar (stylisée) |
| `coin_5` | 28 × 28 | — | Pièce de 5 Ar (stylisée) |
| `coin_10` | 28 × 28 | — | Pièce de 10 Ar (stylisée) |
| `coin_20` | 28 × 28 | — | Pièce de 20 Ar (stylisée) |
| `coin_50` | 28 × 28 | — | Pièce de 50 Ar (stylisée) |
| `note_100` | 96 × 48 | — | Billet de 100 Ar (stylisé, aucun billet réel) |
| `note_200` | 96 × 48 | — | Billet de 200 Ar (stylisé, aucun billet réel) |
| `note_500` | 96 × 48 | — | Billet de 500 Ar (stylisé, aucun billet réel) |
| `note_1000` | 96 × 48 | — | Billet de 1000 Ar (stylisé, aucun billet réel) |
| `note_2000` | 96 × 48 | — | Billet de 2000 Ar (stylisé, aucun billet réel) |
| `note_5000` | 96 × 48 | — | Billet de 5000 Ar (stylisé, aucun billet réel) |
| `note_10000` | 96 × 48 | — | Billet de 10000 Ar (stylisé, aucun billet réel) |
| `note_20000` | 96 × 48 | — | Billet de 20000 Ar (stylisé, aucun billet réel) |
| `wallet` | 80 × 60 | — | Porte-monnaie en vannerie |

### `cards/`

| Fichier | Taille | 9-slice | Usage |
|---|---|---|---|
| `ticket_taxi_brousse` | 420 × 160 | — | Billet vierge, le texte est posé par Godot |
| `region_card` | 440 × 208 | — | Carte « arrivée dans une région » (vierge) |

### `title/`

| Fichier | Taille | 9-slice | Usage |
|---|---|---|---|
| `logo_fady` | 272 × 88 | — | Titre |

**États des boutons** : `normal`, `hover` (plus clair, losanges jaunes), `pressed` (enfoncé d'1 px, sans ombre), `disabled` (gris), `focus` (pointillés, pour la manette et le clavier).

**Portraits** : les cadres de l'arbre accueillent le portrait 96 × 96 du lot 1, recadré à 88 × 88 et affiché à ×1. C'est plus fin que le reste de l'interface, parce que les visages doivent rester lisibles. Dans les dialogues, le portrait est affiché ×2 dans `panel_wood`.

**Argent** : pièces de 1 à 50 Ar et billets de 100 à 20 000 Ar, **stylisés**. Ils ne reproduisent aucun vrai billet : motif de vannerie, valeur, trois graines. Les couleurs sont choisies dans la palette, sans copier celles des vrais billets.

## Maquettes (`mockups/`, 1152 × 648)

- `screen_title.png` : Écran titre : « Continuer » et « Nouvelle partie » (survol).
- `screen_title_no_save.png` : Écran titre sans sauvegarde : « Continuer » désactivé, focus clavier sur « Nouvelle partie ».
- `screen_pause.png` : Menu pause et réglages des sons : 4 curseurs et 4 cases « couper » (voix coupées dans l’exemple).
- `screen_conteur.png` : Le Conteur, avec les bandes de cinéma.
- `screen_bubbles.png` : Une pensée de l’héroïne et une parole du grand-oncle.
- `screen_dialogue.png` : Dialogue avec portrait : Bebe Soa, deux choix.
- `screen_family.png` : Écran Famille : l’arbre se remplit, 11 / 16 retrouvés.
- `screen_items.png` : Carte « arrivée dans une région » (fady connus 2/5), billet de taxi-brousse, porte-monnaie.

## Godot

- `godot/fady_theme.tres` : thème Godot 4. Il couvre Button (5 états), PanelContainer (indigo), HSlider, CheckBox, Label, et trois variations de type : `ParchmentPanel`, `ThoughtBubble`, `SpeechBubble`.
- Les chemins supposent que le dossier du lot est copié dans `res://ui/fady/`.
- Règle le filtre de texture par défaut sur **Nearest** dans les paramètres du projet.
- **Je ne l'ai pas testé dans Godot** : vérifie-le à la première intégration.

## Textes des maquettes et points à vérifier

- « Tonga soa, zafiko » (« Bienvenue, mon petit-enfant ») : à faire relire.
- **Koperativa Lalana Mena** : nom de coopérative inventé. À vérifier qu'aucune vraie coopérative ne porte ce nom.
- Le prix du billet (25 000 Ar) et la somme du porte-monnaie sont des exemples.
- Le visage arraché est posé sur la photo du père, comme au lot 1. À toi de choisir qui.
- **Photo de Dadabe** : cadre en bois avec des coins de photo, sans bandeau noir. Je ne sais pas quel signe de deuil est juste pour une photo dans la famille. À préciser.
- Les liens supposés (Fara fille de Voahangy, Toky fils de Lalao) restent en pointillés, comme au lot 1.
- Le sous-titre de l'écran titre est un exemple à remplacer.