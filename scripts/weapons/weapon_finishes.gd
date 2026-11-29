class_name WeaponFinishes
extends RefCounted
## Cosmetic finishes unlocked by lifetime kill ranks (WeaponKillRanks). They
## tint only the held weapon sprite and never change combat values.

const SHADER := preload("res://scripts/weapons/weapon_finish.gdshader")
## Stored choice that turns the finish off for a weapon.
const NONE := &"none"
const MODES := {&"polish": 1, &"pearl": 2, &"gold": 3, &"halo": 4}
static var _materials: Dictionary[StringName, ShaderMaterial] = {}


static func known(id: StringName) -> bool:
	return id == NONE or MODES.has(id)


static func rank_for(id: StringName) -> WeaponKillRankData:
	for rank in WeaponKillRanks.ALL:
		if rank.finish == id: return rank
	return null


static func unlocked(id: StringName, kills: int) -> bool:
	var rank := rank_for(id)
	return rank != null and kills >= rank.kills


static func display_name(id: StringName) -> String:
	var rank := rank_for(id)
	return rank.finish_name if rank != null else "Ohne Finish"


## Finishes the player can pick with this many kills, starting with "none".
static func choices(kills: int) -> Array[StringName]:
	var result: Array[StringName] = [NONE]
	for rank in WeaponKillRanks.ALL:
		if kills >= rank.kills: result.append(rank.finish)
	return result


## Shared material per finish; null for none or unknown ids.
static func material(id: StringName) -> ShaderMaterial:
	if not MODES.has(id): return null
	if not _materials.has(id):
		var result := ShaderMaterial.new()
		result.shader = SHADER
		result.set_shader_parameter("mode", MODES[id])
		_materials[id] = result
	return _materials[id]


## Element tints of class staffs carry combat information and take priority.
static func material_for(data: WeaponData, finish: StringName) -> ShaderMaterial:
	var staff := WeaponSkins.staff_material(data)
	return staff if staff != null else material(finish)
