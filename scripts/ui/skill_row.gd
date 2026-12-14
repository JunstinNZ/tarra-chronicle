extends Button

var skill: SkillDefinition

func configure(value: SkillDefinition):
	skill = value
	if skill.effect == SkillDefinition.Effect.NONE:
		text = GameText.text("%s\nEmpty slot") % GameText.text(skill.display_name)
		tooltip_text = GameText.text("No skill assigned; never activates")
		return
	var chance = GameText.text("Passive") if skill.trigger == SkillDefinition.Trigger.EQUIP else "%d%%" % roundi(skill.activation_chance)
	var trigger = [GameText.text("Pincer"), GameText.text("Chain"), GameText.text("Equip")][skill.trigger]
	text = "%s\n%s  ·  %s" % [GameText.text(skill.display_name), trigger, chance]
	tooltip_text = GameText.text("View skill details")
