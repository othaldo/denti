# Build-Icons · Generierung

Am 28.11.2026 mit dem eingebauten OpenAI ImageGen und echter Alpha-Transparenz erzeugt.
Als Stilreferenzen dienten `assets/items/item_icons_synergy.png`,
`assets/items/item_icons_expansion_2.png` und `assets/items/item_icons_economy.png`.

Die unveränderte 4×4-Rohquelle (1254 × 1254 px) liegt unter
`assets/items/reference/item_icons_builds_source.png`. Das Spiel verwendet
`assets/items/item_icons_builds.png` mit 7 × 2 quadratischen Zellen à 256 px
(1792 × 512 px RGBA). Die 13 Motive sind in Leserichtung den Indizes 141 bis
153 zugeordnet. Die letzte Zelle ist transparent.

Beim Packen wurden vereinzelte Pixel mit Alpha 1 auf Alpha 0 gesetzt. Die
Schnitte in der Rohquelle verlaufen durch die transparenten Zwischenräume
bei x = 317, 632, 939 und y = 325, 618, 940. Jedes Motiv wurde auf seine
Alpha-Bounds zugeschnitten, proportional mit Lanczos auf maximal 194 × 194 px
verkleinert und mittig in seine Zelle gesetzt. Um jedes Motiv bleiben
mindestens 31 vollständig transparente Pixel Rand.

## Verwendeter Prompt

```text
Create one new painted 2D video game item icon sheet for Denti: Divine Dentistry. Derive the look from the three input atlases: image 1 is the primary style and scale reference, images 2 and 3 show the enamel and dental metalwork. Replace all subjects with the new list below. Use the same warm ivory enamel, saturated teal, luminous gold, soft dark burgundy outlines, rounded 3/4 cartoon silhouettes, dimensional hand-painted gradients and crisp highlights. Crisp detailed hand-painted sprites, clear silhouette readable at 48 pixels.

Use a square 4 by 4 production sheet, for repacking into a 7 by 2 game atlas. Exactly thirteen separate cutouts in reading order. In each row the four cell centers are x = 12.5%, 37.5%, 62.5%, 87.5%. The row centers are y = 12.5%, 37.5%, 62.5%, 87.5%. Provide genuinely transparent PNG alpha over the entire canvas outside the individual designs, no solid fill, pattern, tile, or ground shadow. Show no grid lines, letters, numbers, or captions. Each complete icon occupies at most 76% of its square cell, with ample margin on all sides even for parts and sparkles. All objects isolated, consistent visual size and weight, no icon overlaps. The last three cells of row four are completely empty alpha.

Row 1, left to right:
1. A cozy turquoise dentist's reclining chair with a visible headrest, a golden overhead inspection lamp, and one tiny saliva droplet on the armrest.
2. A small cloud of golden fairy dust with a clear emerald four-leaf clover that trails into one large bright gold critical-hit star. Bold clover and star shapes.
3. A weighty chunky dental drill handpiece with a massive brass head, a short curved drill tip, and a small hourglass attached to its handle.
4. An angled recognizable dental syringe with pale blue anesthetic fluid and three tiny sleepy pastel vapor spirals, without any letter forms.

Row 2, left to right:
5. One cheerful horizontal row of ivory teeth with a prominent missing front tooth and a concentrated golden gleam shining out of the gap. The dark gap is visible even at icon size.
6. One complete set of glossy upper-and-lower dentures in 3/4 view with two even ivory rows of teeth and a golden rim.
7. An ultra-thin polished porcelain veneer shell floating in front of and offset from one molar, the shell showing a fine hairline crack and a bright glint.
8. A tilted turquoise toothbrush tumbler with two ivory dice rolling out of it, tooth silhouettes as the pips.

Row 3, left to right:
9. A classic gleaming gold two-handled trophy cup with a large ivory molar seated inside and one small gold coin resting by the base.
10. A bold cross-section of a molar clearly exposing red glowing root canals, with one fine root canal file entering a canal.
11. A glossy pink children's adhesive bandage printed with an ivory tooth symbol, stuck diagonally over a small red heart.
12. An ivory molar engraved with four tally notches crossed by a fifth notch, wearing a red battle headband.

Row 4 leftmost cell:
13. A small gleaming gold crown pierced through its body by a silver hooked dental explorer probe, with a tiny victory glint. The other three cells of this row are empty.
```
