# Wellenabschluss-Hub: Feinkonzept und erster Stand

**Status:** MVP lokal umgesetzt; nach Stevens erstem Spieltest als Verschnaufpause in der Arena überarbeitet. Grundlage: [Konzept](POST_WAVE_HUB.md), Ausgangscommit `ae5fe46` (0.15.0).
Wellenlänge, Belohnungsmengen, Preise und Balancing bleiben unverändert.

## Istablauf

1. Wellentimer endet → `game._on_wave_finished` (Bosswelle ggf. Overtime) → `_begin_loot_collection`.
2. Alle Drops fliegen zu Denti. `_finish_loot_collection` bucht Zinsen, Reliktangebot, Story-Dialog und Kapsel-Einkommen und ruft `PostWaveRewards.finish_collection`.
3. `PostWaveRewards._advance` reiht **Pflichtschritte** auf: `LEVELS` → `CHESTS` → `WEAPONS` → `RELICS` → `STORY` → `SHOP` (bzw. `END` nach Welle 20).
   - `LEVELS`: im Talentmodus (Standard aller neuen Runs) der Talentbaum; „Übernehmen“ verlangt, dass **alle** Punkte verteilt sind.
   - `WEAPONS`: Verzauberung, sobald Kapselpunkte da sind; „Fertig“ ohne Ausgabe lässt die Punkte zwar in der Bank, der Screen erscheint aber trotzdem jede Welle.
4. Shop. „Welle N starten“ → ggf. Story vor dem Boss → `_start_combat_wave`.

Ein erfahrener Spieler sieht so nach fast jeder Welle Talentbaum, Verzauberung und Shop – drei Pflichtscreens für 60 Sekunden Kampf.

### Relevante Dateien

| Bereich | Datei |
| --- | --- |
| Ablauf, Handler, Shop-/Talent-/Verzauberungsaufrufe | `scripts/game/game.gd` |
| Belohnungsqueue, Schritte, Speicherdaten | `scripts/systems/post_wave_rewards.gd` |
| Laufphase (Pause, Musik) | `scripts/systems/run_flow.gd` |
| Fortsetzen der Zwischenphase | `scripts/systems/run_intermission.gd`, `scripts/systems/run_snapshot.gd` |
| Talententwurf, Stufen, Commit | `scripts/player/talent_progression.gd`, `scripts/ui/talent_panel.gd` |
| Verzauberungsentwurf und -bank | `scripts/systems/weapon_upgrade_state.gd`, `scripts/ui/weapon_enchantment_panel.gd` |
| Shop | `scripts/systems/shop_controller.gd`, `scripts/ui/shop_panel.gd`, `scripts/ui/shop_view_data.gd` |
| Runstart aus dem Menü | `scripts/ui/game_menu.gd` (`_launch_prepared_run`), `scripts/systems/game_session.gd` |
| Tests | `tests/class_talents.gd`, `tests/endless_flow.gd`, neu `tests/post_wave_hub.gd` |

## Sollablauf

Nach der Beutesammlung bleiben nur echte Pflichtentscheidungen vor dem Hub:

`CHESTS` (Behalten/Zerlegen) → `RELICS` (Bossrelikt) → `STORY` (Dialog nach Boss) → **`HUB`** (bzw. `END` nach Welle 20).

`LEVELS` und `WEAPONS` werden im Hub-Modus übersprungen. Ihre Punkte bleiben offen und sind im Hub erreichbar.

### Zustandsübergänge

```
COLLECTING ─► [CHESTS] ─► [RELICS] ─► [STORY] ─► HUB ─┬─► Shop ───────(Fertig/B)──► HUB
                                         │           ├─► Talentbaum ──(Fertig/B)──► HUB
                                         │           ├─► Verzaubern ──(Fertig/B)──► HUB
                                         │           └─► Nächste Welle ─► [Story vor Boss] ─► COMBAT
                                         └─► END (Welle 20) ─► Sieg-Screen ─► Endlos ─► HUB
```

- `PostWaveRewards.Step.HUB` (Wert 9, angehängt; ältere Werte bleiben stabil) ist während des ganzen Hubbesuchs aktiv, auch in Untermenüs.
- `RunFlow.Phase.HUB` ist eine Pausenphase mit Zwischenmusik. Shop aus dem Hub nutzt weiter `Phase.SHOP`, damit alle bestehenden Shopregeln (`in_shop`) unverändert greifen.
- **Rücknavigation:** Shop-Hauptbutton heißt im Hub-Modus „Fertig“ (Controller A/Bestätigen, zusätzlich B) und führt zurück. Talentbaum „Fertig“ übernimmt verteilte Punkte (auch nur einen Teil) und kehrt zurück; ohne Auswahl kehrt er einfach zurück. Verzaubern „Fertig“ bzw. Abbrechen nutzt den bestehenden Exit-Dialog und kehrt zurück. Aus dem Shop geöffnete Verzauberung kehrt wie bisher in den Shop zurück.
- **Keine Doppelbuchung:** Münzen, Zinsen, Kapseln und Level werden ausschließlich in der Beutesammlung gebucht. Der Hub liest nur. Beim ersten Öffnen werden Zuwächse (`hub_coins_gained`, `hub_new_levels`, `hub_new_points`) festgehalten und `hub_presented` gesetzt; Rückkehr und Fortsetzen zeigen sofort die Endwerte.
- **Shop-Angebote:** Der Shop würfelt erst beim ersten Öffnen pro Hubbesuch (`shop_opened`). Rückkehr in den Shop zeigt dieselben Angebote und Reroll-Preise. Wer den Shop auslässt, bekommt beim nächsten Besuch einen normalen neuen Wurf; gemerkte Angebote bleiben nach den bestehenden Regeln erhalten.
- **Offene Mittel:** Beim Start der nächsten Welle wandern offene Levelpunkte in `carry_levels` und kommen über `begin_wave` zurück. Bereits gewürfelte Talentstufen (`talents.tiers`) bleiben gespeichert; ein Teil-Commit verbraucht nur die vorderen Stufen. Kapselpunkte lagen schon immer dauerhaft in `weapon_upgrades.points`.

### Bettung in die Nachtklinik-UI

Nach dem ersten Spieltest: Der Vollbildschirm war für seinen Inhalt zu groß, drei große Karten wirkten wie eine Pflichtauswahl, und der Münz-Count-up war nicht zu sehen. Der Hub ist deshalb jetzt eine kurze Verschnaufpause **in der Arena**, im Rhythmus „kurzer Rückblick, direkt wieder in den Kampf“.

- `PostWaveHub` (`scripts/ui/post_wave_hub.gd`) legt nur eine leichte Abdunklung (32 %) über die pausierte Arena. Denti und das Feld bleiben sichtbar.
- Kompakter Wellenbericht als Dialogpanel unten in der Mitte, damit Denti in der Bildmitte frei bleibt. In schmalen Ansichten wie dem Hochformat sitzt das Panel über den Zahnanzeigen des HUD, im flachen Kompaktformat wird es dichter.
  - Kopf auf goldenem Band: „Welle X geschafft!“ und Münzen `+N` mit Count-up. Goldrahmen mit kräftiger Oberkante.
  - Chips mit Icon für Werte **dieser Welle**: besiegt (gekreuzte Scaler), erlittener Schaden (Herz; Koralle, bei 0 Mint), stärkste Waffe mit eigenem Icon und Anteil am gesamten Wellenschaden, bei Bosswellen die Bosszeit (Stoppuhr, Gold). Keine Kampfzeit, weil der Timer fest ist.
  - Mint-Chips mit neuen Punkten: `+2 Talentpunkte`, `+1 Verzauberungspunkt`.
  - Kleine Nebenbuttons mit Icon, Verb und verfügbarem Betrag: „Einkaufen · 124“, „Talente verteilen · 3“ (ohne Punkte: „Talentbaum“), „Verzaubern · 2“ (ohne Punkte: „Verzaubern“). Nach dem zweiten Spieltest sind **alle Einträge immer da**, damit man auch ohne Punkte hineinschauen kann. Ein Mintpunkt an der Ecke zeigt wartende Punkte.
  - Dominanter goldener Hauptbutton in voller Breite: „Welle X+1 starten“.
- **Datenquelle:** `RunTelemetry` setzt `wave_kills`, `wave_taken`, `wave_weapon_damage`, `wave_damage` und `wave_boss_ttk` in `begin_wave` zurück und speichert sie mit dem Run. Fehlt ein Wert, etwa ohne Waffenschaden, entfällt er. Run-Summen werden nie als Wellenwerte gezeigt. `RunJournal` (`wave_end`) liefert dieselben Zähler und ist kein eigener Weg.
- Keine neuen Assets: HUD- und Werte-Icons, Waffen-Icons, Kapselbild, `pickup.wav`, Nachtklinik-Farben und Dialogstil.

### Feier am Wellenende

Zweiter Spieltest: Der kompakte Bericht war richtig, wirkte aber „todeslangweilig“. Einmal pro echtem Wellenende (nicht nach Rückkehr, Resume oder bei „Reduzierte Bewegung“) läuft deshalb eine kurze, nicht blockierende Feier. Eingaben gehen dabei sofort; nur die 250-ms-Eingabesperre gilt.

- Das Panel steigt mit leichtem Überschwingen aus der Arena auf, der Titel stempelt sich mit Funken ein, die Chips poppen nacheinander auf.
- Bis zu 12 Münzen fliegen im Bogen von Denti in den Zähler. Jede Ankunft lässt die Münze hüpfen und klingt etwas höher, der Zähler läuft synchron mit.
- Danach leuchten die neuen Punkte-Chips mit Funken auf.
- Ein weicher Lichtstreifen läuft alle gut 3 s über „Welle X+1 starten“. Er läuft auch nach Rückkehr, aber nicht bei „Reduzierte Bewegung“.

### Warum der Count-up nicht zu sehen war

Tweens im pausierten Baum waren **nicht** das Problem: Hub (`PROCESS_MODE_ALWAYS`) und Tween (`TWEEN_PAUSE_PROCESS`) laufen weiter. `tests/post_wave_hub.gd` prüft das jetzt mit pausiertem Baum. Die Ursache war die Zahnblende `SceneTransitions.present(&"hub")`: Sie liegt auf Ebene 1000, dauert genau 0,6 s und verdeckte damit den gesamten 0,6-s-Count-up. Jetzt gilt:

- Direkt aus der Beutesammlung (und beim Fortsetzen) gibt es keine Blende. `DentiSceneTransition.mark()` merkt sich nur den Screen.
- Rückkehr aus Shop, Talentbaum, Verzauberung oder Reliktwahl blendet weiter. Ein dabei anstehender Count-up wartet auf `completed`.
- Der Count-up zählt `+0 → +N` in 0,9 s nach 0,3 s Verzögerung (erste Münze kommt an) und endet mit einem kurzen Puls. Er läuft einmal pro echtem Wellenende, also nicht nach Rückkehr, Resume oder bei „Reduzierte Bewegung“.

### Pflichtbelohnungen, Boss, Story, Run-Ende

- Kisten (Item- und Affix-Kapseln) bleiben Pflicht vor dem Hub, weil sie keine Aufbewahrung über Wellen haben. Annahme fürs MVP; siehe offene Punkte.
- Bossrelikt und Story nach dem Boss bleiben Pflicht vor dem Hub.
- Story vor dem nächsten Boss läuft wie bisher nach „Welle starten“.
- Welle 20 ohne Endlos: `END` → Siegbildschirm, kein Hub. Nach „Endlos“ führt `continue_endless` in den Hub.
- Tod: unverändert.

### Save/Resume

- Neue Felder in `rewards`: `hub_enabled`, `wave_start_levels`, `wave_start_points`, `wave_start_coins`, `hub_coins_gained`, `hub_new_levels`, `hub_new_points`, `hub_presented`, `shop_opened`. Fehlen sie (alte Saves), gilt der alte Ablauf.
- `step == HUB` und `shop == false` → Hub ohne Count-up. Liegt ein offener Talent- bzw. Verzauberungsentwurf vor, öffnet das jeweilige Menü wieder.
- `step == HUB` und `shop == true` → Shop mit gespeicherten Angeboten, ohne neuen Wurf.
- Gespeicherte `LEVELS`/`WEAPONS`-Schritte eines Hub-Runs springen beim Laden weiter zum Hub.
- Erstattungen aus `TalentProgression.migrate` landen in `carry_levels` und werden im Hub sofort sichtbar.

### Freischaltung

Der Hub gilt für **neue Talent-Runs aus dem Menü** (`GameSession.pending_post_wave_hub`, gesetzt in `_launch_prepared_run`, analog zu `pending_talent_run`). Alte Saves, Testarenen, Bots und bestehende Tests, die das Spiel direkt instanziieren, behalten den alten Pflichtablauf. Annahme: So bleiben bestehende Tests und Balance-Werkzeuge ohne Umbau gültig, und der Spieltest läuft trotzdem im echten Einstieg. Der klassische Kartenmodus (ohne Talentbaum, nur alte Saves) bleibt unverändert.

## MVP-Umfang

1. `Step.HUB`, `Phase.HUB`, Hub-Felder und Speicherung.
2. `PostWaveHub` als Arena-Overlay mit Wellenbericht, drei Nebenbuttons, Hauptbutton, Count-up, Fokus und Eingabesperre.
3. Teil-Commit im Talentbaum (`TalentProgression.commit(..., partial = true)`), „Fertig“ statt „Übernehmen“.
4. Verzauberung aus dem Hub mit Rückkehr.
5. Shop aus dem Hub ohne Neuwurf bei Rückkehr; „Fertig“ statt „Welle starten“.
6. Restore aller Hub-Unterzustände.

Nicht im MVP: Kisten aufschiebbar machen, Hub für den Kartenmodus, Einstellungsschalter, neue Grafik.

## Testfälle

Automatisiert (`tests/post_wave_hub.gd`):

1. Talent-Run mit Hub: Level-up und Kapsel in der Welle; nach der Beutesammlung erscheint der Hub, nicht der Talentbaum; Kampf wurde vorher nicht pausiert.
2. Hub zeigt neue Punkte (Mintzeile) und verfügbare Beträge (Buttons) getrennt; Münzzuwachs entspricht der Beute; Bericht zeigt die Wellenzähler. `wave_report` lässt fehlende Werte weg und übernimmt keine Werte der Vorwelle.
2a. Count-up startet bei `+0`, läuft im pausierten Baum weiter und endet auf dem Wellengewinn; bei reduzierter Bewegung sofort Endwert.
3. „Welle starten“ in einem Schritt: neue Welle aktiv, offene Level- und Kapselpunkte bleiben erhalten und addieren sich nach der nächsten Welle.
4. Talentbaum aus dem Hub: ein Punkt von zwei wird übernommen, Rückkehr in den Hub, ein Punkt und eine Stufe bleiben offen.
5. Shop aus dem Hub, Kauf, zurück, wieder hinein: gleiche Angebote, gleicher Reroll-Preis, keine erneute Auszahlung.
6. Verzaubern aus dem Hub und zurück; Punkte nur bei Bestätigung verbraucht.
7. Save im Hub und im Shop-aus-Hub; Laden zeigt den richtigen Screen ohne Count-up, Münzen unverändert.
8. Bosswelle mit Relikt: Reliktwahl kommt vor dem Hub und wird nicht übersprungen.
9. Ohne Hub-Freischaltung bleibt der alte Ablauf (bestehende Tests `class_talents`, `endless_flow` bleiben grün).

Manuell (Spieltest):

- Normale Welle in einem Klick weiter; Count-up kurz und nicht blockierend; mit „Reduzierte Bewegung“ sofort Endwert.
- Maus, Tastatur und Controller: Startfokus, Wechsel zwischen Nebenbuttons, A/F, B im Shop/Talentbaum.
- Welle 5/10 (Relikt), Welle 20 (Sieg → Endlos → Hub), Story-Modus vor und nach Bossen.
- Zeit zwischen zwei Kämpfen und freiwillig geöffnete Menüs bei Erstspieler und erfahrenem Tester (W15–16) notieren.

## Offene Punkte

- Kisten bleiben Pflicht. Falls sie im Spieltest stören: als aufschiebbare Hub-Kachel mit Aufbewahrung bis zum Wellenstart.
- Kartenmodus alter Saves bleibt beim Pflichtablauf.
- Nach dem Spieltest entscheiden, ob der Hub für alle Einstiege (Debug, Bots) gilt und die alten Pflichttests umgestellt werden.
- Aufnahmen: `tools/preview_post_wave_hub.gd` spielt das Ende von Welle 1 echt und nimmt den Hub mitten im Count-up und ruhend bei 1280×720, 1920×1080, 1040×600, 568×320 und 720×1280 auf. Ausgabeordner als Argument nach `--`.
- Im flachen Kompaktformat 568×320 deckt das Panel rund 60 % der Höhe ab. Die Arena bleibt oben sichtbar, Denti aber nicht immer.

## Skizze: Bonusheft (Stand nach dem dritten Spieltest)

Gewählte Richtung aus der Crazy-8-Runde: Der Hub ist ein aufgeschlagenes Zahnarzt-Bonusheft. Noch mit Formen aus Code (`scripts/ui/bonus_booklet.gd`); die gemalten Bilder kommen danach als Atlas von Codex.

- Links die Stempelseite mit 20 Feldern pro Seite. Endlos-Wellen blättern auf die nächste Seite. Stempelart aus echten Werten (`PostWaveHub.stamp_kind`): Bosswelle → rote Krone, ohne erlittenen Schaden → goldener Stern, sonst grün mit Wellennummer. Der Verlauf kommt aus `RunTelemetry.wave_summaries()` und wird mit dem Run gespeichert.
- Rechts auf liniertem Papier: Titel, Münzen, besiegt, erlittener Schaden, Bosszeit, die Punkte-Chips und die Zahnpasta-Tuben mit **allen** Schadensquellen dieser Welle (`PostWaveHub.damage_parts`): die zwei stärksten Waffentypen, weitere Waffen, Effekte (Items, Relikte, Talente) und Sonstiges. Anteile summieren sich auf den gesamten Wellenschaden.
- Stempelmoment: Ein Holzstempel erscheint über dem Feld, holt kurz aus und knallt herunter. Beim Aufschlag erscheint der Abdruck, das Heft wackelt, Tinte spritzt, `assets/audio/sfx/bonus_stamp.wav` (aus einem Suno-Sound geschnitten) klingt; Stern und Krone etwas tiefer. Danach hebt der Stempel ab.
- Liegt Denti in der unteren Bildhälfte, sitzt das Heft oben.
- Vorschau mit Verlauf: `tools/preview_post_wave_hub.gd -- <dir> --late` (täuscht nur in der Vorschau zehn gespielte Wellen vor).
- Für Codex vorgesehen: Heft-Doppelseite, Holzstempel, Stempelmotive (normal, Stern, Krone, eventuell Endboss/Endlos), Tintenspritzer, Tube.

### Nachtrag nach dem vierten Spieltest

- Mehr Platz in Breite und Höhe (Panel 980 breit, Stempelfelder 58 px). Schmale Ansichten verkleinern die Stempelseite, Kompaktansichten schreiben die Einträge zweispaltig.
- Text wie ins Heft geschrieben statt UI-Kärtchen: gedrucktes Etikett, Punktlinie, leicht schräger Kugelschreiberwert, Lineatur und roter Heftrand. Neue Punkte stehen als grüne Notiz mit Haken darin.
- Blättern: Pfeile neben dem Titel (Maus, Tastatur, Controller) und Klick auf einen Stempel zeigen den Bericht jeder bisherigen Welle aus den gespeicherten Wellenzusammenfassungen. Münzen und neue Punkte gibt es nur auf der Seite der aktuellen Welle.
- **Brausebatterie:** Ihr Lebenspreis wird in der Telemetrie als `self_cost` gekennzeichnet (`lightning_field.gd`, nur Beschriftung, kein Spielwert). Der Bericht trennt „Gegnertreffer“, „Eigenschaden“ und „Geheilt“. Der Stern-Stempel wertet nur Gegnertreffer.
- Nebenbuttons als große Kacheln mit Icon, Verb und Hinweis („2 Punkte frei“, „31 Münzen“, „ansehen“). Mit offenen Punkten füllt sich die Kachel farbig (Talente Mint, Verzaubern Lila) und trägt ein hüpfendes Zahlen-Badge. Der Hauptbutton bleibt die einzige volle Goldfläche.
