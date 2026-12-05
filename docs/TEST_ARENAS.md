# Testarenen im Web-Build

Die Testarenen sind Bestandteil des normalen Web-Releases. Im Hauptmenü **siebenmal Einstellungen öffnen und jeweils zurückgehen**. Danach erscheint **Code eingeben**. Der Eintrag bleibt nach dem Neuladen freigeschaltet. Ein Besuch einer anderen Hauptmenüseite unterbricht die noch nicht abgeschlossene Siebenerfolge; Besuche der Pause-Einstellungen zählen nicht.

| Code | Test |
| --- | --- |
| `debug map` | Volle Welle-17-Arena: 110 Gegner, anfangs 1200 XP-/Münzdrops, eine Dreifaltigkeitsbürste und zwei magische Zahnbürsten auf Tier IV, On-hit-Items |
| `debug enemies` | Gleiche 110 Gegnerarten und Welle 17, aber ohne eigene Waffen, Items oder Beute; Gegner bewegen sich und greifen weiterhin an |
| `bacteria charge` | 60 Bakterien in Welle 17 ohne eigene Waffen, Items oder Beute; isolierter Ansturmtest |
| `boss charge` | Ein Karieskönig in Welle 15 mit einer Tier-IV-Zahnbürste; zum Prüfen des ersten Charge und späterer Attacken |

Groß-/Kleinschreibung und zusätzliche Leerzeichen zwischen den Wörtern sind egal. Unbekannte Codes zeigen eine Meldung und starten keinen Run.

Der Web-Export aktiviert Godots [virtuelle Tastatur](https://docs.godotengine.org/en/stable/classes/class_editorexportplatformweb.html#class-editorexportplatformweb-property-html-experimental-virtual-keyboard), damit das Codefeld auf Touch-Geräten die Bildschirmtastatur öffnen kann.

Die Gegner erhalten sehr viel Lebensenergie, damit die Arena für wiederholbare Performancevergleiche gefüllt bleibt. Denti erhält ebenfalls hohe Lebensenergie. Angriffe, Bewegung, Geschosse, Item-Procs und Markierungsdetonationen laufen über die normalen Spielsysteme. Der normale Wellen-Timer ist ausgesetzt: keine automatische Folgewelle, kein Shop und keine Level-up-Unterbrechung. Denti kann auch per Touch normal bewegt werden.

Die Testanzeige zeigt Gegner, Geschosse, Beute, durchschnittliche FPS und das niedrigste gemessene Einsekunden-FPS-Fenster. Zusätzlich zeigt sie die längste einzelne Framezeit und die Zahl der Frames über 25 ms. Die Messung verwendet echte verstrichene Zeit. Pause/Fokuswechsel setzen die Messung zurück. Die Build-ID steht daneben, damit Handy-Ergebnisse einem Deployment zugeordnet werden können. Die normale FPS-Anzeige ist während des Tests ebenfalls sichtbar; gespeicherte FPS- und Grafikoptionen werden dafür nicht geändert.

**Pause → Test neu starten** setzt die Arena auf das feste Preset zurück. **Pause → Hauptmenü** verlässt den Test. Die Testarenen speichern ausschließlich in `user://test_arena_run.json`; dieser temporäre Stand wird beim Verlassen entfernt. Der normale Run bleibt unverändert und kann danach mit **Fortsetzen** gespielt werden. Testläufe schreiben keine normalen Run-Berichte, schalten keine Schwierigkeit frei und entdecken keine normalen Fusionen.

Für einen Kaltstart-Test von `boss charge` zuerst die Seite neu laden. Ein Neustart der Testarena setzt den Boss zurück, behält aber bereits geladene GPU-Ressourcen.

Für den Performancevergleich auf dem Handy zunächst `debug map`, anschließend `debug enemies` jeweils mindestens 20 Sekunden spielen. Gleiche Grafikoption und ähnliche Position verwenden; FPS Ø/Minimum und Build-ID vergleichen. Der zweite Code isoliert Gegnerarbeit und gegnerische Geschosse, während der erste auch Waffen, Trefferprüfungen, Statuseffekte und Item-Procs enthält. Die Angriffstimer können sich unterscheiden. Die FPS der Testarenen mit dauerhaft 110 nahezu unsterblichen Gegnern sind keine Aussage über die durchschnittliche FPS eines normalen Runs.

## Diagnose der vollen Arena

Diese Varianten verwenden denselben Build, dieselben 110 Gegner, dieselbe Beute und denselben Zufallsstart wie `debug map`. Sie ergänzen eine CPU-Stichprobenmessung und **Bericht kopieren**. Der Button kopiert einen JSON-Bericht mit Build-ID, FPS, Framezeiten, Objektzahlen, Zeichenaufrufen, Teilzeiten und der letzten Speicherdauer in die Zwischenablage.

| Code | Vergleich |
| --- | --- |
| `debug profile` | Volle Arena mit Messung; Ausgangspunkt für alle Diagnosevergleiche |
| `debug profile text` | Schadenszahlen unsichtbar; Erzeugung und Animation laufen weiter |
| `debug profile effects` | Zusätzliche Zeichnungen von Waffen, Gegnern, Items und Evolutionen sowie Angriffswarnungen aus; Sprites, Schatten und Geschossgrafiken bleiben |
| `debug profile weapons` | Eigene Waffen- und Evolutionsangriffe aus; Gegner, Items und Beute bleiben |
| `debug profile hits` | Trefferfolgen bei Gegnern aus: kein Schaden, keine dadurch ausgelösten Status-/Item-Effekte oder Schadenszahlen; räumliche Trefferprüfungen und Waffenrückstoß laufen weiter |
| `debug profile draw` | Arena, Spielfiguren, Waffen, Geschosse, Beute und Effekte unsichtbar; Simulation läuft weiter, HUD und Touch-Steuerung bleiben |

Auf dem Handy zunächst `debug map` und `debug profile` vergleichen, um den Aufwand der zusätzlichen Messung zu erkennen. Danach `debug profile`, `debug profile draw` und `debug profile hits` jeweils frisch starten, mindestens 30 Sekunden ohne Bewegung laufen lassen und **Bericht kopieren** drücken. Gleiche Grafikoption, Browser und Ausrichtung verwenden. Bei Bedarf folgen Text-, Effekt- und Waffenvergleich. Bewegung oder bereits eingesammelte Beute verändern die Last; deshalb jede Variante frisch starten. Die Angriffstimer können sich im Verlauf auseinanderentwickeln.

Die CPU-Teilzeiten sind hochgerechnete Stichproben jedes zehnten Render-/Physikframes, gemittelt über die dargestellten Frames. Bei niedrigen FPS können mehrere Physikschritte in einen dargestellten Frame fallen. Treffer, Effekte und Waffenarbeit können ineinander verschachtelt sein: **Teilzeiten überlappen und dürfen nicht zu einer Gesamtzeit addiert werden.** Sehr kurze oder regelmäßig wiederkehrende Ereignisse können in der Stichprobe fehlen. Die GPU-Zeit wird nicht gemessen. Der Zeichenvergleich entfernt sowohl GPU-Arbeit als auch CPU-Aufwand für das Zeichnen und sichtbare Schatten; er isoliert daher keine reine GPU-Zeit.

P95/P99 sind näherungsweise obere Millisekundengrenzen aus einem Histogramm; die letzten fünf beziehungsweise ein Prozent der Frames können länger dauern. Frames ab 2047 ms werden im letzten Histogrammfeld zusammengefasst, während die maximale Framezeit ihren tatsächlichen Wert behält. Minimum-FPS bleibt das schlechteste Einsekundenfenster. Zeichenaufrufe und Texturspeicher sind Momentaufnahmen; nicht unterstützte Godot-Monitore können null melden. Die letzte Speicherdauer erfasst den regulären Test-Autosave einschließlich Snapshot-Erzeugung. Pause/Fokuswechsel löschen die bisherigen Messungen.

Nur Diagnosearenen ersetzen die betroffenen Skripte beim Erzeugen durch abgeleitete Messskripte unter `scripts/debug/`. Normale Runs und die bisherigen Testcodes führen keine zusätzlichen Timer in ihren Kampfcallbacks aus. Die Grafikoptionen und der normale Spielstand bleiben erhalten. `tests/combat_diagnostics.gd` prüft die Varianten, Messberichte, Histogrammwerte, Pause-Reset, Speicherisolation und die Rückkehr zu normalen Skripten.

Seit der [zentralen Gegnerbewegung](CENTRAL_ENEMY_MOTION.md) erfasst `enemy_physics` den gesamten gemeinsamen Besitzerschritt, einschließlich der komplexen Gegner. Es gibt einen Messcallback pro Stichproben-Physikschritt statt einen pro Gegner; Trefferzeiten bleiben inklusive und überlappend. Der geänderte Messaufwand beeinflusst auch die FPS der Diagnosearena. `debug map` bleibt für den Vergleich ohne Instrumentierung verfügbar.

Der [Spielerprojektil-Pool](PLAYER_PROJECTILE_POOL.md) bereitet ausgerüstete Geschossarten beim Ausrüstungswechsel vor. Die Reserve liegt außerhalb des Szenenbaums; Geschosszahlen und Saves zählen weiterhin ausschließlich aktive Schüsse. Diagnosegeschosse behalten auch nach Wiederverwendung ihre Messskripte. Für den Handyvergleich nach einem neuen Build jeweils etwa 60 Sekunden stehend und anschließend in einem frisch gestarteten Test etwa 60 Sekunden mit Bewegung messen. `debug map` ergänzt den instrumentierten Bericht um einen Vergleich ohne Messaufwand. Durchschnitt, Minimum und P95/P99 gemeinsam betrachten; gleiche Auflösung und Ausrichtung verwenden.

Der [gemeinsame Gegner-Atlas](ENEMY_SPRITE_ATLAS.md) bündelt die Texturen der normalen Gegner und Eliten. Sprite-Verhalten und Diagnosecallbacks bleiben gleich. Nach diesem Build sind neben Framezeiten besonders die Zeichenaufrufe interessant; die Anzahl hängt auch von Trefferfarben und gerade sichtbaren Status-/Angriffseffekten ab.

## Kräutergarten (Kräuterzahn)

| Code | Test |
| --- | --- |
| `debug druid` | Kräuterzahn mit drei Pflanzstäben auf Mk IV (Feuer, Eis, Gift), Totem-, Nelken- und Strauch-Talenten und einem gewachsenen Garten aus 80 Kräutern, dazu 110 Gegner und 400 Beutestücke; mit Messung und **Bericht kopieren** |
| `debug druid garden` | Gleicher Lauf, nur das Zeichnen des Gartens ist aus; Kräuter wachsen, schießen und heilen weiter |
| `debug druid draw` | Gleicher Lauf, alle Weltgrafik aus (wie `debug profile draw`) |

Die Differenz zwischen `debug druid` und `debug druid garden` zeigt, was der Garten in Zeichenaufrufen und Framezeit kostet. Für einen Vergleich jeden Code frisch starten und etwa 30 Sekunden stehen bleiben.

Der Garten wird seit Dezember 2026 in Schichten gezeichnet: Aura-Füllungen und Pflanz-Erde als gemeinsame Scheibentextur, alle Aura-Ringe und Erdränder als ein `draw_multiline_colors`, die Kraut-Sprites nach Textur gruppiert, Samen und Funken obenauf. Vorher wechselten Kreise, Bögen, Transformationen und Sprites pro Kraut und brachen das Batching. Natives Rendering (Software-OpenGL, 1280×720, 83 Kräuter): **+300 → +3 Zeichenaufrufe** und **+21.000 → +3.500 Primitive** für den Garten. Bei vielen Kräutern muss die Webfassung damit deutlich weniger WebGL-Aufrufe absetzen.

**Statusmarker der Gegner** (Statuspunkte, Gift-/Nerven-/Affixmarken, Blutungs-, Nässe-, Betäubungs- und Eilringe) zeichnet seit Dezember 2026 der Gegner-Index gesammelt unter allen Sprites (`CanvasShapeBatch`: eine Scheibentextur, ein `draw_multiline_colors` je Linienbreite). Vorher zeichnete jeder markierte Gegner seine Marken selbst; Marke und Sprite wechselten sich ab und kosteten pro Gegner zwei bis drei Zeichenaufrufe. Natives Rendering (Software-OpenGL, 1280×720): `debug druid` **472 → 197**, `debug map` **184 → 151** Zeichenaufrufe. Seltene Einzelanzeigen (Boss, Elite, Schatzträger, Sterben) zeichnen Gegner weiterhin selbst.

Die Gartenlogik des Kräuterzahns zählt Timer inline herunter und ruft Kontakt- und Schusslogik nur bei fälligem Timer auf; Nelken numben jeden Gegner pro Tick einmal (Gift weiterhin je Nelke). Gemessen in `debug druid` mit Trefferitems: etwa 1,5–2,1 → 1,1 ms pro Physikschritt (nativ).

## Weitere Presets

Die [Optimierung häufiger Kampfpfade](COMBAT_HOT_PATHS.md) reduziert Statusbewegung, Textaufbereitung und Warn-Grafikabfragen. Die bisherigen Testcodes und Messcallbacks bleiben gleich.

Die Presets liegen unter `data/test_arenas/`, als `TestArenaData`-Resources. Sie definieren Code, Welle, Gegner-/Beutezahl, Boss, Waffen, Tier und Items. Neue Resources in `TestArenaCatalog.ALL` eintragen; der zentrale Controller `scripts/systems/test_arena.gd` verwendet die bestehenden Kampfsysteme. Es gibt keine Eingabe beliebiger Befehle oder separaten Editor-Cheat-Menüs im Testlauf.

`tests/test_arenas.gd` deckt die Freischaltung über echte Menübuttons, Persistenz, unbekannte Codes, Desktop-/Handy-Layouts, alle Presets, Test-Neustart, Autosave-Isolation, Progressionsschutz und die Rückkehr zum ursprünglichen Run ab.
