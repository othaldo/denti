# Hüter – Schildklasse (Plan)

Entwurf vom **29.11.2026**. **Kern umgesetzt am selben Tag** (Schritt 1 unten,
dazu die drei Skills in einfacher Form). Werte sind Startschätzungen, ein
Spieltest steht aus. Porträt, Laufmodell in acht Richtungen und die sechs
Talentsymbole sind gemalt ([Grafikauftrag](../assets/classes/guardian.prompt.md)).

**Nächster Umbau:** [Schilde als Waffenart – Hüter 2.0](SHIELD_WEAPONS.md)
(Plan vom 30.11.2026). Der Hüter trägt dann nur noch Schilde, jeder Schild deckt
einen eigenen Abschnitt ab.

**Technik:** `scripts/player/guardian_skills.gd` (`GuardianSkills`), registriert in
`ClassSkillRegistry`. Klassen- und Baumdaten erzeugt
`tools/generate_class_roster.py guardian`. Tests: `tests/guardian.gd`. Vorschau
des Schildbogens: `tools/preview_guardian.gd` (schreibt nach
`.godot/guardian_preview/`).

**Umbau nach dem ersten Spieltest (30.11.2026):** Im ersten Test war nicht
erkennbar, was der Schild tut. Er zeigte in Laufrichtung und damit beim
Weglaufen von der Horde weg, Blocks hatten kaum Rückmeldung, und die Last stieg
anfangs zu langsam, um den Schildstoß zu spüren. Geändert:

- **Nur Nahkampfwaffen** (Kontakt und Reichweite), Fernschaden wird nicht angeboten.
- **Der Schild zeigt dahin, wohin Denti schaut:** die angezeigte Blickrichtung der
  Laufgrafik, acht Richtungen, im Stand unverändert. Eine automatische Drehung zum
  nächsten Gegner wurde ausprobiert und verworfen, weil der Schild sich dann
  unvorhersehbar wegdrehte, sobald ein anderer Gegner näher kam.
- **Rückmeldung:** Klang bei jedem Block, „Block“ über Denti (höchstens alle 0,4 s),
  Lastring um Denti mit Markierung bei halber Last, goldenes Leuchten, sobald der
  starke Stoß bereit ist, Krach und kurzes Wackeln beim Deckungsbruch.
- **Feste Last je Angriffsart** statt Anteil am Schaden: Kontakt 10, Geschoss 7,
  Bosssalve 6, Puls 14, Ansturm 22, Boss-Puls 25, Bossangriffe ×1,5. Härte senkt
  den Wert. Die Last sinkt erst nach 2 s Ruhe und langsamer.
- **Schildstoß:** 10 + 63 × Füllstand Grundschaden (Füllstand = Last durch
  Schildstärke), also bei halbem Schild gut viermal so stark wie leer.

Der Abschnitt „Blickrichtung“ weiter unten beschreibt den alten Stand mit
Drehrate; jetzt springt der Schild mit der Grafik in Achtelschritten.

**Abweichungen vom Entwurf:**

- Der volle Baum mit Parade, Modifikatoren und Schlüsselsteinen ist umgesetzt,
  siehe „Talentbaum“ unten.
- Schildblock-Items (Splitterkrone, Bollwerkkrone) lösen beim frontalen Abfangen
  noch nicht aus.
Grundlage sind die [Klassen-Essenz](CLASS_ESSENCE.md) (Verb + Linse + Verzicht)
und der [Talentbaum v3](TALENT_TREE_V3_PLAN.md) mit drei Ästen und je einem
Skill in Reihe 3.

**Idee:** Der Hüter trägt einen Schild vor sich her. Was von vorn kommt, fängt er
ab: Geschosse, Bisse, Anstürme. Jeder abgefangene Treffer lädt den Schild mit
**Last**. Diese Last ist zugleich Risiko und Munition. Mit seinem Schildstoß gibt
er sie als Schaden zurück, und wenn sie überläuft, bricht seine Deckung.

Der Hüter ist die einzige Klasse, die auf Gefahr **zugeht**. Alle anderen Klassen
laufen weg, weichen aus oder lenken um. Der Hüter dreht sich zur Gefahr hin, weil
sein Rücken ungeschützt ist.

## Abgrenzung

| Klasse | Umgang mit Treffern |
| --- | --- |
| Alle Klassen mit Schutz-Ast | Schildladungen verbrauchen sich ungerichtet, Härte senkt alles ein wenig |
| Good Old Molar, Standfest | Stillstand und Schildblock lösen einen Ring aus |
| Frostwächter | Hält die Horde mit Wänden **fern** |
| **Hüter** | Fängt Treffer **gerichtet** ab und muss sich zur Gefahr drehen. Last ist eine Ressource, die man ausreizt |

Überschneidung mit dem Molar: Schmelzwall (Stillstand → Ring, der Geschosse
zerplatzen lässt) liegt nah am Hüter. Wenn der Hüter kommt, sollte der Molar-Ast
Standfest seine Stillstand-Identität schärfen. Der Hüter hat keinen
Stillstand-Bonus, er muss sich drehen und vorrücken. Das ist eine eigene Aufgabe
nach dem Hüter.

## Verb, Linse, Verzicht

| Teil | Inhalt |
| --- | --- |
| **Verb** | Treffer von vorn abfangen, Last sammeln, mit dem Schildstoß entladen. |
| **Linse** | **Härte** (weniger Last je Block), **Schmelz** (mehr Spielraum, wenn die Deckung bricht), Schildladungen als **Rückendeckung**, Schildblock-Items (Splitterkrone, Bollwerkkrone), Rückstoß. |
| **Verzicht** | Rücken und Flanken sind ungeschützt: Solange der Schild steht, machen Treffer außerhalb seines Bogens **doppelten Schaden** (gebrochen: normal). Langsamer (−10 % Bewegung). Kurzer Schildstoß statt Fluchtdash. Bodengefahren kann er nicht abfangen. |

**Hordenablauf:** Zur dichtesten Seite drehen → Treffer abfangen, bis die Last
hoch ist → Schildstoß in die Gruppe → kurz entlasten und neu ausrichten. Wenn er
von mehreren Seiten bedrängt wird, muss er sich herauskämpfen, statt
stehenzubleiben.

## Kernregeln

### Blickrichtung

- Der Schild deckt einen **Frontbogen von etwa 140°** in Blickrichtung ab.
- Die Blickrichtung folgt der **Laufrichtung**, mit einer begrenzten Drehrate
  (etwa eine halbe Drehung in 0,3 s). Im Stand bleibt die letzte Richtung erhalten.
- Das funktioniert mit Tastatur, Gamepad und Touch-Stick gleich. Es gibt keine
  eigene Zieltaste und keine automatische Ausrichtung zum nächsten Gegner, denn
  dann entfiele die Entscheidung.
- Lesbarkeit: Ein halbrunder Schildschein vor Denti zeigt Bogen und Last.
  Bei hoher Last wird er heller und bekommt Risse.

Offene Frage für den Spieltest: Fühlt sich „Rückwärtslaufen = Rücken zur Gefahr“
richtig an? Die Alternative wäre, dass die Blickrichtung beim Rückwärtslaufen
nicht mitdreht. Dann blockt er beim Zurückweichen weiter, dafür wäre er nur halb
so schnell. Die Entscheidung fällt nach dem ersten Prototyp.

### Last und Deckungsbruch

- Jeder abgefangene Treffer gibt Last **im Verhältnis zum abgefangenen Schaden**,
  nicht pro Treffer. Ein Bossangriff wiegt also viel mehr als ein Spuckgeschoss.
  Härte senkt die Last je Block wie den Schaden (`armor_damage_factor`).
- Last sinkt, wenn er etwa 1 s lang nichts abfängt.
- **Volle Last → Deckungsbruch:** Der Schild zerspringt sichtbar, er blockt 2,5 s
  lang nichts und ist kurz verlangsamt. Danach startet die Last bei null.
- Ein abgefangener Treffer macht keinen Schaden, setzt keine Unverwundbarkeit
  (i-Frames) und überträgt **keine Statuseffekte**. Last ist die Kostenseite.

### Schildstoß (ersetzt den Dash)

- Er stößt kurz nach vorn, etwa ein Drittel der normalen Dashstrecke, und kostet
  Wurzelkraft wie ein Dash.
- Er verbraucht die gesamte Last: Kegelschaden und Rückstoß nach vorn, stärker mit
  mehr Last. Ohne Last ist er nur ein schwacher Schubser.
- Während des Stoßes ist er von vorn unangreifbar, nicht aber von hinten.
- Damit kann er sich aus Bodengefahren nur kurz versetzen, nicht weit fliehen.
  Das ist gewollt, Wurzelreserve-Items helfen.

## Wie der Hüter Schaden nimmt

Das ist die wichtigste Regel. Sie muss pro Schadensquelle eindeutig sein. Die
Quellen entsprechen den Telemetrie-Labels aus `player.take_hit()`.

| Quelle (Label) | Beispiele | Von vorn | Von hinten oder seitlich |
| --- | --- | --- | --- |
| Kontakt (`contact`) | Plaque, Brösel, alle Nahkämpfer | **Abgefangen**, Gegner prallt ein Stück zurück, wenig Last | Voller Treffer |
| Ansturm (`charge`, `dash_impact`) | Bakterium, Zahnfleischbeißer, Jagdkeim, Boss-Ansturm | **Parade:** Der Stürmer wird gestoppt und ist kurz benommen, viel Last | Voller Treffer |
| Geschoss (`projectile`) | Säurespucker, Giftkeim, Elite-Geschosse | **Abgefangen**, Geschoss verschwindet, Last nach Schaden | Voller Treffer |
| Bosssalve (`boss_volley`) | Fächer, Ringe, gemalte Salven | **Abgefangen**, aber jedes Geschoss gibt Boss-Last. Eine ganze Salve frontal bricht die Deckung | Voller Treffer |
| Puls (`pulse`, `boss_pulse`) | Zuckerstück-Ring, Boss-Puls | Abgefangen, wenn die Quelle im Frontbogen liegt | Voller Treffer |
| Boden und Fläche (`hazard`, Boss-Felder, Säurepfützen, Bahnen, Urteil) | Korrodon-Säure, Kronengericht, Karamell-Felder | **Nie abfangbar**, ausweichen | Voller Treffer |
| Statusticks (Gift, Blutung …) | Nachwirkung früherer Treffer | Nie abfangbar | Nie abfangbar |

Faustregel für Spieler: **Was fliegt oder läuft, fängt er ab. Was am Boden liegt,
nicht.**

Schildladungen (`shield_charges`) funktionieren wie bei allen Klassen und fangen
den nächsten **nicht** abgefangenen Treffer ab, also meist einen von hinten. Dazu
zählt das Ausweichen über Zahnflutsch. Deshalb sind Fluorid-Items für ihn
Rückendeckung und kein doppelter Schutz.

### Gegen Gegner ohne Geschosse

Die meisten Gegner im Spiel sind Nahkämpfer oder Stürmer. Für sie gilt dasselbe
Prinzip wie für Geschosse:

- **Nahkämpfer** prallen von vorn ab. Eine Horde vor ihm füllt die Last
  gleichmäßig, eine Horde rundherum trifft ihn in den Rücken. Er muss sich also
  so stellen, dass die Horde von einer Seite kommt, zum Beispiel am Arenarand oder
  in einer Ecke. Diese Stellung kann ihn aber auch einsperren.
- **Stürmer** sind seine Paradegegner. Ein angekündigter Ansturm, der frontal
  getroffen wird, macht den Stürmer benommen. Das ist der lesbarste Skillmoment
  der Klasse.

### Gegen Bosse

- **Bosse sind nie benommen.** Eine parierte Boss-Attacke öffnet stattdessen eine
  **Blöße**: 2 s lang +20 % Waffenschaden auf diesen Boss, höchstens alle 6 s.
- **Bosssalven** kann er frontal abfangen, aber nicht ganz. Eine volle Salve
  bringt ihn an den Deckungsbruch, und dann trifft ihn der Rest. Er fängt also
  den gefährlichsten Teil ab und weicht dem übrigen aus.
- **Bodenmechaniken** der Bosse (Säurefelder, Bahnen, Urteil, Karamellküche)
  bleiben Ausweichmechaniken. Er hat keine Ausnahme.
- Vorab je Boss prüfen: Korrodons Strahlumlenkung, Don Karamellos Herzsalven und
  die Kronengericht-Vasallen. Wo eine Bossmechanik ein bestimmtes Verhalten
  verlangt, hat sie Vorrang. Der Hüter darf sie nicht aushebeln.

## Talentbaum: drei Äste (umgesetzt 30.11.2026)

Der Schild startet schwach: Stärke 70 Last (etwa sieben Bisse), 3,5 s Reparatur
nach einem Bruch, langsame Erholung (10 Last/s nach 2 s Ruhe). Der starke Stoß
gilt ab halber Stärke, der Erdstoß ab vier Fünfteln; beide Schwellen wachsen mit
der Stärke mit. Der Vorhut-Ast macht aus dem Schild einen, der mit dem Run wächst;
die anderen Äste lassen ihn empfindlich, schlagen aber härter zurück.

### 1. Spiegel – zurückschlagen

| Reihe | Knoten | Wirkung |
| --- | --- | --- |
| 0 | Breiter Schild (2) | breiterer Schildbogen |
| 1 | Parade | abgefangener Ansturm: Stürmer taumelt 1 s; Boss zeigt 2 s eine Blöße (+20 % Waffenschaden), höchstens alle 6 s |
| 3 | **Spiegelschild** | Geschosse fliegen zum nächsten Gegner vorn zurück, Nahkämpfer erleiden Rückschlag |
| 4 | Hochglanz | Spiegelschuss trifft auch den nächsten Gegner dahinter |
| 4 | Kopfjäger | Spiegelschüsse bevorzugen Eliten und Bosse |
| 4 | Splitterkante | Rückschlag trifft Nachbarn des Angreifers mit halbem Schaden |
| 5 | Spiegelwand | Spiegel- und Rückschlagschaden doppelt, 30 % mehr Last je Block |

### 2. Stampfer – bis kurz vor dem Bruch

| Reihe | Knoten | Wirkung |
| --- | --- | --- |
| 0 | Schwerer Stoß (3) | Schildstoß +20 % je Rang |
| 1 | Weiter Stoß | größere Reichweite, breiterer Kegel |
| 3 | **Erdstoß** | Stoß ab vier Fünfteln Last trifft rundherum, +50 % |
| 4 | Nachbeben | 0,5 s später eine zweite Welle mit halbem Schaden |
| 4 | Frühes Beben | Erdstoß schon ab drei Fünfteln |
| 4 | Atempause | Erdstoß heilt 1 je getroffenem Gegner, höchstens 8 |
| 5 | Zerreißprobe | Last sinkt nicht mehr von selbst; Schildstoß +50 % |

### 3. Vorhut – Schildpflege und Vorrücken

| Reihe | Knoten | Wirkung |
| --- | --- | --- |
| 0 | Zähe Deckung (3) | Last sinkt je Rang 30 % schneller |
| 1 | Dicker Schmelz (3) | +15 Schildstärke je Rang |
| 2 | Schnelle Reparatur (2) | Reparatur 0,6 s kürzer je Rang (mindestens 1,5 s) |
| 3 | **Ramme** | Gegner vor sich herschieben, Aufprallschaden, halbe Last |
| 4 | Schneepflug | Ramme schiebt 60 % weiter, größerer Aufprallkreis |
| 4 | Sturmlauf | nach einer Ramme 2 s +10 % Bewegung |
| 4 | Rückendeckung | ein Treffer von hinten macht halben statt doppelten Schaden, höchstens alle 8 s |
| 5 | Unaufhaltsam | +10 % Bewegung (hebt den Klassenmalus auf), Reparatur doppelt so lang |

Reihen 0 bis 5 enthalten außerdem Attribute und freie Wurzeln wie bei den anderen
Klassen. Fernschaden kommt im Baum nicht vor, der Hüter trägt nur Nahkampfwaffen.

## Prüfung, ob die Klasse anders spielt

Für den Spieltest und die Kampf-Telemetrie (`telemetry.record_hit_damage` nach
`hit_source`, Probes wie `tools/projectile_pressure_probe.gd`) auswerten:

- Anteil abgefangener Treffer nach Quelle: Wird alles nur von vorn abgefangen
  (zu leicht) oder fast nichts (Bogen zu klein)?
- Deckungsbrüche je Welle und Schaden in den 2,5 s danach.
- Erlittener Schaden nach Quelle im Vergleich zum Molar auf denselben Wellen:
  Bodenschaden sollte beim Hüter den größten Anteil haben.
- Boss-Kampfdauer mit Blöße: Sie darf das Ziel von „mehrere zehn Sekunden“ nicht
  unterbieten.
- Menschlicher Spieltest: Dreht man sich zur Gefahr hin, oder läuft man wie mit
  jeder anderen Klasse weg?

## Technische Ansatzpunkte

- **Trefferrichtung fehlt:** `Player.take_hit()` und `take_contact_hit()` kennen
  heute nur Betrag, Status und Label. Der Hüter braucht die Herkunft. Das wäre ein
  optionaler Parameter `from_position` an allen Aufrufern: Kontakt in `enemy.gd`,
  `acid_projectile.gd`, Puls, Boss-Volleys. Ohne Herkunft gilt ein Treffer als
  nicht abfangbar, also sind Bodengefahren automatisch richtig.
- Quellen in zwei Gruppen einteilen, **abfangbar** und **nie abfangbar**, als Daten
  und nicht als verstreute Label-Vergleiche.
- Abfangen vor `stats.take_damage()` prüfen, damit Ausweichen und Schildladungen
  nur für nicht abgefangene Treffer gelten.
- Neues `ClassSkillModule` (`guardian_skills.gd`) für Blickrichtung, Last,
  Schildstoß, Parade und Blöße. Registrierung in `ClassSkillRegistry`, Daten über
  `tools/generate_class_roster.py`.
- Spiegel bei Bosssalven: `boss_painted_volley.gd` und `caramel_heart_volley.gd`
  zeichnen Geschosse als Batch und nicht als Knoten. Reflexion braucht dort einen
  eigenen Weg, etwa als Spielergeschoss aus dem Pool. Erst nach dem Kern klären.
- Schildblock-Items (Splitterkrone, Bollwerkkrone) bei frontalem Abfangen auslösen,
  aber gedrosselt auf höchstens einmal je 0,5 s, sonst explodieren sie im
  Geschossregen.
- Spielstand: Last, Deckungsbruch-Timer und Blickrichtung speichern.

## Umsetzung in Schritten

1. **Kern ohne Baum:** Trefferrichtung, Frontbogen, Last, Deckungsbruch,
   Schildstoß, Schildschein. Tests: frontal abgefangen, von hinten getroffen,
   Bodengefahr nie abgefangen, Statuseffekte nicht übertragen, Bruch nach voller
   Last.
2. **Spieltest Kern:** Welle 1–10 und ein Boss. Danach Bogen, Drehrate und Last
   justieren, und die Frage zum Rückwärtslaufen entscheiden.
3. **Parade und Blöße** gegen Stürmer und Bosse, mit Tests für „Boss nie benommen“
   und den Blöße-Cooldown.
4. **Drei Skills (Reihe 3)**, danach die übrigen Knoten.
5. Porträt und Talentsymbole bei Codex beauftragen, Freischaltung und
   Achievements.
6. Danach: Molar-Ast Standfest abgrenzen.
