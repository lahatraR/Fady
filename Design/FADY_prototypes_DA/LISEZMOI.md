# FADY — prototypes de direction artistique (placeholders)

Images provisoires, pas des visuels finaux : l'art final sera fait par des artistes humains.

- `peint/svg` — 2D peinte, 128×128 (sols 512×512, sans couture). SVG sans filtres ni motifs : importables directement dans Godot 4.
- `pixel/svg` + `pixel/png` — pixel art HD, 32×32 (icônes 24×24, sols en tuiles 32×32). Dans Godot, régler le filtre de texture sur « Nearest ».
- `player.svg` = `player_down.svg` ; `player_left` est le miroir de `player_right`.
- Les sprites ont leur point d'ancrage aux pieds, vers (64, 116) en 128 px (soit (16, 29) en 32 px).
- `scenes/` — la scène de référence en 2 styles × jour / nuit / colère (1152×648).
- `palette/` — palette en .gpl (GIMP, Aseprite, Krita), .hex et tableau des rôles.
- `weave.svg` / `carve.svg` — motifs répétables (vannerie, bois sculpté) pour les cadres de l'interface.
