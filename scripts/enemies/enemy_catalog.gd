class_name EnemyCatalog
extends RefCounted

const PLAQUE: EnemyData = preload("res://data/enemies/plaque.tres")
const BACTERIA: EnemyData = preload("res://data/enemies/bacteria.tres")
const SUGAR: EnemyData = preload("res://data/enemies/sugar.tres")
const ACID_SPITTER: EnemyData = preload("res://data/enemies/acid_spitter.tres")
const POISON_GERM: EnemyData = preload("res://data/enemies/poison_germ.tres")
const GUM_BITER: EnemyData = preload("res://data/enemies/gum_biter.tres")
const ACID_CROWN: EnemyData = preload("res://data/enemies/acid_crown.tres")
const HUNT_GERM: EnemyData = preload("res://data/enemies/hunt_germ.tres")
const LOOT_GOBLIN: EnemyData = preload("res://data/enemies/loot_goblin.tres")
const CARAMEL_HEART: EnemyData = preload("res://data/enemies/caramel_heart.tres")
const CARAMEL_ENFORCER: EnemyData = preload("res://data/enemies/caramel_enforcer.tres")
const ACID_COLLECTOR: EnemyData = preload("res://data/enemies/acid_collector.tres")
const IMPERIAL_LANCER: EnemyData = preload("res://data/enemies/imperial_lancer.tres")
const IMPERIAL_KEEPER: EnemyData = preload("res://data/enemies/imperial_keeper.tres")
const IMPERIAL_JUSTICIAR: EnemyData = preload("res://data/enemies/imperial_justiciar.tres")
const CAVITY_COUNT: EnemyData = preload("res://data/enemies/cavity_count.tres")
const CAVITY_PRINCE: EnemyData = preload("res://data/enemies/cavity_prince.tres")
const CAVITY_KING: EnemyData = preload("res://data/enemies/cavity_king.tres")
const CAVITY_EMPEROR: EnemyData = preload("res://data/enemies/cavity_emperor.tres")
const CARIES_NEST: EnemyData = preload("res://data/enemies/caries_nest.tres")
const SUGAR_CUBE: EnemyData = preload("res://data/enemies/sugar_cube.tres")
const SUGAR_CRUMB: EnemyData = preload("res://data/enemies/sugar_crumb.tres")
const TARTAR_GUARD: EnemyData = preload("res://data/enemies/tartar_guard.tres")
const CARIES_WORM: EnemyData = preload("res://data/enemies/caries_worm.tres")
const FIZZ_BUBBLE: EnemyData = preload("res://data/enemies/fizz_bubble.tres")
const FLOSS_SPOOL: EnemyData = preload("res://data/enemies/floss_spool.tres")

const ALL: Array[EnemyData] = [
	PLAQUE, BACTERIA, SUGAR, ACID_SPITTER, POISON_GERM, GUM_BITER, ACID_CROWN, HUNT_GERM,
	CAVITY_COUNT, CAVITY_PRINCE, CAVITY_KING, CAVITY_EMPEROR, LOOT_GOBLIN, CARAMEL_HEART,
	CARAMEL_ENFORCER, ACID_COLLECTOR, IMPERIAL_LANCER, IMPERIAL_KEEPER, IMPERIAL_JUSTICIAR,
	CARIES_NEST, SUGAR_CUBE, SUGAR_CRUMB, TARTAR_GUARD, CARIES_WORM, FIZZ_BUBBLE, FLOSS_SPOOL,
]


static func by_path(path: String) -> EnemyData:
	for data in ALL:
		if data.resource_path == path:
			return data
	return null
