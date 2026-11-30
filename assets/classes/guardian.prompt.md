# Auftrag an Codex: Bilder für den Hüter (Schildklasse)

**Status: erzeugt am 29.11.2026, eingebunden und bei Spielgröße geprüft.** Konzept: [docs/CLASS_GUARDIAN.md](../../docs/CLASS_GUARDIAN.md).

Mit dem eingebauten Bildgenerator (`image_gen.imagegen`,
`transparent_background: true`) erzeugen. Keine bestehenden Grafiken ersetzen.
Bei Spielgröße prüfen: Porträt und Laufmodell etwa 30–40 px im Kampf, Talent-Icons
28 px.

**Abgrenzung:** Der Frostwächter trägt schon einen **runden, eisblauen** Schild.
Der Hüter braucht einen klar anderen Schild: **hoch, gerundet, aus weißem Schmelz
mit Goldrand und einer Zahnspange** (silberne Brackets, goldener Bogendraht) quer
über der Front. Farben Elfenbein, Gold, Bronze und Weinrot, kein Eisblau. Der
Schild sitzt am **anatomisch linken Arm** und wird nach vorn gehalten, denn im Spiel
fängt er Treffer in Laufrichtung ab. Die rechte Hand ist eine leere Faust, ohne Waffe.

| Nr. | Ziel | Format |
| --- | --- | --- |
| 1 | `assets/classes/guardian_portrait.png` | quadratisch, RGBA, etwa 1254 × 1254 |
| 2 | `tools/art/guardian_turnaround_prototype.png` | 3 × 2 Zellen, 5 Ansichten, RGBA, 1536 × 1024 |
| 3 | `tools/art/guardian_east_turnaround_prototype.png` | 2 × 2 Zellen, 3 Ansichten nach rechts, RGBA, 1024 × 1024 |
| 4 | `assets/classes/guardian_talent_icons.png` | 8 × 3 Zellen à 192 px (1536 × 576), je Zeile Spalten 1–2 belegt |

Aus 2 und 3 erzeugt `tools/bake_denti_walk.py` das Laufmodell
`assets/denti/locomotion/guardian.png`. Wegen des einseitigen Schilds braucht der
Hüter eigene Ansichten nach Osten, wie Frostwächter und Spültechniker.

Stilreferenzen (nur Stil, nicht verändern):

- Denti-Identität: `assets/denti/denti_unarmed.png`
- Klassenporträts: `assets/classes/frost_warden_portrait.png`, `assets/classes/ember_portrait.png`
- Laufmodell-Layout: `tools/art/frost_warden_turnaround_prototype.png`, `tools/art/frost_warden_east_turnaround_prototype.png`
- Talent-Icons: `assets/classes/molar_talent_icons.webp`, `assets/classes/herb_druid_talent_icons.png`

---

## 1. Porträt

```text
Use case: stylized-concept. Input image 1 is the identity reference. Images 2 and 3 are style and composition references only. Create a new square painted game sprite and class-selection portrait on genuine transparent RGBA for Denti: Divine Dentistry. The Hüter (guardian) is the same cute squat ivory molar with round glossy dark eyes, rosy cheeks and two short ivory root feet, standing in a steady, determined but friendly guarding stance. It wears a rounded polished bronze half-helmet with a small ivory tooth-shaped crest on top (not a crown), and a short wine-red tabard with a small golden molar emblem. On its anatomical LEFT arm it holds a big TALL rounded tower shield, raised forward at its side: the shield face is glossy white enamel with a thick warm gold rim, and a row of small silver orthodontic brackets joined by a thin golden archwire runs horizontally across the middle, like dental braces. The right hand is an empty ivory fist. Palette ivory, gold, bronze, wine red; absolutely no ice blue and no round shield. One full-body centered figure, readable at 30px, bold warm plum-brown outline, warm glossy painted enamel highlights. No weapons, no other objects, no effects, no shadows or color outside the silhouette, no text. Keep the whole silhouette and transparent padding.
```

## 2. Laufmodell, fünf Ansichten

Referenzbild: das fertige Porträt aus Abschnitt 1.

```text
Use case: stylized-concept. Asset type: one transparent game sprite turnaround atlas for Hüter, a class in Denti: Divine Dentistry. Image 1 is the exact approved class artwork reference. Preserve the ivory molar, bronze half-helmet with small ivory tooth crest, wine-red tabard with golden molar emblem, and exactly one tall rounded white-enamel tower shield with gold rim and the silver brackets and golden archwire of dental braces across its face. The shield is permanently on the anatomical LEFT arm and held forward. From behind, show the plain back of the shield and its leather arm straps on the shield arm, the helmet back and the tabard back. Produce exactly FIVE distinct standing turn-around views in a regular 3-column by 2-row sprite atlas, six equal square cells on a 3:2 landscape canvas (1536x1024). Top row left to right: SOUTH (direct symmetrical FRONT face, shield on screen RIGHT), SOUTHWEST (clear front three-quarter looking toward screen LEFT, face shifted well left), WEST (strict left-facing SIDE PROFILE, only one eye on the left edge; the shield arm is the near side, so the shield is in the foreground covering the front of the body). Bottom row left to right: NORTHWEST (definitively three-quarter BACK, visibly turned away and left, zero eyes or mouth), NORTH (straight BACK, no face, shield on screen LEFT), sixth cell fully empty. All rotations are around the upright axis in 45-degree increments, from a slightly elevated gameplay camera (15 degrees), all at the same size and baseline. Same relaxed on-ground standing pose in every view, with TWO distinct short rounded ROOT FEET DOWN and clearly visible separately below the tabard and shield, even in the profile where one is farther away. Keep the short squat silhouette and warm glossy hand-painted finish, bold plum-brown outlines and highlights exactly like the reference. Center each complete, fully visible sprite with a clear transparent margin on every side of every cell. Genuine alpha transparency outside shapes, no backdrop, ground, cast shadow, text, labels, grid lines, or watermark. Five isolated sprite views of the same character, facing the specified directions in the specified order.
```

## 3. Laufmodell, Ansichten NO, O und SO

Referenzbild: das Atlasbild aus Abschnitt 2.

```text
Use case: stylized-concept. Create one transparent 1024x1024 PNG turnaround supplement for this exact Denti: Divine Dentistry class. Image 1 is the class's already approved sprite atlas. Maintain the same glossy cartoon rendering, hues, dark outlines, proportions and all existing costume details. Draw exactly three NEW standing views in equally sized quadrants of a crisp 2x2 square grid. TOP LEFT: NORTHEAST, rear three-quarter facing AWAY and SCREEN RIGHT (no face visible, show back). TOP RIGHT: EAST, strict SIDE PROFILE facing SCREEN RIGHT (only one eye at the far RIGHT edge of face). BOTTOM LEFT: SOUTHEAST, front three-quarter facing the viewer and SCREEN RIGHT (face shifted right, both eyes visible). BOTTOM RIGHT: completely empty transparent. All three rotated poses face to the RIGHT; show realistic handedness and occlusion as the same character turns. Same full body including both stubby root feet, constant height and scale across poses, standing at rest, slightly elevated gameplay camera, a transparent margin on all sides, center one figure in each cell. No clipping. Use real alpha zero outside the figures, no haze or glow outside the outlines, no background color, floor, cast shadow, grid lines, labels, arrows or extra elements. The tall white-enamel braces shield is permanently on the anatomical LEFT arm. Compare the reference FRONT pose (shield on screen RIGHT) and BACK pose (shield on screen LEFT). In all three eastern views the shield arm is the FAR side and the near RIGHT fist is bare in the foreground. NE (back-right): the back of the shield peeks out at screen LEFT behind the far arm. E (right profile): the shield is held forward on the far side, so its gold rim and front edge show at the leading RIGHT edge in front of the face, mostly occluded by the body. SE (front-right): the shield is on screen RIGHT of the face on the far arm, braces visible; the bare near fist is on screen LEFT in front of the body. Exactly one shield, keep the bronze helmet with tooth crest, wine-red tabard, golden emblem and ivory root feet.
```

## 4. Talent-Icons

Ein Bogen mit 3 Spalten × 2 Zeilen erzeugen (oben die drei Talente, unten die
drei Skills, jeweils in Ast-Reihenfolge), dann packen: **eine Atlaszeile pro
Ast**, das Talent in Spalte 1, den Skill in Spalte 2. Die übrigen Zellen bleiben
leer, bis Modifikatoren dazukommen.

| Atlaszeile | Ast | Spalte 1 (Talent) | Spalte 2 (Skill) |
| --- | --- | --- | --- |
| 1 | Spiegel | Breiter Schild | **Spiegelschild** |
| 2 | Stampfer | Schwerer Stoß | **Erdstoß** |
| 3 | Vorhut | Zähe Deckung | **Ramme** |

```text
Use case: stylized-concept. Create a NEW painted 2D video game sprite sheet for Denti: Divine Dentistry. The supplied talent atlases are a style reference ONLY. Match their warm ivory enamel, glossy gold and painted metal, saturated accent colors, warm directional highlights, slight brush texture, bold dark-brown outlines and chunky, toy-like three-dimensional shapes. Make exactly 6 symbols on a strict evenly spaced layout of THREE square columns and TWO square rows on a 3:2 canvas, reading left to right, top to bottom. Keep 25% clear space within each cell and every silhouette well inside its cell. Each object is large and unmistakable even at 28 pixels. Real clean transparent alpha background, no cast shadows, haze, backdrop glows, base plates, text, numbers, grid, borders or watermarks. The recurring object is the Hüter's tall rounded white-enamel shield with a gold rim and silver dental-braces brackets on a golden archwire; palette ivory, gold, bronze, wine red, no ice blue.
Top row, column 1 (Breiter Schild): the braces shield shown extra wide, with two short golden curved arrows pointing outward from its left and right edges.
Top row, column 2 (Schwerer Stoß): the shield thrusting forward to the right with bold bronze speed lines and a heavy impact star at its front edge.
Top row, column 3 (Zähe Deckung): the shield with a crack that is being sealed by a glowing golden filling, small sparkle on the repair.
Bottom row, column 1 (Spiegelschild, skill, most striking): the shield with a mirror-polished face reflecting a lime-green acid glob back along a curved golden arrow.
Bottom row, column 2 (Erdstoß, skill, most striking): the shield slammed down onto the ground, a ring-shaped bronze shockwave with cracked earth chunks radiating all around it.
Bottom row, column 3 (Ramme, skill, most striking): the shield charging to the right and shoving two small yellow plaque blobs ahead of it, with dust puffs behind.
```

---

## Ergebnis

Erzeugt mit dem eingebauten `image_gen.imagegen` und transparentem Hintergrund.
Die Originale liegen im Ausgabeordner `01a22947-b28e-7c41-b447-481503de5a1c`.
Alpha-Reste unter 8/255 wurden beim Übernehmen auf 0 gesetzt.

| Ergebnis | ImageGen-Quelle | Nachbearbeitung |
| --- | --- | --- |
| `assets/classes/guardian_portrait.png` | `exec-26e4cf46-c853-4955-a87a-fb2410977fee.png` | auf 768 × 768 verkleinert wie die übrigen Porträts |
| `tools/art/guardian_turnaround_prototype.png` | `exec-cab3dad7-bfe9-4f9f-8d92-c42a7a3260b3.png` | keine |
| `tools/art/guardian_east_turnaround_prototype.png` | `exec-a54a10c8-efb4-47aa-8792-abf8897e5d99.png` | keine (1254 × 1254 statt 1024, Raster passt) |
| `assets/denti/locomotion/guardian.png` | aus den beiden Ansichtsbögen | `python tools/bake_denti_walk.py guardian` |
| `assets/classes/guardian_talent_icons.png` | `exec-478b9701-5711-4b16-ad0f-04856102405a.png` | 3 × 2-Bogen auf 192-px-Zellen in den 8 × 3-Atlas gepackt |

Prompts: Abschnitt 1 unverändert. Für 2 bis 4 hat Codex den Prompts aus diesem
Auftrag einen Korrektursatz angehängt.

- **2:** Nur das Porträt als Referenz, echtes Alpha in jeder Zelle, mindestens 25 px
  Abstand, Westansicht mit genau einem Auge und dem Schild im Vordergrund.
- **3:** Bild 2 nur als Layout- und Blickrichtungsreferenz, alle Figurendetails aus
  Bild 1, leeres Viertel mit echtem Alpha.
- **4:** 512-px-Zellen mit 64 px Rand, Schildumriss wie im Porträt mit genau drei
  Brackets, nur Breiter Schild breiter.

---

## Nachtrag 30.11.2026: 15 weitere Talent-Icons

Der Baum wurde auf sieben echte Knoten je Ast erweitert. Codex hat drei Bögen mit
je 3 × 2 Zellen gemalt (Prompt-Grundlage: der Abschnitt-4-Stil, die bestehenden
sechs Hüter-Icons als Stilreferenz). Ausgabeordner
`01a22d06-c7f7-74c2-ad41-53fe21971b0d`:

| Bogen | ImageGen-Quelle | Motive (links oben nach rechts unten) |
| --- | --- | --- |
| A Spiegel | `exec-9d0be07d-13b3-473c-b4b8-b0db9c65eb0f.png` | Parade, Hochglanz, Kopfjäger, Splitterkante, Spiegelwand |
| B Stampfer | `exec-f293e5a4-7ec4-4d42-9802-c80c25538752.png` | Weiter Stoß, Nachbeben, Frühes Beben, Atempause, Zerreißprobe |
| C Vorhut | `exec-e3a17ec8-a617-44e4-bf7a-264b79759b35.png` | Dicker Schmelz, Schnelle Reparatur, Schneepflug, Sturmlauf, Rückendeckung, Unaufhaltsam |

Jedes Icon wurde auf seine Umrisse zugeschnitten, auf 150 px eingepasst und in
seine 192-px-Zelle gesetzt (Atlas `guardian_talent_icons.png`, Spalten 2–7 je
Zeile). Bei Rückendeckung ragte ein Rest des Nachbarmotivs in die Zelle; er wurde
abgeschnitten.

**Zähe Deckung neu:** Das alte Motiv (gerissener Schild mit Goldfüllung) glich
Schnelle Reparatur. Ersetzt durch einen Schild mit drei Dampffahnen und goldenem
Abwärtspfeil, einzeln erzeugt (`zaehe-deckung.png`, Thread `01a22d0f`).
