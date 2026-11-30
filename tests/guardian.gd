extends "res://tests/support/test_runtime.gd"

## Hüter: directed interception of hits from the front arc, load and guard
## break, the shield shove, the three skills and the snapshot round trip.

var game: Node2D
var player: Player
var guard: GuardianSkills

func _initialize() -> void:
	call_deferred("_run")

func _enemy(offset: Vector2) -> Enemy:
	game._create_enemy(WaveController.PLAQUE, player.global_position + offset)
	var enemy: Enemy = game.get_node("Enemies").get_child(-1)
	enemy.set_simulation_enabled(false)
	enemy.health = 10000
	enemy.max_health = 10000
	enemy.damage_reduction = 0
	return enemy

func _clear_enemies() -> void:
	for enemy in game.get_node("Enemies").get_children(): enemy.queue_free()
	await process_frame

## Fresh guard facing right, full health, no i-frames or shields.
func _reset(powers: Dictionary = {}, loadout: Array = [&"enamel_shield"]) -> void:
	player.class_combat.powers = powers
	var saved: Array[Dictionary] = []
	for id in loadout: saved.append({"id": str(id), "tier": 1})
	player.loadout.restore(saved, false)
	# Shield strikes run on their own clock; the checks drive them explicitly.
	for weapon in player.loadout.equipped(): weapon.set_physics_process(false)
	guard.reset_wave()
	player.locomotion.facing = DentiLocomotion.Heading.EAST
	guard.facing = Vector2.RIGHT
	player.stats.health = player.stats.max_health
	player.stats.shield_charges = 0
	player.stats.dodge_chance = 0.0
	player.hurt_time = 0.0
	player.dodge_time = 0.0

func _front(distance: float = 64.0) -> Vector2:
	return player.global_position + Vector2.RIGHT * distance

func _back(distance: float = 64.0) -> Vector2:
	return player.global_position + Vector2.LEFT * distance

func _run() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://guardian_test.json"
	session.clear_run()
	var profile := ClassCatalog.by_id(&"guardian")
	check(profile != null and profile.valid(), "Hüter missing from the class catalog")
	check(ClassUnlocks.rule(&"guardian") != null and not ClassUnlocks.requirement(&"guardian").is_empty(), "Hüter has no unlock rule")
	session.pending_start_class_id = &"good_old_molar"
	session.pending_start_weapon_id = &"turbo_drill"
	session.pending_talent_run = true
	game = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	for frame in 4: await process_frame
	game.wave.set_process(false)
	player = game.player
	player.stats.class_data = profile
	player.class_combat.profile = profile
	guard = player.skill_module(&"guardian")
	check(guard != null and guard.active(), "Hüter module missing or inactive")
	_rules(profile)
	await _sections()
	await _shield_traits()
	_interception()
	_break()
	await _facing()
	await _contact()
	await _shove()
	await _skills()
	_shield_growth()
	await _spiegel_branch()
	await _stampfer_branch()
	await _vorhut_branch()
	_snapshot()
	session.clear_run()
	print("PASS guardian: interception, load, break, shove, skills and snapshot" if failures.is_empty() else "FAIL guardian")
	finish_checks()

## Nahkampf only: contact and reach weapons, no ranged damage on offer.
func _rules(profile: PlayerClassData) -> void:
	check(WeaponEligibility.allowed(WeaponCatalog.by_id(&"enamel_shield"), profile), "Hüter cannot carry shields")
	check(not WeaponEligibility.allowed(WeaponCatalog.by_id(&"plaque_scaler"), profile), "Hüter may carry other contact weapons")
	check(not WeaponEligibility.allowed(WeaponCatalog.by_id(&"floss_whip"), profile), "Hüter may carry reach weapons")
	check(profile.root_capacity == 4, "Hüter does not carry four shields")
	check(not WeaponEligibility.allowed(WeaponCatalog.by_id(&"magic_toothbrush"), profile), "Hüter may use ranged weapons")
	check(not TalentProgression.class_allows(&"ranged_damage", profile), "Hüter is offered ranged damage")
	check(TalentProgression.class_allows(&"ranged_damage", ClassCatalog.DEFAULT), "Good Old Molar lost ranged damage")

## The shield follows Denti's shown heading, never the nearest enemy.
func _facing() -> void:
	_reset()
	var below := _enemy(Vector2(0, 60))
	player.locomotion.facing = DentiLocomotion.Heading.NORTH
	guard.advance(1.0 / 60.0)
	check(guard.facing.is_equal_approx(Vector2.UP), "the shield does not follow Denti's heading")
	player.locomotion.facing = DentiLocomotion.Heading.SOUTHWEST
	guard.advance(1.0 / 60.0)
	check(guard.facing.is_equal_approx(Vector2(-1, 1).normalized()), "a diagonal heading points the shield elsewhere")
	player.locomotion.facing = DentiLocomotion.Heading.EAST
	guard.advance(1.0 / 60.0)
	check(guard.facing.is_equal_approx(Vector2.RIGHT), "the nearest enemy turned the shield")
	below.queue_free()
	await process_frame

## Hüter 2.0: one section per shield, each with its own arc, load and break.
func _sections() -> void:
	_reset({}, [&"enamel_shield", &"tartar_spike_shield"])
	guard.advance(1.0 / 60.0)
	check(guard.sections.size() == 2, "each shield does not guard its own section")
	var right := Vector2.RIGHT.rotated(deg_to_rad(60.0)) * 64.0
	var left := Vector2.RIGHT.rotated(deg_to_rad(-60.0)) * 64.0
	check(guard.covers(player.global_position + right), "the second shield does not cover its side")
	check(not guard.covers(player.global_position + left), "an unshielded side is covered")
	check(is_equal_approx(guard.incoming_factor(&"projectile", player.global_position + left), GuardianSkills.FLANK_FACTOR), "the open side does not bite double")
	# Breaking the side shield opens a gap exactly there; the middle still holds.
	var side: Dictionary = guard.sections[1]
	side.load = float(side.strength) - 1.0
	player.take_hit(10.0, [], &"projectile", player.global_position + right)
	check(float(side.broken) > 0.0 and float(guard.sections[0].broken) == 0.0, "a break was not limited to its shield")
	player.hurt_time = 0.0
	check(not guard.covers(player.global_position + right) and guard.covers(player.global_position + Vector2.RIGHT * 64.0), "the gap is not where the shield broke")
	check(is_equal_approx(guard.incoming_factor(&"projectile", player.global_position + right), GuardianSkills.FLANK_FACTOR), "a gap does not count as flank")
	guard.broken = 2.0
	check(is_equal_approx(guard.incoming_factor(&"projectile", player.global_position + left), 1.0), "a fully broken front still doubles flank hits")
	# Zahnsteinstachel answers a blocked bite with thorns.
	_reset({}, [&"tartar_spike_shield"])
	var biter := _enemy(Vector2(40, 0))
	biter.contact_timer = 0.0
	biter.try_contact_hit()
	check(guard.blocked_hits == 1 and biter.health < 10000, "the thorn shield did not hit back")
	await _clear_enemies()
	# Four wide shields stay within 180°; extra width overlaps.
	var halves: Array[float] = [PI / 4.0, PI / 4.0, PI / 4.0, PI / 4.0]
	var centers := GuardianSkills.layout(halves)
	for index in centers.size():
		check(absf(centers[index]) + halves[index] <= PI * 0.5 + 0.001, "a section reaches behind Denti")
	check(centers[1] > 0.0 and centers[2] < 0.0, "shields do not alternate right and left")
	# No shield, no guard.
	_reset({}, [])
	check(not guard.covers(player.global_position + Vector2.RIGHT * 64.0) and is_equal_approx(guard.incoming_factor(&"projectile", player.global_position + Vector2.LEFT * 64.0), 1.0), "a Hüter without shields still guards")
	# Every section survives a snapshot in equip order.
	_reset({}, [&"enamel_shield", &"tartar_spike_shield"])
	guard.advance(1.0 / 60.0)
	guard.sections[0].load = 12.0
	guard.sections[1].broken = 1.5
	guard.sections[1].length = 2.0
	var saved: Dictionary = JSON.parse_string(JSON.stringify(guard.save_data()))
	guard.restore(saved)
	guard.advance(0.0)
	check(guard.sections.size() == 2 and is_equal_approx(float(guard.sections[0].load), 12.0), "a section's load was lost on resume")
	check(is_equal_approx(float(guard.sections[1].broken), 1.5), "a section's break was lost on resume")

## Each shield changes what a block does.
func _shield_traits() -> void:
	# Mundspiegel throws a blocked shot back at the shooter.
	_reset({}, [&"mouth_mirror_shield"])
	var shooter := _enemy(Vector2(200, 0))
	player.take_hit(10.0, [], &"projectile", player.global_position + Vector2(60, 0))
	check(guard.blocked_hits == 1 and shooter.health < 10000, "Mundspiegel did not throw the shot back")
	await _clear_enemies()
	# Watterolle stores blocked damage for its next strike and repairs fast.
	_reset({}, [&"cotton_roll_shield"])
	player.take_hit(20.0, [], &"projectile", player.global_position + Vector2(60, 0))
	var cotton: WeaponInstance = player.loadout.equipped()[0]
	check(cotton.bash_charge > 0.0, "Watterolle stored nothing")
	var target := _enemy(Vector2(70, 0))
	var charge := cotton.bash_charge
	cotton.cooldown = 0.0
	cotton.engagement_pending = false
	cotton._bash_when_ready()
	check(cotton.bash_charge == 0.0 and 10000 - target.health >= charge, "the stored charge did not join the strike")
	var section: Dictionary = guard.sections[0]
	section.load = float(section.strength) - 1.0
	player.hurt_time = 0.0
	player.take_hit(10.0, [], &"projectile", player.global_position + Vector2(60, 0))
	check(is_equal_approx(float(section.length), guard.break_seconds() * 0.5), "Watterolle does not repair faster")
	await _clear_enemies()
	# Striking strains the striking shield, but never breaks it on its own.
	_reset()
	guard.advance(1.0 / 60.0)
	var striker: WeaponInstance = player.loadout.equipped()[0]
	var dummy := _enemy(Vector2(70, 0))
	for strike in 60:
		striker.cooldown = 0.0
		striker.attack_time = 0.0
		striker.engagement_pending = false
		striker._bash_when_ready()
		dummy.global_position = player.global_position + Vector2(70, 0)
	var strained: Dictionary = guard.sections[0]
	check(float(strained.load) > 0.0, "striking does not strain the shield")
	check(float(strained.broken) == 0.0 and float(strained.load) <= float(strained.strength) * GuardianSkills.STRIKE_LOAD_CAP + 0.01, "striking alone broke the shield")
	await _clear_enemies()
	# Kofferdam flings a blocked biter far away.
	_reset({}, [&"rubber_dam_shield"])
	var biter := _enemy(Vector2(40, 0))
	var x := biter.global_position.x
	biter.contact_timer = 0.0
	biter.try_contact_hit()
	check(biter.global_position.x - x > GuardianSkills.CONTACT_BOUNCE * 2.0, "Kofferdam does not fling biters")
	await _clear_enemies()
	# Kronenschild is the sturdiest section.
	_reset({}, [&"crown_shield"])
	var crown := guard.strength()
	_reset({}, [&"mouth_mirror_shield"])
	check(crown > guard.strength() * 3.0, "Kronenschild is not much sturdier than the mirror")

func _interception() -> void:
	_reset()
	var signals := [0]
	var count_block := func(_source: StringName, _amount: float) -> void: signals[0] += 1
	player.hit_blocked.connect(count_block)
	var health := player.stats.health
	check(player.take_hit(10.0, [], &"projectile", _front()) == 0.0 and player.stats.health == health, "frontal projectile not intercepted")
	check(signals[0] == 1, "a block was not announced for its feedback")
	player.hit_blocked.disconnect(count_block)
	check(is_equal_approx(guard.guard_load, guard.load_gain(&"projectile", false)), "load per block is not the fixed amount")
	check(guard.guard_load > 0.0 and guard.blocked_hits == 1, "intercepted hit added no load")
	check(player.hurt_time == 0.0, "an intercepted hit granted i-frames")
	var poison: Array[Dictionary] = [{"id": "poison", "damage": 5.0}]
	player.take_hit(10.0, poison, &"projectile", _front())
	check(player.status_effects.active.is_empty(), "an intercepted hit applied its status")
	check(player.take_hit(10.0, [], &"projectile", _back()) > 0.0, "a hit from behind was intercepted")
	_reset()
	check(player.take_hit(10.0, [], &"projectile", player.global_position + Vector2(0, 64)) > 0.0, "a hit from the side outside the arc was intercepted")
	_reset()
	check(player.take_hit(10.0, [], &"hazard") > 0.0, "a floor hazard without origin was intercepted")
	# Flanks pay for the shield: double damage while it stands, normal while broken.
	_reset()
	var plain := player.take_hit(10.0, [], &"hazard")
	_reset()
	var side := player.take_hit(10.0, [], &"projectile", player.global_position + Vector2(0, 64))
	check(is_equal_approx(side, plain * GuardianSkills.FLANK_FACTOR), "a flank hit does not bite double")
	_reset()
	guard.broken = 1.0
	check(is_equal_approx(player.take_hit(10.0, [], &"projectile", _back()), plain), "a broken shield still doubles flank hits")
	_reset()
	check(player.take_hit(10.0, [], &"boss_acid_king", _front()) > 0.0, "a boss field with origin was intercepted")
	_reset()
	player.stats.grant_shield(1)
	player.take_hit(10.0, [], &"projectile", _front())
	check(player.stats.shield_charges == 1, "a frontal block consumed a shield charge")
	health = player.stats.health
	player.take_hit(10.0, [], &"projectile", _back())
	check(player.stats.shield_charges == 0 and player.stats.health == health, "shield charges no longer cover the back")
	# Load decays after a quiet second.
	_reset()
	guard.guard_load = 50.0
	guard.advance(GuardianSkills.DECAY_DELAY + 1.0)
	check(guard.guard_load < 50.0, "load does not decay while nothing is blocked")
	# Other classes never intercept.
	player.stats.class_data = ClassCatalog.DEFAULT
	player.hurt_time = 0.0
	check(player.take_hit(10.0, [], &"projectile", _front()) > 0.0, "Good Old Molar intercepted a directed hit")
	player.stats.class_data = ClassCatalog.by_id(&"guardian")

func _break() -> void:
	_reset()
	guard.guard_load = guard.strength() - 1.0
	var broke := [false]
	guard.guard_broken.connect(func(_at: Vector2) -> void: broke[0] = true, CONNECT_ONE_SHOT)
	player.take_hit(player.stats.max_health, [], &"projectile", _front())
	check(broke[0], "the guard break was not announced")
	check(guard.broken > 0.0 and guard.guard_load == 0.0 and guard.breaks == 1, "full load did not break the guard")
	check(guard.move_factor() < 1.0, "a broken guard does not slow the Hüter")
	player.hurt_time = 0.0
	check(player.take_hit(10.0, [], &"projectile", _front()) > 0.0, "a broken guard still intercepts")
	guard.advance(GuardianSkills.BREAK_SECONDS + 0.1)
	player.hurt_time = 0.0
	check(guard.broken == 0.0 and player.take_hit(10.0, [], &"projectile", _front()) == 0.0, "the guard did not return after the break")

func _contact() -> void:
	_reset()
	var front := _enemy(Vector2(30, 0))
	var health := player.stats.health
	var before := front.global_position.x
	front.contact_timer = 0.0
	front.try_contact_hit()
	check(player.stats.health == health and guard.blocked_hits == 1, "frontal contact not intercepted")
	check(front.global_position.x > before, "a blocked attacker did not bounce off")
	var rear := _enemy(Vector2(-30, 0))
	rear.contact_timer = 0.0
	rear.try_contact_hit()
	check(player.stats.health < health, "contact from behind was intercepted")
	await _clear_enemies()

func _shove() -> void:
	_reset()
	var front := _enemy(Vector2(80, 0))
	var behind := _enemy(Vector2(-80, 0))
	guard.guard_load = 50.0
	player.dash.direction = Vector2.RIGHT
	var x := front.global_position.x
	guard.on_dash_ended(player.global_position, player.global_position)
	check(front.health < 10000 and front.global_position.x > x, "the shove missed the enemy in front")
	check(behind.health == 10000, "a plain shove hit behind the Hüter")
	check(guard.guard_load == 0.0, "the shove kept its load")
	var weak := 10000 - front.health
	front.health = 10000
	guard.on_dash_ended(player.global_position, player.global_position)
	check(10000 - front.health < weak, "load does not strengthen the shove")
	# Erdstoß: a high-load shove hits all around.
	_reset({"skill_quake": 1.0})
	guard.guard_load = 90.0
	guard.on_dash_ended(player.global_position, player.global_position)
	check(behind.health < 10000, "Erdstoß did not hit behind the Hüter")
	await _clear_enemies()

func _skills() -> void:
	# Spiegelschild: a blocked projectile strikes the nearest enemy in front.
	_reset({"skill_mirror": 1.0})
	var target := _enemy(Vector2(200, 0))
	player.take_hit(10.0, [], &"projectile", _front())
	check(target.health < 10000, "Spiegelschild did not return the projectile")
	var biter := _enemy(Vector2(30, 0))
	biter.contact_timer = 0.0
	biter.try_contact_hit()
	check(biter.health < 10000, "Spiegelschild did not retaliate against contact")
	await _clear_enemies()
	# Ramme: walking into an enemy pushes it into the next one.
	_reset({"skill_ram": 1.0})
	var rammed := _enemy(Vector2(30, 0))
	var other := _enemy(Vector2(70, 0))
	player.is_moving = true
	var x := rammed.global_position.x
	rammed.contact_timer = 0.0
	rammed.try_contact_hit()
	check(rammed.global_position.x > x + GuardianSkills.CONTACT_BOUNCE, "Ramme did not shove the enemy ahead")
	check(other.health < 10000, "Ramme impact missed the enemy behind")
	player.is_moving = false
	await _clear_enemies()

## Weak at first; Dicker Schmelz, Schnelle Reparatur and Zähe Deckung grow it.
func _shield_growth() -> void:
	_reset()
	var base_strength := guard.strength()
	var base_break := guard.break_seconds()
	var base_decay := guard.decay_rate()
	check(base_break > 3.0, "the shield repairs quickly from the start")
	_reset({"guard_thick": 3.0, "guard_repair": 2.0, "guard_recover": 3.0})
	check(guard.strength() > base_strength and guard.break_seconds() < base_break and guard.decay_rate() > base_decay, "shield care talents change nothing")
	_reset({"guard_unstoppable": 1.0})
	check(is_equal_approx(guard.break_seconds(), base_break * 2.0), "Unaufhaltsam does not lengthen the repair")
	_reset({"guard_strain": 1.0})
	check(guard.decay_rate() == 0.0, "Zerreißprobe still lets the load decay")
	# The repair ring follows the actual break length.
	_reset({"guard_repair": 2.0})
	guard.guard_load = guard.strength() - 1.0
	player.take_hit(10.0, [], &"projectile", _front())
	check(is_equal_approx(guard.broken, guard.break_seconds()), "a break ignores Schnelle Reparatur")

func _spiegel_branch() -> void:
	# Parade: a blocked charge stuns the charger in place.
	_reset({"guard_parry": 1.0})
	var charger := _enemy(Vector2(30, 0))
	player.take_hit(10.0, [], &"charge", charger.global_position, charger)
	check(guard.stunned.has(charger.get_instance_id()), "Parade did not stun the charger")
	var held := charger.global_position
	charger.global_position += Vector2(40, 0)
	guard.advance(0.1)
	check(charger.global_position.is_equal_approx(held), "a parried charger keeps moving")
	await _clear_enemies()
	# A boss is never stunned but shows a Blöße with bonus damage.
	_reset({"guard_parry": 1.0})
	var boss := _enemy(Vector2(40, 0))
	boss.data = boss.data.duplicate()
	boss.data.is_boss = true
	player.hurt_time = 0.0
	player.take_hit(10.0, [], &"charge", boss.global_position, boss)
	check(not guard.stunned.has(boss.get_instance_id()) and guard.damage_bonus(boss, null) > 0.0, "boss parry is not a Blöße")
	player.hurt_time = 0.0
	player.take_hit(10.0, [], &"charge", boss.global_position, boss)
	check(guard.expose_cooldown > 0.0, "Blöße has no cooldown")
	await _clear_enemies()
	# Hochglanz pierces; Kopfjäger prefers the elite; Splitterkante hits neighbours.
	_reset({"skill_mirror": 1.0, "mirror_pierce": 1.0})
	var near := _enemy(Vector2(150, 0))
	var far := _enemy(Vector2(260, 0))
	player.take_hit(10.0, [], &"projectile", _front())
	check(near.health < 10000 and far.health < 10000, "Hochglanz did not pierce")
	await _clear_enemies()
	_reset({"skill_mirror": 1.0, "mirror_hunter": 1.0})
	var plain := _enemy(Vector2(120, 0))
	var elite := _enemy(Vector2(300, 0))
	elite.data = elite.data.duplicate()
	elite.data.is_elite = true
	player.take_hit(10.0, [], &"projectile", _front())
	check(elite.health < 10000 and plain.health == 10000, "Kopfjäger ignored the elite")
	await _clear_enemies()
	_reset({"skill_mirror": 1.0, "mirror_shards": 1.0})
	var biter := _enemy(Vector2(30, 0))
	var neighbour := _enemy(Vector2(60, 20))
	biter.contact_timer = 0.0
	biter.try_contact_hit()
	check(neighbour.health < 10000, "Splitterkante missed the neighbour")
	await _clear_enemies()
	# Spiegelwand: double reflection damage, more load per block.
	_reset({"skill_mirror": 1.0})
	var plain_gain := guard.load_gain(&"projectile", false)
	_reset({"skill_mirror": 1.0, "guard_mirror_wall": 1.0})
	check(guard.load_gain(&"projectile", false) > plain_gain and guard.mirror_factor() > 1.0, "Spiegelwand has no trade-off")

func _stampfer_branch() -> void:
	# Weiter Stoß reaches an enemy the plain shove misses.
	_reset()
	var distant := _enemy(Vector2(170, 0))
	player.dash.direction = Vector2.RIGHT
	guard.on_dash_ended(player.global_position, player.global_position)
	check(distant.health == 10000, "the plain shove reaches too far")
	_reset({"shove_wide": 1.0})
	guard.on_dash_ended(player.global_position, player.global_position)
	check(distant.health < 10000, "Weiter Stoß does not reach further")
	await _clear_enemies()
	# Frühes Beben, Nachbeben and Atempause.
	_reset({"skill_quake": 1.0, "quake_early": 1.0, "quake_after": 1.0, "quake_heal": 1.0})
	var behind := _enemy(Vector2(-80, 0))
	guard.guard_load = guard.strength() * 0.65
	player.stats.health = player.stats.max_health - 20.0
	guard.on_dash_ended(player.global_position, player.global_position)
	check(behind.health < 10000, "Frühes Beben did not quake at three fifths")
	check(player.stats.health > player.stats.max_health - 20.0, "Atempause did not heal")
	var after_first := behind.health
	guard.advance(GuardianSkills.AFTERSHOCK_DELAY + 0.05)
	check(behind.health < after_first, "Nachbeben did not follow")
	await _clear_enemies()
	# Zerreißprobe: the shove hits harder.
	_reset()
	var target := _enemy(Vector2(80, 0))
	guard.guard_load = 40.0
	guard.on_dash_ended(player.global_position, player.global_position)
	var plain := 10000 - target.health
	target.health = 10000
	target.global_position = player.global_position + Vector2(80, 0)
	_reset({"guard_strain": 1.0})
	guard.guard_load = 40.0
	guard.on_dash_ended(player.global_position, player.global_position)
	check(10000 - target.health > plain, "Zerreißprobe does not strengthen the shove")
	await _clear_enemies()

func _vorhut_branch() -> void:
	# Rückendeckung halves the first hit from behind, then waits.
	_reset()
	var full := player.take_hit(20.0, [], &"projectile", _back())
	_reset({"guard_back": 1.0})
	var halved := player.take_hit(20.0, [], &"projectile", _back())
	check(halved < full and guard.back_cooldown > 0.0, "Rückendeckung did not soften the hit from behind")
	player.hurt_time = 0.0
	check(is_equal_approx(halved * GuardianSkills.FLANK_FACTOR / GuardianSkills.BACK_FACTOR, full), "Rückendeckung does not cancel the flank penalty")
	check(player.take_hit(20.0, [], &"projectile", _back()) >= full - 0.01, "Rückendeckung ignores its cooldown")
	# Schneepflug pushes further; Sturmlauf speeds Denti up after a ram.
	_reset({"skill_ram": 1.0})
	var plain := _enemy(Vector2(30, 0))
	player.is_moving = true
	var x := plain.global_position.x
	plain.contact_timer = 0.0
	plain.try_contact_hit()
	var plain_push := plain.global_position.x - x
	await _clear_enemies()
	_reset({"skill_ram": 1.0, "ram_plough": 1.0, "ram_sprint": 1.0})
	var ploughed := _enemy(Vector2(30, 0))
	x = ploughed.global_position.x
	player.is_moving = true
	ploughed.contact_timer = 0.0
	ploughed.try_contact_hit()
	check(ploughed.global_position.x - x > plain_push, "Schneepflug does not push further")
	check(guard.move_factor() > 1.0, "Sturmlauf gives no speed after a ram")
	player.is_moving = false
	await _clear_enemies()

func _snapshot() -> void:
	_reset()
	guard.facing = Vector2.UP
	guard.guard_load = 42.0
	guard.broken = 1.0
	var saved := guard.save_data()
	check(ClassSkillModule.valid_state(saved), "Hüter snapshot invalid")
	var restored: Dictionary = JSON.parse_string(JSON.stringify(saved))
	guard.reset_wave()
	guard.facing = Vector2.RIGHT
	guard.restore(restored)
	check(guard.facing.is_equal_approx(Vector2.UP) and is_equal_approx(guard.guard_load, 42.0) and is_equal_approx(guard.broken, 1.0), "Hüter state lost in snapshot")
	guard.restore({"guard_load": INF, "broken": -5, "facing": "x"})
	check(guard.guard_load <= GuardianSkills.MAX_STRENGTH and guard.broken == 0.0 and guard.facing.is_normalized(), "corrupt snapshot not clamped")
