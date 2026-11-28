# Build-Items und Item-Freischaltungen

Umgesetzt am 28.11.2026. Ziel: weniger Items, die jeder Build verwirft, und mehr Items,
die ein Build gezielt sucht. Vorbild ist Brotato: Ein Item ist für einen Build ein
Schnäppchen und für einen anderen wertlos.

## 1. Nachteile treffen fremde Builds

Vorher lagen fast alle Nachteile auf Werten, die jeder Build braucht: −Härte (15),
−Leben (12), −Angriffstempo (12), −Schaden (11) und −Bewegung (10). Kein Item nutzte
−Nah- oder −Fernschaden, −Glück, −Zahnflutsch oder −Wurzelkraft.

Regel seitdem: Der Nachteil stammt aus einer anderen Build-Familie als der Vorteil.

| Familie | Neuer Nachteil |
| --- | --- |
| Zahnseide, Blutungsuhr, Ansteckende Zahnseide (Nahkampf/Blutung) | −Fernschaden |
| Spülungen, Gewitter-/Blitzsonde, Rücklauf-Items (Fernkampf) | −Nahschaden |
| Titankrone, Bollwerkkrone, Porzellanpolster, Fluoridpanzer (Tank) | −Zahnflutsch |
| Keramikschale, Fluoridbastion | −Bewegung |
| Minz-Essenz, Minzkomet (Kiten) | −Härte |
| Speicheloase, Schicksalsmolar | −Krit |
| Speicheltropfen, Funkenclip, Feenquittung, Feenbund | −Glück |
| Platinfüllung, Goldsonde, Milchzahn-Talisman (Economy) | −Leben |

Zahnflutsch, Krit und Glück fallen nicht unter 0. Ein Build ohne diese Werte zahlt den
Nachteil also nicht. Gemischte Builds zahlen ihn. Die Zucker-Familie behält ihre
bewussten Risikokosten. Die Werte sind Schätzungen und noch nicht in Läufen gemessen.

## 2. Shop-Bevorzugung

`ItemInventory.preferred_tags()` übernimmt von gekauften Items nur noch den ersten Tag
(den Kern des Items). Früher zählten alle Tags. `area` steht allein an 33 Items, deshalb
galt nach wenigen Käufen fast der ganze Shop als passend. Klasse, Waffen,
Verzauberungen, Krit und Schilde zählen unverändert.

## 3. Neue Items

Zehn Items im Shop und drei freischaltbare Items. Alle verändern, wie ein Build spielt,
statt pauschal einen Wert zu erhöhen.

| Item | Seltenheit | Effekt | Max. | Preis | Gut für |
| --- | --- | --- | ---: | ---: | --- |
| Behandlungsstuhl | Rare | −15 % Bewegung. Je 4 % fehlende Bewegung +1 Speichel. | 1 | 13 | Tank, Gefolge |
| Zahnfee-Glitzer | Uncommon | Je 10 Glück +1 % Krit für Waffen, höchstens +15 %. | 1 | 9 | Economy wird kampffähig |
| Langsamer Bohrer | Rare | Waffen greifen höchstens alle 0,8 s an. +30 % Schaden. | 1 | 13 | Langsame, schwere Waffen |
| Betäubungsspritze | Uncommon | Im Stillstand +15 % Zahnflutsch und +2 Speichel, in Bewegung −5 % Zahnflutsch. | 2 | 9 | Stationäres Spiel |
| Lückenzahn | Rare | Je freie Wurzel +6 % Waffenschaden und +3 % Angriffstempo. | 1 | 12 | Wenige starke Waffen |
| Komplettgebiss | Rare | Je weitere Waffe derselben Schadensart +5 % Schaden für diese Waffen. | 2 | 12 | Reine Schnitt-/Licht-/Metall-Builds |
| Veneer-Glasur | Rare | +15 % Schaden, −5 Härte. | 2 | 12 | Glaskanone, Zahnflutsch |
| Würfelbecher | Uncommon | Der erste Reroll jedes Shops ist gratis. −1 Härte. | 1 | 8 | Economy |
| Trophäenzahn | Uncommon | Besiegte Eliten und Bosse: +3 Münzen. | 3 | 9 | Elitejagd |
| Wurzelbehandlung | Uncommon | Unter 50 % Leben +25 % Angriffstempo. −10 Leben. | 2 | 9 | Risiko |

Technik:

- Der Behandlungsstuhl und die Betäubungsspritze setzen in jedem Frame
  `PlayerStats.situational_regen` und `situational_dodge`. Diese Werte werden nicht
  gespeichert und verändern keinen Grundwert.
- Den Mindestabstand des Langsamen Bohrers erzwingt `WeaponInstance.attack_interval()`.
  Befehls- und Pflanzenstäbe sind davon ausgenommen.
- Der Gratis-Reroll des Würfelbechers steigert den bezahlten Rerollpreis nicht. Er wird
  mit dem Shop gespeichert.
- Lückenzahn, Komplettgebiss, Bossbezwinger und Kerbholzzahn wirken in
  `ItemInventory.modify_damage()`.

## 4. Freischaltbare Items

`ItemUnlocks` folgt dem Muster von `WeaponUnlocks`, nutzt dieselben Lebenszeit-Zähler und
gilt nur für Profile mit aktiven Freischaltungen. Gesperrte Items erscheinen nicht in Shop
oder Kapseln. Die Items haben keinen Nachteil, wirken aber nur unter einer Bedingung. So
wächst die Auswahl, ohne dass Denti dauerhaft stärker wird.

| Item | Bedingung | Effekt | Preis |
| --- | --- | --- | ---: |
| Pflaster | 3 Tode | Der erste Treffer jeder Welle macht nur halben Schaden. | 8 |
| Kerbholzzahn | 5.000 Kills | Alle 25 Kills +1 % Waffenschaden bis Wellenende, höchstens +15 %. | 12 |
| Bossbezwinger | 50 Eliten | +15 % Waffenschaden gegen Eliten und Bosse. | 13 |

Neue Freischaltungen landen mit dem Präfix `item:` in derselben Liste wie Waffen. Der
Hinweis im Lauf und die Rückblick-Karte zeigen sie als „Item freigeschaltet“. Das
Testmenü „Alles freischalten“ öffnet sie mit.

## Offen

- **Balance:** Alle Werte müssen noch in echten Läufen geprüft werden. Kandidaten sind
  der Langsame Bohrer mit sehr langsamen Waffen und Veneer-Glasur gemeinsam mit
  Zahnflutsch.
- **Nächste Ideen:** Umrechner für Schmelz → Nahschaden, Zahnflutsch → Fernschaden und
  Speichel → Schaden. Gefolge-Items (Putzroboter, Minzbusch). Klassen-Sieg-Items.
