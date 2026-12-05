# Auftrag an Codex: gemalte Bilder für das Bonusheft (Wellenabschluss-Hub)

## Kontext

Nach jeder Welle erscheint in der Arena ein aufgeschlagenes Zahnarzt-Bonusheft (`PostWaveHub`, `scripts/ui/post_wave_hub.gd`; Zeichnung in `scripts/ui/bonus_booklet.gd`). Links liegt eine Stempelseite mit 20 Feldern, rechts ein linierter Wellenbericht. Ablauf, Daten und Animationen sind fertig und getestet; alles ist aber noch mit Formen aus Code gezeichnet. Hintergrund und Begründung stehen in `docs/POST_WAVE_HUB_IMPLEMENTATION.md`, Abschnitte „Skizze: Bonusheft“ und „Nachtrag nach dem vierten Spieltest“.

**Aufgabe:** Erzeuge die gemalten Bilder und baue sie direkt ein. Ersetze dabei die Code-Zeichnung, ohne Logik, Daten, Timing oder Bedienung zu ändern.

## Stil

- Glänzender Cartoon-Zahnarztstil wie in den bestehenden Atlanten. Referenzen:
  - `assets/ui/hud_icons_atlas.png`
  - `assets/ui/stat_icons_atlas.png`
  - `assets/items/item_icons_atlas.png`
  - `assets/denti/denti_unarmed.png`
- Warm, freundlich und gut lesbar auf dunkler Nachtklinik-Arena; Spielerfarben siehe `scripts/ui/denti_ui_style.gd`.
- Papier cremefarben (ungefähr `#fbf1dc`), Tinte kräftig, aber nicht neon.
- **Keine Schrift in die Bilder malen.** Wellennummern, Titel und Werte zeichnet der Code.
- Hintergründe transparent, außer bei den Heftseiten selbst. Keine Ausschnitte aus Nachbarmotiven in den Zellen.
- Originalbilder unter `assets/denti/reference/` nie überschreiben.

## Benötigte Bilder

1. **Heft-Doppelseite** `assets/ui/bonusheft_pages.png`, etwa 2000×900, transparent außerhalb des Hefts.
   - Aufgeschlagenes Heft mit **abgerundeten Ecken** (Wunsch aus dem Spieltest) und weichem Schatten.
   - Linke Seite etwas dunkler, oben ein freier Kopfbereich für den Code-Titel „Bonusheft“ und ein dezentes Zahn-Wasserzeichen.
   - Mittelfalz mit zwei Heftklammern.
   - Rechte Seite mit feiner blauer Lineatur und rotem Heftrand links.
   - Die Grafik muss als `NinePatchRect` dehnbar sein: Ecken und Falz dürfen nicht verzerren. Wähle das Motiv so, dass die Ränder sauber gestreckt werden können, und lege die Patch-Ränder im Code fest. Breite und Höhe ändern sich je nach Auflösung, auch im Kompaktmodus.
2. **Stempel-Atlas** `assets/ui/bonusheft_stamps.png`, transparente Zellen gleicher Größe, zum Beispiel 6×256 px, sauber zentriert.
   - Abdruck „normal“: grüner Tintenring mit leerem Zentrum. Die Wellennummer schreibt der Code hinein.
   - Abdruck „ohne Gegnertreffer“: goldener Ring mit Stern.
   - Abdruck „Boss“: roter Ring mit Krone.
   - Abdruck „Endboss“ (Welle 20): prächtigere Variante.
   - Abdruck „Endlos“ (über Welle 20): eigene Farbe, zum Beispiel Lila mit Unendlich-Zahn.
   - Leeres Feld: gestrichelter Bleistiftkreis.
   - Alle Abdrücke sollen leicht unregelmäßig und tintig wirken, wie echter Gummistempel auf Papier.
3. **Holzstempel** `assets/ui/bonusheft_stamp_tool.png`, Seitenansicht, transparent, etwa 256×384.
   - Runder Holzknauf, Griff, Holzblock, Gummifuß.
   - Den Gummifuß neutral hell malen, damit der Code ihn per `modulate` in Stempelfarbe tönen kann. Alternativ den Fuß als eigene Ebene oder Zelle liefern.
4. **Tintenspritzer**: 3 kleine Varianten, neutral weiß/grau zum Tönen. Gern als zusätzliche Zellen im Stempel-Atlas.
5. **Zahnpasta-Tube** für die Schadensanteile, neutral weiß zum Tönen, transparent.
   - Getrennte Teile: Tubenkörper mit gecrimptem Ende, Düse und ein runder Strang-Endknubbel.
   - Der Strang selbst bleibt ein vom Code gestrecktes Rechteck; er darf alternativ als horizontal dehnbare Textur kommen.

Jede Zelle in Shop-Karten- beziehungsweise Spielgröße prüfen, also bei 24–58 px pro Stempel. Motive müssen auch klein noch lesbar sein.

## Einbau

- `scripts/ui/bonus_booklet.gd`:
  - `BonusBooklet._draw` → Heft-Doppelseite (NinePatch). Linke Seitenbreite = Stempelseite + Falz, wie jetzt.
  - `StampPage._empty`, `_stamp` → Abdruck-Texturen mit derselben Neigung pro Welle, derselben Landeanimation (`landing`) und denselben Spritzern. Die Wellennummer weiter per Code bei „normal“; Auswahlkreis (`selected`) bleibt.
  - `StampPage._tool` → Holzstempel-Textur. `tool_lift`, `tool_alpha` und der Schatten bleiben; der Fuß wird in Stempelfarbe getönt.
  - `DamageTubes._draw` → Tubenteile, getönt mit `part.color`; Prozentzahl und Beschriftung bleiben Code-Text.
  - `StampPage.STAMP_COLORS` bzw. eine neue Zuordnung Art → Atlas-Zelle. Ergänze die Arten `final` (Welle 20) und `endless` (Welle > 20) in `PostWaveHub.stamp_kind`, ohne die bestehenden Regeln zu ändern: Boss, ohne Gegnertreffer, normal.
- `scripts/ui/post_wave_hub.gd`: `_ink_burst` darf die Spritzer-Texturen nutzen. Sonst nichts an Ablauf, Fokus, Eingabe oder Texten ändern.
- Fehlt eine Textur, soll die bisherige Code-Zeichnung als Rückfall weiter funktionieren (`ResourceLoader.exists`).
- Reduzierte Bewegung, Kompaktmodus (568×320), Hochformat (720×1280) und Blättern müssen unverändert funktionieren.

## Prüfen

- Tests:

  ```
  python tools/run_tests.py --godot "C:/Program Files/godot/Godot_v4.7.2-stable_win64_console.exe" --filter post_wave_hub --filter post_wave_rewards --filter progression_menu --filter controller_rewards --filter upgrade_resume --filter controller_view_consistency
  ```

  `run_journal` ist zufallsabhängig, weil der Shop nicht immer ein kaufbares Item anbietet; bei einem Fehlschlag einmal wiederholen.
- Echtes Spielbild:

  ```
  "C:/Program Files/godot/Godot_v4.7.2-stable_win64_console.exe" --path . --fixed-fps 60 --script res://tools/preview_post_wave_hub.gd -- <ausgabeordner> --late
  ```

  Das erzeugt Aufnahmen beim Ausholen des Stempels, beim Count-up, im Ruhezustand, auf zurückgeblätterter Seite 7 und bei 1920×1080, 1040×600, 568×320 und 720×1280. Alle Aufnahmen anschauen; das Panel muss überall im Bild liegen („inside=true“ in der Ausgabe).
- Nach neuen Assets einmal `--headless --editor --quit` ausführen, damit Godot sie importiert.

## Grenzen

- Kein Commit, kein Push, kein Branchwechsel.
- `.env*`, `.vercel/` und andere private Dateien nicht öffnen.
- Balancing, Wellenlänge, Shop und Belohnungslogik nicht ändern.
- Bestehende nicht versionierte Dateien nur im Rahmen dieses Auftrags anfassen.
- Am Ende kurz berichten, welche Bilder entstanden sind, was eingebaut ist und welche Tests und Aufnahmen tatsächlich geprüft wurden.
