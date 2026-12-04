# Wellenabschluss-Hub

**Status:** Konzept; erster lokaler Stand für neue Talent-Runs, siehe [Feinkonzept](POST_WAVE_HUB_IMPLEMENTATION.md). Ausgangspunkt: Denti 0.15.0.

## Warum?

Zwischen den Wellen gibt es inzwischen viel zu entscheiden: Skillpunkte verteilen, Waffen verzaubern, im Shop einkaufen. Das gehört zu Denti und soll bleiben. Wenn man aber nach jeder Welle mehrere Screens lesen oder wegklicken muss, kann sich selbst eine späte Welle kurz anfühlen. Der erste Versuch ändert deshalb den Ablauf zwischen den Wellen, nicht die Wellenlänge.

## Vorschlag

1. **Beute einsammeln wie bisher.** Der Kampf wird dafür nicht zusätzlich unterbrochen. Der Hub erscheint erst nach der Beutesammlung.
2. **„Welle X geschafft“ mit einem kurzen Blick auf die Ausbeute.** Die verdienten Münzen ticken hoch, daneben stehen neue Skillpunkte aus Level-ups und neue Verzauberungspunkte aus eingesammelten Kapseln. Zuwachs und verfügbarer Gesamtstand sind unterscheidbar, zum Beispiel `+2 neu · 3 verfügbar`. Die Zahlenanimation ist kurz, blockiert keine Eingabe und entfällt bei reduzierter Bewegung.
3. **Die Übersicht ist zugleich Navigation.** Münzen führen in den Shop, Skillpunkte in den Talentbaum und Verzauberungspunkte zur Waffenverzauberung. Wer ein Menü schließt, landet wieder im Hub. Dort sind Restbudget und Käufe aktualisiert; die Beuteanimation läuft bei der Rückkehr nicht erneut. Die vorhandenen Menüs und Entscheidungen bleiben erhalten.
4. **„Nächste Welle“ ist der gut sichtbare Hauptbutton.** Wer gerade nichts umbauen will, klickt einmal und spielt weiter. Münzen und unverbrauchte Punkte bleiben erhalten; ein ausgelassenes Shop-Angebot gilt nach den bestehenden Regeln für Angebote und Merken. Eine noch erforderliche Entscheidung, etwa eine Reliktwahl nach einem Boss, wird sichtbar angeboten und nicht stillschweigend übersprungen.

Die Übersicht braucht keine erklärenden Absätze: Symbole, Zahlen und kurze Labels reichen. Details stehen in den jeweiligen Menüs, wenn man sie öffnet. Der Hub soll auch mit Tastatur und Controller gut bedienbar sein.

## Erster Spieltest

- Normale Welle: weiter in einem Schritt, ohne Talentbaum, Verzauberung oder Shop öffnen zu müssen. Nicht ausgegebene Punkte sind nach einer weiteren Welle noch da.
- Bewusst tüfteln: in beliebiger Reihenfolge in die drei Menüs springen, dort etwas ändern und mit erkennbarem Restbudget zum Hub zurückkehren.
- Bosswelle und Fortsetzen: erforderliche Belohnungen bleiben nachvollziehbar; Beute wird beim Wiederöffnen oder Laden nicht doppelt gebucht.
- Einen Erstspieler und einen erfahrenen Tester beobachten, bei Letzterem auch spät im Run. Interessant sind die Zeit zwischen zwei Kämpfen, die freiwillig geöffneten Menüs und ob der Build im Kampf genug Zeit bekommt, sich bemerkbar zu machen.

Falls sich die Wellen nach diesem Test noch zu kurz anfühlen, längere späte Wellen separat ausprobieren. So lässt sich unterscheiden, ob die Kampfzeit zu knapp ist oder ob zu viele Pflichtstopps den Run bremsen.

Siehe auch: [Roadmap](ROADMAP.md) · [UI/UX-Plan](UI_UX_PLAN.md).
