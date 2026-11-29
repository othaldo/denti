# Auftrag für Codex: Arena-Themes

Stand 28.11.2026. Grundlage ist [ARENA_THEMES.md](../ARENA_THEMES.md); lies dort zuerst
**Lesbarkeit** und **Die fünf Themes**. Dieser Auftrag liefert nur Bilder und ihre
Dokumentation. Das Arena-System ist bereits eingebaut. Ändere deshalb keinen Spielcode.

Es gibt zwei Chargen. Charge 1 umfasst Zahntempel und Kissen. Charge 2 (Zucker, Säure,
Palast) beginnt erst, wenn Charge 1 im Spiel geprüft ist.

## Stil und Referenzen

- Denti-Stil: `assets/denti/reference/denti-initial.png` (nicht überschreiben)
- Kapitelkarten als Ortsreferenz: `assets/story/chapter_cards.png`. Die Reihenfolge ist
  Kissen, Zucker, Säure, Palast.
- Material und Malstil: `assets/environment/dental_arena_floor.png` und
  `assets/items/item_icons_builds.png`
- Bisherige Prompts mit den bekannten Schwächen: `docs/concepts/story-mode-assets-prompts.md`

Allgemein gilt:
- handgemalter, warmer Cartoon-Dentalstil mit weichen Schatten
- streng von oben (orthografisch), ohne Horizont und ohne Isometrie
- kein Text, keine Figuren, keine Gegner
- nicht fotorealistisch, keine flachen Vektorgrafiken

## Dateien pro Theme

Ablage: `assets/environment/themes/<id>/`. Die IDs sind `temple`, `pillow`, `sugar`, `acid`
und `palace`. Rohquellen kommen unverändert nach `assets/environment/themes/<id>/source/`.

| Datei | Größe | Alpha | Inhalt |
| --- | --- | --- | --- |
| `floor.png` | 2048×2048 | nein | Kachelbarer Boden für die Arenamitte. Nahtlos in beide Richtungen. Er wird in 1024 Welteinheiten gezeichnet; Denti ist rund 60 Einheiten groß. |
| `void.png` | 1024×1024 | nein | Kachelbare Außenfläche jenseits des Rands, deutlich dunkler als der Boden. |
| `decals.png` | 1024×1024, Raster 4×4 aus Zellen zu 256 | ja | 16 kleine Bodenmotive, je Motiv mittig und mit mindestens 10 % Rand. Gezeichnet in 40–140 Welteinheiten. |
| `landmarks.png` | 1024×1024, Raster 2×2 aus Zellen zu 512 | ja | 4 große, flache Bodenmotive mit geringem Kontrast. Gezeichnet in 200–360 Welteinheiten. |
| `border_edge.png` | 1024×256 | ja | Waagerecht kachelbare obere Randkante. Die **untere** Bildkante liegt an der Arena, nach oben geht es nach außen. Das Spiel dreht sie für die anderen Seiten. |
| `border_corner.png` | 256×256 | ja | Ecke oben links. Sie schließt an `border_edge` an: unten an die linke Kante, rechts an die obere Kante. |
| `props.png` | 1536×1024, Raster 3×2 aus Zellen zu 512 | ja | 6 große Requisiten für außerhalb der Arena, von oben gesehen. Gezeichnet in 160–320 Welteinheiten. |

Dazu kommt ein gemeinsamer Atlas `assets/environment/themes/particles.png`: 320×64 Pixel,
fünf Zellen zu 64, transparent. Die Reihenfolge ist Tempel-Goldstaub, Kissen-Staubflocke,
Zuckerglitzer, Säureblase und Kristallglitzer.

## Lesbarkeitsregeln für `floor.png`

- mittlere bis dunkle Helligkeit, etwa 28–45 % (HSL), Sättigung höchstens etwa 30 %
- ruhige, kleinteilige Textur ohne Schachbrett und ohne große Fliesen
- Fugen und Muster weichen höchstens rund 8 Prozentpunkte in der Helligkeit ab
- kein Rot, kein Orange, kein Türkis, kein kräftiges Grün
- keine hellen Linien, Kreise oder Pfeile
- keine Mitte, kein Emblem, keine Lichtflecken

Decals und Wahrzeichen bleiben ebenfalls gedämpft, denn sie liegen auch in der Mitte. Nur
`void`, `border_*` und `props` dürfen kräftig und detailreich sein.

## Motive

### temple — Zahntempel (Charge 1)

- **floor:** gedämpfter, graublauer Schmelz-Marmor mit feiner, ruhiger Äderung. Selten
  eine dünne Goldfuge in großem Abstand.
- **void:** dunkler, polierter Tempelstein.
- **decals:**
  1. Schmelzsplitter
  2. feiner Riss
  3. Haarriss mit Abzweig
  4. Weihrauchasche
  5. kleiner Goldtropfen
  6. Goldstaub
  7. Blütenblatt
  8. zwei Blütenblätter
  9. Zahnseidenschlinge
  10. abgebrochene Goldintarsie
  11. kleine Kerzenwachspfütze
  12. Abdruck eines kleinen Zahns
  13. Marmorfleck dunkel
  14. Marmorfleck hell
  15. abgeplatzte Ecke
  16. winziges Zahnsymbol als Intarsie
- **landmarks:**
  1. rundes Zahnmosaik mit sehr geringem Kontrast
  2. Gebetsteppich
  3. rundes Abflussgitter
  4. Sonnenintarsie
- **border:** niedriger Marmorsockel mit Goldkante und kleinen Zahnornamenten
- **props:**
  1. Säule als Zahnpastatube
  2. Opferschale mit Münzen
  3. Kerzengruppe
  4. Zahnbürsten-Statue
  5. Weihrauchgefäß
  6. Blumenschale

### pillow — Unter dem Kissen (Charge 1)

- **floor:** gesteppter Stoff in gedämpftem Lavendel-Graublau, kleines Steppmuster mit
  flachen Nähten und winzigen Knöpfen, leicht faltig
- **void:** dunkle, faltige Bettdecke in Nachtblau
- **decals:**
  1. goldene Sternmünze
  2. zwei Sternmünzen
  3. Popcorn-Zahn
  4. Fussel
  5. Feder
  6. zwei Federn
  7. Krümel
  8. Nähfaden
  9. Knopf
  10. Faltenschatten
  11. Fleck
  12. kleiner Stern
  13. Kissenquaste
  14. Garnknäuel klein
  15. Milchtropfen
  16. Sternfussel
- **landmarks:**
  1. Flicken
  2. offener Reißverschluss mit Schatten
  3. Münzhaufen, flach
  4. Mondlichtfleck, nur weich aufgehellt
- **border:** dicker Kissenwulst mit Kordel und Quasten
- **props:**
  1. Teddypfote
  2. Socke
  3. Kissen mit Mondmotiv
  4. Wecker
  5. Milchglas
  6. leuchtendes Herzportal (wie auf der Kapitelkarte)

### sugar — Das süße Verderben (Charge 2)

- **floor:** Waffel- oder Keksplatten in gedämpftem Karamellbraun. Kein Rosa.
- **void:** dunkle, zähflüssige Schokolade, kachelbar
- **decals:** gedämpfte Streusel (zwei Varianten), Zuckerkristalle, Karamellfleck (zwei
  Varianten), Schokoladensplitter, zerbrochene Lolli-Scheibe, Gummibär-Abdruck,
  Keksbrösel, Puderzucker, Zuckergussklecks, Nusssplitter, Waffelbruch, Kakaostaub,
  Bonbonsplitter, Marzipankrümel
- **landmarks:**
  1. flache Karamellbahn (Kurve)
  2. Keksplatte mit Zuckerguss-Ornament
  3. Bonbonpapier
  4. Schokoladenpfütze, flach
- **border:** Zuckerstangen-Zaun und Schokoladentropfen
- **props:**
  1. Lolli
  2. Gummibär
  3. Pralinenturm
  4. Karamellfass
  5. Zuckerstange
  6. Tortenstück

### acid — Tief im Säurestrom (Charge 2)

- **floor:** Steg aus gedämpftem, graublauem Schiefer mit Messingnieten und schmalen
  Stoßfugen. Kein Elfenbein, kein Grün.
- **void:** grüne Säure, kachelbar, mit Schlieren. Sie wird im Spiel langsam bewegt.
- **decals:** Niete, Nietenreihe, Kratzer, Rostfleck, Kalkablagerung, Schraube,
  Schraubenschlüssel, Ventilrad, Ölfleck, Haarriss, Messingplakette klein, Wasserfleck,
  Dichtungsring, Mutter, Werkzeugabdruck, Zahnsymbol eingraviert
- **landmarks:**
  1. großes Abflussgitter
  2. Wartungsluke
  3. Messingplatte mit Zahnwappen
  4. Rohrschacht-Deckel
- **border:** Messinggeländer mit Rohren
- **props:**
  1. Tank
  2. Rohrbogen
  3. hängender Käfig mit Zähnen, von oben
  4. Manometer
  5. Pumpe
  6. Ventilgruppe

### palace — Die letzte Krone (Charge 2)

- **floor:** dunkler Schiefer mit violettem Unterton und feinen, seltenen Goldintarsien.
  Dunkler und neutraler als `assets/environment/story/palace.png`.
- **void:** tiefviolette Kristallfläche
- **decals:** Kristallsplitter (drei Varianten), Goldstaub, Riss (zwei Varianten),
  zerbrochenes Kronenstück, Brandspur, Juwel, Steinbruch, Goldfaden, Rußfleck, Siegelwachs,
  Zahnsymbol-Intarsie, Splitterhaufen, Kerbe
- **landmarks:**
  1. Kronenmosaik mit sehr geringem Kontrast
  2. Teppichläufer in gedämpftem Weinrot (klar vom Warnungsrot unterscheidbar)
  3. Thronpodest-Schatten
  4. Wappenintarsie
- **border:** Kristallsaum mit Goldkante
- **props:**
  1. Kristallcluster groß
  2. Kristallcluster klein
  3. Banner mit Zahnwappen, von oben
  4. Thronstufen
  5. Käfig der Zahnfee, leer
  6. Fackelhalter

## Vorgehen

1. Die zusammengehörigen Bilder eines Themes gemeinsam erzeugen, damit Licht, Farben und
   Maßstab zueinander passen.
2. Kacheln (`floor`, `void`, `border_edge`) nahtlos machen und prüfen: Lege das Bild im
   Raster 3×3 bzw. 3×1 nebeneinander und vergleiche. Es dürfen keine sichtbaren Kanten und
   keine auffälligen Wiederholungsflecken entstehen.
3. Für jedes Theme ein Kontaktbild ablegen: `docs/screenshots/arena_theme_<id>_sheet.png`.
   Darauf liegen der Boden im Raster 2×2, darüber ein paar Decals und ein Wahrzeichen, an
   einer Seite die Randkante mit Ecke und dahinter `void` und zwei Requisiten. Zum Vergleich
   kommen Denti, ein Zuckerwürfel-Gegner und ein roter Warnkreis in Spielgröße dazu. Das
   Kontaktbild darf aus vorhandenen Sprites zusammengesetzt werden.
4. Die Prompts und Ablagen in `docs/ARENA_THEME_PROMPTS.md` dokumentieren, nach dem Vorbild
   von `docs/ECONOMY_ICON_PROMPT.md`.

## Im Spiel prüfen

Das Arena-System ist eingebaut und lädt die Dateien automatisch aus den oben genannten
Pfaden. Nach dem Ablegen und Importieren
(`godot --headless --import --path .`) erzeugt

`godot --path . --script res://tools/preview_arena_themes.gd`

unter `.godot/arena_themes/` je Theme eine Gesamtansicht und einen Ausschnitt in
Spielgröße. Prüfe beide Ansichten vor der Abgabe.

## Abnahme

- alle Dateien in den angegebenen Größen, mit echter Transparenz, wo verlangt
- Kacheln ohne sichtbare Naht
- `floor.png` hält die Lesbarkeitsregeln ein. Auf dem Kontaktbild sind Denti, der Gegner
  und der Warnkreis sofort zu erkennen.
- Atlaszellen ohne Überlappung, kein Motiv ragt in eine Nachbarzelle
- kein Text in den Bildern, Referenzbilder unverändert
