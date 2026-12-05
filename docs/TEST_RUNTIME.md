# Schnellere Testausführung

`tools/run_tests.py` startet standardmäßig die 203 Kernprüfungen mit bis zu vier parallelen Prozessen, von denen jeder bis zu acht Tests nacheinander ausführt. Spielfluss, Save/Resume und Migration, Schaden/Status, Waffen und Synergien, Belohnungen, Shop/Economy, Schwierigkeitsskalierung und bedienbare UI bleiben Bestandteil jedes normalen CI-Builds. Kurze Ausweichtests und die Verhaltens-/Speichertests aller Bosse bleiben ebenfalls enthalten. Der Simulationsschritt bleibt `--fixed-fps 60`.

## Auswahl nach Zweck

| Suite | Umfang | Einsatz |
| --- | --- | --- |
| `core` (Standard) | 203 Tests direkt unter `tests/` | Lokale Standardprüfung und Push-/PR-Builds |
| `extended` | 24 Tests unter `tests/extended/` | Gezielte Grafik-, Diagnose- oder umfangreiche Balanceprüfung |
| `all` | Beide Gruppen, 227 Tests | Release-Tags und manuell angeforderter vollständiger CI-Lauf |

Im GitHub-Workflow kann beim manuellen Start `test_suite: all` gewählt werden. Release-Tags verwenden immer `all`. Neue Tests direkt unter `tests/` sind automatisch Teil der Kernprüfung; Hilfsskripte unter `tests/support/` werden nie als eigene Tests gestartet. Filter gelten nur innerhalb der ausgewählten Suite. Eine leere Auswahl oder doppelte Testnamen über beide Gruppen hinweg sind Fehler.

Die zusätzlichen Prüfungen wurden nach ihrem tatsächlichen Inhalt ausgewählt:

- `acid_collector_combat`, `caramel_enforcer_combat`, `imperial_retinue_combat`: Balance-Duelle mit realen Waffen und Bot-Piloten (Dezember 2026 verschoben). Sie messen, ob Builds Bossphasen brechen, und prüfen keine Spielregeln. Warnzeiten, Fluchtwege und Fortsetzen derselben Bosse bleiben in `royal_boss_pressure`, `acid_king_pressure`, `king_pressure_combat` und den Encounter-Tests im Kern.
- `emperor_final_routes`, `king_assault_routes`: vollständige Angriffsfolgen samt auslaufenden Geschossen, vier Schwierigkeitsgrade, vier Ecken und drei Bildschirmformate. Diese umfassende Suchmatrix bleibt für Bossänderungen erhalten; Warnzeiten, Zielverfolgung, kürzere Ausweichprüfungen, komplette Mechaniken und kompatibles Fortsetzen bleiben im Kern.
- `boss_pressure_probe`: identische Treffer-Schutzzeiten mit Messreserve, RNG-isolierte Mess-SFX und aktuelle Minion-/Aufgabenwarnungen.
- `debug_cheat_menu`, `test_arenas`, `combat_diagnostics`, `run_telemetry`: Entwicklerzugänge, Vergleichsarenen, Messberichte und Diagnoseinstrumentierung. Die Integritätsprüfungen für normale Spielstände sowie wirtschaftliche und kampfrelevante Telemetrie in den Gameplay-Tests bleiben im Kern.
- `prepared_combat_textures`, `prepared_projectile_atlas`, `enemy_sprite_atlas`, `item_icon_regions`, `stat_icons`, `attack_effects`: pixelgenaue Raster-/Atlasvergleiche, Rahmen und Quellbildzuschnitt. Nach Grafik- oder Bake-Änderungen gezielt ausführen.
- `count_rig`, `weapon_art_layers`, `denti_expressions`: detaillierte Animations-, Mesh- und Darstellungskontrollen. Angriffsgeometrie, Projektilausrichtung, Waffenverhalten und Spielerstatus bleiben im Kern.

Die Dateinamen allein waren kein Ausschlusskriterium: Beispielsweise prüft `atlas_item_batch` echte Item-Synergien und Fortsetzen; `arena_background` prüft Arena-Wände, Kamera und sichere Spawnpositionen. Auch `combat_performance` prüft echte Kollisions-/Zielabfragen und Lebenszyklen. Diese Tests bleiben regulär aktiv.

## Mehrere Tests pro Prozess, 5. Dezember 2026

Ein Godot-Prozess braucht mit diesem Projekt etwa 6 Sekunden bis zum ersten Testframe. Godot selbst startet ohne Autoloads in 0,12 Sekunden; die Zeit geht fast vollständig in das Laden und Kompilieren der rund 375 Skripte (53 000 Zeilen) samt vorgeladener Daten und Texturen, die `game_session.gd` und `game.gd` transitiv benötigen. Ein späteres Nachladen der Kataloge hätte daran wenig geändert: Fast jeder Test lädt `game.tscn` und damit denselben Skriptgraphen (gemessen 8 Sekunden). Bei 206 Einzelprozessen entfielen so rund 1 200 der knapp 2 000 Testsekunden auf wiederholtes Kompilieren.

Der Runner bündelt deshalb bis zu acht Tests (`--batch`, Standard 8) nach Laufzeit ausgeglichen in einen Prozess. `tests/support/test_chain.gd` setzt nach jedem Test das Skript des SceneTree auf den nächsten Test. Kompilierte Skripte und geladene Ressourcen bleiben im Cache, sonst beginnt jeder Test wie in einem frischen Prozess:

- neue Autoload-Instanzen, leeres `user://` (nur im vom Runner gesetzten Testordner `DENTI_TEST_USERDATA`; außerhalb verkettet und löscht nichts),
- Fenstergröße und Skalierung wie beim Prozessstart, InputMap und Zeigeremulation aus den Projekteinstellungen, losgelassene Aktionen, `paused`/`time_scale` zurückgesetzt.

Marker auf stdout (`DENTI_TEST_BEGIN`/`DENTI_TEST_END <code> <ms>`) ordnen Ausgabe, Fehler, Exit-Code und Laufzeit dem einzelnen Test zu; jeder Test behält sein eigenes Log. Was die Kette nicht sicher belegen kann, läuft automatisch noch einmal allein, und nur dieses Einzelergebnis zählt: ein in der Kette fehlgeschlagener Test (Ausgabe „alone after failing in its chain“), der beim Absturz oder Hänger laufende Test samt allen folgenden sowie alle Tests eines Prozesses, dessen Beenden Fehler oder Lecks meldet. Der Watchdog gilt weiterhin pro Test.

Gemessen unter Windows/Godot 4.7.2 mit vier Prozessen: dieselben 206 Kerntests liefen einzeln in 498 Sekunden und verkettet in **180 Sekunden** (206/206 bestanden). Beim Einführen fielen Zustandsreste auf, die jetzt zurückgesetzt werden: Fenstergröße/Aspect (Layouttests), gerätegebundene InputMap-Einträge (Controllertests) und `Input.emulate_touch_from_mouse` (Dentipedia). Neue Tests, die anderen globalen Engine-Zustand ändern, sollten ihn selbst zurücksetzen oder ihn in `test_chain.gd` ergänzen; bis dahin fängt die Einzelwiederholung sie ab.

## Zusammengefasste und entfernte Einzelprüfungen

- `run_flow` ist in `post_wave_rewards` integriert: Phasenregeln und realer Belohnungsfluss teilen einen Prozess.
- Die Materialwiederverwendungs-/Besitzprüfungen aus `warning_antialias` sind in `warning_effects` integriert. Zwei starre Assertions auf alte Warnatlas-Zellmaße entfielen: Der aktuelle Warnrenderer verwendet analytische Geometrie; die feste alte Zellposition prüfte dessen Darstellung nicht.
- `ground_effects` ist in `extended/attack_effects` integriert: Boden- und Angriffsatlas werden zusammen geprüft.

Damit entfallen drei eigene Testprozesse. Die übrigen wichtigen Aussagen bleiben erhalten; die 15 Zusatzprüfungen sind ausdrücklich aufrufbar.

## Abschlussregression der Bossänderungen, 4. November 2026

Die vollständige Suite mit 198 Tests lief unter Windows/Godot 4.7.2 mit vier
Workern in 740,22 Sekunden. 195 Tests bestanden direkt, einschließlich der
vollständigen König-/Imperator-Routen. Drei Befunde wurden anschließend behoben:
Die Bossdruck-Prüfung verwendet die dokumentierten Folgefächer-Warnzeiten,
der Bot-Test erwartet den Bossabschluss statt des früheren Wellentimers, und
der neu gebaute Glyphenatlas enthält die fehlenden Markierungen für Karamellherz
und Reichsrichter. Der anschließende Lauf dieser drei Tests sowie
`weapon_evolutions` und `warning_effects` bestand mit **5/5 in 30,24 Sekunden**.
Damit sind alle 198 Tests einschließlich der korrigierten Nachläufe geprüft.
Zusätzlich bestanden **50/50 Python-Tests** für die Build- und Testwerkzeuge.

Die unveränderten Erstlauf- und Nachlaufberichte liegen unter
`.godot/test_runs/20261103-223342-6d32a0b5/results.json` und
`.godot/test_runs/20261104-060439-0ba8b13f/results.json`.

## Kernlauf vom 31. Oktober 2026

Am 31. Oktober 2026: **150/150 bestanden in 220,93 Sekunden**, Windows, Godot 4.7.2, vier parallele Prozesse. Zusätzlich bestanden alle zehn Runner-Tests und der zusammengefasste Boden-/Angriffsatlastest über den echten `extended`-Aufruf. Die lediglich verschobenen Tests behielten ihre Inhalte und UIDs; die umfangreichen Suchmatrizen wurden für die Umordnung nicht erneut ausgeführt.

Die [aktuelle Kernmessung](test_runtime_core.json) (24. November 2026: 193/193 in 407,11 Sekunden, Windows, vier Prozesse) dient zugleich als Startreihenfolge und als Grundlage der CI-Aufteilung: lange Kernprüfungen zuerst. Lokale Zeiten überschreiben die Startreihenfolge, wenn vorhanden. Die Laufzeit misst den Godot-Testschritt; Import, Exporte und Deployment kommen im CI hinzu. Der aufgezeichnete Lauf entstand vor Verwendung dieser neuen Sortiervorgabe; eine zusätzliche Beschleunigung durch die Reihenfolge ist darin nicht gemessen.

## Historischer Vergleich der parallelen Ausführung

Am 4. Oktober 2026, Godot 4.7.2, headless, dieselbe Windows-Arbeitsstation und dieselben 84 Tests mit den aktuellen Waffen-/Nassdaten:

| Lauf | Zeit | Ergebnis |
| --- | ---: | --- |
| Seriell, ein Prozess gleichzeitig | 324,72 s | 84/84 bestanden |
| Vier Prozesse gleichzeitig | 96,09 s | 84/84 bestanden |

Das entspricht etwa 70 % weniger Laufzeit beziehungsweise dem 3,38-fachen Durchsatz. [Serielle Messung](test_runtime_serial.json), [parallele Messung](test_runtime_parallel.json). Einzelne Tests können parallel länger brauchen, weil sie sich CPU und I/O teilen; entscheidend ist die Laufzeit der gesamten Suite. CI-Laufzeiten hängen zusätzlich von Runner, Containerstart und Asset-Import ab.

Der vorherige GitHub-Lauf [1d6fc9c](https://github.com/othaldo/denti/actions/runs/37213104733) brauchte allein für seine damals 82 Tests 232 Sekunden. Diese CI-Zeit ist kein direkter Vergleich mit der lokalen Windows-Messung.

Die echten JSON-/Scene-Save/Resume-Fälle in `upgrade_resume` und die mehrstufigen Reward-/Resume-Batches in `queued_level_rarity` bleiben vollständig in der Kernprüfung.

## Isolation und Diagnose

Jeder Prozess erhält ein frisches, eigenes Godot-Benutzerdatenverzeichnis unter `.godot/test_runs/<Lauf>/userdata/<erster Test>+<weitere>/` (einzeln: `<Test>/`); verkettete Tests leeren es vor jedem weiteren Test. Der Runner setzt dafür nur die Umgebung des Kindprozesses: `APPDATA` auf Windows, `XDG_DATA_HOME` auf Linux. Godot verwendet auf Windows [APPDATA als Datenpfad](https://github.com/godotengine/godot/blob/ed1daf0bf/platform/windows/os_windows.cpp); unter Linux gilt der [XDG-Datenpfad](https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html). Die Elternumgebung und die normalen Spielstände/Einstellungen werden nicht verändert. Der Runner unterstützt Windows und Linux.

Assets müssen zuvor einmal importiert sein. Nach dem Verschieben von Testdateien einmal neu importieren. Während der Tests wird kein Editor-Import gestartet; alle Prozesse lesen denselben Import-Cache. Jeder Test bekommt eigene Autoload-Instanzen und einen festen Simulationsschritt; verkettete Tests teilen sich nur den SceneTree und den Skript-/Ressourcencache.

Nicht-null Exit-Code, `SCRIPT ERROR:`, Engine-`ERROR:` auch bei Exit-Code null, Leak-Warnungen und ein Timeout von lokal standardmäßig 180 Sekunden (CI: 300 Sekunden) lassen den Testlauf fehlschlagen. Normale Warnungen, etwa bekannte Atlas-Rundungshinweise, bleiben sichtbar und werden nicht pauschal als Fehler gewertet. Beim Timeout wird der gestartete Prozess einschließlich seiner Kinder beendet. Die anderen Tests liefern weiterhin ihre Ergebnisse. Achtzehn Python-Tests prüfen Parallel-Isolation, das Aufteilen verketteter Ausgaben, Einzelwiederholungen nach Ketten-, Absturz-, Hänger- und Beendigungsfehlern, die Aufteilung für das CI, Exit-/Skript-/Engine-Fehler, Leak-Warnungen, Prozess-Timeouts, Filter sowie vollständige Suite-Auswahl, Unterverzeichnispfade und Berichte ohne versehentlich leere Auswahl.

Pro Test bleiben Ausgabe- und Engine-Logs erhalten. `.godot/test_results.json` enthält den letzten Lauf einschließlich Einzelzeiten; jeder Lauf erhält zusätzlich seine eigene `results.json`. Die zehn langsamsten Tests erscheinen im Terminal und in der GitHub-Jobzusammenfassung. CI lädt Logs und Zeiten auch bei einem fehlgeschlagenen Test je Teiljob als `godot-test-results-1` bis `-3` hoch (sieben Tage Aufbewahrung). Die längsten Tests werden zuerst gestartet: frische CI-Jobs verwenden die eingecheckte Zeitmessung, lokale Läufe bevorzugen ihre letzten Einzelzeiten. Dadurch warten am Ende weniger Prozesse ungenutzt auf einen langen Test.

## Aufteilung im CI

`--shard 2/3` führt nur einen von drei Teilen der gewählten Suite aus. Die Teile werden nach den eingecheckten Laufzeiten ([Kern](test_runtime_core.json), [erweitert](test_runtime_extended.json)) so verteilt, dass ihre Summen etwa gleich sind; Tests ohne Messwert zählen mit dem Median. Alle Teile berechnen dieselbe Zuordnung, weil sie nur die eingecheckten Zeiten verwenden und lokale Ergebnisse ignorieren. Zusammen führen sie jeden Test genau einmal aus.

Der Workflow startet drei Testjobs (`Godot tests (n/3)`) parallel zum Web-/Windows-Export. Veröffentlichung und Release-Entwürfe warten auf alle drei. Test- und Exportjobs stellen `.godot` und die erzeugten `.import`-Dateien aus dem Actions-Cache wieder her; der Schlüssel hängt an `project.godot`, den eingecheckten `.import`-Dateien und allen Bild- und Tondateien. Bei einem Teiltreffer importiert Godot nur geänderte Quellen neu.

Nach größeren Teständerungen sollten die beiden Zeitdateien aus einem lokalen Lauf (`.godot/test_runs/<lauf>/results.json`) erneuert werden, damit die Teile ausgeglichen bleiben.

## Gemeinsamer Testabschluss

`tests/support/test_runtime.gd` stellt `finish(exit_code)` und `new_stats()` bereit. Für Erwartungen gibt es `check(bedingung, meldung)`: Ein Fehlschlag wird in `failures` gesammelt und gemeldet, ohne den Test abzubrechen. `finish_checks()` beendet den Test und lässt ihn fehlschlagen, sobald ein `check()` nicht hielt. Die Unterstützung liegt außerhalb des vom Runner entdeckten Musters `tests/*.gd`. `finish()` stoppt Audio, gibt losgelöste Test-Stats und Szenen frei und lässt die aufgeschobene Bereinigung und den Audiomixer abschließen. Das ist bei `--fixed-fps 60` nötig, weil Simulationsframes wesentlich schneller als die reale Audioverarbeitung laufen können. Tests verwenden auch bei Fehlern diesen Abschluss. Der Waffen-DPS-Benchmark nutzt denselben Ablauf, weil ein Verhaltenstest darauf aufbaut.

Szenen können während eines Resume-Tests weiterhin bewusst ersetzt werden. Der letzte noch aktive Szenenbaum wird vom gemeinsamen Abschluss bereinigt. Isolierte Regeltests wie `run_storage` und `catalogs` benötigen keine Spielszene. Die bisherigen Kampf-, Layout- und JSON-Roundtrip-Prüfungen bleiben erhalten.

Pull Requests gegen `main` durchlaufen Tests und Web-Export. Pushes auf `main` veröffentlichen `/dev/`; erfolgreiche Builds auf `feat`, `feat/...`, `feat-...` und den entsprechenden `feature`-Namen erhalten über den separaten Vorschau-Workflow auf `main` einen Branch-Testbuild. Beide Workflows lassen sich auch manuell starten; die Schreibrechte für Pages liegen in den Deployment-Jobs.

## Befehle

Der zusätzliche Test `prepared_combat_textures` vergleicht den eingecheckten Atlas mit den
neu berechneten Motiven. Bei CPU-skalierten, gemalten Projektilen sind einzelne
Rundungsabweichungen zwischen Windows und Linux zulässig: höchstens 1/255 je
Kanal und höchstens 0,5 % der Kanäle. Bildgröße und Pixelformat bleiben exakt;
Loot- und prozedurale Texturen werden weiterhin bytegenau verglichen. Eigene
Negativfälle prüfen, dass größere und flächige Abweichungen abgelehnt werden.
Bei Fehlern protokolliert der Test die Zahl abweichender Kanäle und den maximalen
Kanalfehler, damit eine veraltete Grafik nicht als Rundungsfehler durchgeht.

```powershell
python tools/run_tests.py --godot Godot_v4.7.2-stable_win64_console.exe
python tools/run_tests.py --godot Godot_v4.7.2-stable_win64_console.exe --jobs 1
python tools/run_tests.py --godot Godot_v4.7.2-stable_win64_console.exe --filter 'weapon_*'
python tools/run_tests.py --godot Godot_v4.7.2-stable_win64_console.exe --suite extended --filter '*routes'
python tools/run_tests.py --godot Godot_v4.7.2-stable_win64_console.exe --suite all --timeout 300
python -m unittest discover -s tools/tests -v
```

Unter Linux entsprechend `python3` und `--godot godot`. Python 3.10+ genügt; keine zusätzlichen Python-Pakete. `--filter` ist wiederholbar. Gefilterte lokale Läufe ersetzen nicht die Kernprüfung im CI. Bei Boss-, Grafik- oder Diagnoseänderungen die passenden zusätzlichen Tests ausführen; für die komplette Regression `--suite all --timeout 300` verwenden.
