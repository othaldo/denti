extends "res://tests/support/test_runtime.gd"

## An element enchantment converts all weapon damage: one hit, one number in the
## element's color, its resistances, its Schadensart; riders of the old element end.

var game: Node2D


func _initialize() -> void:
	call_deferred("_run")


func _enemy() -> Enemy:
	game._create_enemy(WaveController.PLAQUE, game.player.position + Vector2(100, 0))
	var result: Enemy = game.get_node("Enemies").get_child(-1)
	result.set_simulation_enabled(false)
	result.data = result.data.duplicate() as EnemyData
	result.data.affix_resistances = {}
	result.health = 1000
	result.max_health = 1000
	result.damage_reduction = 0
	return result


func _converted(id: StringName, element: StringName) -> WeaponData:
	var data := WeaponCatalog.by_id(id)
	return WeaponRolls.with_affixes(data, WeaponUpgrades.advance([], element, data, 4))


func _run() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://test_element_conversion.json"
	session.clear_run()
	game = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	choose_panel(game.choice_panel, 0)
	game.wave.active = false
	game.wave.set_process(false)
	paused = true

	# A water weapon with fire becomes a fire weapon and stops wetting.
	var jet := WeaponCatalog.by_id(&"water_jet")
	var fire_jet := _converted(&"water_jet", &"fire")
	check(fire_jet.damage_type == "Feuer" and fire_jet.form_type() == "Wasser", "fire did not convert the Schadensart")
	check(fire_jet.damage_element == &"fire" and not fire_jet.element_native and fire_jet.element_skin == &"fire", "fire conversion lost its element form")
	check(fire_jet.wet_duration == 0.0 and jet.wet_duration > 0.0, "converted water weapon still wets")
	check(fire_jet.combat_text().begins_with("Schadensart: Feuer"), "weapon description lacks the new element")
	check(jet.damage_type == "Wasser" and jet.damage_element == &"" and jet.form_damage_type.is_empty(), "conversion mutated the catalog")
	# Its own element keeps sprite, art and native Nässe.
	var wet_jet := _converted(&"water_jet", &"wet")
	check(wet_jet.element_native and wet_jet.element_skin == &"" and wet_jet.sprite == jet.sprite, "water weapon with Wasser changed its sprite")
	check(wet_jet.wet_duration == jet.wet_duration and wet_jet.damage_element == &"wet", "native Wasser lost its rider or conversion")
	check(WeaponElementVisuals.element(wet_jet, WeaponUpgrades.advance([], &"wet", jet, 4)) == &"", "native element swapped the weapon's own projectile art")
	var tome := WeaponCatalog.by_id(&"electrotome")
	var shock_tome := _converted(&"electrotome", &"electric")
	check(shock_tome.element_native and shock_tome.sprite == tome.sprite and shock_tome.held_texture() == tome.held_texture(), "electric weapon with Elektro changed its sprite")
	# A cut weapon loses Schnitt-Blutung to another element, keeps its form bonus.
	var fire_whip := _converted(&"floss_whip", &"fire")
	check(fire_whip.bleed_dps == 0.0 and fire_whip.form_type() == "Schnitt", "converted cut weapon still bleeds")
	var bleed_whip := _converted(&"floss_whip", &"bleed")
	check(bleed_whip.bleed_dps > 0.0 and not bleed_whip.element_native and bleed_whip.element_skin == &"bleed", "Blutung on a cut weapon lost its rider or form")
	var drill := _converted(&"turbo_drill", &"ice")
	check(drill.damage_type == "Eis" and drill.form_type() == "Bohrung", "drill lost its form")
	game._create_enemy(WaveController.BOSS, game.player.position + Vector2(300, 0))
	var boss: Enemy = game.get_node("Enemies").get_child(-1)
	boss.set_simulation_enabled(false)
	check(drill.damage_against(boss, 100.0, 1) > 100.0, "converted drill lost its boss bonus")
	boss.queue_free()

	# One hit, one number: resistance on all of it, own packet merged.
	var target := _enemy()
	target.data.affix_resistances = {"ice": 0.5}
	var ice_jet := _converted(&"water_jet", &"ice")
	var shown: Array = []
	var extra: Array = []
	target.damaged.connect(func(_at: Vector2, amount: float, element: StringName) -> void: shown.append([amount, element]))
	target.affix_damaged.connect(func(_at: Vector2, amount: float, kind: StringName) -> void: extra.append([amount, kind]))
	var packets: Array[Dictionary] = [{"id": "ice", "damage": 20.0}]
	target.take_damage(100.0, ice_jet, false, &"", packets)
	check(is_equal_approx(target.health, 940.0), "converted hit ignored the element's resistance: %s" % target.health)
	check(shown.size() == 1 and is_equal_approx(float(shown[0][0]), 60.0) and shown[0][1] == &"ice", "converted hit did not show one ice number: %s" % [shown])
	check(extra.is_empty(), "converted hit still showed a second number: %s" % [extra])
	check(target.wet_time <= 0.0 and target.chill_time > 0.0, "converted hit applied the old element or lost its own")
	# Without an element, base and element stay apart as before.
	target = _enemy()
	shown.clear()
	extra.clear()
	target.damaged.connect(func(_at: Vector2, amount: float, element: StringName) -> void: shown.append([amount, element]))
	target.affix_damaged.connect(func(_at: Vector2, amount: float, kind: StringName) -> void: extra.append([amount, kind]))
	target.take_damage(100.0, jet, false, &"", packets)
	check(shown.size() == 1 and shown[0][1] == &"" and extra.size() == 1 and target.wet_time > 0.0, "plain weapon hit changed")

	# Element choice names the conversion; numbers stack only within one color.
	check(AffixPresentation.effect_description(&"fire", jet).ends_with("Wandelt den gesamten Waffenschaden in Feuerschaden um."), "element choice lacks the conversion")
	check(not AffixPresentation.effect_description(&"tempo", jet).contains("Wandelt"), "support claims a conversion")
	var numbers: DamageNumberBatch = game.get_node("DamageNumbers")
	var at: Vector2 = game.player.global_position + Vector2(500, 500)
	game._show_damage_number(at, 10, false, &"fire")
	check(not numbers.stack(at, 5, &""), "plain damage stacked onto a fire number")
	check(numbers.stack(at, 5, &"fire"), "fire damage did not stack onto its own number")
	finish_checks()
