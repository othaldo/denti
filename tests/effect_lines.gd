extends "res://tests/support/test_runtime.gd"

## Every effect reaches the card: weapons and items list their mechanics as
## effect lines, costs and drawbacks are marked and never dropped, and class
## quirks follow the viewing class.


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_check_weapons()
	_check_fizz_battery()
	_check_items()
	await _check_cards()
	print("PASS effect_lines: weapons and items show every effect and every cost" if failures.is_empty() else "FAIL effect_lines")
	finish_checks()


func _check_weapons() -> void:
	var weapons: Array[WeaponData] = WeaponCatalog.ALL.duplicate()
	weapons.append_array(WeaponCatalog.CLASS_WEAPONS)
	for data in weapons:
		for viewer: StringName in [&"", &"galvanist", &"necrodent"]:
			for tier in [1, 4]:
				var lines := data.effect_lines(tier, viewer)
				for entry in lines:
					check(not str(entry.text).is_empty(), "%s has an empty effect line" % data.id)
					check(not str(entry.text).ends_with(".") and not RegEx.create_from_string("\\d\\.\\d").search(str(entry.text)), "%s line ends like a sentence or uses a decimal point: %s" % [data.id, entry.text])
				# Costs come last, so the card can place them below the effects.
				var seen_cost := false
				for entry in lines:
					if entry.tone == EffectLines.COST: seen_cost = true
					else: check(not seen_cost, "%s lists an effect after its costs" % data.id)
		if data.conductor != null:
			check(not data.effect_lines(1, &"necrodent").is_empty() and not data.effect_lines(1, &"galvanist").is_empty(), "Leiter %s has no lightning line" % data.id)
		if data.trash_damage_factor < 1.0:
			check(not EffectLines.texts(data.effect_lines(), EffectLines.COST).is_empty(), "%s hides its weaker damage against normal enemies" % data.id)


func _check_fizz_battery() -> void:
	var battery := WeaponCatalog.ALL.filter(func(data: WeaponData) -> bool: return data.id == &"fizz_battery")[0] as WeaponData
	var unknown := EffectLines.texts(battery.effect_lines(1), EffectLines.COST)
	check(unknown.size() == 1 and unknown[0].contains("Leben pro Angriff") and unknown[0].contains("Galvanist"), "Brausebatterie hides its health cost: %s" % [unknown])
	var other := EffectLines.texts(battery.effect_lines(1, &"necrodent"), EffectLines.COST)
	check(other.size() == 1 and not other[0].contains("Stand"), "other classes see the Galvanist exception: %s" % [other])
	var own := EffectLines.texts(battery.effect_lines(1, &"galvanist"), EffectLines.COST)
	check(own.size() == 1 and own[0].contains("nur im Stand") and not own[0].contains("Galvanist:"), "the Galvanist does not see his own rule: %s" % [own])
	var jumps := "\n".join(EffectLines.texts(battery.effect_lines(1, &"galvanist")))
	check(jumps.contains("Blitz springt auf %d weitere Gegner" % battery.conductor.jumps_at_tier(1)), "chain line does not say what jumps: " + jumps)


func _check_items() -> void:
	check(not EffectLines.is_cost_text("Shoppreise -5 %"), "a price reduction reads as a cost")
	check(EffectLines.is_cost_text("In Bewegung: -5 % Zahnflutsch"), "a conditional drawback is not marked")
	check(EffectLines.is_cost_text("−3 % Bewegung"), "a typographic minus is not marked")
	var sentence_break := RegEx.new()
	sentence_break.compile(EffectLines._SENTENCE_BREAK)
	for item in ItemCatalog.ALL:
		var icon_stats: PackedStringArray = []
		for key: StringName in item.stat_changes:
			var type := DentiAttributes.from_key(key)
			if type >= 0: icon_stats.append(DentiAttributes.bonus_text(type, float(item.stat_changes[key])))
		var lines := item.card_effect_lines()
		var shown := "\n".join(EffectLines.texts(lines))
		# Every clause is either a stat icon or written on the card.
		for sentence in sentence_break.sub(item.effect_text(), "\n", true).split("\n"):
			for clause in sentence.split(", "):
				var plain := clause.strip_edges().trim_suffix(".")
				if plain.is_empty() or icon_stats.has(plain.trim_suffix(" und Heilung").trim_suffix(" (HP)")): continue
				check(shown.contains(plain.replace(" % gegen Bosse", "")), "%s card drops: %s" % [item.id, plain])
				if plain.begins_with("-") or plain.begins_with("−"):
					check(EffectLines.texts(lines, EffectLines.COST).has(plain), "%s drawback is not marked: %s" % [item.id, plain])


func _check_cards() -> void:
	var card := OfferCard.new()
	card.selection_only = true
	root.add_child(card)
	var battery := WeaponCatalog.ALL.filter(func(data: WeaponData) -> bool: return data.id == &"fizz_battery")[0] as WeaponData
	card.show_offer(ShopController.weapon_offer(preload("res://data/weapons/shop_fizz_battery.tres"), 1), 100)
	await process_frame
	check(card.drawback_label.visible and card.drawback_label.text.contains("Leben pro Angriff"), "shop card hides the Brausebatterie's cost")
	check(card.effect_label.text.contains("Blitz springt"), "shop card hides what the Brausebatterie does")
	check(card.drawback_label.get_theme_color("font_color") == DentiUIStyle.CORAL, "costs are not set apart")
	var anesthetic := ItemCatalog.by_id(&"anesthetic")
	card.show_offer(anesthetic, 100)
	await process_frame
	check(card.effect_label.text.contains("Im Stillstand") and card.drawback_label.text.contains("In Bewegung"), "shop card drops Betäubungsspritze's second sentence: %s / %s" % [card.effect_label.text, card.drawback_label.text])
	card.show_offer(ItemCatalog.by_id(&"damage_1"), 100)
	await process_frame
	check(not card.drawback_label.visible, "a pure stat item keeps the previous offer's drawback")
	card.free()
