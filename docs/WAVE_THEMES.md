# Wellenthemen, Formationen und Gegnerrollen

Stand: **05.12.2026**. Ziel: Wellen sollen sich unterscheiden und innerhalb einer
Welle einen Spannungsbogen haben, statt nur dichter zu werden. Vorbild ist der
Wellenaufbau von Brotato (handgebaute Gruppen mit Startzeit, Wiederholung und
Spawnort), ergänzt um Formationen und Rhythmus.

## Ausgangslage

Vorher lief jede normale Welle gleich ab. Der Spawnstrom schaltete Gegner nach
festen Sekunden frei (Plaque → Bakterium → Zucker → Spucker → Spezialisten). Zwei
bis vier Schübe kamen zu festen Anteilen der Wellenzeit mit festen Gegnern.
Die vier „Profile“ verschoben nur Gewichte. Jeder Spawn kam als Reihe von einem
Bildschirmrand, und kein Gegner verlangte eine besondere Antwort.

## Wellenthemen

Jede normale Welle würfelt ein Thema (`data/wave_profiles/*.tres`,
`WaveProfileData`; der Name „Profil“ bleibt für Spielstände und Berichte). Ein
Thema hat:

- **Ereignisse** (`WaveEventData`): Besetzung aus festen Mitgliedern (Nest,
  Panzer, …) und skalierender Füllmenge, Startfenster als Anteil der
  Wellenzeit, Wiederholungen mit optional schrumpfendem Abstand, Chance,
  Wellenbereich und Formation.
- **Strommix**: Gewichtsfaktoren und zusätzliche Stromgegner (z. B. Krümel).
- **Regeln** (optional): Tempo- und Lebensfaktor für normale Gegner, angezeigt
  als kurze Zeile unter dem Themennamen.

| Thema | ab Welle | Charakter |
|---|---|---|
| Schwarm | 1 | Plaque-Reihen und Zange, später Bakterienring |
| Ansturm | 2 | Bakterien-Stampeden in Bahnen |
| Kreuzfeuer | 4 | Säurespucker von zwei Seiten |
| Kariesnester | 3 | Nester als Prioritätsziel, Abschlussring |
| Krümelsturm | 3 | Zuckerwürfel, Krümelbahnen, Krümelring |
| Brausesturm | 4 | Brause-Blasen als Gruppen und Ring |
| Zuckerflut | 6 | Würfel und Zuckerstücke |
| Zahnstein-Garde | 6 | Panzer schützen Gruppen |
| Raupenjagd | 6 | Kariesraupen, die ohne Treffer wachsen |
| Belagerung | 8 | Ringe, Spucker dahinter |
| Zahnseide-Netz | 9 | gespannte Fäden fegen durch die Arena |
| Zuckerrausch | 10 | Regel: Gegner schneller, aber zerbrechlicher |
| Großangriff | 14 | Nester, Panzer, Fäden und Raupen zugleich |

Ab Welle 3 stehen immer mindestens drei Themen zur Wahl; dasselbe Thema kommt
nie zweimal hintereinander. Endlos nutzt alle Themen weiter.

### Gleiches Budget für jedes Thema

Themen verteilen Gegner unterschiedlich, aber gleich viele. Pro Welle gilt das
Budget der früheren festen Schübe (`WaveController.event_budget`). Die
Füllmengen aller geplanten Ereignisse werden so skaliert, dass sie es treffen.
Feste Mitglieder zählen mit ihrem XP-Wert und skalieren nie. Damit hängen
Beute, XP und Truhenchancen nicht vom gewürfelten Thema ab. `event_budget` am
Thema erlaubt bewusst leichtere oder schwerere Themen (Standard 1,0).
Schwierigkeitsgrade mit Zusatzschub senden das erste Füllereignis des Themas
früh noch einmal als Vorhut.

## Rhythmus

`WaveRhythm` formt den normalen Spawnstrom: Anlauf, Druckaufbau, eine **kurze
Atempause** nach der Mitte (ca. 48–57 % der Wellenzeit, Zeit zum Einsammeln und
Umpositionieren) und ein **Schlussansturm** in den letzten rund 12 %. Die Kurve
ist auf Mittelwert 1 normiert; die Gesamtmenge des Stroms bleibt gleich.

## Formationen und Spawnwarnungen

`WaveSpawner` (`scripts/game/wave_spawner.gd`) platziert Ereignisse und Horden:

| Formation | Bild | Warnung |
|---|---|---|
| Randreihe | Reihe(n) außerhalb eines offenen Bildrands | keine (außerhalb der Sicht) |
| Zange | zwei Reihen an gegenüberliegenden Rändern | keine |
| Ring | Kreis um Denti mit einer Lücke von etwa 60° | Spawnmarker |
| Stampede | Reihen rennen geradeaus quer durchs Bild | Bahnen mit Laufpfeilen |
| Gruppe | enge Gruppe an einem Punkt | Spawnmarker |
| Verstreut | einzelne Punkte im Bild, gestaffelt | Spawnmarker |
| Paare | Partner gegenüber um Denti, Fäden werden verbunden | Marker mit Paarkern |

Regel: Was innerhalb der Sicht entsteht, wird vorher markiert (0,9 s; Stampede
1,15 s). Kein Spawn landet näher als 170 px an Denti. Spawnmarker sind
violett und nicht schädlich. Stampede-Bahnen nutzen die rötliche Angriffsfarbe,
weil dort wirklich Schaden ankommt. Ausstehende Warnungen und Bahnen werden
gespeichert und nach dem Fortsetzen genau einmal ausgelöst. Große Horden wählen
Randreihe oder Zange, ab Welle 6 auch einen Ring.

## Neue Gegnerrollen

| Gegner | Rolle | Antwort des Spielers |
|---|---|---|
| Kariesnest | steht still, ruft regelmäßig Plaque (mit Ladewarnung, Obergrenze) | Nest zuerst zerstören; Brut gibt nur 30 % Beute |
| Zuckerwürfel | zäh, zerfällt beim Tod in Krümel | Abstand halten, Flächenschaden |
| Zuckerkrümel | winzig, schnell, wenig Münzen | Flächen-/Kettenwaffen |
| Zahnstein-Panzer | Aura gibt Nachbarn Schadensreduktion | Panzer zuerst; Gruppe auseinanderziehen |
| Kariesraupe | wächst, solange sie nicht getroffen wird | regelmäßig treffen |
| Brause-Blase | zündet in der Nähe eine Explosion mit Warnung | vorher töten oder aus dem Kreis gehen |
| Zahnseide-Spanner | Paar mit schadendem Faden, der um Denti schwenkt | über/unter dem Faden bleiben, einen Partner töten |

Die Grafiken liegen als 256-px-Zellen in `assets/enemies/role_atlas.png`
(Vorlagen 512 px in `assets/enemies/roles/`, nicht importiert).

## Prüfungen

`tests/wave_themes.gd` prüft Katalog, Vielfalt pro Welle, Rhythmus-Mittelwert,
gleiches Budget aller Themen, Formationen mit Warnung, Stampede, Paare,
Nest-Anbindung, Themenregeln und Fortsetzen. `tests/enemy_roles.gd` prüft die
Rollen selbst. Die bestehenden Wellen-, Schwierigkeits- und Budgettests
verwenden die Themenereignisse. Die Bot- und Build-Proben
(`tools/balance/build_comparison_profiles.gd`) zeichnen Themenereignisse als
eigene Planart `event` auf und spielen sie über den `WaveSpawner` ab.

## Offen

- Menschliche Spieltests: Lesbarkeit der Warnungen bei hoher Dichte,
  Gefährlichkeit von Fäden, Brause und Panzer-Gruppen pro Build.
- Elite-gegen-Horde-Würfel pro Run wie bei Brotato (Elites sind derzeit fest
  der Welle zugeordnet).
- Weitere Themen und Varianten bestehender Gegner (z. B. Hart-Plaque).
