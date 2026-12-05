# Elementverzauberung wandelt den Waffenschaden um

Stand: 05.12.2026. Ein gewähltes Element kommt nicht mehr zusätzlich zum
Grundschaden dazu, sondern ersetzt das bisherige Element der Waffe vollständig.

## Regeln

- **Gesamter Schaden wird zum Element.** Ein Wasserstrahl mit Feuer verursacht
  nur noch Feuerschaden. Der Grundtreffer und der direkte Elementanteil derselben
  Verzauberung erscheinen als **eine** Schadenszahl in der Elementfarbe.
  Treffer ohne Element bleiben weiß.
- **Resistenzen und Schwächen gelten für den ganzen Treffer**, nicht mehr nur für
  das Zusatzpaket: Wasser trifft Zucker mit +50 %, Feuer Plaque mit −25 %.
- **Schadensart wechselt mit:** Feuer, Eis, Gift, Elektro, Wasser, Blutung → Schnitt,
  Weihe (alt) → Licht. Waffenbeschreibung, Shop, Dentipedia und Item-/Relikt-
  Synergien (Leitlack, Kettenitems, Komplettgebiss, Gezeiten-Siegel, Spülpfützen,
  Klassenfreischaltungen) verwenden die neue Schadensart.
- **Mitgebrachte Elementeffekte des alten Elements enden:** Nässe von Wasserwaffen
  und Schnitt-Blutung entfallen bei einem anderen Element. Wasser auf einer
  Wasserwaffe und Blutung auf einer Schnittwaffe behalten sie.
- **Waffeneigenschaften bleiben:** Bohrer gegen Bosse und Schnitt gegen unverletzte
  Ziele hängen an der Waffenform (`WeaponData.form_type()`), nicht am Element.
  Schmelzbruch-Freilegung zählt dagegen als Schadensart und folgt dem Element.
- **Eigenes Element behält das Aussehen:** Wasser auf Wasserwaffen und Elektro auf
  Leitern verändern weder Waffenbild noch Geschosse oder Einschläge. Physische
  Waffen (auch Schnitt mit Blutung) zeigen weiterhin ihre gemalte Elementform.
- Elementrollen (Glut, Giftaufbau, Kettenblitz, Eissplitter, Verlangsamung, Nässe)
  und Zeitschäden bleiben unverändert; DoT-Ticks zeigen weiter eigene Zahlen.
- Die Elementauswahl nennt die Umwandlung im Beschreibungstext.

## Umsetzung

`WeaponElementConversion.apply()` läuft in `WeaponRolls.with_affixes()` auf der
frischen Katalogkopie. Sie setzt `damage_element`, `form_damage_type`,
`element_native` (gespeicherte Felder, überstehen Kopien und Fortsetzen) und
übernimmt die Schadensart aus `WeaponAffixData.damage_type`.
`Enemy.take_damage()` wendet die Elementresistenz auf den Grundtreffer an und
meldet über `damaged(position, amount, element)` eine gemeinsame Zahl.
`DamageNumberBatch.stack()` fasst nur Zahlen derselben Farbe zusammen.
Telemetrie trennt weiterhin Grund- und Elementanteil (`affix_*`).

`tests/element_conversion.gd` prüft Schadensart, Ränder, Aussehen, Bossbonus,
Resistenz, eine Zahl je Treffer, Beschreibungstext und Zahlenstapel.
