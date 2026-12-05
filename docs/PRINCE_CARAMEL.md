# Don Karamello: die Karamellküche

## Aktuell: weniger Prüfungen, längere normale Kampfabschnitte

Nach der Druckmessung vom 03.11.2026 hat Don auf Easy/Normal **eine Prüfung**
im letzten Drittel. Hard/Hell erhalten **zwei**: Herzboten bei 2/3 Leben und
die vier Herzen bei 1/3. Die mittlere Zwei-Herzen-Prüfung wird für neue Kämpfe
nicht mehr geplant. Ihre Definition und Slotnummer bleiben für alte
Spielstände erhalten; eine bereits laufende alte Prüfung kann fertig werden.

Ein Erfolg öffnet bis zu vier Sekunden mit Faktor 1,75 Schaden. Das Fenster
nimmt höchstens **8 % Bossleben** als Waffenschaden auf und endet sofort,
sobald dieses Budget verbraucht ist. Danach beginnt das normale Schadensbudget
bei null und lädt wie bisher nach. Don bleibt anvisierbar und nimmt seine
normalen Attacken wieder auf. Brösel läuft durchgehend weiter.

Normale Bomben starten auf Normal/Hard/Hell im 1,067/0,733/0,567-Sekunden-Takt
innerhalb einer Serie. Jede Landestelle erhält weiterhin volle **1,1 Sekunden**
Warnung. Die Erholung zwischen Angriffsfolgen ist um 15 % kürzer; Hard-/Hell-
Herzgeschosse sind zusätzlich 3/6 % schneller, nachfolgende Fächer warnen
0,72/0,69 Sekunden. Die erste Herzsalve warnt weiterhin 0,85 Sekunden.
Schaden, Bossleben und der begrenzte Brösel-Nachschub wurden dafür nicht erhöht.

Die Vergleichsbuilds erhalten auf Hell nun rund **11,6 Sekunden normalen
Kampf zwischen beiden Prüfungen**. Das Duell dauert etwa 45–47 Sekunden,
auf Normal mit einer Prüfung etwa 26 Sekunden. Der Immunanteil sinkt auf
Hell von etwa 45–56 % auf 28–30 %. Das sind Diagnosewerte, keine menschlichen
Überlebensraten. [Messbedingungen und Vorher/Nachher-Daten](DON_PRESSURE_REWORK.md).

## Aktuell: Brösel auf Hard und Hell

Seit 03.11.2026 ergänzt ein eigener Keks-Leibwächter den normalen Kampf:
**Brösel** verfolgt Denti, kündigt einen festen Vorstoß an und schlägt danach
auf eine ebenfalls fest angekündigte Fläche. Auf Hard gibt es einen Schlag,
auf Hell zwei einzeln gewarnte Schläge. Es bleibt höchstens ein Brösel pro Don
gleichzeitig aktiv; maximal zwei auf Hard bzw. drei auf Hell im gesamten Kampf.
Der erste Ruf folgt nach vier Sekunden Kampfzeit, Ersatz frühestens
nach zwölf weiteren Kampfsekunden ohne lebenden Leibwächter.

Brösel bleibt während Gesundheitswechseln, Herzprüfungen und dem
Gegenangriffsfenster aktiv und angreifbar. Bereits angekündigte Vorstöße und
Schläge laufen weiter; der Phasenwechsel des Dons setzt sie nicht zurück.
Seine Namensleiste bleibt normal sichtbar. Erst beim Tod des Dons verschwindet
er. Es gibt keine zusätzlichen Beutedrops und keinen zweiten für den
Wellenabschluss nötigen Hauptboss. Die Ruf- und Ersatzzeiten laufen auch
während der Spezialphasen weiter.

Sein Burstbudget verhindert sofortige Kills und lädt während des gesamten
Kampfes nach. Die violette Namensleiste verwendet die Miniboss-
Anzeige. Die neue eigene gemalte Grafik und der finale Prompt liegen unter
`assets/enemies/caramel_enforcer/` (eingebautes Imagegen).

Zusätzlich lädt Don Karamellos normales Schadensbudget auf Hard um Faktor 1,25,
auf Hell um Faktor 1,7 langsamer nach. Easy und Normal kommen weiterhin
ohne Brösel aus. Die Zahl und der Abstand der Herzprüfungen stehen oben.
Version-4-Spielstände behalten ihre Herzprüfungen, erhalten während eines
laufenden alten Kampfes aber keinen unangekündigten Leibwächter.

`tests/caramel_enforcer.gd` prüft Einzel-/Doppelschläge, feste Warnungen,
verlangsamte Fluchtwege gegen die Kombination mit Bomben/Fächern in allen vier
Ecken, aktive Ritualphasen, begrenzte Verstärkungen, echtes Save/Resume und Aufräumen.
`tests/extended/caramel_enforcer_combat.gd` vergleicht vollständige Hell-Kämpfe mit realen
automatischen Nah-/Fernwaffen und Spielerphysik. Der Pilot bleibt am Don und
reagiert nur auf Herzaufgaben. Mit 10000 diagnostischen HP misst er Druck,
keine menschliche Überlebensbalance. Messwerte:
`.godot/caramel_enforcer_combat.json`; native Vorschauen:
`.godot/caramel_enforcer_preview/`.

Die folgenden Abschnitte und Messungen dokumentieren frühere Ausbaustufen.

Früherer Prinzenstand: [Bombenfrequenz nach Schwierigkeit](PRINCE_BOMB_FREQUENCY.md) – Hell mit doppeltem Wurftakt innerhalb der Serie, weiterhin 1,1 s Vorwarnung je Bombe. Die älteren Messungen unten liegen vor dieser Taktänderung.

Aktuell seit 31.10.: weniger Basisleben, kürzere Pausen und stärkeres Nachsetzen. Die gültigen Änderungen, alle vier Schwierigkeiten und der neue Vergleich stehen in [BOSS_AGGRESSION.md](BOSS_AGGRESSION.md). Die folgenden Detailwerte und älteren Aufnahmen dokumentieren den vorherigen Ausbau.

Stand 30.10.2026. Eigenständiger spielbarer Prinz-Encounter mit drei Angriffsabläufen für Welle 10,
Story und Endlos. Schwierigkeit skaliert jetzt auch Bewegung, Aktionsmenge
und Projektile. Die neue kurze Bomben-/Fächer-Verkettung, engeres Nachsetzen
und begrenzter Vorhalt sind im [aktuellen Druckvergleich](ROYAL_PRESSURE_BALANCE.md)
gemessen. Graf, König und Imperator verwenden dieselben gemeinsamen Druckfaktoren.
Die alte Prinz-Grafik bleibt als Original erhalten.

## Figur

Ein selbstgefälliger Karamellprinz steckt in einem breiten Kupferkessel. Seine
Zuckergusskrone, große Kelle und Zuckergranate ergeben eine andere Silhouette
als der Umhang-Graf. Fünf Bone2D-Gelenke bewegen Körper, beide Arme und Füße.
Alle gemalten Teile werden proportional skaliert und nur als starre Teile
gedreht/versetzt; Gesicht und Kessel werden nicht verzerrt. Die Animation wird
aus demselben Timer wie Wurf und Warnung abgetastet, nicht unabhängig abgespielt.

Die generierten Teile liegen in
`assets/enemies/prince_caramel/parts.png` (1254×1254, RGBA, Mipmaps).
`prince_caramel_art.gd` wählt gecachte AtlasTexture-Ausschnitte aus dem
unveränderten Original. Das native Rig-Porträt für Storydialog und Ressource
liegt in `assets/enemies/prince_caramel/portrait.png` (384×384).
[Generierung, Referenzen und vollständiger Prompt](concepts/prince-caramel-art.md).

## Drei Angriffsabläufe

Vor dem Ausbau wurden die Ideen für Prinz, König und Imperator zusammen gelesen
und zu unterscheidbaren Repertoires ausgearbeitet:
[Bedeutung der Angriffe und Eskalation aller drei Bosse](BOSS_ATTACK_DIRECTION.md).
Die ursprünglichen Entwürfe wurden inzwischen in eigene Königs-/Imperator-Encounter umgesetzt.

Die Reihenfolge im Prinz-Profil ist Bombenfolge → Herzfächer → Zuckerrausch.
Alle drei sind bereits in Phase 1 verfügbar. Jede beendete oder durch eine
Gesundheitsphase abgebrochene Folge gibt an die nächste weiter. Das Repertoire
wird nicht nach jedem Phasenwechsel wieder auf dieselbe Bombe zurückgesetzt.

Ab der stufenabhängigen Kombophase folgt auf die letzte Bombe ohne volle
Erholung direkt eine kurze, vollständig angekündigte Fächerfolge. Die bereits
gefallenen Pfützen bleiben relevant. Der sonst folgende separate Fächerblock
wird dabei verbraucht, damit als nächstes der Zuckerrausch folgt. Neue Bomben-
und Fächerblöcke sind auf jeweils drei Aktionen begrenzt, der angehängte Fächer
auf höchstens zwei Salven. Jede einzelne Zielwahl bleibt bis zur Freigabe fest.

Die folgende Basistabelle gilt für Normal:

| Ablauf | Vorwarnung / Aktion | Phase 1 / 2 / 3 |
| --- | --- | --- |
| Bomben | 0,50 s Ausholen + 0,60 s Flug je Bombe | 2 / 3 / 3 Würfe |
| Herzfächer | 0,85 s Vorbereitung, 0,22 s Abwurf; weitere Salve mit 0,75 s neuer Warnung | 5 / 7 / 9 Herzen; 1 / 2 / 2 Salven |
| Zuckerrausch | 0,90 s feste Lichtbahn, 0,45 s Bewegung über höchstens 255 Einheiten | gleiche faire Warnzeit und Strecke |
| Herzkranz nach Zuckerrausch | 0,80 s eigene Vorbereitung; 0,25 s Freigabe | 12 / 14 / 16 mögliche Strahlen, vollständiger Ring ohne Aussparung |

Der Fächer verwendet genau die vorher angekündigten Richtungen. Die zweite
Salve zielt neu und wird um einen halben Strahlabstand versetzt angekündigt.
Ein angehobenes Karamellherz, eine vorgebeugte Ansturmhaltung und die weit
geöffnete Kranzhaltung unterscheiden sich auch in den fünf Gelenken des Rigs.
Der Herzkranz feuert gleichmäßig in alle Richtungen. Seine Rotation hängt
nur vom Ablaufzähler ab, nicht von Dentis Position. Kein Schuss wird für
Denti ausgelassen und es gibt keine goldene Sicherheitsmarkierung.

Die Herzgeschosse lesen das vorhandene generierte Herzmotiv aus Atlaszelle 8.
Sie sind 30 Einheiten breit, haben Radius 10 plus Dentis Körperradius, fliegen
auf Normal mit 245 Einheiten/s und laufen nach 3 s aus. Maximal 28 pro Prinz
auf Normal, 42 auf Hard und 56 auf Hell; zwei Prinzen behalten getrennte
Projektilbudgets und koordinieren den Beginn ihrer Angriffe. Eine Zeichenebene pro Boss stellt
alle Herzen oberhalb der Figuren dar, nicht ein neuer Szenenknoten pro Herz.
Schaden verwendet 55 % des bestehenden Boss-Angriffsschadens. Kollisionsweg,
Launchzeitpunkt und Dash-Ende werden relativ zueinander geprüft.

Beim Zuckerrausch stimmen Bodenbahn, Bewegung und Körpertreffer überein.
Die Bahn bleibt fest. Die Dash-Kollision berücksichtigt den bewegten Prinzen
auch dann, wenn er von außerhalb der ursprünglichen Suchstrecke hineinläuft.
Ein Rush-Kontakt und seine Pause werden mit gespeichert, damit Fortsetzen
keinen bereits verrechneten Kontakt noch einmal verursacht.

## Schwierigkeit: Easy, Normal, Hard und Hell

Eine eigene Profilkopie pro Boss kombiniert die Bossdaten mit der gewählten
Difficulty-Ressource. Vorwarnungen, Bombenflugzeit, Projektilradius und Laufzeit
bleiben erhalten. Schwierigkeitsgrade skalieren Aktionen und Bewegung zusätzlich
zu den bereits bestehenden Lebens-/Schadens-/Verteidigungskurven.

| Eigenschaft | Easy | Normal | Hard | Hell |
| --- | --- | --- | --- | --- |
| Bomben je Folge, Gesundheitsphasen 1 / 2 / 3 | 1 / 2 / 2 | 2 / 3 / 3 | 3 / 3 / 3 | 3 / 3 / 3 |
| Herzen je Fächer | 3 / 5 / 7 | 5 / 7 / 9 | 7 / 9 / 11 | 9 / 11 / 13 |
| Fächersalven je Folge | 1 / 1 / 1 | 1 / 2 / 2 | 2 / 3 / 3 | 3 / 3 / 3 |
| Bomben-/Fächer-Kombination ab Gesundheitsphase | 3 | 2 | 1 | 1 |
| Vorhalt bei Fächer-Zielwahl, höchstens 90 px | 0 s | 0 s | 0,25 s | 0,50 s |
| Zielabstand beim Nachsetzen für Fächer | 300 px | 300 px | 260 px | 220 px |
| Herzgeschwindigkeit | 220,5 | 245 | 274,4 | 313,6 |
| Herzkränze nach Ansturm | 1 | 1 | 1 | 2 |
| Tatsächliche Geschosse je vollständigem Kranz | 8 / 10 / 12 | 12 / 14 / 16 | 16 / 18 / 20 | 20 / 22 / 24 |
| Maximale Ansturmstrecke | 229,5 | 255 | 285,6 | 344,25 |
| Erholung nach Folge | 1,38 s | 1,15 s | 0,92 s | 0,6325 s |
| Kochposition suchen | 0,78 s | 0,65 s | 0,52 s | 0,3575 s |
| Zusätzlicher Boss-Bewegungsfaktor | 0,9 | 1 | 1,12 | 1,35 |
| Bewegung zwischen Salven relativ zur Positionierung | keine | 0,45 | 0,8 | 1,15 |
| Spätere Graf-Schlagfolge | 2 | 3 | 4 | 5 |

Ab Normal bewegt sich der Prinz zwischen Würfen und Salven sowie nach zunächst
0,30 s stationärer Erholung. Er plant seitliche Positionswechsel und läuft
nicht durch Denti. Warnungen fixieren weiter den Ursprung und die Schussbahnen.
Hard/Hell schließen vor Fächern enger auf. Der Vorhalt wird ausschließlich beim
Warnbeginn aus Dentis Bewegung abgeleitet; danach folgen die Strahlen nicht nach.

Bereits gewarnte längere Bomben-/Salvenfolgen aus älteren Saves werden weiterhin
vollständig geladen, einschließlich fünfter Bombe und vierter Hell-Salve.
Die bestehende `FOLLOWUP`-Phase speichert auch den Übergang zum angehängten Fächer.

Fächer besitzen durchgehend gleichmäßige 18°-Abstände. Es werden keine
zusätzlichen Strahlen erzeugt und anschließend für eine freie Gasse entfernt.
Beide Herzkränze sind vollständige Kreise; der zweite auf Hell ist um einen
halben Geschossabstand versetzt. Seine Rotation folgt nicht dem Spieler.
Ausweichen erfolgt über Bewegung, Abstand, normale Geschossabstände und Timing.
Auch die bisherigen Phasenringe von König/Imperator sind vollständig und
haben keine auf Denti ausgerichtete ausgesparte Gasse mehr. Warnstrahlen
entsprechen ihren tatsächlichen vollständigen Verteilungen.

Graf, König und Imperator verwenden dieselben gemeinsamen Bewegungs-,
Erholungs- und Projektilfaktoren. Beim Grafen skalieren die Schlagfolgen
auch nach unten auf Easy. Beim König/Imperator wachsen sowohl die Anzahl
aufeinanderfolgender Salven als auch die Geschosszahl im einzelnen Ring.
Ältere gespeicherte längere Easy-Folgen dürfen ihre bereits angekündigten
Schritte beenden; neue Folgen verwenden die neue Stufung.

### Messung und Grenzen

Die folgenden Messwerte und Testläufe beschreiben den Stand vom 21.10.2026.
Den aktuellen Vorher-/Nachher-Vergleich enthält die [Messung vom 30.10.](ROYAL_PRESSURE_BALANCE.md).

Im 40-s-Vergleich mit stationärem unbewaffnetem Ziel, zweiter Gesundheitsphase
und ohne Adds ergeben Easy/Normal/Hard/Hell **45 / 84 / 99 / 176** Herzen,
**17 / 21 / 24 / 27** Warnungen und **1646,9 / 2191,6 / 2509,8 / 3308,8**
zurückgelegte Einheiten. Jede Stufe erhöht tatsächliche Aktions-, Projektil-
und Bewegungsmenge. [Methode und Rohdaten](boss_difficulty_pressure_measurements.json).

`tests/boss_difficulty_pressure.gd` prüft alle vier Stufen, vollständige
positionsunabhängige Ringe, feste Warnungen, verlangsamte Eckrouten gegen
Hell-Fächer und gegen beide vollständigen Ringe auf allen Schwierigkeiten.
Beim versetzten zweiten Ring wartet die getestete Bewegung erst den ersten
Ring ab und wechselt dann in den nächsten regulären Geschossabstand. Es wird
keine zusätzliche Lücke in den Angriff gebaut. Weitere Prüfungen betreffen
shared Ressourcen, zwei Prinzen, generische Boss-Charges/-Geschosse und echtes
Fortsetzen mit vier Salven und mehr als 28 fliegenden Herzen.

Gesamtlauf **127/127**: `.godot/test_runs/20261021-000151-63efa23b`.
Die zusätzliche Eckroutenprüfung vollständiger Ringe anschließend bestanden:
`.godot/test_runs/20261021-000453-2c045173`. Abschließende sechs
Encounter-/Projektil-/Warnprüfungen: **6/6** in
`.godot/test_runs/20261021-000814-513f1dc0`.

Ganze Wellen mit echten Builds, Touch, Endlos-Doppelboss und Web-Framerate
bleiben menschlich zu prüfen. Die strukturelle Druckmessung ist keine
menschliche Schwierigkeitsbewertung oder Balancefreigabe. Im separaten
120-Roh-DPS-Modell bleibt vorsichtiger Hell-Nahkampf nach 90 s unvollendet;
das ist ein offener Reichweiten-/Balancepunkt und keine gemessene Kill-Zeit.
[Hell-Rohdaten](prince_caramel_hell_measurements.json).

## Bombenfolge im Detail

Die folgenden Zeitangaben gelten für Normal.

1. Der Prinz sucht vor der Serie kurz eine Kochposition. Der Wunschabstand
   beträgt höchstens 300 Einheiten; Nähe wird nicht ständig durch Flucht auf
   volle Wurfweite aufgehoben. Auf schmalen Displays nutzt er sichtbaren Raum
   oberhalb/unterhalb Dentis. Er beginnt eine Serie erst im sichtbaren Bereich.
2. Die Einschlagstelle wird festgelegt und sofort als warme Glutmarkierung
   ohne geometrischen Kreisrand sichtbar. Nach 0,50 s Ausholen startet die
   Zuckerbombe aus der tatsächlichen Position der Kelle.
3. Der sichtbare Bogenflug dauert 0,60 s. Erst bei der Landung gibt es einen
   einzelnen Einschlagtreffer mit Radius 96 plus Dentis Körperradius. Lange
   Frames und ein Dash werden am tatsächlichen Landungszeitpunkt geprüft.
4. Nach 0,28 s Abstand wird neu gezielt. Der zweite Wurf berücksichtigt
   Dentis Bewegungsrichtung: 0,8 s Vorhalt, höchstens 180 Einheiten, zusätzlich
   auf den sichtbaren Bereich begrenzt. Diese Stelle bleibt anschließend fest.
   Es gibt keine nachführende Bombe. Die erste Phase hat zwei Würfe, spätere
   Gesundheitsphasen drei. Jede Bombe erhält die volle Vorwarn- und Flugzeit.
5. Ab Gesundheitsphase 2 geht die Serie nach dem kurzen Wurfabstand direkt in
   den vollständig angekündigten Fächer über. Nach einer beendeten Folge gelten
   1,15 s Erholung, davon zunächst 0,30 s stationär; danach darf er sich wieder
   bewegen. Vor der nächsten Folge liegen 0,65 s Positionierung. Entzündung
   verkürzt nur Erholung/Anlauf bis maximal Faktor 1,4; Warnung und Flug bleiben gleich lang.

Es gibt keine zusätzlichen HP und keine alten generischen Charge-/HP-Ringsalven
für den Prinzen. Der bestehende Schmelzschutz, die Gesundheitsphasen und deren
begrenzte Verstärkungen bleiben. Ein Phasenwechsel verwirft eine angekündigte
oder fliegende Bombe, Herzsalve oder einen Ansturm sicher; vorhandenes Karamell läuft weiter regulär aus.

## Karamell und faire Wege

Nach dem Einschlag bleibt eine organisch gemalte, ruhige bernsteinfarbene
Pfütze. Sie verursacht keinen Dauerschaden, sondern setzt normale Bewegung
innerhalb ihrer flachen Grundfläche auf 72 %. Überlappungen multiplizieren
den Effekt nicht. PlayerStats, Wurzelkraft, Dashkosten und Dashstrecke werden
nicht verändert. Ein Dash bietet weiterhin keine zusätzliche Unverwundbarkeit.

Der volle Pfützenabdruck ist ungefähr 208×108 Einheiten groß, entsprechend
dem proportional dargestellten Gemälde. Die Abfrage verwendet dieselbe flache
Ellipse statt eines unsichtbar größeren Kreises. Der Rand verblasst in den
letzten 0,75 s. Jede Pfütze endet nach genau 5 s; höchstens vier existieren
gleichzeitig, auch bei zwei Prinzen zusammen. Bei Bedarf verschwindet die
älteste. Zwei Prinzen reservieren ihre aktiven Folgen gegeneinander. Ein zweiter wartet auch ab, solange die Herzen des ersten noch fliegen.
Pfützen sind keine blockierenden Wände und keine zusätzlichen Gegner.

Bei Tod/Entfernen des Bosses verschwinden seine ausstehenden Bomben, Herzen und Felder.
Kampfpausen frieren die gesamte Uhr ein. Speichern erhält Wurfzustand,
anvisierten Ort, Flugursprung, Restzeit, Angriffstyp, Serienindex, angekündigte Strahlen, Ansturm-Endpunkt, Herzpositionen/-geschwindigkeiten und sämtliche Feldlaufzeiten.
Alte Prinz-Saves ohne diesen Zustand beginnen mit einem sicheren neuen Anlauf.

Zerstörbare Zuckerkerne aus der Roadmap sind ausdrücklich eine spätere
Erweiterung. Das bereits generierte Kern-/Herzmotiv wird jetzt ausdrücklich als Projektil verwendet. Speicherformat 2 erhält die neuen Angriffe; Version-1-Saves beenden ihre bereits angekündigte Bombenfolge ohne sofortigen neuen Angriff.

## Prüfung und Grenzen

Für die neuen Verkettungen, 360 geprüften Eckfälle beider überarbeiteten Bosse
und die drei tatsächlichen Neuladungen gilt die [Prüfung vom 30.10.](ROYAL_PRESSURE_BALANCE.md).
Die folgende Testhistorie beschreibt den ursprünglichen Ausbau.

Der vollständige Lauf mit dem neuen Repertoire bestand mit **126/126 Tests**
in `.godot/test_runs/20261020-232156-d88a815e`. Danach wurde die native
Koordinatenübergabe der Rush-Warnung visuell korrigiert und die Aufnahme erneuert.

`tests/prince_attack_variants.gd` prüft alle drei Angriffe ohne Phasenfreischaltung,
angekündigte Strahlen, neue Vorwarnung der Folgesalve, zeitkorrekten Projektilstart
in langen Frames, verbrauchte Herzen, Dash-Sweeps und Launch nach Dash-Ende,
Rushbahn/Körperkontakt, dessen Save/Resume, vollständige Kranzverteilung, sämtliche
Speicherzustände, Pause, Tod, Budget sowie echtes Fortsetzen mit fliegenden Herzen.
Für jede Fächerstufe wird von allen vier Ecken eine schadensfreie Route mit
ständig auf 72 % verlangsamtem Grundtempo gesucht, ohne durch den Boss zu laufen.

`tests/caramel_encounter.gd` prüft Integration, proportionale Gelenkposen,
feste Ziele/Vorhaltgrenze, vollständige Warnung, einmaligen Einschlag,
zeitgenaue Dash-Treffer und Dash-Ende, sichere Eckrouten auch mit Verlangsamung,
keine gestapelte Verlangsamung, stehende Erholung, Budget und Ablauf bei zwei
Prinzen, Pause, Phasenabbruch, Tod, Legacy-Saves, ungültige Speicherdaten,
Snapshot-Roundtrips und echtes Speichern/Fortsetzen während eines Flugs.
Eine mobile Prüfung verhindert den Start eines außerhalb des Bildes wartenden Prinzen.

`tools/measure_caramel_prince.gd` vergleicht den alten generischen Ablauf und
das neue Repertoire isoliert in Welle 10 mit 120 Roh-DPS. Alle drei
Angriffstypen werden in den neuen Messfällen tatsächlich beobachtet, maximal
18 Herzen und drei Bodenfelder gleichzeitig. Fernkampf benötigt ungefähr
36 s, die vorsichtige Nahkampfreaktion etwa 54,4 s. Beide einfachen
Reaktionsmodelle erhalten inzwischen Schaden (45,7 beziehungsweise 114,3). Gleichmäßiges Kreisen wird getroffen. Das längere
Nahkampfmodell ist ein offener Balancepunkt, keine neue feste Mindestkampfzeit.
Die Bewegungsmodelle sind einfache Reaktionen, keine optimalen menschlichen
Spieler. Ein nicht gewonnener 90-s-Fall ist ausdrücklich keine Kill-Zeit.
[Rohdaten und genaue Methode](prince_caramel_measurements.json).

Diese Werte sind keine Balancefreigabe. Ganze Bosswelle, echte Waffen/Builds,
Touch, zwei Bosse mit normalen Gegnern und Web-Framerate müssen menschlich
gespielt werden. Es gibt keine neue Laufzeit-Bilderzeugung: Flächen und
Flugbombe sind Ausschnitte derselben vorbereiteten Grafik. Die GPU-Kosten
des vollständigen Kampfes auf Mobilgeräten sind noch nicht vermessen.

## Vorschau reproduzieren

`tools/preview_caramel_prince.gd` erzeugt native Desktop-, Hochkant- und
Querformat-Aufnahmen sowie 18 Sekunden Kampf mit skriptgesteuertem Denti.
`-- --stills-only` erzeugt die Einzelstudien ohne das Video neu aufzunehmen.
`-- --hell` nimmt den Hell-Ablauf in `.godot/caramel_preview_hell` auf;
die Vorschauseite bietet Easy, Normal, Hard und Hell als direkten Vergleich.
`-- --difficulty=easy` beziehungsweise `normal`, `hard` oder `hell` wählt die Aufnahme.
`-- --portrait` rendert das transparente Porträt aus den echten Rig-Teilen.
Die Aufnahmen zeigen keine Waffen und keine normalen Gegner, damit Wurf,
Einschlag und Karamell beurteilt werden können. Die Figur ist im regulären
Bossprofil eingebunden und nicht nur Teil der Vorschauseite.
