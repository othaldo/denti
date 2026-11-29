"""Writes data/achievements/*.tres and scripts/systems/achievement_catalog.gd.

The table below is the single source for the achievement catalog. IDs are
Steam API names: never rename a released ID. Run from the repository root:

    python tools/generate_achievements.py
"""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "data" / "achievements"
CATALOG = ROOT / "scripts" / "systems" / "achievement_catalog.gd"

TOTAL, BEST, DERIVED = 0, 1, 2
ROWS: list[dict] = []


def num(value: int) -> str:
    return f"{value:,}".replace(",", ".")


def add(id, title, description, category, stat, goal, mode=TOTAL, tier=1, page=0, index=0, hidden=False, art=""):
    ROWS.append(dict(id=id, title=title, description=description, category=category, stat=stat,
                     goal=goal, mode=mode, tier=tier, page=page, index=index, hidden=hidden, art=art))


def tiers(prefix, titles, goals, template, category, stat, page, index, mode=TOTAL):
    for tier, (title, goal) in enumerate(zip(titles, goals), start=1):
        add(f"{prefix}_{tier}", title, template.format(n=num(goal)), category, stat, goal, mode, tier, page, index)


# --- Elemente (Atlas 0) ---------------------------------------------------
E = "elements"
tiers("BURN_KILLS", ["Angebrannt", "Flambiert", "Grillmeister"], [100, 1000, 10000],
      "Besiege {n} Gegner, während sie brennen.", E, "burn_kills", 0, 0)
tiers("CHILL_KILLS", ["Kalter Zahn", "Eiszahn", "Permafrost"], [100, 1000, 10000],
      "Besiege {n} unterkühlte Gegner.", E, "chill_kills", 0, 1)
tiers("POISON_KILLS", ["Bitterer Nachgeschmack", "Giftzwerg", "Giftschrank"], [100, 1000, 10000],
      "Besiege {n} vergiftete Gegner.", E, "poison_kills", 0, 2)
tiers("BLEED_KILLS", ["Zahnfleischbluten", "Aderlass", "Blutbank"], [100, 1000, 10000],
      "Besiege {n} blutende Gegner.", E, "bleed_kills", 0, 3)
tiers("WET_KILLS", ["Gut gespült", "Mundspülung", "Sintflut"], [100, 1000, 10000],
      "Besiege {n} nasse Gegner.", E, "wet_kills", 0, 4)
tiers("HOLY_KILLS", ["Erleuchtet", "Geläutert", "Heiliger Schein"], [100, 1000, 10000],
      "Besiege {n} Gegner mit heiligen Malen.", E, "holy_kills", 0, 5)
tiers("ZAPS", ["Kribbeln", "Zahnstrom", "Hochspannung"], [250, 2500, 25000],
      "Triff Gegner {n}-mal mit Kettenblitzen.", E, "zaps", 0, 6)
tiers("SHATTERS", ["Haarriss", "Splitterzahn", "Eisbrecher"], [50, 500, 5000],
      "Lass Eis {n}-mal zersplittern.", E, "shatters", 0, 7)
tiers("STEAM", ["Dampfbad", "Dampfkessel"], [50, 1000],
      "Löse {n}-mal Dampfstoß aus.", E, "reaction_steam", 0, 8)
tiers("TOXIC_FLARE", ["Giftbrand", "Giftfeuerwerk"], [50, 1000],
      "Löse {n}-mal Giftbrand aus.", E, "reaction_toxic_flare", 0, 9)
tiers("FROST_TRANSFER", ["Frostübertragung", "Kältewelle"], [50, 1000],
      "Löse {n}-mal Frostübertragung aus.", E, "reaction_frost", 0, 10)
tiers("FIRE_SPREAD", ["Funkenflug", "Flächenbrand"], [100, 2500],
      "Lass Feuer {n}-mal überspringen.", E, "fire_spreads", 0, 11)
tiers("LEECH", ["Blutsauger", "Vampirzahn"], [1000, 25000],
      "Heile {n} Leben durch Lebensraub.", E, "leech_healing", 0, 12)

# --- Kampf (Atlas 0 + 1) --------------------------------------------------
C = "combat"
tiers("CRITS", ["Glanzlicht", "Glanzstück", "Hochglanz"], [1000, 10000, 100000],
      "Lande {n} kritische Treffer.", C, "crits", 0, 13)
tiers("DODGES", ["Ausweichzahn", "Wackelzahn"], [100, 1000],
      "Weiche {n} Treffern aus.", C, "dodges", 0, 14)
tiers("BLOCKS", ["Harter Schmelz", "Panzerzahn"], [100, 1000],
      "Blocke {n} Treffer mit Schilden.", C, "shield_blocks", 0, 15)
tiers("KILLS", ["Zahnreinigung", "Großreinemachen", "Alle huldigen dem Denti"], [1000, 25000, 250000],
      "Besiege insgesamt {n} Gegner.", C, "kills", 1, 0)
tiers("ELITES", ["Elitenbehandlung", "Chefsache"], [25, 250],
      "Besiege {n} Elite-Gegner.", C, "elites", 1, 1)
tiers("BOSSES", ["Kieferchirurg", "Bosszahnarzt", "Kronenjäger"], [5, 50, 250],
      "Besiege {n} Bosse.", C, "bosses", 1, 2)
tiers("DASHES", ["Spülstoß", "Turbospülung"], [500, 5000],
      "Spurte {n}-mal.", C, "dashes", 1, 3)
tiers("HEALING", ["Speichelfluss", "Heilquelle"], [2500, 50000],
      "Heile insgesamt {n} Leben.", C, "healing", 1, 4)
tiers("PAIN", ["Zahnschmerzen", "Wurzelbehandlung"], [5000, 100000],
      "Erleide insgesamt {n} Schaden.", C, "damage_taken", 1, 5)
tiers("RUN_KILLS", ["Großputz", "Generalreinigung"], [3000, 6000],
      "Besiege {n} Gegner in einem Run.", C, "run_kills", 1, 6, BEST)

# --- Wirtschaft (Atlas 1) -------------------------------------------------
W = "economy"
tiers("COINS", ["Goldfüllung", "Goldzahn", "Zahngold-Tresor"], [2500, 25000, 250000],
      "Sammle insgesamt {n} Münzen.", W, "coins", 1, 7)
tiers("REROLLS", ["Nochmal würfeln", "Würfelbecher"], [100, 1000],
      "Würfle {n}-mal neu.", W, "rerolls", 1, 8)
tiers("CHESTS", ["Schatzsucher", "Kapselsammler"], [25, 250],
      "Finde {n} Truhen.", W, "chests_found", 1, 9)
tiers("SCRAP", ["Verschrottet", "Schrottpresse"], [25, 250],
      "Verschrotte {n} Truhen für Münzen.", W, "chests_scrapped", 1, 10)
tiers("GOBLINS", ["Erwischt!", "Goblinfänger"], [1, 25],
      "Stell {n} Goldzahn-Gauner, bevor sie entkommen.", W, "goblins_caught", 1, 11)
tiers("LEVELS", ["Lernkurve", "Facharzt"], [100, 1000],
      "Steige {n}-mal im Level auf.", W, "level_ups", 1, 12)
tiers("FUSIONS", ["Fusionist", "Werkstattmeister"], [25, 250],
      "Fusioniere {n}-mal Waffen.", W, "fusions", 1, 13)
tiers("EVOLUTIONS", ["Evolution", "Artenvielfalt"], [1, 25],
      "Entwickle {n}-mal eine Waffe weiter.", W, "evolutions", 1, 14)
tiers("RELICS", ["Reliquie", "Reliquienschrein"], [5, 50],
      "Wähle {n} Boss-Relikte.", W, "relics", 1, 15)
add("COIN_HOARD", "Hamsterbacke", "Besitze 1.000 Münzen auf einmal.", W, "coins_held", 1000, BEST, 2, 2, 9)

# --- Fortschritt (Atlas 2) ------------------------------------------------
P = "progress"
tiers("WINS", ["Zahnarztdiplom", "Stammdenti", "Legende der Praxis"], [1, 10, 50],
      "Gewinne {n} Runs.", P, "wins", 2, 0)
add("WIN_NORMAL", "Routinebehandlung", "Gewinne auf Normal oder höher.", P, "wins_normal", 1, TOTAL, 1, 2, 1)
add("WIN_HARD", "Härtefall", "Gewinne auf Hard oder höher.", P, "wins_hard", 1, TOTAL, 2, 2, 1)
add("WIN_HELL", "Höllische Zahnschmerzen", "Gewinne auf Hell.", P, "wins_hell", 1, TOTAL, 3, 2, 1)
tiers("ENDLESS", ["Überstunden", "Nachtschicht", "Endlosbohrer"], [30, 40, 50],
      "Erreiche Welle {n} im Endlosmodus.", P, "endless_wave", 2, 2, BEST)
# Only the first fall-out, as a consolation like the Interdental-Bürste; no grind.
add("DEATHS_1", "Ausgefallen", "Falle zum ersten Mal aus.", P, "deaths", 1, TOTAL, 1, 2, 3)
tiers("RUNS", ["Stammpatient", "Dauerkarte"], [10, 100],
      "Spiele {n} Runs.", P, "runs", 2, 4)
add("STORY", "Ende gut, Zahn gut", "Gewinne den Storymodus.", P, "story_wins", 1, TOTAL, 2, 2, 14)

# --- Klassen: Sieg je Klasse und Schwierigkeit (Klassenporträt) ------------
K = "classes"
DIFFICULTIES = [("NORMAL", "normal", "Normal oder höher"), ("HARD", "hard", "Hard oder höher"), ("HELL", "hell", "Hell")]
CLASSES = [("GOOD_OLD_MOLAR", "good_old_molar", "Good Old Molar"), ("ASSASSIN", "assassin", "Assassine"),
           ("RINSER", "rinser", "Spültechniker"), ("EMBER", "ember", "Glutzahn"),
           ("FROST_WARDEN", "frost_warden", "Frostwächter"), ("TOOTH_FAIRY", "tooth_fairy", "Zahnfee"),
           ("NECRODENT", "necrodent", "Nekrodent"), ("HERB_DRUID", "herb_druid", "Kräuterzahn")]
CLASS_TITLES = ["{name}: geschafft", "{name}: Routine", "{name}: Härtefall", "{name}: Höllenfest"]
for key, class_id, name in CLASSES:
    add(f"WIN_{key}", CLASS_TITLES[0].format(name=name), f"Gewinne Welle 20 als {name}.", K, f"class_win:{class_id}", 1, DERIVED, 1, 2, 13, art=f"class:{class_id}")
    for tier, (suffix, difficulty, label) in enumerate(DIFFICULTIES, start=1):
        add(f"WIN_{key}_{suffix}", CLASS_TITLES[tier].format(name=name), f"Gewinne als {name} auf {label}.", K,
            f"class_win_{class_id}_{difficulty}", 1, TOTAL, tier, 2, 13, art=f"class:{class_id}")
add("ALL_CLASSES", "Gemeinschaftspraxis", "Gewinne Welle 20 mit jeder Klasse.", K, "class_wins", len(CLASSES), DERIVED, 3, 2, 13)

# --- Waffen: Sieg je Startwaffe und Schwierigkeit (aus Meisterschaftssiegeln) -
A = "weapons"
WEAPONS = [("magic_toothbrush", "Zauberbürste"), ("turbo_drill", "Turbo-Bohrer"), ("floss_whip", "Zahnseidenpeitsche"),
           ("water_jet", "Wasserflosser"), ("crown_launcher", "Kronenwerfer"), ("enamel_mirror", "Schmelzspiegel"),
           ("plaque_scaler", "Zahnsteinkratzer"), ("mouthwash_mortar", "Mundspülungs-Mörser"), ("toothpick_spear", "Zahnstocher-Speer"),
           ("cavity_grinder", "Karies-Fräse"), ("interdental_brush", "Interdental-Bürste"), ("fluoride_sprayer", "Fluorid-Sprüher"),
           ("water_turbine", "Mundduschen-Turbine"), ("uv_lamp", "UV-Lampe"), ("amalgam_slingshot", "Amalgam-Schleuder"),
           ("floss_garrote", "Zahnseiden-Schneide"), ("prophylaxis_polisher", "Prophylaxe-Polierer"), ("fluoride_rocket", "Fluorid-Rakete")]
SEALS = [("NORMAL", "bronze", "Normal oder höher", "Bronze"), ("HARD", "silver", "Hard oder höher", "Silber"), ("HELL", "gold", "Hell", "Gold")]
for weapon_id, name in WEAPONS:
    for tier, (suffix, seal, label, medal) in enumerate(SEALS, start=1):
        add(f"WEAPON_{weapon_id.upper()}_{suffix}", f"{name}: {medal}", f"Gewinne mit {name} als Startwaffe auf {label}.", A,
            f"seal:{weapon_id}:{seal}", 1, DERIVED, tier, 2, 11, art=f"weapon:{weapon_id}")

# --- Geheimnisse ------------------------------------------------------------
X = "secrets"
EVOLUTIONS = [("storm_shower", "Gewitterdusche"), ("fate_thread", "Schicksalsfaden"), ("root_breaker", "Wurzelkanalbrecher"),
              ("halo", "Heiligenschein"), ("trinity_brush", "Dreifaltigkeitsbürste"), ("revelation", "Zahn der Offenbarung")]
for evolution_id, name in EVOLUTIONS:
    add(f"EVOLUTION_{evolution_id.upper()}", name, f"Entdecke die Evolution {name}.", X, f"evolution:{evolution_id}", 1, DERIVED, 2, 1, 14, True, f"weapon:{evolution_id}")
add("SOLO_WIN", "Minimalist", "Gewinne mit nur einer Waffe.", X, "solo_wins", 1, TOTAL, 2, 2, 6, True)
add("CLOSE_WIN", "Auf dem letzten Zahn", "Gewinne mit höchstens 10 % Leben.", X, "close_wins", 1, TOTAL, 2, 2, 7, True)
add("THRIFTY_WIN", "Sparfuchs", "Gewinne, ohne im Shop etwas zu kaufen.", X, "thrifty_wins", 1, TOTAL, 3, 1, 7, True)
add("FLAWLESS_BOSS", "Unberührt", "Überstehe eine Bosswelle ohne Schaden.", X, "flawless_boss_waves", 1, TOTAL, 3, 2, 5, True)
add("GOBLIN_ESCAPE", "Der war schneller", "Lass einen Goldzahn-Gauner mit Beute entkommen.", X, "goblins_escaped", 1, TOTAL, 1, 1, 11, True)
add("ENDLESS_100", "Ewiger Zahn", "Erreiche Welle 100 im Endlosmodus.", X, "endless_wave", 100, BEST, 3, 2, 2, True)

# --- Herausforderungen (Atlas 2) -------------------------------------------
H = "challenges"
tiers("FLAWLESS", ["Ohne Kratzer", "Makelloser Schmelz"], [1, 25],
      "Überstehe {n} Wellen ohne Schaden.", H, "flawless_waves", 2, 5)
add("FULL_ROOTS", "Volles Gebiss", "Gewinne mit allen Wurzeln belegt.", H, "full_root_wins", 1, TOTAL, 2, 2, 8)
add("MAX_TIER", "Feinschliff", "Bringe eine Waffe auf Mk IV.", H, "max_weapon_tier", 4, BEST, 2, 1, 13)

# --- Sammlung (Atlas 2) ---------------------------------------------------
S = "collection"
add("RANK_SENIOR", "Oberarzt", "Erreiche mit einer Waffe den Rang Oberarzt.", S, "best_kill_rank", 3, DERIVED, 2, 2, 10)
add("RANK_CHIEF", "Chefarzt", "Erreiche mit einer Waffe den Rang Chefarzt.", S, "best_kill_rank", 4, DERIVED, 3, 2, 10)
add("RANKS_ALL", "Praxis voller Praktikanten", "Erreiche mit jeder Waffe den Rang Praktikant.", S, "weapons_ranked", 20, DERIVED, 2, 2, 10)
tiers("SEALS", ["Siegelsammler", "Siegelschatulle", "Siegelkammer"], [10, 36, 72],
      "Sammle {n} Meisterschaftssiegel.", S, "mastery_seals", 2, 11, DERIVED)
add("GOLD_SEAL", "Goldstandard", "Erhalte ein goldenes Meisterschaftssiegel.", S, "gold_seals", 1, DERIVED, 3, 2, 11)
add("ALL_WEAPONS", "Volles Sortiment", "Schalte alle Waffen frei.", S, "weapons_unlocked", 18, DERIVED, 2, 2, 12)
add("ALL_CLASS_UNLOCKS", "Volle Besetzung", "Schalte alle Klassen frei.", S, "classes_unlocked", len(CLASSES), DERIVED, 2, 2, 13)
add("ALL_EVOLUTIONS", "Evolutionstheorie", "Entdecke alle Evolutionen.", S, "evolutions_discovered", 6, DERIVED, 3, 1, 14)
add("DENTI_DIVINE", "Göttlicher Zahn", "Erhalte alle anderen Achievements.", S, "achievements", 0, DERIVED, 3, 2, 15)
ROWS[-1]["goal"] = len(ROWS) - 1

CATEGORIES = ["elements", "combat", "economy", "progress", "classes", "weapons", "challenges", "collection", "secrets"]


def tres(row: dict) -> str:
    def q(text: str) -> str:
        return text.replace("\\", "\\\\").replace('"', '\\"')
    lines = [
        '[gd_resource type="Resource" script_class="AchievementData" load_steps=2 format=3]',
        '[ext_resource type="Script" path="res://scripts/systems/achievement_data.gd" id="1"]',
        "[resource]",
        'script = ExtResource("1")',
        f'id = &"{row["id"]}"',
        f'title = "{q(row["title"])}"',
        f'description = "{q(row["description"])}"',
        f'category = &"{row["category"]}"',
        f'stat = &"{row["stat"]}"',
        f'mode = {row["mode"]}',
        f'goal = {row["goal"]}',
        f'tier = {row["tier"]}',
        f'icon_page = {row["page"]}',
        f'icon_index = {row["index"]}',
    ]
    if row["hidden"]:
        lines.append("hidden = true")
    if row["art"]:
        lines.append(f'art = &"{row["art"]}"')
    return "\n".join(lines) + "\n"


def main() -> None:
    ids = [row["id"] for row in ROWS]
    assert len(ids) == len(set(ids)), "duplicate achievement id"
    assert all(row["category"] in CATEGORIES for row in ROWS)
    OUT.mkdir(parents=True, exist_ok=True)
    for old in OUT.glob("*.tres"):
        old.unlink()
    for row in ROWS:
        (OUT / f"{row['id'].lower()}.tres").write_text(tres(row), encoding="utf-8", newline="\n")
    preloads = "\n".join(f'\tpreload("res://data/achievements/{row["id"].lower()}.tres"),' for row in ROWS)
    CATALOG.write_text(
        "class_name AchievementCatalog\nextends RefCounted\n"
        "## Generated by tools/generate_achievements.py; edit the table there.\n\n"
        f"const CATEGORIES: Array[StringName] = [{', '.join(f'&\"{c}\"' for c in CATEGORIES)}]\n"
        f"const ALL: Array[AchievementData] = [\n{preloads}\n]\n",
        encoding="utf-8", newline="\n")
    print(f"{len(ROWS)} achievements")


if __name__ == "__main__":
    main()
