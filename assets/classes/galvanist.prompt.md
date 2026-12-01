# Auftrag an Codex: Bilder für den Galvanisten (Blitzklasse)

**Status: erzeugt am 01.12.2026, eingebunden.** Konzept: [docs/CLASS_GALVANIST.md](../../docs/CLASS_GALVANIST.md).

Sechs Aufträge liefen parallel, jeweils mit dem eingebauten Bildgenerator. Die Prompts stehen unten unverändert. Codex hat nichts ins Repository geschrieben; die Bilder wurden danach zugeschnitten und gepackt.

| Ergebnis | Quelle (Codex-Ausgabeordner) | Nachbearbeitung |
| --- | --- | --- |
| `assets/classes/galvanist_portrait.png` | `01a23389-1bbb-77c3…/exec-99c62119….png` | auf 768 × 768 verkleinert, Alpha unter 8 auf 0 |
| `tools/art/galvanist_turnaround_prototype.png` | `01a23389-1bbb-77c3…/exec-d9cec209….png` | Alpha unter 8 auf 0 |
| `tools/art/galvanist_east_turnaround_prototype.png` | `01a23389-1bbb-77c3…/exec-73cd1d62….png` | auf 1024 × 1024 verkleinert |
| `assets/denti/locomotion/galvanist.png` | aus beiden Ansichtsbögen | `python tools/bake_denti_walk.py galvanist` |
| `assets/weapons/element_forms/<leiter>/normal.png` (acht Leiter) | `01a23389-1bbb-7e40…/exec-17ff394d….png`, `01a23389-1bf0-7511…/exec-0f5b51cf….png` | je Zelle auf die Umrisse zugeschnitten, auf 458 px eingepasst, auf 512 × 512 zentriert |
| `assets/classes/galvanist_talent_icons.png` | `01a23389-1bc4-7951…/exec-4a72cb34….png`, `01a23389-1bbb-7661…/exec-6797cba6….png`, `01a23389-1bc5-7840…/exec-0d2f9d04….png` | je Symbol zugeschnitten, auf 150 px eingepasst, eine Atlaszeile pro Ast (8 × 3 Zellen à 192 px) |

Offen: Elementformen der Leiter (Feuer, Eis, Gift, Elektro, Blutung, Nässe), wie bei den übrigen Waffen.

---

## Porträt und Laufmodell

```text
Goal: Paint the class art for a new class "Galvanist" (lightning class) in Denti: Divine Dentistry: a class portrait and the turnaround sheets used to bake the 8-direction walk model.

Context:
- Concept: docs/CLASS_GALVANIST.md (read it). The Galvanist turns himself into a battery: two different metal fillings plus saliva make current in the mouth. He fights with electric dental devices ("Leiter") that are drawn separately in game.
- Attached reference images: 1 = assets/denti/denti_unarmed.png (identity), 2 = assets/classes/guardian_portrait.png (portrait style), 3 = tools/art/guardian_turnaround_prototype.png (5-view layout), 4 = tools/art/guardian_east_turnaround_prototype.png (east-views layout), 5 = assets/classes/rinser_portrait.png (an existing class that must NOT be confused with the Galvanist).
- Previous art orders for reference of tone and wording: assets/classes/guardian.prompt.md.

Character design (keep consistent in all images):
- Same cute squat ivory molar Denti with round glossy dark eyes, rosy cheeks, two short ivory root feet, a slightly mischievous mad-scientist grin.
- On top of the crown sit two shiny fillings like battery terminals: one gold, one silver amalgam, a tiny white-yellow spark arcing between them.
- A copper headband with a small copper lightning-rod antenna ending in a little glowing white-yellow ball.
- A short deep violet lab apron with copper rivets, and a coil of copper wire wound around the waist like a belt.
- Thick red insulating rubber gloves.
- Palette: ivory, copper, gold, deep violet/indigo, white-yellow electric glow. No blue water, no cap, no backpack tank (that is the Rinser).

Deliverables (use the built-in image generation tool, transparent background):
1. Portrait: square, genuine transparent RGBA, about 1254 x 1254. One full-body centered figure in a confident pose, holding up a gloved hand with a small crackle of white-yellow lightning between fingers. No weapon object. Readable at 30 px, bold warm plum-brown outline, warm glossy painted enamel highlights. No background, no shadow, no text.
2. Turnaround, five views (use your portrait from step 1 as the identity reference): 1536 x 1024, 3 columns x 2 rows of equal square cells. Top row: SOUTH (front), SOUTHWEST (front three-quarter to screen left), WEST (strict left profile, one eye). Bottom row: NORTHWEST (back three-quarter, no face), NORTH (straight back), sixth cell empty. Same size and baseline in every view, slightly elevated gameplay camera, relaxed standing pose with both root feet visible, empty gloved hands (no lightning, no objects), transparent margin in every cell, real alpha, no grid lines or labels.
3. East supplement (use step 2 as the reference): 1024 x 1024, 2 x 2 grid. Top left NORTHEAST (back three-quarter to screen right), top right EAST (strict right profile), bottom left SOUTHEAST (front three-quarter to screen right), bottom right empty. Same rules as step 2. The antenna stays on the head and the copper coil around the waist in every view.

Rules:
- Work in the current checkout on the current branch. Do not create worktrees, branches or commits.
- Do not write any files into the repository. Leave the generated PNGs where the image tool stores them.
- Never overwrite files in assets/denti/reference/ or any existing asset.
- End with a short report: the absolute path of every generated PNG and which deliverable it is, plus anything not done.
```

---

## Leiter 1–4

```text
Goal: Paint four new held weapons ("Leiter", electric dental devices) for the new lightning class in Denti: Divine Dentistry, as one transparent 2 x 2 sheet.

Context:
- Concept: docs/CLASS_GALVANIST.md, section "Leiter: eigene Waffenart" (read it).
- Attached style references (style only, do not copy objects): assets/weapons/element_forms/water_jet/normal.png, assets/weapons/element_forms/enamel_shield/normal.png. Every weapon in the game is a single 512 x 512 object, drawn diagonally with the grip lower-left and the business end upper-right, glossy warm cartoon dental style: ivory enamel bodies, gold and copper trims, bold dark plum-brown outline, warm highlights, chunky toy-like shapes.
- Lightning accent for all four: small white-yellow sparks and violet glow, used sparingly so the object stays readable.

Deliverable (built-in image generation tool, genuine transparent background):
One 1024 x 1024 PNG, a strict 2 x 2 grid of four equal 512 x 512 cells, one weapon centered per cell with at least 40 px transparent margin, all four at a comparable size and all oriented diagonally (grip lower-left, tip upper-right):
- Top left, PULPENTESTER (pulp tester, chain lightning, starter weapon): a pen-shaped electric pulp tester with an ivory body, copper bands, a tiny round dial window, a thin bent metal probe tip with a small white-yellow spark jumping off it, and a short coiled copper cable at the back end.
- Top right, IONENBUERSTE (ion toothbrush, crawling sparks): an electric toothbrush with an ivory handle and copper ring, its brush head glowing violet, three or four tiny sparks crawling off the bristles.
- Bottom left, ELEKTROTOM (electrosurgery handpiece, arc): a slim ivory surgical pen with one red button and a thin wire loop electrode at the tip glowing white-hot, a thin cable at the back.
- Bottom right, APEX-LOKATOR (apex locator, strike from above): a chunky handheld dental device with a small screen showing a simple tooth-root icon and a crosshair, a thin probe with a hooked lip clip, gold trims.
No letters, numbers or text anywhere. No background, floor, cast shadow, grid lines or labels.

Rules:
- Work in the current checkout on the current branch. Do not create worktrees, branches or commits.
- Do not write any files into the repository. Leave the generated PNG where the image tool stores it.
- Never overwrite any existing asset.
- End with a short report: the absolute path of every generated PNG, plus anything not done.
```

---

## Leiter 5–8

```text
Goal: Paint four new held weapons ("Leiter", electric dental devices) for the new lightning class in Denti: Divine Dentistry, as one transparent 2 x 2 sheet.

Context:
- Concept: docs/CLASS_GALVANIST.md, section "Leiter: eigene Waffenart" (read it).
- Attached style references (style only, do not copy objects): assets/weapons/element_forms/water_jet/normal.png, assets/weapons/element_forms/enamel_shield/normal.png. Every weapon in the game is a single 512 x 512 object, drawn diagonally with the grip lower-left and the business end upper-right, glossy warm cartoon dental style: ivory enamel bodies, gold and copper trims, bold dark plum-brown outline, warm highlights, chunky toy-like shapes.
- Lightning accent for all four: small white-yellow sparks and violet glow, used sparingly so the object stays readable.

Deliverable (built-in image generation tool, genuine transparent background):
One 1024 x 1024 PNG, a strict 2 x 2 grid of four equal 512 x 512 cells, one weapon centered per cell with at least 40 px transparent margin, all four at a comparable size and all oriented diagonally (grip lower-left, tip upper-right):
- Top left, IONTOPHORESE (static field pulse): a compact ivory device with two small electrode pads on short cables, one gold and one silver, and a little cup of glowing mint fluoride gel in the middle, a soft violet ring of static around it.
- Top right, KUGELBLITZ (ball lightning): a dental prophy handpiece (contra-angle polisher) whose rubber polishing cup holds a crackling white-yellow ball of lightning with violet edges.
- Bottom left, GOLDELEKTRODE (gold electrode, economy): a slender gold electrode wand ending in a shiny gold coin-shaped tip with a tooth emblem, small golden sparkles.
- Bottom right, BRAUSEBATTERIE (fizzy candy battery, risky sugar weapon): a big chunky battery made of pink-and-white striped candy, fizzing soda bubbles at the top, a copper terminal cap with a crackling spark.
No letters, numbers, plus/minus signs or text anywhere. No background, floor, cast shadow, grid lines or labels.

Rules:
- Work in the current checkout on the current branch. Do not create worktrees, branches or commits.
- Do not write any files into the repository. Leave the generated PNG where the image tool stores it.
- Never overwrite any existing asset.
- End with a short report: the absolute path of every generated PNG, plus anything not done.
```

---

## Talente Funkenkriecher

```text
Goal: Paint 8 talent icons for branch 1 "Funkenkriecher" (crawling floor sparks) of the new Galvanist class in Denti: Divine Dentistry.
Context:
- Concept: docs/CLASS_GALVANIST.md, section "Talentbaum: drei Äste" (read it). The Galvanist is a lightning class: crawling floor sparks (like Diablo's Charged Bolt), chain lightning jumping enemy to enemy, and a charge that builds while walking and is discharged by a dash.
- Attached style references (style only): assets/classes/guardian_talent_icons.png and assets/classes/molar_talent_icons.webp. Match their warm ivory enamel, glossy gold and painted copper, saturated accents, warm directional highlights, slight brush texture, bold dark plum-brown outlines and chunky toy-like 3D shapes.
- Recurring visual language for this class: white-yellow lightning with violet edges, copper wire and coils, a gold and a silver filling as battery poles, small yellow plaque blobs as enemies. Palette ivory, copper, gold, deep violet, white-yellow. No blue water drops (that is another class).

Deliverable (built-in image generation tool, genuine transparent background):
One 1024 x 1024 PNG with a strict 3 x 3 grid of equal square cells, reading left to right, top to bottom. Eight symbols in the first eight cells, the ninth cell (bottom right) completely empty. Keep 25 % clear space inside each cell and every silhouette well inside its cell. Each symbol is large and unmistakable at 28 pixels. No text, numbers, letters, grid lines, borders, base plates, backdrop glows, cast shadows or watermarks.

Rules:
- Work in the current checkout on the current branch. Do not create worktrees, branches or commits.
- Do not write any files into the repository. Leave the generated PNG where the image tool stores it.
- Never overwrite any existing asset.
- End with a short report: the absolute path of every generated PNG, plus anything not done.

Symbols in order:
1. Unruhe (sparks live longer): a single crackling white-yellow floor spark with a long zigzag trail behind it and a small copper hourglass.
2. Funkenflug (+1 spark per attack): three small sparks fanning out from a copper tip, the third one brighter with a tiny star.
3. Erdschluss (a spark that misses leaves a live spot): a spark diving into the ground and leaving a small glowing violet-yellow puddle of current.
4. Funkenschwarm (SKILL, most striking): a swarm of six sparks spreading toward three tiny plaque blobs.
5. Teilung (a spark splits on hit): one spark hitting a plaque blob and splitting into two smaller sparks.
6. Jäger (sparks home in): a spark curving along a golden arrow toward a plaque blob marked by a small crosshair.
7. Nachglühen (live spots last longer): a glowing current puddle on the ground with lingering sparkles and a small copper clock.
8. Gewitterboden (KEYSTONE, most striking): the ground covered in a web of crawling lightning cracks, sparks passing straight through two plaque blobs.
```

---

## Talente Kettenblitz

```text
Goal: Paint 8 talent icons for branch 2 "Kettenblitz" (chain lightning) of the new Galvanist class in Denti: Divine Dentistry.
Context:
- Concept: docs/CLASS_GALVANIST.md, section "Talentbaum: drei Äste" (read it). The Galvanist is a lightning class: crawling floor sparks (like Diablo's Charged Bolt), chain lightning jumping enemy to enemy, and a charge that builds while walking and is discharged by a dash.
- Attached style references (style only): assets/classes/guardian_talent_icons.png and assets/classes/molar_talent_icons.webp. Match their warm ivory enamel, glossy gold and painted copper, saturated accents, warm directional highlights, slight brush texture, bold dark plum-brown outlines and chunky toy-like 3D shapes.
- Recurring visual language for this class: white-yellow lightning with violet edges, copper wire and coils, a gold and a silver filling as battery poles, small yellow plaque blobs as enemies. Palette ivory, copper, gold, deep violet, white-yellow. No blue water drops (that is another class).

Deliverable (built-in image generation tool, genuine transparent background):
One 1024 x 1024 PNG with a strict 3 x 3 grid of equal square cells, reading left to right, top to bottom. Eight symbols in the first eight cells, the ninth cell (bottom right) completely empty. Keep 25 % clear space inside each cell and every silhouette well inside its cell. Each symbol is large and unmistakable at 28 pixels. No text, numbers, letters, grid lines, borders, base plates, backdrop glows, cast shadows or watermarks.

Rules:
- Work in the current checkout on the current branch. Do not create worktrees, branches or commits.
- Do not write any files into the repository. Leave the generated PNG where the image tool stores it.
- Never overwrite any existing asset.
- End with a short report: the absolute path of every generated PNG, plus anything not done.

Symbols in order:
1. Ableiter (+1 jump): a lightning bolt jumping between three plaque blobs in a chain, with a small extra bright bolt at the end.
2. Verlustarm (less loss per jump): a chain of two bolts of equal thickness with a small copper shield ring around the joint.
3. Zündfunke (first jump crits more often): a bolt leaving a copper probe tip with a bright golden star burst at its first hit.
4. Gabelblitz (SKILL, most striking): a thick bolt forking into two chains toward four plaque blobs.
5. Weite (longer jump range): a bolt stretching far across a wide gap, with golden range arrows at both ends.
6. Schlussknall (last jump explodes): the end of a chain bursting into a round white-yellow explosion.
7. Nervenreiz (struck enemies twitch and slow): a plaque blob jolted with zigzag shock lines and a small snail-shell slow marker.
8. Rückschlag (KEYSTONE, most striking): a bolt arcing out to two blobs and curving back to the first one in a loop, a heavy boss-like big blob in the middle.
```

---

## Talente Spannung

```text
Goal: Paint 8 talent icons for branch 3 "Spannung" (charge from walking, dash discharge) of the new Galvanist class in Denti: Divine Dentistry.
Context:
- Concept: docs/CLASS_GALVANIST.md, section "Talentbaum: drei Äste" (read it). The Galvanist is a lightning class: crawling floor sparks (like Diablo's Charged Bolt), chain lightning jumping enemy to enemy, and a charge that builds while walking and is discharged by a dash.
- Attached style references (style only): assets/classes/guardian_talent_icons.png and assets/classes/molar_talent_icons.webp. Match their warm ivory enamel, glossy gold and painted copper, saturated accents, warm directional highlights, slight brush texture, bold dark plum-brown outlines and chunky toy-like 3D shapes.
- Recurring visual language for this class: white-yellow lightning with violet edges, copper wire and coils, a gold and a silver filling as battery poles, small yellow plaque blobs as enemies. Palette ivory, copper, gold, deep violet, white-yellow. No blue water drops (that is another class).

Deliverable (built-in image generation tool, genuine transparent background):
One 1024 x 1024 PNG with a strict 3 x 3 grid of equal square cells, reading left to right, top to bottom. Eight symbols in the first eight cells, the ninth cell (bottom right) completely empty. Keep 25 % clear space inside each cell and every silhouette well inside its cell. Each symbol is large and unmistakable at 28 pixels. No text, numbers, letters, grid lines, borders, base plates, backdrop glows, cast shadows or watermarks.

Rules:
- Work in the current checkout on the current branch. Do not create worktrees, branches or commits.
- Do not write any files into the repository. Leave the generated PNG where the image tool stores it.
- Never overwrite any existing asset.
- End with a short report: the absolute path of every generated PNG, plus anything not done.

Symbols in order:
1. Reibung (charges faster): two little ivory root feet running with copper friction sparks behind them.
2. Kondensator (full charge lasts longer): a chunky copper capacitor cylinder glowing full of violet-yellow energy.
3. Akku (charge drains later when standing): a battery with a golden pause symbol made of two bars, holding its glow.
4. Entladung (SKILL, most striking): a dash streak along the ground with a wave of lightning rolling along it, hitting plaque blobs.
5. Polaritaet (metal items add charge): a gold filling and a silver amalgam filling with a bright arc of current between them.
6. Blitzableiter (overload becomes a shield): a copper lightning rod catching a bolt and turning it into a small golden shield.
7. Sammler (spark kills give charge back): a defeated plaque blob releasing a small spark that flies into a charge ring.
8. Hochspannung (KEYSTONE, most striking): an overcharged glowing charge ring around a molar silhouette, crackling over the top with a red warning glint.
```
