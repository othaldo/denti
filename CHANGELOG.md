# Patchnote-Historie

Die Versionsnummer wird zentral in `project.godot` gepflegt und im Hauptmenü angezeigt. 0.1.0 wurde rückblickend anhand der Git-Historie dokumentiert; 0.2.0 bündelt die seitdem entstandenen Änderungen. Die Einträge beschreiben implementierte Funktionen. Weitere Pläne stehen in der [Roadmap](docs/ROADMAP.md).

## Unveröffentlicht

## 0.17.0 — 05.12.2026

- **Wellenthemen:** Jede normale Welle würfelt eines von 13 Themen, etwa Ansturm, Kariesnester, Krümelsturm, Zahnstein-Garde, Belagerung oder Zahnseide-Netz. Gegner kommen als Ringe mit Lücke, Zangen, angekündigte Stampeden, Gruppen und Fadenpaare. Was im Bild entsteht, wird vorher markiert. Nach der Mitte gibt es eine kurze Atempause, am Ende einen Schlussansturm. Beute hängt nicht vom Thema ab. [Details](docs/WAVE_THEMES.md).

- **Sieben neue Gegner:** Kariesnest ruft Plaque herbei, Zuckerwürfel zerfällt in Krümel, Zahnstein-Panzer schützt seine Nachbarn, Kariesraupe wächst ohne Treffer, Brause-Blase explodiert mit Vorwarnung, und Zahnseide-Spanner spannen paarweise einen schneidenden Faden.

- **Assassine:** Nach jedem Dash bleibt er kurz vor Kontaktschaden geschützt. Wer durch eine Gruppe dasht, wird nicht mehr am Landepunkt erwischt.

- **Honorar und Wirtschaftsitems:** Der neue Wert Honorar zahlt nach jeder Welle Münzen aus und wächst dabei. Sieben neue Items rund um Honorar, Rabatte, Verkaufswert und Münzen durch kritische Kills.

- **Shoppreise:** Höhere Waffenstufen und seltene Items kosten spürbar mehr, Rerolls werden mit den Wellen teurer.

- **Elemente wandeln den Schaden um:** Eine Elementverzauberung macht den gesamten Waffenschaden zu diesem Element. Jeder Treffer zeigt nur noch eine Zahl in der Elementfarbe, Resistenzen und Schwächen gelten für den ganzen Treffer, und die Schadensart der Waffe wechselt mit. Wasserwaffen mit Wasser und Leiter mit Elektro behalten ihr Aussehen. [Details](docs/ELEMENT_CONVERSION.md).

- **Effekte vollständig sichtbar:** Shopkarten, Details und Dentipedia zeigen jeden Waffen- und Itemeffekt als eigene Zeile, Kosten und Nachteile zuletzt in Korallrot.

## 0.16.1 — 05.12.2026

- **Musik im Browser springt nicht mehr zurück:** Im Web-Build wiederholte die Arena-Musik ab Welle 2 nach einigen Sekunden immer wieder dasselbe Stück wie eine hängende Schallplatte. Tracks laufen jetzt lückenlos in ihrer Schleife.

## 0.16.0 — 04.12.2026

- **Bonusheft für neue Talent-Runs:** Nach einer Welle zeigt das Heft die verdienten Stempel und den Wellenbericht. Blasse Kronen markieren die kommenden Bosswellen.
- **Wellenabschluss in der Arena:** Shop, Talentbaum und Verzauberungen sind vom Hub aus erreichbar. Die nächste Welle lässt sich direkt starten. Offene Talent- und Verzauberungspunkte können mitgenommen werden.

## 0.15.0 — 01.12.2026

- **Neue Klasse: Galvanist.** Laufen lädt seine Spannung, der Dash entlädt sie als Ring aus Funken, die über den Boden kriechen. Jeder Treffer seiner Waffen springt von Gegner zu Gegner, ganz ohne Wasser. Volle Spannung macht ihn schneller, doch wer sie zu lange hält, bekommt einen Kurzschluss ab. Talentbaum mit drei Ästen (Funkenkriecher, Kettenblitz, Spannung). Freigeschaltet durch einen Run ab Welle 15 mit einer Elektro-Verzauberung. [Details](docs/CLASS_GALVANIST.md).

- **Leiter als neue Waffenart:** Pulpentester (Kettenblitz), Ionenbürste (kriechende Funken), Elektrotom (Lichtbogen), Apex-Lokator (Einschlag von oben), Iontophorese (Statikfeld), Kugelblitz, Goldelektrode (Blitzkills bringen Münzen) und Brausebatterie (starker Blitz, kostet Leben). Jeder Leiter hat beim Galvanisten eine eigene Eigenheit. Andere Klassen bekommen einen Leiter nach einem Sieg auf Welle 20 mit dem Galvanisten, der ihn trägt. Kettenitems und Leitlack wirken jetzt auch auf Elektro.

- **Sechs neue Relikte:** Wurzelhebel, Bruchzement und Schmelzpflaster für Schildbuilds, Funkenglas, Teslaspule und Erdungskette für Blitzbuilds. [Details](docs/relics.md).

- **Relikte neu würfeln:** Die Reliktauswahl lässt sich für Münzen neu würfeln, teuer und mit jedem Wurf doppelt so teuer.

- **Nekromant:** Seine Zähne halten mit dem schnelleren Denti mit, greifen Horden in größerem Umkreis an, halten Karamellherzen offen und streifen in freien Momenten um Denti herum.

- **Items attraktiver:** Rücklauf-, Ketten-, Zucker- und Regenerationsitems sowie einige schwache Grunditems sind deutlich stärker, Funkenclip und Speicheltropfen kosten kein Glück mehr. Fluoridgel gibt weniger Leben und kostet mehr. [Details](docs/ITEM_PURCHASE_PASS.md).

## 0.14.0 — 01.12.2026

- **Schnelleres Spiel:** Denti läuft gut ein Viertel schneller, gewöhnliche Gegner und Bosse ziehen im selben Verhältnis mit. Gegner wachsen pro Welle kaum noch im Tempo; jeder Gegner würfelt sein Tempo leicht, sodass Gruppen gestaffelt ankommen. [Details](docs/OPENING_PLAQUE_TEMPO.md).

- **Knackigerer Einstieg:** Die ersten vier Wellen dauern 22, 26, 30 und 34 Sekunden. Gegner kommen dort in Gruppen von drei bis fünf, und die erste Plaque fällt auf jeder Schwierigkeit mit einem Treffer. Später leben weniger Gegner gleichzeitig; Beute bleibt pro Welle gleich.

- **Kleinere Arena:** Die Arena ist schmaler, mehr von ihr ist im Bild.

- **Bosswellen mit Gefolge:** Während eines Bosskampfs kommen kleine Trupps gewöhnlicher Gegner, anfangs wenige, mit der Zeit mehr. Sie lassen weniger Beute fallen. [Details](docs/BOSS_WAVE_PRESSURE.md).

- **Aggressivere späte Bosse:** Korrodon (Welle 15) rempelt in Ketten und schlägt mit den Fäusten, die zweite Faust löst eine angekündigte Säurewelle in Dentis Laufrichtung aus; seine Steine fliegen schneller als Denti. Schlacko wirft in Dentis Laufweg und hinterlässt Säurepfützen. Der Imperator (Welle 20) kombiniert Zepterschläge und Lanzenstöße, schießt kurze Dartserien und zieht eine gefährliche Torpedospur. [Details](docs/BOSS_BODY_STRIKES.md).

- **Wachstumswaffen:** Sportmundschutz, Beißring, Schallzahnbürste und Goldzahn werden mit jedem eigenen Kill etwas stärker in ihrem Wert. Sie werden über das jeweilige Attribut freigeschaltet. Die Waffenauswahl zeigt die Eigenschaften jeder Waffe und ordnet sie nach Familien.

## 0.13.0 — 30.11.2026

- **Neue Klasse: Hüter.** Der Hüter trägt nur Schilde, höchstens vier. Jeder Schild deckt einen eigenen Abschnitt vor ihm ab und fängt Bisse, Anstürme und Geschosse von dort vollständig ab. Jeder Block und jeder eigene Schlag lädt Last auf den Schild; bricht er, hängt er grau vor Denti und dort klafft kurz eine Lücke. Treffer von der Seite und von hinten beißen doppelt. Läuft der Hüter in Gegner hinein, rammen ihn seine Schilde. Talentbaum mit drei Ästen (Spiegel, Stampfer, Vorhut) und 21 gemalten Talentsymbolen; freigeschaltet durch einen Run ab Welle 15 mit drei Kontaktwaffen. [Details](docs/SHIELD_WEAPONS.md).

- **Schilde als neue Waffenart:** Schmelzschild, Zahnsteinstachel, Mundspiegel, Watterolle, Kronenschild und Kofferdam schlagen nur in Laufrichtung, nie nach hinten. Sie stoßen zurück, können betäuben (Bosse zeigen stattdessen eine Blöße und nehmen mehr Waffenschaden) und wachsen mit Schmelz. Jeder Schild hat beim Hüter eine eigene Eigenheit: Dornen, Geschosse zurückwerfen, geblockten Schaden speichern, Beißer wegschleudern oder besonders viel aushalten. Andere Klassen bekommen Schilde nach dem ersten Sieg auf Welle 20 mit dem Hüter.

- **Gegnerwarnungen optional:** Unter Grafik → Gegnerwarnungen lassen sich die Bodenwarnungen gewöhnlicher Gegner zuschalten; Bosse und Eliten warnen immer.

- **Flüssiger:** Gegner-Telegraphen kosten gut ein Drittel weniger Grafikzeit, die Arena wird in einem Durchgang gezeichnet, die Web-Auflösung sinkt bei Bedarf stufenweise, und die Web-Musik knackt nicht mehr bei langsamen Bildern.

## 0.12.1 — 30.11.2026

- **Flüssiger im Browser auf schwächeren Rechnern:** Der Effekt-Shader der gemalten Arenen lief über das ganze Bild, auch über den Boden, und die Randmasse wurde unter dem Boden mitgezeichnet. Er läuft jetzt nur noch auf dem Rand, die Masse nur noch um den Boden herum, und Boden und Masse haben Mipmaps. Integrierte Grafikchips erreichen wieder deutlich höhere Bildraten.

- **Musik ohne Aussetzer im Browser:** Die gestreamte Musik bekommt im Web einen größeren Puffer und reißt bei kurzen Rucklern nicht mehr ab. Die Musik wird jetzt gestreamt statt bei jedem Wechsel komplett dekodiert.

- **Arenen wieder so hell wie gemalt:** Ein Shader-Fehler hat Boden und Randmasse der Story-Arenen stark abgedunkelt; dasselbe galt für Waffen-Finishes und schwankende Randobjekte.

- **Shop-Rerolls skalieren mit der Welle:** Der erste Reroll kostet 2 + Welle/2, jeder weitere im selben Shop ein Drittel der Welle mehr (mindestens 1). Späte Shops lassen sich nicht mehr fast gratis durchwürfeln.

## 0.12.0 — 29.11.2026

- **Run-Berichte für das Balancing:** Jeder beendete Run hält fest, was wann gekauft, verworfen, verzaubert und gewählt wurde, wie knapp jede Welle war (tiefstes HP, Momente unter 25 %), wovon Denti getroffen wurde (Kontakt, Ansturm, Projektile, Boss- und Elite-Angriffe, Status) und wie gespielt wurde (Bewegung, Rand, Nähe zu Gegnern). Der Bericht nennt auch, was Denti am Ende erwischt hat. [Details](docs/RUN_REPORTS.md).

- **Run-Daten teilen:** Beim ersten Start fragt das Spiel einmal, ob Berichte anonym an die Entwicklung gehen dürfen – ohne Namen und IP-Adresse. Ändern unter **Einstellungen → Bedienung → Run-Daten teilen**. Ohne Netz warten Berichte und gehen beim nächsten Start raus.

- **Berichte exportieren:** Der Code `berichte` lädt alle Berichte im Browser herunter bzw. öffnet auf dem PC den Ordner.

## 0.11.0 — 29.11.2026

- **Dash auf der Leertaste:** Der Wurzelsprung liegt jetzt auf der Leertaste statt auf Shift. Häufiges Shift-Drücken öffnete unter Windows die Einrastfunktion.

- **Frostwächter und Spültechniker überarbeitet:** Die Eiswand steht nach jedem Dash quer hinter Denti, wie eine zugeschlagene Tür vor der Horde, statt entlang des Dashwegs. Durch die Spülspur fließt jetzt immer Strom und trifft alle Gegner darauf; der Skill Kurzschluss lässt eine geschlossene Schleife sofort explodieren. Neues Wacht-Talent **Bollwerk**: Eiswände halten auch gegnerische Geschosse auf.

- **Arenen nach Story-Orten:** Jedes Areal ist jetzt ein gemaltes Gelände um eine Lichtung: Kissenberg, Schokoladenfels, Rohrgeflecht mit Säurebecken, Kristallpalast und Zahntempel. Der freie Run wechselt alle fünf Wellen den Ort entlang der Story; im Endlosmodus folgt der Tempel. Die Ränder leben: Gold glänzt, Efeu raschelt, Säure pulsiert, Kristalle blitzen, dazu ziehen Federn, Dampf und Blasen vorbei. Die untere Kante steht vor dem Boden, Denti läuft nicht mehr auf die Mauer. [Details](docs/ARENA_THEMES.md).

- **Nachteile treffen fremde Builds:** 31 Items kosten jetzt Werte, die ein anderer Build braucht: Nahkampf-Items kosten Fernschaden, Fernkampf-Items Nahschaden, Tank-Items Zahnflutsch, Economy-Items Leben statt Schaden. Reine Builds zahlen dadurch oft nichts, gemischte Builds schon. [Regeln](docs/ITEM_BUILD_EXPANSION.md).

- **Gezieltere Shop-Angebote:** Gekaufte Items lenken den Shop nur noch über ihren Kern-Tag. Bisher galt nach wenigen Käufen fast jedes Item als passend.

- **13 neue Build-Items:** Behandlungsstuhl, Zahnfee-Glitzer, Langsamer Bohrer, Betäubungsspritze, Lückenzahn, Komplettgebiss, Veneer-Glasur, Würfelbecher, Trophäenzahn und Wurzelbehandlung. Pflaster, Kerbholzzahn und Bossbezwinger werden über Tode, Kills und Eliten freigeschaltet und haben keinen Nachteil.

- **Waffenränge und 204 Achievements:** Jede Waffe zählt ihre Kills über alle Runs. Vier Ränge bis 50.000 Kills schalten Abzeichen und kosmetische Waffen-Finishes frei. Neun Kategorien Achievements mit eigenem Erfolge-Tab; das Run-Ende zeigt die nächsten Ziele.

- **Neues Run-Ende:** Die Auswertung zeigt vier Kernzahlen als Kacheln, die stärksten Waffen als Anteilsbalken und den Rest in einer ruhigen Zeile.

- **Zahnfee-Pfand repariert:** Der Zerlegebonus wirkte nicht mehr, seit Upgrade-Kapseln zu Verzauberungspunkten werden. Jetzt bringt jede eingesammelte Kapsel +2 Münzen.

## 0.10.0 — 28.11.2026

- **Denti läuft in acht Richtungen:** Gemalte Richtungsansichten und eine Laufanimation ersetzen die starre Spielfigur. Fortsetzen erhält die Blickrichtung.

- **Kräuterzahn mit Elementpflanzen:** Salbei, Kamille und Nelke sowie ihre Samengeschosse haben für jedes Element eigene gemalte Formen.

- **Neuer Soundtrack:** Die sieben Originalaufnahmen sind als saubere Loops neu geschnitten. Vier neue Arrangements begleiten die Rast zwischen den Wellen, zwei Story-Kapitel und die Endlos-Bosswellen; Sieg erhält ein eigenes Stück. Beim Start der Beutesammlung blendet die Kampfmusik zur Rast über. [Musik und Quellen](CREDITS.md).

- **Einstellungen für PC:** Eigene Gruppe Anzeige mit Modus (Fenster, Randlos, Exklusiv), Fenstergröße passend zum Monitor, Monitorwahl, VSync und Bildratenlimit. Mit VSync bietet die Bildrate nur Werte unterhalb der Monitorfrequenz an, weil höhere nichts bewirken würden. Im Vollbild gilt immer die Monitorauflösung. Browser zeigen weiterhin nur Vollbild, Mobilgeräte nur das Bildratenlimit. Ältere Vollbild-Einstellungen werden als Randlos übernommen. [Menüs und Einstellungen](docs/MENU_UI.md).

- **Weniger Bildlärm auf Wunsch:** Schadenszahlen lassen sich auf Alle, Wenige oder Aus stellen; Treffer auf Denti bleiben immer sichtbar. Bildschirmwackeln lässt sich abschalten.

- **README überarbeitet:** Klassenübersicht, aktuelle Inhalte, kompakte Versionsliste und geordnete Entwicklerhinweise.

## 0.9.0 — 24.11.2026

- **Bonusklasse Nekrodent:** Denti kämpft nicht selbst, sondern führt ein Gefolge aus Milch-, Backen- und Wachzähnen. Der Extraktionsstab markiert nach dem Dash ein Ziel, Elemente wirken bei den Bissen. Freischaltung: Welle 20 auf Normal oder höher mit einer Blutungs- oder Gift-Waffe gewinnen.

- **Neue Klasse Kräuterzahn:** Der Pflanzstab setzt Salbei, Kamille und Nelke in Dentis Umgebung. Bis zu drei Stäbe pflegen je einen eigenen Garten mit eigenem Element. [Klassenkonzept](docs/CLASS_HERB_DRUID.md).

- **Nekrodent-Balance:** Stab-Fusionen verstärken jeden Biss (×1,25 bis ×1,9) und erhöhen den Elementanteil pro Biss, sodass ein großes Gefolge auch mehr Elementschaden macht. Der Extraktionsstab lässt sich bis 15/15 verzaubern. Lebensraub auf dem Stab löst mit mehr Zähnen häufiger aus. Neue Talente: **Blutsauger** (Backenzähne heilen Denti) und **Zahnschild** (Wachzähne geben alle 8 Sekunden einen Schild).

- **14 Synergie-Items** für Gefolge, Dash, Element-Reaktionen und die neue Beute Minzblatt. Klassen-Items wie Dünger oder Blumentopf erscheinen in Shop und Truhen nur, wenn sie zum Run passen. [Items](docs/items.md).

- **Freischaltungen:** Klassen und Waffen öffnen sich über Run-Zähler, Klassensiege, Element-Waffen und Meistersiegel-Ketten. Jede Klasse hat zwei eigene Relikte, Bosse bieten vier Relikte zur Wahl. Das Run-Ende zeigt neue Freischaltungen.

- **Shop und Belohnungen:** Kompaktere Shop-Aktionen, Verzauberungsauswahl ohne Scrollen auf dem Desktop, Sieg-Anzeige vor den Upgrades. Waffen sitzen auf festen Wurzelplätzen um Denti.

- **Technik:** Bosse und ihre Leutnants laufen über gemeinsame Schnittstellen, gestoßene Gegner bleiben in der Arena, die Tests laufen im CI in drei parallelen Teilen, und frische Checkouts importieren ohne irreführende Ladefehler.

## 0.8.1 — 21.11.2026

- **Kein Autosave-Ruckler mehr im Kampf:** Der Kampf speichert weiterhin alle acht Sekunden, schreibt JSON und Datei aber im Hintergrund. In einer vollen 4K-Arena sinkt die Zeit im Hauptthread von etwa 15 auf 7–9 ms. Laden, Löschen, weitere Saves und das Beenden warten einen laufenden Hintergrund-Save ab; der Web-Export speichert wie bisher synchron. [Messung und Grenzen](docs/PERFORMANCE_AUDIT.md).

- **Spürbare Treffer:** Getroffene Gegner zucken in Schlagrichtung zusammen und federn nach; kritische Treffer stärker, Bosse nur leicht. Gewöhnliche Gegner verschwinden beim Tod nicht mehr schlagartig, sondern zerplatzen mit Blitz, Ring und Krümeln. Rein kosmetisch und gebündelt gezeichnet. [Vorschau und Regeln](docs/ENEMY_IMPACTS.md).

- **Lebendige Skill-Effekte:** Giftwolke und Giftschneise der Assassine wabern, der Glut-Kern raucht über glühendem Boden, die Eiswand des Frostwächters dampft vor Frost und die Spülspur schäumt. Alle nutzen einen eingefärbten Puff-Atlas ohne Partikel-Nodes; der exakte Wirkungsbereich bleibt markiert. [Aufbau und Prompt für gemalte Puffs](docs/SKILL_CLOUDS.md).

- **Klasse im Testmenü wechseln:** Unter **F4 → Run** lässt sich die Klasse mitten im Run setzen. Startboni, Wurzeln, Dash, Skills und Talentbaum folgen der neuen Klasse; verdiente Werte, Waffen und Items bleiben. Talentränge der alten Klasse und Waffen, die die neue Klasse nicht tragen darf, fallen weg, damit der Run fortsetzbar bleibt.

- **Performance-Messung echter Runs:** `tools/perf_run_probe.gd` lässt den Testpiloten Runs mit Klasse, Talenten und häufigem Dash in beliebiger Auflösung spielen und zerlegt jede Framezeit nach Systemen. Wellen bis 14 lagen in 4K bei 2–3,5 ms pro Frame.

## 0.8.0 — 20.11.2026

- **Sechs Klassen mit eigenem Spielprinzip:** Neben Good Old Molar gibt es Assassine (Dash zieht eine Giftschneise), Zahnfee (eingesammelte Beute feuert Lichtsplitter), Glutzahn (Hitze aufbauen und in der Horde ausbrechen), Spültechniker (nasse Laufspur, Strom folgt ihr) und Frostwächter (Dash zieht eine Eiswand). Jede Klasse hat eigene Wurzeln, Startwerte und einen klaren Nachteil. [Klassen-Essenz](docs/CLASS_ESSENCE.md), [Klassenplan](docs/CLASS_ROSTER_PLAN.md).

- **Echter Talentbaum statt Statkarten:** Drei Äste nebeneinander, Reihen öffnen sich über investierte Punkte, Pfeile zeigen Voraussetzungen. Attribute sind Wegknoten; freie Wurzeln binden sich beim ersten Punkt an ein Attribut, drei gleiche ergeben einen Wurzelbund. Jeder Ast führt zu einem sichtbaren Skill mit Modifikatoren und endet in einem Schlüsselstein. Der Baum passt ohne Scrollen auf Desktop, Tablet und Handy. [Talentbaum v3](docs/TALENT_TREE_V3_PLAN.md).

- **Good-Old-Molar-Skills:** Generalprobe (alle Waffen feuern gleichzeitig), Gleichtakt (gleiche Waffen synchronisieren sich zu kritischen Salven) und Schmelzwall (Ring bei Schildblock oder Stillstand). Talente, die nur Items kopierten, wurden ersetzt; ihre Punkte werden erstattet, auch über den Shop hinweg.

- **Klassenauswahl mit Begründung:** Porträts als Kacheln, daneben Spielprinzip, Eckdaten, Spielweise und die drei Skills. Die gewählte Klasse erscheint auch in der Waffenwahl und im Kampf als Spielfigur.

- **Bosse geben Levelpunkte:** Eine Bossstage zahlt vier bis fünf Levelpunkte statt fester XP, die bei späten Leveln nur noch für etwa einen reichten. Freie Levelpunkte zeigt ein Aufstiegssymbol statt „LP“.

- **Dentipedia:** Neue Kategorie „Klassen“ mit allen Klassen, Ästen und Skills sowie das Thema „Klassen & Talentbaum“. Der Talentbaum erklärt seine Regeln über ein Info-Symbol.

- **Verdiente Botläufe bis Welle 20:** Vollständige Bosswellen mit Beutesammlung, angebotenen Relikten und echten Folgeshops. Neue UV-/Schneide-Kaufpläne, Element/Lebensraub-, Zufalls- und Ohne-Shop-Regeln sowie ein blinder Kreisfahrer trennen Bewegung und Buildbeitrag. Die späteren Bosswarnungen und gemalten Projektile werden erfasst. Launcher und Berichte unterstützen alle 20 Wellen. [Schwierigkeitsprüfung und Grenzen](docs/DIFFICULTY_AUDIT.md).

- **Bossprojektile bei Gegenschaden sicher abbrechen:** Stirbt ein Boss durch einen Treffer-Callback, stoppt die Verarbeitung seines inzwischen gelöschten Projektilbatches sofort. Die Bohrer-Vollrunprobe deckte den Arrayfehler beim Prinzen auf; Herzen und allgemeine Bossbatches sind abgesichert.

- **Testpilot weicht dem ersten Boss gezielter aus:** Warnungen werden zum tatsächlichen Trefferfenster bewertet; verzögerte Beobachtungen werden fortgeschrieben. Langsame Schritte erlauben sichere Positionen in Ringangriffen. Eine Gegenprobe mit gleichen gespeicherten Startbuilds verbessert sich von 6/18 auf 17/18 Bosskills, ohne Waffen- oder Gegnerwerte zu ändern. [Messung, weitere Seeds und Grenzen](docs/BOSS_PILOT.md).

- **Bot-Test per UI starten:** Lokaler Python-Launcher mit Waffen-, Bot-, Strategie-, Build- und Schwierigkeitsauswahl, gespeicherten Einstellungen und Berichtzugriff. Sichtbare Testläufe zeigen jetzt die echten Aufstiege, Verzauberungspläne, Käufe und Rerolls. Die Tempowahl gilt auch im Shop; Leertaste hält die aktuelle Entscheidung an. [Aufruf und Bedienung](docs/BOT_SIMULATION.md).

- **Verzauberungsschritte im Botlauf:** Jeder Punkteeinsatz zeigt einzeln das Waffenexemplar, den neuen Rang und die verbleibenden Punkte. Tempo und Pause gelten auch zwischen diesen Schritten. Die Buildregeln heißen im Launcher jetzt „Feuer-Referenz“ und „Synergie-Heuristik“, um ihre festen Entscheidungsregeln kenntlich zu machen.

- **Testpiloten und sichtbarer Zeitraffer:** Entwicklerwerkzeug mit drei verzögerten Reaktions-/Fehlerprofilen, vier Kampfstrategien und unabhängigen Buildregeln für W1–5. Bots beobachten aktuelle Gegner, Projektilbahnen und Graf-Warnungen und benutzen den echten Dash. Native Pause und 1×/4×/8×/16× erhalten feste Physikschritte; Headless-Matrizen verteilen Konfigurationen und Seeds auf isolierte Worker. [Start, Grenzen und Prüfungen](docs/BOT_SIMULATION.md).

- **Kontaktwaffen gezielt stärken:** Kleine Rückstöße bei Bohrer, Fräse, Kratzer und Polierer schaffen Raum. Der Kratzer kann ein weiteres Ziel auf seiner Hiebspur für 50 % Trefferschaden treffen. Der Polierer erhält 110 Reichweite und einen gespeicherten Crit-Zyklus pro Waffenexemplar: Jeder dritte Angriff ist kritisch, auch nach Zielwechsel und Pausen. Kratzer und Polierer können ein bereits totes Ziel innerhalb derselben sichtbaren Bewegung ersetzen. [78 Einstiegsproben, Grenzen und Spieltest-Punkte](docs/CONTACT_WEAPON_BALANCE.md).

- **Waffenskalierung direkt sichtbar:** Startauswahl, Shopkarten, Waffendetails und Dentipedia zeigen Nahkampf/Fernkampf samt individuellem Faktor. Die Details erklären den Beitrag von Nah-/Fernschaden; Schadensarten wie Licht oder Schnitt bleiben davon getrennt. Auch geheime Evolutionen verwenden ihre tatsächlichen Ressourcendaten.

- **Bohrwerkzeuge im frühen Ausbau:** Der Turbo-Bohrer kann bei verlorenem Ziel einen Gegner auf derselben Stoßbahn treffen und einen weiteren Gegner vorwärts für 50 % Schaden durchbohren. Die Karies-Fräse erhält 110 statt 78 Reichweite und verursacht gegen normale Gegner vollen statt 75 % Schaden. Hauptziel-/Bossschaden des Bohrers und Boss-/Eliteboni der Fräse bleiben erhalten. Gespeicherte Angriffe bewahren ihr verbrauchtes Kontaktbudget. [Kontrollproben, Auswertung und Grenzen](docs/DRILL_CONTACT_BALANCE.md).

- **Erster gemessener Balancepass:** Die Interdental-Bürste erreicht weiter und stößt Gegner radial zurück. Der Imperator hält auf Normal/Hard/Hell bei seinen fest angekündigten Urteilen begrenzt vor. Lebensraub bleibt bis Rang 4 unverändert und wächst danach langsamer; Rang 10 heilt maximal 1,11 statt 1,65 HP je Wurzel und Impuls. UV-/Elementschaden bleibt erhalten. Reproduzierbare Kampfproben und verbesserte Run-Telemetrie erfassen auch tatsächliche Heilung, Überheilung und den Build zu Wellenbeginn. [Werte, Vergleiche und Grenzen](docs/BALANCE_FIRST_PASS.md).

- **Anklickbare Tastaturleiste:** Kontextabhängige Tastenkappen für Enter, Esc, R, F, I, P, Backspace und Q/E ergänzen die Controller-Leiste. Maus und Tastatur nutzen dieselben Aktionen; Suchfelder, native Details, gehaltene Tasten und Modalgrenzen bleiben geschützt. Pfeiltasten und Tab / Shift+Tab navigieren innerhalb des aktuellen Menüs. [Belegung und Ansichten](docs/CONTROLLER_SUPPORT.md#tastatur-und-anklickbare-pc-aktionsleiste).

- Einheitliche Vergleichspfeile `→` auch bei Waffen, Fusionen, Verzauberungen und alten Upgrade-Kapseln statt der bisherigen `->`-Ausweichschreibweise. Die Pfeile sind passend zu Fredoka 25 % größer, kräftiger und optisch an den Ziffern ausgerichtet.

## 0.7.0 — 01.11.2026

- **Controller-Steuerung:** Bewegung, Dash und Menüs mit Xbox- und PlayStation-Symbolen. Eine gemeinsame Aktionsleiste verwendet A/Kreuz für die Primäraktion, B/Kreis für Zurück, Menu/Options für Pause und RS/R3 für Details. X/Quadrat würfelt, Y/Dreieck merkt oder macht rückgängig und RT/R2 schließt einen Arbeitsschritt ab. Gehaltene Tasten und Trigger bestätigen keine folgende Ansicht automatisch. [Bedienung und geprüfte Ansichten](docs/CONTROLLER_SUPPORT.md).

- **Controller-Modus wählbar:** Automatisch, Xbox, PlayStation oder Aus. Bewusste Eingaben aktivieren ein geeignetes Gamepad; Lenkräder, Pedale und Simulator-Panels übernehmen weder Symbole noch Steuerung. Totzonen, Neutralstellung und Gerätebindung verhindern flackernde Eingabeanzeigen und Eingriffe anderer Geräte. Die Symbolfamilie lässt sich unabhängig von der Mausbedienung festlegen.

- **Shop als gemeinsame Vergleichsansicht:** Angebote, Waffen und Stats bleiben zusammen sichtbar. Jede Angebotskarte ist ein Fokusziel zum Kaufen, Merken und Nachschlagen. L1/LB und R1/RB wechseln den Fokus zwischen Build und Angeboten; nach einem Kauf bleibt er beim nächsten verfügbaren Angebot. Waffenaktionen öffnen am gewählten Exemplar. Doppelte Shop-Buttons entfallen bei Controller-Bedienung.

- **Verzaubern und Fusion gezielt bedienen:** Schultertasten wechseln Waffen; die Verzauberungsübersicht führt vertikal über Aufsteigen und die vier Effektplätze. Auch Mk V und weitere Stufen sind regulär erreichbar. Die Effektauswahl bleibt im eigenen Raster. RT/R2 übernimmt den angezeigten Abschluss, offene Entwürfe verlangen beim Zurückgehen eine ausdrückliche Entscheidung. Fusion, Pflichtbelohnungen, Details und Pause beachten dieselben Modalgrenzen.

- **Fokus in den übrigen Ansichten:** R3 zeigt Informationen zur fokussierten Startwaffe, Schwierigkeit, Meisterschaft oder Belohnung. Dentipedia-Tabs wechseln über L1/R1 beziehungsweise LB/RB und merken ihren Eintrag. Kleine Build-/Itemansichten scrollen mit dem Fokus. Pause erhält Ansicht und Entwurf und hält Dialogtext und Kapitelreise an. Äußere View-Umrandungen entfallen; Karten, Buttons und Fokus behalten ihre Konturen. [Aktuelle Aufnahmen in 16:9](docs/screenshots/16x9/).

- **Aufstiege besser vergleichen:** Auswahlkarten zeigen den resultierenden Attributwert und berücksichtigen Obergrenzen. Gespeicherte Upgrade-Kapseln bleiben bei Änderungen der Ausrüstung stabil bedienbar.

- **Lesbare Vergleichspfeile:** Die mitgelieferte Ersatzschrift Arimo ergänzt fehlende Zeichen in Fredoka. Level-up-Vorschauen zeigen ihren Pfeil auch im Web und ohne installierte Systemschrift korrekt.

- **Mk V und höher gezielt kaufen:** Ab Mk IV bietet Verzaubern den Waffenaufstieg gegen Punkte und Gold. Kosten steigen je Stufe und Wurzel; Endlos skaliert den Goldanteil. Gemeinsame Vorschau, Rückgängig, kompatibles Fortsetzen und budgettreue Vererbung bei Evolutionen. [Preise, native Ansichten und Nachschub-Prognose](docs/WEAPON_ASCENSION.md).

- **Rahmenlose Dentipedia:** sechs direkt sichtbare Kategorien statt Dropdown, ruhigere Eintragsliste und größere Waffenvorschau mit kompakter Mk-Tabelle. Im schmalen Hochformat wechseln Liste und Details; Zurück/Escape bewahren Suche, Listenposition und Spielpause. [Native Ansichten](docs/DENTIPEDIA.md).

- **Imperator als aktiverer Finalboss:** Schnellere, weitreichend angekündigte Urteilsfächer, neu gezielter Portalanschluss und wechselnde Nervenringe/-fächer. Die Wache dreht während der Kernöffnung; Hell erhält vier Wiederholungen. Vollständige Warnungen, kompatibles Fortsetzen und 144 vollständige verlangsamte Ausweichrouten geprüft. [Verhalten und Vergleich](docs/EMPEROR_FINALE.md).

- **König mit mehr Angriffsdruck:** Gezielte Säurefächer während jeder Säurebahn und jedes Pegelwechsels, 3/5/7/9 Tropfen von Easy bis Hell. Auf Hard/Hell setzt er zwischen zwei Stampffolgen nach und erfasst Denti neu. Vollständige feste Warnungen, begrenzte Geschossbatches und kompatibles Fortsetzen. [Verhalten und Messung](docs/KING_ASSAULT.md).

- **Prinz wirft auf Hell doppelt so häufig:** Bomben einer Serie folgen alle 0,68 statt 1,36 s. Easy ×0,75, Normal ×1 und Hard ×1,5 des bisherigen Wurftakts. Überlappende Bomben behalten jeweils 1,1 s Vorwarnung und ein festes Ziel; Save/Fortsetzen erhält jede Flugbahn. [Takt und Prüfung](docs/PRINCE_BOMB_FREQUENCY.md).

- **Kürzere, aktivere Bosskämpfe:** Prinz −17 %, König −18 %, Imperator −20 % Basisleben; kürzere Schutz- und Gesundheitspausen. Der Prinz setzt während des Bombenflugs nach, König und Imperator bewegen sich nach kurzer Atempause auch mit offenem Kern. Weniger Leerlauf und mehr Nähe auf allen vier Schwierigkeiten, mit vollständigen Warnfenstern. [Vorher-/Nachher-Messung](docs/BOSS_AGGRESSION.md).

- **Imperator verfolgt Denti für seine AoE:** Vor Hofurteilen und der Kombination mit dem Nerventakt kommt er auf höchstens 300 px heran. Der gefährliche Sektor zielt bei Warnbeginn auf Denti und bleibt danach fest. Folgeurteile erfassen die neue Position erneut und setzen bei Bedarf erst nach. Gleiche Zielregel auf allen Schwierigkeiten, bestehende Warnzeiten bleiben erhalten.

- **Einheitliche Bodenwarnungen:** Kreise, sichere Ringe, Sektoren, Charge-/Geschossbahnen, Säurekapseln, Kissenrechtecke, Zielstrahlen und Timer verwenden dieselben glatten Konturen und bewegten Lichtfronten. Beschleunigte Aufladung, freie Angriffsfarben und gemeinsam gezeichnete Flächen ersetzen die separaten Boss-Warnwege. [Vorschau und Messung](docs/UNIFIED_TELEGRAPHS.md).

- **Waffenmeisterschaften:** Vier dauerhafte Auszeichnungen je Startwaffe, eigenes Menü Achievements im Hauptmenü und in der Zahnpause mit Waffenübersicht, gemalten Siegeln, Gesamtfortschritt, Suche, Filtern und Anforderungen auf Abruf. Die Run-Vorbereitung bleibt auf die Waffenauswahl begrenzt. Erste Bossprüfung auch auf Easy; Normal-/Hard-/Hell-Siege vergeben kumulative Medaillen. Neue Erfolge erscheinen nach der Welle und im Rückblick. Startwaffe, neue Erfolge und Debug-Ausschluss überleben Fortsetzen; bestehende Hell- und Evolutionseinträge bleiben erhalten. [Regeln und Vorschau](docs/WEAPON_MASTERIES.md).

- Waffenverzauberung nach Wurzelkosten: zwei Punkte je Kapsel, gleiche Ausbaukosten für sechs kleine oder drei große Waffen; Prozentboni ohne zusätzliche Wurzelgewichtung, Lebensraub mit Heilbudget je Wurzel. Glück kann eine Bonuskapsel nach der Welle geben; das neue Item Runenpolitur belohnt jede fünfte gesammelte Kapsel. Fusion und alte Punkte werden entsprechend umgerechnet.

- **Lebensraub je Waffe:** Jedes Waffenexemplar heilt mit seinem eigenen Intervall von 0,6 s. Salven und Flächentreffer teilen weiterhin den Takt ihrer Waffe; Der Heilanteil bleibt 5 % des wirksamen Treffers; das Heilbudget folgt den Wurzelkosten. Geschosse, Pooling und Fortsetzen behalten die Herkunft. Die Feen-Itemfamilie heilt nun 0,10 / 0,25 / 0,35 / 0,45 statt 0,15 / 0,35 / 0,45 / 0,60 Leben je XP. [Messung und Regeln](docs/SUSTAIN_BALANCE.md).

## 0.6.0 — 27.10.2026

- **Dentipedia aktualisiert:** 25 Mechanikthemen erklären Waffenpunkte, Mk-Plätze, ein Element pro Waffe, manuelle Fusion mit Punkteerstattung, Dash und Ausdauer, Elementtreffer und die neuen Zahnseidenangriffe. Shop, Belohnungsfolge, Gauner, Endlos und Fortsetzen sind auf dem aktuellen Stand; alte Zufallskapseln stehen ausdrücklich unter Altbestand. Waffeneinträge zeigen ihre Normal- und sechs Elementformen als Ansicht. Suche nach „Garotte“ findet die Schneide; geheime Evolutionen bleiben geschützt. [Inhalte und native Ansichten](docs/DENTIPEDIA.md).

- **Zahnseide mit festen Griffen:** Garotte und Zahnseidenpeitsche halten ihre Griffe bei Denti. Zwei beziehungsweise ein Faden schnellen nach vorn und treffen Gegner entlang des sichtbaren Wegs, höchstens einmal pro Angriff. Alle sechs Elemente animieren den Faden selbst. Die Garotte heißt Zahnseiden-Schneide, behält Rückstoß und 220–270 Reichweite; die Peitsche erhält 180–210 Reichweite für ihren Vorwärtsschlag. [Native Animationen und Messung](docs/FLOSS_CUT.md).

- **Sichtbare elementare Einschläge:** Geschosse, Nahkampf, Strahlen und Explosionen erzeugen ausbrechende Partikel und kurze Bodenspuren: Glut, Eissplitter, Giftschleim, elektrische Entladung, Blutlache oder Wasserspritzer. Größe und Richtung folgen dem Treffer; die Effekte bleiben unabhängig vom Projektil sichtbar und fügen keinen zusätzlichen Schaden hinzu. [Native Animation und Regeln](docs/WEAPON_ELEMENT_EFFECTS.md#einschläge-und-bodenspuren).

- **Eigene Verstärkungssymbole:** Reichweitenpfeil, Tempospuren, Lebensraubherz, Krit-Zielscheibe, kritischer Einschlag und Wuchtfaust ersetzen die bisherigen Item-Platzhalter. Einheitlich in Auswahl, Effektplätzen, Fusion und Dentipedia. [Ansicht und Asset](docs/art/support_icons.md).

- **Eigene Elementsymbole:** Flamme, Eiskristall, Giftschädel, Blutstropfen, Blitz und Wassertropfen ersetzen die Item-Platzhalter. Einheitlich in Verzauberung, Effektplätzen, Fusion und Dentipedia. [Native Ansicht und Asset](docs/art/element_icons.md).

- **Waffengrößen korrigiert:** Die neuen Texturen berücksichtigen wieder die sichtbaren Größen der bisherigen Normalformen. Gemeinsamer Maßstab je Waffe für alle Elemente; transparente Ränder verändern die Proportionen zu Denti nicht mehr. [Vergleich und Regeln](docs/WEAPON_SKINS.md#sichtbare-größe-neben-denti).

- **Manuelle Verzauberungsfusion:** Evolutionen und Mk-Fusionen mit Konflikten bieten eine reversible Effektauswahl. Maximal vier Plätze und ein Element, gleiche Effekte bis 10/10 zusammenführen, alle übrigen Ränge als Upgradepunkte zurück. Direktes Wiederverzaubern im Shop, gespeicherte Restpunkte und Verzauberungsentwürfe. [Regeln und Ansichten](docs/WEAPON_UPGRADES.md).

- **Angriffe passend zum Element:** eigene Geschosskerne für Feuer, Eis, Gift, Elektro, Blutung und Wasser; dazu passende Mündungsblitze, Nahkampfspuren, Strahlen, Sprühkegel, Treffer und Explosionen. Evolutionen übernehmen Farben und Effekte ebenfalls. Bereits fliegende Geschosse behalten ihr ursprüngliches Element, auch beim Fortsetzen. Vorbereitete Atlanten erhalten einen Sprite je Geschoss; Kampfwerte und Trefferflächen bleiben erhalten. [Animation und Prüfung](docs/WEAPON_ELEMENT_EFFECTS.md).

- **Alle Waffenformen im Spiel:** 18 Standardwaffen und sechs Evolutionen tragen ihre neuen Normal- und sechs Elementformen, insgesamt 168 Bilder. Die Auswahl zeigt die passende Form schon vor dem Verzaubern. Shop, Inventar, Kampf, Fusion und Fortsetzen übernehmen sie je Waffenexemplar. Fräse, Polierer und Schleuder behalten passende Animationsteile; kompakte Spieltexturen mit Mipmaps ersetzen die großen Vorlagen im Laufzeitimport. [Umsetzung und native Ansichten](docs/WEAPON_SKINS.md).

- **Ein Element pro Waffe:** Feuer, Eis, Gift, Blutung, Elektro oder Wasser; andere Plätze tragen Verstärkungen. Neu: Krit-Chance, Krit-Schaden und Wucht. Wasser verursacht eigenen Schaden mit Schwächen gegen Zucker (+50 %) und Plaque (+25 %). Weihe entfällt aus der neuen Auswahl; alte Investitionen bleiben erhalten. Elementkonflikte lassen sich in der Fusionsvorschau auflösen; übrige Ränge werden als Upgradepunkte erstattet. [Regeln und Waffenformen](docs/WEAPON_UPGRADES.md).

- **Dash geht durch Gegner:** Körperkontakt beendet den Wurzelsprung nicht mehr und verursacht währenddessen 50 % mehr Schaden. Wände und Arenarand stoppen weiter; Härte, Schild, Zahnflutsch und Trefferpausen gelten weiterhin. Dash-Cooldown 1,5 → 0,5 s; Regeneration feste 25 Ausdauer/s unabhängig vom Maximum. 300 Ausdauer erlauben drei schnelle Dashes, bevor nachgeladen werden muss. Lebensraub durch Waffenverzauberungen heilt nun gemeinsam alle 0,6 statt 0,75 s.

- **Gezielte Waffenverzauberung:** Upgrade-Kapseln geben frei verteilbare Punkte. Eine Waffe besitzt je nach Mk einen bis vier Effektplätze; Aktivieren startet bei 1/10, weitere Ränge kosten je einen Punkt bis 10/10. Neue Waffenansicht mit großer Vorschau, sichtbaren Mk-Sperren, tatsächlichen Vorher-/Nachher-Werten und Rückgängig. Unverbrauchte Punkte und offene Verteilungen werden gespeichert. [Regeln und native Ansichten](docs/WEAPON_UPGRADES.md).

- **Windows-Updater:** Stable/Beta-Prüfung im Hauptmenü, abbrechbarer Download, Paketprüfung und „Installieren & neu starten“. Austausch erst nach Spielende; fehlgeschlagene Dateiersetzung oder fehlende Startbestätigung stellen die bisherige Version wieder her. Spielstände bleiben außerhalb des Austauschs. Native Windows-Tests prüfen den Helfer samt Prozessübergabe und Rückfall. [Ablauf](docs/RELEASES.md#updater-im-windows-spiel).
- **GitHub-Builds und Releases:** automatische Web-/Windows-Pakete, herunterladbare Testbuilds, versionierte Release-Entwürfe, Prüfsummen und Update-Manifeste. Stabile Webversion und `/dev/` sind ab dem ersten veröffentlichten Release getrennt. [Ablauf](docs/RELEASES.md).
- **Gauner hält länger durch und sammelt im Laufen:** deutlich stärkere Gesundheitskurve; nahe Münzstapel werden alle 0,12 Sekunden gemeinsam eingesackt, auch beim Fliehen. Sammelpriorität für Denti und Beutellimit bleiben erhalten. Vergleich in Welle 11 auf Normal mit fünf Mk-III-Waffen: etwa 4,8 statt 1,8 Sekunden Lebensdauer.
- **Seltenheit wieder sichtbar:** Aufstiege, Itemfunde, Relikte und Kapselangebote tragen Farbkanten und getönte Flächen. Shop, Ausrüstung, Besitz und Dentikon verwenden dieselbe Zuordnung. Auswahl erhält die Seltenheitsfarbe; Ersatzoptionen haben keine doppelten Farbrahmen. Waffenwerte zeigen ihre eigene Rollqualität unabhängig vom Mk-Rahmen. [Native Ansichten](docs/RARITY_UI.md).
- **Goldzahn-Gauner:** seltener animierter Beutedieb ab Welle 8, höchstens einer pro normaler Welle. Sammelt lose Münzen, flieht und sucht Deckung hinter Gegnern. Beim Töten gibt es die Beute zurück und eine goldene Upgrade-Kapsel; bei Flucht am Wellenende gehen gestohlene Münzen verloren. Kampf bleibt ununterbrochen; Save/Resume erhält Beutel und Belohnung.
- **Weniger endlose Rerolls:** Shopkosten beginnen bei 2/3/5/8/12 statt 2/3/4/5/6; derselbe progressive Zuschlag gilt für Level-Auswahlen. Die Goldkurve bleibt in Welle 1–4 erhalten und fällt bis Welle 20 auf 55 %, später mindestens 40 %. [Regeln, native Animation und Einkommensprognose](docs/LOOT_GOBLIN.md).

## 0.5.0 — 17.10.2026

- **Gemalte Projektile:** eigene Formen für Wasser, Paste, Mundspülung, Metall, Licht, Raketen sowie gegnerische Säure- und Splittergeschosse. Spielerprojektile verwenden einen gemeinsamen Sprite statt mehrerer Ebenen. Flugrichtung, Rückflug und kreisende Geschosse richten sich korrekt aus, auch unter transformierten Eltern.
- **Verzauberungen am Geschoss:** bis zu vier gleichzeitig sichtbare Effekte als animierte Funken, Tröpfchen, Nebel und Lichtfäden. Die Darstellung wird beim Ausrüsten vorbereitet und bleibt ein Sprite pro Projektil. Aktive Geschosse behalten beim Waffenwechsel und Fortsetzen ihre ursprünglichen Effekte.
- **Waffen- und Bodeneffekte:** gemalte Licht- und UV-Ströme, Sprühnebel, Ketteneffekte, Nahkampf-Nachbilder, Pfützen und Impulse ersetzen einfache Linien und Flächen. Charge- und Geschosswarnungen zeigen pulsierenden Bodendruck mit Rissen.
- **Lesbarkeit bei vielen Warnungen:** überlagerte Füllungen werden lokal transparenter, während Zeitringe und Einschlagsgrenzen sichtbar bleiben. Boss-Charges werden nach gewöhnlichen Warnflächen gezeichnet und behalten eine stärkere Mindest-Sichtbarkeit. Belastungsszenen zeigen 10 und 20 gleichzeitige Warnungen mit zusätzlichen Projektilen.
- **Eigene Beute-Sprites:** XP fällt als türkisblauer Schmelzkristall in Zahnform, Gold als plastische Münze mit Zahnprägung. Beide nutzen den bestehenden Texturatlas und weiterhin nur einen Sprite pro Drop.
- **Vorbereitung und Messwerkzeuge:** gemeinsame Atlanten, vorbereitete Animationsframes und Menü-Warmup begrenzen Arbeit während des Kampfes. Neue reproduzierbare Vorschauen und Prüfungen decken Projektilausrichtung, kombinierte Verzauberungen, Warnungsüberlagerungen und Sammelflüsse ab. Nahkampf-Benchmarks samt Berichten ergänzen die Performance-Dokumentation; Desktop-Messwerte sind keine Browser-FPS-Zusage.

## 0.4.4 — 15.10.2026

- **Fusion behält die besten Werte:** Kauf und manuelle Fusion übernehmen je Attribut den besseren Wert beider Waffen. Mehrere passende Partner werden nach dem erwarteten Ergebnis ausgewählt; die Shopdetails zeigen die Vorschau. Eine einzige Kaufaktion ersetzt die Wahl zwischen alten und neuen Werten. Verzauberungen, Waffen-ID und investierte Münzen bleiben erhalten.

- **Verzauberungen in der Dentipedia:** eigene Kategorie mit Übersicht und allen zehn Effekten, ihren Regeln, Grenzen und passenden Builds. Die Mechanikartikel zu Strom, Blutung, Krits und Heilung erklären die neuen Verbindungen.
- **Zehn Verzauberungen mit Build-Rollen:** Glut-Verbreitung, Eissplitter bei Krits, begrenzter Giftaufbau und Elektroketten. Blutungsitems und Blutmond unterstützen verzauberte Waffen; geringere Grundschadensbudgets schaffen Platz für die Mechaniken.
- **Nässe, Weihe und Lebensraub:** Nassstatus für Wasser-/Elektrobuilds, Krit-Markierungen mit Lichtstoß und begrenzte Trefferheilung. Gemeinsame Abklingzeiten, Zielgrenzen und Schutz vor rekursiven Ketten.
- **Sichtbare Synergien und Messwerte:** passende Build-Hinweise in Kapselkarten, Verzauberungstags in der Shopgewichtung und eigene Schadens-/Unterstützungszahlen in der Debug-Telemetrie. Laufende Effekte und Abklingzeiten bleiben beim Fortsetzen erhalten.
- **Verzauberungen verständlicher:** ersetzt „Affixe“ im Spiel. Waffen erhalten einen Namenszusatz aus ihrer stärksten Verzauberung, der auch in Shop und Pause-Menü erscheint.
- **Kompaktere Kapselkarten:** Wirkung und konkrete Werte im Vordergrund, ausführliche Fundwerte im Tooltip. Symbole neben dem Titel, geringere Abstände und dynamische Umbrüche für Desktop und Mobilgeräte; die bestehende Schrift bleibt erhalten.
- **Prüfungen:** Namenswechsel nach Verstärkung, Austausch, Fusion und Fortsetzen sowie Textgrenzen in sechs Bildschirmgrößen.

## 0.4.2 — 14.10.2026

- **Upgrade-Kapsel:** neues transparentes Icon im gemalten Denti-Stil für HUD und Bodenbeute. Goldene Funde behalten ihre Tönung; die Drop-Größe bleibt konstant. Der Texturimport begrenzt die Laufzeitauflösung und verwendet Mipmaps.
- **Einheitliche Bezeichnung:** Tooltips, Belohnungsmenüs, Shop, Dentipedia, Items, Run-Rückblick und Dokumentation verwenden Upgrade-Kapsel. Titel und Zerlegen-Button berücksichtigen die längeren Texte auf kleinen Bildschirmen.
- **Tests:** gemeinsame HUD-/Drop-Textur, Drop-Größe und responsive Belohnungsansichten geprüft.

## 0.4.1 — 14.10.2026

- **Affix-Kartenlayout korrigiert:** Zeilenabstände und tatsächlich verfügbare Kartenbreite werden bei der Größenberechnung berücksichtigt. Lange Texte und Fortschrittsbalken bleiben innerhalb der Karten; Symbole und Überschriften sind oben einheitlich ausgerichtet.
- **Regressionstest erweitert:** vier belegte Affix-Slots, lange Fortschrittstexte, wiederholte Waffenwechsel und Inhaltsgrenzen auf Desktop- und Mobilgrößen geprüft.

## 0.4.0 — 14.10.2026

- **Individuelle Waffen und Shop-Loot:** Waffen besitzen eigene gewürfelte Attribute, Affixe und Effekt-Slots. Mk-Stufe und Attributqualität werden getrennt dargestellt; Namen behalten ihre Mk-Angabe.
- **Upgrade-Kapseln mit Build-Entscheidungen:** drei Angebote, direkt sichtbare Waffen- und Ersatzauswahl, durch Glück beeinflusste Funde und seltene goldene Beuteträger. Belohnungen werden nach der Welle aufgelöst; der HUD zeigt eingesammelte Upgrade-Kapseln als Icon mit Zähler.
- **Fortlaufende Affix-Progression:** gleiche Effekte verstärken sich, schwächere Funde bringen anteiligen Fortschritt und höhere Seltenheiten ermöglichen Aufstiege. Nach Legendär III geht es weiter. Bis zu vier Slots, Reichweite und Angriffstempo sowie seltene Upgrade-Kapseln-Aufstiege über Mk IV erweitern Builds; Shop und Fusion bleiben bei Mk IV.
- **Lesbarer Elementarschaden:** zusätzliche farbige Schadenszahlen ohne Typtext; auch Heilung zeigt nur Zahlen. Feuer, Gift und Blutung wirken über Zeit, Gegner besitzen passende begrenzte Resistenzen.
- **Mehr Druck:** höhere Gegner-HP und Skalierung, mehr Gegner und angepasste Kapselchancen. Normal dient als gemeinsame Basis. Hard und Hell erhalten beschleunigende Zusatzkurven für HP, Verteidigung, Tempo und Angriffsschaden. HP und Schaden wachsen im Endlosmodus weiter.
- **Stabile Affix-Karten:** feste Fundwerte, eindeutige Aktionsanzeigen und Text-/Höhenberechnung unabhängig von der zuvor ausgewählten Waffe, auch auf kleinen Bildschirmen.
- **Speichern und Tests:** individuelle Waffenwerte, Affix-Fortschritt, Kapselentscheidungen und laufende Effekte werden beim Laden erhalten. Automatisierte Prüfungen decken Progression, Effekte, Layout und Schwierigkeitskurven ab.


- CI-Tests auf die gewünschte Einstiegskurve (35 % Start-HP) abgestimmt. Effekt-Tests verwenden haltbare Ziele; der Save/Resume-Angriffstest verwendet reguläre Welle-10-HP und prüft separat, dass Laden und Trefferliste erhalten bleiben. Der Smoke-Test vergleicht Welle 2 mit den tatsächlichen Welle-1-HP.

## 0.3.0 — 08.10.2026

- **Sanfterer Einstieg:** gewöhnliche Gegner beginnen mit 35 % ihrer bisherigen HP. Ein weicher Übergang bringt sie bis Welle 10 auf die bisherige Kurve zurück. Gegnerrollen, Rüstung, Schaden, Spawn-Dichte, Bosse, Eliten und Endlosskalierung bleiben unverändert. Mehr frühe Kills können entsprechend mehr frühe Beute ermöglichen.

- **Lane-Warnflächen im Atlas:** rechteckige Warnflächen wechseln nicht mehr zwischen Polygon- und Atlaszeichnung. Darstellung im nativen Pixelvergleich identisch; isoliert 60 Lanes: 120 → 1 Zeichenaufruf. Keine zusätzlichen Bilddaten oder weniger Angriffe. [Vergleich und Grenzen](docs/WARNING_LANE_PERFORMANCE.md).

- **Dreifaltigkeits-Markierungen vorbereiten:** gemeinsame Atlasringe statt erneut aufgebauter Polygonlinien, dazu weniger temporäre Arbeit im Trefferpfad. Isolierter Desktop-Test mit 100 Ringen: 100 → 1 Zeichenaufruf und 0,75 → 0,21 ms Zeichenzeit. Handy-Auswirkung noch zu prüfen. [Messwerte und Grenzen](docs/MOBILE_PROFILE_FINDINGS.md).

- **Mobile Kampfdiagnose:** sechs Vergleichscodes für die volle Arena, CPU-Stichproben, P95/P99-Framezeiten und ein kopierbarer Messbericht. Varianten isolieren Text, zusätzliche Effektzeichnungen, eigene Angriffe, Trefferfolgen und Zeichnen. Messskripte laufen ausschließlich in Diagnosearenen. [Codes und Messgrenzen](docs/TEST_ARENAS.md#diagnose-der-vollen-arena).

- **Schadenszahlen bündeln:** gemeinsam gezeichnete Schriftumrandungen/-füllungen, vorbereiteter Text, gemeinsame Animation und wiederverwendete Labels. Volle Testarena auf Desktop: 408 → 221 Zeichenaufrufe und etwa 7 % weniger mittlere Framezeit. Spieler-Schaden und wichtige Meldungen bleiben sichtbar. [Messung und Grenzen](docs/DAMAGE_TEXT_PERFORMANCE.md).

- **Angriffe vorbereiten:** gebündelte Warnungen/Ansturmspuren, vorbereitete Warnsymbole und Spieler-/Beutegrafiken, erweiterter App-Warmup sowie wiederverwendete Gegnergeschosse. Entfernte Kontaktprüfungen werden früh abgewiesen. Bakterien-Warntest: 4,83 → 1,59 ms und 474 → 36 Zeichenaufrufe. `bacteria charge` isoliert Bakterien; Testanzeigen zeigen einzelne Framespitzen. [Prüfung und Grenzen](docs/ATTACK_PERFORMANCE.md).

- **Geschosse und Trefferupdates:** vorbereiteter gemeinsamer Atlas für alle 29 Säure-/Gift-/Blutungs-/Bossvarianten und weniger Zeichenupdates bei wiederholten Treffern/Statuseffekten. Isolierter 600-Geschoss-Test: 600 → 1 Zeichenaufruf. Neuer Vergleichscode `debug enemies` ohne eigenen Build. [Messung und Grenzen](docs/PROJECTILE_PRESSURE_PERFORMANCE.md).

- **Schnellere Tests:** vollständige Suite mit bis zu vier parallelen Godot-Prozessen, getrennten Benutzerdaten, Zeitlimits und Einzelzeit-/Log-Berichten. Lokal 84 Tests in 96 statt 325 Sekunden; CI verwendet denselben Runner. [Laufzeitvergleich](docs/TEST_RUNTIME.md).

- **Testarenen im Web:** siebenmal Einstellungen → Zurück schaltet die Code-Eingabe frei. `debug map` startet eine volle Welle-17-Arena, `boss charge` den isolierten Karieskönig. FPS-/Objektanzeige und Neustart im Pausemenü; der normale Spielstand bleibt erhalten. Der Web-Export unterstützt die Bildschirmtastatur. [Testcodes](docs/TEST_ARENAS.md).

- **Performance bei vielen Objekten:** gezielte Rasterabfragen, weniger doppelte Trefferprüfungen, gemeinsame Verarbeitung entfernter Beute und gebündelte Gegnerschatten. Keine verringerte Gegnerdichte oder Kampfwerte. [Messungen](docs/DENSE_COMBAT_PERFORMANCE.md).

- **Nass verlangsamt:** Wasserwaffen, Pfützen und andere Nassquellen senken das Lauftempo um 20 %, bei Eliten um 10 % und bei Bossen um 5 %. Erneutes Durchnässen verlängert nur die Dauer; Verlangsamung stapelt sich nicht. Angekündigte Anstürme bleiben unverändert. Karten/Details erklären den Effekt, Save/Resume erhält die verbleibende Nassdauer. [Regeln und Tests](docs/WET_STATUS.md).

- **Waffenbalance:** mehr Nahkampfschaden als Ausgleich für Reichweite und verlorene Angriffszeit, stärkere Fusion bis IV und gezielte Buffs für schwache Fernwaffen. Die Zauberbürste bleibt unverändert. Karies-Fräse verursacht 75 statt 55 % Schaden gegen normale Gegner; bestehende Evolutionen übernehmen die verbesserten Grundwerte. Reproduzierbare echte DPS-Messungen für alle 18 Waffen und vier Stufen, getrennt nach Einzelziel, Gruppe, Linie und Boss. [Vergleich und Tests](docs/WEAPON_DPS_BALANCE.md).

- Bossgeschosse werden beim Laden als gemeinsame Texturen vorbereitet und zusammen mit Charge-Zeichenpfaden einmal in einem kleinen separaten Viewport gerendert. Dadurch entfällt ihre erstmalige Bilderzeugung am Ende des ersten Charge.

- Flaky Save/Resume-Test korrigiert: Die Prüfung berücksichtigt die Obergrenze von 65 % Krit-Chance, statt bei einer zufälligen Glanz-Karte einen höheren Wert zu erwarten. Neue gezielte Prüfungen decken alle elf Level-up-Typen und vier Seltenheiten sowie Glanz unter, nahe und an der Obergrenze ab.

- Mobiler Pause-Button sitzt unter der FPS-Anzeige, damit sich beide im Hochkant- und Querformat nicht überdecken.

- **Performance:** räumliche Gegnerabfragen für Waffen und Synergien, gemeinsame
  Projektil-/Beuteatlanten, laufende Telemetrie-Summen, weniger HUD-Arbeit und
  Treffer-Tweens sowie begrenzte kosmetische Schadenszahlen. Neue Grafikoptionen
  Automatisch / Sparsam / Voll; Automatisch startet in voller Auflösung und
  senkt sie bei anhaltend unter 20 FPS im Kampf für den Run ab.
  Kampfwerte und Gegnerdruck bleiben erhalten.
  [Messungen und Prüfungen](docs/PERFORMANCE_AUDIT.md).

- Gerichtete Gegnergrafiken folgen der tatsächlichen Laufrichtung, einschließlich Rückzug und Ansturm; Angriffswarnungen zeigen die angekündigte Richtung. Die Blickrichtung bleibt beim Fortsetzen eines Runs erhalten.

- **Gift und Blutung für Denti:** erfolgreiche Gegnerkontakte und Geschosse können zeitlich begrenzte Effekte übertragen. Gift ignoriert Härte, Blutung wird durch Härte reduziert. Dodge und Schild verhindern die Anwendung; gleiche Effekte stapeln keinen Schaden endlos. Gesichter und HUD zeigen echte Zustände, Save/Resume bewahrt Tickzeiten und Eigenschaften. Effekte enden vor der Beutesammlung. Neu: Giftkeim mit Giftschuss-Fächer und Zahnfleischbeißer mit Blutungsansturm, eigene gemalte Sprites; Einführung, Häufigkeit, Stärke und Dauer skalieren mit Schwierigkeit. Spätere gewöhnliche Gegner und Eliten können eine erkennbare Statuseigenschaft tragen. [Regeln, Messwerte und Vorschau](docs/PLAYER_STATUS_EFFECTS.md).

- **Zahnflutsch:** neues Ausweichattribut mit höchstens 60 % effektiver Chance, eigenem Icon und vier Level-up-Stufen. Erfolgreiches Ausweichen bewahrt Schilde und lässt Denti zwinkern. Gleitwachs, Seidenwurzel, Flutschspülung, Lotusschmelz und das einmalige Mythic Unfassbare Wurzel erweitern den Pool auf 93 Items; Heilungs- und Schildsynergien haben begrenzte Auslösefrequenzen. Shop, Stats, Testmenü, Telemetrie und Save/Resume unterstützen das Attribut. [Werte und Vorschau](docs/DODGE.md).
- **Gesichtsausdrücke:** Denti reagiert auf Schaden, Heilung, wenig HP, Schildblock, Wellenabschluss und Tod. Gift-/Blutungsanzeigen zeigen die laufenden Effekte einzeln und kombiniert. [Animation und Anschluss](docs/DENTI_EXPRESSIONS.md).

- Goldextraktor-Icon: Armführung überarbeitet, linker Griff zur oberen rechten Backe; keine Klinge zwischen den Münzen. Zwei äußere Backen und vollständige Griffe ohne abgeschnittene Atlasränder. Die Goldsonde bleibt unverändert.

- **Endlosmodus:** nach dem Sieg in Welle 20 mit dem bestehenden Build weiterspielen. Ab Welle 21 dauern Wellen 60 Sekunden; die Brotato-Endloskurve verstärkt Gegner und Shoppreise. Mehr Elite- und Gegnerdruck, Doppelbosse in Welle 30/40/... und vollständiges Save/Resume. Der ursprüngliche Sieg bleibt erhalten. [Kurve, Messungen und Vorschau](docs/ENDLESS_MODE.md).

- Normale Gegner haben auf Normal 100 % Basis-Münzchance, mit Wellenabschwächung ab Welle 5 auf 70 % in Welle 20. Die bisherige zusätzliche niedrige Grundchance entfällt; XP bleibt unabhängig.
- **32 Shop-Items:** Goldsonde kann Münz-Drops verdoppeln und profitiert begrenzt von Glück; Goldextraktor gibt mehr Münzen aus Zucker und Eliten. Beide haben Nachteile, Stapellimits und neue gemalte Icons.
- **Level-up-Rerolls:** vier neue Angebote gegen Münzen, steigende Kosten pro Auswahl und Zurücksetzen beim nächsten verdienten Level. Meilenstein-Seltenheit und Save/Resume bleiben erhalten. [Messungen und Vorschau](docs/ECONOMY_BALANCE.md).

- Dentis Ausrüstung belegt **Wurzeln**: Shop, Waffenbeschreibungen, Fusion und Pausemenü verwenden „1 Wurzel“ beziehungsweise „2 Wurzeln“. Im Shop-Tooltip steht „ca.“ statt des von der Schrift nicht unterstützten „≈“-Zeichens vor dem DPS-Wert.

- Acht überarbeitete Waffengrafiken mit klareren Formen: Kronenwerfer, Mörser, Wasserflosser, Fluorid-Sprüher, Turbine, Schleuder, Fräse und Polierer. Separate Arbeitsflächen drehen sich bei stabiler Perspektive; die Schleuder spannt Gummibänder und Beutel statt den Griff zu verformen. Fernkampfwaffen erhalten passendere Ruhepositionen, die Zauberbürste steht aufrecht. [Bilder, Animation und Prüfung](docs/WEAPON_ART_REFINEMENT.md).

- Größenvergleich mit Denti und allen 18 Waffen als Screenshots in Ruhe und im Angriff. Bohrer, Kratzer, Peitsche, Garotte und Speer erhalten passendere Proportionen.
- Turbo-Bohrer: 60 statt 100 Pixel, 0,72 statt 1,28 Sekunden Angriffspause, 22 statt 33 Basisschaden und 100 statt 150 % Nahschaden-Skalierung. Schnellerer Takt und moderat höherer dauerhafter Schaden; Reichweite und Bossbonus bleiben erhalten.
- Nahe Gegner werden bei kurzen Rundum- und Bogenschnitten zuverlässiger getroffen. Zusätzliche Kontaktprüfungen für alle Stufen und Richtungen sichern die Reichweite kleinerer Waffen ab. [Vorschau und Messungen](docs/WEAPON_SIZE_BALANCE.md).

## 0.2.0 · Pressure + Build Depth — 01.10.2026

### Mehr Builds und Belohnungen

- **18 statt 8 Waffen:** Zahnstocher-Speer, Karies-Fräse, Interdental-Bürste, Fluorid-Sprüher, Mundduschen-Turbine, UV-Lampe, Amalgam-Schleuder, Zahnseiden-Garotte, Prophylaxe-Polierer und Fluorid-Rakete erweitern das Arsenal. Neue Angriffe bieten unter anderem Stichlinien, Frontbögen, Sprühkegel und durchdringende Strahlen. [Waffenübersicht](docs/waffen.md).
- **30 statt 18 Shop-Items:** mehr Kombinationen für Blutung, Wasser, Crit, Schild, Heilung, Projektile und Economy sowie Zucker-Builds mit Vor- und Nachteilen. [Itemübersicht](docs/items.md).
- **Zehn statt acht Stats:** Nahschaden und Fernschaden ergänzen Bisskraft. Waffen nutzen eigene Koeffizienten für diese Schadensboni.
- **Ununterbrochene Wellen:** Levelaufstiege werden im Kampf vorgemerkt. Nach dem Einsammeln aller verbliebenen Beute folgen die Level-up-Auswahl, Kapselentscheidungen und gegebenenfalls Bossrelikte; danach öffnet der Shop.
- **Seltene Upgrade-Kapseln:** Item behalten oder gegen Münzen zerlegen. Glück beeinflusst die Chancen innerhalb fester Grenzen; gewöhnliche Zufallskapseln sind auf einen Fund pro Welle begrenzt.
- **Fünf göttliche Relikte:** nach den Bossen in Welle 5, 10 und 15 jeweils eines von drei Angeboten wählen. Die Effekte unterstützen Blutung, Wasser, Schild, Crit und Bewegung. [Reliktübersicht](docs/relics.md).

### Kampf und Gegnerdruck

- Dichtere spätere Wellen, zeitlich variierende Gegnergruppen, zusätzliche Horden und wechselnde Gegnermischungen. Normale Wellen dauern je nach Fortschritt 35–50 Sekunden; Bosswellen bleiben bei 45 Sekunden.
- Zwei Elite-Gegnertypen: **Säurekrone** mit Projektilmustern und **Jagdkeim** mit Verstärkung und Tempo-Aura. Später erscheinen mehrere Elite-Gruppen; ein sichtbarer Schutz begrenzt extreme Schadensspitzen.
- Mehr angekündigte Angriffe: Zucker-Anstürme, Schussfächer, versetzte Projektilringe, parallele Bahnen und langsame Projektile zur Raumkontrolle.
- Eigene Bossränge und Grafiken: **Karies-Graf**, **Karies-Prinz**, **Karies-König** und **Karies-Imperator**. Schutzphasen, Verstärkung und zusätzliche Angriffe an Lebensschwellen geben ihren Mechaniken mehr Zeit und Gewicht.
- Überlebende Bosse werden nach Ablauf des Timers **Entzündet**. Eine animierte Aura passt sich der Bossgröße an und steigert Farbe und Intensität vom orangefarbenen Grafen bis zum violetten Imperator. Die Eskalation setzt sich beim Fortsetzen eines Runs korrekt fort. [Aura-Vorschau und Details](docs/BOSS_INFLAMMATION.md).
- Schwierigkeitsgrade **Easy, Normal und Hard**; **Hell** wird durch einen Sieg auf Hard freigeschaltet.
- Treffer-Unverwundbarkeit berücksichtigt die Höhe des erlittenen Schadens innerhalb begrenzter Werte. Waffen erhalten animierte Angriffe, Rückstoß und Treffereffekte.

### Stats und Economy

- **Bisskraft skaliert Schaden prozentual.** Nah- und Fernschaden erhöhen den gewichteten Basisschaden der jeweiligen Waffe. Härte reduziert eingehenden Schaden prozentual mit abnehmendem Zusatznutzen. Waffenwerte und Verteidigung wurden dazu neu abgestimmt. [Schaden und Verteidigung](docs/DAMAGE_DEFENSE_BALANCE.md).
- **Putzeifer und Bewegung verwenden additive Prozentboni.** Speichel zählt Regenerationspunkte und heilt einzelne HP in passenden Zeitabständen; die vorher sehr starke Regeneration wurde abgeschwächt. [Tempo und Regeneration](docs/STATS_BALANCE.md).
- Gold fällt unabhängig von XP und in frühen Wellen häufiger. Shoppreise steigen mit jeder Welle entlang der untersuchten Brotato-Kurve; gemerkte Angebote behalten ihren Preis. [Economy und Messungen](docs/ECONOMY_BALANCE.md).
- **Vier statt drei Angebote** im Shop und beim Levelaufstieg. Neue Nah-/Fernschaden-Boni berücksichtigen die passenden ausgerüsteten Waffen.
- Gleiche Waffen belegen bei freien Händen eigene Plätze. Manuelle Fusionen reichen bis Stufe IV; bei voller Ausrüstung kann ein passender Kauf direkt fusionieren. Verkäufe verlangen eine Bestätigung und erstatten einen Teil der ausgegebenen Münzen.

### Bedienung und Darstellung

- Kompakter, responsiver Shop: vier Angebote nebeneinander bei ausreichend Platz, angepasste Anordnung auf kleinen Bildschirmen und größere ausgerüstete Waffenplätze.
- Preis- und Merken-Buttons bleiben pro Ansicht an festen Positionen und haben einheitliche Größen. Ein Pin markiert gemerkte Angebote; Neu würfeln sitzt oben bei den Angeboten, der Startbutton unten rechts.
- Gesammelte Items und Relikte bleiben als Icons mit Anzahl sichtbar. Hover und Antippen zeigen Namen, Stats und Effekte.
- Der zusätzliche Wellenprofil-Text im Shopkopf entfällt; die Gegnermischungen bleiben aktiv.
- Touch-Joystick und angepasste Menüs für mobile Geräte, einschließlich kleiner Querformat-Ansichten.
- Eigene gemalte Icons für alle zehn Stats; Glanz und Zahnglück sind unterscheidbar. Level-up-Icons passen vollständig in ihre Karten.
- Waffenvergleiche zeigen die aktuellen Buildwerte. Mehrere Darstellungs- und Zeichensatzprobleme wurden behoben.

### Korrekturen, Spielstände und Entwicklung

- **Seltenheit bei mehreren vorgemerkten Levelaufstiegen korrigiert:** Ein Sprung von Level 8 auf 10 wertet die Auswahl für Level 9 und 10 getrennt aus. Der garantierte Bonus eines Meilensteins gilt nur für den jeweiligen Levelaufstieg.
- Speichern/Fortsetzen bewahrt unter anderem ausstehende Belohnungen, Relikte, Schwierigkeitsgrad, Wellenlänge, gemerkte Angebote und Boss-Eskalation. Alte Statwerte werden in das neue Modell umgerechnet; die Versionsanhebung erfordert keinen Spielstand-Reset.
- Kampf-Telemetrie im Debug-Build zeigt DPS, Kills pro Sekunde, Gegnerdruck, Schaden, Boss-Kampfzeit und Economy. Der Run-Rückblick fasst Sieg oder Niederlage zusammen; JSON-Berichte erleichtern Balance-Vergleiche.
- Lokales Debug-Menü zum gezielten Testen von Waffen, Items, Stats und Wellen. Die automatisierte Testsuite wurde auf 46 Tests für Gameplay, Belohnungsablauf, Spielstände und UI erweitert.

## 0.1.0 · Spielbare Grundlage — 29.09.2026

Rückblickend dokumentierter Stand beim Einführen der Versionsanzeige ([Commit 197b5d8](https://github.com/othaldo/denti/commit/197b5d8)).

- Manuelle Bewegung und automatische Angriffe in einer scrollenden Arena.
- 20 Wellen zu je 45 Sekunden, vier normale Gegnertypen und Bosskämpfe in Welle 5, 10, 15 und 20.
- Acht Waffen mit Handkosten und Fusionen bis Stufe IV, 18 stapelbare Shop-Items und acht Level-up-Stats.
- Drei Shopangebote und drei Level-up-Boni; Seltenheit, Glück, Neu würfeln, Waffenverkauf und buildabhängige Shopgewichtung.
- Beute wird am Wellenende eingesammelt. Level-up-Auswahlen unterbrechen zu diesem Zeitpunkt noch den Kampf.
- Hauptmenü, Pause, Optionen, automatische Spielstände und Fortsetzen.
- Musik, Kampfgeräusche, Lautstärkeregler und optionale FPS-Anzeige.
- Automatisierte Tests sowie Godot-Web-Export und Veröffentlichung auf GitHub Pages.
