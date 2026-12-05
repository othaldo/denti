extends "res://tests/support/test_runtime.gd"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://test_four_choice_layout.json"
	session.resume_requested = false
	session.clear_run()
	var game: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	choose_panel(game.choice_panel, 0)
	game.wave.active = false
	game.coins = 100
	game.player.loadout.restore([{"id": "turbo_drill", "tier": 1}, {"id": "floss_whip", "tier": 1}, {"id": "water_jet", "tier": 1}, {"id": "toothpick_spear", "tier": 1}, {"id": "prophylaxis_polisher", "tier": 1}, {"id": "plaque_scaler", "tier": 1}])
	# A late-run collection, rather than an empty footer, must remain reachable.
	for template in ShopController.CATALOG:
		if template.weapon_data == null:
			game.items.acquire(template)
	game.items.acquire(ShopController.by_id(&"metal_crown"))
	for id in [&"tidal_seal", &"shattered_halo", &"sun_mark"]:
		game.relics.acquire(id)
	var capture := "--capture" in OS.get_cmdline_user_args()
	var capture_path := ProjectSettings.globalize_path("res://.codex/economy-previews")
	if capture:
		DirAccess.make_dir_recursive_absolute(capture_path)
	for extent in [Vector2i(320, 568), Vector2i(360, 640), Vector2i(568, 320), Vector2i(640, 360), Vector2i(540, 960), Vector2i(720, 1280), Vector2i(800, 600), Vector2i(1024, 600), Vector2i(1280, 670), Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(360, 640)]:
		root.content_scale_size = extent
		root.size = extent
		if capture:
			DisplayServer.window_set_size(extent)
		for frame in 5:
			await process_frame
		game.shop_panel.visible = false
		var bounds := Rect2(Vector2.ZERO, Vector2(extent))
		for start in [0, 4, 6]:
			var options: Array[UpgradeData] = []
			for index in 4:
				options.append(game.UPGRADES[(start + index) % game.UPGRADES.size()].with_tier(4))
			game.choice_panel.show_upgrades(options)
			game.choice_panel.update_level_reroll(1000, 12, 25)
			for frame in 4:
				await process_frame
			if not bounds.encloses(game.choice_panel.dialog_panel.get_global_rect()):
				_fail("four-choice dialog exceeds %s: %s" % [extent, game.choice_panel.dialog_panel.get_global_rect()])
				return
			for control in [game.choice_panel.level_coins, game.choice_panel.reroll_button]:
				if not control.is_visible_in_tree() or not game.choice_panel.dialog_panel.get_global_rect().encloses(control.get_global_rect()) or control.size.y < control.get_minimum_size().y:
					_fail("level reroll action or wallet clipped at %s" % extent)
					return
			var rectangles: Array[Rect2] = []
			for card: UpgradeCard in game.choice_panel.buttons:
				var rect := card.get_global_rect()
				var scroll_bounds: Rect2 = game.choice_panel.stage.body_scroll.get_global_rect()
				if not card.visible or rect.position.x < scroll_bounds.position.x - 1.0 or rect.end.x > scroll_bounds.end.x + 1.0:
					_fail("upgrade card is missing or exceeds the content width at %s" % extent)
					return
				for previous in rectangles:
					if rect.intersects(previous):
						_fail("upgrade cards overlap at %s" % extent)
						return
				rectangles.append(rect)
				for control in [card.icon_rect, card.name_label, card.rarity_label, card.effect_label]:
					if not rect.encloses(control.get_global_rect()) or control.size.y + 1.0 < control.get_minimum_size().y:
						_fail("upgrade text/icon clipped at %s: %s in %s" % [extent, control.get_global_rect(), rect])
						return
				var icon := card.icon_rect.texture as AtlasTexture
				if icon == null or icon.atlas != DentiUIIcons.STAT_ATLAS or icon.get_size().x != icon.get_size().y or card.icon_rect.stretch_mode != TextureRect.STRETCH_KEEP_ASPECT_CENTERED:
					_fail("upgrade icon does not preserve its own complete square stat motif")
					return
			# Compact screens may scroll the choices. Each decision and the last
			# line must remain reachable without scrolling the reroll footer away.
			for card: UpgradeCard in game.choice_panel.buttons:
				game.choice_panel.stage.body_scroll.ensure_control_visible(card)
				for frame in 3:
					await process_frame
				var scroll_bounds: Rect2 = game.choice_panel.stage.body_scroll.get_global_rect()
				if card.size.y <= scroll_bounds.size.y and not scroll_bounds.grow(1.0).encloses(card.get_global_rect()):
					_fail("upgrade card cannot be reached in the scroll area at %s" % extent)
					return
			game.choice_panel.stage.body_scroll.scroll_vertical = 0
			for frame in 3:
				await process_frame
			if capture and extent in [Vector2i(320, 568), Vector2i(720, 1280), Vector2i(1280, 670), Vector2i(1280, 720)]:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(capture_path + "/levelup_%dx%d_group%d.png" % [extent.x, extent.y, start])
		# Hover must keep the icon fully visible, including the first and last cards.
		for card: UpgradeCard in game.choice_panel.buttons:
			card.mouse_entered.emit()
		await create_timer(0.15).timeout
		for card: UpgradeCard in game.choice_panel.buttons:
			if not card.get_global_rect().encloses(card.icon_rect.get_global_rect()):
				_fail("hover clips a level-up icon/card at %s" % extent)
				return
			card.mouse_exited.emit()
		await create_timer(0.15).timeout
		if capture and extent in [Vector2i(320, 568), Vector2i(720, 1280), Vector2i(1280, 720)]:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(capture_path + "/levelup_%dx%d.png" % [extent.x, extent.y])
		game.choice_panel.visible = false
		game._open_shop()
		game.shop_panel.close_details()
		game.shop_panel.main_scroll.scroll_vertical = 0
		if capture and not game.shop.reserved[1]:
			game._on_shop_reserve(1)
		for frame in 5:
			await process_frame
		var ui: ShopPanel = game.shop_panel
		for slot in ui.inventory_row.get_children():
			var button: Button = slot.get_child(0)
			if button.has_node("WeaponIcon"):
				var icon: TextureRect = button.get_node("WeaponIcon")
				var tier_label: Label = button.get_node("WeaponTier")
				if icon.texture == null or not button.get_global_rect().encloses(icon.get_global_rect()) or not button.get_global_rect().encloses(tier_label.get_global_rect()):
					_fail("equipped weapon icon/tier clipped at %s" % extent)
					return
				if extent.x >= 1000 and extent.y >= 560 and (button.size.x < 44 or button.size.y < 44):
					_fail("desktop root slots have insufficient click targets at %s" % extent)
					return
		if not ui.items_label.is_visible_in_tree() or not ui.items_scroll.is_visible_in_tree() or ui.items_row.get_child_count() != ui.owned_items.size():
			_fail("collected items or relics disappear at %s" % extent)
			return
		for control in [ui.items_label, ui.items_scroll, ui.continue_button]:
			if not bounds.encloses(control.get_global_rect()):
				_fail("fixed collection/footer exceeds %s: %s" % [extent, control.get_global_rect()])
				return
		if ui.items_scroll.get_global_rect().intersects(ui.continue_button.get_global_rect()) or ui.continue_button.size.x > 200:
			_fail("next wave button overlaps the collection or remains too wide at %s" % extent)
			return
		if ui.reroll_button.get_parent() != ui.offers_header or ui.reroll_button.icon == null or ui.reroll_button.size.x > 120:
			_fail("reload is missing from the compact offer header at %s" % extent)
			return
		for index in ui.owned_items.size():
			var chip: PanelContainer = ui.items_row.get_child(index)
			if not chip.tooltip_text.contains(ui.owned_items[index].name) or not chip.tooltip_text.contains(ui.owned_items[index].description) or chip.get_node("Icon/StackCount").text != "×%d" % int(ui.owned_items[index].count):
				_fail("collected item tooltip or stack count missing at %s" % extent)
				return
		ui.items_scroll.scroll_horizontal = int(ui.items_scroll.get_h_scroll_bar().max_value)
		for frame in 3:
			await process_frame
		var last_chip: PanelContainer = ui.items_row.get_child(ui.items_row.get_child_count() - 1)
		if not ui.items_scroll.get_global_rect().encloses(last_chip.get_global_rect()):
			_fail("last collected relic is unreachable at %s" % extent)
			return
		ui.items_scroll.scroll_horizontal = 0
		if not await _check_stable_actions(ui, extent):
			return
		var wide: bool = extent.x >= 1000 and extent.y >= 560
		if wide:
			if ui.offers_grid.columns != 4 or ui.offers_section.get_parent() != ui.offer_column or ui.left_scroll.get_global_rect().end.x > ui.offer_scroll.get_global_rect().position.x:
				_fail("wide shop does not place four offers next to the build at %s" % extent)
				return
			var previous_right := -1.0
			var row_y := ui.offer_buttons[0].get_global_rect().position.y
			for card: OfferCard in ui.offer_buttons:
				var rect := card.get_global_rect()
				if not bounds.encloses(rect) or absf(rect.position.y - row_y) > 1.0 or rect.position.x < previous_right:
					_fail("wide shop offers overlap or leave their row at %s" % extent)
					return
				previous_right = rect.end.x
			# Every catalog text stays inside the narrow cards; long synergies
			# scroll inside their effect area instead of leaving the card.
			for template in ShopController.CATALOG:
				var card: OfferCard = ui.offer_buttons[0]
				card.show_offer(template, 100)
				for frame in 2:
					await process_frame
				for control in [card.icon_rect, card.name_label, card.rarity_label, card.effect_scroll, card.buy_button, card.reserve_button]:
					if control.is_visible_in_tree() and not card.get_global_rect().encloses(control.get_global_rect()):
						_fail("compact catalog content exceeds card at %s: %s" % [extent, template.id])
						return
			game._update_shop_panel()
			for frame in 4:
				await process_frame
		if not bounds.encloses(ui.get_node("Root/Center/Panel").get_global_rect()) or not bounds.encloses(ui.continue_button.get_global_rect()):
			_fail("four-offer shop or continue action exceeds %s: panel %s, continue %s" % [extent, ui.get_node("Root/Center/Panel").get_global_rect(), ui.continue_button.get_global_rect()])
			return
		for card: OfferCard in ui.offer_buttons:
			if card.content.visible and (not card.get_global_rect().encloses(card.buy_button.get_global_rect()) or not card.get_global_rect().encloses(card.reserve_button.get_global_rect())):
				_fail("buy/reserve controls exceed shop card at %s: card %s, buy %s, reserve %s" % [extent, card.get_global_rect(), card.buy_button.get_global_rect(), card.reserve_button.get_global_rect()])
				return
		ui._select("equipment", 0)
		for frame in 4:
			await process_frame
		if not bounds.encloses(ui.get_node("Root/Center/Panel").get_global_rect()) or not bounds.encloses(ui.details.sell_button.get_global_rect()):
			_fail("full equipment or sell action exceeds %s: panel %s, sell %s" % [extent, ui.get_node("Root/Center/Panel").get_global_rect(), ui.details.sell_button.get_global_rect()])
			return
		ui._select("offer", 0)
		for frame in 4:
			await process_frame
		ui.main_scroll.scroll_vertical = 0
		for frame in 2:
			await process_frame
		if capture and extent in [Vector2i(320, 568), Vector2i(720, 1280), Vector2i(1024, 600), Vector2i(1280, 670), Vector2i(1280, 720)]:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(capture_path + "/shop_%dx%d.png" % [extent.x, extent.y])
	# Fresh choices and save/resume preserve the fourth option and its effect.
	game.rewards.pending_levels = 1
	game.rewards.step = PostWaveRewards.Step.LEVELS
	game.in_shop = false
	game._show_level_choice()
	var saved := RunSnapshot.capture(game)
	var fourth: UpgradeData = game.choice_panel.current_upgrades[3]
	var before: float = game.player.stats.get(fourth.stat)
	RunSnapshot.restore(game, saved)
	var restored_fourth: UpgradeData = game.choice_panel.current_upgrades[3]
	if restored_fourth.stat != fourth.stat or restored_fourth.resource_path != fourth.resource_path or restored_fourth.tier != fourth.tier or not is_equal_approx(restored_fourth.amount, fourth.amount):
		_fail("fourth level-up offer changed identity or tier after resume")
		return
	choose_panel(game.choice_panel, 3)
	# This late-run build already reaches the crit cap. A random Glanz offer
	# remains valid, but cannot raise the chance past 65%.
	var expected := minf(before + fourth.amount, 0.65) if fourth.stat == &"crit_chance" else before + fourth.amount
	var actual := float(game.player.stats.get(fourth.stat))
	if not is_equal_approx(actual, expected):
		_fail("fourth level-up choice lost its effect after resume: stat=%s tier=%d before=%.4f amount=%.4f expected=%.4f actual=%.4f" % [fourth.stat, fourth.tier, before, fourth.amount, expected, actual])
		return
	session.clear_run()
	paused = false
	print("Denti four-choice layout test passed")
	finish(0)

func _check_stable_actions(ui: ShopPanel, extent: Vector2i) -> bool:
	var buys: Array[Rect2] = []
	var pins: Array[Rect2] = []
	var card_sizes: Array[Vector2] = []
	for card: OfferCard in ui.offer_buttons:
		buys.append(Rect2(card.buy_button.global_position - card.global_position, card.buy_button.size))
		pins.append(Rect2(card.reserve_button.global_position - card.global_position, card.reserve_button.size))
		card_sizes.append(card.size)
	var names := ["Minze", "Sehr lange göttliche Interdental-Ausrüstung MK IV", "Goldzahn", "Zahnarztbesteck"]
	var descriptions := ["+1 Härte", "+10 % Angriffstempo. Jede dritte Attacke erzeugt einen zusätzlichen heiligen Zahnstrahl mit Kettenreaktionen.", "Erste Zeile\nZweite Zeile\nDritte Zeile mit weiteren Effekten", "+25 Leben und Heilung. Gegner werden nass und erhöhen den Kettenschaden."]
	var prices := [5, 100, 1000, 9999]
	for change in 2:
		for index in ui.offer_buttons.size():
			var fixture := ShopOfferData.new()
			fixture.display_name = names[(index + change) % 4]
			fixture.description = descriptions[(index + change) % 4]
			fixture.price = prices[(index + change) % 4]
			fixture.rarity_tier = (index + change) % 4 + 1
			ui.offer_buttons[index].show_offer(fixture, 10000)
			ui.offer_buttons[index].show_reservation((index + change) % 2 == 0)
			ui.offer_buttons[index].mouse_entered.emit()
		for frame in 6:
			await process_frame
		for index in ui.offer_buttons.size():
			var card: OfferCard = ui.offer_buttons[index]
			var buy := Rect2(card.buy_button.global_position - card.global_position, card.buy_button.size)
			var pin := Rect2(card.reserve_button.global_position - card.global_position, card.reserve_button.size)
			# Desktop fields keep fixed baselines. Compact rows may shrink with
			# their content, but price/pin stay anchored: either to the bottom
			# corners or, with actions under the name, to the top of the card.
			var buy_anchor := Rect2(Vector2(buy.position.x, buy.position.y - card.size.y), buy.size)
			var old_buy_anchor := Rect2(Vector2(buys[index].position.x, buys[index].position.y - card_sizes[index].y), buys[index].size)
			var pin_anchor := Rect2(Vector2(pin.position.x, pin.position.y - card.size.y), pin.size)
			var old_pin_anchor := Rect2(Vector2(pins[index].position.x, pins[index].position.y - card_sizes[index].y), pins[index].size)
			var stable_actions := buy.is_equal_approx(buys[index]) and pin.is_equal_approx(pins[index]) and card.size.is_equal_approx(card_sizes[index])
			if ui.compact:
				var bottom_stable := buy_anchor.is_equal_approx(old_buy_anchor) and pin_anchor.is_equal_approx(old_pin_anchor)
				var top_stable := buy.is_equal_approx(buys[index]) and pin.is_equal_approx(pins[index])
				stable_actions = bottom_stable or top_stable
			if not stable_actions or not card.scale.is_equal_approx(Vector2.ONE):
				_fail("text, price or reservation moved/resized actions at %s: buy %s -> %s, pin %s -> %s" % [extent, buys[index], buy, pins[index], pin])
				return false
			var row_first: OfferCard = ui.offer_buttons[index - index % ui.offers_grid.columns]
			if not card.buy_button.size.is_equal_approx(row_first.buy_button.size) or not card.reserve_button.size.is_equal_approx(row_first.reserve_button.size) or absf(card.buy_button.global_position.y - row_first.buy_button.global_position.y) > 0.5 or absf(card.reserve_button.global_position.y - row_first.reserve_button.global_position.y) > 0.5:
				_fail("offer actions differ in size or baseline between cards at %s" % extent)
				return false
			if card.reserve_button.icon == null or not card.buy_button.get_global_rect().encloses(card.price_label.get_global_rect()):
				_fail("pin or fixed-width price is clipped at %s" % extent)
				return false
			for control in [card.icon_rect, card.name_label, card.rarity_label, card.effect_label, card.buy_button, card.reserve_button]:
				if control.is_visible_in_tree() and not card.get_global_rect().encloses(control.get_global_rect()):
					_fail("fixed card clips %s at %s: %s outside %s" % [control.name, extent, control.get_global_rect(), card.get_global_rect()])
					return false
	ui.get_parent()._update_shop_panel()
	for frame in 4:
		await process_frame
	return true

func _fail(message: String) -> void:
	paused = false
	root.get_node("GameSession").clear_run()
	push_error(message)
	finish(1)
