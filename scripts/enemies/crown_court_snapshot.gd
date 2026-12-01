class_name CrownCourtSnapshot
extends RefCounted

const NUMBERS := ["version", "state", "attack_kind", "remaining", "elapsed", "cycle", "step_index", "turn_from", "turn_to", "edict_angle", "edict_needle_angle", "guard_remaining", "guard_delay", "portal_salvo_index", "portal_salvo_total", "needle_salvo_index", "needle_salvo_total", "needle_aim_angle"]
const FLAGS := ["combo", "portal_combo", "verdict_hit", "portal_followup", "legacy_sequence", "transition_needle_burst"]
const VECTORS := ["facing", "origin", "portal_a", "portal_b"]

static func valid(saved: Dictionary) -> bool:
	if not ImperialRetinue.valid(saved.get("retinue", {})): return false
	if not BossBodyStrike.valid(saved.get("body_strike", {})): return false
	for key in NUMBERS:
		if saved.has(key) and not SnapshotValues.is_number(saved[key]): return false
	for key in VECTORS:
		if saved.has(key) and not SnapshotValues.is_vector(saved[key]): return false
	for key in FLAGS:
		if saved.has(key) and not saved[key] is bool: return false
	var wake: Variant = saved.get("portal_wake", {})
	if not wake is Dictionary: return false
	if not wake.is_empty():
		if not SnapshotValues.is_vector(wake.get("from")) or not SnapshotValues.is_vector(wake.get("to")): return false
		if not SnapshotValues.is_number(wake.get("age")) or not wake.get("hit") is bool: return false
	if saved.has("needle_rays"):
		if not saved.needle_rays is Array: return false
		for ray in saved.needle_rays:
			if not SnapshotValues.is_vector(ray): return false
	for key in ["shots", "lances", "needles"]:
		if saved.has(key) and not saved[key] is Array: return false
		for entry in saved.get(key, []):
			if not entry is Dictionary or not SnapshotValues.is_vector(entry.get("position")) or not SnapshotValues.is_vector(entry.get("velocity")): return false
			if not SnapshotValues.is_number(entry.get("life")) or not SnapshotValues.is_number(entry.get("damage")): return false
			if entry.has("source") and not entry.source is String: return false
	return true

static func capture(encounter: CrownCourtEncounter) -> Dictionary:
	var saved := {"version": encounter.SAVE_VERSION, "state": int(encounter.state), "attack_kind": int(encounter.attack_kind), "shots": encounter.shots.save_data(), "lances": encounter.lances.save_data()}
	saved.merge({"needles": encounter.needles.save_data(), "needle_rays": []})
	if not encounter.portal_wake.is_empty():
		saved["portal_wake"] = {"from": SnapshotValues.vector_data(encounter.portal_wake.from), "to": SnapshotValues.vector_data(encounter.portal_wake.to), "age": encounter.portal_wake.age, "hit": encounter.portal_wake.hit}
	saved["retinue"] = encounter.retinue.save_data() if encounter.retinue != null else {}
	saved["body_strike"] = encounter.body_strike.save_data() if encounter.body_strike != null else {}
	for ray in encounter.needle_rays: saved.needle_rays.append(SnapshotValues.vector_data(ray))
	for key in NUMBERS:
		if not saved.has(key): saved[key] = encounter.get(key)
	for key in VECTORS: saved[key] = SnapshotValues.vector_data(encounter.get(key))
	for key in FLAGS: saved[key] = encounter.get(key)
	return saved

static func restore(encounter: CrownCourtEncounter, saved: Dictionary) -> void:
	encounter.cancel(false)
	var version := int(saved.get("version", 0))
	if version not in [1, 2, encounter.SAVE_VERSION]: return
	encounter.state = clampi(int(saved.get("state", 0)), 0, CrownCourtEncounter.State.NEEDLE_TURN) as CrownCourtEncounter.State
	encounter.attack_kind = clampi(int(saved.get("attack_kind", 0)), 0, 2) as CrownCourtEncounter.Attack
	encounter.cycle = maxi(int(saved.get("cycle", 0)), 0)
	encounter.step_index = clampi(int(saved.get("step_index", 0)), 0, 6)
	encounter.portal_salvo_total = clampi(int(saved.get("portal_salvo_total", 1)), 1, 3)
	encounter.portal_salvo_index = clampi(int(saved.get("portal_salvo_index", 0)), 0, encounter.portal_salvo_total - 1)
	encounter.needle_salvo_total = clampi(int(saved.get("needle_salvo_total", 1)), 1, 3)
	encounter.needle_salvo_index = clampi(int(saved.get("needle_salvo_index", 0)), 0, encounter.needle_salvo_total - 1)
	encounter.needle_aim_angle = float(saved.get("needle_aim_angle", 0))
	var wake: Dictionary = saved.get("portal_wake", {})
	if not wake.is_empty():
		encounter.portal_wake = {"from": SnapshotValues.read_vector(wake.from), "to": SnapshotValues.read_vector(wake.to), "age": maxf(float(wake.age), 0.0), "hit": bool(wake.hit)}
	encounter.remaining = clampf(float(saved.get("remaining", 0)), 0, 3)
	encounter.elapsed = maxf(float(saved.get("elapsed", 0)), 0)
	for key in ["turn_from", "turn_to", "edict_angle"]: encounter.set(key, float(saved.get(key, 0)))
	encounter.edict_needle_angle = float(saved.get("edict_needle_angle", encounter.edict_angle))
	for key in VECTORS: encounter.set(key, SnapshotValues.read_vector(saved.get(key, [0, 0])))
	for key in FLAGS: encounter.set(key, bool(saved.get(key, false)))
	if version == 1: encounter.legacy_sequence = true
	encounter.guard_remaining = clampf(float(saved.get("guard_remaining", 0)), 0, encounter.profile.turn_seconds)
	encounter.guard_delay = clampf(float(saved.get("guard_delay", 0)), 0, encounter.profile.recovery_settle_seconds)
	encounter.shots.restore(saved.get("shots", []))
	encounter.lances.restore(saved.get("lances", []))
	encounter.needles.restore(saved.get("needles", []))
	if encounter.retinue != null:
		encounter.retinue.restore(saved.get("retinue", {}))
		if version < 3:
			encounter.retinue.cancel()
			encounter.retinue.used = true
	for ray in saved.get("needle_rays", []):
		if encounter.needle_rays.size() >= encounter.profile.needle_count(): break
		encounter.needle_rays.append(SnapshotValues.read_vector(ray))
	encounter.transition_needle_burst = encounter.transition_needle_burst and encounter.profile.retinue_needle_salvos > 0 and encounter.aiming_needles()
	if not saved.has("needle_aim_angle") and not encounter.needle_rays.is_empty():
		encounter.needle_aim_angle = encounter.needle_rays[encounter.needle_rays.size() / 2].angle()
	if encounter.body_strike != null: encounter.body_strike.restore(saved.get("body_strike", {}))
	encounter.enemy.special_phase = Enemy.SpecialPhase.COOLDOWN
	encounter.enemy.boss_radial_volleys_remaining = 0
	encounter.enemy.boss_phase_burst_fired = true
	if encounter.enemy.dying: encounter.cancel()
	encounter.sync_visual()
	encounter.queue_redraw()
