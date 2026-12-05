class_name WeaponElementConversion
extends RefCounted

## An element enchantment converts the whole weapon: every hit deals that
## element (one damage number in its color, its resistances and weaknesses),
## the Schadensart and its synergies follow the element, and riders of the
## replaced element (native Nässe, Schnitt-Blutung) end. Form bonuses of the
## weapon itself (Bohrung against bosses, Schnitt on fresh targets) remain.
## An enchantment matching the weapon's own element (a water weapon with
## Wasser, an electric one with Elektro) keeps its sprite and art.

## Schadensarten that already are an element. Physical ones such as Schnitt
## still take the painted element form of a matching enchantment.
const ELEMENTAL_TYPES: Array[String] = ["Wasser", "Elektro", "Licht"]


## `data` is a resolved catalog copy (WeaponRolls.resolve). Never mutates it.
static func apply(data: WeaponData, element: StringName) -> WeaponData:
	var definition := WeaponAffixes.by_id(element) if element != &"" else null
	if definition == null or definition.damage_type.is_empty():
		return data
	var result := data.duplicate() as WeaponData
	result.form_damage_type = data.form_type()
	result.damage_type = definition.damage_type
	result.damage_element = element
	result.element_native = definition.damage_type == result.form_damage_type and ELEMENTAL_TYPES.has(result.form_damage_type)
	if element != &"wet":
		result.wet_duration = 0.0
	if element != &"bleed":
		result.bleed_dps = 0.0
		result.bleed_duration = 0.0
	return result if result.element_native else WeaponSkins.with_element(result, element)


## Card text for choosing an element on this weapon.
static func choice_text(element: StringName) -> String:
	var definition := WeaponAffixes.by_id(element)
	if definition == null or definition.damage_type.is_empty():
		return ""
	return "Wandelt den gesamten Waffenschaden in %s um." % _noun(definition)


static func _noun(definition: WeaponAffixData) -> String:
	match definition.id:
		&"bleed": return "Schnittschaden"
		&"wet": return "Wasserschaden"
		&"holy": return "Lichtschaden"
	return definition.display_name + "schaden"
