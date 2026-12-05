class_name EconomyRules
extends RefCounted

const GOLD_DECAY_START_WAVE := 5
const GOLD_DECAY_PER_WAVE := 0.015
const GOLD_LATE_DECAY_PER_WAVE := 0.009375
const GOLD_DROP_MIN := 0.40
const PRICE_INCREASE_PER_WAVE := 0.10
## Shop reroll (Brotato curve): step = REROLL_STEP_PER_WAVE * wave (at least 1),
## first roll = REROLL_START_PER_WAVE * wave + step, every further roll in the
## same shop adds one step. Never below REROLL_BASE. Endless keeps scaling.
const REROLL_BASE := 2
const REROLL_START_PER_WAVE := 0.75
const REROLL_STEP_PER_WAVE := 0.4


static func gold_drop_factor(wave_number: int) -> float:
	if wave_number < GOLD_DECAY_START_WAVE:
		return 1.0
	return maxf(1.0 - GOLD_DECAY_PER_WAVE * wave_number - GOLD_LATE_DECAY_PER_WAVE * (wave_number - 4), GOLD_DROP_MIN)


static func coin_chance(data: EnemyData, wave_number: int, difficulty_factor: float = 1.0) -> float:
	return 1.0 if data.is_elite else clampf(data.coin_drop_chance * gold_drop_factor(wave_number) * difficulty_factor, 0.0, 1.0)


static func level_reroll_cost(earned_level: int, rerolls: int) -> int:
	return maxi(ceili(float(earned_level) / 2.0), 2) + reroll_surcharge(rerolls)


## Relic offers can be rerolled, deliberately expensive: the base grows with
## the wave and doubles with every further reroll of the same offer.
const RELIC_REROLL_BASE := 25
const RELIC_REROLL_PER_WAVE := 5


static func relic_reroll_cost(wave_number: int, rerolls: int) -> int:
	return (RELIC_REROLL_BASE + RELIC_REROLL_PER_WAVE * maxi(wave_number, 0)) * (1 << clampi(rerolls, 0, 16))


static func reroll_surcharge(rerolls: int) -> int:
	var count := clampi(rerolls, 0, 10000)
	return count * (count + 1) / 2


static func shop_reroll_start(wave_number: int) -> int:
	var wave := clampi(EndlessRules.baseline_wave(wave_number), 0, EndlessRules.FIRST_WAVE - 1)
	var base := floori(REROLL_START_PER_WAVE * wave) + _reroll_wave_step(wave)
	return maxi(ceili(base * EndlessRules.price_factor(wave_number)), REROLL_BASE)


static func shop_reroll_step(wave_number: int) -> int:
	var wave := clampi(EndlessRules.baseline_wave(wave_number), 0, EndlessRules.FIRST_WAVE - 1)
	return _reroll_wave_step(wave) * maxi(roundi(sqrt(1.0 + EndlessRules.factor(wave_number))), 1)


static func _reroll_wave_step(wave: int) -> int:
	return maxi(floori(REROLL_STEP_PER_WAVE * wave), 1)


static func shop_reroll_cost(wave_number: int, rerolls: int) -> int:
	return shop_reroll_start(wave_number) + shop_reroll_step(wave_number) * clampi(rerolls, 0, 10000)


static func shop_price(base_price: int, wave_number: int) -> int:
	var number := maxi(wave_number, 0)
	return maxi(floori((base_price * (1.0 + PRICE_INCREASE_PER_WAVE * number) + number) * EndlessRules.price_factor(number)), 1)
