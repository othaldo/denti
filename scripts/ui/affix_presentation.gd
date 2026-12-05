class_name AffixPresentation
extends RefCounted


static func progress_text(value: Dictionary, weapon: WeaponData = null) -> String:
	if value.has("level"): return "%d/%d" % [WeaponUpgrades.level(value), WeaponUpgrades.max_level(weapon)]
	var text := "%s %s%s" % [DentiRarity.name_for(value.rarity), ["I", "II", "III"][clampi(int(value.get("rank", 1)), 1, WeaponAffixes.MAX_RANK) - 1], "+" if float(value.get("bonus", 0)) > 0 else ""]
	return text + (" · %.1f %%" % (float(value.get("progress", 0)) * 100.0) if float(value.get("progress", 0)) > 0 else "")


static func display_value(value: float, kind: StringName, weapon: WeaponData, stats: PlayerStats = null, items: ItemInventory = null) -> float:
	var data := WeaponAffixes.by_id(kind)
	if data.effect_kind in ["wet", "leech"]:
		return WeaponAffixes.utility_value({"id": str(kind), "damage": value}, weapon.hands) + (0.5 if kind == &"wet" and items != null and items.power(&"conductive_wet") > 0 else 0.0)
	if data.stat_key != &"":
		return value
	var power := WeaponAffixes.effect_damage(value, kind, weapon, stats) * (data.proc_factor if data.effect_kind == "holy" else 1.0)
	if weapon.attack_mode == &"command" and items != null:
		var retinue := items.player.skill_module(ClassCatalog.NECRODENT_ID) as NecrodentSkills
		if retinue != null and retinue.active():
			power *= retinue.current_enchantment_share()
	return power


static func value_text(value: float, kind: StringName, weapon: WeaponData, stats: PlayerStats = null, items: ItemInventory = null) -> String:
	var text := ("%.2f" if WeaponAffixes.by_id(kind).effect_kind in ["wet", "leech"] else "%.1f") % display_value(value, kind, weapon, stats, items)
	return text.replace(".", ",") if weapon.attack_mode == &"command" else text


static func summary(weapon: WeaponInstance, stats: PlayerStats = null, items: ItemInventory = null) -> String:
	var lines: PackedStringArray = []
	for affix in weapon.affixes:
		var data := WeaponAffixes.by_id(StringName(affix.id))
		lines.append("%s +%s %s · %s" % [data.display_name, value_text(float(affix.damage), data.id, weapon.data, stats, items), damage_unit(data.id, items, weapon.data), progress_text(affix, weapon.data)])
	return "Verzauberungen · %d/%d Plätze" % [weapon.affixes.size(), maxi(WeaponUpgrades.slots(weapon.tier), weapon.affixes.size())] + ("\n" + "\n".join(lines) if not lines.is_empty() else "")


static func dot_duration(kind: StringName, items: ItemInventory = null) -> float:
	return minf(WeaponAffixes.by_id(kind).dot_duration + (items.power(&"bleed_clock") if items != null and kind == &"bleed" else 0.0), EnemyAffixEffects.MAX_DOT_DURATION)


static func damage_unit(kind: StringName, items: ItemInventory = null, weapon: WeaponData = null) -> String:
	var data := WeaponAffixes.by_id(kind)
	if data.effect_kind == "wet":
		return "s Nässe"
	if data.effect_kind == "leech":
		return "HP / Heilimpuls"
	if data.effect_kind == "holy":
		return "Schaden / Lichtstoß"
	if data.stat_key != &"":
		return (data.stat_unit + " " if not data.stat_unit.is_empty() else "") + ("Rückstoß" if data.id == &"knockback" else data.display_name)
	if data.dot_duration > 0:
		return "Gesamtschaden über %.0f s" % dot_duration(kind, items)
	if weapon != null and weapon.attack_mode == &"plant": return "Schaden/Salbeischuss"
	return "Schaden/Biss" if weapon != null and weapon.attack_mode == &"command" else "Schaden/Treffer"


## Element choices also name the conversion of all weapon damage.
static func effect_description(kind: StringName, weapon: WeaponData = null) -> String:
	var conversion := WeaponElementConversion.choice_text(kind)
	var text := _effect_description(kind, weapon)
	return text if conversion.is_empty() else text + " " + conversion


static func _effect_description(kind: StringName, weapon: WeaponData = null) -> String:
	var data := WeaponAffixes.by_id(kind)
	if weapon != null and weapon.attack_mode == &"command":
		match kind:
			&"range": return "Der Dash kann weiter entfernte Gegner markieren."
			&"tempo": return "Die Zähne beißen schneller."
			&"crit": return "Die Zähne treffen häufiger kritisch."
			&"crit_damage": return "Kritische Bisse verursachen mehr direkten Bissschaden."
			&"knockback": return "Bisse stoßen Gegner weiter zurück."
			&"leech": return "Bisse heilen Denti. Mehr Zähne verkürzen das Heilintervall."
			&"fire": return "Bisse entzünden Gegner. Beim Tod kann die Glut überspringen."
			&"ice": return "Bisse kühlen Gegner. Kritische Bisse auf gekühlte Ziele lösen Eissplitter aus."
			&"poison": return "Bisse vergiften. Wiederholte Bisse bauen Giftstufen auf."
			&"bleed": return "Bisse lassen Gegner bluten. Blutungsitems verstärken den Effekt."
			&"electric": return "Bisse lösen Kettenblitze aus. Nässe und Kettenitems erlauben weitere Sprünge."
			&"wet": return "Bisse verursachen Wasserschaden und machen Gegner nass."
			&"holy": return "Drei kritische Bisse auf ein markiertes Ziel lösen einen Lichtstoß aus."
	if weapon != null and weapon.attack_mode == &"plant":
		match kind:
			&"range": return "Salbeitriebe schießen weiter, und der Stab pflanzt schon, wenn Gegner weiter weg sind."
			&"tempo": return "Der Stab pflanzt schneller. Dadurch stehen mehr Pflanzen gleichzeitig; die Schüsse selbst werden nicht schneller."
			&"crit": return "Salbeischüsse treffen häufiger kritisch."
			&"crit_damage": return "Kritische Salbeischüsse verursachen mehr Schaden."
			&"knockback": return "Salbeischüsse stoßen Gegner zurück, weg von deinen Pflanzen."
			&"leech": return "Salbeischüsse heilen Denti."
			&"fire": return "Salbeischüsse entzünden Gegner. Beim Tod kann die Glut überspringen."
			&"ice": return "Salbeischüsse kühlen Gegner. Kritische Schüsse auf gekühlte Ziele lösen Eissplitter aus."
			&"poison": return "Salbeischüsse vergiften. Wiederholte Treffer bauen Giftstufen auf."
			&"bleed": return "Salbeischüsse lassen Gegner bluten. Blutungsitems verstärken den Effekt."
			&"electric": return "Salbeischüsse lösen Kettenblitze aus. Nässe und Kettenitems erlauben weitere Sprünge."
			&"wet": return "Salbeischüsse verursachen Wasserschaden und machen Gegner nass."
			&"holy": return "Kritische Salbeischüsse können einen Lichtstoß auslösen."
	if not data.description.is_empty():
		return data.description
	if data.stat_key == &"range":
		return "Diese Waffe trifft weiter entfernte Gegner."
	if data.stat_key == &"tempo":
		return "Diese Waffe greift schneller an."
	if data.dot_duration > 0:
		return "Jeder Treffer: %s über %.0f s." % [data.display_name, data.dot_duration]
	if data.slow_fraction > 0:
		return "Treffer verursachen Eisschaden und verlangsamen."
	return "Jeder Treffer verursacht zusätzlichen Elektroschaden."


static func comparison(weapon: WeaponInstance, option: Dictionary, stats: PlayerStats, replace: int, compact: bool = false, items: ItemInventory = null) -> String:
	if option.id == "slot":
		if weapon.affix_slots >= WeaponAffixes.MAX_SLOTS:
			return "Alle 4 Plätze sind bereits offen.\nWähle eine andere Waffe."
		return "Plätze %d → %d\nFür eine weitere Verzauberung." % [weapon.affix_slots, mini(weapon.affix_slots + 1, WeaponAffixes.MAX_SLOTS)]
	if option.id == "mk":
		if weapon.tier < 4:
			return "Benötigt Mk IV.\nVerbessere diese Waffe zuerst im Shop."
		var upgrades := weapon.data.chest_upgrades.duplicate(true)
		upgrades["mk"] = int(upgrades.get("mk", 0)) + 1
		var next := WeaponRolls.resolve(weapon.data, weapon.data.rolls, upgrades)
		return "%s → %s\n%s\nBenötigt mindestens Mk IV" % [WeaponPresentation.tier_text(weapon.data, weapon.tier), WeaponPresentation.tier_text(next, weapon.tier), WeaponPresentation.ascension_effect(weapon.data)]
	var data := WeaponAffixes.by_id(StringName(option.id))
	var index := WeaponAffixes.find(weapon.affixes, data.id)
	var before := float(weapon.affixes[index].damage) if index >= 0 else 0.0
	var after := float(WeaponAffixes.upgraded(weapon.affixes[index], option).damage) if index >= 0 else WeaponAffixes.rank_damage(data.id, int(option.rarity))
	var result := ("Fundstärke: %.1f" if data.effect_kind != "damage" else "Fundwert: +%.1f " + ("%% " + data.display_name if data.stat_key != &"" else "Basisschaden")) % WeaponAffixes.rank_damage(data.id, int(option.rarity))
	var value_before := value_text(before, data.id, weapon.data, stats, items)
	var value_after := value_text(after, data.id, weapon.data, stats, items)
	if compact:
		var unit := "Schaden / %.0f s" % dot_duration(data.id, items) if data.dot_duration > 0 else damage_unit(data.id, items, weapon.data)
		result = effect_description(data.id, weapon.data) + "\n" + ("+%s → +%s" % [value_before, value_after] if index >= 0 else "+%s" % value_after) + " " + unit
		if index >= 0:
			result += "\n%s → %s" % [progress_text(weapon.affixes[index], weapon.data), progress_text(WeaponAffixes.upgraded(weapon.affixes[index], option), weapon.data)]
		elif weapon.affixes.size() >= weapon.affix_slots:
			result += "\nErsetzt: " + (WeaponAffixes.by_id(StringName(weapon.affixes[replace].id)).display_name if replace >= 0 and replace < weapon.affixes.size() else "Bitte Ersatz wählen")
		if data.slow_fraction > 0:
			result += "\nBis zu %.0f %% langsamer für %.1f s" % [data.slow_fraction * 100, data.slow_duration]
		return result
	if index >= 0:
		result += "\nAuf dieser Waffe: +%s → +%s %s" % [value_before, value_after, damage_unit(data.id, items, weapon.data)]
	else:
		result += "\nAuf dieser Waffe: +%s %s" % [value_after, damage_unit(data.id, items, weapon.data)]
	if index >= 0:
		result += "\n%s → %s" % [progress_text(weapon.affixes[index], weapon.data), progress_text(WeaponAffixes.upgraded(weapon.affixes[index], option), weapon.data)]
		result += "\nFortschritt: +%.1f %% · danach %.1f %%" % [WeaponAffixes.progress_weight(weapon.affixes[index], option) * 100, float(WeaponAffixes.upgraded(weapon.affixes[index], option).get("progress", 0)) * 100]
	elif weapon.affixes.size() >= weapon.affix_slots:
		result += "\nErsetzt: " + (WeaponAffixes.by_id(StringName(weapon.affixes[replace].id)).display_name if replace >= 0 and replace < weapon.affixes.size() else "Bitte Effekt wählen")
	else:
		result += "\nBelegt einen freien Platz für Verzauberungen"
	if data.slow_fraction > 0:
		result += "\nVerlangsamt für %.1f s" % data.slow_duration
	return result + "\n" + effect_description(data.id, weapon.data) + "\n" + mechanics_text(data.id, weapon.data)


static func mechanics_text(kind: StringName, weapon: WeaponData = null) -> String:
	var data := WeaponAffixes.by_id(kind)
	if kind == &"leech" and weapon != null and weapon.attack_mode == &"command":
		return "Bis zu %.0f %% des tatsächlichen Bissschadens als Heilung. Höchstens %.1f HP je Impuls bei einer Wurzel. Intervall %.2f s geteilt durch die Wurzel der Zahnzahl, mindestens %.2f s." % [data.proc_factor * 100, data.utility_cap, data.proc_cooldown, NecrodentSkills.LEECH_MIN_INTERVAL]
	match kind:
		&"fire":
			return "Glut: %.0f %% eines Trefferbudgets an bis zu %d Ziele im Radius %.0f. Intervall %.2f s; übertragene Glut verbreitet sich nicht erneut." % [data.proc_factor * 100, data.proc_targets, data.proc_radius, data.proc_cooldown]
		&"ice":
			return "Krits auf gekühlte Ziele: Eissplitter mit %.0f %% Eisschaden an bis zu %d andere Ziele. Gemeinsames Intervall %.1f s." % [data.proc_factor * 100, data.proc_targets, data.proc_cooldown]
		&"poison":
			return "Bis zu %d Giftstufen, höchstens eine je %.1f s. Jede weitere Stufe: +%.0f %% Schaden neuer Giftanwendungen. Verfällt ohne Gift nach %.0f s. Depotfüllung ergänzt Zielwechsel; Nervensonde bremst, Giftzahn zieht Restgift beim Wechsel vor." % [data.buildup_limit, data.buildup_interval, data.buildup_bonus * 100, data.dot_duration]
		&"bleed":
			return "Zahnseide ergänzt begrenzte Blutungsstapel. Sanduhr verlängert den Effekt; Skalpellwachs, Ansteckende Zahnseide und Blutmond erkennen diese Blutung."
		&"electric":
			return "Ein Sprung, +1 bei nassem Startziel, +1 mit Kettenitem; maximal %d. Sprungschaden %.0f %% des Elektrotreffers, Kettenitems verstärken ihn. Intervall %.2f s. Leitlack verstärkt Elektro auf nassen Zielen." % [data.proc_target_cap, data.proc_factor * 100, data.proc_cooldown]
		&"wet":
			return "Direkter Wasserschaden: +50 %% gegen Zucker, +25 %% gegen Plaque. Nassdauer maximal %.1f s; bereitet Elektro anderer Waffen, Leitlack und Spülpfützen vor. Nässe verlangsamt nach den normalen Gegnerregeln." % data.utility_cap
		&"holy":
			return "%d Krits; Markierungen halten jeweils %.0f s. Weitere Waffen können markierte Ziele auslösen. Lichtstoß trifft bis zu %d Ziele, Intervall %.1f s." % [data.mark_threshold, data.mark_duration, data.proc_targets, data.proc_cooldown]
		&"leech":
			return "Kein Zusatzschaden. Heilt bis zu %.0f %% des tatsächlich verursachten Trefferschadens, höchstens %.1f HP pro Wurzel je Impuls. Eigenes Intervall %.2f s je Waffenexemplar. Salven und Flächentreffer derselben Waffe teilen es; DoTs und Folgeeffekte heilen nicht." % [data.proc_factor * 100, data.utility_cap, data.proc_cooldown]
	return ""
