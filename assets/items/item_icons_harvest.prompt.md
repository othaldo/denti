# Honorar und Shop-Economy: gemalter Atlas

Tool: Codex CLI mit eingebauter Bildgenerierung, transparenter Hintergrund.
Stilreferenzen (unverändert): `assets/items/item_icons_synergy.png`, `assets/items/item_icons_economy.png`.

Ausgabe: `assets/items/item_icons_harvest.png`, 4 × 2 Zellen à 448 px, die letzte Zelle leer.
Reihenfolge: Zahnspardose, Goldkrone auf Raten, Zahngold-Hypothek, Vorsorgeplan,
Rabattmarken, Altgold-Ankauf, Glanzprämie. Codex hat die generierte Quelle
(`reference/harvest_icons_source.png`) mit mindestens 60 px Rand neu gepackt;
anschließend auf 1792 × 896 verkleinert.

Exakter Prompt:

```text
Paint one transparent PNG shop-icon atlas for Denti: Divine Dentistry. Use the two attached atlases as style references only. Match their bold dark-brown contours, soft painted gradients, warm ivory and gold, and glossy highlights. Give each item a distinct silhouette that reads at 48–64 px.

Use a 2048 × 1024 landscape canvas with four columns and two rows of invisible 512 px square cells. Center every motif in its cell, fitting all details and glints within the central 76% of its width and height. Leave clear transparent gutters. Align the three lower icons directly under the first three upper icons. Leave the entire lower-right cell transparent.

Top row, left to right:
1. Ivory molar-shaped savings bank with a clear slot on top and one gold coin dropping into it.
2. A golden dental crown shaped like a molar cap, with a blank paper price tag attached by a short string.
3. A heavy stack of gold teeth on a small velvet cushion with an unwritten scroll closed by a wax seal.
4. An ivory appointment calendar card with a gold tooth stamp and a small green sprout growing from its top.

Bottom row, left to right:
5. An open blue dental bonus booklet with round gold stamps containing tiny tooth symbols.
6. A small brass jeweller’s balance scale with old gold teeth on one pan and a few coins on the other.
7. A sparkling white molar with one bright star glint, wearing a ribbon with a round gold coin medal.
8. Empty.

Exactly seven motifs. No typography, letters, digits, labels, frames, grid lines, ground planes or backgrounds. Use genuine alpha transparency.
```
