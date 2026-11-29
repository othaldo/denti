# Auftrag für Codex: Arena-Pilot „Unter dem Kissen“

Stand 28.11.2026. Lies zuerst den [Stilleitfaden](../ARENA_STYLE_GUIDE.md). Dieser Pilot
prüft den neuen Stil an einem Areal, bevor die anderen vier folgen. Ändere keinen
Spielcode; das System lädt die Dateien automatisch.

## Referenz

Vorbild ist eine Brotato-Mod mit Arealen wie Wald, Vulkan, Knochenfeld oder Ozean. Jedes
Areal ist dort eine durchgehend gemalte Masse aus ein bis zwei Motiven mit dunklem Saum zur
Spielfläche. Davor liegt ein flacher Boden mit kleinem, verstreutem Kram.

Die Kissen-Arena soll so wirken, als kämpfe Denti auf einer Lichtung in einem Berg aus
Decken und Kissen. Ortsreferenz ist die linke Kapitelkarte in
`assets/story/chapter_cards.png`. Übernimm von dort nur Motive und Farben, nicht den
detailreichen Malstil.

## Dateien

Ablage `assets/environment/themes/pillow/`, Rohquellen unverändert in `source/`. Bestehende
Dateien darfst du überschreiben; die bisherigen Versionen liegen in Git.

| Datei | Größe | Alpha | Inhalt |
| --- | --- | --- | --- |
| `mass.png` | 1024×1024 | nein | Kachelbare Randmasse in beide Richtungen, nahtlos. Dicht verwobene Deckenwülste und Kissen mit Quasten, Formen aufrecht. Wird in 768 Welteinheiten gezeichnet (Denti ist rund 60 groß). |
| `edge_h.png` | 1024×384 | ja | Waagerecht kachelbare Kante. Oben 60 % deckende Masse wie `mass.png`, darunter die unregelmäßige Abbruchlinie mit dunklem Saum, dann transparent. Das Spiel spiegelt sie für die untere Wand. |
| `edge_v.png` | 384×1024 | ja | Senkrecht kachelbare Kante. Links 60 % deckende Masse, rechts die Abbruchlinie mit Saum, dann transparent. Das Spiel spiegelt sie für die rechte Wand. |
| `floor.png` | 2048×2048 | nein | Flacher Lavendelgrau-Stoff im Mittelton. Höchstens sehr flache Steppnähte, nahtlos. |
| `details.png` | 1024×1024, 4×4 zu 256 | ja | 16 kleine Teilchen im Bodenton: Fussel, Fadenreste, Krümel, Nähte, Flusen. Keine Münzen und nichts, was wie Beute aussieht. |

Die alten Dateien `boundary*.png`, `landmarks.png`, `decals.png`, `props.png` und `border_*.png`
werden für dieses Areal nicht mehr gebraucht. Lass sie liegen; Claude entfernt sie nach der
Abnahme.

## Regeln

- **Farben laut Leitfaden:**
  - Masse in Nachtblau bis Violett, deutlich dunkler als der Boden.
  - Gold nur als kleiner Akzent (Quasten, gestickte Sterne).
  - Saum fast schwarz-violett.
- **Ein Zeichenstil:** klare dunkle Konturen, Schattierung in zwei bis drei Stufen, keine
  Glanzlichter, mittlerer Detailgrad. Lieber weniger, größere Formen als viele kleine.
- **Kanten:** `mass.png` und die deckenden Teile von `edge_h.png` und `edge_v.png` müssen
  nahtlos ineinander übergehen. Die Abbruchlinie ist unregelmäßig, aber kein Element löst
  sich als Einzelobjekt von der Masse.
- **Nahtlos:** `mass` und `floor` im Raster 3×3 nebeneinanderlegen und prüfen; `edge_h` im
  Raster 3×1, `edge_v` im Raster 1×3.

## Prüfen

1. `godot --headless --import --path .`
2. `godot --path . --script res://tools/preview_arena_themes.gd`, dann
   `.godot/arena_themes/pillow_full.png`, `pillow_play.png` und `pillow_corner.png`
   ansehen.
3. Kontaktbild `docs/screenshots/arena_pilot_pillow_sheet.png`: `mass` 2×2, darunter `edge_h`
   über `floor` mit verstreuten `details`, daneben `edge_v`, dazu Denti und ein Warnkreis in
   Spielgröße.
4. Prompts in `docs/ARENA_THEME_PROMPTS.md` unter „Pilot Kissen“ ergänzen.
