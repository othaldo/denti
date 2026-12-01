# Brotato-Bosse als Orientierung

Stand: 01.12.2026. Analyse der Szenen aller Brotato-Bosse und -Eliten (6 Bosse, 24 Eliten). Nur Orientierung für Rhythmus und Werte; nichts wird übernommen. Brotato misst Abklingzeiten in Bildern bei 60 FPS, der Spieler läuft dort mit 450.

## Bausteine

Brotato baut jeden Boss aus wenigen wiederverwendbaren Verhalten. Pro Zustand gibt es genau eine Bewegung und einen Angriff. Ein neuer Zustand beginnt bei einer Lebensschwelle **oder** nach einer festen Zeit, je nachdem, was zuerst eintritt.

| Baustein | Typische Werte | Wirkung |
|---|---|---|
| Ansturm | 600–1200 Tempo (1,3–2,7 × Spieler), 0,4–0,75 s, Erholung 0,05 s | Alle 0,5–2 s. Nach 2–4 Anstürmen folgt eine lange Pause von etwa 2 s. |
| Ansturm mit Geschossen | 2–10 Geschosse beim Ansturm, 500–700 Tempo | Seitliche Fächer bestrafen das knappe Ausweichen neben der Bahn. |
| Gezielte Salve | 2–6 Geschosse, 350–1000 Tempo | Schneller als der Spieler, also nur seitlich ausweichbar. |
| Langsame Fläche | 12–50 Geschosse, 100–300 Tempo | Versperrt Raum, statt zu treffen. |
| Gefahren auf dem Spieler | Tempo 0, 4–30 Stück im Umkreis von 350–1000 um den Spieler | Minen oder Pfützen entstehen dort, wo der Spieler steht. |
| Käfig | 6–30 Geschosse auf einem Kreis um den Spieler, fliegen nach innen | Man muss durch eine Lücke heraus. |
| Beschleunigte Kette | Jedes weitere Geschoss +25 bis +150 Tempo | Aus einer Salve wird eine Linie. |
| Beschwörung | 1–6 Begleiter, alle 1–4 s | Zusätzlicher Druck neben dem Boss |

Bewegung: Fast alle Bosse und Eliten laufen zu **zufälligen Punkten in etwa 300 Abstand um den Spieler**. Sie bleiben ständig in Bewegung und kommen dabei oft in Berührung. Kaum einer hält einen festen Abstand oder kreist.

Phasen: Schwellen liegen meist bei 70 % und 40 % Leben, Zeitgrenzen bei 20–60 s. Ein langsamer Build erlebt die späten Angriffe also trotzdem.

## Beispiele

- **Predator** (Endboss): Ansturm mit 750 alle 2 s, aus bis zu 500 Entfernung, Erholung 0,05 s. Ab 50 % Leben kommt eine rotierende Spirale aus 16 Geschossen mit 500 Tempo alle 1,5 s dazu.
- **Invoker** (Endboss): Er setzt Gefahren auf den Spieler, 10 Stück im Umkreis von 500 alle 0,8 s. Ab 75 % sind es 30 Stück im Umkreis von 800, ab 40 % ein Ring um den Spieler.
- **Rhino**: Ansturm mit 900–1000, schießt dabei 2 oder 4 Geschosse zur Seite.
- **Megalodon/Spinosaurus**: Ansturm mit 1000–1200, Fächer von 10 Geschossen beim Ansturm, später Käfig aus 12 Geschossen.
- **Jellyfish**: Käfig aus 30 Geschossen auf großem Kreis, die auf den Spieler zufliegen.

## Unterschied zu Denti

| | Brotato | Denti vor diesem Stand |
|---|---|---|
| Takt | 2–4 Aktionen im Abstand von 0,5–2 s, dann Pause | Eine große Aktion etwa alle 5 s |
| Geschosse | Meist schneller als der Spieler | Königssteine waren mit 210 langsamer als Denti (290) |
| Bewegung | Zufallspunkte um den Spieler, viel Kontakt | Fester Abstand, Bewegung weicht Denti aus |
| Warnung | Kurze Ausholbewegung | Lange, klare Bodenwarnungen |
| Phasen | Leben **oder** Zeit | Nur Leben |

Denti soll seine lesbaren Warnungen behalten. Übertragbar ist vor allem der dichtere Takt, die Bewegung nahe am Spieler und Geschosse, die schneller sind als Denti.
