extends "res://tools/benchmark_earned_progression.gd"
## Earned W1-20 runs: Galvanist per talent branch against a reference class.
## Same engine, shops and spawn plans as the class talent benchmark; only class,
## starter, talent branch and the set of weapons the shop policy buys differ.
## Diagnostic policies, not human winrates.
##
## godot --headless --path . --script res://tools/benchmark_galvanist.gd -- \
##   --setups=galv_chain,molar_drill --seeds=13579 --last-wave=20 --output=...

const SETUPS := {
	"galv_chain": {"class": &"galvanist", "starter": "pulp_tester", "branch": 1,
		"buys": ["pulp_tester", "apex_locator"]},
	"galv_spark": {"class": &"galvanist", "starter": "ion_brush", "branch": 0,
		"buys": ["ion_brush", "pulp_tester", "electrotome"]},
	"galv_voltage": {"class": &"galvanist", "starter": "pulp_tester", "branch": 2,
		"buys": ["pulp_tester", "iontophoresis", "ball_lightning"]},
	"galv_pulp_only": {"class": &"galvanist", "starter": "pulp_tester", "branch": 1,
		"buys": ["pulp_tester"]},
	"molar_drill": {"class": &"good_old_molar", "starter": "turbo_drill", "branch": -1,
		"buys": ["turbo_drill"], "order": [&"versatile", &"molar_opener", &"molar_stride"]},
	"molar_slingshot": {"class": &"good_old_molar", "starter": "amalgam_slingshot", "branch": -1,
		"buys": ["amalgam_slingshot"], "order": [&"versatile", &"molar_opener", &"molar_stride"]},
}
const FREE_STATS: Array[StringName] = [&"ranged_damage", &"max_health", &"attack_speed", &"armor", &"regen"]

var setup: Dictionary = {}


func _run() -> void:
	root.get_node("SceneTransitions").enabled = false
	var last_wave := int(str(_arguments("last-wave", ["20"])[0]))
	var difficulty := StringName(str(_arguments("difficulty", ["normal"])[0]))
	var report := {"schema_version": 1, "engine": Engine.get_version_info().string, "difficulty": str(difficulty),
		"method": "Earned run W1-%d: one free starter, real HP/XP/gold, real shop offers, talents spent along one branch, dash on cooldown, hunt movement." % last_wave,
		"samples": []}
	for setup_value in _arguments("setups", SETUPS.keys()):
		var setup_id := str(setup_value)
		setup = SETUPS[setup_id]
		for seed_value in _arguments("seeds", ["13579"]):
			var sample: Dictionary = await sample_run(str(setup.starter), difficulty, "hunt", int(seed_value), last_wave)
			sample["setup"] = setup_id
			report.samples.append(sample)
			print("galvanist bench: %s seed %s: %s wave %d, level %d, kills %d" % [setup_id, seed_value, sample.outcome, sample.wave, sample.level, sample.kills])
	var output := str(_arguments("output", ["res://.godot/galvanist_balance.json"])[0])
	var file := FileAccess.open(output, FileAccess.WRITE)
	if file == null:
		push_error("Cannot write Galvanist report")
		finish(1)
		return
	file.store_string(JSON.stringify(report, "\t") + "\n")
	file.close()
	finish_checks()


func make_run(build: String, difficulty: StringName, sample_seed: int):
	var session: Node = root.get_node("GameSession")
	session.pending_start_class_id = setup["class"]
	session.pending_talent_run = true
	return super.make_run(build, difficulty, sample_seed)


func wants_weapon(_game, offer: ShopOfferData, _build: String) -> bool:
	return str(offer.weapon_data.id) in setup.buys


func spend_talent_points(game) -> void:
	var tree: TalentTreeData = game.player.stats.class_data.talent_tree
	var order: Array = setup.get("order", [])
	if int(setup.branch) >= 0:
		order = []
		var nodes: Array = tree.nodes.filter(func(node): return node.branch == int(setup.branch))
		nodes.sort_custom(func(a, b): return a.row < b.row)
		for node in nodes: order.append(node.id)
	for point in 100:
		if game.talents.used(tree) >= game.rewards.pending_levels: break
		var planned := false
		for id in order:
			if game.talents.plan_talent(id, game.player.stats, game.UPGRADES, game.rewards.pending_levels):
				planned = true
			else:
				for stat in FREE_STATS:
					if game.talents.plan_talent(id, game.player.stats, game.UPGRADES, game.rewards.pending_levels, stat):
						planned = true
						break
			if planned: break
		if not planned:
			var key := fallback_talent_stat(game)
			planned = key != &"" and game.talents.plan_stat(key, game.player.stats, game.UPGRADES, game.rewards.pending_levels)
		if not planned:
			check(false, "Galvanist policy cannot allocate an earned level point")
			return
	game._on_talents_completed()


func before_combat_step(game, _frame: int) -> bool:
	if game.player.dash.ready_to_dash(): game.player.try_dash()
	return true
