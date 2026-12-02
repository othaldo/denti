# Galvanist-Performance · 2. Dezember 2026

Rückmeldung zum Galvanisten (v0.15.0): Mit vielen Funken, Blitzen und Bodenflecken fällt eine RTX 2070 auf etwa 45–70 FPS, ein schwächerer Rechner auf etwa 10 FPS. CPU und GPU sind dabei kaum ausgelastet; ein einzelner Kern arbeitet GDScript ab.

## Änderungen

- **Obergrenzen und Trefferbudget:** höchstens 48 Funken, 40 Blitzbögen und 32 Bodenflecken. Funken prüfen pro Frame höchstens 20 Treffer, teilen sich nur einmal und suchen Nachbarn erst im kleinen, dann im vollen Radius.
- **Weniger Arbeit pro Treffer:** Affixe, Waffen, Itemkräfte, Klassenmodule, Einschlagsgitter und Synergie-Items werden nachgeschlagen statt pro Treffer gesucht. Waffen ohne Rückstoß überspringen das Stoßen.
- **Proc-Koeffizient:** Der Folgesprung eines Funkens („Strom springt immer“) macht Schaden, zählt für Statistik, Goldelektrode und Wachstum, löst aber keine On-hit-Effekte aus: keine Verzauberungspakete, Klasseneffekte, Item- oder Reliktprocs (`WeaponAttackShapes.hit(..., procs = false)`).
- **Schadenszahlen stapeln:** Treffer auf dieselbe Stelle innerhalb von 0,15 s addieren sich auf die junge Zahl (`DamageNumberBatch.stack`). Spieler-Schaden und Meldungen stapeln nie.
- **Blitze gebündelt zeichnen:** Linien je Schicht und Breite in einem `draw_multiline_colors`, Kreise als eine gemeinsame Scheibentextur. Etwa 300 Zeichenaufrufe werden zu weniger als zehn.
- **Keine Resistenz-Schilde mehr am Gegner:** Polygon, Umriss und Sprite wechselten sich ab; jeder Gegner kostete drei Zeichenaufrufe statt eines gemeinsamen Batches. Resistenzen wirken unverändert.

## Messung

`tools/galvanist_performance_probe.gd`: Godot 4.7.2 Compatibility, RTX 4070, 1920×1080, VSync aus, 8 Sekunden nach 1 Sekunde Anlauf. Voller Funkenkriecher-Baum, zwei Ionenbürsten, Elektrotom und Pulpentester auf Mk IV, 160 unsterbliche Plaques. „Schwarm“: Gegner laufen zu Denti und stapeln sich (Extremfall); `--spread`: Gegner bleiben verteilt.

| | Vorher | Nachher |
| --- | ---: | ---: |
| Schwarm, mittlere Framezeit | 56,7 ms | 9,6 ms |
| Schwarm, P95 | 78,8 ms | 12,8 ms |
| Schwarm, Zeichenaufrufe | 3063 | 277 |
| Verteilt, mittlere Framezeit | 19,8 ms | 3,3 ms |
| Verteilt, P95 | 23,0 ms | 4,1 ms |
| Verteilt, Zeichenaufrufe | 2246 | 170 |

Rohdaten: `galvanist_performance_galvanist_before*.json` und `galvanist_performance_galvanist_current*.json`. `tools/galvanist_hit_benchmark.gd` misst headless 44 Treffer mit Eis, Lebensraub und Teslaspule (anfangs 7,6 ms, danach etwa 4,5 ms bei gleicher Schadenssumme).

Aufteilung im Schwarm über die Probe-Schalter `--no-weapons`, `--hide-lightning`, `--hide-numbers` und `--hide-enemies`: Grundlast mit 160 Gegnern etwa 2,2 ms, der Rest Funkenlogik, vor allem `EnemySpatialIndex.closest` in gestapelten Zellen.

## Verworfene Versuche

- **C++ (GDExtension) für die Nachbarsuche:** identische Ergebnisse, im Schwarm rund 2 ms schneller, verteilt kein Unterschied. Zwei Implementierungen, eigene Toolchain und kein Web-Pfad lohnen sich dafür nicht. Erst sinnvoll, wenn Bewegung, Kollision und Treffer als datenorientierter Kern umziehen.
- **Nachbar-Schnappschuss pro Physikschritt:** im Schwarm innerhalb der Messschwankung, verteilt langsamer. Die Kosten liegen in den Prüfungen pro Kandidat, nicht im Lesen der Positionen.

## Grenzen

Desktopmessung mit kurzem Fenster; Läufe im Schwarm schwanken um etwa ±1 ms. Schwächere CPUs profitieren vermutlich überproportional von den weniger Zeichenaufrufen, das ist aber nicht gemessen.
