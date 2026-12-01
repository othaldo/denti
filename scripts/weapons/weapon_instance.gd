class_name WeaponInstance
extends Node2D

const PROJECTILE_SCENE: PackedScene = preload("res://scenes/game/weapon_projectile.tscn")

var data: WeaponData
var tier: int = 1
var invested_coins: int = 0
var instance_uid: String = ""
var affix_slots: int = 1
var affixes: Array[Dictionary] = []
var cooldown: float = 0.0
var attack_time: float = 0.0
var attack_duration: float = 0.32
var idle_time: float = 0.0
var aim: Vector2 = Vector2.RIGHT
## First of the neighbouring roots this weapon occupies; -1 until the loadout assigns one.
var root_index: int = -1
## Fixed grip anchor of the occupied roots, relative to Denti.
var home_position: Vector2 = Vector2.ZERO
## Kept equal to home_position; weapons no longer move along a lane around Denti.
var hold_position: Vector2 = Vector2.ZERO
var visual_density: float = 1.0
var attack_phase: float = 0.0
## Pflanzstab: random spread of each planting interval.
const PLANT_JITTER := 0.08
var engagement_pending: bool = true
var aim_distance: float = 1000.0
var hit_point: Vector2 = Vector2.ZERO
var beam_target_id: int = 0
var beam_hit_world: Vector2 = Vector2.ZERO
var beam_tracking: bool = false
var sprite: Sprite2D
var working_head: WeaponWorkingHead
var elastic: WeaponElastic
var player: Player
var strike := WeaponStrike.new()
var focus_target_id: int = 0
var focus_hits: int = 0
var focus_time: float = 0.0
var crit_cycle_progress: int = 0
var evolution: WeaponEvolutionEffects
var floss_cut: WeaponFlossCut
## Set only while a class skill forces an extra attack (Generalprobe, Gleichtakt).
var skill_boost := 0.0
var skill_crit := false
var skill_attack := false
## Watterolle: blocked damage stored for the next shield strike.
var bash_charge := 0.0
## Wachstum: this instance's final blows toward its next step, and steps earned.
var growth_kills := 0
var growth_steps := 0
## Hüter: the shield is held in front of its own section instead of on its root.
var guard_held := false
var guard_offset := 0.0
## Hüter: share of the repair still ahead after this shield broke (1 = just broke).
var guard_broken_share := 0.0
const BROKEN_TINT := Color(0.5, 0.46, 0.46, 0.55)
const GUARD_HOLD_RADIUS := 44.0


func configure(weapon: WeaponData, weapon_tier: int = 1) -> void:
	data = weapon
	tier = clampi(weapon_tier, 1, 4)
	name = "%s_%d" % [str(data.id), get_instance_id()]
	instance_uid = "%d:%d" % [Time.get_ticks_usec(), get_instance_id()]


func _ready() -> void:
	player = get_parent().get_parent() as Player
	if data.attack_mode == &"cone":
		AttackEffects.prepare_spray(data.arc_degrees)
		WeaponElementVisuals.prepare_spray(data.element_skin, data.arc_degrees)
	sprite = Sprite2D.new()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.texture = data.held_texture()
	sprite.material = _sprite_material()
	sprite.offset = (Vector2(0.5, 0.5) - data.grip_anchor) * data.held_texture().get_size()
	add_child(sprite)
	if data.evolution_kind != &"":
		evolution = WeaponEvolutionEffects.new()
		CombatDiagnostics.instrument(evolution, "evolution", self)
		evolution.weapon = self
		add_child(evolution)
	if data.working_head_texture != null:
		working_head = WeaponWorkingHead.new()
		working_head.configure(data)
		sprite.add_child(working_head)
	if data.pull_texture != null:
		elastic = WeaponElastic.new()
		elastic.configure(data)
		sprite.add_child(elastic)
	_refresh_floss_cut()
	z_index = 1
	update_visual()


func progress() -> float:
	return 1.0 - attack_time / attack_duration if attack_time > 0.0 else -1.0


func muzzle_position() -> Vector2:
	return sprite.to_global(WeaponMotion.tip_local(data))


## World position of the root anchor; targeting and reach are measured from here.
func anchor_position() -> Vector2:
	return player.global_position + home_position


func aim_at(point: Vector2) -> void:
	# Hold the grip on its root, then align the real emission point with the target.
	aim = anchor_position().direction_to(point)
	update_visual()
	if data.held_style == "upright":
		aim = muzzle_position().direction_to(point)
		update_visual()


func beam_segment() -> PackedVector2Array:
	var start := muzzle_position()
	return PackedVector2Array([start, beam_hit_world if data.attack_mode == &"beam" else start + aim * data.range_at_tier(tier)])


func _track_beam() -> void:
	var target := instance_from_id(beam_target_id) as Enemy if beam_target_id != 0 else null
	if is_instance_valid(target):
		beam_hit_world = target.global_position
	if beam_tracking:
		aim_at(beam_hit_world)


func update_visual() -> void:
	if sprite == null:
		return
	var home := home_position
	if guard_held and player != null:
		home = bash_direction().rotated(guard_offset) * GUARD_HOLD_RADIUS
	var pose_data := WeaponMotion.pose(data, tier, home, aim, progress(), idle_time, aim_distance, visual_density)
	sprite.position = pose_data.position
	sprite.rotation = pose_data.rotation
	sprite.scale = pose_data.scale
	if guard_held:
		# A broken Hüter shield hangs grey and tilted until it is repaired.
		var sag := 1.0 if guard_broken_share > 0.0 else 0.0
		sprite.position += Vector2(0.0, 12.0) * sag
		sprite.rotation += 0.45 * signf(sprite.scale.x) * sag
		sprite.modulate = BROKEN_TINT if sag > 0.0 else Color.WHITE
	var cast_lift := 0.0
	if data.id == &"extraction_staff" and player != null:
		var necrodent := NecrodentSkills.for_player(player)
		if necrodent != null:
			cast_lift = NecrodentSummon.lift(necrodent.cast_left)
			var side := signf(sprite.scale.x)
			sprite.position += Vector2(-4.0 * side, -16.0) * cast_lift
			sprite.rotation -= 0.92 * side * cast_lift
	elif data.attack_mode == &"plant" and player != null:
		# Kräuterzahn: the staff jabs its dibber tip into the ground while planting.
		var herbs := HerbSkills.for_player(player)
		if herbs != null:
			var jab := HerbPlanting.plunge(herbs.cast_left(instance_uid))
			var side := signf(sprite.scale.x)
			sprite.position += Vector2(5.0 * side, 13.0) * jab
			sprite.rotation += 0.55 * side * jab
	if elastic != null:
		elastic.set_progress(progress())
	if floss_cut != null:
		floss_cut.set_pose(pose_data, progress(), idle_time, visual_density)
	# Weapons always stay in front of Denti; with eight headings a behind-body
	# layer would hide them whenever Denti walks away from the camera.
	z_index = 1


func _physics_process(delta: float) -> void:
	idle_time += delta
	if working_head != null:
		working_head.advance(delta * TAU * data.head_turns_per_second * (1.0 if attack_time > 0.0 else 0.15))
	focus_time = maxf(focus_time - delta, 0.0)
	cooldown = maxf(cooldown - delta, 0.0)
	if attack_time > 0.0:
		if data.attack_mode in [&"beam", &"beam_line"]:
			_track_beam()
		var previous := progress()
		attack_time = maxf(attack_time - delta, 0.0)
		if WeaponMotion.is_contact(data):
			strike.tick(self, previous, 1.0 if attack_time <= 0.0 else progress())
		queue_redraw()
	update_visual()
	if data.attack_mode == &"command" or cooldown > 0.0 or attack_time > 0.0:
		return
	if data.attack_mode == &"plant":
		_plant()
		return
	if evolution != null and evolution.charge_time > 0:
		return
	if data.attack_mode == &"bash":
		_bash_when_ready()
		return
	var reach := data.range_at_tier(tier)
	var nearest := EnemySpatialIndex.nearest(get_tree(), player.enemy_index, anchor_position(), reach, true)
	if nearest == null:
		focus_target_id = 0
		focus_hits = 0
		engagement_pending = true
		return
	if engagement_pending:
		engagement_pending = false
		cooldown = attack_interval() * attack_phase
		if cooldown > 0.0:
			return
	_begin_attack([nearest])


## Pflanzstab: plant a herb in the attack rhythm throughout a wave, so the
## garden can be prepared before the horde arrives. Several staffs keep their
## root phase offset and a little jitter, so they never jab in unison.
func _plant() -> void:
	var herbs := HerbSkills.for_player(player)
	if herbs == null or not player.combat_active():
		engagement_pending = true
		return
	if engagement_pending:
		engagement_pending = false
		cooldown = attack_interval() * attack_phase
		if cooldown > 0.0:
			return
	herbs.plant(Vector2.INF, self)
	cooldown = attack_interval() * randf_range(1.0 - PLANT_JITTER, 1.0 + PLANT_JITTER)
	attack_duration = maxf(minf(data.animation_duration, cooldown * 0.85), 0.035)
	attack_time = attack_duration
	player.play_attack_animation(aim, &"brush")


## Wachstum: a final blow by this very instance. Every `growth_kills` of
## them give Denti the weapon's attribute; Goldzahn may also drop a coin.
func credit_final_blow(at: Vector2) -> void:
	if data == null or data.growth_stat == &"" or player == null: return
	if data.growth_coin_chance > 0.0 and randf() < data.growth_coin_chance:
		player.bonus_loot.emit(at, &"coin", 1)
	if growth_steps >= data.growth_cap(tier): return
	growth_kills += 1
	if growth_kills < data.growth_kills_at_tier(tier): return
	growth_kills = 0
	growth_steps += 1
	player.stats.apply_upgrade(data.growth_stat, data.growth_amount)
	player.growth_gained.emit(self)


## Shield: strikes only in Denti's shown walk direction, never behind.
func bash_direction() -> Vector2:
	return DentiLocomotion.heading_direction(player.locomotion.facing)


## Enemies inside the bash cone in front of Denti, nearest first.
func bash_targets() -> Array[Enemy]:
	var direction := bash_direction()
	var from := player.global_position
	var result: Array[Enemy] = []
	for enemy in player.nearby_enemies(from, data.range_at_tier(tier)):
		if enemy == null or enemy.health <= 0.0 or not enemy.is_targetable(): continue
		if WeaponAttackShapes.contains(data, tier, from, direction, enemy.global_position, enemy.data.radius):
			result.append(enemy)
	result.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.global_position.distance_squared_to(from) < b.global_position.distance_squared_to(from))
	return result


func _bash_when_ready() -> void:
	var targets := bash_targets()
	if targets.is_empty():
		engagement_pending = true
		return
	if engagement_pending:
		engagement_pending = false
		cooldown = attack_interval() * attack_phase
		if cooldown > 0.0:
			return
	_begin_attack(targets)


func attack_interval() -> float:
	var interval := data.cooldown_at_tier(tier, player.stats.attack_interval, player.items.attack_interval_factor())
	if player.molar_skills != null: interval *= player.molar_skills.weapon_interval_factor(self)
	return maxf(interval * player.module_interval_factor(self), player.items.minimum_interval(data))


## Extra attack requested by a class skill. Returns false without a target in
## reach or while this weapon is still mid-swing. The extra attack never counts
## toward skill triggers, so skills cannot chain into themselves.
func force_attack(boost: float, guaranteed_crit: bool = false) -> bool:
	if data.attack_mode in [&"command", &"plant"]: return false
	if attack_time > 0.0 or (evolution != null and evolution.charge_time > 0): return false
	var targets: Array[Enemy] = []
	if data.attack_mode == &"bash":
		targets = bash_targets()
	else:
		var nearest := EnemySpatialIndex.nearest(get_tree(), player.enemy_index, anchor_position(), data.range_at_tier(tier), true)
		if nearest != null: targets.append(nearest)
	if targets.is_empty(): return false
	skill_attack = true
	skill_boost = boost
	skill_crit = guaranteed_crit
	_begin_attack(targets)
	skill_attack = false
	skill_boost = 0.0
	skill_crit = false
	return true


func _begin_attack(targets: Array[Enemy]) -> void:
	var nearest := targets[0]
	aim_distance = anchor_position().distance_to(nearest.global_position)
	aim = bash_direction() if data.attack_mode == &"bash" else anchor_position().direction_to(nearest.global_position)
	hold_position = home_position
	hit_point = to_local(nearest.global_position)
	beam_target_id = nearest.get_instance_id() if data.attack_mode in [&"beam", &"beam_line"] else 0
	beam_tracking = beam_target_id != 0
	beam_hit_world = nearest.global_position
	if focus_target_id != nearest.get_instance_id() or focus_time <= 0.0:
		focus_target_id = nearest.get_instance_id()
		focus_hits = 0
	if not skill_attack and player.molar_skills != null and player.molar_skills.unison_trigger(self):
		# Gleichtakt: this attack opens the synchronized salvo itself.
		skill_boost = MolarSkills.UNISON_BOOST
		skill_crit = true
	var guaranteed := skill_crit or data.crit_cycle > 0 and crit_cycle_progress + 1 >= data.crit_cycle
	var damage := player.stats.roll_critical_damage(data.raw_damage_with_stats(tier, player.stats), data.crit_bonus + player.items.bonus_crit(), data.crit_multiplier, guaranteed)
	damage *= 1.0 + skill_boost
	if not skill_attack:
		skill_boost = 0.0
		skill_crit = false
	if data.crit_cycle > 0:
		crit_cycle_progress = (crit_cycle_progress + 1) % data.crit_cycle
	damage *= 1.0 + minf(float(focus_hits) * data.focus_step, data.focus_cap)
	focus_hits = mini(focus_hits + 1, 1000)
	cooldown = attack_interval()
	focus_time = maxf(cooldown * 1.5, 0.6)
	attack_duration = maxf(minf(data.animation_duration, cooldown * 0.85), 0.035)
	if data.evolution_kind == &"revelation":
		attack_duration = data.evolution_duration + 0.22
	attack_time = attack_duration
	var critical := player.stats.last_roll_critical
	update_visual()
	if not WeaponMotion.is_contact(data) and data.attack_mode != &"bash":
		aim_at(nearest.global_position)
	var evolution_attack := evolution != null and evolution.on_attack(targets, damage, critical)
	if WeaponMotion.is_contact(data):
		strike.begin(damage, critical, nearest, 1 + data.contact_extra_targets)
	elif not evolution_attack:
		_fire(targets, damage, critical)
	var sound_kind: StringName = &"brush"
	if data.attack_animation == "floss_cut" or data.attack_mode in [&"area", &"sweep"]:
		sound_kind = &"floss"
	elif data.attack_mode in [&"melee", &"thrust", &"bash"]:
		sound_kind = &"drill"
	player.play_attack_animation(aim, sound_kind)
	queue_redraw()


func _fire(targets: Array[Enemy], damage: float, critical: bool) -> void:
	var muzzle := muzzle_position()
	match data.attack_mode:
		&"projectile":
			var count := data.projectile_count_at_tier(tier)
			var pool := player.get_parent().get_node("Projectiles") as PlayerProjectilePool
			for index in count:
				var angle := 0.0 if index == 0 else (-0.12 if index == 1 else 0.12)
				var projectile := pool.acquire(data, tier)
				projectile.launch(muzzle, aim.rotated(angle), damage if is_zero_approx(angle) else damage * 0.55, data, player.items, critical, tier, affixes, 1.0 if index == 0 else 0.55, instance_uid)
		&"beam":
			WeaponAttackShapes.hit(targets[0], data, tier, damage, critical, player.items, aim, affixes, 1.0, true, instance_uid)
		&"bash":
			# The whole front cone is struck at once; the shield may stun.
			var struck := bash_targets()
			var total := damage + bash_charge
			bash_charge = 0.0
			for enemy in struck:
				WeaponAttackShapes.hit(enemy, data, tier, total, critical, player.items, aim, affixes, 1.0, true, instance_uid)
				if data.stun_chance > 0.0 and enemy.health > 0.0 and randf() < data.stun_chance:
					enemy.apply_stun(data.stun_seconds)
			if data.bash_heal > 0.0 and not struck.is_empty():
				player.stats.heal(data.bash_heal)
			if guard_held and not struck.is_empty():
				var guard := player.skill_module(&"guardian") as GuardianSkills
				if guard != null: guard.strike_strain(self)
		&"bolt":
			# Leiter: chain, sparks, arc or strike, see LightningField.
			var field := LightningField.for_player(player)
			if field != null: field.fire(self, targets, damage, critical)
		&"beam_line", &"cone":
			# Acquisition uses Denti's range; the emitted shape uses the barrel's range.
			for enemy in player.nearby_enemies(muzzle, data.range_at_tier(tier)):
				if enemy == null or enemy.health <= 0:
					continue
				if WeaponAttackShapes.contains(data, tier, muzzle, aim, enemy.global_position, enemy.data.radius):
					WeaponAttackShapes.hit(enemy, data, tier, damage, critical, player.items, aim, affixes, 1.0, true, instance_uid)


func save_motion(enemy_indices: Dictionary) -> Dictionary:
	var hit_enemies: Array[int] = []
	for id in strike.hit_ids:
		if enemy_indices.has(id):
			hit_enemies.append(enemy_indices[id])
	return {"remaining": attack_time, "duration": attack_duration, "damage": strike.damage,
		"beam_target": enemy_indices.get(beam_target_id, -1), "beam_hit": [beam_hit_world.x, beam_hit_world.y], "beam_tracking": beam_tracking,
		"critical": strike.critical, "target": enemy_indices.get(strike.target_id, -1), "hits": hit_enemies,
		"contact_hits": strike.contact_hits, "contact_limit": strike.contact_limit,
		"primary_contact": [strike.primary_contact.x, strike.primary_contact.y],
		"aim": [aim.x, aim.y], "hit_point": [hit_point.x, hit_point.y], "idle_time": idle_time, "aim_distance": aim_distance,
		"hold": [hold_position.x, hold_position.y], "engagement_pending": engagement_pending,
		"evolution": evolution.save_state(enemy_indices) if evolution != null else {}}


func restore_motion(saved: Dictionary, enemies: Array[Node]) -> void:
	if evolution != null:
		evolution.restore_state(saved.get("evolution", {}), enemies)
	attack_duration = clampf(float(saved.get("duration", data.animation_duration)), 0.035, 0.8)
	attack_time = clampf(float(saved.get("remaining", 0.0)), 0.0, attack_duration)
	var beam_index := int(saved.get("beam_target", -1))
	beam_target_id = enemies[beam_index].get_instance_id() if beam_index >= 0 and beam_index < enemies.size() else 0
	beam_tracking = bool(saved.get("beam_tracking", attack_time > 0 and data.attack_mode in [&"beam", &"beam_line"]))
	var beam_hit: Array = saved.get("beam_hit", [])
	if beam_hit.size() == 2:
		beam_hit_world = Vector2(float(beam_hit[0]), float(beam_hit[1]))
	else:
		var old_point: Array = saved.get("hit_point", [0.0, 0.0])
		beam_hit_world = to_global(Vector2(float(old_point[0]), float(old_point[1])))
	strike.damage = maxf(float(saved.get("damage", 0.0)), 0.0)
	strike.critical = bool(saved.get("critical", false))
	engagement_pending = bool(saved.get("engagement_pending", false))
	strike.hit_ids.clear()
	for index in saved.get("hits", []):
		if int(index) >= 0 and int(index) < enemies.size():
			strike.hit_ids[enemies[int(index)].get_instance_id()] = true
	var target_index := int(saved.get("target", -1))
	strike.target_id = enemies[target_index].get_instance_id() if target_index >= 0 and target_index < enemies.size() else 0
	# Preserve the consumed budget even when a killed target is absent on resume.
	strike.contact_limit = clampi(int(saved.get("contact_limit", 1)), 1, 4)
	strike.contact_hits = clampi(int(saved.get("contact_hits", strike.hit_ids.size())), 0, strike.contact_limit)
	if not saved.has("contact_hits") and strike.target_id == 0 and attack_time > 0:
		strike.contact_hits = strike.contact_limit
	strike.primary_contact = SnapshotValues.read_vector(saved.get("primary_contact", [0.0, 0.0]))
	var saved_aim: Array = saved.get("aim", [1.0, 0.0])
	if saved_aim.size() == 2:
		aim = Vector2(float(saved_aim[0]), float(saved_aim[1])).normalized()
	var saved_point: Array = saved.get("hit_point", [0.0, 0.0])
	if saved_point.size() == 2:
		hit_point = Vector2(float(saved_point[0]), float(saved_point[1]))
	# Older saves stored an orbit lane in "hold"; the grip now stays on its root.
	hold_position = home_position
	idle_time = maxf(float(saved.get("idle_time", 0.0)), 0.0)
	aim_distance = maxf(float(saved.get("aim_distance", 1000.0)), 0.0)
	update_visual()
	queue_redraw()


func _draw() -> void:
	if data != null and data.attack_animation == "floss_cut": return
	var element := data.element_skin if data != null else &""
	if data != null and data.evolution_kind != &"" and sprite != null:
		var center := to_local(muzzle_position())
		draw_arc(center, 10, idle_time * 2, idle_time * 2 + TAU * 0.8, 24, Color(WeaponElementVisuals.color(element, data.projectile_color), 0.6), 2)
	if attack_time <= 0.0 or sprite == null:
		return
	if data.evolution_kind == &"revelation":
		return
	var fraction := progress()
	var fade := 1.0 - fraction
	var color := Color(data.projectile_color, fade)
	var muzzle := to_local(muzzle_position())
	if WeaponMotion.is_contact(data):
		if fraction < WeaponMotion.ACTIVE_START:
			return
		var blade := WeaponMotion.segment(data, WeaponMotion.pose(data, tier, home_position, aim, fraction, idle_time, aim_distance, visual_density))
		WeaponElementVisuals.strip(self, element, AttackEffects.Shape.THREAD, blade[0], blade[1], 9.0, Color(color, fade * 0.35), idle_time)
		if data.attack_animation in ["drill", "polish"]:
			WeaponElementVisuals.flash(self, element, muzzle, 10.0, Color(color, fade * 0.65), idle_time)
		else:
			var previous := WeaponMotion.segment(data, WeaponMotion.pose(data, tier, home_position, aim, maxf(fraction - 0.06, WeaponMotion.ACTIVE_START), idle_time, aim_distance, visual_density))
			WeaponElementVisuals.strip(self, element, AttackEffects.Shape.SLASH, previous[1], blade[1], 16.0, Color(color, fade * 0.65), idle_time)
		return
	match data.attack_mode:
		&"projectile":
			if fraction < 0.25:
				WeaponElementVisuals.flash(self, element, muzzle, (1.0 - fraction / 0.25) * 15.0, color, idle_time)
		&"beam":
			var end := to_local(beam_segment()[1])
			WeaponElementVisuals.strip(self, element, AttackEffects.Shape.BEAM, muzzle, end, 40.0, Color(1, 1, 1, fade), idle_time)
			WeaponElementVisuals.flash(self, element, end, 15.0, Color(1, 0.98, 0.83, fade), idle_time)
		&"beam_line":
			var end := to_local(beam_segment()[1])
			WeaponElementVisuals.strip(self, element, AttackEffects.Shape.UV, muzzle, end, data.attack_width * 1.5, Color(1, 1, 1, fade), idle_time)
			WeaponElementVisuals.flash(self, element, muzzle, data.attack_width * 0.7, color, idle_time)
		&"bash":
			var center := to_local(player.global_position)
			var half := deg_to_rad(data.arc_degrees * 0.5)
			var radius := data.range_at_tier(tier) * lerpf(0.55, 0.9, fraction)
			draw_arc(center, radius, aim.angle() - half, aim.angle() + half, 20, Color(1.0, 0.95, 0.8, fade * 0.8), 6.0 * fade + 1.0, true)
		&"cone":
			WeaponElementVisuals.spray(self, element, muzzle, aim, data.range_at_tier(tier), data.arc_degrees, Color(1, 1, 1, fade * 0.85), idle_time)


func refresh_affix_stats() -> void:
	WeaponUpgrades.refresh(affixes, data, tier)
	data = WeaponRolls.with_affixes(data, affixes)
	refresh_skin()


## Element tint of class staffs, else the cosmetic kill-rank finish.
func _sprite_material() -> ShaderMaterial:
	var session := get_node_or_null("/root/GameSession")
	var finish: StringName = session.weapon_finish(data.id) if session != null and session.has_method("weapon_finish") else &""
	return WeaponFinishes.material_for(data, finish)


func refresh_skin() -> void:
	if data.attack_mode == &"cone":
		WeaponElementVisuals.prepare_spray(data.element_skin, data.arc_degrees)
	if sprite == null:
		return
	sprite.texture = data.held_texture()
	sprite.material = _sprite_material()
	sprite.offset = (Vector2(0.5, 0.5) - data.grip_anchor) * sprite.texture.get_size()
	if working_head != null:
		var angle := working_head.spin_angle
		working_head.free()
		working_head = WeaponWorkingHead.new()
		working_head.configure(data)
		sprite.add_child(working_head)
		working_head.advance(angle)
	if elastic != null:
		elastic.free()
		elastic = WeaponElastic.new()
		elastic.configure(data)
		sprite.add_child(elastic)
	_refresh_floss_cut()
	update_visual()


func _refresh_floss_cut() -> void:
	if floss_cut != null:
		floss_cut.free()
		floss_cut = null
	sprite.visible = data.attack_animation != "floss_cut"
	if data.attack_animation == "floss_cut":
		floss_cut = WeaponFlossCut.new()
		floss_cut.configure(data)
		add_child(floss_cut)
