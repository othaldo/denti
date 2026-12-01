# Items und Builds

Die Zahnklinik bietet **110 Items**: 17 Familien mit je vier Seltenheiten, 19 ergänzende Spezialitems, 14 [Synergie-Items](#synergie-items-gefolge-dash-reaktionen-ernte) und neun einmalige Mythics. Alle ursprünglichen 32 Items behalten ihre IDs, Effekte und Icons; 64 neue Items ergänzen den Pool. [Zahnflutsch](DODGE.md), [Giftpaket](POISON_PACKAGE.md).

**Common / Gewöhnlich**, **Uncommon / Ungewöhnlich**, **Rare / Selten** und **Legendary / Legendär** bieten verschiedene Kombinationen aus Bonus, Synergie und Nachteil. Seltenere Varianten sind eigene Items: Sie ersetzen vorhandene Exemplare nicht und fusionieren nicht. Das **Familienlimit liegt bei zwölf Exemplaren über alle vier Seltenheiten zusammen**. Frühe Käufe lassen damit Platz für spätere, seltenere Varianten. Spezialitems lassen sich in der Regel sechsmal stapeln. Goldsonde, Zahnfee-Pfand, Speichelkelch, Amalgamkern und Zuckerschock behalten wegen ihrer begrenzten Spezialeffekte zwei Exemplare; Göttliches Siegel und Mythics bleiben einmalig. Gespeicherte Builds behalten ihren Besitz.

**Mythic / Mythisch** ist eine neue, pink markierte Itemstufe. Jedes Mythic ist höchstens einmal pro Run erhältlich und gewährt genau einen positiven Statbonus ohne Nachteil oder zusätzlichen Proc. Die Stufe kann ab Welle 12 in Itemangeboten und Upgrade-Kapseln erscheinen: `min((Welle - 11) × 0,00035 × max(1 + Glück/100, 0), 0,01)`, vorher 0. Das sind auf Welle 20 ohne Glück 0,315 % je Itemwurf, maximal 1 %. Waffen und Level-ups bleiben auf Stufe I–IV. Ein erschöpfter seltener Pool fällt auf verfügbare niedrigere Stufen zurück; besessene Mythics werden nicht erneut angeboten.

Ein Kauf gewährt den Effekt sofort. Alle Preise unten sind **Basispreise vor der Welleninflation**. Shopangebote haben vier Plätze; „Merken“ bindet Angebot und Preis kostenlos über Rerolls und Wellen. Details: [Economy](ECONOMY_BALANCE.md). Itemangebote werden zu 28 % aus passenden Build-Tags gewählt, wenn solche Items in der gewürfelten Stufe vorhanden sind. Das ändert die Seltenheitschance nicht.

Bisskraft und Item-Prozentboni werden addiert; Folgeeffekte skalieren einen bereits berechneten Treffer nicht erneut. Proc-Abklingzeiten und Schutzobergrenzen bleiben bestehen; additive Schadenseffekte wachsen mit weiteren Kopien. Details: [Schaden und Verteidigung](DAMAGE_DEFENSE_BALANCE.md). Die Werte dieser Erweiterung sind ein Ausgangspunkt für Playtests, keine gemessene finale Balance.

Die [ursprünglichen Designnotizen](ITEM_RARITY_EXPANSION.md) erklären die Auswahl; ihre niedrigeren Limits sind durch diese Stapelregeln ersetzt. Die [Attributübersicht](ATTRIBUTES.md) definiert die einheitlichen Namen: Härte ist Rüstung, Schmelz sind maximale HP. Die Tabellen geben die Ressourcentexte wieder; im Spiel werden deren ältere Bezeichnungen zentral aufgelöst. [Alle 56 neuen Icons in Kartengröße](screenshots/item_families_icons_48px.png).

Verzauberungen verbinden diese Familien zusätzlich: Blutungsitems unterstützen auch verzauberte Waffen; Kettenitems erweitern Elektro auf bis zu drei Sprünge. Leitlack verstärkt Elektro gegen nasse Ziele, Nässeverzauberungen aktivieren Spülpfützen und Lebensraub kann Heilungsbuilds ergänzen. [Mechaniken, Grenzen und Zahlen](WEAPON_AFFIXES.md).

## Gift / Zielwechsel

Beide Items sind **einmal pro Run** kaufbar und funktionieren mit Good Old Molar.
Depotfüllung benötigt keine Giftverzauberung. Nervensonde benötigt Restgift
aus einer Verzauberung oder einem Depot.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Depotfüllung | Reale Waffentreffer legen ein Giftdepot für 6 s an. Budget: 125 % des Waffen-Grundtreffers je Wurzel, mindestens 18 vor Bisskraft; Waffenstufe und Nah-/Fernschaden zählen, Krits und Bossmultiplikatoren nicht. Bereits vorhandenes Restgift erhöht es um 35 %, höchstens bis zum doppelten Grundbudget. Maximal drei Ziele, 0,6 s gemeinsames Intervall, dasselbe Ziel erst nach 8 s. −3 % Putzeifer. | 7 |
| Uncommon | Nervensonde | Reale Waffentreffer auf vergiftete Ziele bremsen sie 1,4 s um 25 %, pro Ziel alle 3 s. Halbe Wirkung auf Eliten, Viertelwirkung auf Bosse; die stärkste Verlangsamung zählt. | 9 |

Ticks lösen keine Depots, erneute Kontrolle oder Heilung aus. Depots wirken nach
einem Rückzug weiter. Der [Giftzahn](relics.md) kann einen Teil bestehenden
Restgifts beim Wechsel früher wirken lassen; er erzeugt dabei kein neues Budget.

## Schmelz / HP

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Schmelzsplitter | +18 Leben, -2 % Bewegung. | 5 |
| Uncommon | Porzellanpolster | +24 Leben, +1 Regeneration, -2 % Zahnflutsch. | 9 |
| Rare | Keramikschale | +35 Leben, -4 % Bewegung. Bei erlittenem Schaden: 16 Basis-Splitterschaden im Umkreis. | 12 |
| Legendary | Herzkeramik | +45 Leben, -5 % Bewegung. Bei Schaden: 24 Splitterschaden im Umkreis. | 22 |

## Härte / Rüstung

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Metallkrone | +3 Härte, -8 % Bewegung. | 4 |
| Uncommon | Titankrone | +4 Härte, -3 % Zahnflutsch. | 9 |
| Rare | Panzerkeramik | +5 Härte, +12 Leben, -6 % Bewegung. | 14 |
| Legendary | Bollwerkkrone | +6 Härte, -5 % Zahnflutsch. Schildblock: 12 Splitterschaden im Umkreis. | 22 |

## Bisskraft / Bossjagd

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Bissschraube | +5 % Schaden, -5 Leben. | 5 |
| Uncommon | Titanstift | +8 % Schaden, +8 % gegen Bosse, -1 Regeneration. | 9 |
| Rare | Wurzelanker | +10 % Schaden, +16 % gegen Bosse, -4 % Bewegung. | 14 |
| Legendary | Implantat | +12 % Schaden, -6 % Angriffstempo. +25 % gegen Bosse. | 20 |

## Putzeifer / Spritzer

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Mundspülung | +12 % Angriffstempo, -1 Nahschaden. Fern-Projektile: 35 % Spritzschaden. | 4 |
| Uncommon | Druckspülung | +14 % Angriffstempo, -8 Leben. Fern-Projektile: 28 % Spritzschaden. | 9 |
| Rare | Turbospülung | +18 % Angriffstempo, -2 Nahschaden. Fern-Projektile: 32 % Spritzschaden. | 14 |
| Legendary | Orkanspülung | +22 % Angriffstempo, -3 Nahschaden. Fern-Projektile: 40 % Spritzschaden. | 22 |

## Glanz / Krit

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Glanzpuder | +4 % Krit, -5 Leben. Krits: Blitz mit 15 % Trefferschaden. | 5 |
| Uncommon | Polierpaste | +8 % Krit, -1 Härte. Krits: Flächenblitz mit 35 % Trefferschaden. | 6 |
| Rare | Diamantpaste | +10 % Krit, -1 Regeneration. Krits: Blitz mit 45 % Trefferschaden. | 14 |
| Legendary | Sternpolitur | +12 % Krit, -2 Härte. Krits: Blitz mit 55 % Trefferschaden. | 22 |

## Speichel / Regeneration

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Speicheltropfen | +1 Regeneration, -2 % Krit. Alle 8 normalen Kills: +2 Leben. | 5 |
| Uncommon | Speichelquelle | +2 Regeneration, -3 % Bewegung. Alle 8 Kills +5 Leben. | 6 |
| Rare | Speichelbrunnen | +4 Regeneration, -10 Leben. Alle 8 normalen Kills: +4 Leben. | 14 |
| Legendary | Speicheloase | +6 Regeneration, -3 % Krit. Alle 8 normalen Kills: +6 Leben. | 22 |

## Bewegung / Beutemagnet

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Minz-Essenz | +5 % Bewegung, +10 Wurzelkraft, -1 Härte. +55 Beutereichweite. | 4 |
| Uncommon | Minzsohlen | +7 % Bewegung, -1 Härte. +65 Beutereichweite. | 9 |
| Rare | Mentholwirbel | +9 % Bewegung, -12 Leben. +80 Beutereichweite. | 14 |
| Legendary | Minzkomet | +12 % Bewegung, -3 Härte. +100 Beutereichweite. | 22 |

## Zahnglück / XP

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Milchzahn-Talisman | +8 Glück, -3 Leben. +4 % gesammelte XP. | 5 |
| Uncommon | Glücks-Molar | +20 Glück, +3 % Krit. +10 % gesammelte XP. | 8 |
| Rare | Kleeblattkrone | +28 Glück, -2 Härte. +14 % gesammelte XP. | 14 |
| Legendary | Schicksalsmolar | +36 Glück, -3 % Krit. +18 % gesammelte XP. | 22 |

## Schnitt / Blutung

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Zahnseide-Spule | +2 Nahschaden. Schnitt- und Verzauberungsblutung verursacht +3 Schaden/s. | 5 |
| Uncommon | Rasierseide | +3 Nahschaden, -2 Fernschaden. Schnitt- und Verzauberungsblutung: +4 Schaden/s. | 9 |
| Rare | Rubinseide | +4 Nahschaden, -3 Fernschaden. Schnitt- und Verzauberungsblutung: +5 Schaden/s. | 14 |
| Legendary | Henkerseide | +6 Nahschaden, -15 Leben. Schnitt- und Verzauberungsblutung: +7 Schaden/s. | 22 |

## Wasser / Licht / Ketten

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Funkenclip | Wasser/Licht springt mit 35 % Trefferschaden auf ein nahes Ziel. -1 Nahschaden. | 5 |
| Uncommon | Funkensonde | Wasser- und Lichttreffer springen mit 40 % Schaden über. | 8 |
| Rare | Gewittersonde | +2 Fernschaden, -2 Nahschaden. Wasser/Licht springt mit 75 % Schaden über. | 14 |
| Legendary | Blitzableiter | +3 Fernschaden, -3 Nahschaden. Wasser/Licht springt mit 60 % Schaden über. | 22 |

## Schilde / Schutz

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Fluoridgel | +15 Leben und Heilung. Zu Wellenbeginn +1 Schild. | 7 |
| Uncommon | Fluoridmantel | +28 Leben, -3 % Bewegung. Wellenbeginn: +1 Schild. | 9 |
| Rare | Fluoridpanzer | +30 Leben, -3 % Zahnflutsch. Wellenbeginn: +2 Schilde (gesamt max. 5). | 14 |
| Legendary | Fluoridbastion | +35 Leben, -5 % Bewegung. Wellenbeginn: +2 Schilde (gesamt max. 5). | 22 |

## Münzen / Economy

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Kupferfüllung | +3 Glück, -5 Leben. +5 % Münzen beim Sammeln. | 5 |
| Uncommon | Silberfüllung | +1 Härte, -3 % Bewegung. +10 % Münzen beim Sammeln. | 9 |
| Rare | Goldfüllung | +5 % Schaden, +1 Rüstung. +15 % Münzen beim Sammeln. | 12 |
| Legendary | Platinfüllung | +12 Glück, -12 Leben. +22 % Münzen beim Sammeln. | 22 |

## Projektile / Rücklauf

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Rückholfeder | +1 Fernschaden, -1 Nahschaden. Direkte Projektile kehren mit 30 % Schaden zurück. | 5 |
| Uncommon | Rücklaufspindel | +2 Fernschaden, -2 Nahschaden. Direkte Projektile kehren mit 50 % Schaden zurück. | 9 |
| Rare | Rücklaufbohrer | Direkte Projektile kehren mit 35 % Schaden zurück. -3 Nahschaden. | 13 |
| Legendary | Bumerangbohrer | +3 Fernschaden, -3 Nahschaden. Direkte Projektile kehren mit 50 % Schaden zurück. | 22 |

## Fläche / Zahnblitz

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Blitzampulle | +2 % Krit, -1 Regeneration. Alle 10 normalen Kills: Zahnblitz mit 20 Basisschaden. | 5 |
| Uncommon | Zahnblitzflasche | +3 % Krit, -3 % Bewegung. Alle 10 normalen Kills: Zahnblitz mit 18 Basisschaden. | 9 |
| Rare | Heiliges Elixier | Alle 10 Kills: ein Zahnblitz mit 25 Flächenschaden. | 14 |
| Legendary | Heilige Nova | +5 % Krit, -15 Leben. Alle 10 normalen Kills: Zahnblitz mit 36 Basisschaden. | 22 |

## Zucker / Bewegungsschaden

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Zuckerwürfel | Während du dich bewegst: +12 % Waffenschaden. -6 Leben. | 5 |
| Uncommon | Kariesbonbon | Während du dich bewegst: +22 % Waffenschaden. +15 Wurzelkraft, -1 Härte, -1 Regeneration. | 9 |
| Rare | Verbotener Lolli | Während du dich bewegst: +32 % Waffenschaden. -15 Leben, -2 Härte. | 13 |
| Legendary | Sündenlolli | Während du dich bewegst: +28 % Waffenschaden. -20 Leben, -3 Härte. | 22 |

## XP / Heilung

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Feenquittung | Jeder gesammelte XP-Punkt heilt 0,10 Leben. -4 Glück. | 5 |
| Uncommon | Zahnfee-Pakt | XP heilt 0,25 Leben je Punkt. -8 maximales Leben. | 9 |
| Rare | Feenvertrag | Jeder gesammelte XP-Punkt heilt 0,35 Leben. -2 Härte. | 14 |
| Legendary | Feenbund | Jeder gesammelte XP-Punkt heilt 0,45 Leben. -15 Leben, -8 Glück. | 22 |

## Zahnflutsch / Ausweichen

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Gleitwachs | +6 % Zahnflutsch, -1 Härte. | 5 |
| Uncommon | Seidenwurzel | +7 % Zahnflutsch, +3 % Bewegung, -8 Schmelz (HP). | 9 |
| Rare | Flutschspülung | +10 % Zahnflutsch, -1 Speichel. Ausweichen heilt 1 HP je Exemplar (max. 4; 1,5 s gemeinsame Abklingzeit). Kann Überheilung erzeugen. | 15 |
| Legendary | Lotusschmelz | +13 % Zahnflutsch, -2 Härte. Jedes 3. Ausweichen gewährt 1 Schildladung (max. 5; 8 s gemeinsame Abklingzeit). Ausweichen während der Abklingzeit zählt nicht; weitere Exemplare erhöhen nur Zahnflutsch. | 24 |

## Spezialitems

Diese 16 bisherigen Items ergänzen die Familien mit eigenen Regeln. Ihre Stapellimits gelten je Item.

| Item | Seltenheit | Effekt | Max. | Basispreis |
| --- | --- | --- | ---: | ---: |
| Karies-Kopfgeld | Common | Alle 12 Kills +1 Münze. | 6 | 6 |
| Ansteckende Zahnseide | Uncommon | Besiegte blutende Gegner übertragen Blutung auf ein nahes Ziel. -2 Fernschaden. | 6 | 8 |
| Blutungsuhr | Uncommon | Blutung hält +1 s und stapelt einmal mehr. -3 Fernschaden. | 6 | 9 |
| Goldextraktor | Uncommon | +1 Münze bei Drops mit mindestens 2 Basis-Münzen (Zucker und Eliten). -3 % Bewegung. | 6 | 10 |
| Goldsonde | Uncommon | 20 % Chance auf doppelten Münz-Drop. +1 Prozentpunkt je 10 Glück (max. +10). -8 Leben. | 2 | 10 |
| Leitlack | Uncommon | Nasse Gegner: +35 % Wasser-, Licht- und Elektro-Verzauberungsschaden, längere Nassdauer und größere Kettenreichweite. -3 % Bewegung. | 6 | 9 |
| Speichelkelch | Uncommon | 50 % Überheilung ansparen (gesamt max. 100 %): je 20 Punkte +1 Schild (max. 5). -12 Leben. | 2 | 10 |
| Splitterkrone | Uncommon | Schildblock: 18 Splitterschaden im Umkreis. -3 % Bewegung. | 6 | 10 |
| Spülventil | Uncommon | Wasser- und Nässeverzauberungstreffer erzeugen für 2 s eine Pfütze: macht Gegner nass und verursacht 12 Schaden alle 0,5 s. -3 % Bewegung. | 6 | 9 |
| Zahnfee-Pfand | Uncommon | +10 Glück, jede Upgrade-Kapsel bringt +2 Münzen. -10 Leben. | 2 | 9 |
| Zinszahn | Uncommon | Wellenende: 8 % Zins auf Erspartes, höchstens 6 Münzen pro Exemplar. -8 Leben. | 6 | 9 |
| Amalgamkern | Rare | Je Härte +2,5 % Waffenschaden (gesamt max. 60 %). -5 % Bewegung. | 2 | 13 |
| Glanzprisma | Rare | Krits: Strahl zu einem nahen Ziel mit 30 % Trefferschaden, bei Licht 45 %. -1 Härte. | 6 | 13 |
| Skalpellwachs | Rare | +35 % Schaden gegen blutende Gegner. | 6 | 12 |
| Zuckerschock | Rare | Alle 12 Kills: 4 s +30 % Angriffstempo (max. +50 %), dann 3 s -25 %. -10 Leben. | 2 | 13 |
| Göttliches Siegel | Legendary | Zu Wellenbeginn +2 Schilde. | 1 | 22 |

## Synergie-Items: Gefolge, Dash, Reaktionen, Ernte

Diese 14 Items verbinden die neueren Mechaniken: Gefolge (Kräuterzahn-Pflanzen,
Nekrodent-Zähne), platzierte Felder, den Dash, Element-Reaktionen und die neue Beute
**Minzblatt** (heilt beim Einsammeln). [Bauplan und Regeln](ITEM_SYNERGY_EXPANSION.md).

Klassen-Items erscheinen in Shop und Truhen nur, wenn sie zum Run passen
(`ShopOfferData.class_ids`, `enabling_item_ids`):

- **Dünger, Kompost, Wurzelnetz:** Nekrodent und Kräuterzahn, sonst erst mit Taschenbeet.
- **Blumentopf:** Assassine, Frostwächter, Spültechniker und Kräuterzahn, sonst erst mit
  Spülventil (Pfützen).

| Item | Seltenheit | Effekt | Max. | Basispreis |
| --- | --- | --- | ---: | ---: |
| Blumentopf | Uncommon | Platzierte Pflanzen, Eiswände, Giftfelder, Spülspur und Pfützen halten 15 % länger. −3 % Bewegung. | 6 | 9 |
| Dünger | Uncommon | Gefolge (Pflanzen, untote Zähne) verursacht 12 % mehr Schaden und hält 25 % mehr aus. | 6 | 9 |
| Wurzelnetz | Legendary | Jedes Gefolgsmitglied in deiner Nähe gibt 3 % Waffenschaden, höchstens 30 %. | 1 | 22 |
| Taschenbeet | Rare | Alle 10 Kills wächst kurz ein wilder Salbeitrieb bei dir, der mit deinem Fernschaden schießt. Jede weitere Kopie: zwei Kills weniger (mindestens 4). | 4 | 13 |
| Zahnseidenfalle | Uncommon | Jeder Dash legt eine Falle, die beim ersten Gegner in der Nähe explodiert. | 6 | 9 |
| Sprungfeder | Rare | +1 Dash-Ladung. −10 Schmelz. | 2 | 12 |
| Nachhall-Krone | Rare | Am Ende eines Dashes greifen alle Waffen sofort an, höchstens alle 4 s. | 1 | 13 |
| Rutschwachs | Uncommon | Kurz nach einem Dash verursachen Waffen 30 % mehr Schaden. | 3 | 8 |
| Katalysator | Rare | Element-Reaktionen (Frost, Dampf, Giftstichflamme) verursachen 80 % mehr Schaden. | 3 | 13 |
| Thermoskanne | Rare | Feuer auf einem gekühlten Gegner löst einen Thermoschock aus, der Gegner in der Nähe sofort trifft. | 3 | 12 |
| Gewitterwolke | Uncommon | Elektro-Treffer machen Gegner kurz nass. | 3 | 9 |
| Minzbeet | Uncommon | Eliten und jeder 25. Kill lassen ein Minzblatt fallen, das heilt. Jede weitere Kopie: fünf Kills weniger (mindestens 10). | 4 | 9 |
| Scharfe Zahnpasta | Rare | Eingesammelte Minzblätter explodieren um dich; der Schaden wächst mit deinem Schmelz. | 3 | 13 |
| Kompost | Uncommon | Verwelkte Pflanzen, gefallene Zähne und wilde Triebe lassen manchmal ein Minzblatt fallen (15 % je Kopie). | 3 | 8 |

Die 14 gemalten Shop-Icons liegen in einem [eigenen Atlas](../assets/items/item_icons_synergy.png).
Das [Minzblatt](../assets/loot/mint_leaf.png) erscheint als grünes Blatt in der Arena.

## Build-Items

Diese Items verändern, wie ein Build spielt, statt pauschal einen Wert zu erhöhen.
Pflaster, Kerbholzzahn und Bossbezwinger werden über Lebenszeit-Zähler freigeschaltet
und haben keinen Nachteil. [Bauplan und Regeln](ITEM_BUILD_EXPANSION.md).

| Item | Seltenheit | Effekt | Max. | Basispreis |
| --- | --- | --- | ---: | ---: |
| Behandlungsstuhl | Rare | −15 % Bewegung. Je 4 % fehlende Bewegung +1 Speichel. | 1 | 13 |
| Zahnfee-Glitzer | Uncommon | Je 10 Glück +1 % Krit für Waffen, höchstens +15 %. | 1 | 9 |
| Langsamer Bohrer | Rare | Waffen greifen höchstens alle 0,8 s an. +30 % Schaden. | 1 | 13 |
| Betäubungsspritze | Uncommon | Im Stillstand: +15 % Zahnflutsch und +2 Speichel. In Bewegung: −5 % Zahnflutsch. | 2 | 9 |
| Lückenzahn | Rare | Je freie Wurzel: +6 % Waffenschaden und +3 % Angriffstempo. | 1 | 12 |
| Komplettgebiss | Rare | Je weitere Waffe derselben Schadensart: +5 % Schaden für diese Waffen. | 2 | 12 |
| Veneer-Glasur | Rare | +15 % Schaden, −5 Härte. | 2 | 12 |
| Würfelbecher | Uncommon | Der erste Reroll jedes Shops ist gratis. −1 Härte. | 1 | 8 |
| Trophäenzahn | Uncommon | Besiegte Eliten und Bosse: +3 Münzen. | 3 | 9 |
| Wurzelbehandlung | Uncommon | Unter 50 % Leben: +25 % Angriffstempo. −10 Leben. | 2 | 9 |
| Pflaster | Uncommon | Freischaltung: 3 Tode. Der erste Treffer jeder Welle macht nur halben Schaden. | 1 | 8 |
| Kerbholzzahn | Rare | Freischaltung: 5.000 Kills. Alle 25 Kills: +1 % Waffenschaden bis Wellenende, höchstens +15 %. | 1 | 12 |
| Bossbezwinger | Rare | Freischaltung: 50 Eliten. +15 % Waffenschaden gegen Eliten und Bosse. | 1 | 13 |

## Mythics

Je Item einmal pro Run. Keine negativen Stats, keine zusätzlichen Nebeneffekte.

| Item | Reiner Bonus | Basispreis |
| --- | --- | ---: |
| Biss der Zahnheit | +20 % Schaden. | 38 |
| Ewiger Putzeifer | +30 % Angriffstempo. | 38 |
| Herz des Urmolars | +60 Leben. | 38 |
| Makelloser Glanz | +18 % Krit. | 38 |
| Quelle des Lebens | +8 Regeneration. | 38 |
| Schritte der Zahnfee | +18 % Bewegung. | 38 |
| Unfassbare Wurzel | +15 % Zahnflutsch. | 38 |
| Unvergänglicher Schmelz | +8 Härte. | 38 |
| Zahnfee-Stern | +50 Glück. | 38 |

## Effekte und Beispielbuilds

Ketten-, Spritz-, Krit-Burst-, Krit-Strahl-, Rückflug-, Nass- und Bewegungsschaden stapeln additiv ohne den bisherigen frühen Schadensdeckel. Zusätzliche Kopien erzeugen keine zusätzlichen Effektketten; gemeinsame Cooldowns und Pfützenanzahl bleiben bestehen. Schilde bleiben auf fünf, Doppel-Münz-Chance auf 50 % und Ausweichen auf 60 % begrenzt. Nachteile jeder Kopie stapeln ebenfalls.

Beim Besitz eines Amalgamkerns zeigt die Zahnklinik dessen aktuellen Waffenschadensbonus als Icon-Wert neben den Stats. Hover/Klick und die Details des besessenen Items erklären `max(Härte, 0) × 2,5 % × Exemplare`, begrenzt auf +60 %. Dieser Beitrag addiert sich zur Bisskraft und ist bereits im angezeigten Waffenschaden enthalten.

Peitsche und Kratzer verursachen auch ohne Items Blutung; der Wasserflosser macht Ziele auch ohne Leitlack nass. Blutung stapelt sich normalerweise auf Gegnern bis zu dreimal und läuft nach 2,5 Sekunden ohne erneuten Schnitt aus; die Blutungsuhr erhöht Dauer und Stapelgrenze. Wet läuft nach 2,5 Sekunden ab, mit Leitlack nach 3 Sekunden. Schilde fangen jeweils einen Treffer ab und sind insgesamt auf fünf Ladungen begrenzt. Kettenblitze, Blutungsübertragung, Spritzer, kritische Blitze, Lichtstrahlen und Keramiksplitter haben kurze interne Abklingzeiten, damit dichte Gegnergruppen das Spiel nicht mit Effekten überfluten. Laufende Effekte, Schildladungen, Stapel und Fortschritte zu Kill-Boni werden mit dem Spielstand gespeichert. Upgrade-Kapseln werden beim Einsammeln zu Verzauberungspunkten; das Zahnfee-Pfand zahlt pro eingesammelter Kapsel sofort Münzen aus, Bonuskapseln der Runenpolitur ausgenommen.

Nass senkt auch ohne Items das Lauftempo: normale Gegner -20 %, Eliten -10 %, Bosse -5 %. Mehrere Nassquellen frischen nur die Dauer auf; der Slow stapelt sich nicht. Angekündigte Anstürme behalten ihre Geschwindigkeit. [Nassregeln und Tests](WET_STATUS.md).

Beispiel-Builds:

- **Schnittpraxis:** Zahnseide-Peitsche oder Plaque-Schaber, Zahnseide-Spule, Skalpellwachs, Ansteckende Zahnseide und Blutungsuhr. Blutende Ziele fördern Flächendruck beim Kill.
- **Wasserwerk:** Wasserflosser oder Mundduschen-Turbine mit Funkensonde, Leitlack und Spülventil. Nass verlangsamt, Pfützen halten Ziele nass und Ketten erreichen weitere Gegner. Der Mundspülungs-Mörser verursacht Minzschaden und löst die Wasser-/Licht-Effekte nicht aus.
- **Unzerstörbarer Molar:** Metallkrone, Fluoridgel, Göttliches Siegel, Amalgamkern, Keramikschale und Splitterkrone. Geblockte Treffer geben Flächendruck zurück.
- **Zahnfee-Ökonomie:** Glücks-Molar, Goldsonde, Goldextraktor, Goldfüllung, Karies-Kopfgeld, Zahnfee-Pfand und Zinszahn. Wertvolle Drops, Upgrade-Kapseln und gesparte Münzen zahlen sich aus, aber Denti wird langsamer, schwächer und fragiler. Goldfüllung wirkt beim Einsammeln auf den bereits erhöhten Dropwert.
- **Zuckerrausch:** Verbotener Lolli, Zuckerschock und Heil- oder Schilditems. Tempo nach Killserien kostet Leben und führt anschließend ins Zuckertief.

## Runenpolitur

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Uncommon | Runenpolitur | Jede fünfte seit dem Erwerb gesammelte Upgrade-Kapsel gibt eine Bonuskapsel. Goldene Kapseln zählen mit, Boni nicht. Einmal kaufbar; Fortschritt bleibt beim Fortsetzen erhalten. | 12 |
