# Waffen-Killränge

Stand: 29.11.2026. Dauerhafter Kill-Fortschritt für jede Waffe, mit gemalten
Rangabzeichen und kosmetischen Finishes.

## Regeln

Jede Waffe sammelt Kills über alle Runs. Erfasst werden alle 18 normalen Waffen
und die beiden Klassenstäbe.

| Rang | Kills | Finish |
| --- | --- | --- |
| Praktikant | 500 | Politur: ein Glanzstreif zieht über die Waffe |
| Assistent | 2.500 | Perlmutt: schimmernde Pastelltöne |
| Oberarzt | 10.000 | Goldkrone: vergoldet mit Glanzstreif |
| Chefarzt | 50.000 | Heiligenschein: Gold, pulsierender Lichtrand, Funkeln |

Ein voller Run bringt etwa 3.300 Kills, verteilt auf das ganze Loadout. Den
Praktikanten erreicht die Hauptwaffe meist im ersten vollen Run, Chefarzt ist
ein Langzeitziel.

- Ein Kill zählt für die Waffe, die zuletzt Waffenschaden verursacht hat. So zählen
  auch Brand, Gift oder Blutung dieser Waffe. Kills ohne Waffentreffer (Dashspur,
  reine Item-Effekte) zählen für keine Waffe. Bossobjekte wie Pylonen zählen nicht.
- Mk-Stufen und Evolutionen zählen für die Basiswaffe; Fusion setzt nichts zurück.
- Es zählen alle Waffen im Loadout, nicht nur die Startwaffe.
- Gleiche Wertbarkeit wie die anderen Lebenszeitzähler: keine Testarenen, keine Runs
  nach Debug-Eingriffen.
- Finishes ändern nur die gehaltene Waffe. Projektile, Treffer und Telegraphs behalten
  ihre Kampffarben. Elementfarben der Klassenstäbe haben Vorrang.

## Darstellung

- **Achievements**: Jede Waffenkarte zeigt das aktuelle Rangabzeichen, die Kills bis
  zum nächsten Rang und einen Balken. Klassenstäbe haben nur Killränge. Der Filter
  **Gemeistert** nutzt für sie den Chefarzt-Rang.
- Ein Kartenklick zeigt Siegel und Ränge. Ab dem ersten Rang gibt es dort die
  Finish-Auswahl. Ohne eigene Wahl trägt die Waffe das Finish des höchsten Rangs.
  **Ohne Finish** schaltet es ab.
- Ein neuer Rang erscheint nach dem Loot-Sweep im bestehenden Banner
  („Oberarzt · Turbo-Bohrer“) und am Run-Ende als Karte. Das Run-Ende zeigt zusätzlich
  den nächsten Rang der Waffe aus diesem Run, die ihm am nächsten ist, als Ziel mit Balken.

## Daten und Code

- `data/kill_ranks/*.tres` (`WeaponKillRankData`): Name, Killschwelle, Iconindex, Finish.
- `WeaponKillRanks`: Ränge, Basiswaffe, Fortschrittstexte.
- `WeaponFinishes` + `scripts/weapons/weapon_finish.gdshader`: Finish-Material je Rang.
- `Enemy.last_weapon_id`: letzte Waffe mit Schaden.
- `RunMetaProgress.weapon_kills` / `run_weapon_kills` / `rank_ups`: Run-Seite, wird
  nach jeder Welle und am Run-Ende übertragen und übersteht Speichern/Fortsetzen.
- `ProgressionStore.weapon_kills` / `weapon_finishes`, Abschnitt `[weapon_kills]` in
  `user://progression.cfg`.
- `GameSession.add_weapon_kills`, `weapon_kills`, `weapon_finish`, `set_weapon_finish`,
  `near_kill_ranks`.
- Abzeichen: `assets/ui/weapon_kill_rank_badges.png` über `WeaponKillRankIcons`.
- Test: `tests/weapon_kill_ranks.gd`.
