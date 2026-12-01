# Körperangriffe zwischen den Mustern

Stand: 01.12.2026. Gilt für den König (Welle 15) und den Imperator (Welle 20).

## Anlass

Im Spieltest mit dem Hüter fügten die beiden späten Bosse kaum Schaden zu. Zwischen ihren Flächenmustern hielten beide bewusst Abstand. Ihre Bewegung wich Denti sogar aus. Der König traf im ganzen Kampf 12-mal, das Urteil des Imperators 7-mal. Beide Bosskämpfe kosteten je rund 40 von etwa 400 Leben.

## Regel

Endet die Warteposition eines Bosses und Denti ist in Reichweite, führt der Boss zuerst einen angekündigten Körperangriff aus. Danach folgt wie bisher sein nächstes Muster. Jedes Muster lädt den Körperangriff wieder auf, sodass sich Körperangriff und Muster abwechseln. Ist Denti außer Reichweite, bleibt der Ablauf unverändert.

Die Warnung ist fest: Ziel, Bahn und Endpunkt folgen Denti nach Beginn der Warnung nicht mehr. Während des Angriffs ruht die Musteruhr. Fliegende Geschosse, Säurefelder und die Wache laufen weiter.

| Boss | Angriff | Form | Auslösung | Warnung | Schaden |
|---|---|---|---|---:|---:|
| König | Säure-Rempler | Ansturm bis 420 weit, 80 über Denti hinaus; Kette 1/2/3 nach Phase | bis 520 | 0,80 s, Folgestoß 0,50 s | 0,90 × Angriff |
| Imperator | Zepterschlag | Kegel, Reichweite 260, ±55° | bis 240 | 0,70 s | 0,80 × Angriff |
| Imperator | Lanzenstoß | Ansturm bis 380 weit, 70 über Denti hinaus | bis 470 | 0,85 s | 0,75 × Angriff |

Ausweichen: Beim Ansturm genügt ein Seitschritt aus der markierten Bahn. Beim Zepterschlag reicht es, aus dem Kegel oder hinter den Imperator zu laufen.

## Zweiter Spieltest: König noch harmlos

Der Rempler allein machte den König kaum gefährlicher, und seine Steine trafen nie. Sie flogen mit 210, Denti läuft mit 290. Man lief ihnen einfach davon.

Orientierung an Brotatos Bossen, ohne etwas zu übernehmen: Deren Anstürme kommen etwa alle zwei Sekunden, mit 1,7-fachem Spielertempo und fast ohne Erholung. Ihre Geschosse sind schneller als der Spieler, man muss also seitlich ausweichen.

- Die Steine fliegen jetzt mit 330 statt 210, also schneller als Denti, auf Hell mit 422. Ihre Lebensdauer sinkt auf 1,6 s, damit die Reichweite etwa gleich bleibt. 380 war zu viel: Auf Hell gab es für den verlangsamten Denti in der Ecke keinen Fluchtweg mehr.
- Der Rempler wird zur Kette: in Phase 1 einmal, in Phase 2 zweimal, in Phase 3 dreimal. Jeder Folgestoß zielt neu und warnt 0,5 s vorher. Reichweite und Auslösung wachsen auf 420 und 520.

## Umsetzung

- `BossBodyStrikeData` beschreibt einen Angriff als Ressource (Form, Reichweite, Zeiten, Schaden, Trefferquelle).
- `BossBodyStrike` ist ein gemeinsamer Baustein für Warnung, Bewegung, Treffer, Zeichnung und Speicherstand.
- `AcidKingData.body_strikes` und `CrownCourtData.body_strikes` listen die Angriffe. Gewählt wird der erste, dessen Auslösedistanz Denti erreicht.
- Spielstände speichern einen laufenden Körperangriff unter `body_strike`. Ältere Stände ohne diesen Eintrag laden unverändert.
- `chain_by_phase` und `followup_warning_seconds` steuern Ketten. Ein laufender Kettenstoß wird mit gespeichert.
- Test: `tests/boss_body_strike.gd`.

## Offen

- Die Werte gelten auf allen Schwierigkeiten gleich. Hell könnte kürzere Warnungen oder mehr Schaden bekommen.
- Die Rig-Animationen haben noch keine eigene Pose für die Körperangriffe. Der Boss steht während der Warnung und gleitet beim Ansturm.
- Ein Build mit sehr viel Rüstung und Ausweichen nimmt auch hier wenig Schaden. Das ist ein eigener Hebel.
