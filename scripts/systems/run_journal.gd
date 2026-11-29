class_name RunJournal
extends RefCounted
## Chronological log of a run's decisions (shop, level-ups, enchantments,
## chests, relics) and outcomes. RunTelemetry already sums combat per wave;
## the journal answers "what did the player choose, when, and from what".
## It is saved with the run and written into the end-of-run report.

const VERSION := 1
## A normal 20-wave run logs a few hundred events; the cap only protects
## very long endless runs from unbounded saves.
const MAX_EVENTS := 5000

var events: Array[Dictionary] = []
var dropped: int = 0


## `at` is telemetry run time in seconds (combat time; intermissions are paused).
func add(kind: StringName, wave: int, at: float, data: Dictionary = {}) -> void:
	if events.size() >= MAX_EVENTS:
		dropped += 1
		return
	var event := {"k": str(kind), "w": wave, "t": snappedf(at, 0.01)}
	event.merge(data)
	events.append(event)


func of_kind(kind: StringName) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for event in events:
		if event.k == str(kind): result.append(event)
	return result


static func offer(offer: ShopOfferData) -> Dictionary:
	if offer == null: return {}
	var result := {"id": str(offer.id), "price": offer.price, "rarity": offer.rarity_tier}
	if offer.weapon_data != null:
		result["weapon"] = str(offer.weapon_data.id)
		result["tier"] = offer.weapon_tier
	return result


static func offers(list: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry in list:
		if entry is ShopOfferData: result.append(offer(entry))
	return result


static func weapon(instance: WeaponInstance) -> Dictionary:
	if instance == null or instance.data == null: return {}
	var affixes: Array[String] = []
	for affix in instance.affixes:
		affixes.append("%s:%d" % [str(affix.get("id", "")), int(affix.get("level", affix.get("rank", 0)))])
	return {"id": str(instance.data.id), "tier": instance.tier, "affixes": affixes}


func save_data() -> Dictionary:
	return {"version": VERSION, "events": events.duplicate(true), "dropped": dropped}


## Journals are diagnostic only: a missing or damaged journal never blocks resume.
func restore(saved: Variant) -> void:
	events.clear()
	dropped = 0
	if not saved is Dictionary or int(saved.get("version", 0)) != VERSION or not saved.get("events", []) is Array: return
	for event in saved.get("events", []):
		if event is Dictionary and event.has("k"): events.append(event)
	dropped = maxi(int(saved.get("dropped", 0)), 0)
