# Auftrag für Codex: Arena-Themes Charge 2 (Zucker, Säure, Palast)

Stand 28.11.2026. Dieser Auftrag ersetzt für `sugar`, `acid` und `palace` die Abschnitte
in [CODEX_ARENA_THEMES.md](CODEX_ARENA_THEMES.md). Er übernimmt die Erkenntnisse aus
Tempel und Kissen ([ARENA_THEMES.md](../ARENA_THEMES.md), Abschnitt „Stand“) und das
Umrandungsformat aus [CODEX_ARENA_BOUNDARY.md](CODEX_ARENA_BOUNDARY.md). Ändere keinen
Spielcode. Das System ist fertig und lädt die Dateien automatisch.

## Was Tempel und Kissen gelehrt haben

- **Keine gerade Randkante.** Die Kamera ist auf die Arena begrenzt. Den Raum schließen
  dicht stehende, aufrechte Einzelobjekte ab, wie Pflanzen um eine Lichtung.
- **Aufrecht, leicht schräg von oben.** Die Objekte werden nicht gedreht: Oben stehen sie
  hinter der Kante, unten ragen sie von vorn hinein, an den Seiten stehen sie in einer Reihe.
  Jedes Objekt braucht eine klare Unterseite, die auf dem Boden steht.
- **Wind nur oben.** Die untere Hälfte bleibt fest, die obere kann sich biegen. Weiche Teile
  (Fäden, Stoff, Flammen, Ranken) gehören nach oben, starre (Töpfe, Sockel, Felsen) nach unten.
- **Keine Sockel, kein Schein, keine Medaillen-Optik.** Requisiten auf runden Platten
  wirkten wie Aufkleber.
- **Nichts, was wie Beute oder Gegner aussieht,** in Boden, Decals und Details: keine
  Münzen, keine einzelnen Bonbons oder Gummibären in Gegnergröße, keine Zuckerwürfel.
- **Boden ruhig und eher dunkel,** etwa 28–45 % Helligkeit und höchstens 30 % Sättigung.
  Kein Rot, Orange, Türkis oder kräftiges Grün in der Arenamitte.

## Dateien pro Theme

Ablage: `assets/environment/themes/<id>/`, Rohquellen unverändert in `source/`.

| Datei | Größe | Alpha | Inhalt |
| --- | --- | --- | --- |
| `floor.png` | 2048×2048 | nein | kachelbarer Boden, nahtlos, 1024 Welteinheiten |
| `void.png` | 1024×1024 | nein | kachelbare, dunkle Außenfläche |
| `decals.png` | 1024×1024, 4×4 zu 256 | ja | 16 gedämpfte Bodenmotive |
| `landmarks.png` | 1024×1024, 2×2 zu 512 | ja | 4 große, flache Bodenmotive mit geringem Kontrast |
| `details.png` | 1024×1024, 4×4 zu 256 | ja | 16 winzige Ton-in-Ton-Details (wie Grasbüschel) |
| `boundary.png` | 2048×1024, 4×2 zu 512 | ja | 8 aufrechte Umrandungsobjekte, Fuß an der unteren Zellkante, mittig |
| `boundary_corner.png` | 1024×512, 2×1 zu 512 | ja | 2 dichte Eckgruppen, Fuß unten links, wachsen nach oben und rechts |

`border_edge`, `border_corner` und `props` werden nicht mehr gebraucht. Die Partikel liegen
schon in `assets/environment/themes/particles.png`.

Die **Reihenfolge der Zellen ist fest**, weil die Flexibilität pro Zelle schon eingetragen
ist (in Klammern: starr, leicht, weich).

## sugar — Das süße Verderben

- **floor:** Waffel- oder Keksplatten in gedämpftem Karamellbraun mit feiner Zuckerkörnung.
  Kein Rosa.
- **void:** dunkle, zähflüssige Schokolade. Sie wird im Spiel langsam bewegt.
- **decals:** gedämpfte Streusel (zwei Varianten), Zuckerkristalle, Karamellfleck (zwei
  Varianten), Schokoladensplitter, Keksbrösel, Puderzucker, Zuckergussklecks, Nusssplitter,
  Waffelbruch, Kakaostaub, Riss in der Waffel, Karamellfaden, Krümelspur, Glasurtropfen
- **landmarks:**
  1. flache Karamellbahn (Kurve)
  2. Keksplatte mit Zuckerguss-Ornament
  3. Bonbonpapier, flach
  4. Schokoladenpfütze, flach
- **details:** Zuckerkörner, Waffelkrümel, kleine Karamellpunkte, Kakaostaub, alles Ton in
  Ton
- **boundary:**
  1. Zuckerstangen-Bündel (starr)
  2. Lolli-Strauß, Lollis oben (leicht)
  3. Zuckerwatte-Wolke auf Keksstiel (weich)
  4. Schokoladenfels mit Tropfen (starr)
  5. Gummibär-Berg, kleine Bären, kein einzelner großer Bär (leicht)
  6. Bonbonglas (starr)
  7. Lakritzpflanze mit Schnecken und Fäden oben (weich)
  8. Pralinenstapel (starr)
- **boundary_corner:**
  1. Fragment eines Zuckerschlossturms mit Waffelmauer (starr)
  2. Karamellfels mit kleinem Wasserfall und Lollis (leicht)

## acid — Tief im Säurestrom

- **floor:** Steg aus gedämpftem, graublauem Schiefer mit Messingnieten und schmalen
  Stoßfugen. Kein Elfenbein, kein Grün.
- **void:** grüne Säure mit Schlieren. Sie wird im Spiel langsam bewegt und ist die einzige
  Stelle mit kräftigem Grün.
- **decals:** Niete, Nietenreihe, Kratzer, Rostfleck, Kalkablagerung, Schraube, Mutter,
  Dichtungsring, Ölfleck, Haarriss, kleine Messingplakette, Wasserfleck, Werkzeugabdruck,
  eingraviertes Zahnsymbol, Ablaufrinne kurz, Schweißnaht
- **landmarks:**
  1. großes Abflussgitter
  2. Wartungsluke
  3. Messingplatte mit Zahnwappen
  4. Rohrschacht-Deckel
- **details:** Kalkpünktchen, feine Kratzer, Rostsprenkel, Wassertröpfchen, alles Ton in Ton
- **boundary:**
  1. Messingrohr-Bündel (starr)
  2. Tank mit Ventilen (starr)
  3. Schlauchknäuel mit losem Schlauchende oben (leicht)
  4. Käfig mit gefangenen Zähnen an einer Kette (weich, der Käfig schwingt)
  5. Säurepflanze mit grünen Schleimranken; grün nur an dieser Pflanze (weich)
  6. Manometersäule (starr)
  7. Pumpe mit Kolben (starr)
  8. Absperrpfosten mit flatterndem Warnband ohne Schrift (weich)
- **boundary_corner:**
  1. Pumpwerk mit Rohren und Dampf (starr)
  2. Gruppe aus zwei Käfigen mit Zähnen (leicht)

## palace — Die letzte Krone

- **floor:** dunkler Schiefer mit violettem Unterton und seltenen feinen Goldintarsien,
  dunkler und neutraler als `assets/environment/story/palace.png`
- **void:** tiefviolette Kristallfläche
- **decals:** Kristallsplitter (drei Varianten), Goldstaub, Riss (zwei Varianten),
  zerbrochenes Kronenstück, Brandspur, Steinbruch, Goldfaden, Rußfleck, Siegelwachs,
  Zahnsymbol-Intarsie, Splitterhaufen, Kerbe, Glassplitter
- **landmarks:**
  1. Kronenmosaik mit sehr geringem Kontrast
  2. Teppichläufer in gedämpftem Weinrot (klar vom Warnungsrot unterscheidbar)
  3. Thronpodest-Schatten
  4. Wappenintarsie
- **details:** Kristallstaub, Goldsprenkel, feine Risse, Steinkörnung, alles Ton in Ton
- **boundary:**
  1. großer Kristallcluster (starr)
  2. kleiner Kristallcluster (starr)
  3. Banner mit Zahnwappen an einer Stange (weich)
  4. Säule mit Kronenkapitell (starr)
  5. Fackelhalter mit Flamme oben (leicht)
  6. Vorhang mit Goldkordel und Quasten (weich)
  7. Zahnstatue (starr)
  8. Kerzenleuchter (starr)
- **boundary_corner:**
  1. Thronstufen mit Kristallen (starr)
  2. leerer Käfig der Zahnfee mit Kette (leicht)

## Prüfen und abgeben

1. Importieren: `godot --headless --import --path .`
2. Vorschau: `godot --path . --script res://tools/preview_arena_themes.gd` schreibt nach
   `.godot/arena_themes/` je Theme `<id>_full.png`, `<id>_play.png` (Spielgröße mit Denti,
   Gegner und Warnkreis) und `<id>_corner.png` (2× vergrößert, für Nähte). Kontrolliere alle
   drei Ansichten.
3. Kontaktbilder: `docs/screenshots/arena_theme_<id>_sheet.png` und
   `docs/screenshots/arena_boundary_<id>_sheet.png`, wie bei Tempel und Kissen.
4. Prompts in `docs/ARENA_THEME_PROMPTS.md` ergänzen, je Zelle mit starr, leicht oder weich.

Die Abnahme folgt den Regeln aus [CODEX_ARENA_THEMES.md](CODEX_ARENA_THEMES.md).
