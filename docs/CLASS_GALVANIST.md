# Galvanist – Blitzklasse (Entwurf)

Entwurf vom **01.12.2026**, **umgesetzt am selben Tag**: Klasse, alle acht Leiter,
Spannung, Dash-Entladung, Kurzschluss, Talentbaum mit drei Skills und gemalte Grafik
([Grafikauftrag](../assets/classes/galvanist.prompt.md)). Werte sind Startschätzungen,
Bot-Proben und Spieltest stehen aus.

**Technik:** `scripts/player/galvanist_skills.gd` (`GalvanistSkills`, Spannung, Dash,
Talente), `scripts/weapons/lightning_field.gd` (`LightningField`: Ketten, Funken,
Lichtbogen, Einschlag, Statikfeld, Kugeln), `scripts/weapons/conductor_data.gd`
(`ConductorData` je Leiter). Klassen- und Baumdaten über
`tools/generate_class_roster.py galvanist`. Test: `tests/galvanist.gd`.

**Abweichungen vom Entwurf:**

- Die Iontophorese gibt nach jedem Puls kurz 10 % weniger erlittenen Schaden statt Härte.
- Die Ionenbürste schickt bei anderen Klassen zwei statt einem Funken, sonst wäre sie zu schwach.
- Der Start-Leiter ist frei wählbar wie bei den übrigen Klassen, nicht fest der Pulpentester.
- Funken, Kugeln und laufende Einschläge sind kurzlebig und werden nicht gespeichert; die Spannung schon.
- Brausebatterie gedrosselt (03.12.2026): 17 statt 22 Grundschaden, Skalierung 0,85 statt 1,0. Im Hell-Run mit 4× Mk IV verdrängte sie alle anderen Leiter, weil der Galvanist in Bewegung nichts zahlt.

Grundlage sind die [Klassen-Essenz](CLASS_ESSENCE.md) (Verb + Linse + Verzicht)
und der [Talentbaum v3](TALENT_TREE_V3_PLAN.md) mit drei Ästen und je einem Skill
in Reihe 3.

**Idee:** Zwei verschiedene Metallfüllungen und Speichel ergeben im Mund eine
kleine Batterie. Das ist echt: Jeder kennt das Zwicken, wenn Alufolie eine
Amalgamfüllung berührt. Der Galvanist macht sich selbst zur Batterie. Er lädt sich
beim Laufen auf und entlädt sich in Funken, die über den Boden kriechen, und in
Blitzen, die von Gegner zu Gegner springen.

Vorbild für das Gefühl sind *Charged Bolt* und *Chain Lightning* aus Diablo:
viele kleine, unruhige Funken auf dem Boden und sichtbare Sprünge durch eine
Gruppe. Nichts davon wird kopiert, nur die Wirkung dient als Ziel.

## Anlass

Elektro ist bisher nur eine Verzauberung. Sie springt einmal und alle 0,45 s, mehr
nur mit Nässe oder Kettenitems. Ein Blitzbuild ohne Wasser ist nicht möglich, und
die Sprünge sind kaum zu sehen. In den Run-Berichten wurden die Kettenitems
(Funkenclip, Gewittersonde, Leitlack) fast nie gekauft, siehe
[Kaufquoten](ITEM_PURCHASE_PASS.md).

## Abgrenzung

| Klasse | Element und Raum | Galvanist dagegen |
|---|---|---|
| Spültechniker | Wasser zuerst: Spur macht nass, Strom fließt entlang der Spur | Kein Wasser nötig. Strom springt von selbst. |
| Frostwächter | Eiswände bremsen und sperren Wege | Keine Hindernisse, nur Schaden in Bewegung |
| Kräuterzahn | Garten an einem Ort, Horde wird hingelockt | Kein fester Ort, Ladung entsteht durch Laufen |
| Nekrodent | Zähne laufen zu Gegnern und beißen | Funken sind kurzlebig und ungezielt, Sprünge sofort |

## Verb, Linse, Verzicht

| Teil | Inhalt |
| --- | --- |
| **Verb** | **Laufen lädt, Funken entladen.** Jeder Treffer seiner Leiter springt durch die Gruppe. Laufen füllt die Spannung. Der Dash entlädt sie als Funkenring, der über den Boden kriecht. Ein Zuschauer erkennt die Klasse sofort an den kriechenden Funken und den Sprunglinien. |
| **Linse** | **Kettenitems** (Funkenclip, Gewittersonde, Leitlack): Für den Galvanisten wirken sie auf jeden Blitz, ohne Wasser oder Licht. **Metallitems** (Goldfüllung, Amalgamkern, Metallkrone, Goldsonde) zählen als **Pole** und erhöhen die Spannung. **Bewegung und Zucker**: Mehr Tempo lädt schneller, Zucker gibt in Bewegung ohnehin Schaden. |
| **Verzicht** | Wenig Einzelzielschaden. Sprünge brauchen Gegner in der Nähe, gegen einen allein stehenden Gegner bleibt nur der erste Blitz. Stillstand lädt nicht und lässt die Spannung abfließen. Volle Spannung zu lange halten führt zum **Kurzschluss**. |

**Hordenablauf:** Laufen, bis die Spannung steht → durch den Rand der Horde ziehen,
die Blitze springen durch die Gruppe → Dash in die dichteste Stelle, der Funkenring
räumt auf → weiterlaufen und neu laden.

**Gegen Bosse:** Der erste Blitz trifft den Boss, weitere Sprünge brauchen andere
Ziele. Seit Bosswellen einen leichten Gegnerstrom haben
([Druck in Bosswellen](BOSS_WAVE_PRESSURE.md)), springen Blitze über diese Gegner
zurück zum Boss. Ein Blitz darf ein Ziel in derselben Kette nur einmal treffen,
außer mit dem Schlüsselstein **Rückschlag**.

## Leiter: eigene Waffenart

Wie der Hüter seine Schilde bekommt der Galvanist eine eigene Waffenart: **Leiter**,
neue Waffenrolle `conductor`, Schadensart **Elektro**. Jeder Leiter steht für eine
eigene Form von Blitz und hat beim Galvanisten eine **Eigenheit**, die nur er nutzt.
Vorbild ist das [Schildsortiment](SHIELD_WEAPONS.md#schildsortiment).

### Regeln für alle Klassen

- **Freischaltung:** Der Galvanist hat alle Leiter von Anfang an. Für andere Klassen
  öffnet sich ein Leiter erst, wenn der Galvanist Welle 20 gewinnt und ihn dabei
  trägt (`WeaponUnlockData.open_for_class`, wie bei den Schilden).
- Leiter kommen im Shop wie jede Waffe vor, kosten 1 Wurzel (schwere Leiter 2) und
  fusionieren bis Stufe IV.
- **Skalierung:** Fernschaden und Bisskraft.
- **Elektro ist eine echte Schadensart.** Kettenitems (Funkenclip, Gewittersonde)
  wirken auf Elektro so wie heute auf Wasser und Licht. Damit wird ein reiner
  Blitzbuild ohne Wasser auch für andere Klassen möglich, sobald Leiter offen sind.
- Bei anderen Klassen zeigt ein Leiter nur seine Grundform, zum Beispiel springt der
  Pulpentester einmal statt dreimal.

### Regeln für den Galvanisten

- Er trägt **nur Leiter**, höchstens **4 Wurzeln**. Start mit dem Pulpentester.
- **Strom springt immer:** Jeder Leitertreffer des Galvanisten springt mindestens
  einmal weiter, ohne Nässe und ohne die 0,45 s Wartezeit der Elektro-Verzauberung.
- Seine Spannung (siehe unten) verstärkt jede Eigenheit.

### Sortiment

Leiter unterscheiden sich auf fünf Achsen: **Form** (wie der Blitz aussieht),
**Reichweite**, **Takt**, **Einzelziel oder Gruppe** und **Eigenheit**. Kein Leiter
ist überall gut: Gruppenleiter sind gegen Bosse schwach, Bossleiter langsam.

| Leiter | Wurzeln | Form | Eigenheit beim Galvanisten | Für andere Klassen | Familie |
|---|---:|---|---|---|---|
| **Pulpentester** | 1 | **Kettenblitz:** Blitz zum nächsten Gegner, springt weiter | 3 Sprünge (Mk IV 6), 12 % Verlust je Sprung. Startwaffe | Springt einmal | Ketten |
| **Ionenbürste** | 1 | **Funkenkriecher:** Funken kriechen im Zickzack über den Boden (Charged Bolt) | 3 Funken je Angriff. Ein Funkentreffer gibt Spannung zurück | 1 Funke je Angriff | Bewegung / Zucker |
| **Elektrotom** | 1 | **Lichtbogen:** kurzer, dauernder Bogen zum nächsten Gegner, trifft schnell hintereinander | Der Bogen gabelt sich auf ein zweites Ziel und schneidet: Treffer verursachen Blutung | Nur ein Ziel, kurze Reichweite | Schnitt / Blutung |
| **Apex-Lokator** | 2 | **Einschlag:** markiert den Gegner mit dem meisten Leben, nach kurzer Warnung schlägt ein Blitz von oben ein | Der Einschlag springt in zwei Ketten weiter. Bester Leiter gegen Bosse | Ein schwerer, langsamer Einschlag | Krit / Bosse |
| **Iontophorese** | 1 | **Statikfeld:** Puls um Denti, trifft alle Gegner im Umkreis mit einem Anteil ihres aktuellen Lebens (bei Bossen gedeckelt) | Der Puls wächst mit der Spannung. Jeder Puls gibt kurz Härte | Kleiner Puls | Rüstung / Fläche |
| **Kugelblitz** | 2 | **Kugel:** langsame Kugel, die auf dem Weg die nächsten Gegner anblitzt | Der Dash zieht alle Kugeln mit und lässt sie am Ziel platzen | Kleinere, langsamere Kugel | Fläche / Projektil |
| **Goldelektrode** | 1 | **Goldfunke:** schwacher Blitz | Kills durch Sprünge erzeugen zusätzliche Münzen (nicht bloß Heranziehen) | Kills durch den Blitz geben etwas extra Münzen | Wirtschaft / Glück |
| **Brausebatterie** | 1 | **Überladung:** sehr starker Blitz | Kostet bei jedem Angriff ein wenig Leben, solange Denti steht. In Bewegung kostenlos | Starker Blitz, kostet immer etwas Leben | Zucker / Karies |

Die Wirtschaftswaffe muss Münzen oder XP **erzeugen**. Bloßes Heranziehen bringt
nichts, weil am Wellenende ohnehin alle Beute zu Denti fliegt.

**Beispiel-Aufstellungen (4 Wurzeln):**
- **Gewitterkette:** Pulpentester, Ionenbürste und Elektrotom. Viele Sprünge und
  Funken, Blutung als zweite Schicht. Stark in Horden, schwach gegen allein stehende
  Bosse.
- **Bossjäger:** Apex-Lokator und zwei Pulpentester. Einschläge in den Boss, die
  Ketten springen über das Gefolge zurück.
- **Kraftwerk:** Iontophorese, Kugelblitz und Ionenbürste. Läuft durch die Horde, der
  Dash zieht die Kugeln mit, das Statikfeld wächst mit der Spannung.
- **Zuckerschock:** Brausebatterie, Ionenbürste und Zucker-Items. Immer in Bewegung,
  sonst kostet jeder Schuss Leben.

### Grundwerte des Pulpentesters (Mk I, Startschätzung)

| Wert | |
| --- | --- |
| Angriffstakt | 1,0 s (Putzeifer verkürzt ihn) |
| Reichweite des ersten Blitzes | mittel, wie Wasserflosser |
| Blitzschaden | 8 + 1,2 × Fernschaden, Bisskraft multipliziert |
| Sprünge | 3 beim Galvanisten (Mk II 4, Mk III 5, Mk IV 6), sonst 1 |
| Sprungreichweite | etwas mehr als ein Gegnerabstand in einer dichten Gruppe |
| Verlust je Sprung | 12 % des vorigen Schadens |

Die übrigen Leiter bekommen ihre Werte im ersten Umsetzungsschritt, gemessen gegen
den Pulpentester.

## Funken (Charged Bolt)

Funken entstehen beim Dash (Funkenring), bei der Ionenbürste und über Talente.

- Ein Funke startet an Denti und läuft grob in Zielrichtung, mit ±60° Streuung.
- Alle 0,12–0,2 s ändert er zufällig die Richtung um bis zu 50°. Dadurch kriecht er
  unruhig über den Boden statt geradeaus zu fliegen.
- Er bleibt am Boden, fliegt über keine Wand und verschwindet beim ersten Treffer.
- Ein Funke lebt 1,4 s und macht 55 % des Blitzschadens seines Leiters.
- Verzauberungen des Leiters gehen auf seine Funken über: Eis verlangsamt, Gift
  vergiftet.
- Optik: weiß-gelber Kern, kurzer flackernder Schweif, flach auf dem Boden.
  Gegnergeschosse haben andere Farben und Formen. Funken dürfen Bodenwarnungen nie
  verdecken, deshalb zeichnen sie unter den Warnungen.
- **Leistung:** höchstens 48 Funken gleichzeitig. Ältere Funken verlöschen zuerst.
  Alle Funken zeichnen in einem gemeinsamen Batch, ähnlich wie die Elementeinschläge.

## Spannung (Ressource)

| Wert | Startschätzung |
| --- | --- |
| Spannung | 0–100, Anzeige als schmaler Ring um Denti |
| Aufladen | durch zurückgelegte Strecke, voll nach etwa 5 s Laufen mit Grundtempo |
| Abfluss | im Stand 10 pro Sekunde |
| Dash | entlädt alles: ein Funkenring mit 1 Funken je 8 Spannung, dazu ein kurzer Flächenschlag um den Dash-Endpunkt |
| Volle Spannung | +20 % Angriffstempo, solange sie voll ist |
| Kurzschluss | Hält die Spannung 4 s bei 100, schlägt sie in Denti ein: 8 % maximales Leben, Spannung fällt auf 0. Ein Schild fängt den Schlag ab. |

Der Kurzschluss ist der Verzicht: Wer nur läuft und nie dasht, verliert Leben. Der
Rhythmus ist Laden, Dash in die Gruppe, Laden.

## Talentbaum: drei Äste

Schema wie bei den anderen Klassen: Reihen 0–1 Attribute und eine freie Wurzel,
Reihe 2 eine Gabel, Reihe 3 der Skill, Reihe 4 drei Modifikatoren, Reihe 5 der
Schlüsselstein.

### Ast 1: Funkenkriecher → Skill **Funkenschwarm**

- Talente: **Unruhe** (Funken leben länger), **Funkenflug** (+1 Funke je Angriff),
  **Erdschluss** (Funken, die nichts treffen, hinterlassen einen kurzen Stromfleck).
- **Skill Funkenschwarm:** Jeder vierte Leiterangriff schickt zusätzlich 6 Funken,
  die sich auf die drei nächsten Gegner verteilen.
- Modifikatoren: **Teilung** (ein Funke teilt sich beim Treffer in zwei kleinere),
  **Jäger** (Funken lenken leicht zum nächsten Gegner), **Nachglühen** (Stromflecken
  bleiben länger und treffen öfter).
- Schlüsselstein **Gewitterboden:** Funken treffen nicht mehr nur einmal, sondern
  laufen durch Gegner hindurch. Dafür halber Funkenschaden.

### Ast 2: Kettenblitz → Skill **Gabelblitz**

- Talente: **Ableiter** (+1 Sprung), **Verlustarm** (weniger Verlust je Sprung),
  **Zündfunke** (der erste Sprung trifft öfter kritisch).
- **Skill Gabelblitz:** Jeder fünfte Blitz gabelt sich beim ersten Sprung in zwei
  Ketten.
- Modifikatoren: **Weite** (größere Sprungreichweite), **Schlussknall** (der letzte
  Sprung entlädt sich in einer kleinen Fläche), **Nervenreiz** (getroffene Gegner
  zucken kurz und sind verlangsamt; Bosse nicht).
- Schlüsselstein **Rückschlag:** Eine Kette darf zum ersten Ziel zurückspringen.
  Gegen Bosse mit wenigen Begleitern stark, aber jeder Sprung verliert doppelt so
  viel Schaden.

### Ast 3: Spannung → Skill **Entladung**

- Talente: **Reibung** (lädt schneller), **Kondensator** (Volle Spannung hält länger
  bis zum Kurzschluss), **Akku** (im Stand fließt die Spannung erst nach einer
  Sekunde ab).
- **Skill Entladung:** Der Dash-Funkenring wird zu einer Entladungswelle, die über den
  Dashweg läuft und jeden Gegner darauf einmal trifft.
- Modifikatoren: **Polarität** (jedes Metallitem gibt +5 % Spannungsgewinn),
  **Blitzableiter** (ein Kurzschluss gibt einen Schild statt Schaden, höchstens alle
  20 s), **Sammler** (Kills durch Funken geben Spannung zurück).
- Schlüsselstein **Hochspannung:** Spannung reicht bis 150. Über 100 trifft jeder
  Blitz doppelt so hart, der Kurzschluss kostet 15 % Leben.

### Dash

Der Dash bleibt ein Ausweich-Dash und entlädt die Spannung. Mit **Entladung** wird
er zum wichtigsten Angriff des Galvanisten.

## Freischaltung

Passend zur Klasse: **einen Run ab Welle 15 mit einer Elektro-Verzauberung
beenden.** Das nutzt die vorhandene Elementbedingung von `ClassUnlockData`
(`elements`, `min_wave`). Der Nekrodent ist schon so freigeschaltet (Blutung oder
Gift).

## Shop, Items und Relikte

- Alle Items bleiben für alle Klassen kaufbar. Die Linse macht Ketten-, Metall- und
  Bewegungsitems für den Galvanisten besonders gut.
- Für den Galvanisten zählen Funkenclip und Gewittersonde für **jeden** Blitz und
  jeden Funken, nicht nur für Wasser- und Lichtwaffen. Leitlack wirkt gegen nasse
  Gegner weiterhin zusätzlich.
- Neue Items sind für den Start nicht nötig. Später denkbar: ein Zucker-Item, das
  Spannung lädt (**Brausepulver**), und ein Relikt, das den Kurzschluss in einen
  Flächenschlag umwandelt.

## Grafik (Auftrag für Codex)

- Porträt und Laufmodell in acht Richtungen. Denti mit freiliegendem, leuchtendem
  Nerv und einer Gold- und einer Amalgamfüllung als Polen.
- Acht Leiter mit je vier Formen (Mk I–IV) als gemalte Waffen, gemeinsam als Atlas.
- 21 Talentsymbole im Stil der vorhandenen Klassen.
- Funken, Sprunglinien, Stromflecken und Funkenring: Effekte im Code wie die
  übrigen Elementeffekte, keine Einzelbilder pro Funke.

## Technik

- `scripts/player/galvanist_skills.gd` (`GalvanistSkills`), registriert in
  `ClassSkillRegistry` wie die anderen Klassen.
- Klassen- und Baumdaten über `tools/generate_class_roster.py galvanist`.
- `SparkSwarm`: Funkenbewegung, Treffer und Zeichnen in einem Knoten mit einem
  Batch. Trefferprüfung über `EnemySpatialIndex`, wie die übrigen Item-Procs.
- Neue Waffenrolle `conductor` und Schadensart Elektro in `WeaponData`. Die
  Leiter-Eigenheiten liegen wie bei den Schilden in einem eigenen Modul.
- `ChainBolt`: Sprungziel über `EnemySpatialIndex.nearest`, schon getroffene Ziele
  ausgeschlossen. Die Kettenitem-Logik aus `ItemInventory.modify_damage` bekommt eine
  Klassen-Ausnahme statt einer zweiten Kopie.
- Speichern und Fortsetzen: Spannung und laufende Funken. Bei Funken genügen Position,
  Richtung und Restlebenszeit.
- Telemetrie: eigene Proc-Kennungen `class_galvanist_bolt`, `class_galvanist_spark`
  und `class_galvanist_discharge`, damit die Run-Berichte die Anteile zeigen.
- Tests: `tests/galvanist.gd` mit Freischaltung, exklusiver Waffe, Sprüngen ohne
  Wasser, Funkenobergrenze, Kurzschluss, Dash-Entladung, Talenten und
  Speichern/Fortsetzen.

## Entscheidungen offen

- **Name:** Galvanist oder ein Wortspiel wie **Nervensäge** (Nerv, Strom und
  „nervt die Horde“).
- **Sortiment:** Alle acht Leiter zum Start, oder zuerst vier (Pulpentester,
  Ionenbürste, Elektrotom, Apex-Lokator) und der Rest später?
- **Kurzschluss:** Lebensverlust oder nur Verlust der Spannung? Der Lebensverlust
  erzwingt den Dash-Rhythmus stärker.

## Umsetzung in Schritten

1. **Verb im Testraum:** Funken und Kettenblitz mit festen Werten in einer
   Testarena, gegen 80 Gegner. Prüfen: Sieht es nach Charged Bolt und Chain
   Lightning aus? Hält die Bildrate?
2. **Klasse und Leiter:** Waffenrolle und Schadensart Elektro, die ersten Leiter mit
   Eigenheiten, Spannung, Kurzschluss, Dash-Entladung, Freischaltung der Leiter für
   andere Klassen, Speichern und Fortsetzen, Tests.
3. **Talentbaum** mit drei Skills und Schlüsselsteinen.
4. **Grafik** bei Codex: Porträt, Laufmodell, Waffe, Symbole.
5. **Messen:** Bot-Proben auf Normal und Hard, dann Spieltest. Ziel: nicht stärker
   als der Nekrodent, aber spürbar anders.
