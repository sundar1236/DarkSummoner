class_name RunSkillDatabase
extends RefCounted

# Central registry for in-run Valkyrie blessing skills.
# Provides offer generation, rank validation, max-level filtering,
# deterministic seed support for automated testing, and fallback blessings.

static var _skills: Dictionary = {}
static var _initialized: bool = false

static func init_database() -> void:
	if _initialized:
		return
	_initialized = true
	
	# 1. Shadow Flurry (Legendary)
	var s_flurry := RunSkillData.new()
	s_flurry.id = "shadow_flurry"
	s_flurry.name = "Shadow Flurry"
	s_flurry.rarity = "legendary"
	s_flurry.tier = 3
	s_flurry.icon_symbol = "🗡"
	s_flurry.max_level = 3
	s_flurry.stat_type = "atk"
	s_flurry.ranks = [
		{
			"desc": "Adds one piercing obsidian blade to each basic attack.",
			"stat_arrow": "ATK PWR ↑↑↑↑",
			"mods": {"bonus_atk": 15.0, "bonus_atk_speed": 0.15, "extra_projectiles": 1}
		},
		{
			"desc": "Adds two piercing blades to each basic attack.",
			"stat_arrow": "ATK PWR ↑↑↑↑↑",
			"mods": {"bonus_atk": 30.0, "bonus_atk_speed": 0.30, "extra_projectiles": 2}
		},
		{
			"desc": "Mastery: Adds four piercing blades to each basic attack and +50 ATK.",
			"stat_arrow": "MAX MASTERY ★★★",
			"mods": {"bonus_atk": 50.0, "bonus_atk_speed": 0.45, "extra_projectiles": 4}
		}
	]
	_register(s_flurry)
	
	# 2. Thunder Tempest (Epic)
	var s_thunder := RunSkillData.new()
	s_thunder.id = "thunder_tempest"
	s_thunder.name = "Thunder Tempest"
	s_thunder.rarity = "epic"
	s_thunder.tier = 2
	s_thunder.icon_symbol = "⚡"
	s_thunder.max_level = 3
	s_thunder.stat_type = "chain_lightning"
	s_thunder.ranks = [
		{
			"desc": "Fires a piercing lightning bolt at the nearest enemy every 2.5 seconds.",
			"stat_arrow": "LIGHTNING PWR ↑↑↑",
			"mods": {"chain_lightning": true, "lightning_extra_pierce": 1, "bonus_crit": 0.08}
		},
		{
			"desc": "Lightning bolts pierce up to 4 enemies.",
			"stat_arrow": "LIGHTNING PWR ↑↑↑↑",
			"mods": {"chain_lightning": true, "lightning_extra_pierce": 3, "bonus_crit": 0.16, "bonus_atk": 12.0}
		},
		{
			"desc": "Mastery: Lightning bolts pierce up to 6 enemies and gain +25 ATK.",
			"stat_arrow": "MAX MASTERY ★★★",
			"mods": {"chain_lightning": true, "lightning_extra_pierce": 5, "bonus_crit": 0.25, "bonus_atk": 25.0}
		}
	]
	_register(s_thunder)
	
	# 3. Hellfire Infusion (Rare)
	var s_fire := RunSkillData.new()
	s_fire.id = "hellfire_infusion"
	s_fire.name = "Hellfire Infusion"
	s_fire.rarity = "rare"
	s_fire.tier = 1
	s_fire.icon_symbol = "🔥"
	s_fire.max_level = 3
	s_fire.stat_type = "burn"
	s_fire.ranks = [
		{
			"desc": "Attacks ignite enemies for 3 seconds; burn ticks deal 6 damage.",
			"stat_arrow": "BURN DMG ↑↑",
			"mods": {"burn_on_hit": true, "burn_damage": 6.0, "bonus_atk": 6.0}
		},
		{
			"desc": "Burn ticks deal 10 damage and your attacks gain +14 ATK.",
			"stat_arrow": "BURN DMG ↑↑↑",
			"mods": {"burn_on_hit": true, "burn_damage": 10.0, "bonus_atk": 14.0}
		},
		{
			"desc": "Mastery: Burn ticks deal 15 damage and your attacks gain +25 ATK.",
			"stat_arrow": "MAX MASTERY ★★★",
			"mods": {"burn_on_hit": true, "burn_damage": 15.0, "bonus_atk": 25.0}
		}
	]
	_register(s_fire)
	
	# 4. Void Aegis (Epic)
	var s_aegis := RunSkillData.new()
	s_aegis.id = "void_aegis"
	s_aegis.name = "Void Aegis"
	s_aegis.rarity = "epic"
	s_aegis.tier = 2
	s_aegis.icon_symbol = "🛡"
	s_aegis.max_level = 3
	s_aegis.stat_type = "hp"
	s_aegis.ranks = [
		{
			"desc": "Null-matter ward adds 40 Max HP and reduces incoming damage by 15%.",
			"stat_arrow": "DEF & HP ↑↑↑",
			"mods": {"bonus_hp": 40.0, "damage_reduction": 0.15}
		},
		{
			"desc": "Adds 80 Max HP, reduces incoming damage by 25%, and reflects 25% of the prevented damage.",
			"stat_arrow": "DEF & HP ↑↑↑↑",
			"mods": {"bonus_hp": 80.0, "bonus_atk": 8.0, "damage_reduction": 0.25, "reflect_damage": 0.25}
		},
		{
			"desc": "Mastery: Adds 130 Max HP, reduces incoming damage by 35%, and grants one extra revive.",
			"stat_arrow": "MAX MASTERY ★★★",
			"mods": {"bonus_hp": 130.0, "bonus_atk": 16.0, "damage_reduction": 0.35, "reflect_damage": 0.25, "extra_revive": 1}
		}
	]
	_register(s_aegis)
	
	# 5. Blood Harvest (Rare)
	var s_blood := RunSkillData.new()
	s_blood.id = "blood_harvest"
	s_blood.name = "Blood Harvest"
	s_blood.rarity = "rare"
	s_blood.tier = 1
	s_blood.icon_symbol = "🩸"
	s_blood.max_level = 3
	s_blood.stat_type = "life_steal"
	s_blood.ranks = [
		{
			"desc": "Defeating an enemy restores 5 HP.",
			"stat_arrow": "SUSTAIN & SPD ↑↑",
			"mods": {"life_steal": true, "hp_on_kill": 5.0}
		},
		{
			"desc": "Defeating an enemy restores 10 HP; attacks also restore 15% of projectile damage as HP.",
			"stat_arrow": "LIFE STEAL ↑↑↑",
			"mods": {"life_steal": true, "hp_on_kill": 10.0, "bonus_atk": 10.0}
		},
		{
			"desc": "Mastery: Defeating an enemy restores 18 HP; attacks also restore 15% of projectile damage as HP.",
			"stat_arrow": "MAX MASTERY ★★★",
			"mods": {"life_steal": true, "hp_on_kill": 18.0, "bonus_atk": 20.0}
		}
	]
	_register(s_blood)
	
	# 6. Phantom Dash (Rare)
	var s_dash := RunSkillData.new()
	s_dash.id = "phantom_dash"
	s_dash.name = "Phantom Dash"
	s_dash.rarity = "rare"
	s_dash.tier = 1
	s_dash.icon_symbol = "💨"
	s_dash.max_level = 3
	s_dash.stat_type = "speed"
	s_dash.ranks = [
		{
			"desc": "Reduces dodge cooldown by 25% and increases movement speed by +35.",
			"stat_arrow": "AGILITY & SPD ↑↑↑",
			"mods": {"bonus_speed": 35.0, "dodge_cdr": 0.25}
		},
		{
			"desc": "Reduces dodge cooldown by 40% and increases movement speed by 60.",
			"stat_arrow": "AGILITY & SPD ↑↑↑↑",
			"mods": {"bonus_speed": 60.0, "dodge_cdr": 0.40}
		},
		{
			"desc": "Mastery: Reduces dodge cooldown by 55%, increases movement speed by 85, and adds +15 ATK.",
			"stat_arrow": "MAX MASTERY ★★★",
			"mods": {"bonus_speed": 85.0, "dodge_cdr": 0.55, "bonus_atk": 15.0}
		}
	]
	_register(s_dash)
	
	# 7. Spectral Prowler (Epic)
	var s_pet := RunSkillData.new()
	s_pet.id = "spectral_prowler"
	s_pet.name = "Spectral Prowler"
	s_pet.rarity = "epic"
	s_pet.tier = 2
	s_pet.icon_symbol = "🐺"
	s_pet.max_level = 3
	s_pet.stat_type = "pet"
	s_pet.ranks = [
		{
			"desc": "Summons a spectral wolf companion that hunts and bites nearby foes.",
			"stat_arrow": "PET COMPANION ↑↑↑",
			"mods": {"pet": true, "pet_damage": 15.0}
		},
		{
			"desc": "Companion attacks 40% faster and inflicts vulnerable armor break.",
			"stat_arrow": "PET COMPANION ↑↑↑↑",
			"mods": {"pet": true, "pet_damage": 30.0, "bonus_atk": 10.0}
		},
		{
			"desc": "Mastery: Summons a twin spectral hellhound; companions heal you on strike.",
			"stat_arrow": "MAX MASTERY ★★★",
			"mods": {"pet": true, "pet_damage": 50.0, "bonus_atk": 20.0}
		}
	]
	_register(s_pet)
	
	# 8. Death Perception (Legendary)
	var s_crit := RunSkillData.new()
	s_crit.id = "death_perception"
	s_crit.name = "Death Perception"
	s_crit.rarity = "legendary"
	s_crit.tier = 3
	s_crit.icon_symbol = "💀"
	s_crit.max_level = 3
	s_crit.stat_type = "crit"
	s_crit.ranks = [
		{
			"desc": "Increases Critical Chance by +15% and Critical Strike Damage by +40%.",
			"stat_arrow": "CRIT PWR ↑↑↑↑",
			"mods": {"bonus_crit": 0.15, "bonus_atk": 12.0}
		},
		{
			"desc": "Adds +28% critical chance and +25 ATK.",
			"stat_arrow": "CRIT PWR ↑↑↑↑↑",
			"mods": {"bonus_crit": 0.28, "bonus_atk": 25.0}
		},
		{
			"desc": "Mastery: Adds +40% critical chance, +45 ATK, and +35% attack speed.",
			"stat_arrow": "MAX MASTERY ★★★",
			"mods": {"bonus_crit": 0.40, "bonus_atk": 45.0, "bonus_atk_speed": 0.35}
		}
	]
	_register(s_crit)

static func _register(skill: RunSkillData) -> void:
	_skills[skill.id] = skill

static func get_skill(id: String) -> RunSkillData:
	init_database()
	if _skills.has(id):
		return _skills[id]
	return null

static func get_all_skills() -> Array[RunSkillData]:
	init_database()
	var list: Array[RunSkillData] = []
	for k in _skills:
		list.append(_skills[k])
	return list

# Generates up to three distinct skill offers, respecting max levels and deterministic test seeds.
static func generate_offers(learned_skills: Dictionary, count: int = 3, seed_val: int = -1) -> Array[Dictionary]:
	init_database()
	var candidates: Array[RunSkillData] = []
	
	for s_id in _skills:
		var skill: RunSkillData = _skills[s_id]
		var cur_lvl: int = learned_skills.get(s_id, 0)
		if cur_lvl < skill.max_level:
			candidates.append(skill)
			
	if candidates.is_empty():
		var fallback_offers: Array[Dictionary] = []
		for fallback_id in ["valkyrie_boon", "abyssal_tithe", "guardian_resolve"]:
			if fallback_offers.size() >= count:
				break
			fallback_offers.append(_fallback_offer(fallback_id))
		return fallback_offers

	# Deterministic or randomized shuffle
	var pool := candidates.duplicate()
	if seed_val >= 0:
		# Deterministic pseudo-random shuffle for test reproducibility
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_val
		for i in range(pool.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var tmp = pool[i]
			pool[i] = pool[j]
			pool[j] = tmp
	else:
		pool.shuffle()
		
	var offers: Array[Dictionary] = []
	var selected_count := mini(count, pool.size())
	
	for i in range(selected_count):
		var skill: RunSkillData = pool[i]
		var cur_lvl: int = learned_skills.get(skill.id, 0)
		var target_lvl := cur_lvl + 1
		var rank_info := skill.get_rank_info(target_lvl)
		var is_new := (cur_lvl == 0)
		
		var title_str := skill.name
		if not is_new:
			title_str = "%s (Rank %d)" % [skill.name, target_lvl]
			
		offers.append({
			"skill": skill,
			"id": skill.id,
			"name": skill.name,
			"title": title_str,
			"rarity": skill.rarity,
			"tier": skill.tier,
			"icon_symbol": skill.icon_symbol,
			"is_new": is_new,
			"is_fallback": false,
			"current_level": cur_lvl,
			"target_level": target_lvl,
			"desc": rank_info.get("desc", ""),
			"stat_arrow": rank_info.get("stat_arrow", "ATK PWR ↑↑"),
			"mods": rank_info.get("mods", {}),
			"border_color": skill.get_border_color()
		})
		
	# Keep the draft at three distinct choices when fewer than three skills remain.
	var fallback_ids: Array[String] = ["valkyrie_boon", "abyssal_tithe", "guardian_resolve"]
	while offers.size() < count:
		var fallback_id: String = fallback_ids[offers.size() % fallback_ids.size()]
		offers.append(_fallback_offer(fallback_id))

	return offers

static func _fallback_offer(fallback_id: String) -> Dictionary:
	match fallback_id:
		"abyssal_tithe":
			return {
				"skill": null, "id": "abyssal_tithe", "name": "Abyssal Tithe",
				"rarity": "legendary", "tier": 3, "icon_symbol": "💎",
				"is_new": false, "is_fallback": true, "current_level": 3, "target_level": 3,
				"title": "Abyssal Tithe", "desc": "Convert divine favor into +25 permanent Shades.",
				"stat_arrow": "+25 SHADES 🔮", "border_color": Color(0.85, 0.45, 1.0, 1.0)
			}
		"guardian_resolve":
			return {
				"skill": null, "id": "guardian_resolve", "name": "Guardian's Resolve",
				"rarity": "epic", "tier": 2, "icon_symbol": "🛡",
				"is_new": false, "is_fallback": true, "current_level": 3, "target_level": 3,
				"title": "Guardian's Resolve", "desc": "Restore 50% Max HP and gain one revive.",
				"stat_arrow": "50% HEAL + 1 REVIVE", "border_color": Color(0.35, 0.85, 1.0, 1.0)
			}
		_:
			return {
				"skill": null, "id": "valkyrie_boon", "name": "Celestial Recovery",
				"rarity": "legendary", "tier": 3, "icon_symbol": "✨",
				"is_new": false, "is_fallback": true, "current_level": 3, "target_level": 3,
				"title": "Celestial Recovery", "desc": "Restore all HP and gain +150 Run Gold.",
				"stat_arrow": "FULL RESTORE +150 GOLD", "border_color": Color(1.0, 0.85, 0.25, 1.0)
			}
