# Achievements

Stand: 29.11.2026. 204 Konto-Erfolge in neun Kategorien, vorbereitet für Steam.

![Erfolge-Tab](screenshots/achievements/overview_1280x720.png)

## Regeln

- Erfolge sind Trophäen ohne Spielbonus.
- Statistiken sammeln sich in `RunMetaProgress` und gehen wie die anderen Lebenszeit-Zähler
  nach jeder Welle und am Run-Ende ins Profil, auch bei einer Niederlage.
- Speichern und Fortsetzen erhält noch nicht übertragene Werte.
- Testarenen und Runs nach Debug-Eingriffen zählen nicht.
- Ein Erfolg wird genau einmal vergeben und bleibt erhalten.
- **Summen** zählen über alle Runs (Brand-Kills, Kettenblitze, Krits, Münzen …).
- **Bestwerte** gelten für einen Run (Kills in einem Run, Endloswelle, Münzen auf einmal).
- **Abgeleitete Erfolge** lesen den vorhandenen Fortschritt: Killränge, Siegel,
  Klassensiege, Freischaltungen, Evolutionen.
- Status-Kills zählen, wenn der Gegner beim Tod noch brennt, unterkühlt, vergiftet, blutet,
  nass ist oder heilige Male trägt. Mehrere Zustände zählen jeweils einzeln.
- Kettenblitze und Eissplitter zählen pro getroffenem Gegner.
- Reaktionen, Feuersprünge und Lebensraub kommen aus `enchantment_support`.
- Tode sind kein Ziel: nur der erste Ausfall gibt einen Trosterfolg.
- Geheime Erfolge zeigen bis zum Erreichen „???“. Dazu gehören alle sechs Evolutionen.
- Klassensiege zählen pro Schwierigkeit; ein höherer Sieg schließt die niedrigeren ein.
  Nur Siege ab Einführung dieser Erfolge zählen pro Schwierigkeit, der Klassensieg selbst auch rückwirkend.
- Waffen-Erfolge pro Schwierigkeit lesen die Meisterschaftssiegel der Startwaffe
  (Bronze = Normal, Silber = Hard, Gold = Hell) und gelten auch rückwirkend.

## Darstellung

- **Achievements** hat zwei Tabs: **Erfolge** (Standard) und **Waffen**
  (Meisterschaftssiegel und Killränge).
- Filter nach Kategorie und Status (Alle / Offen / Erreicht).
- Stufen teilen sich ein gemaltes Motiv. Der Rahmen zeigt Bronze, Silber oder Gold.
- Neue Erfolge erscheinen nach dem Loot-Sweep im bestehenden Banner und am Run-Ende
  als Karten.
- Das Run-Ende zeigt bis zu zwei **nächste Ziele** mit Balken („Flambiert · 870 / 1.000“):
  nur Statistiken, die dieser Run bewegt hat, je Statistik die nächste offene Stufe, sortiert nach
  Fortschritt. Geheime und einmalige Erfolge erscheinen dort nicht.

![Nächste Ziele am Run-Ende](screenshots/achievements/run_end_goals.png)

## Steam

- `AchievementData.id` ist der Steam-API-Name und darf nach einem Release nicht mehr geändert werden.
- `ProgressionStore.achievements` hält die erreichten IDs in Vergabereihenfolge.
  `ProgressionStore.stats` und `counters` liefern Werte für Steam-Stats.
- Für Steam fehlen noch: die Steamworks-Anbindung (z. B. GodotSteam), Sync beim Start,
  sowie 256-px-Icons (farbig und grau) pro Erfolg. Sie lassen sich aus den Atlanten
  plus Stufenrahmen ableiten.

## Daten und Code

- Tabelle: `tools/generate_achievements.py` erzeugt `data/achievements/*.tres` und
  `scripts/systems/achievement_catalog.gd`. Neue Erfolge dort eintragen und neu erzeugen.
- `Achievements`: Werte, Vergabe, Fortschrittstexte.
- `RunAchievementTracker`: Ereignisse → Statistiken; rein zählend.
- `GameSession.add_achievement_stats`: Summen/Bestwerte ins Profil, Vergabe, atomares Speichern.
- UI: `AchievementsPage`, `AchievementListView`, `AchievementBadge`, `AchievementIcons`.
- Icons: drei 4 × 4-Atlanten in `assets/ui/achievements/`, gepackt mit
  `tools/pack_achievement_icons.py`. Quellen liegen in `reference/` ([Prompts](art/achievement_icons.md)).
- Test: `tests/achievements.gd`. Vorschau: `tools/preview_achievements.gd`.

## Katalog

### Elemente (34)

| ID | Titel | Bedingung |
| --- | --- | --- |
| `BLEED_KILLS_1` | Zahnfleischbluten | Besiege 100 blutende Gegner. |
| `BLEED_KILLS_2` | Aderlass | Besiege 1.000 blutende Gegner. |
| `BLEED_KILLS_3` | Blutbank | Besiege 10.000 blutende Gegner. |
| `BURN_KILLS_1` | Angebrannt | Besiege 100 Gegner, während sie brennen. |
| `BURN_KILLS_2` | Flambiert | Besiege 1.000 Gegner, während sie brennen. |
| `BURN_KILLS_3` | Grillmeister | Besiege 10.000 Gegner, während sie brennen. |
| `CHILL_KILLS_1` | Kalter Zahn | Besiege 100 unterkühlte Gegner. |
| `CHILL_KILLS_2` | Eiszahn | Besiege 1.000 unterkühlte Gegner. |
| `CHILL_KILLS_3` | Permafrost | Besiege 10.000 unterkühlte Gegner. |
| `FIRE_SPREAD_1` | Funkenflug | Lass Feuer 100-mal überspringen. |
| `FIRE_SPREAD_2` | Flächenbrand | Lass Feuer 2.500-mal überspringen. |
| `FROST_TRANSFER_1` | Frostübertragung | Löse 50-mal Frostübertragung aus. |
| `FROST_TRANSFER_2` | Kältewelle | Löse 1.000-mal Frostübertragung aus. |
| `HOLY_KILLS_1` | Erleuchtet | Besiege 100 Gegner mit heiligen Malen. |
| `HOLY_KILLS_2` | Geläutert | Besiege 1.000 Gegner mit heiligen Malen. |
| `HOLY_KILLS_3` | Heiliger Schein | Besiege 10.000 Gegner mit heiligen Malen. |
| `LEECH_1` | Blutsauger | Heile 1.000 Leben durch Lebensraub. |
| `LEECH_2` | Vampirzahn | Heile 25.000 Leben durch Lebensraub. |
| `POISON_KILLS_1` | Bitterer Nachgeschmack | Besiege 100 vergiftete Gegner. |
| `POISON_KILLS_2` | Giftzwerg | Besiege 1.000 vergiftete Gegner. |
| `POISON_KILLS_3` | Giftschrank | Besiege 10.000 vergiftete Gegner. |
| `SHATTERS_1` | Haarriss | Lass Eis 50-mal zersplittern. |
| `SHATTERS_2` | Splitterzahn | Lass Eis 500-mal zersplittern. |
| `SHATTERS_3` | Eisbrecher | Lass Eis 5.000-mal zersplittern. |
| `STEAM_1` | Dampfbad | Löse 50-mal Dampfstoß aus. |
| `STEAM_2` | Dampfkessel | Löse 1.000-mal Dampfstoß aus. |
| `TOXIC_FLARE_1` | Giftbrand | Löse 50-mal Giftbrand aus. |
| `TOXIC_FLARE_2` | Giftfeuerwerk | Löse 1.000-mal Giftbrand aus. |
| `WET_KILLS_1` | Gut gespült | Besiege 100 nasse Gegner. |
| `WET_KILLS_2` | Mundspülung | Besiege 1.000 nasse Gegner. |
| `WET_KILLS_3` | Sintflut | Besiege 10.000 nasse Gegner. |
| `ZAPS_1` | Kribbeln | Triff Gegner 250-mal mit Kettenblitzen. |
| `ZAPS_2` | Zahnstrom | Triff Gegner 2.500-mal mit Kettenblitzen. |
| `ZAPS_3` | Hochspannung | Triff Gegner 25.000-mal mit Kettenblitzen. |

### Kampf (23)

| ID | Titel | Bedingung |
| --- | --- | --- |
| `BLOCKS_1` | Harter Schmelz | Blocke 100 Treffer mit Schilden. |
| `BLOCKS_2` | Panzerzahn | Blocke 1.000 Treffer mit Schilden. |
| `BOSSES_1` | Kieferchirurg | Besiege 5 Bosse. |
| `BOSSES_2` | Bosszahnarzt | Besiege 50 Bosse. |
| `BOSSES_3` | Kronenjäger | Besiege 250 Bosse. |
| `CRITS_1` | Glanzlicht | Lande 1.000 kritische Treffer. |
| `CRITS_2` | Glanzstück | Lande 10.000 kritische Treffer. |
| `CRITS_3` | Hochglanz | Lande 100.000 kritische Treffer. |
| `DASHES_1` | Spülstoß | Spurte 500-mal. |
| `DASHES_2` | Turbospülung | Spurte 5.000-mal. |
| `DODGES_1` | Ausweichzahn | Weiche 100 Treffern aus. |
| `DODGES_2` | Wackelzahn | Weiche 1.000 Treffern aus. |
| `ELITES_1` | Elitenbehandlung | Besiege 25 Elite-Gegner. |
| `ELITES_2` | Chefsache | Besiege 250 Elite-Gegner. |
| `HEALING_1` | Speichelfluss | Heile insgesamt 2.500 Leben. |
| `HEALING_2` | Heilquelle | Heile insgesamt 50.000 Leben. |
| `KILLS_1` | Zahnreinigung | Besiege insgesamt 1.000 Gegner. |
| `KILLS_2` | Großreinemachen | Besiege insgesamt 25.000 Gegner. |
| `KILLS_3` | Alle huldigen dem Denti | Besiege insgesamt 250.000 Gegner. |
| `PAIN_1` | Zahnschmerzen | Erleide insgesamt 5.000 Schaden. |
| `PAIN_2` | Wurzelbehandlung | Erleide insgesamt 100.000 Schaden. |
| `RUN_KILLS_1` | Großputz | Besiege 3.000 Gegner in einem Run. |
| `RUN_KILLS_2` | Generalreinigung | Besiege 6.000 Gegner in einem Run. |

### Wirtschaft (20)

| ID | Titel | Bedingung |
| --- | --- | --- |
| `CHESTS_1` | Schatzsucher | Finde 25 Truhen. |
| `CHESTS_2` | Kapselsammler | Finde 250 Truhen. |
| `COINS_1` | Goldfüllung | Sammle insgesamt 2.500 Münzen. |
| `COINS_2` | Goldzahn | Sammle insgesamt 25.000 Münzen. |
| `COINS_3` | Zahngold-Tresor | Sammle insgesamt 250.000 Münzen. |
| `COIN_HOARD` | Hamsterbacke | Besitze 1.000 Münzen auf einmal. |
| `EVOLUTIONS_1` | Evolution | Entwickle 1-mal eine Waffe weiter. |
| `EVOLUTIONS_2` | Artenvielfalt | Entwickle 25-mal eine Waffe weiter. |
| `FUSIONS_1` | Fusionist | Fusioniere 25-mal Waffen. |
| `FUSIONS_2` | Werkstattmeister | Fusioniere 250-mal Waffen. |
| `GOBLINS_1` | Erwischt! | Stell 1 Goldzahn-Gauner, bevor sie entkommen. |
| `GOBLINS_2` | Goblinfänger | Stell 25 Goldzahn-Gauner, bevor sie entkommen. |
| `LEVELS_1` | Lernkurve | Steige 100-mal im Level auf. |
| `LEVELS_2` | Facharzt | Steige 1.000-mal im Level auf. |
| `RELICS_1` | Reliquie | Wähle 5 Boss-Relikte. |
| `RELICS_2` | Reliquienschrein | Wähle 50 Boss-Relikte. |
| `REROLLS_1` | Nochmal würfeln | Würfle 100-mal neu. |
| `REROLLS_2` | Würfelbecher | Würfle 1.000-mal neu. |
| `SCRAP_1` | Verschrottet | Verschrotte 25 Truhen für Münzen. |
| `SCRAP_2` | Schrottpresse | Verschrotte 250 Truhen für Münzen. |

### Fortschritt (13)

| ID | Titel | Bedingung |
| --- | --- | --- |
| `DEATHS_1` | Ausgefallen | Falle zum ersten Mal aus. |
| `ENDLESS_1` | Überstunden | Erreiche Welle 30 im Endlosmodus. |
| `ENDLESS_2` | Nachtschicht | Erreiche Welle 40 im Endlosmodus. |
| `ENDLESS_3` | Endlosbohrer | Erreiche Welle 50 im Endlosmodus. |
| `RUNS_1` | Stammpatient | Spiele 10 Runs. |
| `RUNS_2` | Dauerkarte | Spiele 100 Runs. |
| `STORY` | Ende gut, Zahn gut | Gewinne den Storymodus. |
| `WINS_1` | Zahnarztdiplom | Gewinne 1 Runs. |
| `WINS_2` | Stammdenti | Gewinne 10 Runs. |
| `WINS_3` | Legende der Praxis | Gewinne 50 Runs. |
| `WIN_HARD` | Härtefall | Gewinne auf Hard oder höher. |
| `WIN_HELL` | Höllische Zahnschmerzen | Gewinne auf Hell. |
| `WIN_NORMAL` | Routinebehandlung | Gewinne auf Normal oder höher. |

### Klassen (33)

| ID | Titel | Bedingung |
| --- | --- | --- |
| `ALL_CLASSES` | Gemeinschaftspraxis | Gewinne Welle 20 mit jeder Klasse. |
| `WIN_ASSASSIN` | Assassine: geschafft | Gewinne Welle 20 als Assassine. |
| `WIN_ASSASSIN_HARD` | Assassine: Härtefall | Gewinne als Assassine auf Hard oder höher. |
| `WIN_ASSASSIN_HELL` | Assassine: Höllenfest | Gewinne als Assassine auf Hell. |
| `WIN_ASSASSIN_NORMAL` | Assassine: Routine | Gewinne als Assassine auf Normal oder höher. |
| `WIN_EMBER` | Glutzahn: geschafft | Gewinne Welle 20 als Glutzahn. |
| `WIN_EMBER_HARD` | Glutzahn: Härtefall | Gewinne als Glutzahn auf Hard oder höher. |
| `WIN_EMBER_HELL` | Glutzahn: Höllenfest | Gewinne als Glutzahn auf Hell. |
| `WIN_EMBER_NORMAL` | Glutzahn: Routine | Gewinne als Glutzahn auf Normal oder höher. |
| `WIN_FROST_WARDEN` | Frostwächter: geschafft | Gewinne Welle 20 als Frostwächter. |
| `WIN_FROST_WARDEN_HARD` | Frostwächter: Härtefall | Gewinne als Frostwächter auf Hard oder höher. |
| `WIN_FROST_WARDEN_HELL` | Frostwächter: Höllenfest | Gewinne als Frostwächter auf Hell. |
| `WIN_FROST_WARDEN_NORMAL` | Frostwächter: Routine | Gewinne als Frostwächter auf Normal oder höher. |
| `WIN_GOOD_OLD_MOLAR` | Good Old Molar: geschafft | Gewinne Welle 20 als Good Old Molar. |
| `WIN_GOOD_OLD_MOLAR_HARD` | Good Old Molar: Härtefall | Gewinne als Good Old Molar auf Hard oder höher. |
| `WIN_GOOD_OLD_MOLAR_HELL` | Good Old Molar: Höllenfest | Gewinne als Good Old Molar auf Hell. |
| `WIN_GOOD_OLD_MOLAR_NORMAL` | Good Old Molar: Routine | Gewinne als Good Old Molar auf Normal oder höher. |
| `WIN_HERB_DRUID` | Kräuterzahn: geschafft | Gewinne Welle 20 als Kräuterzahn. |
| `WIN_HERB_DRUID_HARD` | Kräuterzahn: Härtefall | Gewinne als Kräuterzahn auf Hard oder höher. |
| `WIN_HERB_DRUID_HELL` | Kräuterzahn: Höllenfest | Gewinne als Kräuterzahn auf Hell. |
| `WIN_HERB_DRUID_NORMAL` | Kräuterzahn: Routine | Gewinne als Kräuterzahn auf Normal oder höher. |
| `WIN_NECRODENT` | Nekrodent: geschafft | Gewinne Welle 20 als Nekrodent. |
| `WIN_NECRODENT_HARD` | Nekrodent: Härtefall | Gewinne als Nekrodent auf Hard oder höher. |
| `WIN_NECRODENT_HELL` | Nekrodent: Höllenfest | Gewinne als Nekrodent auf Hell. |
| `WIN_NECRODENT_NORMAL` | Nekrodent: Routine | Gewinne als Nekrodent auf Normal oder höher. |
| `WIN_RINSER` | Spültechniker: geschafft | Gewinne Welle 20 als Spültechniker. |
| `WIN_RINSER_HARD` | Spültechniker: Härtefall | Gewinne als Spültechniker auf Hard oder höher. |
| `WIN_RINSER_HELL` | Spültechniker: Höllenfest | Gewinne als Spültechniker auf Hell. |
| `WIN_RINSER_NORMAL` | Spültechniker: Routine | Gewinne als Spültechniker auf Normal oder höher. |
| `WIN_TOOTH_FAIRY` | Zahnfee: geschafft | Gewinne Welle 20 als Zahnfee. |
| `WIN_TOOTH_FAIRY_HARD` | Zahnfee: Härtefall | Gewinne als Zahnfee auf Hard oder höher. |
| `WIN_TOOTH_FAIRY_HELL` | Zahnfee: Höllenfest | Gewinne als Zahnfee auf Hell. |
| `WIN_TOOTH_FAIRY_NORMAL` | Zahnfee: Routine | Gewinne als Zahnfee auf Normal oder höher. |

### Waffen (54)

| ID | Titel | Bedingung |
| --- | --- | --- |
| `WEAPON_AMALGAM_SLINGSHOT_HARD` | Amalgam-Schleuder: Silber | Gewinne mit Amalgam-Schleuder als Startwaffe auf Hard oder höher. |
| `WEAPON_AMALGAM_SLINGSHOT_HELL` | Amalgam-Schleuder: Gold | Gewinne mit Amalgam-Schleuder als Startwaffe auf Hell. |
| `WEAPON_AMALGAM_SLINGSHOT_NORMAL` | Amalgam-Schleuder: Bronze | Gewinne mit Amalgam-Schleuder als Startwaffe auf Normal oder höher. |
| `WEAPON_CAVITY_GRINDER_HARD` | Karies-Fräse: Silber | Gewinne mit Karies-Fräse als Startwaffe auf Hard oder höher. |
| `WEAPON_CAVITY_GRINDER_HELL` | Karies-Fräse: Gold | Gewinne mit Karies-Fräse als Startwaffe auf Hell. |
| `WEAPON_CAVITY_GRINDER_NORMAL` | Karies-Fräse: Bronze | Gewinne mit Karies-Fräse als Startwaffe auf Normal oder höher. |
| `WEAPON_CROWN_LAUNCHER_HARD` | Kronenwerfer: Silber | Gewinne mit Kronenwerfer als Startwaffe auf Hard oder höher. |
| `WEAPON_CROWN_LAUNCHER_HELL` | Kronenwerfer: Gold | Gewinne mit Kronenwerfer als Startwaffe auf Hell. |
| `WEAPON_CROWN_LAUNCHER_NORMAL` | Kronenwerfer: Bronze | Gewinne mit Kronenwerfer als Startwaffe auf Normal oder höher. |
| `WEAPON_ENAMEL_MIRROR_HARD` | Schmelzspiegel: Silber | Gewinne mit Schmelzspiegel als Startwaffe auf Hard oder höher. |
| `WEAPON_ENAMEL_MIRROR_HELL` | Schmelzspiegel: Gold | Gewinne mit Schmelzspiegel als Startwaffe auf Hell. |
| `WEAPON_ENAMEL_MIRROR_NORMAL` | Schmelzspiegel: Bronze | Gewinne mit Schmelzspiegel als Startwaffe auf Normal oder höher. |
| `WEAPON_FLOSS_GARROTE_HARD` | Zahnseiden-Schneide: Silber | Gewinne mit Zahnseiden-Schneide als Startwaffe auf Hard oder höher. |
| `WEAPON_FLOSS_GARROTE_HELL` | Zahnseiden-Schneide: Gold | Gewinne mit Zahnseiden-Schneide als Startwaffe auf Hell. |
| `WEAPON_FLOSS_GARROTE_NORMAL` | Zahnseiden-Schneide: Bronze | Gewinne mit Zahnseiden-Schneide als Startwaffe auf Normal oder höher. |
| `WEAPON_FLOSS_WHIP_HARD` | Zahnseidenpeitsche: Silber | Gewinne mit Zahnseidenpeitsche als Startwaffe auf Hard oder höher. |
| `WEAPON_FLOSS_WHIP_HELL` | Zahnseidenpeitsche: Gold | Gewinne mit Zahnseidenpeitsche als Startwaffe auf Hell. |
| `WEAPON_FLOSS_WHIP_NORMAL` | Zahnseidenpeitsche: Bronze | Gewinne mit Zahnseidenpeitsche als Startwaffe auf Normal oder höher. |
| `WEAPON_FLUORIDE_ROCKET_HARD` | Fluorid-Rakete: Silber | Gewinne mit Fluorid-Rakete als Startwaffe auf Hard oder höher. |
| `WEAPON_FLUORIDE_ROCKET_HELL` | Fluorid-Rakete: Gold | Gewinne mit Fluorid-Rakete als Startwaffe auf Hell. |
| `WEAPON_FLUORIDE_ROCKET_NORMAL` | Fluorid-Rakete: Bronze | Gewinne mit Fluorid-Rakete als Startwaffe auf Normal oder höher. |
| `WEAPON_FLUORIDE_SPRAYER_HARD` | Fluorid-Sprüher: Silber | Gewinne mit Fluorid-Sprüher als Startwaffe auf Hard oder höher. |
| `WEAPON_FLUORIDE_SPRAYER_HELL` | Fluorid-Sprüher: Gold | Gewinne mit Fluorid-Sprüher als Startwaffe auf Hell. |
| `WEAPON_FLUORIDE_SPRAYER_NORMAL` | Fluorid-Sprüher: Bronze | Gewinne mit Fluorid-Sprüher als Startwaffe auf Normal oder höher. |
| `WEAPON_INTERDENTAL_BRUSH_HARD` | Interdental-Bürste: Silber | Gewinne mit Interdental-Bürste als Startwaffe auf Hard oder höher. |
| `WEAPON_INTERDENTAL_BRUSH_HELL` | Interdental-Bürste: Gold | Gewinne mit Interdental-Bürste als Startwaffe auf Hell. |
| `WEAPON_INTERDENTAL_BRUSH_NORMAL` | Interdental-Bürste: Bronze | Gewinne mit Interdental-Bürste als Startwaffe auf Normal oder höher. |
| `WEAPON_MAGIC_TOOTHBRUSH_HARD` | Zauberbürste: Silber | Gewinne mit Zauberbürste als Startwaffe auf Hard oder höher. |
| `WEAPON_MAGIC_TOOTHBRUSH_HELL` | Zauberbürste: Gold | Gewinne mit Zauberbürste als Startwaffe auf Hell. |
| `WEAPON_MAGIC_TOOTHBRUSH_NORMAL` | Zauberbürste: Bronze | Gewinne mit Zauberbürste als Startwaffe auf Normal oder höher. |
| `WEAPON_MOUTHWASH_MORTAR_HARD` | Mundspülungs-Mörser: Silber | Gewinne mit Mundspülungs-Mörser als Startwaffe auf Hard oder höher. |
| `WEAPON_MOUTHWASH_MORTAR_HELL` | Mundspülungs-Mörser: Gold | Gewinne mit Mundspülungs-Mörser als Startwaffe auf Hell. |
| `WEAPON_MOUTHWASH_MORTAR_NORMAL` | Mundspülungs-Mörser: Bronze | Gewinne mit Mundspülungs-Mörser als Startwaffe auf Normal oder höher. |
| `WEAPON_PLAQUE_SCALER_HARD` | Zahnsteinkratzer: Silber | Gewinne mit Zahnsteinkratzer als Startwaffe auf Hard oder höher. |
| `WEAPON_PLAQUE_SCALER_HELL` | Zahnsteinkratzer: Gold | Gewinne mit Zahnsteinkratzer als Startwaffe auf Hell. |
| `WEAPON_PLAQUE_SCALER_NORMAL` | Zahnsteinkratzer: Bronze | Gewinne mit Zahnsteinkratzer als Startwaffe auf Normal oder höher. |
| `WEAPON_PROPHYLAXIS_POLISHER_HARD` | Prophylaxe-Polierer: Silber | Gewinne mit Prophylaxe-Polierer als Startwaffe auf Hard oder höher. |
| `WEAPON_PROPHYLAXIS_POLISHER_HELL` | Prophylaxe-Polierer: Gold | Gewinne mit Prophylaxe-Polierer als Startwaffe auf Hell. |
| `WEAPON_PROPHYLAXIS_POLISHER_NORMAL` | Prophylaxe-Polierer: Bronze | Gewinne mit Prophylaxe-Polierer als Startwaffe auf Normal oder höher. |
| `WEAPON_TOOTHPICK_SPEAR_HARD` | Zahnstocher-Speer: Silber | Gewinne mit Zahnstocher-Speer als Startwaffe auf Hard oder höher. |
| `WEAPON_TOOTHPICK_SPEAR_HELL` | Zahnstocher-Speer: Gold | Gewinne mit Zahnstocher-Speer als Startwaffe auf Hell. |
| `WEAPON_TOOTHPICK_SPEAR_NORMAL` | Zahnstocher-Speer: Bronze | Gewinne mit Zahnstocher-Speer als Startwaffe auf Normal oder höher. |
| `WEAPON_TURBO_DRILL_HARD` | Turbo-Bohrer: Silber | Gewinne mit Turbo-Bohrer als Startwaffe auf Hard oder höher. |
| `WEAPON_TURBO_DRILL_HELL` | Turbo-Bohrer: Gold | Gewinne mit Turbo-Bohrer als Startwaffe auf Hell. |
| `WEAPON_TURBO_DRILL_NORMAL` | Turbo-Bohrer: Bronze | Gewinne mit Turbo-Bohrer als Startwaffe auf Normal oder höher. |
| `WEAPON_UV_LAMP_HARD` | UV-Lampe: Silber | Gewinne mit UV-Lampe als Startwaffe auf Hard oder höher. |
| `WEAPON_UV_LAMP_HELL` | UV-Lampe: Gold | Gewinne mit UV-Lampe als Startwaffe auf Hell. |
| `WEAPON_UV_LAMP_NORMAL` | UV-Lampe: Bronze | Gewinne mit UV-Lampe als Startwaffe auf Normal oder höher. |
| `WEAPON_WATER_JET_HARD` | Wasserflosser: Silber | Gewinne mit Wasserflosser als Startwaffe auf Hard oder höher. |
| `WEAPON_WATER_JET_HELL` | Wasserflosser: Gold | Gewinne mit Wasserflosser als Startwaffe auf Hell. |
| `WEAPON_WATER_JET_NORMAL` | Wasserflosser: Bronze | Gewinne mit Wasserflosser als Startwaffe auf Normal oder höher. |
| `WEAPON_WATER_TURBINE_HARD` | Mundduschen-Turbine: Silber | Gewinne mit Mundduschen-Turbine als Startwaffe auf Hard oder höher. |
| `WEAPON_WATER_TURBINE_HELL` | Mundduschen-Turbine: Gold | Gewinne mit Mundduschen-Turbine als Startwaffe auf Hell. |
| `WEAPON_WATER_TURBINE_NORMAL` | Mundduschen-Turbine: Bronze | Gewinne mit Mundduschen-Turbine als Startwaffe auf Normal oder höher. |

### Herausforderungen (4)

| ID | Titel | Bedingung |
| --- | --- | --- |
| `FLAWLESS_1` | Ohne Kratzer | Überstehe 1 Wellen ohne Schaden. |
| `FLAWLESS_2` | Makelloser Schmelz | Überstehe 25 Wellen ohne Schaden. |
| `FULL_ROOTS` | Volles Gebiss | Gewinne mit allen Wurzeln belegt. |
| `MAX_TIER` | Feinschliff | Bringe eine Waffe auf Mk IV. |

### Sammlung (11)

| ID | Titel | Bedingung |
| --- | --- | --- |
| `ALL_CLASS_UNLOCKS` | Volle Besetzung | Schalte alle Klassen frei. |
| `ALL_EVOLUTIONS` | Evolutionstheorie | Entdecke alle Evolutionen. |
| `ALL_WEAPONS` | Volles Sortiment | Schalte alle Waffen frei. |
| `DENTI_DIVINE` | Göttlicher Zahn | Erhalte alle anderen Achievements. |
| `GOLD_SEAL` | Goldstandard | Erhalte ein goldenes Meisterschaftssiegel. |
| `RANKS_ALL` | Praxis voller Praktikanten | Erreiche mit jeder Waffe den Rang Praktikant. |
| `RANK_CHIEF` | Chefarzt | Erreiche mit einer Waffe den Rang Chefarzt. |
| `RANK_SENIOR` | Oberarzt | Erreiche mit einer Waffe den Rang Oberarzt. |
| `SEALS_1` | Siegelsammler | Sammle 10 Meisterschaftssiegel. |
| `SEALS_2` | Siegelschatulle | Sammle 36 Meisterschaftssiegel. |
| `SEALS_3` | Siegelkammer | Sammle 72 Meisterschaftssiegel. |

### Geheimnisse (12)

| ID | Titel | Bedingung |
| --- | --- | --- |
| `CLOSE_WIN` | Auf dem letzten Zahn (geheim) | Gewinne mit höchstens 10 % Leben. |
| `ENDLESS_100` | Ewiger Zahn (geheim) | Erreiche Welle 100 im Endlosmodus. |
| `EVOLUTION_FATE_THREAD` | Schicksalsfaden (geheim) | Entdecke die Evolution Schicksalsfaden. |
| `EVOLUTION_HALO` | Heiligenschein (geheim) | Entdecke die Evolution Heiligenschein. |
| `EVOLUTION_REVELATION` | Zahn der Offenbarung (geheim) | Entdecke die Evolution Zahn der Offenbarung. |
| `EVOLUTION_ROOT_BREAKER` | Wurzelkanalbrecher (geheim) | Entdecke die Evolution Wurzelkanalbrecher. |
| `EVOLUTION_STORM_SHOWER` | Gewitterdusche (geheim) | Entdecke die Evolution Gewitterdusche. |
| `EVOLUTION_TRINITY_BRUSH` | Dreifaltigkeitsbürste (geheim) | Entdecke die Evolution Dreifaltigkeitsbürste. |
| `FLAWLESS_BOSS` | Unberührt (geheim) | Überstehe eine Bosswelle ohne Schaden. |
| `GOBLIN_ESCAPE` | Der war schneller (geheim) | Lass einen Goldzahn-Gauner mit Beute entkommen. |
| `SOLO_WIN` | Minimalist (geheim) | Gewinne mit nur einer Waffe. |
| `THRIFTY_WIN` | Sparfuchs (geheim) | Gewinne, ohne im Shop etwas zu kaufen. |
