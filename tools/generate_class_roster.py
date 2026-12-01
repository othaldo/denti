"""Generate class and talent-tree resources for the roster classes.

Writes data/classes/<id>.tres and data/talents/<id>.tres for Zahnfee, Glutzahn,
Spültechniker, Frostwächter, Kräuterzahn and Hüter. Each tree has three branches of 18 grid cells
(6 rows x 3 columns): attributes and free roots, entry talents, the branch
skill in row 3, three skill modifiers in row 4 and a keystone in row 5.
Usage: python tools/generate_class_roster.py [class_id ...]
Without arguments every class is written; with ids only those.
Portraits and atlas indices are assigned here so regeneration preserves art.
"""
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PLACEHOLDER_PORTRAIT = "res://assets/denti/denti_unarmed.png"
## Painted class portraits; until a file exists the placeholder is used.
PORTRAITS = {class_id: "assets/classes/%s_portrait.png" % class_id for class_id in ["tooth_fairy", "ember", "rinser", "frost_warden", "herb_druid", "guardian", "galvanist"]}
## First DentiUIIcons.talent() index of each class atlas (8 columns x 3 rows,
## one row per branch, nodes left to right in tree order). The existing atlases
## reserve 32 + 15 + 14 cells, including Assassin's unused final cell.
ATLAS_COLUMNS = 8
ATLAS_BASE = {"tooth_fairy": 61, "ember": 85, "rinser": 109, "frost_warden": 133,
    # Kräuterzahn: own atlas loaded at runtime (DentiUIIcons.HERB_TALENT_FIRST).
    "herb_druid": 400,
    # Hüter: own atlas loaded at runtime (DentiUIIcons.GUARDIAN_TALENT_FIRST).
    "guardian": 424,
    # Galvanist: own atlas loaded at runtime (DentiUIIcons.GALVANIST_TALENT_FIRST).
    "galvanist": 448}


def a(stat, ranks):
    return ("a", stat, ranks)


def f(ranks=5):
    return ("f", ranks)


def t(id, name, desc, ranks=1, effects=None, stats=None, parent=None, icon=-1):
    return ("t", id, name, desc, ranks, effects or {}, stats or {}, parent, icon)


def s(id, name, desc, effects, icon=-1):
    return ("s", id, name, desc, effects, icon)


def m(id, name, desc, effects, ranks=1, icon=-1):
    return ("m", id, name, desc, effects, ranks, icon)


def k(id, name, desc, effects=None, stats=None, icon=-1):
    return ("k", id, name, desc, effects or {}, stats or {}, icon)


CLASSES = {
    "tooth_fairy": {
        "name": "Zahnfee",
        "tagline": "Für jeden Zahn eine Münze: Jede eingesammelte Beute feuert einen Lichtsplitter.",
        "style": ["Jede eingesammelte Beute feuert einen Lichtsplitter auf den nächsten Gegner", "Glück und Münzen machen die Splitter stärker", "Kaum Beutemagnet, weniger Waffenschaden, nur 5 Wurzeln"],
        "description": "Die Zahnfee hat kaum Beutemagnet. Jede Beute, die sie im Kampf einsammelt, feuert einen Lichtsplitter auf den nächsten Gegner; Glück verstärkt ihn, Glanz lässt ihn kritisch treffen. Ihr Dash ist ein langer Gleitflug.",
        "roots": 5,
        "starting": {"damage_bonus": -15.0, "luck": 10.0},
        "tags": ["economy", "luck", "crit"],
        "dash": {"capacity": 100.0, "cost": 100.0, "distance": 230.0, "duration": 0.3},
        "branches": ["Glanz", "Schatzkammer", "Kissen"],
        "tree": [
            [a("crit_chance", 4), t("fairy_cut", "Splitterschliff", "Lichtsplitter (beim Einsammeln von Beute) +4 Schaden je Rang.", 3, {"fairy_shard": 4}), a("damage_bonus", 6),
             a("luck", 6), t("fairy_bounce", "Lichtbrechung", "Jeder Splitter springt auf einen zweiten Gegner über (60 % Schaden).", 1, {"fairy_pierce": 1}, parent="fairy_cut"), a("attack_speed", 4),
             f(), a("crit_chance", 3), f(),
             f(), s("fairy_stardust", "Feenstaub", "Jede 20. eingesammelte Beute lässt Licht auf bis zu zwölf Gegner regnen, mit dreifachem Splitterschaden.", {"skill_stardust": 1}), a("ranged_damage", 6),
             m("stardust_fast", "Sternschnuppe", "Feenstaub schon bei jeder 15. Beute.", {"stardust_every": 5}), m("stardust_halo", "Heiligenschein", "Feenstaub heilt 5 Leben.", {"stardust_heal": 1}), m("stardust_spark", "Funkelzauber", "Feenstaub trifft immer kritisch.", {"stardust_crit": 1}),
             f(), k("fairy_glitter", "Glitzerwahn", "Splitter verursachen 50 % mehr Schaden, Waffen 10 % weniger.", {"fairy_glitter": 1}, {"damage_bonus": -10}), f()],
            [a("luck", 8), t("fairy_jingle", "Klimpergeld", "Eingesammelte Münzen feuern zwei Splitter.", 1, {"fairy_coin_double": 1}), a("speed_bonus", 6),
             a("dodge_chance", 4), t("fairy_savings", "Sparschwein", "+5 % Münzen beim Einsammeln je Rang.", 3, {"coin_bonus": 0.05}), a("max_health", 8),
             f(), a("luck", 6), f(),
             f(), s("fairy_bounty", "Kopfgeld", "Treffer an Eliten und Bossen werfen alle 3 s eine kleine Münze ab, höchstens 15 je Welle.", {"skill_bounty": 1}), a("damage_bonus", 6),
             m("bounty_gold", "Goldene Zähne", "Kopfgeld-Münzen feuern drei Splitter.", {"bounty_gold": 1}), m("bounty_fast", "Glückspilz", "Kopfgeld schon alle 2 s.", {"bounty_rate": 1}), m("bounty_sock", "Sparstrumpf", "Bis zu 10 Kopfgeld-Münzen mehr je Welle.", {"bounty_cap": 10}),
             f(), k("fairy_greed", "Habgier", "Noch kleinerer Beutemagnet, +30 Glück.", {"fairy_greed": 1}, {"luck": 30}), f()],
            [a("max_health", 15), t("fairy_down", "Daunenfedern", "Zu Wellenbeginn 1 Schild.", 1, {"wave_shield": 1}), a("armor", 15),
             a("regen", 15), t("fairy_dreams", "Süße Träume", "Eingesammelte XP heilen dich etwas. Je Rang.", 2, {"xp_heal": 0.15}), f(),
             f(), a("dodge_chance", 5), f(),
             a("dash_recovery_bonus", 6), s("fairy_pillow", "Zahnkissen", "Jede 25. eingesammelte Beute gibt 1 Schild.", {"skill_pillow": 1}), f(),
             m("pillow_feather", "Federbett", "Zahnkissen schon bei jeder 15. Beute.", {"pillow_feather": 1}), m("pillow_sleep", "Sanfter Schlaf", "Eingesammelte XP heilen zusätzlich.", {"xp_heal": 0.2}), m("pillow_guard", "Nachtwache", "Ein Zahnkissen-Schild stößt nahe Gegner weg.", {"pillow_guard": 1}),
             f(), k("fairy_sleepwalk", "Schlafwandler", "Der Gleitflug reicht 50 % weiter, −20 Schmelz.", {"dash_distance": 115}, {"max_health": -20}), f()],
        ],
    },
    "ember": {
        "name": "Glutzahn",
        "tagline": "Heiß gelaufen: Hitze aufbauen und mitten in der Horde ausbrechen.",
        "style": ["Treffer und nahe Gegner laden Hitze, bei voller Hitze bricht Feuer aus", "Je mehr Gegner um dich stehen, desto stärker der Ausbruch", "Danach kurz überhitzt; weniger Schmelz, schwache Fernwaffen"],
        "description": "Der Glutzahn lädt Hitze durch Treffer und Gedränge. Bei voller Hitze bricht eine Feuernova aus, die mit jedem nahen Gegner stärker wird. Danach greift er kurz langsamer an. Fernwaffen verursachen 20 % weniger Schaden.",
        "roots": 5,
        "starting": {"max_health": -15.0, "melee_damage": 2.0},
        "tags": ["melee", "area", "defense"],
        "branches": ["Esse", "Dampfkessel", "Hitzeschild"],
        "tree": [
            [a("melee_damage", 8), t("ember_tinder", "Zunder", "Hitze steigt 25 % schneller je Rang.", 2, {"ember_tinder": 1}), a("damage_bonus", 8),
             a("attack_speed", 4), t("ember_accel", "Brandbeschleuniger", "Ausbruch +25 % Schaden je Rang.", 3, {"ember_accelerant": 1}, parent="ember_tinder"), a("crit_chance", 3),
             f(), f(), f(),
             f(), s("ember_core", "Glutkern", "Ein Ausbruch hinterlässt 3 s brennenden Boden, der Gegner anzündet und dir Hitze gibt.", {"skill_core": 1}), a("melee_damage", 6),
             m("core_linger", "Nachglühen", "Glutkern brennt 2 s länger.", {"core_linger": 1}), m("core_sparks", "Funkenflug", "Ein Ausbruch schleudert Funken auf bis zu sechs Gegner.", {"core_sparks": 1}), m("core_forge", "Schmiedefeuer", "Im Glutkern +15 % Angriffstempo.", {"core_forge": 1}),
             f(), k("ember_wildfire", "Flächenbrand", "Ausbruch 50 % größer, Überhitzung 1.5 s länger.", {"ember_wildfire": 1}), f()],
            [a("speed_bonus", 6), t("ember_dashheat", "Kesseldruck", "Jeder Dash gibt Hitze. Je Rang.", 2, {"ember_dash_heat": 1}), a("dash_recovery_bonus", 6),
             a("dodge_chance", 4), t("ember_soles", "Heiße Sohlen", "+6 % Waffenschaden, während du dich bewegst. Je Rang.", 3, {"moving_damage": 0.06}), a("attack_speed", 4),
             f(), f(), f(),
             f(), s("ember_vent", "Druckablass", "Ein Dash bei mindestens halber Hitze löst sofort einen Ausbruch mit halber Kraft aus.", {"skill_vent": 1}), f(),
             m("vent_whistle", "Kesselpfeife", "Druckablass mit voller Kraft.", {"vent_whistle": 1}), m("vent_steam", "Volldampf", "Nach einem Druckablass kehrt etwas Wurzelkraft zurück.", {"vent_steam": 1}), m("vent_valve", "Sicherheitsventil", "Druckablass überhitzt nicht.", {"vent_valve": 1}),
             f(), k("ember_overpressure", "Überdruck", "Hitze steigt 50 % schneller, −15 Schmelz.", {"ember_overpressure": 1}, {"max_health": -15}), f()],
            [a("max_health", 15), t("ember_hide", "Hornhaut", "+2 Härte je Rang.", 3, stats={"armor": 2}), a("armor", 15),
             a("regen", 15), t("ember_cool", "Abkühlung", "Überhitzung 0.5 s kürzer je Rang.", 2, {"ember_cooling": 0.5}), f(),
             f(), a("dodge_chance", 4), f(),
             f(), s("ember_skin", "Glühende Haut", "Ab 60 % Hitze fangen Gegner, die dich berühren, Feuer.", {"skill_skin": 1}), f(),
             m("skin_asbestos", "Asbestschmelz", "Glühende Haut schon ab 40 % Hitze.", {"skin_asbestos": 1}), m("skin_slag", "Schlacke", "Glühende Haut heilt dich für jeden verbrannten Gegner etwas.", {"skin_slag": 1}), m("skin_thorns", "Glutdornen", "Wirst du getroffen, verbrennen Splitter nahe Gegner.", {"thorns": 8}),
             f(), k("ember_lava", "Lavakern", "+20 Schmelz, Hitze steigt 20 % langsamer.", {"ember_lava": 1}, {"max_health": 20}), f()],
        ],
    },
    "rinser": {
        "name": "Spültechniker",
        "tagline": "Erst wischen, dann zünden: Durch deine nasse Laufspur fließt Strom.",
        "style": ["Lauf Schleifen: Gegner auf deiner Spur werden nass", "Strom trifft laufend alle auf der Spur, Treffer springen weiter, der Dash lädt sie ganz auf", "Weniger Waffenschaden; wer stehen bleibt, hat keine Spur"],
        "description": "Der Spültechniker zieht beim Laufen eine kurze Spülspur. Gegner darauf sind nass und stehen ständig unter Strom; ein Waffentreffer auf einen von ihnen springt zu den anderen. Jeder Dash lädt die ganze Spur auf einmal auf.",
        "roots": 6,
        "starting": {"damage_bonus": -15.0},
        "tags": ["chain", "area", "ranged"],
        "branches": ["Leitung", "Spülung", "Wartung"],
        "tree": [
            [a("ranged_damage", 8), t("rinse_copper", "Kupferader", "Strom auf der Spur +10 % Schaden je Rang.", 3, {"rinse_copper": 1}), a("damage_bonus", 8),
             a("attack_speed", 4), t("rinse_conductor", "Mehrleiter", "Strom springt auf einen weiteren Gegner je Rang.", 2, {"rinse_conductor": 1}, parent="rinse_copper"), a("crit_chance", 3),
             f(), f(), f(),
             f(), s("rinse_short", "Kurzschluss", "Schließt deine Spur eine Schleife, explodiert sie in alles darin.", {"skill_short": 1}), a("ranged_damage", 6),
             m("short_power", "Starkstrom", "Kurzschluss +50 % Schaden.", {"short_power": 1}), m("short_rain", "Funkenregen", "Jeder Kurzschluss lädt auch die ganze Spur auf.", {"short_rain": 1}), m("short_ground", "Erdung", "Trifft ein Kurzschluss fünf Gegner, gibt er 1 Schild (alle 8 s).", {"short_ground": 1}),
             f(), k("rinse_pressure", "Hochdruck", "Spülstoß 50 % stärker, −20 Schmelz.", {"rinse_pressure": 1}, {"max_health": -20}), f()],
            [a("speed_bonus", 6), t("rinse_hose", "Langer Schlauch", "Längere Spur je Rang.", 2, {"rinse_hose": 1}), a("luck", 8),
             a("dodge_chance", 4), t("rinse_drip", "Tropfnass", "Die Spur bleibt 1.5 s länger je Rang.", 2, {"rinse_drip": 1}), a("dash_recovery_bonus", 6),
             f(), f(), f(),
             f(), s("rinse_flood", "Schwall", "Dein Dash schiebt nasse Gegner in Dashrichtung.", {"skill_flood": 1}), f(),
             m("flood_suction", "Sog", "Schwall zieht nasse Gegner zu dir, statt sie wegzuschieben.", {"flood_suction": 1}), m("flood_puddles", "Pfützenteppich", "Dein Dash hinterlässt Spülpfützen auf der Spur.", {"flood_puddles": 1}), m("flood_foam", "Schaumbad", "Gegner auf der Spur werden zusätzlich verlangsamt.", {"flood_foam": 1}),
             f(), k("rinse_mop", "Wischmop", "Die Spur wird viel länger, Waffen −10 % Schaden.", {"rinse_hose": 2}, {"damage_bonus": -10}), f()],
            [a("max_health", 15), t("rinse_scale", "Kalkschicht", "+2 Härte je Rang.", 3, stats={"armor": 2}), a("armor", 15),
             a("regen", 15), t("rinse_soothe", "Spülwasser", "+0.4 Speichel je Rang.", 3, stats={"regen": 0.4}), f(),
             f(), a("dodge_chance", 4), f(),
             f(), s("rinse_shower", "Notdusche", "Sinkt dein Leben unter ein Drittel, spült eine Welle Gegner und Geschosse weg und heilt dich, höchstens alle 20 s.", {"skill_shower": 1}), f(),
             m("shower_scale", "Kalkschutz", "Die Notdusche gibt 1 Schild.", {"shower_scale": 1}), m("shower_rinse", "Nachspülen", "Notdusche schon alle 12 s.", {"shower_rinse": 1}), m("shower_stone", "Tropfsteinschild", "Notdusche schon bei halbem Leben.", {"shower_stone": 1}),
             f(), k("rinse_seal", "Abdichtung", "Zu Wellenbeginn 2 Schilde, −15 % Bewegung.", {"wave_shield": 2}, {"speed_bonus": -15}), f()],
        ],
    },
    "frost_warden": {
        "name": "Frostwächter",
        "tagline": "Bis hierhin und nicht weiter: Hinter deinem Dash steht eine Eiswand.",
        "style": ["Dash von der Horde weg: Die Wand quer hinter dir staut sie", "Wer lange an der Wand steht, wird spröde", "Langsamer, nur ein Dash; Bosse brechen durch"],
        "description": "Der Frostwächter stellt nach jedem Dash eine Eiswand quer hinter sich. Gewöhnliche Gegner kommen nicht hindurch, stauen sich davor, werden verlangsamt und nach kurzer Zeit spröde. Bosse zerbrechen die Wand. Geschosse fliegen hindurch, außer mit Bollwerk.",
        "roots": 6,
        "starting": {"speed_bonus": -10.0, "armor": 2.0},
        "tags": ["defense", "shield", "area", "crit"],
        "dash": {"capacity": 100.0, "cost": 100.0, "distance": 150.0, "duration": 0.16, "recharge_rate": 18.0},
        "branches": ["Gletscher", "Bruch", "Wacht"],
        "tree": [
            [a("armor", 10), t("frost_thick", "Dicke Wand", "Eiswände halten 1 s länger je Rang.", 2, {"frost_thick": 1}), a("max_health", 10),
             a("dash_recovery_bonus", 6), t("frost_reach", "Weite Wand", "+20 % Dashweite und damit längere Eiswände je Rang.", 2, {"dash_distance": 30}), a("regen", 10),
             f(), t("frost_spikes", "Zackenwand", "Gegner an einer Eiswand nehmen laufend Schaden.", 1, {"wall_spikes": 1}), f(),
             f(), s("frost_wave", "Frostwelle", "Vergeht eine Eiswand, zerspringt sie in Eissplitter, die Gegner treffen und spröde machen.", {"skill_frostwave": 1}), f(),
             m("wall_lasting", "Dauerfrost", "Eiswände halten 1.5 s länger.", {"wall_lasting": 1}), m("wall_slide", "Rutschbahn", "Die Eiswand stößt Gegner ein Stück zurück.", {"wall_slide": 1}), m("wave_avalanche", "Lawine", "Doppelt so viele Eissplitter.", {"wave_avalanche": 1}),
             f(), k("frost_permafrost", "Permafrost", "Eiswände halten doppelt so lang, −10 % Bewegung.", {"frost_permafrost": 1}, {"speed_bonus": -10}), f()],
            [a("melee_damage", 8), t("frost_bite", "Kältebiss", "Gegner werden an einer Eiswand schneller spröde.", 1, {"frost_bite": 1}), a("damage_bonus", 8),
             a("crit_chance", 3), t("frost_pick", "Eispickel", "+2 Nahschaden je Rang.", 3, stats={"melee_damage": 2}), a("attack_speed", 4),
             f(), f(), f(),
             f(), s("frost_shatter", "Zerschmettern", "Ein Treffer auf einen spröden Gegner zerschmettert ihn: Zusatzschaden und Splitter auf zwei Nachbarn.", {"skill_shatter": 1}), t("frost_hammer", "Schwerer Hammer", "Zerschmettern +20 % Schaden je Rang.", 3, {"frost_hammer": 1}),
             m("shatter_chain", "Kettenbruch", "Splitter zerschmettern auch andere spröde Gegner.", {"shatter_chain": 1}), m("shatter_icicles", "Eiszapfen", "Zwei Splitter mehr.", {"shatter_icicles": 1}), m("shatter_shock", "Schockfrost", "Zerschmettern trifft kritisch.", {"shatter_shock": 1}),
             f(), k("frost_glass", "Glasschmelz", "+15 % Schaden, −20 Schmelz.", stats={"damage_bonus": 15, "max_health": -20}), f()],
            [a("max_health", 15), t("frost_layer", "Eisschicht", "+2 Härte je Rang.", 3, stats={"armor": 2}), a("armor", 15),
             a("regen", 15), t("frost_coat", "Frostmantel", "Zu Wellenbeginn 1 Schild.", 1, {"wave_shield": 1}), f(),
             f(), a("dodge_chance", 4), t("frost_bulwark", "Bollwerk", "Eiswände halten auch gegnerische Geschosse auf.", 1, {"wall_bulwark": 1}, icon=156),
             f(), s("frost_armor", "Eispanzer", "Eine neue Eiswand gibt 1 Schild, höchstens alle 8 s.", {"skill_icearmor": 1}), f(),
             m("armor_rime", "Raureif", "Eispanzer schon alle 5 s.", {"armor_rime": 1}), m("armor_breath", "Frostatem", "Blockt ein Schild, werden nahe Gegner stark unterkühlt.", {"armor_breath": 1}), m("armor_stare", "Kältestarre", "Blockt ein Schild, werden nahe Gegner weggestoßen.", {"armor_stare": 1}),
             f(), k("frost_fortress", "Festung", "+6 Härte, −15 % Bewegung.", stats={"armor": 6, "speed_bonus": -15}), f()],
        ],
    },
    "herb_druid": {
        "name": "Kräuterzahn",
        "tagline": "Erst säen, dann ernten: Heilkräuter kämpfen für dich.",
        "style": ["Der Pflanzstab setzt im Angriffstakt Salbeitriebe, die auf Gegner schießen", "Putzeifer lässt den Garten wachsen, Fernschaden stärkt die Schüsse", "Denti selbst kämpft nicht; wer flieht, lässt seinen Garten zurück"],
        "description": "Der Kräuterzahn trägt nur Pflanzstäbe, Talente öffnen Wurzeln für bis zu drei. Im Angriffstakt pflanzt er dort, wo er steht, einen Salbeitrieb, der selbstständig schießt. Pflanzen verwelken nach einer Weile; je schneller er pflanzt, desto größer wird sein Garten. Gegner nutzen Pflanzen bei Kontakt ab, Bosse zertrampeln sie.",
        "roots": 1,
        "exclusive": "planting_staff",
        # Denti itself does not fight: a little extra enamel bridges the first waves.
        "starting": {"max_health": 20.0, "armor": 2.0},
        "tags": ["ranged", "area", "crit"],
        "branches": ["Salbeibeet", "Kamillenhain", "Nelkenhecke"],
        "tree": [
            [a("ranged_damage", 8), t("herb_thorns", "Dornen", "Salbeischüsse durchbohren einen weiteren Gegner.", 1, {"herb_pierce": 1}), a("attack_speed", 4),
             a("crit_chance", 4), t("herb_dense", "Dichtes Beet", "Pflanzstäbe pflanzen 10 % schneller. Je Rang.", 2, {"herb_rate": 1}), f(),
             f(), t("herb_staff_two", "Zweiter Stab", "Öffnet eine Wurzel für einen weiteren Pflanzstab aus dem Shop. Jeder Stab pflegt seinen eigenen Garten mit eigenem Element.", 1, {"extra_roots": 1}), a("ranged_damage", 6),
             f(), s("herb_shrub", "Salbeistrauch", "Jeder fünfte Salbeitrieb wächst zu einem Strauch, der eine Salve auf mehrere Gegner feuert.", {"skill_shrub": 1}), a("damage_bonus", 6),
             m("shrub_wild", "Wildwuchs", "Schon jeder vierte Salbeitrieb wird ein Strauch.", {"shrub_wild": 1}), m("shrub_seeds", "Samenschuss", "Strauch-Salven feuern zwei Samen mehr.", {"shrub_seeds": 2}), t("herb_staff_three", "Dritter Stab", "Öffnet eine weitere Wurzel für einen dritten Pflanzstab.", 1, {"extra_roots": 1}, parent="herb_staff_two"),
             f(), k("herb_monoculture", "Monokultur", "Nur noch Salbei, keine Kamille und Nelke; dafür leben Pflanzen 50 % länger.", {"herb_monoculture": 1}), f()],
            [a("regen", 10), t("herb_soothe", "Beruhigend", "Pflanzen in deiner Nähe heilen dich langsam.", 1, {"herb_soothe": 1}), a("max_health", 10),
             a("attack_speed", 4), t("herb_can", "Gießkanne", "Pflanzen leben 2 s länger je Rang.", 2, {"herb_life": 2}), f(),
             f(), t("herb_pollen", "Blütenstaub", "+5 % Putzeifer je Rang.", 3, stats={"attack_speed": 5}), a("armor", 8),
             f(), s("herb_totem", "Kamillentotem", "Jede vierte Pflanzung ist ein Kamillentotem. Seine Aura gibt dir mehr Angriffstempo, lässt Salbeitriebe darin schneller schießen und heilt dich langsam.", {"skill_totem": 1}), a("regen", 8),
             m("totem_wreath", "Großer Kranz", "Die Totem-Aura wird deutlich größer.", {"totem_wreath": 1}), m("totem_tea", "Kamillentee", "In einer Totem-Aura erhältst du alle 8 s einen Schild.", {"totem_tea": 1}), m("totem_cutting", "Ableger", "Verwelkt ein Totem, wächst an seiner Stelle ein Salbeitrieb.", {"totem_cutting": 1}),
             f(), k("herb_ceremony", "Teezeremonie", "Totems wirken doppelt so stark, aber du bist in ihrer Aura langsamer.", {"herb_ceremony": 1}), f()],
            [a("armor", 10), t("herb_numb", "Betäubung", "Salbeischüsse verlangsamen kurz.", 1, {"herb_numb": 1}), a("max_health", 10),
             a("speed_bonus", 5), t("herb_tendril", "Ranken", "Jeder Dash setzt an seinem Startpunkt einen Salbeitrieb.", 1, {"herb_tendril": 1}), f(),
             f(), t("herb_hedge", "Hecke", "Pflanzen halten 50 % mehr Gegnerkontakt aus je Rang.", 2, {"herb_hedge": 0.5}), a("dodge_chance", 4),
             f(), s("herb_clove", "Nelkenknospe", "Jede vierte Pflanzung ist eine Nelkenknospe. Gegner in ihrer Nähe sind verlangsamt und nehmen 15 % mehr Waffenschaden, auch Bosse.", {"skill_clove": 1}), a("dash_recovery_bonus", 6),
             m("clove_oil", "Nelkenöl", "Nelkenknospen betäuben stärker: 25 % mehr Waffenschaden.", {"clove_oil": 1}), m("clove_burst", "Platzende Knospe", "Eine verwelkende Nelkenknospe platzt und trifft Gegner in ihrer Nähe.", {"clove_burst": 1}), m("clove_snare", "Würgeranke", "Gegner, die zum ersten Mal an eine Nelkenknospe geraten, bleiben kurz hängen. Bosse nicht.", {"clove_snare": 1}),
             f(), k("herb_poison_garden", "Giftgarten", "Nelkenknospen vergiften statt zu verlangsamen.", {"herb_poison_garden": 1}), f()],
        ],
    },
    "guardian": {
        "name": "Hüter",
        "tagline": "Von vorn kommt nichts durch: Dein Schild fängt ab, was dich angreift.",
        "style": ["Trägt nur Schilde; jeder deckt einen eigenen Abschnitt vor Denti", "Jeder Block lädt Last auf seinen Schild; bricht er, klafft dort eine Lücke", "In Gegner hineinlaufen rammt sie; Treffer von der Seite beißen doppelt"],
        "description": "Der Hüter trägt nur Schilde, höchstens vier. Jeder Schild deckt einen eigenen Abschnitt vor ihm ab und fängt Bisse, Anstürme und Geschosse von dort ab. Treffer von der Seite oder von hinten beißen doppelt, solange ein Schild steht; Bodengefahren erwischen ihn voll. Jeder Block lädt Last auf den Schild, der ihn fängt; bricht er, klafft dort kurz eine Lücke. Wer in Gegner hineinläuft, rammt sie mit den Schilden. Sein Dash ist ein Schildstoß.",
        "roots": 4,
        # Nahkampf only: the shield matters when Denti stands in the horde.
        "roles": ["shield"],
        "starting": {"speed_bonus": -10.0, "max_health": 10.0},
        "tags": ["defense", "shield", "melee"],
        # Schildstoß: a short lunge; two per full root power.
        "dash": {"capacity": 100.0, "cost": 50.0, "distance": 60.0, "duration": 0.1, "contact_damage_multiplier": 1.0},
        "branches": ["Spiegel", "Stampfer", "Vorhut"],
        "tree": [
            [a("armor", 10), t("guard_wide", "Breiter Schild", "Der Schild deckt einen breiteren Bogen ab. Je Rang.", 2, {"guard_arc": 1}, icon=424), a("max_health", 10),
             a("crit_chance", 3), t("guard_parry", "Parade", "Ein abgefangener Ansturm lässt den Stürmer kurz taumeln. Ein Boss zeigt dann kurz eine Blöße und nimmt 20 % mehr Waffenschaden, höchstens alle 6 s.", 1, {"guard_parry": 1}, parent="guard_wide", icon=426), a("regen", 10),
             f(), a("armor", 6), f(),
             f(), s("guard_mirror", "Spiegelschild", "Abgefangene Geschosse fliegen zum nächsten Gegner vor dir zurück. Nahkämpfer, die du abfängst, erleiden Rückschlagschaden.", {"skill_mirror": 1}, icon=425), a("melee_damage", 6),
             m("mirror_pierce", "Hochglanz", "Zurückgeworfene Geschosse treffen auch den nächsten Gegner dahinter.", {"mirror_pierce": 1}, icon=427), m("mirror_hunter", "Kopfjäger", "Spiegelschüsse suchen sich bevorzugt Eliten und Bosse.", {"mirror_hunter": 1}, icon=428), m("mirror_shards", "Splitterkante", "Rückschlag trifft auch die Gegner neben dem Angreifer, halb so stark.", {"mirror_shards": 1}, icon=429),
             f(), k("guard_mirror_wall", "Spiegelwand", "Spiegel- und Rückschlagschaden doppelt, aber jeder Block lädt 30 % mehr Last.", {"guard_mirror_wall": 1}, icon=430), f()],
            [a("melee_damage", 8), t("guard_heavy", "Schwerer Stoß", "Schildstoß +20 % Schaden je Rang.", 3, {"guard_shove": 1}, icon=432), a("damage_bonus", 8),
             a("dash_recovery_bonus", 6), t("shove_wide", "Weiter Stoß", "Der Schildstoß reicht weiter und trifft einen breiteren Kegel.", 1, {"shove_wide": 1}, parent="guard_heavy", icon=434), a("max_health", 10),
             f(), a("melee_damage", 6), f(),
             f(), s("guard_quake", "Erdstoß", "Ein Schildstoß mit mehr als vier Fünfteln Last trifft rundherum statt nur nach vorn, mit 50 % mehr Schaden.", {"skill_quake": 1}, icon=433), a("damage_bonus", 6),
             m("quake_after", "Nachbeben", "Kurz nach dem Erdstoß folgt eine zweite Welle mit halbem Schaden.", {"quake_after": 1}, icon=435), m("quake_early", "Frühes Beben", "Erdstoß schon ab drei Fünfteln Last.", {"quake_early": 1}, icon=436), m("quake_heal", "Atempause", "Der Erdstoß heilt dich um 1 je getroffenem Gegner, höchstens 8.", {"quake_heal": 1}, icon=437),
             f(), k("guard_strain", "Zerreißprobe", "Last sinkt nicht mehr von selbst, nur der Schildstoß leert sie. Schildstoß +50 % Schaden.", {"guard_strain": 1}, icon=438), f()],
            [a("speed_bonus", 6), t("guard_steady", "Zähe Deckung", "Last sinkt nach einem Block schneller wieder ab. Je Rang.", 3, {"guard_recover": 1}, icon=440), a("max_health", 10),
             a("regen", 10), t("guard_thick", "Dicker Schmelz", "Der Schild hält mehr aus, bevor er bricht. Je Rang.", 3, {"guard_thick": 1}, icon=442), a("dodge_chance", 4),
             f(), t("guard_repair", "Schnelle Reparatur", "Nach einem Bruch ist der Schild schneller wieder da. Je Rang.", 2, {"guard_repair": 1}, parent="guard_thick", icon=443), f(),
             f(), s("guard_ram", "Ramme", "Läufst du mit dem Schild in Gegner, schiebst du sie vor dir her und lädst nur halb so viel Last. Prallen sie gegen andere Gegner, nehmen beide Schaden. Bosse lassen sich nicht schieben.", {"skill_ram": 1}, icon=441), a("armor", 6),
             m("ram_plough", "Schneepflug", "Die Ramme schiebt weiter und trifft einen größeren Umkreis.", {"ram_plough": 1}, icon=444), m("ram_sprint", "Sturmlauf", "Nach einer Ramme läufst du 2 s lang 10 % schneller.", {"ram_sprint": 1}, icon=445), t("guard_back", "Rückendeckung", "Ein Treffer von hinten macht halben statt doppelten Schaden, höchstens alle 8 s.", 1, {"guard_back": 1}, icon=446),
             f(), k("guard_unstoppable", "Unaufhaltsam", "Kein Bewegungsmalus mehr, aber nach einem Bruch dauert die Reparatur doppelt so lange.", {"guard_unstoppable": 1}, {"speed_bonus": 10}, icon=447), f()],
        ],
    },
    "galvanist": {
        "name": "Galvanist",
        "tagline": "Laufen lädt, Funken entladen: Dein Strom springt von Gegner zu Gegner.",
        "style": ["Trägt nur Leiter; jeder Treffer springt weiter, auch ohne Wasser", "Laufen lädt die Spannung, der Dash entlädt sie als Funkenring", "Volle Spannung zu lange halten löst einen Kurzschluss aus"],
        "description": "Der Galvanist trägt nur Leiter, höchstens vier. Jeder Leitertreffer springt zum nächsten Gegner weiter, ohne Nässe. Laufen lädt seine Spannung; der Dash entlädt sie als Ring aus Funken, die über den Boden kriechen. Volle Spannung macht ihn schneller, doch hält er sie zu lange, schlägt ein Kurzschluss in ihn ein.",
        "roots": 4,
        "roles": ["conductor"],
        "starting": {"speed_bonus": 5.0, "max_health": -5.0},
        "tags": ["ranged", "area", "mobility"],
        "branches": ["Funkenkriecher", "Kettenblitz", "Spannung"],
        "tree": [
            [a("ranged_damage", 6), t("galv_restless", "Unruhe", "Funken leben 30 % länger. Je Rang.", 2, {"galv_restless": 1}), a("attack_speed", 8),
             a("crit_chance", 3), t("galv_spark_flight", "Funkenflug", "+1 Funke bei jedem Funkenangriff und jeder Entladung. Je Rang.", 2, {"galv_spark_flight": 1}), a("speed_bonus", 5),
             f(), t("galv_ground", "Erdschluss", "Ein Funke, der nichts trifft, hinterlässt kurz einen Stromfleck, der Gegner darauf trifft.", 1, {"galv_ground": 1}), f(),
             f(), s("galv_spark_swarm", "Funkenschwarm", "Jeder vierte Leiterangriff schickt zusätzlich sechs Funken zu den drei nächsten Gegnern.", {"skill_spark_swarm": 1}), a("ranged_damage", 4),
             m("galv_split", "Teilung", "Ein Funke teilt sich beim ersten Treffer in zwei kleinere.", {"galv_split": 1}), m("galv_hunter", "Jäger", "Funken lenken zum nächsten Gegner.", {"galv_hunter": 1}), m("galv_afterglow", "Nachglühen", "Stromflecken halten doppelt so lange und treffen öfter.", {"galv_afterglow": 1}),
             f(), k("galv_storm_floor", "Gewitterboden", "Funken laufen durch Gegner hindurch statt zu verlöschen, machen dafür halben Schaden.", {"galv_storm_floor": 1}), f()],
            [a("damage_bonus", 6), t("galv_conductor", "Ableiter", "Kettenblitze springen einmal weiter. Je Rang.", 2, {"galv_conductor": 1}), a("crit_chance", 3),
             a("ranged_damage", 5), t("galv_low_loss", "Verlustarm", "Jeder Sprung verliert 30 % weniger Schaden. Je Rang.", 2, {"galv_low_loss": 1}), a("attack_speed", 6),
             f(), t("galv_ignition", "Zündfunke", "Der erste Sprung trifft mit 20 % Chance anderthalbfach. Je Rang.", 2, {"galv_ignition": 1}), f(),
             f(), s("galv_fork", "Gabelblitz", "Jeder fünfte Kettenblitz gabelt sich beim ersten Ziel in eine zweite Kette.", {"skill_fork": 1}), a("damage_bonus", 5),
             m("galv_reach", "Weite", "Sprünge reichen 30 % weiter.", {"galv_reach": 1}), m("galv_final_blast", "Schlussknall", "Der letzte Sprung einer Kette entlädt sich um sein Ziel.", {"galv_final_blast": 1}), m("galv_nerve", "Nervenreiz", "Das letzte Ziel einer Kette zuckt kurz und bleibt stehen. Bosse nicht.", {"galv_nerve": 1}),
             f(), k("galv_backlash", "Rückschlag", "Eine Kette springt einmal zu ihrem ersten Ziel zurück, verliert aber doppelt so viel je Sprung.", {"galv_backlash": 1}), f()],
            [a("speed_bonus", 6), t("galv_friction", "Reibung", "Laufen lädt 25 % schneller. Je Rang.", 3, {"galv_friction": 1}), a("max_health", 10),
             a("dash_recovery_bonus", 6), t("galv_condenser", "Kondensator", "Volle Spannung hält 1,5 s länger bis zum Kurzschluss. Je Rang.", 2, {"galv_condenser": 1}), a("armor", 5),
             f(), t("galv_battery", "Akku", "Im Stand fließt die Spannung erst nach einer Sekunde ab.", 1, {"galv_battery": 1}), f(),
             f(), s("galv_discharge", "Entladung", "Der Dash schickt eine Stromwelle über seinen ganzen Weg, die jeden Gegner darauf trifft.", {"skill_discharge": 1}), a("dodge_chance", 4),
             m("galv_polarity", "Polarität", "Jedes Metall-Item lädt 5 % schneller: Goldfüllung, Amalgamkern, Metallkrone, Goldsonde.", {"galv_polarity": 1}), m("galv_rod", "Blitzableiter", "Ein Kurzschluss gibt einen Schild statt Schaden, höchstens alle 20 s.", {"galv_rod": 1}), m("galv_collector", "Sammler", "Kills durch Funken geben Spannung zurück.", {"galv_collector": 1}),
             f(), k("galv_high_voltage", "Hochspannung", "Spannung reicht bis 150. Darüber treffen Leiter doppelt so hart, ein Kurzschluss kostet aber 15 % Leben.", {"galv_high_voltage": 1}), f()],
        ],
    },
}


def fmt(values):
    return "{" + ", ".join('"%s": %r' % (key, float(value)) for key, value in values.items()) + "}"


def tree_nodes(class_id, spec):
    nodes = []
    prefix = class_id.split("_")[0]
    atlas = ATLAS_BASE.get(class_id)
    for branch, cells in enumerate(spec["tree"]):
        assert len(cells) == 18, (class_id, branch, len(cells))
        skill_id = None
        painted = 0
        for index, cell in enumerate(cells):
            row, column = divmod(index, 3)
            cell_base = {"branch": branch, "row": row, "column": column}
            kind = cell[0]
            if kind == "a":
                nodes.append(dict(cell_base, id="%s_b%d_%s_%d%d" % (prefix, branch, cell[1], row, column), stat=cell[1], max_ranks=cell[2]))
            elif kind == "f":
                nodes.append(dict(cell_base, id="%s_b%d_free_%d%d" % (prefix, branch, row, column), free=True, max_ranks=cell[1]))
            elif kind == "t":
                _, id, name, desc, ranks, effects, stats, parent, icon = cell
                nodes.append(dict(cell_base, id=id, name=name, desc=desc, max_ranks=ranks, effects=effects, stats=stats, parent=parent, icon=icon))
            elif kind == "s":
                _, id, name, desc, effects, icon = cell
                skill_id = id
                nodes.append(dict(cell_base, id=id, name=name, desc=desc, max_ranks=1, effects=effects, kind="skill", icon=icon))
            elif kind == "m":
                _, id, name, desc, effects, ranks, icon = cell
                assert skill_id, (class_id, id)
                nodes.append(dict(cell_base, id=id, name=name, desc=desc, max_ranks=ranks, effects=effects, kind="modifier", parent=skill_id, icon=icon))
            elif kind == "k":
                _, id, name, desc, effects, stats, icon = cell
                nodes.append(dict(cell_base, id=id, name=name, desc=desc, max_ranks=1, effects=effects, stats=stats, kind="keystone", icon=icon))
            # An explicit icon keeps its cell (nodes added later use free cells
            # so the tree order of existing art stays put).
            if kind in "tsmk" and cell[-1] >= 0: continue
            if kind in "tsmk" and atlas is not None:
                assert painted < ATLAS_COLUMNS, (class_id, branch, painted)
                nodes[-1]["icon"] = atlas + branch * ATLAS_COLUMNS + painted
            if kind in "tsmk": painted += 1
    ids = [node["id"] for node in nodes]
    assert len(ids) == len(set(ids)), class_id
    return nodes


def write_tree(class_id, spec):
    nodes = tree_nodes(class_id, spec)
    lines = ['[gd_resource type="Resource" script_class="TalentTreeData" load_steps=%d format=3]' % (len(nodes) + 3),
             '[ext_resource type="Script" path="res://scripts/player/talent_tree_data.gd" id="1"]',
             '[ext_resource type="Script" path="res://scripts/player/talent_node_data.gd" id="2"]']
    for index, node in enumerate(nodes):
        lines += ['[sub_resource type="Resource" id="N%d"]' % index, 'script = ExtResource("2")', 'id = &"%s"' % node["id"]]
        if "name" in node:
            lines += ['display_name = "%s"' % node["name"], 'description = "%s"' % node["desc"]]
        if "stat" in node: lines.append('stat = &"%s"' % node["stat"])
        if node.get("free"): lines.append("free_attribute = true")
        if node.get("kind"): lines.append('kind = &"%s"' % node["kind"])
        if node["branch"]: lines.append("branch = %d" % node["branch"])
        if node["row"]: lines.append("row = %d" % node["row"])
        if node["column"] != 1: lines.append("column = %d" % node["column"])
        if node.get("parent"): lines.append('parent = &"%s"' % node["parent"])
        if node["max_ranks"] != 1: lines.append("max_ranks = %d" % node["max_ranks"])
        if node.get("stats"): lines.append("stat_changes = %s" % fmt(node["stats"]))
        if node.get("effects"): lines.append("effects = %s" % fmt(node["effects"]))
        if "name" in node: lines.append("icon_index = %d" % node.get("icon", -1))
    lines += ["[resource]", 'script = ExtResource("1")',
              "branches = Array[String]([%s])" % ", ".join('"%s"' % name for name in spec["branches"]),
              'nodes = Array[ExtResource("2")]([%s])' % ", ".join('SubResource("N%d")' % i for i in range(len(nodes)))]
    with open(os.path.join(ROOT, "data/talents/%s.tres" % class_id), "w", encoding="utf-8", newline="\n") as handle:
        handle.write("\n".join(lines) + "\n")


def portrait_path(class_id):
    painted = PORTRAITS.get(class_id)
    return "res://" + painted if painted and os.path.exists(os.path.join(ROOT, painted)) else PLACEHOLDER_PORTRAIT


def write_class(class_id, spec):
    dash = spec.get("dash")
    steps = 4 + (1 if dash else 0)
    lines = ['[gd_resource type="Resource" script_class="PlayerClassData" load_steps=%d format=3]' % steps,
             '[ext_resource type="Script" path="res://scripts/player/player_class_data.gd" id="1"]',
             '[ext_resource type="Resource" path="res://data/talents/%s.tres" id="2"]' % class_id,
             '[ext_resource type="Texture2D" path="%s" id="3"]' % portrait_path(class_id)]
    if dash:
        lines.append('[ext_resource type="Script" path="res://scripts/player/dash_data.gd" id="4"]')
        lines += ['[sub_resource type="Resource" id="Dash"]', 'script = ExtResource("4")']
        lines += ["%s = %r" % (key, float(value)) for key, value in dash.items()]
    lines += ["[resource]", 'script = ExtResource("1")', 'id = &"%s"' % class_id,
              'tagline = "%s"' % spec["tagline"],
              "play_style = Array[String]([%s])" % ", ".join('"%s"' % line for line in spec["style"]),
              'portrait = ExtResource("3")',
              ] + (['combat_sprite = ExtResource("3")'] if portrait_path(class_id) != PLACEHOLDER_PORTRAIT else []) + [
              'display_name = "%s"' % spec["name"], 'description = "%s"' % spec["description"],
              "root_capacity = %d" % spec["roots"],
              ] + (['exclusive_weapon_id = &"%s"' % spec["exclusive"]] if spec.get("exclusive") else []) + (
              ["allowed_weapon_roles = Array[StringName]([%s])" % ", ".join('&"%s"' % role for role in spec["roles"])] if spec.get("roles") else []) + [
              "starting_stats = %s" % fmt(spec["starting"]),
              "preferred_tags = Array[StringName]([%s])" % ", ".join('&"%s"' % tag for tag in spec["tags"])]
    if dash: lines.append('dash_override = SubResource("Dash")')
    lines.append('talent_tree = ExtResource("2")')
    with open(os.path.join(ROOT, "data/classes/%s.tres" % class_id), "w", encoding="utf-8", newline="\n") as handle:
        handle.write("\n".join(lines) + "\n")


if __name__ == "__main__":
    import sys
    selected = sys.argv[1:] or list(CLASSES)
    for class_id, spec in CLASSES.items():
        if class_id not in selected: continue
        write_tree(class_id, spec)
        write_class(class_id, spec)
        print(class_id, len(tree_nodes(class_id, spec)), "nodes")
