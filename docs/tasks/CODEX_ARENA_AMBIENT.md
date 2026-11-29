# Auftrag für Codex: Belebte Randakzente für alle fünf Areale

**Teilweise verworfen:** Nur die Momente (Zellen 6–7) werden genutzt; die Akzente 0–5 wirkten
aufgesetzt (siehe [ARENA_THEMES.md](../ARENA_THEMES.md)).

Stand 29.11.2026. Die Randmasse aller Areale ist fertig (siehe
[Stilleitfaden](../ARENA_STYLE_GUIDE.md)). Sie wirkt jetzt zusammenhängend, aber gleichförmig.
Dieser Auftrag liefert pro Areal einen kleinen Atlas mit **statischen Einzelteilen**, die das
Spiel sparsam auf die Masse setzt und selbst bewegt (pendeln, glimmen, atmen, funkeln) oder
selten als kleinen Moment über die Masse ziehen lässt (Feder, Dampf, Blase).

Ändere keinen Spielcode. Das System lädt `ambient.png` automatisch und weiß aus den
Theme-Daten, welche Zelle wie bewegt wird. Zeichne deshalb keine Animationsfolgen.

Die Areale sind unabhängig voneinander. Gib jedes ab, sobald es fertig ist.

## Datei pro Areal

Ablage `assets/environment/themes/<id>/ambient.png`, Rohquellen unverändert in `source/`.

| Datei | Größe | Alpha | Raster |
| --- | --- | --- | --- |
| `ambient.png` | 1024×512 | ja | 4×2 Zellen zu 256×256, Zellen zeilenweise 0–7 |

- **Zellen 0–5: Akzente auf der Masse.** Ein Gegenstand pro Zelle, ungefähr so groß wie
  Denti bis doppelt so groß (das Spiel zeichnet sie 50–110 Welteinheiten hoch; Denti ist
  rund 84 groß).
- **Zellen 6–7: Momente.** Kleine, einfache Teilchen (Feder, Wölkchen, Blase), die das Spiel
  selten über die Masse ziehen lässt. Mittig in der Zelle, höchstens 160 px groß.

### Ankerpunkt pro Zelle

Das Spiel dreht und biegt die Teile um einen festen Punkt. Halte ihn genau ein:

- **stehend** (Standard): Der Gegenstand steht unten mittig auf der Zellenunterkante,
  höchstens 8 px Abstand. Er wird an seinem Fuß gebogen oder skaliert.
- **hängend**: Der Gegenstand hängt oben mittig an der Zellenoberkante, höchstens 8 px
  Abstand. Er pendelt um diesen Punkt.
- **mittig**: nur die Momente (Zellen 6–7).

## Regeln

- **Stil wie die Masse:** dieselben klaren dunklen Konturen, zwei bis drei Schattierungsstufen,
  keine Glanzlichter, mittlerer Detailgrad. Die Teile sollen aussehen, als gehörten sie zur
  gemalten Masse, nicht wie aufgeklebte Sticker.
- **Farben aus der Masse,** eine Stufe heller, damit man sie bemerkt. Die Akzentfarbe des
  Areals darf vorkommen. Leuchtende Teile (Lampe, Kerze, Becken) leuchten blassgold bis
  weißgelb oder in der Akzentfarbe, **nie Rot oder Orange**.
- **Nichts, was wie Gegner, Geschoss oder Beute aussieht:** keine Münzen, Zähne, Bonbons,
  Gummibärchen, keine Gesichter oder Augen, kein Text.
- **Keine Schatten in der Zelle,** das Spiel setzt die Teile auf die Masse.
- **Glow-Teile:** Den leuchtenden Teil hell und flächig malen; das Spiel pulsiert die
  Helligkeit des ganzen Teils.

## Zellen pro Areal

Die Bewegung in Klammern macht das Spiel; sie bestimmt nur den Ankerpunkt.

### pillow — Unter dem Kissen

| Zelle | Inhalt | Anker (Bewegung) |
| --- | --- | --- |
| 0 | goldene Quaste an kurzer Kordel | hängend (pendelt) |
| 1 | kleines Nachtlicht in Mondform | stehend (glimmt) |
| 2 | zusammengerollte Socke, wie schlafend | stehend (atmet) |
| 3 | gestickter Goldstern auf Stoffflicken | stehend (funkelt) |
| 4 | Zipfel einer Bettdecke mit Bommel | stehend (wiegt) |
| 5 | Knopf mit Faden, groß wie Denti | stehend (ruhig) |
| 6 | Daunenfeder | mittig (Moment: segelt) |
| 7 | Flusenwölkchen | mittig (Moment: steigt) |

### temple — Zahntempel

| Zelle | Inhalt | Anker (Bewegung) |
| --- | --- | --- |
| 0 | hängende Efeuranke | hängend (pendelt) |
| 1 | Kerze in kleiner Mauernische, blassgoldene Flamme | stehend (glimmt) |
| 2 | kleine Goldglocke an Kette | hängend (pendelt) |
| 3 | Farn- oder Moosbüschel | stehend (wiegt) |
| 4 | goldenes Zahnrelief im Stein | stehend (funkelt) |
| 5 | Räucherschale aus Stein | stehend (glimmt) |
| 6 | Efeublatt | mittig (Moment: segelt) |
| 7 | Räucherwölkchen | mittig (Moment: steigt) |

### sugar — Das süße Verderben

| Zelle | Inhalt | Anker (Bewegung) |
| --- | --- | --- |
| 0 | hängender Karamelltropfen | hängend (pendelt, zieht sich) |
| 1 | Pfütze aus Schokolade mit Blase | stehend (atmet) |
| 2 | einzelne Zuckerstange, rot-weiß | stehend (funkelt) |
| 3 | Zuckerwattebusch in Braunrosa, gedämpft | stehend (wiegt) |
| 4 | Waffelfähnchen auf Holzstäbchen | stehend (wiegt) |
| 5 | Häufchen aus Schokostreuseln | stehend (ruhig) |
| 6 | Schokoladenblase | mittig (Moment: steigt) |
| 7 | Puderzuckerwölkchen | mittig (Moment: segelt) |

### acid — Tief im Säurestrom

| Zelle | Inhalt | Anker (Bewegung) |
| --- | --- | --- |
| 0 | hängendes Kabel mit Stecker | hängend (pendelt) |
| 1 | kleines Säurebecken mit grünem Glimmen | stehend (glimmt) |
| 2 | Messing-Druckanzeige mit Zeiger | stehend (ruhig) |
| 3 | Ventilrad aus Messing | stehend (ruhig) |
| 4 | Rohrende mit grünem Tropfen | hängend (pendelt, zieht sich) |
| 5 | Messinglampe mit blassgrünem Licht | stehend (glimmt) |
| 6 | Dampfwolke, grau | mittig (Moment: steigt) |
| 7 | Säureblase, blassgrün | mittig (Moment: steigt) |

### palace — Die letzte Krone

| Zelle | Inhalt | Anker (Bewegung) |
| --- | --- | --- |
| 0 | Goldbanner mit Kronenzeichen | hängend (pendelt) |
| 1 | Kristallgruppe in Violett | stehend (funkelt) |
| 2 | kleine Krone auf Steinsockel | stehend (funkelt) |
| 3 | Kerzenleuchter aus Gold, blassgoldene Flammen | stehend (glimmt) |
| 4 | Goldkette mit Anhänger | hängend (pendelt) |
| 5 | Kristalllampe mit violettem Licht | stehend (glimmt) |
| 6 | Kristallfunke | mittig (Moment: steigt) |
| 7 | Goldstaubwölkchen | mittig (Moment: segelt) |

## Prüfen und abgeben

1. Jede Zelle auf Ankerpunkt und Rand prüfen: Nichts darf über die Zellengrenze ragen.
2. `godot --headless --import --path .`
3. `godot --path . --script res://tools/preview_arena_themes.gd`, dann
   `.godot/arena_themes/<id>_play.png` und `<id>_bottom.png` ansehen. Die Teile müssen auf
   der Masse sitzen und dürfen nicht wie Beute oder Gegner wirken.
4. Kontaktbild `docs/screenshots/arena_ambient_<id>_sheet.png`: Atlas auf dunklem und hellem
   Grund, dazu ein Ausschnitt der Masse mit den Teilen und Denti in Spielgröße.
5. Prompts in `docs/ARENA_THEME_PROMPTS.md` ergänzen.
