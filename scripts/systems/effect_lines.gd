class_name EffectLines
extends RefCounted
## One effect per line, shared by shop cards, weapon selection, details and the
## Dentipedia. A line is {"text", "tone", "detail", "kind"}:
## - text: short, player-facing, always visible wherever the object is shown;
## - tone: NORMAL or COST. Costs and drawbacks are never hidden on a card;
## - detail: optional precision (exceptions, caps) for details/tooltips only;
## - kind: optional tag so a view can skip what its value icons already show.

const NORMAL := 0
const COST := 1

const _SENTENCE_BREAK := "(?<!\\d)(?<!max)(?<!bzw)(?<!ca)\\.\\s+"
## "-5 % Bewegung" or "In Bewegung: -5 % …": a drawback. "Shoppreise -5 %" is not.
const _COST_PATTERN := "^[-−]\\s?\\d|:\\s*[-−]\\s?\\d"


static func line(text: String, tone: int = NORMAL, detail: String = "", kind: StringName = &"") -> Dictionary:
	return {"text": text, "tone": tone, "detail": detail, "kind": kind}


## "1,5" instead of "1.5"; whole numbers without decimals.
static func num(value: float) -> String:
	return DentiAttributes.number(value).replace(".", ",")


static func percent(share: float) -> String:
	return "%d %%" % roundi(share * 100.0)


## Line texts with the given tone (-1: every tone).
static func texts(lines: Array[Dictionary], tone: int = -1) -> PackedStringArray:
	var result: PackedStringArray = []
	for entry in lines:
		if tone < 0 or int(entry.tone) == tone:
			result.append(str(entry.text))
	return result


## Every line with its detail, for details panels, tooltips and the Dentipedia.
static func full_texts(lines: Array[Dictionary]) -> PackedStringArray:
	var result: PackedStringArray = []
	for entry in lines:
		var detail := str(entry.get("detail", ""))
		result.append(str(entry.text) + (" (" + detail + ")" if not detail.is_empty() else ""))
	return result


static func without_kind(lines: Array[Dictionary], kinds: Array[StringName]) -> Array[Dictionary]:
	return lines.filter(func(entry: Dictionary) -> bool: return not kinds.has(StringName(entry.get("kind", &""))))


static func is_cost_text(text: String) -> bool:
	var pattern := RegEx.new()
	pattern.compile(_COST_PATTERN)
	return pattern.search(text.strip_edges()) != null


## An item description split into effect lines. With `hide_icon_stats`, the
## unconditional stat changes the card already shows as icons are left out.
## `offer` is a ShopOfferData; untyped here to keep the class graph acyclic.
static func for_item(offer: Resource, hide_icon_stats: bool = false) -> Array[Dictionary]:
	var icon_clauses: PackedStringArray = []
	var stat_changes: Dictionary = offer.get("stat_changes")
	if hide_icon_stats:
		for key: StringName in stat_changes:
			var type := DentiAttributes.from_key(key)
			if type >= 0:
				icon_clauses.append(DentiAttributes.bonus_text(type, float(stat_changes[key])))
	return from_description(str(offer.call("effect_text")), icon_clauses)


static func from_description(source: String, skip_clauses: PackedStringArray = []) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var sentence_break := RegEx.new()
	sentence_break.compile(_SENTENCE_BREAK)
	var sentences: PackedStringArray = []
	var start := 0
	for found in sentence_break.search_all(source):
		sentences.append(source.substr(start, found.get_start() - start))
		start = found.get_end()
	sentences.append(source.substr(start))
	for sentence in sentences:
		var clauses: PackedStringArray = []
		for clause in sentence.split(", "):
			var plain := clause.strip_edges().trim_suffix(".")
			if plain.is_empty() or skip_clauses.has(plain.trim_suffix(" und Heilung").trim_suffix(" (HP)")):
				continue
			clauses.append(plain)
		if clauses.is_empty():
			continue
		if clauses[0].begins_with("+") and clauses[0].ends_with(" % gegen Bosse"):
			clauses[0] = clauses[0].replace(" % gegen Bosse", " % Schaden gegen Bosse")
		# "+3 Nahschaden, -2 Fernschaden": separate lines, so the cost stands out.
		var signed_list := clauses.size() > 1 and Array(clauses).all(func(clause: String) -> bool: return clause.begins_with("+") or clause.begins_with("-") or clause.begins_with("−"))
		if signed_list:
			for clause in clauses:
				result.append(line(clause, COST if is_cost_text(clause) else NORMAL))
		else:
			var text := ", ".join(clauses)
			result.append(line(text, COST if is_cost_text(text) else NORMAL))
	return result
