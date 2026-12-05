# Run-Berichte und Auswertung

Jeder beendete Run (Tod, Sieg, Endlos-Ende) schreibt einen JSON-Bericht nach
`user://run_reports/`. Testarenen schreiben keinen.

| Plattform | Ort |
| --- | --- |
| Windows | `%APPDATA%\Godot\app_userdata\Denti- Divine Dentistry\run_reports\` |
| Linux | `~/.local/share/godot/app_userdata/Denti- Divine Dentistry/run_reports/` |
| Web (GitHub Pages) | IndexedDB des Browsers, nur über den Export erreichbar |

**Export:** Hauptmenü → siebenmal **Einstellungen → Zurück** → **Code eingeben** →
`berichte`. Im Web lädt der Browser alle Berichte als `denti_run_reports.json`
herunter; auf dem Desktop öffnet sich der Ordner.

**Hochladen (Playtest):** Ist `denti/playtest/report_url` gesetzt, zeigt
**Einstellungen → Bedienung** den Schalter **Run-Daten teilen** (Standard aus).
Beim ersten Start fragt das Hauptmenü einmal nach („Denti mitverbessern?“);
Esc zählt als Nein, jede Wahl im Schalter gilt ebenfalls als Antwort.
Dann schickt `ReportUploader` jeden Bericht gzip-komprimiert an den Worker in
`tools/report_server/` ([Einrichtung](../tools/report_server/README.md)).
Offline bleiben Berichte in `user://report_outbox/` und gehen beim nächsten
Start raus. `python tools/fetch_reports.py` holt alle nach
`.godot/fetched_reports/<spieler>/`, `python tools/summarize_runs.py` verdichtet
sie zu Text pro Welle (Druck, Trefferquellen, knappstes HP, Bewegung,
anschließende Entscheidungen) – das Format für Balance-Analysen durch den Agenten.
`python tools/summarize_shop_economy.py <Ordner>` prüft die Shop-Ökonomie: erste
Mk IV sowie Käufe, Rerolls und Ausgaben je Shop gegen die Ziele in
[Economy](ECONOMY_BALANCE.md#shop-prüfung-aus-run-berichten).

**Auswertung:** `tools/run_viewer.html` im Browser öffnen und einzelne
`run_*.json` oder Export-Dateien hineinziehen (auch mehrere Tester gemischt).
Läuft komplett offline; nichts wird hochgeladen.

## Inhalt (Schema 2)

- Umschlag: `schema`, `game_version`, `platform`, `debug_build`, `story_mode`,
  `ended_at` (UTC), `build`, zufällige `run_id`; hochgeladene Berichte
  zusätzlich die zufällige `player_id`. Keine Namen, Pfade oder Geräte-IDs.
- Endbuild: Klasse, Schwierigkeit, Waffen, Items, Relikte, Talente, Stats.
- `waves[]`: Kampfwerte je Welle aus `RunTelemetry` (Kills, Gegnerdichte,
  Projektile, DPS, erlittener Schaden, Heilung, Boss-TTK, Münzen/XP) plus
  **`min_health`** (tiefster HP-Anteil der Welle), **`close_calls`**
  (Treffer unter 25 % HP), **`hits_by_source`** (`[Treffer, Schaden]` je
  Quelle: `contact`, `charge`, `pulse`, `boss_pulse`, `dash_impact`,
  `projectile`, `boss_*`, `elite_*`, `status`) und **`behaviour`**
  (Strecke, Anteil in Bewegung, am Rand, mit Gegner in Nahdistanz,
  durchschnittlicher Abstand zum nächsten Gegner).
- `journal.events[]` (`RunJournal`): chronologische Entscheidungen mit Welle
  `w` und Kampfzeit `t`:
  `run_start`, `wave_start`, `wave_end`, `buy`, `reroll` (verworfene
  Angebote), `shop_leave` (liegen gelassene Angebote, Build), `sell`, `merge`,
  `evolve`, `enchant`, `talents`, `level_pick`, `level_reroll`, `chest`,
  `affix_chest`, `relic` (mit Auswahl), `endless`, `death` (`killer`, Gegner,
  Projektile, Boss, Schaden/min), `victory`.

## Schwierigkeit lesen

Die wichtigste Frage „war das knapp?“ beantwortet `min_health` pro Welle.
Ein Grad fühlt sich „normal“ an, wenn der Median des tiefsten HP über alle
Wellen deutlich über 50 % liegt und kaum Wellen unter 25 % fallen. Für das
Gefühl „eine Runde noch“ sollten Tode über mehrere Wellen verteilt sein und
knappe Wellen auch in gewonnenen Runs vorkommen.
