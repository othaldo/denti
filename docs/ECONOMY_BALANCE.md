# Gold, Shoppreise und vier Auswahlkarten

Ursprünglich umgesetzt am 2026-10-01 auf Grundlage der [Untersuchung](ECONOMY_RESEARCH.md). Goldkurve und Rerolls wurden am 22.10.2026 zum [Goldzahn-Gauner](LOOT_GOBLIN.md) nachgeschärft. Die alten Kampfmessungen unten bleiben als historischer Vergleich erhalten.

## Gold

Gold wird unabhängig von XP gewürfelt. Die bisherigen XP-Werte und deren Drop-Abschwächung bleiben bestehen. Plaque, Bakterien, Säurespucker und Zucker haben jetzt **100 % Basis-Münzchance**. Die ersten drei geben Wert 1, Zucker Wert 2. Eliten geben weiterhin garantiert 4 Münzen.

Der Gold-Faktor beträgt in Welle 1–4 100 %. Danach gilt `max(1 - 0,015 * Welle - 0,009375 * (Welle - 4), 0,40)`, unabhängig davon, ob es eine Bosswelle ist. Auf Normal beträgt er in Welle 5 etwa 91,6 %, in Welle 10 etwa 79,4 % und in Welle 20 55 %. Im Endlosmodus greift die Untergrenze von 40 % ab Welle 27. Die frühere Brotato-nahe Kurve ohne zusätzlichen späten Abschlag ergab 92,5/85/70 % und mindestens 50 %. Easy/Hard/Hell wenden weiterhin ihre Belohnungsfaktoren 1,15/0,9/0,8 an; Eliten bleiben garantiert. Boss-Kills selbst geben weiterhin Relikt-Fortschritt und keinen neuen Gold-Bonus.

Zuvor wurde die Wellenkurve zusätzlich mit Basiswerten von nur 40/45/50/65 % multipliziert. Bei Plaque blieben in Welle 20 so lediglich 28 % tatsächliche Münzchance. Der alte Startbonus entfällt: frühe Drops sind auf Normal bereits garantiert. Glück erhöht ohne Goldsonde weder die normale Drop-Chance noch den Münzwert.

Der zusätzliche Brotato-Hordenfaktor von 0,65 wird nicht übernommen: Dort gilt er für ganze Horde Waves, während Denti kurze Horden innerhalb einer Welle verwendet. XP bleibt ein eigenes System; die Brotato-Kopplung von Materials und XP übernehmen wir nicht.

## Zwei neue Economy-Items

| Item | Effekt pro Exemplar | Nachteil | Max. |
| --- | --- | --- | ---: |
| Goldsonde | 20 % Chance, den Basiswert eines tatsächlichen Münz-Drops zu verdoppeln | -5 % Bisskraft | 2 |
| Goldextraktor | +1 Münze bei Drops mit mindestens 2 Basis-Münzen, also Zucker und Eliten | -3 % Bewegung | 2 |

Die Goldsonde erhält zusätzlich einmal für den gesamten Effekt +1 Prozentpunkt je 10 Glück, höchstens +10 Prozentpunkte. Gesamtchance mit zwei Exemplaren: maximal 50 %. Der Extraktor prüft den ursprünglichen Gegnerwert: Eine verdoppelte normale Münze bekommt seinen Bonus nicht. Der Extraktorbonus selbst wird nicht verdoppelt. Mit beiden Items am Stapellimit ist der Drop daher 1/2 für normale Gegner, 4/6 für Zucker und 6/10 für Eliten.

Die Werte werden genau einmal beim Tod des Gegners festgelegt und als fertige Beute gespeichert. Aufsammeln, Wellenende und Fortsetzen würfeln sie nicht erneut. Goldfüllung verstärkt anschließend den tatsächlich eingesammelten Wert; ihre Bruchteile bleiben gespeichert. Die neuen Effekte gelten nicht für Upgrade-Kapseln-Zerlegen, Waffenverkauf, Zinsen oder Kill-Boni. Beide Items haben Basispreis 10 und Stufe Ungewöhnlich.

![Neue gemalte Economy-Icons](../assets/items/item_icons_economy.png)

Der transparente Atlas ergänzt die bestehenden gemalten Icons um Zellen 28/29. Beide Motive wurden gemeinsam mit ImageGen anhand von `item_icons_expansion_2.png` erzeugt, danach in vollständige 512×512-Zellen mit mindestens 56 Pixeln Rand gepackt. Die ursprüngliche Generierungsquelle liegt unverändert in `assets/items/reference/economy_icons_source.png`; die aktuelle Korrektur der Armführung des Goldextraktors liegt separat in `economy_icons_source_v3.png`. `.gdignore` hält die Quellen aus dem Spielimport. `tools/pack_economy_icons.py` reproduziert das Packen und erhält die linke Zelle exakt. Die vollständigen [Generierungs- und Bearbeitungsprompts](ECONOMY_ICON_PROMPT.md) sind abgelegt.

## Level-up-Rerolls

Nach dem Loot-Sammeln hat jede Level-up-Auswahl einen kleinen Reload-Knopf mit Münzpreis. Links daneben stehen das gerade ausgewählte Level und der Münzbestand. Ein Reroll würfelt vier geeignete Stats neu und verbraucht weder XP noch eine ausstehende Auswahl. Es gilt weiter die Seltenheit des tatsächlich verdienten Levels, einschließlich der Meilensteine.

Die Kostenformel ist seit 22.10.2026 `max(2, ceil(verdientes Level / 2)) + n * (n + 1) / 2`, mit `n` als bereits bezahlten Rerolls dieser Auswahl. Beispiele: Level 2: 2/3/5/8/12/... Münzen, Level 5: 3/4/6/9/13/..., Level 10: 5/6/8/11/15/... und Level 20: 10/11/13/16/20/.... Die Preisfolge setzt beim nächsten ausstehenden Level zurück. Unbezahlbare Rerolls sind deaktiviert. Kampf, Startwaffe, Upgrade-Kapsel, Relikt und Shop bieten keine Level-up-Rerolls.

Save/Resume bewahrt die vier konkreten Angebote, verbleibende Münzen und Rerollzahl; ältere Spielstände beginnen bei der ersten Rerollgebühr und behalten ihre gespeicherten Angebote. Die Telemetrie erfasst diese Ausgaben separat als `level_reroll`.

![Level-up mit Reroll](screenshots/economy/economy_levelup_1280x720.png)

[Schmales Hochformat](screenshots/economy/economy_levelup_320x568.png) · [Kurzes Querformat](screenshots/economy/economy_levelup_568x320.png) · [Neue Items im Shop](screenshots/economy/economy_shop_1280x720.png)

## Shop

`Preis = floor(Basispreis * (1 + 0,1 * Welle) + Welle)` gilt für Welle 1–20. Im [Endlosmodus](ENDLESS_MODE.md) wird vor dem Abrunden zusätzlich mit `1 + E / 5` multipliziert.

Die Welle ist die gerade abgeschlossene Welle, der erste Shop verwendet also 1. Für Waffen wird zunächst ihr Stufenpreis mit den Faktoren 1/2/3,8/7 ermittelt und gerundet; darauf folgt genau einmal die Welleninflation. Seit 05.12.2026 kostet jede Mk-Stufe damit etwa das Doppelte der vorherigen (Brotato: ~1/2,2/4,5/9,1), ein höheres Angebot ist also nicht mehr billiger als die Fusion zweier niedrigerer. Vorher (1/1,65/2,4/3,3) machte ein Mk-III-Angebot plus eigene Mk III die Mk IV zum Schnäppchen; Run-Berichte zeigten die erste Mk IV meist in Welle 5–7. Katalog-Ressourcen und Itemeffekte werden nicht verändert, um Preise zu berechnen.

| Shop nach Welle | Zauberbürste I | Zauberbürste IV | Item mit Basispreis 10 (R1) | Item mit Basispreis 20 (R2) |
| --- | ---: | ---: | ---: | ---: |
| 1 | 10 | 70 | 12 | 23 |
| 5 | 18 | 99 | 20 | 35 |
| 10 | 28 | 136 | 30 | 50 |
| 19 | 45 | 201 | 48 | 77 |

Item-Basispreise wurden am 05.12.2026 je Seltenheit angehoben (Faktor 2/2,2/2,3/2,25/2,25; typisch 10/20/32/50/86). Zuvor lagen sie bei 5/9/14/22/38 und damit bei etwa einem Viertel von Brotatos Durchschnitt (20/46/71/99); Run-Berichte zeigten 5–8 Käufe je Shop ab der Run-Mitte. Die neuen Werte liegen bewusst bei etwa der Hälfte von Brotato, weil Denti zusätzlich Kapseln, Verzauberungen, Relikte und Talente hat, aber mit vergleichbarem Einkommen rechnet.

Stufe IV wird hier nur als Preisvergleich gezeigt, nicht als Angebot früher Shops.

Jeder Shop hat vier Angebote. „Merken“ reserviert ein Angebot kostenlos, auch wenn aktuell Münzen oder freie Wurzeln fehlen. Es bleibt beim Reroll und im nächsten Shop im selben Platz und behält seinen Preis. „Gemerkt“ gibt es wieder frei. Ein Kauf entfernt die Reservierung. Vier gemerkte Angebote sperren bezahlte Rerolls. Seit 05.12.2026 folgt der Shop-Reroll Brotatos Kurve mit der Welle `W`: Schritt `max(1, floor(0,4 * W))`, Start `floor(0,75 * W) + Schritt`, mindestens 2; jeder weitere Versuch im selben Shop kostet einen Schritt mehr. Beispiele: Welle 1: 2/3/4/5/6/7, Welle 5: 5/7/9/11/13/15, Welle 10: 11/15/19/23/27/31, Welle 19: 21/28/35/42/49/56. Jeder neue Shop beginnt wieder beim Startpreis seiner Welle. Die vorherige, mildere Kurve (`2 + floor(W / 2)`, Schritt `floor(W / 3)`) erlaubte in Run-Berichten 3–5 Rerolls je Shop. Ab Welle 21 bleibt die Wellenbasis bei 20, Endlosfaktor und Kostenschritt kommen hinzu, siehe [Endlosmodus](ENDLESS_MODE.md). Alte gespeicherte Shops behalten ihren angezeigten nächsten Preis und verwenden anschließend die neue Kurve.

Save/Resume erhält alle vier Angebote, ihre exakten Preise, Reservierungen und Rerollkosten, auch während der folgenden Kampfwelle. Alte Shops mit drei Plätzen behalten ihre Angebote, ausverkauften Plätze und Preise; nur der vierte Platz wird ergänzt. Alte gespeicherte Level-ups mit drei Optionen bleiben erhalten, neue Level-ups bieten vier verschiedene geeignete Stats.

Item-Truhen werden weiterhin für 60 % des Item-Basispreises zerlegt; mit den höheren Basispreisen entspricht das in Welle 10 etwa einem Viertel des Ladenpreises (Brotato: 25 %). Upgrade-Kapseln haben einen eigenen, wellenabhängigen Zerlegewert. Waffenverkauf bleibt bei 50 % des tatsächlich investierten Kaufwertes. Diese Werte steigen daher nicht beide pauschal mit der Shopinflation.

### Honorar und Economy-Items

Am Wellenende zahlt zuerst der Zinszahn, dann das Honorar (Telemetriequelle `harvest`). Rabattmarken senken neu gewürfelte Shoppreise und offene, nicht gemerkte Angebote; Altgold-Ankauf erhöht Waffenverkauf und alle Zerlegewerte. Werte und Begründung: [Items](items.md#honorar-und-shop-economy).

### Shop-Prüfung aus Run-Berichten

`python tools/summarize_shop_economy.py <run_reports-Ordner>` listet je Run die erste Mk IV sowie Käufe, Rerolls und Ausgaben je Shopbesuch für W1–6, W7–12 und W13–19. Ziele: erste Mk IV etwa in Welle 10–13, in der Run-Mitte 2–4 Käufe und 1–3 Rerolls je Shop. Stand vor der Preiserhöhung (15 eigene Runs, 0.13–0.15): Median erste Mk IV in Welle 7, Run-Mitte 5,2 Käufe und 2,7 Rerolls je Shop.

## Darstellung

Level-ups bieten vier Karten nebeneinander auf breiten Bildschirmen, ein 2×2-Raster in kleineren Fenstern und vier Karten untereinander in hohem Hochformat. In kurzem Querformat werden das Maskottchen und der Erklärungstext ausgeblendet, um Platz für die vier Entscheidungen zu schaffen. Die Effekte bleiben sichtbar; ausführliche Texte stehen zusätzlich im Tooltip.

Der Shop zeigt ab 1000×560 vier kompakte Angebote nebeneinander über die gesamte Dialogbreite. Ausrüstung, Stats und der ausgewählte Vergleich stehen darunter. Die Karten zeigen Icon und Namen in einer Zeile sowie jeden Effekt als eigene Zeile, Kosten zuletzt. Auf dem Desktop behalten alle vier Karten die Höhe der Angebotsreihe: Passt ein langer Effekttext nicht, scrollt er innerhalb seiner Karte (Mausrad, eigene schmale Leiste). Karten wachsen dadurch nicht, und keine Spalte des Shops scrollt. Karten reservieren keinen Platz für Felder, die ein Angebot nicht hat (Kategorie bei Items, fehlende Stat-Zeilen); dieser Platz gehört den Effekten. Zeilen eines Effekts stehen eng, ein kleiner Abstand trennt die einzelnen Effekte. Kaufen und Merken stehen auch in schmalen Desktop-Fenstern unten und auf allen Karten auf derselben Höhe. Kaufen und Merken liegen in senkrechten Karten unten nebeneinander, in waagerechten Listen rechts übereinander. Merken verwendet ein Pin-Icon; ein goldener Hintergrund kennzeichnet reservierte Angebote. Unterhalb dieser Breite wird ab 760 Pixeln ein 2×2-Raster verwendet, darunter eine scrollbare Liste.

Der Shopkopf zeigt nur Zahnklinik/Welle, Münzen und Glück; die zusätzliche Vorschau mit „Muster“ entfällt. Die ausgerüsteten Waffen unter „Wurzeln“ nutzen die verfügbare Breite und zeigen große Icons mit Stufen-Badge in der Ecke. Einzelplätze sind auf Desktop mindestens 80×80 Pixel groß; Waffen mit zwei Wurzeln nehmen zwei Wurzelplatzbreiten ein. Auf kleineren Bildschirmen passen sich die Slots an und bleiben bei Platzmangel seitlich scrollbar. Antippen, Verkaufen, Fusionieren und die vollständigen Waffen-Tooltips bleiben erhalten.

Die Karten haben pro Ansicht feste Höhen und reservieren je zwei Textzeilen für Titel und Kurzbeschreibung. Aktionen bleiben am unteren Kartenrand; unterschiedliche Texte und Preise verändern ihre Position oder Größe nicht. Der Kaufknopf ist 96 Pixel breit, der Pin in senkrechten Karten quadratisch und in waagerechten Listen ebenfalls 96 Pixel breit. Beide sind auf breiten Bildschirmen 40 Pixel hoch, sonst 44 Pixel. Shopkarten vergrößern sich beim Hover nicht, damit die Klickflächen stabil bleiben.

Der kleine Reload-Knopf sitzt rechts in der Angebotsüberschrift und zeigt den aktuellen Münzpreis; der Tooltip erklärt Rerolls und Reservierungen. Unten rechts steht ein kleiner Wellenstart-Knopf. Die gesammelten Items und Relikte bleiben als feste Icon-Leiste außerhalb der Angebots-/Detail-Scrollbereiche sichtbar: Icons mit Stapelzahl und getrennte Gesamtzahlen für Items und Relikte. Titel und vollständige Effekte stehen im Hover-Tooltip. Große Sammlungen scrollen seitlich; Antippen oder Tastaturauswahl öffnet ebenfalls die vollständigen Effekte. In schmalem Hochformat sitzt der Wellenstart unter der Item-Leiste. Ein leeres Inventar zeigt ausdrücklich „Keine Items“.

Automatisch geprüft wurden 320×568, 360×640, 568×320, 640×360, 540×960, 720×1280, 800×600, 1024×600, 1280×670, 1280×720 und 1920×1080 sowie der anschließende Wechsel zurück ins Hochformat. Der Layout-Test verwendet sechs belegte Wurzeln, alle 32 Items (eins davon doppelt) und drei Relikte. Er prüft die sichtbare Item-Leiste, Hover-Titel/-Effekte und Stapelzahlen, das Erreichen des letzten Relikts per Scrollen sowie die kompakten Reload-/Startknöpfe. Gemischte Titel, lange/mehrzeilige Texte, Preise von 5/100/1000/9999 und wechselnde Reservierungen müssen identische Aktionsgrößen und Baselines behalten. Karten, Text/Icon-Grenzen und Knöpfe werden auf Überschneidungen und Überläufe geprüft, auf breiten Bildschirmen auch alle Katalogtexte in den schmalen Karten. Gerenderte Ansichten bei 320×568, 720×1280, 1024×600, 1280×670 und 1280×720 wurden zusätzlich visuell geprüft.

## Aktuelle Prognose und historische Messungen

Der [Vergleich vom 22.10.2026](LOOT_GOBLIN.md#allgemeine-economy-korrektur) verwendet zwölf identische Spawnpläne je Schwierigkeitsgrad für alte/neue erwartete Golddrops. Frühe Wellen bleiben gleich; Welle 19 liefert je nach Schwierigkeit etwa 17–18 % weniger erwartetes Gold. Dies berücksichtigt weder Gaunerverluste noch Rerollausgaben und ist keine Kampfmessung. Die [Rohdaten](loot_goblin_economy.json) halten die Annahmen fest.

### Historischer Vergleich vom 01.10.2026

Die folgenden Kampfmessungen verwenden die damalige Goldkurve von 70 % in Welle 20. Sie wurden für die Gauner-Änderung nicht überschrieben und sind kein Nachweis der neuen Kaufkraft.

`tools/audit_economy.gd` erzeugt [Spawnplan-Erwartungswerte](economy_audit.json) für 30 Seeds. `tools/benchmark_economy.gd` erzeugt [Kampfmessungen](economy_combat_benchmark.json) für vier konfigurierte Builds mit je drei Seeds.

| Welle | Gold vorher | Gold jetzt | Zauberbürste I | Käufe jetzt, im Mittel |
| --- | --- | --- | ---: | ---: |
| 1 | 16 / 12 / 12 | 22 / 18 / 19 | 10 | 2,0 |
| 4 | 31 / 19 / 23 | 59 / 57 / 57 | 16 | 3,6 |
| 10 | 30 / 34 / 31 | 80 / 82 / 83 | 28 | 2,9 |
| 19 | 65 / 72 / 85 | 143 / 150 / 140 | 45 | 3,2 |

Die [Vorher-Messung](economy_combat_before_gold_update.json) wurde unmittelbar vor dieser Änderung mit denselben aktuellen Waffenprofilen durchgeführt. Die letzte Spalte teilt das Goldmittel durch den Preis einer Bürste I; sie zeigt eine Kaufkraft-Orientierung ohne Rerollausgaben, keine tatsächlichen Käufe. Stärkere Waffen und Items kosten mehr. Zusätzliche Economy-Items sind in diesen Messungen nicht ausgerüstet.

Die Messungen verwenden unsterbliches Denti, eine vorgegebene Ellipsenbewegung, konfigurierte Waffen/Stats und keine Economy-Items oder Shopkäufe. Sie erfassen eingesammeltes und bei Zeitablauf auf dem Boden liegendes Gold. Bosswelle 10 endet für die Messung am normalen Zeitlimit, nicht erst nach einem verlängerten Bosskampf. Die Builds belegen keine vollständige, erreichbare Kaufhistorie. Rendering-/Frame-Reihenfolge kann die Kampfmessung trotz festem Seed leicht verändern. Diese Ergebnisse prüfen die laufende Kampf- und Drop-Implementierung; manuelle Runs bleiben für die endgültige Balance erforderlich.

Die Telemetrie speichert pro Welle Einnahmequellen (Drops, Pickup-Items, Kill-Items, Zinsen, Upgrade-Kapseln, Waffenverkauf) und Shopausgaben getrennt nach Waffen, Items und Rerolls. So lässt sich ein realer Run anschließend auf Kaufkraft untersuchen.

Zum damaligen Stand bestand die vollständige Testsuite mit 49 Skripten. Die Integrationstests prüfen bezahlte und unbezahlbare Rerolls, Reset pro ausstehendem Level, die separate Level-9-/Level-10-Seltenheit, alte und neue Save/Resume-Daten, Stapellimits, begrenzte Glücksboni, fertige Dropwerte und die Kombination mit Goldfüllung. Layoutprüfungen umfassen auch den sichtbaren Münzstand und Reload-Knopf bei allen oben genannten Auflösungen. Die Gauner-/Economy-Erweiterung ergänzt Prüfungen für progressive Gebühren, neue und alte Shop-Spielstände sowie tatsächlichen Münzbesitz.

Quellen für die übernommenen Kurven: [Brotato Materials](https://brotato.wiki.spellsandguns.com/Materials), [Brotato Shop](https://brotato.wiki.spellsandguns.com/Shop).
