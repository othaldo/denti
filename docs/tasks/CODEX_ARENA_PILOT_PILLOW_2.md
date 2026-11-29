# Nachauftrag für Codex: Kissen-Pilot, Ecken und untere Kante

Stand 29.11.2026. Ergänzt [CODEX_ARENA_PILOT_PILLOW.md](CODEX_ARENA_PILOT_PILLOW.md). Der
Pilot wirkt im Spiel zusammenhängend. Zwei Dinge fehlen noch:

1. **Unten steht alles kopf.** Bisher ist die untere Kante eine gespiegelte Kopie von
   `edge_h`, deshalb zeigen Quasten und Sterne nach oben.
2. **An den Ecken** stoßen waagerechte und senkrechte Kante mit einem geraden Absatz
   aufeinander.

Das Spiel nutzt die folgenden Dateien automatisch, sobald sie existieren. Ändere keinen
Spielcode.

## Dateien

Ablage `assets/environment/themes/pillow/`, Rohquellen in `source/`. Gleicher Stil, gleiche
Farben und gleicher Maßstab wie `mass.png` und `edge_h.png`.

| Datei | Größe | Alpha | Inhalt |
| --- | --- | --- | --- |
| `edge_b.png` | 1024×384 | ja | Untere Kante, waagerecht kachelbar. **Unten** 60 % deckende Masse, darüber die Abbruchlinie mit Saum, ganz oben transparent. Formen stehen aufrecht, Quasten hängen nach unten. |
| `edge_corner.png` | 576×576 | ja | Innere Ecke **oben links**: Masse oben und links, Boden unten rechts. Die Abbruchlinie läuft um die Ecke. Sie liegt waagerecht bei etwa y 420–500 und senkrecht bei etwa x 420–500 und schließt dort nahtlos an `edge_h` und `edge_v` an. Unten rechts ab etwa 500 transparent. |
| `edge_corner_b.png` | 576×576 | ja | Innere Ecke **unten links**: Masse unten und links, Boden oben rechts. Die Abbruchlinie liegt waagerecht bei etwa y 76–156 und senkrecht bei etwa x 420–500 und schließt an `edge_b` und `edge_v` an. Oben rechts transparent. |

Die rechten Ecken erzeugt das Spiel durch Spiegeln. Die Außenseiten der Ecken (oben und
links bzw. unten und links) blendet das Spiel weich in die Masse aus. Dort darf die Masse
also einfach weiterlaufen.

## Prüfen

Nach dem Import `godot --path . --script res://tools/preview_arena_themes.gd` ausführen und
`pillow_full.png` sowie `pillow_corner.png` ansehen: keine kopfstehenden Formen, kein
gerader Absatz an den Ecken. Prompts in `docs/ARENA_THEME_PROMPTS.md` ergänzen.
