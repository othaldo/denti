# Items und Builds

Die Zahnklinik bietet **130 Items**: 17 Familien mit je vier Seltenheiten, ergänzende Spezialitems, [Synergie-Items](#synergie-items-gefolge-dash-reaktionen-ernte), [Build-Items](#build-items), sieben [Economy-Items mit Honorar](#honorar-und-shop-economy) und neun einmalige Mythics. Alle ursprünglichen 32 Items behalten ihre IDs, Effekte und Icons; 64 neue Items ergänzen den Pool. [Zahnflutsch](DODGE.md), [Giftpaket](POISON_PACKAGE.md).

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
| Common | Depotfüllung | Reale Waffentreffer legen ein Giftdepot für 6 s an. Budget: 125 % des Waffen-Grundtreffers je Wurzel, mindestens 18 vor Bisskraft; Waffenstufe und Nah-/Fernschaden zählen, Krits und Bossmultiplikatoren nicht. Bereits vorhandenes Restgift erhöht es um 35 %, höchstens bis zum doppelten Grundbudget. Maximal drei Ziele, 0,6 s gemeinsames Intervall, dasselbe Ziel erst nach 8 s. −3 % Putzeifer. | 14 |
| Uncommon | Nervensonde | Reale Waffentreffer auf vergiftete Ziele bremsen sie 1,4 s um 25 %, pro Ziel alle 3 s. Halbe Wirkung auf Eliten, Viertelwirkung auf Bosse; die stärkste Verlangsamung zählt. | 20 |

Ticks lösen keine Depots, erneute Kontrolle oder Heilung aus. Depots wirken nach
einem Rückzug weiter. Der [Giftzahn](relics.md) kann einen Teil bestehenden
Restgifts beim Wechsel früher wirken lassen; er erzeugt dabei kein neues Budget.

## Schmelz / HP

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Schmelzsplitter | +18 Leben, -2 % Bewegung. | 10 |
| Uncommon | Porzellanpolster | +24 Leben, +1 Regeneration, -2 % Zahnflutsch. | 20 |
| Rare | Keramikschale | +35 Leben, -4 % Bewegung. Bei erlittenem Schaden: 16 Basis-Splitterschaden im Umkreis. | 28 |
| Legendary | Herzkeramik | +45 Leben, -5 % Bewegung. Bei Schaden: 24 Splitterschaden im Umkreis. | 50 |

## Härte / Rüstung

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Metallkrone | +3 Härte, -8 % Bewegung. | 8 |
| Uncommon | Titankrone | +4 Härte, -3 % Zahnflutsch. | 20 |
| Rare | Panzerkeramik | +5 Härte, +12 Leben, -6 % Bewegung. | 32 |
| Legendary | Bollwerkkrone | +6 Härte, -5 % Zahnflutsch. Schildblock: 12 Splitterschaden im Umkreis. | 50 |

## Bisskraft / Bossjagd

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Bissschraube | +5 % Schaden, -5 Leben. | 10 |
| Uncommon | Titanstift | +8 % Schaden, +8 % gegen Bosse, -1 Regeneration. | 20 |
| Rare | Wurzelanker | +10 % Schaden, +16 % gegen Bosse, -4 % Bewegung. | 32 |
| Legendary | Implantat | +12 % Schaden, -6 % Angriffstempo. +25 % gegen Bosse. | 45 |

## Putzeifer / Spritzer

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Mundspülung | +12 % Angriffstempo, -1 Nahschaden. Fern-Projektile: 35 % Spritzschaden. | 8 |
| Uncommon | Druckspülung | +14 % Angriffstempo, -8 Leben. Fern-Projektile: 28 % Spritzschaden. | 20 |
| Rare | Turbospülung | +18 % Angriffstempo, -2 Nahschaden. Fern-Projektile: 32 % Spritzschaden. | 32 |
| Legendary | Orkanspülung | +22 % Angriffstempo, -3 Nahschaden. Fern-Projektile: 40 % Spritzschaden. | 50 |

## Glanz / Krit

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Glanzpuder | +4 % Krit, -5 Leben. Krits: Blitz mit 15 % Trefferschaden. | 10 |
| Uncommon | Polierpaste | +8 % Krit, -1 Härte. Krits: Flächenblitz mit 35 % Trefferschaden. | 13 |
| Rare | Diamantpaste | +10 % Krit, -1 Regeneration. Krits: Blitz mit 45 % Trefferschaden. | 32 |
| Legendary | Sternpolitur | +12 % Krit, -2 Härte. Krits: Blitz mit 55 % Trefferschaden. | 50 |

## Speichel / Regeneration

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Speicheltropfen | +1 Regeneration, -2 % Krit. Alle 8 normalen Kills: +2 Leben. | 10 |
| Uncommon | Speichelquelle | +2 Regeneration, -3 % Bewegung. Alle 8 Kills +5 Leben. | 13 |
| Rare | Speichelbrunnen | +4 Regeneration, -10 Leben. Alle 8 normalen Kills: +4 Leben. | 32 |
| Legendary | Speicheloase | +6 Regeneration, -3 % Krit. Alle 8 normalen Kills: +6 Leben. | 50 |

## Bewegung / Beutemagnet

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Minz-Essenz | +5 % Bewegung, +10 Wurzelkraft, -1 Härte. +55 Beutereichweite. | 8 |
| Uncommon | Minzsohlen | +7 % Bewegung, -1 Härte. +65 Beutereichweite. | 20 |
| Rare | Mentholwirbel | +9 % Bewegung, -12 Leben. +80 Beutereichweite. | 32 |
| Legendary | Minzkomet | +12 % Bewegung, -3 Härte. +100 Beutereichweite. | 50 |

## Zahnglück / XP

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Milchzahn-Talisman | +8 Glück, -3 Leben. +4 % gesammelte XP. | 10 |
| Uncommon | Glücks-Molar | +20 Glück, +3 % Krit. +10 % gesammelte XP. | 18 |
| Rare | Kleeblattkrone | +28 Glück, -2 Härte. +14 % gesammelte XP. | 32 |
| Legendary | Schicksalsmolar | +36 Glück, -3 % Krit. +18 % gesammelte XP. | 50 |

## Schnitt / Blutung

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Zahnseide-Spule | +2 Nahschaden. Schnitt- und Verzauberungsblutung verursacht +3 Schaden/s. | 10 |
| Uncommon | Rasierseide | +3 Nahschaden, -2 Fernschaden. Schnitt- und Verzauberungsblutung: +4 Schaden/s. | 20 |
| Rare | Rubinseide | +4 Nahschaden, -3 Fernschaden. Schnitt- und Verzauberungsblutung: +5 Schaden/s. | 32 |
| Legendary | Henkerseide | +6 Nahschaden, -15 Leben. Schnitt- und Verzauberungsblutung: +7 Schaden/s. | 50 |

## Wasser / Licht / Ketten

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Funkenclip | Wasser/Licht springt mit 35 % Trefferschaden auf ein nahes Ziel. -1 Nahschaden. | 10 |
| Uncommon | Funkensonde | Wasser- und Lichttreffer springen mit 40 % Schaden über. | 18 |
| Rare | Gewittersonde | +2 Fernschaden, -2 Nahschaden. Wasser/Licht springt mit 75 % Schaden über. | 32 |
| Legendary | Blitzableiter | +3 Fernschaden, -3 Nahschaden. Wasser/Licht springt mit 60 % Schaden über. | 50 |

## Schilde / Schutz

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Fluoridgel | +15 Leben. Zu Wellenbeginn +1 Schild. | 14 |
| Uncommon | Fluoridmantel | +28 Leben, -3 % Bewegung. Wellenbeginn: +1 Schild. | 20 |
| Rare | Fluoridpanzer | +30 Leben, -3 % Zahnflutsch. Wellenbeginn: +2 Schilde (gesamt max. 5). | 32 |
| Legendary | Fluoridbastion | +35 Leben, -5 % Bewegung. Wellenbeginn: +2 Schilde (gesamt max. 5). | 50 |

## Münzen / Economy

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Kupferfüllung | +3 Glück, -5 Leben. +5 % Münzen beim Sammeln. | 10 |
| Uncommon | Silberfüllung | +1 Härte, -3 % Bewegung. +10 % Münzen beim Sammeln. | 20 |
| Rare | Goldfüllung | +5 % Schaden, +1 Rüstung. +15 % Münzen beim Sammeln. | 28 |
| Legendary | Platinfüllung | +12 Glück, -12 Leben. +22 % Münzen beim Sammeln. | 50 |

## Projektile / Rücklauf

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Rückholfeder | +1 Fernschaden, -1 Nahschaden. Direkte Projektile kehren mit 30 % Schaden zurück. | 10 |
| Uncommon | Rücklaufspindel | +2 Fernschaden, -2 Nahschaden. Direkte Projektile kehren mit 50 % Schaden zurück. | 20 |
| Rare | Rücklaufbohrer | Direkte Projektile kehren mit 35 % Schaden zurück. -3 Nahschaden. | 30 |
| Legendary | Bumerangbohrer | +3 Fernschaden, -3 Nahschaden. Direkte Projektile kehren mit 50 % Schaden zurück. | 50 |

## Fläche / Zahnblitz

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Blitzampulle | +2 % Krit, -1 Regeneration. Alle 10 normalen Kills: Zahnblitz mit 20 Basisschaden. | 10 |
| Uncommon | Zahnblitzflasche | +3 % Krit, -3 % Bewegung. Alle 10 normalen Kills: Zahnblitz mit 18 Basisschaden. | 20 |
| Rare | Heiliges Elixier | Alle 10 Kills: ein Zahnblitz mit 25 Flächenschaden. | 32 |
| Legendary | Heilige Nova | +5 % Krit, -15 Leben. Alle 10 normalen Kills: Zahnblitz mit 36 Basisschaden. | 50 |

## Zucker / Bewegungsschaden

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Zuckerwürfel | Während du dich bewegst: +12 % Waffenschaden. -6 Leben. | 10 |
| Uncommon | Kariesbonbon | Während du dich bewegst: +22 % Waffenschaden. +15 Wurzelkraft, -1 Härte, -1 Regeneration. | 20 |
| Rare | Verbotener Lolli | Während du dich bewegst: +32 % Waffenschaden. -15 Leben, -2 Härte. | 30 |
| Legendary | Sündenlolli | Während du dich bewegst: +28 % Waffenschaden. -20 Leben, -3 Härte. | 50 |

## XP / Heilung

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Feenquittung | Jeder gesammelte XP-Punkt heilt 0,10 Leben. -4 Glück. | 10 |
| Uncommon | Zahnfee-Pakt | XP heilt 0,25 Leben je Punkt. -8 maximales Leben. | 20 |
| Rare | Feenvertrag | Jeder gesammelte XP-Punkt heilt 0,35 Leben. -2 Härte. | 32 |
| Legendary | Feenbund | Jeder gesammelte XP-Punkt heilt 0,45 Leben. -15 Leben, -8 Glück. | 50 |

## Zahnflutsch / Ausweichen

Gemeinsames Familienlimit: **12**.

| Seltenheit | Item | Vollständiger Effekt | Basispreis |
| --- | --- | --- | ---: |
| Common | Gleitwachs | +6 % Zahnflutsch, -1 Härte. | 10 |
| Uncommon | Seidenwurzel | +7 % Zahnflutsch, +3 % Bewegung, -8 Schmelz (HP). | 20 |
| Rare | Flutschspülung | +10 % Zahnflutsch, -1 Speichel. Ausweichen heilt 1 HP je Exemplar (max. 4; 1,5 s gemeinsame Abklingzeit). Kann Überheilung erzeugen. | 34 |
| Legendary | Lotusschmelz | +13 % Zahnflutsch, -2 Härte. Jedes 3. Ausweichen gewährt 1 Schildladung (max. 5; 8 s gemeinsame Abklingzeit). Ausweichen während der Abklingzeit zählt nicht; weitere Exemplare erhöhen nur Zahnflutsch. | 54 |

## Spezialitems

Diese 16 bisherigen Items ergänzen die Familien mit eigenen Regeln. Ihre Stapellimits gelten je Item.

| Item | Seltenheit | Effekt | Max. | Basispreis |
| --- | --- | --- | ---: | ---: |
| Karies-Kopfgeld | Common | Alle 12 Kills +1 Münze. | 6 | 12 |
| Ansteckende Zahnseide | Uncommon | Besiegte blutende Gegner übertragen Blutung auf ein nahes Ziel. -2 Fernschaden. | 6 | 18 |
| Blutungsuhr | Uncommon | Blutung hält +1 s und stapelt einmal mehr. -3 Fernschaden. | 6 | 20 |
| Goldextraktor | Uncommon | +1 Münze bei Drops mit mindestens 2 Basis-Münzen (Zucker und Eliten). -3 % Bewegung. | 6 | 22 |
| Goldsonde | Uncommon | 20 % Chance auf doppelten Münz-Drop. +1 Prozentpunkt je 10 Glück (max. +10). -8 Leben. | 2 | 22 |
| Leitlack | Uncommon | Nasse Gegner: +35 % Wasser-, Licht- und Elektro-Verzauberungsschaden, längere Nassdauer und größere Kettenreichweite. -3 % Bewegung. | 6 | 20 |
| Speichelkelch | Uncommon | 50 % Überheilung ansparen (gesamt max. 100 %): je 20 Punkte +1 Schild (max. 5). -12 Leben. | 2 | 22 |
| Splitterkrone | Uncommon | Schildblock: 18 Splitterschaden im Umkreis. -3 % Bewegung. | 6 | 22 |
| Spülventil | Uncommon | Wasser- und Nässeverzauberungstreffer erzeugen für 2 s eine Pfütze: macht Gegner nass und verursacht 12 Schaden alle 0,5 s. -3 % Bewegung. | 6 | 20 |
| Zahnfee-Pfand | Uncommon | +10 Glück, jede Upgrade-Kapsel bringt +2 Münzen. -10 Leben. | 2 | 20 |
| Zinszahn | Uncommon | Wellenende: 8 % Zins auf Erspartes, höchstens 6 Münzen pro Exemplar. -8 Leben. | 6 | 20 |
| Amalgamkern | Rare | Je Härte +2,5 % Waffenschaden (gesamt max. 60 %). -5 % Bewegung. | 2 | 30 |
| Glanzprisma | Rare | Krits: Strahl zu einem nahen Ziel mit 30 % Trefferschaden, bei Licht 45 %. -1 Härte. | 6 | 30 |
| Skalpellwachs | Rare | +35 % Schaden gegen blutende Gegner. | 6 | 28 |
| Zuckerschock | Rare | Alle 12 Kills: 4 s +30 % Angriffstempo (max. +50 %), dann 3 s -25 %. -10 Leben. | 2 | 30 |
| Göttliches Siegel | Legendary | Zu Wellenbeginn +2 Schilde. | 1 | 50 |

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
| Blumentopf | Uncommon | Platzierte Pflanzen, Eiswände, Giftfelder, Spülspur und Pfützen halten 15 % länger. −3 % Bewegung. | 6 | 20 |
| Dünger | Uncommon | Gefolge (Pflanzen, untote Zähne) verursacht 12 % mehr Schaden und hält 25 % mehr aus. | 6 | 20 |
| Wurzelnetz | Legendary | Jedes Gefolgsmitglied in deiner Nähe gibt 3 % Waffenschaden, höchstens 30 %. | 1 | 50 |
| Taschenbeet | Rare | Alle 10 Kills wächst kurz ein wilder Salbeitrieb bei dir, der mit deinem Fernschaden schießt. Jede weitere Kopie: zwei Kills weniger (mindestens 4). | 4 | 30 |
| Zahnseidenfalle | Uncommon | Jeder Dash legt eine Falle, die beim ersten Gegner in der Nähe explodiert. | 6 | 20 |
| Sprungfeder | Rare | +1 Dash-Ladung. −10 Schmelz. | 2 | 28 |
| Nachhall-Krone | Rare | Am Ende eines Dashes greifen alle Waffen sofort an, höchstens alle 4 s. | 1 | 30 |
| Rutschwachs | Uncommon | Kurz nach einem Dash verursachen Waffen 30 % mehr Schaden. | 3 | 18 |
| Katalysator | Rare | Element-Reaktionen (Frost, Dampf, Giftstichflamme) verursachen 80 % mehr Schaden. | 3 | 30 |
| Thermoskanne | Rare | Feuer auf einem gekühlten Gegner löst einen Thermoschock aus, der Gegner in der Nähe sofort trifft. | 3 | 28 |
| Gewitterwolke | Uncommon | Elektro-Treffer machen Gegner kurz nass. | 3 | 20 |
| Minzbeet | Uncommon | Eliten und jeder 25. Kill lassen ein Minzblatt fallen, das heilt. Jede weitere Kopie: fünf Kills weniger (mindestens 10). | 4 | 20 |
| Scharfe Zahnpasta | Rare | Eingesammelte Minzblätter explodieren um dich; der Schaden wächst mit deinem Schmelz. | 3 | 30 |
| Kompost | Uncommon | Verwelkte Pflanzen, gefallene Zähne und wilde Triebe lassen manchmal ein Minzblatt fallen (15 % je Kopie). | 3 | 18 |

Die 14 gemalten Shop-Icons liegen in einem [eigenen Atlas](../assets/items/item_icons_synergy.png).
Das [Minzblatt](../assets/loot/mint_leaf.png) erscheint als grünes Blatt in der Arena.

## Build-Items

Diese Items verändern, wie ein Build spielt, statt pauschal einen Wert zu erhöhen.
Pflaster, Kerbholzzahn und Bossbezwinger werden über Lebenszeit-Zähler freigeschaltet
und haben keinen Nachteil. [Bauplan und Regeln](ITEM_BUILD_EXPANSION.md).

| Item | Seltenheit | Effekt | Max. | Basispreis |
| --- | --- | --- | ---: | ---: |
| Behandlungsstuhl | Rare | −15 % Bewegung. Je 4 % fehlende Bewegung +1 Speichel. | 1 | 30 |
| Zahnfee-Glitzer | Uncommon | Je 10 Glück +1 % Krit für Waffen, höchstens +15 %. | 1 | 20 |
| Langsamer Bohrer | Rare | Waffen greifen höchstens alle 0,8 s an. +30 % Schaden. | 1 | 30 |
| Betäubungsspritze | Uncommon | Im Stillstand: +15 % Zahnflutsch und +2 Speichel. In Bewegung: −5 % Zahnflutsch. | 2 | 20 |
| Lückenzahn | Rare | Je freie Wurzel: +6 % Waffenschaden und +3 % Angriffstempo. | 1 | 28 |
| Komplettgebiss | Rare | Je weitere Waffe derselben Schadensart: +5 % Schaden für diese Waffen. | 2 | 28 |
| Veneer-Glasur | Rare | +15 % Schaden, −5 Härte. | 2 | 28 |
| Würfelbecher | Uncommon | Der erste Reroll jedes Shops ist gratis. −1 Härte. | 1 | 18 |
| Trophäenzahn | Uncommon | Besiegte Eliten und Bosse: +3 Münzen. | 3 | 20 |
| Wurzelbehandlung | Uncommon | Unter 50 % Leben: +25 % Angriffstempo. −10 Leben. | 2 | 20 |
| Pflaster | Uncommon | Freischaltung: 3 Tode. Der erste Treffer jeder Welle macht nur halben Schaden. | 1 | 18 |
| Kerbholzzahn | Rare | Freischaltung: 5.000 Kills. Alle 25 Kills: +1 % Waffenschaden bis Wellenende, höchstens +15 %. | 1 | 28 |
| Bossbezwinger | Rare | Freischaltung: 50 Eliten. +15 % Waffenschaden gegen Eliten und Bosse. | 1 | 30 |

## Honorar und Shop-Economy

Seit 05.12.2026, nach Brotatos Harvesting, Coupon, Recycling Machine und Hunting Trophy. **Honorar** zahlt am Wellenende so viele Münzen, wie sein Wert beträgt; danach wächst es um 5 % (aufgerundet) plus Vorsorgeplan. Nach Welle 20 wächst es nicht mehr, zahlt aber weiter. Anders als Brotato gibt Honorar nur Gold, kein XP. Honorar ist ein eigener Stat (Spardosen-Icon) und steht immer in der Statübersicht von Shop und „Mein Build“. Als Level-up und an freien Talentknoten gibt es +5/+8/+12/+16 Honorar je Seltenheit; das wächst danach wie Item-Honorar. Wer früh investiert, ist zunächst schwächer und später reicher. Alle Werte sind Startpunkte für Playtests.

| Item | Seltenheit | Effekt | Max. | Basispreis |
| --- | --- | --- | ---: | ---: |
| Zahnspardose | Common | +5 Honorar. -3 % Schaden. | 6 | 10 |
| Rabattmarken | Common | Shoppreise -5 %; offene, nicht gemerkte Angebote sofort, gemerkte behalten ihren Preis. Mindestens 50 % des Preises. | 5 | 10 |
| Goldkrone auf Raten | Uncommon | +12 Honorar. -1 Härte. | 6 | 20 |
| Altgold-Ankauf | Uncommon | Waffenverkauf und Zerlegen von Truhen und Kapseln bringen 35 % mehr Münzen. | 1 | 18 |
| Zahngold-Hypothek | Rare | +30 Honorar. -8 % Schaden. | 4 | 32 |
| Vorsorgeplan | Rare | Honorar wächst jede Welle zusätzlich um 6. | 1 | 30 |
| Glanzprämie | Rare | Kill durch Krit: 20 % Chance je Exemplar auf eine Münze (als Drop). Nicht bei Bossen. | 3 | 28 |

Beispiel: Zahnspardose und Goldkrone auf Raten, im Shop nach Welle 3 gekauft (zusammen 45 Münzen), zahlen nach Welle 4 17 Münzen, danach 18, 19, 20 … und nach Welle 19 44 Münzen, insgesamt 459 Münzen. Icons: [Atlas](../assets/items/item_icons_harvest.png), [Prompt](../assets/items/item_icons_harvest.prompt.md).

## Mythics

Je Item einmal pro Run. Keine negativen Stats, keine zusätzlichen Nebeneffekte.

| Item | Reiner Bonus | Basispreis |
| --- | --- | ---: |
| Biss der Zahnheit | +20 % Schaden. | 86 |
| Ewiger Putzeifer | +30 % Angriffstempo. | 86 |
| Herz des Urmolars | +60 Leben. | 86 |
| Makelloser Glanz | +18 % Krit. | 86 |
| Quelle des Lebens | +8 Regeneration. | 86 |
| Schritte der Zahnfee | +18 % Bewegung. | 86 |
| Unfassbare Wurzel | +15 % Zahnflutsch. | 86 |
| Unvergänglicher Schmelz | +8 Härte. | 86 |
| Zahnfee-Stern | +50 Glück. | 86 |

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
| Uncommon | Runenpolitur | Jede fünfte seit dem Erwerb gesammelte Upgrade-Kapsel gibt eine Bonuskapsel. Goldene Kapseln zählen mit, Boni nicht. Einmal kaufbar; Fortschritt bleibt beim Fortsetzen erhalten. | 26 |
