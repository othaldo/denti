# Druck in Bosswellen

Stand: 01.12.2026. Begleitet [Körperangriffe](BOSS_BODY_STRIKES.md) und [Brotato-Bosse als Orientierung](BROTATO_BOSS_PATTERNS.md).

## Befund

In allen Siegen aus den Spielberichten trafen die späten Bosse kaum:

| Lauf | Welle 15 | Welle 20 |
|---|---:|---:|
| Backenzahn, Hell | 10 % Leben | 0 % in 50 s |
| Zahnfee, Hard | 0 % | 0 % |
| Hüter mit Schilden, Normal | 3 % | 4 % |
| Assassine, Normal | 11 % | 32 % |

Gründe:

1. **Bosswellen hatten keine normalen Gegner.** `WaveController._process` brach in Bosswellen sofort ab. Denti hatte die ganze Arena für das Ausweichen. In Brotatos Endbosswelle laufen normale Gegner mit etwa einem Viertel der Rate der Vorwelle weiter.
2. **Die Tempoerhöhung hat die Bosse entschärft.** Denti läuft seit dem Tempo-Pass mit 290 statt 230. Bosse blieben bei 98–112.
3. **Immer nur ein Angriff.** Jeder Boss arbeitet seine Muster nacheinander ab.
4. **Abwehr stapelt hyperbolisch.** 88 Rüstung senken Schaden um 85 %, dazu kamen 54 % Ausweichen. Der Schild-Build hatte rund zehnmal so viel effektives Leben wie andere Siege.

## Änderungen

### Leichter Gegnerstrom in Bosswellen

Bosswellen schicken jetzt kleine Gruppen von 2–3 normalen Gegnern. Die Rate beträgt einen steigenden Anteil des Stroms der Vorwelle zum gleichen Zeitpunkt: 22 % zu Beginn, 38 % nach 60 Sekunden. Der erste Trupp kommt nach 4 Sekunden. Die Gegnermischung ist von Anfang an vollständig, Säurespucker eingeschlossen. Schübe, Horden, Eliten und Beutekobolde bleiben aus. Stirbt der letzte Boss, räumt das Wellenende wie bisher alle Gegner ab.

| Bosswelle | Beginn | nach 60 s | etwa in 60 s | Ende der Vorwelle |
|---|---:|---:|---:|---:|
| 5 | 0,35 / s | 1,19 / s | 48 | 3,13 / s |
| 10 | 0,32 / s | 1,62 / s | 55 | 4,25 / s |
| 15 | 0,43 / s | 1,47 / s | 62 | 3,87 / s |
| 20 | 0,82 / s | 1,41 / s | 65 | 3,72 / s |

Gewöhnliche Gegner in Bosswellen werfen nur 40 % der üblichen Chancen auf Beute, Münzen und Truhen ab (`BOSS_STREAM_REWARD_FACTOR`). Der Strom soll Druck machen, kein Einkommen. Der Zeitpunkt des Stroms wird gespeichert (`boss_stream_elapsed`).

### Bosse im Denti-Tempo

Die Grundtempi der Bosse und ihrer Begleiter steigen im selben Verhältnis wie Dentis Tempo (×1,26):

| Gegner | vorher | neu |
|---|---:|---:|
| Graf | 98 | 123 |
| Prinz | 102 | 128 |
| König | 107 | 135 |
| Imperator | 112 | 141 |
| Säuresammler | 105 | 132 |
| Karamell-Vollstrecker | 135 | 170 |

Warnzeiten und Geschosstempi bleiben unverändert, damit Warnungen lesbar bleiben.

## Tests

- `wave_balance`: In Bosswellen kommt ein leichter Strom ohne Schübe, höchstens 30 % einer späten Welle. Er wird mit der Zeit dichter, gibt weniger Beute und überdauert das Fortsetzen.
- Tests einzelner Boss-Mechaniken (`king_pressure_combat`, `acid_collector_combat`, `boss_stages`) schalten den Strom ab, damit sie weiter nur den Boss messen.
- `cloak_encounter`: Die Verfolgung des Grafen in der Erholung darf entsprechend weiter reichen.

## Offen

- Spieltest: Treffen die Bosse jetzt? Wird es auf Hell zu viel? Ein Bot-Kampf gegen den König auf Hell mit isolierter Fernkampfwaffe starb mit dem Strom, ohne ihn nicht.
- Überlappende Muster und eine ständige Gefahr um den Boss (Brotatos Klingenring) sind die nächsten Hebel.
- Der Abwehr-Ausreißer aus Rüstung und Ausweichen ist ein eigenes Thema.
