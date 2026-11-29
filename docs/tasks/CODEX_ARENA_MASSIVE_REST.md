# Auftrag für Codex: Tempel, Zucker, Säure und Palast im neuen Stil

Stand 29.11.2026. Der Kissen-Pilot im neuen Stil ist abgenommen. Dieser Auftrag überträgt
ihn auf die übrigen vier Areale. Lies zuerst den [Stilleitfaden](../ARENA_STYLE_GUIDE.md)
und schau dir die fertigen Kissen-Dateien als Maßstab an:
`assets/environment/themes/pillow/mass.png`, `edge_h.png`, `edge_v.png`, `floor.png` und
`details.png`. Ändere keinen Spielcode; das System lädt die Dateien automatisch.

Die Areale sind unabhängig voneinander. Gib jedes ab, sobald es fertig ist.

## Was der Pilot gelehrt hat

- **Zusammenhang statt Einzelobjekten:** Die durchgehende Masse aus zwei Motiven in einer
  Farbfamilie mit dunklem Saum wirkt als Ort. Halte dich genau an die zwei Motive aus dem
  Leitfaden.
- **Nicht platt werden:**
  - Die Masse braucht innere Tiefe: hintere Formen dunkler, vordere heller, klare Konturen
    zwischen den Formen. Das Spiel dunkelt sie zusätzlich nach außen ab.
  - Bodenkram (`details.png`) muss als kleine Dinge lesbar sein, nicht als Schlieren:
    klare Silhouetten, im Bodenton, eine Stufe dunkler. Das Spiel tönt sie noch etwas dunkler.
  - Die Kante wirft im Spiel automatisch einen Schatten auf den Boden. Male ihn nicht mit.
- **Boden flach im Mittelton,** fast ohne Struktur. Die Lebendigkeit kommt vom Bodenkram.
- **Unten nicht kopfstehend:** Jedes Areal bekommt eine eigene untere Kante und eigene
  Eckstücke, damit unten nichts gespiegelt werden muss.

## Dateien pro Areal

Ablage `assets/environment/themes/<id>/`, Rohquellen unverändert in `source/`. Die alten
Dateien (`boundary*`, `landmarks`, `decals`, `props`, `border_*`, `void`) bleiben liegen,
bis Claude sie entfernt.

| Datei | Größe | Alpha | Inhalt |
| --- | --- | --- | --- |
| `mass.png` | 1024×1024 | nein | kachelbare Randmasse, nahtlos in beide Richtungen, gezeichnet in 768 Welteinheiten |
| `edge_h.png` | 1024×384 | ja | obere Kante, waagerecht kachelbar: oben 60 % Masse, darunter Abbruchlinie mit Saum, unten transparent |
| `edge_b.png` | 1024×384 | ja | untere Kante, waagerecht kachelbar: unten 60 % Masse, darüber Abbruchlinie mit Saum, oben transparent; Formen aufrecht |
| `edge_v.png` | 384×1024 | ja | linke Kante, senkrecht kachelbar: links 60 % Masse, rechts Abbruchlinie mit Saum, dann transparent; das Spiel spiegelt sie für rechts |
| `edge_corner.png` | 576×576 | ja | innere Ecke oben links: Masse oben und links, Abbruchlinie waagerecht bei y 420–500 und senkrecht bei x 420–500, unten rechts transparent |
| `edge_corner_b.png` | 576×576 | ja | innere Ecke unten links: Masse unten und links, Abbruchlinie waagerecht bei y 76–156 und senkrecht bei x 420–500, oben rechts transparent |
| `floor.png` | 2048×2048 | nein | flacher Boden im Mittelton, nahtlos |
| `details.png` | 1024×1024, 4×4 zu 256 | ja | 16 kleine Bodenteile mit klarer Silhouette im Bodenton |

Die Ecken schließen nahtlos an die Kanten an. Ihre Außenseiten blendet das Spiel weich in
die Masse aus.

## Areale

### temple — Zahntempel (freier Run)

- **Masse:** Mauerwerk aus großen Schmelzblöcken, überwuchert von Efeu. Graublau mit
  gedämpftem Moosgrün, Gold nur als feine Fugen oder Ornament.
- **Boden:** Graublau, matter Marmor, kaum Äderung.
- **Bodenkram:** Steinsplitter, kleine Efeublätter, Mörtelkrümel, Risse.

### sugar — Das süße Verderben

- **Masse:** Schokoladenfels mit Zuckerstangen, die zwischen den Felsen stecken.
  Schokoladenbraun, Zuckerstangen sparsam rot-weiß als einziger Akzent.
- **Boden:** Karamellbraun mit feiner Waffelstruktur. Kein Rosa.
- **Bodenkram:** Waffelkrümel, Schokosplitter, Zuckerkörner, Karamelltropfen. Keine
  Bonbons, Gummibären oder Zuckerwürfel (Gegner und Beute).

### acid — Tief im Säurestrom

- **Masse:** Geflecht aus Messing- und Eisenrohren mit eingelassenen Säurebecken. Messing
  und Dunkelgrau; Säuregrün nur in den Becken.
- **Boden:** Graublauer Schiefer, kein Grün.
- **Bodenkram:** Nieten, Schrauben, Rostflecken, Kalkkrümel, kleine Risse.

### palace — Die letzte Krone

- **Masse:** Kristallgestein in Tiefviolett mit Goldornamenten (Bänder, Kronenspitzen).
  Gold nur als Akzent.
- **Boden:** Dunkelgrau-Violett, Stein.
- **Bodenkram:** Kristallsplitter, Goldkrümel, Steinbrocken, kleine Risse.

## Prüfen und abgeben

1. Nahtlos prüfen: `mass` und `floor` im Raster 3×3, die waagerechten Kanten 3×1, `edge_v` 1×3.
2. `godot --headless --import --path .`
3. `godot --path . --script res://tools/preview_arena_themes.gd`, dann
   `.godot/arena_themes/<id>_full.png`, `<id>_play.png` und `<id>_corner.png` ansehen.
4. Kontaktbild `docs/screenshots/arena_massive_<id>_sheet.png` mit Masse, allen Kanten,
   den Ecken und dem Boden samt Bodenkram, dazu Denti und ein Warnkreis in Spielgröße.
5. Prompts in `docs/ARENA_THEME_PROMPTS.md` ergänzen.
