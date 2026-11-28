# Auftrag für Codex: Icons für die Build-Items

Stand 28.11.2026. Die 13 neuen Items aus [ITEM_BUILD_EXPANSION.md](../ITEM_BUILD_EXPANSION.md)
nutzen vorübergehend fremde Atlaszellen. Sie brauchen eigene gemalte Icons. Halte dich an den
Icon-Workflow in `AGENTS.md`: alle Icons einer Charge gemeinsam als **einen** transparenten
Atlas erzeugen, im glänzenden Cartoon-Dentalstil der bestehenden Atlanten. Keine
handgezeichneten Flach-SVGs.

## Stilreferenzen

- `assets/items/item_icons_synergy.png` (neueste Charge, gleiche Rasterlogik)
- `assets/items/item_icons_expansion_2.png`
- `assets/items/item_icons_economy.png`
- Prompt-Vorbild und Ablage der Quellen: `docs/ECONOMY_ICON_PROMPT.md`

Gemeinsamer Stil: warmes Elfenbein, Gold, Türkis, weiche dunkle Bordeaux-Konturen, klare
Silhouetten, gemalte Glanzlichter. Transparenter Hintergrund, kein Text, keine Buchstaben,
kein Raster. Jedes Motiv mittig in seiner Zelle mit mindestens 12 % Rand. Nichts ragt in
eine Nachbarzelle. Lesbar bei 48 Pixeln.

## Zellen und Motive

Raster 7 × 2, Lesereihenfolge links oben nach rechts unten. Die letzte Zelle bleibt leer.

| Zelle | Item-ID | Name | Motiv |
| ---: | --- | --- | --- |
| 0 | `dental_chair` | Behandlungsstuhl | Gemütlicher türkiser Zahnarztstuhl mit Kopfstütze und goldener Lampe, ein kleiner Speicheltropfen auf der Armlehne |
| 1 | `fairy_glitter` | Zahnfee-Glitzer | Kleine Glitzerwolke aus goldenem Feenstaub mit vierblättrigem Kleeblatt, das in einen funkelnden Krit-Stern übergeht |
| 2 | `slow_drill` | Langsamer Bohrer | Schwerer, massiver Dentalbohrer mit großem Messingkopf und einer kleinen Sanduhr am Griff |
| 3 | `anesthetic` | Betäubungsspritze | Dentale Spritze mit blassblauer Betäubungsflüssigkeit und schläfrigen „zzz“-Wölkchen ohne Buchstaben, z. B. drei kleine Spiralen |
| 4 | `gap_tooth` | Lückenzahn | Fröhliche Zahnreihe mit einer markanten Zahnlücke, aus der ein goldener Glanz strahlt |
| 5 | `full_set` | Komplettgebiss | Vollständiges, glänzendes Gebiss (Prothese) mit gleichfarbigen Zähnen und goldenem Rand |
| 6 | `veneer` | Veneer-Glasur | Hauchdünne, perfekt polierte Porzellanschale vor einem Zahn, mit feinem Haarriss und Funkeln |
| 7 | `dice_cup` | Würfelbecher | Türkiser Zahnputzbecher, aus dem zwei elfenbeinfarbene Würfel mit Zahn-Augen kullern |
| 8 | `trophy_tooth` | Trophäenzahn | Goldener Pokal, in dem ein großer Backenzahn steckt, mit kleiner Münze am Sockel |
| 9 | `root_canal` | Wurzelbehandlung | Querschnitt eines Backenzahns mit rot glühenden Wurzelkanälen und einer feinen Wurzelkanalfeile |
| 10 | `plaster` | Pflaster | Rosa Kinderpflaster mit Zahn-Motiv, schräg über ein kleines Herz geklebt |
| 11 | `tally_tooth` | Kerbholzzahn | Elfenbeinzahn mit eingeritzten Strichlisten-Kerben und einem roten Kampfband |
| 12 | `boss_slayer` | Bossbezwinger | Kleine goldene Krone, durchbohrt von einer silbernen Zahnsonde, mit Siegesfunkeln |
| 13 | – | – | leer, transparent |

## Umsetzung

1. Atlas erzeugen und als `assets/items/item_icons_builds.png` ablegen, 7 × 2 gleich große
   quadratische Zellen. Die Rohquelle unverändert unter
   `assets/items/reference/item_icons_builds_source.png` sichern. Bestehende Referenzbilder
   nicht überschreiben.
2. In `scripts/ui/denti_ui_icons.gd` den Atlas wie `ITEM_SYNERGY` einbinden:
   `ITEM_BUILDS`, `BUILD_ICON_START := 141`, `BUILD_COLUMNS := 7`, `BUILD_ROWS := 2` und einen
   Zweig am Anfang von `item()`, der Indizes ab 141 per `_region()` auswählt.
3. In `scripts/systems/shop_offer_data.gd` die Grenze von `icon_index` von 140 auf 160
   anheben.
4. In den 13 Ressourcen unter `data/items/` `icon_index` auf `141 + Zelle` setzen
   (Behandlungsstuhl 141 … Bossbezwinger 153).
5. In `tests/item_builds.gd` prüfen, dass jedes der 13 Items eine eigene Zelle aus
   `item_icons_builds.png` erhält.
6. Prompt und Ablage in `docs/ITEM_BUILD_ICON_PROMPT.md` dokumentieren, nach dem Vorbild
   von `docs/ECONOMY_ICON_PROMPT.md`. In `docs/ITEM_BUILD_EXPANSION.md` den Punkt „Icons“
   unter „Offen“ entfernen.

## Abnahme

- Jede Zelle in Shop-Kartengröße ansehen, z. B. mit einem Screenshot des Shops. Motive
  müssen unterscheidbar sein und dürfen nicht abgeschnitten sein. Keine Ränder aus
  Nachbarzellen.
- Echte Transparenz, kein Hintergrund und kein Text im Bild.
- Tests: `python tools/run_tests.py --godot "<Pfad zu Godot 4.7.2 console>"`, mindestens
  `--filter item_builds` und `--filter item_families`.
