# Plaque-Tempo und erster Shop

Stand vom 1. Dezember 2026, Ausgangsrevision `b540c96`. Auf Normal läuft frühe Plaque in Welle 1 mit 102–122 Einheiten/s bei 230 Spielertempo. Jede Plaque erhält beim Spawn ein eigenes Tempo. Der Zuschlag klingt über die Wellen 2–4 ab. Die beiden Zusatzgruppen der ersten Welle haben auf Normal 2 und 5 Gegner. Easy nutzt 40 % des Tempozuschlags.

## Lebenspunkte der ersten Plaque

Rückmeldung aus dem Anspielen: Frühe Plaque hielt etwas zu viel aus. Die vorderste Plaque soll schnell fallen, damit Denti durch die Lücke laufen kann und schon auf die nächste reagieren muss. Bisher hatte Plaque in Welle 1 auf Normal 15,8 LP. Der Wasserflosser macht als Startwaffe 11 Schaden und brauchte zwei Treffer.

Neu ist `opening_health_range` in `EnemyData`. Damit erhält jede Plaque in Welle 1 beim Spawn eigene Lebenspunkte aus dem Bereich. Der Bereich gilt auf jeder Schwierigkeit gleich, damit der Einzeltreffer überall hält. Ab Welle 2 gilt die bisherige Kurve mit den LP-Boni der Schwierigkeit. Speichern und Fortsetzen behalten die gewürfelten Lebenspunkte. Gewählt ist **10–11 LP**. Damit fällt jede Plaque in Welle 1 mit einem Treffer des Wasserflossers.

Je 30 Läufe auf Normal bis Welle 4 mit Wasserflosser, Turbo-Bohrer und Interdental-Bürste, auf Abstand und aggressiv, mit denselben fünf Seeds. Tempo und Spawn-Platzierung sind wie oben beschrieben. Die Referenz reproduziert die Werte des vorigen Abschnitts genau. Gold und XP zählen den Beutesweep mit. Shopausgaben sind erfolgreich gekaufte Waffen und Items. Sie werden jetzt im Botbericht pro Welle als `shop_spending` erfasst.

| Mittelwert, sofern keine Anzahl angegeben | 15,8 LP (Referenz) | 12–14 LP | 10–12 LP | **10–11 LP** |
|---|---:|---:|---:|---:|
| Kills, Gold und XP in Welle 1, jeweils | 38,7 | 39,6 | 41,2 | 43,0 |
| davon Wasserflosser | 33,3 | 33,6 | 38,7 | 43,9 |
| Schaden an Denti in Welle 1, LP | 11,4 | 5,4 | 3,6 | 1,8 |
| Läufe mit erlittenem Schaden in Welle 1 | 14/30 | 8/30 | 8/30 | 4/30 |
| Stufe nach den Belohnungen der Welle 1 | 4,67 | 4,67 | 4,90 | 5,00 |
| Erster Shop, Waffen und Items | 25,7 | 26,4 | 27,9 | 28,3 |
| Erster Shop, Rerolls | 7,1 | 7,5 | 8,1 | 8,4 |
| Shops 1–3, Waffen und Items | 126,5 | 127,5 | 128,2 | 128,4 |
| Verdientes Gold bis Ende Welle 4 | 258,8 | 260,1 | 261,7 | 263,4 |
| Verdiente XP bis Ende Welle 4 | 239,2 | 241,5 | 243,3 | 244,7 |

Alle Läufe aller Varianten beendeten Welle 4.

Bei 12–14 LP braucht der Wasserflosser weiterhin zwei Treffer und tötet kaum mehr. Erst unter 11 LP wird er schneller. Interdental-Bürste und Turbo-Bohrer kommen in allen drei neuen Varianten auf 42,5 Kills in Welle 1, vorher auf 41,5 und 41,2. Im ersten Shop geben sie 28,2 und 29,2 Gold aus, vorher 28,2 und 27,8. Der höhere Mittelwert entsteht damit fast ganz durch den Wasserflosser. Er holt auf das Niveau der beiden anderen Startwaffen auf: 27,6 statt 21,0 Gold im ersten Shop, Stufe 5 statt 4 nach Welle 1. Bis Welle 4 steigen Gold und XP um rund 2 %. Das frühe Beutebudget bleibt deshalb unverändert. Eine Kürzung würde Bürste und Bohrer unter die bisherige Kaufkraft drücken.

Der Druck in Welle 1 sinkt deutlich: 1,8 statt 11,4 LP. Mit dem Wasserflosser nahm nach der Änderung kein Lauf mehr Schaden, der höchste Wert aller Läufe lag bei 18 LP. Beim nächsten Spieltest ist daher zu prüfen, ob Tempo und kurze Anlaufwege allein genug Bewegung erzwingen. Falls nicht, kommt 10–12 LP als Zwischenstufe infrage. Dort fällt etwa die Hälfte der Plaque mit einem Treffer und 3,6 LP Schaden bleiben.

## Kürzerer Anlauf nach Spieltest

In Welle 1–4 zieht das Spiel zwei zulässige Bildschirmkanten und wählt diejenige, zu der Denti den kürzeren senkrechten Abstand hat. Entlang dieser Kante liegt der Eintrittspunkt zufällig. So können Gegner von jeder offenen Seite eintreten, während besonders lange Anläufe seltener werden. Ab Welle 5 gilt die reguläre Platzierung.

Je 30 Läufe auf Normal, gleiche fünf Seeds, Startwaffen und Spielweisen wie im ersten Vergleich. Erster Treffer bezeichnet den ersten von Denti verursachten Schaden. Gemessen wurde bei 1280 × 720.

| Welle 1, Mittelwerte | Erster Pass, 95–115 | Kürzerer Anlauf, 102–122 |
|---|---:|---:|
| Entfernung des ersten Gegners beim Spawn | 672 | 573 |
| Entfernung aller Gegner beim Spawn | 625 | 593 |
| Erster Treffer / erster Kill in Sekunden | 2,12 / 2,33 | 1,69 / 1,89 |
| Schaden an Denti, LP | 5,1 | 11,4 |
| Gold und XP nach dem Beutesweep, jeweils | 38,3 | 38,7 |
| Ausgaben für Waffen und Items im ersten Shop | 24,9 | 25,7 |

Alle 30 neuen Läufe beendeten Welle 4. Bis dahin verdienten sie im Mittel 258,8 Gold und 239,2 XP, zuvor 256,9 Gold und 238,5 XP. Beim Wasserflosser stieg der mittlere erlittene Schaden der ersten Welle von 11,7 auf 23,4 LP.

Eine separate Stichprobe verwendete Wasserflosser, UV-Lampe und Fluoridrakete auf Abstand mit fünf Seeds je Waffe. Auf Easy überlebte der Einsteiger-Bot alle 15 ersten Wellen. Auf Hell überlebte er 5 von 15, beim regulären Bot waren es 14 von 15.

## Erster Pass zur Auswahl des Tempos

Bei 53 Gegnern pro Welle und je 18 Läufen auf Normal stieg der mittlere erlittene Schaden von 1,5 LP beim bisherigen Tempo 82 auf 12,0 LP bei 95–115. Die mittlere Variante erhöhte auch das Gold zum ersten Shop von 39,3 auf 41,1. Bei 105–135 starb der Wasserflosser-Pilot in zwei seiner sechs Läufe. Der anschließende Vergleich prüfte das mittlere Tempo mit kleineren Zusatzgruppen.

## Vergleich auf Normal

Je 30 Läufe bis Welle 4 mit dem Standard-Molar, Interdental-Bürste, Turbo-Bohrer oder Wasserflosser. Der reguläre Bot spielte jeweils auf Abstand und aggressiv. Fünf Seeds pro Kombination. Gold und XP zählen den Beutesweep mit. Shopausgaben stammen aus erfolgreich gekauften Angeboten. Alle Läufe beider Gruppen beendeten Welle 4.

| Mittelwert, sofern keine Anzahl angegeben | Bisher | Mit kleineren Gruppen und höherem Tempo |
|---|---:|---:|
| Gegner in Welle 1 | 53 | 48 |
| Erster Kill, Sekunden | 2,57 | 2,33 |
| Höchste Zahl gleichzeitig lebender Gegner in Welle 1 | 16,9 | 12,5 |
| Schaden an Denti in Welle 1, LP | 0,9 | 5,1 |
| Läufe mit erlittenem Schaden in Welle 1 | 3/30 | 7/30 |
| Kills, Gold und XP in Welle 1, jeweils | 39,0 | 38,3 |
| Erster Shop, Ausgaben für Waffen und Items | 25,7 | 24,9 |
| Erster Shop, Ausgaben für Rerolls | 7,1 | 6,8 |
| Verdientes Gold bis Ende Welle 4 | 255,9 | 256,9 |
| Verdiente XP bis Ende Welle 4 | 236,2 | 238,5 |

Der größte Schadenswert der neuen Variante in Welle 1 war 90 LP mit dem Wasserflosser auf Abstand (Seed 24680). Der zweithöchste Wert lag bei 18 LP. In den Wellen 2–4 blieb der mittlere erlittene Schaden je Welle unter 1,2 LP. Der Vergleich untersucht den Einstieg und die ersten Käufe.

## Weitere Schwierigkeiten

Mit dem Einsteiger-Bot auf Abstand, Wasserflosser, UV-Lampe und Fluoridrakete beendeten auf dem abgeschwächten Easy alle 15 Läufe Welle 1 (fünf Seeds je Start). Bei zwei Vergleichsseeds pro Waffe auf Hard starben vorher und nachher jeweils 2/6 in Welle 1. Auf Hell stieg die Zahl von 2/6 auf 4/6. Diese kleine Stichprobe und der einzelne knappe Wasserflosser-Lauf auf Normal sind beim Anspielen besonders interessant.

## Messung wiederholen

Die beiden Normal-Stände lassen sich im vorhandenen Botvergleich mit denselben Parametern prüfen. Die Zeit bis zum ersten Kill wurde im Versuch zusätzlich am Todessignal erfasst.

```powershell
python tools/run_bot_comparison.py --weapons turbo_drill,interdental_brush,water_jet --skills regular --strategies kite,aggressive --build-policies simple --difficulties normal --seeds 13579,24680,112233,48317,61001 --last-wave 4
```

## Tempomodell nach Brotato-Vorbild

Stand nach dem LP-Pass. Die sechs regulären Gegnertypen sind jetzt von Anfang an schneller. Jeder Spawn würfelt sein Tempo innerhalb von ±`speed_spread`, und das Tempo wächst pro Welle nur noch flach (`speed_growth` in `EnemyData`, ×1,17 bis Welle 20 statt ×1,73). Das Starttempo der Plaque in Welle 1–4 entfällt, weil die Streuung jetzt in jeder Welle gilt. Eliten, Bosse und Boss-Begleiter behalten die bisherige Kurve. Easy verlangsamt reguläre Gegner über `mob_speed_multiplier = 0.9`.

| Gegner | Grundtempo bisher → neu | Streuung | Welle 10 bisher → neu | Welle 20 bisher → neu |
|---|---:|---:|---:|---:|
| Plaque | 82 → 110 | ±9 % | 106 → 118 | 142 → 129 |
| Bakterie | 150 → 165 | ±8 % | 195 → 177 | 259 → 193 |
| Zucker | 100 → 115 | ±6 % | 130 → 123 | 173 → 135 |
| Säurespucker | 92 → 105 | ±6 % | 119 → 112 | 159 → 123 |
| Giftkeim | 85 → 110 | ±8 % | 110 → 118 | 147 → 129 |
| Zahnfleischbeißer | 118 → 140 | ±8 % | 153 → 150 | 204 → 164 |

Denti läuft mit 230.

### Messung über 20 Wellen

Je 9 Läufe pro Schwierigkeit: Wasserflosser, Turbo-Bohrer und Interdental-Bürste auf Abstand, Seeds 13579, 24680 und 112233. Der reguläre Bot kauft mit `simple`, der Experten-Bot mit `synergy`. Im alten Stand des Experten-Vergleichs fehlte das Plaque-Starttempo der Wellen 1–4.

| Bot und Schwierigkeit | Tode bisher (Welle) | Tode neu (Welle) |
|---|---|---|
| Regulär, Normal | 9/9 (10–15) | 9/9 (10–16) |
| Regulär, Hard | 9/9 (7–11) | 9/9 (7–12) |
| Experte, Normal | 7/9 (12–17) | 7/9 (13–18) |
| Experte, Hard | 9/9 (10–15) | 9/9 (10–15) |

Die Überlebensquote der Bots ändert sich kaum. Das Profil zeigt in beiden Ständen dasselbe Muster:

- **Wellen 2–6:** praktisch kein Schaden. Im Mittel leben nur 4–9 Gegner gleichzeitig. Die Kills pro Sekunde sind durch die Spawnrate begrenzt. Schnellere Gegner allein bringen hier messbar keinen Druck. Für das Spielgefühl sind sie trotzdem gedacht und müssen angespielt werden.
- **Ab Welle 11:** im Mittel 20–38 und in der Spitze 60–76 Gegner gleichzeitig. Die Tode häufen sich bei den Bossen der Wellen 10 und 15 und in den Wellen 12–14. Hier wird die Menge zur Horde, die man im Kreis hinter sich herzieht.

Der nächste Hebel ist daher die Verteilung der Dichte: früh mehr, spät weniger, aber abwechslungsreicher. Dazu kommen neue Gegnerrollen statt größerer Mengen.

## Dichte umverteilen

Der Faktor `WAVE_DENSITY` in `WaveController` verschiebt Gegner von späten in frühe Wellen. Er wirkt auf den Spawnstrom und auf Horden. Fernkampf-Schübe behalten ihre Größe, damit der Druck durch Projektile erhalten bleibt. Gewöhnliche Beute, Münzen und Truhen werden durch denselben Faktor geteilt, deshalb bleibt die Wirtschaft pro Welle neutral.

| Wellen | Faktor |
|---|---|
| 1–4 | 1,0 / 1,0 / 1,05 / 1,1 |
| 5–10 | 1,0 / 1,2 / 1,1 / 1,0 / 0,95 / 1,0 |
| 11–14 | 0,85 / 0,8 / 0,78 / 0,78 |
| 15–20 | 1,0 / 0,75 / 0,75 / 0,75 / 0,75 / 1,0 |

Ergebnis: Spät leben rund 20 % weniger Gegner gleichzeitig, und der Experten-Bot überlebt länger. Eine erste Fassung mit stärkerem Anstieg in Welle 2–4 brachte auf Hard bis zu 55 gleichzeitige Gegner und frühe Tode. Sie wurde auf die Werte oben zurückgenommen.

## Kurze Anfangswellen und Gruppen

Wie bei Brotato sind die ersten Wellen kürzer: 22, 26, 30 und 34 Sekunden, danach wie bisher. `stream_pace` verdichtet den Spawnstrom so, dass die Gegnerzahl pro Welle gleich bleibt. Statt einzeln erscheinen Gegner im Strom jetzt in Gruppen von 3–5 an einer gemeinsamen Kante (`pack_requested`). Bosswellen spawnen weiter einzeln.

Ergebnis: In den frühen Wellen steigen die Kills pro Sekunde um rund 45 %. Auf Hard gibt es nach der Dichte-Korrektur keine frühen Tode mehr. Auf Hell sterben 3 von 9 regulären Bots bis Welle 6.

Die Lebenspunkte der ersten Plaque (10–11) gelten jetzt auf allen Schwierigkeiten. Vorher hob der Hard-Faktor sie über die Ein-Treffer-Schwelle. Härtere Stufen machen Druck über Tempo und Menge.

## Tempo insgesamt angehoben

Nach dem Spieltest wirkte Denti selbst zu langsam. Denti läuft jetzt mit 290 statt 230 (×1,26). Die regulären Gegner sind im selben Verhältnis schneller, und ihre Streuung ist breiter, damit Gruppen gestaffelt ankommen:

| Gegner | Grundtempo | Streuung |
|---|---:|---:|
| Plaque | 138 | ±18 % |
| Bakterie | 238 | ±8 % |
| Zucker | 119 | ±6 % |
| Säurespucker | 131 | ±6 % |
| Giftkeim | 138 | ±8 % |
| Zahnfleischbeißer | 175 | ±8 % |
| Säurekrone (Elite) | 169 | – |
| Jagdkeim (Elite) | 231 | – |
| Beutekobold | 244 | – |

Das Wachstum pro Welle bleibt flach (`speed_growth` 0,006 / 0,004). Bosse und Boss-Begleiter sind unverändert. Die Bots kommen ähnlich weit wie vorher, mit schnellerem Umsatz und weniger gleichzeitigen Gegnern. Der Boss in Welle 15 bleibt die größte Hürde.

## Kleinere Arena (Versuch)

Die Arena misst jetzt 1600 × 1080 statt 1920 × 1080. Bei 1280 × 720 zeigt das Bild damit 80 % der Breite statt 67 %, von Wand zu Wand sind es rund 5,5 Sekunden. Niedriger geht nicht ohne Umbau: Gegner spawnen außerhalb des Bildes, und unten braucht der Rand des Arenathemas zusätzlichen Platz. Unter etwa 1030 Höhe kämen Gegner nur noch von drei Seiten.

Die Prinz-Tests für Fächer und Ringe stellen den Boss zwischen Denti in der Ecke und die Arenamitte. Im Testfenster wächst die Arena fast quadratisch (1600 × 1640). Dort steht der Prinz genau auf der Eckdiagonale, und der Hell-Fächer deckt beide Wandwege ab. Die Tests richten den Boss jetzt am Seitenverhältnis der Arena im Spiel aus. Damit gibt es aus allen Ecken wieder einen Fluchtweg. Die Diagonal-Falle bleibt ein bekanntes Risiko bei sehr hohen Fenstern.
