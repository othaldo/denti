# Wachstumswaffen

Stand: 30.11.2026. Vier neue Waffen steigern mit ihren Todesstößen ein Attribut
von Denti für den Rest des Runs.

| Waffe | Art | Attribut je Stufe |
|---|---|---|
| Sportmundschutz | Schild (für andere Klassen nach Hüter-Sieg mit ihm) | +1 Härte |
| Beißring | Nahkampf | +4 % Bisskraft |
| Schallzahnbürste | schneller Nahkampf | +5 Putzeifer |
| Goldzahn | Geschoss | +10 Zahnglück, dazu 8 % Extramünze je Todesstoß |

## Regeln

- **Nur der Todesstoß zählt**, und nur für das Exemplar, das ihn ausgeführt hat
  (`WeaponAttackShapes.hit` meldet ihn über `instance_uid`). Treffer ohne Kill,
  Blutungsticks und Effekte ohne Waffe zählen nicht. Zwei gleiche Waffen zählen
  getrennt.
- **Schwelle je Mk-Stufe:** 30 / 25 / 20 / 15 Todesstöße pro Attributstufe
  (`WeaponData.growth_kills`).
- **Obergrenze:** höchstens 5 Stufen je Mk-Stufe eines Exemplars (Mk I 5,
  Mk IV 20), damit nichts ausufert (`WeaponData.GROWTH_STEPS_PER_TIER`).
- Der Gewinn geht über `PlayerStats.apply_upgrade` direkt an Denti und bleibt
  auch nach einem Verkauf.
- **Fusion** addiert Zähler und erreichte Stufen beider Exemplare.
- **Speichern:** Zähler und Stufen liegen im Waffeneintrag (`growth`).
- Jede neue Stufe zeigt kurz einen goldenen Hinweis über Denti.
- **Wirtschaft erzeugt:** Der Goldzahn zieht keine Beute heran, er erzeugt
  zusätzliche Münzen.

- **Freischaltung:** Beißring ab 60 % Bisskraft, Schallzahnbürste ab 50 %
  Putzeifer, Goldzahn ab 100 Zahnglück am Ende einer Welle. Der Sportmundschutz
  folgt der Schildregel des Hüters.

Tests: `tests/weapon_growth.gd`.
