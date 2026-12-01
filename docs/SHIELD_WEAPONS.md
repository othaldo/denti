# Schilde als Waffenart – Hüter 2.0 (Plan)

Entwurf vom **30.11.2026**. Noch nichts davon ist gebaut. Er löst den heutigen
Hüter-Kern ab: einen einzigen Schildbogen mit Last und Schildstoß-Dash, beschrieben in
[CLASS_GUARDIAN.md](CLASS_GUARDIAN.md). Werte sind Startschätzungen. Offene
Entscheidungen sind mit **Offen** markiert, daneben steht der Vorschlag.

## Warum

- Im Spieltest war der Dash fast nutzlos, weil die Waffen vorher schon alles erledigt
  hatten. Der Schild war ein Bonus neben den Waffen, nicht der Kern der Klasse.
- Der Schild ist ein Gratis-Vorteil, den keine andere Klasse hat. Bisher ist er nur
  über den Verzicht auf Fernkampf bezahlt.
- Ziel: Der Hüter ist ein **Bulldozer**. Er trägt keine anderen Waffen. Seine
  Schilde sind Deckung und Angriff zugleich. Er macht Schaden, indem er in Gegner
  hineinläuft.

## Vorbilder

- **Brotato, Bull**
  ([Wiki](https://brotato.wiki.spellsandguns.com/Bull)).
  - Der Bull kann keine Waffen tragen. Er explodiert, wenn er getroffen wird.
  - Der Schaden wächst mit seinen Werten.
  - Das zeigt, dass eine Klasse ohne Waffen in diesem Genre trägt.
- **Slay the Spire, Body Slam**
  ([Überblick](https://www.thegamer.com/slay-the-spire-best-builds/)).
  - Die Karte macht so viel Schaden, wie man gerade Block hat. Abwehr wird zu Angriff.
  - Juggernaut macht bei jedem neuen Block Schaden.
- **Shield Hero**
  ([Schildliste](https://shield-hero.fandom.com/wiki/Curse_Series/Weapon_List)).
  - Der Held kann nur mit Schilden kämpfen. Jede Schildform hat einen eigenen Bonus
    und einen eigenen Konter-Effekt.
  - Daraus übernehmen wir: verschiedene Schilde mit eigenem Charakter.
- **Im eigenen Spiel:** Der Amalgamkern gibt Waffenschaden je Härte. Er ist die
  vorhandene Brücke von Abwehr zu Wumms.

## Regeln für alle Klassen

- **Freischaltung:** Der Hüter hat alle Schilde von Anfang an. Für alle anderen
  Klassen öffnet sich ein Schild erst, wenn der Hüter Welle 20 gewinnt und
  diesen Schild dabei trägt (`WeaponUnlockData.open_for_class`,
  `ProgressionStore.victory_weapons`). Jeder Sieg öffnet also genau die
  getragenen Schilde.

- **Waffenart:** Schilde sind eine neue Waffenrolle `shield`. Sie kommen im Shop wie
  jede Waffe vor, kosten 1 Wurzel und fusionieren bis Stufe IV.
- **Angriff, der Schildschlag:**
  - Er schlägt automatisch zu, mit eigener Abklingzeit pro Schild.
  - Er trifft nur in Laufrichtung, in einem Kegel nach vorn, der etwas zur Seite reicht.
  - Er trifft nie nach hinten.
- **Wirkung:**
  - Rückstoß und eine kurze **Betäubung** mit eigener Chance.
  - Bosse werden nie betäubt. Sie zeigen stattdessen eine kurze **Blöße** und nehmen
    dann mehr Schaden.
- **Skalierung:**
  - Der Schaden wächst mit **Schmelz** (max. Leben) und **Bisskraft**.
  - **Härte** zählt nur indirekt: über den Amalgamkern und die Haltbarkeit. So
    multipliziert sich Abwehr nicht doppelt in den Schaden.
- **Blocken:** Andere Klassen **blocken mit Schilden nicht**. Sie nutzen sie nur zum
  Schlagen, Schieben und Betäuben.
  - **Entschieden:** Es gibt keinen kleinen Block für andere Klassen. Der volle Block
    bleibt das Alleinstellungsmerkmal des Hüters.

## Regeln für den Hüter

- **Ausrüstung:** Er trägt **nur Schilde**, höchstens **4**.
  - Das heißt 4 Wurzeln statt heute 5.
  - Er startet mit dem Schmelzschild.
- **Abdeckung ist eine Eigenschaft des Schilds, nicht des Hüters:**
  - Jeder Schild bringt seine eigene Bogenbreite mit, von schmal (30°) bis breit
    (100°). Siehe das Sortiment unten.
  - Die Abschnitte richten sich nach Dentis Blickrichtung, also nach seiner
    Laufrichtung in 8 Stufen.
  - **Anordnung:** Der erste Schild sitzt mittig vorn. Weitere Schilde kommen
    abwechselnd rechts und links dazu.
  - **Grenze:** Der Hüter deckt höchstens **180°** ab. Ein Schild, der über 180° hinausragen
    würde, rückt nach innen und überlappt seinen Nachbarn. Dort fängt zuerst der Schild mit der meisten
    Haltbarkeit, und bricht er, hält der zweite noch. Mehrere breite Schilde ergeben so
    eine dicke Front statt eines breiteren Bogens.
  - Der Startschild (Schmelzschild) deckt 90° ab. Damit fängt der Hüter schon in der
    ersten Welle sichtbar etwas, obwohl Denti nur in 45°-Schritten schaut.
  - **Fusion:** Höhere Stufen machen einen Schild haltbarer und seinen Schlag stärker,
    aber nicht breiter. Breite wählt man über den Schild, nicht über die Stufe.
- **Block:**
  - Ein Treffer im Abschnitt eines intakten Schilds wird **zu 100 % negiert**.
  - Er lädt Last auf genau diesen Schild.
  - Bodengefahren ohne Herkunft bleiben weiterhin unblockbar.
- **Haltbarkeit pro Schild:**
  - Jeder Schild hat eine eigene Haltbarkeit.
  - Bricht er, entsteht **genau dort eine Lücke**, bis er sich repariert hat.
  - Die heutige Halbkugel bleibt als Anzeige, geteilt in die Abschnitte. Ein
    gebrochener Abschnitt ist grau und gesprungen.
- **Flanken:**
  - Treffer außerhalb aller intakten Abschnitte machen **doppelten Schaden**. Das ist
    heute schon so umgesetzt.
  - Eine Lücke durch einen gebrochenen Schild gilt dabei als Flanke.
  - **Umgesetzt so:** Eine Lücke zählt als Flanke. Sind alle Schilde gebrochen, ist der Schaden normal.
- **Schlaglast:** Jeder Schildschlag des Hüters lädt seinem eigenen Schild ein
  Drittel der Last eines abgefangenen Bisses. Schläge allein füllen einen Schild
  höchstens auf 90 %; brechen lassen ihn erst Bisse oder Geschosse. Schlagen
  zählt als Aktivität, die Last sinkt also erst in einer Atempause. Grund: Der
  Schlag stößt Beißer weg, bevor sie zubeißen; ohne Schlaglast wurde die Front
  nie belastet (Messung `tools/probe_guardian_load.gd`).
- **Bruch sichtbar:** Ein gebrochener Schild hängt grau und schief vor seinem
  Abschnitt, „Bruch“ erscheint, die Kamera wackelt; die Rückkehr blitzt kurz auf.
- **Angriff, die Ramme:**
  - Läuft Denti in einen Gegner hinein, schlagen alle Schilde zu, deren Abschnitt den
    Gegner abdeckt.
  - Das ist kein Dash, sondern normales Laufen. Wer stehen bleibt, blockt nur.
- **Dash:** **Entschieden:** ein kurzer **Anlauf**. Danach trifft der nächste Schlag
  stärker und betäubt sicher.

## Schildsortiment

> Wirtschaftsschilde müssen Münzen oder XP **erzeugen**. Bloßes Heranziehen bringt
> nichts, weil am Wellenende ohnehin alle Beute zu Denti fliegt.

Schilde unterscheiden sich auf fünf Achsen:
- **Bogen:** wie breit der Schild für den Hüter deckt.
- **Haltbarkeit:** wie viel Last er bis zum Bruch aushält.
- **Reparatur:** wie schnell er nach einem Bruch zurückkommt.
- **Schlag:** Schaden, Takt, Reichweite und Rückstoß.
- **Eigenheit:** eine Regel, die nur dieser Schild hat.

Kein Schild ist überall gut. Breite Schilde halten wenig aus, haltbare sind schmal
oder bremsen. Starke Eigenheiten kosten Bogen oder Haltbarkeit.

| Schild | Wurzeln | Bogen | Haltbarkeit | Schlag | Eigenheit beim Hüter | Für andere Klassen | Familie |
|---|---:|---:|---|---|---|---|---|
| **Schmelzschild** | 1 | 90° | mittel | solide | Startschild ohne Schwäche | Schieben und Schlagen | Rüstung |
| **Zahnsteinstachel** | 1 | 50° | mittel | schnell, kurz | **Dornen:** Wer in den Abschnitt beißt, nimmt Schaden und blutet | Schlag verursacht Blutung | Schnitt / Blutung |
| **Mundspiegel** | 1 | 30° | niedrig | schwach | **Spiegelung:** Geblockte Geschosse fliegen gezielt zum Schützen zurück | Lenkt ab und zu ein Geschoss ab, das den Schlag kreuzt | Glanz / Krit |
| **Watterolle** | 1 | 70° | niedrig, schnelle Reparatur | schwach, wird aufgeladen | **Aufnahme:** Geblockter Schaden lädt den nächsten Schlag auf (Body Slam) | Jeder Treffer lädt den nächsten Schlag | Speichel / Heilung |
| **Kofferdam** | 1 | 100° | niedrig | kaum Schaden | **Gummituch:** Geblockte Gegner werden weit zurückgeschleudert und prallen in andere | Sehr starker Rückstoß | Rückstoß |
| **Kronenschild** | 2 | 60° | hoch | langsam, schwer | Lange **Betäubung**. Ein Boss zeigt eine längere Blöße | Betäubung | Krit / Bosse |
| **Bleischürze** | 2 | 80° | sehr hoch | schwach | **Röntgenschutz:** Boss-Treffer laden nur einfache statt 1,5-facher Last. −10 % Bewegung | Weniger Schaden durch Bosse, langsamer | Rüstung |
| **Abdrucklöffel** | 1 | 60° | mittel | mittel | **Abdruckmasse:** Getroffene Gegner kleben kurz fest | Verlangsamt | Kontrolle |
| **Polymerisationslampe** | 1 | 40° | niedrig | Blitz | **Aushärten:** Jeder Block lädt Strom, der nächste Schlag springt auf weitere Gegner über. Nasse Gegner bekommen mehr ab | Schlag springt über | Wasser / Strom |
| **Fluoridlack** | 1 | 50° | mittel | schwach | **Versiegeln:** Ein Block repariert die benachbarten Schilde ein wenig | Kurz +Härte nach einem Schlag | Rüstung / Unterstützung |
| **Zuckerglasur** | 1 | 70° | zerfällt langsam | sehr stark | **Karies:** Verliert dauernd Haltbarkeit. Bricht er, spritzt klebriger Zucker um Denti, der Gegner verlangsamt und Schaden macht | Starker Schlag, schadet Denti ein wenig | Zucker / Karies |
| **Speichelsauger** | 1 | 50° | mittel | schwach | **Absaugen:** Geblockte Treffer und Schläge, die töten, erzeugen zusätzliche Münzen bzw. XP (nicht bloß Heranziehen) | Schläge, die töten, geben etwas extra Münzen | Wirtschaft / Glück |

**Beispiel-Aufstellungen für den Hüter (4 Wurzeln):**
- **Festung:** Bleischürze und Kronenschild. Schmaler Bogen, kaum zu brechen, harte
  Betäubung. Langsam.
- **Breite Wand:** Kofferdam, Schmelzschild und Watterolle, zusammen 260°. Was über
  180° hinausgeht, liegt in der Mitte doppelt. Viel Kontrolle, aber jeder einzelne
  Schild bricht schnell.
- **Spiegelkabinett:** Mundspiegel, Polymerisationslampe und zwei weitere schmale
  Schilde. Lebt davon, dass Denti genau zum Schützen schaut.
- **Karies-Bulldozer:** Zuckerglasur, Zahnsteinstachel und Fluoridlack. Riesiger Schlag,
  der Lack hält die Glasur länger am Leben.

## Was aus dem heutigen Hüter wird

- **Bleibt:** Blickrichtung, Last pro Treffer, Bruch und Reparatur, Flanken-Strafe,
  die Rückmeldung (Klang, „Block“-Text, Kamerawackeln) und Ramme, Parade und Blöße.
- **Geht in die Schilde über:**
  - Der Spiegel-Ast wird zum Mundspiegel.
  - Die Haltbarkeits-Ränge werden zu Schild-Stufen und Items.
- **Der Talentbaum wird neu geschnitten.** Er verändert dann, *wie* Schilde arbeiten:
  - Ramme und Anlauf
  - Betäubung und Blöße
  - Lücken schneller schließen
  - Rückendeckung
- Welche Schilde es gibt, entscheidet der Shop, nicht der Baum.
- **Items:** Splitterkrone und Bollwerkkrone sollen bei Schildblocks auslösen. Neue
  Items sollen Schilde mit anderen Familien verbinden, zum Beispiel Blutung,
  Rückstoß und Schmelz.

## Risiken

- **Gestapelter Schaden aus Abwehr:** Schmelz, Härte und Bisskraft dürfen den Schlag
  nicht alle multiplikativ verstärken. Deshalb zählt Härte nur über den Amalgamkern.
  Das wird mit einem Balance-Test gemessen.
- **Hüter ohne Wumms:** Ohne Fernkampf und ohne andere Waffen kann er gegen Fernkämpfer
  verhungern. Gegenmittel sind der Mundspiegel, die Polymerisationslampe und der Anlauf.
- **Lesbarkeit:** Die Abschnitte müssen auch bei viel Effektgewimmel klar bleiben.
- **Speicherstand:** Haltbarkeit und Bruchzeit pro Schild müssen gespeichert werden.

## Umsetzung in Schritten

1. **Waffenrolle `shield` mit Schmelzschild und Zahnsteinstachel.** *(umgesetzt
   30.11.2026: Angriffsart `bash`, `Enemy.apply_stun`/Blöße, `health_scaling`,
   beide Schilde mit sieben gemalten Formen, Test `tests/shield_bash.gd`)*
   - Der Schlag nur nach vorn, mit Betäubung und Blöße.
   - Andere Klassen dürfen die Schilde tragen.
   - Tests.
2. **Hüter auf nur Schilde und 4 Wurzeln umstellen.** *(umgesetzt 30.11.2026:
   Abschnitte pro Schild mit `guard_arc_degrees`/`guard_strength`, Lücke beim
   Bruch zählt als Flanke, Dornen über `guard_thorns`, Ramme beim Hineinlaufen,
   geteilte Anzeige, Speicherstand pro Abschnitt; der Schildstoß-Dash bleibt bis
   zum Baum-Umbau)*
   - Abschnitte pro Schild, Haltbarkeit pro Schild, Lücken.
   - Ramme durch Laufen.
   - Die Anzeige teilen.
   - Tests für Block, Lücke, Flanke und Speicherstand.
3. **Das restliche Sortiment** in Blöcken von drei bis vier Schilden. *(erster Block umgesetzt
   30.11.2026: Mundspiegel, Watterolle, Kronenschild, Kofferdam; die Schilde schweben beim
   Hüter vor ihrem Abschnitt)* Zuerst
   Mundspiegel, Watterolle und Kronenschild, weil sie die heutigen Äste ablösen.
4. **Talentbaum neu schneiden.** Danach Items mit Schildblock-Auslösern.
5. **Gemalte Schildwaffen und Icons** per Codex, dazu echte Klänge statt der
   Platzhalter.
6. **Balance-Test** gegen die Wellen 15–20 und den Endboss, danach ein Spieltest.
