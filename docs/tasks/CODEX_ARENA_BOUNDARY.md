# Auftrag für Codex: Arena-Umrandung aus Einzelobjekten

Stand 28.11.2026. Nachauftrag zu [CODEX_ARENA_THEMES.md](CODEX_ARENA_THEMES.md) für Tempel
und Kissen. Danach gilt er als Vorlage für Charge 2. Ändere keinen Spielcode.

## Warum

Im Spiel wirkt die gemalte Randkante (`border_edge`, `border_corner`) wie ein Bilderrahmen
an der Wand und nicht wie ein abgeschlossener Raum. Die Requisiten wirken mit ihren runden
Sockeln und dem hellen Schein wie Aufkleber.

Vorbild ist eine Lichtung im Dschungel: Dichte Pflanzen umschließen die Fläche, ragen
unregelmäßig hinein und bewegen sich leicht im Wind. Die Kamera ist inzwischen auf die Arena
begrenzt. Die Umrandung sitzt also am Bildschirmrand und muss den Raum allein abschließen.

Neu: Die Umrandung besteht aus **vielen einzelnen Objekten**. Das Spiel stellt sie dicht an
dicht und überlappend entlang der Wände auf und lässt sie leicht schwingen (Wind, Atmen,
Flackern). Die bisherige Kante und Ecke entfallen.

## Dateien pro Theme

Ablage wie bisher in `assets/environment/themes/<id>/`, Rohquellen in `source/`.

| Datei | Größe | Inhalt |
| --- | --- | --- |
| `boundary.png` | 2048×1024, Raster 4×2 aus Zellen zu 512 | 8 Umrandungsobjekte, transparent |
| `boundary_corner.png` | 1024×512, Raster 2×1 aus Zellen zu 512 | 2 große Eckgruppen, transparent |
| `details.png` | 1024×1024, Raster 4×4 aus Zellen zu 256 | 16 kleine, Ton-in-Ton-Bodendetails, transparent |

`props.png` wird nicht mehr gebraucht. Gute Requisiten dürfen als Umrandungsobjekte
wiederkommen, aber ohne Sockel und ohne Schein.

### Regeln für `boundary.png` und `boundary_corner.png`

- **Ansicht und Ausrichtung:** von oben bzw. leicht schräg von oben wie die
  Brotato-Lichtung. Jedes Objekt „wächst“ von der **unteren Zellkante** nach oben. Die
  Unterkante liegt später außerhalb der Arena an der Wand, die Spitze ragt in die Arena
  hinein. Das Spiel dreht die Objekte für die vier Seiten.
- **Silhouette:** unregelmäßig und organisch. Breiter Fuß, der fast die ganze Zellbreite
  füllt, damit sich Nachbarobjekte lückenlos überlappen. Die Oberkante ist ausgefranst,
  keine gerade Linie.
- **Farben:** zum Fuß hin dunkler und satter, zur Spitze heller. Kein Schein, kein Sockel,
  kein Rahmen. Ein weicher Schatten nur innerhalb des Objekts.
- **Ohne Text.** Jedes Motiv bleibt in seiner Zelle und ragt nicht in die Nachbarzelle.
- **Bewegung:** Nur die obere Hälfte eines Objekts biegt sich im Wind, die untere bleibt
  fest. Weiche Teile wie Blätter, Federn, Quasten und Stoff gehören deshalb nach oben,
  starre Teile wie Töpfe, Sockel und Steine nach unten. Ganz starre Objekte (Steine,
  Kerzen) sind erlaubt; Claude trägt pro Zelle in `boundary_flex` ein, wie stark sie sich
  bewegen. Nenne in der Prompt-Doku für jede Zelle, ob sie starr, leicht oder weich ist.
- **Eckgruppen:** dichte Häufungen aus mehreren Objekten. Der Fuß sitzt in der **unteren
  linken** Ecke der Zelle, die Gruppe wächst nach oben und nach rechts.

### Regeln für `details.png`

Kleine Bodendetails, die das Spiel zu Hunderten verteilt, so wie die Grasbüschel in der
Lichtung. Sie haben **fast die Bodenfarbe**, sind nur leicht heller oder dunkler und
lenken nicht ab. Keine Münzen, keine Formen, die wie Beute oder Gegner aussehen.

## Motive

### temple

- **boundary:**
  1. Säulenstumpf mit Efeu
  2. Gruppe aus hohen Kerzen
  3. Weihrauchgefäß mit aufsteigendem Rauch
  4. Vorhang- oder Bannerstück
  5. Blumenkübel mit überhängenden Blüten
  6. Zahnpastatuben-Säule
  7. Marmorbrocken mit Moos
  8. Palmwedel in einer Urne
- **boundary_corner:** zerfallene Säulengruppe mit Kerzen und Efeu; Blumenkübel-Gruppe
- **details:** feine Marmoradern-Fragmente, Staubflocken, winzige Goldkrümel, kleine Risse,
  Moospolster, Wachstropfen, alles gedämpft

### pillow

- **boundary:**
  1. Kissenwulst mit Quaste
  2. Deckenfalte
  3. Teddyarm
  4. Sockenbündel
  5. großer Federbausch
  6. Vorhangfransen
  7. Kissen mit Mondmotiv
  8. Garnknäuel mit losem Faden
- **boundary_corner:** Kissenberg mit Teddy und Herzportal; Deckenhaufen mit Wecker
- **details:** Steppnähte, Fussel, kleine Falten, Fadenreste, Knopflöcher, Flusen, alles
  Ton in Ton

## Prüfen

Nach dem Import erzeugt `godot --path . --script res://tools/preview_arena_themes.gd`
die Vorschauen. Bis Claude die Umrandung eingebaut hat, zeigen sie noch die alte Kante.
Lege deshalb zusätzlich ein Kontaktbild pro Theme ab:
`docs/screenshots/arena_boundary_<id>_sheet.png`. Darauf stehen alle Objekte überlappend an
einer Wand, mit Denti in Spielgröße davor.

Prompts kommen in `docs/ARENA_THEME_PROMPTS.md`.
