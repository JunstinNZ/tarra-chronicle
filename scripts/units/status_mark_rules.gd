extends RefCounted

static func collect(model: Dictionary, temporary: Array = []) -> Array:
	if model.get("hp",0) <= 0: return []
	var result: Array = []
	for key in ["physical_up","magical_up"]:
		if key in temporary: result.append(key)
	for pool in model.get("regeneration",[]):
		if pool.get("remaining",0)>0 and pool.get("ticks",0)>0:
			result.append("regeneration")
			break
	for pair in [["control_immunity","immunity"],["burn_turns","burn"],["stun_turns","stun"],["fear_turns","fear"]]:
		if model.get(pair[0],0)>0: result.append(pair[1])
	if model.get("dominated",false): result.append("domination")
	if model.get("poison_turns",0)>0: result.append("poison")
	return result

static func pincer_buffs(activations: Array) -> Dictionary:
	var result: Dictionary = {}
	for activation in activations:
		var skill: SkillDefinition = activation.skill
		if skill.effect != SkillDefinition.Effect.ATTACK_BOOST or skill.attack_bonus <= 0: continue
		var key := "magical_up" if skill.attack_stat == SkillDefinition.AttackStat.MAGICAL else "physical_up"
		if not result.has(activation.caster): result[activation.caster] = []
		if key not in result[activation.caster]: result[activation.caster].append(key)
	return result
