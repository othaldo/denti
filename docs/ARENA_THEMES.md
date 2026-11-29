# Arena-Themes

Plan vom 28.11.2026. Ziel: Die Arena sieht aus wie der Ort, an dem Denti gerade ist, und
bleibt trotzdem im dichtesten Bullet-Hell-Chaos lesbar. Die Bilder erzeugt Codex nach dem
[Auftrag](tasks/CODEX_ARENA_THEMES.md).

## Stand

**Neue Richtung (28.11.2026):** Die Umrandung aus Einzelobjekten wirkte auch beruhigt
zusammengewürfelt. Ab jetzt gilt der [Stilleitfaden](ARENA_STYLE_GUIDE.md): Jedes Areal ist
ein zusammenhängend gemaltes Gelände. `mass.png` füllt alles außerhalb der Arena,
`edge_h.png` und `edge_v.png` bilden die unregelmäßige Kante mit dunklem Saum, der Boden ist
flach, und kleiner Bodenkram kommt aus `details.png`. Sobald diese drei Dateien vorhanden
sind (`ArenaTheme.is_massive()`), entfallen Umrandungsobjekte, Wahrzeichen und Decals. Die
Kamera zeigt dann `camera_overscan` Einheiten Gelände (Kissen: 170). Die Kanten
wiederholen sich nur entlang der Wand; die untere und die rechte Wand nutzen gespiegelte
Kopien. Pilot ist das Kissen: [Codex-Auftrag](tasks/CODEX_ARENA_PILOT_PILLOW.md).

**Stand 29.11.2026:** Alle fünf Areale sind im neuen Stil fertig: Kissen, Tempel, Zucker,
Säure und Palast. Jedes hat eine eigene untere Kante (`edge_b`) und Eckstücke
(`edge_corner`, `edge_corner_b`), deshalb steht unten nichts mehr kopf und an den Ecken
gibt es keinen Absatz. Damit die Areale nicht platt wirken:

- Die Masse dunkelt nach außen ab (`mass_far_shade`, `mass_falloff`).
- Die Kante wirft einen Schatten, der ihrer Silhouette folgt (`edge_shadow`,
  `edge_shadow_offset`).
- 420 Teile Bodenkram, dunkler getönt (`detail_tint`).

Alle Böden liegen bei 36–37 % Helligkeit und 10–14 % Sättigung. Die Kamera zeigt 170
Einheiten Gelände.

Die folgenden Abschnitte beschreiben den Weg dorthin.


Das System ist seit 28.11.2026 eingebaut (Schritt 1 der Reihenfolge):

- `ArenaTheme` (`scripts/data/arena_theme.gd`) und `ArenaThemeCatalog` mit den fünf
  Themes unter `data/arena_themes/`.
- `DentiArena` zeichnet in Schichten: Außenfläche, Boden, großflächige Variation,
  Wahrzeichen, Decals, Licht, Rand mit Schatten und Requisiten. Dazu kommen Partikel.
- Bilder werden nach Konvention aus `assets/environment/themes/<id>/<teil>.png` geladen.
  Fehlt ein Bild, bleibt die alte Schicht stehen: gestreckter Boden und Code-Wände. Sobald
  Codex die Dateien ablegt und Godot sie importiert, wirken sie ohne Codeänderung.
- Der Layout-Seed wird mit dem Run gespeichert (`arena_seed`). Bosswellen tönen den Boden
  über `set_boss_mood()`.
- Partikel entfallen bei Sparsam-Grafik und bei reduzierter UI-Bewegung.
- Test: `tests/arena_themes.gd`.
- Vorschau aller Themes: `godot --path . --script res://tools/preview_arena_themes.gd`
  schreibt nach `.godot/arena_themes/` je eine Gesamtansicht und einen Ausschnitt in
  Spielgröße mit Denti, Gegner und Warnkreis.

Die Werte für Licht, Vignette, Decal-Anzahl und Partikel stehen in den Theme-Ressourcen.
Sie werden mit den echten Bildern nachjustiert.

**Charge 1 (Tempel und Kissen)** ist seit 28.11.2026 eingebaut und abgestimmt. Prompts:
[ARENA_THEME_PROMPTS.md](ARENA_THEME_PROMPTS.md). Erkenntnisse aus der Abstimmung:

- Mit 56 Decals in 48–128 Einheiten wurde es zu unruhig. Popcorn-Zähne und Sternmünzen sahen
  aus wie Gegner und Beute. Jetzt sind es 36 Decals in 32–76 Einheiten, in der Mitte mit
  Alpha 0,4.
- Motive, die mit Beute oder Gegnern verwechselt werden können, sind über `decal_weights`
  selten gemacht: Münzen und Popcorn beim Kissen, rote Blütenblätter beim Tempel.
- Das Licht ist auf Alpha 0,06 gesenkt; bei 0,12 wirkte der Boden milchig.
- Unter der Warnungsdichte-Vorschau (20 Warnungen mit Bossmischung) bleiben Denti, Gegner,
  Geschosse und Warnkreise auf dem dunkleren Boden klar lesbar.

**Erste Rückmeldung (28.11.2026):** Der gemalte Rand wirkte wie ein Bilderrahmen an der Wand
und nicht wie ein abgeschlossener Raum. Was sich seitdem geändert hat:

- Die Kamera ist auf die Arena begrenzt, mit 56 Einheiten Spielraum über den Rand und oben
  zusätzlich 110 für den Wellen-Timer (`DentiArena.bind_camera`). Wie in Brotato sitzt die
  Umrandung damit am Bildschirmrand. Gegner-Spawns rechnen mit dem tatsächlichen
  Kamerausschnitt (`_view_center()`), damit sie an Wänden nicht im Bild erscheinen.
- Die Außenfläche wird mit Abstand dunkler (`void_near_shade`, `void_far_shade`,
  `void_falloff`).
- Nur Kacheln werden wiederholt (`ArenaTheme.tiled()`). Das hat feine Linien an Ecken und
  Atlaszellen beseitigt.
- **Umrandung aus Einzelobjekten** ([Codex-Nachauftrag](tasks/CODEX_ARENA_BOUNDARY.md)):
  Sobald `boundary.png` existiert, ersetzt sie die gerade Kante und die Requisiten.
  - **Aufrecht:** Alle Objekte stehen aufrecht wie in einer leicht schrägen Draufsicht.
    Oben stehen sie hinter der Kante, unten ragen sie von vorn in die Arena, an den Seiten
    stehen sie in einer Reihe. Gezeichnet wird von hinten nach vorn nach ihrem Fuß. Dazu
    kommen eine abgedunkelte zweite Reihe und vier Eckgruppen. `boundary_reach` bestimmt, wie
    weit sie hineinragen. Gedrehte Objekte haben nicht funktioniert: Kerzen und Urnen hingen
    oben kopfüber.
  - **Wind:** Jedes Objekt ist ein `Polygon2D` mit Drehpunkt am Fuß und einem Knick auf
    halber Höhe. Der Shader `scripts/game/arena_sway.gdshader` biegt nur den Teil über dem
    Knick; Töpfe und Sockel bleiben stehen. Wie stark, bestimmt `boundary_flex` pro
    Atlaszelle (0 = Stein, Kerze, Tube; 1 = Feder). Die Phase hängt von der Position ab, und
    gleiche Flexibilität teilt sich ein Material. Ganze Objekte zu drehen ließ auch Steine
    wiegen. Das Wiegen entfällt bei Sparsam-Grafik und reduzierter UI-Bewegung.
  - **Natürliche Kante:** Ein langsames Rauschen entlang jeder Wand lässt Gruppen an manchen
    Stellen bis zu 0,42 Objekthöhen tiefer und größer in die Arena wachsen, an anderen
    zurückweichen. Statt des geraden Schattenstreifens wirft jedes Objekt einen weichen
    Schatten. Einzelne Ausreißer-Objekte vor der Kante wurden verworfen: Gummibärhäufchen
    sahen aus wie Beute, Schläuche und Käfige wie Hindernisse ohne Kollision.
  - **Bodendetails:** `details.png` verteilt `detail_count` Ton-in-Ton-Details; 45 % davon
    liegen in einem Streifen an den Wänden und dünnen nach innen aus.

**Charge 2 (Zucker, Säure, Palast)** ist seit 28.11.2026 eingebaut, im neuen Format mit
Umrandung aus Einzelobjekten und Ton-in-Ton-Details. Gemessene Bodenwerte (HSL):

| Theme | Helligkeit | Sättigung |
| --- | ---: | ---: |
| Tempel | 37 % | 11 % |
| Kissen | 36 % | 14 % |
| Zucker | 37 % | 21 % |
| Säure | 35 % | 14 % |
| Palast | 32 % | 9 % |

Die Zuckerwürfel-Gegner (75 % Helligkeit) heben sich klar vom Zuckerboden ab. Der hängende
Käfig der Säure steht in einem festen Gestell und ist deshalb starr eingetragen.

Hinweise für Charge 2: Decals, die wie Beute aussehen (Münzen, Bonbons, Gummibären), sollten
gedämpft und klein bleiben oder ganz entfallen.

## Ausgangslage

- `Arena._draw()` streckt ein einzelnes 1672×941-Bild über die ganze Arena. Die Arena ist
  mindestens 1920×1080 Welteinheiten groß, und auf einem 4K-Monitor wird jede Welteinheit
  dreifach dargestellt. Das Bild wird also stark vergrößert und wirkt matschig.
- Die vier Story-Böden sind fast nur umgefärbte Kopien desselben Fliesenbodens. Nur das
  Kissen hat ein eigenes Steppmuster. Die Kapitelkarten im Reisescreen zeigen dagegen vier
  völlig verschiedene Orte.
- Im Bild sieht man etwa 6×4 große Fliesen. Jede Stelle der Arena sieht gleich aus, und
  zwischen Runs ändert sich nichts.
- Die Deko liegt nur in den Bildecken und ist im Kampf kaum zu sehen.
- Die Wände sind graue Code-Rechtecke ohne Tiefe. Es gibt kein Licht und keine Bewegung.

Eine Lehre aus den bisherigen Prompts in `concepts/story-mode-assets-prompts.md`: Ein
einzelnes 16:9-Bild „mit leerer Mitte“ liefert immer wieder ein generisches Fliesenraster.
Deshalb besteht jede Arena künftig aus mehreren Bausteinen, die das Spiel zusammensetzt.

## Aufbau einer Arena

Von hinten nach vorne:

1. **Außenfläche:** kachelbare Textur außerhalb der Arena, zum Beispiel Bettdecke,
   Schokolade oder Säure. Optional scrollt sie langsam (Säure, Karamell).
2. **Boden:** kachelbare Textur in Originalauflösung. 2048 Pixel entsprechen 1024
   Welteinheiten. Im Bild sieht man davon ungefähr anderthalb Kacheln.
3. **Großflächige Variation:** eine weiche Rauschmaske aus dem Code, die Bereiche leicht
   heller oder dunkler macht. Sie bricht die Wiederholung, ohne ein Bild zu brauchen.
4. **Wahrzeichen:** zwei bis vier große, flache Bodenmotive (Teppich, Mosaik, Gitter),
   die pro Run zufällig liegen, aber nie in der Spawnzone direkt bei Denti.
5. **Decals:** 40–70 kleine Motive (Krümel, Risse, Münzen), zufällig verteilt. In der
   Mitte sind sie schwächer (Alpha 0,55), zum Rand hin kräftiger (Alpha 1).
6. **Rand:** gemalte Kante mit Ecken, nach innen ein weicher Schatten.
7. **Requisiten außerhalb:** große Objekte jenseits des Rands (Teddy, Zuckerstangen,
   Tanks). Man sieht sie, wenn Denti nah an der Wand kämpft.
8. **Licht:** eine Lichtmaske aus dem Code, eine Vignette und eine Farbtönung pro Theme.
   Bei Bosswellen verschiebt sich die Tönung leicht.
9. **Partikel:** wenige, langsame Teilchen pro Theme, zum Beispiel Staub, Glitzer oder
   Blasen. `CPUParticles2D`, damit es auch im Web läuft.

Die Lage der Decals und Wahrzeichen bestimmt ein Seed, der mit dem Run gespeichert wird.
Fortsetzen zeigt dieselbe Arena. Alle statischen Schichten zeichnet `_draw()` nur bei
`queue_redraw()`, also bei Themewechsel und Größenänderung. Im Kampf kostet das nichts.

## Daten

Neue Ressource `ArenaTheme`, angelehnt an `StoryChapter`:

| Feld | Inhalt |
| --- | --- |
| `id` | `temple`, `pillow`, `sugar`, `acid`, `palace` |
| `floor_texture`, `floor_world_size` | Bodenkachel und ihre Größe in Welteinheiten |
| `void_texture`, `void_scroll` | Außenfläche und optionale Bewegung |
| `decal_atlas`, `decal_grid`, `decal_weights` | Atlas 4×4, Häufigkeit je Zelle |
| `decal_count`, `decal_scale` | Anzahl und Größenbereich |
| `landmark_atlas`, `landmark_count` | Atlas 2×2 und Anzahl pro Run |
| `border_edge`, `border_corner`, `border_depth` | Randkante, Ecke, Tiefe nach außen |
| `prop_atlas`, `prop_count` | Atlas 3×2 für Requisiten außerhalb |
| `light_color`, `light_center`, `vignette` | Licht und Vignette |
| `boss_tint` | Tönung während Bosswellen |
| `particle_cell`, `particle_color`, `particle_amount` | Umgebungsteilchen |

`StoryChapter` bekommt ein Feld `arena_theme`. Der freie Run nutzt das Standard-Theme
`temple`. Die bisherigen Felder (`floor_texture` und die Wandfarben) bleiben vorerst als
Rückfall erhalten, bis alle Themes fertig sind.

## Lesbarkeit

Diese Regeln gelten für die Mitte der Arena. Am Rand darf es bunter werden.

- **Helligkeit:** Der Boden liegt im mittleren bis dunklen Bereich, ungefähr 28–45 %
  Helligkeit (HSL). Denti ist weiß, Gegner und Geschosse sind gesättigt. Ein heller Boden
  schluckt Denti.
- **Sättigung:** höchstens etwa 30 %. Innerhalb einer Kachel schwankt die Helligkeit nur
  wenig; Fugen und Muster weichen höchstens rund 8 Prozentpunkte ab.
- **Verbotene Farben in der Mitte:**
  - Rot und Orange (Warnungen, gegnerische Geschosse)
  - Türkis und Cyan (Geschosse des Spielers)
  - kräftiges Grün (Plaque, Säure-Telegraphen)
- **Keine Linien, die wie Warnungen aussehen:** keine durchgehenden hellen Linien, Kreise
  oder Pfeile.
- **Kontrolle:** Für jedes Theme gibt es Screenshots mit der Warnungsdichte aus
  `preview_warning_density.gd`, also 20 Warnungen und eine Bossmischung. Das Theme gilt
  erst als fertig, wenn alles darin lesbar bleibt.

## Die fünf Themes

### Zahntempel (Endlosmodus ab Welle 21)

- **Idee:** Denti ist göttlich, also kämpft er in seinem Tempel.
- **Boden:** gedämpfter, graublauer Schmelz-Marmor mit feiner Äderung. Goldfugen gibt es
  nur selten, in großen Abständen, und keine Schachbrettfliesen.
- **Decals:** Schmelzsplitter, feine Risse, Weihrauchasche, kleine Goldtropfen,
  verstreute Opfer-Zahnseide, Blütenblätter.
- **Wahrzeichen:** ein rundes Zahnmosaik mit sehr geringem Kontrast, ein Gebetsteppich, ein
  Abflussgitter, ein Sonnenmuster aus Intarsien.
- **Rand:** ein niedriger Marmorsockel mit Goldkante.
- **Außen:** dunkler Tempelboden.
- **Requisiten:** Säulen als Zahnpastatuben, Opferschalen, Kerzen, eine Zahnbürsten-Statue.
- **Licht:** warmer Kegel wie von einer Behandlungslampe von oben in der Mitte, kühlere
  Ränder.
- **Partikel:** goldener Staub.

### Kapitel I: Unter dem Kissen (Wellen 1–5, Plaquula)

- **Idee:** nachts im Bett. Die Zahnfee hat ihr Versteck unter dem Kopfkissen.
- **Boden:** gesteppter Stoff in gedämpftem Lavendel-Graublau mit flachen Nähten und
  kleinen Knöpfen. Das Muster ist kleiner als heute, damit es nicht wie ein Raster wirkt.
- **Decals:**
  - goldene Sternmünzen
  - Popcorn-Zähne
  - Fusseln, Federn, Krümel
  - ein Nähfaden
  - ein kleiner Knopf
- **Wahrzeichen:** ein Flicken, ein offener Reißverschluss mit Schatten, ein Münzhaufen,
  ein Mondlichtfleck.
- **Rand:** ein dicker Kissenwulst mit Kordel.
- **Außen:** dunkle, faltige Bettdecke.
- **Requisiten:** Teddypfote, Socke, Kissen mit Mondmotiv, Wecker, Milchglas und das
  leuchtende Herzportal.
- **Licht:** kühles Mondlicht schräg von einer Seite, dunkle Ränder.
- **Partikel:** langsam schwebende Staubflocken.

### Kapitel II: Das süße Verderben (Wellen 6–10, Don Karamello)

- **Idee:** im Zuckerreich unter dem Schloss von Don Karamello.
- **Boden:** Waffel- oder Keksplatten in gedämpftem Karamellbraun. **Kein Rosa im Boden**,
  denn die Zuckergegner sind rosa und beige.
- **Decals:**
  - Streusel, gedämpft
  - Zuckerkristalle
  - Karamellflecken
  - Schokoladensplitter
  - eine zerbrochene Lolli-Scheibe
  - ein Gummibär-Abdruck
- **Wahrzeichen:** eine flache Karamellbahn. Sie ist nur Deko und kein Gefahrenbereich,
  und sie fließt nicht durch die Spawnzonen. Dazu eine Keksplatte mit Zuckerguss-Ornament
  und ein Bonbonpapier.
- **Rand:** Zuckerstangen-Zaun und Schokoladentropfen.
- **Außen:** zähflüssige Schokolade, die langsam scrollt.
- **Requisiten:** Lollis, Gummibären, ein Pralinenturm, ein Karamellfass.
- **Licht:** warmes Orange-Rosa von oben, Ränder in Schokoladenbraun.
- **Partikel:** wenige Zuckerglitzer.

### Kapitel III: Tief im Säurestrom (Wellen 11–15, Korrodon)

- **Idee:** ein Mundspülwerk. Ein Steg führt über die Säure, und in Käfigen hängen
  gefangene Zähne.
- **Boden:** Steg aus gedämpftem, graublauem Schiefer mit Messingnieten und schmalen
  Stoßfugen. **Kein Elfenbein**, sonst geht Denti darauf unter. **Kein Grün in der Mitte.**
- **Decals:** Nieten, Kratzer, Rostflecken, kleine Kalkablagerungen, ein Schraubenschlüssel,
  ein Ventilrad.
- **Wahrzeichen:** ein großes Abflussgitter, eine Wartungsluke, eine Messingplatte mit
  Zahnwappen.
- **Rand:** ein Messinggeländer mit Rohren.
- **Außen:** grüne Säure, die langsam fließt. Das ist die einzige Stelle mit kräftigem
  Grün, und sie liegt außerhalb der Arena.
- **Requisiten:** Tanks, Rohrbögen, ein hängender Käfig mit Zähnen, ein Manometer, eine
  Pumpe.
- **Licht:** grünes Glühen von außen, der Steg ist neutral beleuchtet.
- **Partikel:** aufsteigende Blasen, nur über der Säure.

### Kapitel IV: Die letzte Krone (Wellen 16–20, Karies-Imperator)

- **Idee:** der Kristallpalast des Imperators mit Thronsaal.
- **Boden:** dunkler Schiefer mit violettem Unterton und feinen, seltenen Goldintarsien.
  Er ist dunkler und neutraler als heute, weil die violetten Bakterien sonst untergehen.
- **Decals:** Kristallsplitter, Goldstaub, Risse, ein zerbrochenes Kronenstück,
  Brandspuren.
- **Wahrzeichen:** ein Kronenmosaik, ein roter Teppichläufer (gedämpft und vom Rot der
  Warnungen klar unterscheidbar), ein Thronpodest-Schatten.
- **Rand:** ein Kristallsaum mit Goldkante.
- **Außen:** tiefviolette Kristallfläche.
- **Requisiten:** Kristallcluster, Banner mit Zahnwappen, Thronstufen am oberen Rand, der
  Käfig der Zahnfee.
- **Licht:** violettes Licht, bei Bosswellen ein enger Spot auf die Mitte.
- **Partikel:** Kristallglitzer.

## Kampfspuren

Diese Stufe ist optional und kommt nach den Themes:

- Gegner hinterlassen beim Tod kurz einen verblassenden Fleck in der Farbe ihres Themes,
  höchstens 24 gleichzeitig.
- Bei Phasenwechseln von Bossen erscheinen dauerhaft Risse für den Rest der Welle.

## Reihenfolge

1. **System:** `ArenaTheme`, das neue Zeichnen der Arena, Seed im Run-Speicher und
   Platzhalter-Assets. Das Spiel sieht danach nicht schlechter aus als heute. Dazu kommen
   Tests für Seed, Fortsetzen, Themewechsel und dass der Rand die Kollision nicht verändert.
2. **Codex-Charge 1:** Zahntempel und Kissen. Danach im Spiel prüfen und die Regeln oder den
   Auftrag nachschärfen.
3. **Codex-Charge 2:** Zucker, Säure und Palast, mit Umrandung aus Einzelobjekten:
   [Auftrag](tasks/CODEX_ARENA_CHARGE_2.md). Die Theme-Daten (Decals, Licht, Flexibilität
   pro Zelle) sind schon eingetragen.
4. **Feinschliff:** Licht, Partikel und Bosstönung pro Theme, dann die Kampfspuren.
5. **Aufräumen:** die alten Story-Böden und Wandfarben entfernen, die Doku aktualisieren.

Performance: Mobil und im Web wird die Bodenkachel per Import auf 1024 Pixel begrenzt. Die
Partikel fallen weg, wenn die Qualität auf Sparsam steht.

## Stand 29.11.2026: Wechsel, untere Kante, belebter Rand

- **Areal pro Welle:** Der freie Run folgt der Story-Route, fünf Wellen pro Areal: Kissen,
  Zucker, Säure, Palast. Im Endlosmodus folgt der Tempel, danach beginnt die Route von vorn
  (`ArenaThemeCatalog.for_wave`). Fortsetzen zeigt das Areal der gespeicherten Welle.
- **Untere Kante sperrt:** Die untere Masse steht vor dem Boden. Denti, Gegner und Spawns
  enden deshalb `edge_block` (76) vor ihr (`DentiArena.bottom_inset`). Oben und seitlich
  liegt die Masse hinter der Action und darf überlappt werden.
- **Belebter Rand:** Die gemalte Masse lebt selbst. `arena_mass_life.gdshader` findet Teile
  über ihre Farbe (Farbton, Mindestsättigung, Mindesthelligkeit; Werte `life_*` im Theme)
  und animiert sie an Ort und Stelle: Kissen funkelt in Sternen und Quasten, Tempel-Efeu
  raschelt und Goldfugen glänzen, Glanz läuft über die Zuckerstangen, Säurebecken pulsieren
  und wabern, Palastgold glänzt und Kristallflächen blitzen kurz. Der graue Boden trifft
  keinen Schlüssel und bleibt ruhig.
- **Momente:** Alle 14–30 Sekunden zieht ein Teilchen aus `ambient.png` (Zellen 6–7, Auftrag
  [CODEX_ARENA_AMBIENT.md](tasks/CODEX_ARENA_AMBIENT.md)) über die sichtbare Masse: Feder,
  Blatt, Dampf, Blase, Funke (`ArenaAmbient`, Daten `ambient_moments`). Sie berühren nie den
  Boden.
- **Verworfen:** Stehende und hängende Einzelakzente auf der Masse (Zellen 0–5 des Atlas)
  wirkten wie beliebig aufgeklebt, etwa ein Kronleuchter auf einem zufälligen Stein. Die
  Zellen bleiben im Atlas, werden aber nicht genutzt.
- Bei reduzierter Bewegung oder Sparsam-Grafik entfallen Shader und Momente.
