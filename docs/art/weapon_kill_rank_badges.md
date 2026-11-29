# Gemalte Killrang-Abzeichen

Generiert über Codex `image_gen` am 29.11.2026.
Stilreferenz: `assets/ui/weapon_mastery_badges.png` (nur Stil, bewusst Schilde statt runder Medaillen).
Original: `assets/ui/reference/weapon_kill_rank_badges_source.png` (1254 × 1254 RGBA).
Spielatlas: `assets/ui/weapon_kill_rank_badges.png` (1024 × 1024 RGBA, 2 × 2 Zellen).
Reihenfolge: Praktikant, Assistent, Oberarzt, Chefarzt. Packen wie bei den Meisterschaftssiegeln:
Alpha-Begrenzung je Quadrant mit 4 px Rand, auf maximal 432 px verkleinert, in 512-px-Zellen zentriert.
Auswahl über `WeaponKillRankIcons`. Geprüft bei 28 px (Karte) und 64 px.

## Prompt

Goal: Generate ONE painted transparent UI badge atlas for "Denti: Divine Dentistry": four lifetime weapon kill-rank badges. They sit next to the existing mastery seals (attached atlas: turquoise exam seal, bronze, silver, gold medals), so they must clearly read as a DIFFERENT family: not round medals, not bronze/silver/gold coins.

Context: The attached image `assets/ui/weapon_mastery_badges.png` is the STYLE reference only: glossy hand-painted cartoon finish, warm dark plum outlines, ivory highlights, clear dimensional materials. Do not copy its subjects.

Use the built-in image generation tool. Produce ONE square 1024 x 1024 transparent PNG sprite sheet, exactly 2 columns by 2 rows, four equal square cells, row-major order, a rising career ladder of a dental practice:
- TOP LEFT "Praktikant": a small mint-green enamel shield-shaped pin with a single ivory tooth and one small white plus sign; simple, humble.
- TOP RIGHT "Assistent": a pearlescent lilac-white shield badge with an ivory tooth crossed by a tiny toothbrush, two small notches/chevrons beneath.
- BOTTOM LEFT "Oberarzt": a polished golden shield crest with an ivory molar wearing a tiny golden crown, three chevrons beneath, small laurel sprigs at the sides.
- BOTTOM RIGHT "Chefarzt": the most splendid: a radiant golden-ivory crest with an ivory molar, glowing halo ring above it, small wings or rays behind, four chevrons, a few sparkles.
Same optical scale, coherent shield silhouette family, each centered in its own cell with at least 12 percent clear gutters. Bold readable forms that still read at 24 px and 64 px. Genuine transparent alpha outside the objects; no backdrop, checkerboard, grid lines, panels, text, letters, numerals, labels, haze or floor shadows.

