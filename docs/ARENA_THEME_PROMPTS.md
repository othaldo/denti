# Arena-Themes · Prompts und Ablage

Charge 1 wurde am 28.11.2026 mit dem eingebauten OpenAI ImageGen erzeugt. Die Spielgrafiken liegen unter
`assets/environment/themes/temple/` und `assets/environment/themes/pillow/`. Die
unveränderten PNG-Quellen liegen im jeweiligen Unterordner `source/`. Die Quelle des
gemeinsamen Partikelatlas liegt unter `assets/environment/themes/source/`.

## Ablage und Aufbereitung

| Spielgrafik | Quelle und Aufbereitung |
| --- | --- |
| `floor.png`, `void.png` | Linkes und rechtes Quadrat aus `materials_source.png`. Gegenüberliegende Kanten weich überblendet, beim Steppstoff nach Nahtphase ausgerichtet. Auf 2048 × 2048 und 1024 × 1024 Pixel hochskaliert und als RGB gespeichert. |
| `decals.png` | `decals_source.png`, 16 Motive in Leserichtung, mittig verpackt. Jede Zelle hat mindestens 28 transparente Pixel Rand. |
| `landmarks.png`, `props.png` | `scenery_source.png`. Die vier Motive der ersten Zeile bilden das 2×2-Raster der Wahrzeichen. Die nächsten sechs Motive bilden das 3×2-Raster der Requisiten. |
| `border_edge.png`, `border_corner.png` | `border_source.png` für den Tempel und freigestellte `border_cutout_source.png` für das Kissen. Die waagerechte Vorlage läuft als 1024×256-Kachel. Die linke obere Ecke übernimmt das Profil der Kante auf Gehrung (Tempel) bzw. als gerundeten Stoffwulst (Kissen). Goldkante und Kordel liegen auf der unteren Bildseite. |
| `particles.png` | `particles_source.png`. Fünf Motive in 64-Pixel-Zellen von links nach rechts: Goldstaub, Staubflocke, Zuckerglitzer, Säureblase, Kristallglitzer. |

Auf den Böden liegen die HSL-Helligkeiten bei 33,5–40,8 % (Tempel) und 31,6–38,6 %
(Kissen). Die Sättigung bleibt bei beiden unter 17 %. Decals und Wahrzeichen sind an
die jeweilige Grundfarbe angepasst. Die Alpha-Säume der Rohatlanten wurden beim
Packen bereinigt.

## Kontaktbilder

Die Kontaktbilder zeigen je vier Bodenkacheln mit Decals, Wahrzeichen, Außenfläche,
Rand und zwei Requisiten. Denti, der Zuckerwürfel und der rote Warnkreis haben
denselben Maßstab wie der Boden. Eine Welteinheit entspricht einem halben Pixel.

- [Zahntempel](screenshots/arena_theme_temple_sheet.png)
- [Unter dem Kissen](screenshots/arena_theme_pillow_sheet.png)

## Prüfung

Boden und Außenfläche wurden als 3×3-Kacheln geprüft, die Randkanten als 3×1.
Die PNGs haben an den Kachelgrenzen identische Randpixel. Die Alpha-Ränder
aller Atlaszellen und die Anschlüsse der Randstücke wurden geprüft.

Die native Vorschau in Godot 4.7.2 lädt beide Themes. Am oberen linken
Eckstoß zeichnet Godot in der Vorschau eine dunkle Pixelspalte. Die
Randpixel der betroffenen PNGs stimmen überein. Die fünf Arena- und
Story-Tests waren erfolgreich. Die Sichtprüfung bei hoher Warnungsdichte
im Kampf steht vor Charge 2 noch aus.

## Verwendete Prompts

### Zahntempel · Marmor und Außenstein

Quelle `assets/environment/themes/temple/source/materials_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/environment/dental_arena_floor.png`
2. `assets/items/item_icons_builds.png`

```text
Create a production texture pair for Denti: Divine Dentistry's Zahntempel. Reference image 1 shows the current game's painted temple materials. Reference image 2 is a paint finish reference. Hand-painted 2D cartoon dental fantasy with soft dimensional material shading and crisp painted surface detail. Strict orthographic view straight down onto a horizontal surface, like an overhead map. No front faces, horizon, isometric projection, text, letters, characters, or enemies.
Two adjacent SQUARE material swatches side by side on a 2:1 landscape canvas. The dividing line is exactly at the midpoint. Left is the inside arena floor, right is the outside material. They meet edge to edge with no padding, dividing rule, label, frame, or shadow. Both squares fill their full area and are independently seamless in X and Y. Same material at each pair of opposite edges of each swatch so they can repeat. Even diffuse overhead lighting from edge to edge. No overall gradient, vignette, center, large bright patch, or featured element. The LEFT swatch must stay about 36% HSL lightness (local variation at most 8 percentage points) and below 22% saturation, slightly breaking up close gameplay surfaces without distracting from glowing particles and small sprites. RIGHT swatch visibly darker than left. Render the source as wide and high resolution as available.
LEFT: a single quiet slab of muted grey-blue enamel marble, subtly polished, with fine sparse, slightly broken pale grey micro-veining and small stone wisps. No pavers, checkerboard, broad shapes, pillars, props, borders, inlays or emblems. At most a trace of one very thin dull muted champagne-gold hairline repair in a remote area, with little value contrast. Keep colors close to slate blue-grey, with no reds, oranges, cyan, picturesque veins, specks of light or saturated colors.
RIGHT: dark polished charcoal-blue temple stone with exceptionally restrained mineral mottling, subtle soft cloudy pencil grain, dark indigo-grey. No dramatic marbling, props, shiny metallic streaks, seams, floor divisions, or brighter patches.
```

### Zahntempel · Decals

Quelle `assets/environment/themes/temple/source/decals_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/items/item_icons_builds.png`
2. `assets/environment/dental_arena_floor.png`

```text
Create 16 new overhead floor decals for the Zahntempel level in Denti: Divine Dentistry. Image 1 shows the painted sprite finish. Image 2 shows marble, enamel, wax and temple atmosphere. Derive a quieter dirty-muted environment finish, outside the style of bright loot. Hand-painted 2D cartoon dental fantasy with soft dimensional material shading and crisp painted surface detail. Strict orthographic view straight down onto a horizontal surface, like an overhead map. No front faces, horizon, isometric projection, text, letters, characters, or enemies.
Make one transparent RGBA production sheet for muted floor decals in a 2D arena. Exactly sixteen separate motifs arranged on a precise 4 x 4 square grid, with center coordinates 12.5%, 37.5%, 62.5%, 87.5% on both axes. Each complete motif fits inside 70% of its cell. Empty space has true alpha, with no opaque color, checkerboard print, grid, frames, or repeating shadows. Use soft edges and local shadows closely bound to each tiny subject. Distinct motifs can be dark and dimly readable, not inventory loot, never a glowing item or danger marker. No duplicate filler. Read left to right top to bottom.
Row 1: (1) two dusty broken bluish-ivory enamel chips; (2) fine shallow short grey marble crack; (3) branching thin three-arm slate crack; (4) small flattened charcoal incense ash smudge.
Row 2: (5) small flattened tarnished antique-gold droplet; (6) little cluster of dull scattered gold dust grains, no star shimmer; (7) one muted dusty-plum fallen petal; (8) two small muted mauve petals together.
Row 3: (9) short loop of fine used dental floss lying flat in muted off-grey; (10) small broken fragment of tarnished gold inlay in a slate chip; (11) a small flat translucent beige candle wax puddle; (12) a tiny scuffed tooth imprint in blue-grey marble dust, with no face.
Row 4: (13) soft diffuse dark blue-grey marble mineral stain; (14) soft diffuse faint lighter blue-grey marble stain; (15) one chipped shallow triangular marble corner flake; (16) tiny dull tooth-shaped champagne-metal inlay in worn grey stone.
Make the two marble stains transparent at their edges and irregular, with no circles or rings.
```

### Zahntempel · Wahrzeichen und Requisiten

Quelle `assets/environment/themes/temple/source/scenery_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/denti/reference/denti-initial.png`
2. `assets/items/item_icons_builds.png`
3. `assets/environment/themes/temple/source/materials_source.png`

```text
Hand-painted 2D cartoon dental fantasy for Denti: Divine Dentistry. Strict orthographic view directly from overhead onto the horizontal floor, no side view, no horizon, no isometric axes. Rounded toy-like shapes with painted material and soft shadows. No text, letters, labels, people, or enemies. Image 1 sets the soft enamel and painted contours of Denti's world. Image 2 shows paint and gold finish. Image 3 provides the new slate-blue arena floor on the LEFT and dark temple stone on the right. These are art references only. Make one transparent RGBA sheet with ten isolated cutouts in a precise 4-column by 3-row grid. The canvas is 4:3, square logical cells. Transparent background and generous separator gutters, with no mark, gridline, labels, printed transparency or colored backdrops. Center each piece and keep every pixel and shadow within 75% of its own square. The four flat in-arena LANDMARKS fill all four cells of row 1. These are painted into the surface, with feathered alpha, muted colors, deliberately low contrast and soft detail, never emit light at their edges. The six richer OUTSIDE PROPS fill all four cells of row 2 and the first two cells of row 3. These have stronger colors, crisp edges, short soft shading, small enough to see each object entirely and exactly from above. Leave the last two cells completely empty transparent.
ROW 1: (1) a shallow round tooth mosaic in muted blue-grey marble, barely visible mortar, faint tooth shape in the same range of grey; (2) a short flat dusty indigo prayer rug with small dull grey-gold tassels and a simple quiet woven border; (3) a worn round drain grille fitted flush to the surface, smoky gunmetal and desaturated grey-blue with thin understated slit pattern; (4) a low contrast sun inlay in blue-grey marble and dull cool champagne grey metal, simple subtle radial shape without rays of light.
ROW 2: (5) overhead round pedestal column designed as a decorative capped toothpaste tube with tooth relief and enamel rings; (6) shallow round antique gold offering bowl with a few golden tooth coins inside; (7) small group of three cream candles, overhead circles of wax surrounding tiny warm flames on a bronze dish; (8) a lying toothbrush statue on a compact blue marble plinth, top-down bristle head visible, ivory and warm gold.
ROW 3: (9) round bronze incense censer with pierced lid and an understated curling trace of incense smoke; (10) ceramic flower bowl with dusty pink petals and dark sage greenery from above. Then two entirely transparent cells.
```

### Zahntempel · Rand

Quelle `assets/environment/themes/temple/source/border_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/environment/dental_arena_floor.png`
2. `assets/environment/themes/temple/source/materials_source.png`
3. `assets/items/item_icons_builds.png`

```text
Hand-painted 2D cartoon dental fantasy for Denti: Divine Dentistry. Strict orthographic view directly from overhead onto the horizontal floor, no side view, no horizon, no isometric axes. Rounded toy-like shapes with painted material and soft shadows. No text, letters, labels, people, or enemies. Image 1 shows the old temple stone and dental ornament material. Image 2 is the new blue-grey interior marble and dark cool outside stone. Image 3 gives gold and enamel brushwork. Use them as style references. Create ONLY a single straight horizontal top border for a modular 2D game arena. The arena floor lies below the bottom edge of the strip and the outside beyond the upper edge. Texture must run off BOTH the left and right canvas sides at the same vertical position, with no end caps, turning corners, vertical sections or fade-out on the ends. The band should occupy the lower roughly 75% of a wide 4:1 transparent canvas. The upper unused area is transparent. The continuous walkable-side lip is near the bottom and perfectly level across all x. Have the same material profile at the two ends so that it is repeatable indefinitely to the left and right without any periodic brightness gradient. No floor or moat pictured. No text, grid, objects off the strip, or drop shadow outside the painted band.
Paint a low continuous temple marble plinth, cool soft blue-grey polished marble top, one narrow warm antique gold trim on the perfectly straight lower inside lip, subtle veining, shallow scale. Two or three well-separated tiny dull ivory tooth reliefs set in the top face as flat decorative inlay, well away from the ends. Leave the top side beyond the band clear. No posts or large blocks, no stairs. Quiet readable silhouette.
```

### Kissen · Steppstoff und Nachtdecke

Quelle `assets/environment/themes/pillow/source/materials_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/environment/dental_arena_floor.png`

```text
Create a production texture pair for Denti: Divine Dentistry's Under the Pillow arena. Reference image 1's leftmost quarter shows this chapter's textile material and mood. Reference image 2 only shows the game's hand painted materials. Hand-painted 2D cartoon dental fantasy with soft dimensional material shading and crisp painted surface detail. Strict orthographic view straight down onto a horizontal surface, like an overhead map. No front faces, horizon, isometric projection, text, letters, characters, or enemies.
Two adjacent SQUARE material swatches side by side on a 2:1 landscape canvas. The dividing line is exactly at the midpoint. Left is the inside arena floor, right is the outside material. They meet edge to edge with no padding, dividing rule, label, frame, or shadow. Both squares fill their full area and are independently seamless in X and Y. Same material at each pair of opposite edges of each swatch so they can repeat. Even diffuse overhead lighting from edge to edge. No overall gradient, vignette, center, large bright patch, or featured element. The LEFT swatch must stay about 36% HSL lightness (local variation at most 8 percentage points) and below 22% saturation, slightly breaking up close gameplay surfaces without distracting from glowing particles and small sprites. RIGHT swatch visibly darker than left. Render the source as wide and high resolution as available.
LEFT: an even field of slightly rumpled, very low-relief quilted fabric in muted dusty lavender and blue-grey, with many SMALL close-spaced stitched lozenges across the square, as if drawn by a soft blunt pencil. About fourteen small quilt diamonds from left to right, slight irregularity in softness, flat seams near the same value as base fabric and just a few tiny dim matching sew-on buttons. Large subtle noise only. Tiny shallow tufting, no high-contrast grid or embossed pillows. Textured enough to read as cloth at game size. No shiny highlights, linear bright seams, deep creases, or surrounding edge decoration.
RIGHT: darker ink-blue soft night blanket with a quiet very fine textile weave and shallow, irregular folds running through the entire texture. Low amplitude soft painterly darker troughs, no specular spots, isolated silhouettes, stars or big folds. A different unquilted material that contrasts in texture without a bright motif.
```

### Kissen · Decals

Quelle `assets/environment/themes/pillow/source/decals_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/items/item_icons_builds.png`
2. `assets/story/chapter_cards.png`

```text
Create 16 new overhead floor decals for the Under the Pillow level in Denti: Divine Dentistry. Image 1 shows the sprite paint finish. Image 2's leftmost quarter provides the bedroom materials and shapes. Derive a quieter dusty-muted environment finish, with muted twilight material colors. Hand-painted 2D cartoon dental fantasy with soft dimensional material shading and crisp painted surface detail. Strict orthographic view straight down onto a horizontal surface, like an overhead map. No front faces, horizon, isometric projection, text, letters, characters, or enemies.
Make one transparent RGBA production sheet for muted floor decals in a 2D arena. Exactly sixteen separate motifs arranged on a precise 4 x 4 square grid, with center coordinates 12.5%, 37.5%, 62.5%, 87.5% on both axes. Each complete motif fits inside 70% of its cell. Empty space has true alpha, with no opaque color, checkerboard print, grid, frames, or repeating shadows. Use soft edges and local shadows closely bound to each tiny subject. Distinct motifs can be dark and dimly readable, not inventory loot, never a glowing item or danger marker. No duplicate filler. Read left to right top to bottom.
Row 1: (1) small tarnished gold coin stamped with a star, flat; (2) two overlapping matching star coins, flat; (3) a small crumb of popcorn in a tooth shape without a face, dim off-white; (4) one small grey lavender fuzz clump.
Row 2: (5) one small soft blue-grey feather lying flat; (6) two small flattened feathers; (7) two dull beige crumbs; (8) loose curling navy sewing thread with a break.
Row 3: (9) small mauve fabric sewing button with two holes; (10) soft tiny crease shadow on lavender cloth with feathered transparent ends; (11) irregular flat dusty grey cloth stain fading into alpha; (12) tiny matte faded brass star-shaped flat sequin.
Row 4: (13) a small loose fabric tassel in desaturated plum and grey; (14) a miniature grey-violet ball of yarn with a short loose end; (15) a small, flattened dim beige milk droplet on cloth; (16) very tiny star-shaped dust lint with loose textile fibers.
```

### Kissen · Wahrzeichen und Requisiten

Quelle `assets/environment/themes/pillow/source/scenery_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/items/item_icons_builds.png`
3. `assets/environment/themes/pillow/source/materials_source.png`

```text
Hand-painted 2D cartoon dental fantasy for Denti: Divine Dentistry. Strict orthographic view directly from overhead onto the horizontal floor, no side view, no horizon, no isometric axes. Rounded toy-like shapes with painted material and soft shadows. No text, letters, labels, people, or enemies. Image 1's left quarter shows the bedroom at night and the cyan heart-shaped gilded portal shape. Image 2 shows painted outlines, enamel and gold finish. Image 3 gives the new muted slate-lavender quilt and dark ink-blue blanket. These are art references only. Make one transparent RGBA sheet with ten isolated cutouts in a precise 4-column by 3-row grid. The canvas is 4:3, square logical cells. Transparent background and generous separator gutters, with no mark, gridline, labels, printed transparency or colored backdrops. Center each piece and keep every pixel and shadow within 75% of its own square. The four flat in-arena LANDMARKS fill all four cells of row 1. These are painted into the surface, with feathered alpha, muted colors, deliberately low contrast and soft detail, never emit light at their edges. The six richer OUTSIDE PROPS fill all four cells of row 2 and the first two cells of row 3. These have stronger colors, crisp edges, short soft shading, small enough to see each object entirely and exactly from above. Leave the last two cells completely empty transparent.
ROW 1: (1) flat hand-sewn slate-violet fabric mending patch, stitches barely lighter than the surface; (2) a short partially unzipped fabric zipper with a shallow shadow between its two sides, quiet tarnished metal and grey-blue fabric; (3) a low flat small spread of matte tarnished star-stamped coins, faded antique gold-grey, subdued values; (4) a very soft irregular diffuse feathered spot of cool slate-lavender moonlight with lots of alpha, no moon shape or hard edges.
ROW 2: (5) one ochre-brown plush teddy bear paw with soft pads and stitches, just the toy paw; (6) one soft plum-and-ivory striped sock lying flat with visible cuff and heel; (7) a violet cushion with warm gold crescent moon embroidery and small violet piping seen directly from above; (8) round blue and gilt toy alarm clock lying flat on its back so the blank dial with simple tick marks and hands faces upward, with no numbers or letters.
ROW 3: (9) a short clear glass full of milk, seen directly down over the round glowing ivory liquid surface and a small painted glass rim; (10) an ornate golden heart-shaped portal inset flat, filled with a cyan spiral of magic like the first reference card. Then two entirely transparent cells.
```

### Kissen · Rand

Quelle `assets/environment/themes/pillow/source/border_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/environment/themes/pillow/source/materials_source.png`
3. `assets/items/item_icons_builds.png`

```text
Hand-painted 2D cartoon dental fantasy for Denti: Divine Dentistry. Strict orthographic view directly from overhead onto the horizontal floor, no side view, no horizon, no isometric axes. Rounded toy-like shapes with painted material and soft shadows. No text, letters, labels, people, or enemies. Image 1's left quarter shows the shaded plush quilt material. Image 2 gives the new grey-violet quilt inside and ink-blue cloth outside. Image 3 shows soft painted material and outlines. Use them as style references. Create ONLY a single straight horizontal top border for a modular 2D game arena. The arena floor lies below the bottom edge of the strip and the outside beyond the upper edge. Texture must run off BOTH the left and right canvas sides at the same vertical position, with no end caps, turning corners, vertical sections or fade-out on the ends. The band should occupy the lower roughly 75% of a wide 4:1 transparent canvas. The upper unused area is transparent. The continuous walkable-side lip is near the bottom and perfectly level across all x. Have the same material profile at the two ends so that it is repeatable indefinitely to the left and right without any periodic brightness gradient. No floor or moat pictured. No text, grid, objects off the strip, or drop shadow outside the painted band.
Paint a continuous thick plush edge of a pillow above the arena, seen directly overhead. Silky muted indigo-lavender fabric, soft shallow fabric folds, a thin antique-gold braided cord piping on the perfectly straight lower inside lip, two small muted-gold and plum thread tassels extending upward toward the outside from the top side of the band, well away from the ends. Soft chunky fabric with believable thread stitches, little contrast at the ends, the edge lower lip and cord stay perfectly continuous. No visible ends or rounded caps.
```

### Kissen · Freistellung der Randkante

Quelle `assets/environment/themes/pillow/source/border_cutout_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/environment/themes/pillow/source/border_source.png`
2. `assets/environment/themes/temple/source/border_source.png`

```text
Precisely edit image 1, the horizontal purple quilted pillow border with two upright tassels and gold bottom cord. Remove every part of the milky white and gray backdrop around the border. The original has a translucent white sheet outside the sprite, especially above the pillows and below the piping, which must be ZERO alpha, not white or light grey. Use image 2 (the temple strip) to show how all empty space should be transparent, but keep the PILLOW strip's quilted purple cloth, stitches, two warm antique-gold and plum tassels and narrow gold rope, its flat straight bottom and its continuous horizontal strip reaching all the way through both side edges. Image 2 is only a transparency reference. Preserve the top-down orthographic perspective and the same width-to-height ratio and subject position as image 1. The only pixels with alpha should be the painted purple cloth and its outline, the two tassels and the bottom rope. Clean isolated product cutout with real RGBA alpha. No floor, canvas, shadows, strokes, haze, outside fabric, labels or end caps.
```

### Gemeinsamer Partikelatlas

Quelle `assets/environment/themes/source/particles_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/items/item_icons_builds.png`
2. `assets/story/chapter_cards.png`

```text
Create an RGBA production sheet of exactly five isolated tiny environmental particles for the painted 2D game Denti: Divine Dentistry at 8 to 24 pixels on screen. Image 1 provides painted sparkles and materials, image 2 provides each chapter's palette. Strict isolated overhead symbols on real transparent alpha. Use a precise 3-column by 2-row sheet, six equal square cells. Leave ample transparent padding and the last cell completely empty. No text, grid or shared shadows. Each particle is a single close group with a clear silhouette, hand-painted soft shading, clean alpha and minimal detail.
Top row from left to right: (1) a single tiny amber gold mote of temple dust with a soft warm edge and perhaps two very small closely spaced tiny dust grains, no large star; (2) a delicate cool pale lavender dust flake like very soft textile lint, with a tiny short soft diffuse edge, no snowflake geometry; (3) a tiny sugary champagne-pink shard glint with crystalline core, small and sweet.
Bottom row from left to right: (4) one small lime-green rising acid bubble, a translucent circular body with curved highlight and no splash; (5) a small lilac-violet crystal glint with a little amethyst core; (6) empty alpha.
```

## Umrandung aus Einzelobjekten

Nachauftrag vom 28.11.2026 für Zahntempel und Kissen.
Mit dem eingebauten OpenAI ImageGen erzeugt. Die unveränderten PNG-Quellen liegen
unter `assets/environment/themes/<id>/source/`. Die fertig gepackten Atlanten
liegen direkt im Theme-Ordner.

| Grafik | Raster | Ausschnitt und Aufbereitung |
| --- | --- | --- |
| `boundary.png` | 2048×1024 px, 4×2 | Acht Randobjekte in Leserichtung. Die breiten Füße sitzen mittig acht Pixel über der unteren Zellkante. Zum Fuß hin ist die Schattierung dunkler. |
| `boundary_corner.png` | 1024×512 px, 2×1 | Zwei Eckgruppen in Leserichtung mit Fuß unten links. Für das Kissen wurden die Stoffkonturen in einem zweiten Durchgang abgerundet. |
| `details.png` | 1024×1024 px, 4×4 | Sechzehn Bodendetails in Leserichtung, mittig auf transparenten Zellen. Die Tonwerte orientieren sich an der jeweiligen Bodentextur. |

Die Kontaktbilder zeigen alle acht Randobjekte und beide Eckgruppen überlappend an
einer Wand. Denti ist 60 Pixel groß bei einem Pixel pro Welteinheit.

- [Umrandung Zahntempel](screenshots/arena_boundary_temple_sheet.png)
- [Umrandung Unter dem Kissen](screenshots/arena_boundary_pillow_sheet.png)

Godot 4.7.2 importiert und zeigt beide Umrandungen. Der Importtest hat die
Atlasgrößen und die von Godot platzierten Randobjekte und Bodendetails
für beide Themes geprüft. Vier Story-Tests bestehen. Der bestehende Test
`arena_themes` meldet zwei Fehler im Fallback-Szenario. Er setzt bei zwei
Prüfungen fehlende Randgrafiken für den Tempel voraus. In einer temporären
Testkopie, die fehlende Grafiken an diesen beiden Stellen gezielt simuliert,
bestehen beide Prüfungen.

### Zahntempel · Randobjekte

Quelle `assets/environment/themes/temple/source/boundary_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/environment/dental_arena_floor.png`
2. `assets/denti/reference/denti-initial.png`
3. `assets/items/item_icons_builds.png`

```text
Hand-painted 2D environment sprites for Denti: Divine Dentistry. Slightly oblique overhead game-camera view, looking down at the tops and fronts with a consistent angle. Upright screen silhouettes. Whimsical painted cartoon materials, rounded readable forms, subdued highlight values, soft internal shading, detailed with brushwork. No horizon, landscape, background scenery, text, letters, numerals, sticker outline, floor patch, pedestal under the group, floating glow, bloom, or external cast shadow. True PNG alpha outside the painted objects.
Image 1 provides Denti's temple marble, tarnished filigree and foliage colors. Images 2 and 3 establish the soft painted style. Create lush individually useful silhouettes as seen around a worn dental sanctuary. Palette: slate blue-gray stone, antique muted gold and ivory, deep fern and moss green, occasional dusty crimson fabric or blossoms. Make EXACTLY 8 different modular wall objects on a precise four column by two row sheet, eight equal square cells on a 2:1 canvas. Each object grows up into the playable floor from the bottom of its own cell. Each is a single composite object with a low, organic, CONNECTED WIDE FOOT nearly filling the cell width and an uneven, narrower upper silhouette. Keep the bulky visual weight in the lower half. Darker deeper colors at the root, somewhat lighter painted tips. Several overlapping elements of the same motive are allowed to form the broad base. No rectangle or straight baseline; rough rounded bottom silhouette, taper at both ends as though neighboring modules could overlap. At least 4% clear outer padding to isolate each object from the next cell, including the lower foot. Leave no object outside a cell. Compose so that the top can gently sway around the foot, with leaves, fabric, flames or smoke clearly defined where appropriate.
Row 1 left to right: (1) squat broken marble column stump, lower chipped masonry nestled in rooted dark ivy, hanging ivy with irregular leafy tips; (2) a broad, tightly grouped cluster of tall ivory temple candles of varied heights, joined at their feet by candle wax and a few short candles, tiny flame tips; (3) squat bronze incense vessel nestled in a dense mass of little rounded charcoal and incense sticks, side scroll handles and subtle painted curling smoke rising vertically; (4) wide heavy drape fragment of overlapping burgundy altar banner folds gathered at the dark bottom, the fabric folds and loose fringed ends grow upward at different heights.
Row 2 left to right: (5) broad dark stone planter with overhanging dusty mauve flowers and long dark leaves, the hand-painted leaf skirt flares along the base; (6) capped toothpaste-tube pillar with subtle tooth relief and dark leafy or broken-stone foot support, warm gold piping, no print; (7) broad asymmetric pile of big grey-blue marble rubble with moss growing among the rocks, low flared dark stones below; (8) broad ceramic urn with arching fronds in varied lengths, squat wide stone belly flanked by overlapping low greenery. All eight motifs stand on their own organic low material, with empty alpha around them.
```

### Zahntempel · Eckgruppen

Quelle `assets/environment/themes/temple/source/boundary_corner_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/environment/dental_arena_floor.png`
2. `assets/denti/reference/denti-initial.png`
3. `assets/items/item_icons_builds.png`

```text
Hand-painted 2D environment sprites for Denti: Divine Dentistry. Slightly oblique overhead game-camera view, looking down at the tops and fronts with a consistent angle. Upright screen silhouettes. Whimsical painted cartoon materials, rounded readable forms, subdued highlight values, soft internal shading, detailed with brushwork. No horizon, landscape, background scenery, text, letters, numerals, sticker outline, floor patch, pedestal under the group, floating glow, bloom, or external cast shadow. True PNG alpha outside the painted objects.
Images 1–3 establish a warm dental-temple palette of slate marble, aged brass, ivory and hand-painted foliage. Colors are moody near the foot, soft candle ivory and green at the tips. Exactly TWO distinct isolated clusters SIDE BY SIDE on a precise two column by one row sheet, each in its own equal square cell on a wide 2:1 transparent canvas. Each cluster is a compact corner grouping that can cap two overlapping rows of modular objects. The widest darkest grounded mass sits toward the LOWER LEFT of its square, near the left and lower edges with a small transparent separating gutter. It rises up and fans RIGHT into uneven lighter tips. Both clusters are densely layered and complete, isolated by true alpha. Do not place anything in the gutter.
LEFT: a dense ruined marble column group nestled in deep ivy, with two fractured columns of differing height, stone rubble, green hanging stems, and three tall lit wax candles tucked between them. The broad mass is low at the left, leafy tips extend upward and right.
RIGHT: two overlapping low blue-grey ceramic planters and a broken stone urn full of overhanging dusty rose blooms, dark green leaves and a couple of slender fronds. The forms gather low and left and flare upward and right. Grounded masses of the objects form the silhouette, surrounding space stays transparent. Tiny candle flames only, no illumination outside the sprites.
```

### Zahntempel · Bodendetails

Quelle `assets/environment/themes/temple/source/details_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/environment/themes/temple/floor.png`
2. `assets/environment/dental_arena_floor.png`

```text
Strict top-down hand-painted tiny material marks for the blue-grey enamel marble in Denti: Divine Dentistry's Zahntempel. Image 1 is its current playable floor material and palette. Image 2 only illustrates the old game's painted stone texture. Match the subtle cool stone grain, with occasional dulled traces of antique gold, moss, or wax. Create a transparent RGBA atlas source of 16 tiny variations of ground texture in a precise 4×4 square grid. Center one tiny mark in every cell, in reading order, with generous clear padding. Every design is a thin fragment of texture that blends into a quiet game floor. Strong enough to see the painted reference marks on alpha and designed for later tone-on-tone color grading. Keep the footprint irregular and use soft alpha feathering, narrow shallow textures, and delicate broken lines. No global backdrop, artificial haze, grid, letters, shine, coins, loot, creatures, faces, symbols, icons, solid square patches, shadows under marks, or any star or gem shape. The floor image is a material and color reference, not a background to draw.
Row 1: (1) short fine diagonal marble vein fragment; (2) tiny wispy branching vein; (3) short discontinuous double vein; (4) small cloudy mineral streak, irregular.
Row 2: (5) tiny flattened puff of grey dust; (6) a thin scatter of grey grit; (7) a few extremely small muted dull gold mineral crumbs; (8) two faded gold crumbs with soft edges.
Row 3: (9) short crooked hairline crack; (10) short narrow three-armed hairline crack; (11) tiny edge of a worn stone chip, flat; (12) two small soft slate scuff streaks.
Row 4: (13) low dull slate-green moss stipple; (14) thin tiny dark moss fringe; (15) one tiny flat translucent gray-beige wax drop; (16) a soft elongated groove of dried wax. No objects that read as pickup icons.
```

### Kissen · Randobjekte

Quelle `assets/environment/themes/pillow/source/boundary_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/denti/reference/denti-initial.png`
3. `assets/items/item_icons_builds.png`

```text
Hand-painted 2D environment sprites for Denti: Divine Dentistry. Slightly oblique overhead game-camera view, looking down at the tops and fronts with a consistent angle. Upright screen silhouettes. Whimsical painted cartoon materials, rounded readable forms, subdued highlight values, soft internal shading, detailed with brushwork. No horizon, landscape, background scenery, text, letters, numerals, sticker outline, floor patch, pedestal under the group, floating glow, bloom, or external cast shadow. True PNG alpha outside the painted objects.
Use only the first quarter of image 1 for the moonlit bedding and soft toys. Images 2 and 3 set the hand-painted Denti style. Palette: rich dark indigo, muted lavender and mulberry, embroidered old gold, warm tobacco plush, bone textile details. Paint cozy tactile masses without a scenic background. Make EXACTLY 8 different modular wall objects on a precise four column by two row sheet, eight equal square cells on a 2:1 canvas. Each object grows up into the playable floor from the bottom of its own cell. Each is a single composite object with a low, organic, CONNECTED WIDE FOOT nearly filling the cell width and an uneven, narrower upper silhouette. Keep the bulky visual weight in the lower half. Darker deeper colors at the root, somewhat lighter painted tips. Several overlapping elements of the same motive are allowed to form the broad base. No rectangle or straight baseline; rough rounded bottom silhouette, taper at both ends as though neighboring modules could overlap. At least 4% clear outer padding to isolate each object from the next cell, including the lower foot. Leave no object outside a cell. Compose so that the top can gently sway around the foot, with leaves, fabric, flames or smoke clearly defined where appropriate.
Row 1 left to right: (1) thick uneven indigo pillow bolster with a small loose plum and brass tassel and padded bulges flaring low; (2) wide heap of navy and violet blanket folds in an overlapping hand-draped shape; (3) a single warm brown teddy-bear arm and rounded plush paw nestled in a low bunch of indigo blanket, visible stitches and soft pads, no face; (4) flared bundle of two or three rolled striped socks, dark overlapped ribbed cuffs, loose fluttering fabric on top.
Row 2 left to right: (5) a big feather cluster with three long desaturated cream-lavender feathers from a broad dark quilt and soft down base; (6) a broad densely gathered plum curtain-fringe fragment, long embroidered fringe ends drawn toward the top with alternating lengths, rooted in heavy folds; (7) a violet cushion embroidered with a small warm-antique-gold crescent, tilted among darker fringe and textile folds; (8) wide overlap of indigo fabric scraps and a plum yarn ball, with a short loose curling strand extending upward. These are physically painted material piles and individual objects with real transparent air outside their contours.
```

### Kissen · Eckgruppen

Quelle `assets/environment/themes/pillow/source/boundary_corner_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/denti/reference/denti-initial.png`
3. `assets/items/item_icons_builds.png`

```text
Hand-painted 2D environment sprites for Denti: Divine Dentistry. Slightly oblique overhead game-camera view, looking down at the tops and fronts with a consistent angle. Upright screen silhouettes. Whimsical painted cartoon materials, rounded readable forms, subdued highlight values, soft internal shading, detailed with brushwork. No horizon, landscape, background scenery, text, letters, numerals, sticker outline, floor patch, pedestal under the group, floating glow, bloom, or external cast shadow. True PNG alpha outside the painted objects.
Only the first quarter of image 1 provides the nighttime purple fabric and the gilded cyan heart portal design. Images 2 and 3 set the soft painted style. Exactly TWO distinct isolated clusters SIDE BY SIDE on a precise two column by one row sheet, each in its own equal square cell on a wide 2:1 transparent canvas. Each cluster is a compact corner grouping that can cap two overlapping rows of modular objects. The widest darkest grounded mass sits toward the LOWER LEFT of its square, near the left and lower edges with a small transparent separating gutter. It rises up and fans RIGHT into uneven lighter tips. Both clusters are densely layered and complete, isolated by true alpha. Do not place anything in the gutter.
LEFT: a dense asymmetrical pile of dark violet and navy cushions with a small warm brown plush teddy toy partly nestled between them and a gold-rimmed cyan HEART portal tucked into the high side of the pile. The cyan painted spiral is bounded by the gold rim, no emissive spill or halo. The dark bulky foot is low left, quilt corners, tassel and plush round shapes rise and grow toward the right.
RIGHT: a broad corner heap of rumpled overlapping plum-indigo blankets with a warm brass and deep blue toy alarm clock tucked between the higher folds. On the visible face are only tick marks and hands, absolutely no numbers. Loose fabric trails toward the right, a dense dark folded foot anchors the lower-left. No supports underneath the fabric.
```

### Kissen · Eckkonturen abrunden

Quelle `assets/environment/themes/pillow/source/boundary_corner_rounded_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/environment/themes/pillow/source/boundary_corner_source.png`

```text
Refine the supplied Pillow arena corner sprite sheet. Keep the two scene ideas and color palette. The left group is a quilt and cushion heap with a small plush teddy and a gold-rimmed cyan heart portal. The right group is a folded blanket heap with the same single alarm clock and no numerals. Change the silhouette along the left and bottom of each group. Make it fully round, staggered and irregular, using a few small, individually rounded folded pillow ends and trailing hem folds that stick out at different positions. The current groups have vertical outer sides and flat bottoms like two illustrations clipped by a hard rectangle. Completely rebuild the contours so they can rotate as soft objects, with no straight side or straight base longer than a short crease. Put the dark visual weight in the lower-left but leave at least 5 percent clear alpha between every cell edge and every part of the motif. Each footprint remains wide and grounded, surging into irregular higher quilt tips to the upper right. Keep both detailed, hand-painted, recognizable artworks intact inside the improved silhouette, framed in a wide 2:1 image with two separate square cells. Match a slightly oblique top-down perspective. True transparent alpha outside each group, no floor, base slab, linear edge trim, shadows outside the objects, text, detached sparkle, backdrop or bloom.
```

### Kissen · Bodendetails

Quelle `assets/environment/themes/pillow/source/details_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/environment/themes/pillow/floor.png`
2. `assets/story/chapter_cards.png`

```text
Strict top-down hand-painted tiny textile wear marks for the muted lavender-grey quilt in Denti: Divine Dentistry's Under the Pillow. Image 1 is the actual playable quilt material and palette. The left quarter of image 2 provides textile mood only. Keep smoky lilac, grey plum, slate violet, and muted faded grey values close to the reference quilt. Create a transparent RGBA atlas source of 16 tiny variations of ground texture in a precise 4×4 square grid. Center one tiny mark in every cell, in reading order, with generous clear padding. Every design is a thin fragment of texture that blends into a quiet game floor. Strong enough to see the painted reference marks on alpha and designed for later tone-on-tone color grading. Keep the footprint irregular and use soft alpha feathering, narrow shallow textures, and delicate broken lines. No global backdrop, artificial haze, grid, letters, shine, coins, loot, creatures, faces, symbols, icons, solid square patches, shadows under marks, or any star or gem shape. The floor image is a material and color reference, not a background to draw.
Row 1: (1) three faint diagonal quilt stitches, isolated; (2) soft curved stitch fragment; (3) very short broken double-needle seam; (4) short patched stitch edge with a frayed end.
Row 2: (5) tiny shallow group of textile fuzz; (6) cotton lint thin tuft; (7) tiny folded fabric crease with feathered ends; (8) shallow short paired folds.
Row 3: (9) one tiny loose short curved thread; (10) a thin loosely kinked thread end; (11) two wispy textile fragments crossed casually; (12) tiny thread-frayed buttonhole slit stitched into cloth, no button and no object outline.
Row 4: (13) a second short buttonhole slit at a different angle; (14) dim spill of small wool fibers; (15) tiny narrow streak of soft cloth pilling; (16) a trace of fluffed thread. All fine, dark or light contrast patches without a shape like a coin, face or item.
```

## Charge 2 · Zucker, Säure und Palast

Erzeugt am 28.11.2026 mit dem eingebauten OpenAI ImageGen. Die Spielgrafiken liegen unter
`assets/environment/themes/sugar/`, `assets/environment/themes/acid/` und
`assets/environment/themes/palace/`. Die unveränderten Original-PNGs liegen im
jeweiligen Ordner `source/`.

| Grafik | Aufbereitung |
| --- | --- |
| `floor.png`, `void.png` | Linkes und rechtes Materialfeld aus `materials_source.png`, an den Kachelgrenzen überblendet und als RGB auf 2048×2048 bzw. 1024×1024 px gebracht. |
| `decals.png`, `details.png` | Je 16 freigestellte Motive aus dem zugehörigen Quellenatlas, in Leserichtung mit transparentem Abstand gepackt. Die Details sind auf die Bodenfarbe abgestimmt. |
| `landmarks.png` | Die ersten vier Motive aus `scenery_source.png`, flach und kontrastarm. |
| `boundary.png` | Acht aufrechte Randobjekte aus `boundary_source.png`, mit breiten Füßen dicht über der unteren Zellkante. |
| `boundary_corner.png` | Die letzten beiden Motive aus `scenery_source.png`. Der Fuß sitzt unten links in der Zelle. |

Die Flexibilität der Randobjekte und Eckgruppen ist in Leserichtung eingetragen.
Starr entspricht 0, leicht 0,25 und weich 0,75 in den Theme-Ressourcen.

| Theme | Arena mit Denti, Gegner und Warnkreis | Randobjekte mit Denti |
| --- | --- | --- |
| Das süße Verderben | [Arena](screenshots/arena_theme_sugar_sheet.png) | [Umrandung](screenshots/arena_boundary_sugar_sheet.png) |
| Tief im Säurestrom | [Arena](screenshots/arena_theme_acid_sheet.png) | [Umrandung](screenshots/arena_boundary_acid_sheet.png) |
| Die letzte Krone | [Arena](screenshots/arena_theme_palace_sheet.png) | [Umrandung](screenshots/arena_boundary_palace_sheet.png) |

### Prüfung in Godot

Import und Vorschau liefen mit Godot 4.7.2. Für jedes Theme wurden die Gesamtansicht,
Spielgröße sowie die zweifach vergrößerte Ecke geprüft. Die Randobjekte stehen auf
allen Seiten aufrecht. Denti, Gegner und Warnkreis sind in Spielgröße klar erkennbar.

Die sechs Materialkacheln wurden im 3×3-Raster geprüft. Gegenüberliegende Randpixel
stimmen überein. Die Böden liegen bei 34,9–42,0 % HSL-Helligkeit (Zucker),
31,6–38,6 % (Säure) und 30,4–37,5 % (Palast). Die höchste Sättigung beträgt
22,2 %. Der Palastboden hat gegenüber der bisherigen Palastgrafik eine niedrigere
mittlere Helligkeit und eine geringere Sättigung.

Alle 138 Atlaszellen haben transparente Abstände. Die 15 gesicherten Rohquellen
stimmen bytegenau mit den ImageGen-Ausgaben überein. Sieben Arena- und Story-Tests
sind bestanden.

### Das süße Verderben

| Atlas | Zelle | Motiv | Flexibilität |
| --- | ---: | --- | --- |
| `boundary.png` | 1 | Zuckerstangen-Bündel | starr |
| `boundary.png` | 2 | Lolli-Strauß | leicht |
| `boundary.png` | 3 | Zuckerwatte auf Keksstiel | weich |
| `boundary.png` | 4 | Schokoladenfels | starr |
| `boundary.png` | 5 | Gummibär-Berg | leicht |
| `boundary.png` | 6 | Bonbonglas | starr |
| `boundary.png` | 7 | Lakritzpflanze | weich |
| `boundary.png` | 8 | Pralinenstapel | starr |
| `boundary_corner.png` | 1 | Zuckerschlossturm mit Waffelmauer | starr |
| `boundary_corner.png` | 2 | Karamellfels mit Wasserfall | leicht |

#### Boden und Außenfläche

Quelle `assets/environment/themes/sugar/source/materials_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/environment/themes/temple/floor.png`

```text
Denti: Divine Dentistry, chapter Das süße Verderben. Image 1's second quarter is the location and material reference. Image 2 is the surface paint and value restraint reference. Paint TWO independently repeatable edge-to-edge SQUARE material swatches as one 2:1 landscape production board, divided exactly at the center with no padding, borders, frames or text. LEFT is the playable floor and RIGHT is outside. Both fill their squares and tile in X and Y. Look straight down orthographically. Soft 2D painted material texture, no horizon, projection, figures or scene. Uniform diffuse light across each swatch. No overall gradient, vignette, central motif, strong diagonal, large repeat feature or bright grout. The subtle playable floor is about 36% HSL lightness, local variations at most 8 percentage points and saturation below 25%. The outside is distinctly darker. Read references for material and color, preserving the clean top-down painted brushwork.
LEFT: Quiet, flat, desaturated dusty caramel-taupe baked wafer or cookie stone, extremely fine pressed waffle grain and a few hair-thin subtle seams. About 16–20 very small pressed wafer cells across the swatch if there is a waffle pattern, and no checkerboard alternation. Slight flour and sugar grit. The impression is rich baked material rather than flat earth or a large square paving grid. No orange, pink, red, dark crumbs, frosted streaks or contrasting inlays on the playable floor.
RIGHT: Very dark, thick glossy chocolate surface, coffee and dark cocoa colors, softly painted viscous overlapping swirls of broad and narrow widths. The darkest values are evenly distributed. Subtle satin reflection and no white streak, bright motif, bubbles, candy or solid object.
```

#### Randobjekte

Quelle `assets/environment/themes/sugar/source/boundary_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/environment/themes/temple/boundary.png`
3. `assets/items/item_icons_builds.png`

```text
Denti: Divine Dentistry, chapter Das süße Verderben. Image 1's second quarter is the location and material reference. Images 2 and 3 show Denti's older environment and icon brushwork. Hand-painted for Denti: Divine Dentistry, fixed, near overhead but slightly oblique (look down at roughly 60 to 65 degrees, see the tops clearly), upright standing silhouettes in screen coordinates. They will stand upright on all four sides without rotation. Existing painted art supplies color and material only. Deep shadowed stationary lower half tapering to irregular, slightly lighter tips. The upper half of a soft material can bend, with cloth, flame, chain, loose hose or stems up there. A wide planted organic footprint allows adjacent objects to overlap when placed shoulder to shoulder. No circular presentation plinth, badge shape, floating ribbon, square platform under the motif, outside glow, drop shadow, background, scenery or text. True alpha outside each silhouette.
A precise 4x2 transparent atlas source of exactly 8 objects, four square cells in each row. The foot sits centered at the bottom of each cell and the subject grows upward. Use about 86–90% of each cell's width and a full-height readable silhouette without touching its edge. Leave clear margins between objects on all sides. Motifs in left-to-right row-major order:
1. a dense bundle of thick candy canes with dark curled bottoms and tightly grouped rigid red-and-cream striped hooks, dark foot made of leaning cane fragments.
2. an upright bouquet of clustered lollipops, heads at varied heights and on slim stalks that fan out only above a broad base of sturdy short candy rods.
3. a fluffy pale berry spun-sugar cloud on a chunky baked biscuit stalk, top ribbons and airy webbed cotton candy tips, grounded by flared short biscuit shapes.
4. several low layered crags of thick dark chocolate with slightly glossy drips down one face, a solid irregular cocoa rock foot.
5. a broad little mountain made of many small gummy bears clustered like gummy cobbles, muted amber and berry, multiple tiny bear shapes in the mass, no giant bear.
6. a solid squat glass jar packed with colorful hard candies with a copper lid, tight grounded base with dark small candy fragments, no label.
7. a rooted blackcurrant-licorice plant, stout lower candy coils with thin curling flexible shoots and loose strings standing up top.
8. a chunky stack of round and squarish pralines with dark chocolate layers and a little icing, varied heights in one broad irregular silhouette.
```

#### Wahrzeichen und Eckgruppen

Quelle `assets/environment/themes/sugar/source/scenery_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/environment/themes/temple/boundary.png`
3. `assets/environment/themes/pillow/boundary_corner.png`

```text
Denti: Divine Dentistry, chapter Das süße Verderben. Image 1's second quarter is the location and material reference. Images 2 and 3 set the painted form and how wall objects overlap. Produce a single 3-column by 2-row sheet of exactly six isolated cutouts, with two rows of three equal square cells. Leave a real transparent gutter at least 10% on each side including lower-left in corners. Do not paint anything on cell edges. All marks have true alpha outside their own silhouettes and contain no words, grid, icon background or labels.
The FIRST FOUR slots are flat overhead floor landmarks with very low contrast and muted dusty caramel wafer, cocoa, dull champagne glaze. No light halo, bright color, display slab, enemies, coins, or visual telegraph shape. Fit each entire motif inside a single cell.
1. a short flat curved caramel course painted and dried into the ground, broken soft edges and no reflection.
2. a flush dark-wafer cookie tile with barely discernible worn icing ornament in the same taupe range.
3. an opened and completely flattened piece of rumpled empty candy wrapping in muted cocoa and beige.
4. a very shallow old chocolate stain with wide irregular puddle shape and feathered edges, all matte.
The LAST TWO slots (row 2 middle and right) are three-dimensional painted corner groups. Hand-painted for Denti: Divine Dentistry, fixed, near overhead but slightly oblique (look down at roughly 60 to 65 degrees, see the tops clearly), upright standing silhouettes in screen coordinates. They will stand upright on all four sides without rotation. Existing painted art supplies color and material only. Deep shadowed stationary lower half tapering to irregular, slightly lighter tips. The upper half of a soft material can bend, with cloth, flame, chain, loose hose or stems up there. A wide planted organic footprint allows adjacent objects to overlap when placed shoulder to shoulder. No circular presentation plinth, badge shape, floating ribbon, square platform under the motif, outside glow, drop shadow, background, scenery or text. True alpha outside each silhouette. For the corners ONLY, the broad main foot is toward the lower-left of its square, and the loose silhouette grows toward upper right. The outside of the object is rounded and irregular, without flat clipped sides.
5. a small ruined sugar castle tower with cookie shutters, a broken spreading waffle wall and dense chocolate foundation, upright compact castle silhouette growing from lower left to upper right.
6. a layered caramel boulder with a short waterfall of warm amber syrup painted against the rock, two short lollipops jut from its slanting top and chocolate forms the dense left foot.
```

#### Decals

Quelle `assets/environment/themes/sugar/source/decals_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/environment/dental_arena_floor.png`

```text
Denti: Divine Dentistry, chapter Das süße Verderben. Image 1's second quarter is the location and material reference. Image 2 shows the existing game's worn material art. Use a precise square 4x4 sheet of exactly sixteen independent cells in row-major order. True transparent PNG alpha. Center each mark with at least 14% empty padding on all sides. Do not put background texture or an enclosing shape behind a mark. Irregular silhouettes and feathered edges, no square backplate, light halo, symbols resembling HUD or text, or high ambient contrast. Every trace is very low-relief and seen straight down, as if pressed into the surface. Painted dimensional material in the style of Denti with very subdued colors. References are for art style and material only. Palette is dusty caramel wafer, cocoa, dull champagne glaze. No loose items, coins, enemy faces, shiny pickups, large bonbons, gummy bears, or sugar cubes anywhere. Each looks like surface wear and is readable as a small flat feature.
1. fine muted sugar sprinkles in a shallow cluster.
2. two short pressed sprinkles nearly flat against the surface.
3. coarse crushed sugar grains mixed into wafer, no large crystal.
4. small mottled caramel stain.
5. a narrower faded caramel smear.
6. thin embedded fragment of dark chocolate.
7. scattered small cookie crumbs with barely any volume.
8. faint uneven patch of powdered sugar with soft edges.
9. little dirty matte icing smudge.
10. tiny flattened nut slivers.
11. a chipped texture patch of wafer with broken edges.
12. smoky cocoa dust with irregular transparent edges.
13. fine short irregular crack cut into wafer.
14. a very thin broken caramel thread pressed flat.
15. a trail of tiny crumbled cookie grains.
16. a small flat worn drop of translucent beige glaze.
```

#### Bodendetails

Quelle `assets/environment/themes/sugar/source/details_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/environment/themes/temple/floor.png`

```text
Denti: Divine Dentistry, chapter Das süße Verderben. Image 1's second quarter is the location and material reference. Image 2 is the reference for subtle floor texture. Use a precise square 4x4 sheet of exactly sixteen independent cells in row-major order. True transparent PNG alpha. Center each mark with at least 14% empty padding on all sides. Do not put background texture or an enclosing shape behind a mark. Irregular silhouettes and feathered edges, no square backplate, light halo, symbols resembling HUD or text, or high ambient contrast. Every trace is very low-relief and seen straight down, as if pressed into the surface. Painted dimensional material in the style of Denti with very subdued colors. References are for art style and material only. These are teeny texture marks, much smaller and calmer than decals, dull and almost the same color as their intended floor. Keep enough paint visibility in the raw source to separate the marks before tone mapping. Palette: dusty caramel wafer, cocoa, dull champagne glaze.
1. very fine pressed grains.
2. a few powdered sugar specks in low contrast.
3. two minute patches of sugar grit.
4. short wispy traces of crushed grains.
5. four tiny wafer crumbs almost the same color as the floor.
6. one thin jagged trace of baked wafer.
7. a few scattered wafer flakes.
8. a shallow irregular wafer dent with feathered edge.
9. two tiny matte caramel dots.
10. one flattening caramel smear.
11. thin trace of dull caramel in a crack.
12. small flat caramel pitting.
13. diffuse faint cocoa powder dust.
14. tiny loose dark cocoa grit.
15. nearly invisible dusty chocolate scuff.
16. small irregular soft cocoa granules.
```

### Tief im Säurestrom

| Atlas | Zelle | Motiv | Flexibilität |
| --- | ---: | --- | --- |
| `boundary.png` | 1 | Messingrohr-Bündel | starr |
| `boundary.png` | 2 | Tank mit Ventilen | starr |
| `boundary.png` | 3 | Schlauchknäuel | leicht |
| `boundary.png` | 4 | Käfig mit gefangenen Zähnen | weich |
| `boundary.png` | 5 | Säurepflanze | weich |
| `boundary.png` | 6 | Manometersäule | starr |
| `boundary.png` | 7 | Pumpe mit Kolben | starr |
| `boundary.png` | 8 | Absperrpfosten mit Warnband | weich |
| `boundary_corner.png` | 1 | Pumpwerk mit Rohren und Dampf | starr |
| `boundary_corner.png` | 2 | Zwei Zahnkäfige | leicht |

#### Boden und Außenfläche

Quelle `assets/environment/themes/acid/source/materials_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/environment/themes/temple/floor.png`

```text
Denti: Divine Dentistry, chapter Tief im Säurestrom. Image 1's third quarter is the location and material reference. Image 2 is the surface paint and value restraint reference. Paint TWO independently repeatable edge-to-edge SQUARE material swatches as one 2:1 landscape production board, divided exactly at the center with no padding, borders, frames or text. LEFT is the playable floor and RIGHT is outside. Both fill their squares and tile in X and Y. Look straight down orthographically. Soft 2D painted material texture, no horizon, projection, figures or scene. Uniform diffuse light across each swatch. No overall gradient, vignette, central motif, strong diagonal, large repeat feature or bright grout. The subtle playable floor is about 36% HSL lightness, local variations at most 8 percentage points and saturation below 25%. The outside is distinctly darker. Read references for material and color, preserving the clean top-down painted brushwork.
LEFT: Muted blue-grey slate of a flat maintenance footbridge. Very fine brushed mineral grain and an even cool foggy slate palette without ivory, teal or green. Shallow narrow butt joints in slim long lengths, almost the same value as the stone. Around 9–11 roughly parallel narrow staggered rows across the swatch. Pairs of tiny dusty brass rivet heads sit close to seams, small and pitch-like. No high contrast tile breaks, bold lines, hazard stripes, round plates, or emblem.
RIGHT: Dark saturated emerald-to-acid green liquid, softly painterly thin yellow-green currents and moss green eddy streaks in a deep pool. A relatively even field of undulating similar fine-sized streaks, no bright hotspots, repeated big foam cells, shoreline, bubbles, rocks or visible objects.
```

#### Randobjekte

Quelle `assets/environment/themes/acid/source/boundary_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/environment/themes/temple/boundary.png`
3. `assets/items/item_icons_builds.png`

```text
Denti: Divine Dentistry, chapter Tief im Säurestrom. Image 1's third quarter is the location and material reference. Images 2 and 3 show Denti's older environment and icon brushwork. Hand-painted for Denti: Divine Dentistry, fixed, near overhead but slightly oblique (look down at roughly 60 to 65 degrees, see the tops clearly), upright standing silhouettes in screen coordinates. They will stand upright on all four sides without rotation. Existing painted art supplies color and material only. Deep shadowed stationary lower half tapering to irregular, slightly lighter tips. The upper half of a soft material can bend, with cloth, flame, chain, loose hose or stems up there. A wide planted organic footprint allows adjacent objects to overlap when placed shoulder to shoulder. No circular presentation plinth, badge shape, floating ribbon, square platform under the motif, outside glow, drop shadow, background, scenery or text. True alpha outside each silhouette.
A precise 4x2 transparent atlas source of exactly 8 objects, four square cells in each row. The foot sits centered at the bottom of each cell and the subject grows upward. Use about 86–90% of each cell's width and a full-height readable silhouette without touching its edge. Leave clear margins between objects on all sides. Motifs in left-to-right row-major order:
1. a sturdy bundle of upright dark brass and gunmetal pipes and elbows bolted together, thick horizontal junctions forming its wide rooted base, old bronze fittings.
2. a squat deep bronze industrial tank with visible top valves and dull-gold side fittings, weight low and broad, no label.
3. a dense dark coil of ribbed black rubber hoses at ground level, with one narrow flexible uncoiling hose end extending up high from their fixed base.
4. a low grounded wide dark-brass gantry frame with an arched slender support, a small suspended metal cage on a chain in the upper half containing two small ivory cartoon molar prisoners, cage and hanging free chain visually clear.
5. a rooted acid plant with a broad bulbous dark base and long green dripping slime tendrils above, subtle luminous green only within the tendrils and no exterior glow.
6. a metallic dark industrial pressure gauge column, stout body, round dial near the top with tick marks and a needle, no digits, a low broad cluster of pipe junctions at its foot.
7. a grounded brass pump with a sturdy piston rod, dark low connecting pipes and flared heavy machinery foot.
8. a stout industrial warning bollard among dark pipe fragments, with a strip of muted yellow-black hazard ribbon tapering and fluttering at the top, no lettering.
```

#### Wahrzeichen und Eckgruppen

Quelle `assets/environment/themes/acid/source/scenery_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/environment/themes/temple/boundary.png`
3. `assets/environment/themes/pillow/boundary_corner.png`

```text
Denti: Divine Dentistry, chapter Tief im Säurestrom. Image 1's third quarter is the location and material reference. Images 2 and 3 set the painted form and how wall objects overlap. Produce a single 3-column by 2-row sheet of exactly six isolated cutouts, with two rows of three equal square cells. Leave a real transparent gutter at least 10% on each side including lower-left in corners. Do not paint anything on cell edges. All marks have true alpha outside their own silhouettes and contain no words, grid, icon background or labels.
The FIRST FOUR slots are flat overhead floor landmarks with very low contrast and muted desaturated slate blue-grey, dull oxidized brass and grey mineral deposits. No light halo, bright color, display slab, enemies, coins, or visual telegraph shape. Fit each entire motif inside a single cell.
1. a large round low-contrast flush-sunk drain grate, neutral gunmetal bars with scuffed margins.
2. a square low flush maintenance hatch, shallow inset corners and a dull latch blended into the slate.
3. a very subdued aged brass plate recessed into slate with a simple incised tooth crest and no lettering, same mid-dark values.
4. a flat smoke-blue cover to a pipe access shaft, thin ground seams and tiny screw heads, no projection.
The LAST TWO slots (row 2 middle and right) are three-dimensional painted corner groups. Hand-painted for Denti: Divine Dentistry, fixed, near overhead but slightly oblique (look down at roughly 60 to 65 degrees, see the tops clearly), upright standing silhouettes in screen coordinates. They will stand upright on all four sides without rotation. Existing painted art supplies color and material only. Deep shadowed stationary lower half tapering to irregular, slightly lighter tips. The upper half of a soft material can bend, with cloth, flame, chain, loose hose or stems up there. A wide planted organic footprint allows adjacent objects to overlap when placed shoulder to shoulder. No circular presentation plinth, badge shape, floating ribbon, square platform under the motif, outside glow, drop shadow, background, scenery or text. True alpha outside each silhouette. For the corners ONLY, the broad main foot is toward the lower-left of its square, and the loose silhouette grows toward upper right. The outside of the object is rounded and irregular, without flat clipped sides.
5. a compact large upright refinery pumpworks with a squat bronze pump, branching pipes and a small curl of gray painted steam above, dense low machinery at the left base growing irregularly upward and right.
6. a grouped two-cage frame among oil-dark elbow pipes and brass fastenings, two small cages suspended at different heights and holding little pale tooth prisoners, mass low left with loose chain and brackets toward the upper right.
```

#### Decals

Quelle `assets/environment/themes/acid/source/decals_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/environment/dental_arena_floor.png`

```text
Denti: Divine Dentistry, chapter Tief im Säurestrom. Image 1's third quarter is the location and material reference. Image 2 shows the existing game's worn material art. Use a precise square 4x4 sheet of exactly sixteen independent cells in row-major order. True transparent PNG alpha. Center each mark with at least 14% empty padding on all sides. Do not put background texture or an enclosing shape behind a mark. Irregular silhouettes and feathered edges, no square backplate, light halo, symbols resembling HUD or text, or high ambient contrast. Every trace is very low-relief and seen straight down, as if pressed into the surface. Painted dimensional material in the style of Denti with very subdued colors. References are for art style and material only. Palette is desaturated slate blue-grey, dull oxidized brass and grey mineral deposits. No loose items, coins, enemy faces, shiny pickups, large bonbons, gummy bears, or sugar cubes anywhere. Each looks like surface wear and is readable as a small flat feature.
1. one tiny rivet head almost flush in slate.
2. short row of three dull miniature rivets.
3. scuffed short hair-thin scratch in slate.
4. flat warm-grey oxidation mark.
5. small pale matte mineral scale patch.
6. small flat flush slotted screw head.
7. small tarnished hex nut dressed into a shallow recess.
8. small flattened rubber seal ring at a barely visible joint.
9. soft irregular dark oil smear.
10. fine shallow branching hairline crack.
11. tiny recessed worn brass plaque, no inscription.
12. faint dark water stain.
13. shallow tool-shaped pressure imprint in metal, no loose tool.
14. small tooth silhouette incised in slate with shallow dark edges.
15. short narrow spill drain channel cut into stone.
16. small flat rough weld seam.
```

#### Bodendetails

Quelle `assets/environment/themes/acid/source/details_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/environment/themes/temple/floor.png`

```text
Denti: Divine Dentistry, chapter Tief im Säurestrom. Image 1's third quarter is the location and material reference. Image 2 is the reference for subtle floor texture. Use a precise square 4x4 sheet of exactly sixteen independent cells in row-major order. True transparent PNG alpha. Center each mark with at least 14% empty padding on all sides. Do not put background texture or an enclosing shape behind a mark. Irregular silhouettes and feathered edges, no square backplate, light halo, symbols resembling HUD or text, or high ambient contrast. Every trace is very low-relief and seen straight down, as if pressed into the surface. Painted dimensional material in the style of Denti with very subdued colors. References are for art style and material only. These are teeny texture marks, much smaller and calmer than decals, dull and almost the same color as their intended floor. Keep enough paint visibility in the raw source to separate the marks before tone mapping. Palette: desaturated slate blue-grey, dull oxidized brass and grey mineral deposits.
1. a few fine gray mineral points.
2. dusted traces of limescale.
3. tiny worn pale speckle.
4. short scattered dull chalk grains.
5. one brief grey scratch.
6. two shallow parallel short scratches.
7. small three-part scuff.
8. dot of lightly abraded stone.
9. very fine warm-grey rust points.
10. faint very small dark oxidation spot.
11. a few dispersed slate rust pinpricks.
12. short narrow grain of oxidized material.
13. one tiny flattened dull water drop.
14. two small water specks.
15. faint translucent water trace.
16. very short fine fleck in the slate grain.
```

### Die letzte Krone

| Atlas | Zelle | Motiv | Flexibilität |
| --- | ---: | --- | --- |
| `boundary.png` | 1 | Großer Kristallcluster | starr |
| `boundary.png` | 2 | Kleiner Kristallcluster | starr |
| `boundary.png` | 3 | Banner mit Zahnwappen | weich |
| `boundary.png` | 4 | Säule mit Kronenkapitell | starr |
| `boundary.png` | 5 | Fackelhalter | leicht |
| `boundary.png` | 6 | Vorhang mit Goldkordel | weich |
| `boundary.png` | 7 | Zahnstatue | starr |
| `boundary.png` | 8 | Kerzenleuchter | starr |
| `boundary_corner.png` | 1 | Thronstufen mit Kristallen | starr |
| `boundary_corner.png` | 2 | Leerer Käfig der Zahnfee | leicht |

#### Boden und Außenfläche

Quelle `assets/environment/themes/palace/source/materials_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/environment/themes/temple/floor.png`
3. `assets/environment/story/palace.png`

```text
Denti: Divine Dentistry, chapter Die letzte Krone. Image 1's fourth quarter is the location and material reference. Image 2 is the surface paint and value restraint reference. Image 3 shows the previous palace, which needs muted darker slate hues. Paint TWO independently repeatable edge-to-edge SQUARE material swatches as one 2:1 landscape production board, divided exactly at the center with no padding, borders, frames or text. LEFT is the playable floor and RIGHT is outside. Both fill their squares and tile in X and Y. Look straight down orthographically. Soft 2D painted material texture, no horizon, projection, figures or scene. Uniform diffuse light across each swatch. No overall gradient, vignette, central motif, strong diagonal, large repeat feature or bright grout. The subtle playable floor is about 36% HSL lightness, local variations at most 8 percentage points and saturation below 25%. The outside is distinctly darker. Read references for material and color, preserving the clean top-down painted brushwork.
LEFT: Dark neutral slate with a very faint smoky violet undertone and softly painted fine mineral grains, less saturated and darker than the supplied palace concept. One rare, very fine dim antique champagne gold hairline inlay fragment embedded in the tile. Shallow tiny scuffs. A quiet continuous plane without an obvious grid or giant tiles. No violet glow, pink luminance, bright patch, center ornament or bright line.
RIGHT: Deep purple and black-violet stone bed with tiny fractured crystal facets at varied angles. Satin muted amethyst glints on small pockets, similar across the canvas, controlled saturation and distinctly darker than arena floor. No giant gems, large star shapes, high contrast faceted chunks, sparkles, hot pink, floor objects or horizon.
```

#### Randobjekte

Quelle `assets/environment/themes/palace/source/boundary_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/environment/themes/temple/boundary.png`
3. `assets/items/item_icons_builds.png`

```text
Denti: Divine Dentistry, chapter Die letzte Krone. Image 1's fourth quarter is the location and material reference. Images 2 and 3 show Denti's older environment and icon brushwork. Hand-painted for Denti: Divine Dentistry, fixed, near overhead but slightly oblique (look down at roughly 60 to 65 degrees, see the tops clearly), upright standing silhouettes in screen coordinates. They will stand upright on all four sides without rotation. Existing painted art supplies color and material only. Deep shadowed stationary lower half tapering to irregular, slightly lighter tips. The upper half of a soft material can bend, with cloth, flame, chain, loose hose or stems up there. A wide planted organic footprint allows adjacent objects to overlap when placed shoulder to shoulder. No circular presentation plinth, badge shape, floating ribbon, square platform under the motif, outside glow, drop shadow, background, scenery or text. True alpha outside each silhouette.
A precise 4x2 transparent atlas source of exactly 8 objects, four square cells in each row. The foot sits centered at the bottom of each cell and the subject grows upward. Use about 86–90% of each cell's width and a full-height readable silhouette without touching its edge. Leave clear margins between objects on all sides. Motifs in left-to-right row-major order:
1. a large upright amethyst crystal cluster, thick dark low rock foot with several irregular angular crystal points, deep violet with soft painted glints inside the facets.
2. a shorter lower cluster of angular crystals with a wide jagged slab base and low sharp tips of different sizes.
3. an upright heavy muted wine-purple royal banner showing a small enamel tooth crest, drooping cloth in high folds on a tall antique gold pole, broad weight at ground in the wrapped stiff base.
4. a dark solid palace column with crown-shaped antique-gold capital, broad flared eroded slate foundation grounding it.
5. a broad rigid wrought silver and gold torch stand rooted in crystalline stone, little softly painted amber flame at top.
6. a deep purple hanging curtain fold gathered low and rising in a loose wing of soft cloth with golden rope and tassels in its upper half, dark spread grounded base.
7. a stone molar statue in warm gray enamel on its own broad hewn rocky feet, sculptural rooted shape without circular display base, dark small crystals around feet.
8. a branched solid antique gold candelabrum with several short cream candles and tiny flame tips, broad dark low intertwined metal feet.
```

#### Wahrzeichen und Eckgruppen

Quelle `assets/environment/themes/palace/source/scenery_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/environment/themes/temple/boundary.png`
3. `assets/environment/themes/pillow/boundary_corner.png`

```text
Denti: Divine Dentistry, chapter Die letzte Krone. Image 1's fourth quarter is the location and material reference. Images 2 and 3 set the painted form and how wall objects overlap. Produce a single 3-column by 2-row sheet of exactly six isolated cutouts, with two rows of three equal square cells. Leave a real transparent gutter at least 10% on each side including lower-left in corners. Do not paint anything on cell edges. All marks have true alpha outside their own silhouettes and contain no words, grid, icon background or labels.
The FIRST FOUR slots are flat overhead floor landmarks with very low contrast and muted dark grey slate with slight violet, muted antique gold, charcoal dust and low-chroma wine. No light halo, bright color, display slab, enemies, coins, or visual telegraph shape. Fit each entire motif inside a single cell.
1. a nearly invisible flush round broken crown mosaic with the crown motif in almost the same dark grey-violet values as the stone.
2. a flat woven palace runner in very desaturated smoky dark wine-violet, worn soft fringes and nearly same-value faded thread ornament.
3. a softly feathered flat shadow print of broad throne podium steps on dark slate, silhouette diffuse, no physical stairs.
4. an incised subdued heraldic crest in tarnished slate-champagne inlay, flat and low-contrast.
The LAST TWO slots (row 2 middle and right) are three-dimensional painted corner groups. Hand-painted for Denti: Divine Dentistry, fixed, near overhead but slightly oblique (look down at roughly 60 to 65 degrees, see the tops clearly), upright standing silhouettes in screen coordinates. They will stand upright on all four sides without rotation. Existing painted art supplies color and material only. Deep shadowed stationary lower half tapering to irregular, slightly lighter tips. The upper half of a soft material can bend, with cloth, flame, chain, loose hose or stems up there. A wide planted organic footprint allows adjacent objects to overlap when placed shoulder to shoulder. No circular presentation plinth, badge shape, floating ribbon, square platform under the motif, outside glow, drop shadow, background, scenery or text. True alpha outside each silhouette. For the corners ONLY, the broad main foot is toward the lower-left of its square, and the loose silhouette grows toward upper right. The outside of the object is rounded and irregular, without flat clipped sides.
5. a big upright irregular fragment of the throne stairs with dark slate steps, tarnished thin gold trim and several upright violet crystals, broad dark mass at lower left, growing diagonally right and up.
6. an ornate empty golden tooth fairy cage hanging from a stout chain and a dark palace bracket set among low violet crystals and slate slabs, heavy lower-left foot and spreading upward to the right.
```

#### Decals

Quelle `assets/environment/themes/palace/source/decals_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/environment/dental_arena_floor.png`

```text
Denti: Divine Dentistry, chapter Die letzte Krone. Image 1's fourth quarter is the location and material reference. Image 2 shows the existing game's worn material art. Use a precise square 4x4 sheet of exactly sixteen independent cells in row-major order. True transparent PNG alpha. Center each mark with at least 14% empty padding on all sides. Do not put background texture or an enclosing shape behind a mark. Irregular silhouettes and feathered edges, no square backplate, light halo, symbols resembling HUD or text, or high ambient contrast. Every trace is very low-relief and seen straight down, as if pressed into the surface. Painted dimensional material in the style of Denti with very subdued colors. References are for art style and material only. Palette is dark grey slate with slight violet, muted antique gold, charcoal dust and low-chroma wine. No loose items, coins, enemy faces, shiny pickups, large bonbons, gummy bears, or sugar cubes anywhere. Each looks like surface wear and is readable as a small flat feature.
1. a short low violet mineral fracture fragment, lying flat without a gem silhouette.
2. two embedded small chalky violet shard flakes.
3. several extremely small scorched crystal grains in slate.
4. tiny matte dark old gold dust in the stone creases.
5. one short, fine crooked crack.
6. one branching very slim slate crack.
7. a tiny worn edge from a broken crown ornament pressed flush into the slate, antique gold almost grey.
8. faint charcoal burn mark with plume-shaped faded edges.
9. a shallow chipped depression of slate.
10. a loose thin tarnished gold thread trailing low along a crack.
11. faint diffused charcoal soot patch.
12. very small flat grey-wine seal wax smear.
13. tiny scuffed tooth-shaped inlay nearly the same grey as the rock.
14. a low pile of tiny dark stone splinters mixed with dust.
15. a small shallow chisel notch in slate.
16. tiny thin flush angular glass slivers with no point highlights.
```

#### Bodendetails

Quelle `assets/environment/themes/palace/source/details_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/story/chapter_cards.png`
2. `assets/environment/themes/temple/floor.png`

```text
Denti: Divine Dentistry, chapter Die letzte Krone. Image 1's fourth quarter is the location and material reference. Image 2 is the reference for subtle floor texture. Use a precise square 4x4 sheet of exactly sixteen independent cells in row-major order. True transparent PNG alpha. Center each mark with at least 14% empty padding on all sides. Do not put background texture or an enclosing shape behind a mark. Irregular silhouettes and feathered edges, no square backplate, light halo, symbols resembling HUD or text, or high ambient contrast. Every trace is very low-relief and seen straight down, as if pressed into the surface. Painted dimensional material in the style of Denti with very subdued colors. References are for art style and material only. These are teeny texture marks, much smaller and calmer than decals, dull and almost the same color as their intended floor. Keep enough paint visibility in the raw source to separate the marks before tone mapping. Palette: dark grey slate with slight violet, muted antique gold, charcoal dust and low-chroma wine.
1. very small diffuse grain of dark crystal dust.
2. two tiny violet-grey crystal specks.
3. short drift of dull fine crystal powder.
4. several embedded matte grey-violet flecks.
5. a few tiny dull antique-gold specks in crevices.
6. two very small fine grains of muted champagne tint.
7. brief narrow trail of metal dust.
8. tiny irregular dull inlay debris.
9. fine single shallow slate vein.
10. small broken two-segment fine crack.
11. a wispy short fork from a crack.
12. tiny superficial gouge.
13. small patch of violet-grey stone grains.
14. two thin streaks of slate structure.
15. slight dusty matte slate blemish.
16. small loose speckles in dark fine mineral grain.
```

## Pilot Kissen

Erzeugt am 29.11.2026 mit dem eingebauten OpenAI ImageGen. Die drei unveränderten
Rohquellen liegen unter `assets/environment/themes/pillow/source/`. Die fünf
Spielgrafiken liegen direkt im Theme-Ordner.

| Datei | Aufbereitung |
| --- | --- |
| `mass.png` | Nachtblaue Deckenwülste und violette Kissen aus `pilot_mass_source.png`. An beiden Achsen auf periodische Kanten abgestimmt und auf 1024×1024 px gebracht. Die mittlere HSL-Helligkeit liegt bei rund 21 %. |
| `edge_h.png`, `edge_v.png` | Waagerechter und senkrechter Ausschnitt aus derselben Stoffmasse, auf die Platzierung der Streifen in Godot abgestimmt. Die organische Schnittlinie folgt bevorzugt dunklen Stofffalten. Ein dunkelvioletter Saum mit weichem Schatten liegt auf der Innenseite. Die äußeren 24 px bilden eine Überblendung zur durchgehend deckenden Stoffmasse. Dahinter bleiben in jedem Profil mindestens 231 px voll deckend. |
| `floor.png` | `pilot_floor_source.png`, auf 2048×2048 px gekachelt und in Lavendelgrau angeglichen. HSL-Helligkeit 34,1–39,2 %, Sättigung 10,0–11,5 %. |
| `details.png` | 16 tonale Motive aus `pilot_details_source.png`, in Leserichtung mittig im 4×4-Raster aus 256-Pixel-Zellen gepackt. |

Die Überblendung an der Außenseite der Kanten gleicht die Texturphase an der
gespiegelten rechten und unteren Wand aus. Denti ist im Kontaktbild 60
Welteinheiten groß. Ein Pixel entspricht zwei Welteinheiten.

[Kontaktbild Pilot Kissen](screenshots/arena_pilot_pillow_sheet.png)

### Prüfung in Godot

Godot 4.7.2 importierte alle fünf Grafiken. Geprüft wurden Gesamtansicht,
Spielgröße und die zweifache Eckvergrößerung. Denti, Gegner und Warnkreis bleiben
klar zu erkennen. An den gespiegelten Außenanschlüssen überlagern sich
Stoffkonturen leicht in der Überblendung. Die Masse und der Boden wurden in 3×3,
die waagerechte Kante in 3×1 und die senkrechte in 1×3 geprüft. Die Randpixel an
den Kachelgrenzen stimmen überein.

Sechs Arena- und Story-Tests bestehen. `arena_themes` erwartet in seiner
Fallback-Prüfung die schmale Kamera, nachdem der Test den Cache mit den
vorhandenen Pilotgrafiken wiederherstellt. Eine temporäre Testkopie mit gezielt
simulierten fehlenden Massengrafiken bestätigt den Fallback und prüft außerdem
die fünf importierten Pilotgrafiken und den erweiterten Kameraausschnitt.

Die vorherigen PNGs von Boden und Details liegen zusätzlich in
`.godot/arena_pillow_pilot_qa/previous/` als lokale Sicherung.

### Deckenwülste und Kissen

Quelle `assets/environment/themes/pillow/source/pilot_mass_source.png`

Ortsreferenz `assets/story/chapter_cards.png`, linke Kapitelkarte.

```text
Original 2D game environment for Denti: Divine Dentistry, Under the Pillow. Only the left quarter of the supplied chapter card informs the purple bedding palette and the pillow-and-quilt subject. Use a deliberately simpler graphic cartoon illustration: dark clean ink outlines where forms meet, flat paint fills, two or three broad matte shading levels, matte textile surfaces, very restrained fine marks. Empty of characters, toys, enemies, portals, rewards, letters, scenery and lighting effects.
A single square repeatable game texture of a continuous solid mountain of interlocked midnight-blue quilts and dark violet pillows. Dense contiguous over the entire square, edge to edge, with no empty ground, gaps, dark frame, individual pasted-on objects, central arrangement, or margins. About SIX to SEVEN big readable nested textile forms across the width and SEVEN across the height: plump uneven overlapping blanket folds and soft pillows, some with a short attached tassel or one small muted old-gold stitched star. Shapes are solid and cast just a little darker shape onto their immediate neighbor, all in slight oblique top-down perspective, looking at their broad tops, upright toward the top of the screen. Keep the right and left sides and top and bottom independently seamless. Art direction: near-black indigo contours, matte dusty dark navy, smoky violet and slate purple, HSL lightness about 15 to 30%, two to three levels of shade per fabric form, simplified bold silhouettes and just a few seams. Barely a few pinpoints of matte tarnished gold around sewn textile accents. No gradients, glows, bloom, highlights, bright fabric piping, specular textures, background haze or exaggerated deep perspective. No floor, borders, rugs, dividers, quilting-grid background, stones, stand-alone motifs, or frames. Edge-to-edge top-down video game terrain texture, 1:1.
```

### Lavendelgrauer Stoffboden

Quelle `assets/environment/themes/pillow/source/pilot_floor_source.png`

Ortsreferenz `assets/story/chapter_cards.png`, linke Kapitelkarte.

```text
Original 2D game environment for Denti: Divine Dentistry, Under the Pillow. Only the left quarter of the supplied chapter card informs the purple bedding palette and the pillow-and-quilt subject. Use a deliberately simpler graphic cartoon illustration: dark clean ink outlines where forms meet, flat paint fills, two or three broad matte shading levels, matte textile surfaces, very restrained fine marks. Empty of characters, toys, enemies, portals, rewards, letters, scenery and lighting effects.
Create one edge-to-edge seamless square playable ground material for a top-down bullet-hell game. Use a nearly flat field of dusty lavender-grey cloth, approximately HSL 36 percent lightness and 12–18 percent saturation, with a faint weave and exceptionally soft, low-relief thin broken quilt stitches, shallow fabric texture visible only on close inspection. Strictly flat overhead orthographic view, a single continuous cloth plane. Rich enough material hint to read as textile, extremely low contrast at a glance. Seamless in both directions as one repeated tile. Uniform tone left to right and top to bottom, no global bounce light, folds taller than a scratch, loose details, buttons, emblems, repeated obvious spot, cast shadow, tiles, checkerboard, dramatic folds or decorative trim. Fill every pixel of the 1:1 square with the same flat cloth material, using only very slightly lighter and darker hues of it.
```

### Fussel, Fäden, Krümel und Nähte

Quelle `assets/environment/themes/pillow/source/pilot_details_source.png`

Ortsreferenz `assets/story/chapter_cards.png`, linke Kapitelkarte.

```text
Original 2D game environment for Denti: Divine Dentistry, Under the Pillow. Only the left quarter of the supplied chapter card informs the purple bedding palette and the pillow-and-quilt subject. Use a deliberately simpler graphic cartoon illustration: dark clean ink outlines where forms meet, flat paint fills, two or three broad matte shading levels, matte textile surfaces, very restrained fine marks. Empty of characters, toys, enemies, portals, rewards, letters, scenery and lighting effects.
A production PNG sprite sheet of exactly sixteen tiny marks of cloth wear seen straight overhead. Exactly 4 columns by 4 rows, uniform square cells, true transparent alpha. Center each mark with clear padding all around. Each one is small, flat, subtle, matte and feels like part of the playable dusty lavender-grey fabric. Keep just enough alpha and paint to see the individual designs when extracting them. No base behind a mark, no hard-edged square patch, no round button or token, no characters, no props, no coins, no vivid hues, no reflections and no enclosing outlines. All strokes and marks have softened edges on clear alpha.
Read left to right, top to bottom:
Row 1: a tiny tuft of textile fuzz; two very small wisps of pale grey fuzz; a soft flake of lint; a smudge of worn fabric piling.
Row 2: a thin curled sewing thread end; two short subtly bent fragments of frayed thread; a short weak loop of dusty cloth fiber; a slightly wavy isolated thread.
Row 3: three tiny crumbs of dark wear pigment; four fine dusty particles in a ragged cluster; two small flattened jagged crumbs that read as texture; a tiny irregular dust patch.
Row 4: three very short stitches; a slightly curved broken single seam fragment; two shallow lines of fabric stitching; a small frayed seam with two loose fibers. All sixteen tone-on-tone variations in smoky lavender and grey.
```

## Kissen-Pilot · Unterkante und Ecken

Am 29.11.2026 aus der vorhandenen Stoffmasse und den Kanten des Piloten abgeleitet.
Als Bildquelle dient `assets/environment/themes/pillow/source/pilot_mass_source.png`
mit dem ursprünglichen Prompt unter [Pilot Kissen](#pilot-kissen).

- `edge_b.png` nutzt die Stoffformen in ihrer ursprünglichen Ausrichtung. Die
  deckende Masse liegt unten. Quasten hängen zur unteren Bildkante.
- `edge_corner.png` und `edge_corner_b.png` verbinden waagerechte und senkrechte
  Silhouetten mit einer Rundung. An den Anschlussseiten laufen die Eckstücke
  weich in die vorhandenen Streifen aus.

## Zusammenhängende Arenen · Tempel, Zucker, Säure und Palast

Am 29.11.2026 mit dem eingebauten OpenAI ImageGen nach dem
[Arena-Stilleitfaden](ARENA_STYLE_GUIDE.md) erzeugt. Je Areal liegt die
unveränderte Materialtafel und der Detailatlas unter
`assets/environment/themes/<id>/source/`.

| Dateien | Aufbereitung |
| --- | --- |
| `mass.png`, `floor.png` | Linkes und rechtes Materialfeld, mit gleichen gegenüberliegenden Randpixeln. Die Motive der Masse sind auf Spielmaßstab gebracht und in der 1024-px-Kachel 2×2 angeordnet. Böden in der jeweiligen gedämpften Grundfarbe bleiben flach. |
| `details.png` | 16 freigestellte Motive in Leserichtung im 4×4-Raster aus 256-Pixel-Zellen. Die Motive sind eine Stufe dunkler als der Boden und behalten ihre Silhouette. |
| `edge_h.png`, `edge_b.png`, `edge_v.png` | Aufrechte Ausschnitte aus derselben Randmasse. Die Abbruchlinie folgt dunklen Zwischenräumen und Materialgrenzen. Der dunkle Saum ist Teil der Grafik. Den Schatten auf der Spielfläche zeichnet Godot. |
| `edge_corner.png`, `edge_corner_b.png` | Abgerundete Übergänge zwischen den Streifen. Die Eckmasken übernehmen deren Konturen und laufen an den Anschlüssen weich aus. |

Die Kontaktbilder zeigen obere, untere und seitliche Kanten, beide Ecktypen,
Masse, Boden und Bodendetails bei einem Pixel pro zwei Welteinheiten. Denti
entspricht 60 Welteinheiten.

### Prüfung in Godot

Godot 4.7.2 hat alle fünf Arenen mit den Terrain-Dateien geladen. Für Tempel,
Zucker, Säure und Palast wurden Gesamtansicht, Spielgröße und Eckvergrößerung
geprüft. Für Kissen wurden Gesamtansicht und Ecke nach dem Austausch der unteren
Kante und der Eckstücke erneut geprüft. Die vier neuen Böden liegen bei
33,7–38,6 % HSL-Helligkeit. Die 64 neuen Detailzellen behalten Abstand zu ihren
Nachbarzellen. Die acht Rohquellen sind bytegenaue Kopien der ImageGen-Ausgaben.

Sechs Arena- und Story-Tests bestanden. In `arena_themes` lädt der Test des alten
Randobjekt-Modus die neue Tempelmasse und greift auf ein fehlendes Randobjekt zu.
Eine temporäre Testkopie simuliert für diesen Abschnitt fehlende Massengrafiken.
Damit bestehen die vorhandenen Prüfungen sowie die Prüfung aller acht geladenen
Grafiken je Arena.

### Zahntempel

[Kontaktbild Zahntempel](screenshots/arena_massive_temple_sheet.png)

#### Randmasse und Boden

Quelle `assets/environment/themes/temple/source/massive_materials_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/environment/themes/pillow/mass.png`
2. `assets/environment/themes/pillow/floor.png`
3. `assets/story/chapter_cards.png`

```text
Create two adjacent SQUARE edge-to-edge world texture swatches as one 2:1 landscape board for the original game Denti: Divine Dentistry, theme Zahntempel. The level is a small divine tooth sanctuary. The attached first image, Denti's approved Under the Pillow MASS texture, defines the exact graphic rendering style and apparent scale. Use large readable softly rounded shapes seen slightly from above, at the scale of about six to eight recognizable major forms across a square world tile. Clear nearly black outlines where shapes overlap, two to three broad matte cartoon shading steps per material, quiet small decorative accents, foreground planes lighter and background shapes deeper. No photograph, detailed painterly rendering, small texture clutter, gradients, specular highlight, rim lighting, horizon, typography, character, enemy, interface, or circular presentation base. Shapes are parts of one environment, upright in the screen. The second reference is the existing near-flat playable ground. The chapter card is location palette only.
LEFT square: a completely solid terrain mass covering every pixel of its square, filling it edge to edge with connected overlapping shapes even at the edges. Independently seamless in both axes. large matte enamel masonry blocks with overlapping muted moss-green ivy wrapping across the blocks, at least SIX staggered blocks across with small ivy clusters joining them into a continuous thick wall mass. Blue-grey shaded enamel stone, dusty dark slate and softly muted grey-green ivy with slightly lighter forward edges. A few very fine tarnished gold seams are the single optional accent. Ivy wraps and joins the forms. This is exclusively a forest of interlocked masonry and ivy, no candle, pedestal, portal or large standalone ornament. Use a median near 21% HSL lightness in the terrain, about 15–30% across non-outline material. Keep a very consistent lighting value over the full tile.
RIGHT square: an independently seamless orthographic playable floor seen straight down, a quiet flat field at around 36% HSL lightness and 10–20% saturation with tiny shallow material grain. flat desaturated blue-grey MATTE enamel marble, a little micrograin and extremely faint short narrow grey hairlines, continuous worn stone, no tile grid or cream-white. Bare play surface, no objects at all, labels, accent colors, lighting gradation, cast shadows, icons or abrupt high contrast. 
Both square textures have equal side length. A clear split at the midpoint only, no gutter, labels, margins, frames, duplicated perspective or shared edges.
```

#### Bodendetails

Quelle `assets/environment/themes/temple/source/massive_details_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/environment/themes/pillow/details.png`
2. `assets/environment/themes/pillow/floor.png`
3. `assets/story/chapter_cards.png`

```text
Create an original 4x4 production sprite sheet of 16 subtle but clearly shaped tiny floor details for Zahntempel in Denti: Divine Dentistry. Use the first image for the size of the motifs and the placement in the grid, the second image for tonal restraint, and the chapter card for subject only. The level is a small divine tooth sanctuary.
Clean matte low-contrast cartoon strokes and tiny crisp silhouettes on real transparent alpha, drawn straight down, with a tiny amount of surface texture and one shade of volume. dusty blue-grey in the exact stone palette, smoky slate and restrained grey-green only. No enclosing outline, shadow, opaque background, sticker base, hard cut square, text or glow. Exactly 16 small isolated motifs, centered with generous padding on a precise square 4 by 4 contact sheet, row-major order.
1. one small chipped triangular shale fragment.
2. two tiny flat enamel flakes.
3. a short angular small slate splinter.
4. small broken sliver and one flake.
5. one small pointed ivy leaf flat on the ground.
6. two flat ivy leaves with distinct silhouettes.
7. one detached rounded ivy leaf tip in slate-grey green.
8. one short thin leaf stem with two mini leaves.
9. three irregular dull little mortar crumbs.
10. four tiny grey mortar grains.
11. a ragged short group of mortar grit.
12. two small flat broken mortar chips.
13. a fine crooked crack mark.
14. a small three-part crack.
15. a hairline fork in the marble.
16. two short scuff cracks with clean feathered ends.
```

### Das süße Verderben

[Kontaktbild Das süße Verderben](screenshots/arena_massive_sugar_sheet.png)

#### Randmasse und Boden

Quelle `assets/environment/themes/sugar/source/massive_materials_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/environment/themes/pillow/mass.png`
2. `assets/environment/themes/pillow/floor.png`
3. `assets/story/chapter_cards.png`

```text
Create two adjacent SQUARE edge-to-edge world texture swatches as one 2:1 landscape board for the original game Denti: Divine Dentistry, theme Das süße Verderben. The second panel of the chapter reference provides the candy world palette. The attached first image, Denti's approved Under the Pillow MASS texture, defines the exact graphic rendering style and apparent scale. Use large readable softly rounded shapes seen slightly from above, at the scale of about six to eight recognizable major forms across a square world tile. Clear nearly black outlines where shapes overlap, two to three broad matte cartoon shading steps per material, quiet small decorative accents, foreground planes lighter and background shapes deeper. No photograph, detailed painterly rendering, small texture clutter, gradients, specular highlight, rim lighting, horizon, typography, character, enemy, interface, or circular presentation base. Shapes are parts of one environment, upright in the screen. The second reference is the existing near-flat playable ground. The chapter card is location palette only.
LEFT square: a completely solid terrain mass covering every pixel of its square, filling it edge to edge with connected overlapping shapes even at the edges. Independently seamless in both axes. continuous rugged bittersweet-chocolate rocks interlocked with a few short red-and-ivory candy canes standing upright between them. The bulk is deep cocoa and mocha chocolate, stepped rounded but rock-like shapes with clear outlines, no glossy drips. Sparse red-and-ivory candy-cane stripes are the single small accent. Whole rocks touch and interlock at irregular angles, at least six different contiguous rock forms across. No lollipops, gummy figures, candy wrappers, towers, candy jars or single loose objects. Use a median near 21% HSL lightness in the terrain, about 15–30% across non-outline material. Keep a very consistent lighting value over the full tile.
RIGHT square: an independently seamless orthographic playable floor seen straight down, a quiet flat field at around 36% HSL lightness and 10–20% saturation with tiny shallow material grain. dusty desaturated caramel-taupe cookie wafer with fine pressed waffle micro-pattern, about sixteen small cells across, extremely shallow subtle separation, no orange, red or pink. Bare play surface, no objects at all, labels, accent colors, lighting gradation, cast shadows, icons or abrupt high contrast. 
Both square textures have equal side length. A clear split at the midpoint only, no gutter, labels, margins, frames, duplicated perspective or shared edges.
```

#### Bodendetails

Quelle `assets/environment/themes/sugar/source/massive_details_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/environment/themes/pillow/details.png`
2. `assets/environment/themes/pillow/floor.png`
3. `assets/story/chapter_cards.png`

```text
Create an original 4x4 production sprite sheet of 16 subtle but clearly shaped tiny floor details for Das süße Verderben in Denti: Divine Dentistry. Use the first image for the size of the motifs and the placement in the grid, the second image for tonal restraint, and the chapter card for subject only. The second panel of the chapter reference provides the candy world palette.
Clean matte low-contrast cartoon strokes and tiny crisp silhouettes on real transparent alpha, drawn straight down, with a tiny amount of surface texture and one shade of volume. low-contrast dusty caramel brown, cocoa, muted beige; no pink, candy, red stripes, cubes, shine, coins or objects that look like loot. No enclosing outline, shadow, opaque background, sticker base, hard cut square, text or glow. Exactly 16 small isolated motifs, centered with generous padding on a precise square 4 by 4 contact sheet, row-major order.
1. a tiny jagged flat wafer crumb.
2. two softly angular pressed wafer crumbs.
3. three small baked-wafer flakes.
4. a thin broken wafer sliver touching two small grains.
5. one small irregular chocolate flake pressed flat.
6. two thin angular matte chocolate splinters.
7. one shallow dark cocoa crumb with a chipped edge.
8. three cocoa crumbs lying close together.
9. a little scatter of tiny rough sugar grains.
10. three minuscule cloudy sugar fragments in baked stone.
11. two very small uneven powder grains.
12. one short trail of tiny sugar grit.
13. a tiny matte flattened caramel drop.
14. two small dark caramel dots with irregular edges.
15. a tiny pressed caramel smear.
16. a short flat trace of caramel on wafer.
```

### Tief im Säurestrom

[Kontaktbild Tief im Säurestrom](screenshots/arena_massive_acid_sheet.png)

#### Randmasse und Boden

Quelle `assets/environment/themes/acid/source/massive_materials_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/environment/themes/pillow/mass.png`
2. `assets/environment/themes/pillow/floor.png`
3. `assets/story/chapter_cards.png`

```text
Create two adjacent SQUARE edge-to-edge world texture swatches as one 2:1 landscape board for the original game Denti: Divine Dentistry, theme Tief im Säurestrom. The third panel of the chapter reference provides the dark industrial acid world palette. The attached first image, Denti's approved Under the Pillow MASS texture, defines the exact graphic rendering style and apparent scale. Use large readable softly rounded shapes seen slightly from above, at the scale of about six to eight recognizable major forms across a square world tile. Clear nearly black outlines where shapes overlap, two to three broad matte cartoon shading steps per material, quiet small decorative accents, foreground planes lighter and background shapes deeper. No photograph, detailed painterly rendering, small texture clutter, gradients, specular highlight, rim lighting, horizon, typography, character, enemy, interface, or circular presentation base. Shapes are parts of one environment, upright in the screen. The second reference is the existing near-flat playable ground. The chapter card is location palette only.
LEFT square: a completely solid terrain mass covering every pixel of its square, filling it edge to edge with connected overlapping shapes even at the edges. Independently seamless in both axes. a continuous tightly interwoven infrastructure mass of dark aged brass and grey iron pipes winding among small flush irregular pool openings full of deep emerald acid. Make thick pipes highly readable with simple bands and fixed welds, some narrow pipes and elbow joints, and about six connected forms across. Ink-dark shaded metal overlaps in the back, stronger clean contours and lighter matte surfaces forward. Only the inset acid pools have a restrained clear acid-green accent, small and below the pipes. Solid opaque liquid in every pool. No warning hazard ribbons, gauges, tanks, cages, free-standing plants, suspended objects, steam or characters. Use a median near 21% HSL lightness in the terrain, about 15–30% across non-outline material. Keep a very consistent lighting value over the full tile.
RIGHT square: an independently seamless orthographic playable floor seen straight down, a quiet flat field at around 36% HSL lightness and 10–20% saturation with tiny shallow material grain. desaturated flat cool blue-grey matte SLATE, fine mineral tooth and almost imperceptible shallow slate hairlines, no green, turquoise, ivory, metal plate grid or hazard markings. Bare play surface, no objects at all, labels, accent colors, lighting gradation, cast shadows, icons or abrupt high contrast. 
Both square textures have equal side length. A clear split at the midpoint only, no gutter, labels, margins, frames, duplicated perspective or shared edges.
```

#### Bodendetails

Quelle `assets/environment/themes/acid/source/massive_details_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/environment/themes/pillow/details.png`
2. `assets/environment/themes/pillow/floor.png`
3. `assets/story/chapter_cards.png`

```text
Create an original 4x4 production sprite sheet of 16 subtle but clearly shaped tiny floor details for Tief im Säurestrom in Denti: Divine Dentistry. Use the first image for the size of the motifs and the placement in the grid, the second image for tonal restraint, and the chapter card for subject only. The third panel of the chapter reference provides the dark industrial acid world palette.
Clean matte low-contrast cartoon strokes and tiny crisp silhouettes on real transparent alpha, drawn straight down, with a tiny amount of surface texture and one shade of volume. cool blue-grey slate and slightly darker ash with muted warm-grey oxidation only; no vivid greens, warnings, pickups, flat round bronze coins or shine. No enclosing outline, shadow, opaque background, sticker base, hard cut square, text or glow. Exactly 16 small isolated motifs, centered with generous padding on a precise square 4 by 4 contact sheet, row-major order.
1. one flat flush little rivet head with no highlight.
2. a short aligned pair of small rivet heads.
3. one muted worn recessed rivet crown.
4. two irregular tiny rivet pittings.
5. one small dull flush slotted screw.
6. one miniature recessed cross screw head.
7. two tiny flat slotted screw heads.
8. a partial thread impression sunk into slate.
9. a flat irregular rusty wear mark.
10. small restrained rust flecks in a little cluster.
11. two tiny distinct grey chalk crumbs.
12. three chipped flat limescale pieces.
13. a small slate hairline crack.
14. one tiny two-point fork in a seam.
15. one broken shard-like scored crack.
16. a pair of very short worn slate scratches.
```

### Die letzte Krone

[Kontaktbild Die letzte Krone](screenshots/arena_massive_palace_sheet.png)

#### Randmasse und Boden

Quelle `assets/environment/themes/palace/source/massive_materials_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/environment/themes/pillow/mass.png`
2. `assets/environment/themes/pillow/floor.png`
3. `assets/story/chapter_cards.png`

```text
Create two adjacent SQUARE edge-to-edge world texture swatches as one 2:1 landscape board for the original game Denti: Divine Dentistry, theme Die letzte Krone. The fourth panel of the chapter reference provides the old violet crystal-palace palette. The attached first image, Denti's approved Under the Pillow MASS texture, defines the exact graphic rendering style and apparent scale. Use large readable softly rounded shapes seen slightly from above, at the scale of about six to eight recognizable major forms across a square world tile. Clear nearly black outlines where shapes overlap, two to three broad matte cartoon shading steps per material, quiet small decorative accents, foreground planes lighter and background shapes deeper. No photograph, detailed painterly rendering, small texture clutter, gradients, specular highlight, rim lighting, horizon, typography, character, enemy, interface, or circular presentation base. Shapes are parts of one environment, upright in the screen. The second reference is the existing near-flat playable ground. The chapter card is location palette only.
LEFT square: a completely solid terrain mass covering every pixel of its square, filling it edge to edge with connected overlapping shapes even at the edges. Independently seamless in both axes. dense interlocked crags of deep-violet crystal stone with rare thin antique-gold ornamental strips and tiny crown-point metal remnants set into the stone. Six to eight contiguous rocky formations across, matte large crystal silhouettes with solid simple facets, extremely dark stones recede behind and more readable smoky violet stone faces overlap in front. Gold is a small restrained trim accent. No separate gems floating above rock, halo, stars, magenta or cyan glow, pillars, thrones, curtains, statues, flames, creatures or crystals placed on plinths. Use a median near 21% HSL lightness in the terrain, about 15–30% across non-outline material. Keep a very consistent lighting value over the full tile.
RIGHT square: an independently seamless orthographic playable floor seen straight down, a quiet flat field at around 36% HSL lightness and 10–20% saturation with tiny shallow material grain. neutral dusky charcoal grey with a faint violet cast, flat matte slate with slight grain, no glow, grids, bright outlines, circular symbol or central mark. Bare play surface, no objects at all, labels, accent colors, lighting gradation, cast shadows, icons or abrupt high contrast. 
Both square textures have equal side length. A clear split at the midpoint only, no gutter, labels, margins, frames, duplicated perspective or shared edges.
```

#### Bodendetails

Quelle `assets/environment/themes/palace/source/massive_details_source.png`

Eingabebilder in Prompt-Reihenfolge

1. `assets/environment/themes/pillow/details.png`
2. `assets/environment/themes/pillow/floor.png`
3. `assets/story/chapter_cards.png`

```text
Create an original 4x4 production sprite sheet of 16 subtle but clearly shaped tiny floor details for Die letzte Krone in Denti: Divine Dentistry. Use the first image for the size of the motifs and the placement in the grid, the second image for tonal restraint, and the chapter card for subject only. The fourth panel of the chapter reference provides the old violet crystal-palace palette.
Clean matte low-contrast cartoon strokes and tiny crisp silhouettes on real transparent alpha, drawn straight down, with a tiny amount of surface texture and one shade of volume. dusky grey-violet slate with tiny subdued grey-gold flecks; no bright violet, glow, gems, coins or loot. No enclosing outline, shadow, opaque background, sticker base, hard cut square, text or glow. Exactly 16 small isolated motifs, centered with generous padding on a precise square 4 by 4 contact sheet, row-major order.
1. a single small dark flat blunt shard of crystal rock.
2. two small smoky-violet mineral flakes.
3. three little dark flat crystal chips.
4. a tiny rake-shaped scatter of matte crystallized slate.
5. tiny dusty gold mineral crumbs in matte stone.
6. two almost grey grains of antique inlay grit.
7. one flat tiny dull fragment of ornamental metal.
8. tiny warm-slate grain where an inlay has worn away.
9. two broken charcoal slate pieces.
10. one small anchored stone chip.
11. three little violet-grey stone fragments.
12. one low uneven broad slate flake.
13. one short hairline slate fissure.
14. a little branch off a tiny crack.
15. two fine broken surface marks.
16. a thin fork-shaped small eroded crack.
```

## Belebte Randakzente · fünf Areale

Pro Areal ein statischer Atlas mit acht transparenten Zellen. ImageGen erhielt
die jeweilige `mass.png` und `edge_h.png` in dieser Reihenfolge als Stil- und
Farbreferenz. Die PNG-Rohquellen liegen bytegleich in `source/`. Für `ambient.png`
wurden die Motive freigestellt und proportional in ein 4×2-Raster mit 256 px pro
Zelle gesetzt. Hängende und stehende Motive sitzen mit ihrem Befestigungspunkt am
oberen oder unteren Zellrand. Die beiden Momentmotive sind zentriert und höchstens
148 px breit oder hoch. Die Kontaktbilder zeigen den Atlas auf zwei Hintergründen
und die Akzente in den Godot-Ansichten.

### Unter dem Kissen

[Kontaktbild](screenshots/arena_ambient_pillow_sheet.png)

Quelle `assets/environment/themes/pillow/source/ambient_source.png`

```text
Create a production sprite sheet of exactly eight original static environmental decorations for the 2D arena game Denti: Divine Dentistry, for Unter dem Kissen. The attached first image is the approved world mass for this arena and the second is its painted inner edge. They are STYLE AND PALETTE references only, never repeat the layout or full backgrounds. These decorations will be composited directly over that same mass at approximately 50–110 pixels of gameplay height, facing the camera like the existing terrain pieces and assembled as if they grew from or were fixed to the terrain. Slightly elevated three-quarter view, clean confident dark contours with the same weight as the rocks or layered forms, simplified painterly cartoon contour and two to three large flat matte shade steps, moderate detail with readable shape, no glossy highlights, no tiny engraving, no white stroke, no presentation bases, no cast shadows, no floor patches, no aura, no ground or field. Colors: soft slate navy, dusk indigo and muted violet cloth. Muted antique-gold accents, one pale straw moon light. Keep the sock, duvet and button in the blue and violet cloth family. Feather and lint cool dusty lavender, lighter than the textile but far from white.
Exactly 4 columns by 2 rows of equally sized square cells in a 2:1 landscape layout, transparent background with actual alpha. No labels, guides, dividers, text, captions or watermarks. One separate complete silhouette in every cell. Each object centered horizontally and vertically in its cell with generous clear gutters and absolutely no clipping, occupying about 65% to 75% of its cell in the first six cells; the two last motifs are small, about 40% to 48%. Do not draw a second object or loose pixels outside the main silhouette. Keep every anchor part visible with breathing room because the engine atlas will align the objects afterward. No figures, faces, eyes, enemy designs, game loot, coins, weapon designs, speed lines or projectile shapes. Avoid anything of a reward-card or sticker look. The order of the eight subjects is exact:
Cell 0, row 1 column 1: a single plump muted antique-gold textile tassel hanging from a short thin indigo-gold cord visibly entering precisely at its top center, with a band and a few broad fringes.
Cell 1, row 1 column 2: a little opaque crescent moon NIGHT LIGHT mounted on and visibly joined to a squat dark indigo fabric-covered base, with a solid flat pale straw luminous face in an antique gold frame, no face, keep the crescent sculptural and stout.
Cell 2, row 1 column 3: a single tightly rolled indigo sock resting on its soft flattened bottom; curled inward like a nap, clearly fabric, just two folded shapes, no living features.
Cell 3, row 1 column 4: a small dark blue plain cloth patch standing upright with softened corners and an antique-gold embroidered five-point star sewn into the face, cloth well visible around it, faded broken edge stitching.
Cell 4, row 2 column 1: a pointed fold of a slate-indigo duvet rising diagonally out of a centered low broad cloth foot, with one round dull gold fabric pom-pom stitched onto the outer tip, no hanging cord.
Cell 5, row 2 column 2: a wide dusty-violet sewing button tilted back from a short fold of indigo cloth as its base, unmistakable matte stitched thread crossing the dark holes, no shiny gold button.
Cell 6, row 2 column 3: small single dusty lavender down feather, gently diagonal, two large flat value blocks, no floating mote or trails.
Cell 7, row 2 column 4: small soft compact asymmetrical lint puff, layered dusty lavender textile fibers in two or three big clumps, no trails.
```

### Zahntempel

[Kontaktbild](screenshots/arena_ambient_temple_sheet.png)

Quelle `assets/environment/themes/temple/source/ambient_source.png`

```text
Create a production sprite sheet of exactly eight original static environmental decorations for the 2D arena game Denti: Divine Dentistry, for Zahntempel. The attached first image is the approved world mass for this arena and the second is its painted inner edge. They are STYLE AND PALETTE references only, never repeat the layout or full backgrounds. These decorations will be composited directly over that same mass at approximately 50–110 pixels of gameplay height, facing the camera like the existing terrain pieces and assembled as if they grew from or were fixed to the terrain. Slightly elevated three-quarter view, clean confident dark contours with the same weight as the rocks or layered forms, simplified painterly cartoon contour and two to three large flat matte shade steps, moderate detail with readable shape, no glossy highlights, no tiny engraving, no white stroke, no presentation bases, no cast shadows, no floor patches, no aura, no ground or field. Colors: smoky blue-gray masonry, cool charcoal outlines, very muted moss-green ivy, sparse antique gold. Stone face a value step above the reference blocks. Flames in flat pale straw and ivory only.
Exactly 4 columns by 2 rows of equally sized square cells in a 2:1 landscape layout, transparent background with actual alpha. No labels, guides, dividers, text, captions or watermarks. One separate complete silhouette in every cell. Each object centered horizontally and vertically in its cell with generous clear gutters and absolutely no clipping, occupying about 65% to 75% of its cell in the first six cells; the two last motifs are small, about 40% to 48%. Do not draw a second object or loose pixels outside the main silhouette. Keep every anchor part visible with breathing room because the engine atlas will align the objects afterward. No figures, faces, eyes, enemy designs, game loot, coins, weapon designs, speed lines or projectile shapes. Avoid anything of a reward-card or sticker look. The order of the eight subjects is exact:
Cell 0, row 1 column 1: one distinct dense hanging ivy sprig, a twig visible directly at its top center and draping into several muted moss-green pointed ivy leaves, asymmetrical descending curve.
Cell 1, row 1 column 2: small freestanding weathered smoky blue-gray stone masonry niche with a broad solid foot and a stout candle nestled inside its arch, a single small flat pale-gold flame surrounded by the stone arch, dark recess.
Cell 2, row 1 column 3: small muted antique-gold bell visibly hanging from a few dark oval chain links, links enter at the top center, bell with one matte light plane and no halo or musical marks.
Cell 3, row 1 column 4: one muted moss-green fern tuft, four broad patterned leafy fronds coming from a low compact blue-gray stone foot, broad plain planes.
Cell 4, row 2 column 1: one heavy squat weathered blue-gray masonry block standing on a flat foot, with a shallow dull antique-gold tooth-shaped carved relief set well INSIDE the front stone face, tooth integrated into the masonry, no separate white shape.
Cell 5, row 2 column 2: one low footed charcoal blue-gray stone incense bowl with a calm small pale gold bed of incense embers seen inside the vessel, two coarse masonry facets, no detached smoke and no trailing marks.
Cell 6, row 2 column 3: one small compact moss-green pointed ivy leaf, skewed to one side, one main dark vein and matte value blocks.
Cell 7, row 2 column 4: one small asymmetrical cool gray incense puff with a slight curve and two roomy clumps, compact and muted rather than white, no trail.
```

### Das süße Verderben

[Kontaktbild](screenshots/arena_ambient_sugar_sheet.png)

Quelle `assets/environment/themes/sugar/source/ambient_source.png`

```text
Create a production sprite sheet of exactly eight original static environmental decorations for the 2D arena game Denti: Divine Dentistry, for Das süße Verderben. The attached first image is the approved world mass for this arena and the second is its painted inner edge. They are STYLE AND PALETTE references only, never repeat the layout or full backgrounds. These decorations will be composited directly over that same mass at approximately 50–110 pixels of gameplay height, facing the camera like the existing terrain pieces and assembled as if they grew from or were fixed to the terrain. Slightly elevated three-quarter view, clean confident dark contours with the same weight as the rocks or layered forms, simplified painterly cartoon contour and two to three large flat matte shade steps, moderate detail with readable shape, no glossy highlights, no tiny engraving, no white stroke, no presentation bases, no cast shadows, no floor patches, no aura, no ground or field. Colors: deep warm cocoa browns, tan wafer and muted clay-brown pink. On the stripe prop only, muted dried-rose red and oatmeal cream. The red is always matte and dull, far from gameplay danger red. Deep dark near-black umber contours.
Exactly 4 columns by 2 rows of equally sized square cells in a 2:1 landscape layout, transparent background with actual alpha. No labels, guides, dividers, text, captions or watermarks. One separate complete silhouette in every cell. Each object centered horizontally and vertically in its cell with generous clear gutters and absolutely no clipping, occupying about 65% to 75% of its cell in the first six cells; the two last motifs are small, about 40% to 48%. Do not draw a second object or loose pixels outside the main silhouette. Keep every anchor part visible with breathing room because the engine atlas will align the objects afterward. No figures, faces, eyes, enemy designs, game loot, coins, weapon designs, speed lines or projectile shapes. Avoid anything of a reward-card or sticker look. The order of the eight subjects is exact:
Cell 0, row 1 column 1: one hanging connected blunt caramel drip tapering down to a broad droplet tip from a short centered stem that enters at the top, thick warm cocoa-caramel with just two matte shades, no sheen or separate drops.
Cell 1, row 1 column 2: one low oval chocolate puddle on a short dark jagged cocoa-rock foot seen slightly from above, with one broad half-inflated matte cocoa bubble integrated in the surface, no detached splashes.
Cell 2, row 1 column 3: one worn hooked red-and-cream striped candy cane protruding out of and visibly permanently embedded in a low jagged dark chocolate rock foot; a bent arena prop, colored dusty rose and oatmeal cream, no candy wrapping, no shine, no floating item.
Cell 3, row 1 column 4: one cocoa-pink cotton-candy shrub in two or three chunky matte dusty rose-brown clumps rooted in a short dark cocoa base, good simple silhouette, no white or bright pink.
Cell 4, row 2 column 1: one small thick tan waffle pennant growing diagonally off a short wooden stick, three or four simple waffle indentations, a firm rough cocoa-rock foot; no lettering.
Cell 5, row 2 column 2: one compact low cluster of chunky matte chocolate sprinkles on a ragged chunk of chocolate rock, all attached to the same foot, two cocoa browns, coarse texture.
Cell 6, row 2 column 3: one small dull chocolate bubble in cocoa browns, flat inner and outer planes in related soft browns, no white specular, sparks or shine.
Cell 7, row 2 column 4: one small compact muted warm oat-gray powder-sugar puff of two broad irregular clumps, low contrast and no separate dust dots.
```

### Tief im Säurestrom

[Kontaktbild](screenshots/arena_ambient_acid_sheet.png)

Quelle `assets/environment/themes/acid/source/ambient_source.png`

```text
Create a production sprite sheet of exactly eight original static environmental decorations for the 2D arena game Denti: Divine Dentistry, for Tief im Säurestrom. The attached first image is the approved world mass for this arena and the second is its painted inner edge. They are STYLE AND PALETTE references only, never repeat the layout or full backgrounds. These decorations will be composited directly over that same mass at approximately 50–110 pixels of gameplay height, facing the camera like the existing terrain pieces and assembled as if they grew from or were fixed to the terrain. Slightly elevated three-quarter view, clean confident dark contours with the same weight as the rocks or layered forms, simplified painterly cartoon contour and two to three large flat matte shade steps, moderate detail with readable shape, no glossy highlights, no tiny engraving, no white stroke, no presentation bases, no cast shadows, no floor patches, no aura, no ground or field. Colors: dark blue charcoal, aged mossy brass, and old slate. Very restrained chartreuse tinted olive in metal panels. The active green fluid and lamp glow are pale desaturated yellow-green, no saturated neon.
Exactly 4 columns by 2 rows of equally sized square cells in a 2:1 landscape layout, transparent background with actual alpha. No labels, guides, dividers, text, captions or watermarks. One separate complete silhouette in every cell. Each object centered horizontally and vertically in its cell with generous clear gutters and absolutely no clipping, occupying about 65% to 75% of its cell in the first six cells; the two last motifs are small, about 40% to 48%. Do not draw a second object or loose pixels outside the main silhouette. Keep every anchor part visible with breathing room because the engine atlas will align the objects afterward. No figures, faces, eyes, enemy designs, game loot, coins, weapon designs, speed lines or projectile shapes. Avoid anything of a reward-card or sticker look. The order of the eight subjects is exact:
Cell 0, row 1 column 1: one hanging slate-black insulated cable with an understated moss-brass two-prong plug, one small bend and a clearly visible cable entering at the very top center, dark chunky outline.
Cell 1, row 1 column 2: one low shallow industrial dark-slate basin built into a squat heavy brass-lined metal foot, three-quarter view, a flat pale light yellow-green pool clearly filling its interior, no floating bubbles or aura.
Cell 2, row 1 column 3: one antique warm moss-brass pressure gauge with a broad stable metal foot, faded slate dial with a single needle and 3 or 4 plain ticks, no numbers or letters.
Cell 3, row 1 column 4: one legible brass valve handwheel with three or four blunt spokes bolted to a low dark slate pipe-foot, matte brass with dark recesses.
Cell 4, row 2 column 1: one short inverted slate and brass pipe spout hanging from a stout centered pipe that enters along the top, spout bends once and holds a single muted pale yellow-green stretched drop still attached to the pipe, no floating drop.
Cell 5, row 2 column 2: one compact antique brass industrial lamp bolted onto a flat dark gray metal foot, solid central pane in muted pale yellow-green and three simple metal cage bars, no external light or glare.
Cell 6, row 2 column 3: one small translucent-looking but flat gray steam puff in a compact gentle curve, two or three smoked neutral gray clumps, no detached points or trail.
Cell 7, row 2 column 4: one small pale sage acid bubble, matte with two subtle soft-edged desaturated yellow-green tones within one translucent-looking bubble, no reflection points or trail.
```

### Die letzte Krone

[Kontaktbild](screenshots/arena_ambient_palace_sheet.png)

Quelle `assets/environment/themes/palace/source/ambient_source.png`

```text
Create a production sprite sheet of exactly eight original static environmental decorations for the 2D arena game Denti: Divine Dentistry, for Die letzte Krone. The attached first image is the approved world mass for this arena and the second is its painted inner edge. They are STYLE AND PALETTE references only, never repeat the layout or full backgrounds. These decorations will be composited directly over that same mass at approximately 50–110 pixels of gameplay height, facing the camera like the existing terrain pieces and assembled as if they grew from or were fixed to the terrain. Slightly elevated three-quarter view, clean confident dark contours with the same weight as the rocks or layered forms, simplified painterly cartoon contour and two to three large flat matte shade steps, moderate detail with readable shape, no glossy highlights, no tiny engraving, no white stroke, no presentation bases, no cast shadows, no floor patches, no aura, no ground or field. Colors: deep cool purple and dusk violet stone, subtle tarnished antique yellow gold. Violet light is smoky lilac and candle light pale straw, both only inside the object.
Exactly 4 columns by 2 rows of equally sized square cells in a 2:1 landscape layout, transparent background with actual alpha. No labels, guides, dividers, text, captions or watermarks. One separate complete silhouette in every cell. Each object centered horizontally and vertically in its cell with generous clear gutters and absolutely no clipping, occupying about 65% to 75% of its cell in the first six cells; the two last motifs are small, about 40% to 48%. Do not draw a second object or loose pixels outside the main silhouette. Keep every anchor part visible with breathing room because the engine atlas will align the objects afterward. No figures, faces, eyes, enemy designs, game loot, coins, weapon designs, speed lines or projectile shapes. Avoid anything of a reward-card or sticker look. The order of the eight subjects is exact:
Cell 0, row 1 column 1: one hanging small antique-gold woven banner with muted deep violet bands and a simple embroidered three-tipped crown emblem, enters from one short central top loop, plain fabric edges and a single fold, no text.
Cell 1, row 1 column 2: one low matte violet crystal cluster rooted in a broad charcoal-purple jagged rock foot; two or three blunt large mineral facets, no sparkle trails, read as stationary geology.
Cell 2, row 1 column 3: one small dull antique-gold royal crown permanently affixed to a wide heavy dark violet stone plinth, crown nestled directly into stone, only two matte gold fill shades, no coins, no detached gem points.
Cell 3, row 1 column 4: one low footed antique gold three-arm candelabrum on a purple stone plate, three solid tiny pale-gold flames, dark cartoon contours, no surrounding glow.
Cell 4, row 2 column 1: one hanging antique-gold chain and small sculpted dark-violet flat pendant with brass trim, connected oval links entering at the top center, restrained matte metal.
Cell 5, row 2 column 2: one smoky violet crystal lamp firmly enclosed in a short antique brass frame on a broad violet stone foot; solid lilac glow within the crystal, no external aura.
Cell 6, row 2 column 3: one small muted smoky lilac crystalline scintilla with a compact irregular soft star shape, no outline brighter than the palette, no radiating bolt or additional particles.
Cell 7, row 2 column 4: one small soft muted antique-gold dust wisp in two broad asymmetric clumps, no distinct dots or metallic glare.
```

